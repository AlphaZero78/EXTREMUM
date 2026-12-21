"""Conform the offline 30 fps master and the independently mixed in-game presentation."""
import argparse
import json
import math
import os
from pathlib import Path
import shutil
import subprocess
import numpy as np
import soundfile as sf
from scipy.signal import resample_poly

ROOT = Path(__file__).resolve().parents[2]
VERSION = "pv17" if os.environ.get("EXTREMUM_FILM") == "17" else "pv11"
WORK = ROOT / ".work" / VERSION
PORCH = ROOT / "assets" / "prologue"
SCORE = ROOT / ".work" / "prologue_score"
REEL = WORK / "reel"
BINARY = next((ROOT / ".work/venv/Lib/site-packages/imageio_ffmpeg/binaries").glob("ffmpeg-win*.exe"), None) or shutil.which("ffmpeg")
SR = 48000
N = SR * 112
TIMES = json.loads((PORCH / "captions.json").read_text(encoding="utf-8"))
PARTS = {"summer": 0, "orbit": 270, "depths": 720, "ticket": 1305, "rail": 1530, "ledger": 2280, "pump": 2940, "title": 3120}


def frames():
    REEL.mkdir(exist_ok=True, parents=True)
    for (piece, start), end in zip(PARTS.items(), [*list(PARTS.values())[1:],3360]):
        src = WORK / "camera" / piece
        if VERSION == "pv17" and piece != "ledger" and not src.is_dir():
            src = ROOT / ".work" / "pv11" / "camera" / piece
        for i in range(start,end):
            slide = src / f"{i:05d}.png"
            link = REEL / slide.name
            if slide.stat().st_size < 7500:
                raise ValueError(f"Frame size {slide}")
            if not link.exists():
                os.link(slide, link)
            if not os.path.samefile(slide, link):
                raise ValueError(f"Stale link {link}")
    print("CONFORM 3360 frames / 2560 x 1088 / 30p / 112 s", flush=True)


def read(path):
    data, sr = sf.read(path,dtype="float32",always_2d=True)
    if sr != SR:
        d = math.gcd(SR,sr)
        data = resample_poly(data,SR//d,sr//d,axis=0)
    assert data.shape == (N,2)
    return data


def mix():
    volume = np.zeros(N,dtype="float32")
    for start,end,_,_ in TIMES:
        start = int(SR * start)
        end = int(SR * end)
        a,b = max(0,start-round(.32*SR)),min(N,end+round(.84*SR))
        x = np.minimum(np.clip((np.arange(a,b)-a)/(start-a),0,1),np.clip((b-np.arange(a,b))/(b-end),0,1))
        volume[a:b] = np.maximum(volume[a:b],x*x*(3-2*x))
    voice = read(PORCH / "narration.ogg")
    theme = read(SCORE / "overture.wav")
    room = read(SCORE / "foley.wav")
    duck = 10**((-1.-5.4*volume)*.05)
    stereo = voice*1.10 + theme * duck[:,None] + room * .822
    # A common gain keeps stereo placement and the offset between stems.
    peak = np.max(np.abs(resample_poly(stereo,2,1,axis=0)))
    gain = min(1.26, .857/peak)
    stereo*=gain
    print(f"MIX peak {20*math.log10(peak*gain):.2f} dBTP, master gain {20*math.log10(gain):.2f} dB",flush=True)
    sf.write(WORK / "master.wav",stereo,SR,subtype="PCM_24")


def ass_time(t):
    s,c = divmod(round(t*100),100)
    return f"0:{s//60:02d}:{s%60:02d}.{c:02d}"


def captions():
    font_dir = WORK / "fonts"
    font_dir.mkdir(exist_ok=True)
    for f in (ROOT / "assets/fonts").glob("*.ttf"):
        if not (font_dir / f.name).exists():
            os.link(f, font_dir / f.name)
    header="""[Script Info]
ScriptType: v4.00+
PlayResX: 2560
PlayResY: 1440
ScaledBorderAndShadow: yes
WrapStyle: 2
YCbCr Matrix: TV.709

[V4+ Styles]
Format: Name,Fontname,Fontsize,PrimaryColour,SecondaryColour,OutlineColour,BackColour,Bold,Italic,Underline,StrikeOut,ScaleX,ScaleY,Spacing,Angle,BorderStyle,Outline,Shadow,Alignment,MarginL,MarginR,MarginV,Encoding
Style: Narration,Noto Serif SC,62,&H00E6EFF5,&H00E6EFF5,&H00000000,&H00000000,0,0,0,0,100,100,3,0,1,0,0,2,70,70,58,1
[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
    rows = []
    for a,b,zh,en in TIMES:
        rows.append(f"Dialogue: 0,{ass_time(a)},{ass_time(b)},Narration,,0,0,0,," + r"{\fad(70,75)}"+zh)
    (WORK / "mandarin.ass").write_text(header+"\n".join(rows)+"\n",encoding="utf-8-sig")


def render(edition):
    src = str(REEL / "%05d.png")
    args = [str(BINARY), "-nostdin", "-n", "-hide_banner", "-loglevel", "warning", "-filter_threads","6","-threads","6",
            "-framerate","30","-start_number","0","-i",src]
    if edition=="cinema":
        # Keep the subtitle strip out of the 40:17 picture. The game draws its own, switchable text.
        out = WORK / "EXTREMUM.mp4"
        args += ["-i",str(WORK / "master.wav"),"-map","0:v:0","-map","1:a:0",
                 "-vf",f"scale=out_range=tv:out_color_matrix=bt709,format=yuv420p,pad=2560:1440:0:176:black,ass=filename=.work/{VERSION}/mandarin.ass:fontsdir=.work/{VERSION}/fonts",
                 "-c:v","libx264","-crf","16","-preset","medium","-threads","10","-g","60","-pix_fmt","yuv420p",
                 "-color_range","tv","-colorspace","bt709","-color_primaries","bt709","-color_trc","bt709",
                 "-metadata","title=极点","-metadata","comment=Orbital surface and night lights courtesy NASA Earth Observatory",
                 "-c:a","aac","-b:a","256k","-ar","48000","-movflags","+faststart"]
    elif edition=="game":
        out = WORK / "prologue.ogv"
        args += ["-vf","scale=1920:816:flags=lanczos+accurate_rnd:out_range=tv:out_color_matrix=bt601,format=yuv420p,setsar=1",
                 "-map","0:v:0","-an","-c:v","libtheora","-q:v","8.6","-g","48"]
    else:
        raise ValueError(edition)
    args+=[str(out)]
    print(f"PRINT {out.name}",flush=True)
    subprocess.run(args,cwd=ROOT,check=True)
    print(f"FINISHED {out.name} {out.stat().st_size}",flush=True)
    if edition=="game":
        shutil.copy2(out,PORCH/"prologue.ogv")


if __name__ == "__main__":
    arg = argparse.ArgumentParser()
    arg.add_argument("selection",choices=("all","mix","cinema","game"),nargs='?',default="all")
    action = arg.parse_args().selection
    WORK.mkdir(parents=True,exist_ok=True)
    if action in ("mix","all"):
        mix()
        captions()
    if action!="mix":
        frames()
        for version in (("game","cinema") if action=="all" else [action]):
            render(version)
