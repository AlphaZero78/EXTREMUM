"""The town wardrobe. Profiles are measured in the same bind pose as faces.py."""
from shape import *
from gloves import hand
from costume_cut import fade, fold, xyz, grid, circles, rim, welt, sewn_sheet, stud, fur_edge
from costume_cut import sleeve_phase, attach_sleeve, topstitch, rolled_return, frame
from winter_fit import block

THREAD="b9a785"
HEM="87715a"
BRASS="b69359"
IRON="7c7971"
STEEL="949284"
WAX="3c3029"
BLACK="211d1c"
INSIDE="292421"
SUN="dcaa67"

def rounded_pocket(m,at,w,h,d,col,bone,turn=None,edge=None,button=True,material=WOOL):
    m.push(at,turn)
    m.oval((0.,0.,0.),(w*.515,h*.5,d*.48),col,material,bone,n=16,rows=8,power=.32)
    if m.mid:m.oval((0,h*.303,-d*.46),(w*.53,h*.179,d*.26),rgb(col)*1.09,material,bone,n=14,rows=7,power=.27)
    if m.close:
        m.tube([(-w*.48,h*.416,-d*.49),(-w*.47,h*.12,-d*.69),(0,h*.087,-d*.75),(w*.47,h*.12,-d*.69),(w*.48,h*.416,-d*.49)],.0013,edge or HEM,KNIT,bone,n=4)
        if button:m.button((0,h*.223,-d*.735),min(.0082,w*.08),BRASS,bone)
    m.pop()

def harness_buckle(m,at,w,h,bone=1,side=FWD,angle=0,metal=BRASS,belt=WAX,up=UP):
    # Actual rounded rectangular frame with a turned tongue and keeper.
    # There is no flat, unbroken metallic tablet over the strap.
    m.push(at,frame(side,up)@rotation(y=angle))
    a,b=w*.5,h*.5
    gauge=min(w,h)*.073
    t=np.linspace(0.,TAU,m.select(25,13,9))
    rail=xyz((a-gauge)*tpow(np.cos(t),.29),(b-gauge)*tpow(np.sin(t),.29),-.004)
    m.oval((0.,0.,.0012),(a*.95,b*.86,.005),belt,LEATHER,bone,n=14,rows=7,power=.27)
    m.tube(rail,gauge,metal,METAL,bone,n=7,axis=FWD)
    if m.close:
        m.tube([(0.,-b*.91,-.003),(0.,b*.91,-.003)],gauge*.76,rgb(metal)*.77,METAL,bone,n=6)
        m.tube([(0.,.0,-.005),(a*.66,.0,-.009),(a*.94,0.,-.006)],
               [gauge*.82,gauge*.59,gauge*.46],metal,METAL,bone,n=6,steps=2)
        # The return is sewn back onto the strap around the centre bar.
        foldover=[(-a*.97,.0,-.002),(-a*.59,.0,-.004),
                  (-a*.24,.0,-.0055),(-a*.08,.0,-.003)]
        welt(m,foldover,b*1.36,.0032,rgb(belt)*1.13,LEATHER,bone,rolled=False)
        m.oval((a*.672,.0,-.0039),(.0021,.0021,.00086),BLACK,LEATHER,bone,n=7,rows=3)
    m.pop()

def boot(m,s,p):
    m.base=6 if s==-1 else 9
    x=.107*s
    leather=p["boot"]
    # Toe box, heel, stacked heel rubber, tall leather uppers. The underside
    # of the tread is the common origin used by the walker's ankle solver.
    sole=[(.006,.061,.139,x,-.050),(.011,.073,.151,x,-.051),(.034,.075,.153,x,-.050),(.047,.074,.152,x,-.050)]
    toe=[(.039,.070,.144,x,-.050),(.052,.073,.147,x,-.049),(.076,.071,.141,x,-.047),(.095,.067,.125,x,-.041),(.112,.066,.105,x,-.027),(.130,.064,.080,x,-.007),(.153,.065,.076,x,.002),(.211,.060,.069,x,.004)]
    def tip_shape(x,y,z,t,a,b,cx,cz):
        r=.0019*fold(y-.132+.049*smooth(-.13,.09,z)+.022*a,.008)*smooth(.077,.15,y)
        return x+a*r,y+.015*smooth(-.143,-.20,z)+.003*smooth(.068,.105,z),z-b*r
    m.loft(sole if m.mid else [sole[0],sole[-1]],"232222",SOLE,n=22,m=1,power=.67,deform=tip_shape)
    m.loft(toe if m.mid else [toe[0],toe[3],toe[5],toe[-1]],leather,LEATHER,n=22,m=2,power=.73,deform=tip_shape)
    if not m.mid:return
    m.loft([(.042,.076,.152,x,-.050),(.050,.076,.152,x,-.05),(.053,.072,.15,x,-.049)],"73543b",LEATHER,n=23,m=1,power=.69,deform=tip_shape)
    if m.close:
        for i in range(7):
            z=.069-i*.036
            y=.006+.013*smooth(-.143,-.195,z)
            m.oval((x,y,z),(.057 if i in (0,6) else .068,.00565,.014),"272322",SOLE,n=10,rows=4,power=.3)
        m.tube([(x-.061,.052,-.14),(x-.045,.091,-.145),(x,.104,-.145),(x+.045,.091,-.145),(x+.061,.052,-.14)],.0023,rgb(leather)*.59,LEATHER,steps=3)
        for j in range(5):
            y=.105+.021*j
            z=-.123+min(j,3)*.020
            if j==4:z=-.064
            m.tube([(x-.03,y,z),(x,y+.004,z-.01),(x+.03,y+.013,z)],.00277,"aa805d",LEATHER,n=5)
            m.tube([(x+.03,y,z),(x,y+.005,z-.011),(x-.03,y+.013,z)],.0029,"a77c55",LEATHER,n=5)
            for sign in [-1,1]:m.oval((x+.03*sign,y+.006,z+.001),(.0047,.0045,.004),IRON,METAL,n=6,rows=4)
    m.base=5 if s==-1 else 8
    m.loft([(.15,.067,.069,x,.003),(.177,.070,.070,x,.003),(.194,.066,.068,x,.003),(.207,.069,.08,x,.002),(.24,.071,.08,x+.002*s,.003),(.279,.077,.08,x,.004),(.285,.078,.083,x,.001),(.299,.073,.077,x,0.)],leather,LEATHER,n=18,m=1)
    m.loft([(.246,.074,.084,x,.002),(.265,.079,.085,x,.003),(.279,.079,.083,x,.002)],"44342a",LEATHER,n=17,m=1)
    if m.close:
        m.seam((x,.281,.004),.079,.083,"9c805f",LEATHER,r=.0028,n=19)
        harness_buckle(m,(x+s*.074,.262,-.017),.034,.023,m.base,angle=-s*1.24,metal="987c5b")

