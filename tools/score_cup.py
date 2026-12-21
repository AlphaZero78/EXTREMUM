"""《第五格水票》 • The fifth square. Chamber cue for the Seventh City's hall.

Rebuild with the original two sample caches installed:
    python -B -X utf8 tools/score_cup.py
"""
from __future__ import annotations

import sys
sys.dont_write_bytecode = True
import numpy as np

from score_engine import Score, SR, draw, filt, integrated, level, write_score
from score_parts import voicings


class ReceivingHall(Score):
    """Four notes are available on the ticket. No desk plays on beat five."""

    def n(self, k, beat, p, d, v, *args, **kw):
        left = 4.0 - beat % 5
        if left < .235:
            raise ValueError(f"Unoccupied fifth beat at {beat}")
        # Bow and breath release before beat five. The room, not a volume gate,
        # carries the previous sound during the empty beat.
        if d > left - .24:
            d = left - .24
            kw["release"] = .133
        super().n(k, beat, p, d, v, *args, **kw)

    def render(self, only=None):
        # Early stone-wall taps at the other end of the counter. Each return
        # loses high frequencies and crosses the gallery. Use the original
        # engine for the diffuse room, orchestral seating and K-weighted mix.
        dry = super().render(only)
        reflections = filt(filt(dry, 152, "high"), 4180)
        chamber = dry.copy()
        for delta, gain, other in ((.109, .082, 1), (.174, .067, 0),
                                   (.253, .047, 1), (.363, .036, 0),
                                   (.491, .022, 1), (.621, .013, 0)):
            first = round(SR * delta)
            second = first + round(SR * (.013 if other else .020))
            chamber[first:, 0] += gain * reflections[:-first, other]
            chamber[second:, 1] += gain * reflections[:-second, 1-other]
        end = int(.82 * SR)
        chamber[-end:] *= np.linspace(1., 0., end, dtype="f")[:, None]
        chamber *= level(self.lufs - integrated(chamber))
        return chamber


