"""Small, deterministic acoustic modelling toolkit for EXTREMUM.

All time arguments are in seconds. Frequencies are in Hz. Mono sources become
stereo in a Scene, before diffuse reflections and loop rendering.
"""
from __future__ import annotations

import hashlib
import math
import numpy as np
from scipy import signal

SR = 48_000
R = np.random.default_rng()
TAU = math.tau


def seed(key: str) -> None:
    # Independent streams keep each asset reproducible even when built alone.
    k = int.from_bytes(hashlib.sha256(("HUIFENG/"+key).encode()).digest()[:8], "little")
    R.bit_generator.state = np.random.PCG64(k).state


def n(d: float) -> int:
    return round(d*SR)


def t(d: float) -> np.ndarray:
    return np.arange(n(d), dtype=np.float64)/SR


def rms(x: np.ndarray) -> float:
    return float(np.sqrt(np.mean(x*x, dtype=np.float64)))


def unit(x: np.ndarray) -> np.ndarray:
    return x/max(1e-9, rms(x))


def cut(x: np.ndarray, lo: float = 0, hi: float = 0, order: int = 2) -> np.ndarray:
    """Causal minimum-phase filtering. Positive frequencies enable filters."""
    y=x
    for f,mode in ((lo, "highpass"),(hi, "lowpass")):
        if f:
            y=signal.sosfilt(signal.butter(order, f, btype=mode, fs=SR, output="sos"), y, axis=0)
    return y.astype(np.float32, copy=False)


def air(d: float, lo: float = 0, hi: float = 0, order: int = 2) -> np.ndarray:
    # Filter pre-roll prevents all low frequency layers starting at zero.
    warm=n(.036)
    y = R.standard_normal(n(d)+warm, dtype=np.float32)
    return unit(cut(y,lo,hi,order)[warm:].copy())


def band(x: np.ndarray, hz: float, q: float = 5) -> np.ndarray:
    b,a=signal.iirpeak(hz,q,fs=SR)
    return signal.lfilter(b,a,x).astype(np.float32)


def win(d: float, a: float, b: float) -> np.ndarray:
    """Unity hold, squared-sine onset and release, both sample accurate."""
    w=np.ones(n(d),np.float32)
    aa=min(n(a),len(w))
    bb=min(n(b),len(w))
    if aa: w[:aa] *= np.sin(np.linspace(0, math.pi*.5, aa))**2
    if bb: w[-bb:] *= np.cos(np.linspace(0, math.pi*.5, bb))**2
    return w


def ease(z):
    a=np.clip(z,0,1)
    return a*a*(3-2*a)


def env(d: float,*points) -> np.ndarray:
    """Piecewise smooth polygon with flat segments before/after the first/last point."""
    result=np.empty(n(d),dtype=np.float32)
    ia=0
    v=points[0][1]
    for time,level in points:
        j=min(n(time),len(result))
        if j>ia:
            result[ia:j]=v+(level-v)*ease(np.arange(j-ia,dtype=np.float32)/(j-ia))
        ia=j
        v=level
    result[ia:]=v
    return result


def drift(d: float, hz: float) -> np.ndarray:
    """Stationary smooth random process, unit variance, characteristic rate hz."""
    count=max(3,math.ceil(d*hz)+3)
    marks=(np.arange(count)-R.random())/hz
    vals=R.normal(0,1.12,count)
    u=(np.arange(n(d))/SR-marks[0])*hz
    i=u.astype(np.int32)
    return (vals[i]+ease(u-i)*(vals[i+1]-vals[i])).astype(np.float32)


def pos_drift(d: float, hz: float, bias: float = 0.0) -> np.ndarray:
    return .5+.5*np.tanh(drift(d,hz)*.8+bias)


def osc(freq, angle: float = 0.0) -> np.ndarray:
    """Sine with time-varying frequency and explicit initial phase."""
    return np.sin(np.cumsum(freq,dtype=np.float64)*(TAU/SR)+angle).astype(np.float32)


def wisp(d: float, freq, width: float, rate: float = .0) -> np.ndarray:
    """Narrow-band moving air stream. Random quadratures avoid a sine-wave pitch."""
    w = np.cumsum(freq,dtype=np.float64)*(TAU/SR)
    s = (np.sin(w)*air(d,0,width) + np.cos(w)*air(d,0,width)).astype(np.float32)
    if rate:
        s*=.30+.70*pos_drift(d,rate)
    return unit(s)


