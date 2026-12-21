"""Local re-takes for the council, in the original fictional voices."""
from pathlib import Path
import json, shutil
from perform import ROOT, CACHE, cast_seed, perform
from soundstage import FS, master, render
from visemes import waveform
from scipy.signal import resample_poly
from rapidfuzz import fuzz
from faster_whisper import WhisperModel
from proof import plain
from session import PITCH
import numpy as np

WORK = ROOT / '.work' / 'field16' / 'council'
DIALOGUE = ROOT / 'assets' / 'dialogue'
BANK = ROOT / 'data' / 'speech.json'
REVISED = {
    'seat_l01_0': ('每回一搬家，就得把窗缝重新糊一遍。您知道这得花上几个晚上吗？', 'Every time we move, we have to seal the windows all over again. Do you know how many evenings that takes?'),
    'seat_l02_0': ('您去西口摸过那排暖气片吗？管子越到末端，屋里就越冷。', 'Have you felt the radiators out west? The further down the line you go, the colder the rooms get.'),
    'law_l02_0': ('最低供暖法通过。先给各家各户发暖券，再给诊所和温室。', 'New law! Hear it now! Heating vouchers for homes first! The clinic comes next. Glasshouses last!'),
    'law_l02_1': ('生产保温法生效。先给温室和救护所供热，再给住宅发暖券。', 'New law! New law! Heat the glasshouses and the clinic first! Homes come next.'),
    'repeal_l02_1': ('生产保温法废止。温室和救护所不再优先领暖券。', 'The glasshouses and the clinic no longer have first claim on the heat.'),
    'law_l04_1': ('集中技校法生效。工人可以脱产进修，技校增开一个班。', 'New law! New law! Workers may take time off for training! Another class opens at the trade school.'),
    'law_l07_0': ('民生保电法通过。电力紧张时，先给水泵和热岩井供电。', 'New law! New law! Power goes to the water pumps and the deep wells first!'),
    'repeal_l07_0': ('民生保电法废止。水泵和热岩井不再享有法定供电优先权。', 'Council has repealed the order giving the pumps and wells priority for power.'),
    'law_l07_1': ('连续生产法通过。先给热岩井泵和车床送电，再供汲水站。', 'New law! New law! Power to the deep wells and the workshop first! Water pumps must wait!'),
    'law_l09_0': ('转岗保障法通过。水泵改为自动运转后，原班工人能领粮接受培训。', 'New law! Listen in! When the pumps go automatic, the old crew will get rations while they train!'),
    'law_l11_0': ('人工复核法通过。水泵缺电时，须由镇里决定如何调电。', 'New law! Hear it now! The town will decide when to divert power to the pumps!'),
    'repeal_l11_0': ('人工复核法废止，水泵调电不再要求人工复核。', 'Council has repealed the order for a manual review of pump power.'),
    'law_l12_1': ('属地自治法生效。迁居名额优先留给本镇，各街区负责安顿留下的居民。', 'New law! New law! Local people come first for places on the train! Each ward will look after those who stay.'),
    'repeal_l12_1': ('属地自治法废止。本镇不再多留迁居名额。', 'Council has repealed the order reserving extra places for local residents.'),
}
def jobs(bank):
    for key, (zh,en) in REVISED.items():
        path = CACHE / 'takes' / (key + '.json')
        if not path.exists():
            path = CACHE / 'approved' / (key + '.json')
        source = json.loads(path.read_text('utf8'))
        yield dict(id=key,ref=source['ref'],seed=cast_seed(key,16),en=en,temp=.811)
def main():
    WORK.mkdir(parents=True,exist_ok=True)
    bank=json.loads(BANK.read_text('utf8'))
    entries=list(jobs(bank))
    perform(entries, WORK, 'Base')
    model=WhisperModel(str(CACHE/'asr'),device='cpu',compute_type='int8',cpu_threads=4,num_workers=1,local_files_only=True)
    report={}
    for row in entries:
        key=row['id']
        kind=bank[key]['kind']
        ref=row['ref']
        pan=(-.116 if ref in ('yard','square') else .089) if kind=='square' else .0
        y=master(WORK/(key+'.wav'),kind,pan,PITCH.get(ref,1.))
        render(WORK/(key+'.ogg'),y)
        clip=resample_poly(y.mean(axis=1),16000,FS).astype('float32')
        spans,_=model.transcribe(np.pad(clip,(2880,6080)),language='en',beam_size=3,without_timestamps=True,condition_on_previous_text=False,temperature=0.)
        heard=' '.join(s.text.strip() for s in spans)
        score=round(fuzz.ratio(plain(row['en']),plain(heard)),1)
        report[key]={'seconds':round(len(y)/FS,3),'heard':heard,'score':score}
        print(key,score,heard,flush=True)
        bank[key].update(text=REVISED[key][0],en=row['en'],duration=round(len(y)/FS,4),wave=waveform(y))
    (WORK/'review.json').write_text(json.dumps(report,indent=2,ensure_ascii=False),encoding='utf8')
    (WORK/'speech.json').write_text(json.dumps(bank,ensure_ascii=False,separators=(',',':')),encoding='utf8')
def promote():
    assert (WORK/'review.json').exists()
    backup=ROOT/'.work'/'previous'/'before16'/'lines'
    backup.mkdir(parents=True,exist_ok=True)
    for key in REVISED:
        name=key+'.ogg'
        if not (backup/name).exists():shutil.copy2(DIALOGUE/name,backup/name)
        shutil.copy2(WORK/name,DIALOGUE/name)
    shutil.copy2(WORK/'speech.json',BANK)
if __name__=='__main__': main()
