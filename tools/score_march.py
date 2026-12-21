"""Mobilization and its aftermath. The second statement loses its march beat."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings

MUSTER="""G3:1.5 Ab3:.5 G3:.75 Eb3:.25 C3:1 | F3:2 D3:1.56 _:.44 |
          Eb3:1 C3:1 G3:1 Eb3:.5 C3:.5 | D3:1.5 Eb3:.5 D3:1 B2:1 |
          C3:1.5 Eb3:.5 F3:1 G3:1 | Ab3:1.5 G3:.5 C4:1 Bb3:1 |
          G3:1 F3:.5 Eb3:.5 D3:1 B2:1 | C3:3.12 _:.88"""
COUNT="""G4:1.5 Ab4:.5 G4:.75 Eb4:.25 C4:1 | F4:2 D4:1.56 _:.44 |
         Eb4:1 D4:.5 C4:.5 G4:1 Bb4:1 | Ab4:2 G4:2 |
         F4:1.5 G4:.5 Ab4:1 C5:1 | Bb4:1 Ab4:1 G4:.75 Eb4:.25 C4:1 |
         D4:1.5 Eb4:.5 D4:1 B3:1 | C4:3.26 _:.74"""


def field(s,start,weight,pattern=0):
    # Stick pairs are independent recorded strokes, with alternating hands.
    grids=[
        ((0,.70),(1,.39),(1.5,.41),(2,.61),(2.74,.34),(3,.41)),
        ((0,.79),(.72,.40),(1,.59),(1.48,.41),(1.74,.37),(2,.75),(3,.52),(3.5,.39)),
        ((0,.91),(.75,.46),(1,.58),(1.24,.38),(1.5,.41),(2,.82),(2.5,.47),(3,.56),(3.72,.45)),
        ((0,.89),(.5,.56),(1,.43),(1.76,.42),(2,.76),(2.72,.41),(3,.55),(3.33,.60),(3.66,.71)),
        ((0,.63),(2,.51),(2.72,.32),(3,.46))]
    for i,(beat,v) in enumerate(grids[pattern]):
        x=weight*v
        pair=0 if x<.24 else 2 if x<.46 else 5
        p=i%2
        s.hit("snare",start+beat,x,pair+p,-3.62+p*.48,d=.76,wet=1.28)
        if beat==0 or beat==2:
            s.hit("snare",start+beat-.035,x*.62,2+p,-2.25,d=.82,pan=.11,wet=1.21)


def snare_roll(s,start,length,a,b):
    steps=round(length*8)
    for i in range(steps):
        v=(a+(b-a)*(i/steps)**1.45)*(.82+.18*(i%2))
        pair=0 if v<.20 else 2 if v<.33 else 5
        s.hit("snare",start+i/8,v,pair+i%2,-3.24+(i%2)*.46,d=.65,wet=1.32)


def march():
    # 06 • 点名之后。C minor, with a lament for three soloists in the middle.
    s=Score("march",68,[(0,76),(3,81),(4,86),(11,90),(12,93),(19,95),(22,101),(23.9,79),
        (24,82),(28,86),(31,79),(32,67),(35,65),(39,74),(40,82),(44,93),(48,96),
        (51,102),(55,99),(57,93),(59,74),(60,66),(63,61),(67,48)],
        9256,hall=1.05,tail=2.56,lufs=-18.54)
    c=voicings(s,"""
    C2 G2 C3 Eb4 | C2 G2 D3 F4 | C2 Ab2 Eb3 G3 | G1 D3 F3 B3
    C2 G2 Eb3 Bb3 | Bb1 F2 D3 Ab3 | Ab1 Eb3 C4 G4 | G1 D3 F3 B3
    F1 C3 Ab3 Eb4 | Ab1 Eb3 C4 G4 | G1 D3 F3 B3 | C2 G2 Eb3 D4
    C2 G2 Eb3 Bb3 | Bb1 F2 D3 Ab3 | Ab1 Eb3 C4 G4 | Eb2 Bb2 G3 C4
    F1 C3 Ab3 Eb4 | Ab1 Eb3 C4 G4 | G1 D3 F3 B3 | C2 G2 Eb3 D4
    Ab1 Eb3 C4 G4 | F1 C3 Ab3 C4 | D2 A2 F3 Ab3 | G1 D3 F3 B3
    C2 G2 Eb3 Bb3 | D2 F2 Ab3 C4 | Eb2 Bb2 G3 F4 | Bb1 F2 D3 Ab3
    F1 C3 Ab3 Eb4 | Eb2 Bb2 G3 C4 | D2 Ab2 F3 C4 | G1 D3 F3 B3
    Ab1 Eb3 C4 G4 | G1 Eb3 Bb3 F4 | F1 C3 Ab3 Eb4 | Eb2 Bb2 G3 D4
    Db2 Ab2 F3 C4 | C2 G2 Eb3 Bb3 | Ab1 Eb3 C4 G4 | G1 D3 F3 B3
    C2 G2 Eb3 Bb3 | Bb1 F2 D3 Ab3 | Ab1 Eb3 C4 G4 | G1 D3 F3 B3
    F1 C3 Ab3 Eb4 | Ab1 Eb3 C4 G4 | G1 D3 F3 B3 | C2 G2 Eb3 D4
    C2 G2 Eb3 Bb3 | Bb1 F2 D3 Ab3 | Ab1 Eb3 C4 G4 | Eb2 Bb2 G3 C4
    F1 C3 Ab3 Eb4 | Ab1 Eb3 C4 G4 | G1 D3 F3 B3 | C2 G2 Eb3 D4
    Ab1 Eb3 C4 G4 | Db2 Ab2 F3 C4 | G1 D3 F3 B3 | C2 G2 Eb3 D4
    C2 G2 Eb3 Bb3 | Bb1 F2 D3 Ab3 | Ab1 Eb3 C4 G4 | G1 D3 F3 B3
    F1 C3 Ab3 Eb4 | Ab1 Eb3 C4 G4 | G1 D3 F3 B3 | C2 G2 C3 D4
    """)
    # From a distant street: hands on the drum. No upper voices yet.
    boom(s,.03,.53,pitch=-2.77)
    gong(s,.3,.32)
    s.n("bass",0,"C2",10.9,.52,shape="arch",attack=.38)
    s.n("tuba",1.15,"C2",6.48,.47,shape="arch",attack=.55,wet=1.56)
    s.n("cello",.32,"G2",7.6,.42,shape="arch",attack=.36)
    s.n("cellotrem",4.2,"D3",5.19,.35,shape="arch",attack=.59)
    s.n("trombone",7.98,"Eb3",3.88,.53,shape="rise",attack=.38)
    s.n("trombone",11.96,"D3",3.82,.61,shape="ten")
    s.n("horn",12.15,"F3",3.72,.42,shape="rise")
    for b in range(4):
        field(s,b*4,.28+.077*b,4 if b<2 else 0)
        s.hit("tenor",b*4,.39+.055*b,b%2,-3.03,d=2.3)
    rumble(s,12,"G2",.58,3.94)
    snare_roll(s,14.19,1.75,.08,.27)

    # First statement is in the low brass. Celli fall in halfway through.
    bed(s,c,4,12,[(4,.55),(7,.58),(9,.62),(11.9,.66)],
        [("bass",0,1.),("viola",2,.53),("tuba",0,.63)],attack=.19)
    s.line("trombone",4,MUSTER,[.72,.69,.80,.71,.75,.84,.72,.63],
        leg=.945,color=-.08,pan=.16,shape="marc")
    s.line("cello",8,"Ab3:2 G3:1 F3:1 | Eb3:1 G3:1 Ab3:2 | G3:2 D3:1 F3:1 | Eb3:3.62 _:.38",
        [.59,.66,.61,.54],pan=.38)
    s.line("horn",8,"C4:3 _:.5 Ab3:.5 | Eb4:1 C4:2 Ab3:1 | B3:2.25 G3:1.75 | G3:3 _:1",
        [.47,.57,.60,.56],pan=-.24,shape="rise")
    for b in range(4,12):
        t=4*b;r=c[b]
        field(s,t,.54,0 if b%2==0 else 1)
        pulse(s,r,t,[(0,1,1),(.75,1,.68),(1,2,.75),(2,1,.94),(2.75,1,.58),(3,1,.71)],.52)
        if b%2==0:
            boom(s,t,.56,pitch=-1.46)
        else:
            s.hit("tenor",t,.60,2,-3.,d=1.72)
        timp(s,t+2,r[0],.52,d=1.65)
    s.n("trem",40.24,"F4",6.89,.34,shape="arch",attack=.46)
    rumble(s,44,"C3",.52,3.83)

    # The first name is missing. Major sixth gives way to the lowered second.
    bed(s,c,12,20,[(12,.68),(15,.64),(18,.77),(20,.67)],
        [("bass",0,.97),("cello",1,.68),("viola",2,.65),("tuba",0,.56)],attack=.15)
    s.line("horn",12,COUNT,[.81,.73,.84,.78,.79,.89,.77,.70],
        pan=-.22,color=-.02,leg=.955,shape="marc")
    s.line("violin",12,"Eb4:1.5 F4:.5 G4:1 Eb4:1 | D4:1 F4:1 Bb4:1 Ab4:1 | G4:2 C5:1 Eb5:1 | Eb5:2 Bb4:1 G4:1",
        [.53,.51,.61,.65],pan=-.48)
    s.line("violin",16,"Ab4:1 C5:1 F5:2 | Eb5:1.5 C5:.5 G4:1 Eb4:1 | F4:1 G4:1 B4:1 D5:1 | C5:3.2 _:.8",
        [.70,.68,.72,.66],pan=-.48)
    for b in range(12,20):
        r=c[b];t=4*b
        field(s,t,.59,1 if b%2==0 else 2)
        pulse(s,r,t,[(0,1,1),(.5,1,.66),(1,2,.8),(1.5,1,.59),(2,1,.92),(2.75,2,.78),(3,1,.68),(3.5,2,.62)],.58)
        if b in (12,16):
            boom(s,t,.66,large=True,pitch=-2.)
            silver(s,t,.44)
        if b in (14,18):
            timp(s,t,r[0],.67,d=2.5)
            timp(s,t+2,r[1],.51)
        if b in (13,15,17):
            s.hit("tenor",t+2,.54,2,-3,d=1.4)
            s.hit("tenor",t+3.5,.43,3,-2.78,d=1.14)
    # A sudden halt. Let the tympani ring into empty space.
    bed(s,c,20,24,[(20,.67),(22,.75),(23.8,.47)],
        [("bass",0,.98),("viola",2,.68),("cellotrem",1,.70)],attack=.22,shape="rise")
    s.line("trumpet",20,"C4:1.5 Eb4:.5 C4:1 Bb3:1 | Ab3:2 C4:2 | D4:1 Ab4:1 F4:1 D4:1 | B3:2.52 _:1.48",
        [.56,.54,.63,.59],pan=-.16,color=-.19,wet=1.28)
    s.line("violin",20,"G4:1 Ab4:1 Eb5:2 | C5:2.5 Ab4:1.5 | D5:2 F5:2 | D5:2.5 _:1.5",
        [.61,.57,.68,.65],pan=-.44)
    for b in range(20,23):
        field(s,b*4,.67,3)
        timp(s,b*4,c[b][0],.69)
    snare_roll(s,89,2.8,.19,.44)
    boom(s,92,.70,pitch=-2)
    gong(s,92.08,.39)

    # In memoriam I: muted room, no percussion to mark the pulse.
    bed(s,c,24,32,[(24,.42),(26,.46),(28,.54),(31.9,.45)],
        [("bass",0,.76),("viola",2,.68)],attack=.38,shape="arch")
    s.line("cello",24,"G3:2 Eb3:1 C3:1 | F3:2 D3:2 | G3:1 Bb3:1 F4:1 Eb4:1 | D4:1 F3:1 Bb3:1.43 _:.57",
        [.68,.60,.71,.62],pan=.16,leg=1.01,attack=.13,color=-.17)
    s.line("cello",28,"Ab3:1.5 G3:.5 F3:1 C4:1 | Bb3:1 G3:2 Eb3:1 | F3:1.5 Ab3:.5 C4:1 D4:1 | B3:3.01 _:.99",
        [.71,.63,.72,.65],pan=.16,leg=1.008,attack=.14,color=-.16)
    s.line("bassoon",26,"Eb3:2 Bb2:2 | D3:3 _:1 | C3:1 Ab2:2 F2:1 | G2:2 Bb2:2 | D3:3.55 _:.45 | G2:2.46 _:1.54",
        [.42,.46,.43,.49,.51,.43],shape="arch",pan=.23)
    for b in range(24,32):
        t=4*b;r=c[b]
        rolled(s,t,[r[0]+12,r[1]+12],.41,d=3.84,spacing=.10,k="piano",wet=1.21)
        if b in (26,28,30):
            s.n("harp",t+2.5,r[2]+12,2.68,.35,wet=1.21)
    # In memoriam II: an empty coat on a chair. A single violin, then a reed.
    s.line("solo",32,"Eb4:1 C4:1 Eb4:1 F4:1 | G4:2 Bb4:1 G4:1 | Ab4:1.5 G4:.5 F4:2 | D4:2 Eb4:1.34 _:.66",
        [.61,.59,.68,.58],pan=-.07,leg=1.019,attack=.145,color=-.21)
    s.line("reed",36,"Ab3:1.5 Db4:.5 F4:2 | Eb4:1 C4:2 Bb3:1 | C4:2 Eb4:1 C4:1 | B3:2.6 _:1.4",
        [.64,.62,.67,.57],pan=.21,leg=.985,wet=1.18)
    s.line("solo",36,"F4:2 Ab4:2 | G4:1 Eb4:2 C4:1 | Eb4:1 F4:1 G4:1.5 Ab4:.5 | G4:3.44 _:.56",
        [.46,.41,.49,.38],pan=-.28,shape="arch",attack=.18,color=-.22)
    for b in range(32,40):
        t=4*b;r=c[b]
        s.n("cello",t,r[1],3.88,.43,shape="arch",attack=.46,pan=.39)
        s.n("piano",t,r[0]+12,4.2,.44,color=-.18)
        if b in (32,34,36):
            s.n("piano",t+1.83,r[3]+12,3.79,.35,color=-.16)
        if b>=36:
            s.n("bass",t,r[0],3.91,.46,shape="rise",attack=.57)
    snare_roll(s,156.6,3.34,.045,.25)
    rumble(s,155.5,"G2",.50,4.46)

    # Climb through the orchestra. The first eight bars are kept on one bow.
    bed(s,c,40,48,[(40,.56),(43,.63),(47.9,.80)],
        [("bass",0,1.),("viola",2,.72),("cello",1,.66)],attack=.18)
    s.line("horn",40,MUSTER,[.64,.61,.68,.66,.77,.82,.80,.74],
        pan=-.22,leg=.95,color=-.12)
    s.line("trombone",44,"Ab2:1 C3:1 F3:2 | C3:2 Eb3:2 | B2:1 D3:1 G2:1 B2:1 | C3:3.2 _:.8",
        [.60,.63,.72,.64],pan=.24,shape="marc")
    s.line("violin",44,"C4:1 Ab4:1 G4:1 F4:1 | Eb4:1 C5:1 Bb4:1 Ab4:1 | G4:2 F4:1 D4:1 | Eb4:2 G4:2",
        [.53,.57,.63,.65],pan=-.43)
    for b in range(40,48):
        t=4*b;r=c[b]
        weight=.43+(b-40)*.038
        field(s,t,weight,0 if b<44 else 2)
        pulse(s,r,t,[(0,1,1),(.5,1,.64),(1,2,.88),(1.5,1,.63),(2,1,.92),(2.5,2,.74),(3,1,.84),(3.5,1,.64)],weight)
        if b>43:
            pulse(s,r,t,[(.5,2,.80),(1.5,3,.91),(2.5,2,.70),(3.5,3,.96)],weight*.77,"spic",shift=12)
            s.n("trem",t,r[3]+12,3.9,weight*.64,shape="rise",attack=.33)
        if b%2==0:
            boom(s,t,weight,pitch=-2.)
        else:
            timp(s,t,r[0],weight)
            timp(s,t+2,r[1],weight*.81)
    rumble(s,188.4,"C3",.78,3.52)
    s.hit("cym",187.74,.48,2,-3.17,d=6.3,shape="arch")
    # Full statement. The upper phrase conflicts with the low descent.
    bed(s,c,48,56,[(48,.83),(50,.79),(53,.92),(55.9,.79)],
        [("bass",0,.95),("viola",2,.70),("tuba",0,.78),("cello",1,.78)],attack=.15)
    s.line("horn",48,COUNT,[.92,.85,.91,.95,.99,.98,.94,.78],pan=-.29,leg=.973)
    s.line("violin",48,COUNT,[.89,.82,.88,.90,.96,.91,.86,.79],oct=1,leg=1.014,pan=-.39)
    s.line("trombone",48,MUSTER,[.74,.71,.78,.65,.72,.80,.72,.68],
        pan=.21,leg=.94,shape="marc")
    s.line("trumpet",52,"Ab4:1 G4:.5 F4:.5 C5:2 | Eb5:1 C5:1 G4:1 Eb4:1 | F4:1 G4:1 B4:1 D5:1 | C5:3.2 _:.8",
        [.72,.71,.77,.73],pan=-.06,color=-.18)
    s.line("cello",52,"F3:2 G3:1 Ab3:1 | Eb4:1 C4:2 Ab3:1 | G3:1 B3:1 D4:2 | Eb4:1 G3:1 C4:2",
        [.67,.80,.71,.68],pan=.41)
    for b in range(48,56):
        t=b*4;r=c[b]
        field(s,t,.74,2 if b%2==0 else 3)
        pulse(s,r,t,[(0,1,.98),(.75,1,.62),(1,2,.77),(1.5,1,.58),(2,1,.91),(2.5,2,.60),(3,2,.88),(3.5,1,.68)],.71)
        pulse(s,r,t,[(.5,2,.79),(1,3,.69),(1.5,2,.87),(2.5,2,.74),(3,3,.95),(3.5,1,.71)],.61,"spic",shift=12)
        if b in (48,52,55):
            boom(s,t,.77,large=True,pitch=-2.09)
            s.hit("clash",t,.57,1,-1.37,d=6.38)
        else:
            boom(s,t,.58,pitch=-1.3)
        timp(s,t+2,r[1],.74)
        s.hit("tenor",t+3,.66,4+b%2,-2.79,d=1.80)
        if b in (50,51,53,54):
            s.n("trem",t,r[3]+12,3.9,.50,shape="rise",attack=.31)
    # The major color quickly collapses. A last, unfinished call.
    bed(s,c,56,59,[(56,.80),(58,.89),(59,.72)],
        [("bass",0,1.),("tuba",0,.68),("viola",2,.67),("cellotrem",1,.62)],attack=.11)
    s.line("violin",56,"C5:1 Eb5:1 G5:2 | F5:1 Db5:1 Ab4:2 | B4:1 D5:1 F5:1 G5:1 | G4:1.28 _:2.72",
        [.83,.86,.89,.84],pan=-.44)
    s.line("horn",56,"Ab3:1 C4:1 Eb4:2 | F4:1 Db4:1 Ab3:2 | G3:1 B3:1 D4:1 F4:1 | C4:1.26 _:2.74",
        [.86,.88,.91,.80],pan=-.12)
    for b in range(56,59):
        t=4*b;r=c[b]
        field(s,t,.75,3)
        timp(s,t,r[0],.75)
        s.n("trombone",t,r[1],3.71,.73,shape="marc")
    rumble(s,231,"G2",.85,4.96)
    snare_roll(s,234,1.86,.24,.47)
    boom(s,236,.87,large=True,pitch=-3.6)
    gong(s,236,.52,large=True)
    s.n("bass",236,"C2",1.31,.89,shape="marc",release=.27)
    s.n("tuba",236,"C2",1.21,.82,shape="marc",release=.25)
    s.n("trombone",236,"G2",1.24,.76,shape="marc",release=.21)
    # Last verse: seats empty, the military drum never returns.
    s.line("bassoon",60,MUSTER,[.55,.51,.49,.50,.51,.48,.42,.36],pan=.09,
        leg=.97,color=-.23,attack=.12,wet=1.28)
    s.n("violin",240,"G4",7.76,.27,shape="arch",attack=.81)
    s.n("violin",248,"Ab4",4.26,.30,shape="arch",attack=.75)
    s.n("violin",252,"G4",4.17,.29,shape="arch",attack=.59)
    s.n("viola",256,"Ab3",7.96,.34,shape="arch",attack=.7)
    s.n("viola",264,"G3",6.6,.31,shape="arch",attack=.71)
    for b in range(60,68):
        t=b*4;r=c[b]
        s.n("piano",t,r[0]+12,3.2,.38,color=-.24,wet=1.36)
        if b%2==0:
            s.n("harp",t+2.07,r[2]+12,2.77,.29,wet=1.43)
    s.n("cello",267.97,"C3",3.3,.32,shape="arch",attack=.64)
    s.n("piano",269.2,"D4",2.19,.25,color=-.17,wet=1.24)
    return s


if __name__=="__main__":
    write_score(march())
