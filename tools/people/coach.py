"""The six occupants of No. 216. Build only their meshes with
    python -B tools/people/coach.py
    godot --headless --path . --script res://tools/people/bake.gd -- --coach

The seated patterns keep the exact bind pose used by people on the platform.
Papers are part of the glove surface. Luggage follows the pelvis and sits
on the folded hem, even when the wearer bends forward.
"""
from tailor import person,Face,Outerwear
from shape import *
from garments import harness_buckle,BRASS
from gloves import paper_grip
from provisions import blanket
from costume_cut import fade,fold,xyz,grid,rim,stud,sewn_sheet
from winter_fit import CUTS

PASSENGERS={
    "farewell":person("padded","beanie","letter",
      "aa4731 723c38 d5a76d c7ae82 3a6168 d7b88e 3b4a50 45312c 5c3827 6a422c 954435 d2baa1 a89169",
      "daa482 b6594b 392420",young=True,width=.948,jaw=.925,bridge=.842,brow=.0152),
    "reader":person("long","beanie","letter",
      "385962 254048 ad8957 554e46 8b4a39 d2a476 3d4852 412e29 624736 5a3428 7f5b37 bda47d b49670",
      "c99173 b95441 766b5d",glass="spectacles",beard=2,jaw=1.054,bridge=1.139,brow=.0155),
    "porter":person("shear","fur","valise",
      "905634 b89970 ca9e68 472e24 384e62 b5916a 303e4b 392c26 493426 6f4735 7f4126 b99361 ccb68c",
      "b98060 ad4936 362820",beard=3,jaw=1.056,bridge=1.08,width=1.042,badge=True),
    "pupil":person("padded","beanie","books",
      "8e6232 674623 d39d58 99382b 4a5e6d e4c497 41454a 403126 664931 5e3928 704335 d0a960 cdb896",
      "dba780 bc5a49 2c1f19",young=True,jaw=.914,bridge=.824,eyes=1.642,brow=.0148,width=.923),
    "post":person("long","beanie","valise",
      "3b625a 2b4547 e7b678 28414b c7a366 8b4c37 46403f 443628 6e4733 765535 8e5a35 baa577 c5a87d",
      "c68b6c a75144 45352d",young=True,glass="spectacles",jaw=.948,width=.965,brow=.0149),
    "quarry":person("work","fur","roll",
      "41546b 253b48 c58f48 713728 9d6638 e0c491 3f4546 3c2b26 5c3926 593326 6c472e 8f8864 b99c73",
      "bd8664 a64c3c 605448",beard=1,jaw=1.07,bridge=.928,brow=.0131,width=1.064),
}

def fold_seated(xyz,cut):
    """Shape the front over the thighs while leaving the back on the cushion."""
    x,y,z=xyz.T
    d=np.clip(1.006-y,0.,.376)
    spread=smooth(.098,-.128,z)
    folds=.0048*np.cos(71.*d+np.sin(24.*x))+.0036*np.sin(91.*x+17.*d)
    # The front travels across the lap while the back spreads and settles
    # against the cushion. The rear hem used to float on shorter jackets.
    load=smooth(.0,.064,d)
    padding=.9-.098/cut.seat_scale
    hem_distance=1.006-cut.hem*.001
    side=smooth(.06,.198,np.abs(x))
    rolled=np.clip(d/hem_distance,.0,1.)
    back=1.006-(1.006-padding)*rolled**.97
    front=y+.938*d-.013*side*rolled
    y=front*spread+back*(1.-spread)+folds*load*(1.-.84*rolled)
    z=z-.67*d*spread+folds*.275
    return np.column_stack([x,np.maximum(y,padding-.003),z])

