"""Indoor civilian clothing, public service jacket, office cuffs and school cardigan."""
from shape import *
from admit_hands import hand
from admit_body_jacket import Jacket
from admit_body_trim import face,fastener,label,seam,stitches

BRASS='b39259'
PAPER_TONE='d8c598'
THREAD='c9b68b'

def rounded_pocket(m,at,w,h,d,col,bone,turn=None,edge=None,button=True,material=WOOL):
    # Patch pocket with a pleated centre and folded flap, sewn into a face
    # panel rather than suspended from an oversized rounded box.
    m.push(at,turn)
    ww=w*.5
    h0=h*.5
    m.oval([0.,0.,.0],[ww,h0,d*.4],col,material,bone,n=20,rows=8,power=.358)
    m.band([(.0,-h0*.88,-d*.36),(.0,.0,-d*.419),(.0,h0*.74,-d*.382)],
           .014,.003,rgb(col)*.96,material,bone,steps=2)
    m.oval([.0,.69*h0,-d*.389],[ww*1.031,h0*.369,d*.227],rgb(col)*1.059,material,bone,
           n=16,rows=7,power=.328,turn=rotation(x=-.06))
    line=[(-ww*.93,h0*.91,-d*.573),(-ww*.91,h0*.39,-d*.573),(.0,h0*.335,-d*.53),
          (ww*.91,h0*.39,-d*.573),(ww*.93,h0*.91,-d*.573)]
    stitches(m,line,edge or THREAD,material,bone)
    if button:fastener(m,(.0,h0*.49,-d*.595),.00634,bone)
    m.pop()

def harness_buckle(m,at,w,h,bone,angle=.0,metal=BRASS,belt='554439'):
    m.push(at,rotation(y=angle))
    a=.5*w
    b=.5*h
    path_a=[(-a,-b*.82,-.002),(-a,b*.84,-.002),(-a*.84,b,-.002),
            (a*.84,b,-.002),(a,b*.84,-.002),(a,-b*.84,-.002),
            (a*.84,-b,-.002),(-a*.84,-b,-.002),(-a,-b*.82,-.002)]
    m.tube(path_a,.00248,metal,METAL,bone,n=7,axis=FWD)
    m.tube([(-a,.0,-.004),(a,.0,-.004)],.00234,metal,METAL,bone,n=8)
    m.tube([(.0,.0,-.003),(.0,-b,-.004)],.00189,metal,METAL,bone,n=7)
    m.pop()

def droplet(m,point,r,tone,kind=ENAMEL,bone=None):
    x,y,z=point
    m.loft([(y-.71*r,.19*r,.07*r,x,z),(y-.55*r,.51*r,.101*r,x,z),
            (y-.22*r,.62*r,.118*r,x,z),(y+.135*r,.49*r,.106*r,x,z),
            (y+.543*r,.21*r,.071*r,x,z),(y+.99*r,.024*r,.036*r,x,z)],
           tone,kind,bone,n=14,m=2)

def footwear(m,s,p):
    bone=6 if s<0 else 9
    m.base=bone
    x=s*.107
    hide=p["shoe"]
    first=len(m.groups)
    kid=p["id"]=="child"
    clerk=p["id"]=="clerk"
    def shape(x,y,z,angle,a,b,cx,cz):
        return x-.0062*s*smooth(-.074,-.168,z),y+.011*smooth(-.151,-.191,z),z
    m.loft([(0.,.054,.126,x,-.043),(.004,.063,.136,x,-.047),
            (.024,.067,.14,x,-.049),(.028,.065,.139,x,-.049)],
           "252422",SOLE,n=23,m=1,power=.721,deform=shape)
    m.loft([(.021,.057,.127,x,-.046),(.028,.065,.138,x,-.048),
            (.046,.064,.132,x,-.047),(.062,.062,.123,x,-.044),
            (.074,.059,.107,x,-.033),(.089,.058,.082,x,-.013),
            (.107,.056,.068,x,.001),(.148,.054,.064,x,.004)],
           hide,LEATHER,n=24,m=2,power=.767,deform=shape)
    m.oval((x,.005,-.039),(.057,.005,.123),"252422",SOLE,n=23,rows=6,power=.68)
    if m.close:
        m.seam([x,.028,-.049],.066,.139,rgb(hide)*1.36,LEATHER,n=31,power=.73,r=.00132)
        m.tube([(x-.052,.046,-.131),(x-.023,.066,-.129),(x+.011,.069,-.13),(x+.052,.049,-.129)],
               .00118,rgb(hide)*1.4,LEATHER,n=5,steps=4)
        for i in range(3 if kid else 4):
            y=.076+.0087*i
            z=-.109+.014*i
            for sign in [-1.,1.]:
                m.tube([(x+sign*.025,y-.007,z),(x,y+.004,z-.003),(x-sign*.025,y+.004,z+.009)],
                       .00195 if kid else .00157,rgb(hide)*(1.76 if kid else 1.36),LEATHER,n=5,steps=2)
        if kid:
            m.seam((x,.035,-.047),.064,.136,"a96742",LEATHER,n=27,r=.0023,power=.778)
        elif not clerk:
            for j in range(6):
                m.oval((x,.007,-.107+j*.031),(.061,.006,.009),"211f1d",SOLE,n=13,rows=5,power=.59)
    # Last length, heel width and toe spring are cut separately. Rotate
    # about the ankle, leaving the sole planted in the animation frame.
    spread=.044 if kid else (.068 if clerk else .092)
    scales=np.array([.844 if kid else (.836 if clerk else .924),
                     1. if not clerk else .965,
                     .962 if kid else (.922 if clerk else 1.014)])
    pivot=np.array([x,.0,.002])
    turn=rotation(y=-s*spread)
    for v,n,_,_,_,_,_ in m.groups[first:]:
        v[:]=pivot+((v-pivot)*scales)@turn.T
        n[:]=norm((n/scales)@turn.T)

