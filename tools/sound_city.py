"""Seven free-running landscape layers for HUIFENG. No field recordings required."""
import math
import numpy as np
from scipy import signal

from sound_engine import (
    R, SR, TAU, Scene, add, air, band, cut, drift, env, friction, impact, impulses,
    n, osc, pos_drift, t, tap_noise, unit, win, wisp,
)


def gust(length: float, severe: bool, speed: float=1.) -> np.ndarray:
    u=t(length)/length
    attack=R.uniform(.12,.45)
    shape=env(length,(0,0),(length*attack,1),(length*(attack+.18),.76),
              (length*.93,.07),(length,0))
    shape*=.78+.34*pos_drift(length, 2.6*speed)
    lower=R.uniform(72,165) if severe else R.uniform(140,235)
    stream=air(length,lower,lower*(6 if severe else 9))
    stream+=.37*air(length,1100,5800)*(shape**1.6)
    contour=np.array([0,.32,.77,1.])
    slide=R.uniform(.7,1.45,4)
    pitch=(lower*1.45+58)*np.interp(u,contour,slide)
    pitch*=1+.054*drift(length,1.7)+.027*drift(length,4.)
    stream+=.54*wisp(length,pitch,lower*.18,1.7)
    return stream*shape


def wire_moan(d: float, pitch: float) -> np.ndarray:
    """A strand of telephone wire vibrating under wind, off axis."""
    rate=R.uniform(.9,1.6)
    freq=pitch*(1+.095*drift(d,rate)+.023*drift(d,6))
    y=.8*wisp(d,freq,4.8)+.30*wisp(d,freq*2.02,6.7)+.12*wisp(d,freq*3.05,12.5)
    return y*win(d,.29*d,.47*d)*(.27+.72*pos_drift(d,2.1))


def snow_dust(d: float,rate: float) -> np.ndarray:
    x=impulses(d,rate)*(.26+.74*pos_drift(d,27))
    patter=.65*unit(cut(x,2100,9500))+.26*unit(band(x,2650,9))+.24*unit(band(x,5600,6))
    return patter


def mountain(severe: bool=False) -> np.ndarray:
    a=Scene(43 if severe else 51,5)
    d=a.d
    # Large valley pressure, mid-level gusts, powder moving over exposed ground.
    main=pos_drift(d,.25 if severe else .16)
    front=pos_drift(d,.40)
    details=pos_drift(d,2.1)
    amp=.43+.57*main+.15*front
    a.bed(lambda s:air(s,39,129),.69 if severe else .31,.19,amp*(.45+.55*front))
    a.bed(lambda s:air(s,94,390),.61,.48,amp*(.74+.26*details))
    a.bed(lambda s:air(s,230,1070),.38,.72,.52+.48*main)
    a.bed(lambda s:air(s,660,2850),.234,.86,(.51+.52*main)*(.52+.47*details))
    a.bed(lambda s:air(s,2060,7850),.166 if severe else .086,.89,amp*(.33+.80*front))
    a.bed(lambda s:snow_dust(s,1200 if severe else 585),.089 if severe else .027,
          .94,front*main*(.62+.38*details))
    # Independent gusts crossing the listening position.
    for i in range(28 if severe else 15):
        length=R.uniform(2.15,7.2)
        start=R.uniform(0,d-length)
        direction=-1 if i%2 else 1
        pan=direction*np.linspace(R.uniform(-1,-.17),R.uniform(.32,.96),n(length))
        pan+=.075*drift(length,.92)
        a.pan(start,gust(length,severe),R.uniform(.32,.73) if severe else R.uniform(.11,.34),pan)
    for _ in range(11 if severe else 6):
        length=R.uniform(2.35,6)
        pitch=R.uniform(212,528)
        a.place(R.uniform(0,d-length),wire_moan(length,pitch),R.uniform(.22,.45) if severe else R.uniform(.080,.178),
                R.uniform(-.93,.93))
    if severe:
        # Large pressure waves, then small impacts on the steel shutters.
        for _ in range(5):
            length=R.uniform(3,8)
            mass=air(length,41,89)*win(length,length*.33,length*.51)
            a.place(R.uniform(0,d-length),mass,.62,R.uniform(-.29,.29))
        for _ in range(3):
            at=R.uniform(4,d-1)
            pan=R.uniform(-.9,.9)
            for j in range(R.integers(4,10)):
                a.place(at,impact("plate",R.uniform(168,178),.21,.46),.94/(1+.19*j),pan)
                at+=R.uniform(.036,.135)
        # A slowly changing opening under the station's sheet-metal canopy.
        # Coupling it to the wind speed makes the howl rise as a gust hits.
        for idx,base in enumerate((197,341,512,276,685,335,221)):
            at=(2.34,9.1,11.74,18.32,24.61,29.47,36.08)[idx]
            length=R.uniform(5.2,8.4)
            ramp=env(length,(0,0),(.52,.17),(.29*length,.69),(.63*length,1.),
                     (.81*length,.47),(length,0))
            f=base*(.67+.36*ramp+.024*drift(length,1.74)+.005*drift(length,7.3))
            body=wisp(length,f,8.6)*.78+wisp(length,1.94*f,19.8)*.19
            body+=wisp(length,f*1.12,36.1)*.31
            texture=ramp*(.76+.37*pos_drift(length,3.1))
            p=.81*np.linspace(-1,1,n(length))*(-1)**idx
            a.pan(at,body*texture,.52 if base<450 else .30,p)
            a.pan(at,snow_dust(length,1169)*ramp**2,.138,p)
    else:
        for at,pan in [(6.9,-.71),(35.6,.63)]:
            for j in range(4):
                a.place(at+j*.19+R.uniform(0,.08),cut(impact('steel',523+j,.54,.1),0,1320),
                        .078/(1+j*.55),pan)
    return a.render(.78,.091,.047,3100,lo=34,hi=11200 if severe else 9500)


