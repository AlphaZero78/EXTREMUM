"""Bake EXTREMUM's 3D cast. The mesh and skeleton data are original.
Run with Python 3 and numpy/scipy, followed by tools/people/bake.gd in Godot.
The hand-written patterns deliberately share joint locations across bodies.
"""
import os,sys
os.environ["OPENBLAS_NUM_THREADS"]="1"
os.environ["OMP_NUM_THREADS"]="1"
os.environ["MKL_NUM_THREADS"]="1"
from shape import *
from faces import Face
from garments import Outerwear
from provisions import accessories

def person(coat,hat,carry,colors,face,*,glass='',beard=0,tail=0,hood=False,young=False,badge=False,width=1.,jaw=1.,bridge=1.,eyes=1.641,brow=.016):
    keys='body panel trim cap scarf stripe trouser boot glove strap bag roll fur'.split()
    cloth=colors.split()
    assert len(cloth)==len(keys),cloth
    skin,cheek,hair=face.split()
    return {**dict(zip(keys,cloth)),'coat':coat,'hat':hat,'carry':carry,'glass':glass,'beard':beard,'tail':tail,'hood':hood,'young':young,'badge':badge,'belt':coat!='long','width':width,'jaw':jaw,'bridge':bridge,'eyes':eyes,'brow':brow,'skin':skin,'cheek':cheek,'hair':hair}

# Shell, facing, embroidery, hat, scarf, scarf accent, trousers, boots,
# gloves, straps, luggage, wool roll, fleece. Colours describe dyed material.
WARDROBE={
  'keeper': person('great','station','paper',
    '364c65 262f40 b3513b 33465c 984832 e3b77a 303f50 372d28 49352b 57392a 73402b af9976 ab8868',
    'bf8766 a84c3d 38302c',beard=2,badge=True,jaw=1.04,brow=.0136),
  'traveller':person('padded','beanie','pack',
    'af522e 853722 e0b573 d6c5a0 2d545e c7b794 474b4a 513a2c 674531 754c33 7b7f60 bda37b bba385',
    'dba482 c15c4a 2c201e',tail=-1,hood=True,young=True,width=.955,jaw=.903,bridge=.81,eyes=1.643),
  'medic':person('padded','beanie','medical',
    'b9b2a0 8d8f7e 326563 2f5a59 41676a c7b082 3b4548 3f322b 624637 714e37 587369 b19d81 beae8a',
    'dba17d b45347 3e2d23',young=True,badge=True,width=.969,jaw=.963,bridge=.83),
  'parent':person('long','beanie','bag',
    '88443e 613432 d5a776 4f606a d0b891 94514a 3c4553 4a3327 4c3329 624033 915837 a99a81 c9ad80',
    'd49b79 b25a4b 342827',tail=1,young=True,width=.96,jaw=.89,bridge=.92,brow=.0141),
  'technician':person('work','helmet','case',
    '465f6b 2d434d e2b348 d39532 885239 d7a871 444849 4d3931 5a4737 574235 984932 a58b69 b4a78e',
    'b87857 ad4d39 2d231e',beard=1,badge=True,jaw=1.09,width=1.023),
  'stoker':person('shear','fur','',
    '885439 b79b78 bda27c 49352b 38495a b69f73 464242 3c3026 69432d 68402e 78502a a48a65 cbaf86',
    'b57452 a54c34 372823',glass='forehead',beard=3,badge=True,width=1.083,jaw=1.08,bridge=1.17),
  'climber':person('padded','beanie','pack',
    '776d50 585637 d4b366 b34833 584134 c1b098 353e46 503726 503826 614634 76533a 928b72 d0b283',
    'b97b55 b04d37 332722',glass='goggles',hood=True,beard=1,width=1.033),
  'teacher':person('long','beanie','satchel',
    '356267 27464b e2bc81 9b4535 b7803f e8c390 3b3e48 3d302b 604233 5f3828 83472d a98e71 b29569',
    'd79e7e c46254 382825',glass='spectacles',tail=-1,young=True,width=.94,jaw=.954,brow=.017),
  'apprentice':person('padded','beanie','paper',
    '83483c 73352e e1aa61 37516e bd8432 f3da9a 384652 493529 443226 68412d 775d3d a38461 c3a17f',
    'd99971 c45243 2a2221',hood=True,young=True,width=.929,jaw=.92,bridge=.93,brow=.014),
  'foreman':person('work','fur','',
    '43615b 344c48 c49a61 423329 90503a e0b05f 3a3c3f 43352b 493930 65442f 744834 998365 c2b287',
    'c4906b ad523e 6b6358',beard=2,tail=1,badge=True,width=1.065,jaw=1.06,bridge=.97,brow=.0146),
}

def draft(name,p,lod,index):
    m=Builder(lod,index)
    m.face_name=name
    body=Outerwear(m,p)
    body.make()
    Face(m,p).make()
    accessories(m,p)
    assert len(m.stack)==0
    return m

def main():
    subset=set(sys.argv[1:])
    target=Path(__file__).with_name('cast.hfm')
    with target.open('wb') as out:
        out.write(b"HFM1")
        out.write(struct.pack("<I",len(BONES)))
        out.write(np.array(BONES,dtype='<f4').tobytes())
        for index,(name,p) in enumerate(WARDROBE.items()):
            if subset and name not in subset:continue
            for lod in range(3):
                m=draft(name,p,lod,index)
                m.export(out,f"{name}_{lod}")
        out.write(b'\x00\x00')
if __name__=='__main__':
    main()
