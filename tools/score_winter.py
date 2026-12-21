"""Winter: two short watches followed by a longer one. E Phrygian, five beats."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings


def winter():
    # 03 • 午夜换班
    s=Score("winter",48,[(0,66),(3,75),(8,79),(12,83),(15,81),(16,89),(21,91),
        (23.7,79),(24,69),(28,73),(31,70),(32,82),(36,88),(39,77),(40,71),
        (44,63),(47,58)],6691,meter=5,hall=1.23,tail=3.3,lufs=-19.1)
    c=voicings(s,"""
    E1 B2 E3 B3 | E1 B2 F3 B3 | E1 C3 G3 B3 | E1 B2 F3 B3
    E1 B2 E3 G3 | F1 C3 F3 A3 | E1 B2 G3 D4 | E1 B2 F3 B3
    E1 B2 G3 B3 | E1 C3 G3 D4 | C2 G2 E3 B3 | B1 F#2 A3 C4
    A1 E3 G3 B3 | G1 D3 F#3 B3 | F1 C3 E3 A3 | B1 F#2 A3 D#4
    E1 B2 E3 B3 | E1 B2 F3 C4 | E1 C3 G3 B3 | E1 B2 A3 D4
    C2 G2 E3 B3 | D2 A2 F#3 C4 | F1 C3 E3 B3 | B1 F#2 A3 D#4
    E2 B2 G3 D4 | C2 G2 E3 B3 | F2 C3 A3 E4 | E2 B2 F3 B3
    A1 E3 G3 C4 | G1 D3 F3 B3 | F1 C3 F3 A3 | B1 F#2 A3 D#4
    E1 B2 E3 B3 | E1 B2 F3 C4 | C2 G2 E3 B3 | D2 A2 F#3 C4
    A1 E3 G3 C4 | F1 C3 A3 E4 | B1 F#2 A3 D#4 | E1 B2 E3 B3
    C2 G2 E3 B3 | E1 B2 F3 B3 | F1 C3 A3 E4 | B1 F#2 A3 D#4
    E1 B2 G3 E4 | E1 C3 G3 B3 | E1 B2 F3 B3 | E1 B2 E3 B3
    """)
    # Cold open: the station melody almost arrives, but its second is flattened.
    s.n("bass",0.04,"E1",17.38,.65,shape="arch",attack=.93,pan=.02)
    s.n("cellotrem",.41,"B2",11.48,.48,shape="arch",attack=1.05)
    s.n("violin",0,"B4",15.8,.38,attack=.79,shape="arch",pan=-.51,tune=-4)
    s.n("trem",2.22,"C5",8.49,.235,attack=1.53,shape="arch",pan=-.15)
    s.n("trem",7.36,"G5",11.77,.33,attack=.63,shape="arch",pan=.25)
    s.n("viola",9.47,"G3",5.11,.31,shape="hush",attack=.86)
    s.n("viola",14.4,"F3",5.43,.39,shape="rise",attack=.49)
    s.n("horn",13.35,"B2",6.5,.56,shape="arch",wet=1.41)
    s.hit("cym",0,.228,2,-5.,9.,shape="arch",wet=1.34)
    s.hit("gong",6.11,.33,0,-4.6,9.6,shape="fall")
    s.n("piano",2.96,"E3",5.24,.57,color=-.19,pan=-.48,wet=1.56)
    s.n("piano",8.92,"B3",4.66,.47,color=-.16,pan=.18,wet=1.56)
    s.n("piano",13.05,"F3",4.71,.47,color=-.22,pan=-.48,wet=1.56)
    s.n("piano",17.1,"E3",2.85,.47,color=-.22,pan=.18,wet=1.56)
    rumble(s,15.57,"B2",.44,4.26)

    # Shift change. The two low desks trade the short-long ostinato.
    bed(s,c,4,8,[(4,.53),(5,.41),(6,.47),(8,.58)],
        [("bass",0,1.),("cellotrem",1,.66),("viola",2,.6)],shape="ten",attack=.27)
    s.line("cello",4,"E3:3 _:.8 B3:1.2 | C4:2 A3:2.36 _:.64 | B3:3 G3:2 | F3:3.4 _:1.6",
        [.59,.64,.68,.60],shape="arch",color=-.12,pan=.18)
    for b in range(4,8):
        t=b*5
        r=c[b]
        s.n("piano",t,r[0]+12,3.24,.55,color=-.08)
        s.n("piano",t+2.95,r[1],2.84,.40,color=-.08)
        pulse(s,r,t,[(0,1,.91),(1,1,.63),(3,1,.83),(4.5,2,.52)],.34,duration=.52)
    boom(s,20,.47,pitch=-3.2)
    boom(s,35,.33,pitch=-1.5)
    timp(s,38,"B2",.42)
    timp(s,39.48,"B2",.34)
    
    # Across the empty fields. A held note becomes progressively dissonant.
    bed(s,c,8,16,[(8,.52),(10,.58),(12,.50),(14,.64),(15.9,.58)],
        [("bass",0,1.),("viola",2,.66),("cellotrem",1,.52)],shape="ten",attack=.22)
    s.line("horn",8,"E3:2 B3:1 G3:1 F#3:1 | G3:3 E3:1.3 _:.7 | E3:1 G3:2 B3:2 | A3:3 _:2",
        [.61,.60,.69,.54],shape="sing",pan=-.29,color=-.09)
    s.line("cello",12,"A3:1.5 B3:.5 C4:2 B3:1 | B3:2 G3:1 D3:2 | F3:1 A3:1 C4:2 E4:1 | D#4:2.4 B3:1.7 _:.9",
        [.71,.59,.75,.68],pan=.24,leg=1.012)
    s.line("violin",9,"B4:4.9 _:.1 | C5:3.1 B4:1.9 | A4:2.1 F#4:2.9 | E4:4.6 _:.4",
        [.32,.45,.43,.31],pan=-.40,attack=.42,shape="arch")
    s.n("trem",65,"B4",10.1,.33,shape="arch",attack=.46)
    s.n("trem",73.16,"C5",6.49,.32,shape="rise",attack=.51,pan=.35)
    s.n("violin",75.3,"D#5",4.4,.39,shape="arch",attack=.38)
    for b in range(8,16):
        t=b*5;r=c[b]
        pulse(s,r,t,[(0,1,1),(.5,1,.63),(1,2,.72),(2.5,1,.57),(3,1,.91),(4,2,.61)],.39)
        if b in (8,10,12,14):
            timp(s,t,r[0],.46,d=2.)
            s.n("piano",t,r[0]+12,4.05,.59,wet=1.34)
        if b in (11,15):
            s.n("harp",t+3,"F#5",1.8,.31)
            s.n("piano",t+4,"C5",2.,.37,wet=1.39)
    rumble(s,75,"B2",.58,4.9)

    # Chilled pipes. Two differently voiced strokes on one and on four.
    bed(s,c,16,24,[(16,.68),(18,.62),(21,.73),(22,.80),(24,.51)],
        [("bass",0,.95),("viola",2,.70),("trombone",1,.60)],shape="rise",attack=.23,tie=1)
    s.line("violin",16,"B4:4 A4:1 | F4:2 E4:1 C5:2 | B4:1 G4:2 E4:2 | A4:2.5 G4:.5 A4:1 B4:1",
        [.68,.69,.64,.75],leg=1.015,shape="sing")
    s.line("violin",20,"E5:2 D5:1 B4:2 | D5:1.5 C5:.5 A4:2 F#4:1 | A4:2 C5:1 E5:2 | D#5:2.46 _:2.54",
        [.81,.77,.79,.71],leg=1.005)
    s.line("horn",18,"E3:3 G3:2 | A3:2 D3:2 _:1 | G3:1 C4:2 E3:2 | F#3:2 A3:2.4 _:.6 | F3:2 C4:3 | B3:2.43 _:2.57",
        [.53,.58,.62,.63,.71,.64],pan=-.13)
    s.n("cellotrem",81,"B2",8.26,.39,shape="arch",attack=.27)
    s.n("cellotrem",89.5,"C3",5.15,.44,shape="rise",attack=.32)
    s.n("cellotrem",95,"D3",4.78,.40,shape="marc")
    for b in range(16,24):
        t=b*5;r=c[b]
        if b in (16,18,20,22):
            boom(s,t,.53,pitch=-2)
            timp(s,t,r[0],.64,d=2.32)
        grid=[(0,1,1),(.5,1,.63),(1,2,.75),(1.5,1,.58),(2,2,.81),
              (2.5,1,.53),(3,1,1),(3.5,1,.61),(4,2,.79),(4.5,1,.65)]
        pulse(s,r,t,grid if b<23 else grid[:5],.52)
        pulse(s,r,t,[(0,2,.72),(1,3,.86),(2,3,.74),(3,2,1),(4,3,.69)][:5 if b<23 else 3],
            .43,"spic",shift=12)
        if b in (19,21,22):
            s.n("trem",t,r[3]+12,4.91,.44,shape="rise",attack=.43)
            timp(s,t+3,r[1],.48)
    silver(s,80,.29)
    gong(s,110,.35)
    boom(s,115,.61,pitch=-3)
    s.n("piano",118,"B3",3.82,.53,wet=1.45)
    s.n("piano",119.5,"A3",2.17,.38,wet=1.53)

    # A name on a night-shift roster. Leave a bar's breathing room in each line.
    s.n("cello",120,"E3",6.04,.49,shape="arch",attack=.65)
    s.n("violin",123.2,"B4",7.72,.30,shape="arch",attack=.48,wet=1.63)
    s.n("viola",126,"G3",4.44,.33,shape="arch",attack=.56)
    s.n("violin",129.7,"C5",4.76,.38,shape="arch",attack=.38)
    s.n("horn",130,"F3",4.95,.48,shape="rise",wet=1.46)
    s.n("trem",134.96,"B4",4.89,.31,shape="echo",attack=.46)
    s.n("trem",135.12,"E5",5.10,.24,shape="echo",pan=.37,attack=.48)
    s.line("flute",24,"_:2 E4:2 B4:1 | G4:3.5 _:1.5 | A4:1 E5:1 C5:2 A4:1 | B4:3.4 _:1.6",
        [.56,.42,.57,.48],pan=.14,wet=1.30)
    s.line("piano",24,"E3:2 B3:2 E4:1 | C3:3 G3:2 | F3:2 A3:2 E4:1 | B2:2 F3:1 E3:2",
        [.46,.38,.48,.48],leg=1.92,wet=1.41)
    bed(s,c,28,32,[(28,.42),(30,.53),(32,.55)],
        [("bass",0,.90),("viola",2,.71),("violin",3,.43)],attack=.52,shape="arch")
    s.line("cello",28,"E3:1 A3:1 B3:1 C4:2 | B3:1 D4:2 G3:1.5 _:.5 | A3:1 E4:1 F4:2 C4:1 | B3:3 F#3:1.42 _:.58",
        [.54,.62,.71,.62],color=-.18,pan=.13,shape="sing",attack=.13)
    for b in (28,29,30,31):
        rolled(s,5*b+.06,c[b][:3],.39,.125,d=3.68,k="piano")
        if b>29:
            s.n("piano",5*b+3,c[b][3]+12,2.19,.36,wet=1.48)
    rumble(s,155.2,"B2",.55,4.72)
    s.hit("cym",155,.28,2,-5.3,6.51,shape="arch")

    # The district goes dark. Horn and trombone in staggered contrary motion.
    bed(s,c,32,40,[(32,.74),(34,.66),(36,.73),(38,.82),(39,.65),(40,.39)],
        [("bass",0,1.),("cellotrem",1,.68),("viola",2,.67)],attack=.18)
    s.line("horn",32,"E3:2 B3:1 F3:1 G3:1 | F3:3 E3:1.45 _:.55 | G3:2 E3:1 C4:2 | A3:2 D4:2 _:1",
        [.78,.70,.74,.83],pan=-.19)
    s.line("trombone",32,"B2:3 G2:2 | C3:4 _:1 | C3:2 B2:1 A2:2 | D3:3 _:2",
        [.61,.56,.69,.62],pan=.24,shape="arch")
    s.line("horn",36,"C4:2 B3:1 G3:2 | A3:1 C4:1 E4:2 F4:1 | D#4:3 F#3:2 | E3:3.25 _:1.75",
        [.81,.86,.84,.69],pan=-.18,shape="sing")
    s.line("violin",34,"E5:3 G4:2 | F#4:1 A4:1 C5:1 D5:2 | E5:2 B4:1 A4:2 | C5:2 B4:2 C5:1 | F#5:2 D#5:1 B4:2 | B4:3.4 _:1.6",
        [.53,.64,.72,.67,.79,.57],wet=1.13,pan=-.36)
    for b in range(32,39):
        t=b*5;r=c[b]
        pulse(s,r,t,[(0,1,1),(.5,1,.58),(1,2,.72),(2,2,.69),(2.5,1,.59),(3,1,.96),
            (3.5,1,.62),(4,2,.79),(4.5,1,.56)],.60)
        pulse(s,r,t,[(.5,2,.66),(1,3,.86),(2,2,.69),(3,3,.90),(4,2,.74)],.52,"spic",shift=12)
        s.n("trem",t,r[3]+12,4.82,.44,shape="arch",pan=.33,attack=.25)
        if b%2==0:
            boom(s,t,.61,pitch=-3.)
            timp(s,t,r[0],.69)
            timp(s,t+3,r[1],.56)
        if b in (35,37):
            s.n("trombone",t,r[1],4.7,.59,shape="rise")
    rumble(s,190,"B2",.72,4.78)
    boom(s,195,.66,large=True,pitch=-2.7)
    gong(s,195,.40,large=True)
    # Frost closes in again. Both versions of the second are heard in succession.
    bed(s,c,40,44,[(40,.51),(41,.46),(43,.47),(44,.34)],
        [("bass",0,.97),("cello",1,.8),("viola",2,.71)],attack=.56,shape="arch")
    s.line("cello",40,"E3:2 G3:2 B3:1 | F3:3 E3:1.52 _:.48 | A3:1 E4:2 C4:2 | B3:3.5 _:1.5",
        [.59,.56,.57,.51],pan=.39,wet=1.36,shape="arch")
    s.n("trem",202,"B4",6,.32,shape="arch",attack=.72)
    s.n("trem",206,"C5",8.63,.28,shape="arch",attack=.62,pan=.18)
    s.n("violin",214.95,"F#4",5.37,.37,shape="rise",pan=-.18,attack=.42)
    s.n("violin",220.02,"G4",6.19,.36,shape="fall",pan=-.18,attack=.42)
    s.n("bass",220,"E1",12.85,.48,shape="arch",pan=.0)
    s.n("cello",220,"B2",14,.34,shape="arch",attack=.50)
    s.n("cellotrem",225,"E3",11.25,.28,shape="arch",attack=.85)
    s.n("flute",224.6,"B4",4.21,.29,shape="arch",wet=1.53)
    for t,p,v in ((220,"E3",.54),(224,"B3",.42),(228,"F#4",.36),(230.6,"F4",.37),
                  (235,"E3",.38),(235.11,"B3",.31),(235.35,"E4",.29)):
        s.n("piano",t,p,4.0,v,wet=1.53,color=-.2)
    return s


if __name__=="__main__":
    write_score(winter())
