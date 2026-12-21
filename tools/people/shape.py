"""Shape and fabric primitives for EXTREMUM. All lengths in metres.
+Y up, -Z faces forward. Bind-space deformation and cloth occlusion are
baked once, so the game needs no authoring dependencies or external assets.
"""
import math
from pathlib import Path
import struct
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import maximum_filter
from functools import lru_cache

WOOL, SKIN, LEATHER, METAL, KNIT, GLASS, FUR, HAIR, SOLE, ENAMEL, LAMP, PAPER, CLOTH, SCARF, TWEED = range(15)
TAU = math.tau
UP = np.array([0., 1., 0.])
FWD = np.array([0., 0., -1.])
SIDE = np.array([1., 0., 0.])
BONES = [
    (0,.915,0), (0,1.152,0), (0,1.492,-.008), (0,1.565,-.029),
    (-.101,.900,0),(-.107,.488,-.009),(-.107,.097,.002),
    ( .101,.900,0),( .107,.488,-.009),( .107,.097,.002),
    (-.226,1.417,0),(-.278,1.11,.026),(-.302,.843,-.044),
    ( .226,1.417,0),( .278,1.11,.026),( .302,.843,-.044),
]

def norm(v):
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True),1.e-15)

def tpow(v,p):
    return np.sign(v)*np.abs(v)**p

def smooth(lo,hi,x):
    v=np.clip((x-lo)/(hi-lo),0.,1.)
    return v*v*(3.-2.*v)

def bump(x,x0,width):
    return np.exp(-((x-x0)/width)**2)

@lru_cache(maxsize=2048)
def hexcolor(value):
    return np.array([int(value[i:i+2],16) for i in (0,2,4)],float)/255

def rgb(value):
    return hexcolor(value) if type(value) is str else np.asarray(value,float)

def mix(a,b,t):
    return rgb(a)+(rgb(b)-rgb(a))*np.asarray(t)[...,None]

def path(points,steps=4):
    pts=np.asarray(points,float)
    if steps<=1 or len(pts)<3: return pts
    d=np.concatenate([[0], np.linalg.norm(np.diff(pts,axis=0),axis=-1).cumsum()])
    return PchipInterpolator(d,pts)(np.linspace(0,d[-1],steps*(len(pts)-1)+1))

def rotation(x=0.,y=0.,z=0.):
    c,s=math.cos,math.sin
    a=np.array([[1,0,0],[0,c(x),-s(x)],[0,s(x),c(x)]])
    b=np.array([[c(y),0,s(y)],[0,1,0],[-s(y),0,c(y)]])
    d=np.array([[c(z),-s(z),0],[s(z),c(z),0],[0,0,1]])
    return d@b@a

def point_blank(value,r,c):
    return np.broadcast_to(np.asarray(value,dtype=np.float64),(r,c))

@lru_cache(maxsize=512)
def faces(rows,cols,wrap):
    end=cols if wrap else cols-1
    i=np.arange(end,dtype=np.int32)[None,:]+cols*np.arange(rows-1,dtype=np.int32)[:,None]
    j=i+1
    if wrap:j[:,-1]-=cols
    # Column direction is from front (-Z) to right (+X), row is up (+Y).
    # Godot's clockwise winding order keeps the front side of each patch.
    return np.stack([i,j,j+cols,i,j+cols,i+cols],axis=-1).reshape(-1,3)

def colorize(value,count):
    value=rgb(value)
    return np.broadcast_to(value.reshape(-1,3),(count,3))

def skin_for(pts,binding):
    n=pts.shape[0]
    bones=np.zeros((n,4),np.int32)
    weights=np.zeros((n,4),np.float32)
    if isinstance(binding,(int,np.integer)):
        bones[:,0]=binding
        weights[:,0]=1.
    elif type(binding) is tuple:
        # Soft transition from a lower segment to an upper one.
        a,b,lo,hi=binding
        blend=smooth(lo,hi,pts[:,1])
        bones[:,0],bones[:,1]=a,b
        weights[:,0],weights[:,1]=1.-blend,blend
    elif binding=='coat':
        ax,y,z=pts.T
        shoulder=smooth(1.018,1.235,y)
        skirt=smooth(.947,.670,y)*.78
        leg=smooth(-.14,.14,ax)
        bones[:]=[0,1,4,7]
        weights[:,0]=1.-shoulder-skirt
        weights[:,1]=shoulder
        weights[:,2]=skirt*(1.-leg)
        weights[:,3]=skirt*leg
    else:
        raise ValueError(binding)
    return bones,weights

