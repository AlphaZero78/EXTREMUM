r"""Render the original EXTREMUM foley library. Run from any working directory.

    .work\venv\Scripts\python.exe -B -X utf8 tools/sound_build.py
    # Optional: add internal asset names separated by spaces for one cue/group.

Development renders only. No network access, audio playback or game settings.
"""
from __future__ import annotations

import argparse
import io
import json
import math
from pathlib import Path
import numpy as np
from scipy import signal
import soundfile as sf

import sound_engine as core
import sound_events as ev
import sound_city as city

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"assets"/"sfx"
WORK=ROOT/".work"/"sound"
SR=core.SR

# Level references are stereo K-weighted measurements at 48 kHz. For continuous
# beds, match integrated loudness. For short transients match peak 400 ms block
# energy instead, with a separate ceiling on the waveform peak.
LOOPS={
    "wind": (city.mountain,-28.0,-7.0),
    "blizzard": (lambda:city.mountain(True),-23.5,-5.4),
    "works": (city.works,-26.2,-5.4),
    "river": (city.river,-27.2,-5.5),
    "town": (city.town,-27.0,-5.5),
    "rail": (city.rail,-23.6,-4.5),
    "fire": (city.furnace,-28.5,-6.7),
}
CUES={
    "tap": (ev.tap,-30.3,-10.0),
    "hover": (ev.hover,-39.7,-17.0),
    "open": (lambda:ev.drawer(True),-28.3,-9.0),
    "close": (lambda:ev.drawer(False),-28.7,-9.0),
    "order": (ev.order,-26.7,-8.9),
    "reject": (ev.reject,-27.6,-9.0),
    "build": (ev.build,-23.4,-6.0),
    "done": (ev.done,-25.5,-7.4),
    "power": (ev.power,-22.8,-5.7),
    "whistle": (ev.whistle,-21.3,-5.2),
    "alert": (ev.alert,-23.9,-6.5),
    "radio": (ev.radio,-26.0,-7.5),
    "bell": (ev.bell,-23.4,-6.3),
    "paper": (ev.paper,-30.0,-9.0),
    "save": (ev.save,-27.7,-8.0),
    "law": (ev.law,-23.8,-6.0),
    "brakes": (ev.brakes,-22.4,-5.2),
    "bridge": (ev.bridge,-23.7,-5.4),
    "blackout": (ev.blackout,-23.2,-5.9),
    "ice": (ev.ice,-23.9,-6.7),
    "coal": (ev.coal,-24.0,-5.9),
    "telegraph": (ev.telegraph,-26.8,-7.4),
    "steam": (ev.steam,-25.6,-6.2),
}
ALL={**CUES,**LOOPS}


def db(value):
    return 20*math.log10(max(1e-12,float(value)))


def gain(level):
    return 10.**(level/20.)


def loudness(y):
    # ITU-R BS.1770 K-weighting coefficients at 48 kHz.
    sos=[[1.53512485958697,-2.69169618940638,1.19839281085285,1.,-1.69065929318241,.73248077421585],
         [1,-2,1,1,-1.99004745483398,.99007225036621]]
    k=signal.sosfilt(sos,y,axis=0)
    hop=SR//10
    energy=np.sum(k*k,axis=1)
    if len(energy)<hop*4: energy=np.pad(energy,(0,hop*4-len(energy)))
    sums=np.r_[0.,np.cumsum(energy)]
    energy=(sums[hop*4::hop]-sums[:-hop*4:hop])/(hop*4)
    if np.max(energy)<1e-12: return -150.,-150.
    active=energy[energy>1e-12]
    # All assets are above the absolute gate after gain matching.
    active=active[active>np.mean(active)*.10]
    return -.691+10*np.log10(active.mean()),-.691+10*np.log10(energy.max())


def final_mix(y,target,ceiling,loop):
    if y.ndim!=2 or y.shape[1]!=2 or not np.isfinite(y).all(): raise RuntimeError("bad renderer output")
    actual=loudness(y)[0 if loop else 1]
    y*=gain(target-actual)
    if np.max(np.abs(y))>gain(ceiling):
        # A high, smooth knee catches occasional short metal peaks. Unlike full
        # scale tanh, samples below the knee retain their original transients.
        soft=gain(ceiling)*.58
        size=gain(ceiling)-soft
        idx=np.abs(y)>soft
        y[idx]=np.sign(y[idx])*(soft+size*np.tanh((np.abs(y[idx])-soft)/size))
    return y