def cup():
    s = ReceivingHall("cup", 36, [(0, 56), (2, 59), (4, 65), (7, 62),
        (8, 67), (11.7, 59), (12, 65), (16, 72), (18, 69), (20, 61),
        (22, 57), (23.9, 56), (24, 65), (27, 70), (29, 73), (31, 66),
        (32, 59), (34, 54), (35.8, 47)], 2600520,
        meter=5, hall=1.24, tail=2.67, lufs=-20.25)
    c = voicings(s, """
    D2 A2 D3 E4 | D2 A2 F3 E4 | Bb1 F2 A3 D4 | A1 E3 G3 C#4
    D2 A2 F3 E4 | C2 G2 E3 D4 | Bb1 F2 D3 A3 | A1 E3 G3 C#4
    G1 D3 Bb3 F4 | D2 A2 F3 E4 | Eb2 Bb2 G3 D4 | A1 E3 G3 C#4
    D2 A2 F3 E4 | A1 E3 G3 C4 | Bb1 F2 D3 A3 | C2 G2 E3 D4
    F2 C3 A3 G4 | E2 B2 G3 D4 | D2 A2 F3 C4 | G1 D3 B3 E4
    Bb1 F2 A3 D4 | F2 C3 A3 G4 | G1 D3 Bb3 E4 | A1 E3 G3 C#4
    D2 A2 F3 A3 | C2 G2 E3 D4 | B1 F#2 D3 A3 | Bb1 F2 D3 F4
    G1 D3 Bb3 E4 | D2 A2 F3 E4 | Eb2 Bb2 G3 D4 | A1 E3 G3 C#4
    D2 A2 F3 E4 | Bb1 F2 D3 A3 | A1 E3 G3 D4 | D2 A2 D3 E4
    """)
    # In the queue. The first ticket is counted out on felt hammers.
    for j, (p, v) in enumerate((("D4",.54), ("A4",.46), ("E4",.49), ("F4",.51))):
        s.n("piano", j+.04, p, 1.57, v, wet=1.22, pan=-.13, color=-.24)
    s.n("cello", .18, "D3", 3.51, .38, shape="arch", attack=.57, pan=.23)
    s.n("bass", 5.02, "D2", 3.69, .40, shape="arch", attack=.61, pan=.09)
    s.n("viola", 5.41, "A3", 3.23, .26, shape="arch", attack=.47)
    s.n("reed", 5.04, "F3", 1.89, .39, attack=.31, shape="arch", pan=-.26)
    s.n("reed", 7.04, "E3", 1.98, .32, attack=.28, shape="arch", pan=-.26)
    s.n("cello", 10.06, "F2", 3.79, .36, attack=.43, shape="arch", pan=.26)
    s.n("reed", 10.27, "D4", 1.72, .41, shape="arch", attack=.28, pan=-.26)
    s.n("reed", 12.09, "A3", 1.85, .40, shape="arch", attack=.22, pan=-.26)
    s.n("harp", 13.07, "D5", 1.26, .27, pan=.38, wet=1.44)
    s.n("bass", 15.04, "A1", 3.99, .38, attack=.51, shape="arch", pan=.09)
    s.n("viola", 15.65, "G3", 2.93, .32, attack=.44, shape="arch", pan=.13)
    s.n("piano", 16.12, "E4", 1.97, .37, wet=1.33)
    s.n("piano", 18.08, "C#4", 1.22, .41, wet=1.33)

    # The clerk, left of the counter. An even tally, increasingly hesitant.
    s.line("reed",4,"""D4:1 A4:1 E4:1 F4:1 _:1 | G3:1.5 C4:.5 E4:1 D4:1 _:1 |
        F3:1 D4:1 C4:.5 A3:1.5 _:1 | E3:1 A3:1 C#4:1 E4:1 _:1""",
        [.68,.59,.64,.57], leg=.991, pan=-.21, attack=.112, wet=1.04, color=-.21)
    s.line("reed",8,"""Bb3:1 D4:1.5 A3:.5 G3:1 _:1 | F3:2 A3:1 E4:1 _:1 |
        G3:1 Bb3:.5 Eb4:1.5 D4:1 _:1 | C#4:2 A3:1.37 _:1.63""",
        [.61,.58,.69,.53], leg=1.003, pan=-.21, attack=.128, color=-.20)
    for b in range(4,12):
        t=b*5; lo,mid,top,tint=c[b]
        s.n("cello",t,mid,3.81,.39 if b%2 else .44,shape="arch",pan=.29,attack=.42)
        if b in (4,6,8,10):
            s.n("bass",t,lo,3.85,.39,attack=.61,shape="arch",pan=.08)
        else:
            s.n("pizz",t+.05,lo+12,1.29,.34,pan=.12)
        s.n("harp",t+1.48,mid+12,1.82,.31,pan=.41,wet=1.32)
        if b in (5,7,10):
            s.n("piano",t+2.73,top+12,1.25,.32,pan=.05,wet=1.34)
    s.n("glock",42.22,"D6",1.58,.145,pan=.39,wet=1.55)
    s.n("viola",50,"G3",3.78,.28,shape="arch",attack=.49)
    s.n("viola",55,"E3",3.84,.29,shape="arch",attack=.41)

    # The father. The same pitches in his lower register, with a divided pulse.
    s.line("cello",12,"""D3:1.5 A3:.5 E3:1 F3:1 _:1 | C3:1 E3:1 G3:1 A3:1 _:1 |
        Bb3:1 D4:.5 A3:1.5 F3:1 _:1 | E3:1 C3:1 D3:1 G3:1 _:1""",
        [.65,.60,.69,.61],pan=.24,leg=1.016,attack=.128,color=-.21,wet=.96)
    s.line("cello",16,"""A3:1.5 C4:.5 E4:1 F4:1 _:1 | G3:1 B3:1 D4:1 E4:.5 G3:.5 _:1 |
        F3:1 A3:1 C4:1 D4:1 _:1 | B3:2 A3:1 G3:1 _:1""",
        [.66,.61,.67,.54],pan=.24,leg=1.013,attack=.115,color=-.16)
    s.line("viola",14,"""D3:2 F3:2 _:1 | G3:2 E3:2 _:1 | C3:1 F3:1 A3:2 _:1 |
        B3:2 G3:1 E3:1 _:1 | D3:2 A3:2 _:1 | G3:1 D4:1 B3:2 _:1""",
        [.32,.34,.37,.41,.39,.42],pan=-.04,shape="arch",attack=.26)
    for b in range(12,20):
        t=b*5; lo,mid,top,tint=c[b]
        v=draw(b,[(12,.38),(16,.47),(18,.49),(20,.36)])
        s.n("bass",t,lo,3.92,v,attack=.48,shape="arch",pan=.0)
        s.n("piano",t+.08,mid,2.66,.37,pan=-.13,color=-.25,wet=1.22)
        if b in (12,15,16,18):
            s.n("harp",t+.67,mid+12,1.41,.30,pan=.29,wet=1.17)
            s.n("harp",t+1.57,top+12,1.30,.28,pan=.28,wet=1.28)
            s.n("harp",t+2.56,tint+12,1.11,.24,pan=.36,wet=1.43)
    s.n("reed",81.01,"C4",2.80,.33,pan=-.24,attack=.38,shape="arch")
    s.n("reed",85.03,"B3",3.77,.36,pan=-.24,attack=.42,shape="arch")
    s.n("reed",91.13,"A3",2.61,.33,pan=-.24,attack=.42,shape="arch")
    s.n("reed",95.04,"E4",3.78,.35,pan=-.24,shape="arch",attack=.46)

    # A child traces the squares with one finger. Nearly all the sound is return.
    for b,p,q in ((20,"D5","A4"),(21,"E5","F5"),(22,"D5","Bb4"),(23,"A4","E4")):
        t=5*b
        s.n("harp",t+.15,p,2.24,.38,wet=1.43,pan=.27)
        s.n("piano",t+2.10,q,1.87,.35,color=-.24,wet=1.49,pan=.12)
        if b in (20,22):
            s.n("glock",t+.18,p,1.87,.119,pan=.35,wet=1.55)
        if b<23:
            s.n("viola",t+.13,c[b][2],3.51,.29,shape="arch",attack=.63,pan=.02)
    s.n("cellotrem",110.02,"D3",3.75,.20,shape="arch",attack=.79)
    s.n("cellotrem",115.17,"E3",3.67,.26,shape="arch",attack=.61)

    # Left and right share a breath. Chromatic bass steps, no drum downbeats.
    s.line("reed",24,"""D4:1 A4:1 E4:1 F4:1 _:1 | C4:1.5 G4:.5 E4:1 D4:1 _:1 |
        B3:1 F#4:1 E4:1 D4:1 _:1 | Bb3:1 F4:1 C4:1 D4:1 _:1""",
        [.65,.62,.67,.65],leg=.981,pan=-.24,attack=.109,wet=1.08,color=-.13)
    s.line("cello",24,"""F3:1 D3:1 A3:1 F3:1 _:1 | E3:1 C3:1 G3:1 E3:1 _:1 |
        D3:1 B2:1 F#3:1 A3:1 _:1 | F3:1 D3:1 Bb2:1 F3:1 _:1""",
        [.55,.52,.54,.57],leg=1.011,pan=.27,attack=.115,color=-.23)
    s.line("reed",28,"""G3:1 D4:1 F4:1 E4:1 _:1 | A3:2 F4:1 D4:1 _:1 |
        Bb3:1 Eb4:1 G4:1 D4:1 _:1 | C#4:1 A3:1 E4:1 G3:1 _:1""",
        [.70,.67,.72,.60],pan=-.24,leg=.992,attack=.127,wet=1.04,color=-.19)
    s.line("cello",28,"""Bb3:1 G3:1 D3:1 C3:1 _:1 | D3:1 A3:1 E3:1 F3:1 _:1 |
        Eb3:1 G3:1 Bb3:1 A3:1 _:1 | E3:2 C#3:1 A2:1 _:1""",
        [.63,.65,.66,.58],leg=1.015,pan=.27,attack=.139,color=-.16)
    for b in range(24,32):
        t=b*5; lo,mid,top,tint=c[b]
        v=draw(b,[(24,.43),(27,.48),(29,.56),(31,.41)])
        s.n("bass",t,lo,3.94,v,attack=.41,shape="arch",pan=.03)
        s.n("viola",t+.13,top,3.62,.75*v,attack=.30,shape="arch",pan=.03)
        s.n("harp",t+.43,mid+12,2.06,.32,pan=.33,wet=1.21)
        s.n("harp",t+1.51,top+12,1.85,.29,pan=.31,wet=1.25)
        if b in (24,26,28,29,30):
            s.n("piano",t+2.49,tint+12,1.45,.31,pan=-.22,color=-.23,wet=1.21)
    s.n("glock",148.01,"A5",1.02,.16,wet=1.48,pan=.36)

    # First half of the call across the counter, second half returned to the father.
    s.n("bass",160.01,"D2",3.92,.38,attack=.68,shape="arch",pan=.04)
    s.n("reed",160.01,"D4",1.,.53,shape="arch",pan=-.23,wet=1.21)
    s.n("reed",161.01,"A4",1.,.49,shape="arch",pan=-.23,wet=1.21)
    s.n("cello",162.02,"E3",1.,.52,shape="arch",pan=.25,wet=1.12)
    s.n("cello",163.04,"F3",1.,.52,shape="arch",pan=.25,wet=1.12)
    s.n("viola",165.02,"D3",3.81,.31,attack=.45,shape="arch")
    s.n("piano",165.14,"F3",2.87,.36,wet=1.29)
    s.n("piano",167.44,"A3",1.54,.33,wet=1.29)
    s.n("cello",170,"E3",3.70,.30,shape="arch",attack=.55)
    s.n("reed",171.12,"G3",2.64,.34,shape="arch",attack=.35)
    s.n("harp",173.08,"E5",1.05,.21,wet=1.48,pan=.37)
    s.n("cello",175.02,"D3",3.69,.31,shape="fall",attack=.59,wet=1.36)
    s.n("piano",175.11,"D4",2.36,.38,color=-.21,wet=1.34)
    s.n("piano",176.10,"A4",2.24,.31,color=-.21,wet=1.40)
    s.n("piano",177.11,"E4",1.81,.28,color=-.21,wet=1.45)
    s.n("piano",178.09,"F4",1.36,.28,color=-.21,wet=1.51)
    return s


if __name__ == "__main__":
    write_score(cup())
