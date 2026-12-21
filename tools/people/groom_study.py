"""Prepare a local bind-space lighting study (no changes to the hero assets).

Run after head_basis.py, then run tests/groom_study.gd with the project's
Godot executable. The preview uses untextured faces so the hairline, part,
jaw and ear clearances remain legible. Add --headwear to check the fit
against the hat patterns, independent of the production skin material.
"""
from pathlib import Path
import argparse
import struct
import numpy as np
from groom import CAST, COTTON, METAL, build, unit

ROOT=Path(__file__).resolve().parents[2]
DEFAULT=("admit_clerk","admit_visitor","admit_child","keeper","stoker","coach_reader")


def neutral_face(p,tri):
    tri=tri.astype(np.int32)
    corners=p[tri]
    f=np.cross(corners[:,1]-corners[:,0],corners[:,2]-corners[:,0])
    sign=np.sign(np.mean(np.sum((corners.mean(1)-[0.,1.622,-.035])*f,axis=1)))
    n=np.zeros_like(p)
    for k in range(3):np.add.at(n,tri[:,k],sign*f)
    return p.astype(np.float32),unit(n).astype(np.float32),tri[:,::-1] if sign>0 else tri


def headwear(name,lod,geometry):
    from tailor import WARDROBE, Face
    from coach import PASSENGERS
    from shape import Builder, METAL as BRASS
    if name.startswith("coach_"):
        key=name.removeprefix("coach_")
        outfit=PASSENGERS[key]
        seed=len(WARDROBE)+list(PASSENGERS).index(key)
    else:
        outfit=WARDROBE[name]
        seed=list(WARDROBE).index(name)
    model=Builder(lod,seed)
    model.base=2
    face=Face(model,outfit)
    style=outfit["hat"]
    {"station":face.peaked_cap,"helmet":face.helmet,"fur":face.ushanka,"beanie":face.beanie}[style]()
    if outfit["glass"]:
        face.spectacles(high=outfit["glass"]=="forehead",goggles=outfit["glass"]!="spectacles")
    p,n,c,uv,_,_,ix=map(np.concatenate,zip(*model.groups))
    mat=np.zeros_like(uv)
    mat[:,0]=np.where(np.floor(c[:,3]*16.)==BRASS,METAL,COTTON)
    c[:,3]=.34
    extra=(p,n,c,uv,mat,ix+len(geometry[0]))
    return tuple(np.concatenate([a,b.astype(a.dtype)]) for a,b in zip(geometry,extra))


def export(names,level,check_all,hats=False):
    save=ROOT/".work"/"groom-study.bin"
    with save.open("wb") as dst:
        dst.write(struct.pack("<I",len(names)))
        for name in dict.fromkeys([*names,*(CAST if check_all else [])]):
            skull=ROOT/".work"/"heads7"/(name+".npz")
            if skull.exists():
                with np.load(skull) as data:
                    p=data["pos"]
                    tri=data["tri"]
            else:
                from head_basis import build_face,RAW
                with np.load(RAW) as cage:
                    p,_=build_face(name,cage)
                    q=cage["quads"]
                    tri=np.vstack([q[:,[0,1,2]],q[:,[2,3,0]]])
            counts=[]
            for lod in (range(3) if check_all else [level]):
                pos,normals,c,u,v,ix=build(name,p,lod)
                counts.append(len(ix))
                assert max(np.abs(np.linalg.norm(normals,axis=1)-1.))<.0002
                assert all(np.isfinite(a).all() for a in (pos,normals,c,u,v))
                assert ix.max()<len(pos) and ix.min()>=0
                assert pos[:,1].min()>1.44 and pos[:,1].max()<1.85
                if name in names and lod==level:
                    skin=neutral_face(p,tri)
                    if hats and CAST[name][-1]!="open":
                        pos,normals,c,u,v,ix=headwear(name,lod,(pos,normals,c,u,v,ix))
                    dst.write(struct.pack("<4I",len(p),len(tri),len(pos),len(ix)))
                    for arr in (*skin,pos,normals,c,u,v,ix):
                        dst.write(arr.tobytes())
            print(name,counts,flush=True)


if __name__=="__main__":
    args=argparse.ArgumentParser()
    args.add_argument("names",nargs="*",default=())
    args.add_argument("--lod",choices=(0,1,2),type=int,default=0)
    args.add_argument("--check-all",action="store_true")
    args.add_argument("--headwear",action="store_true")
    opts=args.parse_args()
    export(tuple(dict.fromkeys(opts.names or DEFAULT)),opts.lod,opts.check_all,opts.headwear)
