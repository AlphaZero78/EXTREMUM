"""Edit and finish North Station's narration and switchable film captions.

In .work/voice9/venv, run tools/voice/prologue.py and then
tools/voice/prologue.py --take 2 sun shafts shelters tickets lists grid mayor water town waiting.
Run tools/voice/prologue_mix.py to write just the selected actor and subtitles.
All starts refer to the same 112 s timeline as the score and picture.
"""
import json
import shutil
import subprocess
import numpy as np
import soundfile as sf
from scipy import signal
from scipy.ndimage import uniform_filter1d
import pyloudnorm as pyln
from prologue import SHEET, TAKES, DEST, WORK, ROOT, DURATION, RATE, make_cue
from soundstage import FS, read, trim, filt, level, amp, peakframe, ceiling, ramp, compress, walls

# Selected take, first sound, speech level, breaths to open and which of
# these split the two captions. The second times are added to the actor's
# actual breaks. The cut point itself is found in the dry performance.
EDIT = {
    "sun":      (2,  2.54, -18.5, [(.81, .39)], None),
    "patches":  (1, 10.12, -18.1, [(1.67, .30)], 0),
    "years":    (1, 18.75, -18.6, [], None),
    "shafts":   (2, 25.39, -18.0, [(1.32, .16)], None),
    "shelters": (2, 33.43, -17.7, [(2.80, .82)], 0),
    "tickets":  (2, 44.51, -18.2, [(1.36, .26)], None),
    "lists":    (2, 52.15, -18.2, [(2.10, .17)], 0),
    "grid":     (2, 60.15, -18.0, [(3.16, .77)], 0),
    "town":     (2, 68.76, -18.5, [(2.17, .55)], 0),
    "mayor":    (2, 77.49, -19.1, [(1.79, .54)], 0),
    "register": (1, 84.08, -18.4, [(1.86, .42), (3.34, .22)], 0),
    "water":    (2, 92.32, -18.6, [(1.66, .86)], 0),
    "waiting":  (2, 99.57, -17.9, [(1.81, .35)], None),
}
METER = pyln.Meter(FS)


def breath(take, near):
    # Cut within a quiet interval, never on a consonant. A fresh studio pass
    # that did not deliver the scripted pause must be reviewed first.
    energy = np.sqrt(np.maximum(0., uniform_filter1d(take ** 2, int(.015 * FS))))
    is_quiet = energy < abs(take).max() * amp(-39.)
    edges = np.flatnonzero(np.diff(np.r_[False, is_quiet, False].astype(int))).reshape(-1, 2)
    valid = [(a, b) for a, b in edges if b - a > .13 * FS and abs(.5 * (a+b) - near*FS) < FS*.32]
    if not valid:
        raise ValueError(f"Find the pause near {near:.2f}s again")
    return min(valid, key=lambda gap: abs(.5 * (gap[0]+gap[1]) - near*FS))


def edit(take, pauses, offset, rate):
    x = trim(take)
    pieces = []
    at = 0
    elapsed = 0
    breaks = []
    for target, extra in pauses:
        left, right = breath(x, target)
        cut = (left+right)//2
        first = offset + (left/FS + elapsed)/rate
        n = round(extra * FS * rate)
        elapsed += n/FS
        second = offset + (right/FS + elapsed)/rate
        breaks.append((first, second))
        pieces.append(ramp(x[at:cut], .003, .01))
        pieces.append(np.zeros(n))
        at = cut
    pieces.append(ramp(x[at:], .008, .036))
    y = signal.resample_poly(np.concatenate(pieces), 1000, round(rate * 1000))
    return y, breaks


def booth(x, target, wet):
    # The line comes closer to the listener on returning to the station
    # office. Early reflections only, leaving space for the score's own hall.
    x = filt(x, 67, "highpass")
    x *= .76 / np.max(abs(x))
    x += .084 * filt(x, (158, 370), "bandpass")
    bright = filt(x, 5700, "highpass")
    x -= .34 * bright * np.minimum(1., peakframe(bright, .019) / .106)
    x = compress(x, 1.74, -16.2)
    x = .8*x + .2*np.tanh(1.82*x)/1.82
    x = ramp(x, .003, .025)
    stereo = np.stack([signal.fftconvolve(x, k) for k in walls("counter")], axis=1)
    stereo *= wet
    stereo[:len(x)] += x[:, None]
    stereo *= amp(target - METER.integrated_loudness(stereo))
    stereo = ceiling(stereo, -3.85)
    stereo[-1000:] *= np.linspace(1., 0., 1000)[:, None]
    return stereo


