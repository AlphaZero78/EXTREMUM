"""Offline orchestration + sound-effects balance reference, not a game recording."""
from pathlib import Path

import numpy as np
from scipy import signal
import soundfile as sf

from sound_engine import SR, add, env, n, win
from sound_build import gain, loudness, db, encode

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT/".work"/"sound"


def stereo_read(path, length=None, offset=0.):
    with sf.SoundFile(path) as f:
        f.seek(round(offset*f.samplerate))
        x=f.read(-1 if length is None else round(f.samplerate*length),dtype="float32",always_2d=True)
        if f.samplerate!=SR:
            x=signal.resample_poly(x,SR,f.samplerate,axis=0)
        return x


def preview():
    OUT.mkdir(exist_ok=True,parents=True)
    d=33.
    y=np.zeros((n(d),2),np.float32)
    score=stereo_read(ROOT/"assets/music/station.ogg",d,offset=31.)
    # A musical sidechain in game can use the same announcement window.
    focus=env(d,(0,1),(7.85,1),(8.27,.82),(10.25,.82),(11.5,1),
              (13.3,1),(13.81,.70),(16.19,.70),(17.8,1),
              (28.81,1),(29.23,.50),(d,.50))
    y+=score*gain(-7.5)*focus[:,None]

    def spot(name,at,trim):
        raw=stereo_read(ROOT/"assets"/"sfx"/(name+".ogg"))
        add(y,at,raw,gain(trim))

    def loop(name,trim,*points):
        raw=stereo_read(ROOT/"assets"/"sfx"/(name+".ogg"))
        x=np.tile(raw,(len(y)//len(raw)+1,1))[:len(y)]
        y[:]+=x*(gain(trim)*env(d,*points))[:,None]

    loop("wind",-8.,(0,1),(d,1))
    loop("town",-10.,(0,.81),(6,.79),(10,.64),(14,1),(18,.32),(27,.61),(30,0))
    loop("river",-10.,(0,.69),(9,.87),(13,.12),(d,.12))
    loop("works",-10.,(0,0),(8.56,0),(10.58,1),(14,.32),(28,.26),(29.16,0))
    loop("rail",-7.,(0,0),(13.76,0),(17.04,.20),(19.11,1),(21.53,.96),(23.35,0))
    for at,source,trim in ((.82,"hover",0),(1.32,"open",-1),(2.15,"paper",0),(3.67,"tap",0),
                           (4.23,"order",-1),(5.22,"close",-1),(6.42,"build",-3),(8.11,"power",-2),
                           (11.01,"bell",-3),(13.76,"whistle",-2),(16.93,"bridge",-5),
                           (20.81,"brakes",-3),(24.02,"coal",-3),(27.06,"done",-1),
                           (28.97,"blackout",-2),(30.52,"radio",-1)):
        spot(source,at,trim)
    y*=win(d,.37,1.23)[:,None]
    print("Offline station balance, LUFS-I / M / dBFS sample peak",loudness(y),db(np.max(np.abs(y))))
    (OUT/"north_station_mix.ogg").write_bytes(encode(y))
    sf.write(OUT/"north_station_mix.wav",signal.resample_poly(y.mean(axis=1),1,3),SR//3)


if __name__=="__main__":
    preview()
