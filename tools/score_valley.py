"""The Reach, life in Huifeng, early cold seasons."""
from score_engine import Score, chord, note, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings


def valley():
    # 02 • 南坡有麦。A lilt in six, with an acoustic footprint light enough for building.
    s=Score("valley",56,[(0,108),(3,115),(4,126),(8,129),(11.6,118),
        (12,123),(16,121),(19.5,115),(20,132),(24,136),(27,127),(28,107),
        (32,112),(35,105),(36,122),(40,130),(44,129),(48,125),(51,113),
        (52,104),(55,89)],9027,meter=6,hall=.93,tail=2.65,lufs=-20.25)
    c=voicings(s,"""
    D2 A2 F#3 E4 | D2 A2 G3 D4 | D2 A2 B3 E4 | A1 E3 G3 C#4
    D2 A2 F#3 A3 | C#2 A2 E3 B3 | B1 F#2 D3 A3 | G1 D3 B3 D4
    E2 B2 G3 B3 | D2 A2 F#3 A3 | A1 E3 G3 B3 | D2 A2 F#3 E4
    D2 A2 F#3 A3 | F#2 A2 E3 C#4 | B1 F#2 D3 A3 | G1 D3 B3 D4
    E2 B2 G3 D4 | F#2 A2 D3 B3 | G1 D3 B3 E4 | A1 E3 G3 C#4
    B1 F#2 D3 A3 | G1 D3 B3 F#4 | D2 A2 F#3 D4 | A1 E3 B3 C#4
    G1 D3 B3 F#4 | F#2 A2 D3 E4 | E2 B2 G3 D4 | A1 E3 G3 D4
    D2 A2 F3 E4 | C2 G2 E3 G3 | Bb1 F2 A3 D4 | G1 D3 Bb3 F4
    D2 A2 F3 E4 | A1 E3 G3 C4 | G1 D3 Bb3 D4 | A1 E3 G3 C#4
    D2 A2 F#3 A3 | C#2 A2 E3 B3 | B1 F#2 D3 A3 | G1 D3 B3 D4
    E2 B2 G3 B3 | D2 A2 F#3 A3 | A1 E3 G3 C#4 | D2 A2 F#3 D4
    G1 D3 B3 F#4 | A1 E3 C#4 E4 | B1 F#2 D3 A3 | F#2 A2 D3 E4
    E2 B2 G3 B3 | B1 F#2 D3 A3 | G1 D3 B3 E4 | A1 E3 G3 C#4
    D2 A2 F#3 E4 | D2 A2 G3 D4 | D2 A2 F#3 E4 | D2 A2 D3 A3
    """)
    air="""_:1 A4:1 D5:2 E5:.5 F#5:1.5 | E5:2 B4:1 C#5:2 A4:1 |
           B4:3 F#4:1 A4:1 B4:1 | D5:4 _:2 |
           G4:1 B4:1 D5:2 F#5:1 E5:1 | D5:2 F#4:1 A4:2.5 _:.5 |
           B4:2 A4:1 G4:1 F#4:1 E4:1 | F#4:3.4 _:2.6"""
    bridge="""_:1 F#4:1 B4:1 D5:2 C#5:1 | B4:1 D5:1 A5:1 F#5:3 |
           E5:1.5 F#5:.5 E5:1 D5:2 A4:1 | C#5:3.8 _:2.2 |
           G5:1 D5:1 E5:1 B4:2 A4:1 | F#4:2 A4:1 D5:1.5 A4:.5 F#4:1 |
           G4:2 B4:1 D5:2 E5:1 | E5:3.5 D5:.5 C#5:1 _:1"""
    # Harp alone. Every other bar has the slight delay of the left hand.
    rolled(s,0,chord("D3 A3 E4 F#4 A4"),.51,.119,d=4.7)
    s.n("piano",3.2,"E5",3.4,.33,wet=1.37)
    s.n("cello",2.9,"D3",11,.31,attack=.96,shape="arch")
    s.n("viola",5.4,"A3",7.6,.32,attack=.46,shape="rise")
    s.n("violin",7.5,"D5",8.9,.19,attack=1.28,shape="arch",wet=1.55)
    run(s,"harp",6,"D3 A3 G4 F#4 E4",1.,(.35,.28),d=3.)
    rolled(s,12,chord("D3 A3 E4 B4"),.49,.15,d=4.55)
    s.n("flute",11.85,"A4",3.8,.42,shape="arch")
    s.n("flute",15.7,"B4",2.2,.46,shape="ten")
    rolled(s,18,chord("A2 E3 G3 C#4"),.38,.09,d=4.27,k="piano")
    s.n("cello",17.7,"E3",6,.39,attack=.39,shape="rise")
    run(s,"harp",20,"E4 B4 A4 G4",1.,(.27,.46),d=2.32)

    # A glint of sun. Keep the woodwind melody close, feather the arco line.
    bed(s,c,4,12,[(4,.46),(7,.38),(8,.49),(10,.47),(12,.35)],
        [("bass",0,.73),("cello",1,.75),("viola",2,.58)],attack=.29,shape="arch")
    s.line("flute",4,air,[.74,.66,.73,.72,.76,.67,.64,.62],gain=1.22,pan=-.18,leg=.945,attack=.088,wet=.88)
    s.line("violin",5,"E4:5 _:1 | D4:4 E4:1 F#4:1 | G4:3 B4:3", [.29,.37,.39],shape="arch",pan=-.48)
    s.line("oboe",7,"_:3 B4:1 A4:1 G4:1 | B4:2 E4:3 _:1 | _:3 A4:1 F#4:1 D4:1 | E4:4 _:2",
        [.41,.35,.46,.43],shape="arch",pan=.22)
    for b in range(4,12):
        t=b*6; r=c[b]
        if b in (4,7,8,10):
            rolled(s,t,[r[1],r[2],r[3]+12],.43,d=4.6,k="piano",spacing=.108)
            s.n("harp",t+3,r[1]+24,3.72,.34)
        else:
            run(s,"harp",t,[r[1],r[1]+12,r[2]+12,r[3]+12,r[2]+12,r[1]+12],1.,(.46,.32),d=2.3)
    s.n("violin",64,"C#5",2,.38,shape="arch")
    s.n("violin",66,"D5",5.55,.29,shape="arch")
    s.n("piano",68.95,"D4",4.19,.36,wet=1.3)

    # Grain trucks on the old road, pulse moves from harp to the lower desk.
    bed(s,c,12,20,[(12,.54),(15,.47),(17,.57),(19.9,.64)],
        [("bass",0,.79),("viola",2,.63),("violin",3,.48)],attack=.25)
    s.line("cello",12,"A3:1 D4:1 E4:1 F#4:2 D4:1 | C#4:3 A3:1 C#4:1 F#3:1 | B3:2 D4:1 A4:2 F#4:1 | G4:3.3 D4:1.8 _:.9",
        [.66,.65,.71,.65],color=-.10,pan=.20,leg=1.012,shape="sing",attack=.105)
    s.line("cello",16,"E3:2 F#3:1 G3:1 B3:1 D4:1 | F#4:3 E4:1 D4:1 A3:1 | B3:2 D4:1 E4:2 D4:1 | C#4:3 A3:1.6 _:1.4",
        [.57,.65,.68,.60],color=-.08,pan=.20,leg=1.01)
    s.line("flute",14,"F#5:3 D5:3 | B4:2 G4:1 D5:3 | E5:4 _:2 | A4:5 _:1 | B4:1 D5:1 G5:1 F#5:1 E5:2 | E5:3.5 _:2.5",
        [.40,.45,.44,.39,.50,.42],shape="arch",pan=-.26)
    for b in range(12,20):
        t=6*b;r=c[b]
        pulse(s,r,t,[(0,1,1),(2,2,.56),(3,1,.77),(5,1,.47)],.32,duration=.79)
        if b%2==0:
            rolled(s,t+2.9,[r[1]+12,r[2]+12,r[3]+12],.38,.103,d=2.92)
        else:
            s.n("piano",t+.01,r[2]+12,3.58,.39)
            s.n("piano",t+2,r[3]+12,3.12,.33)
    run(s,"harp",117,"E4 A4 B4 C#5 E5 F#5",.5,(.24,.43),d=1.98)
    # High field; two halves of a measure take turns leading.
    bed(s,c,20,28,[(20,.54),(23,.64),(25,.62),(27,.52),(28,.32)],
        [("bass",0,.82),("cello",1,.70),("viola",2,.67)],attack=.20)
    s.line("violin",20,bridge,[.67,.74,.71,.68,.73,.72,.67,.58],pan=-.32,leg=.984,attack=.095,wet=1.05)
    s.line("flute",20,"_:3 D5:2 C#5:1 | B4:3 D5:3 | A4:1 B4:1 A4:1 F#4:3 | E4:3 _:3",
        [.47,.51,.54,.41])
    s.line("horn",24,"B3:2 D4:1 G3:2 A3:1 | F#3:3 A3:2.7 _:.3 | G3:3 E3:1 G3:1 B3:1 | A3:4 _:2",
        [.53,.46,.55,.45],color=-.25,shape="arch",pan=-.12)
    for b in range(20,28):
        r=c[b]; t=6*b
        pulse(s,r,t,[(0,1,1),(2,2,.66),(3,1,.83),(4,1,.53),(5,2,.61)],.36,duration=.72)
        pulse(s,r,t,[(1,2,.73),(2,3,.94),(4,2,.77),(5,1,.8)],.32,"spic",.52,12)
        if b in (20,24):
            timp(s,t,r[0],.33,d=3.)
            silver(s,t,.21)
        if b in (21,23,26):
            s.n("piano",t+3,r[2],3.8,.49)
            s.n("piano",t+3.18,r[3],3.8,.40)
    # Sun goes behind the cloud. No repetition of the texture above.
    bed(s,c,28,36,[(28,.35),(30,.48),(32,.42),(34,.53),(36,.40)],
        [("cello",1,.92),("viola",2,.73),("violin",3,.51)],attack=.45,shape="arch")
    s.line("piano",28,"D4:2 A4:1 E4:1 F4:2 | C4:4 E4:1 G4:1 | A4:1.5 G4:.5 F4:1 D4:3 | Bb3:3.5 _:2.5",
        [.53,.49,.54,.44],leg=1.57,wet=1.18)
    s.line("oboe",31,"_:3 D4:1 G4:1 Bb4:1 | A4:4 F4:2 | E4:2 C4:1 G4:3 | D4:1 F4:1 Bb4:1 A4:1 G4:2 | E4:4 _:2",
        [.49,.56,.53,.65,.50],wet=1.26)
    for b in (28,30,33,34,35):
        s.n("bass",6*b,c[b][0],5.72,.34,attack=.46,shape="arch")
    for i,b in enumerate((32,34,35)):
        rolled(s,6*b,[c[b][1]+12,c[b][2]+12,c[b][3]+12],(.42,.46,.51)[i],.36,d=4.)
    s.n("trem",208.6,"E5",7.2,.25,attack=.78,shape="rise")
    swell(s,"horn",210,5.64,"A3",.46)
    # Return as a round. The inner line is now a moving countermelody.
    bed(s,c,36,44,[(36,.54),(39,.67),(41,.62),(44,.66)],
        [("bass",0,.88),("cello",1,.60),("viola",2,.65)],attack=.23)
    s.line("violin",36,air,[.67,.63,.72,.69,.74,.66,.62,.59],pan=-.44,leg=1.005,attack=.106)
    s.line("horn",36,air,[.55,.51,.62,.59,.61,.56,.51,.46],oct=-1,leg=.956,color=-.15,pan=-.09)
    s.line("flute",37,"_:3 A4:1 B4:1 C#5:1 | D5:4 _:2 | B4:3 G5:1 F#5:1 E5:1 | D5:3 E5:2 G5:1 | F#5:3 D5:3 | A4:2 E5:1 D5:1 C#5:2 | D5:4 _:2",
        [.46,.50,.49,.59,.54,.51,.48],pan=.17,wet=1.26)
    for b in range(36,44):
        r=c[b]; t=b*6
        pulse(s,r,t,[(0,1,1),(2,2,.56),(3,1,.87),(5,1,.58)],.39,duration=.83)
        steps=[r[1],r[1]+12,r[2]+12,r[3]+12,r[2]+12,r[1]+12]
        if b%2==0:
            steps[2],steps[3]=steps[3],steps[2]
            s.n("piano",t,r[2],4.16,.49)
        run(s,"harp",t,steps,1,(.49,.36),d=2.58)
    silver(s,216,.31)
    timp(s,216,"D3",.39,d=2.95)
    # Pay-off on the vi; let the brass clear before the final quiet cadence.
    bed(s,c,44,52,[(44,.68),(46,.74),(48,.63),(49,.54),(51,.45),(52,.33)],
        [("bass",0,.92),("cello",1,.67),("viola",2,.61)],attack=.25)
    s.line("violin",44,"G4:2 D5:1 F#5:2 E5:1 | E5:3 A5:2 G5:1 | F#5:1.5 E5:.5 D5:1 B4:2 A4:1 | C#5:3 D5:2 _:1",
        [.77,.80,.77,.71],pan=-.39)
    s.line("violin",48,"B4:1 E5:1 D5:1 G4:3 | F#4:2 B4:1 A4:3 | G4:4 E4:2 | F#4:1 G4:1 E4:1 C#4:3",
        [.69,.59,.47,.40],pan=-.39)
    s.line("cello",44,"B3:2 D4:1 B3:1 A3:1 G3:1 | E3:3 A3:3 | D4:3 F#4:1 E4:1 D4:1 | A3:4 _:2",
        [.61,.53,.64,.55],pan=.39,shape="sing")
    s.line("flute",44,"D5:3 B4:1 A4:1 G4:1 | A4:2 C#5:1 E5:3 | D5:4 _:2", [.47,.54,.51],pan=.13)
    for b in range(44,52):
        r=c[b]; t=b*6
        rolled(s,t,[r[1],r[2],r[3]],.52 if b<=48 else .36,.066,d=4.58,k="piano")
        if b<49:
            pulse(s,r,t,[(0,1,1),(2,2,.56),(3,1,.87),(5,1,.58)],.38,duration=.76)
            s.n("harp",t+3.02,r[3]+12,3.5,.42)
        if b in (44,46):
            timp(s,t,r[0],.36)
    run(s,"harp",306,"A3 E4 G4 B4 A4 E4",.83,(.43,.29),d=3.16)
    s.n("flute",309,"A4",4.11,.34,shape="arch")
    # Dissolve to the sound of the harp used in the first measure.
    s.n("cello",312,"D3",10.93,.34,shape="arch",attack=.44)
    s.n("viola",312,"F#3",9.96,.28,shape="arch",attack=.46)
    s.n("violin",312,"A4",13.08,.24,shape="arch",attack=.84)
    rolled(s,312,chord("D3 A3 E4 F#4 A4"),.54,.119,d=5.26)
    s.n("piano",315.2,"E5",3.91,.39,wet=1.34)
    s.n("piano",318.1,"D5",4.11,.41,wet=1.34)
    rolled(s,324,chord("D3 A3 D4 E4 F#4 A4"),.42,.204,d=5.81)
    s.n("piano",328.09,"D4",5.15,.37,wet=1.42)
    s.n("harp",329.97,"D5",4.45,.31,wet=1.21)
    return s


if __name__=="__main__":
    write_score(valley())
