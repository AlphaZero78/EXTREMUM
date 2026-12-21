"""Ship only English Vorbis masters, captions, portrait addresses and facial cues.
No runtime synthesis, speech recognition, access to a microphone or internet."""
import os,json,base64,sys,hashlib
from pathlib import Path
from session import process,base_rows,CAST
from perform import CACHE,ROOT,cast_seed
import write_news
from catalogue import for_player
from soundstage import master,render,FS,level,meter
from visemes import waveform,motion
from collections import Counter
import numpy as np
import soundfile as sf

STREETS=['keeper','traveller','parent','lodger','registrar','assistant','teacher','apprentice','stoker','climber','medic','foreman','technician','turner',
         'coach_farewell','coach_reader','coach_post','coach_pupil','coach_porter','coach_quarry','admit_clerk']
# Atlas addresses. No faces are assigned at random when a line plays.
PLATES={
 'representatives':['蒋芷','楚新林','马卫东','葛进','田端','钟远航'],
 'specialists':['孟少琴','费宁','郝青松','邵璧','江海川','李珺'],
 'callers':['报信人','巡街报信人','公议厅书记员','庇护所联合政府','杜平','许秋','北山代表','林岚',
            '缝纫工','司炉工','机修学徒','列车司机','诊所护工','抱着铺盖的住户','抢修领班','站台引导员'],
 'crafts':['供热巡线员','育苗员','粮库保管员','伙房师傅','技校教师','洗衣工','架子工','制图员',
           '材料员','磨床工','报务员','运粮司机','泵站值班员','工班记账员','守桥工','供热调度员'],
 'railfolk':['值班电工','邮递员','街道登记员','北站检票员','北站装卸工','考察队报务员','气象站播音员','桥头老钳工',
             '诊所值班员','末班车司机','站棚下的母亲','窗口前的住户','夜校学徒男','交班人','迁居窗口','远行的教师'],
}
FACES={label:f"{atlas}/{i}" for atlas,roles in PLATES.items() for i,label in enumerate(roles)}
# Stable production design. Extra lettering on the metal case names the job.
LIKE={
 '北站站务长':'钟远航','站务长':'钟远航','户籍员杜平':'杜平','当班司炉工':'葛进','锅炉房领班':'司炉工',
 '接待处播音员':'庇护所联合政府','联络站抄报员':'气象站播音员','接待站话务员':'供热调度员',
 '北站播音员':'气象站播音员','站务室':'街道登记员','第七城住户':'站棚下的母亲',
 '第七城水务室':'许秋','第七城水厂值班员':'泵站值班员','听证主持人':'公议厅书记员',
 '公议厅记录员':'杜平','西口煤场班长':'供热巡线员','北站复核员':'迁居窗口','返乡登记员':'迁居窗口',
 '联络站站务员':'北站装卸工','谷内列车车长':'北站检票员','北站值班员':'北站检票员','站务员':'北站装卸工',
 '白河站长':'末班车司机','南坡教员':'技校教师','分院导师':'邵璧','南坡农人':'育苗员',
 '考察队':'考察队报务员','旧大学考察队':'考察队报务员','峡谷转播台':'气象站播音员',
 '泵房老师傅':'桥头老钳工','准备留镇的老人':'桥头老钳工','河滩泵房夜班':'守桥工','泵房夜班':'泵站值班员',
 '工务试验所总工':'值班电工','工务试验所':'值班电工','机修厂值班员':'田端','工班长':'架子工',
 '值班医生':'费宁','北溪村医':'费宁','渡口诊所':'诊所值班员','白河诊所':'诊所值班员','夜校教员':'孟少琴',
 '夜校学徒':'制图员','候车的学徒':'夜校学徒男','试验井学徒':'制图员','街坊':'街道登记员',
 '学徒的母亲':'技校教师','测绘员':'报务员','勘测队员':'制图员','站台值班员':'抢修领班',
 '方映雪':'远行的教师','徐行舟':'公议厅书记员','邹文嘉':'制图员',
 '仓库保管员':'伙房师傅','白河工班':'材料员','站台引导员':'站台引导员',
}
def face(r):
    key=r['id'];who=r['role']
    if key.startswith('near_'):
        _,place,num,*rest=key.split('_')
        return 'witnesses/'+str({'north':0,'house':2,'hall':4,'school':6,'boiler':8,'pump':10,'mill':12,'saloon':14}[place]+int(num))
    if key.startswith('water_') or who=='第七城值班员':return 'witnesses/20'
    if who=='报信人':return 'callers/1' if r['ref'] in ('gate','square') else 'callers/0'
    role=LIKE.get(who,who)
    if role in FACES:return FACES[role]
    code=CAST[who]
    age=int(code[1:])
    choices=['crafts/8','railfolk/4','crafts/6','callers/12'] if code[0]=='M' else ['crafts/9','railfolk/14','callers/8','crafts/1','railfolk/6']
    if age>43:choices=['crafts/2','railfolk/0','railfolk/9','railfolk/13'] if code[0]=='M' else ['crafts/11','railfolk/11','railfolk/2','crafts/4']
    return choices[cast_seed(who)%len(choices)]

