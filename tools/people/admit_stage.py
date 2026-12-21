"""Offline patterns for admission_cast.gd. Run from the project's root:
  python -B tools/people/admit_stage.py
  godot --headless --path . --script res://tools/people/admit_bake.gd
Optional arguments: clerk, visitor, child, desk, ticket.
The existing platform, coach, shared skin and materials are read-only inputs.
"""
import os,sys
os.environ["OPENBLAS_NUM_THREADS"]="1"
os.environ["OMP_NUM_THREADS"]="1"
os.environ["MKL_NUM_THREADS"]="1"
from shape import *
from admit_portraits import Uncovered
from admit_cloth import Indoor,BRASS,droplet

def actor(name,wardrobe,tones,*,width=1.,shade=0,bridge=1.,young=False,brow=.016):
    cols=dict(zip(['body','panel','trim','shirt','trouser','shoe'],wardrobe.split()))
    skin,cheek,hair=tones.split()
    return dict(id=name,**cols,skin=skin,cheek=cheek,hair=hair,jaw=width,brow=brow,
            eyes=1.642,beard=shade,bridge=bridge,young=young)

PATTERNS={
  "clerk": (26,actor("clerk","306468 293e46 b6a67b d8cfb7 304049 4c3429",
             "d9a17e b65a50 34231e",width=.927,bridge=.861,young=True,brow=.0155)),
  "visitor": (20,actor("visitor","95623d 694329 c19761 808075 494944 483728",
             "bf8868 a85946 39322e",width=1.078,shade=1,bridge=1.031,brow=.0147)),
  "child": (29,actor("child","c98939 8e4932 d2a76f 445f66 394d60 68402d",
             "dba785 c46e60 2f251f",width=.919,bridge=.722,young=True,brow=.0146)),
}

def small_box(m,base,ext,col,kind,p=.23):
    m.oval(base,ext,col,kind,0,n=15,rows=7,power=p)

def ticket(m):
    # The contacts of both hands take the diagonal edges of this card.
    # Perforated cheeks, registration slashes, seal and wave marks are geometry.
    m.oval([.0,.0,.0],[.081,.00118,.052],"ecd7a3",PAPER,0,n=24,rows=8,power=.176)
    for side in (1,-1):
        m.push(turn=rotation(x=math.pi*.5*side))
        # The rolled edge surrounds a flat unperforated print surface. The
        # pole of a superellipse alone would leave a cut-out at this scale.
        face=np.array([[[x,y,-.001186] for x in [-.063,.0,.063]] for y in [-.038,.038]])
        m.surface(face,"ecd7a3",PAPER,0,wrap=False,out=FWD)
        ink='285a61'
        small_box(m,(-.054,.0,-.00124),(.022,.046,.00023),ink,PAPER)
        droplet(m,(-.054,.005,-.00182),.0184,"e8d49e",PAPER,0)
        for y in (-.017,-.022):
            m.tube([(-.068,y,-.00191),(-.062,y-.0016,-.00191),(-.055,y,-.00191),(-.047,y+.001,-.00191),(-.039,y,-.0019)],
                   .00082,"c6b378",PAPER,0,n=5,steps=2)
        for y in (-.045,.045):
            m.tube([(-.028,y,-.00139),(.074,y,-.00139)],.00068,ink,PAPER,0,n=4)
        for j in range(9):
            y=-.039+j*.0089
            m.tube([(-.027,y,-.00142),(-.027,y+.0045,-.00142)],.00067,ink,PAPER,0,n=4)
        m.tube([(-.021,.025,-.00151),(.063,.025,-.00151)],.00182,ink,PAPER,0,n=5)
        for k in range(3):
            y=.009-k*.01
            m.tube([(-.021,y,-.00141),(.032-.013*(k%2),y,-.00141)],.00051,"866b45",PAPER,0,n=5)
        for r,color,d in ((.015,"a23e31",.0015),(.0119,"e4be89",.00187),(.0091,"b84236",.00202)):
            small_box(m,(.053,-.017,-d),(r,r,.00031),color,PAPER,.99)
        m.pop()

