"""Offline final mix. All convolution kernels are generated here from scratch."""
from pathlib import Path
import numpy as np
import soundfile as sf
import pyloudnorm as pyln
from scipy import signal
from scipy.ndimage import maximum_filter1d,uniform_filter1d,gaussian_filter1d
from functools import lru_cache
from perform import ROOT,CACHE,cast_seed
FS=24000
DB=20./np.log(10.)
def amp(db):return np.exp(db/DB)
def level(x):return DB*np.log(np.maximum(1e-9,np.abs(x)))
def filt(x,freq,kind='lowpass',order=2):
    return signal.sosfilt(signal.butter(order,freq,btype=kind,output="sos",fs=FS),x,axis=0)
def peakframe(x,sec):
    return maximum_filter1d(np.abs(x),int(sec*FS),axis=0)
def ramp(x,d=.012,tail=.062):
    x=x.copy()
    a,b=min(int(FS*d),len(x)//2),min(int(FS*tail),len(x)//2)
    x[:a]*=np.sin(np.linspace(0,np.pi*.5,a))**2
    x[-b:]*=np.cos(np.linspace(0,np.pi*.5,b))**2
    return x
def trim(x,front=.053,tail=.105):
    # Preserve intakes, final sibilants and the silence *inside* the line.
    p=np.sqrt(np.maximum(0,uniform_filter1d(x*x,int(.013*FS))))
    ids=np.flatnonzero(p>max(.00015,p.max()*amp(-42.)))
    if not len(ids):raise ValueError("empty take")
    return ramp(x[max(0,ids[0]-round(front*FS)):min(len(x),ids[-1]+round(tail*FS))])
def read(path):
    x,rate=sf.read(str(path),dtype='float64')
    if rate!=FS:x=signal.resample_poly(x,FS,rate,axis=0)
    if x.ndim>1:x=x.mean(axis=1)
    return x
def compress(x,ratio=2.,threshold=-19.):
    # 25 ms lookahead controls the initial explosive without erasing it.
    env=peakframe(x,.045)
    db=level(env)-threshold
    g=np.minimum(0.,-np.maximum(0.,db)*(1.-1./ratio))
    curve=uniform_filter1d(uniform_filter1d(g,int(FS*.021)),int(FS*.016))
    return x*amp(curve)
def ceiling(x,db=-2.1):
    peak=np.abs(x)
    if peak.ndim==2:peak=peak.max(axis=1)
    limited=np.minimum(1.,amp(db)/np.maximum(1.e-6,peakframe(peak,.016)))
    g=uniform_filter1d(limited,int(.008*FS))
    return x*(g if x.ndim==1 else g[:,None])

@lru_cache(None)
def walls(kind):
    # Reflection paths give the square its breadth. The iron span is far
    # away on the left. Timber fronts are close to the right of the crier.
    # A short, darker room replaces these paths at the counter.
    if kind=='square':
        decay=.895
        taps=[(.021,.026,.151),(.048,.044,.199),(.106,.121,.116),
              (.145,.137,.143),(.213,.227,.085),(.299,.303,.054),(.439,.417,.027)]
        energy=.294
    elif kind=='wire':
        decay=.732;taps=[(.014,.01,.12),(.065,.074,.096),(.149,.152,.079)]
        energy=.152
    elif kind=='public':
        decay=.691;taps=[(.014,.011,.124),(.035,.039,.145),(.049,.047,.091),(.113,.125,.074)]
        energy=.196
    elif kind=='counter':
        decay=.517;taps=[(.009,.007,.10),(.014,.017,.061),(.028,.022,.049)]
        energy=.119
    elif kind=='car':
        decay=.281;taps=[(.0047,.006,.072),(.009,.012,.054),(.019,.017,.037)]
        energy=.084
    else:
        decay=.418;taps=[(.011,.009,.078),(.027,.035,.057),(.063,.056,.045),(.082,.09,.028)]
        energy=.112
    n=int(decay*FS)
    t=np.arange(n)/FS
    rand=np.random.default_rng(cast_seed(kind))
    start=taps[0][0]*1.55
    env=np.exp(-6.8*np.maximum(.0,t-start)/decay)*np.minimum(1.,np.maximum(.0,t-start)*78.)
    kernels=[]
    for ear in range(2):
        k=rand.standard_normal(n)*env
        k*=energy/np.linalg.norm(k)
        for tap in taps:k[round(tap[ear]*FS)]+=tap[2]*(1. if rand.random()>.25 else -.93)
        kernels.append(filt(filt(k,182,'highpass'),4100 if kind in ('square','public') else 6100))
    return kernels

@lru_cache(None)
def meter():
    return pyln.Meter(FS,block_size=.25)

def master(source,kind,pan=.0,tempo=1.0,db=None):
    x=read(source) if isinstance(source,(str,Path)) else source
    x=trim(filt(x,73,'highpass'))
    if tempo!=1.:x=signal.resample_poly(x,1000,round(tempo*1000))
    x=x*(.75/np.max(np.abs(x)))
    if kind=='square':
        x=filt(x,7160)
        x+=.245*filt(x,(740,2240),'bandpass')+.094*filt(x,(232,522),'bandpass')
        x=compress(x,2.05,-14.)
        x=np.tanh(2.19*x)/1.95
    elif kind=='wire':
        y=filt(x, (260,4070),'bandpass',3)
        y+=.24*filt(y,(820,1750),'bandpass')
        x=.91*np.tanh(y*2.76)/1.62+.11*x
    else:
        x+=.077*filt(x,(206,472),'bandpass')
        # A close spoken word stays warm even when sibilants get sharp.
        hiss=filt(x,6200,'highpass')
        x-=.395*hiss*np.minimum(1.,peakframe(hiss,.013)/.112)
        x=compress(x,1.58,-16.)
    x=ramp(x,.006,.034)
    a,b=walls(kind)
    buf=np.stack([signal.fftconvolve(x,k) for k in (a,b)],axis=1)
    buf[:len(x)]+=x[:,None]*np.sqrt(np.array([1.-pan,1.+pan]))[None,:]
    # A single shared gain retains stereo localisation and prevents
    # a two-channel reverb from being measured as two voices.
    target=db if db is not None else {'square':-17.6,'wire':-18.1,'aside':-19.0,'public':-18.2}.get(kind,-18.55)
    gain=amp(target-meter().integrated_loudness(buf))
    buf=ceiling(buf*gain)
    tail=.447 if kind in ('square','public','wire') else .191
    buf=buf[:len(x)+int(tail*FS)]
    buf[-650:]*=np.linspace(1.,0.,650)[:,None]
    assert np.isfinite(buf).all() and abs(buf).max()<1.
    return buf
def render(path,x):
    path.parent.mkdir(parents=True,exist_ok=True)
    if path.suffix=='.ogg':
        sf.write(str(path),x,FS,format='OGG',subtype='VORBIS',compression_level=.52)
    else:sf.write(str(path),x,FS,subtype="PCM_16")

def spot():
    dur=14.65
    y=np.zeros((round(FS*dur),2))
    def add(x,t,db,d=0):
        start=round(t*FS)
        if isinstance(x,str):
            x,s=sf.read(str(ROOT/'assets'/x))
            x=signal.resample_poly(x,FS,s,axis=0)
        x=x[round(d*FS):]
        x=x[:len(y)-start]
        y[start:start+len(x)]+=amp(db)*x
    def voice(k,n,kind,at,db,pan,tempo):
        x=master(CACHE/k/(n+'.wav'),kind,pan,tempo)
        add(x,at,db)
        return len(x)/FS+at
    add('music/council.ogg',0.,-13.2,23.9)
    add('sfx/wind.ogg',0.,-3.2,6.)
    add('sfx/town.ogg',0.,-6.2,5.)
    add('sfx/law.ogg',.23,-2.)
    add('sfx/bell.ogg',.427,-1.4)
    end=voice('takes','law_l01_1','square',.937,-1.,-.116,.965)
    add('sfx/paper.ogg',end-.22,-1.)
    voice('design','loom','aside',end+.284,-.8,.142,.971)
    y[:2800]*=np.linspace(0,1,2800)[:,None]
    y[-30000:]*=np.linspace(1,0,30000)[:,None]
    render(ROOT/'evidence'/'回风镇-暖房法案试听.wav',ceiling(y,-1.))
if __name__=='__main__':spot()
