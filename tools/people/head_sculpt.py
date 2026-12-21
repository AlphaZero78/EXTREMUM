"""Bake original animated heads for EXTREMUM. Units in metres unless marked.
The CC0 cage, landmarks and source pigments are prepared in head_basis.py and
skin_tiles.gd. No source atlas, runtime Python or external loaders in game.
"""
import os
os.environ['OPENBLAS_NUM_THREADS']='1'
os.environ['OMP_NUM_THREADS']='1'
from functools import lru_cache
import argparse
import struct
import numpy as np
from scipy import sparse
from scipy.sparse.csgraph import dijkstra
from scipy.spatial import cKDTree
from scipy.interpolate import CubicSpline, PchipInterpolator, LinearNDInterpolator
from head_basis import RAW, CAST, CACHE, ROOT, build_face, regions, smooth, bell
from shape import norm, hexcolor, skin_for
import groom

# Complexion is tied to hands and ears. Separate casts can share a UV map
# while keeping their own warm/cool undertones, irises and brow arches.
# map, base, hair, medial elevation, crest, tail, thickness, hazel
FEATURES={
    "admit_clerk": (0,"d9a17e","3b2824",14.9,20.1,13.6,5.8,.13),
    "admit_visitor":(1,"bf8868","362d2b",13.9,17.7,11.1,7.3,.29),
    "admit_child":(0,"dba785","462f28",16.,19.8,13.4,4.4,.07),
    "keeper":(1,"bf8766","483931",14.,17.1,10.7,7.2,.28),
    "traveller":(0,"dba482","34251f",14.2,19.2,14.1,5.7,.21),
    "medic":(5,"dba17d","453021",13.5,20.7,14.6,5.4,.65),
    "parent":(0,"d49b79","342827",15.4,18.6,13.6,5.9,.23),
    "technician":(2,"b87857","312521",13.9,17.5,14.5,7.8,.22),
    "stoker":(1,"b57452","372823",12.8,19.1,11.1,7.5,.47),
    "climber":(2,"b97b55","332722",14.2,18.7,14.6,6.1,.41),
    "teacher":(3,"d79e7e","382825",15.6,19.3,12.4,5.9,.26),
    "apprentice":(0,"d99971","352321",14.2,18.7,14.7,5.8,.13),
    "foreman":(4,"c4906b","675d53",12.2,16.2,10.1,8.8,.36),
    "coach_farewell":(5,"daa482","3c2925",15.5,20.2,12.6,6.2,.52),
    "coach_reader":(4,"c99173","685848",14.1,18.6,11.8,7.6,.67),
    "coach_porter":(1,"b98060","392e2b",13.1,18.1,15.6,7.2,.18),
    "coach_pupil":(0,"dba780","30231d",14.8,20.,16.2,5.6,.08),
    "coach_post":(3,"c68b6c","45352d",13.1,18.2,12.6,6.7,.39),
    "coach_quarry":(1,"bd8664","54443c",14.3,17.2,11.1,8.2,.48),
    "registrar":(2,"c69476","31241c",13.97,19.8,13.8,6.87,.16),
    "assistant":(3,"ca9377","554038",13.9,17.7,13.7,5.7,.19),
    "lodger":(5,"cf9875","423028",14.8,19.9,13.6,6.13,.42),
    "turner":(1,"bb885f","3f3028",14.7,17.34,11.4,7.53,.52),
    "coach_listener":(2,"c99267","372620",14.,18.77,10.2,7.05,.43),
    "coach_story":(4,"c58e67","615245",13.64,17.68,12.32,8.12,.24),
    "coach_window":(0,"d3a180","372925",16.12,20.57,14.2,5.73,.16),
}
CAGE=dict(np.load(RAW))
Q=CAGE["quads"]
UVQ=CAGE["uvquads"]
TEX=CAGE["tex"].copy()
TEX[:,1]=1.-TEX[:,1]
TEX=(TEX*2048-[1280.,336.])/[768.,1440.]
ISLANDS=regions(UVQ)
FACE,MOUTH,RIGHT,LEFT,NECK=range(5)
MASK=np.zeros(len(Q),int)
for idx,island in enumerate(ISLANDS):
    MASK[np.isin(UVQ[:,0],island)]=idx
PIGMENT,INNER,STRAND,GLOBE,THROAT,ENAMEL,WET=range(7)
ONE=np.eye(3)[0]
UP=np.eye(3)[1]
FWD=-np.eye(3)[2]

def average(mat):
    shape=np.asarray(mat.sum(axis=1)).ravel()
    return sparse.diags(1./np.maximum(shape,1.))@mat

def subdivision(faces):
    """One Catmull-Clark refinement, keeping geometric and UV seams separate."""
    n=faces.max()+1
    nface=len(faces)
    start=faces.ravel()
    end=np.roll(faces,-1,axis=1).ravel()
    edge,ids,count=np.unique(np.sort(np.c_[start,end],axis=1),axis=0,
                              return_counts=True,return_inverse=True)
    ids=ids.ravel()
    ne=len(edge)
    fids=np.repeat(np.arange(nface),4)
    eids=np.repeat(np.arange(ne),2)
    def graph(i,j,shape):
        return sparse.csr_matrix((np.ones(len(i)),(i,j)),shape=shape)
    ve=graph(edge.ravel(),eids,(n,ne))
    vf=graph(start,fids,(n,nface))
    ef=graph(ids,fids,(ne,nface))
    valence=np.asarray(ve.sum(axis=1)).ravel()
    vertex=sparse.eye(n,format="csr")
    face=average(vf.T)
    mid=average(ve.T)
    border=count==1
    midpoint=sparse.diags(.5*border+.5)@mid+sparse.diags(.5*~border)@average(ef)@face
    is_edge=np.asarray(ve@border.astype(int)).ravel()>0
    standard=sparse.diags(valence-3.)@vertex+average(vf)@face+2.*average(ve)@mid
    boundary=.5*vertex+.5*average(ve@sparse.diags(border.astype(float)))@mid
    base=sparse.diags((~is_edge)/np.maximum(valence,1))@standard+sparse.diags(is_edge.astype(float))@boundary
    new_faces=np.column_stack([start,n+ids,n+ne+fids,n+np.roll(ids.reshape(-1,4),1,axis=1).ravel()])
    return sparse.vstack([base,midpoint,face]).tocsr(),new_faces,{tuple(e):i+n for i,e in enumerate(edge)}

