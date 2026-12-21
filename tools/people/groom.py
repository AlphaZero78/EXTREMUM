"""Scalp fitting and swept hair geometry for the residents of EXTREMUM.

The generator operates entirely in the head's neutral bind space, in metres.
No stochastic screen-space coverage, billboard, external sprite or per-frame
mesh update is required.  A shared strand shader reads the two UV channels.
"""
from functools import lru_cache
import math
import numpy as np
from scipy.interpolate import CubicSpline, PchipInterpolator
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree

PI = math.pi
TAU = 2*PI
RAD = PI/180.
UP = np.array([0., 1., 0.])
SIDE = np.array([1., 0., 0.])
FRONT = np.array([0., 0., -1.])
# UV2.x marks the local shading model. UV2.y is an independent fibre phase.
BED, LOCK, HAIR, SHORT, METAL, COTTON = range(6)

# Hair pigment in sRGB, temple grey fraction, facial hair and headwear.
# A stable role index avoids changes when a character is built separately.
CAST = {
    "admit_clerk":   ("463027", .010, "clean", "open"),
    "admit_visitor": ("39312c", .142, "stubble", "open"),
    "admit_child":   ("35231e", .000, "clean", "open"),
    "keeper":        ("42362c", .118, "moustache", "service"),
    "traveller":     ("3b2922", .009, "clean", "knit"),
    "teacher":       ("482e24", .044, "clean", "knit"),
    "medic":         ("422f23", .020, "clean", "knit"),
    "parent":        ("36241f", .018, "clean", "knit"),
    "technician":    ("393028", .053, "stubble", "helmet"),
    "stoker":        ("40332a", .187, "beard", "fur"),
    "climber":       ("342a21", .044, "stubble", "knit"),
    "apprentice":    ("382822", .000, "clean", "knit"),
    "foreman":       ("736655", .428, "moustache", "fur"),
    "coach_farewell":("412b25", .004, "clean", "knit"),
    "coach_reader":  ("766956", .489, "moustache", "knit"),
    "coach_post":    ("49362e", .026, "clean", "knit"),
    "coach_quarry":  ("5b4d42", .327, "stubble", "fur"),
    "coach_pupil":   ("36251e", .000, "clean", "knit"),
    "coach_porter":  ("412c23", .090, "beard", "fur"),
    "registrar":     ("2d231f", .027, "clean", "service"),
    "assistant":     ("594238", .176, "clean", "knit"),
    "lodger":        ("473128", .012, "clean", "knit"),
    "turner":        ("4d3f36", .097, "stubble", "fur"),
    "coach_listener":("2d211a", .012, "clean", "fur"),
    "coach_story":   ("675547", .412, "moustache", "fur"),
    "coach_window":  ("31211f", .004, "clean", "knit"),
}
LOOSE = {"lodger","assistant","coach_window","traveller", "teacher", "medic", "parent", "apprentice",
         "coach_farewell", "coach_post", "coach_pupil"}


def unit(v):
    return v/np.maximum(1e-13, np.linalg.norm(v, axis=-1, keepdims=True))


def smooth(a,b,v):
    f = np.clip((v-a)/(b-a), 0., 1.)
    return f*f*(3-2*f)


def gauss(x,m,w):
    return np.exp(-((x-m)/w)**2)


def mix(a,b,t):
    return a+(b-a)*np.asarray(t)[...,None]


@lru_cache(maxsize=256)
def rgb(value):
    return np.array([int(value[i:i+2],16) for i in (0,2,4)],float)/255.


def directions(angle, elev):
    """Conventional azimuth from -Z towards +X, elevation from horizontal."""
    a,e = np.broadcast_arrays(np.asarray(angle)*RAD,np.asarray(elev)*RAD)
    return np.stack([np.sin(a)*np.cos(e),np.sin(e),-np.cos(a)*np.cos(e)],axis=-1)


def angles(d):
    return np.arctan2(d[...,0],-d[...,2])/RAD,np.arcsin(np.clip(d[...,1],-1.,1.))/RAD


def curve(pts,count):
    if len(pts)==count:
        return np.asarray(pts,dtype=float)
    points=np.asarray(pts,dtype=float)
    # Centripetal parameterisation prevents the edge strings of a swept lock
    # from looping over the centreline where the guide points get close.
    lengths=np.maximum(1.e-7,np.linalg.norm(np.diff(points,axis=0),axis=1))**.5
    s=np.r_[0,lengths.cumsum()]
    return CubicSpline(s,points,axis=0,bc_type="natural")(np.linspace(0,s[-1],count))


def gradient(path):
    # Stable tangents at either end of a ribbon or a tube.
    t=np.empty_like(path)
    t[1:-1]=path[2:]-path[:-2]
    t[0]=path[1]-path[0]
    t[-1]=path[-1]-path[-2]
    return unit(t)


@lru_cache(maxsize=128)
def geometry_indices(rows,cols):
    t=np.arange(rows-1,dtype=np.int32)[:,None]*cols+np.arange(cols-1,dtype=np.int32)[None,:]
    return np.stack([t,t+1,t+cols+1,t,t+cols+1,t+cols],axis=-1).reshape(-1,3)