def tap_noise(d: float, lo: float, hi: float, decay: float, rise: float = .00028) -> np.ndarray:
    return air(d,lo,hi)*np.exp(-t(d)/decay)*win(d,rise,min(.004,d*.27))


def add(dest: np.ndarray, at: float, data: np.ndarray, scale: float = 1.0) -> None:
    i=n(at)
    length=min(len(data)-max(0,-i),len(dest)-max(0,i))
    if length>0:
        dest[max(0,i):max(0,i)+length] += data[max(0,-i):max(0,-i)+length]*scale


def impulses(d: float, rate: float, amplitude=1.0) -> np.ndarray:
    """Random micro-contacts, such as grains brushing a pane or loose coal."""
    k=R.poisson(rate*d)
    y=np.zeros(n(d),np.float32)
    if k:
        idx=R.integers(0,len(y),k)
        a=R.standard_normal(k)*R.lognormal(-.20,.46,k)
        if np.ndim(amplitude): a*=amplitude[idx]
        else: a*=amplitude
        np.add.at(y,idx,a)
    return y


# Modal frequency ratio, relative amplitude, decay/ring time coefficient.
# The design separates resonating bodies from contact noise and room sound.
MATERIAL = {
    "plate": [(1,.60,1),(1.57,.57,.97),(2.05,.34,.70),(2.81,.40,.81),
              (3.63,.30,.60),(4.78,.21,.46),(6.39,.18,.53),(8.71,.11,.21),(11.62,.09,.31)],
    "steel": [(1,.74,1),(1.09,.35,.82),(2.72,.55,.76),(5.26,.38,.55),
              (8.46,.29,.41),(12.25,.16,.31),(16.8,.10,.23),(21.5,.08,.18)],
    "latch": [(1,.89,1),(1.48,.53,.61),(2.44,.68,.86),(3.15,.62,.47),
              (5.71,.53,.42),(8.26,.31,.27),(10.42,.28,.34),(16.80,.19,.19)],
    "wood": [(1,.77,1),(1.38,.62,.8),(2.29,.35,.51),(3.86,.40,.43),
             (5.02,.19,.33),(6.81,.14,.27),(9.36,.10,.25)],
    "bell": [(.501,.45,1.12),(1,.83,1), (1.196,.38,.87),(1.498,.28,.65),
             (2.016,.46,.64),(2.68,.21,.49),(3.017,.16,.34),
             (3.901,.13,.28),(4.153,.12,.23),(5.117,.075,.20),(6.74,.065,.19)],
    "glass": [(1,.84,1),(1.011,.34,.75),(2.001,.46,.66),(2.81,.42,.58),(4.5,.15,.24)],
}


def impact(kind: str, f: float, ring: float, hardness: float = .62,
           contact: float = .42, bend: float = .01, spread: float = .002,
           strike: float = .00035) -> np.ndarray:
    """Force impulse exciting modes of a solid. ring is approximately its T60."""
    d=max(.016,ring*1.16)
    time=t(d)
    y = np.zeros(len(time),np.float64)
    phase=time+bend*.012*(1-np.exp(-time/.012))
    for rat,amp,tail in MATERIAL[kind]:
        m=f*rat*(1+spread*R.normal())
        if m>16500: continue
        w=(1/(1+(m/(640+hardness*7500))**2.2))*(.89+.2*R.random())
        y += w*amp*np.sin(phase*TAU*m+R.uniform(-.18,.18))*np.exp(-6.908*time/(ring*tail))
    if contact:
        c=min(d,.025+min(.025,ring/15))
        y[:n(c)] += contact*tap_noise(c,120+f*.2,1320+hardness*10200,
                                       .0016+min(.004,ring*.018),strike*.48)
    y*=win(d,strike,min(.005,d*.24))
    return y.astype(np.float32)


def friction(d: float,base: float,modes: tuple[float,...],fine: float=1.,rough: float=.35) -> np.ndarray:
    # Coloured friction under varying pressure, with stick-slip contacts.
    grain = (air(d,280,6500)*(.11+.45*pos_drift(d,75)) + .88*unit(cut(impulses(d,460*fine),180,7100)))
    grain*= .36+.56*pos_drift(d,23)+.16*pos_drift(d,71)
    y=grain*rough
    for i,hz in enumerate(modes):
        y+=unit(band(grain,hz*base,7+i*3))*(.54/(1+i*.38))
    return unit(y)*win(d,min(.018,d*.15),min(.038,d*.25))


