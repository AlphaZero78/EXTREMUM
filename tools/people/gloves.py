"""Cut and sewn winter gloves. All poses are in hand-local metres.

The glove has no finger bones at runtime. A small number of custom patterns
fit the held object, including the palm pad, webbing and a set of tapered
finger stalls. Both the letter and its wearer's thumb use paper_grip().
"""
from shape import *
from costume_cut import fade, fold, xyz, grid, circles, rim, stud, sewn_sheet
from costume_cut import arm_weights, wrist_blend


def paper_grip(s):
    """Hand to paper in the plane of the sheet. Shared with carriage_cast."""
    st,ct=math.sin(.42),math.cos(.42)
    sp,cp=math.sin(.19),math.cos(.19)
    return np.array([(st,0.,-s*ct),(s*ct*cp,-sp,st*cp),(-s*ct*sp,-cp,-st*sp)]).T


def page_contact(y,z):
    # Outward coordinate on the plane gripped between thumb and fingertips.
    st,ct=math.sin(.42),math.cos(.42)
    sp,cp=math.sin(.19),math.cos(.19)
    return (.042+st*(cp*y-sp*z))/ct


class LapGrip:
    """Neutral, palm-down pose used by carriage_cast._lap_hand.

    Shape each pattern in the luggage frame. The rig still owns the wrist,
    the little breathing movement, and lifting a hand to speak.
    """
    def __init__(self,s,carry):
        self.s=s
        self.carry=carry
        angle,tilt=(.54,.108) if s<0 else (.52,.14)
        back=norm(np.array([.345,s,-.11]))
        inward=norm(np.array([s*math.sin(angle),tilt,math.cos(angle)]))
        edge=norm(np.cross(back,inward))
        basis=np.stack([back,norm(np.cross(edge,back)),edge],axis=1)
        luggage=rotation(x=-.067,y=.044)
        self.axes=luggage.T@basis
        wrist=np.array([-.168,1.184,-.203]) if s<0 else np.array([.164,1.181,-.204])
        if carry=="books":
            wrist+=np.array([.032,-.049,-.026]) if s<0 else np.array([-.023,-.036,-.032])
        elif carry=="valise":
            wrist[1]+=-.018 if s<0 else .004
        else:
            wrist[1]+=-.023 if s<0 else -.009
        self.base=(wrist-[0.,1.075,-.282])@luggage

    def support(self,q):
        x,z=q[...,0],q[...,2]
        if self.carry=="books":
            # The webbing compresses the top book just left of centre.
            return .0606+.011*bump(x,-.054,.016)
        if self.carry=="valise":
            return .0894+.009*bump(np.abs(x),.115,.015)
        # The fingers roll over a soft cylindrical blanket and its straps.
        diameter=.085+.0027*np.cos(x*15.)-.0008*bump(x,.0,.077)
        return np.sqrt(np.maximum(.0017,diameter**2-z*z))

    def palm(self,points):
        q=points@self.axes.T+self.base
        reach=-points[...,1]
        t=smooth(-.012,.058,reach)
        height=self.support(q)
        roll=self.s*points[...,0]-.010*smooth(.0,.092,reach)
        y=height+.0228+roll*.917+.002*bump(reach,.056,.018)
        q[...,1]+=t*(np.maximum(y,height+.0001)-q[...,1])
        return (q-self.base)@self.axes

    def digit(self,points,r,j,thumb=False):
        q=points@self.axes.T+self.base
        t=np.linspace(.0,1.,len(q))
        if self.carry=="valise":
            # Leave the raised handle between the two hands. A thumb rests
            # behind the handle, while the four pads drape along each side.
            if thumb:
                q[:,2]=np.maximum(q[:,2],.008-.004*t)
            else:
                lateral=[.078,.096,.117,.135][j]
                q[:,0]+=self.s*smooth(.02,.98,t)*(lateral-self.s*q[-1,0])
        if self.carry=="books" and not thumb:
            # Keep the last pad on the rounded edge of the cover.
            q[:,2]=np.maximum(q[:,2],-.082+.004*(j==3))
        height=self.support(q)
        if thumb:
            root=self.palm(points)@self.axes.T+self.base
            target=height+r*(1.+.36*(1.-t))+.0026*np.sin(t*math.pi)
            y=root[:,1]+smooth(.2,.93,t)*(target-root[:,1])
        else:
            loft=(.0103+.0021*math.sin(j*1.69))*(1.-smooth(.22,.91,t))
            y=height+r*(1.08-.21*t)+loft+.0014*np.sin(t*math.pi)
            y+=.00083*math.sin(j*1.79)*smooth(.31,.84,t)
        q[:,1]=y
        return (q-self.base)@self.axes

    def settle(self,v):
        q=v@self.axes.T+self.base
        height=self.support(q)
        # Start the arch in the heel of the palm. Keep the carpal blend
        # continuous where the sleeve conceals the wrist, behind the load.
        valid=smooth(-.017,.031,-v[:,1])
        if self.carry=="books":valid*=smooth(.107,.087,np.abs(q[:,2]))
        if self.carry=="valise":valid*=smooth(.107,.082,np.abs(q[:,2]))
        q[:,1]+=np.maximum(.0,height-.00063-q[:,1])*valid
        return (q-self.base)@self.axes


