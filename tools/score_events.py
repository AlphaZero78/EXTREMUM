"""Short, non-looping cues for four moments in the campaign."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings


def light():
    # The needle moves, the first bank of lamps comes on, then the far platform.
    s=Score("light",5,[(0,91),(1,103),(2,97),(4,76)],6803,hall=1.18,tail=1.72,lufs=-19.10)
    s.n("glock",0,"D6",3.6,.28)
    s.n("piano",.02,"D4",4,.59)
    s.n("cello",.08,"D3",3.85,.47,shape="rise",attack=.46)
    s.n("viola",.54,"A3",3.34,.41,shape="rise",attack=.38)
    run(s,"harp",1.5,"A3 D4 E4 A4 D5",.45,(.36,.59),d=2.83)
    swell(s,"trem",1.06,2.82,"A4",.34)
    s.line("horn",1,"D4:1.5 A4:.5 E4:1 F#4:1 | B3:1.5 G3:.5 D4:1 E4:1 | D4:3.2 _:.8",
        [.78,.73,.71],pan=-.12,wet=1.14)
    s.line("violin",1,"D5:1.5 A5:.5 E5:1 F#5:1 | G5:1 B4:1 E5:1 C#5:1 | D5:3.54 _:.46",
        [.69,.68,.59],pan=-.40)
    for t,r in ((4,"D2 A2 F#3"),(8,"G1 D3 B3"),(10,"A1 E3 G3"),(12,"D2 A2 F#3")):
        lo,m,hi=chord(r)
        d=2 if t in (8,10) else 4 if t==4 else 6.5
        s.n("bass",t,lo,d,.72,shape="fall" if t==12 else "ten")
        s.n("cello",t,m,d,.60,shape="fall" if t==12 else "ten")
        s.n("viola",t,hi,d,.54,shape="fall" if t==12 else "ten")
        rolled(s,t,[m+12,hi+12],.49,.12,d=3.55)
    boom(s,4,.50,pitch=-1.39)
    silver(s,4,.33)
    timp(s,4,"D3",.55)
    s.n("glock",5.53,"A5",3.24,.24)
    s.n("glock",7.06,"F#6",2.98,.23)
    s.n("glock",12.12,"D6",4.23,.30)
    rolled(s,12.16,chord("D3 A3 E4 F#4 A4"),.53,.11,k="piano",d=5.01)
    s.n("harp",14.12,"D5",4.01,.32,wet=1.35)
    return s


def farewell():
    # A line of the station call passes to the upper strings; the cello stays behind.
    s=Score("farewell",9,[(0,52),(2,62),(4,68),(6,64),(8,49)],237,meter=4,
        hall=1.26,tail=2.3,lufs=-19.65)
    c=voicings(s,"""
    D2 A2 F3 E4 | Bb1 F2 A3 D4 | G1 D3 Bb3 F4 | A1 E3 G3 C#4
    D2 A2 F3 A3 | C2 G2 E3 D4 | Bb1 F2 A3 D4 | A1 E3 G3 C#4
    D2 A2 D3 E4
    """)
    s.n("horn",0,"A3",5.99,.38,shape="arch",attack=.31,wet=1.45)
    s.n("flute",.54,"E5",4.58,.34,shape="arch",attack=.47,wet=1.31)
    s.n("viola",.33,"A3",6.21,.34,shape="rise",attack=.51)
    s.n("piano",.01,"D3",3.99,.53)
    s.n("piano",1.53,"A3",4.77,.44)
    s.n("piano",2.05,"E3",3.69,.42)
    s.n("piano",3.12,"F3",2.75,.50)
    s.line("cello",1,"D3:1.5 A3:.5 E3:1 F3:1 | G3:1 D4:1 Bb3:1 G3:1 | E3:2 A3:1.54 _:.46",
        [.69,.73,.62],leg=1.012,color=-.14,pan=.31)
    bed(s,c,1,9,[(1,.42),(2,.50),(4,.58),(6,.52),(7,.47),(9,.20)],
        [("bass",0,.79),("cello",1,.47),("viola",2,.63)],attack=.33,shape="arch")
    s.line("solo",4,"D4:1.5 A4:.5 E4:1 F4:1 | G4:1 E4:1 C5:1.5 G4:.5 | F4:1 D4:1 Bb3:1 F4:1 | E4:1.5 D4:.5 C#4:1 E4:1 | D4:3.48 _:.52",
        [.73,.70,.68,.56,.52],color=-.27,leg=1.018,attack=.12,pan=-.18)
    s.line("horn",4,"A3:1.5 F3:.5 D3:2 | E3:1 C4:1 G3:1 E3:1 | F3:2 D3:2 | A2:3.16 _:.84",
        [.45,.46,.44,.39],shape="arch",pan=-.35,color=-.18)
    for b in range(4,9):
        r=c[b];t=4*b
        rolled(s,t,[r[1],r[2],r[3]],.38,.1,k="piano",d=3.48)
        if b<8:
            s.n("harp",t+2.67,r[1]+24,2.2,.32)
    s.n("flute",30.17,"A4",4.10,.32,shape="arch",wet=1.4)
    s.n("glock",32.10,"D6",3.,.17,wet=1.5)
    return s


def treaty():
    # The ninth vote. The clarinet motif has found a cadence.
    s=Score("treaty",7,[(0,73),(2,88),(4,82),(6,67)],171,hall=1.08,tail=1.84,lufs=-19.4)
    c=voicings(s,"""
    B1 F#2 D3 A3 | A1 E3 C#4 E4 | G1 D3 B3 D4 | D2 A2 F#3 E4
    E2 B2 G3 D4 | A1 E3 G3 C#4 | D2 A2 F#3 E4
    """)
    s.n("pizz",0,"F#3",1.88,.53)
    s.n("snap",1.48,"D5",1.29,.44)
    s.n("pizz",2,"B2",1.72,.48)
    s.line("reed",0,"B3:1.5 F#4:.5 D4:1 C#4:.5 B3:.5 | C#4:1 E4:1.5 A3:1.5 | D4:1 E4:.5 D4:.5 B3:1 G3:1 | A3:1 D4:1 F#4:1.56 _:.44",
        [.67,.64,.71,.65],pan=-.13,leg=.99)
    s.line("bassoon",1,"A2:1.5 E3:.5 A3:2 | G3:1 B2:1 D3:2 | F#3:2 A3:1.38 _:.62",
        [.57,.58,.63],pan=.24)
    bed(s,c,1,7,[(1,.46),(3,.55),(4,.65),(5,.74),(6,.68),(7,.41)],
        [("bass",0,.87),("cello",1,.72),("viola",2,.64)],shape="arch",attack=.21)
    s.line("horn",3,"A3:1 D4:1 F#3:2 | G3:1 B3:1 D4:1 B3:1 | A3:1 C#4:1 E4:1 A3:1 | D4:3.36 _:.64",
        [.61,.66,.70,.64],pan=-.23)
    s.line("violin",3,"D4:1 F#4:1 D5:2 | E5:1 D5:1 B4:1 G4:1 | A4:1 E5:1 G5:1 E5:1 | F#5:3.43 _:.57",
        [.58,.64,.70,.58],pan=-.39,leg=1.012)
    for b in (3,4,5,6):
        t=b*4;r=c[b]
        rolled(s,t,[r[1]+12,r[2]+12,r[3]+12],.48,.11,d=2.97)
        s.n("piano",t,r[1],3.26,.51)
    rumble(s,20,"A2",.49,3.81)
    timp(s,24,"D3",.58,d=2.85)
    silver(s,24,.36)
    s.n("glock",24.11,"D6",3.16,.23)
    return s


def lost():
    # The clocks have stopped. The fourth note of the call never arrives.
    s=Score("lost",14,[(0,45),(2,51),(5,55),(8,58),(10,51),(13,40)],1903,
        hall=1.30,tail=3.11,lufs=-19.88)
    c=voicings(s,"""
    D2 A2 E3 A3 | D2 A2 Eb3 A3 | Bb1 F2 D3 A3 | A1 E3 G3 C#4
    D2 A2 F3 E4 | C2 G2 E3 D4 | Bb1 F2 A3 D4 | A1 E3 G3 C#4
    G1 D3 Bb3 E4 | F1 C3 A3 E4 | Eb2 Bb2 G3 D4 | A1 E3 G3 C#4
    D2 A2 D3 A3 | D2 A2 D3 E4
    """)
    boom(s,.01,.49,pitch=-4.41)
    gong(s,.23,.31)
    s.n("bass",.04,"D2",7.49,.53,shape="fall",attack=.22)
    s.n("violin",.07,"A4",7.63,.39,shape="fall",attack=.38,wet=1.53)
    s.n("piano",.12,"D4",4.02,.52,wet=1.48)
    s.n("piano",1.92,"A4",3.17,.44,wet=1.48)
    s.n("piano",2.68,"E4",4.79,.41,wet=1.48)
    s.n("cello",4.08,"Eb3",3.79,.41,shape="arch",attack=.48)
    s.n("pipes",4.51,"A3",6.12,.22,shape="arch",attack=.83)
    bed(s,c,2,12,[(2,.41),(4,.52),(6,.46),(8,.54),(9,.51),(11,.42),(12,.30)],
        [("bass",0,.96),("cello",1,.62),("viola",2,.58)],shape="arch",attack=.45)
    s.line("cello",2,"A3:1 D3:1 F3:2 | E3:1.5 C#3:.5 A2:1.47 _:.53 | D3:1.5 A3:.5 E3:2 | C3:1 G3:1 E3:2",
        [.58,.59,.67,.57],pan=.35,leg=1.011,color=-.18)
    s.line("horn",5,"_:2 E3:2 | F3:1 D3:1 Bb2:2 | C#3:1 E3:1 G3:1.41 _:.59 | D3:2 Bb2:1 G2:1 | A2:3.13 _:.87",
        [.37,.46,.49,.46,.38],pan=-.22,wet=1.31,shape="arch",color=-.20)
    s.line("solo",6,"F4:1 D4:1 A3:2 | C#4:1 E4:1 G4:1.48 _:.52 | F4:1 G4:1 Bb4:1 A4:1 | G4:1 F4:1 E4:2 | Eb4:1.5 D4:.5 Bb3:2 | A3:3 _:1",
        [.52,.49,.65,.61,.51,.44],attack=.15,leg=1.01,pan=-.14,color=-.27)
    s.n("violin",34.11,"D5",5.65,.28,shape="arch",attack=.70,wet=1.53)
    s.n("trem",40.01,"Bb4",3.42,.22,shape="arch",attack=.72)
    s.n("piano",40.02,"Eb3",4.21,.49,wet=1.46)
    s.n("piano",44.12,"A2",4.10,.45,wet=1.51)
    s.n("bass",48.07,"D2",5.66,.35,shape="arch",attack=.66)
    s.n("cello",48.19,"A2",5.87,.28,shape="arch",attack=.65)
    for t,p,v in ((48.24,"D4",.49),(50.05,"A4",.39),(50.94,"E4",.42),(53.14,"D3",.26)):
        s.n("piano",t,p,2.85,v,wet=1.68,color=-.23)
    return s


if __name__=="__main__":
    for cue in (light,farewell,treaty,lost):
        write_score(cue())
