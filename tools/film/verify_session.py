"""Check the local movie mix against the individual performances.

The capture log prints one VO entry on the frame when a line starts. Compare
the actual MP4 audio with a matching window of the original recording. This
checks the encoded film instead of assuming that rendering kept audio in sync.
"""
from pathlib import Path
from argparse import ArgumentParser
import json
import re
import subprocess
import numpy as np
from scipy.signal import correlate

ROOT = Path(__file__).resolve().parents[2]
SAMPLE_RATE = 16000
FF = ROOT / ".work/venv/Lib/site-packages/imageio_ffmpeg/binaries/ffmpeg-win-x86_64-v9.0.2.exe"


def decode_audio(encoder, file):
    proc = subprocess.run([str(encoder), "-v", "error", "-xerror", "-nostdin",
                           "-i", str(file), "-map", "0:a:0", "-ac", "1",
                           "-ar", str(SAMPLE_RATE), "-f", "f32le", "-"],
                          check=True, stdout=subprocess.PIPE)
    return np.frombuffer(proc.stdout, dtype="<f4").astype(np.float64)


def verify(file, log, output, encoder):
    text = log.read_text(encoding="utf-8-sig")
    frames = int(re.search(r"LIVE .*? (\d+) frames, status \[\]", text)[1])
    mix = decode_audio(encoder, file)
    total = len(mix) / SAMPLE_RATE
    if abs(total - frames / 30) > .055 or np.max(np.abs(mix)) < .01:
        raise ValueError("Unexpected duration or silent audio")
    entries = []
    for stamp, tag in re.findall(r"^VO (\d+) \S+ (\w+)", text, flags=re.M):
        voice = ROOT / "assets/valley" / (tag + ".ogg")
        if not voice.is_file():
            voice = ROOT / "assets/dialogue" / (tag + ".ogg")
        source = decode_audio(encoder, voice)
        trim = round(.36 * SAMPLE_RATE)
        window = source[trim:min(len(source) - trim, trim + 4 * SAMPLE_RATE)]
        center = round(int(stamp) / 30 * SAMPLE_RATE) + trim
        start = max(0, center - SAMPLE_RATE // 4)
        seen = mix[start:center + len(window) + SAMPLE_RATE // 4]
        if len(seen) < len(window):
            raise ValueError(f"Performance cut off at {stamp}")
        score = correlate(seen, window, mode="valid", method="fft")
        peak = int(np.argmax(score))
        norm = np.linalg.norm(window) * np.linalg.norm(seen[peak:peak + len(window)])
        ratio = float(score[peak]) / max(norm, 1e-12)
        ms = (start + peak - center) * 1000 / SAMPLE_RATE
        entries.append(dict(frame=int(stamp), line=tag, correlation=round(ratio, 4),
                            delay_ms=round(ms, 2)))
    if not entries:
        raise ValueError("Expected VO markers in a recorded game session")
    summary = dict(video=file.name, frames=frames, display_rate=30, audio_seconds=round(total, 4),
                   peak_mono_db=round(20 * np.log10(np.max(np.abs(mix))), 3),
                   lines=entries)
    output.write_text(json.dumps(summary, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
    poor = [e for e in entries if e["correlation"] < .39 or abs(e["delay_ms"]) > 45.]
    print(f'{frames} frames, {total:.2f} s, {len(entries)} cues, '
          f'min correlation {min(e["correlation"] for e in entries):.3f}, '
          f'worst offset {max(abs(e["delay_ms"]) for e in entries):.2f} ms, review {poor}')
    if poor:
        raise SystemExit(1)


if __name__ == "__main__":
    parser = ArgumentParser()
    parser.add_argument("video", type=Path)
    parser.add_argument("log", type=Path)
    parser.add_argument("report", type=Path)
    parser.add_argument("--encoder", type=Path, default=FF)
    args = parser.parse_args()
    verify(args.video, args.log, args.report, args.encoder)
