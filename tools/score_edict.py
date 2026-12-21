"""Third spring: no more seats. A letter theme in three that cannot complete its cadence."""
from score_engine import Score, note, chord, draw, write_score
from score_parts import bed, boom, gong, silver, rolled, swell, run, pulse, timp, rumble, voicings


LETTER="""E4:.75 C4:.25 B3:1.24 _:.26 A3:.5 | B3:2 E3:1 |
          G3:1 A3:.5 C4:1 B3:.5 | A3:1.95 _:1.05 |
          A3:1 C4:1.5 E4:.5 | D4:1 B3:1 G#3:1 |
          F3:1.66 E3:.67 D3:.67 | E3:2.43 _:.57"""


def edict():
    # 04 • 退回的车票
    s=Score("edict",60,[(0,48),(3,53),(7,51),(8,57),(11,59),(14,55),(15.9,48),
        (16,60),(20,64),(23,59),(24,66),(28,68),(31,64),(32,59),(36,55),(39,51),
        (40,62),(44,64),(47,55),(48,53),(52,48),(55,45),(56,51),(59,41)],
        2301,meter=3,hall=1.14,tail=2.3,lufs=-19.65)
    c=voicings(s,"""
    A1 E3 A3 E4 | A1 E3 B3 E4 | A1 E3 C4 E4 | A1 E3 B3 E4
    F2 C3 A3 E4 | E2 B2 G#3 E4 | D2 A2 F3 C4 | E2 B2 G#3 D4
    A1 E3 C4 E4 | G#1 E3 B3 E4 | G1 D3 C4 E4 | F#1 D3 A3 D4
    F1 C3 E3 A3 | E1 B2 D3 G#3 | D2 A2 F3 C4 | E2 B2 G#3 D4
    A1 E3 C4 E4 | G#1 E3 B3 E4 | G1 D3 C4 E4 | F#1 D3 A3 D4
    F1 C3 E3 A3 | E1 B2 D3 G#3 | D2 A2 F3 C4 | E2 B2 G#3 D4
    C2 G2 E3 D4 | B1 G2 D3 B3 | A1 E3 G3 C4 | G1 D3 F3 B3
    F2 C3 A3 C4 | E2 B2 G3 D4 | D2 A2 F3 E4 | E2 B2 G#3 D4
    F2 C3 A3 E4 | F2 C3 G3 D4 | A1 E3 C4 E4 | E2 B2 G3 D4
    D2 A2 F3 E4 | C2 G2 E3 B3 | F2 C3 A3 E4 | E2 B2 G#3 D4
    A1 E3 B3 E4 | G#1 E3 B3 E4 | G1 D3 C4 E4 | F#1 D3 A3 D4
    F1 C3 E3 A3 | E1 B2 D3 G#3 | D2 A2 F3 C4 | E2 B2 G#3 D4
    F2 C3 A3 E4 | E2 B2 G3 D4 | D2 A2 F3 C4 | E2 B2 G#3 D4
    A1 E3 C4 E4 | G#1 E3 B3 E4 | G1 D3 C4 E4 | F#1 D3 A3 D4
    F1 C3 E3 A3 | E1 B2 D3 G#3 | A1 E3 B3 E4 | A1 E3 A3 E4
    """)
    # Leave the bandwidth for the announcement. A line tries to begin three times.
    s.n("cello",.1,"A2",11.7,.30,attack=.99,shape="arch",pan=.08,wet=1.35)
    s.n("viola",1.2,"E3",10.2,.24,attack=.90,shape="arch")
    s.n("violin",3.1,"B4",2.8,.17,attack=.93,shape="arch",wet=1.56)
    s.n("violin",6.05,"C5",2.9,.21,attack=.76,shape="arch",wet=1.56)
    s.n("violin",9.05,"B4",3.1,.24,attack=.76,shape="arch",wet=1.56)
    for t,p,v in ((.20,"E4",.34),(.96,"C4",.26),(3.14,"E4",.33),(3.89,"C4",.25),(4.17,"B3",.31),
                  (8.52,"A3",.26),(9.05,"B3",.35),(11.11,"E3",.23)):
        s.n("piano",t,p,2.28,v,wet=1.31,color=-.21)
    s.n("bass",11.94,"F2",2.9,.33,attack=.55,shape="arch")
    s.n("bass",14.96,"E2",2.8,.34,attack=.50,shape="arch")
    s.n("horn",12.01,"A3",2.9,.30,shape="arch",wet=1.55)
    s.n("horn",15.11,"G#3",2.8,.35,shape="arch",wet=1.46)
    s.n("cello",17.96,"F3",2.75,.31,attack=.65,shape="ten")
    s.n("cello",21.01,"E3",1.76,.34,attack=.35,shape="fall")
    s.n("piano",18.04,"D3",3.7,.42)
    s.n("piano",21,"E2",2.25,.42)

    # A clerk at the ticket window; a chromatic descent over eight measures.
    s.line("piano",8,LETTER,[.71,.62,.67,.61,.68,.62,.57,.59],leg=1.51,wet=1.27,pan=-.12)
    bed(s,c,8,16,[(8,.39),(11,.33),(13,.41),(15,.36),(16,.32)],
        [("cello",0,1.,12),("violin",3,.42)],shape="arch",attack=.35)
    for b in range(8,16):
        t=b*3;r=c[b]
        s.n("piano",t-.035,r[0]+12,2.92,.48,color=-.18,pan=-.09)
        if b in (8,10,12,14,15):
            s.n("piano",t+.96,r[1]+(12 if r[1]<48 else 0),1.53,.31,color=-.2)
        if b>11:
            s.n("viola",t+.07,r[2],2.68,.32,attack=.41,shape="arch")
    s.n("flute",34.1,"D5",1.9,.28,wet=1.62,shape="arch")
    s.line("flute",12,"C5:1.6 A4:1.4 | B4:2.6 _:.4 | A4:1 E4:1 F4:1 | E4:1.82 _:1.18",
        [.44,.39,.42,.38],pan=-.24,wet=1.31,shape="arch")

    # The mother answers. Piano right hand falls silent.
    bed(s,c,16,24,[(16,.47),(18,.45),(21,.50),(23,.46),(24,.54)],
        [("bass",0,.79),("viola",2,.56)],shape="ten",attack=.26)
    s.line("cello",16,LETTER,[.65,.61,.72,.62,.68,.64,.58,.61],pan=.17,
        attack=.133,leg=1.018,color=-.18,shape="sing",wet=.89)
    s.line("violin",17,"_:1 E4:2 | G4:1.5 E4:1.5 | F#4:2.5 _:.5 | E4:1 A4:2 | G#4:2 B4:1 | A4:1 E4:.5 F4:1.5 | E4:2.41 _:.59",
        [.28,.39,.37,.44,.46,.48,.37],attack=.25,pan=-.51,shape="arch")
    for b in range(16,24):
        t=3*b;r=c[b]
        rolled(s,t,[r[0]+12,r[1]],.42,.073,k="piano",d=2.73)
        if b%2:
            s.n("piano",t+2.1,r[3]+12,1.72,.34,wet=1.54)
    s.n("harp",65.84,"D4",3.67,.42)
    s.n("harp",68.77,"G#4",2.97,.38)

    # A brief imagined home in C major. Different families of instruments answer.
    bed(s,c,24,32,[(24,.51),(25,.54),(28,.59),(30,.53),(32,.51)],
        [("bass",0,.86),("cello",1,.66),("viola",2,.61)],shape="ten",attack=.20)
    s.line("oboe",24,"""_:1 E4:1 F4:1 | G4:1.5 B4:.5 D5:1 | C5:1 E5:1.5 D5:.5 | B4:2.25 _:.75 |
                      A4:1 C5:1 D5:1 | G4:1.5 B4:.5 E5:1 | F5:1 E5:1 D5:1 | B4:2.26 _:.74""",
        [.59,.60,.69,.61,.58,.63,.68,.62],pan=.11,wet=1.13,leg=.96)
    s.line("violin",24,"G4:1 C5:2 | B4:2.65 _:.35 | A4:1 B4:1 C5:1 | D5:2 G4:1",
        [.44,.46,.51,.53],shape="arch",pan=-.44)
    s.line("violin",28,"C5:1 A4:1 F4:1 | G4:1 E4:2 | F4:1 A4:1 C5:1 | B4:1 A4:1 G#4:1",
        [.57,.54,.61,.55],shape="sing",pan=-.44)
    s.line("flute",28,"_:1 F5:2 | E5:2 G5:1 | A5:1 G5:1 F5:1 | E5:2.58 _:.42",
        [.31,.46,.52,.43],pan=-.07,wet=1.35)
    for b in range(24,32):
        t=b*3;r=c[b]
        s.n("piano",t,r[0]+12,2.82,.47,color=-.16)
        rolled(s,t+1,[r[1]+12,r[2]+12],.38,.073,k="piano",d=1.63)
        s.n("harp",t+2.08,r[3]+12,1.85,.35)
    # Waiting for the next name that never comes.
    s.n("piano",96,"F3",4.89,.62)
    s.n("piano",96.08,"C4",5.14,.51)
    s.n("piano",96.26,"E5",4.9,.43)
    s.n("piano",99,"G4",3.48,.42)
    s.n("piano",101.05,"D5",3.20,.45)
    s.line("cello",32,"A3:2.5 _:.5 | G3:1 D3:2 | E3:2 C3:1 | B2:2.35 _:.65",
        [.51,.49,.50,.37],shape="arch",pan=.22,wet=1.33)
    s.n("violin",101.98,"E4",5.7,.31,shape="arch",attack=.65)
    s.n("viola",102.04,"C4",2.91,.29,shape="arch",attack=.42)
    s.n("viola",105.01,"B3",2.84,.27,shape="arch",attack=.45)
    s.n("horn",103.1,"A3",1.75,.33,shape="arch",wet=1.55)
    s.n("horn",105.07,"G3",2.81,.37,shape="arch",wet=1.39)
    s.line("piano",36,"F4:.75 E4:.25 D4:2 | G3:1 B3:1 E4:1 | A3:1 C4:1 E4:1 | G#3:1.82 _:1.18",
        [.59,.43,.51,.41],leg=1.55,wet=1.49)
    for b in range(36,40):
        s.n("bass",3*b,c[b][0],2.66,.39,shape="arch",attack=.5)
        s.n("cello",3*b,c[b][1],2.56,.37,shape="rise",attack=.41)
        s.n("viola",3*b,c[b][2],2.76,.37,shape="arch",attack=.37)
    s.n("trem",114.45,"E5",4.8,.25,shape="rise",attack=.67)
    # The station's two voices sing the same line, but in different octaves.
    bed(s,c,40,48,[(40,.55),(42,.61),(44,.71),(46,.66),(48,.51)],
        [("bass",0,.98),("viola",2,.71),("horn",1,.66)],attack=.22)
    s.line("violin",40,LETTER,[.77,.75,.82,.76,.88,.84,.73,.62],oct=1,pan=-.24,leg=1.019)
    s.line("cello",40,LETTER,[.63,.56,.67,.61,.72,.68,.57,.54],pan=.37,leg=1.006,color=-.09)
    s.line("flute",42,"E5:1.5 D5:1.5 | D5:2.7 _:.3 | C5:1 E5:2 | B4:1 D5:2 | A4:1 C5:1 D5:1 | B4:2.2 _:.8",
        [.48,.44,.55,.49,.52,.45],shape="arch",pan=-.10)
    s.line("violin",44,"E4:2.5 _:.5 | G#4:1 B4:1 G#4:1 | A4:3 | G#4:2.2 _:.8",
        [.48,.51,.49,.37],shape="arch",pan=-.58)
    for b in range(40,48):
        r=c[b];t=b*3
        rolled(s,t,[r[0]+12,r[1],r[2]],.48,.074,d=2.96,k="piano")
        if b in (40,41,44,46):
            rolled(s,t+1.03,[r[2]+12,r[3]+12],.36,.16,d=2.33)
    # Deceptive cadence. A single oboe outlasts the ensemble.
    bed(s,c,48,52,[(48,.51),(49,.45),(51,.42),(52,.32)],
        [("bass",0,.94),("cello",1,.71),("viola",2,.67)],attack=.43,shape="arch")
    s.line("oboe",48,"C5:1 G4:.5 A4:1.5 | B4:2 G4:1 | F4:1 D4:1 A4:1 | G#4:2.38 _:.62",
        [.58,.47,.50,.46],wet=1.33,pan=.14,shape="sing")
    s.n("violin",144,"E5",3.36,.31,shape="arch",attack=.42)
    s.n("violin",147,"D5",2.8,.28,shape="arch",attack=.40)
    s.n("piano",150,"D3",3.,.47)
    s.n("piano",153,"E3",2.,.41)
    # Resolve the chromatic bass only at the very end.
    s.line("piano",52,LETTER,[.57,.42,.46,.41,.47,.40,.38,.32],leg=1.47,wet=1.51)
    for b in range(52,58):
        s.n("cello",3*b,c[b][0]+12,2.88,.42-.014*(b-52),shape="arch",attack=.45)
    s.n("viola",162.3,"E3",5.48,.21,shape="arch",attack=.74)
    s.n("violin",166.6,"A4",6.97,.18,shape="arch",attack=.70)
    rolled(s,173.96,[45,52,59],.34,.15,d=4.31,k="piano",wet=1.39)
    s.n("piano",177,"A3",2.76,.36,color=-.21,wet=1.59)
    return s


if __name__=="__main__":
    write_score(edict())
