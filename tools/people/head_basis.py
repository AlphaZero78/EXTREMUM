"""Parametric casting for the original EXTREMUM residents.
Only a CC0 quad cage for head + neck, and its facial landmark deltas,
are kept in the build data. The character meshes and shader are native.
"""
from pathlib import Path
import numpy as np,io,gzip,os
from functools import lru_cache
from head_sources import CACHE, NAMES, ROOT
RAW=Path(__file__).with_name("head_cage.npz")

def read_cage():
    v0=[];tex=[];quads=[];uvid=[];landmarks={}
    active=""
    for line in (CACHE/"3dobjs/base.obj").read_text().splitlines():
        if line.startswith("v "):
            v0.append([float(item) for item in line.split()[1:4]])
        elif line.startswith("vt "):
            tex.append([float(item) for item in line.split()[1:3]])
        elif line.startswith("g "):
            active=line.split()[1]
        elif line.startswith("f "):
            split=[[int(i)-1 for i in t.split('/')[:2]] for t in line.split()[1:]]
            if active=="body":
                quads.append([a for a,b in split]);uvid.append([b for a,b in split])
            elif active.startswith("joint-"):
                landmarks.setdefault(active[6:],set()).update(a for a,b in split)
    return np.array(v0),np.array(tex),np.array(quads),np.array(uvid),{k:sorted(ids) for k,ids in landmarks.items()}

@lru_cache(None)
def read_target(name):
    data=np.loadtxt(io.BytesIO(gzip.decompress((CACHE/name).read_bytes())))
    delta=np.zeros((19158,3))
    delta[data[:,0].astype(int)]=data[:,1:]
    return delta

def regions(quads):
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    count,labels=connected_components(coo_matrix((np.ones(quads.size),(quads.ravel(),np.roll(quads,-1,axis=1).ravel())),shape=(quads.max()+1,)*2),directed=False)
    return sorted((np.where(labels==j)[0] for j in np.unique(labels[quads]) if np.count_nonzero(labels==j)>=6),key=len,reverse=True)
# sex, age blend, East Asian target weight, ear width, eye height,
# vertical envelope to brow / chin, cheek prominence (+mm), mandible scaling.
CAST={
 "admit_clerk":("female",.105,.79,.084,1.641,.118,.111,1.5,.925),
 "admit_visitor":("male",.35,.67,.090,1.642,.115,.120,.5,1.06),
 "admit_child":("female",-.86,.72,.098,1.645,.144,.103,2.,.94),
 "keeper":("male",.42,.84,.089,1.641,.117,.119,2.,1.06),
 "traveller":("female",.042,.94,.085,1.643,.116,.108,1.8,.915),
 "medic":("female",.18,.43,.083,1.641,.122,.112,1.,.95),
 "parent":("female",.083,.89,.084,1.64,.114,.115,1.,.911),
 "technician":("male",.24,.62,.093,1.64,.113,.116,-.6,1.07),
 "stoker":("male",.47,.52,.092,1.642,.119,.118,2.3,1.08),
 "climber":("male",.125,.77,.089,1.642,.115,.11,0.,.945),
 "teacher":("female",.36,.95,.087,1.641,.12,.111,1.9,1.028),
 "apprentice":("female",-.13,.82,.084,1.643,.117,.103,1.,1.01),
 "foreman":("male",.60,.82,.092,1.64,.117,.118,2.4,1.083),
 "coach_farewell":("female",.067,.695,.084,1.642,.115,.108,1.17,.96),
 "coach_reader":("male",.70,.71,.09,1.641,.121,.117,.9,.96),
 "coach_porter":("male",.31,.92,.091,1.642,.113,.113,1.59,1.073),
 "coach_pupil":("female",-.19,.87,.0835,1.642,.119,.105,1.2,.926),
 "coach_post":("female",.25,.74,.084,1.642,.116,.114,2.,.985),
 "coach_quarry":("male",.51,.78,.092,1.642,.114,.117,1.88,1.08),
 "registrar":("male",.154,.64,.085,1.643,.115,.108,.57,.941),
 "assistant":("female",.465,.89,.087,1.64,.118,.113,1.83,1.045),
 "lodger":("female",.031,.52,.0835,1.642,.116,.108,.27,.98),
 "turner":("male",.39,.48,.0895,1.642,.113,.118,.82,.918),
 "coach_listener":("male",.13,.62,.085,1.64,.116,.111,1.08,1.02),
 "coach_story":("male",.661,.82,.09,1.642,.117,.114,.42,1.048),
 "coach_window":("female",.063,.55,.083,1.64,.122,.108,1.08,.936),
}
def smooth(lo,hi,x):
    v=np.clip((x-lo)/(hi-lo),0.,1.)
    return v*v*(3.-2.*v)
