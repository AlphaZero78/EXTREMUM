"""Offline numerical survey for the regional mesh.

Generates terrain and district scalar fields, never rendered pictures. The
renderer displaces an actual surface, lights it and projects map paths onto it.
Coordinates use the same local grid as the route planner in data/atlas.gd.
"""
from pathlib import Path
import re, struct, zlib
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter
from scipy.interpolate import CubicSpline
from scipy.spatial import cKDTree
ROOT=Path(__file__).resolve().parents[1]
WIDTH,HEIGHT=3072,2048
x0,y0=-332,-248
text=(ROOT/'data/atlas.gd').read_text(encoding='utf8').split("const CALLS")[0]
sites=[(820,508)]+[(int(x),int(y)) for x,y in re.findall(r'"[a-z]+":\["[^"]+",Vector2\((\d+),(\d+)\)',text)]
assert len(sites)==21
rng=np.random.default_rng(173019)
ratio=1/.75
y,x=np.mgrid[:HEIGHT,:WIDTH].astype('f')
x*=.75
y*=.75
x+=x0
y+=y0

def noise(scale, u=x, v=y, order=1):
    h,w=round(HEIGHT/ratio/scale)+7,round(WIDTH/ratio/scale)+7
    cells=rng.standard_normal((h,w),dtype='f')
    return map_coordinates(cells,[(v-y0)/scale+3,(u-x0)/scale+3],order=order,mode='reflect')
def fade(a,b,value):
    t=np.clip((value-a)/(b-a),0,1)
    return t*t*(3-2*t)
def bumps(px,py,sx,sy):
    return np.exp(-((x-px)/sx)**2-((y-py)/sy)**2)

print("DEM",sites,flush=True)
drift=noise(54,order=3)*14+noise(22)*6+noise(8)*2
fine=noise(6)*.84+noise(2.3)*.52+noise(.86)*.26
u=x+drift+noise(120,order=3)*29
v=y+noise(74,order=3)*24+noise(23)*7+noise(8)*1.9
# Long folded spines cut by tributaries; a low, inhabited central basin.
ranges=.34+.21*noise(183,order=3)+.18*noise(83)
for px,py,sx,sy,height in [
    (156,266,68,540,.84),(287,299,161,122,.72),(485,260,111,136,.54),
    (500,525,112,233,.68),(690,255,188,86,.41),(742,441,126,70,.61),
    (336,628,266,77,.34),(530,923,277,92,.43),(773,767,76,199,.42),
    (1041,426,85,179,.39),(1098,260,223,106,.52),(1223,326,70,271,.87),
    (1440,462,102,375,.74),(998,693,92,112,.72),(846,42,560,67,.72),
    (340,103,220,81,.48),(1312,795,157,66,.49),(1422,118,224,111,.63)]:
    ranges+=height*np.exp(-((u-px)/sx)**2-((v-py)/sy)**2)
ranges=np.clip(ranges-.36*bumps(814,523,171,203),.06,1.37)
height=np.zeros_like(x)
weight=1.
# Rotated ridges with smaller spurs concentrated around the crests.
for scale,amp in [(104,1),(60,.80),(32,.5),(17,.295),(8.5,.17),(4,.086),(2,.048),(1.02,.019)]:
    rotation=scale*.923
    ax,ay=np.sin(rotation),np.cos(rotation)
    xx=u*ax+v*ay
    yy=v*ax-u*ay
    h=noise(scale,xx,yy,3 if scale>28 else 1)
    ridge=(1-np.minimum(1,np.abs(h)*.84))**1.8
    height+=(.18+.82*weight)*amp*ridge
    weight=np.clip(.27+ridge*1.56,0,1)
    if scale>8:
        u+=h*(scale*.053)
        v+=ridge*(scale*.087)
height=(height*.63+.24)*ranges*86+7+noise(98)*3.
height+=fine*(height*.035+.25)
print('Carving rivers',flush=True)
def along(points):
    pts=np.asarray(points)
    pick=np.linspace(0.,len(points)-1,4500)
    return CubicSpline(np.arange(len(pts)),pts,axis=0)(pick)
def river(points, half,bb):
    # Distance in survey units. Query along the curve, not a line between pins.
    spine=along(points)
    tree=cKDTree(spine,leafsize=34)
    dist=np.full_like(x,290.)
    for i in range(0,HEIGHT,80):
        v1=y[i:i+80]
        u1=x[i:i+80]
        mask=(u1>bb[0])&(v1>bb[1])&(u1<bb[2])&(v1<bb[3])
        coords=np.stack((u1[mask]+drift[i:i+80][mask]*.28,v1[mask]+fine[i:i+80][mask]*1.7),-1)
        d,ix=tree.query(coords,workers=4,distance_upper_bound=240.)
        dist[i:i+80][mask]=np.minimum(290,d)
    return dist-half
