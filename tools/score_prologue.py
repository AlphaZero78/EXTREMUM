r"""《名册的最后一页》. Music and print master of the 112-second EXTREMUM prologue.

Run .work\venv\Scripts\python.exe -B -X utf8 tools/score_prologue.py
The individual VSCO recordings are those used by score_engine.
Only the two Vorbis files in assets/prologue are game assets.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import shutil
import subprocess

import imageio_ffmpeg
import numpy as np
from scipy import ndimage, signal
import soundfile as sf

from score_engine import SR, Score, chord, note, integrated, eq, level, decibel
from score_parts import bed, boom, gong, silver, rolled, swell, run, timp, rumble

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT / ".work" / "prologue_score"
ASSETS = ROOT / "assets" / "prologue"
SECONDS = 112
TITLE = "名册的最后一页"

# Seconds at the first beat of each bar. The edit and the music breathe together.
CUTS = [
    .22, 4.74,              # bars 0, 1. Midday
    9.0, 13.14,            # 2, 3. The penumbra
    17.0, 20.62,           # 4, 5. Earth
    24., 26.86, 29.47,     # 6 to 8. The shafts
    32., 34.85, 37.55, 40.29,  # 9 to 12. Lights below
    43.5, 47.,             # 13, 14. North Station
    51., 55.05,            # 15, 16. The carriage
    59., 61.22, 63.37,     # 17 to 19. The last machines leave
    65.5,                  # 20. Blackout
    67.5, 71.76,           # 21, 22. Huifeng
    76., 79.63,            # 23, 24. The clock
    83., 87.67,            # 25, 26. The ledger
    92., 95.13,            # 27, 28. The last page
    98.05, 101.05,         # 29, 30. Four pump strokes
    104.05, 107.46, 109.52 # 31, 32. Title and release
]


class Conductor(Score):
    def __init__(self):
        super().__init__("overture", len(CUTS)-1, [(0, 70)], 199203,
                         hall=1.18, tail=SECONDS-CUTS[-1], lufs=-19.50)
        boundaries = [-.94]
        for b, (start, end) in enumerate(zip(CUTS, CUTS[1:])):
            pulse = [
                (0., .254, .494, .739),
                (0., .252, .493, .757),
                (0., .261, .504, .751),
                (0., .248, .486, .724)
            ][b % 4]
            if b in (8, 18, 19, 29, 30):
                pulse = (0., .25, .5, .75)
            if b in (3, 12, 16, 26, 31):
                pulse = (0., .235, .473, .718)
            boundaries += [start+(end-start)*p for p in pulse]
        self.cues = boundaries + [CUTS[-1]+i*.81 for i in range(32)]
        self.beats = np.arange(len(self.cues))-1

    def time(self, beat):
        return float(np.interp(beat, self.beats, self.cues))


def midday(s):
    # A missing fourth note. Only glassy overtones survive in the upper register.
    s.n("bass", 0., "D2", 7.94, .48, shape="arch", attack=.43, pan=.12)
    s.n("cello", .36, "A2", 7.19, .43, shape="hush", attack=.64)
    s.n("viola", .08, "D4", 7.61, .33, shape="arch", attack=.71, pan=.14)
    s.n("violin", .52, "A5", 6.99, .26, shape="arch", attack=1.47, pan=-.36)
    s.n("trem", 3.21, "E5", 4.72, .24, shape="rise", attack=.69, pan=.5)
    s.n("piano", .44, "D4", 3.57, .59, wet=1.6, pan=-.12)
    s.n("harp", .48, "D5", 3.76, .34, wet=1.64)
    s.n("glock", 1.91, "A5", 3.9, .33, wet=1.8, pan=.36)
    s.n("piano", 1.91, "A4", 2.87, .49, wet=1.43)
    s.n("piano", 2.74, "E4", 4.16, .57, wet=1.53)
    s.n("horn", 3.69, "A3", 4.14, .41, shape="arch", attack=.61,
        pan=.05, wet=1.43)
    s.n("flute", 4.12, "A4", 3.64, .31, shape="arch", attack=.53)
    # The sun. Lower the fifth by one semitone, leave the pedal unchanged.
    s.n("cello", 7.2, "Ab2", 4.77, .40, shape="arch", attack=.55)
    s.n("bass", 7.95, "D2", 7.93, .57, shape="ten", attack=.30)
    s.n("pipes", 8.1, "D3", 6.94, .30, shape="arch", attack=.84)
    s.n("violin", 8.05, "Eb5", 4.10, .36, shape="arch", attack=.38, pan=-.5)
    s.n("trem", 7.97, "D5", 4.21, .26, shape="arch", attack=.52, pan=.41)
    s.n("cellotrem", 9.37, "D3", 6.5, .48, shape="rise", attack=.41)
    s.line("bassoon", 2, "F3:2.3 E3:.7 D3:1 | A2:3.35 _:.65",
           [.53, .42], shape="sing", wet=1.42)
    s.n("trombone", 11.82, "A2", 3.96, .42, shape="rise", attack=.41)
    s.n("viola", 11.89, "F3", 3.86, .40, shape="rise", attack=.55)
    s.n("trem", 12.09, "A4", 3.81, .37, shape="rise", attack=.45)
    gong(s, 7.79, .38)
    boom(s, 8., .47, pitch=-3.1)
    boom(s, 8.71, .28, pitch=-1.5)
    timp(s, 11.94, "D3", .46)
    rumble(s, 12.42, "D3", .54, 3.51)
    rolled(s, 15.31, chord("D2 D3 A3 E4"), .46, .153, "piano", 3.28)
    # The Earth comes into frame. Horn and bass answer at different distances.
    boom(s, 16, .65, True, -2.8)
    gong(s, 16.03, .44, True)
    silver(s, 16, .39)
    s.n("bass", 16, "Bb1", 3.96, .66, shape="marc")
    s.n("bass", 20, "G1", 3.7, .68, shape="rise")
    s.n("tuba", 16.05, "Bb1", 3.72, .47, shape="fall", wet=1.49)
    s.n("tuba", 20.17, "G2", 3.58, .45, shape="rise")
    s.line("cello", 4, "F3:1.47 C3:.53 D3:2 | Bb2:1 D3:1 F3:1 G3:1",
           [.61, .56], color=-.11, leg=1.02, pan=.39)
    s.line("viola", 4, "D4:2 A3:2 | D4:2.9 E4:1.1", [.49, .54], shape="arch", pan=.17)
    s.line("horn", 4, "D3:1.47 A3:.53*1.15 E3:1 F3:1 | G3:2 A3:1 Bb3:.54 _:.46",
           [.78, .70], color=-.09, leg=1.015, pan=-.22, gain=1.35)
    s.line("violin", 4, "A4:2 F4:2 | G4:1.5 D5:.5 A4:1 Bb4:1",
           [.44, .57], shape="sing", pan=-.44)
    s.n("trem", 19.14, "D5", 4.7, .33, shape="rise", attack=.45)
    s.n("trombone", 20.41, "D3", 3.34, .62, shape="hush")
    run(s, "harp", 21.5, "G3 Bb3 D4 F4 A4", .48, (.37, .53), d=2.71)
    s.n("short", 23.02, "A2", .61, .52)
    s.n("short", 23.55, "G2", .55, .44)


def descent(s, rows):
    # Staggered 3+2+3 then 3+3+2. The descending bass meets an ascending upper line.
    for i, (name, octave) in enumerate((("bass", 0), ("trombone", 12))):
        s.line(name, 6, "F2:3 E2:1 | D2:2 C2:2 | Bb1:1.5 A1:2.32 _:.18",
               [.57-.07*i, .64-.07*i, .71-.07*i], oct=octave//12, shape="marc",
               pan=.21+i*.12, color=-.08)
    s.line("cello", 6, "A2:1 C3:.5 D3:.5 F3:1 G3:1 | A3:1 D3:1 G3:1 E3:1 | F3:1.5 E3:2.4 _:.1",
           [.67, .61, .69], leg=1.021, pan=.21)
    s.line("violin", 6, "_:1.5 D5:.5 C5:1 Bb4:1 | A4:1 F4:1 G4:1 C5:1 | D5:1.5 C#5:2.25 _:.25",
           [.48, .51, .61], shape="sing", pan=-.35)
    s.line("horn", 6, "C4:1.5 A3:1.5 F3:1 | D3:2 G3:2 | Bb3:1.5 A3:1.9 _:.6",
           [.55, .51, .67], pan=-.09)
    for i, pattern in enumerate((
        "F2 C3 _ F3 _ E3 _ C3", "D3 _ A2 F3 A2 C3 G2 E3", "Bb2 F3 Bb2 A2 E3 A2 A3 _"
    )):
        b=24+i*4
        for j, key in enumerate(pattern.split()):
            intensity = (1., .66, .72, 1.01, .59, .78, .95, .67)[j]
            s.n("short", b+j*.5, key, .61, (.53+i*.067)*intensity, pan=.31)
            if j in ((0, 3, 5) if i==0 else (0, 3, 6)):
                s.hit("tenor", b+j*.5, (.44+.06*i)*intensity, 2+i%2, -2+i*1.22, d=1.6)
        for j, key in enumerate([
            "A4 G4 F4 A4", "D4 F4 E4 G4", "F4 E4 C#4 A4"
        ][i].split()):
            s.n("spic", b+j+.48, key, .59, .42+(.08*i), pan=-.54)
        swell(s,"cellotrem", b, 3.84, rows[6+i][1], .49+.054*i)
        timp(s, b, ("F2","D3","Bb2")[i], .56+.082*i, d=2.11)
        if i!=1: boom(s, b, .61+i*.062)
    rumble(s, 31.78, "A2", .76, 4.02)
    s.n("trem", 32, "E5", 3.95, .59, shape="rise", pan=.27)
    s.n("trombone", 33.5, "A2", 2.31, .61, shape="rise", pan=-.31)
    run(s, "harp", 34, "A2 E3 G3 A3 C#4 E4 G4 A4", .249, (.32, .72), d=2.23)
    s.hit("cym", 33.04, .41, 2, -1.9, d=2.98, shape="rise", release=.17)


def underground(s, rows):
    # First tutti. A four-bar chorale with a trumpet response in bar three.
    bed(s, rows, 9, 12, [(9,.89), (10,.79), (11.2,.91), (12,.88)],
        [("bass",0,1.), ("trombone",1,.75), ("viola",2,.77), ("reed",3,.48)],
        shape="ten", attack=.175, color=-.04)
    s.line("violin", 9, """
        D5:1.5 A5:.5*1.03 E5:1 F5:1 | G5:1.5 E5:.5 D5:1 C5:1 |
        A5:1 C6:.5 Bb5:.5 A5:1 F5:1 | E5:1 D5:1.02 E5:.52 A4:1.14 _:.32""",
        [.99, .92, 1.02, .91], gain=1.62, leg=1.025, pan=-.34)
    s.line("horn", 9, """
        D4:1.5 A4:.5 E4:1 F4:1 | G4:1.5 E4:.5 D4:1 C4:1 |
        F4:2 E4:1 C4:1 | D4:2 C#4:1.5 _:.5""",
        [.86, .80, .84, .79], gain=.95, color=-.07, leg=1.002, pan=-.11)
    s.line("cello", 9, """
        F3:1.5 D3:.5 Bb2:1 D3:1 | E3:1 G3:1 C4:1 Bb3:1 |
        A3:2 C4:1.5 A3:.5 | Bb3:1 A3:1 E3:1 A2:1""",
        [.78, .81, .83, .73], leg=1.014, pan=.39)
    s.line("flute", 9, """
        F5:2 A5:1 C6:1 | D6:2 G5:1 E5:1 |
        F5:1 A5:.5 G5:.5 F5:1 A5:1 | G5:1 F5:1 E5:1.32 _:.68""",
        [.54, .50, .61, .47], color=-.07, pan=.24)
    s.line("trumpet", 10, "_:2.5 G4:1 C5:.5 | A4:1 C5:.5 Bb4:.5 A4:1 F4:1 | G4:2 A4:1.03 _:.97",
           [.54, .65, .51], pan=.13, color=-.07, wet=1.4)
    for n in (9,10,11,12):
        bt=n*4
        row=rows[n]
        if n in (9,11):
            boom(s, bt, .77 if n==9 else .67, n==9, -2.4)
            silver(s, bt+.04, .56, n==9)
            s.n("tuba", bt, row[0], 3.69, .64, shape="fall", pan=.16)
        s.n("pipes", bt+.02, (row[1], row[2]), 3.77 if n<12 else 1.91, .38, shape="arch")
        if n<12:
            rolled(s, bt, (row[1],row[2],row[3],row[3]+12), .59, .068, d=3.7)
        for j, p in enumerate(("Bb2 D3 F3 D3","C3 G3 E3 G3","A2 C3 F3 C3","G2 D3 _ _")[n-9].split()):
            s.n("short", bt+j+.015, p, .63, (.58,.43,.54,.51)[j], pan=.28)
            if n<12 and j!=2:
                s.n("spic", bt+j+.50, note(p)+24, .57, .47, pan=-.48)
        if n in (9,10,11): timp(s, bt, row[0], .68)
    s.n("bass",48,"G1",1.92,.81,shape="marc")
    s.n("viola",48,"Bb3",1.84,.59,shape="arch")
    s.n("bass",50,"A1",1.85,.62,shape="fall")
    s.n("trombone",50,"E3",1.67,.51,shape="fall")
    rumble(s, 43.28, "C3", .56, .64)
    gong(s, 36.08, .46, True)
    s.n("glock", 36.1, "A5", 3.81, .46, wet=1.68)
    s.n("glock", 44.1, "C6", 2.97, .39, wet=1.58)
    s.n("harp", 49.86, "E5", 3., .48, wet=1.51)
    s.n("trem", 46., "A5", 5.42, .36, shape="arch", attack=.64, pan=.35)