def legs(m,s,p):
    kid=p['id']=='child'
    clerk=p['id']=='clerk'
    k=4 if s<0 else 7
    m.base=(k+1,k,.425,.552)
    tint=rgb(p['trouser'])
    # Distinct calf, knee, thigh and upper seat sections. The knee travels
    # over the ankle, with the weight carried on the inner line of the leg.
    if kid:
        sections=[
            (106,55,64,107,0),(119,58,67,107,1),(133,59,67,107,2),
            (147,57,63,106,3),(169,61,66,106,5),(196,54,56,106,6),
            (242,52,57,106,8),(304,55,62,105,10),(358,56,62,104,8),
            (414,54,58,102,1),(458,55,60,99,-6),(488,58,64,98,-10),
            (529,58,64,97,-5),(581,63,72,95,-1),(653,70,81,94,3),
            (728,77,87,90,6),(775,82,94,86,8),(816,84,97,81,8),
            (864,82,97,73,6),(926,76,92,68,4)]
        hem=.854
    elif clerk:
        sections=[
            (111,56,65,107,1),(126,58,66,107,2),(143,58,65,107,3),
            (159,59,66,106,6),(188,56,59,106,8),(245,58,63,106,10),
            (312,63,71,105,11),(357,65,72,104,9),(413,62,67,101,2),
            (460,60,66,99,-7),(488,62,68,98,-10),(512,62,68,98,-7),
            (556,67,74,97,-1),(615,74,86,96,3),(677,83,98,94,7),
            (727,91,106,91,11),(772,97,114,89,15),(815,99,114,87,16),
            (853,97,111,83,13),(931,86,101,77,6)]
        hem=.817
    else:
        sections=[
            (105,61,71,107,1),(125,65,75,107,3),(144,63,74,107,5),
            (173,68,76,106,8),(194,61,66,106,9),(253,61,67,106,10),
            (316,68,75,105,12),(366,69,76,105,9),(412,66,72,104,2),
            (453,65,71,104,-5),(488,68,75,103,-10),(527,69,76,103,-6),
            (583,73,82,102,0),(654,82,94,100,4),(707,89,102,96,8),
            (754,96,113,90,11),(792,99,114,88,13),(833,103,117,86,12),
            (884,97,115,79,11),(932,89,106,76,6)]
        hem=.802
    levels=np.asarray(sections,dtype=float)*.001
    levels[:,3]*=s
    cut=PchipInterpolator(levels[:,0],levels[:,1:],axis=0)
    def hanging(x,y,z,t,a,b,cx,cz):
        # Subtle tension in front of the knee, then a looser break above
        # the ankle. A pressed pleat catches light down the front of the leg.
        crease=(.0048 if clerk else .0016)*bump(a,.0,.115)*smooth(.0,.72,b)*smooth(.29,.586,y)
        crease+=.0018*bump(a,.25*s,.36)*bump(y,.488,.078)*smooth(.24,.87,b)
        drift=.0072*np.sin(t*2.+s*1.17)+.0037*np.cos(3.*t-.83)
        wrinkle=.0033*np.sin(107.*(y+drift))*(bump(y,.169,.063)+.79*bump(y,.479,.061))
        wrinkle+=.0031*bump(y+drift,.517,.009)*smooth(.49,-.42,b)
        wrinkle+=.0038*bump(y-.024*a*s+.012*b,.148,.009)
        bias=.00195*np.sin(7.*t+16.*y)*bump(y,.715,.196)
        x=x+(wrinkle+bias)*a
        y=y-.011*np.cos(t+.48)*smooth(.21,.12,y)
        z=z-(wrinkle+bias)*b-crease
        # Tuck the top of the trousers under the *same* curved hem as
        # the jacket. Two independent thigh ellipses used to break
        # through either side of the coat near the shoulder bag.
        waist=smooth(hem-.082,hem-.009,y)
        width=.167 if clerk else (.151 if kid else .173)
        depth=.097 if clerk else (.094 if kid else .105)
        # Bring the two inseams together above the thigh. Ease each side
        # into a shared waist ellipse, leaving a shallow centre seam and
        # enough back rise for the small shift between the planted feet.
        rise=smooth(hem-.091,hem-.034,y)
        inside=smooth(-.21,-.87,s*a)
        x=x-s*rise*inside*(.023 if kid else .015)
        dz=np.sqrt(np.maximum(.0,1.-(x/(width+.017))**2))*(depth+.004)
        ease=rise*smooth(.113,.027,np.abs(x))*smooth(.083,.447,np.abs(b))
        dz-=.0073*bump(x,.0,.014)
        z=z+(.009-np.sign(b)*dz-z)*ease
        radius=np.hypot(x/width,(z-.009)/depth)
        tuck=waist*np.maximum(.0,1.-1./np.maximum(1.,radius))
        return x*(1.-tuck),y,z+(.009-z)*tuck
    if m.lod==1:levels=levels[[0,1,3,5,7,8,10,12,14,15,16,18,19]]
    elif m.lod==2:levels=levels[[0,3,6,10,14,17,19]]
    def faded(x,y,z,t,a,b,cx,cz):
        knee=bump(y,.481,.098)*smooth(.27,.96,b)
        crease=bump(a,.0,.137)*smooth(.1,.94,b)
        shade=.986+.075*knee+(.052 if clerk else .022)*crease
        shade-=.104*bump(a,s,.045)+.197*smooth(hem-.1,hem,y)
        shade-=.13*smooth(.215,.106,y)
        shade+=.036*np.sin(59.*y+2.73*np.cos(t*2.1))*bump(y,.169,.066)
        return shade[...,None]*tint
    m.loft(levels,tint,TWEED,n=29,m=3,power=.94,deform=hanging,tint=faded)
    if m.close:
        side_seam=[hanging(a+rx*s,y,b,s*math.pi*.5,s,.0,a,b)
                   for y,rx,rz,a,b in levels if y<.886]
        m.tube(side_seam,.0018,tint*.78,TWEED,n=5)
        r,d,x,z=cut(.127)
        m.seam([x,.127,z],r+.001,d+.001,tint*.83,TWEED,n=25,r=.00143,power=.94)
        if kid:
            # A darned patch bends around the left knee. The facing follows
            # the fabric so it cannot hang off the slimmer trouser leg.
            if s<0:
                u,v=np.meshgrid(np.linspace(-1.,1.,13),np.linspace(-1.,1.,15))
                y=.49+v*(.051-.0062*u**6)+.004*u
                t=u*(.781-.103*v**6)+.053*v
                r,d,cx,cz=np.moveaxis(cut(y),-1,0)
                a,b=tpow(np.sin(t),.94),tpow(np.cos(t),.94)
                pts=np.stack(hanging(cx+r*a,y,cz-d*b,t,a,b,cx,cz),axis=2)
                pts+=np.stack([a,.0*a,-b],axis=2)*.0026
                m.surface(pts,tint*1.137,TWEED,m.base,out=FWD,wrap=False)
                for line in (pts[:,1],pts[:,-2],pts[1],pts[-2]):
                    stitches(m,line+FWD*.00046,tint*1.491,TWEED,m.base,gap=.006)
    footwear(m,s,p)


