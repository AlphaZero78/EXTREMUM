"""Extremum • The station lights. The opening motif returns in The Pole and Thaw."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings

# Main whistle call: a fifth up, a fourth down, then a semitone up.
CALL="""D4:1.5 A4:.5*1.04 E4:1 F4:1 | C4:2.5 D4:.5 E4:1 |
        G4:2 F4:1 E4:.5 D4:.5 | C#4:2.35 A3:1.25 _:.4"""
ANSWER="""D4:1.5 A4:.5 C5:1 A4:1 | G4:1.5 F4:.5 E4:1 D4:1 |
          F4:2 E4:.75 D4:.75 C#4:.5 | D4:3.1 _:0.9"""
REPRISE="""D4:1.5 A4:.5 E4:1 F4:1 | C4:2.5 D4:.5 E4:1 |
           G4:1.5 A4:.5 F4:1 E4:.5 D4:.5 | E4:2.5 A4:1.5 |
           Bb4:1.5 A4:.5 G4:1 F4:1 | A4:1.5 C5:.5 A4:1 G4:1 |
           E4:1 F4:.5 G4:.5 E4:1 D4:.5 C#4:.5 | D4:3.6 _:.4"""


def station():
    # 01 • 北站亮灯
    s=Score("station",54,[(0,58),(1,61),(3,59),(4,66),(7,64),(8,67),(11,66),
        (12,69),(17,73),(19,66),(20,60),(23,64),(26,64),(27.7,58),(28,68),
        (31,74),(34,78),(35,73),(35.78,54),(36,71),(40,74),(43,70),(46,66),
        (47.7,52),(48,58),(51,52),(53,46)],2891,hall=1.05,tail=2.25,lufs=-18.4)
    c=voicings(s,"""
    D2 A2 D3 E4 | D2 A2 F3 E4 | Bb1 F2 A3 D4 | A1 E2 G3 D4
    D2 A2 F3 E4 | Bb1 F2 A3 D4 | G1 D3 Bb3 F4 | A1 E3 G3 E4
    Bb1 F2 A3 D4 | C2 G2 Bb3 E4 | A1 A2 G3 E4 | D2 A2 F3 E4
    D2 A2 F3 A3 | C2 G2 Bb3 E4 | G1 D3 B3 D4 | Bb1 F2 A3 D4
    Bb1 F2 D3 G3 | F2 C3 A3 C4 | A1 E3 G3 E4 | D2 A2 F3 D4
    F2 C3 A3 G4 | C2 G2 E3 E4 | D2 A2 F3 E4 | Bb1 F2 D3 F4
    G1 D3 A3 Bb3 | D2 A2 F3 C4 | Eb2 Bb2 G3 D4 | A1 E3 G3 C#4
    D2 A2 F3 A3 | D2 A2 F3 E4 | Bb1 F2 D3 A3 | G1 D3 Bb3 E4
    F2 C3 A3 G4 | C2 G2 E3 D4 | Bb1 F2 D3 A3 | A1 A2 E3 G3
    D2 A2 F3 A3 | Bb1 F2 A3 D4 | G1 D3 Bb3 F4 | A1 E3 A3 D4
    G1 D3 Bb3 F4 | F2 C3 A3 E4 | A1 E3 G3 E4 | D2 A2 F3 A3
    Bb1 F2 D3 A3 | G1 D3 Bb3 F4 | A1 E3 G3 E4 | D2 A2 F3 D4
    D2 A2 D3 A3 | D2 A2 F3 E4 | Bb1 F2 A3 D4 | A1 E3 G3 E4
    D2 A2 F3 E4 | D2 A2 D3 A3
    """)

    # A frozen power station. A piano answer hangs above an open fifth.
    boom(s,.04,.54,pitch=-2.1)
    gong(s,.18,.31)
    s.n("bass",0,"D2",7.95,.54,shape="arch",pan=.06,attack=.22)
    s.n("cello",.12,"A2",7.65,.44,shape="arch",attack=.51)
    s.n("viola",.55,"D3",6.95,.41,shape="rise",attack=.72)
    s.n("trem",.62,"E5",6.7,.216,shape="arch",attack=1.03,pan=-.22)
    s.line("piano",0,"_:1 D4:1.5 A4:.5 E4:1",.65,wet=1.36)
    s.n("piano",4,"F4",2.75,.58,wet=1.32)
    s.n("harp",4.08,"A5",2.8,.26,wet=1.32)
    s.n("piano",6.5,"A3",3.7,.36,wet=1.45)
    s.n("horn",2,"A3",4.7,.42,shape="arch",wet=1.54)
    bed(s,c,2,4,[(2,.42),(3,.51),(4,.32)],attack=.40,shape="arch")
    s.n("piano",8.05,"C4",3.94,.57)
    s.n("harp",8.13,"D5",2.94,.34)
    s.line("horn",2,"_:1 F3:2 D3:1 | E3:2.65 _:1.35",[.51,.46],shape="sing",wet=1.31)
    swell(s,"cellotrem",11.8,3.7,"A2",.48)
    rumble(s,12.0,"A2",.41,3.7)
    rolled(s,15.08,chord("A2 E3 A3 C#4"),.31,spacing=.164)
    
    # The station keeper. Low repeated strokes become the sound of a wheel.
    bed(s,c,4,12,[(4,.52),(6,.48),(7.8,.58),(9,.59),(11,.48),(12,.55)],
        [("bass",0,.95),("cello",1,.72),("viola",2,.57)],attack=.33,shape="ten")
    s.line("cello",4,CALL,[.87,.79,.89,.81],pan=.11,gain=.53,leg=1.024,color=-.08,attack=.14)
    s.line("cello",8,ANSWER,[.90,.86,.84,.78],pan=.11,gain=.72,leg=1.019,color=-.045,attack=.13)
    s.line("violin",5,"A4:2.6 G4:.7 F4:.7 | D4:1.4 D5:2.6 | C#5:2 E5:1.45 _:.55",
        [.33,.43,.36],shape="arch",pan=-.55)
    s.line("violin",8,"D5:2 C5:2 | Bb4:2 G4:2 | A4:1.7 C#5:1 D5:.55 E5:.75 | F5:2.8 _:1.2",
        [.48,.42,.52,.43],shape="sing",pan=-.44)
    s.line("horn",8,"F3:3.1 G3:.9 | C4:2 Bb3:1 G3:1 | A3:3.4 _:.6 | A3:2.5 _:1.5",
        [.45,.51,.49,.46],shape="arch",wet=1.23)
    for b in range(4,12):
        t=4*b
        r=c[b]
        if b in (4,6,8):
            timp(s,t,r[0],.45)
        if b<11:
            pulse(s,r,t,[(0,1,.9),(1.5,1,.72),(2.5,2,.86),(3.5,1,.68)],.39 if b<8 else .47)
        if b in (4,5,7,9,11):
            rolled(s,t+2.44,[r[1]+12,r[2]+12,r[3]+12],.35,spacing=.11,d=1.83)
        if b in (5,8,11):
            s.n("piano",t,r[1],3.2,.50)
    s.n("trem",40.3,"A4",7.6,.36,shape="rise",attack=.67)
    rumble(s,44.5,"D3",.51,3.3)
    run(s,"harp",46.5,"A3 D4 E4 F4 A4 C5",.25,(.28,.55),d=1.75)
    
    # The signal returns in high strings and the minor IV opens into a major IV.
    bed(s,c,12,20,[(12,.66),(14,.77),(15,.69),(18,.81),(19.9,.56)],
        [("bass",0,1.),("cello",1,.82),("viola",2,.74),("horn",3,.56)],attack=.15)
    s.line("violin",12,REPRISE,[.89,.84,.92,.88,.98,.92,.90,.79],oct=1,leg=1.018,pan=-.27,gain=1.45)
    s.line("cello",12,"F3:2 D3:1 A3:1 | G3:2 E3:2 | B3:3 A3:1 | F3:2 G3:1 A3:1",
        [.63,.61,.73,.72],pan=.44)
    s.line("cello",16,"D4:3 Bb3:1 | C4:2 F4:1 D4:1 | C#4:2.5 A3:1.5 | A3:3 _:1",
        [.74,.73,.69,.64],pan=.44)
    s.line("horn",16,"Bb3:1 F3:1 D4:1 C4:1 | C4:2.5 F3:1.5 | G3:2 E3:2 | D3:2.5 _:1.5",
        [.65,.63,.67,.61],pan=-.34)
    lowsteps=[(0,1,1),(.5,1,.65),(1.5,2,.86),(2,1,.9),(2.5,1,.63),(3.5,2,.79)]
    for b in range(12,19):
        t=4*b
        r=c[b]
        pulse(s,r,t,lowsteps,.56 if b!=18 else .68)
        if b>13:
            pulse(s,r,t,[(.5,2,.64),(1,3,.86),(2.5,2,.67),(3,3,.85)],.52,"spic",shift=12)
        timp(s,t,r[0],.52)
        if b%2==0:
            boom(s,t,.50)
            rolled(s,t,[r[2],r[3],r[1]+24],.48)
    silver(s,48,.40)
    rumble(s,73,"A2",.56,2.84)
    silver(s,76,.41)
    gong(s,76,.31)
    rolled(s,76,chord("D2 A2 F3 A3 D4 E4 F4"),.58,.087,k="piano",d=3.49)

    # A letter, close to the microphone. The flute answers the oboe in thirds.
    bed(s,c,20,28,[(20,.45),(22,.38),(24,.48),(26,.53),(28,.43)],
        [("bass",0,.74),("cello",1,.86),("viola",2,.71)],attack=.45,shape="arch")
    s.line("oboe",20,"_:1 C5:1.5 A4:.5 G4:1 | E4:1 G4:1 D5:2 | C5:1.5 A4:.5 E4:1 F4:1 | D4:2.6 _:1.4",
        [.68,.63,.70,.59],pan=.025,gain=.7,wet=1.19)
    s.line("flute",21,"_:2 G5:1 E5:1 | F5:2 E5:1 D5:1 | F5:2.4 _:1.6",[.42,.45,.36],pan=-.22)
    s.line("viola",24,"G3:1 A3:1 D4:1.5 C4:.5 | A3:3 F3:1 | Bb3:2 A3:.5 G3:.5 F3:1 | E3:3.46 _:.54",
        [.68,.64,.72,.65],pan=.17,gain=1.46)
    s.line("flute",24,"_:2 Bb4:1 D5:1 | E5:2.5 C5:.5 A4:1 | G4:2 Bb4:2 | A4:3.2 _:.8",
        [.51,.62,.64,.59],wet=1.22)
    for b in range(20,28):
        t=4*b
        r=c[b]
        rolled(s,t,[r[1],r[2]],.464,spacing=.077,d=3.01,k="piano")
        run(s,"harp",t+.5,[r[1]+12,r[2]+12,r[3]+12],.50,(.33,.43),d=2.18)
        if b%2:
            s.n("piano",t+3,r[3],1.84,.37)
            s.n("harp",t+3.5,r[2]+12,1.59,.38)
    s.n("violin",103.65,"D5",4.14,.41,shape="rise",attack=.58)
    s.n("violin",107.9,"C#5",3.84,.40,shape="fall",attack=.16)
    swell(s,"trem",107.55,4.32,"E5",.32)
    gong(s,110.17,.23)
    boom(s,111,.34,pitch=-6)
    
    # Wheels under snow. The pulse is 3+3+2 inside four, never quantised to audio time.
    bed(s,c,28,35,[(28,.49),(30,.63),(32,.71),(35,.79)],
        [("bass",0,.97),("viola",2,.76),("cellotrem",1,.55)],attack=.22,shape="rise")
    s.line("horn",28,"D3:3 E3:1 | F3:1 D3:1 A3:1.6 _:.4 | Bb3:2 A3:1 F3:1 | G3:2 D4:2",
        [.57,.61,.64,.76],pan=-.33,shape="sing")
    s.line("horn",32,"C4:1 A3:1 G3:1 F3:1 | E3:1 G3:1 C4:2 | D4:2 F4:1 D4:1 | C#4:2.50 _:1.50",
        [.71,.77,.79,.79],pan=-.33)
    s.line("violin",30,"F4:2 D5:2 | Bb4:3 A4:1 | C5:1.5 A4:.5 G4:2 | E5:2 D5:1 C5:1 | F5:2 E5:1 D5:1 | E5:2.36 _:1.64",
        [.46,.52,.60,.68,.75,.73])
    for b in range(28,36):
        t=4*b
        r=c[b]
        mult=draw(b,[(28,.47),(31,.59),(34,.79),(35,.82)])
        grid=[(0,1,1),(.5,1,.58),(1,2,.70),(1.5,1,.94),(2,2,.69),(2.5,1,.62),(3,2,.91),(3.5,1,.62)]
        pulse(s,r,t,grid[:5] if b==35 else grid,mult)
        if b>=30:
            grid2=[(.5,2,.82),(1.5,3,.96),(2.5,2,.82),(3,3,.68),(3.5,2,.79)]
            pulse(s,r,t,grid2[:2] if b==35 else grid2,mult*.78,"spic",shift=12)
        if b in (28,30,32,34):
            boom(s,t,mult*.94)
            timp(s,t,r[0],mult)
        if b in (30,31,33,34):
            timp(s,t+3,r[1],mult*.95)
        if b>=32 and b<=34:
            swell(s,"trombone",t,3.78,r[1],mult*.69)
            swell(s,"trem",t,3.96,r[3]+12,mult*.63)
    rumble(s,138,"A2",.84,4.33)
    boom(s,140,.75,pitch=-2)
    s.n("bass",140,"A1",2.52,.85,shape="marc",release=.32)
    s.n("cello",140,"E3",2.49,.78,shape="marc",release=.24)
    s.n("piano",143,"A3",1.58,.47)
    s.n("piano",143.32,"D4",1.2,.39)

    # The same first four notes in two registers. Another melody passes below.
    bed(s,c,36,48,[(36,.91),(38,.83),(40,.92),(42,.88),(43,.78),(45,.92),(46,.84),(48,.43)],
        [("bass",0,1.),("cello",1,.74),("viola",2,.76),("violin",3,.52)],attack=.144)
    s.line("violin",36,REPRISE,[1.08,.98,1.02,.95,1.08,1.,1.02,.88],oct=1,leg=1.011,pan=-.41,gain=1.61,color=.02)
    s.line("horn",36,REPRISE,[.91,.79,.89,.86,.93,.82,.88,.81],pan=-.13,gain=.87,leg=.98)
    s.line("cello",36,"A3:2 F3:1 G3:1 | D4:2 C4:1 Bb3:1 | D4:1.5 C4:.5 Bb3:1 A3:1 | A3:3.19 _:.81",
        [.76,.86,.83,.81],pan=.36)
    s.line("cello",40,"D4:2 G3:1 Bb3:1 | F3:2 C4:2 | C#4:1 D4:1 C#4:1 A3:1 | F3:1.5 A3:.5 D4:2",
        [.84,.85,.87,.89],pan=.36)
    s.line("violin",44,"F5:1 D5:1 A5:1.5 G5:.5 | F5:1 G5:.5 F5:.5 E5:1 D5:1 | C#5:2 E5:1.5 D5:.5 | D5:3.74 _:.26",
        [.97,1.,.96,.82],pan=-.44,gain=1.5)
    s.line("horn",44,"D4:1.5 F4:.5 D4:1 C4:1 | Bb3:1 D4:1 G4:1 F4:1 | E4:3 _:1 | D4:3.7 _:.3",
        [.92,.91,.88,.74],pan=-.18,gain=.70)
    s.line("flute",40,"D6:2 Bb5:1 A5:1 | C6:2 A5:2 | G5:2 E5:1 C#5:1 | D5:2 A5:2",
        [.60,.61,.58,.60],pan=.14)
    for b in range(36,47):
        t=4*b
        r=c[b]
        if b<43 or b>=44:
            pulse(s,r,t,lowsteps,.68)
            pulse(s,r,t,[(.5,2,.66),(1,3,.92),(2.5,2,.7),(3,3,.92)],.58,"spic",shift=12)
            s.n("trombone",t,r[1],3.8,.72,shape="marc",pan=.23)
        if b in (36,38,40,42,44,46):
            boom(s,t,.80,large=b in (36,40,44,46),pitch=-1)
            timp(s,t,r[0],.89,d=2.7)
            rolled(s,t,[r[1]+12,r[2]+12,r[3]+12],.62,d=2.9)
        elif b!=43:
            timp(s,t+1.5,r[0],.61)
            timp(s,t+3,r[0],.63)
        if b in (36,40,44):
            silver(s,t,.66,large=True)
        if b in (37,39,41,45):
            swell(s,"trem",t+.13,3.73,r[3]+12,.51)
    gong(s,144,.44,large=True)
    rumble(s,169.2,"A2",.74,2.77)
    rumble(s,183,"A2",.81,4.82)
    boom(s,188,.80,large=True,pitch=-2)
    silver(s,188,.61)
    gong(s,188.04,.52,large=True)
    s.n("cello",188,"D3",3.91,.74,shape="fall",pan=.13)
    s.n("bass",188,"D2",3.92,.67,shape="fall",pan=-.02,alternate=1)
    
    # Warm light in the window. The cadence leaves the A and D unresolved.
    bed(s,c,48,53,[(48,.46),(49,.38),(50,.39),(52,.35),(53,.20)],
        [("bass",0,.82),("cello",1,.77),("viola",2,.57)],attack=.61,shape="arch")
    s.line("piano",48,CALL,[.69,.58,.55,.51],leg=1.65,pan=-.08,wet=1.48)
    s.line("cello",49,"A3:2 F3:2 | D3:3.6 _:.4 | E3:2 C#3:2 | D3:3.84 _:.16",[.54,.48,.47,.44],pan=.28,shape="arch")
    s.n("flute",200,"D5",2.94,.26,shape="arch")
    s.n("harp",200.09,"F5",3.85,.37)
    rolled(s,208,chord("D2 A2 D3 A3 D4 E4 A4"),.41,.103,k="piano",d=5.7)
    s.n("harp",210.4,"D5",3.38,.32,wet=1.33)
    s.n("violin",207.94,"A4",6.84,.24,shape="arch",attack=.89)
    return s


if __name__=="__main__":
    write_score(station())