def north_station(s):
    # The room shrinks to a ticket window. Woodwinds trade fragments of the call.
    s.n("piano", 52.1, "D3", 4.37, .58, pan=-.1, wet=1.17)
    s.n("piano", 52.18, "A3", 3.51, .43, pan=-.08, wet=1.17)
    s.n("piano", 53.53, "F4", 2.12, .56, pan=.05)
    s.n("piano", 54.07, "E4", 2.13, .52, pan=.05)
    s.n("piano", 55., "A3", 1.83, .55, pan=.05)
    s.n("cello", 52.46, "D3", 3.55, .43, shape="arch", pan=.26)
    s.n("cello", 56.12, "C3", 3.91, .41, shape="arch", pan=.26)
    s.n("snap",54.52,"D4",.86,.41,pan=-.4)
    s.n("pizz",55.54,"A2",.68,.48,pan=.38)
    s.n("pizz",56.98,"C3",.85,.43,pan=.38)
    s.n("viola", 56.09, "A3", 3.75, .39, shape="arch", pan=-.27)
    s.line("reed", 13, "_:1.17 D4:1.41 E4:.48 F4:.94 | E4:1.48 C4:.52 G3:1 A3:.69 _:.31",
           [.58,.59], pan=-.04, color=-.08, wet=1.10, leg=1.043)
    rolled(s, 58.38, chord("C3 G3 C4"), .42, .09, "harp", 2.61)
    # The family in the carriage. A brief major key before the departure.
    s.line("solo",15,"D5:1.52 C5:.48 A4:1 F4:1 | G4:1 A4:.5 C5:.5 D5:1.32 _:.68",
           [.67,.71], pan=-.12, gain=.88, color=-.091, leg=1.032, wet=1.15)
    s.line("viola",15,"F3:1 A3:1 C4:2 | Bb3:1.5 A3:.5 G3:1 F3:1", [.54,.49], pan=.23)
    s.line("cello",15,"Bb2:1.5 F3:.5 D3:2 | G2:1 D3:1 E3:1 F3:1", [.48,.53], pan=.34)
    s.line("flute",15,"_:2 C5:1 A4:1 | D5:1 E5:1 F5:1.46 _:.54", [.33,.38],
           pan=.14, shape="arch", wet=1.40)
    s.n("bass",60,"Bb1",3.89,.43,shape="arch")
    s.n("bass",64,"G1",3.76,.54,shape="rise")
    s.n("horn",63.93,"D3",3.64,.47,shape="rise",wet=1.5,attack=.35)
    rolled(s, 60, chord("Bb2 F3 A3 D4"), .49, .078, "piano", 3.95)
    rolled(s, 64.03, chord("G2 D3 Bb3"), .51, .069, "piano", 3.78)
    run(s, "harp", 61.5, "C4 F4 A4", .48, (.42,.31), d=2.42)
    run(s, "harp", 65.61, "D4 G4 A4 Bb4 D5", .472, (.32,.49), d=1.94)
    # A train carrying the generators. The last bow stroke ends at the breaker.
    s.line("violin",17,"A4:1 F4:1 C5:1 A4:1 | Bb4:1.5 D5:.5 E5:1 F5:1 | E5:1 D5:1 C#5:1.83 _:.17",
           [.65,.71,.78], leg=1.008, pan=-.36, release=.10)
    s.line("horn",17,"F3:1.5 A3:.5 C4:2 | G3:2 Bb3:2 | A3:2 E3:1.84 _:.16",
           [.71,.75,.79], color=-.13, pan=-.22, release=.10)
    s.line("bass",17,"F2:3.94 _:.06 | Eb2:2 D2:2 | A1:3.85 _:.15",
           [.76,.78,.85], shape="marc", pan=.14, release=.09)
    s.line("trombone",17,"C3:1.7 _:.3 C3:1.8 _:.2 | Bb2:2 A2:2 | E3:3.7 _:.3",
           [.58,.62,.68], pan=.24, shape="marc", release=.13)
    for i, pattern in enumerate((
        "F2 C3 F2 A2 C3 F2 C3 A2", "Eb3 Bb2 G2 Eb3 D3 A2 D3 F3", "A2 E3 A2 G3 E3 A2 C#3 _"
    )):
        t=68+i*4
        for j, key in enumerate(pattern.split()):
            amp=(1.,.65,.75,.97,.82,.61,.89,.63)[j]
            s.n("short", t+.5*j, key, .53, (.61+.054*i)*amp, pan=.36, release=.115)
            if key!="_" and (j%2 or j in (0,6)):
                s.n("spic", t+.494*j, note(key)+24, .48, (.51+.058*i)*amp, pan=-.49)
        timp(s,t,("F2","Eb2","A2")[i],.56+.071*i)
        s.hit("tenor",t+1.5,.43+i*.055,2+i,shift=-2.4,d=.91)
        if i!=2:
            s.hit("iron",t+3,.34,0,shift=-2.8+i*.43,d=1.98)
            s.hit("tenor",t+3.5,.31+i*.062,3-i,shift=-1.9,d=.84)
            boom(s,t,.56+.06*i,pitch=-2.71)
    s.n("cellotrem",72.83,"A2",6.96,.61,shape="rise",release=.09)
    s.n("trem",74.1,"E5",5.81,.42,shape="rise",release=.08)
    rumble(s, 76.79, "A2", .68, 2.85)


