r"""Seventh City, reception hall. Offline stereo sound for EXTREMUM.

    .work\venv\Scripts\python.exe -B -X utf8 tools/sound_under.py

Synthesis and verification run in one pass. No device playback, downloaded
recordings or third-party sound assets. Times in seconds, frequencies in Hz.
"""
from __future__ import annotations

import io
import json
import math
from pathlib import Path
import numpy as np
from scipy import signal
import soundfile as sf

from sound_engine import (
    R, SR, TAU, Scene, add, air, band, cut, drift, env, friction, impact,
    n, osc, pos_drift, seed, t, tap_noise, unit, win, wisp,
)
from sound_city import drops
from sound_events import paper_swish
from sound_build import encode, final_mix, measure

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT/"assets"/"sfx"
WORK = ROOT/".work"/"sound"/"seventh"


def vault(a: Scene, at: float, x: np.ndarray, level: float, pan: float,
          distance: float) -> None:
    """Direct sound plus the first returns off a side wall and a passage.

    Distance here is a 0..1 perspective control, not an absolute air-loss
    model. The fixed room send is applied after all sources are placed.
    """
    direct = cut(x, 61, 11_300-8_400*distance)
    a.place(at, direct, level, pan)
    wall = cut(direct, 140, 4_100-1_700*distance)
    for delay, amp, pos in ((.0179, .44, -.59), (.0272, .34, .52),
                            (.0671, -.25, -.70), (.1073, .18, .34)):
        # Reflections are louder relative to the direct sound at the back.
        a.place(at+delay+pan*pos*.003, wall, level*amp*(.38+.79*distance), pos)


def droplet(hz: float, scale: float = 1.) -> np.ndarray:
    """Air pocket at the surface, its radius decreasing just after contact."""
    d = .087*scale
    u = t(d)
    f = hz*(1+.19*(1-np.exp(-u/(.010*scale))))
    pulse = osc(f)+.34*osc(f*1.062,.91)+.14*osc(f*1.991,1.31)
    pulse *= np.exp(-u*(69/scale))*win(d,.0014*scale,.018*scale)
    pulse += .30*tap_noise(d,hz*.57,hz*2.8,.004*scale,.0006)
    return pulse


def pipe(a: Scene, start: float, duration: float, base: float, pan: float, gain: float) -> None:
    """Flow opens gradually in the large feed line. A joint knocks at closure."""
    d = duration
    valve = env(d,(0.,0.),(.13*d,.24),(.26*d,.71),(.53*d,.88),(.64*d,1.),
                (.78*d,.72),(.89*d,.23),(d,0.))
    turbulence = air(d,165,970)
    pressure = .72*air(d,66,187)+.45*turbulence
    for k,w,q in ((1,.72,28),(2.06,.28,41),(3.75,.17,22),(5.93,.18,30)):
        pressure += w*unit(band(turbulence,base*k,q))
    pressure += .19*air(d,670,2760)*(.34+.62*pos_drift(d,6))
    pressure *= valve*(.82+.27*pos_drift(d,3.8))
    vault(a,start,pressure,gain,pan,.62)
    for delay, energy, f in ((.0,1.,base),(.086,.52,base*.995),(.281,.31,base*1.01)):
        knock = impact("plate",f,.62,.21,.18,.016)
        vault(a,start+.885*d+delay,knock,energy*gain*2.1,pan,.67)