def surface_normals(p,f):
    # Angle weighting preserves a clean nostril rim and a smooth helix even
    # where the adjacent quad strips have very different edge lengths.
    out=np.zeros_like(p)
    a,b,c=(p[k] for k in f.T)
    normal=norm(np.cross(b-a,c-a))
    for i in range(3):
        j,k,l=np.roll(f,i,axis=1).T
        cosine=(norm(p[k]-p[j])*norm(p[l]-p[j])).sum(1)
        w=np.arccos(np.clip(cosine,-1.,1.))
        np.add.at(out,j,normal*w[:,None])
    return norm(out)

@lru_cache(None)
def cage_operators():
    vertex,fc,edges=subdivision(Q)
    uv,fu,unused=subdivision(UVQ)
    assert np.allclose(np.asarray(vertex.sum(axis=1)),1.)
    return vertex,fc,edges,uv,fu

def tris(q):
    return np.vstack([q[:,[0,1,2]],q[:,[2,3,0]]])

@lru_cache(None)
def topology(coarse):
    W,f,edges,T,u=cage_operators()
    if coarse:
        W=W[:Q.max()+1]*.8+sparse.eye(Q.max()+1)*.2
        T=T[:UVQ.max()+1]*.8+sparse.eye(UVQ.max()+1)*.2
        f,u,kinds=Q,UVQ,MASK
    else:kinds=MASK.repeat(4)
    tex=T@TEX
    # Every UV vertex addresses one geometric vertex. Unsplit surface
    # normals and expression coefficients agree exactly at all seams.
    ids=np.zeros(len(tex),int)
    ids[u.ravel()]=f.ravel()
    assert np.all(ids[u]==f)
    kinds_of_vertex=np.zeros(len(tex),int)
    kinds_of_vertex[u.ravel()]=np.repeat(kinds,4)
    select=np.isin(kinds,[FACE,NECK,MOUTH])
    used,inv=np.unique(u[select],return_inverse=True)
    return W,tris(f),ids[used],tex[used],kinds_of_vertex[used],tris(inv.reshape(-1,4))[:,::-1]

def seam(i):
    return np.intersect1d(Q[MASK==FACE],Q[MASK==i])

@lru_cache(None)
def rings(which):
    from collections import defaultdict
    adj=defaultdict(set)
    for a,b in zip(Q[MASK==FACE].ravel(),np.roll(Q[MASK==FACE],-1,axis=1).ravel()):
        adj[a].add(b)
        adj[b].add(a)
    result=[seam(which)]
    for k in range(4):
        layer=set().union(*(adj[i] for i in result[-1]))-set().union(*map(set,result))
        result.append(np.array(sorted(layer)))
    return result

def radial_order(pts):
    pt=pts-pts.mean(axis=0)
    return np.argsort(np.arctan2(pt[:,1],pt[:,0]))

def rim(p,side,layer,coarse):
    # Follow the *same* edge loop through subdivision. Sorting by its
    # frontal projection alone fails at the inner canthus on a child's head.
    ring=rings(RIGHT if side>0 else LEFT)[layer]
    adj={i:[] for i in ring}
    for a,b in zip(Q.ravel(),np.roll(Q,-1,axis=1).ravel()):
        if a in adj and b in adj:adj[a].append(b)
    order=[ring[0]]
    for _ in range(len(ring)-1):
        order.append(next(j for j in adj[order[-1]] if j not in order))
    edge=cage_operators()[2]
    ids=[]
    for i,j in zip(order,np.roll(order,-1)):
        ids.append(i)
        if not coarse:ids.append(edge[min(i,j),max(i,j)])
    v=p[ids]
    if np.cross(np.mean(v,0)-v[0],v[1]-v[0])[2]>0:v=v[::-1]
    return v

@lru_cache(None)
def throat_weights():
    """Harmonic coordinates from the mastoid seam to the jacket opening."""
    lines=np.column_stack((Q.ravel(),np.roll(Q,-1,axis=1).ravel()))
    unique,ct=np.unique(np.sort(lines,axis=1),axis=0,return_counts=True)
    base=np.unique(unique[ct==1])
    limit=seam(NECK)
    field=np.unique(Q[MASK==NECK])
    n=Q.max()+1
    graph=sparse.csr_matrix((np.ones(len(lines)),lines.T),shape=(n,n))
    A=graph+graph.T
    laplacian=sparse.diags(np.asarray(A.sum(1)).ravel())-A
    open_ids=np.setdiff1d(field,np.r_[base,limit])
    values=np.zeros((n,2))
    values[base,0]=1.
    from scipy.sparse.linalg import splu
    solve=splu(laplacian[open_ids][:,open_ids].tocsc())
    values[open_ids,0]=solve.solve(-(laplacian@values[:,0])[open_ids])
    return field,base,limit,open_ids,solve,laplacian,values[:,0]

