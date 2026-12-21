"""Desk hands sculpted as one closed skin from the wrist to all five tips.

Finger landmarks are in millimetres relative to the anatomical wrist. The
ticket contact, nib and cup handle are measured in this same bind frame.
The five poses are individually authored. None mirrors a closed mitten.
"""
from shape import *
from admit_body_surface import Sculpt,insert,normals

def mm(p):
    return np.asarray(p,float)*.001

# Phalanges start inside their respective metacarpals. End points are pad
# centres rather than the surface, with thumb first and little finger last.
CONTACT=[
 [(-12,-23,-2),(-27,-44,-7),(-39,-69,-17),(-41,-92,-22),(-35,-111,-18),(-26,-127,-10.81)],
 [(-19,-51,12),(-25,-76,11),(-26,-103,10.9),(-26,-128,8.46),(-24,-148,8.09)],
 [(-5,-51,14),(-7,-82,14),(-6,-112,17.1),(-3,-136,14.7),(-2,-153,8.44)],
 [(8,-49,13),(10,-80,16),(14,-105,21.6),(17,-129,22.1),(16,-144,14.8)],
 [(20,-47,12),(25,-73,16),(31,-94,23.8),(34,-115,26.3),(32,-131,18.9)],
]
PENCIL=[
 [(-12,-17,-2),(-16,-39,-9),(-18,-68,-19),(-13,-94,-19),(0,-112,-13),(10.82,-125,-3)],
 [(-5,-48,-12),(7,-75,-18),(24,-97,-22),(37,-118,-9),(36,-138,12.2)],
 [(9,-50,0),(18,-80,2),(28,-107,7),(38,-128,23),(34.64,-144,34)],
 [(13,-48,12),(23,-78,19),(30,-97,33),(29,-115,45),(14,-119,49)],
 [(10,-45,22),(18,-71,34),(22,-88,47),(16,-100,57),(4,-101,55)],
]
STRAP=[
 [(10,-21,-4),(22,-45,-15),(28,-65,-22),(31,-76,-36),(26,-84,-51),(13.7,-91.4,-59.6)],
 [(21,-54,4),(30,-82,4),(32,-108,-9),(30,-117,-33),(24,-107,-49)],
 [(5,-56,6),(11,-85,7),(16,-117,-9),(11,-121,-32),(8,-106,-48)],
 [(-11,-53,7),(-10,-83,5),(-14.7,-103,-5.4),(-21.5,-105,-29.6),(-17.5,-91,-45)],
 [(-23,-50,6),(-27,-77,1),(-32,-97,-16),(-36,-99,-31),(-32,-87,-42)],
]
HANDLE=[
 [(7,-18,2),(24,-39,-5),(28,-61,-15),(18,-83,-28),(9,-99,-33),(-8,-116,-32)],
 [(7,-51,-13),(16,-79,-25),(18,-110,-29),(9,-139,-27),(-8,-143,-24)],
 [(13,-52,-1),(21,-79,-9),(20,-114,-10),(8,-142,-11),(-12,-145,-10)],
 [(12,-51,12),(17,-77,9),(18,-111,7),(6,-140,5),(-12,-141,5)],
 [(5,-49,23),(11,-74,24),(12,-102,23),(4,-126,20),(-10,-133,19)],
]
# The fingers curl through the handle in the cup's own frame. The handle
# axis is vertical and the four pads meet its inner edge in distinct rows.
_handle_turn=rotation(x=2.195,y=.428)
_support_turn=rotation(x=1.763,y=-.846)
_wrapped_digits=[
 [(149,-11,29),(148,12,2),(131,21,-20),(108,20,-7)],
 [(150,-26,17),(148,-3,-3),(128,5,-20),(109,5,-6)],
 [(148,-42,11),(146,-19,-4),(125,-12,-20),(108,-12,-6)],
 [(137,-57,12),(139,-39,-15),(116,-31,-21),(103,-28,-12)]]
HANDLE[0][-1]=((np.array([118.,14.,15.5])-[125.,.0,.0])@_handle_turn+[7.,-119.,-14.]).tolist()
for _j,_curve in enumerate(_wrapped_digits):
    HANDLE[_j+1][1:]=((np.asarray(_curve)-[125.,.0,.0])@_handle_turn+[7.,-119.,-14.]).tolist()