def encode(y):
    buf=io.BytesIO()
    # Avoid stack growth from passing multi-million frame buffers to libsndfile
    # on Windows. The stream stays open across blocks, so frames are contiguous.
    with sf.SoundFile(buf,mode="w",samplerate=SR,channels=2,format="OGG",
                      subtype="VORBIS",compression_level=.31) as ogg:
        for start in range(0,len(y),8192):
            ogg.write(y[start:start+8192])
    return buf.getvalue()


def measure(data,expected,loop):
    buf=io.BytesIO(data)
    with sf.SoundFile(buf) as track:
        assert (track.subtype,track.channels,track.samplerate,len(track))==("VORBIS",2,SR,expected)
        x=track.read(dtype="float32")
    il,m=loudness(x)
    tp=db(max(np.max(np.abs(signal.resample_poly(c,4,1))) for c in x.T))
    corr=np.corrcoef(x.T)[0,1]
    seam=np.abs(x[0]-x[-1]).max()
    movement=np.percentile(np.abs(np.diff(x,axis=0)),99.9)
    bass=core.rms(core.cut(x,0,120))
    highs=core.rms(core.cut(x,5300,0,order=3))
    assert np.isfinite(x).all() and tp<-.8 and tp>-42 and il>-52
    assert corr>-.1, "poor mono sum"
    if loop:
        assert seam<movement*1.5, "encoded loop boundary exceeds ordinary changes"
    return {
        "duration":round(len(x)/SR,4),"bytes":len(data),
        "lufs_i":round(float(il),2),"lufs_m_max":round(float(m),2),
        "dBTP":round(tp,2),"stereo_correlation":round(float(corr),3),
        "seam_db":round(db(seam),2),"step_p99.9_db":round(db(movement),2),
        "bass_percent":round(100*(bass/core.rms(x))**2,2),
        "treble_percent":round(100*(highs/core.rms(x))**2,2)
    }


def audition(keys,label):
    """Normalised audition excerpts for offline review. No device playback."""
    sequence=[]
    for name in keys:
        if not (OUT/(name+'.ogg')).exists(): continue
        y,sr=sf.read(OUT/(name+'.ogg'),dtype='float32')
        s=y.mean(axis=1)
        if name in LOOPS:
            # Cross the encoded Ogg loop point during every excerpt.
            s=np.r_[s[-SR*3:],s[:SR*4]]
            s*=core.win(7,.075,.18)
        s=signal.resample_poly(s,1,3)
        s=s/max(.1,np.abs(s).max())*.85
        sequence.extend([s,np.zeros(3400,np.float32)])
    if sequence:
        sf.write(WORK/(label+'.wav'),np.concatenate(sequence),SR//3)


def build(names):
    OUT.mkdir(exist_ok=True,parents=True)
    WORK.mkdir(exist_ok=True,parents=True)
    report=WORK/'measurements.json'
    metrics=json.loads(report.read_text(encoding='utf-8')) if report.exists() else {}
    for name in names:
        core.seed(name)
        render,level,ceiling=ALL[name]
        loop=name in LOOPS
        print(f"{name} ",end="",flush=True)
        y=final_mix(render(),level,ceiling,loop)
        data=encode(y)
        result=measure(data,len(y),loop)
        (OUT/(name+'.ogg')).write_bytes(data)
        metrics[name]=result
        report.write_text(json.dumps(metrics,indent=2,ensure_ascii=False),encoding='utf-8')
        print(f"{result['duration']:6.2f} s    {result['lufs_i']:5.1f} LUFS    {result['lufs_m_max']:5.1f} momentary    {result['dBTP']:5.1f} dBTP",flush=True)
    for label,subset in [('desk',list(CUES)[:8]+['paper','save','law']),
                         ('signals',['power','whistle','alert','radio','bell']),
                         ('arrival',list(CUES)[16:]),('nature',['wind','blizzard','river','fire']),
                         ('industry',['works','rail','town'])]:
        if set(subset).intersection(names): audition(subset,label)


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("names",nargs="*",help="Optional asset names")
    args=parser.parse_args()
    if set(args.names)-set(ALL): parser.error("unrecognised cue names")
    build(args.names or list(ALL))
