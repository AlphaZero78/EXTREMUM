"""The Pole. Seven nights without interruption; climaxes converge on the station."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings
from score_station import REPRISE


def furnace(s, t, r, weight, turn, both=True):
    """A 3+3+2 cell is passed back and forth across the string sections."""
    a=[(0,1,1),(.5,1,.58),(1,2,.68),(1.5,1,.94),(2,2,.66),(2.5,1,.56),(3,2,.91),(3.5,1,.61)]
    if turn==1:
        a[4:]=[(2,1,.71),(2.5,2,.79),(2.75,2,.53),(3,1,.91),(3.75,2,.62)]
    elif turn==2:
        a[1:3]=[(.75,2,.74),(1,1,.65)]
        a[-2:]=[(3,1,.94),(3.25,1,.59),(3.5,2,.70)]
    elif turn==3:
        a=[(0,1,1),(.5,1,.52),(1,1,.72),(1.5,2,.94),(2,1,.63),(2.5,1,.71),(3,1,.95)]
    pulse(s,r,t,a,weight,"short",duration=.51)
    if both:
        upper=[(.25,2,.78),(.75,3,.82),(1.25,2,.70),(1.75,3,1),(2.25,2,.68),(2.75,1,.75),
               (3.25,3,.82),(3.75,2,.77)]
        if turn in (1,3): upper=upper[::2]+[(1.5,3,.86),(3,2,.90)]
        pulse(s,r,t,upper,weight*.82,"spic",duration=.39,shift=12)
        if turn==3:
            run(s,"spic",t+3.22,[r[1]+24,r[2]+12,r[3]+12],.25,(.40*weight,.88*weight),d=.49)


def thunder(s,t,r,w):
    boom(s,t,w,large=True,pitch=-3.31)
    timp(s,t,r[0],w*1.06,d=2.88)
    s.hit("tenor",t-.014,w*.87,5,-1.86,2.1)
    s.hit("clash",t+.017,w*.73,1,-2.25,5.87)
    s.n("piano",t,r[0]+12,2.51,w*.81,wet=1.29)
    s.n("piano",t+.033,r[1]+12,2.57,w*.72,wet=1.28)


def ascent(s,t,w):
    rumble(s,t,"A2",w,7.92)
    s.hit("cym",t-.21,w*.61,2,-1.12,9.22,shape="hush")
    for i in range(10):
        v=w*(.18+.052*i)
        s.hit("tenor",t+4+i*.375,v,2+(i%2),-2.75+(i%2)*.35,1.08)


def pole():
    # 07 • 极点。Keep time through the final seven nights.
    s=Score("pole",80,[(0,65),(4,73),(8,81),(12,87),(16,91),(19.85,78),
        (20,96),(24,100),(28,106),(30,102),(31.7,70),(32,57),(35,61),(38,65),
        (40,76),(44,85),(48,98),(50.5,106),(51.7,72),(52,86),(56,91),(60,99),
        (63.85,80),(64,89),(68,92),(71,83),(73,74),(75.4,56),(76,54),(79,45)],
        75849,hall=1.09,tail=3.26,lufs=-18.20)
    c=voicings(s,"""
    D2 A2 D3 E4 | D2 A2 Eb3 A3 | D2 A2 F3 C4 | D2 Bb2 Eb3 A3
    D2 A2 F3 A3 | Eb2 Bb2 G3 D4 | D2 G2 Bb3 E4 | A1 E3 G3 C#4
    D2 A2 F3 E4 | D2 A2 F3 C4 | Bb1 F2 A3 D4 | G1 D3 Bb3 E4
    Eb2 Bb2 G3 D4 | F1 C3 A3 G4 | A1 E3 G3 D4 | A1 E3 G3 C#4
    D2 A2 F3 C4 | Eb2 Bb2 G3 D4 | G1 D3 Bb3 F4 | A1 E3 G3 C#4
    D2 A2 F3 A3 | C2 G2 E3 D4 | Bb1 F2 D3 A3 | A1 E3 G3 C#4
    G1 D3 Bb3 F4 | D2 A2 F3 E4 | Eb2 Bb2 G3 D4 | A1 E3 G3 D4
    Bb1 F2 D3 A3 | Eb2 Bb2 G3 D4 | E2 B2 G3 Bb3 | A1 E3 G3 C#4
    D2 A2 F3 E4 | D2 A2 E3 A3 | Bb1 F2 A3 D4 | A1 E3 G3 C#4
    G1 D3 Bb3 E4 | F1 C3 A3 C4 | Eb2 Bb2 G3 D4 | A1 E3 G3 C#4
    D2 A2 D3 E4 | D2 A2 F3 A3 | D2 G2 Bb3 D4 | D2 A2 G3 C#4
    Bb1 F2 D3 A3 | C2 G2 E3 D4 | D2 A2 F3 E4 | F2 C3 A3 G4
    G1 D3 Bb3 F4 | Bb1 F2 A3 D4 | A1 E3 G3 D4 | A1 E3 G3 C#4
    D2 A2 F3 A3 | Bb1 F2 A3 D4 | G1 D3 Bb3 F4 | A1 E3 A3 D4
    G1 D3 Bb3 F4 | F2 C3 A3 E4 | A1 E3 G3 E4 | D2 A2 F3 A3
    Bb1 F2 A3 D4 | C2 G2 E3 D4 | Eb2 Bb2 G3 D4 | A1 E3 G3 C#4
    D2 A2 F3 E4 | Eb2 Bb2 G3 D4 | Bb1 F2 A3 D4 | A1 E3 G3 C#4
    G1 D3 Bb3 F4 | Bb1 F2 D3 A3 | D2 A2 F3 E4 | C2 G2 E3 D4
    Bb1 F2 A3 D4 | Eb2 Bb2 G3 D4 | A1 E3 G3 C#4 | D2 A2 D3 E4
    D2 A2 F3 E4 | D2 A2 E3 A3 | D2 A2 F3 D4 | D2 A2 D3 A3
    """)
    # I. Wind at the pass. Organ pipes and tremolo strings before the first note.
    boom(s,.05,.58,large=True,pitch=-4.65)
    s.hit("gong",.12,.43,1,-5.2,12.,shape="fall",wet=1.55)
    s.n("pipes",.01,"D3",14.91,.49,shape="arch",attack=.94,wet=1.25)
    s.n("pipes",.46,"A3",13.45,.37,shape="arch",attack=.73,wet=1.32)
    s.n("bass",.17,"D2",12.35,.61,attack=.45,shape="ten",pan=.01)
    s.n("cellotrem",.51,"A2",10.22,.53,attack=.55,shape="arch")
    s.n("violin",.20,"E5",3.75,.34,attack=.83,shape="arch",tune=3)
    s.n("trem",3.42,"Eb5",5.5,.36,attack=.95,shape="hush",tune=-3)
    s.n("trem",5.86,"D5",6.98,.41,attack=1.,shape="arch",pan=.26)
    s.n("trem",9.12,"C6",5.12,.32,attack=.71,shape="hush",pan=-.48)
    s.n("tuba",8,"D2",6.93,.48,shape="rise",attack=.57)
    s.n("trombone",12.01,"Eb3",3.76,.51,shape="rise",attack=.42)
    s.hit("cym",7.05,.28,2,-4.76,8.43,shape="hush")
    for t,p,v in ((1.5,"E4",.36),(5.1,"Eb4",.44),(8.14,"D4",.49),(11,"C4",.49),
                  (12.24,"Eb4",.52),(13.7,"Bb3",.45)):
        s.n("piano",t,p,3.18,v,color=-.20,wet=1.46)
    bed(s,c,4,8,[(4,.57),(6,.63),(8,.71)],
        [("bass",0,.89),("viola",2,.66),("cellotrem",1,.68)],attack=.36,shape="arch")
    s.line("horn",4,"D3:2 A3:1 E3:1 | Eb3:2 Bb3:1 G3:1 | D4:1.5 Bb3:.5 G3:1 E3:1 | A3:2.54 _:1.46",
        [.61,.60,.70,.62],pan=-.24,color=-.19,wet=1.22)
    s.line("trombone",4,"A2:2 D3:2 | Bb2:3 G2:1 | G2:1 D3:1 E3:1 G3:1 | E3:2.4 _:1.6",
        [.49,.53,.61,.57],pan=.27,color=-.18)
    for b in range(4,8):
        t=4*b;r=c[b]
        s.n("piano",t,r[0]+12,2.6,.55)
        s.n("short",t,r[1],.68,.50)
        s.n("short",t+1.5,r[1],.55,.43)
        s.n("short",t+3,r[2],.47,.42)
        if b in (4,6): timp(s,t,r[0],.51)
    rumble(s,27.32,"A2",.68,4.6)
    
    # II. The last train. A moving horn choir against a broken pedal.
    bed(s,c,8,16,[(8,.65),(10,.71),(13,.75),(16,.68)],
        [("bass",0,1.),("tuba",0,.68),("viola",2,.72),("violin",3,.58)],attack=.18)
    s.line("cello",8,"D3:1 F3:1 A3:1.5 C4:.5 | F4:2 E4:1 D4:1 | C4:1 A3:1 D4:2 | Bb3:1 G3:1 E3:1.35 _:.65",
        [.68,.79,.72,.69],pan=.28,leg=1.008)
    s.line("cello",12,"Eb3:1.5 Bb3:.5 D4:1 Eb4:1 | C4:1 F4:2 E4:1 | D4:1 G3:1 A3:1 D4:1 | C#4:2.83 _:1.17",
        [.78,.83,.86,.77],pan=.28,leg=1.013)
    s.line("horn",10,"D4:3 Bb3:1 | G3:1.5 E3:.5 D3:1.55 _:.45 | G3:2 Bb3:1 D4:1 | A3:1 C4:2 A3:1 | E4:2 D4:2 | C#4:2.8 _:1.2",
        [.52,.65,.72,.74,.81,.76],pan=-.25)
    s.line("trumpet",12,"_:1 G4:1 Bb4:2 | F4:1 A4:3 | A4:2.65 _:1.35 | E4:1.67 _:2.33",
        [.49,.52,.59,.49],color=-.30,pan=-.05,wet=1.31)
    for b in range(8,16):
        t=4*b;r=c[b]
        furnace(s,t,r,.47+(b-8)*.025,b%4,b>=12)
        if b in (8,12):
            thunder(s,t,r,.64)
        else:
            timp(s,t+1.5,r[0],.49)
            s.hit("tenor",t+3,.51,2+b%2,-3.17,d=1.44)
    s.n("trem",56,"A5",6.92,.35,shape="rise",attack=.71)
    s.n("trem",59,"E5",4.43,.47,shape="rise",attack=.66,pan=.24)
    bed(s,c,16,20,[(16,.72),(18,.78),(20,.67)], [("bass",0,.98),("cello",1,.78),("viola",2,.74)])
    s.line("violin",16,"F4:1 A4:1 D5:1 E5:1 | G5:1 Eb5:1 D5:1 Bb4:1 | G4:1.5 D5:.5 Bb4:1 F4:1 | E4:1.5 C#5:.5 A4:1.38 _:.62",
        [.76,.87,.82,.77],pan=-.41)
    s.line("horn",16,"D3:2 A3:2 | Bb3:1 G3:1 Eb3:2 | D3:1 G3:1 Bb3:1 D4:1 | C#4:2.35 _:1.65",
        [.76,.71,.82,.74],shape="marc",pan=-.18)
    for b in range(16,20):
        t=4*b;r=c[b]
        furnace(s,t,r,.69,b%4,True)
        s.n("trombone",t,r[1],3.8,.71,shape="rise",pan=.17)
        timp(s,t,r[0],.61)
        if b in (16,18): boom(s,t,.65,pitch=-2.65)
    ascent(s,72,.77)

    # III. State of emergency. The bowed eighths become sixteenth-note answers.
    bed(s,c,20,28,[(20,.79),(23,.74),(26,.84),(28,.81)],
        [("bass",0,1.),("viola",2,.71),("tuba",0,.67),("trombone",1,.75)],attack=.13)
    s.line("violin",20,"A4:1.5 F4:.5 D5:1 E5:1 | G5:1 E5:.5 D5:.5 C5:1 G4:1 | F4:1 D5:1 A4:.5 Bb4:.5 D5:1 | C#5:2 A4:1 E5:1",
        [.87,.82,.91,.87],leg=1.016,pan=-.37)
    s.line("violin",24,"F5:1.5 G5:.5 D5:1 Bb4:1 | A4:1 F5:1 E5:1 D5:1 | G5:1.5 F5:.5 Eb5:1 D5:1 | C#5:2 E5:1 A5:1",
        [.92,.84,.94,.88],leg=1.009,pan=-.37)
    s.line("cello",20,"F3:1 A3:1 D4:2 | E4:2 C4:1 G3:1 | F3:1 Bb3:1 D4:1 A3:1 | E3:1 G3:1 C#4:1 A3:1",
        [.74,.77,.78,.68],pan=.29)
    s.line("cello",24,"D4:1 G3:1 Bb3:2 | D4:1 F4:1 D4:2 | Eb4:1 Bb3:1 D4:1 G3:1 | A3:2 C#4:1.61 _:.39",
        [.80,.82,.86,.78],pan=.30)
    s.line("horn",20,"D4:3 F3:1 | G3:2 E3:1.64 _:.36 | F3:1 A3:1 Bb3:1 D4:1 | C#4:2.5 _:1.5",
        [.74,.66,.80,.74],pan=-.16)
    s.line("horn",24,"G3:2 D4:2 | F4:2 E4:1 D4:1 | Bb3:1 Eb4:2.32 _:.68 | E4:1 D4:1 A3:2",
        [.83,.89,.83,.81],pan=-.17)
    for b in range(20,28):
        t=4*b;r=c[b]
        furnace(s,t,r,.76,b%4,True)
        if b in (20,24):
            thunder(s,t,r,.78)
        else:
            boom(s,t,.57,pitch=-1.77)
        timp(s,t+1.5,r[0],.62)
        timp(s,t+3,r[1],.64)
        s.hit("tenor",t+3.53,.55,2+b%2,-1.97,d=1.51)
        if b in (22,23,26,27):
            s.n("trem",t,r[3]+12,3.74,.47,shape="rise",pan=.12,attack=.31)
    for b in range(28,32):
        t=b*4;r=c[b]
        length=3.94 if b<31 else 2.27
        s.n("bass",t,r[0],length,.84,shape="marc")
        s.n("cellotrem",t,r[1],length,.61,shape="rise")
        s.n("trombone",t,r[1],length,.80,shape="marc")
        s.n("horn",t,r[2],length,.76,shape="rise")
        s.n("trem",t,r[3]+12,length,.68,shape="arch")
        if b<31: furnace(s,t,r,.77,b%4,True)
        timp(s,t,r[0],.77)
    s.line("violin",28,"F5:2 D5:1 A4:1 | Eb5:2 D5:1 Bb4:1 | G4:1 E5:1 Bb4:1 G5:1 | E5:2.26 _:1.74",
        [.88,.87,.92,.79],pan=-.42)
    s.line("trumpet",28,"Bb3:1 D4:1 F4:2 | G4:2 Bb4:2 | E4:1 G4:1 D5:2 | C#5:2.21 _:1.79",
        [.67,.66,.71,.64],pan=.10,color=-.17)
    rumble(s,119.76,"A2",.72,4.19)
    boom(s,124,.80,large=True,pitch=-3.71)
    gong(s,124.02,.46,large=True)

    # IV. From the shelter: an answer to The Returned Ticket.
    s.n("cello",128.18,"D3",7.57,.46,attack=.71,shape="arch",wet=1.38)
    s.n("violin",128.52,"A4",6.89,.21,attack=.80,shape="arch",pan=-.48)
    s.n("pipes",128.11,"D3",8.02,.21,attack=.61,shape="arch")
    s.line("piano",32,"E4:.75 C4:.25 B3:1.24 _:.26 A3:.5 _:1 | B3:2 E3:1 _:1 | D4:2 F4:1 A4:1 | G4:1 E4:2 _:1",
        [.63,.51,.64,.57],leg=1.71,wet=1.35)
    s.line("solo",34,"_:1 D4:1 E4:1 F4:1 | E4:1 C#4:1 A3:1.45 _:.55 | Bb3:2 D4:1 F4:1 | G4:1 F4:2 E4:1 | Eb4:1 G4:1 Bb4:2 | A4:2.76 _:1.24",
        [.51,.55,.59,.63,.73,.58],pan=-.14,leg=1.011,attack=.14,color=-.20)
    s.line("bassoon",36,"G2:1 Bb2:1 D3:2 | F3:1 C3:2 A2:1 | G2:1 Eb3:1 D3:1 G2:1 | A2:2.6 _:1.4",
        [.44,.47,.52,.49],pan=.21,shape="arch")
    for b in range(34,40):
        t=4*b;r=c[b]
        s.n("bass",t,r[0],3.9,.45,shape="arch",attack=.55)
        s.n("piano",t,r[1],3.2,.48,color=-.17)
        s.n("viola",t+.09,r[2],3.71,.37,shape="arch",attack=.48,pan=.31)
        if b>35:
            s.n("harp",t+2.5,r[3]+12,2.11,.34,wet=1.26)
    s.n("trem",155.33,"E5",4.51,.26,shape="rise",attack=.76)
    s.n("trem",156.04,"A4",3.93,.34,shape="rise",attack=.46,pan=.31)
    s.hit("gong",157.8,.24,0,-4.2,8.,shape="fall")

    # V. Pumps restart. Four groups enter on four staggered pulses.
    bed(s,c,40,44,[(40,.47),(42,.51),(44,.64)],
        [("bass",0,1.),("viola",2,.69),("violin",3,.56)],shape="rise",attack=.33)
    s.line("cello",40,"D3:2 A3:1 E3:1 | F3:1.5 G3:.5 A3:1 D4:1 | Bb3:1 G3:1 D4:1 F4:1 | E4:1 C#4:1 A3:1.33 _:.67",
        [.58,.64,.73,.69],pan=.25,leg=1.017)
    s.line("horn",42,"G3:2 D4:1 Bb3:1 | A3:2.53 _:1.47",[.54,.61],pan=-.26,shape="rise")
    for b in range(40,44):
        t=b*4;r=c[b]
        v=.42+.043*(b-40)
        pulse(s,r,t,[(0,1,1),(1,1,.76),(1.5,2,.92),(2.5,1,.71),(3,2,.84)],v)
        if b>=41:
            pulse(s,r,t,[(.5,1,.66),(2,2,.72),(3.5,1,.81)],v*.83,"pizz",duration=.82)
        if b>=42:
            s.n("trombone",t,r[1],3.75,v,shape="rise",attack=.34)
            timp(s,t,r[0],v,d=2.)
        if b>=43:
            s.hit("tenor",t+1.5,.47,2,-2.32,d=1.46)
            s.hit("tenor",t+3,.51,3,-2.15,d=1.39)
    bed(s,c,44,52,[(44,.63),(46,.70),(49,.81),(51.8,.64)],
        [("bass",0,.94),("cellotrem",1,.75),("viola",2,.67)],shape="ten",attack=.16)
    s.line("horn",44,"Bb3:1 F3:1 A3:1 D4:1 | C4:1.5 G3:.5 E3:1.26 _:.74 | D3:1 F3:1 A3:1 D4:1 | C4:2 A3:1.5 _:.5",
        [.76,.75,.79,.81],pan=-.17)
    s.line("horn",48,"D4:1 Bb3:1 G3:1 F3:1 | F3:1 A3:1 D4:1 F4:1 | E4:1.5 D4:.5 A3:1 E3:1 | C#4:1.82 _:2.18",
        [.81,.88,.83,.76],pan=-.17)
    s.line("violin",44,"F4:2 A4:1 Bb4:1 | G4:1 E4:1 C5:2 | A4:1 F4:1 D5:1 E5:1 | F5:2 E5:1 C5:1",
        [.62,.67,.76,.78],pan=-.39)
    s.line("violin",48,"Bb4:1 G4:1 D5:1 F5:1 | A5:1 G5:1 F5:1 D5:1 | A4:1 D5:1 E5:1 G5:1 | E5:1.82 _:2.18",
        [.78,.86,.80,.74],pan=-.39)
    for b in range(44,51):
        t=b*4;r=c[b];v=draw(b,[(44,.59),(47,.69),(50,.81)])
        furnace(s,t,r,v,b%4,b>=46)
        s.n("trombone",t,r[1],3.76,.80*v,shape="rise")
        s.n("tuba",t,r[0],3.83,.69*v,shape="ten")
        if b%2==0:
            boom(s,t,.94*v,pitch=-2.11)
            timp(s,t,r[0],.91*v,d=2.8)
        else:
            timp(s,t+1.5,r[0],.85*v)
            timp(s,t+3,r[1],.86*v)
        if b>=48:
            s.n("trem",t,r[3]+12,3.74,v*.72,shape="rise",pan=.25,attack=.19)
    rumble(s,198,"A2",.79,5.96)
    boom(s,204,.69,pitch=-3.2)
    s.n("piano",206.35,"A3",2.1,.52,wet=1.47)
    s.n("piano",207.01,"C#4",1.83,.42,wet=1.45)

    # VI. Lights, twenty years later. The signal now rings through massed brass.
    bed(s,c,52,60,[(52,.89),(54,.84),(56,.93),(58,.91),(60,.75)],
        [("bass",0,1.),("viola",2,.71),("tuba",0,.69),("trombone",1,.74)],attack=.13)
    s.line("violin",52,REPRISE,[1.06,.92,1.01,.92,1.08,.95,1.04,.94],
        oct=1,pan=-.31,gain=1.09,leg=1.012)
    s.line("horn",52,REPRISE,[1.01,.88,.96,.91,1.04,.94,.97,.87],
        pan=-.05,gain=1.,leg=.99)
    s.line("trumpet",52,"D4:2 A4:1 F4:1 | D4:2 F4:1.56 _:.44 | Bb3:1 D4:1 G4:2 | E4:2.54 _:1.46",
        [.72,.62,.74,.68],pan=-.17,color=-.22)
    s.line("trumpet",56,"D4:1 G4:1 Bb4:1 A4:1 | F4:1 C5:1 A4:1 G4:1 | E4:1 G4:1 C#5:1 E5:1 | D5:3.18 _:.82",
        [.69,.72,.78,.73],pan=-.17,color=-.10)
    s.line("cello",52,"F3:1 A3:1 D4:1 F4:1 | D4:2 A3:1 F3:1 | G3:1 Bb3:1 D4:1 F4:1 | E4:1 C#4:1 A3:1.57 _:.43",
        [.81,.77,.84,.78],pan=.31)
    s.line("cello",56,"G3:1 F3:1 D4:1 Bb3:1 | C4:2 A3:1 C4:1 | D4:1 E4:1 G3:1 C#4:1 | D4:2 A3:1.54 _:.46",
        [.78,.76,.83,.77],pan=.31)
    for b in range(52,60):
        t=b*4;r=c[b]
        furnace(s,t,r,.77,b%4,True)
        s.n("pipes",t,[r[1],r[2]+12],3.97,.52,shape="ten",attack=.26)
        if b in (52,56,59):
            thunder(s,t,r,.83)
        elif b in (53,57,58):
            timp(s,t,r[0],.68)
            s.hit("tenor",t+1.5,.65,4,-2.8,d=1.38)
            s.hit("tenor",t+3,.61,5,-2.7,d=1.31)
        else:
            boom(s,t,.70,pitch=-2.4)
            timp(s,t+3,r[1],.63)
        if b in (53,55,57):
            s.n("trem",t,r[3]+12,3.85,.55,shape="rise",pan=.28,attack=.27)
    bed(s,c,60,64,[(60,.77),(62,.86),(64,.74)],
        [("bass",0,.95),("viola",2,.74),("cellotrem",1,.68)],shape="rise",attack=.17)
    s.line("violin",60,"F5:1 D5:1 A5:2 | G5:1 E5:1 D5:1 C5:1 | Eb5:1.5 G5:.5 D5:1 Bb4:1 | C#5:2 E5:1.23 _:.77",
        [.88,.82,.87,.79],pan=-.35)
    s.line("horn",60,"D4:1 F4:1 A3:2 | C4:1 G3:1 E3:1 G3:1 | Bb3:1 G3:1 Eb4:1 D4:1 | E4:1.5 C#4:.5 A3:1.3 _:.7",
        [.83,.79,.85,.79],pan=-.11)
    for b in range(60,64):
        t=b*4;r=c[b]
        furnace(s,t,r,.71,b%4,True)
        s.n("trombone",t,r[1],3.77,.72,shape="marc")
        timp(s,t,r[0],.70)
    ascent(s,248,.87)

    # VII. Every boiler in service. Resolve the inner lines in descending pairs.
    bed(s,c,64,72,[(64,.92),(66,.83),(68,.97),(70,.88),(72,.77)],
        [("bass",0,1.),("tuba",0,.75),("viola",2,.78),("trombone",1,.83)],attack=.11)
    s.line("violin",64,"D5:1.5 A5:.5 G5:1 F5:1 | G5:1 F5:.5 Eb5:.5 D5:1 Bb4:1 | D5:1 F5:1 C5:1 Bb4:1 | A4:1 E5:1 G5:1 E5:1",
        [1.07,.98,1.,.94],pan=-.39,leg=1.009,gain=1.14)
    s.line("violin",68,"Bb5:1 A5:1 G5:1 D5:1 | F5:2 D5:1 Bb4:1 | A4:1 D5:1 F5:1 A5:1 | G5:2 E5:1 C5:1",
        [1.11,1.,1.09,.98],pan=-.39,leg=1.007,gain=.96)
    s.line("horn",64,"D4:1 F4:1 A3:1 D4:1 | Eb4:1.5 D4:.5 G3:2 | F3:1 D4:1 F4:2 | E4:1 C#4:1 A3:1.5 _:.5",
        [.96,.88,.95,.90],pan=-.12)
    s.line("horn",68,"G4:1 D4:1 Bb3:1 F4:1 | D4:1 Bb3:1 A3:1 F3:1 | D4:1.5 A4:.5 E4:1 F4:1 | E4:1 G3:1 C4:1 E4:1",
        [1.,.93,1.01,.90],pan=-.12)
    s.line("cello",64,"A3:1 D4:1 F4:1 A3:1 | G3:1 D4:1 Bb3:1 G3:1 | F3:1 Bb3:1 A3:2 | E3:1 A3:1 C#4:1 E4:1",
        [.85,.82,.88,.84],pan=.38)
    s.line("cello",68,"D4:1 Bb3:1 G3:2 | F3:1 A3:1 D4:2 | F4:1 E4:1 D4:1 A3:1 | G3:1 E4:1 D4:1 G3:1",
        [.87,.86,.89,.84],pan=.38)
    s.line("trumpet",68,"G4:2 Bb4:1 G4:1 | F4:1 D4:1 F4:2 | A4:2 D5:1 F5:1 | E5:1 C5:1 G4:1.4 _:.6",
        [.80,.74,.78,.71],pan=.10,color=-.12)
    for b in range(64,72):
        r=c[b];t=b*4
        furnace(s,t,r,.81,b%4,True)
        s.n("pipes",t,[r[1],r[2]+12],3.94,.58,shape="ten",attack=.25)
        s.n("violin",t,r[3]+12,3.81,.58,shape="rise",attack=.19,pan=.11,alternate=1,tune=-4.)
        if b in (64,68,70):
            thunder(s,t,r,.86)
        else:
            boom(s,t,.64,pitch=-2.)
            timp(s,t+1.5,r[0],.64)
            timp(s,t+3,r[1],.74)
    bed(s,c,72,76,[(72,.85),(74,.97),(75.95,.51)],
        [("bass",0,1.),("cello",1,.74),("viola",2,.78),("tuba",0,.70)],shape="marc",attack=.15)
    s.line("violin",72,"D5:2 F5:1 A5:1 | G5:1 Eb5:1 D5:1 Bb4:1 | C#5:1 D5:1 E5:1 G5:1 | D5:3.13 _:.87",
        [.96,.91,1.,.89],pan=-.36)
    s.line("horn",72,"Bb3:1 D4:1 F4:2 | G4:1 Eb4:1 Bb3:1 G3:1 | A3:1 C#4:1 E4:1 A3:1 | D4:3.11 _:.89",
        [.92,.89,.95,.85],pan=-.21)
    s.line("trombone",72,"F3:2 D3:2 | Eb3:2 Bb2:2 | E3:2 G3:1 A2:1 | D3:3.14 _:.86",
        [.81,.80,.87,.74],pan=.21)
    for b in (72,73,74):
        t=b*4;r=c[b]
        pulse(s,r,t,[(0,1,1),(.5,1,.65),(1,2,.81),(1.5,1,.65),(2,2,.90),(2.5,1,.71),(3,1,.88)],.75)
        timp(s,t,r[0],.75)
        s.n("pipes",t,[r[1],r[2]+12],3.98,.58,shape="rise",attack=.26)
    ascent(s,292,.91)
    thunder(s,300,c[75],.89)
    gong(s,300.14,.56,large=True)
    s.n("pipes",300,chord("D3 A3 D4 A4"),4.26,.59,shape="fall",attack=.18)
    # One lamp still lit. Whether it was enough is deliberately left unanswered.
    s.n("cello",304,"D3",9.51,.42,shape="arch",attack=.73)
    s.n("viola",304.32,"A3",8.61,.27,shape="arch",attack=.72)
    s.n("violin",307.17,"E5",5.44,.22,shape="arch",attack=.83,wet=1.33)
    s.n("bass",311.8,"D2",6.32,.39,shape="arch",attack=.67)
    for t,p,v in ((304.4,"D4",.51),(306,"A4",.46),(306.7,"E4",.42),(307.79,"F4",.49),
                  (312.05,"D3",.40),(312.17,"A3",.38),(312.36,"D4",.39),(316.09,"E4",.29)):
        s.n("piano",t,p,3.55,v,wet=1.54,color=-.21)
    return s


if __name__=="__main__":
    write_score(pole())
