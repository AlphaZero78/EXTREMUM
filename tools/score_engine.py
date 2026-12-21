"""Offline orchestral renderer for EXTREMUM, 44.1 kHz stereo.

The conductor, melodies and individual parts are written in the other score
modules.  No soundfont player, network connection or runtime synthesizer is
required to play the game.  Sample preparation and room simulation happen here.
"""
from __future__ import annotations

from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
import math, os, random, re
import numpy as np
from scipy import ndimage, signal
import soundfile as sf


SR = 44100
ROOT = Path(__file__).resolve().parent.parent
ORCH = ROOT / ".work" / "orchestra"
WORK = ROOT / ".work" / "score"
DEST = ROOT / "assets" / "music"
WORK.mkdir(exist_ok=True, parents=True)
DEST.mkdir(exist_ok=True, parents=True)


def note(value):
    """Concert pitch, middle C = C4 = 60."""
    if not isinstance(value, str):
        return value
    m = re.fullmatch(r"([A-G])([b#]?)([0-9])", value)
    if not m:
        raise ValueError(f"Unknown note {value}")
    return 12 * (1 + int(m[3])) + dict(C=0,D=2,E=4,F=5,G=7,A=9,B=11)[m[1]] + {"":0,"b":-1,"#":1}[m[2]]


def chord(text):
    return tuple(note(n) for n in text.split())


def draw(t, pairs):
    return np.interp(t, *zip(*pairs))


def level(db):
    return 10 ** (db / 20.0)


def decibel(x):
    return 20 * np.log10(np.maximum(x, 1e-10))


@dataclass(frozen=True)
class Chair:
    gain: float   # direct energy reference per instrument family, in dB
    seat: float   # stereo position from conductor's podium
    width: float
    hall: float
    hp: int
    lp: int
    release: float
    lead: float   # compensate for the time between bow movement and full tone
    delay: float = 0.0


STAGE = {
    "reed":      Chair(-2.2, -.16, .37,1.14, 94,  7200, .25, .043,.006),
    "bassoon":   Chair(-1.8,  .24, .43,1.15, 58,  6350, .27, .041,.008),
    "solo":      Chair(-1.9, -.19, .51, .94,132,  9620, .24, .071),
    "pizz":      Chair( 4.4,  .28, .66, .85, 54,  6740, .35, .010),
    "snap":      Chair( 1.3, -.34, .65, .92,130,  7860, .36, .012),
    "trumpet":   Chair(-2.5, -.12, .49,1.38,118,  7650, .33, .051,.012),
    "tuba":      Chair(  .4,  .17, .50,1.26, 34,  4070, .40, .071,.012),
    "pipes":     Chair(-2.7,  .01, .97,1.36, 50,  6800, .44, .094,.016),
    "glock":     Chair(-5.1,  .35, .47,1.45,258, 10740, .66, .009,.017),
    "bars":      Chair( 1.5, -.23, .55,1.02, 64,  7100, .43, .006,.013),
    "snare":     Chair( 5.2,  .30, .53,1.20,120,  7970, .23, .008,.013),
    "tenor":     Chair( 5.4, -.27, .51,1.14, 45,  7010, .53, .009,.010),
    "iron":      Chair(-1.5,  .46, .55,1.35,182,  8070, .42, .009,.011),
    "clash":     Chair(-1.1, -.30, .72,1.50,190, 10400,1.26, .011,.021),
    "bass":      Chair( 2.5,  .24, .46, .66, 29,  5800, .37, .054),
    "cello":     Chair(  .0,  .25, .66, .83, 48,  8900, .26, .046),
    "viola":     Chair(-1.4,  .04, .59, .95, 93,  9600, .28, .072),
    "violin":    Chair(-1.6, -.39, .76, .94,136, 10400, .30, .076),
    "trem":      Chair(-3.1, -.31, .70,1.08,138,  8000, .26, .055),
    "cellotrem": Chair(-1.5,  .39, .69, .90, 57,  6800, .26, .049),
    "short":     Chair( 5.9,  .20, .64, .73, 50,  9500, .28, .015),
    "spic":      Chair( 2.7, -.43, .67, .84,118,  9200, .21, .018),
    "horn":      Chair(  .1, -.20, .48,1.23, 61,  7200, .31, .063,.010),
    "trombone":  Chair(  .3,  .15, .45,1.19, 44,  7400, .35, .053,.008),
    "oboe":      Chair(-3.0,  .09, .30,1.16,142,  7100, .22, .044,.006),
    "flute":     Chair(-3.7, -.12, .44,1.22,182,  9700, .31, .040,.004),
    "piano":     Chair(  .7, -.13, .86,1.10, 45,  5900, .59, .007),
    "harp":      Chair(-1.6, -.55, .50,1.23, 53,  8800, .76, .009),
    "tim":       Chair( 8.1,  .09, .60,1.06, 36,  5700, .65, .010,.010),
    "roll":      Chair( 3.4,  .13, .58,1.13, 47,  5300, .49, .021,.010),
    "cym":       Chair(-4.3,  .39, .65,1.43,190, 11800,1.28, .016,.024),
    "gong":      Chair(-1.2, -.36, .70,1.43, 53,  7900,1.90, .021,.015),
    "drum":      Chair(11.9, -.08, .48,1.11, 28,  4800, .73, .011,.011),
}
HITS = ("pizz","snap","glock","bars","snare","tenor","iron","clash","short","spic","piano","harp","tim","cym","gong","drum")
FX = dict(snare=("snare3_pp_1","snare3_pp_2","snare3_p_1","snare3_p_2","snare3_mp_1","snare3_f_1","snare3_f_2","snare3_rimshot_f_1"),
          tenor=("tenor_pp_1","tenor_pp_2","tenor_mf_1","tenor_mf_2","tenor_f_1","tenor_f_2"),
          iron=("brake_mp","brake_mf_1","brake_fff"),
          clash=("crash_hit_pp_loose","crash_hit_ff_loose"),
          drum=("bdrum_pp_1","bdrum_mp_1","bdrum_f_1","bdrum_muted_ff_1"),
          gong=("gong_hit_p","gong_hit_mf","gong_hit_f"),
          cym=("susp_hit_softmall_mp","susp_hit_softmall_f","susp_hit_softmall_roll2_cresc"))
