"""North line luggage, tickets and work gear, built in the actor's bind pose."""
from shape import *
from garments import rounded_pocket,harness_buckle,THREAD,BRASS,IRON,WAX,BLACK,INSIDE,Outerwear
from gloves import paper_grip
from costume_cut import fade,fold,xyz,grid,circles,rim,welt,sewn_sheet,stud,topstitch


def blanket(m,p,extent,radius,position,bone):
    """The roll compresses under the straps and opens slightly at the ends."""
    m.push(position)
    col=rgb(p["roll"])
    strap=p["strap"]
    pos=.552*extent
    t,x=grid(circles(m.select(31,15,7)),np.linspace(-extent,extent,m.select(43,13,4)))
    x=x.copy()
    foldout=.0032*np.sin(8*t+11*x)+.0017*np.cos(13*t-6*x)
    crimp=.0067*bump(np.abs(x),pos,.023)
    crease=.0024*fold(np.abs(x)-pos-.026-.009*np.sin(t),.012)
    r=radius+foldout*.693+crease-crimp-.0031*bump(x,.0,.078)
    y=np.sin(t)*r+.004*np.cos(x*15.)
    z=-np.cos(t)*r
    x+=.0032*np.sin(4*t+43*x)*smooth(.107,extent,np.abs(x))
    shell=xyz(x,y,z)
    tone=1.-.19*crimp/.008+.034*np.sin(14*t+8*x)
    m.surface(shell,fade(col,tone),KNIT,bone,uv=xyz(t*radius,x,0.)[...,:2].copy(),
              out=xyz(.0,np.sin(t),-np.cos(t)))
    for s in (-1,1):
        edge=shell[0 if s<0 else -1]
        center=np.array([s*extent,0.,0.])
        reach=np.linspace(.008,1.,m.select(11,5,3))
        cap=center+(edge-center)[None,:,:]*reach[:,None,None]
        cap[:,:,0]+=s*.0026*np.sin(reach[:,None]*21.+t[:1])*(1.-reach[:,None]**6)
        m.surface(cap,col*.816,KNIT,bone,out=SIDE*s)
        if m.mid:
            # Interpolate the two contact rings on the actual compressed
            # blanket. The old circular straps floated above the windings.
            at=np.searchsorted(x[:,0],pos*s)
            along=(pos*s-x[at-1,0])/(x[at,0]-x[at-1,0])
            contact=(1.-along)*shell[at-1]+along*shell[at]
            edge_normal=xyz(.0,np.sin(t[0]),-np.cos(t[0]))
            rail=contact+.00375*edge_normal
            rail=np.vstack([rail,rail[:1]])
            welt(m,rail,.024,.0076,strap,LEATHER,bone,normal=lambda q: q*[.0,1.,1.],
                 stitch=mix(strap,"d4b78c",.48))
            harness_buckle(m,rail[0]+FWD*.0046,.031,.039,bone,
                           metal="a28760",belt=strap)
            if m.close:
                a=np.linspace(.0,TAU*3.03,87)
                r=np.linspace(.0032,radius*.947,len(a))+.0011*np.sin(3*a)
                depth=extent+.0011+.0026*np.sin(r/radius*21.+a)*(1.-(r/radius)**6)
                depth+=s*.0032*np.sin(4*a+43*s*extent)*r/radius
                u=xyz(s*depth,r*np.sin(a)-.0032*r/radius,-r*np.cos(a))
                rim(m,u,.00168,col*1.056,KNIT,bone,axis=SIDE)
                rim(m,edge,.00208,col*1.09,KNIT,bone,closed=True,axis=SIDE)
    m.pop()


