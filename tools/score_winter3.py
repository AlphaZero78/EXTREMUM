"""A seven-pulse shipping schedule in 2+2+3, with an ostinato that keeps changing hands."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, rolled, run, pulse, gong, boom, rumble, timp, silver, voicings


def winter3():
    # 12 • 风向变了
    s=Score("winter3",58,[(0,126),(4,138),(8,145),(12,148),(16,153),(20,162),
        (24,157),(26,149),(28,128),(32,113),(35,116),(36,133),(40,148),(44,160),
        (48,164),(51,153),(53,142),(56,119),(57.5,97)],1004,meter=7,
        hall=1.09,tail=2.40,lufs=-19.54)
    c=voicings(s,"""
    G1 D3 G3 A3 | G1 D3 Ab3 D4 | G1 D3 Bb3 E4 | G1 D3 A3 D4
    G1 D3 Bb3 F4 | F1 C3 A3 Eb4 | Eb2 Bb2 G3 D4 | D2 A2 F#3 C4
    C2 G2 Eb3 D4 | Bb1 F2 D3 A3 | Ab1 Eb3 C4 G4 | D2 A2 F#3 C4
    G1 D3 Bb3 F4 | F1 C3 A3 Eb4 | Eb2 Bb2 G3 D4 | D2 A2 F#3 C4
    C2 G2 Eb3 D4 | Bb1 F2 D3 A3 | Ab1 Eb3 C4 G4 | D2 A2 F#3 C4
    Eb2 Bb2 G3 D4 | D2 A2 F#3 C4 | G1 D3 Bb3 F4 | F1 C3 A3 Eb4
    Ab1 Eb3 C4 G4 | Eb2 Bb2 G3 D4 | D2 A2 G3 C4 | D2 A2 F#3 C4
    G1 D3 Bb3 F4 | G1 D3 C4 G4 | Bb1 F2 D3 A3 | F1 C3 A3 Eb4
    Eb2 Bb2 G3 D4 | C2 G2 Eb3 D4 | Ab1 Eb3 C4 G4 | D2 A2 F#3 C4
    G1 D3 Bb3 F4 | Ab1 Eb3 C4 G4 | Bb1 F2 D3 A3 | D2 A2 F#3 C4
    C2 G2 Eb3 D4 | Bb1 F2 D3 A3 | Ab1 Eb3 C4 G4 | D2 A2 F#3 C4
    G1 D3 Bb3 F4 | F1 C3 A3 Eb4 | Eb2 Bb2 G3 D4 | D2 A2 F#3 C4
    C2 G2 Eb3 D4 | Bb1 F2 D3 A3 | Ab1 Eb3 C4 G4 | D2 A2 F#3 C4
    G1 D3 Bb3 F4 | F1 C3 A3 Eb4 | Eb2 Bb2 G3 D4 | D2 A2 F#3 C4
    G1 D3 Ab3 D4 | G1 D3 G3 A3
    """)
    warning="""G3:2 D4:2 Bb3:1 A3:1 G3:1 | F3:2 A3:1 C4:1 Eb4:2 C4:1 |
               D4:2 Bb3:2 G3:2 Eb3:1 | F#3:2 A3:2 D3:2 _:1 |
               Eb3:2 C4:2 G3:1 Eb3:1 D3:1 | F3:1 Bb3:1 D4:2 C4:1 A3:2 |
               Ab3:2 G3:1 Eb3:1 C4:2 Ab3:1 | A3:2 F#3:2 D3:1.43 _:1.57"""
    # Compass vane. A soft frame on the first beat, no other metric reference.
    s.n("bass",.02,"G1",16.25,.53,shape="arch",attack=.80,pan=.06)
    s.n("cellotrem",2.05,"D3",10.49,.32,shape="arch",attack=1.12)
    s.n("trem",4.5,"A4",9.48,.29,shape="arch",attack=.86,pan=-.37)
    s.n("trem",7.42,"Ab4",9.86,.26,shape="arch",attack=.97,pan=.22)
    s.n("reed",13.91,"Bb3",5.76,.41,shape="arch",attack=.45)
    s.n("reed",20.94,"A3",6.12,.48,shape="arch",attack=.59)
    for b in range(4):
        t=b*7;r=c[b]
        s.hit("tenor",t,.33,b%2,-3.12,d=3.4,wet=1.43)
        s.n("bars",t+2,r[2],2.04,.34,pan=.24)
        s.n("bars",t+4,r[1],2.57,.42,pan=.32)
        s.n("piano",t+6,r[3],2.77,.38,pan=-.23)
        if b==3:
            rumble(s,t+2.1,"D3",.38,4.53)
    # One lamp seen through blowing snow.
    bed(s,c,4,12,[(4,.47),(6,.40),(9,.55),(12,.44)],
        [("bass",0,.91),("viola",2,.57)],attack=.34,shape="arch")
    s.line("bassoon",4,warning,[.69,.64,.68,.61,.72,.69,.73,.62],pan=.11,leg=.951)
    s.line("solo",8,"G4:2 Eb4:2 C4:2 _:1 | Bb3:4 D4:3 | Eb4:2 C5:2 G4:3 | F#4:4 _:3",
        [.39,.41,.44,.37],pan=-.32,shape="arch",attack=.29,color=-.28)
    for b in range(4,12):
        t=b*7;r=c[b]
        pulse(s,r,t,[(0,1,1),(2,1,.74),(4,2,.89),(6,1,.54)],.44,"pizz",duration=1.28)
        s.n("bars",t+2,r[2],2.31,.37)
        s.n("bars",t+4,r[1],1.79,.39)
        if b in (4,8,10):
            s.n("piano",t,r[0]+12,5.48,.45)
            timp(s,t,r[0],.31,d=2.48)
    # Violins answer at a distance of two beats.
    bed(s,c,12,20,[(12,.57),(14,.49),(16,.55),(20,.67)],
        [("bass",0,.94),("viola",2,.69),("cellotrem",1,.46)],attack=.25)
    s.line("reed",12,warning,[.69,.61,.67,.56,.74,.68,.75,.60],
        pan=-.10,leg=1.00,color=-.17)
    s.line("violin",12,"_:2 G4:2 D5:2 Bb4:1 | A4:2 F4:2 C5:2 A4:1 | G4:2 Bb4:2 Eb5:3 | D5:3 C5:1 A4:2 _:1",
        [.49,.47,.53,.46],pan=-.42,color=-.10)
    s.line("cello",16,"C3:1 Eb3:1 G3:2 C4:3 | F3:2 Bb3:2 D4:2 _:1 | Eb4:2 C4:1 Ab3:1 Eb3:3 | D3:3 F#3:2 A3:2",
        [.56,.52,.61,.59],pan=.31,attack=.094)
    for b in range(12,20):
        t=b*7;r=c[b]
        pulse(s,r,t,[(0,1,1),(1,1,.58),(2,2,.80),(4,1,.94),(5,2,.66),(6,1,.61)],.45,duration=.83)
        pulse(s,r,t,[(1,2,.77),(3,3,.89),(5,2,.80)],.40,"snap",1.47,12)
        if b%2==0:
            timp(s,t,r[0],.48,d=3.1)
        if b>=16:
            s.hit("tenor",t+4,.46,b%2,-2.34,d=1.78)
    # Telegram from the east bank. Short winds against a second string pulse.
    bed(s,c,20,28,[(20,.66),(22,.59),(24,.72),(26,.61),(28,.39)],
        [("bass",0,.97),("viola",2,.67)],attack=.19)
    s.line("horn",20,"G3:2 Bb3:2 Eb4:2 D4:1 | A3:2 F#3:2 D3:1.76 _:1.24 | G3:2 Bb3:1 D4:1 G4:2 F4:1 | Eb4:2 C4:2 A3:2 _:1",
        [.71,.63,.77,.71],pan=-.25,color=-.06)
    s.line("horn",24,"Ab3:2 C4:2 Eb4:2 C4:1 | G3:2 Eb3:2 Bb3:3 | A3:2 D4:2 C4:2 G3:1 | F#3:2 D3:2 _:3",
        [.78,.69,.73,.59],pan=-.25)
    s.line("violin",22,"F4:2 D5:2 Bb4:1 A4:1 G4:1 | F4:2 A4:1 C5:1 Eb5:2 C5:1 | C5:2 G5:2 Eb5:3 | D5:2 Bb4:2 F4:2 _:1",
        [.65,.62,.71,.63],pan=-.43)
    for b in range(20,28):
        r=c[b];t=b*7
        grid=[(0,1,1),(1,1,.64),(2,2,.90),(3,1,.59),(4,1,.94),(5,2,.74),(6,1,.69)]
        pulse(s,r,t,grid[:4] if b==27 else grid,.54,duration=.79)
        pulse(s,r,t,[(1,2,.70),(3,3,.84),(4,2,.95),(5,3,.67),(6.53,2,.76)][:2 if b==27 else 5],
            .48,"spic",.68,12)
        if b in (20,22,24,26):
            boom(s,t,.53,pitch=-2)
            timp(s,t,r[0],.57,d=2.9)
            s.hit("tenor",t+4,.52,2,-1.83,d=1.91)
        if b>=24:
            s.n("trem",t+.1,r[3]+12,6.48,.39,shape="rise",attack=.47)
    rumble(s,179.27,"D3",.51,2.48)
    # A wait. Remove the pulse entirely and leave a two-note signal between desks.
    gong(s,189,.33)
    s.n("cello",196.2,"G2",12.63,.37,shape="arch",attack=.59)
    s.n("violin",198.4,"D5",9.17,.24,shape="arch",attack=.76)
    s.n("flute",201.48,"A4",4.23,.37,shape="arch",attack=.56,wet=1.36)
    s.n("flute",206.89,"Bb4",4.37,.38,shape="arch",attack=.48,wet=1.36)
    s.n("reed",210.3,"F4",5.29,.39,shape="arch",attack=.57)
    s.n("reed",216.98,"Eb4",4.89,.41,shape="arch",attack=.65)
    for b in range(28,36):
        r=c[b];t=b*7
        s.n("piano",t,r[1],5.06,.44,wet=1.46,color=-.12)
        s.n("piano",t+3.7,r[3]+12,3.74,.32,wet=1.58,color=-.15)
        if b>=32:
            s.n("bass",t,r[0],6.37,.37,attack=.67,shape="arch")
    s.line("solo",32,"Bb3:2 Eb4:2 G4:2 D4:1 | C4:2 G4:2 Eb4:3 | C4:1 Ab4:1 G4:2 Eb4:3 | F#4:2 A4:2 D4:2 _:1",
        [.52,.57,.60,.50],attack=.21,color=-.25,pan=-.10,leg=1.009)
    # A second wind. An answer to the opening phrase five semitones above.
    bed(s,c,36,44,[(36,.48),(40,.59),(43.8,.67)],
        [("bass",0,.89),("viola",2,.69),("violin",3,.47)],shape="arch",attack=.36)
    s.line("cello",36,"D3:2 G3:2 Bb3:2 G3:1 | Eb3:1 C4:1 Ab3:2 Eb3:2 _:1 | F3:2 Bb3:1 A3:1 D4:2 F4:1 | F#4:1 D4:1 A3:2 D3:2 _:1",
        [.58,.62,.61,.64],leg=1.018,attack=.11,pan=.28)
    s.line("bassoon",40,"G2:2 C3:2 Eb3:1 D3:1 C3:1 | Bb2:2 F3:2 D3:3 | C3:1 Eb3:1 Ab3:2 G3:2 Eb3:1 | D3:2 A2:2 F#2:2 _:1",
        [.64,.59,.68,.63],pan=.19)
    for b in range(36,44):
        r=c[b];t=b*7
        pulse(s,r,t,[(0,1,1),(2,1,.76),(4,2,.91),(6,1,.58)],.48,"pizz",duration=1.26)
        if b>=38:
            pulse(s,r,t,[(1,2,.66),(3,3,.73),(4,2,.83),(5,3,.63)],.41,"snap",1.08,12)
        if b>=40:
            s.hit("tenor",t,.48,b%2,-2.5,d=1.84)
            s.hit("tenor",t+4,.44,1-b%2,-2.6,d=1.79)
    rumble(s,301,"D3",.62,6.74)

    # A renewed warning. The last three drums answer the dropping bass line.
    bed(s,c,44,52,[(44,.67),(46,.73),(49,.78),(51.8,.69)],
        [("bass",0,1.),("cellotrem",1,.60),("viola",2,.71)],attack=.21)
    s.line("horn",44,warning,[.75,.71,.79,.68,.83,.76,.82,.69],pan=-.20,leg=.964)
    s.line("violin",44,warning,[.72,.67,.74,.67,.76,.67,.79,.60],oct=1,pan=-.37,leg=1.009)
    s.line("trombone",48,"G2:1 C3:1 Eb3:2 D3:2 C3:1 | F3:3 D3:2 F2:2 | Eb3:2 C3:2 Ab2:2 _:1 | D3:4 A2:2 _:1",
        [.53,.58,.61,.57],pan=.24,shape="arch",color=-.17)
    for b in range(44,52):
        r=c[b];t=b*7
        pulse(s,r,t,[(0,1,1),(1,1,.62),(2,2,.83),(3,1,.66),(4,1,.96),(5,2,.70),(6,1,.65)],.59,duration=.89)
        pulse(s,r,t,[(1,2,.69),(2,3,.75),(3.5,2,.65),(4,3,.83),(6,2,.71)],.50,"spic",.72,12)
        if b in (44,46,48,50):
            boom(s,t,.62,pitch=-2.4)
            timp(s,t,r[0],.62,d=2.95)
        if b in (45,47,49):
            s.n("trem",t,r[3]+12,6.66,.39,shape="rise",attack=.42,pan=.18)
        s.hit("tenor",t+2,.51,3,-3.4,d=2.26)
        s.hit("tenor",t+4,.61,2,-3.1,d=2.17)
    silver(s,308,.37)
    silver(s,336,.42)
    # Needle returns to zero.
    s.line("reed",52,"G3:2 D4:2 Bb3:1 A3:1 G3:1 | F3:2 A3:1 C4:1 Eb4:2 C4:1 | D4:2 Bb3:2 G3:2 Eb3:1 | F#3:2 A3:2 D3:2 _:1",
        [.55,.48,.46,.39],shape="arch",wet=1.38)
    for b in range(52,56):
        r=c[b];t=b*7
        s.n("bass",t,r[0],6.62,.39,attack=.52,shape="arch")
        s.n("bars",t+2,r[2],1.98,.33)
        s.n("bars",t+4,r[1],1.83,.38)
        s.n("piano",t+6,r[3],2.47,.31)
    s.n("trem",389.8,"Ab4",7.2,.23,shape="arch",attack=.77)
    s.n("trem",394.71,"A4",8.03,.18,shape="arch",attack=.93,pan=.37)
    s.n("cello",392.12,"D3",10.11,.31,attack=.72,shape="arch")
    s.hit("tenor",392,.32,0,-4.,d=2.7)
    s.n("piano",399.08,"G2",5.23,.42,wet=1.56)
    s.n("bars",401.11,"D3",2.34,.24,wet=1.52)
    return s


if __name__=="__main__":
    write_score(winter3())