def finalise():
    captions = []
    track = np.zeros((round(DURATION * FS), 2))
    log = []
    for cue in SHEET:
        key, first, last, _, parts = cue
        index, start, target, pauses, split = EDIT[key]
        row = make_cue(cue, index)
        wav = TAKES / (row["id"] + ".wav")
        assert json.loads(wav.with_suffix(".json").read_text(encoding="utf8")) == row, row["id"]
        # Preserve the pitch established for the ordinary town dialogue.
        x, marks = edit(read(wav), pauses, start, RATE)
        stem = booth(x, target, .92 if first < 44 else .64 if first < 77 else .44)
        end = start + len(x)/FS
        assert first < start < end < last and start > (captions[-1][1] if captions else 0)
        pos = round(start*FS)
        assert not track[pos:pos+len(stem)].any()
        track[pos:pos+len(stem)] = stem
        start_text = max(first, start - .10)
        end_text = min(last, end + .38)
        if split is not None:
            old, new = marks[split]
            disappear = min(new - .19, old + .39)
            appear = max(disappear + .06, new - .11)
            if appear - disappear < .18:
                disappear = appear
            ranges = [(start_text, disappear), (appear, end_text)]
        else:
            ranges = [(start_text, end_text)]
        for (a, b), (cn, en) in zip(ranges, parts, strict=True):
            assert 1.55 <= b-a <= 7. and len(cn) <= 30 and len(en) <= 65, (a, b, cn, en)
            captions.append([round(a, 3), round(b, 3), cn, en])
        log.append(dict(key=key, start=round(start, 3), end=round(end, 3),
                        breaks=[[round(a, 3), round(b, 3)] for a, b in marks]))

    assert all(captions[i-1][1] <= row[0] for i, row in enumerate(captions) if i)
    assert np.isfinite(track).all() and abs(track).max() < .77
    final = WORK / "narration.ogg"
    # The installed libsndfile on Windows may abort on a long Vorbis write.
    # Use the production encoder from the earlier film assembly.
    binaries = ROOT / ".work" / "venv" / "Lib" / "site-packages" / "imageio_ffmpeg" / "binaries"
    ffmpeg = next(binaries.glob("ffmpeg-win*.exe"), None) or shutil.which("ffmpeg")
    if not ffmpeg:
        raise FileNotFoundError("The local ffmpeg encoder was not found")
    subprocess.run([str(ffmpeg), "-hide_banner", "-loglevel", "error", "-y",
                    "-f", "f32le", "-ar", str(FS), "-ac", "2", "-i", "pipe:0",
                    "-map_metadata", "-1", "-c:a", "libvorbis", "-q:a", "7.5", str(final)],
                   input=track.astype("<f4").tobytes(), check=True)

    decoded, sr = sf.read(final)
    assert sr == FS and decoded.shape == (round(sr * DURATION), 2)
    assert np.max(abs(decoded[:2*FS])) < 1.e-6 and np.max(abs(decoded[104*FS:])) < 1.e-6
    for item in log:
        start, end = item["start"], item["end"]
        segment = decoded[round(FS*start):round(FS*end)]
        item["LUFS"] = round(METER.integrated_loudness(segment), 2)
        item["dBTP"] = round(float(level(abs(signal.resample_poly(segment, 4, 1, axis=0)).max())), 2)
        assert -19.9 < item["LUFS"] < -17.2 and item["dBTP"] < -2., item
        print(item)
    report = dict(encoding=sf.info(final).subtype, bytes=final.stat().st_size, frames=len(decoded),
                  hz=sr, channels=decoded.shape[1], seconds=len(decoded)/sr,
                  captions=len(captions), integrated=round(METER.integrated_loudness(decoded), 2),
                  true_peak=max(r["dBTP"] for r in log), peak=round(float(level(abs(decoded).max())), 2))
    print(report)
    (WORK/"master.json").write_text(json.dumps(dict(report=report, timeline=log), indent=2), encoding="utf8")
    DEST.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(final, DEST / "narration.ogg")
    (DEST/"captions.json").write_text(json.dumps(captions, indent=2, ensure_ascii=False)+"\n", encoding="utf8")


if __name__ == "__main__":
    finalise()