def pack(m,p):
    color=p['bag']
    flap=p['strap']
    body=Outerwear(m,p)
    scale=body.sw
    loaded_z=.00049*body.block.depth+.104
    for s in (-1,1):
        # Continue over the shoulder and back into the lower side seam.
        # Left-hand strap has a raised loop pulled toward the palm.
        rear=np.array([(.132*s,1.125,loaded_z-.091),(.156*s,1.356,.117),
              (.144*s,1.453,.078),(.14*s,1.484,.024),(.149*s,1.468,-.077)])
        rear[:,0]*=scale
        rear[1:,1]-=.00064*body.block.fall
        rear[1:,2]*=.57+.43*scale
        h=np.array([1.413,1.382,1.333,1.292,1.263,1.227,1.183,1.142,1.083])
        tx=np.array([.151,.149,.131,.124,.132,.144,.156,.172,.178])*s*scale
        # Pull over the scarf and flatten against the underlying canvas.
        front=body.facing(tx,h,.0072+.0071*bump(h,1.363,.092))
        front[0,2]=-.103*scale
        front[1,2]=-.12*scale
        front[3,2]=min(front[3,2],-.147*scale)
        waist=body.profile(1.064)[0]
        route=np.vstack([rear,front,((waist+.014)*s,1.058,.008),
                         ((waist+.009)*s,1.081,.097),(.152*s,1.133,loaded_z-.056)])
        def outer(q):
            return norm(xyz(s*.46,.11+smooth(1.35,1.471,q[:,1])*1.24,q[:,2]*8.))
        welt(m,route,.038,.012,flap,LEATHER,"coat",
             normal=outer,steps=3,stitch=mix(flap,"dec495",.398))
        if m.mid:
            angle=norm(front[3]-front[5])
            normal=norm(np.cross(np.cross(angle,outer(front)[4]),angle))
            harness_buckle(m,front[4]+normal*.0063,.041,.047,"coat",side=normal,up=angle,
                           metal="927858",belt=flap)
        if s<0:anchor=front.copy()
    # The traveller's raised hand closes over the padded pull. The sewn
    # ends stay on the load strap instead of travelling with the fingers.
    pull=[anchor[0],(-.148,1.414,-.163),(-.118,1.401,-.224),
          (-.108,1.361,-.244),(-.103,1.323,-.233),(-.119,1.294,-.182),
          anchor[3]]
    m.tube(pull,[.007,.009,.011,.012,.011,.009,.007],flap,LEATHER,1,n=10,steps=4)
    if m.close:
        for pt in (pull[0],pull[-1]):
            stud(m,pt+FWD*.0063,FWD,.0064,"b69565",1,backing=flap)
    m.push((0.,1.229,loaded_z),rotation(x=.046,y=math.pi))
    def sag(q):
        x,y,z=np.moveaxis(q,-1,0)
        x=x*(1.+.031*np.sin(27*y+9*z)+.012*np.sin(54*y+22*z))
        z=z*(1.+.033*np.cos(28*x+7*y)+.027*fold(y-.077+.19*x,.022))
        return xyz(x,y-.013*np.cos(9*x),z)
    m.oval((0.,0.,0.),(.188,.237,.107),color,CLOTH,1,n=32,rows=22,power=.47,distort=sag)
    m.oval((0.,.137,-.019),(.199,.097,.108),rgb(color)*1.041,CLOTH,1,
           n=30,rows=19,power=.392,distort=sag)
    if m.mid:
        for s in (-1,1):
            rounded_pocket(m,(s*.088,-.089,-.105),.146,.174,.045,color,1,material=CLOTH)
            # The webbing lies above the lid all the way up to the roll.
            # Anchor it at the upper back and return beneath each catch.
            strap=[(s*.085,.217,.014),(s*.085,.225,-.071),(s*.085,.208,-.112),
                   (s*.085,.183,-.131),(s*.085,.134,-.135),(s*.085,.084,-.134),
                   (s*.085,.056,-.129),(s*.085,-.023,-.141),(s*.085,-.075,-.138)]
            welt(m,strap,.026,.011,flap,LEATHER,1,steps=4,stitch="ac855e")
            harness_buckle(m,(s*.085,.066,-.136),.037,.048,1,metal=IRON,belt=flap)
            if m.close:
                for y in [.009,-.009,-.035]:
                    m.oval([s*.085,y,-.146],[.0026,.003,.0013],BLACK,LEATHER,
                           1,n=6,rows=4)
        # A battered, canvas-covered enamel flask and turned screw cap.
        m.oval((.188,-.026,-.024),(.052,.123,.068),"696655",CLOTH,1,
               n=19,rows=14,power=.582)
        m.loft([(.073,.029,.032,.19,-.023),(.099,.022,.024,.19,-.024),
                (.112,.024,.026,.19,-.024),(.119,.022,.024,.19,-.024)],
               IRON,METAL,1,n=18)
        m.oval((.19,.12,-.024),(.025,.008,.025),"6c6b63",METAL,1,n=16,rows=6,power=.43)
        if m.close:
            for h in (.107,.1135,.119):
                m.seam((.19,h,-.024),.0247,.0262,"847765",METAL,1,r=.00128,n=15)
            sides=np.linspace(-.93,.93,15)
            for s in (-1,1):
                side=xyz(.191+s*(.049-.013*sides**4),-.026+.114*sides,-.036+.014*sides**2)
                topstitch(m,side,"a39674",CLOTH,1,pitch=.0074)
        welt(m,[(.193,.071,-.078),(.194,-.02,-.095),(.191,-.111,-.077)],
             .018,.004,flap,LEATHER,1,steps=6,stitch="997653")
    if m.close:
        # Piped edges and gusseted corners on the loaded backpack.
        a=np.linspace(-1.37,1.37,37)
        for s in (-1,1):
            # A short seam above the outer pocket is pressed into the
            # flap. The previous upper corners projected into thin air.
            pts=xyz(s*(.144+.011*np.sin(a)**2),.119+.053*np.sin(a),-.117-.008*np.cos(a))
            topstitch(m,pts,rgb(color)*.84,CLOTH,1,.0069)
        edge=xyz(.189*tpow(np.sin(a),.56),.058+.013*tpow(np.sin(a),2.),-.027-.101*tpow(np.cos(a),.56))
        rim(m,edge,.0021,rgb(color)*.711,CLOTH,1)
    blanket(m,p,.222,.071,(.0,.254,-.012),1)
    m.pop()


