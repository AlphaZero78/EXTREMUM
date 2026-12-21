"""Build or check the offline EXTREMUM album from the repository root."""
from __future__ import annotations
import argparse
import concurrent.futures
import importlib
import json
import re
import subprocess
import sys

sys.dont_write_bytecode = True
import imageio_ffmpeg
import soundfile as sf
from score_engine import DEST, ROOT, SR, WORK, write_score

from score_titles import TITLES
SHORT = {"light", "farewell", "treaty", "lost"}


def master(name):
    return (ROOT / "assets/prologue/overture.ogg") if name == "overture" else (DEST / f"{name}.ogg")


def compose(name):
    if name == "overture":
        return importlib.import_module("score_prologue").compose()
    module = "score_events" if name in SHORT else "score_" + name
    return getattr(importlib.import_module(module), name)()


def measure(name):
    path = master(name)
    src = compose(name)
    info = sf.info(path)
    if (info.format, info.subtype, info.channels, info.samplerate) != ("OGG", "VORBIS", 2, SR):
        raise ValueError(f"Unexpected stream layout in {path.name}")
    written = info.frames / SR
    intended = 112.0 if name == "overture" else src.time(src.bars * src.meter) + src.tail
    if abs(written-intended) > .05:
        raise ValueError(f"Truncated cue {name}: got {written}, expected {intended}")
    result = subprocess.run([
        imageio_ffmpeg.get_ffmpeg_exe(), "-nostdin", "-hide_banner", "-nostats",
        "-xerror", "-i", str(path), "-af", "ebur128=peak=true:framelog=verbose",
        "-f", "null", "-"
    ], stderr=subprocess.PIPE, check=True,
        creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    summary = result.stderr.decode("utf-8", "replace").split("Summary:")[-1]
    def read_number(key):
        m = re.search(r"\b" + key + r":\s*([-\d.]+)", summary)
        if not m:
            raise ValueError(f"No {key} in: {summary[-460:]}")
        return float(m[1])
    return dict(key=name, title=TITLES[name], notes=len(src.events), seconds=round(written,3),
                bytes=path.stat().st_size, lufs=read_number("I"), lra=read_number("LRA"),
                peak=read_number("Peak"))


def playlist():
    lines = ["#EXTM3U"]
    for key, title in TITLES.items():
        info = sf.info(master(key))
        lines += [f"#EXTINF:{round(info.duration)},{title}",f"../{master(key).relative_to(ROOT).as_posix()}"]
    (ROOT/"tools"/"score_playlist.m3u8").write_text("\n".join(lines)+"\n", encoding="utf-8")


def audit():
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        reports = list(pool.map(measure, TITLES))
    for row in reports:
        print(f"{row['key']:10s} {row['seconds']:7.2f} s   {row['lufs']:5.1f} LUFS   {row['lra']:4.1f} LU   {row['peak']:5.1f} dBTP")
    print(f"{len(reports)} cues, {sum(r['seconds'] for r in reports):.2f} s, "
          f"{sum(r['notes'] for r in reports)} note events, {sum(r['bytes'] for r in reports)} bytes")
    (WORK / "audit.json").write_text(json.dumps(reports, ensure_ascii=False, indent=2), encoding="utf-8")
    high = [r["key"] for r in reports if r["peak"] > -.7]
    quiet = [r["key"] for r in reports if not -22 < r["lufs"] < -17.0]
    if high or quiet:
        raise ValueError(f"Review true peaks {high} and loudness {quiet}")


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    modes=parser.add_mutually_exclusive_group(required=True)
    modes.add_argument("--render", nargs="+", choices=tuple(TITLES) + ("all",))
    modes.add_argument("--audit", action="store_true",help="Decode and measure all mastered cues")
    modes.add_argument("--playlist",action="store_true",help="Write the portable M3U8 playlist")
    opts=parser.parse_args()
    if opts.audit:
        audit()
    elif opts.playlist:
        playlist()
    else:
        for track in TITLES if "all" in opts.render else opts.render:
            if track == "overture":
                subprocess.run([sys.executable, "-B", "-X", "utf8", str(ROOT/"tools"/"score_prologue.py"), "overture"], check=True)
            else:
                write_score(compose(track))