def huifeng(s):
    # No downbeat after the last roll. Return on the other side of the valley.
    gong(s, 83.93, .35)
    boom(s, 84.03, .42, pitch=-5.7)
    s.n("bass",84,"Bb1",3.97,.57,shape="arch",attack=.36)
    s.n("bass",88,"F2",3.87,.47,shape="arch",attack=.46)
    s.n("violin",84.34,"F5",3.49,.34,shape="arch",attack=.75,pan=-.75)
    s.n("violin",87.9,"E5",3.92,.30,shape="arch",attack=.74,pan=-.54)
    s.n("trem",86.32,"D5",5.36,.25,shape="arch",attack=.64,pan=.43)
    s.line("horn",21,"D3:3 A2:1 | C3:3.13 _:.87",[.49,.47],shape="arch",pan=-.19,wet=1.62)
    s.line("cello",21,"D4:1.5 A3:.5 E4:1 F4:1 | C4:1.5 D4:.5 A3:1.64 _:.36",
           [.71,.64],gain=.86,pan=.19,leg=1.026,color=-.07,wet=1.19)
    s.line("viola",21,"F3:2 A3:2 | C4:2 F3:2",[.43,.37],pan=.24,shape="arch")
    s.n("piano",88.07,"C4",3.4,.51,pan=-.24,wet=1.31)
    s.n("harp",90.11,"A4",2.68,.37,pan=.31,wet=1.44)
    # Stopped station clock. Two pairs of muffled notes, followed by the single reed.
    s.n("piano",92.05,"D3",3.46,.52)
    s.n("piano",93.12,"A3",3.55,.43)
    s.n("piano",94.19,"E4",3.06,.39)
    s.n("piano",95.31,"F4",3.01,.37)
    s.n("cello",92.17,"A2",6.93,.34,shape="arch",attack=.46,pan=.24)
    s.n("viola",94.12,"D3",4.69,.30,shape="arch",attack=.71,pan=-.29)
    s.n("reed",96.34,"A3",2.85,.51,shape="arch",attack=.31,pan=-.15,wet=1.52)
    # Handwriting. The line begins in the lower octave and is passed up to the oboe.
    s.n("piano",100.11,"Bb2",4.12,.49,wet=1.38)
    s.n("piano",100.24,"D4",3.8,.52,wet=1.43)
    s.n("piano",103.25,"C4",2.7,.41,wet=1.28)
    s.n("piano",104.02,"A2",4.1,.53,wet=1.32)
    s.n("piano",104.11,"E4",3.2,.43,wet=1.31)
    s.n("harp",105.69,"A4",3.2,.34,wet=1.47)
    s.line("cello",25,"F3:1.5 D3:.5 Bb2:2 | E3:2 A2:1.7 _:.3",
           [.49,.48],pan=.31,shape="arch")
    s.line("viola",25,"D4:1.5 F4:.5 E4:1 D4:1 | C#4:2.5 A3:1.27 _:.23",
           [.55,.53],gain=.90,leg=1.026,pan=-.18,color=-.09)
    s.line("oboe",26,"_:1.5 E4:.5 F4:1 G4:1 | A4:1.5 F4:.5 E4:1 D4:1 | G4:1.5 A4:.5 D5:1.59 _:.41",
           [.49,.60,.55],pan=.07,gain=.48,leg=1.009,wet=1.24)
    s.n("bass",108.05,"D2",3.79,.45,shape="arch")
    s.n("bass",112.05,"G1",3.89,.56,shape="rise")
    s.line("cello",27,"D3:2 F3:1 A3:1 | G3:1 D3:1 G3:1 A3:1",
           [.55,.60],pan=.29,leg=1.018)
    s.line("violin",27,"_:1.48 A4:.52 G4:1 F4:1 | Bb4:1 D5:1 C5:1 A4:1",
           [.37,.49],pan=-.38,shape="sing")
    s.n("horn", 111.98, "D3", 3.74, .48, shape="rise", attack=.35)
    s.n("cellotrem", 113.5, "D3", 2.34, .37, shape="hush", attack=.32)
    rolled(s,108.04,chord("D3 A3 D4 F4"),.48,.092,"harp",3.3)
    rolled(s,112.13,chord("G2 D3 Bb3 D4"),.51,.092,"piano",3.2)
    run(s,"harp",113.5,"D4 G4 A4 Bb4 D5",.496,(.35,.50),d=2.61)