# Sampled grip section of the existing raised pack loop in the wrist frame,
# in millimetres. The loop bends both towards and across the palm.
PULL=np.array([
    (24.65,-98.7,-95.14),(20.83,-105.64,-83.87),(17.81,-112.04,-72.9),
    (15.3,-116.65,-62.9),(12.99,-118.09,-53.72),(10.86,-115.36,-41.8),
    (9.75,-109.7,-28.94),(10.52,-102.55,-17.84),(13.89,-94.29,-9.43),
    (19.07,-84.4,-1.89),(24.58,-74.67,3.59),(29.38,-66.19,5.59),
    (34.73,-56.55,3.52),(40.69,-45.97,-1.16),(47.08,-35.07,-6.82)])*.001
PULL_RADII=np.array([.01,.0105,.011,.01125,.0115,.01175,.012,.01175,.0115,
                    .01125,.011,.0105,.01,.0095,.009])


def wrap_pull(j,angle,r,z,delta):
    idx=[3,5,7,8][j]
    # Share a mean flexion plane. At the turn of the leather an exact
    # normal to each span would splay the fingertips far too widely.
    axis=norm(.72*np.array([.014,.478,.879])+.28*norm(PULL[idx+1]-PULL[idx-1]))
    u=norm(-SIDE+axis*axis[0])
    v=norm(np.cross(u,axis))
    radius=PULL_RADII[idx]+r*np.linspace(1.01,.88,len(angle))
    centre=PULL[idx]+(.433*(PULL[idx+1]-PULL[idx]) if j==3 else .0)
    curve=centre+radius[:,None]*(np.cos(angle[:,None])*u+np.sin(angle[:,None])*v)
    start=[-.008,-.075+delta,z+.004]
    return np.vstack([start,curve]),axis


def padded_bar(v,loop,radii):
    """Compress the lining against the existing handle at its tight bends."""
    d=np.diff(loop,axis=0)
    q=v[:,None]-loop[None,:-1]
    t=np.clip((q*d).sum(2)/(d*d).sum(1),.0,1.)
    delta=q-d*t[...,None]
    index=np.argmin((delta*delta).sum(2),axis=1)
    at=np.arange(len(v)),index
    radius=radii[index]+t[at]*(radii[index+1]-radii[index])
    direction=delta[at]
    depth=np.maximum(.0,radius-.00039-np.linalg.norm(direction,axis=1))
    return v+depth[:,None]*norm(direction)


