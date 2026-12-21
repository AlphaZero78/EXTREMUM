"""Foley for the station desk, council hall, boiler yard and railway."""
import math
import numpy as np

from sound_engine import (
    R, TAU, SR, Scene, add, air, band, cut, drift, env, friction, impact, impulses,
    n, osc, pos_drift, t, tap_noise, unit, win, wisp,
)
from sound_city import clink, vent, wheel


def desk(a: Scene, release: float=.029) -> np.ndarray:
    return a.render(.204,.115,.003,4300,lo=76,hi=13200,onset=.00012,release=release)


def tap() -> np.ndarray:
    """Bakelite button, spring contact, small wooden console resonance."""
    a=Scene(.15)
    a.place(0,impact("wood",248,.083,.27,.38),.88)
    a.place(.002,impact("latch",823,.056,.62,.41),.77)
    a.place(.005,tap_noise(.033,940,5530,.004),.29)
    a.place(.025,impact("plate",558,.059,.55,.29),.50,-.09)
    a.place(.034,impact("steel",1137,.031,.54,.15),.17,.07)
    return desk(a,.016)


def hover() -> np.ndarray:
    a=Scene(.069)
    a.place(0,impact("wood",558,.030,.55,.23),.62,.03)
    a.place(.0015,impact("latch",1420,.026,.42,.25),.47,-.04)
    a.place(.006,tap_noise(.025,820,4380,.004),.24,.06)
    return desk(a,.010)


def drawer(opening: bool) -> np.ndarray:
    d=.455 if opening else .385
    a=Scene(d)
    length=.276 if opening else .181
    direction=1 if opening else -1
    # The plate glides along fine teeth. Motion is heard in reverse on close.
    p0=-.23*direction
    a.place(0,impact("latch",492,.095,.39),.58,p0)
    a.place(.006,impact("wood",184,.14,.24),.57,p0)
    a.place(.017,impact("steel",784,.122,.55,.36),.38,p0)
    u=np.linspace(0,1,n(length))
    press=win(length,.135*length,.21*length)
    freq=(490+direction*264*(u-.5)+27*drift(length,19))
    y=.53*friction(length,380,(1.,2.19,4.31),3,.7)
    y+=.29*wisp(length,freq,43)+.19*wisp(length,freq*2.92,112)
    y+=.65*air(length,103,399)
    y+=.28*air(length,1320,5560)
    a.pan(.022,y*press,.16,-p0*(2*u-1.))
    for i in range(7):
        z=(i+1)/9
        off=length*(z**(.76 if opening else 1.22))
        a.place(.024+off,impact("latch",830+direction*(z-.5)*190,.047,.39),.141,-p0*(2*z-1))
    end=length+.018
    if opening:
        a.place(end,impact("plate",224,.113,.35),.66,-p0)
        a.place(end+.013,impact("steel",739,.128,.37,.17),.34,-p0)
        a.place(end+.032,impact("latch",913,.067,.4),.25,-p0)
    else:
        a.place(end,impact("wood",147,.164,.18),.98,-p0)
        a.place(end+.01,impact("plate",246,.124,.38,.23),.56,-p0)
        a.place(end+.039,impact("latch",466,.062,.17),.46,-p0)
    return desk(a)


def paper_swish(d: float,rough: float=.5) -> np.ndarray:
    u=t(d)/d
    f=1050+1600*np.sin(math.pi*u)+157*drift(d,13)
    texture=air(d,850,8100)*.23+wisp(d,f,461)*.38+air(d,340,1620)*.34
    texture+=unit(cut(impulses(d,4200),1210,8890))*.49*rough
    texture+=.31*wisp(d,f*.43,223)
    texture*=.69+.39*pos_drift(d,63)
    for _ in range(R.integers(3,10)):
        at=R.uniform(.06*d,.91*d)
        add(texture,at,tap_noise(.036,R.uniform(800,2100),7400,.005,.001),rough*R.uniform(.6,1.2))
    return texture*win(d,.18*d,.32*d)