@lru_cache(maxsize=32)
def azimuth_grid(n):
    ang=np.linspace(-180.,180.,n,endpoint=False)
    elev=np.linspace(-90.,90.,n//2+1)
    return directions(ang[None,:],elev[:,None])


class Scalp:
    """Fit a continuous radius field to the actual posed skull vertices.

    The interpolation is carried out on the unit sphere, not a cylinder.
    This keeps the crown smooth and lets the centre part cross the pole.
    """
    def __init__(self,pos,child):
        self.vertices=p=np.asarray(pos,float).reshape((-1,3))
        self.child=child
        p=p[p[:,1]>1.478]
        if len(p)<64:
            raise ValueError("A neutral head with skull, ears and brow is required")
        top=p[:,1].max()
        self.top=top
        # Head attachment landmarks, measured before the actor's body scale.
        y0=1.641 if not child else 1.645
        self.centre=np.array([0.,y0,-.030])
        self.radii=np.array([.080,.122,.103])*(1.085 if child else 1.)
        self.radii[1]=np.clip(top-y0,.092,.184)
        high=p[(p[:,1]>y0+.019)&(p[:,1]<top-.024)]
        if len(high)>32:
            self.radii[0]=np.clip(np.quantile(np.abs(high[:,0]),.986),.060,.115)
            front,back=np.quantile(high[:,2],[.008,.992])
            self.centre[2]=np.clip(.5*(front+back),-.044,-.005)
            self.radii[2]=np.clip(.5*(back-front),.078,.126)
        # A flattened helix does not become part of the cranium. Exclude the
        # outer ear first; the contour will run around it on either side.
        q=(p-self.centre)/self.radii
        lateral=np.abs(q[:,0])
        helix=(lateral>.811)&(q[:,1]<.242)&(q[:,1]>-.54)&(q[:,2]>-.211)&(q[:,2]<.366)
        neck=(q[:,1]<-.71)&(q[:,2]<.25)
        q=q[~(helix|neck)]
        scale=np.linalg.norm(q,axis=1)
        keep=(scale>.53)&(scale<1.49)
        scale=scale[keep]
        q=unit(q[keep])
        self.grid_size=n=160
        grid=azimuth_grid(n)
        probes=grid.reshape((-1,3))
        # Locally linear fit on each tangent plane. Radius discontinuities
        # from the earlobes and hairless patches cannot ripple into the part.
        dist,ix=cKDTree(q).query(probes,k=min(len(q),11))
        w=np.exp(-3.62*(dist/np.maximum(.056,dist[:,-1:]))**2)
        w/=np.maximum(1.e-12,w.sum(1,keepdims=True))
        xdir=unit(np.cross(probes,np.where(np.abs(probes[:,1:2])<.85,UP,SIDE)))
        ydir=np.cross(probes,xdir)
        nx=(q[ix]*xdir[:,None,:]).sum(-1)
        ny=(q[ix]*ydir[:,None,:]).sum(-1)
        mx=(w*nx).sum(1)
        my=(w*ny).sum(1)
        mr=(w*scale[ix]).sum(1)
        dx=nx-mx[:,None]
        dy=ny-my[:,None]
        xx=(dx*dx*w).sum(1)+.000052
        yy=(dy*dy*w).sum(1)+.000052
        xy=(dy*dx*w).sum(1)
        bx=(dx*scale[ix]*w).sum(1)
        by=(dy*scale[ix]*w).sum(1)
        det=xx*yy-xy*xy
        correction=((bx*yy-by*xy)*mx+(by*xx-bx*xy)*my)/det
        values=mr-np.clip(correction,-.046,.046)
        self.rmap=gaussian_filter(values.reshape(grid.shape[:2]),(.77,.85),mode=("nearest","wrap"))
        # A bound on interpolant error keeps individual scalp vertices below
        # the root layer. No extra radius is applied to skin near the eyes.
        err=scale-self.radius(q)
        self.pad=np.clip(np.quantile(err[(q[:,1]>.37)|(q[:,2]>.36)],.91),.004,.0095)
        mouth=self.vertices[520] if len(self.vertices)>520 else self.centre
        self.lip=mouth[1] if (abs(mouth[0])<.001 and abs(mouth[1]-1.56)<.018 and mouth[2]<-.12) else 1.561
        self.fit_face(p)

    def radius(self,dirs):
        n=self.grid_size
        a,e=angles(dirs)
        u=(a+180.)*n/360.
        v=(e+90.)*n/360.
        i=np.floor(u).astype(np.int32)%n
        j=np.clip(np.floor(v).astype(np.int32),0,n//2-1)
        k=(i+1)%n
        t=u-np.floor(u)
        w=v-j
        table=self.rmap
        return (1.-w)*((1.-t)*table[j,i]+t*table[j,k])+w*((1.-t)*table[j+1,i]+t*table[j+1,k])

    def out(self,direction):
        return unit(direction/self.radii)

    def point(self,direction,depth=0.):
        d=unit(direction)
        pos=self.centre+d*self.radii*(self.radius(d)+self.pad)[...,None]
        return pos+self.out(d)*np.asarray(depth)[...,None]

    def fit_face(self,p):
        # Sample the front envelope once for the clipped moustache, short
        # beard and isolated whiskers. The surface need not be triangulated.
        keep=(p[:,2]<-.047)&(p[:,1]<1.655)
        self.lower=p[keep]
        self.plane=None
        if len(self.lower)>1:
            shell=self.lower
            d,i=cKDTree(shell[:,:2]).query(shell[:,:2],k=min(64,len(shell)))
            outer=(shell[i,2]+1.5*d).min(axis=1)
            self.lower=shell[shell[:,2]<outer+.0012]
            self.plane=cKDTree(self.lower[:,:2])
        jaw=p[(p[:,1]<1.635)&(p[:,1]>1.495)&(p[:,2]<-.045)&(p[:,0]>.029)]
        self.cheek=jaw[:,[2,1,0]].copy()
        self.cheek[:,2]=-np.abs(self.cheek[:,2])
        self.side_plane=None
        if len(jaw)>1:
            shell=self.cheek
            d,i=cKDTree(shell[:,:2]).query(shell[:,:2],k=min(74,len(shell)))
            outer=(shell[i,2]+1.45*d).min(axis=1)
            self.cheek=shell[shell[:,2]<outer+.00083]
            self.side_plane=cKDTree(self.cheek[:,:2])
        chin=p[(np.abs(p[:,0])<.027)&(p[:,2]<-.083)]
        self.chin=float(np.clip(chin[:,1].min(),1.491,1.539)) if len(chin) else 1.518

    def face_z(self,x,y):
        if self.plane is None:
            return np.broadcast_to(-.128,np.broadcast(x,y).shape)
        return self.envelope(self.lower,self.plane,x,y)

    @staticmethod
    def envelope(shell,plane,x,y):
        xy=np.stack(np.broadcast_arrays(x,y),-1)
        d,ix=plane.query(xy.reshape(-1,2),k=min(14,len(shell)))
        w=np.exp(-3.75*(d/np.maximum(.004,d[:,-1:]))**2)
        w/=w.sum(1,keepdims=True)
        neighbors=shell[ix]
        centre=(neighbors*w[...,None]).sum(1)
        delta=neighbors-centre[:,None]
        cov=delta.transpose(0,2,1)@(delta*w[...,None])
        grad=np.linalg.solve(cov[:,:2,:2]+np.eye(2)*1.e-6,cov[:,:2,2:]).reshape((-1,2))
        out=centre[:,2]+(grad*np.clip(xy.reshape(-1,2)-centre[:,:2],-.006,.006)).sum(1)
        return out.reshape(xy.shape[:-1])


class Geometry:
    """Assemble one indexed surface. Indices use Godot's clockwise winding."""
    def __init__(self,lod,seed):
        self.data=[]
        self.total=0
        self.lod=lod
        self.rng=np.random.default_rng(17883+seed*3701)
        self.seed=seed

    def count(self,near,mid,far=0):
        return (near,mid,far)[self.lod]

    def surface(self,xyz,normal,pigment,ux,uy,kind,phase=None,gloss=1.):
        r,c=xyz.shape[:2]
        if phase is None:phase=self.rng.random()
        n=r*c
        vec=xyz.reshape(n,3)
        nor=np.broadcast_to(normal,xyz.shape).reshape(n,3)
        c4=np.empty((n,4))
        c4[:,:3]=np.broadcast_to(pigment,xyz.shape).reshape(n,3)
        c4[:,3]=np.broadcast_to(gloss,(r,c)).reshape(-1)
        uv=np.stack(np.broadcast_arrays(ux,uy,np.empty((r,c)))[:2],-1).reshape(n,2)
        uv2=np.zeros_like(uv)
        uv2[:,0]=float(kind)
        uv2[:,1]=phase
        ids=geometry_indices(r,c)
        a=(r-1)//2
        b=(c-1)//2
        cross=np.cross(xyz[a+1,b]-xyz[a,b],xyz[a,b+1]-xyz[a,b])
        if np.dot(cross,nor[a*c+b])<0:
            ids=ids[:,::-1]
        self.data.append((vec,nor,c4,uv,uv2,ids+self.total))
        self.total+=n

    def finish(self):
        pos,nor,col,uv,uv2,ix=map(np.concatenate,zip(*self.data))
        # Trim degenerate end triangles. Vertices along a tiny strand are
        # distinct even where the width is below one tenth of a millimetre.
        v=pos[ix]
        cross=np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0])
        visible=np.sum(cross*cross,axis=1)>1.e-23
        ix=ix[visible].astype(np.int32)
        col=np.clip(col,.0,1.)
        if not (np.isfinite(pos).all() and np.isfinite(nor).all() and np.isfinite(col).all() and np.isfinite(uv).all()):
            raise ValueError("Non-finite hair vertex")
        return tuple(np.ascontiguousarray(m,dtype=np.float32) for m in [pos,unit(nor),col,uv,uv2])+(ix,)

    def ribbon(self,path,up,width,rise,pigment,kind=LOCK,cols=4,gloss=.82,style="taper"):
        p=np.asarray(path)
        total=len(p)
        t=np.linspace(0.,1.,total)
        q=np.linspace(-1.,1.,cols)
        axis=gradient(p)
        up=np.broadcast_to(up,p.shape)
        width_dir=unit(np.cross(axis,up))
        top=unit(np.cross(width_dir,axis))
        # Repair an isolated tangent parallel to the radial direction.
        invalid=(width_dir*width_dir).sum(1)<.5
        if invalid.any():
            width_dir[invalid]=unit(np.cross(axis[invalid],np.where(np.abs(axis[invalid,1:2])>.85,SIDE,UP)))
            top[invalid]=np.cross(width_dir[invalid],axis[invalid])
        if style=="taper":
            envelope=(.33+.67*smooth(0.,.185,t))*(1.-.981*smooth(.46,1.,t))
        elif style=="thread":
            envelope=(.48+.52*smooth(0.,.105,t))*(1.-.93*smooth(.626,1.,t))
        elif style=="round":
            envelope=(.43+.57*smooth(0.,.21,t))*(1.-.93*smooth(.79,1.,t))
        elif style=="root":
            envelope=(.92+.08*smooth(0.,.21,t))*(1.-.915*smooth(.75,1.,t))
        else:
            envelope=np.ones(total)
        width=np.broadcast_to(width,t.shape)
        rise=np.broadcast_to(rise,t.shape)
        d=width[:,None]*envelope[:,None]*q
        h=rise[:,None]*envelope[:,None]*(1.-q*q)
        pos=p[:,None]+d[...,None]*width_dir[:,None]+h[...,None]*top[:,None]
        grad=1.76*rise[:,None]/np.maximum(width[:,None],.000012)*q
        normals=unit(top[:,None]+grad[...,None]*width_dir[:,None])
        shaft=.75+.25*smooth(.0,.2,t)+.067*smooth(.63,.92,t)
        shade=shaft[:,None]*(1.-.127*q*q)
        col=shade[...,None]*np.broadcast_to(pigment,p.shape)[:,None]
        st=np.r_[0.,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]
        self.surface(pos,normals,col,width.max()*1000.*q,st[:,None]*1000.,kind,gloss=gloss)
        return pos[:,cols//2],top,width_dir

    def tube(self,path,radius,color,kind=METAL,sides=7):
        p=np.asarray(path)
        tangent=gradient(p)
        ref=np.eye(3)[np.argmin(np.abs(tangent).max(axis=0))]
        side=unit(np.cross(tangent,ref))
        n=np.cross(side,tangent)
        a=np.linspace(0.,TAU,sides+1)
        normals=n[:,None]*np.cos(a)[None,:,None]+side[:,None]*np.sin(a)[None,:,None]
        rad=np.broadcast_to(radius,(len(p),))[:,None,None]
        xyz=p[:,None]+rad*normals
        self.surface(xyz,normals,color,a*rad.max()*1000.,np.arange(len(p))[:,None],kind)

    def oval(self,centre,extent,color,kind=BED,n=22,r=12,turn=None):
        az,el=np.meshgrid(np.linspace(-180.,180.,n+1),np.linspace(-89.8,89.8,r+1))
        v=directions(az,el)
        pos=v*extent
        normal=unit(v/extent)
        if turn is not None:
            pos=pos@turn.T
            normal=normal@turn.T
        self.surface(pos+centre,normal,color,az*max(extent)*RAD*1000.,el*max(extent)*RAD*1000.,kind)


# Guide bundles in scalp angles.  Left and right share a seam along a broken,
# off-centre part, but the front locks on the heavy side cross the forehead.
# Building the interpolant in Cartesian space lets it cross azimuth +/-180.
SEAM = [(-18,33),(-22,48),(-34,66),(-86,78),(-155,68),(-175,43)]
SWEEP = [
    [( -8,34), ( 10,30), ( 31,23), ( 50,16), ( 74,10), ( 97,11), (122,-1), (143,-20), (163,-28)],
    [(-11,49), ( 12,45), ( 34,37), ( 55,26), ( 79,18), (101,15), (124, 4), (146,-14), (164,-27)],
    [(-14,66), ( 20,61), ( 45,52), ( 65,38), ( 88,31), (108,21), (129,10), (148, -9), (165,-26)],
    [(-12,78), ( 48,73), ( 77,65), ( 91,53), (105,42), (119,30), (138,16), (154, -4), (168,-26)],
    [(163,73), (129,71), (117,65), (117,57), (122,48), (133,36), (146,20), (159, -2), (170,-25)],
    [(178,43), (171,41), (166,37), (163,31), (161,23), (162,13), (165, 3), (171,-13), (177,-26)],
]
TUCK = [
    [( 25,32), ( 33,26), ( 45,19), ( 56,14), ( 73,11), ( 97,10), (120,-3), (143,-19), (165,-27)],
    [( 31,46), ( 39,40), ( 50,32), ( 62,24), ( 81,19), (102,14), (124, 3), (146,-15), (166,-26)],
    [( 44,64), ( 57,56), ( 66,47), ( 78,36), ( 91,29), (109,21), (129, 9), (150,-11), (168,-26)],
    [( 91,74), ( 95,68), ( 95,61), ( 97,51), (103,40), (117,30), (136,14), (155, -7), (170,-26)],
    [(142,68), (131,66), (125,61), (123,54), (125,45), (134,34), (148,18), (160, -5), (173,-26)],
    [(172,42), (168,40), (165,36), (162,30), (160,22), (161,12), (166, 1), (173,-14), (178,-27)],
]
# The visitor has a rough comb-over and a shorter fall into the back.
SHORT_SWEEP = [
    [(-10,36),(  3,31),( 19,27),( 36,28),( 52,28),( 66,21),( 75,12)],
    [(-10,51),(  7,46),( 26,42),( 44,37),( 60,32),( 75,24),( 85,13)],
    [(-11,66),( 19,61),( 46,54),( 63,48),( 79,39),( 91,27),(101,17)],
    [(-10,80),( 49,77),( 80,67),( 94,56),(105,43),(112,30),(114,17)],
    [(174,73),(145,74),(126,67),(123,57),(127,44),(129,31),(132,18)],
    [(179,50),(170,48),(163,45),(157,40),(154,34),(153,26),(154,11)],
]
SHORT_TUCK = [
    [( 24,35),( 31,32),( 39,26),( 47,22),( 57,20),( 64,15),( 70,8)],
    [( 31,46),( 39,40),( 46,34),( 56,27),( 66,24),( 75,20),( 82,9)],
    [( 42,64),( 53,56),( 63,48),( 71,40),( 79,33),( 87,24),( 95,13)],
    [( 88,73),( 91,67),( 93,60),( 96,51),(101,40),(106,29),(112,15)],
    [(144,67),(137,64),(130,58),(125,51),(124,43),(126,29),(130,13)],
    [(171,46),(167,44),(163,41),(160,36),(158,30),(156,21),(155,8)],
]
# The child's hair is drawn from a near-centre part backwards to two ties.
PIGTAIL = [
    [(  2,38),( 17,33),( 37,28),( 54,21),( 72,16),( 90,15),(109, 9),(126,-3),(136,-14)],
    [(  3,55),( 22,51),( 44,43),( 60,33),( 78,26),( 94,20),(111,12),(127, 1),(136,-13)],
    [(  4,77),( 45,69),( 66,60),( 78,49),( 89,39),(102,28),(116,18),(129, 4),(136,-12)],
    [(175,71),(140,70),(119,63),(114,54),(113,42),(115,32),(122,20),(130, 6),(137,-12)],
    [(177,44),(164,44),(151,41),(142,36),(137,30),(133,22),(132,13),(134, 0),(138,-13)],
    [(177,20),(172,18),(164,15),(157,12),(151, 9),(146, 4),(143,-2),(141,-8),(138,-13)],
    [(177,-8),(172,-10),(165,-13),(159,-15),(153,-17),(147,-17),(143,-16),(141,-15),(138,-14)],
    [(177,-36),(171,-35),(166,-34),(160,-32),(155,-30),(150,-27),(146,-23),(142,-19),(138,-15)],
]


@lru_cache(maxsize=6)
def guide_field(style,side):
    if style=="admit_child":
        data=np.array(PIGTAIL,dtype=float)
        data[:,:,0]*=side
        data[:,0,0]=[3.,4.,8.,-174.,-177.,-178.,179.,178.]
        data[:,0,0]+=np.sign(data[:,0,0])*side*.46
        data[0,1:5,1]+=side*1.5
    else:
        front=style=="admit_visitor"
        roots=np.asarray(SEAM,dtype=float)
        if front:
            roots[:,1]+=[2.8,2.,.8,.3,2.,5.]
            roots[:,0]-=[2.,5.,10.,20.,6.,4.]
        paths=(SHORT_SWEEP if side>0 else SHORT_TUCK) if front else (SWEEP if side>0 else TUCK)
        data=np.array(paths,dtype=float)
        data[:,:,0]*=side
        data=np.concatenate([roots[:,None],data],axis=1)
    return CubicSpline(np.linspace(0.,1.,len(data)),directions(data[...,0],data[...,1]),axis=0,bc_type="natural")


class Groom(Geometry):
    def __init__(self,name,skull_vertices,lod):
        if name not in CAST or lod not in (0,1,2):
            raise ValueError("Unknown cast member or groom level of detail")
        super().__init__(lod,list(CAST).index(name))
        self.name=name
        self.child=name=="admit_child"
        self.father=name=="admit_visitor"
        self.clerk=name=="admit_clerk"
        self.h=Scalp(skull_vertices,self.child)
        tone,self.grey,self.beard,self.hat=CAST[name]
        self.tone=rgb(tone)
        self.open=self.hat=="open"
        self.long=self.clerk or self.child or self.name in LOOSE
        self.ashen=rgb("ae9e88") if self.grey>.15 else rgb("897968")
        # Vertical hairline in degrees, at increasing azimuth. The arch over
        # the ear leaves the actual pinna visible instead of engulfing it.
        edge=np.array([30.,31.,30.,25.,20.,14.,9.,5.,-.5,-4.,-.5,5.4,8.1,7.,1.,-13.,-25.,-33.,-38.,-41.])
        if self.father:
            edge+=[1.9,2.,4.,5.,5.,3.,0.,-1.,-.7,-2.,-.7,0.,0.,0.,0.,-.8,1.3,1.9,2.,2.]
        if self.child:
            edge+=[-3.,-2.,-2.,-2.,-2.,-1.,0.,0.,0.,0.,0.,0.,0.,0.,1.,1.,2.,2.,2.,2.]
        self.edge_curve=PchipInterpolator([0,13,23,34,43,51,57,61,65,70,76,82,91,99,105,111,121,137,157,180],edge)
        self.flow_shift=self.seed*.79+.12

    def edge(self,a):
        s=np.asarray(a)*RAD
        phase=self.flow_shift
        offset=.84*np.sin(6.*s+phase)+.39*np.cos(13.*s+phase)+.28*np.sin(27.*s-phase)+.14*np.sin(56.*s)
        if self.open:
            offset-=gauss(np.asarray(a),8.,34.)*(2.42 if self.clerk else .88)
        return self.edge_curve(np.abs(a))+offset

    def coat_depth(self,d,ang,elev):
        theta=ang*RAD
        gap=elev-self.edge(ang)
        irregular=.54*np.sin(8.*theta+.08*elev)+.35*np.cos(13.*theta-.17*elev+self.flow_shift)
        irregular*=1.-smooth(65.,88.,elev)
        if self.open:
            front=gauss(ang,3.,54.)
            weight=gauss(elev,45.,32.)*front
            amount=(3.7 if self.father else 6.8)+irregular
            amount+=weight*(5.7 if self.father else 3.8)
            amount+=smooth(16.,60.,elev)*(2.1 if self.father else 2.7)
            if self.child:
                amount+=gauss(elev,5.,27.)*gauss(np.abs(ang),135.,27.)*5.8
            # A muted shadow where the parted roots touch, widening slightly
            # at the forehead and progressively closing behind the crown.
            if self.child:
                x0=.037*(-d[...,2])
                groove=gauss(d[...,0],x0,.024)*smooth(4.,38.,elev)
            else:
                x0=-.179+.112*d[...,2]-.027*d[...,1]
                if self.father:x0-=.054
                groove=gauss(d[...,0],x0,.040)*smooth(31.,40.,elev)
            amount-=groove*(amount-(4.9 if self.child else 1.9))
        else:
            amount=3.25+irregular*.64+.9*gauss(np.abs(ang),132.,41.)
            if self.hat=="fur":amount*=.74
        root=smooth(-.2,8.1 if self.open else 6.5,gap)
        return (-.91+(amount+.91)*root)*.001

    def bed(self):
        n=self.count(112,60,24) if self.open else self.count(80,44,18)
        r=self.count(20,11,7) if self.open else self.count(9,6,4)
        if self.hat=="fur":n,r=self.count(54,32,18),self.count(7,5,4)
        # Only a horseshoe of hair is needed under headwear. Extending it
        # across the forehead leaves a distracting sliver under the brim.
        az=np.linspace(-180.,180.,n+1) if self.open else (np.linspace(40.,320.,n+1)+180.)%360.-180.
        low=self.edge(az)
        if self.open:high=89.95
        else:
            cover={"service":33., "helmet":23., "fur":23., "knit":17.}[self.hat]
            high=low+np.maximum(.16,cover+9.*gauss(az,0.,65.)-low)*smooth(39.,53.,np.abs(az))
        lines=np.linspace(0.,1.,r+1)[:,None]**1.19
        el=low+(high-low)*lines
        a,e=np.broadcast_arrays(az,el)
        d=directions(a,e)
        h=self.coat_depth(d,a,e)
        p=self.h.point(d,h)
        n0=self.h.out(d)
        normal=unit(np.cross(np.gradient(p,axis=0),np.gradient(p,axis=1)))
        flip=(normal*n0).sum(-1,keepdims=True)<0
        normal=unit(np.where(flip,-normal,normal)*.43+n0*.57)
        root=smooth(-.6,7.,e-low)
        shade=(.76+.058*np.cos(17.*a*RAD+e*.1)*(1.-smooth(42.,85.,e))+.084*root)
        fade=(1.-root)[...,None]
        shade=shade[...,None]*self.tone*(1.-.19*fade)+rgb("815846")*.19*fade
        self.surface(p,normal,shade,(a+180.)*1.36,e*1.95,BED,gloss=.34)

    def colour(self,grey=0.,light=1.):
        # Temperature changes gently between locks. Only a few isolated
        # filaments become fully silver, never the entire supporting lock.
        k=self.rng.uniform(-.044,.044)
        base=self.tone*np.array([1.+k,1.,1.-k])
        return mix(base,self.ashen,grey)*light

    def clump(self,path,out,width,rise,color,cols=5,threads=3,style="round",kind=LOCK,grey=0.,loose=1.,gloss=.86):
        center,n,b=self.ribbon(path,out,width,rise,color,kind,cols,gloss,style)
        if not threads:return
        rand=self.rng.uniform
        t=np.linspace(0.,1.,len(path))
        s=np.sin(PI*t)
        width=np.broadcast_to(width,t.shape)
        rise=np.broadcast_to(rise,t.shape)
        for j in range(threads):
            # Each hair traces a slightly different route. A few hairs start
            # or end earlier, and some lift away from the silhouette.
            offset=rand(-.97,.97)
            wave=rand(0.,TAU)
            amount=(.56 if j==0 else 1.)*loose
            drift=s*np.sin(t*rand(4.,9.)+wave)*rand(.1,.52)*amount
            lift=(-.48*offset**2)*rise+rand(.00024,.00098)*amount+s*(.00038+rand(.00023,.00285)*amount)
            lift+=np.sin(t*rand(3.,11.)+wave)*rand(.0001,.00087)*s*amount
            track=center+(width*(offset*(.66+.34*s)+drift))[:,None]*b+lift[:,None]*n
            greyhair=self.rng.random()<grey
            pigment=self.colour(rand(.41,.76),rand(.75,.9)) if greyhair else color*rand(.86,1.26)
            w=rand(.00013,.00039) if j else min(rand(.00041,.00101),np.max(width)*.35)
            sub=1 if len(t)<12 or j==0 else 2
            start=int(rand(0.,.18)*len(t))
            end=max(start+4,int(rand(.73,1.09)*len(t)))
            section=slice(start,end,sub)
            self.ribbon(track[section],n[section],w,.08*w,pigment,HAIR,2,.67 if greyhair else .76,"thread")

    def lock(self,d,depth,width,rise,color,**kwargs):
        d=unit(d)
        return self.clump(self.h.point(d,depth),self.h.out(d),width,rise,color,**kwargs)

    def crown(self):
        rand=self.rng.uniform
        count=self.count(23 if self.father else 28 if self.child else 22,14 if self.child else 12)
        loose=self.count(12,3)
        for side in (-1.,1.):
            field=guide_field(self.name,side)
            for i in range(count+loose):
                small=i>=count
                u=rand(-.018,1.018) if small else (i+rand(-.24,.24))/(count-1)
                steps=self.count(21 if self.father else 25,12)
                if self.child and u>.6:steps=max(8,int(steps*(1.-.36*u)))
                t=np.linspace(0.,1.,steps)
                envelope=np.sin(PI*t)
                phase=rand(0.,TAU)
                # A lock turns out from the part, then dips and rises once
                # on the way to the ear. Varying the bend avoids parallel
                # ridges even on the broad side of the part.
                d=unit(curve(field(u),steps))
                across=unit(np.cross(gradient(d),d))
                fan=(np.sin(t*rand(5.,9.)+phase)*rand(.010,.040)+rand(-.018,.018))*envelope
                d=unit(d+fan[:,None]*across)
                a,e=angles(d)
                base=self.coat_depth(d,a,e)
                swell=rand(.00082,.00293)+.00097*np.cos(11.*t+phase)*envelope
                swell+=gauss(u,.08,.23)*gauss(t,.24 if self.father else .22,.24)*(.009 if side>0 else .005)
                if self.child:
                    swell+=.0019*gauss(t,.52,.31)
                if self.clerk:
                    swell+=smooth(.56,.94,t)*.005
                profile=smooth(-.01,.10,t)
                depth=base+profile*swell-.0016*(1.-profile)
                if self.father:
                    depth-=smooth(.77,1.,t)*.0011
                if self.child:
                    tie=self.tie(side)
                    path=self.h.point(d,depth)
                    # Pull all the broad locks into the actual ribbon knot.
                    # The interpolation starts late enough to clear the ears.
                    path=mix(path,tie,smooth(.70,1.,t))
                else:path=self.h.point(d,depth)
                width=rand(.0074,.0125)*(1. if self.lod==0 else 1.36)
                rise=rand(.00155,.00328)
                if self.father:width*=.93
                if self.child:
                    width*=1.37 if u<.61 else 1.16
                    rise*=.8
                taper=(.67+.33*smooth(0.,.28,t))*(1.-.48*smooth(.61,.98,t))
                if self.child:taper=1.03-.66*smooth(.19,.98,t)
                density=.39 if small else .14
                color=self.colour(rand(.0,self.grey*density),rand(.89,1.08))
                if small:
                    path+=self.h.out(d)*rand(.00156,.0036)
                    width=rand(.00145,.0039)
                    rise=rand(.00044,.00124)
                self.clump(path,self.h.out(d),width*taper,rise,color,
                           cols=self.count(3 if small else 5,3),
                           threads=self.count(2 if small else 4 if self.child else 5,0),
                           style="root" if self.child else "round",
                           grey=self.grey*.31,loose=1.25 if small else 1.)
        if self.child:self.fringe()
        else:
            self.front_waves()
            self.cowlick()

    def front_waves(self):
        rand=self.rng.uniform
        # Loose tufts sit forward of the main contour and turn into the
        # side part. The visitor's loose forelock falls further onto the brow.
        fronts=(
            [(-21,36),(-17,37),(-8,34),(  3,30),( 17,27),( 35,25),( 52,23),( 66,21)],
            [(-16,36),(-11,35),( 0,30),( 13,26),( 29,23),( 46,23),( 62,19),( 72,13)],
            [(-22,36),(-27,34),(-34,29),(-42,24),(-51,21),(-63,19),(-70,14),(-77,10)],
            [(-10,34),( -5,32),( 2,28),( 11,25),( 17,23),( 27,22),( 32,23),( 39,26)],
        ) if self.father else (
            [(-20,33),(-14,34),(-3,29),( 13,24),( 29,21),( 46,19),( 61,16),( 79,10)],
            [(-18,33),(-10,31),( 7,27),( 20,23),( 34,21),( 52,17),( 68,13),( 89,11)],
            [(-22,33),(-27,31),(-35,25),(-44,21),(-54,17),(-64,14),(-75,13),(-89,11)],
            [(-16,34),(-12,31),(-6,28),(  1,25),( 12,22),( 24,21),( 33,22),( 38,25)],
        )
        for j,p in enumerate(fronts):
            for k in range(self.count(5,1)):
                n=self.count(19,9)
                t=np.linspace(0.,1.,n)
                aft=curve(p,n)
                a,e=aft.T
                s=np.sin(PI*t)
                e=e+rand(-2.,1.3)+rand(-1.8,2.3)*s+.67*np.sin(9.*t+rand(0.,TAU))
                a=a+rand(-2.,2.6)+rand(-2.,2.)*s
                d=directions(a,e)
                big=k==0 and j<3
                if j==3 and not k:big=False
                h=(.0045+gauss(t,.31,.27)*(.0052 if self.father else .005))*smooth(-.04,.15,t)
                h+=s*rand(.00014,.0029)
                h-=.002*smooth(.72,1.,t)
                w=rand(.0021,.0049) if big else rand(.00019,.00078)
                self.lock(d,h,w,w*.23,self.colour(rand(.0,self.grey*.3),rand(.94,1.17)),
                          cols=self.count(5 if big else 2,3),threads=self.count(6 if big else 1,0),
                          kind=LOCK if big else HAIR,loose=1.12,style="round")
        if self.lod:return
        # Thin strands that have come loose at the brow; the visitor has
        # a shorter broken quiff while the clerk has a sweeping return.
        if self.father:
            guides=(
                [(-19,36),(-12,32),(-5,26),(1,23),(7,22),(14,23)],
                [(-16,34),(-8,28),(-2,25),(8,23),(18,25),(23,28)],
                [(32,34),(39,29),(44,25),(48,20),(53,18),(59,19)],
            )
        else:
            guides=(
                [(-19,34),(-12,30),(-4,26),(9,22),(24,20),(38,22)],
                [(9,28),(21,23),(34,18),(44,14),(56,13),(65,15)],
                [(-26,29),(-34,24),(-43,19),(-51,13),(-55,10),(-58,7)],
            )
        for guide in guides:
            for i in range(4):
                t=np.linspace(.0,1.,15)
                a,e=curve(guide,len(t)).T
                e+=rand(-1.74,.73)*np.sin(PI*t)+.42*np.cos(9.*t+rand(.0,TAU))
                d=directions(a+rand(-1.,1.),e)
                depth=.0026+.0084*np.sin(t*PI)*rand(.67,.97)
                self.lock(d,depth,.00055 if not i else rand(.00010,.00026),.00008,
                          self.colour(light=rand(.95,1.19)),cols=2,threads=0,kind=HAIR)

    def cowlick(self):
        rand=self.rng.uniform
        count=self.count(21,6)
        for j in range(count):
            f=(j+rand(-.26,.26))/(count-1)
            n=self.count(15,7)
            t=np.linspace(0.,1.,n)
            start=182.+rand(-7.,8.)
            end=153.+52.*f+rand(-2.8,2.8)
            a=start+(end-start)*t-6.*np.sin(PI*t)
            a=(a+180.)%360.-180.
            y0=47.+rand(-5.,6.)
            y1=rand(-14.,9.) if self.father else rand(-23.,-14.)
            e=y0+(y1-y0)*t
            d=directions(a,e)
            base=self.coat_depth(d,a,e)
            depth=base-.002+.004* smooth(.0,.25,t)+rand(-.0007,.0011)
            w=rand(.0038,.0068)*(1.51 if self.lod else 1.)
            self.lock(d,depth,w,w*.38,self.colour(rand(.0,self.grey*.29),rand(.94,1.09)),
                      cols=self.count(4,3),threads=self.count(2,0),loose=.96)
        if self.lod or not self.father:return
        # A small uneven break in the short combed top, strongest just to
        # one side of the part. Keep the lifted silhouette below 5 mm.
        for j in range(26):
            side=-1. if j%4==0 else 1.
            d=unit(curve(guide_field(self.name,side)(rand(.03,.62)),18))[:12]
            t=np.linspace(0.,1.,len(d))
            a,e=angles(d)
            lift=.0038+.0047*np.sin(t*PI)+rand(.0001,.0031)*t
            depth=self.coat_depth(d,a,e)+lift*smooth(.0,.31,t)
            w=rand(.00039,.00247)
            self.lock(d,depth,w,w*.32,self.colour(rand(0.,self.grey*.43),rand(.96,1.22)),
                      cols=3,threads=2,loose=1.4,style="taper")

    def fringe(self):
        rand=self.rng.uniform
        for level,count in enumerate((self.count(22,12),self.count(25,4))):
            for i in range(count):
                f=(i+rand(-.27,.27))/max(1,count-1)
                n=self.count(18,10)
                t=np.linspace(0.,1.,n)
                tip=-58.+f*115.
                sweep=6.8+3.8*np.sin(3.*f)+rand(-3.,3.2)
                root=-5.+.49*tip
                end=(13.7 if not level else 11.5)+2.0*np.cos(3.45*PI*f+.4)+rand(-1.75,1.75)
                end-=14.*smooth(36.,61.,abs(tip))
                end+=gauss(tip,-27.,10.)*6.2
                a=root+(tip-root)*smooth(-.03,1.12,t)-sweep*np.sin(PI*t)
                start=58.+rand(-4.,4.)
                e=start+(end-start)*t
                e+=1.47*np.sin(4.*t+rand(.0,TAU))
                d=directions(a,e)
                r=self.coat_depth(d,a,e)
                h=np.maximum(r+.001, .0072)+gauss(t,.62,.25)*.0047
                h+=rand(.00016,.00216)+.0012*level
                h-=.0021*smooth(.69,1.,t)
                h*=smooth(-.11,.27,t)
                w=rand(.0107,.0141)*(1.31 if self.lod else 1.)
                if level:w=rand(.00085,.00356)
                color=self.colour(light=rand(.91,1.18))
                self.lock(d,h,w,w*.26,color,cols=self.count(5 if level==0 else 3,3),
                          threads=self.count(4 if level==0 else 2,0),style="taper",loose=.88)

    def temples(self):
        rand=self.rng.uniform
        # Short, distinct temple fans and thin sideburns run down in front
        # of each ear. Under a cap most of the upper fan sits in the band.
        for side in (-1.,1.):
            covered=self.hat=="fur"
            length=self.count(13 if self.open else 5 if covered else 9,4 if covered else 6)
            for j in range(length):
                u=(j+rand(-.28,.28))/(length-1)
                a0=side*(50.+23.*u+rand(0.,3.))
                a1=side*(65.2+11.3*u+rand(-1.4,1.8))
                upper=(17. if self.open else 21. if self.hat=="service" else 12.)+rand(.0,7.)
                lower=(-7.4 if self.long else -12.3)+13.8*(u-.55)**2+rand(-2.4,2.1)
                lower+=7.*smooth(.81,1.,u)
                steps=self.count(9 if covered else 13,7 if covered else 8)
                t=np.linspace(0.,1.,steps)
                a=a0+(a1-a0)*t+side*rand(-3.,3.)*np.sin(PI*t)
                e=upper+(lower-upper)*t
                d=directions(a,e)
                base=self.coat_depth(d,a,e)
                depth=np.maximum(.00034,base+.00016)
                depth+=rand(.00044,.00139)*np.sin(PI*t)
                depth-=.00192*smooth(.62,1.,t)
                w=rand(.0024,.00387)*(1.29 if self.lod else 1.)
                grey=self.grey*rand(.0,.52)
                self.lock(d,depth,w,w*.31,self.colour(grey,rand(.89,1.1)),
                          cols=self.count(4,3),threads=self.count(4 if self.open else 2,0),
                          grey=self.grey*1.42,loose=.53,style="taper")
            if self.long:self.tendrils(side)
            # A second fan follows the mastoid from under the ear towards
            # the neck. Do not widen the actual helix with scalp samples.
            count=self.count(19 if self.open else 9 if covered else 11,9 if self.open else 6)
            for j in range(count):
                u=(j+rand(-.31,.31))/(count-1)
                end=110.+69.*u
                start=max(100.,end-(1.-u)*rand(5.,12.)+rand(-4.,3.))
                elev=self.edge(end)+rand(-6.2,2.1)
                high=rand(18.,35.) if self.open else rand(7.,13.)+(14. if self.hat=="service" else .0)
                if self.child and u>.55:high=-.1
                t=np.linspace(0.,1.,self.count(9 if covered else 13,7))
                a=side*(start+(end-start)*t+np.sin(PI*t)*rand(-4.,3.))
                e=high+(elev-high)*t
                d=directions(a,e)
                dep=self.coat_depth(d,a,e)+rand(.00012,.00235)+.0012*np.sin(PI*t)
                dep-=.00075*smooth(.73,.98,t)
                if self.hat=="fur":dep*=.69
                w=rand(.004,.009)*(1.42 if self.lod else 1.)
                self.lock(d,dep,w,w*.26,self.colour(rand(.0,self.grey*.45),rand(.83,1.05)),
                          cols=self.count(4,3),threads=self.count(2 if self.open else 1,0),
                          grey=self.grey*.79,loose=.64,style="taper")

    def tendrils(self,side):
        rand=self.rng.uniform
        n=self.count(21,10)
        t=np.linspace(0.,1.,n)
        scale=.72 if self.child else 1.
        if not self.open:scale*=.95 if self.seed%3 else .76
        for j in range(self.count(7 if self.open else 5,2)):
            large=j<2
            top=22. if self.open else 15.
            drop=(22.+5.*np.cos(self.flow_shift+side*1.7))*scale
            bottom=-drop+rand(-6.,4.)+j*.6
            wave=np.sin(t*7.+side*.52+rand(-.7,.75))
            a1=rand(56.,62.)
            splay=rand(3.3,7.2)
            a=side*(a1+(62.5-a1)*t+splay*wave*t+rand(-2.9,3.8))
            e=top+(bottom-top)*t
            d=directions(a,e)
            # Let the lower curl leave the cheek instead of following the
            # narrowing jaw. The upper part disappears beneath the hair.
            depth=.0051+.0036*np.sin(t*5.4+rand(-.84,.24))+.0037*t+rand(-.0007,.0027)
            depth*=smooth(-.01,.22,t)
            path=self.h.point(d,depth)
            path[:,0]+=side*.004*t*t
            width=rand(.00162,.00367) if large else rand(.00019,.00071)
            self.clump(path,self.h.out(d),width,width*.31,self.colour(light=rand(.89,1.18)),
                       kind=LOCK if large else HAIR,cols=self.count(4 if large else 2,3),
                       threads=self.count(5 if large else 0,0),loose=.88,style="taper")

    def flyaways(self):
        if self.lod:return
        rand=self.rng.uniform
        count=123 if self.open else 17 if self.hat=="fur" else 31
        for i in range(count):
            around=i%5==0
            side=-1. if i%2 else 1.
            if around:start=rand(119.,177.)
            elif self.open:start=rand(1.,77.)
            else:start=rand(51.,76.)
            start*=side
            y0=self.edge(start)+rand(-3.2,3.1)
            direction=side
            if self.open and -18.<start<.0:direction=1.
            if around or abs(start)>60.:
                fall=rand(-9.,3.)
            else:fall=rand(2.7,12.1)
            n=10
            t=np.linspace(0.,1.,n)
            a=start+direction*rand(3.,15.)*t
            e=y0+fall*t+rand(-1.6,2.1)*np.sin(PI*t)
            d=directions(a,e)
            dep=self.coat_depth(d,a,e)
            dep=np.maximum(.0001,dep)*smooth(.0,.73,t)+np.sin(PI*t)*rand(.0009,.0049)
            dep-=.00135*(1.-smooth(0.,.23,t))
            dep+=t*rand(-.0013,.0021)
            p=self.h.point(d,dep)
            self.ribbon(p,self.h.out(d),rand(.000094,.000262),.00001,
                        self.colour(rand(.0,self.grey*.43),rand(.9,1.21)),HAIR,2,.67,"thread")

    def chignon(self):
        rand=self.rng.uniform
        pivot=self.h.point(directions(175.,-20.),.020)
        pivot[1]=1.601
        extent=np.array([.047,.041,.039])
        self.oval(pivot,extent,self.tone*.74,n=self.count(22,12,9),r=self.count(12,8,5))
        if self.lod==2:return
        # A wide twisted loop and a smaller tucked return: their oblique
        # crossing gives the knot volume from both rear three-quarter views.
        for layer,count in enumerate((self.count(22,10),self.count(11,4))):
            for j in range(count):
                u=(j+rand(-.31,.31))/max(1,count-1)
                steps=self.count(23,11)
                t=np.linspace(0.,1.,steps)
                phi=(-.63+1.46*u+(.96+.05*layer)*t+layer*.86)*PI
                r=1.28-1.16*t
                if layer:r=1.42-1.15*t**.87
                z=np.cos(r)
                theta=phi+.48*np.sin(PI*t)+.39*np.sin(TAU*u)*t
                d=unit(np.stack([np.sin(r)*np.cos(theta),np.sin(r)*np.sin(theta),z-.96*(1.-t)**5],-1))
                n=unit(d/extent)
                p=pivot+d*extent+n*(.001+rand(.0002,.0025)*np.sin(PI*t)+layer*.0016)[:,None]
                width=rand(.0051,.0091)*(1.51 if self.lod else 1.)
                self.clump(p,n,width,width*.31,self.colour(light=rand(.87,1.09)),
                           cols=self.count(4,3),threads=self.count(2,0),style="round",loose=.72)
        # Worn double prong in the knot, visible from the back only.
        brass=rgb("9b7748")
        for sign in (-1.,1.):
            points=np.array([[-.033,.017,.012],[-.024,.017,.033],[-.012,.012,.042],
                             [.004,.008,.044],[.020,.002,.038],[.028,-.004,.017]])
            points[:,1]+=sign*.0016
            self.tube(pivot+curve(points,self.count(16,9)),.00064,brass,sides=self.count(6,4))
        self.oval(pivot+[-.022,.018,.034],[.0033,.0025,.0022],brass,METAL,n=self.count(10,7),r=self.count(6,4))

    def tie(self,side):
        return self.h.point(directions(side*137.,-12.5),.022)

    def tails(self):
        rand=self.rng.uniform
        cloth=rgb("8a392d")
        for side in (-1.,1.):
            root=self.tie(side)
            pts=np.array([[0.,.004,-.006],[.006,-.001,.004],[.012,-.011,.010],
                          [.015,-.024,.012],[.013,-.043,.011],[.006,-.058,.010],
                          [.003,-.067,.015],[.006,-.073,.020]])
            pts[:,0]*=side
            pts[:,1]*=1. if side>0 else .91
            n=self.count(17,10,6)
            track=curve(pts,n)+root
            t=np.linspace(0.,1.,n)
            tangent=gradient(track)
            x=unit(np.cross(tangent,FRONT))
            z=np.cross(x,tangent)
            radius=.011+.0082*np.sin(PI*t)-.0098*t**3
            self.tube(track,radius,self.tone*.79,BED,sides=self.count(12,8,5))
            count=self.count(16,7)
            for j in range(count):
                theta=TAU*(j+rand(-.32,.32))/count+side*(t+rand(-.57,.57)*t)
                normal=x*np.cos(theta)[:,None]+z*np.sin(theta)[:,None]
                p=track+normal*(radius+rand(-.0006,.0024))[:,None]
                p[:,1]+=rand(-.0076,.013)*t**3
                width=rand(.0045,.0078)*(1.36 if self.lod else 1.)
                self.clump(p,normal,width,width*.33,self.colour(light=rand(.88,1.16)),
                           cols=self.count(4,3),threads=self.count(3,0),loose=.83,style="taper")
            pivot=track[1] if self.lod==2 else track[self.count(3,2)]
            axis=unit(np.array([side*.67,-.48,.63]))
            perp=unit(np.cross(axis,UP))
            h=np.cross(perp,axis)
            wid=self.count(17,11,7)
            loop=np.linspace(0.,TAU,wid)
            circ=perp*np.cos(loop)[:,None]+h*np.sin(loop)[:,None]
            self.tube(pivot+.0152*circ,.0039,cloth,COTTON,self.count(6,5,3))
            if self.lod==2:continue
            # A short cloth knot with two small folded loops and narrow tails.
            knot=pivot+side*.014*SIDE+.007*UP+.006*(-FRONT)
            self.oval(knot,[.006,.005,.0056],cloth*1.14,COTTON,n=self.count(10,6),r=self.count(6,4))
            for sign in (-1.,1.):
                t=np.linspace(.0,1.,self.count(15,8))
                p=knot+np.sin(PI*t)[:,None]*(.004*side*SIDE+sign*.014*perp+.006*UP)+(.004*np.sin(TAU*t))[:,None]*UP
                self.ribbon(p,axis,.00356,.0009,cloth*1.08,COTTON,3,.31,"flat")
                tail=np.array([[0.,0.,0.],[side*.004,-.006,sign*.005],[side*.009,-.016,sign*.009],[side*.007,-.022,sign*.012]])
                self.ribbon(knot+curve(tail,self.count(8,4)),axis,.00342,.00048,cloth*1.04,COTTON,3,.32,"flat")

    def ornaments(self):
        if self.lod==2:return
        # Seat the pins on the finished locks. A pin placed a constant
        # distance from the skull tends to disappear in the fringe.
        locks=np.concatenate([group[0] for group in self.data if group[4][0,0]==LOCK])

        def attach(az,el):
            d=directions(az,el)
            normal=self.h.out(d)
            surface=self.h.point(d)
            delta=locks-surface
            heights=(delta*normal).sum(-1)
            local=heights[(np.sum(delta**2,-1)-heights**2)<.0092**2]
            dist=np.clip(np.quantile(local,.94),.004,.023) if len(local) else .011
            return surface+normal*dist,normal

        if self.clerk:
            brass=rgb("ac884f")
            for i in range(2):
                t=np.linspace(0.,1.,8)
                rail=[]
                for f in t:
                    p,n=attach(-39.5-21.9*f,20.+4.*f+i*2.25)
                    rail.append(p+n*(.00136-.0037*(2.*f-1.)**4))
                pts=np.array(rail)
                pts[1:-1]=.25*(pts[:-2]+2.*pts[1:-1]+pts[2:])
                self.tube(curve(pts,self.count(17,10)),.00099,brass,METAL,self.count(7,4))
            for side in (-1.,1.):
                n=unit(SIDE*side+.47*FRONT)
                base=np.array([side*.0743,1.5972,-.0361])
                self.oval(base,[.00365,.00394,.00378],brass,METAL,self.count(12,7),self.count(7,4))
                self.oval(base+n*.00252,[.00312,.00312,.00312],rgb("c8b698"),COTTON,
                          self.count(12,7),self.count(7,4))
            return

        # The red bow on the child's hair belongs to the original costume.
        # Keep a folded hem, two soft loops and a worn gilt centre.
        pivot,n=attach(49.,17.6)
        x=unit(np.cross(n,UP))
        y=unit(np.cross(x,n))
        w=unit(x*.8+y*.6)
        v=unit(y*.8-x*.6)
        pivot+=n*.0021
        linen=rgb("b3402e")
        for sign in (-1.,1.):
            t=np.linspace(.0,1.,self.count(17,9))[:,None]
            s=np.linspace(-1.,1.,self.count(7,4))[None,:]
            bend=np.sin(PI*t)
            outward=sign*(.0155*bend+.002*s**2*bend**2)
            height=(.0024+.0063*bend)*s+sign*.002*bend
            crease=.00072*np.cos(2.*PI*s+3.*t)
            lift=.0043*np.sin(TAU*t)+.0018+crease
            p=pivot+outward[...,None]*w+height[...,None]*v+lift[...,None]*n
            normals=unit(np.cross(np.gradient(p,axis=0),np.gradient(p,axis=1)))
            color=linen*(.88+.13*bend-.15*s**2+crease*95.)[...,None]
            self.surface(p,normals,color,s*9.,t*35.,COTTON,gloss=.31)
            if not self.lod:
                for ix in (0,-1):
                    self.tube(p[:,ix],.00039,rgb("d16a46"),COTTON,4)
        self.oval(pivot+n*.004,[.004,.004,.004],rgb("bd8b4c"),METAL,
                  self.count(12,7),self.count(7,4))

    def facial(self,x,y,depth,chin=False):
        x,y=np.broadcast_arrays(x,y)
        lookup=y
        if chin:
            limit=self.h.lip-.037+.068*(np.abs(x)/.068)**2.84
            lookup=np.maximum(y,limit)
        z=self.h.face_z(x,lookup)
        # Bend the lower edge under the jaw instead of wrapping a whisker
        # back up onto the neck or sampling the open inside of the mouth.
        if chin:z=z+np.maximum(.0,lookup-y)*.44
        p=np.stack([x,y,z],-1)
        n=unit(np.stack([x/.066,np.minimum(0.,(y-self.h.lip+.026)/.051),-np.ones_like(x)],-1))
        return p+n*np.asarray(depth)[...,None],n

    def lip_arc(self,side,u,t):
        w=.023 if self.name=="keeper" else .027
        x=side*(.00021+w*u+t*(.00015+.0094*u**.7))
        root=.0208-.0108*u**1.4
        end=.0056-.0101*u**1.8
        if self.beard=="beard":end-=.0018+.0042*u
        if self.name=="coach_reader":end-=.0036*u
        if self.name=="foreman":end+=.003*u**2
        y=self.h.lip+root*(1.-t)+end*t+.00047*side*np.sin(u*PI)
        return x,y

    def moustache(self):
        rand=self.rng.uniform
        for side in (-1.,1.):
            u,t=np.meshgrid(np.linspace(0.,1.,self.count(15,9,6)),np.linspace(0.,1.,self.count(6,4,3)))
            x,y=self.lip_arc(side,u,t)
            depth=-.00065+.00373*np.sin(PI*t)+t*.00096
            p,n=self.facial(x,y,depth)
            self.surface(p,n,self.tone*.80,u*25.,t*15.,SHORT,gloss=.45)
            count=self.count(19,8)
            for j in range(count):
                u=(j+rand(.05,.95))/count
                t=np.linspace(.0,rand(.94,1.17),self.count(8,5))
                k=np.clip(u+rand(-.047,.047)*np.sin(t*PI)+.025*(t-.5),.0001,1.02)
                x,y=self.lip_arc(side,k,t)
                y+=rand(-.00126,.0018)
                depth=.00017+.00365*np.sin(PI*t*.88)+t*rand(.00059,.00198)
                p,n=self.facial(x,y,depth)
                # The end wisps follow gravity over the lip instead of
                # following the small indent between the lips.
                p[:,2]=np.minimum(p[:,2],np.minimum.accumulate(p[:,2])+.00363)
                w=rand(.00104,.00219)*(1.39 if self.lod else 1.)
                col=self.colour(rand(.0,self.grey*.63),rand(.91,1.13))
                self.clump(p,n,w,w*.31,col,cols=3,threads=self.count(3,0),style="taper",
                           kind=SHORT,grey=self.grey*1.18,loose=.36,gloss=.61)
            if self.lod:continue
            for j in range(18):
                u=rand(.03,.96)
                t=np.linspace(rand(.11,.67),rand(1.02,1.21),6)
                x,y=self.lip_arc(side,u,t)
                x+=side*(t*t)*rand(.0008,.00339)
                y-=rand(.00019,.00137)
                p,n=self.facial(x,y,.00272+.00261*np.sin(PI*t*.86))
                p[:,2]=np.minimum(p[:,2],np.minimum.accumulate(p[:,2])+.0028)
                self.ribbon(p,n,rand(.000125,.000283),.00003,self.colour(rand(.02,.18),rand(.86,1.1)),
                            SHORT,2,.44,"thread")

    def beard_line(self,u,t):
        v=np.abs(u)
        x=u*(.0672-.0073*t)
        h=self.h.lip
        # Exposed lip below the moustache and a shallow natural notch at
        # the soul patch. The outer line grows up towards the sideburns.
        top=h-.0178+.008*gauss(v,.0,.14)-.0035*gauss(v,.19,.14)
        top+=.027*smooth(.24,.62,v)+.028*smooth(.61,1.01,v)
        low=h-(.061 if self.name=="stoker" else .054)+.071*v**2.11
        y=top*(1.-t)+low*t
        return x,y

    def beard_surface(self,u,t,depth,offset=0.):
        # Just under the cheekbone the front projection of the face turns
        # vertical. Continue in the side projection from cheek to sideburn,
        # leaving space behind the jaw and beneath the earlobe.
        v=np.abs(u)
        scale=1.39
        x=u*scale*(.0672-.0073*t)
        high=self.h.lip-.0178+.008*gauss(v,.0,.103)-.0035*gauss(v,.139,.104)
        high+=.027*smooth(.16,.45,v)+.049*smooth(.46,1.01,v)
        high-=.0063*gauss(v,.77,.12)
        high+=.0107*smooth(.76,.95,v)
        low=self.h.lip-(.061 if self.name=="stoker" else .054)
        low+=.053*v**1.91
        y=high*(1.-t)+low*t+offset
        depth=depth*(1.-.61*smooth(.28,.83,v))*(1.-.53*smooth(.92,1.,v))
        front,fn=self.facial(x,y,depth,True)
        if self.h.side_plane is None:return front,fn
        back_z=-.119+.064*np.clip((v-.573)/.43,.0,1.)+.007*t
        side_x=-self.h.envelope(self.h.cheek,self.h.side_plane,back_z,y)
        side=np.sign(u)
        side_norm=unit(np.stack([side,np.minimum(.0,(y-self.h.lip)/.052),np.minimum(.0,(back_z+.064)/.067)],-1))
        profile=np.stack([side*side_x,y,back_z],-1)+side_norm*depth[...,None]
        f=smooth(.556,.703,v)
        p=mix(front,profile,f)
        normal=unit(mix(fn,side_norm,f))
        # The last centimetres of hair turn under the chin. Smooth the
        # contour through the angle of the mandible, avoiding a flat shelf.
        end_z=-.107+.058*v**1.66
        end_x=side*(.0536*v**.89+.0032*gauss(v,.37,.29)*v)
        end=np.stack([end_x,y,end_z],-1)+normal*(.53*depth[...,None])
        turn=smooth(.59-.18*smooth(.38,.68,v),.997,t)
        p=mix(p,end,turn)
        # A wide jaw and a short beard can cross when these two profiles
        # interpolate. Keep the lower sides outside the actual mandible.
        edge=-self.h.envelope(self.h.cheek,self.h.side_plane,p[...,2],p[...,1])
        margin=.0013+.72*depth
        push=np.maximum(0.,edge+margin-np.abs(p[...,0]))
        p[...,0]+=side*push*smooth(.365,.58,v)*smooth(.23,.56,t)
        normal=unit(normal-UP*(turn*.62)[...,None])
        return p,normal

    def whiskers(self):
        rand=self.rng.uniform
        if self.beard=="beard":
            u,t=np.meshgrid(np.linspace(-1.,1.,self.count(54,25,13)),np.linspace(.0,1.,self.count(10,6,4)))
            p,n=self.beard_surface(u,t,-.00079+.0079*smooth(.0,.33,t))
            self.surface(p,n,self.tone*.77,u*111.,t*47.,SHORT,gloss=.48)
            count=self.count(68,24)
            for j in range(count):
                u=-1.+2.*(j+rand(.12,.88))/count
                t=np.linspace(.0,rand(.87,1.1),self.count(10,6))
                drift=rand(-.034,.034)*np.sin(PI*t)
                depth=-.00144+rand(.0085,.0113)*smooth(.0,.34,t)
                p,n=self.beard_surface(u+drift,t,depth,rand(-.00227,.0021))
                width=rand(.00231,.00437)*(1.44 if self.lod else 1.)
                col=self.colour(rand(0.,self.grey*.83),rand(.87,1.11))
                self.clump(p,n,width,width*.218,col,cols=self.count(4,3),threads=self.count(2,0),
                           kind=SHORT,grey=self.grey,loose=.64,gloss=.71)
        if self.lod:return
        thick=self.beard=="beard"
        # Fine growth concentrates along the jaw. Stubble has a soft skin
        # contribution as well, and stays away from the lips and nostrils.
        for j in range(104 if thick else 93):
            u=rand(-.98,.98)
            step=rand(.0,.68) if not thick else rand(-.11,.31)
            x0,y0=self.beard_line(u,step)
            length=rand(.0023,.0093) if thick else rand(.00084,.0024)
            t=np.linspace(0.,1.,4)
            x=x0+t*(rand(-.29,.29)-.31*u)*length
            y=y0-t*length
            if not thick and y[-1]<self.h.lip-.032+.05*abs(u)**2.2:continue
            depth=-.00022+t*(.00157 if not thick else .0027)
            if thick:
                depth+=smooth(.0,.29,step)*.009
                p,n=self.beard_surface(u+t*rand(-.013,.013),step+t*length*19.,depth)
            else:p,n=self.facial(x,y,depth,True)
            color=self.colour(rand(0.,self.grey*1.12),rand(.93,1.21))
            if not thick:color=mix(color,rgb("a67760"),.41)
            self.ribbon(p,n,rand(.000094,.00023),.00001,color,SHORT,2,.37,"thread")

    def fine_roots(self):
        """Short vellus hairs at changing angles at forehead and temples.
        Start just beneath the scalp. End inside the larger swept locks."""
        if self.lod:return
        rand=self.rng.uniform
        count=276 if self.open else 48
        for i in range(count):
            side=-1. if i%2 else 1.
            start=rand(.5 if self.open else 50.,72.)*side
            angle=rand(.63,5.6)
            if self.clerk and -19.<start<0.:side=1.
            t=np.linspace(0.,1.,7)
            a=start+side*(t*angle+.34*np.sin(4.*t))
            e=self.edge(start)-rand(.68,3.22)+rand(3.41,8.15)*t
            d=directions(a,e)
            h=self.coat_depth(d,a,e)
            depth=.00056*np.sin(PI*t)+np.maximum(.00009,h)*smooth(.09,.87,t)
            depth-=.00068*(1.-smooth(.0,.28,t))
            depth-=.00094*smooth(.76,1.,t)
            p=self.h.point(d,depth)
            tone=self.colour(rand(.0,self.grey*.38),rand(.97,1.43))
            self.ribbon(p,self.h.out(d),rand(.000071,.000186),.000008,tone,HAIR,2,.37,"thread")

    def generate(self):
        self.bed()
        if self.lod!=2:
            if self.open:self.crown()
            self.temples()
            self.flyaways()
        if self.clerk:self.chignon()
        if self.child:self.tails()
        if self.child or self.clerk:self.ornaments()
        if self.beard in ("moustache","beard"):self.moustache()
        if self.beard in ("beard","stubble"):self.whiskers()
        self.fine_roots()
        return self.finish()


def build(name,skull_vertices,lod=0):
    """Return one bind-space hair surface for a resident.

    The six arrays are positions [N,3], normals [N,3], sRGB colour and
    response [N,4], physical UV [N,2], material UV2 [N,2] and clockwise
    triangles [M,3].  Vertex floats are float32; indices are int32.
    The arrays do not depend on camera, graphics driver or a mutable seed.
    """
    return Groom(name,skull_vertices,lod).generate()