def pump_and_title(s):
    # The lever bottoms on beats two and four. Short bows answer the pump.
    s.line("bass",29,"Bb1:2 C2:2 | A1:3.83 _:.17",[.71,.84],shape="marc",pan=.14)
    s.line("trombone",29,"F2:2 G2:2 | A2:1.52 E3:2.23 _:.25",[.59,.74],pan=.21)
    s.line("cello",29,"D3:1 F3:1 G3:1 E3:1 | D3:1 E3:.5 F3:.5 E3:1 C#3:1",
           [.72,.82],pan=.32,leg=1.023)
    s.line("viola",29,"F3:2 E3:2 | A3:2 G3:1.68 _:.32",[.57,.71],pan=-.14)
    s.line("horn",29,"Bb3:1 D4:1 C4:1 G3:1 | A3:1.5 D4:.5 C#4:1.54 _:.46",
           [.66,.87],pan=-.27,color=-.09,gain=.78)
    s.line("violin",29,"D5:1 F5:1 G5:1 E5:1 | F5:1.46 D5:.54 E5:1.53 _:.47",
           [.70,.90],pan=-.45,leg=1.02)
    for i, row in enumerate((
        "Bb2 D3 F3 D3 C3 E3 G3 E3", "A2 D3 F3 E3 A2 E3 A3 _"
    )):
        at=116+i*4
        for j, p in enumerate(row.split()):
            s.n("short",at+.5*j,p,.59,(1.,.54,.81,.64,.94,.61,.83,.59)[j]*(.65+.12*i),pan=.35)
            if p!="_" and j%2:
                s.n("spic",at+.5*j,note(p)+24,.56,.47+.11*i,pan=-.36)
    timp(s,116,"Bb2",.60)
    boom(s,116,.57,pitch=-2.7)
    timp(s,118,"C3",.64)
    boom(s,120,.68,pitch=-2.4)
    rumble(s,120.35,"A2",.91,3.47)
    s.n("trem",120.1,"A5",3.72,.57,shape="rise",attack=.57,pan=.26)
    s.n("cellotrem",120.47,"A2",3.22,.60,shape="rise")
    s.n("tuba",120.08,"A1",3.54,.61,shape="rise")
    s.hit("cym",121.56,.51,2,-1.19,d=2.4,shape="rise",release=.20)
    run(s,"harp",122.01,"A2 E3 G3 A3 C#4 E4 A4 C#5",.247,(.34,.73),d=2.75)

    # 104.05. The station call, first in full orchestra, then one piano note.
    s.line("violin",31,"D5:1.5 A5:.5 E5:1 F5:1 | D5:3.87 _:.13",
           [1.06,.92],gain=1.67,leg=1.021,pan=-.42,release=.46)
    s.line("horn",31,"D4:1.5 A4:.5 E4:1 F4:1 | D4:3.44 _:.56",
           [.97,.93],gain=1.26,leg=1.011,pan=-.11,color=-.04)
    s.line("cello",31,"A3:1.5 F3:.5 D3:1 A3:1 | F3:3.71 _:.29",
           [.93,.84],gain=.41,leg=1.017,pan=.34)
    s.line("trumpet",31,"A4:2 G4:1 A4:1 | F4:3.11 _:.89",
           [.73,.67],color=-.11,pan=.14,wet=1.27)
    s.line("flute",31,"D6:2 E6:1 F6:1 | D6:3.42 _:.58",
           [.66,.49],pan=.07,wet=1.37)
    s.line("viola",31,"F3:2 G3:1 A3:1 | D4:3.76 _:.24",
           [.83,.67],pan=.28,color=-.03)
    s.line("trombone",31,"D3:2 C3:1 D3:1 | A2:3.48 _:.52",
           [.89,.74],shape="marc",pan=.25)
    s.n("bass",124,"D2",7.45,.96,shape="sfz",pan=.08)
    s.n("tuba",124,"D2",6.95,.77,shape="fall",pan=-.03)
    s.n("pipes",124.04,("D3","A3","D4"),7.36,.48,shape="arch",wet=1.21)
    s.n("trem",124.04,"D6",5.47,.44,shape="fall",pan=.52)
    rolled(s,124.01,chord("D2 A2 D3 F3 D4 A4"),.69,.057,"piano",6.19)
    rolled(s,124.12,chord("A2 D3 F3 A3 D4 F4 A4"),.63,.075,d=4.86)
    boom(s,124,.93,True,-2.14)
    gong(s,124.01,.63,True)
    silver(s,124.04,.72,True)
    s.hit("clash",124.01,.39,1,-1.4,d=5.6,shape="fall")
    timp(s,124,"D3",.94,d=3.57)
    timp(s,126.58,"A2",.71)
    rumble(s,127.08,"D3",.78,.83)
    boom(s,128,.81,True,-3.1)
    timp(s,128,"D3",.80,d=3.47)
    s.n("glock",128.11,"A5",3.6,.42,wet=1.56)
    s.n("piano",131.38,"D4",4.3,.60,wet=1.67,pan=.01)