def order() -> np.ndarray:
    """A cardboard rail ticket entering a small hand punch."""
    a=Scene(.383)
    a.place(0,paper_swish(.088),.205,-.19)
    a.place(.038,impact("latch",664,.071,.63),.63)
    a.place(.073,impact("wood",177,.119,.42,.46),1.06)
    a.place(.075,impact("steel",491,.144,.74,.29),.59)
    a.place(.077,tap_noise(.047,370,5190,.0065),.50)
    a.place(.142,impact("plate",720,.14,.47,.24),.47,.08)
    a.place(.146,impact("glass",1295,.163,.52,.12),.19,.04)
    a.place(.174,paper_swish(.12,.22),.094,.15)
    return desk(a)


def reject() -> np.ndarray:
    """Twice against a locked stop, no electronic bleep."""
    a=Scene(.362)
    for at,f,g in ((0,231,.89),(.089,189,1.)):
        a.place(at,impact("wood",f,.153,.36,.41),g)
        a.place(at+.002,impact("plate",f*1.32,.111,.33,.37),g*.51)
        a.place(at+.022,impact("latch",f*2.47,.068,.23,.39),g*.5)
        a.place(at+.014,friction(.066,260,(1.,1.58),1.21,.54),g*.114)
    return desk(a)


def build() -> np.ndarray:
    """On-site construction. Trestle scrape, then two mallet blows."""
    a=Scene(1.32)
    a.place(0,friction(.29,230,(1,2.14,3.49),1.7,.55),.20,-.31)
    a.place(.012,impact("wood",108,.23,.33),.52,-.3)
    for count,(at,amp) in enumerate(((.194,.85),(.565,1.0))):
        pan=.26-count*.15
        a.place(at,impact("wood",119,.31,.37,.43,.08),1.52*amp,pan)
        a.place(at+.002,tap_noise(.116,112,2090,.014,.0012),.84*amp,pan)
        a.place(at+.006,impact("steel",387,.37,.63,.2),.51*amp,pan)
        a.place(at+.018,impact("plate",161,.39,.24,.29),.87*amp,pan-.14)
        a.place(at+.03,tap_noise(.212,47,158,.045,.008),.43*amp,.01)
        for _ in range(9):
            a.place(at+R.uniform(.034,.213),impact("wood",R.uniform(311,923),R.uniform(.035,.125),.47,.21),
                    R.uniform(.031,.118),R.uniform(-.6,.72))
    return a.render(.78,.39,.014,3870,lo=46,hi=12600,release=.102)


def done() -> np.ndarray:
    a=Scene(1.316)
    a.place(0,impact("latch",262,.118,.29),.88)
    a.place(.023,impact("steel",665,.22,.48,.31),.62)
    a.place(.036,paper_swish(.122,.24),.11,-.27)
    # A small desk bell released by a cam and a second, short hammer rebound.
    for at,f,g,ring in ((.12,851,.54,1.07),(.169,854,.16,.76)):
        a.place(at,impact("steel",f,ring,.69,.106,.0014,.0012,.00093),g)
        a.place(at+.002,impact("glass",f*.998,ring*.86,.54,0,.0012,.0002,.0011),g*.59,.22)
        a.place(at+.009,impact("wood",f*.30,.092,.32,.44),g*.84,-.17)
    return a.render(.47,.23,.007,5520,lo=93,hi=9000)


def spin_motor(d: float,start: bool=True) -> np.ndarray:
    x=t(d)
    if start:
        curve=(1-np.exp(-x*3.75))**1.63
        f=8+42.1*curve
        intensity=env(d,(0,0),(.092,.54),(.5,.92),(.83,1.),(d,.68))
    else:
        curve=np.exp(-x*1.28)
        f=8+42*curve
        intensity=env(d,(0,.95),(.051,.74),(.46,.62),(d,0))
    f*=1+.0019*drift(d,10)
    motor=np.zeros(n(d),np.float32)
    for h,gain in [(1,.30),(2,.64),(3,.224),(4,.31),(6,.25),(8,.13),(12,.082),(20,.028)]:
        motor+=gain*osc(f*h,R.uniform(0,3.14))
    motor+=wisp(d,7.83*f,10)*.14+wisp(d,17*f,21)*.096
    motor+=air(d,78,341)*.33+air(d,370,1680)*.17
    motor*=.89+.084*osc(f*.33)+.035*drift(d,11)
    return motor*intensity*win(d,.019,d*.32)


