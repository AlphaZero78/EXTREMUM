"""Offline voice sessions. Only our own text-to-voice designs may be used as references.
No sockets, accounts, microphones, or inference code in the game.
"""
from pathlib import Path
import os,sys,hashlib,json,time,random
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
CACHE=ROOT/'.work/voice9'
for k,v in dict(HF_HUB_OFFLINE='1',TRANSFORMERS_OFFLINE='1',TOKENIZERS_PARALLELISM='false',HF_HUB_DISABLE_TELEMETRY='1',OMP_NUM_THREADS='4',TORCH_HOME=str(CACHE/'torch')).items():
    os.environ[k]=v
def cast_seed(key,take=0):
    return (int(hashlib.sha256(f'{key}.{take}'.encode()).hexdigest()[:8],16)%8000000)+3000

def perform(jobs,folder,mode,limit=None):
    import numpy as np
    import soundfile as sf
    import torch
    from faster_qwen3_tts import FasterQwen3TTS
    torch.set_num_threads(4)
    print('Device',torch.cuda.get_device_name(0),'free MB',round(torch.cuda.mem_get_info()[0]/2**20),mode,flush=True)
    folder=CACHE/folder
    folder.mkdir(parents=True,exist_ok=True)
    model=None
    num=0
    for line in jobs:
        name=line['id']
        ref=line.get('ref')
        audio=folder/(name+'.wav')
        side=audio.with_suffix('.json')
        if audio.exists() and side.exists() and json.loads(side.read_text(encoding='utf8'))==line:
            continue
        if limit is not None and num>=limit: break
        if model is None:
            start=time.time()
            model=FasterQwen3TTS.from_pretrained(str(CACHE/mode),device='cuda',dtype=torch.bfloat16,attn_implementation='sdpa',max_seq_len=640)
            print('Ready',mode,round(time.time()-start,1),'s',flush=True)
        start=time.time()
        seed=line.get('seed',cast_seed(name))
        random.seed(seed);torch.manual_seed(seed);np.random.seed(seed)
        speech=line.get("read",line["en"])
        args=dict(text=speech,language="English",non_streaming_mode=True,
                  max_new_tokens=min(335,round(47+len(speech.split())*10.2)),temperature=line.get('temp',.84),
                  top_k=50,top_p=.99,repetition_penalty=line.get("penalty",1.05))
        if mode=='VoiceDesign':
            waves,hz=model.generate_voice_design(**args,instruct=line['direction'])
        elif mode=='CustomVoice':
            waves,hz=model.generate_custom_voice(**args,instruct=line["direction"],speaker=line["speaker"])
        elif mode=='Base':
            ref_wav=CACHE/'design'/(ref+'.wav')
            assert ref_wav.resolve().parent==(CACHE/'design').resolve()
            meta=json.loads(ref_wav.with_suffix('.json').read_text(encoding='utf8'))
            waves,hz=model.generate_voice_clone(**args,ref_audio=str(ref_wav),
                        ref_text=meta.get("read",meta["en"]),append_silence=True,
                        instruct=line.get('acting') or None)
        else: raise ValueError(mode)
        x=np.asarray(waves[0]).reshape(-1)
        assert hz==24000 and len(x)>1600 and np.isfinite(x).all(),name
        sf.write(str(audio),x,hz,subtype='FLOAT')
        side.write_text(json.dumps(line,ensure_ascii=False,indent=2),encoding='utf8')
        num+=1
        print('%-25s %6.2fs / %5.2fs  %d MB  %d free  %d'%(name,len(x)/hz,time.time()-start,
              torch.cuda.max_memory_allocated()//(2**20),torch.cuda.mem_get_info()[0]//(2**20),num),flush=True)

def main():
    import argparse
    p=argparse.ArgumentParser()
    p.add_argument('session')
    p.add_argument('--limit',type=int)
    cmd=p.parse_args()
    if cmd.session in ('crier','custom'):
        from auditions import group
        batch=[]
        for key,line,d,seed,*extra in group(cmd.session):
            row=dict(id=key,en=line,direction=d,seed=seed)
            if extra:row.update(speaker=extra[0])
            batch.append(row)
        perform(batch,'design' if cmd.session=='crier' else 'custom','VoiceDesign' if cmd.session=='crier' else 'CustomVoice',cmd.limit)
    else:
        recipe=HERE/'casting.json' if cmd.session=='casting' else CACHE/'jobs'/(cmd.session+'.json')
        payload=json.loads(recipe.read_text(encoding='utf8'))
        perform(payload["lines"],payload["folder"],payload["mode"],cmd.limit)
if __name__=='__main__':main()