def tailored_neck(p,name):
    # Only one surface connects the back of the jaw to the shirt. A second
    # neck cylinder tends to show a diagonal seam as the actor turns.
    field,base,top,mid,solve,L,u=throat_weights()
    male=CAST[name][0]=="male"
    child=name=="admit_child"
    x,y,z=p[base].T
    a=np.arctan2(x,-(z+.01))
    size=.059 if male else .055 if child else .053
    p[base]=np.column_stack([np.sin(a)*size,np.full(len(a),1.401),-.011-np.cos(a)*(size+.004)])
    positions=solve.solve(-L[mid][:,np.r_[base,top]]@p[np.r_[base,top]])
    x,y,z=positions.T
    w=u[mid]
    # A subtle pair of sternomastoid ridges disappears under the collar.
    h=np.sin(np.pi*w)
    azimuth=np.arctan2(x,-(z+.017))
    width=(.048 if male else .043)+.010*w
    # Sternocleidomastoid, the hollow in front of it, and the small rise
    # over the larynx. Preserve the continuous boundary under the jaw.
    width+=.00334*bell(abs(azimuth),1.51-w*1.16,.255)
    width-=.00147*bell(abs(azimuth),1.16-w*1.12,.176)
    width+=(.0039 if male else .00164)*bell(azimuth,0.,.32)*bell(w,.43,.181)
    width-=.00123*bell(w,.237,.08)*bell(azimuth,0.,.71)
    x+=h*.69*(np.sin(azimuth)*width-x)
    z+=h*.69*(-np.cos(azimuth)*(width+.005)-.021+.01*w-z)
    p[mid]=positions

# Signed portrait offsets in millimetres. Keep the temporal bones,
# mastoid, hairline and beard roots undisturbed. The facial proportions
# differ even among residents sharing an age or a pigment source.
# shortened midface, cheek fullness, chin width, bridge, lip width,
# eye spacing, outer lid rise, philtrum length, chin projection.
SCULPT={
    "admit_clerk":(6.4,1.9,2.1,-1.5,.8,1.37,.47,-1.3,.65),
    "admit_visitor":(1.5,.8,1.7,1.4,1.4,1.21,-.82,-.1,1.7),
    "admit_child":(10.3,3.65,3.4,-3.7,-1.72,.48,.29,-1.8,-1.47),
    "keeper":(.65,-.72,.21,.72,.1,1.53,-.36,.36,1.2),
    "traveller":(3.,2.8,1.67,-2.9,1.5,.86,-.07,-.23,.24),
    "medic":(2.2,-.8,-1.78,.65,-.41,1.75,.13,1.51,-.46),
    "parent":(7.9,3.3,3.23,-3.41,.89,-.31,.51,-1.,.5),
    "technician":(1.27,-1.4,2.45,1.78,.9,-.27,.33,.4,.3),
    "stoker":(.41,1.12,.06,.53,.0,1.8,-.16,.26,.32),
    "climber":(2.64,-1.3,.11,-.37,1.28,1.04,.73,.43,.48),
    "teacher":(1.6,.63,2.69,-1.67,-.55,2.41,-.58,.65,1.05),
    "apprentice":(6.5,2.14,1.05,-1.26,.39,1.4,.75,-.83,.35),
    "foreman":(.78,1.2,.39,.51,.0,.64,-.41,.06,.4),
    "coach_farewell":(8.1,2.35,2.31,-3.58,1.87,1.84,.45,-1.67,.33),
    "coach_reader":(.46,-1.13,-.72,1.94,.0,.16,-.64,.2,1.2),
    "coach_porter":(.33,.32,.24,.7,.2,.7,.56,.3,.68),
    "coach_pupil":(5.13,2.9,1.81,-2.45,.7,1.15,-.27,-1.06,.73),
    "coach_post":(1.73,-.25,-.6,.75,1.18,.62,-.3,.47,-.8),
    "coach_quarry":(1.06,.31,.97,1.82,1.03,2.31,-.62,.43,.81),
    "registrar":(3.,1.13,.87,-1.47,1.47,.92,.49,-1.22,1.25),
    "assistant":(4.19,1.94,.46,-.21,.45,-.21,-.52,.23,.36),
    "lodger":(2.47,-.91,-1.46,-.15,.27,.51,-.27,1.,-.31),
    "turner":(2.67,-1.38,1.33,1.71,1.59,.26,-.82,.13,.58),
    "coach_listener":(.74,2.19,.63,-1.85,.78,1.11,.81,-.92,.87),
    "coach_story":(.43,1.07,1.76,1.66,.15,.34,-.86,.7,.24),
    "coach_window":(6.91,3.29,1.13,-1.65,1.06,1.62,.64,.21,.02),
}

def character(p,name):
    short,cheek,chin,depth,lip,orbit,tilt,philtrum,project=SCULPT[name]
    x,y,z=p.copy().T
    ah=(CAST[name][4]-y)*1000
    ax=np.abs(x)*1000
    front=smooth(-.055,-.113,z)
    j=(ax-31.)
    malar=bell(ax,40.,20.)*bell(ah,34.,23.)+.69*bell(ax,38.,18.)*bell(ah,59.,26.)
    muzzle=bell(ah,73.,18.)*bell(ax,19.,15.)
    chin_area=bell(ah,101.,24.)*bell(ax,31.,21.)
    eyes=bell(ax,30.,23.)*bell(ah,-1.,16.)
    bridge=bell(ah,35.,20.)*bell(ax,0.,12.5)
    shortening=smooth(8.,77.,ah)*(.94+.06*bell(ax,0.,37.))
    near_lip=bell(ax,0.,24.)*bell(ah,69.,15.)
    p[:,1]+=(short*shortening-philtrum*near_lip+tilt*j*.079*eyes)*front*.001
    p[:,0]+=(malar*cheek*.55+chin_area*chin+muzzle*lip+orbit*eyes)*front*np.sign(x)*.001
    p[:,2]-=(cheek*malar+depth*bridge+project*bell(ah,98.,16.)*bell(ax,.0,22.))*front*.001
    # A soft, closed lip line at rest. In speech the lower lip and jaw
    # part together while the upper incisors stay fixed to the maxilla.
    lip_edge=p[seam(MOUTH)]
    mouth=np.abs(p[:,0])<.04
    weights=bell(p[mouth,0,None],lip_edge[None,:,0],.0048)
    line=(weights@lip_edge[:,1])/np.maximum(weights.sum(1),1.e-16)
    d=(p[mouth,1]-line)*1000
    fold=smooth(.028,.01,ax[mouth]*.001)*front[mouth]
    close=(1.-smooth(-.52,.66,d))*.85-.245
    p[mouth,1]+=.00125*close*fold*bell(d,0.,7.2)
    p[mouth,2]-=.00141*fold*bell(d,-3.,4.84)