def legs(m,s,p):
    thigh=4 if s==-1 else 7
    yoke=(thigh+1,thigh,.418,.559)
    x=s*.105
    fabric=p['trouser']
    cut=block(m,p)
    knee,calf=cut.knee*.0005,cut.calf*.0005
    # The built-up trousers still follow the common boot, ankle and knee.
    # Only the amount of material on either side of the bones changes.
    upper=cut.hip*.000215
    def crease(x,y,z,t,a,b,cx,cz):
        v=s*a
        loosen=.5+.21*s+.34*m.seed
        # Creases radiate out of the knee, flatten across the patella, and
        # collect where the gaiter squeezes the trouser into the boot.
        r=.0
        r+=.0067*fold(y-.298+.018*v-.029*b,.012)
        r+=.0061*fold(y-.343-.023*v-.018*b,.014)*(.72+.29*v)
        r+=.0058*fold(y-.405+.037*v+.024*b,.014)*(.75-.29*v)
        r+=.0051*fold(y-.438-.026*v,.010)*(.64+.36*b)
        r+=.0074*fold(y-.499+.027*v+.023*b,.016)*(.53-.52*b)
        r+=.0058*fold(y-.536-.03*v+.036*b,.013)*(.66-.28*v)
        r+=.0086*fold(y-.592+.071*v-.021*b,.021)*(.73+.23*v)
        r+=.0032*np.sin(11*t+8*y+loosen)*smooth(.52,.66,y)
        r+=.0029*np.cos(7*t-5*y-loosen)*smooth(.54,.33,y)
        r*=smooth(.213,.288,y)
        r*=.74+.07*np.sin(6*t+loosen)+.058*np.cos(5*t+19*y)
        shin=bump(y,.383,.049)
        patella=bump(y,.481,.042)
        quad=bump(y,.629,.093)*smooth(.67,.26,y)*2.
        # Shallow, flatter fronts on the shins, displaced calf behind.
        # The inner seam and the outside crease no longer read as a
        # pair of cylindrical legs cut to the exact same diameter.
        back=smooth(.15,-.94,b)
        front=smooth(.1,.95,b)
        r+=.0057*shin*back*(1.-.3*v)
        r+=.0043*patella*front-.0036*patella*back
        r+=.0036*quad*front*(1.+.21*v)
        sx=s*(.0024*bump(y,.292,.039)-.0047*patella+.0029*shin)
        px=x+a*r+sx
        pz=z-b*r-.0053*patella
        # On the seat the back of the thigh spreads across the cushion.
        # A rear contact plane compensates the real passenger height.
        # Seat y is 98 mm below the joint. The femur pitches by 1.499 rad.
        if cut.seated:
            contact=(.098/cut.seat_scale+.07174*(y-.9))/.99742
            load=smooth(.586,.715,y)*smooth(.956,.899,y)
            width=np.clip((px-cx)/np.maximum(.001,upper),-1.25,1.25)
            flat=contact+.0009-.013*width**4-.017*width**6
            blend=load*smooth(.154,.86,-b)
            pz+=(flat-pz)*blend
            px+=.0067*a*back*load
        return px,y,pz
    levels=[
      (.134,.056,.064,x,.001),(.226,.061,.071,x,.002),(.267,.071,.077,x,.004),
      (.288,.076,.081,x,.005),(.309,calf+.002,calf+.007,x,.007),
      (.334,calf-.002,calf+.006,x,.008),(.363,calf,calf+.011,x,.007),
      (.403,calf-.003,calf+.006,x,-.002),(.436,knee-.005,knee+.002,x,-.006),
      (.463,knee-.002,knee+.008,x,-.012),(.478,knee,knee+.009,x,-.012),
      (.497,knee-.001,knee+.01,x,-.009),(.516,knee-.003,knee+.011,x,-.005),
      (.542,knee,knee+.016,x,-.003),(.583,.55*knee+.45*upper,upper+.007,x,-.003),
      (.68,upper,upper+.016,x,-.002),(.76,upper+.004,upper+.018,x,0.),
      (.852,upper+.011,upper+.021,s*.1,.003),(.96,upper+.008,upper+.018,s*.098,.002)]
    # Conceal the top of the insulated trousers under the skirt even as
    # the knee swings forward. Long greatcoats need a wider swept envelope.
    hem=cut.hem*.001
    ease=.185 if cut.seated else .326
    # As the thigh swings out, reserve room inside the padded hem.
    # The corner near the upper outside thigh needs the most clearance.
    begin=hem-(.052 if p['coat']=='padded' else .026)
    levels=[(y,r*(1.-ease*smooth(begin,hem+.058,y)),
             d*(1.-ease*smooth(begin,hem+.053,y)),
             x-s*.007*smooth(begin,hem+.037,y),z) for y,r,d,x,z in levels]
    if m.lod==1:levels=levels[1::2]+[levels[-1]]
    if m.lod==2:levels=[levels[j] for j in [0,3,10,15,18]]
    m.loft(levels,fabric,TWEED,yoke,n=25,m=3,power=.89,deform=crease)
    v,n,color,_,_,_,_=m.groups[-1]
    color[:,:3]*=(1.-.14*smooth(.477,.27,v[:,1])+.086*bump(v[:,1],.49,.076))[:,None]
    if m.close:
        tube=v.reshape(-1,25,3)
        rail=tube[:,int(s*6),:]
        rail=rail[(rail[:,1]>.271)&(rail[:,1]<.736)]
        m.tube(rail,.00131,rgb(fabric)*.735,WOOL,yoke,n=5)
        if p['coat'] in ('work','shear'):
            # Reinforcement is sewn to the same knee triangles as the
            # trousers. A rigid badge used to jut out through the lap.
            ids=np.where((tube[:,0,1]>.414)&(tube[:,0,1]<.567))[0]
            cols=np.arange(-3,4)
            patch=tube[ids][:,cols]
            radial=n.reshape(tube.shape)[ids][:,cols]
            u,h=grid(cols/3.,np.linspace(-1.,1.,len(ids)))
            inset=(1.-u**4)*(1.-h**4)
            layer=patch+radial*(.0013+.0021*inset)[...,None]
            ink=fade(fabric,.872+.052*inset+.031*np.sin(h*11.))
            sewn_sheet(m,layer,ink,CLOTH,yoke,normal=radial,depth=.0024,
                       stitch=rgb(fabric)*.723)
            for j in [len(layer)//3,2*len(layer)//3]:
                rim(m,layer[j],.00108,rgb(fabric)*.704,CLOTH,yoke)
    boot(m,s,p)


class Outerwear:
    """Raglan construction. Front, back and sleeves terminate at exactly the
    same vertices along both armholes. Lifting a hand cannot open the seam.
    """
    UNDERARM=1.3
    COLLAR=1.497

    def __init__(self,m,p):
        self.m,self.p=m,p
        self.kind=p["coat"]
        self.main=rgb(p["body"])
        self.panel=rgb(p["panel"])
        self.trim=rgb(p["trim"])
        self.work=self.kind in ("shear","work")
        self.long=self.kind in ("great","long")
        self.padded=self.kind=="padded"
        self.fabric=WOOL if self.long else CLOTH
        self.belt=p["belt"]
        self.young=p["young"]
        self.block=block(m,p)
        self.hem=self.block.hem*.001
        self.waist=self.block.belt
        self.sw=self.block.chest/409.
        self.shape=.862 if self.work else .903
        self.wear=.051+.037*(1.+math.sin(m.seed*2.784))
        self.phase=1.972*m.seed
        self.side=-1 if m.seed%2 else 1
        self.front_n=m.select(35,17,9)
        self.arm_n=m.select(40,20,12)
        self.enclosure=m.select(86,26,10)
        self.levels=self.block.body(self.kind)
        self.calc=PchipInterpolator(self.levels[:,0],self.levels[:,1:],axis=0)

    def profile(self,y):
        row=self.calc(np.clip(y,self.hem,self.COLLAR))
        return row[...,0],row[...,1],row[...,2]

    def shape_at(self,t,y,extra=.0,details=False):
        t,y=np.broadcast_arrays(t,y)
        rx,rz,cz=self.profile(y)
        a=tpow(np.sin(t),self.shape)
        b=tpow(np.cos(t),self.shape)
        x=rx*a
        z=cz-rz*b
        phase=self.phase
        # Gather at the belt and drag diagonally from the armhole.
        waist=bump(y,self.waist+.064,.128)
        armpit=bump(y,1.285,.128)
        hem=smooth(1.,self.hem,y)
        rad=.0027*np.sin(7*t+phase+3*y)*bump(y,1.24,.246)
        rad+=.0045*np.cos(11*t+.61*phase+np.sin(4*t+7*y))*hem
        rad+=.0023*np.sin(19*t+.46*phase+4*y)*hem
        rad+=.0039*np.cos(17*t+.75*np.cos(3*t+phase)+9*y)*waist
        rad+=.0029*np.cos(26*t+np.cos(4*t+phase)+13*y)*waist
        tx=np.abs(x)
        bend=.011*np.sin(t*3+phase)
        rad+=.0048*fold(y-self.waist-.097-.33*tx-bend,.015)*(.71+.24*a)*waist
        rad+=.0061*fold(y-1.195-.42*tx+.036*b+bend,.016)*(.65-.25*a)*armpit
        rad+=.0053*fold(y-1.288-.396*tx+.018*a-.025*b,.013)*armpit*smooth(.061,.175,tx)
        rad+=.0049*fold(y-1.326-.193*tx+.036*b+.021*a,.014)*armpit*tx*4.
        # Fabric pulled toward the stand and released across the pectoral.
        # Taper the folds before either raglan cut, keeping the original
        # vertices where the sleeve and body meet.
        if self.m.mid:
            tension=smooth(.19,.88,b)*smooth(.159,.119,tx)*bump(y,1.373,.111)
            rad+=tension*(.0035*fold(y-1.327-.584*tx+.012*a,.0097)
                       +.0029*fold(y-1.401-.22*x+.009*np.cos(19.*t+phase),.012))
            if self.belt:
                rad+=.0029*fold(y-self.waist-.062+.031*np.sin(t*3.+phase),.009)*waist
        # A turned ribcage and a pair of shoulder blades under the coat.
        # Keep the broad back under the load, and an easier hollow above
        # the waist where the belt has gathered the excess cloth.
        back=smooth(.09,.9,-b)
        front=smooth(.09,.89,b)
        rad+=.0074*back*bump(y,1.325,.109)*bump(tx,.081,.063)
        rad-=.0041*back*bump(y,1.182,.219)*bump(tx,0.,.028)
        rad+=.0058*back*bump(y,.912,.104)*bump(tx,.088,.058)
        rad+=.0046*front*bump(y,1.339,.078)*bump(tx,.071,.064)
        rad-=.0034*front*bump(y,1.391,.078)*bump(tx,.0,.03)
        if self.young:
            rad+=.0073*bump(y,1.283,.07)*bump(tx,.074,.071)*front
        # Quilting is a stitched depression with wide convex chambers.
        pinch=.0
        if self.padded:
            phase_y=(y+.024*a*a+.012*np.sin(2*t+phase*.24)+.014*a+.026*tx)*TAU/.103
            pinch=(.5+.5*np.cos(phase_y))**6
            rad+=(.0026-.0071*pinch)*smooth(1.463,1.365,y)
        offset=y-self.waist
        gather=smooth(.046,.019,offset)*smooth(-.052,-.025,offset)
        if self.belt:rad*=1.-.91*gather
        rad*=smooth(self.COLLAR,1.441,y)
        # The skirt hangs a little lower in back. No waist wobble under
        # buckles, and no height discontinuity at the sleeve junction.
        bottom=(.0045*np.cos(t*6+phase)+.0057*a+.0054*b)*hem
        slope=.001*self.block.fall*smooth(.061,.211,tx)
        slope*=smooth(1.283,1.438,y)*smooth(1.497,1.457,y)
        pts=xyz(x+(rad+extra)*a,y+bottom-slope,z-b*(rad+extra))
        if not details:return pts
        dusty=smooth(self.hem+.132,self.hem,y)
        bleach=bump(y,1.431,.061)*.052
        light=1.+bleach-dusty*.145+.055*np.sin(5*t+phase)*dusty
        light+=.038*np.cos(4*t+11*y+phase)+.024*np.sin(19*y-7*t)
        light+=np.clip(rad*5.1,-.12,.076)-.117*pinch
        light-=.14*smooth(1.379,1.484,y)*smooth(.183,.078,tx)
        if self.belt:
            light-=.115*bump(y,self.waist+.006*np.sin(t+phase),.034)
        # The dye has polished flat around the cuffs, flap and seams.
        light+=.029*bump(y,1.05,.018)*(.25+.75*np.sin(9*t+phase)**2)
        col=fade(self.main,light)
        if self.work and self.kind!="shear":
            col=mix(col,self.panel,smooth(1.348,1.365,y+.027*a*a)*.83)
        return pts,col

    def facing(self,x,y,lift=0.):
        # Fit to the actual deformed shell, including tension folds.
        rx,_,_=self.profile(y)
        t=np.arcsin(tpow(np.clip(x/rx,-.995,.995),1./self.shape))
        q=self.shape_at(t,y)
        return xyz(x,q[...,1],q[...,2]-lift)

    def normal(self,x,y):
        p=self.facing(x,y)
        return norm(np.cross(self.facing(x,y+.004)-self.facing(x,y-.004),
                             self.facing(x+.004,y)-self.facing(x-.004,y)))

    def button_point(self,x,y):
        """Pick the outermost real triangle under the centre of a button.
        The facing is asymmetrical, so a fixed Z offset left one row of the
        double-breasted coat hanging loose, especially in the seated pose.
        """
        target=self.facing(x,y)
        best=target.copy()
        best[2]+=.016
        for sheet in (self.front_grid,self.closure_grid):
            yy=sheet[:,sheet.shape[1]//2,1]
            k=np.searchsorted(yy,target[1])
            local=sheet[max(0,k-3):k+3]
            if len(local)<2:continue
            a,b,c=local.reshape(-1,3)[faces(*local.shape[:2],False)].transpose(1,0,2)
            ab,ac,delta=b-a,c-a,target-a
            def det(p,q):
                return p[:,0]*q[:,1]-q[:,0]*p[:,1]
            denom=det(ab,ac)
            valid=np.abs(denom)>1.e-11
            denom=np.where(valid,denom,1.)
            u,v=det(delta,ac)/denom,det(ab,delta)/denom
            valid&=(u>=-1.e-6)&(v>=-1.e-6)&(u+v<1.000001)
            if np.any(valid):
                hit=a[:,2]+ab[:,2]*u+ac[:,2]*v
                best[2]=min(best[2],hit[valid].min())
        if best[2]>target[2]+.011:return target
        return best

    def arm_join(self,t):
        # sin(t) rises from the axilla to the collar. cos(t) gives the
        # front and back cut lines, with the same points at both ends.
        t=np.asarray(t)
        h=.5+.5*np.sin(t)
        y=self.UNDERARM+h*(self.COLLAR-self.UNDERARM)
        edge=math.pi*.5-np.cos(t)*(.574+.201*h)
        return edge,y

    def shell(self):
        m=self.m
        # The first and last upper rows come directly from the two ends
        # of the sleeve ring. No independent overlapping shoulder sphere.
        cols=np.linspace(-1.,1.,self.front_n)
        phi=np.linspace(-math.pi*.5,math.pi*.5,self.arm_n//2+1)
        end,y=self.arm_join(phi)
        ylo=np.linspace(self.hem,self.UNDERARM,self.enclosure)
        if m.close:
            ylo=np.unique(np.r_[ylo,self.levels[self.levels[:,0]<self.UNDERARM,0]])
        yy=np.r_[ylo[:-1],y]
        half_angle=np.r_[np.full(len(ylo)-1,math.pi*.5),end]
        t=half_angle[:,None]*cols[None,:]
        for rear in (False,True):
            theta=t+(math.pi if rear else 0.)
            angle,height=np.broadcast_arrays(theta,yy[:,None])
            pts,c=self.shape_at(angle,height,details=True)
            if not rear:self.front_grid=pts
            uv=np.stack([t*.185,height],axis=-1)
            m.surface(pts,c,self.fabric,"coat",uv=uv,wrap=False)
            if m.close:
                rim(m,pts[1],.0022,self.main*.79,self.fabric,"coat")
                rim(m,pts[2],.00107,self.main*1.136,self.fabric,"coat")
                if rear:
                    for sign in (-1,1):
                        # Twin back darts feeding into a shallow walking vent.
                        height=np.linspace(self.hem+.025,1.466,58)
                        a=math.pi+sign*(.541+.13*bump(height,1.337,.155)
                                              -.082*smooth(.994,self.hem,height))
                        rail=self.shape_at(a,height,.0015)
                        rim(m,rail,.00178,self.main*.716,self.fabric,"coat")
                        rim(m,self.shape_at(a+sign*.021,height,.001),.00075,
                            self.main*1.186,self.fabric,"coat")
        if m.close:
            for s in (-1,1):
                h=np.linspace(self.hem+.011,self.UNDERARM,42)
                rim(m,self.shape_at(s*math.pi*.5,h,.001),.00162,
                    self.main*.686,self.fabric,"coat")

    def make(self):
        m=self.m
        m.base="coat"
        self.shell()
        if m.mid:
            self.frontage()
            if self.belt:self.cinch()
            self.pockets()
        self.scarf()
        if self.p["hood"]:self.hood()
        for s in (-1,1):
            legs(m,s,self.p)
            self.sleeve(s)
            hand(m,s,self.p)


    def sleeve(self,s):
        m=self.m
        bone=10 if s<0 else 13
        # Slightly different inset for short coats, heavy layers and sleeves
        # covering a narrow forearm. The skeleton is unchanged.
        cut_block=self.block
        # The hand, cuff fastening and wrist frame stay exactly on their
        # previous cut. Forearm, biceps and trapezius have separate sizing.
        cuff_scale=self.p["width"]**.94*(.953 if self.padded else .889 if self.long else .929)
        arm_r=cut_block.arm*.0005
        fore_r=cut_block.forearm*.0005
        shoulder_r=cut_block.cap_half
        shoulder_mid=shoulder_r-arm_r
        unit=m.select(50,19,10)
        cap_count=m.select(20,10,6)
        t=circles(self.arm_n)
        phase=1.7*s+self.phase
        cuff_top=.884
        t=np.round(t,14)
        a,b=np.sin(t),np.cos(t)
        across=np.clip(a,.0,1.)
        rp=np.array([
            [.818,.046,.051,.304,-.050],[.829,.055,.058,.304,-.047],
            [.844,.058,.062,.303,-.044],[.875,.060,.065,.302,-.036],
            [.885,.061,.066,.301,-.035],[.894,.070,.074,.301,-.031],
            [.912,.073,.075,.299,-.026],[.951,.070,.074,.297,-.017],
            [.991,.076,.080,.292,-.009],[1.042,.079,.081,.287,.006],
            [1.086,.078,.081,.283,.018],[1.109,.08,.082,.279,.024],
            [1.144,.076,.084,.274,.024],[1.184,.075,.084,.270,.019]])
        def arm_band(u,h,d=.0):
            h,u=np.broadcast_arrays(h,u)
            radius=PchipInterpolator(rp[:,0],rp[:,1:],axis=0)(h)
            rx,rz,cx,cz=radius.transpose() if h.ndim==1 else np.moveaxis(radius,-1,0)
            outside=np.sin(u)
            face=np.cos(u)
            # Creases begin at the cuff or elbow, collide, and taper down
            # the opposite side. No equally spaced rings around the arm.
            wiggle=np.sin(3*u+phase)
            slack=.0023*np.cos(7*u+15*h+phase)+.0018*np.sin(13*u-7*h-.6*phase)
            under=.58+.42*face
            slack+=.0067*fold(h-.916+.026*outside+.006*wiggle,.011)*(.66+.32*face)
            slack+=.0062*fold(h-.952-.035*outside+.011*face,.016)*(.55-.46*face)
            slack+=.0075*fold(h-1.004+.051*outside+.014*wiggle,.014)*(.65+.31*face)
            slack+=.0073*fold(h-1.041-.024*outside-.026*face,.012)*(.72-.24*outside)
            slack+=.0088*fold(h-1.091+.034*outside+.006*wiggle,.012)*under
            slack+=.0081*fold(h-1.121-.029*outside+.011*face,.013)*under
            slack+=.0063*fold(h-1.152+.039*outside-.013*wiggle,.013)*(.58+.37*outside)
            slack*=smooth(cuff_top,.905,h)
            slack*=1.-.46*under*bump(h,1.11,.077)
            slack-=.0082*under**3*bump(h,1.105,.057)
            # The inside of the sleeve runs closer to the body above the
            # elbow. Its outside is full over the flexors and narrows
            # towards the wrist. The unchanged centre of the gloves
            # prevents a reaching gesture from drifting off the railing.
            taper=smooth(.876,.977,h)
            upper=smooth(1.013,1.182,h)
            slack*=1.-taper*(.21+.17*under)
            slack+=.0024*bump(h,.979,.048)*taper*(.4+.6*outside)
            broad=(1.-upper)*fore_r+upper*arm_r
            bicep=bump(h,1.174,.059)*np.maximum(0.,face)
            elbow=bump(h,1.104,.047)
            breadth=broad*(1.-.049*elbow-.057*bump(h,.931,.037))
            thickness=broad*(1.049+.042*elbow+.087*bicep)
            rx=rx*cuff_scale*(1.-taper)+taper*breadth
            rz=rz*cuff_scale*(1.-taper)+taper*thickness
            # Slide only the inside cloth off the armpit. Keep the actual
            # bone pivot inside the elbow even at maximum flexion.
            top_axis=np.clip(self.profile(1.193)[0]+arm_r+.0018,.224,.264)
            cx=cx-(.270-top_axis)*smooth(1.008,1.196,h)
            cz=cz-.0041*bicep+.0032*elbow
            return xyz(s*(cx+(rx+slack+d)*outside),
                       h+.0034*wiggle*smooth(.89,.95,h),cz-(rz+slack+d)*face)

        low=np.linspace(rp[0,0],rp[-1,0],unit)
        if m.close:
            # Avoid two rings fractions of a millimetre apart at an anchor.
            low=low[np.min(np.abs(low[:,None]-rp[None,:,0]),axis=1)>.0027]
            low=np.unique(np.r_[low,rp[:,0]])
        angle,h=grid(t,low)
        lower=arm_band(angle,h)
        # The sleeve cap fans out from the very same curves as the front
        # and back patterns, then turns over the shoulder into the biceps.
        cut,head_y=self.arm_join(t)
        head=self.shape_at(s*cut,head_y)
        # A real underarm gusset. The old cut left 20+ loops in a 4 cm
        # axilla, forcing one link to stretch more than tenfold on a reach.
        # Raise the armhole and spread its easing over a long convex path.
        inside=smooth(-.31,-.975,a)
        # A cubic meridian goes straight from the biceps ring to the
        # shared cut. Tangents fan over the deltoid and shorten in the
        # axilla. There are no intermediate horizontal ledges to invert
        # when someone points down the track.
        start=lower[-1]
        rise=head[:,1]-start[:,1]
        # The cap turns down over the acromion before it meets the sleeve.
        # A single round radius here makes even a light coat look inflated.
        # Across the side a shallow first curve straightens the upper arm;
        # the second sets the slope from the shoulder towards the neck.
        fall=cut_block.fall*.001
        upper_depth=cut_block.depth*.000324
        first=xyz(s*(shoulder_mid+.017+arm_r*a-.026*across**2),
                  start[:,1]+rise*(.377+.31*across**2)-fall*across*.53,
                  .013-upper_depth*b)
        last=xyz(s*(shoulder_mid+.003+arm_r*a+.012*across**2),
                 head[:,1]-rise*(.203-.099*across**2)-fall*across,
                 .003-upper_depth*1.04*b)
        for control,f in [(first,.339),(last,.718)]:
            reverse=start*(1.-f)+head*f
            reverse[:,0]-=s*.0047
            control[:]=control*(1.-inside[:,None])+reverse*inside[:,None]
        q=np.linspace(0.,6.,cap_count+1)[1:]
        t0=q[:,None,None]/6.
        shoulder=(1.-t0)**3*start+3.*(1.-t0)**2*t0*first+3.*(1.-t0)*t0**2*last+t0**3*head
        u,v=grid(t,q)
        ax=np.sin(u)
        fx=np.cos(u)
        # Taut across the shoulder blade, pulled down in the axilla.
        falls=.0044*fold(v-1.65+.64*ax+.37*fx,.255)*(.5+.46*fx)
        falls+=.0044*fold(v-2.1-.72*ax+.43*fx,.316)*(.67-.32*ax)
        falls+=.0055*fold(v-3.13+.47*ax-.21*fx,.35)*smooth(.7,-.81,ax)
        falls+=.0019*np.sin(9*u+.93*v+phase)
        falls+=.0033*fold(v-3.64-.45*ax+.46*fx,.304)*smooth(-.24,.74,ax)
        falls*=smooth(0.,.69,v)*smooth(5.4,3.8,v)*(.78-.69*inside)
        shoulder+=xyz(s*ax*falls,falls*.46*smooth(.1,.79,ax),-fx*falls)
        shell=np.concatenate([lower,shoulder])
        heights=np.vstack([h,1.184+v*.062])
        grain_angle=np.mod(t+.5*math.pi,TAU)-.5*math.pi
        uv=np.stack([np.broadcast_to(grain_angle*.081,heights.shape),heights],axis=-1)
        base_tone=self.panel if self.kind=="work" else self.main
        tint=mix(self.main,base_tone,.57*smooth(1.247,1.288,heights))
        wear=.085*bump(heights,1.12,.060)*smooth(.30,-.90,np.cos(t))
        wear+=.047*np.cos(5*t+11*heights+phase)+.027*np.cos(9*t-8*heights)
        wear+=.054*bump(heights,1.393,.065)-self.wear*bump(heights,.914,.061)
        # Follow the existing weighted cap surface. A change of nap
        # defines the seam, without moving a single shoulder vertex.
        wear+=.047*bump(heights,1.406,.044)*np.sin(8*t+51*heights+phase)
        wear-=.071*bump(heights,1.53,.021)+.034*bump(heights,1.233,.078)
        wear+=.041*bump(heights,.939,.048)*np.sin(129*heights+3.*t)
        tint=fade(tint,1.+wear)
        outward=xyz(s*np.sin(t),.23,-np.cos(t))
        # Let every visible layer inherit the main cut's two influences.
        # This includes the rolled cuff, badge, elbow patch and piping.
        first=len(m.groups)
        phase_map=sleeve_phase(shell,len(low)-1,bone)
        m.surface(shell,tint,self.fabric,bone,uv=uv,out=outward)
        if m.mid:
            self.sleeve_trim(s,bone,arm_band,head,shoulder,shell,t,phase,
                             len(low),grain_angle,outward)
        attach_sleeve(m,first,bone,shell,phase_map)

    def sleeve_trim(self,s,bone,arm_band,head,shoulder,shell,t,phase,
                    lower_count,grain_angle,outward):
        m=self.m
        cap_count=len(shoulder)
        # Raglan seam following the same ring as the shoulder attachment.
        rim(m,head,.00196,self.main*.741,self.fabric,1,closed=True,axis=SIDE)
        if m.close:
            # Soft piping on the outer seam and a thin run of thread.
            rail_id=int(round(self.arm_n*.281))
            end=lower_count+cap_count-1
            for k,width,tone in [(0,.00118,.844),(1,.00066,1.084)]:
                idx=rail_id+k
                line=shell[:end,idx,:]
                # Fade the piping into the gusset in the crook of the
                # elbow. A rigid dark line there reads as a twisted arm.
                edge=.4+.6*smooth(end,end-5,np.arange(end))
                edge*=1.-.82*bump(line[:,1],1.08,.117)
                m.tube(line,width*edge,self.main*tone,self.fabric,bone,n=5)
            seam=shoulder[-2] if cap_count>=6 else head
            topstitch(m,seam,mix(self.main,"e6c8a1",.129),self.fabric,1,
                      pitch=.0058,gauge=.00076,closed=True)
        kind=LEATHER if self.work else TWEED
        cuff=self.main*.77 if self.kind=="shear" else self.panel
        c=np.array([.818,.822,.828,.84,.852,.864,.877,.883,.886])
        out=np.array([.001,.008,.009,.008,.008,.007,.0065,.007,.0025])
        ca,ch=grid(t,c)
        cuff_pts=arm_band(ca,ch,out[:,None])
        # Close the end of the sleeve inward against the ribbed glove cuff.
        m.surface(cuff_pts,fade(cuff,1.+.04*np.cos(5*ca+phase)),kind,bone+1,
                  uv=np.stack([np.broadcast_to(grain_angle,t.shape)[None,:]+.0*ca,ch],axis=-1)*np.array([.065,1.]),out=outward)
        facing=cuff_pts[0].copy()
        facing[:,0]=s*.304+.69*(facing[:,0]-s*.304)
        facing[:,2]=-.052+.73*(facing[:,2]+.052)
        facing[:,1]-=.001
        m.surface(np.stack([facing,cuff_pts[0]]),cuff*.612,kind,bone+1,out=-UP)
        if self.kind=="great":
            u,y=grid(t,[.872,.878,.881])
            m.surface(arm_band(u,y,.0098),self.trim*.77,WOOL,bone+1,out=outward)
        if m.close:
            for row in [2,6]:
                rim(m,cuff_pts[row],.00112,mix(cuff,"bca17a",.271),kind,
                    bone+1,closed=True,axis=UP)
            # The keeper is stitched directly to the cuff instead of
            # hovering in front of it when the wrist is flexed.
            a=np.linspace(.49,2.34,15)
            p=arm_band(a,.853+.004*np.sin(a),.011)
            welt(m,p,.022,.006,self.p["strap"] if self.work else cuff*.9,
                 kind,bone+1,normal=SIDE*s,stitch=mix(cuff,"c2a471",.36))
            center=arm_band(1.34,.856,.0138)
            stud(m,center,[s,.0,-.24],.0078,BRASS,bone+1,horn=not self.work,backing=cuff)
            if self.work:
                # Reinforced leather, shaped to the elbow instead of a rigid oval.
                x,y=grid(np.linspace(-1.,1.,13),np.linspace(-1.,1.,23))
                a=2.982+.727*x*(1.-.415*y**6)
                h=1.103+.073*y
                # The leather lies flat at the stitched rim. A constant
                # front normal used to leave a dark ledge along the sides
                # when the foreman bent a sleeve across the chest.
                rim_h=(1.-x**6)*(1.-y**6)
                patch=arm_band(a,h,.00141+.00128*rim_h)
                radial=norm(np.stack([s*np.sin(a),.0*h,-np.cos(a)],axis=-1))
                patch_tone=mix(self.main*.875,"6c624b",.105)
                sewn_sheet(m,patch,patch_tone,LEATHER,bone,normal=radial,depth=.00158,
                           stitch=self.main*1.056)
        if self.p["badge"] and s<0:
            # A woven sleeve shield with the ridge and rails of North station.
            # The patch and insignia use the same sampled cap coordinates.
            ref=1.58
            def on_cap(x,y,lift):
                # Cubic interpolation is unnecessary here. Interpolating the
                # actual garment facets also works at the middle LOD.
                a=math.pi*.5-.127+.45*x
                j=(a*self.arm_n/TAU)
                i=np.clip((ref+.81*y)*cap_count/6.-1.,.0,cap_count-1.001)
                i,j=np.broadcast_arrays(i,j)
                ir=i.astype(int)
                ic=j.astype(int)
                ha,hb=(i-ir)[...,None],(j-ic)[...,None]
                p=(1-ha)*((1-hb)*shoulder[ir,ic]+hb*shoulder[ir,ic+1])
                p+=ha*((1-hb)*shoulder[ir+1,ic]+hb*shoulder[ir+1,ic+1])
                return p+SIDE*s*lift
            x,y=grid(np.linspace(-1.,1.,11),np.linspace(-1.,1.,9))
            patch=on_cap(x*(1.-.31*smooth(-.43,-1.,y)),y,.0024)
            sewn_sheet(m,patch,self.trim*.888,CLOTH,bone,normal=SIDE*s,
                       stitch=mix(self.trim,"e9d9ab",.41))
            if m.close:
                for xy in [[(-.63,-.02),(-.22,.43),(.02,.101),(.27,.298),(.63,-.04)],
                           [(-.53,-.23),(.0,-.23),(.53,-.23)],
                           [(-.37,-.39),(.0,-.39),(.37,-.39)]]:
                    x,y=np.asarray(xy).T
                    m.tube(on_cap(x,y,.0032),.00161,"dac9a1",WOOL,bone,n=5)

    def frontage(self):
        m=self.m
        double=self.kind=="great"
        k=self.hem
        # The overlapping edge has an actual folded return. It follows
        # every crease and carries the same bone weights as the shell.
        u,h=grid(np.linspace(-1.,1.,m.select(7,4,3)),
                 np.linspace(k+.004,1.413,m.select(96,22,9)))
        if double:
            # Keep the opening on the outer side of the actual button
            # row. A straight placket used to run across the exposed edge
            # of several buttons as the coat narrows at the waist.
            offset=smooth(1.144,1.376,h)
            x=-.067-.054*offset+.021*u+.0011*np.sin(9*h+self.phase)
        else:
            edge=-.008
            x=edge+.023*u+.005*np.sin(9*h+self.phase)+.002*np.cos(23*h)
        depth=.0046+.0022*(1.-u*u)
        if self.belt:depth*=1.-.64*bump(h,self.waist,.046)
        pts=self.facing(x,h,depth)
        self.closure_grid=pts
        plum=self.main*.925
        sewn_sheet(m,pts,fade(plum,.985+.093*u**4),self.fabric,"coat",
                   depth=.006,stitch=self.main*.788)
        if m.close:
            topstitch(m,pts[:,1],mix(self.main,THREAD,.235),self.fabric,"coat",
                      gauge=.00082,pitch=.0059)
            if self.work:
                # Weathered zipper tape, teeth, slide and pull.
                rail=pts[-34:,-1,:]
                welt(m,rail,.009,.0033,"50473c",LEATHER,"coat")
                for pt in rail[::2]:
                    m.oval(pt+FWD*.0027,[.0038,.00168,.0014],"968366",METAL,
                           "coat",n=6,rows=3,power=.57)
                at=rail[-13]
                m.oval(at+FWD*.004,[.007,.009,.0034],"9e8560",METAL,
                       "coat",n=12,rows=6,power=.43)
                m.tube([at+(.0,.0,-.004),at+(.004,-.014,-.013),
                        at+(.006,-.038,-.011)],.0034,"513625",LEATHER,"coat",n=6)
        if self.long or self.kind=="shear":
            self.lapels()
        if double:
            ys=[.721,.854,.961,1.113,1.209,1.301,1.377]
            for sign in (-1,1):
                for y in ys:
                    # Buttons widen toward the shoulders.
                    x=sign*(.067+.054*smooth(1.144,1.376,y))
                    if y>1.306:continue
                    normal=self.normal(x,y)
                    pos=self.button_point(x,y)+normal*.00146
                    stud(m,pos,normal,.0108,"b08b53","coat",enamel="775733",backing=self.main)
                    if m.close and sign<0:
                        run=np.linspace(x-.009,x+.017,8)
                        slit=np.stack([self.button_point(t,y) for t in run])+FWD*.00054
                        rim(m,slit,.00104,self.main*.477,CLOTH,"coat")
                        topstitch(m,slit+UP*.0014,self.main*1.116,CLOTH,"coat",pitch=.0028)
        else:
            for y in np.arange(k+.086,1.323,.098):
                if self.belt and abs(y-self.waist)<.049:continue
                x=edge+.005*math.sin(9*y+self.phase)+.002*math.cos(23*y)
                normal=self.normal(x,y)
                stud(m,self.button_point(x,y)+.00091*normal,normal,
                     .0095 if self.long else .0076,
                     "78624b" if self.long else "987c57","coat",
                     horn=self.long or self.padded,backing=self.main)

    def lapels(self):
        m=self.m
        shear=self.kind=="shear"
        cloth=FUR if shear else TWEED
        tone=self.panel*.92 if shear else mix(self.main,self.panel,.696)
        for sign in (-1,1):
            # Short peaked notches are separate from the scarf. The inner
            # end disappears into the overlap, the outer tips turn back.
            overlap=1. if sign==self.side else .0
            bottom=1.228+.028*(1.-overlap)
            yy=np.array([bottom,1.322,1.367,1.379,1.388,1.405,1.431,1.471])
            outer=np.array([.015,.092,.132,.143,.102,.14,.133,.098])*sign
            inner=np.array([.002,.011,.019,.025,.03,.039,.054,.073])*sign
            across=.72+.28*self.sw
            outer*=across
            inner*=across
            v=np.linspace(0.,7.,m.select(29,8,6))
            q=np.linspace(.0,1.,m.select(11,6,3))
            u,h=grid(q,PchipInterpolator(np.arange(8),yy)(v))
            inside=PchipInterpolator(np.arange(8),inner)(v)
            outside=PchipInterpolator(np.arange(8),outer)(v)
            x=inside[:,None]*(1.-u)+outside[:,None]*u
            turn=np.sin(u*math.pi)
            # A convex roll sewn down on the inside, with the turned tip
            # lying against its backing. The gorge softens under the scarf.
            pressure=bump(h,1.435,.038)*smooth(.032,.111,np.abs(x))
            roll=.0021+.006*u+.0104*turn+.0017*overlap
            roll+=.0017*fold(h-1.343+.175*sign*x+.015*u,.009)*turn
            roll-=.0027*pressure*turn
            if shear:
                roll+=.0037+.0025*np.sin(31*u+160*h)*turn
            lift=roll*smooth(bottom-.026,bottom+.037,h)*smooth(1.494,1.426,h)
            pts=self.facing(x,h,lift)
            glaze=.83+.16*turn+.14*u-.063*np.sin(4*u+32*h)-.071*pressure
            sewn_sheet(m,pts,fade(tone,glaze),cloth,"coat",depth=.016 if shear else .012,
                       stitch=tone*.825)
            if m.close:
                topstitch(m,pts[:,-2],mix(tone,THREAD,.228),cloth,"coat",
                          pitch=.0045,gauge=.00078)
                if shear:
                    fur_edge(m,pts[:,-1],FWD,tone,"coat",.0057,seed=21+sign)
                elif self.kind=="great":
                    # Narrow red felt inset on the collar stand.
                    rim(m,pts[18:,-3],.00192,self.trim*.79,WOOL,"coat")
                    line=np.linspace(pts[10,4],pts[12,6],8)+FWD*.00053
                    rim(m,line,.00113,tone*.507,WOOL,"coat")
                    topstitch(m,line+UP*.00164,tone*1.18,WOOL,"coat",pitch=.003)

    def cinch(self):
        m=self.m
        strap=rgb(self.p["strap"])
        wide=self.kind=="great"
        h=.024 if wide else .020
        def belt(t,u,d=.0):
            y=self.waist+h*u+.005*np.sin(t+self.phase)+.0024*np.sin(2.*t)
            # The belt is compressed by its keepers and lies on the cloth.
            wear=.00074*np.cos(11.*t+self.phase+.7*u)*u**2
            return self.shape_at(t,y,.0044+.0017*(1.-u*u)+wear+d)
        a,u=grid(circles(m.select(68,30,12)),[-1.,-.92,-.7,.0,.74,.92,1.])
        p=belt(a,u)
        c=fade(strap,.919+.171*u**6+.052*np.sin(6*a+self.phase)
                     +.064*bump(a,.31,.27)*np.cos(7*u+3*a))
        m.surface(p,c,LEATHER,"coat",uv=np.stack([a*.175,u*h],axis=-1))
        for end,sign in ((0,-1),(-1,1)):
            # Return the exposed leather edge to the body instead of
            # leaving a narrow crack through which the jacket was visible.
            inner=belt(a[end],u[end],-.008)
            edge=np.stack([p[end],inner])
            m.surface(edge,strap*.621,LEATHER,"coat",out=UP*sign)
        if m.close:
            for j in [2,4]:
                topstitch(m,p[j],mix(strap,"c4a376",.46),LEATHER,"coat",
                          pitch=.0067,gauge=.00086,closed=True)
            for ang in [.61,-.64,1.23,-1.31,2.44,-2.46]:
                u=np.linspace(-1.42,1.42,9)
                q=belt(ang,u,.0033-.009*smooth(.93,1.42,np.abs(u)))
                welt(m,q,.018,.006,self.panel,TWEED,"coat",
                     normal=np.array([math.sin(ang),0.,-math.cos(ang)]),
                     stitch=mix(self.panel,"c4ad91",.284))
        at=belt(.0,.0,.0021)
        harness_buckle(m,at,.066 if wide else .059,.054 if wide else .047,
                       "coat",metal=BRASS if wide else "8b795e",belt=strap,
                       up=norm(belt(.0,1.)-belt(.0,-1.)))
        if m.close:
            tongue=belt(np.linspace(-.74,-.17,15),0.,.0034)
            welt(m,tongue,h*1.56,.0048,strap*.87,LEATHER,"coat",
                 stitch=mix(strap,"b7956a",.38))
            for t in [.244,.322,.4]:
                m.oval(belt(t,.0,.0),[.0027,.0028,.0015],"211914",
                       LEATHER,"coat",n=7,rows=4,turn=rotation(y=-t))

    def pocket(self,s,at,w,h,depth,chest):
        m=self.m
        x0,y0=at
        u,v=grid(np.linspace(-1.,1.,m.select(14,6,4)),
                 np.linspace(-1.,1.,m.select(18,6,3)))
        x=x0+w*.5*u*(1.-.114*v**8)
        y=y0+v*h*.5-.012*s*u+.002*np.sin(u*4.+self.phase)
        pocket=self.panel*.971 if chest else self.main*.953
        volume=.0015+depth*(1.-.86*u**4)*(1.-.76*v**6)
        volume+=.0033*fold(np.abs(u)-.57+.081*v,.156)*(.72-.25*v)
        volume+=.0012*np.sin(7*u+self.phase+2*v)*(1.-v*v)
        q=self.facing(x,y,volume)
        sewing=mix(pocket,"f2d7a0",.18) if self.work else pocket*1.11
        sewn_sheet(m,q,fade(pocket,.925+.076*np.sin(v*1.6+.2)),
                   self.fabric,"coat",depth=.007,stitch=sewing)
        # Overhanging rain flap. Its hinge and both corners follow the
        # same curved jacket profile as the bag below.
        u,v=grid(np.linspace(-1.,1.,m.select(15,6,4)),
                 np.linspace(.0,1.,m.select(7,4,3)))
        x=x0+w*.532*u*(1.-.07*(1.-v)**5)
        y=y0+h*(.157+.37*v+.079*u*u*(1.-v))-.012*s*u
        # The spring flap has a rolled hem and a shallow pull at the
        # button. Fit its volume to each pocket rather than using a
        # universal 32 mm shelf that stands out on a light coat.
        grip=bump(u,.0,.229)*bump(v,.326,.266)
        body=.0024+depth*(1.-.786*u**4)*(1.-.83*v**3)
        lift=body+.0052+.0025*np.sin(v*math.pi)-.0021*grip
        lift+=.00185*np.sin(self.phase+3*u+.45*s)*(1.-v)
        q=self.facing(x,y,lift)
        sewn_sheet(m,q,fade(pocket,1.056-.108*grip-.094*(1.-v)**2),self.fabric,
                   "coat",depth=.0087,stitch=pocket*.794)
        if m.close:
            topstitch(m,q[1],sewing,self.fabric,"coat",pitch=.0048,gauge=.00079)
            normal=norm(np.cross(q[3,7]-q[1,7],q[2,8]-q[2,6]))
            stud(m,q[2,7]+.00083*normal,normal,.0064,
                 "998261","coat",horn=self.padded,backing=pocket)

    def pockets(self):
        m=self.m
        for s in (-1,1):
            x=s*.000274*self.block.hip
            y=min(self.waist-.111,.925)
            if self.long or self.padded:
                line=np.linspace(-1.,1.,m.select(13,6,3))
                u=x+.044*s*line
                v=y+.045*line
                seam=self.facing(u,v,.0027+.0021*(1.-line**4))
                welt(m,seam,.024,.0096,self.main*.891,self.fabric,
                     "coat",normal=norm(np.array([.51*s,.0,-1.])),
                     stitch=self.main*1.107)
                if m.close:
                    # A shadow at the opening and short bar tacks at
                    # either end keep this from reading as a loose strip.
                    run=self.facing(u-.007*s,v+.008,.0048)
                    rim(m,run,.0017,self.panel*.641,self.fabric,"coat")
                    for sign in (-1,1):
                        dx=np.linspace(-.008,.009,6)
                        tack=self.facing(u[0 if sign<0 else -1]+s*dx,
                                         v[0 if sign<0 else -1]-dx,.0067)
                        rim(m,tack,.00134,self.main*1.092,self.fabric,"coat")
            else:
                self.pocket(s,(x,y),.105,.117,.018,False)
            if self.work or (self.padded and s<0 and self.p["carry"]!="pack"):
                # One pocket on the quilted passenger jacket, two on
                # utility clothing. The second lining is intentionally worn.
                self.pocket(s,(s*.094*self.sw,1.229),.104*self.sw,.109,.012,True)
        if self.work and m.close:
            x=np.linspace(-.144,-.061,13)*self.sw
            seam=self.facing(x,1.325,.0034)
            welt(m,seam,.020,.004,self.panel*.64,CLOTH,"coat",
                 stitch=mix(self.main,"b9a077",.36))
            for j in range(8):
                x=(-.135+.0093*j)*self.sw
                run=np.linspace(x,x+.0021+.0013*math.sin(j),5)
                h=np.linspace(1.321,1.33-.003*(j%3),5)
                rim(m,self.facing(run,h,.0059),.00113,"cbbb91",KNIT,"coat")

    def scarf(self):
        m=self.m
        short=self.kind=="great"
        s=self.p["tail"] or self.side
        tint=rgb(self.p["scarf"])
        trim=mix(tint,self.p["stripe"],.64)
        phase=self.phase
        # A close knitted underlayer rises behind the ears and scoops down
        # below the chin. Its top edge is well below the lower lip even on
        # a reader whose head is tilted down or turned to the window.
        tall=.0 if self.young else .004
        rows=m.select(16,7,4)
        n=m.select(64,26,12)
        a,v=grid(circles(n)-math.pi,np.linspace(.0,1.,rows))
        d=np.sin(a)
        f=np.cos(a)
        lip=np.sin(math.pi*v)
        radius=.064+.030*lip**.58+.004*np.cos(16*v+2*d+phase)*lip
        radius+=.0032*np.cos(6*a+8*v+phase)
        y=1.441+.084*v-.024*f+.006*d+.004*np.cos(3*a+.41)+tall
        y+=.00184*np.sin(11*a+2*v+phase)*lip
        radius-=.0034*bump(v,.85,.14)*(.5+.5*np.cos(4*a+phase))
        neck=xyz(radius*d,y,-.023-radius*f*1.014)
        m.surface(neck,fade(tint,.67+.19*lip+.049*np.cos(16*v+2*d+phase)),SCARF,
                  1,uv=np.stack([a*.096,v*.108],axis=-1))
        # Fold the innermost lip back into the collar, closing the gap at
        # the back of a tilted neck and covering the raw edge of the shell.
        throat=neck[-1].copy()
        throat[:,0]*=.684
        throat[:,1]-=.014
        throat[:,2]=-.032+(throat[:,2]+.032)*.689
        if m.mid:
            rolled_return(m,neck[-1],throat,.0057*UP,tint*.796,SCARF,1)
        else:
            m.surface(np.stack([neck[-1],throat]),tint*.612,SCARF,1,out=UP)
        # Outer coil and crossed upper fold. Each crosses the bias at a
        # different angle. Two dyed yarns share the geometry of the scarf,
        # rather than two rigid pipes encircling the wearer's head.
        offset=.018*math.sin(phase+.617)
        # Under tension one end draws up to the ear while the heavier
        # folded end slips diagonally under the opposite lapel. Vary the
        # crossing by garment without moving the chin clearance.
        bias=.29*math.sin(.87*phase+1.39)
        tucking=-.523*s+bias
        def coil(x,v,front):
            d=np.sin(x)
            f=np.cos(x)
            press=bump(x,tucking,.329)
            fall=bump(x,.492*s+bias,.648)
            twist=np.sin(x+.477*phase+v*1.228)
            if front:
                hanging=(.031 if short else .045)*np.maximum(.0,f)**2
                lift=.015*s*d+.007*np.cos(2*x-phase*.31)+.005*np.sin(5*x+phase)
                y=1.448+.077*v-.002*f-hanging*(1.-.36*v)+lift
                y+=.006*np.sin(x-.41*v+phase*.52)+offset*.23
                y+=(.013*press-.012*fall+.005*twist)*(1.-v*.69)
                base=.115+.008*v-.006*self.young
                r=base+.017*tpow(np.sin(v*math.pi),.53)
                r+=.009*fall*(1.-v)-.007*press*v
            else:
                hanging=.045*np.maximum(.0,f)**2
                y=1.447+.058*v-hanging-.016*s*d-.008*np.sin(3*x-self.phase)
                y+=.006*math.sin(phase)
                y-=.012*press+.0035*twist
                r=.110+.021*tpow(np.sin(v*math.pi),.59)-.008*self.young
                r+=.007*press-.0079*fall
            curl=np.sin(2*x+.413*phase+v*1.7)
            crossed=.19*np.sin(x-.3*phase)+.057*np.sin(4*x+phase)
            crease=fold(v-.38-crossed,.081)
            crease+=.66*fold(v-.74-.16*curl,.086)
            crease+=.44*fold(v-.239-.087*np.sin(4*x-.73*phase),.062)*fall
            crease+=.59*fold(x-tucking-.446*(v-.43),.093)*np.sin(math.pi*v)
            r+=.0048*crease+.0044*np.cos(4*x+3.6*v+phase)+.0024*np.cos(9*x+v*5)
            # Stagger the two ends of each fold and let the fabric tuck
            # underneath itself, instead of a perfect horizontal cylinder.
            r-=.029*smooth(.839,1.,v)+.017*smooth(.129,0.,v)
            r+=.006*d*s*(1. if front else -1.)
            r+=.006*np.maximum(.0,f)
            y-=.0037*crease
            y+=.0024*np.sin(8*x-phase+v*3.8)+.0012*np.cos(15*x+phase-v)
            r+=.00137*np.sin(14*x+.57*phase-v*3.6)*bump(v,.79,.31)
            # Take in the outer turns on narrow shoulders, leaving the
            # inner neck band and the clearance below the chin intact.
            r*=.632+.368*self.sw
            if front:
                limit=1.517-.022*f+.004*np.sin(2*x+phase)
                y-=smooth(.66,1.,v)*np.maximum(y-limit,.0)
            z=-.024-f*r*(1.102 if not front else 1.039)
            return xyz(r*d,y,z),crease
        for front in (False,True):
            v_rows=np.linspace(.0,1.,m.select(22 if front else 15,9,5))
            if m.close and front:
                v_rows=np.unique(np.r_[v_rows,.121,.141,.177,.188,.208,.222])
            a,v=grid(circles(n)-math.pi,v_rows)
            pts,crease=coil(a,v,front)
            edge=.968-.223*(1.-np.sin(v*math.pi))**3
            wear=.051*np.cos(3*a+v*4.+phase)+.022*np.sin(17*a+v*11.)
            c=fade(tint,edge+.081*crease+.032*np.sin(7*a+v*3+phase)+wear)
            if front:
                thread=(smooth(.117,.138,v)*smooth(.174,.16,v)
                        +.77*smooth(.18,.19,v)*smooth(.223,.21,v))
                c=mix(c,trim,thread*(.569 if self.p["tail"] else .337))
            else:c*=.861
            uv=np.stack([a*.135+.014*np.sin(2*v+a),v*.093+.017*np.cos(a+phase)],axis=-1)
            m.surface(pts,c,SCARF,1,uv=uv)
            if m.mid:
                # Roll the lower edge in under the standing collar.
                # The original coil was a one-sided sheet from below.
                lower=pts[0]
                tucked=lower.copy()
                tucked[:,0]*=.737
                tucked[:,1]+=.011
                tucked[:,2]=-.024+(lower[:,2]+.024)*.79
                rolled_return(m,lower,tucked,-UP*.0047,tint*.851,SCARF,1,across=-UP)
            if front:
                # Turn the edge in to meet the underscarf. No exposed
                # single-sided fabric lip can jut into the jaw.
                inner=neck[int(.57*(rows-1))]
                if m.mid:
                    turned=.0069+.0019*np.cos(a[0]*5+phase)
                    rolled_return(m,pts[-1],inner,UP*turned[:,None],tint*.939,SCARF,1)
                else:
                    chain=np.stack([pts[-1],(pts[-1]+inner)*.5+UP*.002,inner])
                    m.surface(chain,tint*.813,SCARF,1,out=UP)
            if m.close and front:
                rim(m,pts[2],.00113,tint*.843,SCARF,1,closed=True,axis=UP)
                topstitch(m,pts[-3],mix(tint,trim,.19),KNIT,1,.0056,.00083,True)
                # A short run of tucked selvedge under the jaw. This
                # terminates at the fold rather than encircling the neck.
                k=int(np.argmin(abs(a[0]-tucking)))
                j=np.arange(3,len(pts)-4)
                edge_index=k-2+(5*j/len(pts))
                left=edge_index.astype(int)
                mix_edge=(edge_index-left)[:,None]
                edge=(1.-mix_edge)*pts[j,left]+mix_edge*pts[j,left+1]
                rim(m,edge,.00127,tint*.723,KNIT,1)
        if not m.mid:return
        if self.p["tail"]:
            u,v=grid(np.linspace(-1.,1.,m.select(17,7,4)),
                     np.linspace(.0,1.,m.select(56,15,5)))
            # One end is gathered by the knot and broadens where it hangs.
            width=.041-.017*v**4
            x=(s*(.078+.022*np.sin(v*3.5)+.009*np.cos(7*v)) + u*width)*(.52+.48*self.sw)
            y=1.144+.305*v+.008*u+.004*np.sin(3*u+phase)
            raised=.029 if self.work else .016
            z=self.facing(x,y,raised+.019*bump(y,1.331,.092)+.006*v**3)[...,2]
            z+=.007*np.sin(5*u+v*7+phase)+.003*np.sin(8*u-v*6)
            point=xyz(x,y,z)
            tint_band=.0
            for pos,size in [(.072,.007),(.121,.013),(.183,.007)]:
                tint_band+=bump(v,pos,size)
            c=fade(mix(tint,trim,tint_band),.97+.058*np.sin(5*u+v*7+phase)-.082*v**3)
            sewn_sheet(m,point,c,SCARF,"coat",uv=np.stack([u*.046,v*.312],axis=-1),
                       depth=.011,stitch=tint*.865)
            m.surface(point-FWD*.0109,c*.738,SCARF,"coat",out=-FWD,wrap=False)
            if m.close:
                for k,base in enumerate(point[0]):
                    length=.015+.006*math.cos(k*5+.31)
                    step=np.array([.003*math.sin(k),-length,.003*math.sin(k*3)])
                    m.tube([base,base+.44*step+[.001*s,.0,-.002],base+step],
                           [.00189,.0018,.00088],tint*(.9+.16*(k%3)*.5),KNIT,"coat",n=5)

    def hood(self):
        m=self.m
        panel=self.panel
        # Two folded canvas sections with a fleece roll around their rim.
        # The hood hinges on the upper back, clear of the jaw and chin.
        a,v=grid(np.linspace(-1.938,1.938,m.select(68,26,12)),
                 np.linspace(.0,1.,m.select(19,8,4)))
        tuck=smooth(1.23,1.938,np.abs(a))
        x=(.157+.021*v-.026*tuck)*np.sin(a)*(.51+.49*self.sw)
        y=1.255+.246*v+.133*(np.sin(a)**2)*(1.-v)
        y+=.010*np.cos(3*a+self.phase)*v-.009*np.sin(a)-.057*tuck*v
        y-=.001*self.block.fall*np.sin(a)**2
        z=(.000531*self.block.depth+.026*np.sin(math.pi*v))*np.cos(a)+.005-.019*tuck
        z+=.007*np.sin(4*a-9*v)+.011*fold(v-.41+.26*np.cos(2*a),.079)
        shell=xyz(x,y,z)
        normals=xyz(np.sin(a),.15,-.0+np.cos(a))
        m.surface(shell,fade(panel,1.+.097*np.sin(8*a+v)),WOOL,1,
                  uv=np.stack([a*.165,v*.25],axis=-1),out=normals,wrap=False)
        lip=shell[-1]
        center=lip.copy()
        center[:,1]-=.028
        center[:,2]-=.024
        if m.mid:
            m.tube(center,.029*(1.-tuck[-1])+.002,panel,WOOL,1,n=10,axis=UP)
        theta=circles(m.select(16,9,6))
        tangent=norm(np.gradient(lip,axis=0))
        across=norm(np.cross(tangent,UP))
        normal=norm(np.cross(across,tangent))
        radial=np.cos(theta)[None,:,None]*across[:,None,:]+np.sin(theta)[None,:,None]*normal[:,None,:]
        radius=.029+.004*np.sin(12*a[-1:, :].T+theta)+.003*np.cos(5*theta-5*a[-1:,:].T)
        radius*=1.-.961*smooth(1.629,1.938,np.abs(a[-1,:,None]))
        c=fade(self.p["fur"],.78+.14*np.sin(theta)+.081*np.cos(7*theta-55*a[-1:,:].T))
        m.surface(lip[:,None,:]+radial*radius[...,None],c,FUR,1,out=radial)
        if m.close:
            for d in [UP,norm(UP+FWD),FWD]:
                fur_edge(m,lip[7:-7]+.027*d,d,self.p["fur"],1,.005,seed=int(82*d[1]))