def collect():
    from write_chamber import rows
    return process(base_rows()+write_news.rows()+rows())
def original(row):
    key=row['id']
    if row.get('source'):return CACHE/'design'/(row["source"]+'.wav')
    for folder in ('approved','takes'):
        wav=CACHE/folder/(key+'.wav')
        if wav.exists():return wav
    return CACHE/'takes'/(key+'.wav')

def publish(partial=False):
    folder=ROOT/'assets/dialogue'
    folder.mkdir(exist_ok=True)
    cache=CACHE/'print'
    cache.mkdir(exist_ok=True)
    book={};missing=[]
    summary=Counter()
    # Content-addressed local cache lets a replacement line be promoted
    # without re-encoding every resident and recomputing jaw motion.
    version=hashlib.sha256(b''.join((Path(__file__).parent/file).read_bytes() for file in ('visemes.py','soundstage.py'))).digest()
    for r in collect():
        key=r['id']
        outfile=folder/(key+'.ogg')
        source=original(r)
        if not source.exists():missing.append(key);continue
        raw=json.loads(source.with_suffix('.json').read_text(encoding='utf8'))
        if r['en']!=raw['en']:raise ValueError((key,r["en"],raw['en']))
        addr=face(r)
        signature=hashlib.sha256(version+source.read_bytes()+str((r['kind'],r['pan'],r['tempo'],raw.get("read",r["en"]))).encode()).hexdigest()
        meta=cache/(key+'.json')
        result=json.loads(meta.read_text(encoding='utf8')) if meta.exists() else {}
        if result.get('signature')!=signature or not outfile.exists():
            y=master(source,r['kind'],r['pan'],r['tempo'])
            render(outfile,y)
            result=dict(signature=signature,duration=round(len(y)/FS,4),wave=waveform(y),peak=round(level(abs(y).max()),2),
                        loudness=round(meter().integrated_loudness(y),2))
            if key.startswith(('water_','near_')):result['mouth']=motion(y,raw.get('read',r['en']))
            meta.write_text(json.dumps(result,indent=1),encoding="utf8")
        entry={k:result[k] for k in ('duration','wave','mouth') if k in result}
        entry.update(role=r['role'],text=r['text'],en=r['en'],kind=r['kind'],face=addr)
        if 'alias' in r:entry['alias']=r['alias']
        entry.update(for_player(r))
        book[key]=entry
        summary[key.split('_')[0]]+=1
        if len(book)%40==0:print(len(book),key,flush=True)
    if missing and not partial:raise ValueError(missing[:6])
    dest=(CACHE/'working.json' if partial else ROOT/'data/speech.json')
    dest.write_text(json.dumps(book,ensure_ascii=False,separators=(',',':')),encoding='utf8')
    print('Published',len(book),'missing',len(missing),missing[:3],round(sum(x['duration'] for x in book.values())/60,2),'min',len(set(x['face'] for x in book.values())),'portraits',summary,flush=True)
if __name__=='__main__':publish('--partial' in sys.argv)
