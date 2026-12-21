"""Fetch only CC0 anatomical data from the pinned MPFB2 release tree.
The game never calls this build helper. Coordinates are cropped to head
and neck in head_basis.py. Python code from the upstream is not needed.
"""
import gzip, hashlib, urllib.request, concurrent.futures, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
CACHE=ROOT/".work"/"heads7"
REV="3dd4b202ab5c2f1ac47e391d89302e0258ca3803"
URL="https://raw.githubusercontent.com/makehumancommunity/mpfb2/"+REV+"/"
NAMES=["3dobjs/base.obj","textures/mpfb_face.jpg","textures/mpfb_eyelids.jpg"]
NAMES += ["targets/macrodetails/"+a+"-"+sex+"-"+age+".target.gz"
          for a in ("asian","caucasian") for sex in ("male","female") for age in ("young","old","child") if age!="child" or sex=="female"]
def get(name):
    dest=CACHE/name
    url=URL+("src/mpfb/data/" if not name.startswith("LICENSE") else "")+name
    if dest.is_file() and dest.stat().st_size>0:return dest
    dest.parent.mkdir(parents=True,exist_ok=True)
    for attempt in range(3):
        try:
            with urllib.request.urlopen(url,timeout=35) as f: raw=f.read()
            if name.endswith(".gz"): gzip.decompress(raw)
            if name.endswith(".obj"):assert b"\nv " in raw and b"\nf " in raw
            if name.endswith(".jpg"):assert raw[:2]==b'\xff\xd8'
            if (CACHE/"index.json").exists():
                import json
                index=json.loads((CACHE/"index.json").read_text(encoding="utf-8"))
                expected=next((v["sha"] for v in index["tree"] if v["path"]==url[len(URL):]),None)
                if expected: assert hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==expected
            dest.write_bytes(raw)
            print(dest.name,len(raw),flush=True)
            return dest
        except Exception as e:
            if attempt==2: raise
            time.sleep(attempt+1)
if __name__=="__main__":
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        list(pool.map(get,sys.argv[1:] or NAMES+["LICENSE.ASSETS.md"]))