def local_face(name):
    skull,a=build_face(name,CAGE)
    p=skull.copy()
    tailored_neck(p,name)
    character(p,name)
    child=name=="admit_child"
    # The lid openings and upper cheek follow the head's own landmarks.
    # Keep the scalp, ears and facial hair roots in the unchanged bind pose.
    for which,side in ((RIGHT,1.),(LEFT,-1.)):
        lid=p[rings(which)[2]]
        x0=(lid[:,0].max()+lid[:,0].min())*.5
        y0=(lid[:,1].max()+lid[:,1].min())*.5
        x,y,z=p.T
        zone=bell(x,x0,.023)*bell(y,y0,.014)*smooth(-.088,-.117,z)
        p[:,0]+=zone*(x-x0)*(.178 if not child else .144)
        p[:,1]+=zone*(y-y0)*(.016 if not child else .047)
    return skull,p

def cstrip(size,kind,col):
    return np.column_stack([np.broadcast_to(col,(size,3)),np.full(size,(kind+.5)/16.)])

def accumulate(shape,index,values):
    out=np.zeros(shape)
    np.add.at(out,index,values)
    return out

def grid_index(rows,cols):
    i=(np.arange(rows-1)[:,None]*cols+np.arange(cols-1)).ravel()
    return np.vstack([np.column_stack([i,i+1,i+cols]),np.column_stack([i+cols+1,i+cols,i+1])])

def aligned(p,n,index):
    a,b,c=(p[k] for k in index.T)
    if (np.cross(b-a,c-a)*n[index[:,0]]).sum()>0:return index[:,::-1]
    return index
def lip_distance(self):
    """Separate the two lip loops by anatomical connectivity. Heights
    alone fail where the lower lip overlaps the upper at rest."""
    boundary=np.intersect1d(self.id[self.kind==FACE],self.id[self.kind==MOUTH])
    p=self.p
    ring=set(boundary.tolist())
    graph=self.id[self.faces]
    edges=np.unique(np.sort(np.column_stack((graph.ravel(),np.roll(graph,-1,axis=1).ravel())),axis=1),axis=0)
    # Only use edges shared across the UV islands, avoiding a shortcut
    # through diagonal edges right at the corners of a mouth.
    rim=[]
    for ch in (FACE,MOUTH):
        panel=graph[self.kind[self.faces[:,0]]==ch]
        local=panel[np.isin(panel,boundary).sum(1)>=2]
        a,b=local.ravel(),np.roll(local,-1,axis=1).ravel()
        rim.append({(min(i,j),max(i,j)) for i,j in zip(a,b) if i in ring and j in ring})
    neighbours={i:[] for i in boundary}
    for i,j in (rim[0]&rim[1]):
        neighbours[i].append(j)
        neighbours[j].append(i)
    first=boundary[np.argmin(p[boundary,0])]
    last=boundary[np.argmax(p[boundary,0])]
    tracks=[]
    for start in neighbours[first]:
        line=[first,start]
        while line[-1]!=last:
            previous,here=line[-2:]
            following=[i for i in neighbours[here] if i!=previous]
            if len(following)!=1 or len(line)>len(boundary):raise ValueError("Abnormal lip edge")
            line.append(following[0])
        tracks.append(line[1:-1])
    tracks.sort(key=lambda line:-np.mean(p[line,1]))
    src,dst=edges.T
    length=np.linalg.norm(p[dst]-p[src],axis=1)
    route=sparse.csr_matrix((length,(src,dst)),shape=(len(p),len(p)))
    return np.stack([dijkstra(route,indices=line,min_only=True,directed=False,limit=.039) for line in tracks])

