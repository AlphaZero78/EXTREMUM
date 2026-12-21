"""The new heat exchange. Three work rhythms, each attached to different machinery."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings


def furnaces(s,t,r,v,which,ring=1.):
    # Brake drums tuned to the key of C, alternately heard from the right gallery
    # and across the room. The ringing accent falls in a different place each time.
    strokes=[
        [(0,1,1),(.75,1,.64),(1,2,.71),(1.5,1,.81),(2,1,.9),(2.5,1,.56),(3,2,.83)],
        [(0,1,1),(.5,1,.62),(1,2,.84),(1.75,1,.69),(2,1,.95),(3,2,.88),(3.5,2,.63)],
        [(0,1,1),(.5,1,.68),(1,1,.78),(1.5,2,.91),(2.25,1,.66),(2.5,1,.59),(3,2,.88),(3.5,1,.65)],
        [(0,1,1),(.5,2,.69),(1.5,1,.81),(2,2,.87),(2.5,1,.54),(3,1,.91),(3.33,1,.57),(3.66,2,.71)]]
    pulse(s,r,t,strokes[which],v,duration=.48)
    taps=[(.47,0,-5.85,.44,1), (2.71,1,-8.14,-.27,.92), (1.47,0,-5.85,.41,.92), (3.01,1,-8.14,-.24,.75)]
    at,take,pitch,seat,a=taps[which]
    s.hit("iron",t+at,.55*v*ring*a,take,pitch,d=1.83,pan=seat,wet=1.35)
    s.hit("tenor",t+2.004,v*.78,which%2+2,-2.18,d=1.86,pan=.13)
    if which in (1,3):
        s.hit("tenor",t+3.51,v*.68,which%2,-1.85,d=1.43,pan=-.29)


def forge():
    # 14 • 换热站投产
    s=Score("forge",76,[(0,89),(4,97),(8,104),(12,107),(16,103),(20,111),(24,114),
        (28,119),(32,118),(35.95,97),(36,84),(40,87),(43,94),(47,103),(50,110),
        (54,115),(58,117),(59.75,91),(60,114),(64,118),(67,108),(69.9,89),
        (70,90),(74,73),(75.7,65)],10086,hall=1.02,tail=2.62,lufs=-19.03)
    c=voicings(s,"""
    C2 G2 C3 D4 | C2 G2 D3 G3 | C2 G2 Eb3 Bb3 | C2 A2 F3 C4
    C2 G2 Eb3 D4 | Bb1 F2 D3 A3 | F2 C3 A3 Eb4 | C2 G2 Eb3 Bb3
    C2 G2 Eb3 D4 | Bb1 F2 D3 A3 | F2 C3 A3 Eb4 | C2 G2 Eb3 Bb3
    Ab1 Eb3 C4 G4 | Eb2 Bb2 G3 F4 | Bb1 F2 D3 A3 | G1 D3 B3 F4
    C2 G2 Eb3 D4 | D2 A2 F3 C4 | Eb2 Bb2 G3 F4 | F2 C3 A3 Eb4
    C2 G2 Eb3 D4 | Bb1 F2 D3 A3 | F2 C3 A3 Eb4 | G1 D3 B3 F4
    Eb2 Bb2 G3 F4 | Ab1 Eb3 C4 G4 | C2 G2 Eb3 D4 | Bb1 F2 D3 A3
    F2 C3 A3 Eb4 | Ab1 Eb3 C4 G4 | G1 D3 F3 C4 | G1 D3 B3 F4
    C2 G2 Eb3 D4 | D2 A2 F3 C4 | Ab1 Eb3 C4 G4 | G1 D3 B3 F4
    C2 G2 E3 D4 | E2 B2 G3 D4 | F2 C3 A3 E4 | C2 G2 E3 D4
    D2 A2 F3 C4 | E2 B2 G3 D4 | F2 C3 A3 E4 | G1 D3 B3 F4
    A1 E3 C4 G4 | G1 D3 B3 F4 | F2 C3 A3 E4 | E2 B2 G3 D4
    D2 A2 F3 C4 | C2 G2 E3 D4 | Bb1 F2 D3 A3 | G1 D3 B3 F4
    C2 G2 Eb3 D4 | D2 A2 F3 C4 | Eb2 Bb2 G3 F4 | F2 C3 A3 Eb4
    C2 G2 Eb3 D4 | Bb1 F2 D3 A3 | Ab1 Eb3 C4 G4 | G1 D3 B3 F4
    C2 G2 E3 D4 | Bb1 F2 D3 A3 | F2 C3 A3 E4 | C2 G2 E3 D4
    A1 E3 C4 G4 | F2 C3 A3 E4 | D2 A2 F3 C4 | G1 D3 B3 F4
    C2 G2 E3 D4 | F2 C3 A3 E4 | Bb1 F2 D3 A3 | G1 D3 B3 F4
    C2 G2 E3 D4 | C2 G2 D3 A3 | C2 G2 E3 B3 | C2 G2 C3 D4
    """)
    wheel="""C3:.75 G3:.25 C4:1.5 G3:.5 F3:1 | D3:1.5 F3:.5 Bb3:1 A3:1 |
             A3:1 C4:1 G3:.5 F3:.5 Eb3:1 | C3:2.35 _:.65 G2:1 |
             Eb3:1 Ab3:.5 Bb3:.5 C4:1.5 G3:.5 | G3:1 Eb3:1 F3:1 G3:1 |
             Bb3:.75 D4:.25 F4:1 D4:.5 Bb3:.5 F3:1 | G3:2 D3:1.37 _:.63"""
    arc="""C4:1 G4:1 F4:1.5 Eb4:.5 | D4:1 F4:.5 G4:.5 A4:1 F4:1 |
           Eb4:1 Bb4:1 G4:1 D4:1 | F4:1 A4:1.5 C5:.5 G4:1 |
           Eb4:1 C5:1 G4:1 F4:.5 Eb4:.5 | D4:2 Bb3:1 F4:1 |
           F4:1 Ab4:.5 G4:.5 C5:2 | B4:2 G4:1.37 _:.63"""
    major="""C4:.75 G4:.25 C5:1.5 G4:.5 F4:1 | D4:1.5 F4:.5 Bb4:1 A4:1 |
             A4:1 C5:1 G4:.5 F4:.5 E4:1 | C4:2.35 _:.65 G3:1 |
             E4:1 A4:.5 B4:.5 C5:1.5 G4:.5 | A4:1 F4:1 G4:1 A4:1 |
             D4:.75 F4:.25 A4:1 F4:.5 D4:.5 A3:1 | B3:1 D4:1 G4:1.45 _:.55"""
    # Work begins with single strokes. The second factory is heard across the river.
    s.n("bass",0,"C2",12.91,.46,shape="arch",attack=.72)
    s.n("cellotrem",1.74,"G2",9.48,.39,shape="arch",attack=.75)
    s.n("viola",6.58,"D3",4.91,.31,shape="rise",attack=.41)
    s.n("viola",11.93,"F3",4.13,.37,shape="rise",attack=.49)
    for b in range(4):
        r=c[b];t=b*4
        s.n("pizz",t,r[1],1.18,.53)
        s.hit("iron",t+.53,.24,0,-5.85,2.24,pan=.47,wet=1.49)
        s.n("bars",t+1.5,r[2],1.86,.35)
        s.hit("tenor",t+2.03,.42,b%2,-2.52,d=1.69)
        if b%2:
            s.hit("iron",t+3.22,.19,1,-8.11,1.47,pan=-.46,wet=1.39)
    s.n("tuba",8.14,"C2",7.66,.44,shape="rise",attack=.53)
    s.n("horn",12,"A3",3.67,.47,shape="rise",attack=.35)
    for b in range(4,8):
        r=c[b];t=b*4
        furnaces(s,t,r,.44+(b-4)*.037,b%4)
        s.n("bass",t,r[0],3.92,.47,shape="rise",attack=.21)
        s.n("bassoon",t,r[1],3.68,.42,shape="arch",attack=.33)
    rumble(s,28,"C3",.54,3.74)
    # Steam. Gently asymmetric theme taken up by a brass choir.
    bed(s,c,8,16,[(8,.61),(11,.54),(13,.65),(16,.60)],
        [("bass",0,.96),("viola",2,.65),("cellotrem",1,.47)],attack=.21)
    s.line("cello",8,wheel,[.77,.69,.76,.63,.80,.74,.78,.71],pan=.24,leg=.986,
        gain=.44,attack=.086,shape="marc")
    s.line("bassoon",8,wheel,[.49,.45,.50,.43,.55,.46,.50,.45],pan=.07,leg=.89,wet=1.16)
    s.line("horn",12,"Ab3:2 Eb3:2 | G3:1 Eb3:1 Bb3:2 | D4:1 Bb3:1 A3:1 F3:1 | G3:1 B3:1 D4:1.27 _:.73",
        [.54,.51,.59,.61],pan=-.24,color=-.14)
    for b in range(8,16):
        t=b*4;r=c[b]
        furnaces(s,t,r,.52,b%4,.92)
        if b in (8,12):
            boom(s,t,.56,pitch=-1.8)
            timp(s,t,r[0],.51)
        if b in (11,15):
            timp(s,t+2,r[0],.43)
            timp(s,t+3.46,r[1],.42)
    s.n("trem",55.67,"Bb4",3.99,.29,shape="rise",attack=.36)
    s.n("trem",60.01,"B4",3.71,.39,shape="rise",attack=.30)
    # The forge answers the intake works, with high string strokes in the gaps.
    bed(s,c,16,24,[(16,.65),(18,.70),(20,.66),(23.77,.76)],
        [("bass",0,.95),("tuba",0,.62),("viola",2,.68)],attack=.16)
    s.line("violin",16,arc,[.72,.69,.75,.77,.82,.71,.76,.71],pan=-.31,leg=1.016)
    s.line("horn",16,"Eb3:1 G3:1 C4:1 Bb3:1 | A3:2 D3:2 | Bb3:1 G3:1 F3:1 Eb3:1 | F3:1 A3:1 C4:1.48 _:.52",
        [.68,.61,.66,.67],pan=-.17,color=-.12)
    s.line("horn",20,"G3:1 C4:1 Eb4:1 G3:1 | F3:1 Bb3:1 A3:1 F3:1 | F3:2 A3:1 C4:1 | B3:1 D4:2 _:1",
        [.64,.69,.71,.68],pan=-.17,color=-.14)
    s.line("trombone",20,"C3:3 G2:1 | Bb2:2 F3:2 | A2:2 F3:1 C3:1 | D3:2.55 _:1.45",
        [.51,.55,.59,.63],pan=.28,shape="marc")
    for b in range(16,24):
        t=b*4;r=c[b]
        furnaces(s,t,r,.62,b%4)
        pulse(s,r,t,[(.25,2,.71),(1.25,3,.79),(1.75,2,.67),(2.75,3,.81),(3.5,2,.78)],.48,"spic",duration=.42,shift=12)
        if b in (16,20):
            boom(s,t,.64,pitch=-2.27)
            silver(s,t,.34)
            rolled(s,t,[r[1],r[2],r[3]],.53,.083,k="piano")
        if b in (17,19,21,23):
            timp(s,t,r[0],.49)
            timp(s,t+2,r[1],.52)
    # Welding arcs. The oboe takes a longer line above three moving rhythms.
    bed(s,c,24,32,[(24,.67),(27,.74),(28,.68),(31,.75),(32,.59)],
        [("bass",0,.94),("cello",1,.68),("viola",2,.65)],attack=.18)
    s.line("oboe",24,"G4:1 Eb5:2 D5:1 | C5:1 Ab4:1 G4:.5 Ab4:.5 C5:1 | Eb5:1.5 D5:.5 C5:1 G4:1 | F4:1 Bb4:1.48 _:.52 F4:1",
        [.68,.65,.74,.63],pan=.13,leg=.953)
    s.line("violin",28,"A4:2 C5:1 F5:1 | Eb5:2 C5:1 Ab4:1 | G4:1 D5:1 C5:2 | B4:1 D5:1 G5:1.38 _:.62",
        [.73,.79,.76,.81],pan=-.39)
    s.line("horn",28,"C4:1 A3:1 F3:2 | Ab3:2 Eb3:1 C4:1 | D4:1 G3:1 C4:2 | B3:1 D4:1 G3:1.32 _:.68",
        [.70,.74,.67,.73],pan=-.21)
    for b in range(24,32):
        t=b*4;r=c[b]
        furnaces(s,t,r,.57,b%4,.80)
        pulse(s,r,t,[(0,2,.84),(.75,3,.67),(1.5,3,.91),(2.5,2,.74),(3.25,3,.83)],.49,"spic",duration=.43,shift=12)
        run(s,"bars",t+.51,[r[1],r[2],r[1]+12],1.,(.39,.27),d=1.41)
        if b in (24,26,28,30):
            timp(s,t,r[0],.51)
        if b in (29,30,31):
            s.n("trem",t,r[3]+12,3.84,.38,shape="rise",attack=.28)
    rumble(s,123.2,"G2",.61,4.61)
    boom(s,128,.68,large=True,pitch=-2.84)
    silver(s,128,.49)
    for b in range(32,36):
        t=b*4;r=c[b]
        furnaces(s,t,r,.67-.049*(b-32),b%4,.84)
        s.n("tuba",t,r[0],3.65,.58,shape="marc")
        s.n("trombone",t,r[1],3.81,.66,shape="ten")
        s.n("cello",t,r[2],3.75,.68,shape="marc")
    s.line("trumpet",32,"C4:1 G4:1 F4:1 Eb4:1 | D4:1 A4:1 F4:2 | Eb4:2 Ab4:1 G4:1 | B3:1 D4:1 G4:1.23 _:.77",
        [.64,.58,.63,.56],pan=-.13,color=-.22)

    # Break in the canteen. The same upward figure appears in the major mode.
    s.line("piano",36,"C4:.75 G4:.25 C5:1.5 G4:.5 F4:1 | E4:1.5 B3:.5 G4:1 D4:1 | A4:1 C5:1 G4:.5 F4:.5 E4:1 | C4:2.72 _:1.28",
        [.57,.47,.58,.52],leg=1.35,wet=1.21,color=-.23)
    s.n("violin",144.27,"G4",6.83,.29,attack=.78,shape="arch")
    s.n("viola",150.9,"E3",4.72,.31,attack=.61,shape="arch")
    s.n("cello",152,"C3",6.55,.37,attack=.53,shape="arch")
    rolled(s,152.06,chord("F3 A3 C4 E4"),.41,.17,d=3.52)
    s.n("bars",156,"C3",3.25,.48,pan=.29)
    s.n("bars",158.13,"G3",2.13,.37,pan=.29)
    bed(s,c,40,48,[(40,.42),(43,.46),(44,.50),(47.9,.57)],
        [("bass",0,.80),("viola",2,.73)],shape="arch",attack=.39)
    s.line("reed",40,"A3:1 F4:1 D4:1 C4:1 | E4:1 B3:1 G3:1 E3:1 | F3:1.5 A3:.5 C4:1 E4:1 | D4:1 B3:1 G3:1.28 _:.72",
        [.53,.49,.55,.46],pan=-.26,leg=.97)
    s.line("solo",44,"C4:1 E4:1 A4:1.5 G4:.5 | B4:1 G4:1 D4:1 F4:1 | E4:1 A4:1 F4:1 C5:1 | B4:1 E4:1 G4:1.4 _:.6",
        [.55,.53,.62,.56],pan=-.18,color=-.23,leg=1.005,attack=.11)
    for b in range(40,48):
        t=b*4;r=c[b]
        s.n("pizz",t,r[1],1.54,.45)
        s.n("pizz",t+1.5,r[2],1.38,.37)
        run(s,"bars",t+.5,[r[1],r[2],r[1]+12],1.,(.34,.28),d=1.41)
        if b>44:
            s.hit("iron",t+3.33,.19,0,-5.6,d=1.31,pan=.41,wet=1.38)
    # Shift change. Workers take the melody back to the shop.
    s.line("cello",48,"D3:1 F3:1 A3:1 C4:1 | G3:2 E3:1 D3:1 | Bb2:1 F3:1 Bb3:1 D4:1 | B3:1 G3:1 D3:1.56 _:.44",
        [.56,.61,.67,.63],pan=.37)
    for b in range(48,52):
        t=b*4;r=c[b]
        s.n("bass",t,r[0],3.88,.54,shape="rise")
        s.n("viola",t,r[2],3.91,.42,shape="arch",attack=.32)
        furnaces(s,t,r,.45+.04*(b-48),b%4)
    rumble(s,204,"G2",.56,3.74)
    bed(s,c,52,60,[(52,.70),(55,.63),(56,.71),(58,.78),(60,.63)],
        [("bass",0,.96),("cellotrem",1,.68),("viola",2,.72)],attack=.25)
    s.line("horn",52,arc,[.67,.69,.73,.75,.77,.71,.79,.74],pan=-.24,color=-.15)
    s.line("violin",52,arc,[.71,.73,.78,.76,.81,.74,.83,.76],pan=-.48,leg=1.012)
    s.line("trombone",56,"C3:2 G2:1 Eb3:1 | F3:1 D3:1 A2:1 Bb2:1 | Eb3:2 C3:1 Ab2:1 | G2:1 B2:1 D3:1.72 _:.28",
        [.63,.61,.66,.64],pan=.24)
    for b in range(52,60):
        r=c[b];t=4*b
        furnaces(s,t,r,.66,b%4,.85)
        pulse(s,r,t,[(.5,2,.69),(1.25,3,.71),(1.75,2,.59),(2.5,3,.85),(3.5,2,.73)],.56,"spic",duration=.41,shift=12)
        if b in (52,56,58):
            boom(s,t,.64,pitch=-2.14)
            timp(s,t,r[0],.58)
            silver(s,t,.36)
        if b>=56:
            s.n("trem",t,r[3]+12,3.71,.46,shape="rise",attack=.41)
    rumble(s,234.18,"G2",.74,5.71)
    # The first production run. Brass and high melody are deliberately not in unison.
    bed(s,c,60,68,[(60,.83),(62,.76),(64,.84),(66,.90),(68,.76)],
        [("bass",0,.95),("cello",1,.79),("viola",2,.69),("tuba",0,.63)],attack=.14)
    s.line("violin",60,major,[.88,.82,.89,.80,.91,.90,.93,.82],
        pan=-.38,leg=1.008,attack=.088)
    s.line("horn",60,"E3:1 G3:1 C4:2 | Bb3:1 F3:1 D4:2 | C4:1 A3:1 F3:1 A3:1 | G3:1 E3:1 C4:1.53 _:.47",
        [.84,.78,.81,.76],pan=-.10,shape="marc")
    s.line("horn",64,"A3:1 E4:1 C4:1 A3:1 | F3:1 A3:1 C4:1 E4:1 | A3:1 D4:1 F4:1 E4:1 | D4:1 B3:1 G3:1.37 _:.63",
        [.88,.83,.90,.80],pan=-.10,shape="marc")
    s.line("trumpet",64,"C4:1 A4:2 G4:1 | F4:1 E4:1 C5:2 | A4:1 F4:1 D5:1 C5:1 | B4:1 D5:1 G4:1.47 _:.53",
        [.64,.69,.72,.68],pan=.13,color=-.14)
    for b in range(60,68):
        r=c[b];t=b*4
        furnaces(s,t,r,.72,b%4,.82)
        s.n("pipes",t,r[1],3.9,.42,attack=.33,shape="arch")
        s.n("trombone",t,r[1],3.87,.58,shape="rise")
        pulse(s,r,t,[(.25,2,.65),(.75,3,.81),(1.5,2,.77),(2.25,3,.68),(2.75,2,.73),(3.5,3,.84)],
            .59,"spic",duration=.42,shift=12)
        if b in (60,64,66):
            boom(s,t,.71,large=True,pitch=-2.18)
            timp(s,t,r[0],.75)
            s.hit("clash",t,.50,1,-1.48,d=5.26)
        else:
            timp(s,t+1.5,r[1],.51)
            timp(s,t+3,r[0],.62)
        rolled(s,t,[r[1]+12,r[2]+12,r[3]+12],.46,.089,d=2.63)
    # Rush of steam and a long, open cadence. One machine still turning.
    s.line("violin",68,"E5:2 C5:1 G4:1 | A4:1 F5:1 C5:1 A4:1 | Bb4:1 D5:1 F5:1 D5:1 | B4:1 G4:1 D5:1 G5:1 | E5:2.97 _:1.03",
        [.78,.81,.84,.81,.74],pan=-.42)
    s.line("horn",68,"C4:2 G3:2 | F3:1 A3:1 C4:2 | F4:1 D4:1 Bb3:1 F3:1 | G3:1 B3:1 D4:1 G3:1 | C4:3.2 _:.8",
        [.75,.79,.78,.80,.71],pan=-.22)
    for b in range(68,72):
        r=c[b];t=4*b
        furnaces(s,t,r,.62-(b-68)*.045,b%4)
        s.n("bass",t,r[0],3.91,.68,shape="ten")
        s.n("viola",t,r[2],3.88,.57,shape="rise")
        s.n("cello",t,r[1],3.89,.59,shape="arch")
        timp(s,t,r[0],.52)
    boom(s,288,.64,pitch=-2.25)
    silver(s,288,.48)
    s.n("bass",288.02,"C2",9.12,.57,shape="fall",pan=.09)
    s.n("cello",288.1,"G2",10.41,.44,shape="fall")
    for t,p,v in ((288,"C3",.54),(289.5,"E3",.44),(291,"G3",.39),(292,"C4",.46),
                  (293.5,"G3",.37),(295,"E3",.36),(296,"C3",.41),(297.5,"D3",.35)):
        s.n("bars",t,p,2.26,v,wet=1.26)
    s.hit("iron",290.61,.24,0,-5.81,d=2.46,pan=.45)
    s.hit("iron",295.58,.18,0,-8.01,d=2.29,pan=-.40)
    rolled(s,300,chord("C3 G3 D4 E4"),.42,.077,k="piano",d=3.48,wet=1.51)
    return s


if __name__=="__main__":
    write_score(forge())