def power() -> np.ndarray:
    a=Scene(2.7)
    a.place(.002,impact("latch",264,.14,.62),1.42,-.12)
    a.place(.029,impact("plate",122,.26,.41),1.25)
    a.place(.048,tap_noise(.092,61,227,.019,.002),1.12,.04)
    a.place(.054,tap_noise(.14,700,4260,.021,.002),.59,-.17)
    a.place(.071,spin_motor(2.23),.72)
    a.place(.102,vent(.67,.153),.19,-.42)
    for i in range(4):
        at=.51+.176*i
        pan=-.55+.36*i
        a.place(at,impact("latch",538-i*14,.12,.61),.67,pan)
        a.place(at+.01,impact("glass",1210+i*27,.356,.40,.1),.16,pan)
        a.place(at+.006,tap_noise(.105,880,6650,.015),.18,pan)
    return a.render(.95,.39,.018,4900,lo=30,hi=12800,release=.26)


def blackout() -> np.ndarray:
    a=Scene(1.92)
    a.place(0,impact("plate",123,.21,.37),1.32,.18)
    for j in range(4):
        at=R.uniform(.004,.16)
        a.place(at,impact("latch",617,.087,.65),.61/(1+.23*j),R.uniform(-.33,.43))
        a.place(at+.001,tap_noise(.058,890,5360,.006),.41/(1+.24*j))
    a.place(.017,cut(impulses(.293,450),520,5680)*np.exp(-t(.293)*14),.90)
    a.place(.016,spin_motor(1.48,False),.73)
    a.place(.193,vent(.98,.043),.13,-.44)
    return a.render(.72,.27,.021,3450,lo=31,hi=10800,release=.21)


def whistle() -> np.ndarray:
    """An original multi-chime steam whistle and two distant valley reflections."""
    a=Scene(5.66)
    length=2.73
    time=t(length)
    pressure=env(length,(0,0),(.049,.05),(.158,.73),(.33,.94),(.81,.91),
                 (1.14,.96),(1.44,.88),(1.96,.99),(2.10,.92),(2.22,.73),(2.40,.17),(2.64,0))
    valve=pressure+.0038*drift(length,36)
    # The longest chamber speaks last. A small tuning offset between
    # bowls and delayed attacks keep the chord from behaving like an organ.
    airspeed=1-.085*(1-valve)**1.92+.0030*drift(length,1.8)+.0012*drift(length,26)
    airspeed*=1-.036*np.maximum(0,time-1.97)**.84
    pipes=np.zeros(n(length),np.float32)
    for j,(f,level,late) in enumerate(((183.7,.78,.065),(221.9,.94,.034),
                                      (275.6,.63,.011),(327.7,.42,.0),(371.2,.36,.021))):
        s=f*airspeed*(1+.0028*drift(length,12.7+j)+.0011*drift(length,63))
        phase=TAU*np.cumsum(s)/SR
        # Chime whistles are close to stopped pipes; odd partials dominate.
        p=np.sin(phase)+.23*np.sin(phase*2+.82)+.27*np.sin(3*phase+.41)+.113*np.sin(5*phase+1.44)
        p+=.03*np.sin(7*phase)+.021*np.sin(9*phase+1.11)
        p+=.39*wisp(length,s,7.)+.16*wisp(length,s*3,16.)
        p*=.93+.052*drift(length,17.6)+.028*drift(length,56)
        p*=env(length,(late+.017,0),(late+.14,.77),(late+.39,1.),(2.09+.65*late,.96),
               (2.31+late,.052),(2.59+late,0))
        pipes+=p*level
    voice=np.tanh(pipes*.64)*pressure
    voice+=.081*air(length,620,3250)*pressure+.070*air(length,126,544)*pressure
    a.place(0,vent(.38,.103),.19,.09)
    a.place(.016,voice,.88,-.07)
    a.place(2.24,vent(.75,.046),.075,-.22)
    a.place(.327,cut(voice,85,1470),.19,.71)
    a.place(.622,cut(voice,152,984),.126,-.75)
    return a.render(3.02,.49,.085,2310,lo=82,hi=8250,release=.44)


