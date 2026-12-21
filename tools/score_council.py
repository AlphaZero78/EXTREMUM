"""Nine seats. Distinct phrases for the valley, the miners and the underground."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings


def council():
    # 05 • 第九张选票
    s=Score("council",60,[(0,76),(4,85),(8,88),(15,84),(16,92),(23,95),(27,92),
        (31,83),(32,71),(35,75),(40,82),(44,92),(48,96),(52,88),(55,80),(59,63)],
        491,meter=4,hall=.96,tail=2.23,lufs=-20.0)
    c=voicings(s,"""
    B1 F#2 B3 C#4 | B1 G2 B3 D4 | B1 F#2 A3 E4 | F#1 C#3 A#3 E4
    B1 F#2 D3 A3 | A1 E3 C#4 E4 | G1 D3 B3 D4 | F#1 C#3 A#3 E4
    E2 B2 G3 D4 | D2 A2 F#3 C#4 | C2 G2 E3 B3 | F#1 C#3 A#3 E4
    B1 F#2 D3 A3 | G1 D3 B3 F#4 | D2 A2 F#3 E4 | F#1 C#3 A#3 E4
    B1 F#2 D3 A3 | B1 G2 E3 B3 | D2 A2 F#3 E4 | A1 E3 C#4 G4
    G1 D3 B3 D4 | E2 B2 G3 E4 | C2 G2 E3 B3 | F#1 C#3 A#3 E4
    B1 F#2 D3 A3 | C2 G2 E3 D4 | B1 F#2 D3 C#4 | F#1 C#3 A#3 E4
    E2 B2 G3 D4 | G1 D3 B3 F#4 | F#1 C#3 E3 A#3 | B1 F#2 E3 B3
    G1 D3 B3 D4 | A1 E3 C#4 E4 | D2 A2 F#3 C#4 | B1 F#2 D3 A3
    C2 G2 E3 B3 | B1 F#2 D3 A3 | E2 B2 G3 D4 | F#1 C#3 A#3 E4
    B1 F#2 D3 C#4 | A1 E3 C#4 G4 | G1 D3 B3 F#4 | F#1 C#3 A#3 E4
    E2 B2 G3 D4 | D2 A2 F#3 C#4 | C2 G2 E3 B3 | F#1 C#3 A#3 E4
    G1 D3 B3 E4 | B1 F#2 D3 A3 | C2 G2 E3 B3 | A1 E3 C#4 G4
    E2 B2 G3 D4 | G1 D3 B3 F#4 | F#1 C#3 E3 A#3 | B1 F#2 D3 E4
    B1 F#2 B3 C#4 | B1 G2 B3 D4 | F#1 C#3 E3 A#3 | B1 F#2 B3 C#4
    """)
    motion="""B3:1.5 F#4:.5 D4:1 C#4:.5 B3:.5 | C#4:1 E4:1.5 A3:1.5 |
              D4:1 E4:.5 D4:.5 B3:1 G3:1 | A#3:2.6 _:1.4"""
    answer="""E4:1.5 G4:.5 F#4:1 D4:1 | A3:1 D4:1 F#4:1 E4:.5 D4:.5 |
              E4:1.5 G3:.5 C4:1 B3:1 | A#3:2 F#3:1.3 _:.7"""
    # A room just before the hearing. Muted strings and notes on opposite sides.
    s.n("bass",0,"B1",10.85,.42,attack=.57,shape="arch")
    s.n("cello",.48,"F#2",5.84,.34,attack=.45,shape="arch")
    s.n("viola",1.66,"C#4",5.43,.30,attack=.52,shape="arch",pan=.23)
    s.n("violin",4.22,"D4",5.95,.28,attack=.46,shape="arch",pan=-.37)
    s.line("bassoon",2,"_:1 B2:1 D3:1 F#3:1 | C#3:1 E3:2.5 _:.5",[.55,.52],pan=.28)
    s.n("reed",11.68,"A#3",3.84,.48,shape="arch",pan=-.22)
    for b in range(4):
        t=b*4;r=c[b]
        s.n("pizz",t,r[1],1.53,.59)
        s.n("snap",t+1.5,r[3]+12,1.1,.38)
        s.n("pizz",t+2.52,r[2],1.32,.42)
        if b in (0,2):
            s.n("piano",t-.02,"B2",2.36,.52)
            s.n("piano",t+1.94,"F#3",2.1,.33)
    # Four seats exchange one clause.
    bed(s,c,4,16,[(4,.44),(7,.36),(9,.48),(12,.46),(15.7,.52)],
        [("bass",0,.93),("viola",2,.64)],shape="ten",attack=.22)
    s.line("reed",4,motion,[.69,.61,.68,.58],pan=-.22,gain=.45,leg=.964)
    s.line("bassoon",8,answer,[.72,.66,.72,.63],oct=-1,pan=.20,wet=.98)
    s.line("reed",8,"_:2 B3:2 | F#4:2.21 _:.79 D4:1 | C4:2 E4:1 G4:1 | F#4:2.4 _:1.6",
        [.43,.51,.49,.49],shape="arch",pan=-.20)
    s.line("oboe",12,"F#4:1.5 E4:.5 D4:1 B4:1 | A4:1 G4:1 D4:2 | A4:1.5 F#4:.5 D4:1 E4:1 | C#4:1 F#4:2.19 _:.81",
        [.59,.55,.62,.56],pan=.07)
    s.line("cello",12,"D3:1 B2:1 F#3:2 | G3:1 F#3:1 E3:1 D3:1 | F#3:2 A3:2 | A#3:1 C#3:2 _:1",
        [.46,.52,.46,.53],pan=.33,shape="arch")
    for b in range(4,16):
        t=b*4;r=c[b]
        pulse(s,r,t,[(0,1,1),(1.5,2,.8),(2,1,.87),(3.5,1,.65)],.49,"pizz",duration=1.12)
        if b%2==0:
            s.n("snap",t+.51,r[2]+12,.94,.42)
            s.n("snap",t+2.94,r[3]+12,1.0,.39)
        if b>8:
            s.n("piano",t,r[1],3.12,.38,pan=.04)
    # A larger delegation arrives. The clarinet phrase is distributed across desks.
    bed(s,c,16,24,[(16,.53),(18,.50),(21,.62),(24,.54)],
        [("bass",0,.86),("cello",1,.57),("viola",2,.56)],attack=.28)
    s.line("reed",16,"F#4:2 B3:1 C#4:1 | D4:1 E4:1 G4:1.57 _:.43 | A4:1 F#4:.5 E4:.5 D4:2 | C#4:2 A3:1.39 _:.61",
        [.63,.61,.71,.57],pan=-.18)
    s.line("bassoon",18,"D3:1 E3:1 F#3:2 | E3:1 C#3:1 A2:2 | B2:1 D3:2 G3:1 | E3:2.63 _:1.37",
        [.48,.51,.59,.61],pan=.17)
    s.line("violin",20,"D4:1.5 E4:.5 G4:1 B4:1 | A4:1 G4:1 E4:1.44 _:.56 | G4:1.5 C5:.5 B4:1 G4:1 | A#4:2 F#4:1.2 _:.8",
        [.58,.52,.63,.57],leg=1.019,attack=.12,pan=-.45)
    for b in range(16,24):
        r=c[b];t=b*4
        pulse(s,r,t,[(0,1,1),(.75,1,.55),(1.5,2,.8),(2,1,.87),(3,1,.62),(3.5,2,.66)],
            .44,"pizz",duration=.87)
        pulse(s,r,t,[(.5,2,.8),(1.5,3,.82),(2.5,2,.67)],.46,"snap",duration=1.,shift=12)
        if b in (16,18,20,22):
            rolled(s,t,[r[0]+12,r[1],r[2]],.46,.056,k="piano")
    # Repeat the question too fast to answer it.
    bed(s,c,24,32,[(24,.60),(26,.51),(28,.68),(30,.59),(31.75,.31)],
        [("bass",0,.96),("viola",2,.76),("violin",3,.49)],attack=.18)
    s.line("cello",24,"B3:1.5 F#4:.5 D4:1 C#4:.5 B3:.5 | C4:1 E4:1.5 G3:1.5 | F#3:1 A3:1 D4:2 | C#4:2.2 _:1.8",
        [.64,.67,.62,.58],pan=.32,leg=.978,attack=.103)
    s.line("horn",28,"E3:1 B3:1 D4:1 B3:1 | G3:1.5 D4:.5 B3:1 G3:1 | F#3:2 A#3:2 | B3:2.12 _:1.88",
        [.64,.67,.69,.50],pan=-.26,color=-.09)
    s.line("reed",28,"B4:2 G4:1 E4:1 | D4:1 E4:1 F#4:1 B3:1 | C#4:1 E4:1 F#4:2 | E4:1.19 _:2.81",
        [.60,.62,.57,.45],pan=.12)
    for b in range(24,31):
        t=b*4;r=c[b]
        pulse(s,r,t,[(0,1,1),(1,2,.70),(1.5,1,.61),(2,1,.90),(3,2,.74)],.39,duration=.58)
        s.n("piano",t,r[1],2.94,.49)
        s.n("snap",t+2.52,r[2]+12,1.09,.44)
        if b in (24,28,30):
            timp(s,t,r[0],.39,d=1.44)
    s.n("trem",116.45,"F#4",7.01,.31,attack=.78,shape="arch")
    s.n("piano",124,"B2",2.77,.43)

    # A visitor lays down a household register. Briefly field the solo violin.
    bed(s,c,32,40,[(32,.35),(34,.44),(37,.40),(39.7,.52)],
        [("cello",1,.77),("viola",2,.61)],attack=.39,shape="arch")
    s.line("solo",32,"_:1 D4:1 B4:1 A4:1 | E4:1 C#5:1 B4:1 A4:1 | F#4:2.12 _:.88 E4:1 | D4:1 B3:1 F#4:2",
        [.61,.64,.59,.57],pan=-.17,leg=1.013,color=-.25,attack=.137)
    s.line("solo",36,"E4:1.5 C5:.5 B4:2 | A4:1 F#4:1 D4:2 | G4:1 B4:1 A4:1 G4:1 | F#4:2.73 _:1.27",
        [.61,.59,.69,.57],pan=-.17,leg=1.013,color=-.25,attack=.137)
    s.line("reed",36,"C4:2 G3:2 | B3:1 D4:1 F#4:1 D4:1 | E4:2.35 _:1.65 | C#4:1 A#3:1 F#3:1.4 _:.6",
        [.43,.41,.47,.51],pan=.08,shape="arch")
    for b in range(32,40):
        r=c[b];t=b*4
        s.n("piano",t,r[0]+12,3.60,.41,color=-.15,wet=1.24)
        s.n("harp",t+2,r[2]+12,2.34,.31,wet=1.35)
        if b in (34,37):
            s.n("glock",t+2.38,r[1]+36,3.12,.17,wet=1.47)
    # Now the solo turns into the leader of a desk.
    bed(s,c,40,48,[(40,.56),(44,.61),(46,.66),(47.9,.58)],
        [("bass",0,.97),("cello",1,.67),("viola",2,.63)],attack=.22)
    s.line("violin",40,motion,[.65,.61,.71,.61],oct=1,leg=1.01,pan=-.41)
    s.line("reed",40,motion,[.54,.56,.59,.53],pan=.09,wet=1.09)
    s.line("oboe",44,answer,[.66,.63,.66,.56],oct=1,pan=.12)
    s.line("cello",44,answer,[.57,.53,.63,.53],pan=.37,leg=1.017)
    s.line("horn",44,"G3:1.5 B3:.5 G3:1 E3:1 | A3:1 D3:1 F#3:2 | E3:1.5 G3:.5 C4:1 B3:1 | F#3:2.45 _:1.55",
        [.54,.49,.57,.54],pan=-.19,color=-.25)
    s.line("violin",44,"B3:2 G4:2 | A4:1 F#4:1 A4:2 | G4:1 E4:1 C4:1 G4:1 | F#4:2.03 _:1.97",
        [.51,.53,.54,.47],pan=-.39,shape="arch")
    for b in range(40,48):
        t=b*4;r=c[b]
        pulse(s,r,t,[(0,1,1),(.75,1,.59),(1.5,2,.81),(2,1,.89),(2.5,1,.58),(3.5,2,.70)],
            .50,"pizz",duration=1.09)
        pulse(s,r,t,[(.5,2,.8),(1.5,3,.88),(2.5,2,.70),(3,3,.71)],.53,"snap",duration=.86,shift=12)
        if b%2==0:
            timp(s,t,r[0],.37)
        if b>43:
            s.n("piano",t,r[0]+12,2.8,.46)
    # A vote. The original phrase can be heard under a new one.
    bed(s,c,48,56,[(48,.65),(50,.71),(52,.67),(55.9,.43)],
        [("bass",0,.97),("viola",2,.63),("violin",3,.52)],attack=.31)
    s.line("cello",48,"B3:1 D4:2 G3:1 | D3:1 B3:1 A3:2 | C4:2 G3:1 E3:1 | E3:1 A3:1 C#4:1.5 _:.5",
        [.72,.61,.68,.62],pan=.24)
    s.line("bassoon",48,"G2:2 D3:1 B2:1 | F#3:2 D3:1 B2:1 | G2:2 B2:1 C3:1 | A2:2.46 _:1.54",
        [.52,.49,.55,.46],pan=.16)
    s.line("horn",52,"E3:2 B3:1 G3:1 | D4:2 B3:1 G3:1 | A#3:1 C#4:1 E4:1 C#4:1 | B3:3 _:1",
        [.68,.62,.66,.51],pan=-.20)
    s.line("reed",52,"B3:1.5 G4:.5 E4:1 D4:.5 B3:.5 | B3:2 G4:1 D4:1 | C#4:1 A#3:1 F#3:1 E4:1 | D4:3 _:1",
        [.57,.49,.58,.46],pan=.09)
    for b in range(48,56):
        t=b*4;r=c[b]
        s.n("pizz",t,r[1],1.81,.42)
        s.n("snap",t+1.5,r[2]+12,1.25,.44)
        rolled(s,t+2,[r[1],r[2],r[3]],.42,.055,k="piano")
        if b in (48,50):
            silver(s,t,.23)
            timp(s,t,r[0],.42)
    # Pens go down; the next delegation is still waiting.
    s.n("bass",224,"B1",6.9,.35,shape="arch",attack=.62)
    s.n("cello",224.18,"F#2",7.4,.32,shape="arch",attack=.61)
    s.n("viola",224.76,"D4",5.1,.26,attack=.45,shape="arch")
    s.n("reed",228.05,"G3",3.8,.34,shape="arch",wet=1.44)
    s.n("reed",232.07,"F#3",2.65,.33,shape="arch",wet=1.45)
    for t,p,v in ((224,"B2",.53),(225.49,"F#3",.36),(226,"C#4",.42),(228,"G2",.46),
                  (229.55,"D4",.41),(232,"F#2",.41),(233.5,"C#4",.33),(236,"B2",.49)):
        s.n("pizz",t,p,1.73,v)
    rolled(s,236.22,chord("B3 D4 F#4 C#5"),.38,.09,k="piano",d=2.8,wet=1.32)
    return s


if __name__=="__main__":
    write_score(council())