CRADLE=[
 [(-13,-19,-1),(-33,-31,-14),(-49,-46,-30),(-56,-61,-44),(-56,-83,-56),(-51,-96,-63)],
 # The inside of the foot ring is recessed 3-5 mm below the outer lip.
 [(-21,-55,-4),(-27,-80,-11),(-31,-113,-12),(-31,-137,-12),(-29,-155,-17.05)],
 [(-5,-55,-5),(-8,-83,-11),(-10,-118,-12),(-10,-144,-12),(-9,-162,-14.9)],
 [(10,-53,-6),(10,-81,-11),(10,-112,-12),(12,-137,-12),(13,-152,-16.86)],
 [(20,-47,-5),(25,-72,-9),(29,-96,-11),(30,-116,-14),(31,-128,-22.46)],
]
CRADLE[0][-1]=((np.array([-81.1,-50.9,-9.5])-[-32.,-90.,14.])@_support_turn+[-3.,-107.,-21.]).tolist()

def handle_axis(close):
    """Centreline in wrist space, matching the enamel loop in Indoor.cup."""
    loop=path(mm([(73,50,0),(113,53,0),(128,32,0),(127,-27,0),(110,-48,0),(71,-47,0)]),
              4 if close else 1)
    return (loop-[.125,.0,.0])@_handle_turn+[.007,-.119,-.014]

def near_loop(p,loop):
    segments=np.diff(loop,axis=0)
    local=p[:,None,:]-loop[None,:-1]
    at=np.clip((local*segments).sum(2)/(segments*segments).sum(1),.0,1.)
    d=local-at[...,None]*segments
    return d[np.arange(len(p)),np.argmin((d*d).sum(2),axis=1)]

def curve_over_loop(pts,radii,blends,loop):
    # A straight chord across a bent finger clips the enamel even when
    # the two knuckles clear it. Round just those spans against the loop.
    x=np.arange(len(pts))
    t=np.linspace(0.,x[-1],int(x[-1])*4+1)
    p=PchipInterpolator(x,pts)(t)
    r=np.interp(t,x,radii)
    q=near_loop(p,loop)
    lift=np.maximum(.0,r+.00996-np.linalg.norm(q,axis=1))
    p+=norm(q)*lift[:,None]
    return p,r,np.repeat(blends,4)*.39

def nail_surface(shell,tip,basis,a,b,r):
    # The sculpt is a smoothed voxel surface. A sphere of the nominal tip
    # radius would leave a bright gap under the nail when seen edge-on.
    # Sample the actual fingertip with short parallel rays in the nail frame.
    v,f=shell
    local=(v-tip)@basis
    nearby=np.max(np.abs(local),axis=1)<1.42*r
    p=local[f[np.any(nearby[f],axis=1)]]
    p=p[p[:,:,2].mean(axis=1)>.14*r]
    expected=r*np.sqrt(np.maximum(.01,1.-(a/r)**2-np.maximum(.0,b/r)**2))
    if not len(p):return expected
    a0=p[:,0]
    d,e=p[:,1]-a0,p[:,2]-a0
    det=d[:,0]*e[:,1]-e[:,0]*d[:,1]
    keep=np.abs(det)>1.e-12
    a0,d,e,det=a0[keep],d[keep],e[keep],det[keep]
    if not len(a0):return expected
    u=a.ravel()[:,None]-a0[:,0]
    v=b.ravel()[:,None]-a0[:,1]
    w1=(u*e[:,1]-v*e[:,0])/det
    w2=(v*d[:,0]-u*d[:,1])/det
    z=a0[:,2]+w1*d[:,2]+w2*e[:,2]
    allowed=(w1>=-1.e-5)&(w2>=-1.e-5)&(w1+w2<=1.00001)
    distance=np.where(allowed,np.abs(z-expected.ravel()[:,None]),np.inf)
    ix=distance.argmin(axis=1)
    k=np.arange(len(ix)),ix
    return np.where(distance[k]<r*.42,z[k],expected.ravel()).reshape(expected.shape)