class Indoor(Jacket):
    def make(self):
        self.cut()
        self.collar()
        if self.m.mid:
            self.closures()
            self.pockets()
            if self.clerk:self.badge()
        for s in [-1,1]:
            legs(self.m,s,self.p)
            self.cuffs(s)
            hand(self.m,s,self.p)
        if self.guest:self.bag()
        if self.kid:self.cup()

    def pt(self,s,x,y,d=.004):
        return (s*x,y,self.front(x,y)-d)

    def collar(self):
        m=self.m
        shirt=rgb(self.p['shirt'])
        # Collar stand turns under itself around the neck. The front is cut
        # lower than the nape, exposing the first button inside the fold.
        def turn(x,y,z,t,a,b,cx,cz):
            tilt=.009-.022*smooth(.1,1.,b)
            return x,y+tilt,z
        collar=[(1.421,.079,.081,0.,-.002),(1.445,.083,.079,0.,-.004),
                (1.461,.079,.077,0.,-.008),(1.471,.078,.074,0.,-.013),
                (1.491,.071,.068,0.,-.017),(1.503,.066,.064,0.,-.018),
                (1.505,.059,.057,0.,-.018),(1.5,.051,.049,0.,-.018)]
        if self.kid:
            # A soft rolled collar meets the child's shorter neckline.
            # It turns back towards the shoulder instead of the stiff
            # adult's pointed shirt collar.
            collar=[(1.421,.082,.084,0.,-.003),(1.448,.088,.086,0.,-.008),
                    (1.461,.083,.079,0.,-.012),(1.477,.076,.075,0.,-.014),
                    (1.489,.078,.076,0.,-.014),(1.496,.075,.073,0.,-.016),
                    (1.501,.068,.066,0.,-.017),(1.495,.055,.053,0.,-.018)]
        m.loft(collar,shirt,KNIT if not self.clerk else CLOTH,1,n=48,m=2,power=.932,deform=turn)
        if not m.mid:return
        if self.kid:
            # A ribbed neck band and facing laid into a heavier cardigan.
            m.loft([(1.442,.094,.093,0.,-.002),(1.457,.089,.088,0.,-.007),
                    (1.464,.083,.081,0.,-.009),(1.466,.076,.078,0.,-.01)],
                    self.edge,KNIT,1,n=39,m=2,deform=turn)
            m.loft([(1.447,.094,.091,0.,-.003),(1.451,.093,.09,0.,-.004)],self.trim,KNIT,1,n=37,deform=turn)
            if m.close:
                rr=np.linspace(0.,TAU,43)
                row=np.stack([.0781*np.sin(rr),1.496-.022*smooth(.1,1.,np.cos(rr)),
                              -.014-.0761*np.cos(rr)],axis=-1)
                seam(m,row,.00147,shirt*.781,KNIT,1,steps=1)
            return
        # Shirt runs under both the open jacket fronts. It is a complete
        # panel with central button stand, buttonholes and small gathered folds.
        levels=np.array([1.202,1.238,1.294,1.341,1.376,1.414,1.442,1.461,1.483])
        width=np.array([.008,.022,.037,.051,.065,.061,.054,.038,.014])
        if self.guest:
            levels[0]=1.133
            width+=.016
        y=np.linspace(levels[0],levels[-1],m.select(42,15,6))[:,None]
        u=np.linspace(-1.,1.,m.select(21,9,4))[None,:]
        x=PchipInterpolator(levels,width)(y)*u
        y=y+x*0.
        z=np.array([[self.front(float(a),float(b)) for a,b in zip(px,py)] for px,py in zip(x,y)])
        z-=.009+.0017*np.sin(3.4*math.pi*u+7.*y)
        z=np.minimum(z,-.082-.019*smooth(1.466,1.391,y))
        shirt_front=np.stack([x,y,z],axis=2)
        shade=mix(shirt,shirt*.828,smooth(.71,.99,np.abs(u))+.14*np.cos(y*72.+13.*u))
        m.surface(shirt_front,shade,KNIT if self.guest else CLOTH,1,out=FWD,wrap=False)
        centre=shirt_front[:,len(u[0])//2,:]
        if self.clerk:
            m.band(centre[::2]+FWD*.002,.022,.0036,shirt*.959,CLOTH,1,steps=2,stitch=shirt*.82)
            for j in (5,16,27,38) if m.close else (2,6,11,13):
                fastener(m,centre[j]+FWD*.0052,.00506,1,"shell")
        else:
            m.band(centre[::2]+FWD*.002,.016,.004,self.edge,TWEED,1,steps=2,stitch=shirt*.83)
            for y0 in (1.246,1.311,1.382):
                fastener(m,self.pt(1.,0.,y0,.015),.0054,1)
        for s in (-1.,1.):
            # Folded collar leaves taper towards the first open button.
            # Their roots meet the stand, the underside and outer stitched
            # edge remain visible at profile angles.
            if self.clerk:
                outer=[(s*.068,1.496,-.037),(s*.078,1.474,-.068),(s*.082,1.449,-.098),
                       (s*.079,1.425,-.114),(s*.061,1.386,-.136)]
                inner=[(s*.007,1.491,-.086),(s*.009,1.469,-.098),(s*.015,1.452,-.108),
                       (s*.028,1.429,-.119),(s*.059,1.386,-.136)]
                face(m,outer,inner,shirt,CLOTH,roll=.0071,thick=.0034,edge=shirt*.918,thread=shirt*.837)
                seam(m,inner,.00138,shirt*.927,CLOTH,1,steps=3)
                top_band=[(s*.004,1.488,-.084),(s*.024,1.491,-.081),
                          (s*.046,1.496,-.071),(s*.063,1.501,-.042),(s*.068,1.501,-.014)]
                seam(m,top_band,.00144,shirt*.85,TWEED,1,steps=4)
            # The jacket collar and lower lapel meet at a curved gorge.
            # The roll line is offset from the actual cut edge.
            def strand(pairs):
                return [self.pt(s,u,v,d) for u,v,d in pairs]
            if self.clerk:
                top_outer=[(s*.067,1.479,-.02),(s*.083,1.469,-.048),(s*.105,1.452,-.07),
                           (s*.122,1.426,-.084),(s*.114,1.405,-.101)]
                top_inner=[(s*.063,1.477,-.018),(s*.069,1.461,-.065),(s*.07,1.436,-.087),
                           (s*.07,1.417,-.103),(s*.068,1.397,-.117)]
                outer=strand([(.068,1.398,.013),(.111,1.403,.010),(.124,1.391,.009),
                              (.107,1.346,.011),(.088,1.317,.013),(.048,1.256,.011),(.009,1.194,.010)])
                inner=strand([(.067,1.398,.013),(.057,1.367,.021),(.048,1.333,.020),
                              (.039,1.292,.017),(.023,1.251,.018),(.014,1.225,.016),(.007,1.194,.011)])
                tint=self.body*1.148
            else:
                top_outer=[(s*.071,1.497,-.012),(s*.101,1.462,-.049),(s*.129,1.426,-.081),
                           (s*.143,1.39,-.102),(s*.157,1.354,-.11)]
                top_inner=[(s*.061,1.494,-.021),(s*.070,1.451,-.09),(s*.073,1.408,-.118),
                           (s*.085,1.372,-.139),(s*.153,1.353,-.11)]
                outer=strand([(.094,1.389,.014),(.117,1.367,.008),(.104,1.316,.011),
                              (.082,1.245,.01),(.053,1.187,.008),(.016,1.121,.008)])
                inner=strand([(.076,1.407,.017),(.064,1.369,.018),(.048,1.311,.016),
                              (.034,1.239,.016),(.023,1.179,.016),(.011,1.121,.014)])
                tint=self.edge*1.117
            face(m,outer,inner,tint,CLOTH,roll=.0068,thick=.0048,thread=tint*1.30)
            seam(m,inner,.00183,tint*1.016,CLOTH,1,steps=3)
            face(m,top_outer,top_inner,tint*.93,TWEED,roll=.0086,thick=.0062,thread=tint*1.25)
            seam(m,top_inner,.00222,tint,CLOTH,1,steps=3)
        if self.guest:
            for j in range(2):
                m.seam([.0,1.465+j*.017,-.013],.075,.079,shirt*.92,KNIT,1,n=32,r=.00154)

    def closures(self):
        m=self.m
        x=-.009 if self.clerk else (.0 if self.kid else .011)
        top=1.209 if self.clerk else (1.439 if self.kid else 1.135)
        bridge=[self.pt(1.,x,y,.006) for y in np.linspace(self.hem+.006,top,26)]
        edge=self.edge if self.kid else self.body*1.045
        m.band(bridge,.024 if self.clerk else .028,.007,edge,self.kind,"coat",steps=2,stitch=edge*1.182)
        if self.kid:
            seam(m,bridge,.00221,"7a523a",KNIT,"coat",steps=1)
            for i,y in enumerate([1.356,1.246,1.136,1.026,.916]):
                point=np.array(self.pt(1.,x,y,.013))
                m.oval(point,[.0084,.0083,.0036],"6d4028",CLOTH,"coat",n=14,rows=7)
                m.oval(point+FWD*.0026,[.0073,.0073,.00196],"b97746",CLOTH,"coat",n=14,rows=6)
                if m.close:
                    h=.00184*np.array([math.cos(.56*i),math.sin(.56*i),0.])
                    m.tube([point-h+FWD*.0042,point+FWD*.0051,point+h+FWD*.0042],.00076,
                           self.trim,KNIT,"coat",n=4)
        else:
            for y in np.arange(self.hem+.054,top-.004,.084):
                fastener(m,self.pt(1.,x,y,.012),.0076,"coat")
                if m.close:
                    a=self.pt(1.,x+.006,y,.012)
                    b=self.pt(1.,x+.017,y,.008)
                    seam(m,[a,b],.00137,self.edge*.753,TWEED,"coat")
            for s in (-1.,1.):
                dart=[self.pt(s,.107+.021*(y-1.121),y,.0017) for y in np.linspace(.933,1.23,20)]
                seam(m,dart,.00108,self.body*.842,CLOTH,"coat")
        if m.close:
            for s in (-1.,1.):
                # The diagonal raglan line begins at the little girl's
                # collar; the adults have conventional set-in sleeve heads.
                if self.kid:
                    edge=[self.pt(s,.073+.48*(1.444-y),y,.0033) for y in np.linspace(1.444,1.291,16)]
                    seam(m,edge,.00162,self.body*.841,KNIT,1,steps=1)
                else:
                    edge=[self.pt(s,.131+.317*(1.443-y),y,.0027) for y in [1.443,1.418,1.396]]
                    seam(m,edge,.00116,self.body*1.21,TWEED,1,steps=3)

    def pockets(self):
        m=self.m
        for s in (-1,1):
            if self.clerk:
                line=[self.pt(s,x,.967-.39*(x-.109),.0032) for x in np.linspace(.066,.148,9)]
                m.band(line,.019,.009,self.body*1.051,CLOTH,"coat",steps=2,stitch=self.body*1.29)
            elif self.guest:
                if s>0:continue
                x=.113
                y=1.186
                pos=self.pt(s,x,y,.017)
                rounded_pocket(m,pos,.101,.121,.028,self.body*1.053,"coat",turn=rotation(y=-s*.379),
                               edge="936744",button=False,material=TWEED)
                fastener(m,[pos[0],pos[1]+.027,pos[2]-.022],.0064,"coat")
            else:
                u,t=np.meshgrid(np.linspace(-1.,1.,m.select(19,9,5)),np.linspace(0.,1.,m.select(16,7,4)))
                # A double-knit pocket sewn flat over the curved cardigan.
                # Gather the opening slightly and roll back the upper edge.
                x=s*(.091+.049*u*(1.-.126*(1.-t)**5))
                y=.906+.106*t+.015*u**4*(1.-t)**5+.004*u*t
                z=self.front(x,y)-.0047-.0063*(1.-u*u)*np.sin(t*math.pi)-.0038*bump(t,.92,.081)
                pocket=np.stack([x,y,z],-1)
                tint=self.body*(1.033+.053*np.sin(t*math.pi)-.066*u**4)[...,None]
                tint=mix(tint,self.edge,smooth(.879,.94,t)*.371)
                m.surface(pocket,tint,KNIT,"coat",wrap=False,out=FWD)
                for line in (pocket[0],pocket[:,0],pocket[:,-1]):
                    seam(m,line,.00156,self.body*.842,KNIT,"coat",1)
                    stitches(m,line+FWD*.00142,self.trim*.91,KNIT,"coat",gap=.0074)
                seam(m,pocket[-1],.00187,self.edge*1.23,KNIT,"coat",1)

    def badge(self):
        # Riveted holder on the service jacket. The letters are cut from the
        # project's actual Chinese typeface as small planar triangles.
        m=self.m
        m.push(self.pt(1.,.113,1.348,.016),rotation(y=-.515,z=.008))
        m.oval([.0,.0,.009],[.054,.022,.010],self.body*.687,CLOTH,1,n=22,rows=9,power=.36)
        m.oval([.0,.0,.0],[.052,.018,.0039],"b0935d",METAL,1,n=24,rows=9,power=.238)
        m.oval([.0,.0,-.0039],[.0499,.0158,.00146],"183539",ENAMEL,1,n=24,rows=8,power=.237)
        for s in (-1.,1.):
            m.oval([s*.045,.0,-.0058],[.00184,.00184,.00091],"d8bc7e",METAL,1,n=9,rows=6)
        label(m,"水务接待",(.0,.00017,-.00591),.01823,"eddbab",1)
        m.pop()
        # An enamel droplet set into a worn metal lapel pin.
        m.push(self.pt(-1.,.089,1.356,.022),rotation(y=.309,z=.08))
        m.oval([.0,.0,.0],[.0149,.015,.0043],"b28f54",METAL,1,n=21,rows=8)
        m.oval([.0,.0,-.003],[.0126,.0126,.00287],"1f4452",ENAMEL,1,n=19,rows=7)
        droplet(m,(.0,.0,-.006),.0098,"e5c581",METAL,1)
        m.pop()

    def cuffs(self,s):
        m=self.m
        if not m.mid:return
        id=10 if s<0 else 13
        low=id+1
        fit=self.sleeve
        dark=self.edge
        shirt=rgb(self.p["shirt"])
        size=1.092 if self.guest else (1.008 if self.kid else .994)
        def ring(y,extra,hue,r=.0013,k=low):
            a,b,x,z=fit(y)
            m.seam([s*x,y,z],a+extra,b+extra,hue,KNIT,k,n=31,r=r)
        def band(heights,reach,color,kind,bind=low):
            pattern=[]
            for y,r in zip(heights,reach):
                a,b,x,z=fit(y)
                pattern.append((y,a+r,b+r,s*x,z))
            m.loft(pattern,color,kind,bind,n=32,m=2,power=.965)
        # Wool facing, folded-back seam, narrow inner shadow and a dark
        # continuation behind the actual wrist. No hollow sleeve openings.
        if self.clerk:
            cuff=shirt*.82
        elif self.kid:
            cuff=self.edge
        else:
            cuff=self.edge*1.126
        centre=s*.302
        uv=[(.835,.023,.018,centre,-.044),(.833,.028,.022,centre,-.044),
            (.834,.031,.0255,centre,-.044),(.837,.032,.0275,centre,-.044),
            (.849,.0335,.029,centre,-.042),(.857,.035,.031,centre,-.04),
            (.866,.036,.033,s*.301,-.038),(.875,.036,.033,s*.299,-.037)]
        setback=.009 if self.kid else (.008 if self.guest else .006)
        pattern=[(y+setback*smooth(.876,.837,y),a*size,b*size,x,z) for y,a,b,x,z in uv]
        m.loft(pattern,cuff,KNIT if self.kid else TWEED,low,n=37,m=2,power=.943)
        m.oval([centre,.840+setback,-.044],[.028*size,.0048,.023*size],cuff*.472,KNIT,low,n=23,rows=7)
        m.seam([centre,.837+setback,-.044],.0324*size,.02782*size,cuff*1.09,TWEED,low,n=33,r=.00115)
        m.seam([centre,.843+setback,-.043],.0331*size,.02855*size,cuff*.764,TWEED,low,n=33,r=.00071)
        if self.clerk:
            band([.856,.858,.865,.881,.889,.895],[.003,.006,.006,.006,.004,.0],
                 self.edge,TWEED)
            ring(.86,.006,self.edge*1.287,.00147)
            ring(.866,.0068,self.trim,.00113)
            ring(.887,.0048,self.edge*.78,.00156)
            # A short protector for ink, with flat double-stitched binding.
            # It finishes below the elbow, so the joint can still flex.
            band([.963,.968,.977,.989,.994,.998],
                 [.0007,.0042,.0036,.0043,.0034,.0001],rgb("274950"),CLOTH)
            ring(.968,.0043,rgb("34575a"),.00098)
            ring(.991,.0042,rgb("1d383d"),.00103)
            if m.close:
                a,b,x,z=fit(.873)
                m.push([s*(x+a+.0065),.874,z-.005],rotation(y=-s*math.pi*.5))
                fastener(m,(.0,.0,.0),.0054,low)
                m.pop()
        elif self.guest:
            band([.848,.858,.865,.884,.893,.9],[.004,.004,.007,.008,.004,.001],self.edge,CLOTH)
            ring(.86,.006,self.trim,.00118)
            ring(.884,.0082,self.edge*1.16,.00143)
            m.push((s*.347,.876,-.041),rotation(y=-s*1.454))
            fastener(m,(.0,.0,.0),.00652,low)
            m.pop()
        else:
            band([.85,.863,.875,.892,.902],[.004,.003,.004,.006,.001],self.edge,KNIT)
            ring(.87,.0045,self.trim,.00148)
            ring(.878,.005,shirt,.0014)
        if m.close:
            # A dart follows the lateral forearm, fading into the elbow folds.
            course=[]
            for y in np.linspace(.905,.961 if self.clerk else 1.023,24):
                a,b,x,z=fit(y)
                t=1.27+.119*np.cos(y*28.)
                r=self.sleeve_wrinkle(t,y,s)
                course.append([s*(x+(a+r+.00037)*math.sin(t)),y,z-(b+r+.00037)*math.cos(t)])
            seam(m,course,.00141,self.edge*.827,TWEED,low,steps=1)
            stitches(m,np.array(course)+np.array([s*.001,.0,-.0018]),self.trim*.865,TWEED,low)

    def bag(self):
        m=self.m
        leather='735039'
        khaki='98825c'
        # Open canvas bag, anchored to the hip. Its mouth remains clear for
        # the card that the recipient lowers after showing it to the child.
        for s in (-1,1):
            path_a=[(s*.129,.972,-.208),(s*.147,1.023,-.159),
                    (s*(.142 if s<0 else .123),1.161,-.122),
                    (s*.129,1.302,-.123),(s*.135,1.407,-.081),(s*.134,1.436,-.042),
                    (s*.13,1.446,.0),(s*.128,1.437,.05),(s*.117,1.39,.096),
                    (s*.117,1.315,.122),(s*.072,1.243,.139),(.0,1.19,.146)]
            self.strap(path_a,leather)
            if m.mid:
                buckle_x=.131 if s>0 else .134
                harness_buckle(m,self.pt(s,buckle_x,1.258,.016),.03,.037,1,angle=-s*.508,metal=BRASS,belt=leather)
        if m.mid:
            m.oval([.0,1.187,.145],[.031,.029,.008],leather,LEATHER,"coat",n=15,rows=7,power=.57)
            m.oval([.0,1.185,.154],[.008,.008,.0034],BRASS,METAL,"coat",n=12,rows=7)
        m.base=0
        m.push((.0,.828,-.199))
        m.loft([(-.147,.149,.041),(-.142,.169,.057),(-.098,.174,.061),
                (-.037,.171,.063),(.078,.176,.063),(.132,.168,.060),(.158,.164,.059)],
               khaki,CLOTH,n=35,m=2,power=.323)
        m.oval([.0,-.142,.0],[.166,.012,.055],khaki,CLOTH,n=21,rows=7,power=.275)
        m.loft([(-.106,.165,.053),(.13,.161,.053),(.156,.161,.056)],"3b3027",TWEED,n=32,m=1,power=.325)
        m.loft([(.127,.172,.064),(.134,.173,.063),(.158,.167,.062),(.162,.163,.060)],
               leather,LEATHER,n=32,m=1,power=.324)
        if m.mid:
            rounded_pocket(m,(.019,-.034,-.065),.204,.154,.031,"a79165",0,material=TWEED)
            for s in (-1,1):
                m.band([(s*.132,-.125,-.057),(s*.132,.019,-.064),(s*.131,.10,-.066),
                        (s*.133,.154,-.055),(s*.135,.17,-.022)],.022,.007,leather,LEATHER,0,steps=3,stitch=THREAD)
                m.button([s*.132,.066,-.069],.00634,BRASS,0)
            if m.close:
                m.seam([0.,.159,.0],.165,.061,THREAD,CLOTH,0,n=52,r=.00131,power=.32)
                m.oval([-.119,.077,-.068],[.012,.018,.0024],"b44833",TWEED,0,n=10,rows=7,power=.27)
                for i in range(4):
                    x=-.134+i*.007
                    m.tube([(x,.081,-.071),(x+.005,.09,-.071)],.00107,THREAD,KNIT,0,n=5)
        m.pop()

    def cup(self):
        m=self.m
        # The wrist approaches the handle from below, following the radius
        # and ulna. Rotate the cup about the actual contact in the palm.
        turn=rotation(x=2.195,y=.428)
        grip=np.array([.125,.0,.0])-turn@np.array([.007,-.119,-.014])
        m.push(BONES[15],turn.T)
        m.push(-grip)
        m.base=15
        ceramic="d2c6ab"
        blue="254b64"
        m.loft([(-.081,.058,.058),(-.078,.068,.068),(-.069,.072,.072),(.073,.075,.075),(.079,.073,.073)],
               ceramic,ENAMEL,n=28,m=1)
        m.loft([(-.069,.066,.066),(.076,.071,.071)],"817668",ENAMEL,n=27,m=1)
        m.oval([0.,-.072,.0],[.066,.006,.066],"8b8673",ENAMEL,n=22,rows=6)
        m.seam([.0,.078,.0],.074,.074,blue,ENAMEL,n=33,r=.0051)
        m.tube([(.073,.05,.0),(.113,.053,.0),(.128,.032,.0),(.127,-.027,.0),(.11,-.048,.0),(.071,-.047,.0)],
               .0099,blue,ENAMEL,n=9,steps=4)
        if m.mid:
            m.seam([.0,-.064,.0],.071,.071,blue,ENAMEL,n=31,r=.0033)
            droplet(m,(.0,.0,-.074),.032,blue,ENAMEL,15)
            if m.close:
                m.tube([(-.025,-.029,-.071),(-.014,-.032,-.074),(.0,-.034,-.076),(.014,-.032,-.074),(.025,-.029,-.071)],
                       .0024,blue,ENAMEL,n=6,steps=2)
        m.pop()
        m.pop()

