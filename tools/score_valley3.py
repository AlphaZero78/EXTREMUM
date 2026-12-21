"""Above the river plain, a slow open-air chorale in three."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, rolled, run, pulse, voicings


def valley3():
    # 10 • 向阳坡以北
    s=Score("valley3",64,[(0,50),(4,57),(8,61),(12,65),(15,58),(16,61),(20,67),
        (24,66),(27,63),(31,51),(32,53),(36,59),(40,62),(44,55),(48,65),(53,67),
        (56,63),(60,54),(63,46)],3830,meter=3,hall=1.19,tail=3.45,lufs=-20.57)
    c=voicings(s,"""
    F2 C3 F3 A3 | F2 C3 G3 C4 | F2 C3 A3 D4 | F2 C3 G3 C4
    F2 C3 A3 E4 | E2 C3 G3 D4 | D2 A2 F3 E4 | C2 G2 E3 Bb3
    Bb1 F2 D3 A3 | A1 E3 C4 G4 | G1 D3 Bb3 F4 | C2 G2 E3 Bb3
    F2 C3 A3 G4 | G2 D3 B3 F4 | A1 E3 C4 G4 | D2 A2 F3 E4
    Bb1 F2 D3 A3 | C2 G2 E3 Bb3 | F2 C3 A3 G4 | E2 C3 G3 D4
    D2 A2 F3 E4 | C2 G2 Eb3 A3 | Bb1 F2 D3 A3 | C2 G2 E3 Bb3
    F2 C3 A3 G4 | G1 D3 Bb3 F4 | A1 E3 C4 G4 | D2 A2 F3 E4
    Bb1 F2 D3 A3 | F2 C3 A3 D4 | C2 G2 E3 Bb3 | D2 A2 F3 E4
    D2 A2 F3 C4 | G1 D3 Bb3 F4 | C2 G2 E3 Bb3 | F2 C3 A3 E4
    Eb2 Bb2 G3 D4 | D2 A2 F3 E4 | G1 D3 Bb3 F4 | C2 G2 E3 Bb3
    Bb1 F2 D3 A3 | C2 G2 E3 Bb3 | D2 A2 F3 E4 | A1 E3 C4 G4
    G1 D3 Bb3 F4 | F2 C3 A3 G4 | Eb2 Bb2 G3 D4 | C2 G2 E3 Bb3
    F2 C3 A3 E4 | E2 C3 G3 D4 | D2 A2 F3 E4 | C2 G2 E3 Bb3
    Bb1 F2 D3 A3 | A1 E3 C4 G4 | G1 D3 Bb3 F4 | C2 G2 E3 Bb3
    F2 C3 A3 E4 | G1 D3 Bb3 F4 | D2 A2 F3 E4 | C2 G2 E3 Bb3
    Bb1 F2 D3 A3 | C2 G2 E3 Bb3 | F2 C3 A3 G4 | F2 C3 F3 C4
    """)
    orchard="""A3:1.25 C4:.75 F4:1 | E4:2 G3:1 | A3:1 D4:1 E4:.5 F4:.5 | G3:2.25 _:.75 |
            F3:1.25 Bb3:.75 A3:1 | E3:1 C4:2 | D4:1 G3:1 Bb3:1 | C4:1.5 E3:.84 _:.66"""
    river="""D4:1 F4:.5 G4:.5 A4:1 | G4:1 E4:1 C4:1 | F4:2 D4:1 | C4:2.17 _:.83 |
             A3:1 C4:1 E4:.5 F4:.5 | G4:2 Eb4:1 | F4:1.25 D4:.75 Bb3:1 | C4:2.36 _:.64"""
    # A hillside chorale. Leave the beginnings and ends of phrases transparent.
    s.n("cello",0,"F2",11.56,.39,attack=.57,shape="arch",pan=.23)
    s.n("viola",.43,"C3",7.73,.33,attack=.94,shape="arch",pan=-.04)
    s.n("flute",.17,"A4",2.16,.39,attack=.41,shape="arch",wet=1.32)
    s.n("reed",3.3,"G4",2.87,.36,attack=.33,shape="arch",wet=1.34)
    s.n("oboe",5.88,"D4",2.97,.33,attack=.35,shape="arch",wet=1.35)
    s.n("horn",8.95,"C4",3.03,.36,attack=.42,shape="arch",wet=1.35)
    s.n("violin",4.29,"C5",5.68,.21,attack=.83,shape="arch",wet=1.46)
    rolled(s,6.77,chord("F3 A3 C4"),.26,.16,d=3.28)
    # Horn alone for the orchard path. A high voice answers through the trees.
    bed(s,c,4,12,[(4,.43),(7,.39),(8,.46),(10,.49),(12,.42)],
        [("bass",0,.75),("cello",1,.71)],attack=.39,shape="arch")
    s.line("horn",4,orchard,[.65,.58,.66,.57,.60,.55,.63,.58],
        pan=-.18,leg=1.007,attack=.15,color=-.26,wet=1.33)
    s.line("flute",6,"_:1 F5:2 | E5:1 C5:1 A4:1 | D5:2 A4:1 | C5:2.2 _:.8",
        [.32,.45,.44,.41],pan=.24,shape="arch",wet=1.36)
    s.n("violin",17.6,"E4",5.62,.31,attack=.68,shape="arch")
    s.n("violin",24.04,"F4",3.01,.32,attack=.45,shape="arch")
    s.n("viola",26.95,"E3",3.03,.36,attack=.52,shape="arch")
    s.n("viola",29.96,"D3",2.91,.34,attack=.50,shape="arch")
    s.n("viola",33.02,"E3",2.91,.39,attack=.45,shape="arch")
    for b in (4,7,8,11):
        r=c[b];t=b*3
        rolled(s,t+.17,[r[1]+12,r[2]+12],.33,.27,d=2.85,wet=1.24)
    # The wooden bridge. Cello and reed physically exchange registers.
    s.line("reed",12,"A3:1 C4:.5 D4:.5 G4:1 | F4:1 D4:1 B3:1 | C4:1 E4:1 A4:1 | F4:2.4 _:.6",
        [.51,.50,.54,.55],pan=-.03,leg=1.007)
    s.line("cello",12,"F3:2 C3:1 | G3:1 D3:1 G2:1 | A2:1 C3:1 G3:1 | D3:2 A2:1",
        [.55,.52,.50,.47],pan=.34,attack=.15)
    bed(s,c,16,24,[(16,.47),(19,.42),(20,.53),(23.8,.47)],
        [("bass",0,.79),("viola",2,.68)],attack=.31,shape="arch")
    s.line("cello",16,river,[.68,.62,.69,.56,.72,.68,.74,.57],
        pan=.24,leg=1.021,attack=.13,color=-.17)
    s.line("reed",16,"F3:2 Bb3:1 | C4:2 G3:1 | A3:1 F3:2 | G3:2.26 _:.74",
        [.43,.49,.47,.44],pan=-.25,attack=.26,shape="arch")
    s.line("bassoon",20,"D3:1 A2:2 | G2:1 C3:2 | Bb2:1 D3:1 F3:1 | E3:2.06 _:.94",
        [.43,.46,.48,.44],pan=-.03,shape="arch")
    for b in range(12,24):
        r=c[b];t=b*3
        if b in (13,16,21):
            rolled(s,t,[r[1]+12,r[2]+12],.36,.132,d=3.71,wet=1.36)
        if b>15:
            s.n("pizz",t,r[1],1.73,.36)
            s.n("harp",t+2.16,r[3]+12,2.06,.29,wet=1.28)
    # A line rising against the pole of the morning sun.
    bed(s,c,24,32,[(24,.50),(27,.56),(29,.51),(32,.36)],
        [("bass",0,.80),("cello",1,.73),("viola",2,.67)],attack=.34)
    s.line("violin",24,"""A4:1 C5:1 F5:1 | D5:1 Bb4:1 G4:1 | A4:2 E5:1 | F5:2.42 _:.58 |
                     D5:1 F5:1 G5:1 | A5:1 F5:1 C5:1 | E5:2 C5:1 | D5:2.31 _:.69""",
        [.51,.50,.56,.57,.61,.58,.55,.45],pan=-.36,leg=1.01,attack=.22)
    s.line("horn",24,"F3:1 C4:2 | Bb3:2 G3:1 | E3:1 A3:2 | D4:2.3 _:.7 | Bb3:1 A3:1 F3:1 | A3:2 C4:1 | G3:1 C4:2 | A3:2.42 _:.58",
        [.49,.53,.51,.53,.58,.56,.47,.41],pan=-.10,shape="arch",color=-.26)
    for b in (24,26,28,29,30):
        r=c[b]; t=b*3
        s.n("harp",t+.11,r[1]+12,2.88,.38)
        s.n("harp",t+1.02,r[2]+12,2.67,.32)
        s.n("harp",t+2.14,r[3]+12,2.21,.30)
    # In the distance: a slow organ and two flutes, looking back at the valley.
    for b in range(32,40):
        r=c[b];t=b*3
        s.n("pipes",t,r[1],2.98,.27 if b<36 else .33,shape="arch",attack=.51,wet=1.35)
        s.n("cello",t,r[0]+12,2.83,.37,shape="arch",attack=.34)
        if b%2==0: s.n("harp",t+1.36,r[2]+12,3.58,.3,wet=1.55)
    s.line("flute",32,"F4:2 A4:1 | Bb4:1 G4:1 D5:1 | E5:2 G5:1 | A5:2.1 _:.9",
        [.53,.51,.59,.48],pan=-.28,wet=1.39,shape="arch")
    s.line("flute",34,"G4:2 C5:1 | F5:1 C5:1 A4:1 | Bb4:2 G4:1 | A4:2.53 _:.47",
        [.38,.43,.49,.47],pan=.31,wet=1.31,shape="arch",alternate=1,tune=2.0)
    s.line("oboe",36,"G4:1 Eb4:2 | D4:1 F4:1 E4:1 | D4:1 G4:2 | E4:2.4 _:.6",
        [.48,.51,.54,.46],pan=.13,shape="arch")
    # The sun on the windowpanes. One extended suspension over four voices.
    bed(s,c,40,48,[(40,.51),(42,.56),(44,.48),(46,.61),(48,.46)],
        [("bass",0,.83),("cello",1,.76),("viola",2,.64)],attack=.36,shape="arch")
    s.line("reed",40,"""D4:1 C4:1 F4:1 | E4:1.5 G4:.5 C4:1 | F4:1 D4:1 A3:1 | C4:2.17 _:.83 |
                     Bb3:1 G3:1 D4:1 | C4:1 F4:1 A3:1 | Bb3:1 G3:1 D4:1 | C4:2.61 _:.39""",
        [.58,.56,.59,.53,.55,.58,.62,.51],pan=-.15,wet=1.1,leg=1.006)
    s.line("violin",42,"A4:1 F4:1 D5:1 | C5:2 G4:1 | Bb4:1 D5:1 F5:1 | E5:1 C5:2 | Eb5:2 Bb4:1 | C5:2 G4:1",
        [.43,.40,.51,.44,.55,.52],pan=-.38,shape="arch",attack=.28)
    s.line("flute",44,"D5:1 F5:2 | G5:2 C5:1 | D5:1 Eb5:2 | E5:2.53 _:.47",
        [.38,.41,.47,.51],pan=.24,shape="arch",wet=1.41)
    run(s,"harp",141,"C3 G3 C4 E4 G4 Bb4",.5,(.31,.5),d=2.34)
    # Final walk downhill. The reed theme becomes a cello-and-horn duet.
    bed(s,c,48,56,[(48,.55),(50,.61),(52,.66),(55,.54),(56,.52)],
        [("bass",0,.96),("viola",2,.76),("violin",3,.49)],attack=.23)
    s.line("horn",48,orchard,[.66,.60,.69,.61,.71,.67,.64,.55],pan=-.19,leg=1.005,color=-.21)
    s.line("cello",48,"F3:1 A3:1 C4:1 | G3:2 E3:1 | F3:1 D3:1 A3:1 | C3:2 C4:1 | D4:1 F3:1 C3:1 | A2:1 E3:1 G3:1 | Bb3:2 D4:1 | E3:2.5 _:.5",
        [.59,.51,.61,.55,.58,.57,.61,.51],pan=.37,color=-.17,leg=1.013)
    s.line("oboe",50,"A4:1 D5:2 | C5:1 G4:1 E4:1 | F4:1 Bb4:1 A4:1 | G4:2 C5:1 | Bb4:1 A4:1 F4:1 | E4:2.49 _:.51",
        [.47,.49,.59,.53,.56,.46],pan=.14,shape="arch")
    for b in range(48,56):
        r=c[b];t=b*3
        rolled(s,t,[r[1],r[2]+12],.42,.12,d=2.34)
        s.n("harp",t+1.92,r[1]+24,2.54,.39)
        if b in (48,52):
            s.n("pipes",t,[r[1],r[2]],2.98,.35,shape="arch",attack=.47)
    # The last bars are played by the instruments that opened the cue.
    s.line("flute",56,"A4:1 C5:1 F5:1 | D5:1 Bb4:1 G4:1 | A4:1 D5:1 E5:1 | C5:2.32 _:.68",
        [.54,.50,.52,.46],pan=-.24,wet=1.21,shape="arch")
    for b in range(56,63):
        t=b*3;r=c[b]
        s.n("cello",t,r[1],2.88,.42-(b-56)*.024,shape="arch",attack=.46)
        if b in (56,58,61):
            rolled(s,t,[r[2],r[3]],.36,.19,d=3.49,wet=1.26)
    s.n("oboe",180,"D4",2.91,.36,attack=.33,shape="arch")
    s.n("reed",182.92,"C4",3.06,.33,attack=.39,shape="arch")
    s.n("horn",185.94,"A3",4.23,.32,shape="arch",attack=.42)
    s.n("violin",185.33,"C5",4.80,.21,shape="arch",attack=.62)
    rolled(s,186.16,chord("F3 C4 G4 A4"),.39,.152,d=4.85)
    s.n("harp",189.22,"F4",2.68,.31,wet=1.33)
    return s


if __name__=="__main__":
    write_score(valley3())