def vent(length: float,opening: float,closed: float=0.) -> np.ndarray:
    """Pressurised valve with an unstable edge tone and turbulent tail."""
    a=opening
    shape=env(length,(0,0),(a,1),(a+.15*(length-a),.78),(a+.65*(length-a),.33),(length,closed))
    jet=.61*air(length,380,1550)+.73*air(length,1050,6200)+.25*air(length,3200,10400)
    f=770+820*shape+112*drift(length,7)
    jet+=.34*wisp(length,f,182)
    jet*=shape*(.92+.08*drift(length,27))
    return jet*win(length,.002,.027)


def flywheel(d: float, f0: float=24) -> np.ndarray:
    freq=f0*(1+.0045*drift(d,.48)+.0019*drift(d,6))
    phase=TAU*np.cumsum(freq)/SR
    shudder=.87+.12*np.sin(phase/19)+.05*drift(d,1.7)
    y=np.zeros(len(freq),np.float32)
    for h,w in ((1,.53),(2,.77),(3,.58),(4,.52),(6,.21),(9,.13),(12,.10),(19,.069),(25,.024)):
        y+=w*np.sin(phase*h+.11*np.cos(phase/3+h*.73)+h*.37)
    y+=.51*air(d,42,190)+.20*wisp(d,freq*6.1,15)+.10*wisp(d,freq*12,33)
    return y*shudder


def clink(a: Scene,at: float,pan: float,gain: float,base: float):
    a.place(at,impact("steel",base,.45,.58),gain*.68,pan)
    a.place(at+.004,impact("plate",base*.29,.33,.41),gain*.7,pan*.9)
    for i in range(3):
        a.place(at+.034+.019*i+R.random()*.024,impact("latch",base*(.82+.41*R.random()),.103,.5),
                gain*R.uniform(.027,.119),pan)