def seated_pattern(m):
    cut=CUTS[m.face_name]
    for v,n,c,uv,b,w,_ in m.groups:
        if b[0,2]==4 and b[0,3]==7:
            # Use the cofactor of the fold Jacobian to transform the normals.
            # This preserves the highlights across turning pockets and hems.
            q=v[:,1]<1.007
            if not np.any(q):continue
            a=v[q].copy()
            delta=np.eye(3)*.00034
            dx,dy,dz=[(fold_seated(a+axis,cut)-fold_seated(a-axis,cut))/.00068 for axis in delta]
            tangent=np.stack([np.cross(dy,dz),np.cross(dz,dx),np.cross(dx,dy)],axis=2)
            updated=norm((tangent@n[q,:,None])[:,:,0])
            valid=np.sum(updated*updated,axis=-1)>.97
            n[q]=np.where(valid[:,None],updated,n[q])
            v[q]=fold_seated(a,cut)
            w[:,0]+=w[:,2]+w[:,3]
            w[:,2:]=0.
        elif b[0,0] in (5,8):
            # The front of the thigh becomes the top when seated. Compress
            # quilted trousers under the coat skirt on the lap, keeping
            # the visible knees, luggage, pelvis and all boots in place.
            q=(v[:,1]>.535)&(v[:,2]<-.005)
            if np.any(q):
                v0=v[q].copy()
                def tuck(y,z):
                    taper=smooth(.535,.728,y)
                    return z-.339*taper*z*smooth(-.005,-.078,z)
                y,z=v0[:,1],v0[:,2]
                h=.00019
                dy=(tuck(y+h,z)-tuck(y-h,z))/(2.*h)
                dz=(tuck(y,z+h)-tuck(y,z-h))/(2.*h)
                nn=n[q].copy()
                nn[:,2]/=np.maximum(.19,dz)
                nn[:,1]-=nn[:,2]*dy
                v[q,2]=tuck(y,z)
                n[q]=norm(nn)
            # The slightly longer seated shin blends into each boot, avoiding
            # a hard discontinuity when chair heights differ from body height.
            a=smooth(.434,.201,v[:,1])
            w[:,:2]*=(1.-a[:,None])
            b[:,2]=b[0,0]+1
            w[:,2]=a
        # The torsos lean into the seat. No personal equipment is placed
        # between the shoulders and the wooden backrest.

def letter(m,read):
    # The held page is defined in the same contact plane as both thumbs,
    # in metres. The animation drives both wrists from this one frame.
    w=.109 if read else .097
    h=.086 if read else .073
    m.push(BONES[15],paper_grip(1).T)
    m.push(np.array([-w-.087,.047,-.042]))
    m.base=15
    x,y=grid(np.linspace(-w,w,m.select(31,13,5)),np.linspace(-h,h,m.select(21,9,3)))
    def page(x,y,z=0.):
        # A soft fold and curled corners, flat under the actual fingertips.
        delta=.0032*fold(x+.007*y,.009)+.002*bump(y,.074,.017)
        delta+=.0014*np.sin(47*x+19*y)
        delta*=smooth(w*.81,w*.34,np.abs(x))
        return xyz(x,y,z+delta)
    stock="d9c39a" if read else "c6aa7e"
    tint=.964+.033*np.cos(23*x-15*y)-.054*bump(x,.0,.0028)
    sewn_sheet(m,page(x,y,-.0012),fade(stock,tint),PAPER,15,depth=.0024)
    m.surface(page(x,y,.0012),fade("e9d7b6",tint),PAPER,15,out=-FWD,wrap=False)
    if m.mid:
        # Wax, postmark, cancellation bars and the glued triangular flap.
        for s in (-1,1):
            u=np.linspace(.0,1.,m.select(17,7,3))
            rim(m,page(s*w*u,-.01+u*(h+.007),-.0018),.00094,"9c7b57",PAPER,15)
        seal=page(.0,-.006,-.0026)
        m.oval(seal,[.012,.011,.0019],"922f24",PAPER,15,n=17,rows=8,power=.886)
        m.oval(seal+FWD*.002,[.0082,.0082,.00073],"6d271e",PAPER,15,n=14,rows=6)
        x0=.698*w
        y0=.608*h
        a,b=grid(np.linspace(-.015,.015,9),np.linspace(-.018,.018,9))
        m.surface(page(x0+a,y0+b,-.00185),"557267",PAPER,15,out=FWD,wrap=False)
        if m.close:
            for i in range(6):
                for j in range(3 if i not in (0,5) else 2):
                    left=-.077+.047*j
                    x=np.linspace(left,left+.034+.004*np.sin(i+j),16)
                    y=.029-.012*i+.0014*np.sin(x*676.+i*.91)
                    y+=m.rng.uniform(-.0008,.0008,len(x))
                    rim(m,page(x,y,.00166),.00061,"786451",PAPER,15)
            for k in range(3):
                x=np.linspace(x0-.011,x0+.012,9)
                y=y0-.008+.0062*k+.0016*np.sin(x*154.)
                rim(m,page(x,y,-.00215),.00076,"dfc291",PAPER,15)
            for radius in [.013,.0108]:
                a=np.linspace(.0,TAU,25)
                rim(m,page(x0-.022+radius*np.cos(a),y0-.01+radius*np.sin(a),-.0023),
                    .0005,"735343",PAPER,15,axis=FWD)
            x=np.linspace(-.023,.031,12)
            rim(m,page(x,.044,.0017),.00091,"9a4a32",PAPER,15)
    m.pop()
    m.pop()