def compose():
    s=Conductor()
    rows={b:chord(row) for b,row in enumerate((
        "F2 C3 F3 A3","D2 A2 F3 D4","Bb1 A2 E3 A3","Bb1 F2 D3 A3",
        "C2 G2 E3 G3","A1 F2 C3 A3","G1 D3 Bb3 D4"
    ),start=6)}
    midday(s)
    descent(s, rows)
    underground(s, rows)
    north_station(s)
    huifeng(s)
    pump_and_title(s)
    return s


def ride(y, pairs):
    """Piecewise cosine moves on a shared stereo fader at absolute picture cues."""
    levels=[(0.,pairs[0][1]),*pairs,(SECONDS,pairs[-1][1])]
    for (start,db1),(end,db2) in zip(levels,levels[1:]):
        a,b=round(start*SR),round(end*SR)
        t=np.linspace(0,np.pi,b-a,endpoint=False,dtype="f")
        y[a:b]*=level(db1+.5*(db2-db1)*(1.-np.cos(t)))[:,None]
    return y


def master_music(y):
    # A sharp power cut interrupts the hall and the players together.
    y=ride(y, [
        (.24,2.1), (7.,1.7), (9.,.8), (16.5,.1), (17.,1.6), (18.9,-.4),
        (24.,-.9), (30.,-1.6), (32.,.2), (33.6,-2.6), (41.8,-2.4), (42.65,-.1),
        (43.5,.6), (46.3,1.7), (47.,.1), (47.64,1.4), (51.,1.7), (58.5,.22),
        (62.5,-1.6), (65.47,-1.), (65.62,-20.), (66.03,-59.), (67.,-59.),
        (67.48,1.3), (75.7,1.8), (80.38,2.4), (85.,2.1), (86.,.6), (87.3,1.7),
        (92.,.1), (98.,-.4), (100.1,-1.2), (103.,-1.8), (104.01,.3), (109.,1.2)
    ])
    y=eq(y,2260,.68,-1.22)
    y=eq(y,275,.78,-.48)
    y=eq(y,94,.67,1.32)
    y=eq(y,6280,.95,1.17)
    # Keep the low strings in the centre even on a single-speaker playback.
    # A zero-phase side filter avoids enlarging the stereo field near 150 Hz.
    side=.5*(y[:,0]-y[:,1])
    trim=.099*side+.78*signal.sosfiltfilt(
        signal.butter(2,149,btype="lowpass",fs=SR,output="sos"),side)
    y[:,0]-=trim
    y[:,1]+=trim
    y*=level(-19.8-integrated(y))
    return protect(y,-2.1)


