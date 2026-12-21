"""Reproduce the anatomical envelope of the 26 neutral profiles.
The scalp and the chin are measured before headwear and footwear. This
is a proportion check, not an attempt to infer the wearer's total height."""
from pathlib import Path
import ast,csv,sys,re
import numpy as np
from head_basis import RAW,CAST,build_face
from shape import BONES
root=Path(__file__).resolve().parents[2]
params=(root/'world/people/figure.gd').read_text(encoding='utf8').split('const CRANIUM=',1)[1].split('\n}',1)[0]
tuning=ast.literal_eval(params.replace('Vector3(', '(')+'\n}')
assert set(tuning)==set(CAST)
cage=dict(np.load(RAW))
report=root/'evidence/验收/0.9'
report.mkdir(parents=True,exist_ok=True)
with (report/'中性站姿.csv').open('w',encoding='utf-8-sig',newline='') as f:
    table=csv.writer(f)
    table.writerow(['角色网格','原头身比','新头身比','原头部垂直跨度 mm','新头部垂直跨度 mm','头宽缩放','头高缩放','进深缩放'])
    joint=np.array(BONES[3])
    for name in CAST:
        neutral,_=build_face(name,cage)
        chin=(np.abs(neutral[:,0])<.025)&(neutral[:,2]<-.085)
        def dims(p):
            top=p[:,1].max()
            extent=top-p[chin,1].min()
            return (round(top/extent,2),round(extent*1000,1))
        old=dims(neutral)
        new=dims((neutral-joint)*np.array(tuning[name])+joint)
        table.writerow([name,old[0],new[0],old[1],new[1],*tuning[name]])
if (root/'.work/body9/before_report.csv').exists():
    def load(period):
        folder=root/'.work'
        with (folder/f'body9/{period}_report.csv').open(encoding='utf8') as src:
            sizes={r['pattern']:[int(r[c]) for c in ('sleeve_width','chest_w','waist_w','hip_w','knee_w')] for r in csv.DictReader(src)}
        extra=list(re.finditer(r'(\w+) shoulder ([0-9.]+) heel', (folder/f'admit9/{period}.log').read_text(encoding='utf8')))
        for m in extra[:3]:sizes['admit_'+m[1]]=[int(float(m[2]))]+['']*4
        return sizes
    before=load('before')
    after=load('after')
    assert before.keys()==after.keys() and len(before)==19
    with (report/'冬装轮廓.csv').open('w',encoding='utf-8-sig',newline='') as f:
        table=csv.writer(f)
        table.writerow(['版型']+[stage+tag+' mm' for tag in ['含袖外宽','胸部外宽','腰部外宽','臀部外宽','膝部外宽'] for stage in ['旧','新']])
        for role in before:table.writerow([role]+[v for pair in zip(before[role],after[role]) for v in pair])