def room_send(y: np.ndarray, decay: float, mix: float, delay: float, hi: float) -> np.ndarray:
    """Independent early image sources and diffuse, frequency-dependent tail."""
    if not mix: return y
    out=y.copy()
    duration=decay*1.19
    time=t(duration)
    mono=(y[:,0]+y[:,1])*.53
    for side in (0,1):
        ir=air(duration,110,hi)*np.exp(-time*(10.9/decay))
        ir+=.65*air(duration,85,min(2750,hi))*np.exp(-time*(6.9/decay))
        ir*=win(duration,min(.015,.058*decay),.02)
        ir/=np.linalg.norm(ir)+1e-12
        for dt,s in ((0,.45),(.008,.34),(.016,-.31),(.033,.22),(.081,-.16),(.094,.12)):
            idx=n(dt*min(decay*1.25,1.8)+R.uniform(.0008,.0027))
            if idx<len(ir): ir[idx]+=s
        wet=signal.oaconvolve(mono,ir.astype(np.float32),mode="full")
        # A narrow ringing partial can line up with one room mode. Match
        # diffuse power to the dry signal so it never masks the direct path
        # or makes the bell disappear when the game is played in mono.
        trim=min(1.,1.24*rms(mono)/(rms(wet[:len(mono)])+1e-12))
        add(out[:,side],delay,wet,mix*trim)
    return out


class Scene:
    """Mix with equal-power panning, interaural lag, head shadow, room and optional loop seam."""
    def __init__(self, duration: float, overlap: float=0):
        self.duration=duration
        self.overlap=overlap
        self.d=duration+overlap
        self.y=np.zeros((n(self.d),2),np.float32)

    def place(self, at: float, x: np.ndarray, gain: float=1, pan: float=0,
              *, shadow: bool=True) -> None:
        pan=max(-1.,min(1.,pan))
        offset=pan*.00053
        for side,sgn in ((0,-1),(1,1)):
            vol=gain*math.sqrt(1+sgn*pan)
            snd=x
            if shadow and pan*sgn<-.2:
                snd=cut(x,0,16800-abs(pan)*11700)
            add(self.y[:,side],at+max(0,-sgn*offset),snd,vol)

    def pan(self, at: float,x: np.ndarray, gain: float, position: np.ndarray) -> None:
        p=np.clip(position,-.97,.97)
        for side,sgn in ((0,-1),(1,1)):
            add(self.y[:,side],at,x*np.sqrt(1+sgn*p),gain)

    def bed(self, src, gain: float, breadth: float=.75, shape=1, pan=0) -> None:
        """src(duration) returns a fresh independently evolving texture."""
        if breadth<1:
            self.place(0,src(self.d)*shape,gain*math.sqrt(1-breadth),pan,shadow=False)
        if breadth>0:
            for side in (0,1):
                self.y[:,side]+=src(self.d)*shape*gain*math.sqrt(breadth)

    def render(self, decay: float=.35, send: float=.2, delay: float=.007, high: float=4600,
               lo: float=35, hi: float=15800, onset: float=.00023, release: float=.036) -> np.ndarray:
        y=cut(room_send(self.y,decay,send,delay,high),lo,hi,2)
        if self.overlap>0:
            # Equal-power overlap of head and tail, then put the boundary inside the
            # continuous body. It wraps sample-to-next-sample, not zero-to-zero.
            a=n(self.overlap)
            b=n(self.duration)
            f=ease(np.linspace(0,1,a))[:,None]*(math.pi/2)
            y[:a] = np.sin(f)*y[:a] + np.cos(f)*y[b:b+a]
            y=y[:b].copy()
            center=n(self.duration*.53)
            ds=np.max(np.abs(y[center:center+n(.15)]),axis=1)
            smooth=signal.fftconvolve(ds,np.hanning(80),"same")
            i=center+50+int(np.argmin(smooth[50:-50]))
            y=np.roll(y,-i,axis=0)
        else:
            y*=win(self.d,onset,release)[:,None]
        return y