class CastFace:
    def __init__(self,name,coarse):
        self.name=name
        self.coarse=coarse
        self.sex,self.age=CAST[name][:2]
        self.eye=CAST[name][4]
        self.skin_id,skin,brow,self.inner,self.crest,self.tail,self.thick,self.hazel=FEATURES[name]
        self.skin=hexcolor(skin)
        self.inner-=.8 if self.sex=='female' else .21
        self.crest-=1.6 if self.sex=='female' else .56
        self.tail-=.76 if self.sex=='female' else .20
        self.hair=hexcolor(brow)
        self.seed=list(CAST).index(name)
        self.rng=np.random.default_rng(39167+self.seed*97+int(coarse))
        self.child=name=="admit_child"
        self.female=self.sex=="female"
        self.sections=[]
        self.count=0
        self.raw,base=local_face(name)
        self.bind_shape=base
        W,faces,ids,uv,channels,f=topology(coarse)
        self.p=p=W@base
        self.id=ids
        self.kind=channels
        self.uv=uv.copy()
        self.faces=f
        self.normals=surface_normals(p,faces)
        self.mouth=p[seam(MOUTH)]
        self.edges={}
        self.centres={}
        for s in [-1.,1.]:
            for i in (2,3,4):self.edges[s,i]=rim(p,s,i,coarse)
            lid=self.edges[s,2]
            eye=(lid.max(0)+lid.min(0))*.5
            eye[2]=lid[:,2].min()-.00145
            eye[0]-=.00025*s
            self.centres[s]=eye
        # Evaluate the forehead surface once. Even the smallest short hair
        # follows the real temple slope rather than a floating flat strip.
        front=(p[:,1]>self.eye+.004)&(p[:,1]<self.eye+.063)&(p[:,2]<-.081)
        self.skin_z=LinearNDInterpolator(p[front,:2],p[front,2])
        self.skin_n=LinearNDInterpolator(p[front,:2],self.normals[front])
        # A broad cheek sample cancels differences in the illumination
        # baked into the reference pigments. The hands then match the face.
        tile=np.fromfile(CACHE/("arch%d.bin"%self.skin_id),np.uint8).reshape(1440,768,3)
        x,y,z=p[ids].T
        cheek=(channels==FACE)&(np.abs(np.abs(x)-.035)<.013)&(np.abs(y-self.eye+.029)<.012)&(z<-.107)
        keys=np.clip((uv[cheek]*[768.,1440.]).astype(int),[0,0],[767,1439])
        self.ref=np.median(tile[keys[:,1],keys[:,0]],axis=0)/255.

    def blink_delta(self,pos,s):
        """Slide the lids down/up onto a slightly sloping contact curve.
        The movement is in millimetres in the rotating head's own axes."""
        c=self.centres[s]
        x,y,z=(pos-c).T*1000
        inner=s*x
        contact=-2.08+.064*inner+.0071*inner**2
        weight=smooth(19.,10.5,abs(x))*smooth(14.,6.1,y)*smooth(-10.8,-4.4,y)*smooth(20.,11.,z)
        return (contact-y)*weight

    def arch(self,t,s):
        angle=.46*np.sin(self.seed*3.7)*s
        x=(12.75+t*39.8)*(.981 if self.female else 1.047)
        if self.child:x*=1.091
        y=PchipInterpolator([0,.28,.636,1.],
            [self.inner,self.inner*.44+self.crest*.56,self.crest,self.tail])(t)
        thickness=self.thick*(1.-.24*t)*(1.-smooth(.68,1.09,t)*.94)
        thickness*=.7+.3*smooth(-.018,.133,t)
        return x*.001*s,self.eye+.001*(y+angle+.22*np.sin(t*6.31+self.seed+s)),thickness*.001

    def coefficients(self,p):
        x,y,z=p.T
        ax=np.abs(x)
        gate=smooth(-.064,-.112,z)
        # Interpolate the local lip seam, not a fixed jaw height common
        # to all faces. The cupid's bow and mouth corners stay attached.
        near=np.flatnonzero((ax<.065)&(y<self.eye-.015)&(z<-.064))
        middle=np.full(len(p),self.mouth[:,1].mean())
        w=bell(x[near,None],self.mouth[None,:,0],.003)
        middle[near]=(w@self.mouth[:,1])/np.maximum(w.sum(1),1.e-29)
        dy=y-middle
        corners=bell(ax,self.mouth[:,0].max(),.014)*bell(dy,0.,.013)
        cheeks=bell(ax,.041,.019)*bell(y,self.eye-.031,.020)
        smile=(corners*(.76+.24*smooth(.008,.019,ax))+.385*cheeks)*gate
        jaw=(1.-smooth(-.00084,.00084,dy))*smooth(.054,.016,ax)*smooth(1.493,1.534,y)*gate
        jaw*=.78+.22*bell(dy,0.,.019)
        jaw*=1.-smooth(.010,.022,ax)*bell(dy,0.,.008)*.972
        jaw-=.163*bell(dy,.004,.0032)*smooth(.022,.009,ax)*gate
        brow=smooth(.0057,.0135,y-self.eye)*smooth(.046,.023,y-self.eye)
        brow*=smooth(.001,.013,ax)*smooth(.066,.046,ax)*gate*(1.-.25*smooth(.025,.055,ax))
        blink=self.blink_delta(p,-1)+self.blink_delta(p,1)
        return np.column_stack([blink,brow,jaw,smile])

    def articulators(self,p,color):
        """A second set of four local weights for compressing lips, cheek
        lift, nose and glabella. These store barycentric influence only.
        All motion and dialogue timing stays in the game instance."""
        x,y,z=p.T
        a=np.abs(x)
        k=np.floor(color[:,3]*16.).astype(int)
        gate=smooth(-.069,-.114,z)*((k==PIGMENT)|(k==INNER))
        ah=(self.eye-y)*1000.
        cheeks=bell(a,.039,.0187)*bell(ah,24.8,16.4)*smooth(7.,15.8,ah)*gate
        alae=bell(a,.0129,.0068)*bell(ah,38.7,7.7)*gate
        # Compute the signed distance relative to this resident's actual
        # cupid's bow. The commissures and the recessed teeth stay fixed.
        d=np.zeros(len(x))
        q=(gate>.001)&(a<.034)&(ah>36.)&(ah<105.)
        weight=bell(x[q,None],self.mouth[None,:,0],.0036)
        mid=(weight@self.mouth[:,1])/np.maximum(weight.sum(1),1.e-20)
        dist=(y[q]-mid)*1000.
        # At the lip seal d=0. Pressing cannot reverse the order of the
        # upper and lower lip loops even on a fully closed mouth.
        d[q]=np.tanh(dist*.345)*bell(dist,0.,8.5)*smooth(.029,.010,a[q])*gate[q]
        return np.column_stack([gate,.5+.5*d,cheeks,alae])

    def add(self,p,n,color,uv,f,aux=None,ctrl=None):
        if aux is None:aux=np.column_stack([p[:,0],p[:,1]-self.eye])*1000.
        if ctrl is None:ctrl=self.coefficients(p)
        self.sections.append((p,n,color,uv,aux,ctrl,self.articulators(p,color),f+self.count))
        self.count+=len(p)

    def face(self):
        p=self.p[self.id]
        n=self.normals[self.id].copy()
        channel=self.kind
        uv=self.uv.copy()
        uv[channel!=FACE]=.5
        x,y,z=p.T
        ax=np.abs(x)
        gate=smooth(-.071,-.115,z)
        tone=cstrip(len(p),PIGMENT,self.skin)
        # A wind-chapped flush, inner ears, the cold below the eyes and
        # occlusion in the nostrils are fixed to the geometry, not the view.
        flush=bell(ax,.046,.018)*bell(y,self.eye-.032,.018)*gate
        flush+=.57*bell(ax,.006,.013)*bell(y,self.eye-.035,.013)*gate
        flush+=.69*bell(ax,.083,.009)*bell(z,-.028,.024)
        flush*=1.05 if self.child else (.4 if self.name.startswith("admit") else .86)
        tone[:,:3]*=1.+flush[:,None]*[.037,-.055,-.037]
        eye_well=(bell(ax,.032,.021)*bell(y,self.eye+.008,.009)*gate)
        tone[:,:3]*=1.-eye_well[:,None]*[.051,.063,.037]
        # The under-nose occlusion follows the actual surface normals.
        under=bell(ax,.009,.009)*bell(y,self.eye-.045,.011)*gate
        under*=smooth(.13,.77,n[:,2]+.42)*smooth(-.129,-.146,z)
        tone[:,:3]*=1.-under[:,None]*[.64,.70,.68]
        # Keep the narrow ends of the eyebrows visible at medium distance.
        for s in (-1,1):
            t=np.linspace(.0,1.,53)
            bx,by,bw=self.arch(t,s)
            arch_y=np.interp(x*s,bx*s,by)
            width=np.interp(x*s,bx*s,bw)
            patch=bell(y,arch_y,width*.59)*smooth(bx[0]*s-.004,bx[0]*s+.002,x*s)
            patch*=smooth(bx[-1]*s+.003,bx[-1]*s-.004,x*s)*gate
            tone[:,:3]*=1.-patch[:,None]*(.22 if self.coarse else .115)
        edge=(1.-smooth(self.eye+.053,self.eye+.087,y))*(1.-smooth(-.007,.045,z))
        if not self.female:
            chin=bell(y,self.eye-.097,.028)*smooth(.0,-.107,z)*smooth(.082,.043,ax)
            lip=bell(y,self.eye-.057,.0075)*smooth(.037,.013,ax)
            shadow=np.clip(chin+lip*gate,.0,1.)
            tone[:,:3]*=1.-shadow[:,None]*[.131,.066,.042]
        for tag,material,col in ((MOUTH,INNER,[.228,.065,.053]),(NECK,THROAT,self.skin*.928)):
            mask=channel==tag
            tone[mask]=cstrip(int(mask.sum()),material,col)
        # Gradually cool and darken the throat below the jawline. Map the
        # fabric-facing side of the neck in continuous millimetres.
        neck=channel==NECK
        theta=np.arctan2(x[neck],-(z[neck]+.016))
        delta=self.eye-y[neck]
        tendon=bell(abs(theta),1.34-(delta-.11)*6.4,.199)
        notch=bell(delta,.157,.023)*bell(abs(theta),.29,.31)
        tone[neck,:3]*=(1.+.039*tendon-.03*notch-.121*smooth(.144,.204,delta))[:,None]
        tone[neck,:3]*=[.988,.980,.986]
        uv[neck]=np.column_stack([theta*.055,delta])
        coeff=self.coefficients(p)
        upper,lower=np.minimum(.039,lip_distance(self))[:,self.id]
        # Allow the upper vermilion to lift slightly on open vowels. At
        # either corner the strips converge and both weights reach zero.
        hinge=smooth(.023,.009,ax)
        zone=smooth(.019,.008,np.minimum(upper,lower))*hinge
        bite=smooth(-.006,.006,upper-lower)
        along=.94+.06*bell(lower,.004,.005)
        open_lip=bite*along-.235*(1.-bite)*bell(upper,.003,.01)
        coeff[:,2]=coeff[:,2]*(1.-zone)+zone*open_lip
        self.add(p,n,tone,uv,self.faces,ctrl=coeff)

    def eye_globe(self,s):
        """A convex corneal cap meets the real lash line around its whole
        circumference. The three-dimensional curvature is independent of
        the iris shader. Both cap and tear duct are retained in motion."""
        lid=self.edges[s,2]
        center=self.centres[s]
        count=len(lid)
        ring_count=6 if self.coarse else 13
        d=lid-center
        t=np.linspace(1./ring_count,1.,ring_count)
        block=center+d[None,:,:]*t[:,None,None]
        block[:,:,2]=center[2]+d[None,:,2]*t[:,None]**2
        dist=np.linalg.norm((block-center)[...,:2],axis=-1)
        block[:,:,2]-=.00049*bell(dist,0.,.0048)*(1.-t[:,None]**4)
        p=np.vstack([center+FWD*.00049,block.reshape(-1,3)])
        uv=(p-center)[:,:2]*1000.
        # Slight upturn at the centre reduces the lower scleral crescent.
        uv[:,1]-=.57 if not self.child else .42
        uv/=1.176 if self.child else 1.071
        n=norm(np.column_stack([uv[:,0]/15.+.09*s,uv[:,1]/14.,-np.ones(len(p))]))
        aux=np.vstack([[0.,0.],np.column_stack([np.repeat(t,count),
            np.clip((block[:,:,1].ravel()-center[1])*200.,-1.,1.)])])
        color=cstrip(len(p),GLOBE,[self.hazel,.5+.5*s,.0])
        k=np.arange(count)+1
        f=np.column_stack([np.zeros(count,dtype=int),k,np.roll(k,-1)])
        i=np.arange(1,(ring_count-1)*count+1)
        j=np.where(i%count>0,i+1,i+1-count)
        f=np.vstack([f,np.column_stack([i,i+count,j]),np.column_stack([j,i+count,j+count])])
        co=self.coefficients(p)
        co[:,0]=self.blink_delta(p,s)
        co[:,1:]=0.
        self.add(p,n,color,uv,aligned(p,n,f),aux,co)
    def locks(self,path,normals,half_width,colour,kind=STRAND,width_dir=None,root_blink=None):
        """Solid tapered strips. Direction and cross-section follow each
        follicle separately, with macro occlusion provided by the brow."""
        batch,steps=path.shape[:2]
        count=batch*steps*2
        if width_dir is None:
            width_dir=norm(np.cross(normals,np.gradient(path,axis=1)))
        both=np.array([-1.,1.])[None,None,:,None]
        pos=path[:,:,None,:]+both*half_width[:,:,None,None]*width_dir[:,:,None,:]
        n=norm(normals[:,:,None,:]+both*.197*width_dir[:,:,None,:])
        pos,n=pos.reshape(-1,3),n.reshape(-1,3)
        co=self.coefficients(pos)
        if root_blink is not None:
            # Both edges of a lash root keep their thickness on contact.
            # Sampling each edge separately collapsed the dark lash line
            # to zero area at the apex of a blink.
            if root_blink.ndim==2:
                co[:,0]=np.repeat(root_blink.ravel(),2)
            else:
                co[:,0]=np.repeat(root_blink,steps*2)
            co[:,1:]=.0
        faces=grid_index(steps,2)
        f=(faces[None,:,:]+(np.arange(batch)*steps*2)[:,None,None]).reshape(-1,3)
        col=cstrip(count,kind,np.repeat(colour,steps*2,axis=0))
        self.add(pos,n,col,np.zeros((count,2)),aligned(pos,n,f),ctrl=co)

    def eyebrows(self,s):
        r=self.rng.uniform
        # Looser vertical strokes at the brow's head turn outwards and
        # flatten progressively at its tail. Clumps overlap in two layers.
        count=67 if self.coarse else (196 if self.child else 313)
        u=np.linspace(0.,1.,3 if self.coarse else 6)[None,:]
        start=r(.004,.938,(count,1))
        end=np.minimum(1.009,start+r(.064,.195,(count,1))*(.42+.58*smooth(.0,.31,start)))
        path=start+(end-start)*u
        x,y,w=self.arch(path,s)
        lower=r(-.615,.127,(count,1))
        lift=r(.091,.57,(count,1))+smooth(.43,.0,start)*.31
        y+=w*(lower*(1.-u*.43)+lift*u+.081*np.sin(np.pi*u))
        z=self.skin_z(x,y)
        n=norm(self.skin_n(x,y))
        if np.any(~np.isfinite(z)):raise ValueError("Brow left forehead on "+self.name)
        p=np.stack([x,y,z],axis=2)
        p+=n*(.00016+np.sin(np.pi*u)[:,:,None]*r(.00011,.00046,(count,1,1)))
        width=r(.000041,.000083,(count,1))*(1.-u**1.43*.971)
        if self.coarse:width*=2.28
        elif self.child:width*=.76
        tone=r(1.19,1.83,(count,1))*self.hair
        if self.age>.39:
            tone+=(r(.0,1.,(count,1))<.29*self.age)*r(.03,.31,(count,1))
        self.locks(p,n,width,tone)

    def eyelashes(self,s):
        c=self.centres[s]
        v=self.edges[s,3].copy()
        x=v[:,0]*s
        v=np.roll(v,-x.argmin(),axis=0)
        halfway=(v[:,0]*s).argmax()
        curves=[v[:halfway+1],np.vstack([v[halfway:],v[0]])[::-1]]
        curves.sort(key=lambda a:-a[:,1].mean())
        r=self.rng.uniform
        for index,strip in enumerate(curves):
            upper=index==0
            distance=np.r_[0.,np.cumsum(np.linalg.norm(np.diff(strip,axis=0),axis=1))]
            path=CubicSpline(distance/distance[-1],strip)
            # A dark, narrow lash root above and a moist lower waterline.
            t=np.linspace(.136 if upper else .071,.964,42)
            pt=path(t)
            pt[:,2]-=.00048
            tangent=norm(path(t,1))
            n=norm(np.column_stack([.31*s*t,np.full_like(t,-.18 if upper else .23),-np.ones_like(t)]))
            width=(.000524 if upper else .000157)*(.1+np.sin(t*np.pi)**.69)
            if self.child:width*=.76
            tint=self.hair*.90 if upper else self.skin*[.98,.86,.81]
            self.locks(pt[None],n[None],width[None],tint[None],STRAND if upper else WET,
                       root_blink=self.blink_delta(pt,s)[None,:])
            if self.coarse:continue
            number=(66 if self.female else 47) if upper else 27
            phase=np.linspace(.187,.94,number)+r(-.007,.007,number)
            foot=path(phase)
            foot[:,2]-=.00026
            base_ctrl=self.blink_delta(foot,s)
            u=np.linspace(0.,1.,5)[None,:]
            angle=phase[:,None]
            length=(.00468 if upper else .00243)*(.42+.58*np.sin(.83*np.pi*angle))*r(.61,1.17,(number,1))
            if self.child:length*=.85
            if not self.female:length*=.87
            dx=s*(angle-.29+r(-.167,.134,(number,1)))*u
            dy=(.18*u+.69*u**2 if upper else -.67*u-.11*u**2)+r(-.16,.11,(number,1))*u
            dz=np.broadcast_to(-u*(1.29-.73*u),dx.shape)
            p=foot[:,None,:]+length[:,:,None]*np.stack([dx,dy,dz],axis=2)
            n=norm(np.broadcast_to([.13*s,.15 if upper else -.12,-1.],p.shape))
            direction=norm(np.broadcast_to(np.array([s,.0,.09]),p.shape))
            width=r(.000045,.000086,(number,1))*(1.-.954*u**1.49)
            col=self.hair*r(.79,1.34,(number,1))
            if not upper:
                width*=.71
                col=col*.7+self.skin*.3
            self.locks(p,n,width,col,width_dir=direction,root_blink=base_ctrl)
            if upper:
                # Store how far down the lash each vertex lies. Tips sweep
                # down over the eyelid edge while roots remain coincident.
                travel=np.broadcast_to(u*length/.0058,(number,len(u[0])))
                self.sections[-1][6][:,2]=np.repeat(travel.ravel(),2)

    def teeth(self):
        # Recessed ivory behind the lip seam. Most of it is occluded except
        # during the stressed vowels of the reply and the broadest smiles.
        if self.coarse:return
        ymax=self.mouth[:,1].mean()
        zmin=self.mouth[:,2].min()
        for sign in (-1.,1.):
            for i in range(3):
                u,v=np.meshgrid(np.linspace(-.5,.5,7),np.linspace(0.,1.,4))
                w=[.0077,.0063,.0052][i]
                x=([.004,.0112,.0172][i]+u*w)*sign
                y=ymax+.0049-v*(.00645-.00057*i-.00063*(u*2.)**4)
                z=zmin+.00183+.00897*(x/.018)**2+.00052*(2.*u)**4
                p=np.stack([x,y,z],axis=2).reshape(-1,3)
                n=norm(np.column_stack([.77*x.ravel()/.018,.07-.19*v.ravel(),-np.ones(u.size)]))
                f=grid_index(*u.shape)
                self.add(p,n,cstrip(len(p),ENAMEL,[.598,.555,.474]),np.zeros((len(p),2)),aligned(p,n,f),ctrl=np.zeros((len(p),4)))

    def make(self):
        self.face()
        for s in (-1.,1.):
            self.eye_globe(s)
            self.eyebrows(s)
            self.eyelashes(s)
        self.teeth()
        return [np.concatenate(v,axis=0) for v in zip(*self.sections)]

