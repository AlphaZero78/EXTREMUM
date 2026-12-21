"""The far side of the valley. Wide intervals and a call passed across the ridge."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings


def explore():
    # 13 • 山口之外。Written in A, alternating between Lydian and Mixolydian colors.
    s=Score("explore",60,[(0,53),(4,58),(8,65),(12,68),(16,67),(20,74),
        (24,79),(27,74),(31,63),(32,55),(35,54),(39,62),(40,69),(44,72),(48,77),
        (51,79),(54,71),(56,61),(59,50)],3337,meter=4,hall=1.32,tail=2.97,lufs=-19.45)
    c=voicings(s,"""
    A1 E3 A3 B3 | A1 E3 B3 D#4 | A1 E3 C#4 F#4 | A1 E3 B3 D#4
    A1 E3 A3 B3 | G#1 E3 B3 F#4 | F#1 C#3 A3 E4 | E2 B2 G#3 D4
    A1 E3 C#4 B4 | B1 F#2 D#3 A3 | D2 A2 F#3 E4 | A1 E3 C#4 F#4
    F#1 C#3 A3 E4 | G1 D3 B3 F#4 | D2 A2 F#3 E4 | E2 B2 G#3 D4
    A1 E3 C#4 B4 | E2 B2 G#3 D#4 | F#1 C#3 A3 E4 | D2 A2 F#3 E4
    A1 E3 C#4 B4 | G1 D3 B3 F#4 | D2 A2 F#3 E4 | E2 B2 G#3 D4
    F#1 C#3 A3 E4 | C#2 G#2 E3 B3 | A1 E3 C#4 B4 | B1 F#2 D#3 A3
    D2 A2 F#3 E4 | A1 E3 C#4 F#4 | G1 D3 B3 F#4 | E2 B2 G#3 D4
    A1 E3 A3 B3 | A1 E3 B3 D#4 | A1 E3 C4 G4 | G1 D3 B3 F4
    F1 C3 A3 E4 | E2 B2 G3 D4 | D2 A2 F3 E4 | E2 B2 G#3 D4
    F#1 C#3 A3 E4 | E2 B2 G#3 D#4 | D2 A2 F#3 E4 | A1 E3 C#4 B4
    B1 F#2 D#3 A3 | C#2 G#2 E3 B3 | D2 A2 F#3 E4 | E2 B2 G#3 D4
    A1 E3 C#4 B4 | B1 F#2 D#3 A3 | D2 A2 F#3 E4 | A1 E3 C#4 F#4
    F#1 C#3 A3 E4 | G1 D3 B3 F#4 | D2 A2 F#3 E4 | E2 B2 G#3 D4
    A1 E3 A3 B3 | A1 E3 B3 D#4 | A1 E3 C#4 F#4 | A1 E3 A3 B3
    """)
    reach="""A3:1 E4:2 C#4:.5 B3:.5 | D#4:2 F#4:1 B3:1 |
             A3:1.5 D4:.5 F#4:1 E4:1 | C#4:2 A3:1.43 _:.57 |
             C#4:1 A4:2 G#4:.5 F#4:.5 | G4:2 D4:1 B3:1 |
             A3:1 D4:1 F#3:1 A3:1 | E3:1.5 B3:.5 E4:1.21 _:.79"""
    far="""C#5:2.5 B4:.5 E5:1 | G#4:1 F#4:1 E4:1 B4:1 |
           A4:1.5 D5:.5 F#5:1 E5:1 | B4:1 E5:2 _:1"""
    # No ostinato in the first thirty seconds. Each call returns from a different ridge.
    s.n("bass",0,"A1",14.73,.53,shape="arch",attack=1.4,pan=.0)
    s.n("pipes",.21,"E3",12.67,.34,shape="arch",attack=1.36,pan=.03)
    s.n("viola",.72,"A3",8.84,.28,shape="arch",attack=.84)
    s.n("violin",1.29,"B4",9.91,.26,shape="arch",attack=1.18,pan=-.54)
    s.n("trem",5.8,"C#5",8.81,.18,shape="arch",attack=.87,pan=.46)
    s.line("horn",0,"_:1.5 A3:1 E4:1.5 | D#4:1.5 B3:.5 F#3:1.16 _:.84",
        [.52,.45],pan=-.44,wet=1.59,attack=.20,color=-.23)
    s.line("horn",2,"_:1.5 A3:1 E4:1.5 | D#4:1.5 B3:.5 F#3:1.16 _:.84",
        [.38,.33],pan=.49,wet=1.76,attack=.25,color=-.26,tune=-4,alternate=1)
    s.n("harp",5.47,"B4",3.33,.28,wet=1.45)
    s.n("harp",13.46,"F#4",2.71,.31,wet=1.39)
    for b in range(4,8):
        t=4*b;r=c[b]
        s.n("cello",t,r[1],3.93,.42,attack=.49,shape="arch")
        s.n("viola",t,r[2],3.91,.30,attack=.61,shape="arch")
        s.n("harp",t+.06,r[1]+12,3.46,.38,wet=1.31)
    s.line("flute",4,"_:1 E5:1 A5:1.5 B5:.5 | F#5:3 B4:1 | C#5:1 E5:2 F#5:1 | E5:2.47 _:1.53",
        [.45,.43,.54,.44],pan=.14,wet=1.27,shape="arch")
    s.n("cellotrem",27.37,"B2",4.48,.34,shape="rise",attack=.71)
    rumble(s,28.29,"E3",.40,3.55)

    # The pass opens. The first call is a perfect fifth, the next note is a ninth.
    bed(s,c,8,16,[(8,.57),(10,.62),(12,.59),(14,.64),(16,.53)],
        [("bass",0,.86),("cello",1,.73),("viola",2,.66)],shape="ten",attack=.31)
    s.line("horn",8,reach,[.77,.67,.73,.67,.80,.71,.67,.61],pan=-.22,
        leg=.979,attack=.10,color=-.16,wet=1.09,gain=.91)
    s.line("violin",10,"F#4:1 A4:1 D5:1 E5:1 | C#5:3 _:1 | A4:1 E5:1 F#5:1 E5:1 | D5:1 G4:1 B4:2 | F#4:1 D5:1 C#5:2 | B4:3.25 _:.75",
        [.44,.49,.60,.57,.55,.47],attack=.19,pan=-.47)
    s.line("reed",12,"F#3:1 C#4:2 A3:1 | B3:2 G3:2 | A3:1 F#3:1 D4:2 | B3:2 E3:1.36 _:.64",
        [.41,.44,.50,.45],pan=.19,shape="arch")
    for b in range(8,16):
        t=4*b;r=c[b]
        if b%2==0:
            rolled(s,t,[r[1],r[2],r[3]],.47,.14,k="piano",d=3.71)
            silver(s,t,.20)
        else:
            run(s,"harp",t+.48,[r[1],r[1]+12,r[2]+12],.84,(.41,.32),d=2.87)
    s.n("glock",32.06,"B5",4.84,.22,wet=1.36)
    s.n("glock",48.16,"F#6",4.83,.19,wet=1.44)
    # Footsteps become a pulse. More than one party is on the move.
    bed(s,c,16,24,[(16,.59),(19,.55),(20,.62),(23.9,.61)],
        [("bass",0,.86),("cello",1,.72),("violin",3,.44)],attack=.25)
    s.line("flute",16,far,[.63,.58,.69,.61],pan=-.14,leg=.993)
    s.line("oboe",20,"E4:1 A4:1 C#5:1 B4:1 | D5:2 B4:1 G4:1 | A4:1 F#4:1 D4:1 E4:1 | G#4:2.62 _:1.38",
        [.60,.57,.65,.55],pan=.17,wet=1.21)
    s.line("viola",16,"A3:1 E4:2 C#4:1 | B3:2.17 _:.83 G#3:1 | C#4:1 A3:1 F#3:1 E4:1 | D4:2.65 _:1.35",
        [.46,.45,.54,.48],pan=.12)
    s.line("bassoon",20,"C#3:2 B2:1 A2:1 | G2:1 D3:1 B2:1 F#3:1 | F#3:3 _:1 | E3:2 B2:2",
        [.47,.44,.51,.49],pan=.28)
    for b in range(16,24):
        t=b*4;r=c[b]
        pulse(s,r,t,[(0,1,1),(1.5,2,.74),(2.5,1,.82),(3.5,2,.61)],.39,"pizz",duration=1.26)
        s.hit("tenor",t+.01,.30,b%2,-3.15,d=2.12,wet=1.33)
        if b%2:
            s.hit("tenor",t+2.56,.24,1,-2.16,d=1.42,wet=1.29)
        s.n("harp",t+1,r[1]+24,2.29,.33)
    rumble(s,92,"E3",.49,3.83)
    # A bridge over the gorge. Countermelody passes from low desks to high.
    bed(s,c,24,32,[(24,.65),(26,.71),(29,.76),(31.8,.45)],
        [("bass",0,.97),("viola",2,.74),("horn",1,.67)],attack=.20)
    s.line("cello",24,"A3:1 C#4:1 E4:1 F#4:1 | G#3:2 C#4:1 G#3:1 | A3:1 E4:2 B3:1 | D#4:2.51 _:1.49",
        [.68,.61,.73,.64],pan=.24,leg=1.014)
    s.line("violin",26,"E4:1 A4:1 C#5:1.5 B4:.5 | F#4:1 D#5:1 F#5:1 B4:1 | A4:2 D5:1 E5:1 | C#5:1 A4:1 F#5:2 | G5:1 D5:1 B4:1 G4:1 | G#4:1 B4:1 E5:1.26 _:.74",
        [.59,.64,.73,.70,.74,.59],pan=-.40)
    s.line("horn",28,"F#3:1 A3:1 D4:1 E4:1 | A3:1 C#4:1 E4:1 F#4:1 | G4:2 B3:1 D4:1 | E4:2.55 _:1.45",
        [.63,.69,.72,.57],pan=-.33,color=-.12)
    for b in range(24,32):
        t=4*b;r=c[b]
        pulse(s,r,t,[(0,1,1),(.5,1,.62),(1.5,2,.89),(2.5,1,.76),(3,2,.83)],.48)
        if b in (24,28):
            timp(s,t,r[0],.53)
            boom(s,t,.43,pitch=-2.76)
            silver(s,t,.27)
        rolled(s,t+.06,[r[1]+12,r[2]+12],.44,.12,d=3.81)
    # An abandoned university. The open third becomes minor.
    s.n("bass",128.23,"A1",10.19,.45,shape="arch",attack=.70)
    s.n("pipes",128.12,"A3",8.01,.29,attack=.76,shape="arch")
    s.n("trem",128.65,"B4",7.51,.23,shape="arch",attack=.87)
    s.line("solo",32,"_:2 E4:1 A4:1 | D#4:1 F#4:2 B3:1 | C4:2 E4:1 G4:1 | F4:1 G4:1 B3:1.2 _:.8",
        [.44,.49,.52,.47],pan=-.16,leg=1.016,attack=.21,color=-.27,wet=1.14)
    s.line("piano",34,"C4:1 E4:1 G4:2 | B3:2 F4:1 D4:1 | C4:2 F4:2 | E4:1 B3:2 _:1",
        [.42,.37,.48,.42],leg=1.33,color=-.21,wet=1.44)
    s.line("cello",36,"F3:1 A3:1 E4:2 | B3:1 G3:1 E3:1 B2:1 | D3:1 F3:1 A3:1 D4:1 | B3:2 G#3:1.39 _:.61",
        [.54,.52,.60,.58],pan=.18,color=-.14)
    for b in range(34,40):
        t=4*b;r=c[b]
        s.n("viola",t,r[2],3.94,.33,shape="arch",attack=.46)
        s.n("piano",t,r[0]+12,3.97,.40,wet=1.49)
    s.n("flute",153.46,"E5",5.73,.32,shape="arch",wet=1.39)
    s.n("trem",156.39,"G#4",3.61,.26,shape="rise",attack=.54)

    # The weather clears. The next ridge is visible.
    bed(s,c,40,48,[(40,.54),(42,.61),(44,.68),(46,.76),(48,.80)],
        [("bass",0,.88),("cello",1,.73),("viola",2,.66)],attack=.24)
    s.line("violin",40,far,[.58,.59,.66,.61],pan=-.37,leg=1.019,attack=.14)
    s.line("horn",40,"A3:1.5 C#4:.5 E4:1 C#4:1 | G#3:1 E4:2 B3:1 | A3:2 F#3:1 D3:1 | E3:1 A3:2.3 _:.7",
        [.50,.52,.56,.51],pan=-.10,color=-.24,shape="arch")
    s.line("horn",44,"B3:1 D#4:1 F#4:1 B3:1 | G#3:2 E4:2 | F#4:1 D4:1 A3:1 F#3:1 | E3:2 B3:1.29 _:.71",
        [.62,.65,.71,.68],pan=-.18)
    s.line("violin",44,"D#5:2 F#5:1 B4:1 | E5:1 C#5:1 G#4:2 | D5:1 A4:1 F#5:1 E5:1 | D5:1 B4:1 E5:2",
        [.67,.69,.78,.75],pan=-.40)
    s.line("flute",46,"A5:1 D6:1 A5:2 | B5:1 G#5:1 E5:2",[.51,.47],pan=.20,shape="arch")
    for b in range(40,48):
        r=c[b];t=b*4
        rolled(s,t,[r[1],r[2]],.46,.072,d=3.52,k="piano")
        run(s,"harp",t+.5,[r[1]+12,r[2]+12,r[3]+12],1.,(.43,.32),d=2.38)
        if b>=44:
            pulse(s,r,t,[(0,1,1),(1.5,2,.81),(2.5,1,.73),(3,2,.83)],.46)
            timp(s,t,r[0],.45)
    rumble(s,186.22,"E3",.66,5.51)
    s.hit("cym",186.09,.38,2,-1.90,d=6.61,shape="arch")
    # A line across the whole horizon. Distant signal, air, voices close at hand.
    bed(s,c,48,56,[(48,.77),(50,.80),(52,.85),(54,.79),(56,.47)],
        [("bass",0,.97),("tuba",0,.59),("viola",2,.68),("cello",1,.77)],attack=.18)
    s.line("horn",48,reach,[.94,.84,.89,.77,.95,.83,.80,.70],pan=-.20,gain=.67,leg=.977)
    s.line("violin",48,reach,[.83,.74,.78,.73,.86,.77,.77,.65],oct=1,pan=-.44,leg=1.012)
    s.line("trumpet",48,"C#4:1 E4:2 A4:1 | B4:2 F#4:1 D#4:1 | D4:1 A4:2 F#4:1 | E4:2.71 _:1.29",
        [.60,.59,.64,.54],pan=.12,color=-.24)
    s.line("cello",52,"F#3:1 A3:1 C#4:1 E4:1 | D4:2 B3:1 G3:1 | F#3:1 D4:1 A3:1 D3:1 | E3:2 B3:1.43 _:.57",
        [.69,.73,.71,.62],pan=.39)
    s.line("flute",52,"A5:2 C#6:1 B5:1 | G5:1 D5:2 B4:1 | D5:1 F#5:1 E5:2 | G#5:3 _:1",
        [.55,.51,.60,.54],pan=.20,shape="arch")
    for b in range(48,56):
        r=c[b];t=b*4
        if b in (48,52):
            boom(s,t,.60,pitch=-2.11)
            silver(s,t,.44)
            timp(s,t,r[0],.58,d=2.76)
            s.n("glock",t+.10,r[1]+36,3.52,.26)
        s.n("pipes",t,r[1],3.93,.44,shape="arch",attack=.35)
        s.n("trombone",t,r[1],3.72,.52,shape="rise")
        if b<55:
            pulse(s,r,t,[(0,1,1),(.5,1,.56),(1.5,2,.76),(2,1,.87),(3.5,2,.61)],.48)
            s.hit("tenor",t+2.52,.39,2+b%2,-2.68,d=1.53)
        rolled(s,t+1.7,[r[1]+12,r[2]+12,r[3]+12],.41,.15,d=2.53)
    # Return of the echo, this time on the other side of the pass.
    s.n("bass",224,"A1",10.54,.51,shape="arch",attack=.65)
    s.n("cello",224.25,"E3",9.1,.36,shape="arch",attack=.89)
    s.n("violin",224.71,"B4",11.72,.27,shape="arch",attack=.79)
    s.line("horn",56,"_:1.5 A3:1 E4:1.5 | D#4:1.5 B3:.5 F#3:1.16 _:.84",
        [.49,.41],pan=.44,wet=1.48,attack=.19,color=-.24)
    s.line("horn",58,"A3:1 E4:1.5 C#4:1.5 | A3:2.97 _:1.03",
        [.39,.31],pan=-.39,wet=1.63,attack=.23,color=-.26,alternate=1)
    rolled(s,235.39,chord("A3 E4 B4 A4"),.32,.168,d=3.63,k="harp",wet=1.49)
    return s


if __name__=="__main__":
    write_score(explore())