def works() -> np.ndarray:
    """Machinery only. An unpowered coal grate is a separate loop."""
    a=Scene(35,3)
    d=a.d
    a.bed(lambda s:air(s,43,155),.38,.28,.8+.19*pos_drift(d,1.3))
    a.bed(lambda s:air(s,188,780),.21,.67)
    a.bed(lambda s:air(s,710,4440),.17,.88,.62+.39*pos_drift(d,.69))
    a.place(0,flywheel(d,24.1),.39,-.15)
    a.place(0,flywheel(d,30.4),.17,.55)
    # Duplex reciprocating cylinders with slight belt slip. A pipe carries
    # the initial pulse to another side of the room before the reverberation.
    beat=.29
    j=0
    while beat<d-.05:
        period=.698+.027*math.sin(beat*.8)+.004*R.normal()
        for off,amp,pan in ((.0,1.,-.43),(.481,.71,.16)):
            at=beat+period*off
            v=amp*(.9+.24*R.random())
            a.place(at,tap_noise(.228,50,175,.049,.015),v*.83,pan)
            a.place(at+.016,impact("plate",116,.234,.21,.27),v*.93,pan)
            a.place(at+.043,impact("steel",263,.094,.49,.44),v*.36,pan)
            a.place(at+.107,vent(.345,.041),v*.21,pan)
            a.place(at+.059,impact("plate",197,.137,.39),v*.27,-pan*.91)
        if j%4==0:
            a.place(beat+.56,friction(.18,480,(1.,1.93,4.23),1,.6),.090,.66)
        beat+=period
        j+=1
    for at,pan,amp,length in [(4.9,.71,.69,1.98),(14.17,-.72,.42,2.45),(22.6,.35,.51,1.31),(30.9,-.26,.56,2.92)]:
        clink(a,at,pan,.80,543)
        a.place(at+.055,vent(length,.034),amp,pan)
        a.place(at+length-.07,impact("plate",298,.26,.60),.66,pan)
    for at,pan in ((2.12,.59),(10.05,-.36),(17.36,.77),(28.80,-.39)):
        pitch=R.uniform(350,592)
        for _ in range(R.integers(2,5)):
            clink(a,at,pan,R.uniform(.52,1.14),pitch+R.uniform(-2,3))
            at+=R.uniform(.47,.71)
    return a.render(.85,.24,.011,3300,lo=32,hi=10700)


def furnace() -> np.ndarray:
    a=Scene(28,2.5)
    d=a.d
    flicker=.25+.8*pos_drift(d,.59)
    a.bed(lambda s:air(s,49,156),.57,.31,flicker)
    a.bed(lambda s:air(s,120,420),.67,.46,flicker*(.81+.25*pos_drift(d,12.7)))
    a.bed(lambda s:air(s,410,2240),.35,.87,.56+.45*pos_drift(d,7))
    for pan in [-.63,.62,.05]:
        crackles=impulses(d,130)*(.18+.72*pos_drift(d,2.8))
        crackles=cut(crackles,480,5980)*.79+cut(crackles,160,600)*1.45
        a.place(0,np.tanh(unit(crackles)*.13),.99,pan)
    for _ in range(120):
        at=R.uniform(.02,d-.32)
        pan=R.uniform(-.75,.75)
        freq=R.uniform(370,1750)
        amp=min(4.,R.lognormal(.35,.54))
        a.place(at,tap_noise(.062,freq*.60,freq*3.4,.006,.0003),amp*.64,pan)
        a.place(at+.003,impact('wood',freq*.44,R.uniform(.025,.077),.24,.13),amp,pan)
        for _ in range(R.integers(0,3)):
            a.place(at+R.uniform(.002,.13),tap_noise(.041,710,3900,.003),amp*.29,pan)
    return a.render(.53,.14,.018,2900,lo=41,hi=8900)


def drops(d: float,rate: float,pitch: float) -> np.ndarray:
    """Oscillating bubbles. Rising pitch follows the effective radius at break-up."""
    y=np.zeros(n(d),np.float32)
    # Modal packets on the water surface. Group generation by size.
    for center,weight in ((.46,.16),(.77,.25),(1.,.35),(1.48,.42),(2.23,.37),(3.7,.29),(5.1,.145)):
        count=R.poisson(d*rate*weight)
        freq=center*pitch*R.uniform(.72,1.32,count)
        time=t(.083/max(.75,center**.42))
        length=len(time)
        start=R.integers(0,len(y)-length,count)
        rise=R.uniform(.2,1.9,count)*(center**.36)
        decay=R.uniform(57,146,count)*center**.48
        amp=R.lognormal(-.36,.57,count)*(.84 if center>2 else 1.)
        for i in range(0,count,192):
            sl=slice(i,i+192)
            wave=np.sin(TAU*freq[sl,None]*(time[None,:]+rise[sl,None]*time[None,:]**2))
            wave*=np.exp(-decay[sl,None]*time[None,:])*amp[sl,None]
            wave*=np.minimum(1,time*1600)
            wave[:,-52:]*=np.linspace(1,0,52)
            for row,offset in zip(wave,start[sl]):
                y[offset:offset+length]+=row
    return unit(y)


