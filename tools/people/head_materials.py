"""Extract CC0 face and eye source maps from MakeHuman's system archive.
Only the local build cache uses source UV maps. Mesh material baking selects
only the head UV island. No external Pythons, executables or source are run.
"""
import subprocess,struct,zlib,zipfile,hashlib
from pathlib import Path
from head_sources import CACHE
LINK="https://files.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip"
SIZE=280737770
BLOCK=555000
def section(a,b,dest):
    if dest.exists() and dest.stat().st_size==b-a+1:return dest.read_bytes()
    subprocess.run(["curl.exe","-fsSL","--connect-timeout","12","--max-time","65","--retry","1","--range",f"{a}-{b}","--max-filesize",str(b-a+1),"-o",str(dest),LINK],check=True)
    raw=dest.read_bytes()
    if len(raw)!=b-a+1: raise OSError("Unexpected pack length, update central directory.")
    return raw
def load():
    CACHE.mkdir(exist_ok=True,parents=True)
    tail=CACHE/"asset_tail.zip"
    section(SIZE-BLOCK,SIZE-1,tail)
    z=zipfile.ZipFile(tail)
    for info in z.infolist():
        parts=info.filename.split("/")
        if not ((parts[0]=="skins" and parts[1] in ("young_asian_female","middleage_asian_male","young_asian_male","old_asian_male","middleage_asian_female","young_caucasian_female2") and info.filename.endswith(".png")) or info.filename in ("eyes/materials/brown_eye.png","eyes/high-poly/high-poly.obj","eyes/high-poly/high-poly.mhclo")):continue
        label=parts[1]+".png" if parts[0]=="skins" else parts[-1]
        dst=CACHE/label
        if not dst.exists():
            start=info.header_offset+SIZE-BLOCK
            buf=section(start,start+info.compress_size+410,CACHE/(label+'.part'))
            if buf[:4]!=b'PK\x03\x04': raise ValueError("Server did not return the requested byte range.")
            offset=30+sum(struct.unpack_from("<HH",buf,26))
            data=buf[offset:offset+info.compress_size]
            if info.compress_type==8:data=zlib.decompress(data,-15)
            if zlib.crc32(data)!=info.CRC or len(data)!=info.file_size:raise ValueError("Damaged "+label)
            dst.write_bytes(data)
        print(label,dst.stat().st_size,hashlib.sha256(dst.read_bytes()).hexdigest()[:12],flush=True)
if __name__=="__main__":
    load()
