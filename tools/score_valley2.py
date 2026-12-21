"""Midday at the repair shop. A small mechanical piano and two solo lines."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, rolled, run, pulse, voicings


def valley2():
    # 09 • 修表铺。The left hand keeps time; the right hand borrows it.
    s=Score("valley2",54,[(0,66),(3,71),(6,79),(10,81),(13.9,71),(14,76),
        (18,83),(22,87),(26,89),(30,83),(33.5,68),(34,64),(37,66),
        (40,74),(42,81),(46,83),(50,77),(53,54)],11711,hall=.76,tail=2.72,lufs=-20.68)
    c=voicings(s,"""
    Bb1 F2 Bb3 C4 | Bb1 F2 D3 A3 | Eb2 Bb2 G3 D4 | Bb1 F2 D3 A3
    Bb1 F2 D3 C4 | F2 C3 A3 D4 | G1 D3 Bb3 F4 | Eb2 Bb2 G3 D4
    C2 G2 Eb3 Bb3 | D2 A2 F3 C4 | Eb2 Bb2 G3 D4 | F2 C3 A3 Eb4
    G1 D3 Bb3 F4 | F2 C3 A3 Eb4 | Bb1 F2 D3 C4 | A1 F2 C3 A3
    G1 D3 Bb3 F4 | F2 C3 A3 D4 | Eb2 Bb2 G3 D4 | C2 G2 Eb3 Bb3
    F2 C3 A3 Eb4 | Bb1 F2 Bb3 C4 | D2 A2 F3 C4 | G1 D3 Bb3 F4
    C2 G2 E3 Bb3 | F2 C3 A3 D4 | Bb1 F2 D3 A3 | Eb2 Bb2 G3 D4
    A1 E3 G3 C4 | D2 A2 F#3 C4 | G1 D3 Bb3 F4 | F2 C3 A3 D4
    C2 G2 Eb3 Bb3 | F2 C3 A3 Eb4 | Bb1 F2 D3 C4 | A1 F2 C3 A3
    Ab1 Eb3 C4 G4 | G1 D3 Bb3 F4 | Gb1 Db3 Bb3 F4 | F2 C3 A3 Eb4
    Eb2 Bb2 G3 D4 | F2 C3 A3 D4 | G1 D3 Bb3 F4 | F2 C3 A3 Eb4
    Eb2 Bb2 G3 D4 | D2 A2 F3 C4 | C2 G2 Eb3 Bb3 | F2 C3 A3 Eb4
    G1 D3 Bb3 F4 | Eb2 Bb2 G3 D4 | F2 C3 A3 Eb4 | Bb1 F2 D3 A3
    Eb2 Bb2 G3 D4 | Bb1 F2 D3 C4
    """)
    dial="""F4:1 Bb4:.5 A4:.5 D4:1 F4:1 | C4:1.5 A3:.5 C4:1 D4:1 |
            G4:1 D4:1 Bb3:.75 D4:.25 F4:1 | Eb4:2.5 D4:.5 C4:1 |
            G3:.5 Bb3:.5 Eb4:1 G4:1 Bb4:1 | A4:1 F4:1 D4:1.45 _:.55 |
            Eb4:1 G4:.5 A4:.5 Bb4:1 G4:1 | F4:1.5 D4:.5 C4:1.5 _:.5"""
    pendulum="""D4:.5 F4:.5 Bb4:1.48 _:.52 A4:1 | F4:.5 C4:.5 A3:1 C4:1.42 _:.58 |
                Bb3:1 D4:.5 G4:.5 F4:1 D4:1 | C4:1.5 A3:.5 D4:1 F4:1 |
                G4:.5 Bb4:.5 D5:1 Bb4:1 G4:1 | Eb4:2 D4:1 C4:1 |
                A3:1 C4:1 F4:.5 Eb4:.5 C4:1 | D4:3 _:1"""
    # Empty bench, a glass full of brass screws.
    rolled(s,.16,chord("Bb2 F3 C4"),.48,.102,k="piano",d=3.75,wet=.96)
    s.n("bars",1.46,"Bb3",1.48,.36,pan=.27)
    s.n("bars",3.04,"F4",1.37,.31,pan=.28)
    s.n("piano",4.10,"D4",3.72,.53,color=-.22)
    s.n("glock",4.21,"F5",2.92,.21)
    s.n("piano",5.17,"A3",2.51,.31,color=-.27)
    s.n("piano",7.13,"C4",1.65,.38)
    s.n("cello",7.73,"Bb2",7.84,.32,shape="arch",attack=.63,pan=.14)
    s.n("solo",8.42,"G4",3.58,.24,attack=.58,shape="arch",color=-.22)
    s.n("solo",11.92,"F4",3.22,.29,attack=.44,shape="arch",color=-.27)
    rolled(s,8.1,chord("Eb3 Bb3 D4"),.42,.105,d=3.8,k="piano")
    s.n("bars",9.52,"G4",1.07,.32,pan=.24)
    s.n("bars",11.12,"Bb3",1.13,.37,pan=.21)
    rolled(s,12.11,chord("Bb2 F3 A3 D4"),.45,.123,d=3.68,k="piano")
    # First run, piano and a soft marimba at different distances.
    s.line("piano",4,dial,[.72,.64,.66,.65,.70,.68,.71,.63],
        leg=1.36,pan=.05,wet=.92,color=-.24)
    s.line("reed",7,"_:2 Bb3:1 G3:1 | C4:2 Bb3:1 Eb4:1 | F4:2 A3:1.34 _:.66 | Bb3:1 G3:1 D4:2 | C4:2 A3:1.21 _:.79",
        [.40,.44,.40,.46,.45],shape="arch",pan=-.29,wet=1.31)
    for b in range(4,14):
        t=4*b;r=c[b]
        s.n("piano",t-.018,r[0]+12,2.54,.48,pan=-.11,color=-.15)
        s.n("bars",t+.96,r[1],1.37,.38,pan=.29)
        s.n("bars",t+2.03,r[2],1.26,.33,pan=.32)
        if b%2:
            s.n("bars",t+3.55,r[1]+12,1.27,.31,pan=.23)
        if b in (6,8,10,12):
            s.n("viola",t,r[2],3.73,.29,shape="arch",attack=.42)
    s.n("cello",48,"D3",3.47,.39,shape="arch")
    s.n("cello",52,"C3",3.68,.37,shape="rise")
    s.n("piano",48,"Bb4",2.43,.61)
    s.n("piano",50.05,"A4",1.82,.43)
    s.n("piano",51,"G4",1.63,.44)
    rolled(s,52.14,chord("A3 C4 Eb4 F4"),.43,.118,k="piano",d=3.)
    # The hands move. A recurring syncopation alternates between desks.
    bed(s,c,14,22,[(14,.36),(17,.42),(19,.48),(22,.36)],
        [("cello",1,.91),("viola",2,.72)],attack=.38,shape="arch")
    s.line("solo",14,pendulum,[.61,.55,.65,.59,.68,.61,.58,.51],
        leg=1.013,pan=-.12,color=-.24,attack=.11)
    s.line("bassoon",18,"Bb2:2 G2:1 Eb3:1 | G3:1 Eb3:1 C3:2 | F3:2 C3:1 A2:1 | Bb2:2.57 _:1.43",
        [.46,.41,.47,.42],pan=.21,wet=1.06)
    for b in range(14,22):
        t=4*b;r=c[b]
        pulse(s,r,t,[(0,1,1),(.98,2,.72),(2.51,1,.84),(3,2,.58)],
            .43,"pizz",duration=.93)
        s.n("bars",t+.53,r[1]+12,1.76,.39,pan=.26)
        s.n("bars",t+2,r[2]+12,1.46,.31,pan=.26)
        if b in (14,17,19):
            s.n("glock",t+2.42,r[3]+24,1.92,.17)
        s.n("piano",t,r[0]+12,2.19,.43,color=-.27)
    # Counter-clockwise. A flat seventh in C opens an eleven-note descent.
    s.line("reed",22,"F4:1 A4:1 C5:2 | Bb4:1 D4:1 G4:1.64 _:.36 | E4:1.5 D4:.5 C4:1 G3:1 | A3:1 C4:1 D4:1.38 _:.62",
        [.63,.57,.66,.61],pan=-.24,wet=1.05)
    s.line("flute",24,"_:1 G4:1 Bb4:1 C5:1 | F5:1 C5:1 A4:1 F4:1 | D5:2 C5:1 Bb4:1 | G4:2.31 _:1.69",
        [.39,.49,.57,.51],pan=.17)
    s.line("solo",26,"F4:1 D4:1 A4:2 | G4:1 D5:1 Bb4:1 G4:1 | E4:2 C4:1 A3:1 | F#4:1 A4:1 C5:1.56 _:.44",
        [.51,.58,.51,.63],pan=-.17,color=-.20)
    s.line("piano",30,"Bb4:1 G4:1 D4:.5 G4:.5 A4:1 | F4:1 C4:1 D4:1 F4:1 | Eb4:.5 D4:.5 C4:1 G3:1 C4:1 | A3:1 C4:1 F4:1.41 _:.59",
        [.65,.59,.62,.58],leg=1.33,wet=.97)
    for b in range(22,34):
        r=c[b];t=4*b
        s.n("bass",t,r[0],3.79,.36,attack=.41,shape="arch")
        s.n("pizz",t,r[1],1.09,.50)
        s.n("pizz",t+2,r[2],1.02,.39)
        s.n("snap",t+1.45,r[2]+12,1.2,.38)
        if b<=30:
            run(s,"bars",t+.51,[r[1]+12,r[2]+12,r[3]+12],1.,(.36,.27),d=1.56,pan=.31)
        if b in (23,26,29):
            rolled(s,t+2.4,[r[1]+12,r[2]+12],.45,.123,k="piano",d=2.2)
    # One tooth of the cog catches. The bass descends chromatically.
    s.line("piano",34,"F4:1.5 Bb4:.5 D4:1 F4:1 | C4:1 A3:2 _:1 | Eb4:1 G4:1 C5:1 Bb4:1 | D4:1 G4:2 _:1",
        [.55,.47,.58,.46],leg=1.37,wet=1.34)
    s.line("cello",36,"Eb3:1 Ab3:2 G3:1 | D3:1 G3:1 F3:1 D3:1 | Db3:1 Gb3:1 Bb3:2 | A3:1 C3:2 _:1",
        [.44,.48,.51,.45],pan=.27,shape="arch")
    for b in range(34,40):
        r=c[b];t=b*4
        s.n("piano",t,r[0]+12,3.53,.41,color=-.21)
        s.n("bars",t+2.05,r[1]+12,1.52,.30,wet=1.36)
    s.n("glock",153.04,"Db6",2.99,.22)
    s.n("glock",157.12,"C6",3.88,.22)
    rolled(s,158.03,chord("F3 A3 C4 Eb4"),.38,.43,d=2.51,k="harp")
    # The escapement is repaired. Piano melody exchanged with violin.
    bed(s,c,40,48,[(40,.47),(43,.54),(45,.58),(48,.44)],
        [("cello",1,.88),("viola",2,.68)],attack=.26)
    s.line("solo",40,dial,[.62,.59,.67,.61,.67,.63,.66,.54],
        leg=1.016,attack=.09,color=-.15,pan=-.19)
    s.line("reed",40,"G3:1 Bb3:1 D4:1 G3:1 | A3:2 C4:1.57 _:.43 | D4:1 G4:1 F4:2 | C4:1 A3:2 _:1",
        [.47,.42,.53,.48],pan=.17,shape="arch")
    s.line("flute",44,"G4:1 D5:1 Eb5:1 D5:1 | C5:1 A4:1 F4:2 | G4:1 Bb4:1 C5:2 | A4:2 F4:1.34 _:.66",
        [.49,.41,.48,.43],pan=.21,shape="arch")
    for b in range(40,48):
        r=c[b];t=b*4
        s.n("piano",t,r[0]+12,3.27,.45,pan=-.11,color=-.24)
        run(s,"piano",t+.5,[r[1]+12,r[2]+12,r[3]+12],1,(.40,.31),d=1.43,pan=.04)
        s.n("bars",t+.97,r[2],1.36,.40,pan=.31)
        s.n("bars",t+2.52,r[1],1.17,.38,pan=.32)
        pulse(s,r,t,[(0,1,1),(2,2,.71),(3.48,1,.68)],.46,"pizz",duration=1.08)
    # One final turn of the winding key.
    s.line("piano",48,"G4:1 D4:1 Bb3:.75 D4:.25 F4:1 | Eb4:2.5 D4:.5 C4:1 | A3:1 C4:1 Eb4:1.5 F4:.5 | D4:3.12 _:.88",
        [.61,.53,.56,.49],leg=1.49,wet=1.18,color=-.13)
    for b in range(48,52):
        t=b*4;r=c[b]
        s.n("cello",t,r[1],3.64,.36,attack=.45,shape="arch")
        s.n("piano",t,r[0]+12,3.36,.43,color=-.23)
        s.n("bars",t+1.52,r[2]+12,1.88,.29)
    rolled(s,208.01,chord("Eb3 Bb3 D4 G4"),.41,.137,k="piano",d=3.5)
    rolled(s,212.02,chord("Bb2 F3 C4 D4 Bb4"),.39,.112,k="piano",d=3.26)
    s.n("glock",212.45,"Bb5",3.57,.17,wet=1.42)
    return s


if __name__=="__main__":
    write_score(valley2())