def satchel(m,p,medical=False):
    color,leather=p['bag'],p["strap"]
    body=Outerwear(m,p)
    side=body.block.hip*.0005+.018
    a=np.linspace(.0,1.,m.select(44,21,8))
    x=-.139*body.sw*(1.-a)+.961*body.profile(1.004)[0]*a
    y=1.441-.437*a
    strip=body.facing(x,y,.0093+.018*bump(y,1.377,.067)+.009*bump(y,body.waist,.055))
    drop=.001*body.block.fall
    strip=np.vstack([[(-.152*body.sw,1.471-drop,-.042)],strip,
                      [(side-.011,.973,-.041),(side,.943,.048)]])
    def outward(q):
        x,y,z=q.T
        return norm(xyz(x*.46,smooth(1.387,1.483,y)*.103,z-.002))
    welt(m,strip,.033,.012,leather,LEATHER,"coat",stitch="ab916c",normal=outward)
    # The bag strap runs over the actual back panel, including the raised
    # chambers of a padded coat. A short straight chord clipped through
    # the shoulder as soon as the wearer leaned over a patient.
    y=np.linspace(1.418,1.006,m.select(43,20,9))
    a=(1.418-y)/.412
    x=-.14*body.sw*(1.-a)+.969*body.profile(1.006)[0]*a
    radius=body.profile(y)[0]
    theta=math.pi-np.arcsin(tpow(np.clip(x/radius,-.951,.951),1./body.shape))
    rear=body.shape_at(theta,y,.0085+.003*bump(y,1.302,.082)+.007*bump(y,body.waist,.059))
    rear=np.vstack([strip[0],(-.153*body.sw,1.484-drop,-.006),(-.15*body.sw,1.481-drop,.049),
                    (-.146*body.sw,1.453-drop,.084),rear,(side-.011,.969,.073),(side,.944,.065)])
    welt(m,rear,.032,.011,leather,LEATHER,"coat",normal=outward,
         stitch=mix(leather,"c5a182",.374))
    if m.close:
        i=int(.62*len(strip))
        along=norm(strip[i-1]-strip[i+1])
        normal=norm(np.cross(np.cross(along,outward(strip)[i]),along))
        harness_buckle(m,strip[i]+normal*.006,.043,.036,"coat",side=normal,up=along,
                       metal="947652",belt=leather)
    m.push((side,.885,.091),rotation(x=.032,y=-1.27,z=.063))
    rounded_pocket(m,(0.,0.,0.),.239,.223,.096,color,0,material=LEATHER if not medical else CLOTH,button=False)
    if m.mid:
        for s in [-1,1]:
            m.band([(s*.076,.097,-.043),(s*.076,.051,-.075),(s*.076,-.017,-.05),(s*.076,-.08,-.049)],.022,.01,leather,LEATHER,0,stitch="a7805c")
            harness_buckle(m,(s*.076,-.01,-.055),.030,.027,0,metal="bf9c70")
        if medical:
            m.oval((0.,-.039,-.05),(.047,.047,.004),"d2c5af",KNIT,0,n=18,rows=8)
            for t in (0,math.pi/2):
                m.oval((0.,-.039,-.056),(.033,.010,.003),"476a70",KNIT,0,n=14,rows=7,power=.33,turn=rotation(z=t))
    m.pop()