def protect(y, ceiling):
    # Slow recovery. One set of gains for both channels.
    step=147
    peaks=np.max(np.abs(y.reshape(-1,step,2)),axis=(1,2))
    excess=np.maximum(decibel(peaks)-ceiling,0.)
    curve=ndimage.maximum_filter1d(excess,13)
    curve=np.maximum(curve,ndimage.maximum_filter1d(excess,51)*.60)
    curve=ndimage.gaussian_filter1d(curve,1.57)
    y*=level(-np.interp(np.arange(len(y)),np.arange(len(curve))*step,curve)).astype("f")[:,None]
    return y


def print_stem(key, arr):
    assert arr.shape==(SECONDS*SR,2) and np.isfinite(arr).all()
    path=WORK/(key+".ogg")
    sf.write(WORK/(key+".wav"),arr,SR,subtype="PCM_24")
    tags=["-metadata","album=极点","-metadata","title="+TITLE,"-metadata","track=20"] if key=="overture" else []
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),"-hide_banner","-loglevel","error",
        "-f","f32le","-ar",str(SR),"-ac","2","-i","pipe:0","-c:a","libvorbis",
        "-q:a","8", *tags, "-y",str(path)],
        input=np.asarray(arr,dtype="<f4").tobytes(),check=True,
        creationflags=getattr(subprocess,"CREATE_NO_WINDOW",0))
    y,sr=sf.read(path,dtype="float32",always_2d=True)
    assert sr==SR and y.shape==arr.shape and np.isfinite(y).all()
    peak=float(decibel(max(abs(signal.resample_poly(c,4,1)).max() for c in y.T)))
    stats={
        "path":path.name,
        "duration":len(y)/sr,
        "rate":sr,
        "samples":len(y),
        "channels":y.shape[1],
        "lufs":round(integrated(y),2),
        "true_peak":round(peak,2),
        "correlation":round(float(np.corrcoef(y.T)[0,1]),3),
        "bytes":path.stat().st_size
    }
    assert peak < -.9 and stats['correlation']>-.08
    print(stats,flush=True)
    cues=(0,9,17,24,32,43.5,51,59,65.5,67.5,76,83,92,98,104,112)
    parts={}
    for a,b in zip(cues,cues[1:]):
        x=y[round(a*SR):round(b*SR)]
        parts[a]=round(integrated(x),2)
    print("Section levels",parts,flush=True)
    stats["sections"]=parts
    (WORK/(key+".json")).write_text(json.dumps(stats,indent=2,ensure_ascii=False),encoding="utf-8")
    ASSETS.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(path, ASSETS/path.name)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("stem",choices=["all","overture","foley"],nargs="?",default="all")
    ap.add_argument("--remix",action="store_true",help="Reapply music faders to an existing room print")
    a=ap.parse_args()
    WORK.mkdir(exist_ok=True,parents=True)
    if a.stem in ("all","overture"):
        dry=WORK/"room.wav"
        if a.remix:
            y=sf.read(dry,dtype="float32")[0]
        else:
            s=compose()
            print(TITLE,len(s.events),"events",flush=True)
            y=s.render()
            sf.write(dry,y,SR,subtype="FLOAT")
        print_stem("overture",master_music(y))
    if a.stem in ("all","foley"):
        from score_prologue_sound import design
        print_stem("foley",protect(design(),-4.35))


if __name__=="__main__":
    main()
