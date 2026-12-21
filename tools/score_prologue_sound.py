"""Picture-specific foley, constructed at 48 kHz then printed at 44.1 kHz.
The moving machinery, steam, creatures and rooms are generated locally. The
reused rail, street and underground ambience are our existing synthesis prints.
"""
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy import signal

from sound_engine import (
    R, SR, Scene, add, air, cut, drift, env, friction, impact, impulses,
    n, osc, pos_drift, seed, t, tap_noise, unit, win, wisp
)
from sound_build import final_mix, gain, loudness
from sound_city import drops, flywheel, gust, vent, wheel, wire_moan
from sound_events import paper_swish, spin_motor, whistle
from sound_under import droplet, pipe, vault

SFX=Path(__file__).resolve().parents[1]/"assets"/"sfx"


def library(name, at, length):
    x,sr=sf.read(SFX/(name+".ogg"),start=n(at),frames=n(length),dtype="float32")
    assert sr==SR and x.shape==(n(length),2)
    return x


class Stage:
    """Levels are K-weighted LUFS. Use momentary levels for individual impacts."""
    def __init__(self):
        self.y=np.zeros((n(112.),2),dtype="f")

    def stem(self, start, x, level, accent=False, ceiling=-6):
        x=final_mix(x,level,ceiling,not accent)
        add(self.y,start,x)

    def window(self, start, end, name, offset, level, entry, exit_, lo=0,hi=0):
        x=library(name,offset,end-start)
        if lo or hi: x=cut(x,lo,hi)
        x*=win(end-start,entry,exit_)[:,None]
        self.stem(start,x,level)


def sun(st):
    seed("prologue/solar")
    # A last outdoor sound. The high, intermittent buzz gives way to an
    # abstract low texture as the camera leaves the surface of the earth.
    a=Scene(9.56)
    a.bed(lambda d:air(d,73,287),.53,.46,.51+.49*pos_drift(a.d,.55))
    a.bed(lambda d:air(d,398,1910),.21,.81,.38+.62*pos_drift(a.d,1.04))
    a.pan(.17,gust(7.6,False),.39,np.linspace(-.78,.86,n(7.6)))
    for i,p in enumerate((-.69,.45,.87)):
        d=(5.67,3.85,3.91)[i]
        freq=(3487+284*i)*(1+.014*drift(d,3))
        song=wisp(d,freq,94,11)
        ticks=.14+.69*np.maximum(0.,osc((27+i*4)*(1+.061*drift(d,7))))
        s=song*ticks*pos_drift(d,1.36)*win(d,.63,d*.46)
        a.place((.16,1.3,2.43)[i],s,.078,p)
    st.stem(0.,a.render(.55,.12,.021,3500,onset=1.17,release=3.27),-34.)
    a=Scene(13.21)
    d=a.d
    weight=env(d,(0,0),(3.1,.33),(4.9,.81),(5.8,.50),(9.5,.87),(11.29,1.),(13.21,0))
    a.bed(lambda x:air(x,32,91),.90,.32,weight)
    a.bed(lambda x:air(x,170,398),.17,.56,weight*pos_drift(d,1.82))
    a.bed(lambda x:air(x,378,1732),.074,.78,weight*pos_drift(d,3.3))
    for i,f0 in enumerate((38,74.2,149.,282.)):
        f=f0*(1.06-.14*t(d)/d+.016*drift(d,.67))
        layer=wisp(d,f,f0*.051,.73)
        a.place(0,layer*weight,(.78,.26,.114,.069)[i],(.01,-.19,.34,-.46)[i])
    for at,pan in ((3.98,-.7),(5.13,.57),(7.96,-.55),(9.5,.72),(10.66,-.23)):
        l=R.uniform(.9,1.86)
        amp=win(l,l*.16,l*.62)*pos_drift(l,5.)**1.6
        chatter=unit(cut(impulses(l,2210),390,4200))
        a.pan(at,chatter*amp,.09,np.linspace(pan,-pan,n(l)))
        a.place(at,air(l,55,189)*amp,.73,pan*.61)
    st.stem(5.39,a.render(2.8,.34,.09,1970,lo=28,onset=.14,release=1.67),-28.6)
    # Orbital reveal. The first return is low enough to leave the line intact.
    a=Scene(8.7)
    d=a.d
    a.bed(lambda x:air(x,1390,5970),.033,.86,win(d,.46,2.4))
    a.place(.0,wisp(d,74+.41*drift(d,.7),4.18)*win(d,.65,1.13),.39)
    a.place(.1,air(8.6,38,99)*win(8.6,.31,1.74),.5)
    for start,pan in ((1.07,-.41),(1.51,-.36),(4.74,.49)):
        dur=R.uniform(.09,.18)
        sweep=1630+96*drift(dur,13)
        a.place(start,win(dur,.016,.068)*wisp(dur,sweep,14),.047,pan)
        a.place(start+.015,tap_noise(.157,488,5400,.019),.16,pan)
    st.stem(16.41,a.render(2.04,.31,.19,3440,lo=29,onset=.25,release=.83),-34.7)