main=river([(835,-290),(827,4),(870,175),(798,276),(861,343),(865,425),(883,468),(865,555),(929,628),(965,695),(1091,746),(1162,821),(1224,879),(1262,967),(1320,1056),(1454,1232)],7.4,(500,-400,1810,1320))
b1=river([(-128,1107),(190,886),(301,692),(427,706),(526,604),(642,621),(723,578),(866,544)],4.3,(-360,330,978,1390))
b2=river([(1662,138),(1512,142),(1436,342),(1467,415),(1378,581),(1324,630),(1244,667),(1094,746)],4.5,(950,-65,1960,955))
r=np.minimum(main,np.minimum(b1,b2))
coast=949+.17*(1298-x)+np.clip((1290-x)*.82,0,650)+drift*.94-y
r=np.minimum(r,coast)
for px,py,sx,sy in [(386,721,65,19),(856,201,35,56),(886,616,72,23),(1170,826,28,49),(1461,340,44,25)]:
    acc=(np.sqrt(((x+drift*.31-px)/sx)**2+((y-py)/sy)**2)-1)*min(sx,sy)
    r=np.minimum(r,acc+fine)
shelf=fade(0,78,r)
height=2.5+np.maximum(0.,height-2.)*(shelf*.83+fade(-2,16,r)*.17)
for i,(px,py) in enumerate(sites):
    radius=np.sqrt((x-px)**2+(y-py)**2)
    size=38 if i==0 else 25 if i in [4,6,7,13] else 19
    area=fade(size*.89,size*2.5,radius)
    floor=max(6.,min(39.,float(height[round((py-y0)*ratio),round((px-x0)*ratio)])*.55))
    height=area*height+(1-area)*floor
    r=np.maximum(r,size+2-radius)
height=182*(1-np.exp(-np.clip(height,0,None)/168.))
height=gaussian_filter(height,.56)
# A directional horizon, small-scale concavity and sediment on lee slopes.
print("Simulating relief and ambient shelter",flush=True)
gx=np.gradient(height,axis=1)/.75
gy=np.gradient(height,axis=0)/.75
shade=np.zeros_like(height)
for k in [1,2,3,4,6,8,10,13,17,21,27,33,41,53,69,85,106,131,157,192,230,286]:
    sample=np.roll(height,(round(k*.56),k),axis=(0,1))
    shade=np.maximum(shade,(sample-height-k*.375)/(.58*k+1.3))
shade=gaussian_filter(fade(-.024,.883,shade),1.06)
ao=np.zeros_like(x)
for width,factor in [(2.1,.32),(6.8,.10),(26,.029),(60,.011)]:
    ao+=(height-gaussian_filter(height,width))*factor
ao=np.tanh(ao*.78)
shaded=np.clip(.5+ao*.413,.0,1.)
pines=fade(.05,.93,noise(19)+.44*noise(5.6)+.4*noise(1.27)+.21)
pines*=fade(7.,29.,r)*fade(45.,7.,height)*fade(1.33,.24,np.hypot(gx,gy))
# One region id per sample and the distance to its closest neighbour.
# The shader can change visibility without regenerating terrain.
print("Watersheds",flush=True)
poly=np.zeros((HEIGHT,WIDTH),dtype=np.uint8)
edge=np.zeros_like(x)
second=poly.copy()
n1=noise(60,order=3)*8.2+noise(20)*4.3+noise(5)*1.1
n2=noise(44,order=3)*7.+noise(13)*3.+noise(4)*.9
tree=cKDTree(sites)
for i in range(0,HEIGHT,64):
    coords=np.stack((x[i:i+64]+n1[i:i+64],y[i:i+64]+n2[i:i+64]),-1)
    d,ix=tree.query(coords,k=2,workers=4)
    poly[i:i+64]=ix[:,:,0]
    second[i:i+64]=ix[:,:,1]
    edge[i:i+64]=np.clip((d[:,:,1]-d[:,:,0])*.5,0,85)
def ubyte(v):
    return np.uint8(np.clip(v*255+.5,0,255))
def pack(*bands):
    return np.stack(bands,axis=-1).tobytes()
def normal(x):
    return ubyte(.5+np.arctan(x)*.31831)
primary=pack(ubyte(height/182.),ubyte(shaded),ubyte(shade),ubyte(.5-r*.052))
detail=pack(normal(gx),normal(gy),ubyte(pines),ubyte(.5+.22*fine))
region=pack(poly,second,ubyte(edge/85),ubyte(.5+.11*(n1+n2)*.29))
dest=ROOT/'assets/atlas'
dest.mkdir(exist_ok=True)
out=dest/'fold.dat'
with out.open('wb') as f:
    f.write(b'VER1'+struct.pack('<II',WIDTH,HEIGHT))
    for b in (primary,detail,region):
        data=zlib.compress(b,4)
        f.write(struct.pack('<II',len(data),len(b)))
        f.write(data)
print(out,out.stat().st_size,np.round(np.percentile(height,[5,10,20,50,70,80,95,99]),2))
