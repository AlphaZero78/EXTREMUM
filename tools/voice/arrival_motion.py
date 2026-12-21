"""Bake the station close-up from the final English audio files."""
from arrival import ROOT, sheet
from visemes import motion, FS
from pathlib import Path
import soundfile as sf
import json

def bake():
    table = {}
    for tag in ('station','key','platform'):
        clip, rate = sf.read(ROOT / 'assets' / 'valley' / (tag + '.ogg'), dtype='float32')
        assert rate == FS, (tag,rate)
        table[tag] = {"seconds":len(clip)/rate,"pose":motion(clip,sheet[tag][1].replace("Name's Zhong","Name's Jong"))}
        print(tag, table[tag]["seconds"],len(table[tag]["pose"]),flush=True)
    (ROOT / 'data' / 'arrival_motion.json').write_text(json.dumps(table,separators=(',',':')),encoding='utf8')

if __name__=="__main__":
    bake()