def baked_shade(v,n,idx,count=30):
    """Diffuse sky visibility from stratified directions and splatted surface
    samples. The points include triangle interiors, so zippers, belt loops
    and jacket flaps all cast a subtle contact tint on cloth underneath.
    """
    rng=np.random.default_rng(417)
    f=v[idx]
    area=np.linalg.norm(np.cross(f[:,1]-f[:,0],f[:,2]-f[:,0]),axis=-1)*.5
    target=225000
    chosen=rng.choice(len(f),size=target,p=area/area.sum())
    tri=f[chosen]
    a=rng.random((target,2))
    inv=(a.sum(axis=1)>1)
    a[inv]=1.-a[inv]
    bary=np.column_stack([a,1.-a.sum(axis=1)])
    pts=np.vstack([v,(tri*bary[:,:,None]).sum(axis=1)]).astype(np.float32)
    visibility=np.zeros(len(v),float)
    gather=np.zeros(len(v),float)
    for k in range(count):
        y=(k+.5)/count*2.-1.
        r=math.sqrt(1.-y*y)
        ray=np.array([r*math.cos(k*2.39996),y,r*math.sin(k*2.39996)])
        side=norm(np.cross(ray,UP))
        axes=np.stack([side,np.cross(side,ray),ray]).T.astype(np.float32)
        screen=pts@axes
        xy=np.floor((screen[:,:2]-screen[:,:2].min(axis=0))*360).astype(np.int32)
        w,h=xy.max(axis=0)+1
        pos=xy[:,0]+xy[:,1]*w
        depth=np.full(w*h,-10.,dtype=np.float32)
        np.maximum.at(depth,pos,screen[:,2])
        depth=maximum_filter(depth.reshape(h,w),size=3).reshape(-1)
        z=screen[:len(v),2]
        fade=smooth(.004,.021,depth[pos[:len(v)]]-z)
        weight=np.maximum((n*ray).sum(axis=-1),0.)*(.76+.24*y)
        visibility+=weight*(1.-fade)
        gather+=weight
    return .64+.36*np.divide(visibility,np.maximum(gather,1.e-7))