# The large timpani have strong 3:2 overtones. Use the sounding drum note.
KETTLE = (0,41.6,46.7,49.25,52.3,54.5)


@lru_cache(None)
def inventory(k):
    result = {}
    family = ORCH/k
    if not family.exists():
        family = WORK/"layers"/k
    for f in sorted(family.glob("*.wav")):
        if k in FX:
            key = FX[k].index(f.stem)
        elif k=="pipes":
            key=35+int(f.stem.split("_")[-1])
        elif k in ("tim","roll"):
            key = KETTLE[int(f.stem[7])]
        else:
            # VSCO strings/winds label middle C as C3; piano, harp and solo violin use C4.
            key = note(re.search(r"_([A-G]#?\d)(?:_|$)",f.stem)[1])
            key += 0 if k in ("harp","piano","solo") else 12
        result.setdefault(key,[]).append(f)
    if not result:
        raise RuntimeError("Missing VSCO samples. Run tools/get_samples.py first.")
    if k in ("piano","solo"):
        for takes in result.values():
            takes.reverse()  # pp first
    return result


def eq(x, freq, q, db):
    """Parametric bell. Channels share identical phase response."""
    a=10**(db/40)
    w=2*math.pi*freq/SR
    z=math.sin(w)/(2*q)
    c=-2*math.cos(w)
    b=[1+z*a,c,1-z*a]
    d=[1+z/a,c,1-z/a]
    return signal.lfilter(b,d,x,axis=0).astype("f")


def filt(x, hz, kind="low", order=2):
    return signal.sosfilt(signal.butter(order,hz,btype=kind,fs=SR,output="sos"),x,axis=0).astype("f")