def bell(x,center,w):
    return np.exp(-((x-center)/w)**2)
def crop():
    src,uv,q,qi,groups=read_cage()
    ok=(src[q,1].min(1)>5.75)&(np.abs(src[q,0]).max(1)<.92)
    mask=regions(q[ok])[0]
    ok &= np.all(np.isin(q,mask),axis=1)
    ids,quads=np.unique(q[ok],return_inverse=True)
    indices,face_uv=np.unique(qi[ok],return_inverse=True)
    data=dict(original=ids,quads=quads.reshape(-1,4),tex=uv[indices].astype(np.float32),uvquads=face_uv.reshape(-1,4))
    all_ids=np.concatenate([ids,*[groups[i] for i in ("l-eye","r-eye","jaw","l-lowerlid","l-upperlid")]])
    data["origin"]=src[all_ids].astype(np.float32)
    for name in NAMES:
        if name.endswith('target.gz'):
            key=Path(name).name.split('.')[0]
            data[key]=read_target(name)[all_ids].astype(np.float32)
    np.savez_compressed(RAW,**data)

def build_face(name,basis):
    sex,age,inter,width,eyeline,cranium,chin,cheeks,jaw=CAST[name]
    neutral=basis['origin'].astype(np.float64)
    for kind,weight in (('asian',inter),('caucasian',1.-inter)):
        for year,blend in (('young',1.-abs(age)),('old' if age>=0 else 'child',abs(age))):
            neutral+=basis[kind+'-'+sex+'-'+year]*(weight*blend)
    idx={v:i for i,v in enumerate(basis['original'])}
    anchors=neutral[-40:].reshape(5,8,3).mean(1)
    eye=(anchors[0]+anchors[1])*.5
    scale_x=width/neutral[idx[12038],0]
    scale_up=cranium/(neutral[idx[881],1]-eye[1])
    # The chin marker lies a short distance inside the jaw.
    scale_down=chin/(eye[1]-anchors[2,1]+.074)
    scale_z=(.109 if name=="admit_child" else .099 if sex=='male' else .096)/(eye[2]-neutral[idx[12038],2])
    scale_z=np.clip(scale_z,.105,.145)
    x,y,z=(neutral-eye).T
    x=-x*scale_x
    z=-z*scale_z-(.125 if name=="admit_child" else .117)
    y=y*(scale_down+(scale_up-scale_down)*smooth(-.23,.08,y))+eyeline
    ax=np.abs(x)
    x*=1.+(jaw-1)*bell(y,1.562,.038)*smooth(.013,.048,ax)
    z-=cheeks*.001*bell(ax,.044,.021)*bell(y,1.613,.026)*smooth(-.04,-.105,z)
    # Narrow the neck beneath the mastoid to meet the collar cleanly.
    neck=(1.-smooth(1.54,1.596,y))*smooth(-.107,-.067,z)
    z=z*(1.-neck*.091)-.0016*neck
    x*=1.-neck*.08
    positions=np.column_stack([x,y,z])
    return positions[:-40],positions[-40:].reshape(5,8,3).mean(1)
def skulls():
    basis=dict(np.load(RAW))
    q=basis['quads']
    tri=np.vstack([q[:,[0,1,2]],q[:,[2,3,0]]])
    for name in CAST:
        v,a=build_face(name,basis)
        np.savez(CACHE/(name+'.npz'),pos=v,tri=tri,eyes=a[:2],original=basis['original'])
        if name.startswith("admit") or name in ['traveller','coach_farewell','keeper']:
            print(name,'eyes',a[:2].round(4).tolist(),'ear',v[basis['original']==12038].round(4),'bounds',v.min(0).round(4),v.max(0).round(4))
if __name__=="__main__":
    if not RAW.exists():crop()
    skulls()
