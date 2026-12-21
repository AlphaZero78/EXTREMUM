"""A full connected shoulder yoke, sleeves and torso for the reception cast.

Cross sections define the cut. The distance fields meet inside the axilla.
The cloth is a single surface across both shoulders, including the back and
the lining under the biceps. Lower arms blend into raised, fitted wristbands.
"""
from shape import *
from admit_body_surface import Sculpt,insert,minimum,normals
from scipy.spatial import cKDTree

def pleat(t,w):
    # A compressed edge and the broad ridge of fabric beside it.
    a=t/w
    return np.exp(-(a*.851)**2)-.593*np.exp(-((a+1.23)*.86)**2)

class Jacket:
    def __init__(self,m,p):
        self.m=m
        self.p=p
        self.clerk=p["id"]=="clerk"
        self.guest=p["id"]=="visitor"
        self.kid=p["id"]=="child"
        self.body=rgb("28575a" if self.clerk else ("895a3a" if self.guest else "b17d39"))
        self.edge=rgb("223840" if self.clerk else ("65442f" if self.guest else "844734"))
        self.trim=rgb("b69e6c" if self.clerk else ("b28761" if self.guest else "ddb67c"))
        self.kind=KNIT if self.kid else TWEED
        # Each pattern has its own balance line, shoulder slope, sleeve
        # pitch and ease. Dimensions are bind-space millimetres. Keep the
        # wrist centres and their final 18 mm common to the hand solver.
        self.roundness=2.16 if self.clerk else (2.23 if self.guest else 2.03)
        if self.clerk:
            # The side seam opens over the hips below the two waist darts.
            body=[
                (817,186,118,12),(828,193,123,12),(855,193,124,12),
                (904,188,119,10),(956,174,112,9),(1015,154,103,8),
                (1067,147,99,6),(1112,148,102,5),(1167,158,111,2),
                (1231,170,118,-2),(1288,176,123,-4),(1326,174,118,-2),
                (1360,172,111,1),(1390,173,103,3),(1411,171,96,4),
                (1427,157,89,3),(1443,127,81,1),(1457,101,75,-3),
                (1470,81,68,-7),(1477,67,64,-8)]
            arm=[
                (846,24,20,302,-43),(854,32,28,301,-41),(873,34,32,300,-36),
                (896,39,36,297,-31),(916,38,37,294,-26),(952,40,40,291,-18),
                (1001,45,46,285,-3),(1048,48,50,279,10),(1086,48,51,273,21),
                (1114,47,51,269,22),(1150,45,49,261,18),(1205,46,51,247,12),
                (1254,48,55,231,5),(1301,50,59,215,1),(1342,50,62,201,-1),
                (1370,48,60,191,-2),(1393,44,54,185,-2),(1412,36,45,174,-2),
                (1427,26,34,160,-1),(1438,13,22,145,0),(1442,5,12,134,0)]
        elif self.guest:
            # A straighter, heavier work jacket, full at the shoulder blades
            # with normal ease around the abdomen, even under the satchel.
            body=[
                (802,187,124,8),(814,194,130,9),(848,193,132,10),
                (914,190,129,9),(968,184,124,6),(1022,180,122,3),
                (1086,177,123,1),(1153,179,125,-1),(1202,185,131,-3),
                (1267,191,135,-4),(1308,192,134,-1),(1351,190,125,4),
                (1380,191,116,6),(1407,189,107,5),(1422,181,101,3),
                (1436,164,94,1),(1451,130,86,-2),(1465,96,77,-5),
                (1477,73,70,-8)]
            arm=[
                (846,26,22,302,-43),(854,35,31,301,-41),(873,37,34,300,-36),
                (894,43,40,298,-31),(917,44,42,296,-26),(957,47,48,294,-16),
                (1010,52,55,288,1),(1052,55,58,282,11),(1090,54,57,277,21),
                (1115,53,57,272,23),(1153,51,56,265,17),(1208,54,59,253,9),
                (1251,56,62,242,3),(1303,57,66,227,1),(1340,58,69,218,0),
                (1368,57,68,209,1),(1391,52,62,201,1),(1410,44,53,191,0),
                (1425,31,43,178,-1),(1435,18,27,163,-1),(1442,6,14,147,-1)]
        else:
            # The child's soft cardigan hangs from a narrow raglan shoulder.
            # No adult darts or hourglass waist. A ribbed band gathers the
            # body below the rounded belly and just over the seat.
            body=[
                (854,159,108,8),(862,167,112,8),(886,169,113,7),
                (898,173,116,6),(914,178,119,5),(949,178,119,3),
                (998,174,118,1),(1054,172,117,-2),(1114,169,115,-3),
                (1181,168,114,-3),(1244,169,115,-1),(1300,170,113,1),
                (1341,167,108,3),(1374,164,100,4),(1400,161,93,3),
                (1421,152,86,2),(1438,132,79,0),(1451,110,75,-3),
                (1467,85,71,-6),(1477,68,66,-9)]
            arm=[
                (846,24,20,302,-43),(854,31,28,301,-41),(873,32,30,299,-36),
                (896,37,35,296,-31),(915,39,38,293,-26),(949,40,40,288,-18),
                (1009,43,45,281,0),(1050,46,48,274,11),(1092,47,51,266,21),
                (1116,46,50,262,23),(1156,44,49,253,17),(1210,44,49,238,10),
                (1250,45,51,225,5),(1290,47,55,212,2),(1337,47,57,198,1),
                (1368,46,56,187,1),(1392,42,52,178,0),(1413,36,46,168,0),
                (1429,24,35,155,-1),(1438,13,21,144,-2),(1442,5,12,133,-2)]
        trunk=np.asarray(body,dtype=float)*.001
        sleeves=np.asarray(arm,dtype=float)*.001
        # The live shoulder socket already moves inwards on reaching for
        # the ticket or cup. Keep material over the rotating upper arm.
        ease=.011 if self.clerk else (.007 if self.guest else .0155)
        sleeves[:,3]+=ease*bump(sleeves[:,0],1.353,.075)
        self.hem=trunk[0,0]
        self.trunk=PchipInterpolator(trunk[:,0],trunk[:,1:],axis=0)
        self.arm=PchipInterpolator(sleeves[:,0],sleeves[:,1:],axis=0)

    def profile(self,y):
        v=self.trunk(np.clip(y,self.hem,1.477))
        return v[...,0],v[...,1],v[...,2]

    def sleeve(self,y):
        v=self.arm(np.clip(y,.846,1.442))
        return v[...,0],v[...,1],v[...,2],v[...,3]

    def drape(self,x,y):
        a=np.abs(x)
        s=np.sign(x)
        if self.kid:
            # Knitted ease gathers above the double welt instead of
            # following the adult jacket's side darts.
            belly=.0063*bump(y,1.021,.111)*bump(a,.006,.131)
            hem=.0054*pleat(y-.925-.018*np.sin(x*31.),.014)
            hem+=.0031*pleat(y-.968+.018*np.cos(x*25.+.3),.012)*bump(a,.118,.064)
            arm=.0032*pleat(y-1.235-.35*(a-.106)-.014*s,.014)*bump(a,.124,.051)
            knit=.0018*np.cos(38.*x+.73*np.sin(22.*y))*bump(y,1.167,.163)
            return belly+hem+arm+knit
        # Each long fold starts at an actual constraint: fastener, underarm,
        # the belt line under the coat or the supported breast.
        chest=.0 if not self.clerk else .0092*bump(a,.077,.062)*bump(y,1.282,.067)
        under=.0059*pleat(y-1.229-.267*(a-.11)-.022*s,.013)*bump(a,.127,.047)
        under+=.0044*pleat(y-1.269-.43*(a-.143)-.016*s,.012)*bump(a,.145,.054)
        inner=bump(a,.087,.082)
        twist=.0044*pleat(y-1.011+s*.037+(a-.115)*.35,.009)*inner
        twist+=.0041*pleat(y-1.052-.18*x+.017*np.cos(27.*x),.010)*inner
        twist+=.0058*pleat(y-1.113+.31*(x+.034),.011)*bump(x,.085,.074)
        twist+=.0044*pleat(y-.976-.4*(a-.09),.012)*bump(a,.088,.049)
        dart_x=.11+.073*(y-1.215)+.0064*np.sin(11.*y)
        darts=(-.00231*bump(a,dart_x,.0054)+.00126*bump(a,dart_x+.011,.0048))*bump(y,1.114,.163)
        pull=.0015*np.sin(52.*y+26.*a+1.62*np.sin(11.*x))*bump(y,1.154,.275)
        if self.guest:
            return .52*under+.62*twist+pull+.006*bump(y,1.082,.121)*bump(x,0.,.137)
        return chest+.68*under+darts+.66*twist+pull

    def front(self,x,y):
        rx,rz,cz=self.profile(y)
        return cz-rz*np.maximum(.0,1.-np.abs(x/rx)**self.roundness)**(1./self.roundness)-self.drape(x,y)

    def sleeve_wrinkle(self,t,y,side):
        # The olecranon is left taut, with fabric gathering on the inside.
        # The right and left folds are different for the register and card.
        inner=np.cos(t-.54)
        outside=np.sin(t-.27)
        wave=.0*y+.00043*np.cos(9.*t-4.*y+.57*side)*bump(y,1.214,.074)
        for h,strength,w,phase in [(1.018,.0034,.009,.53),(1.069,.0041,.007,1.68),
                  (1.097,.0072,.008,2.14),(1.125,.0079,.009,3.07),
                  (1.157,.0061,.009,3.94),(1.193,.0045,.011,4.19),
                  (1.25,.0035,.016,5.24)]:
            sweep=.018*np.sin(t+.5*phase)+.0073*np.cos(2.*t+phase+.71*side)
            amount=.19+.8*(.5+.5*np.cos(t+.27*phase-.72))+.21*np.cos(t*2.+phase)
            wave+=strength*.863*pleat(y-h+sweep,w)*amount
        for h,delta in [(.890,1.),(.914,.8),(.943,.52),(.969,.44)]:
            wave+=.0047*delta*pleat(y-h+.0084*np.sin(3.13*t+31.*h)+.008*np.cos(t*2.-1.96*side),.0064)
        wave+=.00192*np.sin(7.*t+17.*y-.3)*bump(y,.91,.036)
        wave+=.00112*np.cos(t*4.-34.*y+.73*side)*bump(y,1.265,.084)
        wave+=.0029*pleat(y-1.298+.041*np.sin(1.91*t-.42),.014)*(.57+.32*outside)
        wave+=.0023*pleat(y-1.342+.031*np.sin(t+1.18),.014)*(.59+.34*inner)
        wave+=.0037*pleat(y-.984+.027*np.cos(t*2.42+side*1.22),.011)*bump(t,1.42,.67)
        gather=.61 if self.kid else (.78 if self.guest else .68)
        return wave*gather*smooth(.863,.897,y)*smooth(1.422,1.343,y)

    def field(self,x,y,z):
        a=np.abs(x)
        rx,rz,cz=self.profile(y)
        # Evaluate longitudinal profiles sparsely, avoiding a volume of
        # intermediate spline coefficients.
        rx,rz,cz=rx.astype(np.float32),rz.astype(np.float32),cz.astype(np.float32)
        front=1.+.064*bump(y,1.282,.081)*bump(a,.083,.071) if self.clerk else 1.
        fq=(z-cz)/rz
        power=self.roundness
        torso=rz*((np.abs(x/rx)**power+np.abs(fq/np.where(fq<0,front,1.))**power)**(1./power)-1.)
        torso=np.maximum(torso,np.maximum(self.hem-y,y-1.477))
        ax,az,cx,cz=self.sleeve(y)
        ax,az,cx,cz=[value.astype(np.float32) for value in (ax,az,cx,cz)]
        arm=az*(np.sqrt(((a-cx)/ax)**2+((z-cz)/az)**2)-1.)
        arm=np.maximum(arm,np.maximum(.846-y,y-1.442))
        return torso,arm

    def split(self,x,y,z):
        db,da=self.field(x,y,z)
        r=.0068+.039*smooth(1.20,1.391,y)
        return smooth(-r,r,db-da)

    def binding(self,v):
        x,y,z=v.T
        arm=self.split(x,y,z)
        # Deltoid cover stays connected to the back under a raised humerus.
        # Roll from the clavicle into the upper arm along a sloped hinge.
        # Follow the shoulder at its outer edge. Delaying rotation until
        # halfway down the biceps makes an artificial second hinge.
        cap=1.-.153*smooth(1.351,1.463,y)
        cap*=1.-.31*smooth(.006,.083,z)
        # The jacket front and lapels stay with the breastbone. The top
        # of the cap travels with the upper arm, including above its pivot.
        shoulder_root=smooth(.123,.222,np.abs(x))*cap*(1.-.86*smooth(-.080,-.12,z))
        arm=arm+(shoulder_root-arm)*smooth(1.236,1.342,y)
        # Spread a fold over both muscle bellies. The finger and wrist
        # transforms remain independent of this cloth transition.
        upper=smooth(1.005,1.212,y)
        top=smooth(1.002,1.203,y)
        joint=np.where(x<0.,10,13)
        b=np.empty((len(x),4),np.int32)
        b[:,0],b[:,1],b[:,2],b[:,3]=0,1,joint,joint+1
        w=np.column_stack([(1.-arm)*(1.-top),(1.-arm)*top,arm*upper,arm*(1.-upper)])
        return b,w.astype(np.float32)

    def shell(self):
        m=self.m
        pitch=m.select(.00559,.0174,.0306)
        body=Sculpt((-.393,.759,-.205),(.393,1.52,.202),pitch)
        x,y,z=body.grid()
        core,arm=self.field(x,y,z)
        smoothing=.0029+(.043 if self.kid else .039)*smooth(1.252,1.39,y)
        h=np.maximum(.0,smoothing-np.abs(core-arm))
        body.D=np.minimum(core,arm)-.25/smoothing*h*h
        del h,core,arm
        v,n,f=body.extract(3)
        x,y,z=v.T.copy()
        a=np.abs(x)
        side=np.sign(x)
        arm=self.split(x,y,z)
        rx,rz,cz=self.profile(y)
        ax,az,cx,ac=self.sleeve(y)
        t=np.arctan2((a-cx)/ax,-(z-ac)/az)
        facing=smooth(-.26,-.91,n[:,2])
        across=smooth(.091,.19,a)
        waist=bump(y,1.061,.144)
        back=.0027*np.sin(62.*y+2.13*np.cos(26.*x))*waist-.0018*bump(x,.0,.0052)
        back+=.0037*pleat(y-1.367+.176*a,.011)
        # Shoulder blades rise beneath the yoke. A little relief at the
        # centre back distinguishes the spine from the two shoulder pads.
        back+=.0062*bump(a,.077,.059)*bump(y,1.332,.084)
        back-=.0035*bump(x,.0,.029)*bump(y,1.294,.16)
        along=.00341*np.sin(58.*x+4.*np.cos(4.*y))*smooth(1.035,self.hem,y)
        shape=back*smooth(.067,.13,z)+along
        seam=.171+.059*(1.411-y)+.014*bump(y,1.287,.039)
        if self.kid:seam=.084+.578*(1.448-y)
        if self.guest:seam+=.008
        shoulder=bump(y,1.363,.094)
        join=bump(a,seam,.0041)*shoulder
        shape+=(-.00258*join+.00244*bump(a,seam+.0094,.0063)*shoulder)
        shape+=.00335*np.cos(73.*y-19.*x+2.167)*across*bump(y,1.246,.113)
        ripple=self.sleeve_wrinkle(t,y,side)
        fade=smooth(self.hem,self.hem+.037,y)*smooth(1.474,1.431,y)
        v+=n*(fade*((1.-arm)*shape+arm*ripple))[:,None]
        front=self.drape(x,y)
        if self.clerk:front-=.0073*bump(y,1.282,.081)*bump(a,.083,.071)
        v[:,2]-=front*fade*facing*(1.-arm)
        v[:,1]+=.0035*bump(y,1.418,.063)*bump(a,.179,.061)
        v[:,1]+=.0041*np.sin(x*35.+z*28.)*smooth(self.hem+.063,self.hem,y)
        n=normals(v,f)
        # Local colour and ambient occlusion beneath folded seams, pen ink and
        # floor dust remain anchored to the cloth as the arm passes a card.
        tone=np.broadcast_to(self.body,(len(v),3)).copy()
        lower=smooth(.885,.908,y)*smooth(.998,.979,y)
        if self.clerk:tone=mix(tone,"264c51",arm*lower)
        if self.guest:tone=mix(tone,self.edge,arm*bump(y,1.11,.118)*smooth(.023,.084,z)*.81)
        if self.kid:
            tone=mix(tone,self.edge,smooth(.912,.883,y)*arm*.82)
            hem=(1.-smooth(.891,.907,y))*(1.-arm)
            tone=mix(tone,self.edge,hem*.58)
            tone*=1.+(hem*.057*np.sin(467.*x+29.*y))[:,None]
        depth=.935+.12*smooth(.85,1.394,y)-.23*join
        depth-=.157*bump(a,.186,.029)*bump(y,1.267,.066)
        depth-=.235*smooth(1.418,1.47,y)
        depth-=.126*bump(y,.917,.029)*arm
        depth+=np.clip(ripple,-.006,.006)*arm*12.
        depth+=.023*np.sin(z*92.+x*119.)*np.cos(47.*x+.31)*np.cos(64.*y+.94)
        patina=.224*(bump(y,1.106,.063)*smooth(.025,.084,z)+bump(y,.9,.029))*arm
        patina+=.084*smooth(1.079,.871,y)*(1.-arm)*(.72+.31*np.sin(x*71.))
        tone=mix(tone,"604d39",patina)
        tone*=depth[:,None]
        # Two metric axes avoid a tangent seam on the cylindrical arms.
        u=x+.28*z
        uv=np.column_stack([u,y+.163*z])
        insert(m,v,n,f,tone,self.kind,self.binding,uv=uv)
        if self.guest:
            mask=(np.abs(x)<.203)&(y>1.01)
            self.tree=cKDTree(v[mask])
            self.bolts=(v[mask],n[mask])

    def strap(self,route,leather):
        # Project the leather over the stitched shoulder line, then skin it
        # to the same mixture of clavicle and humerus as the underlying coat.
        m=self.m
        cp=path(route,m.select(8,4,2))
        V,N=self.bolts
        dist,index=self.tree.query(cp,k=7)
        w=np.exp(-dist**2/.000631)
        w/=w.sum(axis=1)[:,None]
        ref=(V[index]*w[:,:,None]).sum(axis=1)
        normal=norm((N[index]*w[:,:,None]).sum(axis=1))
        blend=smooth(1.055,1.247,cp[:,1])
        clearance=.005+.006*bump(cp[:,1],1.316,.058)
        depth=((cp-ref)*normal).sum(axis=1)
        cp+=normal*((clearance-depth)*blend)[:,None]
        tangent=norm(np.gradient(cp,axis=0))
        normal=norm(normal*blend[:,None]+FWD*(1.-blend[:,None]))
        across=norm(np.cross(tangent,normal))
        across*=np.where(across[:,:1]<0,-1.,1.)
        top=norm(normal-(normal*tangent).sum(axis=1)[:,None]*tangent)
        dims=np.array([[-.84,-1],[.84,-1],[1.,-.22],[.97,.51],[.82,.95],[.0,1.1],[-.85,.95],[-1.,.49],[-1.,-.31]])
        vec=across[:,None,:]*.0122*dims[None,:,0:1]+top[:,None,:]*.0031*dims[None,:,1:2]
        start=len(m.groups)
        m.surface(cp[:,None,:]+vec,leather,LEATHER,"coat",out=vec)
        if m.close:
            for sign in (-1,1):
                stitch=cp+across*sign*.0094+top*.00346
                m.tube(stitch,.00062,"af875c",KNIT,"coat",n=4)
        for v,n,col,uv,b,weights,idx in m.groups[start:]:
            joints,paint=self.binding(v)
            b[:]=joints
            weights[:]=paint

    def cut(self):
        self.shell()