def sheet_pad(v,s,clipboard,thumb):
    # Work on the actual two faces rather than clamping both to the centre
    # plane. A thin folded letter and the station clipboard differ by 9 mm.
    frame=paper_grip(s)
    q=v@frame.T
    normal=frame[2]
    if clipboard:
        turn=rotation(z=.616)
        q=(q-[.081,.053,-.042])@turn-[.097,-.133,.0]
        margin=np.minimum(.095-np.abs(q[:,0]),.132-np.abs(q[:,1]))
        front=.0042+.00248*smooth(.113,.104,np.abs(q[:,1]))*smooth(.085,.079,np.abs(q[:,0]))
        clip=smooth(.044,.034,np.abs(q[:,0]+.004))*smooth(.02,.011,np.abs(q[:,1]-.117))
        front+=(.0135-front)*clip
        back=.00419
    else:
        margin=-.087-s*q[:,0]
        q[:,2]+=.042
        front=.00131
        back=.00116
    amount=np.maximum(.0,back-.00026-q[:,2]) if thumb else -np.maximum(.0,q[:,2]+front-.00023)
    return v+(amount*smooth(-.009,.001,margin))[:,None]*normal


def finger(m,guide,radii,tone,kind,axis,thread,grain,thumb=False,contact=None):
    """Continuous fingertip with a flattened palm side, two shallow
    transverse creases and a gusset cut from contrasting hide.
    """
    p=path(guide,m.select(4,2,1))
    u=np.linspace(.0,1.,len(p))
    t=norm(np.gradient(p,axis=0))
    cap=np.array([.31,.64,.96,1.23,1.49,1.563]) if m.close else np.array([.68,1.31,1.55])
    r=np.interp(u,np.linspace(.0,1.,len(radii)),radii)
    p=np.vstack([p,p[-1]+np.sin(cap)[:,None]*r[-1]*t[-1]*.81])
    r=np.r_[r,r[-1]*np.cos(cap)]
    arc=np.r_[u,1.+cap*.09]
    along=norm(np.gradient(p,axis=0))
    out=norm(np.cross(along,axis))
    # Parallel transport at a strong bend, where a fixed section axis
    # otherwise flips the seam from the palm to the back of the glove.
    for idx in range(1,len(out)):
        carried=norm(out[idx-1]-along[idx]*np.dot(out[idx-1],along[idx]))
        if np.dot(out[idx],carried)<.35:out[idx]=carried
    across=norm(np.cross(out,along))
    angle=circles(m.select(14,8,6))[None,:]
    a,b=tpow(np.cos(angle),.817),tpow(np.sin(angle),.87)
    y=arc[:,None]
    pleat=fold(y-.467-.041*b,.059)+.733*fold(y-.726+.041*b,.051)
    fold_line=fold(y-.411-.024*b,.029)+.71*fold(y-.687+.035*b,.028)
    radius=r[:,None]*(1.+.064*pleat-.031*fold_line)
    x=radius*a*(1.01+.052*a)
    z=radius*b*(.934 if thumb else .938)
    dv=x[...,None]*out[:,None,:]+z[...,None]*across[:,None,:]
    pts=p[:,None,:]+dv
    if contact:pts=contact(pts,thumb)
    stain=.953+.067*pleat-.041*fold_line+.065*a-.14*b**6
    stain+=.081*bump(y,1.,.19)+.034*np.sin(19.*y+grain)
    uv=xyz(angle*.0125,y*.092,.0)[...,:2].copy()
    m.surface(pts,fade(tone,stain),kind,m.base,out=dv,uv=uv)
    if not m.close:return
    for j in (3,-3):
        seam=pts[3:-2,j]
        rim(m,seam,.00057,thread,kind,m.base)
    for at in (.47,.72):
        i=min(len(pts)-4,int(round(at*(len(pts)-len(cap)-1))))
        row=pts[i,np.array([-2,-1,0,1,2])]
        m.tube(row,[.00023,.00045,.00053,.00042,.00022],rgb(tone)*.737,kind,m.base,n=4)