def depths(st):
    seed("prologue/cage")
    a=Scene(10.55)
    d=a.d
    pressure=env(d,(0,0),(.94,.79),(1.89,.6),(6.4,.72),(8.86,1.),(d,0.))
    a.bed(lambda q:air(q,44,125),.66,.35,pressure)
    a.bed(lambda q:air(q,246,1420),.32,.76,pressure*(.68+.33*pos_drift(d,4.71)))
    a.place(.0,flywheel(d,24.44)*pressure,.58,.16)
    # The elevator cage accelerates. The structural rings accelerate past it.
    z=1.23
    for i in range(15):
        l=.51-.012*i
        pan=(-1)**i*R.uniform(.29,.65)
        a.pan(z,air(l,67,570)*win(l,l*.48,l*.47),.83,np.linspace(pan,-pan,n(l)))
        a.place(z+.46*l,impact("plate",92+i*.7,.47,.48),1.71,-pan*.64)
        a.place(z+.47*l,impact("steel",239+i*.8,.29,.46),.81,-pan)
        z+=.746/(1+i*.105)
    # A rotary drill operates in bursts instead of a continuous buzz.
    for start,span,pan in ((1.88,1.26,.42),(3.54,1.78,-.56),(6.59,.95,.53)):
        x=.0
        while x<span:
            g=R.uniform(.7,1.04)
            a.place(start+x,tap_noise(.085,78,1940,.011),1.27*g,pan)
            a.place(start+x,impact("plate",159+R.uniform(-6,6),.108,.39),2.62*g,pan)
            x+=R.uniform(.062,.074)
        a.place(start,friction(span,381,(1.,1.68,2.19),2.16,.23),.31,pan)
    pipe(a,4.36,4.25,126,-.35,.46)
    a.place(7.56,vent(2.79,.34),.65,.49)
    a.place(7.83,vent(2.41,.54),.46,-.52)
    st.stem(22.83,a.render(2.61,.52,.046,3450,lo=30,onset=.18,release=.85),-26.4)
    seed("prologue/city")
    st.window(31.22,44.29,"underground",6.34,-35.5,.84,1.67)
    a=Scene(13.22)
    # Main switch, then the subdistricts in perspective. Air behind the grille.
    a.bed(lambda q:air(q,58,168),.22,.40,win(a.d,1.8,3.33))
    a.place(.14,air(2.74,34,112)*win(2.74,.39,1.86),.65)
    for i,start in enumerate((.46,1.18,2.44,3.82,5.32,6.78,8.71)):
        pan=(0,-.60,.54,-.29,.70,-.83,.11)[i]
        scale=1/(1+.33*i)
        vault(a,start,impact("latch",290+i*16,.29,.61),3.12*scale,pan,.15+i*.11)
        vault(a,start+.029,impact("plate",87+i*2,.69,.34),3.84*scale,pan,.15+i*.11)
        vault(a,start+.074,vent(1.21,.115),.23*scale,pan,.16+i*.11)
        f=(146.8,220.,293.66,330.,440.,262.,293.)[i]
        vault(a,start+.17,wisp(1.24,f+3*drift(1.24,4),5.46)*win(1.24,.12,.88),.14*scale,pan,.25+i*.092)
    for j in range(32):
        vault(a,R.uniform(3.3,11.29),droplet(R.uniform(410,1245)),.13,
              R.uniform(-.98,.98),R.uniform(.5,.99))
    st.stem(31.55,a.render(4.,.58,.081,4360,lo=33,onset=.067,release=1.57),-30.61)