def project_groom(builder,face,hair):
    """Match hairline shadows to the cut. Whiskers follow the nearest
    anatomical lip/mandible, even across the split between skin and beard."""
    p,normal,col,uv,aux,co,acts,tri=face
    hp,hn,hc,hu,mark,ht=hair
    upper=(p[:,1]>builder.eye+.015)&(np.floor(16*col[:,3])==PIGMENT)
    roots=(mark[:,0]<=groom.LOCK)&(hp[:,1]>builder.eye+.006)
    if np.any(upper) and np.any(roots):
        distance,pick=cKDTree(hp[roots]).query(p[upper],k=3)
        cover=1.-smooth(.0023,.0135,distance.mean(1))
        tint=hc[roots][pick,:3].mean(1)*.874
        col[upper,:3]+=cover[:,None]*.47*(tint-col[upper,:3])
    mask=(np.abs(hp[:,0])<.084)&(hp[:,2]<-.086)&(hp[:,1]<builder.eye-.029)
    mask&=(mark[:,0]==groom.SHORT)|(mark[:,0]==groom.HAIR)
    action=np.zeros((len(hp),4))
    if np.any(mask):
        on_skin=np.flatnonzero((np.floor(16*col[:,3])==PIGMENT)&(p[:,1]<builder.eye-.008))
        dist,closest=cKDTree(p[on_skin]).query(hp[mask],k=5)
        weights=1./(.000012+dist**2)
        weights/=weights.sum(1)[:,None]
        corr=np.einsum("ni,nij->nj",weights,co[on_skin[closest]])
        jaw,corner=corr[:,2],corr[:,3]
        sx,sy,sz=hp[mask].T
        top=sy-builder.mouth[:,1].mean()
        # A hanging moustache grows from the upper lip, not the lower
        # lip a few millimetres behind its tips.
        if groom.CAST[builder.name][2] in ("moustache","beard"):
            moustache=smooth(-.006,.002,top)*smooth(.031,.016,np.abs(sx))
            jaw+=moustache*(np.minimum(-.088,jaw)-jaw)
        action[mask,0]=(jaw+.3)/1.36
        action[mask,1]=corner/1.25
        action[mask,2]=.5+.5*np.clip(sx/.016,-1.,1.)
        action[mask,3]=1.
    return hp,hn,hc,hu,mark,action,ht