def alert() -> np.ndarray:
    a=Scene(1.56)
    # The field telephone has a cam-driven clapper and two cast steel gongs.
    # Resonance outlasts the contact between oscillations.
    for i,at in enumerate((0,.064,.123,.180,.242,.306,.626,.697,.754,.814,.881,.948)):
        f=784 if i%2==0 else 661.5
        g=.64 if i%2==0 else .46
        if i>=6: g*=.81
        pan=.13 if i%2==0 else -.13
        a.place(at,impact("steel",f,.52,.72,.19,.002,.003,.00058),g,pan)
        a.place(at+.003,impact("plate",f*1.34,.34,.74,.24,.003,.001,.00043),g*.45,pan)
        a.place(at+.007,impact("latch",264,.082,.49),g*.51,-pan)
    return a.render(.46,.32,.012,3500,lo=126,hi=6780)


def radio() -> np.ndarray:
    """Tube radio tuning, static pops, carrier and squelch. No speech."""
    a=Scene(1.582)
    a.place(0,impact("wood",226,.12,.28),1.02)
    a.place(.005,impact("steel",604,.11,.55),.51)
    d=1.37
    noise=.59*air(d,429,2770)+.18*air(d,570,3910)+.17*air(d,162,712)
    noise+=.37*unit(cut(impulses(d,1480),506,3800))
    noise*=.81+.22*drift(d,36)
    vol=env(d,(0,0),(.025,1),(.23,.83),(.39,.18),(.48,.42),(.58,.12),(.74,.75),
            (.91,.56),(1.04,.09),(1.25,.23),(1.28,.052),(1.304,.48),(1.35,0))
    freq=env(d,(0,2500),(.127,1738),(.371,231),(.62,1685),(.78,1837),(1.08,101),(d,129))
    freq*=1+.087*drift(d,16)
    scan=wisp(d,freq,18)*win(d,.142,.38)
    scan+=.52*osc(freq)*win(d,.18,.46)
    carrier=.12*osc(np.full(n(d),99.6))+.042*osc(np.full(n(d),199.2))
    output=cut(np.tanh(noise*vol+.13*scan+carrier),105,4230)
    a.place(.047,output*.61*win(d,.006,.025))
    for at in (.037,.308,.623,1.341):
        a.place(at,tap_noise(.059,491,3850,.006),.448)
        a.place(at+.007,impact("latch",526,.056,.32),.34)
    return a.render(.23,.14,.007,3100,lo=75,hi=6500)


def bell() -> np.ndarray:
    """Town hall bell. Two slightly dissimilar casts vibrate in sympathy."""
    a=Scene(4.605)
    for at,g in ((0,.90),(.973,.69)):
        for offset,pan,ratio,level in ((0,-.15,1,.92),(.005,.25,.9973,.46)):
            a.place(at+offset,impact("bell",364.8*ratio,3.36,.42,.105,.002,.00053,.002),g*level,pan)
        d=2.89
        clock=t(d)
        clapper=np.zeros(n(d),np.float32)
        for f,amplitude,ring in ((721,.35,2.93),(741,.21,1.92),(1016,.214,1.84),
                                  (1201,.31,1.41),(1685,.23,1.08),(2081,.16,.69),
                                  (2478,.13,.51),(3239,.09,.44),(4167,.058,.31)):
            clapper+=np.exp(-clock*(6.908/ring))*np.sin(TAU*f*clock)*amplitude
        a.place(at+.001,clapper*win(d,.0014,.24),g*.92,.05)
        a.place(at,impact("wood",147,.26,.20,.19),g*.61)
        a.place(at+.021,tap_noise(.183,88,1018,.022,.002),g*.13)
        a.place(at+.206,impact("latch",259,.21,.18,.24),g*.064,.23)
    return a.render(2.04,.46,.046,3120,lo=78,hi=7800,release=.352)


def paper() -> np.ndarray:
    a=Scene(.603)
    a.place(0,paper_swish(.147,.75),.43,.23)
    a.place(.059,impact("wood",194,.082,.17,.15),.18,.07)
    a.pan(.087,paper_swish(.327,.82),.52,np.linspace(.35,-.35,n(.327)))
    a.place(.329,tap_noise(.117,230,1450,.029,.002),.37,-.13)
    a.place(.336,impact("wood",176,.132,.22,.25),.48,-.27)
    a.place(.363,paper_swish(.137,.35),.20,-.26)
    return a.render(.26,.108,.005,4730,lo=108,hi=11020)