def tickets(st):
    seed("prologue/punch")
    st.window(42.63,52.86,"town",8.71,-35.2,1.53,2.67,125,2400)
    st.window(43.06,46.70,"brakes",0.,-36.,.69,.62)
    # 47.000 strike, 47.500 return. Pressed card fibres, spring and brass stop.
    a=Scene(3.55)
    a.pan(.04,paper_swish(.46,.77),.12,np.linspace(-.49,.08,n(.46)))
    a.place(.43,friction(.29,183,(1,2.61),1.26,.24),.091,.06)
    a.place(.67,impact("wood",151,.19,.29,.34),.68,.08)
    a.place(.84,friction(.16,428,(1.,1.71,2.34),2.7,.38),.089,.16)
    a.place(1.,impact("latch",546,.144,.84),1.58,.08)
    a.place(1.002,impact("wood",176,.156,.44,.61),1.86,.02)
    a.place(1.005,tap_noise(.069,457,7580,.0076),.97,.12)
    a.place(1.011,impact("steel",423,.219,.57,.12),.92,.14)
    a.place(1.055,impact("plate",187,.131,.61),.49,.13)
    a.place(1.50,impact("steel",693,.233,.48),1.13,.14)
    a.place(1.51,impact("latch",452,.154,.63),.97,.12)
    a.place(1.534,tap_noise(.054,467,6180,.0037),.28,.14)
    a.pan(1.62,paper_swish(.39,.43),.13,np.linspace(.13,.73,n(.39)))
    a.place(2.25,impact("wood",213,.18,.39,.49),.45,.37)
    st.stem(46.,a.render(.53,.3,.009,4570,lo=55),-23.18,True,-5.85)
    # The departing train whistle is shortened by the framing of the shot.
    # Pitch glides as the train moves away. Reflections cross the frame later.
    a=Scene(6.27)
    src=whistle().mean(axis=1)
    u=t(a.d)
    shift=.965-.069*np.tanh((u-1.54)*1.56)
    tone=np.interp(np.cumsum(shift),np.arange(len(src)),src,right=0)
    tone=cut(tone,129,2230)*win(a.d,.12,1.9)*np.exp(-u*.31)
    a.pan(.01,tone,1.,.75*np.tanh((u-1.47)*.75))
    a.place(.35,cut(tone,112,1070),.33,-.49)
    st.stem(50.38,a.render(2.19,.38,.13,2910,lo=67),-30.87,True)
    st.window(50.79,61.71,"rail",3.97,-31.15,1.12,2.31,57,4170)
    st.window(49.06,51.74,"steam",0.,-34.7,.04,.42,154,5430)
    a=Scene(8.6)
    at=.12
    for i in range(6):
        pan=-.64+.226*i
        for dt in (0.,.237-.016*i,.658-.039*i,.895-.055*i):
            wheel(a,at+dt,R.uniform(.62,1.04),pan)
        at+=1.65-.116*i
    st.stem(51.07,a.render(1.16,.28,.018,3070,lo=36,hi=3490,release=.79),-33.12)

