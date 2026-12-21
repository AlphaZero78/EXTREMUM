"""Read-only local audition log for the prologue takes.

Keep recogniser output in .work/prologue_voice. It is a cue for the
editor's ear, never the source of the film's text.
"""
from prologue import TAKES, WORK, RATE
from perform import CACHE
import json
import hashlib
import numpy as np
import soundfile as sf
from scipy.signal import resample_poly
from proof import plain
from rapidfuzz import fuzz


def edit_log():
    from faster_whisper import WhisperModel
    log = WORK / "auditions.json"
    items = json.loads(log.read_text(encoding="utf8")) if log.exists() else {}
    model = None
    for wave in sorted(TAKES.glob("memoir_*.wav"), key=lambda p: p.stat().st_mtime):
        digest = hashlib.sha256(wave.read_bytes()).hexdigest()
        script = json.loads(wave.with_suffix(".json").read_text(encoding="utf8"))
        if digest not in items:
            if model is None:
                model = WhisperModel(str(CACHE / "asr"), device="cpu",
                                     compute_type="int8", cpu_threads=5, num_workers=1,
                                     local_files_only=True)
            x, fs = sf.read(wave)
            clip = resample_poly(x, 16_000, fs).astype("float32")
            segs, _ = model.transcribe(np.pad(clip, (2880, 6080)), language="en", beam_size=3,
                                       without_timestamps=True, condition_on_previous_text=False,
                                       temperature=0., suppress_blank=True, word_timestamps=True)
            segs = list(segs)
            heard = " ".join(s.text.strip() for s in segs)
            source = script.get("read", script["en"])
            words = [[w.word.strip(), round(max(0., w.start - .18), 3), round(w.end - .18, 3)]
                     for s in segs for w in s.words]
            score = round(fuzz.ratio(plain(source), plain(heard)), 2)
            items[digest] = dict(name=wave.stem, seconds=round(len(x) / fs, 3),
                                 score=score, source=source, heard=heard, words=words)
            log.write_text(json.dumps(items, indent=2, ensure_ascii=False), encoding="utf8")
        r = items[digest]
        wpm = round(60. * RATE * len(r["source"].split()) / r["seconds"])
        print(f"{r['name']:20s} {r['seconds']:4.1f}s {r['score']:5.1f}% {wpm:3d}wpm {r['heard']}", flush=True)


if __name__ == "__main__":
    edit_log()
