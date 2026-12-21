"""Character motion from real rendered audio. Run only at authoring time.
Constrain a CTC lattice to the spoken spelling, find word onsets, then use
the English phone sequence and measured voiced energy within each word.
The 40 Hz result is (jaw aperture, rounding, lip closure) per sample."""
from pathlib import Path
import numpy as np
from functools import lru_cache
from scipy.ndimage import gaussian_filter1d,maximum_filter1d,uniform_filter1d
from scipy.signal import resample_poly
import base64,re,os
from perform import CACHE
from soundstage import FS,level
RATE=40

@lru_cache(None)
def recogniser():
    import torch,torchaudio
    torch.set_num_threads(3)
    pack=torchaudio.pipelines.WAV2VEC2_ASR_BASE_960H
    model=pack.get_model(dl_kwargs={'progress':False}).eval()
    return model,pack.get_labels()

def energy(x,rate=RATE):
    t=np.arange(int(np.ceil(len(x)*rate/FS))+1)/rate
    mono=x.mean(axis=1) if x.ndim>1 else x
    rms=np.sqrt(np.maximum(1.e-10,uniform_filter1d(mono*mono,int(FS*.026))))
    rms=np.interp(t*FS,np.arange(len(mono)),rms)
    top=np.percentile(rms,95)
    body=np.clip((level(rms/max(.00001,top))+32.)/32.,0.,1.)
    return t,gaussian_filter1d(body,.56)

def waveform(x):
    t,body=energy(x,24)
    return base64.b64encode(np.round(255*body).astype('uint8').tobytes()).decode('ascii')

def timed_words(audio,text):
    import torch
    recog,labels=recogniser()
    words=re.findall("[A-Z]+(?:'[A-Z]+)?",text.upper())
    letters="|".join(words)
    with torch.inference_mode():
        wave=torch.from_numpy(resample_poly(audio,2,3).astype(np.float32))[None]
        emissions=recog(wave)[0][0].log_softmax(dim=-1).numpy()
    # Blanks belong to the decoder, not to any particular letter. Initialise
    # both valid starting states and recover the best monotone path.
    states=np.zeros(2*len(letters)+1,np.int32)
    states[1::2]=[labels.index(c) for c in letters]
    score=np.full(len(states),-1e7,dtype='float32')
    score[0]=0.
    route=np.zeros((len(emissions),len(states)),np.int8)
    valid=(states!=0)&(states!=np.roll(states,2))
    for n,row in enumerate(emissions):
        first=np.roll(score,1);first[0]=-1.e7
        second=np.where(valid,np.roll(score,2),-1.e7);second[:2]=-1.e7
        preds=np.stack((score,first,second))
        route[n]=preds.argmax(axis=0)
        score=preds.max(axis=0)+row[states]
    end=len(states)-2+int(score[-1]>score[-2])
    ticks=np.full(len(letters),-1)
    for n in range(len(emissions)-1,-1,-1):
        if end&1:ticks[end//2]=n
        end-=int(route[n,end])
    if (ticks<0).any():return []
    beats=(ticks+.54)*len(audio)/(len(emissions)*FS)
    result=[]
    i=0
    for word in words:
        last=i+len(word)-1
        a=max(.0,beats[i]-.046)
        b=beats[last]+.069
        if last+2<len(beats):b=min(b,(beats[last]+beats[last+2])*.5+.033)
        result.append((word,a,max(b,a+.057)))
        i=last+2
    return result

@lru_cache(None)
def sounds():
    import cmudict
    return cmudict.dict()

def motion(x,en):
    x=x.mean(axis=1) if x.ndim==2 else x
    t,voice=energy(x)
    # Coarticulation: jaw preparation starts slightly ahead of the vowel.
    t+=.032
    rounded=np.zeros_like(t);closed=np.zeros_like(t)
    jaw=np.full_like(t,.39)
    for word,a,b in timed_words(x,en):
        phones=sounds().get(word.lower(),[list(word)])[0]
        vowels={'AO','AA','AE','AH','AW','AY','ER','EH','EY','IH','IY','UH','UW','OW','OY','O','A','E','I','U'}
        names=[p.strip('012') for p in phones]
        weight=np.array([1.58 if p in vowels else .93 if p in ('M','P','B','F','V','S','Z','SH','L') else .69 for p in names])
        spans=a+(b-a)*np.r_[0.,weight.cumsum()]/weight.sum()
        for p,lo,hi in zip(names,spans[:-1],spans[1:]):
            c=.5*(lo+hi)
            width=min(.123,max(.032,(hi-lo)*.685))
            if p in vowels:
                drive=.67 if p in ('I','IY','IH','UW','UH','EY') else .97
                jaw=np.maximum(jaw,drive*np.exp(-.5*((t-c)/width)**2))
            if p in ('B','P','M','F','V'):
                force=1. if p in ('B','P','M') else .59
                closed=np.maximum(closed,force*np.exp(-.5*((t-c+.012)/(.694*width))**2))
            if p in ('W','U','UW','UH','O','OW','AO','AW','OY','R','SH','CH','ZH','JH'):
                amt=.58 if p in ('R','CH','SH','JH','ZH') else .986
                rounded=np.maximum(rounded,amt*np.exp(-.5*((t-c+.021)/(width*1.29))**2))
    jaw=(.11+voice*.97)*jaw*(1.-.95*closed)*np.minimum(1.,voice*9.)
    rounded*=.47+.53*voice
    track=gaussian_filter1d(np.stack([jaw,rounded,closed],axis=1),.664,axis=0)
    track[-1]=0.
    assert np.isfinite(track).all()
    return base64.b64encode(np.uint8(np.round(np.clip(track,0.,1.)*255)).tobytes()).decode('ascii')
