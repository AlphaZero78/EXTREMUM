"""Cold-weather hats, hand-shaped spectacles and caps for the north line."""
from shape import *
from portraits import Portrait
from costume_cut import fade, fold, xyz, grid, circles, rim, welt, sewn_sheet, stud, fur_edge
from costume_cut import topstitch, rolled_return


class Face(Portrait):
    def peaked_cap(self):
        m=self.m
        main=rgb(self.p["cap"])
        edge=mix(self.p["trim"],"553334",.363)
        # The band is fitted at the temples. The top flares out and rises
        # over the badge, then sags in the back where the cloth is soft.
        def peak(x,y,z,t,a,b,cx,cz):
            top=smooth(1.711,1.768,y)
            lift=.0055*b+top*(.016*b+.007*b*b-.0035*a)
            slump=.004*fold(y-1.746+.015*a-.006*np.cos(3*t),.005)*top
            slump+=.0016*np.cos(9*t+.65)*smooth(1.72,1.759,y)
            # Ironed across the front, softer at the temples. Let the
            # crown collapse toward a common point as the diameter falls.
            slump+=.0029*fold(y-1.742-.011*a+.006*b,.0047)*top*(1.-.61*b)
            slump*=smooth(1.774,1.767,y)
            settle=smooth(1.754,1.774,y)
            lift=lift*(1.-settle)+settle*.0008
            return x+a*slump,y+lift-.0055*top*top,z-b*slump
        crown=[(1.683,.058,.079,0,-.035),(1.692,.095,.119,0,-.034),
               (1.714,.098,.12,0,-.035),(1.726,.101,.119,0,-.035),
               (1.738,.108,.127,0,-.037),(1.753,.118,.139,0,-.041),
               (1.758,.117,.139,0,-.042),(1.765,.106,.13,0,-.04),
               (1.769,.084,.114,0,-.037),(1.772,.049,.071,0,-.033),
               (1.774,.00024,.00026,0,-.034)]
        m.loft(crown,main,WOOL,n=58,m=3,power=.91,deform=peak)
        v,n,c=m.groups[-1][:3]
        c[:,:3]*=(.949+.092*smooth(1.735,1.769,v[:,1])
                       -.071*bump(v[:,1],1.739,.013)*np.cos(v[:,0]*53.))[:,None]
        if m.mid:
            end=v[-m.select(58,30,14):]
            centre=end.mean(axis=0)
            m.surface(np.stack([end,centre+(end-centre)*.016]),main,WOOL,m.base,out=UP)
        band=[(1.688,.092,.114,0,-.036),(1.692,.1,.121,0,-.037),
              (1.7,.1,.122,0,-.037),(1.719,.101,.123,0,-.036),
              (1.724,.103,.123,0,-.036),(1.727,.101,.121,0,-.036)]
        m.loft(band,edge,WOOL,n=52,m=2,power=.91,deform=peak)
        v,n,c=m.groups[-1][:3]
        c[:,:3]*=(.891+.095*np.cos(76*(v[:,1]-1.713))
                      +.046*np.sin(87*v[:,0]+v[:,2]*10.))[:,None]
        # Waxed leather, rolled edge and an underside instead of an oval slab.
        u,v=grid(np.linspace(-1.,1.,m.select(41,19,9)),np.linspace(.0,1.,m.select(8,5,3)))
        x=.091*u+.005*u*v
        z=-.076-(.069+.067*v)*(1.-u*u)**.61
        y=1.697-.0085*u*u-.014*v*(1.-u*u)-.0045*v+.003*np.sin(math.pi*v)
        y+=.0025*u*v+.00153*np.cos(6*u+1.01)*v*v+.00171*v**6
        brim=xyz(x,y,z)
        polish=.984+.168*v**4+.081*np.cos(11*u+.56)*v**2+.097*bump(u,-.454,.25)*v
        sewn_sheet(m,brim,fade("382c24",polish),LEATHER,m.base,
                   normal=UP,depth=.0053,stitch="493a2b")
        m.surface(brim-.0053*UP,"221f1d",LEATHER,m.base,out=-UP,wrap=False)
        if not m.mid:return
        if m.close:
            # Welt wraps over the outer lip. The thread runs through
            # the upper leather a few millimetres inside the edge.
            rim(m,brim[-1]-UP*.0026,.0029,"543d29",LEATHER,m.base,axis=UP)
            topstitch(m,.46*brim[-2]+.54*brim[-1],"907353",LEATHER,m.base,
                      pitch=.00436,gauge=.00062)
        a=np.linspace(.0,TAU,m.select(75,29,12))
        u,v=tpow(np.sin(a),.91),tpow(np.cos(a),.91)
        for j,r,col in [(5,.00182,edge*.82),(4,.00152,main*.83)]:
            y,rx,rz,cx,cz=crown[j]
            x,q,z=peak(u*rx,y,cz-v*rz,a,u,v,cx,cz)
            rim(m,xyz(x,q,z),r,col,WOOL,m.base,axis=UP)
        a=np.linspace(-1.24,1.24,m.select(41,15,7))
        rail=xyz(.1023*tpow(np.sin(a),.91),1.704+.0032*np.cos(a)-.00171*np.sin(2.*a),
                 -.037-.124*tpow(np.cos(a),.91))
        welt(m,rail,.010,.0048,"302722",LEATHER,m.base,
             normal=lambda q:norm((q+[.0,.0,.037])*[1.,.0,1.]),stitch="93714b")
        for s in (-1,1):
            stud(m,rail[0 if s<0 else -1]+SIDE*s*.0023,[s,.0,-.31],.0063,"af8d55",m.base)
        # Stamped railway badge fixed through the band, not a sphere.
        m.push([0.,1.738,-.1654],rotation(x=-.267))
        m.oval([0.,0.,.005],[.015,.016,.0073],main*.591,WOOL,n=15,rows=5)
        m.oval([0.,0.,.0],[.017,.018,.004],"ad8c53",METAL,n=22,rows=8)
        m.oval([0.,0.,-.0037],[.0139,.0149,.00168],"243745",ENAMEL,n=21,rows=6)
        if m.close:
            outline=[(-.011,-.003,-.005),(-.004,.006,-.006),(.0,.002,-.006),
                     (.004,.005,-.006),(.011,-.003,-.005)]
            rim(m,np.asarray(outline),.00124,"c6a263",METAL,m.base)
            for h in [-.0054,-.008]:
                m.tube([(-.008,h,-.005),(.008,h,-.005)],.00071,"c6a263",METAL,m.base,n=5)
            for s in (-1,1):
                for i in range(3):
                    a=(s*.013,.001-i*.0034,-.0014)
                    b=(s*(.043-i*.005),.006-i*.004,.0034)
                    mid=(np.array(a)+b)*.5
                    mid[2]-=.00147
                    m.tube([a,mid,b],[.00136,.00117,.00087],"b09157",METAL,m.base,n=5)
                    if i==1:
                        m.tube([b,np.array(b)+[0.,0.,.013]],.00189,"66503c",METAL,m.base,n=5)
        m.pop()

    def beanie(self):
        m=self.m
        main=rgb(self.p["cap"])
        p=m.seed*1.962
        slouch=.011+.008*math.sin(p+.38)
        # Knit darts converge at a small off-centre crown. The size of
        # the opening stays constant so the temples line up with the hair.
        def tilt(x,y,z,t,a,b,cx,cz):
            h=smooth(1.7,1.807,y)
            hi=.019*b-.007*a+.0024*np.cos(3*t+p)
            crease=.0025*np.cos(8*t+1.6*h+.21*p)*(.41+.59*h)
            crease+=.0038*fold(y-1.735-.014*a-.01*b,.009)*smooth(1.699,1.724,y)
            crease+=.0022*np.sin(4*t+32*y+p)
            crease+=.0029*fold(y-1.747+.016*b+.009*np.sin(3*t+p),.007)*smooth(1.71,1.736,y)
            seam=6.*(t-.181*smooth(1.716,1.804,y)-.036*math.sin(p))
            pinch=(.5+.5*np.cos(seam))**7
            crease-=.0034*pinch*smooth(1.701,1.766,y)
            crease*=smooth(1.807,1.79,y)
            sink=.0031*np.sin(t*3.+p)*bump(y,1.775,.018)*(.59-.41*b)
            return x+crease*a-slouch*h,y+hi*(1.-h)-.009*h*h+sink,z-crease*b+slouch*h
        crown=[(1.647,.087,.103,0,-.035),(1.664,.098,.116,0,-.032),
               (1.697,.101,.118,0,-.03),(1.72,.101,.119,0,-.029),
               (1.741,.098,.116,0,-.025),(1.761,.093,.109,0,-.021),
               (1.78,.081,.093,0,-.015),(1.794,.058,.074,-.002,-.012),
               (1.803,.033,.046,-.007,-.01),(1.807,.006,.009,-.009,-.007)]
        m.loft(crown,main,KNIT,n=64,m=3,deform=tilt)
        v,_,colour,uv,_,_,_=m.groups[-1]
        uv[:,0]=np.arctan2(v[:,0],-.03-v[:,2])*.091
        colour[:,:3]*=(.973+.051*smooth(1.696,1.767,v[:,1])
                           -.096*bump(v[:,1],1.703,.014)+.028*np.sin(v[:,0]*58.+p))[:,None]
        # Gather the six panels into a small stitched rosette. The loft
        # previously stopped at an open 12 by 18 mm hole at the crown.
        count=m.select(64,33,16)
        opening=v[-count:]
        centre=opening.mean(axis=0)+UP*.0011
        m.surface(np.stack([opening,centre+(opening-centre)*.015]),main*.842,
                  KNIT,m.base,out=UP)
        # Folded cuff, fine two-by-two rib and a subtle yarn change. No
        # detached stripe: animation cannot separate trim from its fabric.
        def brim(t,v):
            d,f=np.sin(t),np.cos(t)
            crimp=.00094*np.cos(54*t+.63*v+.28*np.sin(9*t))*m.close
            softness=.00136*np.sin(6*t+3*v+p)+.0013*np.cos(9*t-2*v+p)
            roll=.0068*tpow(np.sin(math.pi*v),.48)+.002*fold(v-.8-.08*d,.13)
            roll+=.0019*bump(v,.16,.121)+.002*bump(v,.947,.062)
            roll-=.0024*bump(v,.58,.171)*(.5+.5*np.sin(t*7.+p))
            rx=.101+roll+softness+crimp
            rz=.117+roll+softness+crimp
            z=-.033-rz*f
            y=1.649+.0525*v+.022*f-.007*d+.0026*np.cos(3*t+p)
            y+=.0032*np.sin(3*t-.54*p)*v+.0026*np.sin(t*5.+v+self.m.seed)
            y+=.00224*np.sin(t*8.-p+1.3*v)+.00068*np.cos(13*t+p)
            y+=.0037*bump(np.abs(t),1.55,.348)*(1.-v)
            return xyz(rx*d,y,z)
        t,v=grid(circles(m.select(162,36,13))-math.pi,np.linspace(.0,1.,m.select(17,7,4)))
        pts=brim(t,v)
        c=fade(main,.912+.073*np.sin(math.pi*v)+.043*np.cos(54*t+.56*v)
               -.073*bump(v,.87,.064)+.031*np.sin(4*t+p))
        if m.seed%3==1:c=mix(c,self.p["trim"],.31*bump(v,.169,.047))
        m.surface(pts,c,KNIT,m.base,uv=np.stack([t*.115,v*.062],axis=-1))
        if m.mid:
            # Fold the sewn lower edge back against the hair. The rolled
            # top is compressed into the crown instead of a raw fabric rim.
            for row,sign in ((0,-1),(-1,1)):
                edge=pts[row]
                normals=xyz(np.sin(t[row]),.0,-np.cos(t[row]))
                turn=.014 if row==0 else .011
                inner=edge-normals*turn-UP*sign*.006
                bias=UP*sign*(.0055+.00092*np.sin(8.*t[row]+p))[:,None]
                rolled_return(m,edge,inner,bias,main*.94,KNIT,m.base,across=UP*sign)
        if not m.close:return
        topstitch(m,pts[1],main*.79,KNIT,m.base,pitch=.0046,gauge=.00082,closed=True)
        if m.seed%3!=2:
            # Sew the small maker's patch around the fleecy cuff itself.
            mid=-.714 if not m.seed%2 else .896
            a,v=grid(np.linspace(mid-.17,mid+.17,13),np.linspace(.181,.592,7))
            surf=brim(a,v)
            out=xyz(np.sin(a),.0,-np.cos(a))
            patch=surf+out*.00186
            sewn_sheet(m,patch,"77513a",LEATHER,m.base,normal=out,
                       depth=.0036,stitch="705038")
            for line in (patch[1,1:-1],patch[-2,1:-1]):
                topstitch(m,line,"ccb18d",KNIT,m.base,pitch=.00388,gauge=.00063)
            for j in range(3):
                stroke=patch[2:5,3+3*j]+out[2:5,3+3*j]*.00061
                stroke[0,0]-=.0016
                stroke[-1,0]+=.0015
                rim(m,stroke,.00078,"ccb088",KNIT,m.base)
        for i in range(6):
            a=i*TAU/6.+.036*math.sin(p)
            rows=PchipInterpolator(np.arange(len(crown)),np.asarray(crown))(np.linspace(2.,9.,22))
            t=a+.181*smooth(1.716,1.804,rows[:,0])
            x,y,z=tilt(rows[:,3]+rows[:,1]*np.sin(t),rows[:,0],rows[:,4]-rows[:,2]*np.cos(t),
                       t,np.sin(t),np.cos(t),rows[:,3],rows[:,4])
            seam=xyz(x,y,z)+.00067*xyz(np.sin(t),.0,-np.cos(t))
            rim(m,seam,.00093,main*.827,KNIT,m.base)

    def ushanka(self):
        m=self.m
        main=rgb(self.p["cap"])
        edge=mix(self.p["trim"],"746552",.347)
        def distort(q):
            x,y,z=np.moveaxis(q,-1,0)
            r=.0019*np.cos(211*x+92*y)+.0014*np.sin(128*y-132*z)
            return xyz(x+r,y+.004*np.cos(24*x)+.002*np.sin(41*z),z+r)
        m.oval((0,1.715,-.023),(.105,.084,.121),main,TWEED,n=34,rows=21,
               power=.694,distort=distort)
        m.oval((0,1.72,-.129),(.105,.045,.033),edge,FUR,n=49,rows=23,power=.61,
               turn=rotation(x=.14),distort=distort)
        for s in (-1,1):
            m.oval((.094*s,1.637,-.014),(.023,.093,.071),main,LEATHER,n=23,rows=16,
                   power=.58,turn=rotation(x=.083,z=-s*.097),distort=distort)
            # Sample the outside face of the actual padded ear flap.
            # The tab and welt used to follow a straight plane past its tip.
            ear=m.groups[-1][0].reshape(-1,m.select(23,11,5),3)
            # The lining folds around the cut edge of the leather ear flap.
            # Allow real overlap even where the padded surface bows out.
            m.oval((.094*s,1.635,-.079),(.025,.079,.024),edge,FUR,n=29,rows=18,
                   power=.55,turn=rotation(x=.069,z=-s*.097),distort=distort)
            if m.mid:
                ix=round(ear.shape[1]*.243)
                rail=ear[:,s*ix]
                anchor=rail[:,1].argsort()
                y=np.linspace(1.665,1.566,m.select(16,6,4))
                strap=np.stack([np.interp(y,rail[anchor,1],v[anchor]) for v in rail.T],axis=1)
                strap[:,0]+=s*.0022
                strap[:,2]+=.0058*np.sin(np.linspace(.0,math.pi,len(y)))
                welt(m,strap,.021,.0054,main*.836,LEATHER,m.base,normal=SIDE*s,
                     stitch=mix(main,"d7bf88",.314))
                stud(m,strap[len(strap)//2]+SIDE*s*.0026,SIDE*s,.00597,"a68855",m.base)
                if m.close:
                    seam=ear[1:-1,s*(ix-1)]
                    topstitch(m,seam,mix(main,"cda36e",.316),LEATHER,m.base,.0053,.00084)
            if m.close:
                a=np.linspace(.0,math.pi,43)
                rail=xyz(s*(.091+.019*np.sin(a)),1.631+.072*np.cos(a),-.079-.020*np.sin(a))
                fur_edge(m,rail,FWD,edge,m.base,.0054,seed=5+s)
                t=np.linspace(-1.,1.,34)
                for k in range(4):
                    rail=xyz(s*(.082+k*.007+.007*t),1.633+.067*t,
                        -.102+.009*t**4-.004*t+.00077*np.sin(29*t+k))
                    fur_edge(m,rail,FWD-UP*.42,edge*(.936+.023*k),m.base,.00393,seed=79+s+k*7)
        if m.close:
            u=np.linspace(-1.,1.,47)
            for s in (-1,1):
                rail=xyz(u*.101,1.722+s*(.043-.011*u**4),-.135+.012*u**4)
                fur_edge(m,rail,UP*s,edge,m.base,.0058,seed=49+s)
            for h in [-.018,.007]:
                fur_edge(m,xyz(u*.093,1.72+h+.004*u*u,-.158+.013*u**4),
                         FWD,edge,m.base,.0041,seed=int(85+h*120))

    def helmet(self):
        m=self.m
        paint=mix(self.p["cap"],"765436",.264)
        m.loft([(1.666,.089,.103,0,-.031),(1.683,.103,.121,0,-.031),(1.692,.113,.137,0,-.034),(1.706,.108,.131,0,-.03),(1.745,.101,.112,0,-.028),(1.777,.074,.081,0,-.028),(1.787,.045,.049,0,-.028),(1.79,.00031,.00037,0,-.028)],paint,ENAMEL,n=43,m=3)
        dome=m.groups[-1][0].reshape(-1,m.select(43,22,11),3)
        m.oval([0,1.69,-.053],[.122,.007,.156],paint,ENAMEL,n=34,rows=6,power=.88,turn=rotation(x=-.082))
        if not m.mid:return
        if m.close:
            a=circles(64)
            rail=xyz(.121*tpow(np.sin(a),.88),1.69-.0126*np.cos(a),-.053-.155*tpow(np.cos(a),.88))
            rim(m,rail,.00214,"8d6b43",METAL,m.base,closed=True,axis=UP)
        m.loft([(1.700,.113,.134,0,-.03),(1.706,.115,.136,0,-.03),(1.722,.112,.131,0,-.030)],"292929",LEATHER,n=34)
        for s in [-1,0,1]:
            # Follow the dome at constant lateral offset, terminating
            # beneath the headband. This closes the air under the ribs.
            half=np.ptp(dome[:,:,0],axis=1)*.5
            deep=np.ptp(dome[:,:,2],axis=1)*.5
            x=.043*s
            hit=half>abs(x)
            outer=deep[hit]*np.sqrt(1.-(x/half[hit])**2)
            levels=dome[hit,0,1]
            axis=dome[hit,0,2]+deep[hit]
            mask=levels>1.7
            line=xyz(x,levels[mask],axis[mask]-outer[mask])
            back=xyz(x,levels[mask],axis[mask]+outer[mask])
            crown=np.array([[x,1.79-.00214*abs(s),-.028]])
            rail=np.vstack([line,crown,back[::-1]])
            welt(m,rail,.013 if s else .024,.012,rgb(paint)*1.07,ENAMEL,m.base,
                 normal=lambda q:norm((q-[.0,1.67,-.028])*[.42,1.,1.]))
        for z,rad,mat,kind in [(-.169,.034,"25272a",METAL),(-.185,.029,"b69360",METAL),(-.191,.024,"797872",METAL),(-.194,.021,"f1c889",LAMP)]:
            m.oval((0,1.722,z),(rad,rad,.012 if z>-.19 else .006),mat,kind,n=16,rows=7,power=.74)
        for s in [-1,1]:
            strap=[(s*.104,1.697,-.062),(s*.088,1.642,-.076),(s*.081,1.59,-.089),
                   (s*.061,1.551,-.103),(s*.023,1.526,-.101),(.0,1.524,-.093)]
            welt(m,strap,.012,.004,"473b2d",LEATHER,m.base,normal=SIDE*s,steps=4,stitch="896f52")
            stud(m,strap[0],[s,.0,-.21],.0056,"978264",m.base)


    def spectacles(self,high=False,goggles=False):
        m=self.m
        if not m.mid:return
        y=1.718 if high else self.eyes-.0015
        z=-.173 if high else (-.151 if goggles else -.1475)
        metal="aa8b59" if goggles else "786247"
        rr=.033 if goggles else .0237
        ht=rr*(.857 if self.p["young"] else .814)
        for s in (-1,1):
            x=.041*s if goggles else .0324*s
            if goggles:
                m.oval((x,y,z+.004),(rr*1.227,ht*1.267,.016),"392e26",
                       LEATHER,n=23,rows=12,power=.719)
                m.oval((x,y,z-.012),(rr,ht,.007),"3a5058",GLASS,n=29,rows=9,power=.742)
                strap=[(s*.071,y,z+.006),(s*.088,y,z+.044),(s*(.108 if high else .082),y,z+.089),
                       (s*(.108 if high else .088),y+.003,z+.153),
                       (s*(.097 if high else .076),y+.006,z+.213)]
                welt(m,strap,.023,.006,"453329",LEATHER,m.base,normal=SIDE*s,
                     steps=4,stitch="93714d")
                # The retaining strap turns behind the ear instead of
                # continuing straight past it. Fasten both ends to a buckle.
                stud(m,strap[1],SIDE*s,.00365,"a87942",m.base)
                if not high:
                    back=np.linspace(0.,math.pi*.5,16)
                    arc=xyz(s*.076*np.cos(back),y+.006+.003*np.sin(back),z+.213+.031*np.sin(back))
                    welt(m,arc,.021,.0051,"453329",LEATHER,m.base,
                         normal=lambda pts:norm((pts-[0.,y+.006,-.009])*[1.,0.,1.]),steps=1,stitch="93714d")
            a=np.linspace(0.,TAU,m.select(39,22,9))
            ring=xyz(x+rr*tpow(np.cos(a),.824),y+ht*tpow(np.sin(a),.824),
                     z+np.cos(a)*s*.0033-(.016 if goggles else .0))
            rim(m,ring,.00287 if goggles else .00111,metal,METAL,m.base,axis=FWD)
            if not goggles:
                temple=[(x+s*rr,y+.003,z+.003),(s*.065,y+.004,-.138),
                        (s*.074,y+.006,-.122),(s*.077,y+.011,-.088),
                        (s*.081,y+.013,-.044),(s*.082,y+.009,-.022),(s*.08,y-.008,-.009)]
                m.tube(temple,[.0016,.0018,.00123,.00112,.00115,.00145,.00181],
                       metal,METAL,m.base,n=7,steps=4)
                m.oval(temple[1],[.002,.003,.004],"735f46",METAL,n=10,rows=6,power=.54)
                if m.close:
                    # Pads bridge the small gap between wire and the nose.
                    m.tube([(s*.009,y-.001,z-.001),(s*.012,y-.003,z+.003),
                            (s*.011,y-.006,z+.009)],.00078,metal,METAL,m.base,n=5)
                    m.oval([s*.011,y-.006,z+.009],[.0028,.0042,.0014],"9a8067",LEATHER,
                           n=10,rows=5,turn=rotation(y=-s*.77))
                    rim(m,ring[4:11]+FWD*.0007,.00047,"c7af84",METAL,m.base)
            if m.close and goggles:
                seam=ring.copy()
                seam[:,2]+=.005
                rim(m,seam,.00156,"786649",METAL,m.base,axis=FWD)
        bridge=-(.013 if goggles else .003)
        rail=[(-.012,y+.004,z+bridge),(-.008,y+.008,z+bridge-.002),
              (.0,y+.01,z+bridge-.004),(.008,y+.008,z+bridge-.002),
              (.012,y+.004,z+bridge)]
        m.tube(rail,.0028 if goggles else .00117,metal,METAL,m.base,n=7,steps=4)

    def make(self):
        m=self.m
        m.base=2
        if not m.mid:m.loft([(1.374,.059,.060),(1.481,.061,.062,0,-.011),(1.553,.050,.054,0,-.033),(1.614,.045,.046,0,-.029)],self.skin,SKIN,n=21,m=2)
        self.contour()
        style=self.p['hat']
        if style=='station':self.peaked_cap()
        elif style=='helmet':self.helmet()
        elif style=='fur':self.ushanka()
        else:self.beanie()
        if self.p['glass']=='spectacles':self.spectacles()
        if self.p['glass']=='goggles':self.spectacles(goggles=True)
        if self.p['glass']=='forehead':self.spectacles(high=True,goggles=True)