@lru_cache(maxsize=144)
def sample(k,path):
    x,rate=sf.read(path,dtype="float32",always_2d=True)
    assert rate==SR and x.shape[1]==2
    chair=STAGE[k]
    x=filt(filt(x,chair.hp,"high"),chair.lp)
    if k in ("violin","viola","cello","trem","cellotrem","spic","short","oboe","solo","bassoon"):
        x=eq(x,3260,.76,-3.1)
    if k in ("horn","trombone","trumpet"):
        x=eq(x,1780,.69,-2.8)
    if k in ("piano","harp"):
        x=eq(x,2600,.68,-4.8 if k=="piano" else -2.3)
    if k in ("bass","drum"):
        x=eq(x,74,.74,3.68)
    step=256
    e=np.mean(x[:len(x)//step*step].reshape(-1,step,2)**2,axis=(1,2))**.5
    e=ndimage.gaussian_filter1d(e,1.5 if k in HITS else 5.0)
    pk=e.max()
    first=max(0,int(np.argmax(e>pk*(.025 if k in HITS else .058)))-3)
    last=np.nonzero(e>pk*.18)[0][-1]
    held=k not in HITS
    if held:
        usable=e[first:last+1]
        ref=float(np.percentile(usable,72))
        # Very long microphone takes have macroscopic variance. Smooth the
        # envelope, leaving the actual bow attack and natural vibrato intact.
        lev=ndimage.gaussian_filter1d(e,29)
        adjustment=np.clip((ref/(lev+.0000002))**.64,.64,1.34)
        adjustment[:first]=1
        x*=np.interp(np.arange(len(x)),np.arange(len(lev))*step,adjustment).astype("f")[:,None]
        end=max(.36,(last-first)*step/SR-.25)
    else:
        ref=float(pk)
        end=(len(x)-first*step)/SR
    x=x[first*step:]/max(ref,.00002)
    middle=x.mean(axis=1)
    side=(x[:,0]-x[:,1])*.5*chair.width
    return np.stack((middle,side),axis=1),end


def voice(k, p, v, length, r, color=0, tune=0., alternate=0, take=0):
    """Pick an adjacent recorded position and interpolate dynamic layers."""
    library=inventory(k)
    hit=k in HITS
    if k in FX:
        base=take
    else:
        choices=sorted(library,key=lambda a:abs(p-a))
        base=choices[0]
        if len(choices)>1 and (alternate or (hit and r.random()<.22)) and abs(choices[1]-p)<=3.2:
            base=choices[1]
    takes=library[base]
    touch=max(0.,min(1.,v+color+r.uniform(-.033,.033)))
    if k in ("horn","trombone","bass","trumpet","tuba","solo"):
        shade=np.clip((touch-.42)/.60,0,1)
    else:
        shade=np.clip((touch-.28)/.59,0,1)
    if len(takes)==1 or shade<=.04:
        layers=[(takes[0],1.)]
    elif shade>=.96:
        layers=[(takes[-1],1.)]
    else:
        layers=[(takes[0],math.sqrt(1-shade)),(takes[-1],math.sqrt(shade))]
    if k in FX:
        dist=p
    else:
        dist=p-base
    ratio=2**((dist+(tune+r.uniform(-2.6,2.6))/100)/12)
    n=int(length*SR)
    part=np.zeros((n,2),dtype="f")
    # Repeated attacks are not phase locked even at the same pitch.
    cursor=0
    for file,weight in layers:
        src,sus=sample(k,file)
        # An additional breath delays the brass, a bow laid into a transition
        # can begin further into the recorded note.
        offset=int(r.uniform(0,.004 if hit else .014)*SR)
        new_n=min(int((len(src)-offset)/ratio),n)
        if not hit and length>sus/ratio:
            # Keep original attack and splice between two vibrating sections.
            sample_end=min(len(src)-1,int(sus*SR))
            if sample_end>SR*.8:
                part_len=int(sample_end*.55)
                fade_n=min(int(part_len*.4),round(.32*SR))
                begin=sample_end-part_len
                xfade=np.linspace(0,math.pi/2,fade_n,dtype='f')[:,None]
                seam=src[sample_end-fade_n:sample_end]*np.cos(xfade)+src[begin:begin+fade_n]*np.sin(xfade)
                loop=np.concatenate((seam,src[begin+fade_n:sample_end-fade_n]),axis=0)
                nrep=2+math.ceil((length*ratio*SR-sample_end)/len(loop))
                src=np.concatenate([src[:sample_end-fade_n]]+[loop]*nrep,axis=0)
                new_n=n
        count=min(len(src),offset+math.ceil(new_n*ratio)+2)
        index=np.arange(new_n)*ratio+offset
        orig=np.arange(count)
        for channel in range(2):
            part[:new_n,channel]+=weight*np.interp(index,orig,src[:count,channel]).astype('f')
        cursor=max(cursor,new_n)
    return part[:cursor]


@dataclass
class Sound:
    kind: str
    pitch: float
    start: float
    length: float
    vel: float
    gain: float
    shape: str | tuple
    pan: float | None
    tune: float
    color: float
    attack: float | None
    release: float | None
    wet: float
    offset: float
    alternate: int
    take: int
    random_seed: int


ARTICULATION={
    "sing": ((0,.64),(.12,.88),(.43,1.03),(.74,.92),(1,.70)),
    "rise": ((0,.34),(.26,.48),(.61,.81),(.88,1.03),(1,.96)),
    "fall": ((0,1.0),(.22,.92),(.54,.67),(.89,.40),(1,.23)),
    "arch": ((0,.38),(.22,.69),(.55,1.),(.76,.76),(1,.33)),
    "ten":  ((0,.86),(.26,.96),(.80,1.),(1,.88)),
    "marc": ((0,1.06),(.14,1.09),(.43,.78),(.69,.71),(1,.69)),
    "echo": ((0,.43),(.20,.61),(.52,.82),(.88,.48),(1,.21)),
    "sfz":  ((0,1.15),(.13,.78),(.38,.35),(.80,.60),(1,.99)),
    "gate": ((0,.94),(.15,1.07),(.68,.93),(1,.12)),
    "hush": ((0,.20),(.48,.54),(.81,1.06),(1,.55)),
    "hit":  ((0,1.),(1,1.))
}


def perform(event):
    e=event
    r=random.Random(e.random_seed)
    k=e.kind
    chair=STAGE[k]
    hit=k in HITS
    amount=min(e.length*.40,.22 if not hit else .04)
    pre=min(chair.lead,amount)
    length=e.length+pre
    release=e.release if e.release is not None else chair.release
    if not hit:
        release=min(release,e.length*.38+.03)
    x=voice(k,e.pitch,e.vel,length+release,r,e.color,e.tune,e.alternate,e.take)
    n=len(x)
    tt=np.arange(n,dtype='f')/SR
    attack=e.attack if e.attack is not None else (.005 if hit else min(.097,length*.23))
    position=np.minimum(1,tt/length)
    shape=e.shape if not isinstance(e.shape,str) else ARTICULATION[e.shape]
    amp=np.interp(position,*zip(*shape)).astype("f")
    if not hit and length>.4:
        amp*=1+r.uniform(.018,.054)*np.sin(tt*r.uniform(2.55,4.68)+r.uniform(0,6))
    attack=min(.32*length,attack)
    if attack>0:
        amp*=np.sin(1.570796*np.minimum(1.,tt/attack))**2
    if release>0:
        amp*=np.cos(1.570796*np.maximum(0.,(tt-length)/release))**2
    nfade=min(round(.013*SR),n)
    if nfade:
        amp[-nfade:]*=np.linspace(1.,0.,nfade,dtype='f')
    # Perceptual velocity law preserves weak inner voices without masking solos.
    high_taper = min(2.1,max(0.,(e.pitch-71)*.15)) if k in ("violin","spic","trem","flute") else 0.
    amp*=level(chair.gain+e.gain-high_taper+r.uniform(-.58,.58))*.034*e.vel**1.39
    x*=amp[:,None]
    p=chair.seat if e.pan is None else e.pan
    p=np.clip(p+r.uniform(-.036,.036),-.9,.9)
    mid,side=x[:,0],x[:,1]
    left=(mid+side)*np.sqrt(1-p)
    right=(mid-side)*np.sqrt(1+p)
    out=np.stack((left,right),axis=1).astype("f")
    when=e.start+e.offset-pre+chair.delay+r.gauss(0,.008 if hit else .014)
    return round(when*SR),out,e.wet*chair.hall


class Score:
    """Beat-based score with a continuously varying conductor tempo curve."""
    def __init__(self,key,bars,tempo,seed,meter=4,trans=0,hall=1.,tail=4.,lufs=-18.5):
        self.key=key
        self.bars=bars
        self.meter=meter
        self.trans=trans
        self.hall=hall
        self.tail=tail
        self.lufs=lufs
        self.r=random.Random(seed)
        self.seed=seed
        self.events=[]
        self.bt=np.arange(-8,bars*meter+32,1/128)
        self.sec=np.cumsum(60/128/draw(self.bt/meter,tempo))
        self.sec+=.25-self.sec[1024]

    def time(self,beat):
        return float(np.interp(beat,self.bt,self.sec))

    def n(self,k,beat,p,d,v,gain=0,shape=None,pan=None,tune=0.,color=0.,attack=None,release=None,wet=1.,offset=0.,alternate=0,take=0):
        if p is None or v<=0 or p=="_":
            return
        if d<=0:
            raise ValueError((k,beat,p,d))
        if isinstance(p,(tuple,list)):
            for one in p:
                self.n(k,beat,one,d,v,gain,shape,pan,tune,color,attack,release,wet,offset,alternate,take)
            return
        if shape is None:
            shape="hit" if k in HITS else "sing"
        key=note(p)+(self.trans if k not in FX else 0)
        self.events.append(Sound(k,key,self.time(beat),self.time(beat+d)-self.time(beat),v,gain,shape,pan,tune,color,attack,release,wet,offset,alternate,take,self.r.randint(1,2**30)))
    
    def line(self,k,bar,text,v,gain=0,oct=0,shape=None,leg=.993,beat=0.,**options):
        """Space-separated note:length[*velocity] tokens, '_' rest; bars checked."""
        t=bar*self.meter+beat
        for i,one in enumerate(text.strip().split("|")):
            local=0.
            for token in one.strip().split():
                a,_,b=token.partition(":")
                length,_,strength=b.partition("*")
                length=float(length or 1)
                vel=(v if isinstance(v,(int,float)) else v[i])*float(strength or 1)
                if a!="_":
                    self.n(k,t,note(a)+12*oct,length*leg,vel,gain,shape,**options)
                t+=length
                local+=length
            if abs(self.meter-local)>.001 and "|" in text:
                raise ValueError(f"Bad bar length: {self.key} {k} {bar+i+1}: {one} = {local}")
        return t

    def hit(self,k,beat,vel,take=0,shift=0,d=5.,**kw):
        self.n(k,beat,shift,d,vel,take=take,**kw)

    def render(self,only=None):
        length=self.time(self.meter*self.bars)+self.tail
        n=round(SR*length)
        mix=np.zeros((n,2),dtype="f")
        room=np.zeros_like(mix)
        for event in sorted(self.events,key=lambda e:(e.kind,e.pitch)):
            if only and event.kind not in only:
                continue
            index,x,wet=perform(event)
            a=max(0,index)
            b=min(n,index+len(x))
            if b<=a: continue
            mix[a:b]+=x[a-index:b-index]
            room[a:b]+=x[a-index:b-index]*wet
        impulse=auditorium()
        send=filt(room,108,"high")
        send=filt(send,6840)
        for c in range(2):
            response=signal.oaconvolve(.72*send[:,c]+.28*send[:,1-c],impulse[:,c])[:n]
            mix[:,c]+=response*self.hall
        # Assimilate the front and back of the orchestra, preserving transients.
        mix=filt(mix,25,"high",3)
        mix=eq(mix,270,.75,-1.55)
        mix=eq(mix,3620,.83,-1.15)
        low=filt(.5*(mix[:,0]-mix[:,1]),118)
        mix[:,0]-=low*.92
        mix[:,1]+=low*.92
        mix[:round(.17*SR)]*=np.linspace(0,1,round(.17*SR),dtype='f')[:,None]
        fade=min(round((self.tail+.38)*SR),len(mix))
        mix[-fade:]*=(np.cos(np.linspace(0,math.pi/2,fade,dtype='f'))**2)[:,None]
        return master(mix,self.lufs)


@lru_cache(None)
def auditorium():
    """Two decorrelated room responses: stage shell plus a diffuse warm tail."""
    rng=np.random.default_rng(781)
    n=round(4.2*SR)
    t=np.arange(n,dtype="f")/SR
    def cloud(lo,hi,rt60,gain):
        excitation=rng.normal(0,1,(n,2)).astype("f")
        x=filt(filt(excitation,lo,"high"),hi)
        duck=np.maximum(0,np.minimum(1,(t-.022)/.062))
        x*= (duck*np.exp(-6.91*t/rt60))[:,None]
        return gain*x/np.sqrt(np.sum(x*x,axis=0))
    early=np.zeros((n,2),dtype='f')
    for c in range(2):
        for t_ms,a in ((19,.117),(29,.10),(33,-.078),(42,.076),(55,-.069),(69,.055),(81,.049),(114,-.036)):
            pos=round((t_ms+rng.uniform(-3,3))*.001*SR)
            early[pos,c]=a
    result=cloud(95,720,3.87,.33)+cloud(510,3050,3.16,.31)+cloud(2100,9400,1.83,.22)+early
    return result.astype("f")


def integrated(x):
    """BS.1770 stereo loudness, K-weighted with 400 ms gated blocks."""
    # Coefficients for 44.1 kHz.
    filt1=[1.530841230050347568,-2.650979995154729302,1.1690790799215869]
    filt2=[1.,-1.6636551132560204,.7125954280732254]
    y=signal.lfilter(filt1,filt2,x,axis=0)
    y=signal.lfilter([1.,-2.,1.],[1.,-1.9891696736297957,.9891990357870394],y,axis=0)
    step=SR//10
    power=(y[:len(y)//step*step].reshape(-1,step,2)**2).sum(axis=2).mean(axis=1)
    windows=np.convolve(power,[.25]*4,"valid")
    energy=windows[windows>10**((-70+.691)/10)]
    if len(energy)==0: return -70
    return float(-.691+10*math.log10(np.mean(energy[energy>=energy.mean()*.1])))


def master(x,goal):
    # Gentle shared dynamics at note and phrase scales, then a linked peak guard.
    step=441
    n=len(x)//step
    y=x[:step*n].reshape(-1,step,2)
    env=decibel(np.sqrt(ndimage.gaussian_filter1d(np.mean(y*y,axis=(1,2)),32)))
    center=np.percentile(env[env>-58],60)
    ride=np.clip(.34*(center-env),-4.9,4.9)
    gain=ndimage.gaussian_filter1d(ride,53)
    x*=level(np.interp(np.arange(len(x)),np.arange(n)*step,gain)).astype('f')[:,None]
    x*=level(goal-integrated(x))
    peaks=np.max(np.abs(y),axis=(1,2))
    over=np.maximum(0,decibel(peaks)+1.92)
    limit=ndimage.maximum_filter1d(over,7)
    limit=np.maximum(limit,ndimage.maximum_filter1d(over,23)*.51)
    gain=ndimage.gaussian_filter1d(limit,.96)
    x*=level(-np.interp(np.arange(len(x)),np.arange(n)*step,gain)).astype('f')[:,None]
    return x


def write_score(sc, proof=False):
    print(f"{sc.key}: {len(sc.events)} notes",flush=True)
    master_data=sc.render()
    if proof:
        sf.write(WORK/(sc.key+".wav"),master_data,SR,subtype="PCM_24")
        return
    path=DEST/(sc.key+".ogg")
    import imageio_ffmpeg, shutil, subprocess
    bounce=WORK/(sc.key+".ogg")
    # Keep the titles in sync with the game and the soundtrack edition.
    from score_titles import TITLES
    titles=list(TITLES)
    number=titles.index(sc.key)+1
    # Stream to libvorbis without exhausting the host's C stack on long files.
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),"-hide_banner","-loglevel","error",
        "-f","f32le","-ar",str(SR),"-ac","2","-i","pipe:0","-c:a","libvorbis",
        "-q:a","7","-metadata","album=极点",
        "-metadata","title="+TITLES[sc.key],"-metadata","track="+str(number),"-y",str(bounce)],
        input=np.asarray(master_data,dtype="<f4").tobytes(),check=True,
        creationflags=getattr(subprocess,"CREATE_NO_WINDOW",0))
    shutil.copyfile(bounce,path)
    print(f"{path.name} {len(master_data)/SR:.2f}s / {path.stat().st_size//1024} KiB",flush=True)