def blackout(st):
    seed("prologue/grid")
    a=Scene(6.92)
    for i,start in enumerate((.52,1.28,1.69,3.12)):
        pan=(-.41,.5,.19,-.37)[i]
        a.place(start,impact("plate",86+19*i,.69,.32,.26,.038),2.7,pan)
        a.place(start+.013,impact("steel",237+22*i,.73,.53),1.55,pan)
        a.place(start+.021,tap_noise(.22,41,129,.067,.0037),1.17,pan*.29)
        z=start+.064
        for j in range(6):
            a.place(z,impact("latch",R.uniform(416,689),.11,.59),.59/(1+.28*j),pan)
            z+=R.uniform(.041,.083)
        a.place(start+.042,friction(.46,119,(1.,3.1,5.2),.76,.51),.17,pan)
    a.place(2.21,vent(1.36,.068),.26,-.60)
    a.place(3.86,vent(2.18,.17),.18,.61)
    st.stem(58.61,a.render(.92,.26,.021,3790,lo=32,release=.19),-28.5)
    a=Scene(4.62)
    d=a.d
    a.bed(lambda l:air(l,47,280),.17,.47)
    f0=49.99+.037*drift(d,1.16)
    strain=env(d,(0,.11),(1.3,.39),(3.5,.89),(4.55,1.))
    for i,v in ((1,.32),(2,.68),(3,.20),(4,.31),(6,.15),(9,.046),(12,.05)):
        a.place(0,osc(f0*i)*strain,v,R.uniform(-.19,.19))
    a.place(0,friction(d,213,(1,2.34,4.14),1.1,.69)*strain,.07,-.14)
    st.stem(60.88,a.render(.47,.14,.014,2600,onset=.47,release=.017),-30.3)
    # The contactor opens at 65.500. Two half cycles arc, then inertia alone.
    a=Scene(2.82)
    a.place(.015,friction(.23,316,(1.,1.53,2.3),1.6,.51),.17,.14)
    a.place(.25,impact("plate",102,.41,.73,.45,.031),2.95)
    a.place(.251,impact("latch",376,.18,.59),2.23,.08)
    a.place(.256,tap_noise(.227,42,185,.044,.0021),1.81)
    for j in range(5):
        pos=.25+j*.01
        a.place(pos,tap_noise(.026,946,9600,.0039),1.22/(1+.73*j),.14)
        a.place(pos+.013,impact("latch",593-31*j,.075,.72),.50/(1+.41*j),-.13)
    a.place(.265,spin_motor(1.09,False),.52,-.17)
    a.place(.471,vent(.7,.074),.073,.54)
    st.stem(65.25,a.render(.71,.21,.018,3350,lo=29),-20.31,True,-5.4)
    seed("prologue/after")
    st.window(66.95,77.51,"wind",6.92,-32.17,.98,2.41)
    a=Scene(10.6)
    a.pan(0.,gust(5.64,True,.79),.66,np.linspace(.83,-.42,n(5.64)))
    a.place(.19,wire_moan(4.78,285.),.20,.59)
    a.place(3.68,wire_moan(5.04,436.),.17,-.69)
    a.place(1.27,air(7.9,39,122)*win(7.9,1.64,3.12),.68)
    a.pan(3.86,gust(6.46,False,.88),.41,np.linspace(-.67,.91,n(6.46)))
    st.stem(66.70,a.render(.97,.18,.09,3170,lo=30,onset=.31,release=.67),-30.6)


def register(st):
    seed("prologue/register")
    st.window(75.36,98.16,"wind",13.9,-42.,2.23,1.64,132,774)
    # The escapement ticks three times. A loose return and then a pause.
    a=Scene(5.78)
    for i,start in enumerate((.542,1.542,2.551)):
        pan=-.13+(i%2)*.21
        scale=(.81,.90,1.04)[i]
        a.place(start,impact("wood",255-i*7,.29,.32,.20),scale,pan)
        a.place(start+.002,impact("latch",712-i*22,.125,.42,.25),scale*.56,pan)
        a.place(start+.024,impact("steel",390+i*13,.26,.31),scale*.43,pan-.041)
        a.place(start+.041,impact("plate",157,.31,.32),scale*.51,pan*.45)
    a.place(2.729,impact("latch",424,.18,.23,.32),.24,.14)
    a.place(2.752,impact("wood",127,.29,.13,.28),.37,.17)
    st.stem(75.74,a.render(1.14,.31,.033,4460),-27.4,True)
    # Hinged leather, the heavy page, one edge catching and letting go.
    a=Scene(9.63)
    a.place(.18,impact("wood",120,.29,.26),.95,-.12)
    a.place(.29,friction(.47,122,(1.,2.15,3.),1.81,.67),.117,-.15)
    a.place(.66,impact("latch",387,.15,.34),.47,.29)
    a.place(.72,impact("steel",449,.67,.28,.052),.30,.23)
    a.place(1.21,friction(.67,179,(1.,1.93,3.47),2.09,.73),.055,.14)
    a.place(1.62,paper_swish(.25,.47),.097,.21)
    # A 1.4 s turn. Move the far edge from right to left and land it at 86.80.
    d=1.40
    page=paper_swish(d,.77)
    amp=env(d,(0.,0.),(.12,.8),(.21,.43),(.56,.9),(.91,.63),(1.14,1.),(1.4,0.))
    a.pan(2.4,page*amp,.245,np.linspace(.57,-.54,n(d)))
    a.place(2.405,friction(.33,429,(1.,1.97),.83,.51),.082,.41)
    a.place(2.716,paper_swish(.48,.57),.095,.25)
    a.place(2.939,tap_noise(.14,793,6181,.024),.22,.05)
    a.place(3.37,friction(.41,361,(1.,1.98),1.49,.77),.062,-.28)
    a.place(3.732,tap_noise(.131,148,977,.022,.011),.46,-.37)
    a.place(3.754,impact("wood",186,.106,.27,.20),.39,-.37)
    a.place(3.79,paper_swish(.192,.68),.11,-.26)
    a.place(5.21,friction(.51,271,(1,1.51),3.3,.36),.034,-.11)
    a.pan(6.87,friction(.69,413,(1.,1.39),4.11,.28),.027,np.linspace(.21,-.31,n(.69)))
    st.stem(83.,a.render(.48,.24,.011,4590,lo=76),-27.01,True)
    # Lamp flame, and a quiet glass chimney.
    a=Scene(14.68)
    a.bed(lambda q:air(q,228,904),.34,.54,.59+.39*pos_drift(a.d,4.))
    a.place(.16,cut(impact("glass",1037,.49,.18,.012),290,3510),.71,-.19)
    for i in range(55):
        a.place(R.uniform(.45,13.43),tap_noise(.04,875,5461,.005),R.uniform(.32,1.06),-.2)
    st.stem(82.91,a.render(.47,.18,.011,4580,onset=.12,release=2.1),-44.2)