def river() -> np.ndarray:
    a=Scene(39,3.5)
    d=a.d
    a.bed(lambda s:air(s,61,328),.43,.39,.87+.19*pos_drift(d,.47))
    a.bed(lambda s:air(s,187,920),.47,.68,.79+.21*pos_drift(d,1.1))
    a.bed(lambda s:air(s,620,2100),.41,.80,.67+.31*pos_drift(d,3.9))
    a.bed(lambda s:air(s,1420,6580),.32,.88,.66+.39*pos_drift(d,3.75))
    for pan in (-.68,.69):
        splash=pos_drift(d,3.2)
        a.place(0,drops(d,146,570)*(.29+.46*splash+.26*pos_drift(d,8)),.57,pan)
        a.place(0,air(d,1360,8800)*splash,.22,pan)
        a.place(0,drops(d,16,356)*(.1+.42*pos_drift(d,1.7)),.46,pan)
    for _ in range(28):
        length=R.uniform(.31,1.37)
        s=drops(length,340,R.uniform(463,796))*.78+air(length,1111,6200)
        s*=win(length,length*.12,length*.64)
        pan=R.uniform(-.87,.74)
        a.pan(R.uniform(1,d-length),s,R.uniform(.15,.30),np.linspace(pan,pan+.17,n(length)))
    return a.render(.52,.093,.017,3820,lo=52,hi=13300)


def speech_ribbon(length: float, f0: float, distant: float) -> np.ndarray:
    """Prosodic fragments. Multiple moving formants, no language or samples."""
    d=length
    pitch=f0*(1+.066*drift(d,4.2)+.031*drift(d,8.3)+.005*drift(d,74.)-.073*np.arange(n(d))/n(d))
    phase=(np.cumsum(pitch,dtype=np.float64)/SR)%1
    # Opening and return phases of a shaped glottal pressure derivative.
    voiced=np.where(phase<.29,np.sin(phase*math.pi/.29),
                    np.where(phase<.44,-1.86*np.sin((phase-.29)*math.pi/.15),0))
    voiced+=air(d,140,4200)*.038
    utterance=np.zeros(len(voiced),np.float32)
    timbre=(f0/134.)**.26
    syll=0.
    while syll<d-.075:
        dur=min(d-syll,R.uniform(.110,.29))
        chunk=voiced[n(syll):n(syll)+n(dur)]
        if len(chunk)!=n(dur): break
        f1,f2,f3=((620,1030,2450),(480,1780,2400),(399,910,2150),
                  (660,1240,2350),(360,1850,2550),(514,1380,2320))[R.integers(0,6)]
        y=chunk*.05
        for f,bw,level in [(f1,85,.65),(f2,141,.39),(f3,202,.16)]:
            hz=f*timbre*R.uniform(.97,1.03)
            y+=level*band(chunk,hz,hz/bw)
        y*=win(dur,dur*.27,dur*.38)
        if R.random()<.54:
            y+=tap_noise(dur,1100,5800,.032,.007)*.008
        add(utterance,syll,y,R.uniform(.51,1.)*(1-.28*syll/d))
        syll+=dur*R.uniform(.79,1.17)
    utterance=cut(utterance,123,distant,order=2)
    return unit(utterance)*win(d,.040,.092)


def boot(at_d: float=.29) -> np.ndarray:
    x=np.zeros(n(at_d),np.float32)
    add(x,0.,tap_noise(.16,89,460,.036,.006),1.12)
    add(x,.057,tap_noise(.18,82,217,.046,.008),.83)
    scrape=unit(cut(impulses(at_d,5900),530,5410))*.51+air(at_d,640,3080)*.41
    scrape+=.22*air(at_d,155,1320)
    scrape*=env(at_d,(0,0),(.034,.62),(.067,.28),(.115,1.),(.208,.21),(at_d,0))
    return x+scrape