def underground() -> np.ndarray:
    hall = Scene(44.0,4.5)
    d = hall.d
    # Two plenum fans at different speeds. The impeller is behind a duct:
    # the room hears broad air movement and a weak blade component, not a
    # foreground electrical buzz. No intelligible words or simulated voices.
    draft = .77+.23*pos_drift(d,.203)
    hall.bed(lambda dur: air(dur,58,152),.35,.24,draft)
    hall.bed(lambda dur: air(dur,104,374),.47,.55,draft*(.82+.18*pos_drift(d,.57)))
    hall.bed(lambda dur: air(dur,277,795),.33,.73,.82+.23*pos_drift(d,.32))
    hall.bed(lambda dur: air(dur,559,1890),.157,.82,.70+.25*pos_drift(d,.74))
    hall.bed(lambda dur: air(dur,1140,4700),.061,.89,.63+.31*pos_drift(d,1.2))
    for pan,rpm,count,level in ((-.12,796,7,.19),(.19,896,9,.14)):
        rotor = (rpm/60)*(1+.008*drift(d,.17)+.0018*drift(d,1.3))
        blade = rotor*count
        y = .28*osc(blade)+.73*wisp(d,blade,4.4)
        y += .30*wisp(d,blade*1.993,7.1)+.14*wisp(d,blade*3.03,16.3)
        y *= draft*(.78+.11*osc(rotor*1.03)+.08*drift(d,2.))
        hall.place(0,y,level,pan)

    # Alternating pipes overhead, condensation and an occasional expansion
    # tick travel down the hall. A small group can be heard walking past the
    # queue behind the left arch, in hard shoes rather than outdoor snow.
    for at,length,f,pan,g in ((2.8,5.45,181,.67,.26),(12.6,3.24,247,-.49,.19),
                              (19.2,5.9,173,.49,.23),(30.5,4.35,232,-.61,.24),
                              (39.4,6.3,193,.59,.22)):
        pipe(hall,at,length,f,pan,g)
    for at,pan,hz in ((6.05,.56,714),(14.77,-.52,928),(18.65,.34,659),
                      (26.91,-.63,729),(36.86,.46,874),(43.36,.66,910)):
        for index in range(R.integers(1,4)):
            s = droplet(hz*R.uniform(.86,1.19), R.uniform(1.10,1.77))
            vault(hall,at+.069*index+R.uniform(.002,.045),s,.63/(1+.24*index),pan,.7)
    for at,p in ((4.48,-.57),(17.59,.47),(25.76,.57),(41.96,-.66)):
        for i in range(R.integers(1,4)):
            f = R.uniform(480,761)
            y = impact("steel",f,.431,.44,.17,.006)
            vault(hall,at+.33*i+R.uniform(0.,.23),y,R.uniform(.18,.31),p,.81)
    for at,steps,direction in ((8.1,6,-1),(26.3,8,1),(38.21,4,-1)):
        stride = R.uniform(.49,.63)
        for i in range(steps):
            u = i/(steps-1)
            pos = -.35+direction*(u-.5)*.77
            level = (.37+.59*math.sin(u*math.pi))*R.uniform(.47,.67)
            foot = tap_noise(.154,84,377,.034,.003)
            add(foot,.003,impact("wood",R.uniform(151,185),.119,.18,.25),.57)
            add(foot,.063,tap_noise(.085,120,804,.021,.006),.49)
            add(foot,.034,friction(.113,298,(1,1.37),1.71,.38),.23)
            vault(hall,at,foot,level,pos,.77)
            at += stride+R.uniform(-.022,.031)
    return hall.render(decay=1.76,send=.43,delay=.019,high=3340,lo=43,hi=8350)


def rim(filled: float) -> np.ndarray:
    """Thin pressed steel with vitreous coating. Water damps the higher modes."""
    d = .52
    time = t(d)
    f0 = 1021*(1-.079*filled)
    s = np.zeros(n(d),np.float32)
    for ratio,g,ring in ((.51,.13,.16),(1,.79,.47),(1.009,.56,.39),
                         (1.88,.28,.33),(2.70,.32,.295),(2.734,.20,.21),
                         (3.69,.13,.118),(4.44,.10,.11),(5.91,.08,.09)):
        freq = f0*ratio*R.uniform(.9985,1.0015)
        damping = (1+.71*filled+.20*ratio*filled)*6.908/ring
        s += g*np.sin(TAU*freq*time+R.uniform(-.18,.17))*np.exp(-time*damping)
    s *= win(d,.00067,.08)
    s += .40*tap_noise(d,531,5790,.0044,.00020)
    add(s,.001,impact("wood",221,.101,.22,.28),.69)
    return s


def cup_jet() -> np.ndarray:
    """A short stream filling a small mug, with a climbing cavity resonance."""
    d = .966
    valve = env(d,(.0,0.),(.042,.49),(.115,.90),(.197,.75),(.38,.98),
                (.72,.81),(.848,.69),(.90,.29),(.963,0.))
    air_column = env(d,(0.,522),(.247,593),(.51,638),(.761,761),(d,825))
    air_column *= 1+.019*drift(d,12)+.016*drift(d,37)
    splash = drops(d,316,881)*.40+drops(d,93,468)*.27
    jet = air(d,567,3670)*.23+air(d,1250,7380)*.093
    jet += wisp(d,air_column,74)*.29+wisp(d,air_column*1.78,192)*.19
    flow = (jet+splash)*valve*(.79+.37*pos_drift(d,24))
    for at,hz,vol in ((.028,811,.38),(.082,902,.47),(.19,1409,.43),(.42,920,.39),
                      (.582,1112,.38),(.693,1137,.38),(.761,1511,.32),(.869,940,.61)):
        add(flow,at,droplet(hz,.81),vol)
    return flow*win(d,.003,.021)