def write_surface(file,block,hair):
    p,n,col,uv,aux,*rest=block
    faces=rest[-1]
    assert np.isfinite(p).all() and np.isfinite(uv).all() and np.isfinite(aux).all()
    assert np.min(np.linalg.norm(n,axis=1))>.998
    assert np.all(np.isfinite(col)) and faces.min()>=0 and faces.max()<len(p)
    bones,w=skin_for(p,3)
    if not hair:
        throat=(1.-smooth(1.485,1.576,p[:,1]))*smooth(-.103,-.062,p[:,2])
        bones[:,1]=2
        w[:,0]=1.-throat
        w[:,1]=throat
    parts=[p,n,np.clip(col,0.,1.),uv,aux]
    if not hair:parts.append(rest[0])
    file.write(struct.pack('<II',len(p),len(faces)))
    for part in parts:
        assert len(part)==len(p) and np.all(np.isfinite(part))
        file.write(np.asarray(part,dtype='<f4').tobytes())
    # Face CUSTOM1 and facial hair CUSTOM0. Four bytes of local influence.
    shape=rest[0 if hair else 1]
    assert np.isfinite(shape).all() and shape.shape==(len(p),4)
    file.write(np.rint(np.clip(shape,.0,1.)*255.).astype(np.uint8).tobytes())
    file.write(bones.astype('<i4').tobytes())
    file.write(w.astype('<f4').tobytes())
    file.write(np.asarray(faces,dtype='<i4').tobytes())