class Palm:
    def __init__(self,m,s,p):
        self.m=m
        self.s=s
        self.p=p
        self.staff=p['id']=='clerk'
        self.child=p['id']=='child'
        self.pose=('pinch' if s<0 else ('pen' if self.staff else 'strap')) if not self.child else ('cradle' if s<0 else 'cup')
        self.index=12 if s<0 else 15
        self.origin=np.asarray(BONES[self.index])
        self.tone=rgb(p['skin'])
        self.rose=rgb(p['cheek'])
        self.girth=.953 if self.staff else (1.006 if self.child else 1.045)
        self.paths=[mm(line) for line in dict(pinch=CONTACT,pen=PENCIL,strap=STRAP,cup=HANDLE,cradle=CRADLE)[self.pose]]
        self.radii=[8.99,8.03,8.24,7.93,7.16]
        self.dorsal=np.array([.0,.0,1.])
        self.shape=Sculpt((-.079,-.191,-.091),(.078,.08,.093),m.select(.00180,.00524,.0097))

    def mass(self):
        d=self.shape
        k=self.girth
        angle={'pen':1.03,'cup':1.29,'pinch':-.125,'strap':-.162,'cradle':.089}[self.pose]
        turn=rotation(y=angle)
        self.dorsal=turn@np.array([0.,0.,1.])
        p=mm(dict(pen=(5,-49,7),cup=(6,-49,1),pinch=(0,-49,10),strap=(0,-49,2),cradle=(0,-50,-3))[self.pose])
        # The carpal tunnel, metacarpal arch and thenar pad establish a
        # continuous connection from the sleeve to the webs of the digits.
        # The smaller child's hand is broader across the metacarpals in
        # proportion to its length. Keep distal contacts and bone lengths
        # untouched; the extra mass sits between the wrist and the knuckles.
        breadth=1.102 if self.child else (1.035 if self.staff else 1.064)
        pad=1.063 if self.child else 1.018
        d.oval(mm((0,20,1)),mm((26*k,41,19*k)),turn,.0045,2.25)
        d.oval(p*.46,mm((28*k*breadth,34,18*k*pad)),turn,.0072,2.16)
        d.oval(p,mm((33*k*breadth,33,16*k*pad)),turn,.0068,2.20)
        d.oval(p+mm((0,-16,0)),mm((35*k*breadth,21,14*k*pad)),turn,.0065,2.36)
        for j,base in enumerate(self.paths[1:]):
            st=p*.49+(base[0]-p)*.56
            d.bone(st,base[1],.0098*k,[.0108,.01145,.0103,.0098][j]*k,.0058)
        for j,(a,b) in enumerate(zip(self.paths[1:-1],self.paths[2:])):
            d.bone(a[1]*.97,b[1]*.97,.0084*k,.0082*k,.0048)
        thumb=self.paths[0]
        d.bone(thumb[0],thumb[1],.0163*k,.0168*k,.0095)
        d.bone(thumb[1],thumb[2],.0158*k,.0134*k,.0085)
        d.bone(thumb[2]*.91,self.paths[1][1]*.87,.0085*k,.0105*k,.0052)
        for j,pts in enumerate(self.paths):
            tip=self.radii[j]*.001*k
            if j==0:
                radii=[.015*k,.015*k,.0127*k,.01076*k,.00994*k,tip]
                joins=[.004,.004,.0034,.0029,.00127]
            else:
                radii=[v*tip for v in [1.231,1.256,1.086,1.037,1.]]
                joins=[.0036,.0028,.00143,.00089]
            # The finger webs are blended but the last two pads remain
            # distinct, especially where two surfaces meet a card edge.
            knuckles=pts
            if self.pose=="cup":
                arc,section,blend=curve_over_loop(pts,radii,joins,handle_axis(self.m.close))
                d.curve(arc,section,blend)
                knuckles=arc[::4]
            else:
                d.curve(pts,radii,joins)
            for i in [1,2,3]:
                r=radii[i]*[.0,1.011,1.064,1.046][i]
                d.oval(knuckles[i],(r*.949,r,r),None,.00076)
        if self.pose=="pinch":
            # A narrow opening for actual paper, through both finger pads.
            x,y,z=d.grid()
            pad=(x<.006)&(y<-.107)
            d.D=np.where(pad,np.maximum(d.D,.00151-np.abs(z+.001)),d.D)

    def nails(self,j,base,shell):
        m=self.m
        tip=base[-1]
        axis=norm(tip-base[-2])
        if j==0:
            guide={'pinch':(-.36,.11,-1.),'pen':(-1.,.07,-.23),'strap':(0.,-.16,-1.),
                   'cup':(.0,.0,-1.),'cradle':(-1.,.0,-.33)}[self.pose]
        else:
            guide={'pinch':(.094,.01,1.),'pen':(1.,-.13,-.054),'strap':(.0,-1.,-.2),
                   'cup':(.07,-1.,.1),'cradle':(.0,.0,1.)}[self.pose]
        lateral=norm(np.cross(axis,guide))
        dorsal=norm(np.cross(lateral,axis))
        r=self.radii[j]*.001*self.girth
        # Convex plates inset into a tapered nail fold. The distal rim has a
        # narrow pale crescent. The cuticle is a warmer line, not a flat disc.
        u=np.linspace(-1.,1.,m.select(11,6,3))[None,:]
        v=np.linspace(0.,1.,m.select(9,5,2))[:,None]
        half=(.697 if j==0 else .621)*r
        a=u*half*(1.-.36*(v-.43)**2)
        b=r*((-.988+.243*u*u)*(1.-v)+(.477-.186*u*u)*v)
        c=nail_surface(shell,tip,np.stack([lateral,axis,dorsal],1),a,b,r)
        c+=.00021*np.sin(v*math.pi)*(1.-u**2)-.00003+.00009*v
        xyz=tip+a[...,None]*lateral+b[...,None]*axis+c[...,None]*dorsal
        color=mix(mix(self.tone,"d6a18a",.61),rgb("ead1b6"),smooth(.862,.971,v+.051*u*u)*.68)
        color=mix(color,"e7c2ab",.42*bump(v+.169*u*u,.187,.093))
        color=mix(color,"c28570",smooth(.158,.0,v+u*.0)*.53)
        start=len(m.groups)
        m.surface(xyz,color,SKIN,self.index,uv=np.stack([a+6.74,b],axis=2),out=dorsal,wrap=False)
        if m.close:
            m.tube(xyz[0]-.00006*dorsal,.000235,mix(self.tone,self.rose,.39),SKIN,self.index,n=5)
            for size in [0,-1]:
                m.tube(xyz[:,size]-.00011*dorsal,[.00012,.000245,.00013],self.tone,SKIN,self.index,n=4)
        if self.pose=='pinch':
            for g in m.groups[start:]:
                g[2][:,3]=(SKIN+(.11 if j==0 else .727))/16.

    def skin(self):
        m=self.m
        v,n,f=self.shape.extract(3 if m.close else 2)
        x,y,z=v.T.copy()
        fleck=.0093*np.sin(492.*x+292.*y)+.0137*np.sin(1238.*x-377.*z)
        back=smooth(-.11,.71,n@self.dorsal)
        warm=.096+.14*(1.-back)
        crease=np.zeros(len(v))
        tone=np.zeros(len(v))
        relief=np.zeros(len(v))
        # The dorsal tendons converge into the wrist. Wrinkles follow the
        # transverse axes of the finger joints rather than encircling a tube.
        for j,pts in enumerate(self.paths):
            if j>0:
                line=pts[1]
                u=np.clip(-y/max(-line[1],1.e-5),.0,1.)
                t=x-line[0]*(.38+.62*u)
                tendon=np.exp(-(t/.00255)**2)*back*bump(y,-.041,.033)
                relief+=.00064*tendon
                tone+=.048*tendon
            for k in range(1,len(pts)):
                r=self.radii[j]*.001
                p=pts[k]
                delta=v-p
                axis=norm(pts[min(k+1,len(pts)-1)]-pts[k-1])
                s=delta@axis
                rad=np.linalg.norm(delta-s[:,None]*axis,axis=1)
                env=np.exp(-(rad/(r*1.32))**4)
                warm+=env*(.286 if k in (1,len(pts)-1) else .212)*np.exp(-(s/(r*.89))**2)
                if k<len(pts)-1 and m.close:
                    arc=.00078*np.sin(134.*x-82.*z)+.00046*np.cos(92.*z)
                    detail=bump(s+arc,.0,.00084)+.53*bump(s+arc,.00244,.00053)
                    crease+=detail*env*(.46+.54*back)
                    relief-=.00042*detail*env
        # A small depression on the palm side delineates the thenar muscle.
        wrist=(bump(y-.14*x,-.001,.0012)+.54*bump(y-.06*x,.003,.0013))*(1.-back)
        crease+=.54*wrist
        if self.pose in ('pinch','cradle'):
            arc=x+.016+.012*np.cos((y+.037)*67.)
            crease+=.5*bump(arc,.0,.00106)*bump(y,-.042,.029)*(1.-back)
            crease+=.57*bump(y,.087*x-.067,.00109)*bump(x,.005,.025)*(1.-back)
        color=mix(self.tone,self.rose,np.clip(warm,.02,.59)*.586)
        # Faint cool veins and darkening at the interphalangeal creases.
        vein=bump(x-.005*np.sin(y*84.),.007,.0027)*bump(y,-.032,.042)*back
        color=mix(color,"775f57",.118*vein)
        value=.968+.039*(1.-back)+tone-.168*crease+fleck
        value-=.22*smooth(-.015,.021,y)
        color*=np.clip(value,.52,1.074)[:,None]
        v+=n*relief[:,None]
        if self.pose=="pinch":
            # Compress the pads together on either side of the card. Keep
            # the rounded upper nail plate outside this displacement.
            centre=-.001
            side=np.where(z<centre,-1.,1.)
            roll=bump(x,-.026,.0111)*bump(y,-.127,.0146)
            pressure=roll*bump(z,centre,.0056)
            gap=.00116/(.955 if self.staff else .983)
            contact=smooth(-.104,-.116,y)*smooth(.01,-.002,x)
            distance=np.maximum(gap,np.abs(v[:,2]-centre)-.00132*pressure)
            v[:,2]+=(centre+side*distance-v[:,2])*contact
        elif self.pose=="cup":
            # Smoothing the skin and thickening the joints both consume a
            # little clearance. Preserve a flattened contact on the enamel.
            near=y<-.066
            gap=near_loop(v[near],handle_axis(m.close))
            v[near]+=norm(gap)*np.maximum(0.,.00967-np.linalg.norm(gap,axis=1))[:,None]
        elif self.pose=="pen":
            axis=norm(np.array([0.,.074,-.147]))
            point=v-[.023,-.165,.078]
            radial=point-(point@axis)[:,None]*axis
            v+=norm(radial)*np.maximum(.0,.00411-np.linalg.norm(radial,axis=1))[:,None]
        n=normals(v,f)
        feature=np.full(len(v),.5)
        if self.pose=='pinch':
            active=y<-.054
            tip=(z<-.001)&(x<-.011)
            feature[active&tip]=.10
            feature[active&~tip]=.74
        uv=np.column_stack([5.76+x-.31*z,y+.37*z])
        def bind(pts):
            b,w=skin_for(pts,self.index)
            # Roll the carpus into the sleeve behind the wrist anchor.
            t=smooth(.006,.041,y)
            b[:,1]=self.index-1
            w[:,0]=1.-t
            w[:,1]=t
            return b,w
        insert(m,v,n,f,color,SKIN,bind,uv=uv,feature=feature)
        if m.mid:
            for j,base in enumerate(self.paths):self.nails(j,base,(v,f))

    def make(self):
        m=self.m
        m.base=self.index
        m.push(self.origin)
        self.mass()
        self.skin()
        if self.pose=='pen':
            pen(m)
        m.pop()