def case(m,p,metal=False):
    leather=p["strap"]
    m.push((.302,.515,-.061),rotation(y=-math.pi/2))
    m.tube([(-.093,.126,.0),(-.087,.184,.0),(-.066,.216,.0),(-.052,.219,.0),(.053,.219,.0),(.067,.216,.0),(.089,.181,.0),(.092,.124,.0)],.0118,leather,LEATHER,15,n=12,steps=5)
    m.oval((0.,0.,0.),(.205,.141,.091),p['bag'],ENAMEL if metal else LEATHER,15,n=21,rows=10,power=.224)
    if m.mid:
        m.oval([0.,.089,.0],[.21,.054,.093],rgb(p["bag"])*1.163,LEATHER if not metal else METAL,15,n=18,rows=8,power=.22)
        for s in [-1,1]:
            m.band([(s*.124,-.117,-.089),(s*.124,.019,-.098),(s*.124,.116,-.096),(s*.124,.141,-.076)],.031,.007,leather,LEATHER,15,stitch="caae7d")
            harness_buckle(m,(s*.124,.042,-.105),.038,.055,15,metal=BRASS,belt=leather)
            for j in [-1,1]:
                m.oval([s*.18,j*.121,-.076],[.031,.027,.021],IRON if metal else rgb(leather)*.69,METAL if metal else LEATHER,15,n=13,rows=7,power=.51)
        m.oval((0.,-.013,-.094),(.043,.021,.003),"baa17c",METAL,15,n=12,rows=6,power=.3)
    if m.close:
        for sign in (-1,1):
            stud(m,(sign*.035,-.013,-.096),FWD,.0037,"8b7357",15)
            m.oval((sign*.093,.143,.0),(.019,.0085,.022),IRON,METAL,
                   15,n=12,rows=6,power=.44)
        m.tube([(-.056,.229,.004),(.056,.229,.004)],.00113,
               "a48c69",KNIT,15,n=4)
        for i in range(6):
            x=-.025+.009*i
            m.tube([(x,-.018,-.097),(x+.002,-.011,-.097)],.00123,
                   "6d563e",PAPER,15,n=5)
    m.pop()