def glove_pattern(m,s,p):
    bone=10 if s<0 else 13
    m.base=bone+2
    wrist=np.asarray(BONES[m.base])
    tone=rgb(p["glove"])
    carry=p["carry"]
    suitcase=carry in ("bag","case") and s>0
    strap=carry=="pack" and s<0
    clench=suitcase or strap
    wave=p.get("wave",False) and s<0
    pinch=(carry=="letter" and not wave) or (carry=="paper" and s<0)
    seated=carry in ("books","valise","roll")
    lap=LapGrip(s,carry) if seated else None
    unlined=p["young"]
    kind=LEATHER
    thread=mix(tone,"c29b71",.272)
    width=.936 if unlined else 1.
    # A ribbed gusset spans palm and outer cuff with a continuous set
    # of wrist weights. The overlap stays closed during flexion.
    cuff=bone+1
    trim=mix(tone,p["panel"],.56)
    m.loft([(.787,.026,.035,.303*s,-.056),(.795,.034,.043,.304*s,-.054),
            (.803,.038,.045,.304*s,-.052),(.812,.041,.047,.304*s,-.051),
            (.819,.042,.048,.304*s,-.049),(.83,.044,.05,.303*s,-.047),
            (.844,.044,.051,.302*s,-.044)],trim,KNIT,cuff,n=22,m=2)
    v,_,_,uv,_,_,_=m.groups[-1]
    uv[:,0]=np.arctan2(v[:,2]+.051,(v[:,0]-s*.304)*s)*.042
    if m.close:
        m.seam([s*.304,.802,-.052],.0365,.045,thread,KNIT,cuff,n=24,r=.00093)
    m.push(wrist)
    if not m.mid:
        m.oval([s*.004,-.075,-.016],[.032,.078,.048],tone,kind,n=17,rows=10,power=.82,
               turn=rotation(x=.15,z=-s*.073))
        m.oval([-s*.019,-.083,-.057],[.016,.039,.017],tone,kind,n=10,rows=6,power=.77)
        m.pop()
        return
    if wave:
        tone=mix(tone,"615246",.27)
        thread=mix(tone,"ceb994",.29)
    case_loop=np.array([[0.,-.109,-.071],[0.,-.109,.037]])
    def contact(pts,thumb=False):
        v=pts.reshape(-1,3)
        if pinch:v=sheet_pad(v,s,carry=="paper",thumb)
        if strap:v=padded_bar(v,PULL,PULL_RADII)
        if suitcase:v=padded_bar(v,case_loop,np.array([.0118,.0118]))
        if lap:v=lap.settle(v)
        return v.reshape(pts.shape)

    def pad(center,extent,col,thumb=False,**kwargs):
        m.oval(center,extent,col,kind,m.base,**kwargs)
        group=m.groups[-1]
        v=group[0]-wrist
        if lap:v=lap.palm(v)
        group[0][:]=wrist+contact(v,thumb)
    palm=np.array([
        [-.106,.009,.036,.011,-.018],[-.099,.016,.041,.012,-.017],
        [-.090,.022,.048,.009,-.016],[-.073,.024,.047,.006,-.013],
        [-.053,.024,.044,.002,-.011],[-.037,.022,.037,.001,-.007],
        [-.019,.025,.035,.0,-.004],[.003,.027,.034,.0,-.001],
        [.025,.025,.032,.0,.005]])
    if pinch:
        palm[:4,3]+=[.003,.005,.005,.002]
    count=m.select(28,14,8)
    t=circles(count)
    levels=np.linspace(-.106,.025,m.select(28,10,5))
    a,y=grid(t,levels)
    rx,rz,cx,cz=np.moveaxis(PchipInterpolator(palm[:,0],palm[:,1:])(y),-1,0)
    out=tpow(np.cos(a),.821)
    front=tpow(np.sin(a),.817)
    z=cz+rz*width*front
    x=cx+out*rx*width
    # Thenar and hypothenar pads on the palm. Subtle knuckle ridges on
    # the back replace floating cords and isolated button-like joints.
    thenar=.0093*bump(z,-.038,.023)*bump(y,-.062,.029)
    ulnar=.0044*bump(z,.012,.018)*bump(y,-.071,.022)
    hollow=.0041*bump(z,-.011,.024)*bump(y,-.077,.019)
    x+=smooth(.0,-.94,out)*(hollow-thenar-ulnar)
    ridges=np.cos((z+.012-y*.052)*TAU/.0225)
    x+=smooth(.0,.94,out)*(.0019*ridges*bump(y,-.085,.025))
    creases=fold(y+.056-.29*z,.004)+.66*fold(y+.082+.13*z,.0034)
    x+=.0013*creases*out
    y+=.006*smooth(-.069,-.102,y)*smooth(-.028,.031,z)
    pts=xyz(x*s,y,z)
    if lap:pts=lap.palm(pts)
    pts=contact(pts)
    outward=xyz(s*out,.0,front)
    c=fade(tone,.977+.071*out+.052*creases+.066*ridges*bump(y,-.083,.02))
    palm_uv=xyz(.031*np.arctan2(np.sin(a+1.4),np.cos(a+1.4)),y,.0)[...,:2].copy()
    m.surface(pts,c,kind,m.base,uv=palm_uv,out=outward)
    # The rounded knuckle edge seals the open end of the palm pattern,
    # including the narrow gaps visible between raised gloved fingers.
    centre=pts[0].mean(0)
    close=np.stack([pts[0],centre+(pts[0]-centre)*.68-UP*.0022,
                    centre+(pts[0]-centre)*.002-UP*.0025])
    m.surface(contact(close),tone*.913,kind,m.base,out=-UP)
    if m.close:
        # A horseshoe-shaped palm reinforcement and side gusset.
        for j in (5,-5):
            rim(m,pts[5:21,j],.00083,thread,kind,m.base)
        for j in (-2,0,2):
            row=pts[3:13,j]
            m.tube(row,np.linspace(.00136,.00044,len(row)),
                   tone*1.163,kind,m.base,n=5)
            rail=pts[6:12,j+1]
            rim(m,rail,.00046,tone*.74,kind,m.base)
        if wave:
            # Curved reinforcement over the heel and an opposing line of
            # fine stitches. Both follow the hollow in the cupped hand.
            index=np.arange(9)
            across=10+index
            j=np.rint(1.4*((index-4.)/4.)**2).astype(int)
            rows=np.arange(3,13)[:,None]+j[None,:]
            patch=pts[rows,across].copy()
            patch[:,:,0]-=s*.00113
            patch_uv=palm_uv[rows,across].copy()
            sewn_sheet(m,patch,tone*.923,kind,m.base,normal=-s*SIDE,
                       depth=.0015,uv=patch_uv,stitch=tone*1.124)
            rim(m,patch[-2],.00044,thread,kind,m.base)
    # Index to little finger. Neither the web nor the tips lie in a line.
    spacing=np.array([-.050,-.026,-.002,.019])*width
    sizes=np.array([.01135,.01191,.01110,.00974])*width
    offsets=[.003,.0,.004,.011]
    lengths=np.array([.073,.081,.076,.061])*width
    for j in range(4):
        z=spacing[j]
        r=sizes[j]
        delta=offsets[j]
        start=-.095+delta
        length=lengths[j]
        gap=(j-1.5)
        finger_axis=FWD*s
        if pinch:
            y=np.array([-.078,start,start-.018,start-.036,start-.051,start-length*.84])
            zq=z+.002*gap*np.linspace(.0,1.,len(y))-.004*np.linspace(.0,1.,len(y))
            front=.00651 if carry=="paper" else .00128
            pad_depth=r*np.array([.62,1.,1.02,.993,.936,.873])
            x=page_contact(y,zq)+(pad_depth+front)/math.cos(.42)
            x[:2]=[.011,.017+.27*delta+front*.55]
            pts=xyz(s*x,y,zq)
        elif clench:
            # Tangential arc around the rail, not four spheres at its side.
            # Strap and case handles are placed at these same coordinates.
            angle=np.array([.198,.049,-.491,-1.104,-1.695,-2.194,-2.646])
            if strap:
                pts,finger_axis=wrap_pull(j,angle,r,z,delta)
            else:
                radius=.0118+r*np.array([1.07,1.,.964,.968,.943,.913,.876])
                x=radius*np.cos(angle)
                y=-.109+radius*np.sin(angle)
                zq=z+.0028*np.sin(angle)
                pts=np.vstack([[s*.011,-.078+delta,z+.004],xyz(s*x,y,zq)])
        else:
            # Held open to the glass, laid across a bag, or relaxed by
            # the side. A little extra curl toward the little finger.
            bend=([.171,.079,.213,.303][j] if wave else
                  (.29+.096*j if seated else .671+.142*j))
            t=np.linspace(.0,1.,7)
            theta=.073-t**1.21*bend*1.54
            if wave:theta+=.102*math.sin(j*2.61)
            y=start-np.cumsum(np.r_[0.,np.cos(theta[1:])])*length/6.
            x=.012+np.cumsum(np.r_[0.,np.sin(theta[1:])])*length/6.
            sep=[-.015,-.004,.007,.022][j] if wave else [.0,-.0008,.0003,.003][j]
            zq=z+t*sep-.003*t-(.003 if not wave else .0)*np.sin(t*math.pi)
            pts=np.vstack([[s*.008,-.077+delta,z+.003],xyz(s*x,y,zq)])
            if lap:pts=lap.digit(pts,r,j)
        radii=r*np.array([.65,.97,1.02,1.,.956,.963,.894,.835])
        finger(m,pts,radii,tone*(1.+.037*math.cos(j)),kind,
               finger_axis,thread,j*.83,contact=contact)
        if j<3:
            # Narrow web closes the gap at the base without merging fingers.
            pad([s*.012,-.095+.003*(j==2),z+.0116],[.0082,.011,.0078],tone*.92,n=9,rows=6)
    # Opposed thumb starts at the heel of the hand and curves toward
    # the index. Its leather gusset is part of the palm in every pose.
    thumb=[[-s*.009,-.039,-.027],[-s*.016,-.055,-.041],[-s*.021,-.067,-.053]]
    if pinch:
        for y,z in [(-.079,-.053),(-.095,-.045),(-.109,-.036),(-.122,-.029)]:
            thickness=.00408 if carry=="paper" else .00107
            x=min(-.0125,page_contact(y,z)-(.0124*width+thickness)/math.cos(.42))
            thumb.append([s*x,y,z])
    elif wave:
        thumb.extend([[-s*.025,-.079,-.066],[-s*.025,-.091,-.076],
                      [-s*.023,-.101,-.084],[-s*.019,-.111,-.088]])
    elif suitcase:
        thumb.extend([[-s*.024,-.073,-.064],[-s*.028,-.086,-.063],
                      [-s*.026,-.095,-.055],[-s*.0215,-.104,-.042]])
    elif strap:
        thumb.extend([[.032,-.074,-.063],[.042,-.083,-.061],
                      [.041,-.098,-.051],[.031,-.108,-.037]])
    else:
        thumb.extend([[-s*.025,-.081,-.062],[-s*.027,-.093,-.066],
                      [-s*.025,-.103,-.064],[-s*.022,-.112,-.059]])
        if lap:thumb=lap.digit(np.asarray(thumb),.012*width,0,True)
    if m.close:
        pad([-.012*s,-.057,-.036],[.016,.026,.018],tone*.98,thumb=True,n=12,rows=7,power=.87,
            turn=rotation(x=.412,z=-s*.24))
    finger(m,thumb,width*np.array([.013,.018,.017,.015,.014,.0138,.012]),
           tone,kind,-FWD*s,thread,1.1,thumb=True,contact=contact)
    m.pop()


def hand(m,s,p):
    start=len(m.groups)
    glove_pattern(m,s,p)
    arm=10 if s<0 else 13
    for group in m.groups[start:]:
        arm_weights(group,arm,wrist_blend(group[0],arm))