def town() -> np.ndarray:
    a=Scene(47,4.8)
    d=a.d
    a.bed(lambda s:air(s,76,410),.26,.63)
    a.bed(lambda s:air(s,294,1410),.15,.73,.71+.31*pos_drift(d,.43))
    a.bed(lambda s:air(s,1140,4250),.082,.84)
    # Several groups, each at a different distance and conversational rhythm.
    groups=[(-.72,4),(-.31,5),(.44,4),(.76,3),(.05,6),(.18,3)]
    for pan,count in groups:
        density=R.uniform(1.55,4.4)
        for j in range(count):
            f=R.uniform(167,226) if R.random()<.37 else R.uniform(88,147)
            at=R.uniform(0,density)
            loc=pan+R.uniform(-.11,.11)
            distance=R.uniform(.65,1.17)
            while at<d-1.5:
                length=R.uniform(.37,1.85)
                x=speech_ribbon(length,f,R.uniform(880,1870))
                a.place(at,x,R.uniform(.04,.100)*distance,loc)
                at+=length+R.exponential(density)
    # Compacted snow and railway planks on the footpath.
    for at,p0,volume in [(3.,.61,.54),(12.5,-.54,.45),(22.,.43,.36),(32.,-.72,.29),(41.,.77,.52)]:
        steps=R.integers(7,17)
        stride=R.uniform(.41,.57)
        for j in range(steps):
            u=j/(steps-1)
            a.place(at,boot(),volume*(.074+.9*math.sin(u*math.pi))*(.87+.25*R.random()),p0*(1-2*u))
            if j%2==0:
                a.place(at+.16,friction(.34,500,(1,1.59),2,.51),volume*.068,p0*(1-2*u))
            at+=stride+R.uniform(-.03,.03)
    for at,pan in [(2.35,-.68),(16.64,.21),(27.2,.72),(38.07,-.33),(47.67,.71)]:
        f=R.uniform(350,668)
        for _ in range(R.integers(2,5)):
            clink(a,at,pan,R.uniform(.19,.52),f+R.uniform(-2,5))
            at+=R.uniform(.28,.51)
    for at,pan in [(7.,-.37),(21.,.40),(39.4,-.58)]:
        a.place(at,cut(impact("wood",108,.21,.28),0,1000),.83,pan)
        a.place(at+.04,impact('latch',318,.14),.33,pan)
    return a.render(1.24,.45,.029,2380,lo=80,hi=5610)


def wheel(a: Scene, at: float, grain: float, pan: float):
    a.place(at,impact("plate",82*R.uniform(.986,1.015),.305,.39,.25,.09),2.72*grain,pan)
    a.place(at+.003,tap_noise(.114,124,965,.018,.002),1.92*grain,pan*.86)
    a.place(at+.009,impact("steel",371*R.uniform(.98,1.02),.244,.52,.34),1.08*grain,pan)
    a.place(at+.035,impact("latch",190,.139,.38,.21),.59*grain,pan)
    a.place(at+.089,tap_noise(.245,76,307,.063,.015),.55*grain,pan*.45)


def rail() -> np.ndarray:
    period=1.366
    a=Scene(16*period,period*2)
    d=a.d
    a.bed(lambda s:air(s,38,122),.57,.27,.85+.18*pos_drift(d,1.05))
    a.bed(lambda s:air(s,152,730),.44,.49,.71+.29*pos_drift(d,4))
    a.bed(lambda s:air(s,500,2980),.19,.79,.58+.46*pos_drift(d,6))
    a.bed(lambda s:air(s,1960,7210),.19,.93,.73+.24*pos_drift(d,2))
    for i in range(18):
        at=period*i+.032
        amp=R.uniform(.85,1.13)
        pan=R.uniform(-.34,.22)
        # Pairs of axles either side of a coupling.
        for off,gain in [(0,.96),(.161,.79),(.50,1.05),(.66,.71)]:
            wheel(a,at+off+R.uniform(-.003,.004),gain*amp,pan)
        for offset in (.054,.38,.70,1.03):
            a.place(at+offset,vent(.313,.030),.178*amp,.36)
            a.place(at+offset,tap_noise(.303,46,188,.066,.012),.68*amp,.24)
        if i%3==1: clink(a,at+.92,-.55,.42,610)
    for f in [161,324,642,1120,1700]:
        freq=f*(.985+.017*drift(d,.94)+.005*drift(d,7))
        y=wisp(d,freq,f*.034)*(.3+.7*pos_drift(d,.9))
        a.place(0,y,.094,R.uniform(-.65,.63))
    for at,length in [(2.95,2.1),(15.32,3.7),(21.03,1.59)]:
        s=wisp(length,1720+82*drift(length,2.6),22)*win(length,.2*length,.42*length)
        a.place(at,s*(.24+.75*pos_drift(length,11)),.19,-.37)
    return a.render(.67,.18,.026,3750,lo=34,hi=12700)
