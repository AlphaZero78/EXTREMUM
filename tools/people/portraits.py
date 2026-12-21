"""Headwear interface and a small crowd silhouette on the shared head joint.

Near and medium-distance skin, eyes and hair are separate surfaces built by
head_sculpt.py. The wide-angle actor still uses a single draw call. Its
profile and hairline are taken from the same cage used by the near view.
"""
from functools import lru_cache
import numpy as np
from scipy.spatial import ConvexHull
from head_basis import CAST, RAW, build_face, smooth, bell
from shape import rgb, norm, skin_for, SKIN

@lru_cache(None)
def outline(name):
    with np.load(RAW) as cage:
        original,_=build_face(name,dict(cage))
    eye=CAST[name][4]
    x,y,z=original.T
    # Bin the head into small regions and collect only the outside points.
    front=smooth(-.072,-.111,z)
    mask=y>eye-.066-.052*front
    p=original[mask]
    key=np.rint(p/[.014,.013,.014]).astype(int)
    bins,inv=np.unique(key,axis=0,return_inverse=True)
    centre=np.array([0.,eye,-.041])
    far=np.linalg.norm(p-centre,axis=1)
    ranks=np.lexsort((-far,inv))
    pick=ranks[np.r_[True,np.diff(inv[ranks])!=0]]
    sample=p[pick]
    hull=ConvexHull(sample)
    used,index=np.unique(hull.simplices,return_inverse=True)
    index=index.reshape(-1,3)
    v=sample[used]
    outward=hull.equations[:,:3]
    a,b,c=v[index].transpose(1,0,2)
    flip=(np.cross(b-a,c-a)*outward).sum(1)>0
    index[flip]=index[flip,::-1]
    n=np.zeros_like(v)
    for k in range(3):np.add.at(n,index[:,k],outward)
    return v,norm(n),index

class Portrait:
    def __init__(self,m,p):
        self.m,self.p=m,p
        self.skin,self.hair=rgb(p['skin']),rgb(p['hair'])
        self.eyes=p['eyes']

    def contour(self):
        m=self.m
        m.base=3
        if m.mid:return
        name=m.face_name
        p,n,t=outline(name)
        x,y,z=p.T
        eye=CAST[name][4]
        scalp=smooth(eye+.049,eye+.060,y+.114*smooth(-.132,.022,z))
        shade=1.-.23*bell(y,eye,.011)*bell(np.abs(x),.033,.016)*smooth(-.08,-.125,z)
        shade*=1.-.17*bell(y,eye-.071,.009)*bell(x,0.,.028)
        tone=(self.skin*(1.-scalp[:,None])+self.hair*scalp[:,None])*shade[:,None]
        colors=np.column_stack([tone,np.full(len(p),(SKIN+.5)/16.)])
        ids,weights=skin_for(p,3)
        m.groups.append((p.copy(),n.copy(),colors,p[:,[0,1]],ids,weights,t+m.count))
        m.count+=len(p)