def bake(names,levels,folder=CACHE):
    with (folder/"heads.bin").open('wb') as out:
        out.write(b"HFD3")
        for name in names:
            for level in levels:
                label=(name+'_'+str(level)).encode('ascii')
                builder=CastFace(name,level==1)
                face=builder.make()
                head=builder.bind_shape if groom.CAST[name][2]!="clean" else builder.raw
                hair=project_groom(builder,face,groom.build(name,head,level))
                out.write(struct.pack("<H",len(label)))
                out.write(label)
                out.write(struct.pack("<Ifffff",builder.skin_id,*builder.ref,builder.age,builder.hazel))
                arch=builder.arch(np.array([0.,.636,1.]),1.)
                out.write(struct.pack("<6f",*((arch[1]-builder.eye)*1000),builder.thick,arch[0][-1]*1000,builder.mouth[:,1].mean()*1000-builder.eye*1000))
                out.write(struct.pack("<2f",builder.mouth[:,1].mean()-1.565,builder.mouth[:,2].min()+.029-.008))
                write_surface(out,face,False)
                write_surface(out,hair,True)
                print(name,level,len(face[-1]),len(hair[-1]),'triangles',flush=True)
        out.write(b'\x00\x00')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('names',nargs='*')
    parser.add_argument('--level',choices=[0,1],type=int)
    args=parser.parse_args()
    bake(args.names or CAST,[args.level] if args.level is not None else (0,1))
