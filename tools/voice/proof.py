"""Offline transcription pass over rendered performances, not game dependencies.
Reports are advisory. Recast or listen before promoting a take into the project."""
from pathlib import Path
import re,os,json,sys,numpy as np,soundfile as sf,hashlib
from perform import CACHE
from rapidfuzz.distance import Levenshtein
from rapidfuzz import fuzz

def plain(s):
    # Harmless punctuation/number differences shouldn't drown out omissions.
    from num2words import num2words
    s=re.sub(r'(\d+)',lambda m:num2words(int(m[1])),s.lower().replace('’',"'"))
    for a,b in [('hway feng','huifeng'),('huey feng','huifeng'),('guh jin','ge jin'),('lin may','lin mei'),
                ("programme","program"),("mum","mom"),('grey','gray'),('recognis','recogniz'),('neighbou','neighbo'),("all right","alright"),("cannot","can't"),('per cent','percent'),('cropped','cropped')]:
        s=s.replace(a,b)
    return re.sub('[^a-z ]','',s.replace('-',' ')).strip()
def run(folders):
    from faster_whisper import WhisperModel
    from scipy.signal import resample_poly
    out=CACHE/'proof.jsonl'
    seen={row['digest'] for row in entries()}
    model=None
    done=0
    folders=folders or ['takes']
    for folder in folders:
        for path in sorted((CACHE/folder).glob('*.json'),key=lambda a:a.stat().st_mtime):
            wav=path.with_suffix('.wav')
            if not wav.exists():continue
            digest=hashlib.sha256(wav.read_bytes()).hexdigest()[:20]
            if digest in seen:continue
            if model is None:model=WhisperModel(str(CACHE/'asr'),device='cpu',compute_type='int8',cpu_threads=5,num_workers=1,local_files_only=True)
            line=json.loads(path.read_text(encoding='utf8'))
            source=line.get('read',line['en'])
            x,fs=sf.read(wav)
            clip=resample_poly(x,16000,fs).astype('float32')
            segs,_=model.transcribe(np.pad(clip,(2880,6080)),language='en',beam_size=3,without_timestamps=True,condition_on_previous_text=False,temperature=0.,suppress_blank=True,word_timestamps=True)
            segs=list(segs)
            text=' '.join(s.text.strip() for s in segs)
            ref=plain(source)
            hyp=plain(text)
            score=round(fuzz.ratio(ref,hyp),2)
            words=[[a.word.strip(),round(max(0,a.start-.18),3),round(a.end-.18,3)] for s in segs for a in s.words]
            rec=dict(id=path.stem,folder=folder,digest=digest,length=round(len(x)/fs,3),score=score,source=source,heard=text,words=words)
            with out.open('a',encoding='utf8') as f:f.write(json.dumps(rec,ensure_ascii=False)+'\n')
            done+=1
            if score<89 or done%20==0:print(done,path.stem,score,text,flush=True)
    print('Processed',done,flush=True)

def entries():
    p=CACHE/'proof.jsonl'
    if p.exists():
        for l in p.read_text(encoding='utf8').splitlines():
            if l.strip():yield json.loads(l)
if __name__=='__main__':run(sys.argv[1:])