def pen(m):
    end=mm((23,-165,78))
    cap=mm((23,-91,-69))
    for a,b,r,tone,kind in [
        (0.,.033,[.00048,.00123],"3b332a",METAL),
        (.031,.102,[.00123,.00328],"c3a674",METAL),
        (.10,.143,[.00341,.00402],"292622",LEATHER),
        (.142,.411,.00411,"283337",ENAMEL),
        (.41,.421,.00428,"ac8853",METAL),
        (.415,.791,.00434,"27433e",ENAMEL),
        (.79,.808,.00473,"b39865",METAL),
        (.804,.831,.00442,"342e27",LEATHER),
        (.83,.984,.00461,"23403c",ENAMEL),
        (.982,1.,.00419,"bb9a5e",METAL)]:
        m.tube([end+(cap-end)*a,end+(cap-end)*b],r,tone,kind,n=14)
    m.oval(cap,[.00413,.00413,.00413],"bc9b5b",METAL,n=11,rows=7)
    if m.close:
        m.tube([cap+[.003,.0,.004],cap+[.006,-.004,.005],cap+[.007,-.016,.031]],
               [.00087,.00131,.00082],"b39865",METAL,n=6)
        for f in (.188,.213,.238,.266,.291):
            m.tube([end+(cap-end)*f,end+(cap-end)*(f+.0088)],.00436,"161c1a",LEATHER,n=12)

def hand(m,s,p):
    if m.lod==2:
        m.base=12 if s<0 else 15
        m.push(BONES[m.base])
        m.oval([0.,-.076,.007],[.034,.084,.020],p['skin'],SKIN,n=13,rows=6,power=.71)
        m.pop()
    else:Palm(m,s,p).make()
