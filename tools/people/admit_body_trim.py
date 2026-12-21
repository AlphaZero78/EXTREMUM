"""Bound edges, little pressed fasteners and enamel lettering."""
from shape import *
from admit_body_surface import insert
from scipy.spatial import Delaunay

def seam(m,pts,r,shade,kind,bone,steps=2):
    m.tube(pts,r,shade,kind,bone,n=5,steps=steps)

def stitches(m,pts,col,kind,bone,gap=.0056):
    if not m.close:return
    p=path(pts,3)
    d=np.r_[.0,np.linalg.norm(np.diff(p,axis=0),axis=1).cumsum()]
    if d[-1]<gap:return
    a=np.arange(.001,d[-1]-gap*.68,gap)
    for h in a:
        line=np.column_stack([np.interp([h,h+gap*.59],d,p[:,k]) for k in range(3)])
        m.tube(line,.00045,col,kind,bone,n=4)

def face(m,outer,inner,col,kind,bone=1,roll=.007,thick=.003,edge=None,thread=None):
    # Tailored two-layer turned edge. The roll is generated across the entire
    # width of the facing, with a second closed side along the exposed fold.
    count=m.select(4,2,1)
    a=path(outer,count)[:,None,:]
    b=path(inner,count)[:,None,:]
    v=np.linspace(.0,1.,m.select(10,5,3))[None,:,None]
    front=a*(1.-v)+b*v+FWD*roll*np.sin(v*math.pi)
    back=front-FWD*thick
    c=mix(col,rgb(col)*.77,(v[:,:,0]**2)*.548)+front*.0
    m.surface(front,c,kind,bone,out=FWD,wrap=False)
    m.surface(back,rgb(col)*.61,kind,bone,out=-FWD,wrap=False)
    for border in [front[:,0],front[:,-1],front[0],front[-1]]:
        m.surface(np.stack([border,border-FWD*thick],axis=0),rgb(col)*.746,kind,bone,wrap=False)
    seam(m,front[:,0]-.00034*FWD,.00154,edge if edge is not None else rgb(col)*.86,kind,bone,1)
    if m.close and thread is not None:
        stitches(m,front[:,1]+.00045*FWD,thread,kind,bone)

def fastener(m,point,r,bone,kind="coat"):
    p=np.array(point,float)
    m.push(p)
    tone="b5995f" if kind=="coat" else "bdb49a"
    edge="5a4b36" if kind=="coat" else "837d69"
    m.oval([0.,.0,.0],[r*1.14,r*.98,r*.303],edge,CLOTH,bone,n=16,rows=6,power=.92)
    m.oval([0.,.0,-r*.34],[r,r,r*.28],tone,METAL if kind=="coat" else ENAMEL,bone,n=18,rows=6,power=.84)
    if m.close:
        a=np.linspace(.0,TAU,20)
        m.tube(np.stack([r*.79*np.sin(a),r*.79*np.cos(a),a*.0-r*.547],axis=1),r*.073,
               rgb(tone)*1.097,METAL,bone,n=5,axis=FWD)
        for x in [-1.,1.]:
            m.oval([r*.236*x,.0,-r*.603],[r*.125,r*.125,r*.061],edge,CLOTH,bone,n=8,rows=4)
        m.tube([(-.24*r,.0,-r*.656),(.0,.014*r,-r*.703),(.24*r,.0,-r*.656)],
               .0004,"7f7058",KNIT,bone,n=4)
    m.pop()

@lru_cache(maxsize=1)
def typeface():
    from fontTools.ttLib import TTFont
    source=Path(__file__).resolve().parents[2]/'assets'/'fonts'/'NotoSansSC-VF.ttf'
    return TTFont(str(source))

@lru_cache(maxsize=30)
def letter(code):
    from fontTools.pens.basePen import BasePen
    class Draw(BasePen):
        def __init__(self,fonts):
            self.contours=[]
            super().__init__(fonts)
        def _moveTo(self,p):self.contours.append([np.asarray(p)])
        def _lineTo(self,p):self.contours[-1].append(np.asarray(p))
        def _qCurveToOne(self,p,q):
            a=self.contours[-1][-1]
            for t in (.33,.67,1.):
                self._lineTo(a*(1.-t)**2+np.array(p)*(2.*t*(1.-t))+np.array(q)*t*t)
        def _curveToOne(self,p,q,b):
            a=self.contours[-1][-1]
            for t in (.25,.5,.75,1.):
                s=1.-t
                self._lineTo(a*s**3+3*s*s*t*np.array(p)+3*s*t*t*np.array(q)+t**3*np.array(b))
        def _closePath(self):pass
    f=typeface()
    glyphs=f.getGlyphSet(location={"wght":640})
    pen=Draw(glyphs)
    glyphs[f.getBestCmap()[ord(code)]].draw(pen)
    polygons=[np.array(a)/f["head"].unitsPerEm for a in pen.contours if len(a)>=3]
    # Sampling the outlines before triangulating preserves thin crossbars.
    sampled=[]
    for poly in polygons:
        for a,b in zip(poly,np.roll(poly,-1,axis=0)):
            num=max(1,int(np.linalg.norm(b-a)/.032))
            sampled.extend(np.linspace(a,b,num,endpoint=False))
    pts=np.unique(np.round(np.array(sampled),5),axis=0)
    tri=Delaunay(pts).simplices
    x,y=pts[tri].mean(axis=1).T
    inside=np.zeros(len(x),bool)
    for poly in polygons:
        for a,b in zip(poly,np.roll(poly,-1,axis=0)):
            if abs(b[1]-a[1])<1.e-8:continue
            side=(a[1]>y)!=(b[1]>y)
            inside^=side&(x<(b[0]-a[0])*(y-a[1])/(b[1]-a[1])+a[0])
    return pts,tri[inside]

def label(m,text,centre,size,col,bone):
    if not m.close:return
    for j,code in enumerate(text):
        xy,f=letter(code)
        # Looking at a character facing -Z, page right is local -X.
        pos=np.column_stack([-(xy[:,0]+j-.5*len(text)),xy[:,1]-.383,np.zeros(len(xy))])
        insert(m,np.array(centre)+size*pos,np.tile(FWD,(len(pos),1)),f[:,::-1],col,PAPER,bone)
