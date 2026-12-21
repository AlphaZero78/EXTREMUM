"""Prepare the stationmaster for in-engine playback. All processing is local."""
from arrival import ROOT,work,sheet
from perform import CACHE
from soundstage import FS,master,render,meter
from proof import plain
from scipy.signal import resample_poly
import numpy as np, json
from faster_whisper import WhisperModel
from rapidfuzz import fuzz
model=WhisperModel(str(CACHE/'asr'),device='cpu',compute_type='int8',cpu_threads=4,num_workers=1,local_files_only=True)
report={}
for key,(_,en,_) in sheet.items():
    wave=master(work/(key+'.wav'),'aside',-.02,tempo=.955,db=-18.65)
    render(ROOT/'assets'/'valley'/(key+'.ogg'),wave)
    clip=resample_poly(wave.mean(axis=1),16000,FS).astype('float32')
    spans,_=model.transcribe(np.pad(clip,(2880,6080)),language='en',beam_size=3,without_timestamps=True,condition_on_previous_text=False,temperature=0.)
    heard=' '.join(s.text.strip() for s in spans)
    score=round(fuzz.ratio(plain(en),plain(heard)),1)
    report[key]={'seconds':round(len(wave)/FS,2),'heard':heard,'score':score}
    print(key,len(wave)/FS,score,heard,flush=True)
(work.parent/'spoken.json').write_text(json.dumps(report,indent=2,ensure_ascii=False),encoding='utf8')
