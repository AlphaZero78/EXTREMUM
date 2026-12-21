"""Cast and assemble the performance sheets. IDs are save-independent."""
import argparse,sys,json,re,collections
from pathlib import Path
from perform import CACHE,ROOT,cast_seed
import write_neighbours,write_letters,write_replies,proclamations
# Named voices are kept across proclamations, event cards, signed answers and
# returns to a household. Background residents can share a voice actor.
FEATURED={
    "钟远航":"dean","白河站长":"driver","葛进":"storage","杜平":"registrar","林岚":"tin",
    "蒋芷":"matron","马卫东":"line","楚新林":"porter","田端":"foundry","孟少琴":"teacher",
    "费宁":"doctor","郝青松":"driver","许秋":"seventh","北山代表":"miller",
    "公议厅书记员":"speaker","公议厅记录员":"secretary","听证主持人":"speaker",
    "接待处播音员":"hub","气象站播音员":"wire","北站播音员":"union","末班车司机":"line",
    "考察队报务员":"engineer","旧大学考察队":"engineer","泵房老师傅":"senior","桥头老钳工":"senior",
    "准备留镇的老人":"senior","抱着铺盖的住户":"mother","站棚下的母亲":"steam",
    "迁居窗口":"accounts","北站复核员":"accounts","北站检票员":"wire","西口街代表":"matron",
    "南坡教员":"teacher","分院导师":"foundry","邵璧":"foundry","李珺":"accounts",
    "方映雪":"steam","江海川":"steel","徐行舟":"doctor","邹文嘉":"supper",
    "机修学徒":"patch","缝纫工":"loom","报务员":"junior","诊所护工":"patch",
    "值班电工":"steel","司炉工":"guard","技校教师":"teacher","供热巡线员":"driver",
    "泵站值班员":"boiler","列车司机":"storage","磨床工":"steam","街道登记员":"matron",
    "粮库保管员":"dean","守桥工":"senior","伙房师傅":"foundry","邮递员":"post",
    "架子工":"engineer","材料员":"registrar","制图员":"student","洗衣工":"carriage",
    "运粮司机":"miller","工班记账员":"accounts","供热调度员":"wire","育苗员":"mother",
}
CAST={**write_letters.CAST,**write_replies.CAST,**proclamations.CAST}
PITCH={
    'tin':1.017,'headmistress':.981,'teacher':.962,'senior':.951,'book':1.008,
    'dean':.944,'storage':.992,'matron':.935,'seventh':.99,'porter':.938,
    'driver':.976,'boiler':.969,'patch':1.03,'spanner':.957,'gate':.954,
    'yard':.965,'square':.954,'quay':.974,'loom':.971,'line':.992,'engineer':1.009,
    'union':.958,'hub':.98,'accounts':1.012,'wire':.98,'foundry':1.018,
    'miller':.961,'doctor':.967,'steam':.991,'speaker':.986,'governor':.966,
}
def casting(r):
    role=r['role']
    if r.get("ref"):return r['ref']
    if role in FEATURED:return FEATURED[role]
    label=CAST[role]
    age=int(label[1:])
    if label[0]=='F':
        pool=('book','student') if age<=19 else ('post','student','carriage','loom') if age<=29 else ('seventh','wire','accounts','foundry','medic','mother','supper','steam') if age<=43 else ('miller','matron','steam','teacher','supper')
    else:
        pool=('patch','junior') if age<=23 else ('engineer','line','guard','porter','registrar','secretary') if age<=39 else ('doctor','storage','steel','driver','boiler','dean') if age<=60 else ('senior','station')
    return pool[cast_seed(role)%len(pool)]

def channel(r):
    if r["id"].startswith("seat_"):return "public"
    if r.get('kind'):return r["kind"]
    if r['id'].startswith("field_") or any(k in r['role'] for k in ['报务','播音','转播台','话务','联络站','考察队']):return "wire"
    if r['id'].startswith("letter_"):return "letter"
    return "aside"