def baggage(m,p):
    m.base=0
    tone=p["bag"]
    strap=p["strap"]
    what=p["carry"]
    m.push((0.,1.075,-.282),rotation(x=-.067,y=.044))
    if what=="valise":
        m.oval((.0,.0,.0),(.181,.084,.084),tone,LEATHER,n=19,rows=10,power=.29)
        m.oval((.0,.053,.0),(.185,.037,.090),rgb(tone)*1.12,LEATHER,n=19,rows=9,power=.23)
        if m.mid:
            for s in (-1,1):
                x=s*.115
                m.band([(x,-.076,-.066),(x,-.024,-.086),(x,.051,-.094),
                        (x,.088,-.077),(x,.096,.01),(x,.089,.077),(x,.041,.093)],
                       .021,.008,strap,LEATHER,0,steps=3,stitch="b89b78")
                harness_buckle(m,(x,-.004,-.091),.032,.033,0)
                for y in (-.061,.069):
                    m.oval((s*.161,y,-.071),(.020,.018,.017),BRASS,METAL,0,n=10,rows=6,power=.41)
            m.tube([(-.058,.087,-.031),(-.047,.113,-.046),(.047,.113,-.046),(.058,.087,-.031)],
                   .0086,strap,LEATHER,n=9,steps=3)
            m.oval((.051,-.009,-.095),(.021,.039,.003),"c6ab7e",PAPER,0,n=12,rows=6,power=.29,turn=rotation(z=.21))
            m.tube([(.043,.025,-.097),(.048,.061,-.095),(.046,.098,-.06)],.00167,"e1c595",KNIT,0,n=4)
            m.button((.042,.018,-.098),.0044,BRASS,0)
            for k in range(3):
                m.tube([(.041,-.005-k*.009,-.098),(.063,-.005-k*.009,-.098)],.001,"8f5331",PAPER,n=4)
    elif what=="books":
        for i,tone in enumerate(("7b342a","385454","7f502f")):
            m.push((.0,-.046+.043*i,.0),rotation(y=.124-.093*i))
            m.oval((0.,0.,0.),(.158,.021,.093),tone,CLOTH,n=16,rows=7,power=.144)
            if m.mid:
                m.oval((.006,.0,.005),(.155,.015,.092),"c8b18b",PAPER,n=16,rows=7,power=.15)
                for s in (-1,1):
                    m.oval((s*.11,0.,-.091),(.017,.021,.005),BRASS,METAL,n=10,rows=6,power=.37)
                m.oval((.0,.0,-.092),(.039,.009,.003),"cea87c",PAPER,n=10,rows=5,power=.28)
            m.pop()
        m.band([(-.054,-.069,-.086),(-.054,-.053,-.103),(-.054,.05,-.107),
                (-.054,.067,-.091),(-.054,.068,.093),(-.054,.024,.103)],
               .023,.008,strap,LEATHER,0,steps=3,stitch="b98c67")
        harness_buckle(m,(-.054,.003,-.109),.037,.037,0)
    else:
        blanket(m,p,.198,.085,(.0,.0,.0),0)
    m.pop()

def main():
    import sys
    keys=set(sys.argv[1:])
    with Path(__file__).with_name("coach_cast.hfm").open("wb") as stream:
        stream.write(b"HFM1")
        stream.write(struct.pack("<I",len(BONES)))
        stream.write(np.array(BONES,dtype='<f4').tobytes())
        for i,(name,p) in enumerate(PASSENGERS.items()):
            if keys and name not in keys:continue
            for detail in range(3):
                m=Builder(detail,10+i)
                m.face_name="coach_"+name
                p["wave"]=name=="farewell"
                Outerwear(m,p).make()
                seated_pattern(m)
                Face(m,p).make()
                if p['carry']=="letter":letter(m,name=="reader")
                else:baggage(m,p)
                assert len(m.stack)==0
                m.export(stream,"coach_"+name+"_"+str(detail))
        stream.write(b'\x00\x00')

if __name__=="__main__":main()