def save() -> np.ndarray:
    a=Scene(.566)
    a.place(0,impact("wood",186,.124,.33),.90,.07)
    a.place(.006,impact("latch",458,.084,.51),.71)
    a.place(.022,paper_swish(.273,.5),.179,.18)
    for i in range(8):
        loc=i/8
        at=.057+.222*(loc**1.36)
        a.place(at,impact("steel",732+R.uniform(-31,32),.057,.43,.32),.232*(-loc*.37+1),loc*.47-.24)
        a.place(at+.002,impact("plate",356,.047,.41,.31),.21)
    a.place(.284,impact("wood",260,.136,.32),.83)
    a.place(.301,impact("glass",1231,.207,.32,.17),.19)
    return desk(a)


def law() -> np.ndarray:
    """Stamp on the hard surface of a ledger, followed by lifting the seal."""
    a=Scene(.652)
    a.place(0,paper_swish(.098,.31),.14,-.16)
    a.place(.072,air(.09,151,985)*win(.09,.082,.003),.15)
    for at,kind,f,ring,amp in ((.149,"wood",111,.274,1.73),(.153,"wood",174,.169,.87),
                               (.166,"plate",261,.136,.31),(.183,"latch",504,.119,.19)):
        a.place(at,impact(kind,f,ring,.25,.32,.12),amp)
    a.place(.148,tap_noise(.104,107,1740,.014,.00084),1.10)
    a.place(.159,tap_noise(.174,63,170,.031,.003),.68)
    a.place(.352,paper_swish(.136,.78),.14,.23)
    a.place(.371,impact("wood",217,.081,.27,.42),.344)
    return a.render(.43,.24,.012,3410,lo=47,hi=9540,release=.074)


def brakes() -> np.ndarray:
    a=Scene(3.68)
    d=2.68
    speed=env(d,(0,.87),(.55,.77),(1.55,.34),(2.3,.045),(d,0))
    pressure=env(d,(0,0),(.20,.51),(.68,.74),(1.63,1.),(2.31,.57),(2.6,0))
    a.place(0,(air(d,43,154)*.63+air(d,151,1050)*.43)*speed*win(d,.103,.22),.94)
    a.place(.115,vent(2.29,.092),.47,.37)
    for pitch,pan,vol in ((577,-.38,.15),(824,-.1,.10),(1234,.30,.082),(1883,.39,.051),(2500,-.28,.042)):
        f=pitch*(.82+.19*speed+.017*drift(d,5.4)+.007*drift(d,14.7))
        squeal=wisp(d,f,11+.003*pitch)+.57*osc(f)
        squeal*=pressure*(.33+.59*pos_drift(d,6.7))
        a.place(.021,squeal,vol,pan)
    for at,amp in ((.072,.34),(.341,.31),(.721,.40),(1.049,.32),(1.77,.28)):
        wheel(a,at,amp,R.uniform(-.33,.41))
    a.place(2.415,impact("plate",94,.36,.29,.36,.12),1.48)
    a.place(2.429,tap_noise(.234,47,326,.048,.012),1.04)
    clink(a,2.494,-.31,.81,333)
    clink(a,2.716,.46,.47,319)
    a.place(2.53,vent(.73,.078),.21,.31)
    return a.render(1.38,.29,.041,2420,lo=38,hi=9000,release=.27)


def bridge() -> np.ndarray:
    a=Scene(3.97)
    d=2.974
    shape=win(d,.57,.87)
    a.pan(0,(air(d,42,109)*.84+air(d,132,550)*.38)*shape,.63,np.linspace(-.48,.47,n(d)))
    a.place(.062,wisp(d,137+6*drift(d,1.9),7)*shape,.34)
    for j in range(12):
        at=.037+.212*j+.008*R.normal()
        pan=-.64+j*.121
        amp=1-(j-5.5)**2/61.
        wheel(a,at,.74*amp,pan)
        a.place(at+.001,impact("steel",73+R.uniform(-2,2),.58,.36,.25,.033),1.24*amp,pan)
        a.place(at+.107,impact("plate",158,.31,.37,.18),.67*amp,-pan)
    return a.render(1.07,.58,.046,3610,lo=34,hi=7980,release=.25)