def pumping(st):
    seed("prologue/handle")
    st.window(96.24,105.15,"river",10.72,-35.6,2.23,1.61,165,4900)
    a=Scene(7.65)
    # At the bottom of the stroke the joint knocks. The water reaches the
    # receiving bucket slightly later and increases as the pump primes.
    for i in range(4):
        base=1.+1.5*i
        scale=(1.,.89,.96,1.14)[i]
        pan=(-.09,-.06,-.08,-.04)[i]
        d=.62
        shaft=friction(d,132+i*3,(1.,2.09,4.18),.86,.35)
        shaft+=.47*wisp(d,387+74*np.sin(t(d)*4.8)+8*drift(d,12),11)
        a.place(base-.59,shaft*win(d,.16,.17),.13*scale,pan)
        a.place(base,impact("plate",137+R.normal(),.31,.42,.21),1.49*scale,pan)
        a.place(base+.004,impact("latch",364+R.normal(),.18,.47,.15),1.14*scale,pan)
        a.place(base+.014,tap_noise(.207,92,960,.034,.003),.52*scale,pan)
        a.place(base+.076,impact("steel",276,.37,.26,.16),.39*scale,pan)
        a.place(base+.41,friction(.37,190,(1,1.92,2.76),1.29,.29),.063,pan)
        a.place(base+.728,impact("plate",194,.19,.25),.46*scale,pan)
        pour=(.14,.18,.23,.29)[i]
        span=(.63,.86,1.02,1.21)[i]
        flow=.62*drops(span,64+i*27,514+i*41)+.41*drops(span,171,338)
        flow+=.65*air(span,342,2330)+.41*air(span,1101,7400)
        flow*=win(span,.121,span*.54)*(.64+.36*pos_drift(span,9.41))
        a.place(base+.057,flow,pour,.41-i*.044)
        for _ in range(12+i*5):
            a.place(base+R.uniform(.089,span+.13),droplet(R.uniform(432,1580)),.17,
                    R.uniform(.11,.53))
    st.stem(97.8,a.render(.63,.29,.019,3900,lo=44,release=.86),-27.1)
    # Keep the last chord free of machinery. A single breath of valley air.
    a=Scene(7.48)
    a.place(.13,air(6.49,43,121)*win(6.49,.35,4.65),.66)
    a.pan(.18,gust(6.86,False,.67),.22,np.linspace(.36,-.66,n(6.86)))
    st.stem(104.03,a.render(1.63,.24,.087,2530,lo=35,release=1.51),-34.7)


def design():
    st=Stage()
    for scene in (sun,depths,tickets,blackout,register,pumping):
        scene(st)
    x=cut(st.y,29,15900)
    x*=gain(-29.2-loudness(x)[0])
    x*=win(112,.38,1.37)[:,None]
    return signal.resample_poly(x,147,160,axis=0).astype("f")
