"""Local Windows and soundtrack editions. Only the explicit public files enter a zip."""
from pathlib import Path
import hashlib
import json
import re
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
APP = BUILD / "EXTREMUM"
CREDITS = ["assets.txt", "godot-components.txt", "godot.txt", "noto-sans-sc.txt", "noto-serif-sc.txt"]


def digest(src):
    with src.open("rb") as file:
        return hashlib.file_digest(file, "sha256").hexdigest()


def validate(dest, expected):
    with zipfile.ZipFile(dest, "r") as source:
        if set(source.namelist()) != set(expected) or len(source.namelist()) != len(expected):
            raise ValueError(f"Unexpected contents of {dest.name}")
        for label, original in expected.items():
            with source.open(label) as saved:
                actual = hashlib.file_digest(saved, "sha256").hexdigest()
            ref = digest(original) if isinstance(original, Path) else hashlib.sha256(original).hexdigest()
            if actual != ref:
                raise ValueError(f"Corrupt archive member {label}")
    return {"file": dest.name, "size": dest.stat().st_size, "entries": len(expected), "sha256": digest(dest)}


def archive(dest, entries):
    with zipfile.ZipFile(dest, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=3) as store:
        for label, original in entries.items():
            if isinstance(original, Path):
                store.write(original, label, compress_type=zipfile.ZIP_STORED if original.suffix == ".ogg" else zipfile.ZIP_DEFLATED)
            else:
                store.writestr(label, original)
    return validate(dest, entries)


def game_edition(version):
    exe = APP / "EXTREMUM.exe"
    with exe.open("rb") as file:
        if file.read(2) != b"MZ":
            raise ValueError("Invalid Windows executable")
        file.seek(-4, 2)
        if file.read() != b"GDPC":
            raise ValueError("Expected an embedded Godot package")
    (APP / "licenses").mkdir(exist_ok=True)
    (APP / "游玩说明.txt").write_bytes((ROOT / "PLAYING.txt").read_bytes())
    (APP / "override.cfg").write_bytes(
        b'[application]\nconfig/custom_user_dir_name="EXTREMUM-Play17-Review"\n'
    )
    for filename in CREDITS:
        (APP / "licenses" / filename).write_bytes((ROOT / "licenses" / filename).read_bytes())
    members = [exe, APP / "override.cfg", APP / "游玩说明.txt"] + [APP / "licenses" / text for text in CREDITS]
    checks = "".join(f"{digest(p)}  {p.relative_to(APP).as_posix()}\n" for p in members)
    (APP / "SHA256SUMS.txt").write_bytes(checks.encode("utf-8"))
    members.append(APP / "SHA256SUMS.txt")
    return archive(BUILD / f"EXTREMUM-v{version}-Windows-x64.zip",
                   {p.relative_to(BUILD).as_posix(): p for p in members})


def soundtrack():
    folder = "极点 原声带/"
    entries = {}
    source = (ROOT / "tools/score_playlist.m3u8").read_text(encoding="utf-8-sig")
    tracks = re.findall(r"#EXTINF:(\d+),([^\n]+)\n\.\./assets/(?:music|prologue)/([a-z0-9_]+\.ogg)", source)
    if len(tracks) != 20 or len({t[2] for t in tracks}) != len(tracks):
        raise ValueError("Expected twenty distinct tracks")
    playlist = ["#EXTM3U"]
    notes = (ROOT / "tools/score_notes.md").read_text(encoding="utf-8")
    length = re.search(r"完整时长 (\d+ 分 \d+ 秒)", notes).group(1)
    source_notes = (ROOT / "data/songs.gd").read_text(encoding="utf-8")
    stories = json.loads(source_notes.split("const STORIES=", 1)[1].split("const VOICES=", 1)[0])
    if set(stories) != {Path(row[2]).stem for row in tracks}:
        raise ValueError("The soundtrack and the in-game story list should have the same tracks")
    text = ["《极点》原声与故事", "", f"{len(tracks)} 首　{length}",
            "打开同目录里的《北站来信.m3u8》，从那座停了电的车站听起。", ""]
    for i, (duration, title, name) in enumerate(tracks, 1):
        track = ROOT / "assets" / ("prologue" if name == "overture.ogg" else "music") / name
        filename = f"{i:02d} {title}.ogg"
        entries[folder + filename] = track
        playlist.extend((f"#EXTINF:{duration},{title}", filename))
        location, story = stories[track.stem]
        text.extend([f"{i:02d}　{title}", location, story, ""])
    credits = ["作曲与编配为本项目原创。配乐使用 Sam Gossner 和 Versilian Studios",
               "录制的 VSCO 2 Community Edition 乐器采样。采样以 CC0 1.0 提供。",
               "https://versilian-studios.com/vsco-community/",
               "https://creativecommons.org/publicdomain/zero/1.0/"]
    entries[folder + "licenses/乐器采样.txt"] = ("\r\n".join(credits) + "\r\n").encode("utf-8-sig")
    entries[folder + "北站来信.m3u8"] = ("\n".join(playlist) + "\n").encode("utf-8")
    entries[folder + "原声与故事.txt"] = ("\r\n".join(text) + "\r\n").encode("utf-8-sig")
    return archive(BUILD / "EXTREMUM-Soundtrack.zip", entries)


if __name__ == "__main__":
    version = re.search(r'config/version="(\d+\.\d+\.\d+)"', (ROOT / "project.godot").read_text("utf-8")).group(1)
    report = [game_edition(version)]
    if '--game-only' not in sys.argv:
        report.append(soundtrack())
    exe = APP / "EXTREMUM.exe"
    checks = [f'{item["sha256"]}  {item["file"]}' for item in report]
    checks.append(f"{digest(exe)}  EXTREMUM/EXTREMUM.exe")
    movie = BUILD / "EXTREMUM-Prologue.mp4"
    for file in [movie,BUILD/f"极点-{version}-文案册.html",BUILD/f"极点-{version}-文案册.zip"]:
        if file.exists():
            checks.append(f"{digest(file)}  {file.name}")
    manifest = BUILD / "SHA256SUMS.txt"
    # Preserve entries for former builds and separately published material.
    current = {line.split('  ', 1)[1] for line in checks}
    if manifest.exists():
        for line in manifest.read_text(encoding='utf-8-sig').splitlines():
            if '  ' not in line:
                continue
            _, name = line.split('  ', 1)
            if name in current or Path(name).is_absolute() or '..' in Path(name).parts:
                continue
            src = BUILD / name
            if src.is_file():
                checks.append(f"{digest(src)}  {name}")
    manifest.write_text("\n".join(checks) + "\n", encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