def actor_take(r,who):
    key=r['id']
    # Mix once, keep spelling in the optional English subtitle. These are
    # speech-only pronunciations of place names and household names.
    sub={
        'Huifeng':'Hway Feng','Ge Jin':'Guh Jin','Lin Mei':'Lin May','Qiu':'Chio',
        'Xiaolan':'Shao Lan','Xiakou':'Shia Ko','Huifeng’s':"Hway Feng's",
    }
    read=r['en']
    for a,b in sub.items():read=read.replace(a,b)
    out=dict(id=key,ref=who,en=r["en"],seed=cast_seed(key))
    if r.get('read'):read=r["read"]
    if read!=r["en"]:out['read']=read
    return out

def base_rows():
    notices=proclamations.rows()
    assignments={d["id"]:d for d in json.loads((CACHE/'jobs/decrees.json').read_text(encoding='utf8'))['lines']}
    out=[]
    for r in notices:
        if r['id'] in assignments:r['ref']=assignments[r['id']]['ref']
        out.append(r)
    out+=write_neighbours.rows()+write_letters.rows()+write_replies.rows()
    # A mentor who stayed behind is allowed to speak in their own voice.
    # Only named replacements with different timbres need their own take.
    for r in list(out):
        if r['id']=='letter_mentor' or r['id'].startswith("reply_mentor_"):
            for key,role in [('male','江海川'),('water','李珺'),('relief','方映雪'),('man','徐行舟'),('sub','邹文嘉')]:
                out.append(dict(r,role=role,id=r['id']+'_'+key,alias=r['id']))
    return out

def process(items):
    for r in items:
        role=r['role']
        r['ref']=casting(r)
        r['kind']=channel(r)
        r['take']=actor_take(r,r['ref'])
        # Distinct recorded parts for each person, unchanging through a line.
        r['tempo']=PITCH.get(r['ref'],1.)
        if r['kind']=='square':r['pan']=(-.116 if r['ref'] in ('yard','square') else .089)
        elif r['kind']=='aside':r['pan']=(1. if cast_seed(role)%2 else -1.)*.117
        elif r["kind"] in ("car","close","counter"):r['pan']=.036
        else:r['pan']=.0
        r.setdefault("priority",58 if r['kind']=='wire' else 62)
        if r['id']=='near_saloon_0_a':r['source']='carriage'
        if r['id']=='near_boiler_0_a':r['source']='boiler'
        if r['id']=='response_l01_1':r['source']='loom'
        assert re.fullmatch('[a-z0-9_]+',r['id']) and r["text"] and r["en"]
    assert len(items)==len({r["id"] for r in items})
    return items

def queue(batch,name,folder='takes',mode='Base'):
    (CACHE/'jobs').mkdir(parents=True,exist_ok=True)
    path=CACHE/'jobs'/(name+'.json')
    path.write_text(json.dumps(dict(folder=folder,mode=mode,lines=batch),indent=1,ensure_ascii=False),encoding="utf8")
    print(path.name,len(batch))

def setup():
    data=process(base_rows())
    lines=[r["take"] for r in data if r["kind"]!='square' and not r.get('source')]
    priorities=['water_stamp','near_north_0_a','letter_arrival','reply_arrival_0','response_l04_0','near_school_1_a','near_saloon_1_a','water_beds',
                'near_pump_0_manual','letter_closure','letter_home','reply_home_1','vote_lost','reply_invite_0','field_radio_0','near_house_0_a']
    lines.sort(key=lambda x:(priorities.index(x['id']) if x["id"] in priorities else 100))
    for d in lines:
        assert (CACHE/'design'/(d['ref']+'.wav')).exists(),d
    queue(lines,'neighbours')
    print('Roles, performances, timbres',len({r['role'] for r in data}),len(data),len({r['ref'] for r in data}))
    print('Longest',max((len(d['en'].split()),d['id']) for d in lines))
if __name__=='__main__':setup()