class Builder:
    def __init__(self,lod,seed):
        self.lod=lod
        self.close=lod==0
        self.mid=lod<=1
        self.seed=seed
        self.rng=np.random.default_rng(1031+seed)
        self.groups=[]
        self.count=0
        self.cut=0
        self.base=0
        self.turn=np.eye(3)
        self.shift=np.zeros(3)
        self.stack=[]

    def select(self,h,m,l):
        return (h,m,l)[self.lod]

    def push(self,at=(0.,0.,0.),turn=None):
        self.stack.append((self.turn,self.shift))
        self.shift=self.shift+self.turn@np.asarray(at,float)
        if turn is not None:self.turn=self.turn@turn

    def pop(self):
        self.turn,self.shift=self.stack.pop()

    def surface(self,pts,col,kind,bone,uv=None,out=None,wrap=True):
        rows,cols=pts.shape[:2]
        if rows<2 or cols<3:return
        di=np.gradient(pts,axis=0)
        dj=np.roll(pts,-1,axis=1)-np.roll(pts,1,axis=1) if wrap else np.gradient(pts,axis=1)
        normal=norm(np.cross(di,dj))
        ids=faces(rows,cols,wrap)
        if out is not None:
            outward=np.broadcast_to(out,normal.shape)
            if np.sum(normal*outward)<0:
                normal=-normal
                ids=ids[:,::-1]
        normal=normal.reshape(-1,3)@self.turn.T
        v=pts.reshape(-1,3)@self.turn.T+self.shift
        if uv is None:uv=v[:,[0,1]]
        cc=np.empty((len(v),4),np.float32)
        cc[:,:3]=colorize(col,len(v))
        cc[:,3]=(kind+.5)/16.
        bones,weights=skin_for(v,bone)
        self.groups.append((v,normal,cc,uv.reshape(-1,2),bones,weights,ids+self.count))
        self.count+=len(v)

    def loft(self,profile,col,kind,bone=None,n=24,m=2,power=1.,deform=None,tint=None,exact=False):
        """A vertical stack of superellipse sections (y, halfwidth, depth,
        centre x, centre z). The last two components can be omitted.
        """
        if bone is None:bone=self.base
        levels=np.array([tuple(a)+(0.,)*(5-len(a)) for a in profile],float)
        if not exact:
            n=self.select(n,max(7,round(n*.52)),max(5,round(n*.25)))
            m=self.select(m,1,1)
        if m>1:
            yy=np.linspace(0,len(levels)-1,(len(levels)-1)*m+1)
            levels=PchipInterpolator(np.arange(len(levels)),levels)(yy)
        y,rx,rz,cx,cz=[k[:,None] for k in levels.T]
        ang=np.arange(n)[None,:]*TAU/n
        a=tpow(np.sin(ang),power)
        b=tpow(np.cos(ang),power)
        rx=np.maximum(.00012,rx)
        rz=np.maximum(.00012,rz)
        x=cx+rx*a
        z=cz-rz*b
        y=np.broadcast_to(y,x.shape)
        if deform is not None:x,y,z=deform(x,y,z,ang,a,b,cx,cz)
        pts=np.stack([x,y,z],axis=2)
        if tint is not None:col=tint(x,y,z,ang,a,b,cx,cz)
        uv=np.stack([np.broadcast_to(ang*(np.mean(rx+rz)*.5),x.shape),y],axis=2)
        self.surface(pts,col,kind,bone,uv=uv)

    def oval(self,center,ext,col,kind,bone=None,n=12,rows=8,power=1.,turn=None,exact=False,distort=None):
        if bone is None:bone=self.base
        if not exact:
            n=self.select(n,max(6,n//2),5)
            rows=self.select(rows,max(4,rows//2),3)
        a=np.arange(n)[None,:]*TAU/n
        b=np.linspace(-1.569,1.569,rows+1)[:,None]
        s=tpow(np.sin(a),power)
        c=tpow(np.cos(a),power)
        sb=tpow(np.sin(b),power)
        cb=tpow(np.cos(b),power)
        pts=np.stack([s*cb,np.broadcast_to(sb,(rows+1,n)),-c*cb],axis=2)*np.asarray(ext)
        uv=np.stack([np.broadcast_to(a*ext[0],(rows+1,n)),np.broadcast_to(b*ext[1],(rows+1,n))],axis=2)
        if distort is not None:pts=distort(pts)
        if turn is not None:pts=pts@turn.T
        self.surface(pts+center,col,kind,bone,uv=uv)

    def tube(self,points,radius,col,kind,bone=None,n=7,steps=1,axis=None):
        if bone is None:bone=self.base
        n=self.select(n,max(4,n//2),4)
        if self.lod>=1:steps=1
        center=path(points,steps)
        tangent=norm(np.gradient(center,axis=0))
        if axis is None:
            axes=np.eye(3)
            axis=axes[np.argmin(np.max(np.abs(tangent),axis=0))]
        e1=norm(np.cross(tangent,axis))
        e2=np.cross(e1,tangent)
        t=np.arange(n)[None,:,None]*TAU/n
        dire=e1[:,None,:]*np.cos(t)+e2[:,None,:]*np.sin(t)
        if np.isscalar(radius):r=radius
        else:r=np.interp(np.linspace(0.,1.,len(center)),np.linspace(0.,1.,len(radius)),radius)[:,None,None]
        p=center[:,None,:]+dire*r
        self.surface(p,col,kind,bone,out=dire)

    def band(self,points,width,thickness,col,kind,bone=None,normal=FWD,steps=2,stitch=None):
        if bone is None:bone=self.base
        center=path(points,steps if self.close else 1)
        tangent=norm(np.gradient(center,axis=0))
        side=norm(np.cross(tangent,normal))
        front=norm(np.cross(side,tangent))
        half=width*.5
        sides=np.array([[-.86,-1],[.86,-1],[1.,0.],[.91,.85],[.54,1.],[0,1.08],[-.54,1.],[-.91,.85],[-1.,0.]])
        dv=(side[:,None,:]*half*sides[None,:,0:1]+front[:,None,:]*thickness*.5*sides[None,:,1:2])
        self.surface(center[:,None,:]+dv,col,kind,bone,out=dv)
        if stitch is not None and self.close:
            for sign in [-1,1]:
                pos=center+side*(half*.74*sign)+front*(thickness*.58)
                self.tube(pos,.001,stitch,kind,bone,n=4,axis=normal)

    def seam(self,center,rx,rz,col,kind,bone=None,r=.002,n=32,start=-math.pi,end=math.pi,power=1.,tilt=0.):
        a=np.linspace(start,end,n+1)
        pts=np.stack([tpow(np.sin(a),power)*rx,np.sin(a)*tilt,-tpow(np.cos(a),power)*rz],axis=-1)
        self.tube(pts+center,r,col,kind,bone,n=5,axis=UP)
    def button(self,point,size,col,bone=None,base="2c2420",normal='z'):
        if not self.mid:return
        e=np.asarray(point)
        eta=np.array([0,0,-1]) if normal=='z' else np.array([1 if point[0]>0 else -1,0,0])
        for mult,r,depth,paint in [(0,1.12,.44,base),(.4,.88,.34,col)]:
            radii=[r*size,r*size,r*size]
            radii[2 if normal=='z' else 0]=depth*size
            self.oval(e+eta*size*mult,radii,paint,METAL,bone,n=10,rows=4,power=.72)
        if self.close:
            radii=[.31*size]*3
            radii[2 if normal=='z' else 0]=.066*size
            self.oval(e+eta*size*.753,radii,rgb(col)*.64,METAL,bone,n=8,rows=3)

    def export(self,f,name):
        v,n,c,uv,b,w,idx=[np.concatenate(chunk) for chunk in zip(*self.groups)]
        assert np.isfinite(v).all() and np.isfinite(n).all(),name
        assert np.max(np.abs(w.sum(axis=1)-1.))<.001
        if self.close:c[:,:3]*=baked_shade(v,n,idx)[:,None]
        if self.lod==1:c[:,:3]*=.95
        pack=name.encode('ascii')
        f.write(struct.pack('<H',len(pack))+pack)
        f.write(struct.pack('<II',len(v),idx.size))
        for a,code in [(v,'<f4'),(n,'<f4'),(c,'<f4'),(uv,'<f4'),(b,'<i4'),(w,'<f4'),(idx,'<i4')]:
            f.write(np.asarray(a,dtype=code).tobytes())
        print(f"{name}: {len(v):>7,d} vertices, {len(idx):>6,d} triangles",flush=True)
