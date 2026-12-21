"""A glacier nocturne. The pipe-sound alternates with an exposed solo line."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, rolled, run, gong, swell, voicings


def winter2():
    # 11 • 谷底积寒。A four-part canon quietly spent over the course of one night.
    s=Score("winter2",42,[(0,43),(4,48),(9,50),(12,46),(15,51),(18,54),(21,56),
        (24,47),(27,49),(30,55),(33,57),(36,50),(39,42),(41,38)],12043,
        hall=1.34,tail=2.47,lufs=-20.36)
    c=voicings(s,"""
    F#1 C#3 F#3 G#4 | F#1 C#3 A3 E4 | F#1 D3 A3 C#4 | F#1 C#3 G#3 E4
    F#1 C#3 A3 E4 | E2 B2 G#3 D4 | D2 A2 F#3 C#4 | C#2 G#2 E3 B3
    B1 F#2 D3 A3 | A1 E3 C#4 G#4 | G1 D3 B3 F#4 | C#2 G#2 B3 E#4
    F#1 C#3 A3 E4 | F#1 C#3 A3 D4 | E2 B2 G#3 D4 | C#2 G#2 B3 E4
    D2 A2 F#3 C#4 | A1 E3 C#4 G#4 | G1 D3 B3 F#4 | C#2 G#2 B3 E#4
    B1 F#2 D3 A3 | C#2 G#2 E3 B3 | D2 A2 F#3 C#4 | A1 E3 C#4 G#4
    G1 D3 B3 F#4 | F#1 C#3 A3 E4 | B1 F#2 D3 A3 | C#2 G#2 B3 E#4
    F#1 C#3 A3 E4 | E2 B2 G#3 D4 | D2 A2 F#3 C#4 | C#2 G#2 E3 B3
    B1 F#2 D3 A3 | A1 E3 C#4 G#4 | G1 D3 B3 F#4 | C#2 G#2 B3 E#4
    F#1 C#3 A3 E4 | F#1 D3 A3 F#4 | F#1 C#3 G#3 E4 | F#1 C#3 F#3 D4
    F#1 C#3 F#3 G#4 | F#1 C#3 F#3 C#4
    """)
    cold="""C#4:2.5 A3:.5 G#3:1 | B3:1.5 E3:.5 G#3:1.23 _:.77 |
            F#3:2 D3:1 A3:.5 B3:.5 | G#3:2 E3:1.28 _:.72"""
    deep="""F#3:1.5 D3:.5 B2:1 A3:1 | G#3:2.5 C#3:1.5 |
            D3:1 B3:1 F#3:2 | G#3:1 E#3:1 C#3:1.28 _:.72"""
    # Timbral counterpoint. The G# settles a whole step above the root.
    s.n("pipes",.08,"F#2",9.47,.28,shape="arch",attack=1.17,pan=-.01)
    s.n("pipes",1.23,"C#3",9.86,.25,shape="arch",attack=.91,pan=-.17)
    s.n("violin",.17,"G#4",7.48,.21,shape="arch",attack=1.34,pan=-.48,wet=1.53)
    s.n("flute",4.52,"E5",3.33,.28,shape="arch",attack=.60,pan=.25,wet=1.62)
    s.n("trem",6.85,"A4",5.13,.24,shape="arch",attack=.86,pan=.32,tune=3)
    s.n("viola",7.90,"D3",3.88,.31,shape="arch",attack=.55)
    s.n("cello",11.88,"C#3",4.12,.39,shape="rise",attack=.36)
    for t,p,v in ((2.24,"G#5",.22),(7.02,"E6",.19),(12.09,"C#6",.18)):
        s.n("glock",t,p,3.96,v,wet=1.63,pan=-.27)
    # First inversion below the snow. Solo viola in the lower register.
    s.line("viola",4,cold,[.58,.51,.56,.47],pan=.02,color=-.22,attack=.25,leg=1.014)
    s.line("viola",8,deep,[.56,.51,.58,.45],pan=.02,color=-.24,attack=.24,leg=1.012)
    s.line("bassoon",6,"D3:2 A2:1 D3:1 | C#3:1.5 E3:1.5 B2:1 | D3:1 F#2:1 A2:2 | C#3:2.76 _:1.24",
        [.35,.39,.42,.35],pan=.31,shape="arch",attack=.31)
    for b in range(4,12):
        r=c[b];t=b*4
        if b in (4,6,9,10):
            s.n("bass",t,r[0],3.94,.38,shape="arch",attack=.61)
            s.n("piano",t+.07,r[1],3.28,.37,color=-.29,wet=1.58)
        if b in (5,7,8,11):
            s.n("cellotrem",t,r[1],3.91,.31,shape="arch",attack=.68,pan=-.31)
            s.n("harp",t+2.31,r[3]+12,1.93,.25,wet=1.48)
    s.n("violin",39.7,"B4",4.07,.28,shape="arch",attack=.70)
    s.n("violin",43.84,"G#4",3.96,.31,shape="arch",attack=.58)
    gong(s,44.6,.19)
    # Solo strings pass the phrase down to the floor. Four bars of warm air and back.
    s.line("solo",12,"C#5:2.5 A4:.5 G#4:1 | F#4:1 D5:2 A4:1 | B4:2 E4:1 G#4:1 | G#4:1 E4:2 _:1",
        [.54,.58,.56,.47],pan=-.17,attack=.19,leg=1.018,color=-.31,wet=1.15)
    s.line("solo",16,"A4:1.5 F#4:.5 D4:1 C#5:1 | G#4:2.5 A3:1.5 | B3:1 D4:1 F#4:2 | G#4:1 E#4:1 C#4:1.16 _:.84",
        [.61,.58,.64,.54],pan=-.17,attack=.17,leg=1.016,color=-.24,wet=1.15)
    s.line("cello",12,"F#3:2 C#3:2 | D3:2 A2:1.39 _:.61 | E3:1 B2:1 G#2:2 | E3:1 C#3:2 _:1",
        [.39,.42,.41,.44],pan=.26,shape="arch",attack=.46)
    s.line("cello",16,"F#3:2 D3:1 A2:1 | E3:3 _:1 | G3:1 D3:1 B2:2 | C#3:2.7 _:1.3",
        [.44,.47,.51,.43],pan=.28,shape="arch",attack=.32)
    for b in range(12,20):
        r=c[b]; t=b*4
        s.n("pipes",t,r[1],3.87,.30 if b<16 else .36,shape="arch",attack=.49)
        if b in (12,14,16,18):
            s.n("bass",t,r[0],3.73,.41,attack=.66,shape="arch")
            s.n("harp",t+1.44,r[3]+12,2.26,.27,wet=1.40)
    s.n("trem",69,"G#5",5.27,.21,shape="arch",attack=.78,wet=1.31)
    s.n("trem",72.19,"F#5",6.18,.22,shape="arch",attack=.82,wet=1.38,pan=.34)
    # Halfway through the watch. Stacked fifths become a brief canon in contrary motion.
    bed(s,c,20,24,[(20,.50),(21.8,.60),(23.7,.44)],
        [("bass",0,.83),("viola",2,.64),("cellotrem",1,.57)],attack=.48,shape="arch")
    s.line("reed",20,"B3:2 D4:1 F#4:1 | G#4:2 E4:1 B3:1 | A3:1 F#3:1 C#4:2 | E4:2.47 _:1.53",
        [.52,.57,.61,.47],pan=-.17,leg=1.012,attack=.20)
    s.line("flute",21,"G#4:2 B4:1 E5:1 | F#5:2 D5:1 A4:1 | G#4:1 E4:1 C#5:2 | B4:2.47 _:1.53",
        [.42,.47,.51,.40],pan=.27,leg=1.012,attack=.22)
    s.line("cello",22,"D3:2 F#3:1 A3:1 | C#4:2 A3:1 E3:1 | D3:1 B2:1 F#3:2 | C#3:2.47 _:1.53",
        [.48,.49,.53,.42],pan=.18,leg=1.017,attack=.19)
    s.n("pipes",95.87,"B3",4.21,.28,shape="arch",attack=.83)
    s.n("pipes",100.01,"A3",3.93,.26,shape="arch",attack=.66)
    s.n("glock",100.2,"C#6",3.88,.19,wet=1.42)
    rolled(s,104.06,chord("B2 F#3 D4 A4"),.37,.22,k="piano",d=3.42,wet=1.41)
    rolled(s,108.06,chord("C#3 G#3 B3 E#4"),.34,.19,k="piano",d=3.33,wet=1.44)
    s.n("trem",106,"F#4",3.67,.23,attack=.62,shape="arch")
    # The canon returns in three registers. The high answer stays behind the lower part.
    bed(s,c,28,36,[(28,.46),(30,.51),(32,.59),(34,.63),(36,.44)],
        [("bass",0,.86),("pipes",1,.58),("viola",2,.53)],attack=.44,shape="arch")
    s.line("cello",28,cold,[.57,.51,.56,.52],pan=.29,leg=1.016,color=-.20)
    s.line("cello",32,deep,[.64,.55,.67,.50],pan=.29,leg=1.015,color=-.16)
    s.line("reed",29,"B3:2 G#3:1 E4:1 | F#4:1 A3:1 D4:2 | G#3:1 B3:1 E4:2 | F#4:2.57 _:1.43",
        [.47,.53,.45,.48],pan=-.06,shape="arch")
    s.line("violin",32,"F#4:1.5 D4:.5 B3:1 A4:1 | G#4:2.5 C#4:1.5 | D4:1 B4:1 F#4:2 | G#4:1 E#4:1 C#4:1.28 _:.72",
        [.39,.45,.51,.44],pan=-.32,attack=.20,leg=1.01)
    for b in (28,30,32,34):
        t=b*4;r=c[b]
        s.n("harp",t+1.18,r[2]+12,2.94,.37,wet=1.42)
        s.n("glock",t+2.63,r[3]+24,2.91,.18,wet=1.26)
    # The frosted window. Only the fifth survives.
    for b in range(36,42):
        t=b*4;r=c[b]
        if b<40:
            s.n("cello",t,r[1],3.94,.36,attack=.54,shape="arch")
        if b in (36,37,39):
            s.n("piano",t+.18,r[2]+12,2.92,.36,color=-.29,wet=1.54)
        if b>38:
            s.n("pipes",t,r[1],3.74,.23,shape="arch",attack=.86)
    s.n("violin",144,"E5",6.84,.25,attack=.81,shape="arch")
    s.n("trem",148.55,"F#5",5.7,.21,shape="arch",attack=.99,pan=.18)
    s.n("flute",152,"G#4",3.65,.29,shape="arch",attack=.62)
    s.n("solo",156.15,"F#4",4.73,.23,attack=.78,shape="arch",color=-.28)
    s.n("bass",159.8,"F#1",6.25,.31,attack=.93,shape="arch")
    s.n("piano",164.06,"F#3",3.27,.32,wet=1.61)
    s.n("piano",164.59,"C#4",3.05,.24,wet=1.57)
    return s


if __name__=="__main__":
    write_score(winter2())
