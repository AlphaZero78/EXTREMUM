"""The stationmaster's memoir for the opening film, 112 seconds.

Same synthetic Dean reference, pronunciation and pitch as letter_arrival.
Run with .work/voice9/venv/Scripts/python.exe -B -X utf8 tools/voice/prologue.py
from the project root. The game's English captions contain normal spellings.
The alternative spelling of the town is only used in the recording studio.
"""
from perform import ROOT, cast_seed, perform
import argparse

WORK = ROOT / ".work" / "prologue_voice"
TAKES = WORK / "takes"
DEST = ROOT / "assets" / "prologue"
DURATION = 112.0
VOICE = "dean"
RATE = .944

# A cue window is the time that the frame belongs to the line. The delivery
# determines the final timings, with breathing space between sentences.
SHEET = [
    ("sun", 2.40, 8., "Quiet wonder at a child's memory, deliberate and close.", [
        ("那年夏天，正午的太阳已经不刺眼了。", "That summer, you could look straight at the midday sun."),
    ]),
    ("patches", 10., 17., "Falter slightly before admitting the worst.", [
        ("太阳上的黑斑会消退。", "The dark patches faded."),
        ("可每退一块，又会长出两块。", "But for every one that faded, two more grew."),
    ]),
    ("years", 18.40, 24., "Slowly recall the exact number. Let it sink in.", [
        ("天文台说，我们还有十八年时间准备。", "The observatories gave us eighteen years to prepare."),
    ]),
    ("shafts", 25., 32., "Matter of fact, a man who remembers the work.", [
        ("我们往地下打井，直到岩层热得能把水烧开。", "We sank shafts until the rock was hot enough to boil water."),
    ]),
    ("shelters", 33., 42., "Soft pride at a great achievement, followed by relief.", [
        ("地底下，几千座庇护所亮起了灯。", "Thousands of shelters lit up beneath us."),
        ("几亿人有了新家。", "Hundreds of millions found a home."),
    ]),
    ("tickets", 44., 51., "Remembering his old job with a trace of affection.", [
        ("我在北站给他们剪了十八年的票。", "For eighteen years, I punched their tickets at North Station."),
    ]),
    ("lists", 52., 59., "The familiar routine of a small railway station.", [
        ("每送走一车人，", "Every time a train pulled out,"),
        ("我都把下一批名单贴在窗上。", "I'd put the next list up in the window."),
    ]),
    ("grid", 60., 67., "Restrained disbelief at the generators. Go quiet at the end.", [
        ("后来，连发电机也装上了车。", "Then they put the generators on the trains."),
        ("山外的电网停了。", "The grid went dead."),
    ]),
    ("town", 68.60, 75., "A trace of sadness. He knows these people.", [
        ("天刚亮，我贴出了最后一张名单。", "I put the last list up at dawn."),
        ("没上车的人，有些还没舍得打开行李。", "Some still haven't unpacked."),
    ]),
    ("mayor", 77.40, 83., "Quiet grief for an old friend. Lower the voice, don't whisper.", [
        ("昨晚，老镇长没能熬过去。", "We lost the mayor last night."),
        ("他病了很久。", "He'd been ill a long time."),
    ]),
    ("register", 84., 91., "Handing a book to a friend. Almost a private confidence.", [
        ("他想让你接任。", "He wanted you to take his place."),
        ("这是名册。翻到最后一页。", "Here's the register. Look at the last page."),
    ]),
    ("water", 92., 98., "Read the old man's note slowly, with affection and quiet urgency.", [
        ("「别等下一班车。", "“Don't wait for the next train."),
        ("先给大伙儿打水。」", "Get these people water.”"),
    ]),
    ("waiting", 99., 104., "Quietly address the listener for the first time as mayor.", [
        ("镇长，东井还能打水。跟我来。", "The east well still works. Come with me, Mayor."),
    ]),
]

# Punctuation and line breaks cue breaths when the basic reading compresses
# the stationmaster's pauses. These are the same words as on screen.
BREATHS = {
    "sun": "That summer... You could look straight at the midday sun.",
    "shafts": "We sank shafts... until the rock was hot enough to boil water.",
    "shelters": "Thousands of shelters... lit up beneath us.\nHundreds of millions... found a home.",
    "tickets": "For eighteen years... I punched their tickets at North Station.",
    "lists": "Every time a train pulled out... I'd put the next list up in the window.",
    "grid": "Then... they put the generators on the trains.\nThe grid went dead.",
    "mayor": "We lost the mayor last night...\nHe'd been ill a long time.",
    "water": "Don't wait for the next train...\nGet these people water.",
    "town": "I put the last list up at dawn... Some still haven't unpacked.",
    "waiting": "The east well still works... Come with me, Mayor.",
}


def words(parts):
    return " ".join(en for _, en in parts).replace("“", "").replace("”", "")


def make_cue(cue, take=1):
    key, _, _, instruction, parts = cue
    text = words(parts)
    idx = f"memoir_{key}_{take}" + ("_valley" if key in ("town", "waiting") else "")
    speech = text.replace("Huifeng", "Hway Feng")
    row = dict(id=idx, ref=VOICE, en=text, read=speech, seed=cast_seed(idx),
               temp=.77, acting="Mature British railwayman, deep, slightly husky and intimate. " + instruction)
    if take == 2:
        row.update(read=BREATHS.get(key, speech), temp=.842,
                   acting="Grave, worn older Englishman's speaking voice. Speak very slowly, with long pauses. " + instruction)
    return row


def record(cues, take):
    WORK.mkdir(parents=True, exist_ok=True)
    session = [make_cue(c, take) for c in cues]
    perform(session, TAKES, "Base")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--take", type=int, default=1)
    ap.add_argument("names", nargs="*")
    args = ap.parse_args()
    cues = [c for c in SHEET if not args.names or c[0] in args.names]
    if not cues:
        ap.error("No matching cues")
    record(cues, args.take)