def letterhead(m,base,width,height,z,bone):
    """A printed waybill with ruled quantity columns and a dated rail seal."""
    x0,y0=base
    ink="5b5649"
    rust="853525"
    rule="867b63"
    def line(x,y,u,v,t,col):
        m.tube([(x0+x*width,y0+y*height,z),(x0+u*width,y0+v*height,z)],
               t,col,PAPER,bone,n=4)
    line(-.88,.675,.87,.675,.00109,ink)
    line(-.88,.636,.87,.636,.00042,rule)
    line(-.85,.798,-.18,.798,.00217,rust)
    line(-.86,.751,-.53,.751,.00096,ink)
    for q in range(8):
        y=.533-.144*q
        line(-.87,y,.87,y,.00052,rule)
    for x in (-.87,-.594,.116,.413,.87):
        line(x,.533,x,-.476,.00053,rule)
    rng=np.random.default_rng(48)
    for row in range(7):
        for k,(left,right) in enumerate([(-.827,-.661),(-.549,.038),(.15,.359),(.459,.813)]):
            if k==3 and row in [2,5]:continue
            y=.462-.144*row
            last=rng.uniform(.51,1.)
            x=np.linspace(left,left+(right-left)*last,10 if k==1 else 6)
            yy=y+.021*np.sin(x*138.+row*3.2)+rng.uniform(-.018,.018,len(x))
            m.tube(xyz(x0+x*width,y0+yy*height,z-.00028),.00077,
                   ink if row else rust,PAPER,bone,n=4)
    for radius in (.0171,.0145,.0094):
        a=np.linspace(.0,TAU,22)
        q=xyz(x0+.58*width+radius*np.cos(a),y0-.648*height+radius*np.sin(a),z-.00043)
        rim(m,q,.00083 if radius>.016 else .00048,rust,PAPER,bone,axis=FWD)
    line(.511,-.622,.638,-.603,.00123,rust)
    line(.516,-.657,.642,-.635,.00084,rust)
    line(-.83,-.658,-.133,-.658,.00068,ink)
    line(-.83,-.751,-.44,-.751,.00064,ink)
    for j in range(8):
        x=.25+.078*j
        line(x,.835,x+.016,.764,.00129 if j%2 else .00072,ink)


def dispatch_page(m,p):
    # The clerk pinches the top corner. Rotate the writing surface relative
    # to the fingers, retaining its contact plane during the whole gesture.
    turn=paper_grip(-1).T
    m.push(BONES[12],turn)
    roll=rotation(z=.616)
    offset=np.array([.081,.053,-.042])+roll@np.array([.097,-.133,.0])
    m.push(offset,roll)
    cover=p["bag"]
    m.oval((0.,0.,.0),(.095,.132,.0042),cover,LEATHER,12,n=26,rows=14,power=.153)
    m.oval((0.,-.003,-.0046),(.086,.118,.0011),"c7b18a",PAPER,12,n=22,rows=11,power=.15)
    if m.mid:
        m.oval((.001,-.006,-.0058),(.085,.117,.00084),"d7c4a0",PAPER,12,
               n=21,rows=11,power=.138,turn=rotation(z=.012))
        m.oval((-.004,.117,-.008),(.033,.0116,.005),IRON,METAL,12,n=16,rows=7,power=.35)
    if m.close:
        letterhead(m,(.0,-.008),.084,.116,-.00684,12)
        m.tube([(-.027,.119,-.014),(.023,.119,-.014)],.00213,"7e786d",METAL,12,n=7)
        for s in (-1,1):
            stud(m,(s*.024-.004,.114,-.013),FWD,.0034,IRON,12)
        for s in (-1,1):
            rib=[(s*.091,.121,-.003),(s*.092,.045,-.003),(s*.092,-.068,-.003),
                 (s*.09,-.124,-.003),(s*.079,-.128,-.003)]
            rim(m,rib,.00084,"ab845d",LEATHER,12)
    m.pop()
    m.pop()

def accessories(m,p):
    luggage=p['carry']
    if luggage=='pack': pack(m,p)
    if luggage in ('satchel','medical'):satchel(m,p,luggage=='medical')
    if luggage in ('bag','case'):case(m,p,luggage=='case')
    if luggage=='paper':dispatch_page(m,p)