def enamel() -> np.ndarray:
    """Start at the ticket draw, 6.42 s into the 14 s admission cast action."""
    a = Scene(3.38)
    # Slide from the paper stack to the palm, then a second thumb grips the end.
    a.pan(0,paper_swish(.309,.69),.41,np.linspace(-.58,-.28,n(.309)))
    vault(a,.037,impact("wood",202,.092,.27,.23),.16,-.40,.15)
    a.pan(.227,paper_swish(.323,.31),.209,np.linspace(-.34,.091,n(.323)))
    a.place(.417,tap_noise(.087,842,5540,.016,.002),.12,.03)
    a.place(.563,paper_swish(.174,.46),.119,.14)
    sleeve = friction(.551,411,(1.,1.74),1.84,.46)
    a.place(.953,cut(sleeve,153,1920)*win(.551,.17,.23),.039,.22)
    # The child raises the cup at 8.06 s; the last air bubbles break as it
    # comes level at 9.11 s. No voiced line competes with the score.
    vault(a,1.64,rim(.02),.267,.39,.13)
    vault(a,1.706,impact("latch",349,.106,.35,.15),.136,.36,.06)
    vault(a,1.736,cup_jet(),.187,.42,.07)
    vault(a,2.658,droplet(1039,1.17),.18,.43,.06)
    vault(a,2.765,droplet(1280,.99),.092,.41,.09)
    vault(a,2.841,rim(.84),.144,.33,.16)
    return a.render(decay=1.17,send=.29,delay=.013,high=3820,lo=82,hi=10400,release=.123)


def counter() -> np.ndarray:
    """Mechanical readout. Timings match world/industrial/water_meter.gd."""
    a = Scene(.820)
    d = .575
    u = t(d)/d
    torque = 4*u*(1-u)
    # The common shaft picks up before the four drums start in succession.
    a.place(0,impact("wood",193,.086,.30,.29),.78)
    a.place(.005,impact("latch",556,.117,.56,.28),.61,-.08)
    a.place(.022,tap_noise(.097,82,596,.026,.005),.32,.02)
    for j in range(4):
        offset = .052*j
        pan = (.24-.16*j)
        f = 385+23*j
        rumble = .57*air(d,103,381)+.24*air(d,538,1810)
        rumble += .20*wisp(d,231+148*torque,53)
        a.place(offset,rumble*torque,.046,pan)
        # Similar to smoothstep, but inverted: the pinion passes the central
        # teeth most quickly. The small phase offsets model shared shaft play.
        for i in range(6):
            q = (i+.45)/6
            phase = .5-math.sin(math.asin(1-2*q)/3)
            time = offset+d*phase+R.uniform(-.002,.002)
            tick = impact("latch",730+f*.46,.041,.46,.31)
            size = R.uniform(.088,.13)*(1-.13*j)
            a.place(time,tick,size,pan)
            a.place(time+.006,impact("plate",f,.068,.23,.16),size*.87,pan)
        a.place(offset+d,impact("steel",f,.078,.38,.28,.01),.20+(.019*j),pan)
        a.place(offset+d+.004,impact("wood",211,.077,.29,.14),.22,pan)
    # A spring returns to the stop at 731 ms. Allow a short, clean decay
    # within the movement window, without stretching the fixed 820 ms cue.
    dt=.188
    r=t(dt)/dt
    pitch=479+124*(1-r)+28*np.cos(2.1*TAU*r)*(1-r)
    spring=osc(pitch)+.47*osc(pitch*2.89)+.23*wisp(dt,pitch*4.2,57)
    spring*=win(dt,.041,.114)
    a.place(.603,spring,.052,-.07)
    a.place(.731,impact("plate",267,.062,.37,.25),.57,.03)
    a.place(.745,impact("latch",711,.051,.41,.18),.32,-.031)
    return a.render(decay=.291,send=.16,delay=.007,high=3680,lo=67,hi=10800,release=.031)


def build() -> None:
    OUT.mkdir(parents=True,exist_ok=True)
    WORK.mkdir(parents=True,exist_ok=True)
    payloads={}
    report={}
    excerpts=[]
    jobs = (
        ("underground",underground,44.,-30.4,-10.,True),
        ("enamel",enamel,3.38,-27.3,-10.,False),
        ("counter",counter,.82,-27.8,-9.,False),
    )
    # Validate decoded durations, channel count, signal, peaks, mono sum and
    # loop boundary before placing any regenerated audio in the asset folder.
    for key,render,duration,target,ceiling,loop in jobs:
        seed("seventh/"+key)
        pcm=final_mix(render(),target,ceiling,loop)
        data=encode(pcm)
        stats=measure(data,n(duration),loop)
        payloads[key]=data
        report[key]=stats
        print(key,stats,flush=True)
        x,_=sf.read(io.BytesIO(data),dtype="float32")
        mono=x.mean(axis=1)
        if loop:
            mono=np.r_[mono[-n(4.):],mono[:n(6.)]]*win(10.,.12,.32)
        mono=signal.resample_poly(mono,1,3)
        excerpts.extend([.78*mono/np.max(np.abs(mono)),np.zeros(4800,np.float32)])
    for key,data in payloads.items():
        (OUT/(key+".ogg")).write_bytes(data)
    (WORK/"measurements.json").write_text(json.dumps(report,indent=2),encoding="utf8")
    sf.write(WORK/"listening.wav",np.concatenate(excerpts),SR//3)


if __name__=="__main__":
    build()