def ice() -> np.ndarray:
    a=Scene(3.339)
    a.place(0,friction(.472,390,(1.,1.89,3.23),.72,.83)*win(.472,.34,.04),.14,-.31)
    for at,base,amp,pan in [(.167,438,.38,-.55),(.245,255,.24,-.46),(.536,171,.93,-.21),
                            (.597,132,.78,.24),(.718,304,.51,.61),(.982,174,.42,.71),
                            (1.632,201,.49,-.52),(1.742,181,.32,-.36)]:
        a.place(at,tap_noise(.108,660,6280,.009,.0002),amp,pan)
        a.place(at+.004,tap_noise(.34,53,264,.049,.001),1.21*amp,pan)
        # Flexural waves: highest frequencies arrive first, then long waves.
        dt=R.uniform(.36,.74)
        u=t(dt)
        for j in range(3):
            f=(base*.41+base*(2.2+.77*j)/(u*19+1)**.87)*(1+R.uniform(-.09,.08))
            w=win(dt,.009,dt*.45)*np.exp(-u*(3.7+j*.92))
            a.place(at+.019+j*.013,(.65*osc(f)+.41*wisp(dt,f,18))*w,.49*amp/(1+j*.4),pan)
        for _ in range(5):
            a.place(at+R.uniform(.004,.22),impact('glass',R.uniform(662,1840),.119,.38,.17),
                    amp*.103,pan+R.uniform(-.15,.15))
    return a.render(1.41,.48,.058,2160,lo=37,hi=9610,release=.259)


def coal() -> np.ndarray:
    a=Scene(3.352)
    clink(a,.001,.23,1.18,312)
    a.place(.057,friction(.192,260,(1,2.12,4.47),1.1,.49),.282,.13)
    a.place(.217,impact("plate",117,.48,.35),1.36,.07)
    d=2.19
    intensity=env(d,(0,0),(.14,.60),(.39,.94),(.83,1.),(1.47,.52),(1.91,.16),(d,0))
    a.place(.24,(air(d,63,385)*.54+air(d,457,2350)*.31)*intensity,.57)
    for pan in (-.41,.44):
        rubble=unit(cut(impulses(d,4100),171,4030))
        a.place(.24,rubble*intensity,.145,pan)
    for _ in range(279):
        offset=R.uniform(0.,d)
        at=.235+offset
        amp=.049+R.uniform(.05,.43)*intensity[min(n(offset),len(intensity)-1)]
        pan=R.uniform(-.71,.72)
        freq=R.uniform(107.,718.)
        a.place(at,impact("wood",freq,R.uniform(.036,.103),.48,.41),amp,pan)
        if R.random()<.14:
            a.place(at+.006,impact("plate",184,.212,.44,.28),amp*.52,-pan)
    clink(a,2.52,-.21,.89,339)
    a.place(2.602,impact("plate",98,.44,.33),1.43)
    return a.render(.99,.22,.021,3680,lo=40,hi=8900,release=.17)


def telegraph() -> np.ndarray:
    """Sounder and paper tape mechanism. Coded metal strokes without a tone."""
    a=Scene(1.323)
    for at,length in ((0,.09),(.16,.048),(.259,.048),(.441,.135),(.661,.063),(.766,.06),(.893,.15)):
        a.place(at,impact("steel",751,.093,.57,.30),.54,.087)
        a.place(at+.004,impact("wood",209,.093,.31),.74)
        a.place(at+length,impact("latch",445,.078,.47,.43),.71,-.065)
        a.place(at+length+.006,impact("plate",316,.072,.35),.42)
    a.place(.015,friction(1.036,298,(1.,2.14),2,.47),.039)
    a.place(.937,paper_swish(.282,.37),.119,.23)
    return a.render(.31,.172,.004,3590,lo=70,hi=10710)


def steam() -> np.ndarray:
    a=Scene(2.703)
    clink(a,0,.21,.76,474)
    a.place(.035,impact("plate",147,.29,.34),1.05,.18)
    a.place(.068,vent(1.91,.055),.47,-.08)
    a.place(.092,vent(1.43,.13),.24,.53)
    a.place(.115,vent(1.73,.152),.27,-.54)
    a.place(.099,tap_noise(1.82,112,429,.44,.083),.54,.24)
    a.place(1.89,impact('steel',460,.222,.48),.39,.22)
    a.place(1.932,impact('plate',189,.28,.33),.48,-.013)
    return a.render(.95,.28,.018,3460,lo=44,hi=10490,release=.14)