def ledger(m):
    # Raised paper edges, brass binding, unused tabs and a ribbon bookmark.
    m.push([-.356,1.02,-.21],rotation(y=-.037))
    small_box(m,(.0,.0032,.0),(.225,.0035,.151),"3c423a",LEATHER)
    small_box(m,(.0,.0093,.0),(.012,.0093,.151),"713e2c",LEATHER,.68)
    for s in (-1.,1.):
        for y,color,w in [(.0086,"c3a878",.105),(.012,"d5bd8d",.104),(.0159,"ddc898",.103)]:
            small_box(m,(s*.11,y,.0),(w,.00217,.139),color,PAPER)
        for k in range(2):
            m.tube([(s*.214,.009+k*.005,-.132),(s*.217,.008+k*.005,.0),(s*.214,.008+k*.005,.125)],
                   .00064,"7c6947",PAPER,0,n=4)
        # Actual page curvature follows the spine and the lifted corners.
        aa=np.linspace(.0,1.,24)[None,:]
        t=np.linspace(-1.,1.,22)[:,None]
        def height(a,t):
            return .0183+.0033*np.exp(-((a-.07)/.092)**2)+.0037*(a**7)*(t**8)
        x=s*(.0087+aa*.206)+0.*t
        z=t*.138+0.*aa
        y=height(aa,t)
        m.surface(np.stack([x,y,z],axis=2),"ecd9ad",PAPER,0,out=UP,wrap=False)
        ink="7b715f"
        for j in range(12):
            z=-.110+.020*j
            m.tube([(s*(.0087+.206*a),height(a,z/.138)+.00021,z) for a in np.linspace(.046,.93,12)],
                   .0004 if j<11 else .0012,ink,PAPER,0,n=4)
        for a in [.071,.192,.517,.705,.915]:
            m.tube([(s*(.0087+.206*a),height(a,0.)+.00023,-.11),(s*(.0087+.206*a),height(a,0.)+.00023,.109)],
                   .00059 if a!=.192 else .00092,ink if a!=.192 else "a44836",PAPER,0,n=4)
        for j in range(9):
            z=-.103+j*.02
            h=height(.26,z/.138)+.00037
            for begin,end in ((.223,.372+.132*m.rng.random()),(.549,.624+.052*m.rng.random())):
                xx=np.linspace(begin,end,17)
                zz=z+.00168*np.sin(169.*xx+j*3.64)+m.rng.uniform(-.0012,.0012,len(xx))
                m.tube(np.column_stack([s*(.0087+xx*.206),h+xx*.0,zz]),.00065,
                       "635749" if j!=5 else "9f3d38",PAPER,0,n=4)
        for z in (-.128,.128):
            small_box(m,(s*.216,.0084,z),(.009,.0041,.018),BRASS,METAL,.32)
            small_box(m,(s*.201,.0083,z*1.11),(.023,.005,.006),BRASS,METAL,.31)
    for z in np.linspace(-.113,.113,6):
        a=np.linspace(0.,math.pi,14)
        m.tube(np.stack([.014*np.cos(a),.016+.014*np.sin(a),z+a*.0],axis=1),.00158,BRASS,METAL,0,n=6,axis=FWD)
    for i,color in enumerate(("b95438","408080","bd9149")):
        small_box(m,(.221,.011,.077-.057*i),(.015,.0017,.021),color,PAPER,.19)
    m.band([(-.006,.015,-.104),(-.012,.013,-.144),(-.028,.003,-.164),(-.052,.002,-.177)],
           .014,.002,"ad402a",CLOTH,0,normal=UP,steps=3)
    m.pop()

def tray(m):
    m.push([.05,1.020,-.214])
    small_box(m,(0.,.005,.0),(.107,.0048,.075),"553729",LEATHER)
    for s in (-1.,1.):
        small_box(m,(s*.104,.014,.0),(.0036,.013,.074),BRASS,METAL)
    small_box(m,(.0,.021,.069),(.105,.02,.004),BRASS,METAL)
    # The spare forms sit directly on their own stack. Leave the upper
    # front corner free for the moving card and the clerk's fingertips.
    for j in range(13):
        col=("cdb689","dbca9b","c6af84","e1c893","d7b878","bca473","d9c898")[j%7]
        small_box(m,(-.0018*math.sin(j*3.4),.01164+j*.0035,.0019*math.cos(j*4.1)),
                  (.081,.00183,.0515),col,PAPER,.108)
    for x in (-.086,.086):
        small_box(m,(x,.027,.032),(.003,.019,.022),BRASS,METAL)
    m.push((.0,.0564,.0))
    ticket(m)
    m.pop()
    m.pop()
    # Fitted ink bottle and a well-worn pad next to the hard-cover ledger.
    m.push([-.663,1.020,-.195])
    small_box(m,(.0,.005,.0),(.060,.005,.064),"48382c",LEATHER)
    m.loft([(.009,.034,.034),(.015,.041,.041),(.073,.041,.041),(.08,.032,.032),
            (.086,.022,.022),(.103,.022,.022)],"1f3841",GLASS,0,n=25,m=2,power=.59)
    m.loft([(.096,.023,.023),(.099,.028,.028),(.116,.028,.028),(.119,.025,.025)],
           BRASS,METAL,0,n=25,m=1)
    m.oval((.0,.119,.0),(.025,.002,.025),"503b2e",LEATHER,0,n=19,rows=7)
    for j in range(28):
        t=j/28.*TAU
        a=.028*math.sin(t)
        b=.028*math.cos(t)
        m.tube([(a,.1,b),(a,.116,b)],.00083,"bda174",METAL,0,n=4)
    m.pop()

def main():
    names=set(sys.argv[1:])
    all_keys={*PATTERNS,'ticket','desk'}
    if names-all_keys:raise ValueError(names-all_keys)
    with Path(__file__).with_name("admit_cast.tmp").open("wb") as stream:
        stream.write(b"HFM1")
        stream.write(struct.pack("<I",len(BONES)))
        stream.write(np.array(BONES,dtype='<f4').tobytes())
        for name,(index,p) in PATTERNS.items():
            if names and name not in names:continue
            for detail in range(3):
                m=Builder(detail,index)
                Indoor(m,p).make()
                Uncovered(m,p).make()
                assert len(m.stack)==0
                m.export(stream,f"admit_{name}_{detail}")
        for name,callback in [("desk",(ledger,tray)),("ticket",(ticket,))]:
            if names and name not in names:continue
            m=Builder(0,30)
            for call in callback:call(m)
            assert len(m.stack)==0
            m.export(stream,"admit_"+name)
        stream.write(b'\x00\x00')

if __name__=='__main__':main()
