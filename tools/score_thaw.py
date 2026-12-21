"""Reunion. End credits and the first spring after the mountain pass reopens."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings
from score_station import CALL


WARM="""D4:1.5 A4:.5 E4:1 F#4:1 | C#4:2.5 D4:.5 E4:1 |
        G4:2 F#4:1 E4:.5 D4:.5 | C#4:2 A3:1.38 _:.62 |
        D4:1.5 A4:.5 B4:1 A4:1 | G4:1.5 F#4:.5 E4:1 D4:1 |
        F#4:2 E4:.75 D4:.75 C#4:.5 | D4:3.2 _:.8"""


def thaw():
    # 08 • 那列车把夏天带回来
    s=Score("thaw",54,[(0,53),(3.5,56),(4,59),(8,62),(12,66),(16,65),
        (19,69),(20,73),(24,74),(27,71),(28,61),(31.8,56),(32,66),(36,74),
        (40,76),(43,71),(46,65),(47.83,49),(48,54),(51,48),(53,42)],
        2529,hall=1.15,tail=2.84,lufs=-19.08)
    c=voicings(s,"""
    D2 A2 D3 E4 | D2 A2 F3 E4 | D2 Bb2 G3 D4 | A1 E3 G3 C#4
    D2 A2 F3 E4 | Bb1 F2 A3 D4 | G1 D3 Bb3 F4 | A1 E3 G3 C#4
    Bb1 F2 D3 A3 | C2 G2 E3 D4 | A1 E3 G3 C#4 | D2 A2 D3 E4
    D2 A2 F#3 E4 | A1 E3 A3 C#4 | G1 D3 B3 F#4 | A1 E3 G3 C#4
    B1 F#2 D3 A3 | G1 D3 B3 E4 | A1 E3 G3 C#4 | D2 A2 F#3 E4
    G1 D3 B3 F#4 | A1 E3 A3 E4 | D2 A2 F#3 C#4 | B1 F#2 D3 A3
    E2 B2 G3 D4 | F#2 A2 D3 C#4 | G1 D3 B3 E4 | A1 E3 G3 C#4
    B1 F#2 D3 A3 | A1 E3 C#4 G4 | G1 D3 B3 D4 | D2 A2 F#3 E4
    G1 D3 B3 D4 | A1 E3 C#4 E4 | B1 F#2 D3 A3 | B1 F#2 D3 A3
    E2 B2 G3 D4 | F#2 A2 D3 E4 | G1 D3 B3 E4 | A1 E3 G3 C#4
    D2 A2 F#3 E4 | A1 E3 A3 C#4 | G1 D3 B3 F#4 | A1 E3 G3 C#4
    B1 F#2 D3 A3 | G1 D3 B3 E4 | A1 E3 G3 C#4 | D2 A2 F#3 E4
    G1 D3 B3 D4 | A1 E3 C#4 E4 | D2 A2 F#3 E4 | D2 A2 B3 D4
    D2 A2 F#3 E4 | D2 A2 D3 A3
    """)
    # After the last note of The Pole, a quiet piano descends the same steps.
    s.n("cello",.05,"D3",10,.39,attack=.81,shape="arch",pan=.09)
    s.n("viola",.72,"A3",6.69,.29,attack=.84,shape="arch",pan=.01)
    s.n("violin",4.15,"E5",7.16,.20,attack=1.18,shape="arch",wet=1.48)
    for t,p,v in ((0,"E4",.51),(1.5,"D4",.48),(3,"A3",.43),(4,"F3",.42),
                  (6.5,"A3",.35),(8,"Bb3",.41),(9.1,"D4",.38),(11.55,"E4",.35),
                  (12.2,"C#4",.45),(14.5,"A3",.32)):
        s.n("piano",t,p,3.14,v,color=-.24,wet=1.26)
    s.n("glock",3.08,"A5",3.6,.18,wet=1.52)
    s.n("glock",11.64,"E6",3.6,.16,wet=1.52)
    s.n("bassoon",8.03,"G3",3.77,.29,shape="arch",attack=.49)
    s.n("bassoon",12.12,"E3",3.51,.37,shape="arch",attack=.45)
    s.n("bass",12.25,"A1",3.87,.35,shape="rise",attack=.72)

    # The empty chair. First statement just as it was twenty years ago.
    bed(s,c,4,12,[(4,.44),(8,.49),(10,.53),(12,.40)],
        [("bass",0,.80),("cello",1,.78),("viola",2,.69)],attack=.34,shape="arch")
    s.line("solo",4,CALL,[.69,.61,.68,.59],pan=-.09,leg=1.014,attack=.124,color=-.26,gain=.49)
    s.line("cello",8,"D3:1.5 A3:.5 C4:1 A3:1 | G3:1.5 F3:.5 E3:1 D3:1 | F3:1.5 E3:1 D3:.88 C#3:.62 | D3:3.2 _:.8",
        [.66,.63,.65,.54],pan=.38,leg=1.012,color=-.20)
    s.line("solo",8,"F4:2 A4:2 | G4:1 E4:1 C4:2 | C#4:2 E4:2 | E4:3.54 _:.46",
        [.39,.49,.45,.37],pan=-.24,shape="arch",attack=.29,color=-.31)
    for b in (4,6,8,10):
        r=c[b];t=4*b
        rolled(s,t,[r[1],r[2],r[3]],.41,.079,k="piano",d=3.86)
        s.n("harp",t+3.36,r[1]+24,3.12,.35)
    s.n("violin",42.59,"A4",5.36,.28,shape="rise",attack=.72)
    run(s,"harp",46.3,"A3 D4 E4 A4",.36,(.25,.39),d=2.54)
    
    # The light changes from F natural to F sharp, one voice at a time.
    bed(s,c,12,20,[(12,.54),(14,.51),(16,.63),(19.65,.54)],
        [("bass",0,.80),("cello",1,.72),("viola",2,.68),("violin",3,.49)],attack=.25)
    s.line("reed",12,WARM,[.69,.62,.68,.61,.72,.67,.67,.58],pan=-.11,leg=.982,attack=.085)
    s.line("flute",12,"A4:2 F#5:2 | E5:1 C#5:1 A4:2 | B4:1 D5:1 G5:2 | E5:2.43 _:1.57",
        [.43,.47,.54,.46],shape="arch",pan=.18)
    s.line("oboe",16,"F#4:2 A4:1 B4:1 | D5:1 B4:1 G4:2 | A4:2 G4:1 E4:1 | F#4:3.21 _:.79",
        [.49,.56,.53,.49],shape="sing",pan=.22)
    for b in range(12,20):
        t=4*b;r=c[b]
        s.n("piano",t,r[0]+12,3.74,.49,color=-.21)
        s.n("harp",t+.5,r[1]+12,2.72,.44)
        s.n("harp",t+1.5,r[2]+12,2.66,.37)
        s.n("harp",t+2.5,r[3]+12,2.65,.33)
        if b in (12,16):
            s.n("glock",t+.18,r[1]+36,3.33,.23)
    silver(s,48,.20)
    s.n("pipes",74.8,chord("D3 A3"),5.11,.27,attack=1.05,shape="rise")
    swell(s,"trem",74.36,5.56,"A4",.28,pan=-.46)
    
    # A new section, rather than a louder repetition of the first.
    bed(s,c,20,28,[(20,.61),(23,.71),(25,.64),(27,.70),(28,.43)],
        [("bass",0,.91),("cello",1,.74),("viola",2,.64)],attack=.24)
    s.line("violin",20,"B4:1 D5:1 G5:1.5 F#5:.5 | E5:1 A4:1 C#5:1 E5:1 | F#5:2 E5:1 D5:1 | A4:1 B4:1 F#4:1.58 _:.42",
        [.73,.68,.77,.68],pan=-.36,gain=.43,leg=1.014)
    s.line("violin",24,"G4:1 D5:1 B4:1 E5:1 | A4:1.5 F#5:.5 E5:1 D5:1 | G5:2 F#5:1 E5:1 | D5:1.5 C#5:.5 A4:1.51 _:.49",
        [.75,.72,.81,.64],pan=-.36,gain=.40,leg=1.009)
    s.line("horn",20,"G3:1.5 B3:.5 D4:2 | A3:1 C#4:1 E4:1.45 _:.55 | D4:1 F#3:1 A3:2 | D3:1 B3:1 F#3:2",
        [.57,.59,.64,.55],color=-.20,pan=-.19,shape="arch")
    s.line("horn",24,"E3:2 G3:2 | A3:1 D4:1 F#3:2 | G3:2 B3:1 D4:1 | C#4:2.61 _:1.39",
        [.58,.60,.67,.56],pan=-.19,shape="arch")
    s.line("cello",24,"B3:2 G3:1 E3:1 | D3:1 F#3:1 A3:2 | G3:1 D4:1 B3:2 | A3:2 E3:1.56 _:.44",
        [.48,.57,.63,.59],pan=.41)
    for b in range(20,28):
        t=4*b;r=c[b]
        pulse(s,r,t,[(0,1,1),(1.5,2,.65),(2,1,.82),(3.5,1,.58)],.38,"pizz",duration=1.48)
        rolled(s,t+1.97,[r[1]+12,r[2]+12,r[3]+12],.47,.082,d=2.81)
        s.n("piano",t,r[1],3.21,.55)
        if b%2==0:
            timp(s,t,r[0],.38,d=2.63)
    # One more view of the ledger, now in a major key.
    s.line("piano",28,"F#4:.75 D4:.25 C#4:1.24 _:.26 B3:.5 _:1 | C#4:2 F#3:1 _:1 | B3:1 D4:1.5 F#4:.5 A4:1 | E4:1 F#4:2 _:1",
        [.62,.55,.58,.49],leg=1.62,wet=1.34)
    s.n("viola",112,"D3",4.13,.36,attack=.41,shape="arch")
    s.n("viola",116,"C#3",3.69,.32,attack=.42,shape="arch")
    s.n("violin",118.4,"A4",5.37,.33,attack=.67,shape="arch")
    s.n("cello",120.1,"B2",3.68,.36,shape="arch",attack=.46)
    s.n("cello",123.96,"A2",3.85,.32,shape="arch",attack=.46)
    s.line("flute",30,"_:1 D5:1 E5:2 | A4:2 F#4:1 _:1",[.39,.41],shape="arch",wet=1.29)

    # The valley rail bridge. The melody grows from a sung fourth to a ninth.
    bed(s,c,32,40,[(32,.49),(34,.56),(36,.67),(38,.76),(40,.71)],
        [("bass",0,.91),("cello",1,.68),("viola",2,.71)],attack=.26)
    s.line("solo",32,"D4:1 G4:2 F#4:1 | E4:1 A4:2 C#5:1 | B4:1 F#4:1 A4:1 B4:1 | D5:3.1 _:.9",
        [.64,.66,.69,.63],pan=-.11,color=-.21,leg=1.015)
    s.line("violin",36,"B4:1 G4:1 E5:1 D5:1 | F#5:1.5 E5:.5 D5:1 A4:1 | G4:1 D5:1 B4:1 E5:1 | C#5:2 E5:1.42 _:.58",
        [.70,.77,.78,.73],pan=-.37,leg=1.01)
    s.line("horn",34,"F#3:2 B3:2 | D4:1 A3:1 F#3:2 | G3:1 B3:1 D4:1.41 _:.59 | A3:1 F#3:1 D4:2 | G3:1.5 B3:.5 E4:1 D4:1 | E4:1 C#4:1 A3:1.5 _:.5",
        [.51,.53,.57,.62,.68,.65],pan=-.19,shape="arch")
    for b in range(32,40):
        t=b*4;r=c[b]
        s.n("piano",t,r[1],3.29,.48)
        s.n("harp",t+.5,r[1]+12,2.56,.41)
        s.n("harp",t+1.5,r[2]+12,2.12,.39)
        s.n("harp",t+2.5,r[3]+12,2.05,.35)
        if b>=36:
            s.n("pipes",t,r[1],3.92,.38,shape="rise",attack=.41)
            pulse(s,r,t,[(0,1,1),(1.5,2,.73),(2.5,1,.62),(3,2,.81)],.41)
            timp(s,t,r[0],.39,d=2.1)
    rumble(s,154,"A2",.65,5.79)
    run(s,"harp",158,"A3 E4 G4 A4 C#5 E5 F#5 A5",.25,(.28,.55),d=2.19)

    # Station call, now with the raised third in every section.
    bed(s,c,40,48,[(40,.78),(42,.83),(44,.92),(46,.84),(48,.47)],
        [("bass",0,.96),("tuba",0,.61),("cello",1,.78),("viola",2,.72),("violin",3,.53)],attack=.16)
    s.line("violin",40,WARM,[.97,.91,1.,.92,1.06,.96,.97,.82],
        oct=1,pan=-.38,leg=1.018,gain=.92)
    s.line("horn",40,WARM,[.83,.78,.89,.76,.95,.89,.91,.74],pan=-.17,leg=.988)
    s.line("trumpet",42,"B3:1 D4:1 G4:1 F#4:1 | E4:2 A3:1.45 _:.55 | B3:1 F#4:1 D5:2 | B4:1 G4:1 E4:1 D4:1 | A4:1 G4:1 E4:1 C#4:1 | D4:3.36 _:.64",
        [.55,.51,.66,.64,.67,.57],pan=.05,color=-.19)
    s.line("flute",40,"F#5:2 A5:2 | E5:1 A4:1 C#5:2 | D5:1 B4:1 G5:2 | E5:3 _:1",
        [.62,.55,.64,.59],pan=.16,wet=1.23)
    s.line("cello",44,"D4:1 F#4:1 D4:2 | B3:1 G3:1 E3:1 D3:1 | E3:2 A3:2 | F#3:1 E3:1 D3:1.73 _:.27",
        [.75,.71,.70,.63],pan=.39)
    for b in range(40,48):
        t=4*b;r=c[b]
        s.n("pipes",t,[r[1],r[2]+12],3.96,.45,shape="ten",attack=.23)
        rolled(s,t,[r[1]+12,r[2]+12,r[3]+12],.53,.09,d=3.6)
        if b<47:
            pulse(s,r,t,[(0,1,1),(.5,1,.59),(1.5,2,.81),(2,1,.90),(3,2,.74),(3.5,1,.61)],.54)
            s.n("trombone",t,r[1],3.88,.61,shape="rise",pan=.25)
        if b in (40,44,47):
            boom(s,t,.64,pitch=-2.33)
            silver(s,t,.43)
            timp(s,t,r[0],.63,d=2.7)
            s.n("glock",t+.03,r[1]+36,3.71,.29)
        if b in (41,43,45):
            timp(s,t+2,r[1],.53)
    gong(s,188.05,.28)
    # New spring. A harp in exactly the same register as the first warm year.
    s.n("bass",192,"G1",3.98,.35,attack=.52,shape="arch")
    s.n("bass",196,"A1",3.91,.33,attack=.63,shape="arch")
    s.n("cello",200,"D3",11.17,.29,attack=.57,shape="arch")
    s.n("violin",200.71,"A4",8.52,.20,attack=.84,shape="arch")
    s.line("solo",48,"G4:2 B4:1 D5:1 | E5:1 C#5:1 A4:2 | D4:2 A4:1 E4:1 | F#4:2 B3:1.22 _:.78",
        [.46,.45,.48,.34],pan=-.13,leg=1.021,attack=.14,wet=1.25,color=-.23)
    rolled(s,192,chord("G2 D3 G3 B3 D4"),.45,.105,k="piano",d=4.44)
    rolled(s,196,chord("A2 E3 G3 C#4"),.44,.102,k="piano",d=4.31)
    rolled(s,200,chord("D3 A3 E4 F#4 A4"),.49,.119,d=4.77)
    s.n("piano",203.2,"E5",3.55,.38,wet=1.55)
    s.n("piano",205.38,"F#4",2.94,.33,wet=1.28)
    rolled(s,208,chord("D2 A2 D3 A3 D4 F#4 A4"),.42,.126,k="piano",d=5.62)
    s.n("harp",211.94,"D5",3.47,.28,wet=1.41)
    return s


if __name__=="__main__":
    write_score(thaw())
