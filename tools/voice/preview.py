"""Self-contained index using relative, local-only game media. No web service."""
import ast,csv,json,re
from pathlib import Path
base=Path(__file__).resolve().parent
root=base.parents[1]
data=json.loads((root/'data/speech.json').read_text(encoding='utf8'))
laws=ast.literal_eval((root/'data/catalog.gd').read_text(encoding='utf8').split('const LAWS=')[1].split('\n}',1)[0]+'\n}')
shelves=['法案传令','散会以后','九席意见','街景交谈','接待大厅','战役来信','决定回话','旁白广播','日常呼声']
mapping={'response':1,'seat':2,'near':3,'water':4,'letter':5,'reply':6,'field':6,'film':7,'news':8}
records={}
for key,d in data.items():
    assert (root/'assets/dialogue'/(key+'.ogg')).exists()
    assert (root/'assets/art'/(d['face'].split('/')[0]+'.png')).exists()
    records[key]=[d['role'],d['text'],d['en'],d['face'],d['duration'],mapping.get(key.split('_')[0],0)]
rules=[[d[0],d[1],d[3]] for d in laws.values()]
html=(base/'receiver.html').read_text(encoding='utf8')
for tag,parts in (('BOOK',records),('RULES',rules),('SHELVES',shelves)):
    html=html.replace('__'+tag+'__',json.dumps(parts,ensure_ascii=False,separators=(',',':')).replace('</','<\\/'))
assert len(rules)==12
files=set(re.findall(r"""['"]((?:old9|v9|v8)_[a-z_0-9]+)['"]""",html))
assert all((root/'evidence'/(n+'.png')).exists() for n in files)
(root/'evidence/听见回风镇.html').write_text(html,encoding='utf8')
# Export the same order and labels as the listening room for script review.
# Keep the version here in sync with the game, including development builds.
version=re.search(r'^config/version="([^"]+)"',(root/'project.godot').read_text(encoding='utf8'),re.M)[1]
edition='.'.join(version.split('.')[:2])
report=root/'evidence/验收'/edition
report.mkdir(parents=True,exist_ok=True)
with (report/'录音目录.csv').open('w',encoding='utf-8-sig',newline='') as dst:
    table=csv.writer(dst)
    table.writerow(['录音编号','分类','人物或岗位','中文字幕','英语台词','时长（秒）','头像','近景口型','音频文件（工程相对路径）'])
    for key,(role,cn,en,face,duration,group) in records.items():
        table.writerow([key,shelves[group],role,cn,en,duration,face,'有' if 'mouth' in data[key] else '',f'assets/dialogue/{key}.ogg'])
print('Listening room',len(records),'voices',len(rules),'subjects',len(files),'compared views',len(html))
