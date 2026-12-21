"""Signed-distance sculpting used only while cutting the indoor patterns.

One vertex is placed in each crossed cell. Four neighbouring cells share a
face across each crossed grid edge. The result is a coherent indexed shell,
including the webs of the fingers and the material underneath the arms.
"""

import numpy as np
from shape import norm,rgb,skin_for

def minimum(a,b,radius):
    if radius<=0:return np.minimum(a,b)
    h=np.maximum(0.,radius-np.abs(a-b))
    return np.minimum(a,b)-.25/radius*h*h

def normals(v,tri):
    # Godot front faces wind clockwise.
    p=v[tri]
    f=np.cross(p[:,2]-p[:,0],p[:,1]-p[:,0])
    normals=np.stack([np.bincount(tri.reshape(-1),weights=np.repeat(f[:,axis],3),minlength=len(v)) for axis in range(3)],axis=1)
    return norm(normals)

def laplace(v,tri):
    src=tri.reshape(-1)
    dst=tri[:,[1,2,0]].reshape(-1)
    degree=np.bincount(src,minlength=len(v))
    return np.column_stack([np.bincount(src,weights=v[dst,axis],minlength=len(v)) for axis in range(3)])/np.maximum(1.,degree[:,None])

def insert(m,positions,n,indices,color,kind,bind,*,uv=None,feature=.5):
    """Append a custom indexed part to the same single-surface outfit."""
    v=np.asarray(positions,float)@m.turn.T+m.shift
    rot=n@m.turn.T
    dye=np.empty((len(v),4),np.float32)
    dye[:,:3]=np.clip(rgb(color),0.,1.)
    dye[:,3]=(kind+np.asarray(feature))/16.
    if uv is None:uv=v[:,[0,1]]
    if callable(bind):bones,w=bind(v)
    else:bones,w=skin_for(v,bind)
    m.groups.append((v,rot,dye,np.asarray(uv),bones,w,indices.astype(np.int32)+m.count))
    m.count+=len(v)

class Sculpt:
    def __init__(self,lo,hi,pitch):
        self.origin=np.array(lo,float)
        self.pitch=pitch
        shape=np.ceil((np.array(hi)-self.origin)/pitch).astype(int)+1
        self.D=np.full(shape,.044,dtype=np.float32)
        self.xs=[(np.arange(n,dtype=np.float32)*pitch+float(self.origin[i])) for i,n in enumerate(shape)]

    def grid(self):
        return self.xs[0][:,None,None],self.xs[1][None,:,None],self.xs[2][None,None,:]

    def region(self,centre,ext):
        lo=np.floor((centre-ext-self.origin)/self.pitch).astype(int)
        hi=np.ceil((centre+ext-self.origin)/self.pitch).astype(int)+1
        sl=tuple(slice(max(0,i),min(j,n)) for i,j,n in zip(lo,hi,self.D.shape))
        arr=[self.xs[k][s] for k,s in enumerate(sl)]
        return sl,(arr[0][:,None,None],arr[1][None,:,None],arr[2][None,None,:])

    def oval(self,base,radii,turn=None,blend=.003,power=2.):
        p=np.array(base)
        ext=np.asarray(radii)
        R=np.eye(3) if turn is None else turn
        box=np.abs(R)@ext
        sl,values=self.region(p,box+blend*1.2+self.pitch*2.)
        c=[values[i]-float(p[i]) for i in range(3)]
        local=[sum(float(R[k,j])*c[k] for k in range(3) if R[k,j]!=0.)/float(ext[j]) for j in range(3)]
        if power==2.:
            d=np.sqrt(sum(t*t for t in local))-1.
        else:
            d=sum(np.abs(t)**power for t in local)**(1./power)-1.
        self.D[sl]=minimum(self.D[sl],d*min(radii),blend)

    def bone(self,a,b,r0,r1,blend=.002):
        a,b=np.array(a),np.array(b)
        p=.5*(a+b)
        v=b-a
        sl,values=self.region(p,.5*np.abs(v)+max(r0,r1)+1.4*blend+self.pitch*2.)
        q=[values[k]-float(a[k]) for k in range(3)]
        s=np.clip(sum(float(v[k])*q[k] for k in range(3) if v[k]!=0.)/float(np.dot(v,v)),0.,1.)
        d=np.sqrt(sum((q[k]-s*float(v[k]))**2 for k in range(3)))-(r0+(r1-r0)*s)
        self.D[sl]=minimum(self.D[sl],d,blend)

    def curve(self,points,widths,blend):
        for i in range(len(points)-1):
            self.bone(points[i],points[i+1],widths[i],widths[i+1],blend[i] if not np.isscalar(blend) else blend)

    def extract(self,iterations=2):
        D=self.D
        for j in range(3):
            if np.min(D.take([0,-1],axis=j))<=0:
                raise ValueError("Sculpt runs outside bounds on axis "+str(j))
        counts=np.zeros(np.subtract(D.shape,1),np.int8)
        for u in range(8):
            sl=tuple(slice(1,None) if (1<<j)&u else slice(None,-1) for j in range(3))
            counts+=(D[sl]<0)
        cubes=np.argwhere((counts>0)&(counts<8))
        ids=np.full(counts.shape,-1,np.int32)
        ids[tuple(cubes.T)]=np.arange(len(cubes),dtype=np.int32)
        vertices=np.zeros((len(cubes),3),float)
        degree=np.zeros(len(cubes),float)
        tris=[]
        eye=np.eye(3,dtype=int)
        for j in range(3):
            along,side,up=eye[j],eye[(j+1)%3],eye[(j+2)%3]
            span=[slice(None)]*3
            span[j]=slice(None,-1)
            start=D[tuple(span)]
            span[j]=slice(1,None)
            end=D[tuple(span)]
            touch=np.argwhere((start<0)!=(end<0))
            a=start[tuple(touch.T)]
            b=end[tuple(touch.T)]
            point=touch+along*(a/(a-b))[:,None]
            corners=np.stack([ids[tuple((touch-offset).T)] for offset in [side+up,up,np.zeros(3,int),side]],axis=1)
            assert np.min(corners)>=0
            flat=corners.ravel()
            degree+=np.bincount(flat,minlength=len(cubes))
            for k in range(3):
                vertices[:,k]+=np.bincount(flat,weights=np.repeat(point[:,k],4),minlength=len(cubes))
            faces=corners[:,[0,2,1,0,3,2]]
            faces[a>0]=corners[a>0][:,[0,1,2,0,2,3]]
            tris.append(faces.reshape(-1,3))
        f=np.concatenate(tris)
        vertices=self.origin+self.pitch*vertices/degree[:,None]
        for j in range(iterations):
            vertices+=.57*(laplace(vertices,f)-vertices)
            vertices-=.535*(laplace(vertices,f)-vertices)
        return vertices,normals(vertices,f),f
