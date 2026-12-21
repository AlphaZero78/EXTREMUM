"""Index the offline player page from the latest desktop and policy runs.
Do not edit game data, render pixels, read player save folders or start a server.
"""
from pathlib import Path
import os
import json
import shutil
import re

ROOT=Path(__file__).resolve().parents[2]
PROOF=ROOT/'evidence/验收/0.15'
DOCS=PROOF/'记录'
FIELD=ROOT/'.work/field15'
LOG=ROOT/'.work/logs'
CAPTURES=Path(os.environ['APPDATA'])/'EXTREMUM/test/opening15/1920'
CASES=[
    ('governing','seventh','接管第七城','从北站接下钥匙，探明二十处地点，停收后接管第七城。原住民有 520 人，全都要继续供养。'),
    ('upland','towns','两个地表聚落','从公告前夕分开，先后取得南坡和灰岭的管辖权。两地有 340 位原住民。'),
    ('cross','turn','从签约到接管','先送 55 位回风镇居民、25 位盟镇居民落户，后来接管第七城。入城的人继续生活在那里，原协议没有再计为外交成绩。'),
    ('joint','promise','先修厂，再谈判','这局先修机修厂。后来取得南坡和灰岭的委托。八十个空位，回风镇分到 55 个，南坡 13 个，灰岭 12 个。'),
    ('delegated','allies','同一镇，不同决定','从进军路线的公告前存档出发，改走合作安置。全程没有完成第六阶段技术。'),
    ('geothermal','geothermal','地表热岩井','从新局开始，找来三类导师。末七夜用热岩井供热，接班一直延续到最后一晚。'),
    ('storage','opentheway','把夏天运回来','换热储库在暖季接收热量。降温后，运夏线支撑了最后七夜。'),
    ('double','together','两项一起完成','既做地表工程，也分配地下席位。两边共用人员和车次，结局分别计入两项成绩。'),
    ('survived','quiet','留在北站的人','镇子熬过了风雪。最后一个月的供养够了，三项长期目标都没达成。')
]

def collect():
    DOCS.mkdir(exist_ok=True,parents=True)
    folders={
        '桌面版':(CAPTURES,'*'),
        '开局':(FIELD/'pictures','00a-keeper 01-water 02-return 03-house 04-frames 06-pipe 07-heat 08-road 09-dusk 10-wind 11-temperature 12-night 13-morning 14-ruin 15-repairs 16-restart 17-all 18-team 19-bridge 19b-platform 21-reload 22-town'),
        '复访':(FIELD/'ferry','24a-coal 25-west 26-telegram 27-cargo'),
        '地区档案':(FIELD/'regime','19-town 20-close 21-all 21-traffic 23-foreign 24b-works 26-letter 27-name 28-admit 29-terms 30-post 30-rule 30-claim 31-pact 32-receipts 35-verdict 36-winters 37-counts 38-home'),
        '选段':(FIELD/'showcase','03-folio 04-signed 05-lamps 06-supply blizzard council frontier lamps radio routes')
    }
    for name,(path,ids) in folders.items():
        folder=PROOF/name
        folder.mkdir(parents=True,exist_ok=True)
        for src in path.glob('*.png') if ids=='*' else [path/(n+'.png') for n in ids.split()]:
            shutil.copy2(src,folder/src.name)
    for key in 'import.err export.err export-winter.err package.log winterproof.log first.txt firsthandhome.txt throughferry.txt councils.txt counsupply.txt visits.txt beyond2.txt shelf.txt shelf.err exit_clean.txt exit_clean.err sampler.txt gatelight.txt distribution.json'.split():
        shutil.copy2(LOG/('15-'+key),DOCS/key)
    for report in ['package','winterproof','first','throughferry','visits','counsupply','beyond2','gatelight','sampler']:
        if (LOG/('15-'+report+'.err')).stat().st_size:raise RuntimeError(report)
    summary=[]
    for directory,log,title,blurb in CASES:
        source=FIELD/'long'/directory
        trace=json.loads((source/'readings.json').read_text('utf8'))
        result=trace['verdict']
        note=(LOG/('15-'+log+'.txt')).read_text('utf8')
        if trace['issues'] or 'errors []' not in note or (LOG/('15-'+log+'.err')).stat().st_size:raise RuntimeError(directory)
        assert trace['turns']==14600 and result['duration']==60 and len(trace['years'])==20 and len(trace['terms'])==80
        assert len(trace['orders'])>60
        if directory=='delegated':assert not any(t.endswith('6') for t in trace['projects'])
        landed=sum(e[5] for e in trace['trains'] if e[2] not in ['early'] and e[3]=='home')
        first=sum(e[5] for e in trace['trains'] if e[2]=='early')
        seconds=float(re.search('elapsed seconds (.+?) errors',note)[1])
        article=dict(key=directory,title=title,blurb=blurb,where='新局' if directory in ['governing','geothermal','joint'] else '公告前夕',
                     result='、'.join(result['wins']) or '未达成胜利',duty=result['u'],served=result['g'],local=trace['population'],
                     years=trace['years'],projects=len(trace['projects']),early=first,landed=landed,injured=trace['losses'],
                     annex=result['annex'],area=result['held'],supply=result['surface'],seconds=seconds)
        summary.append(article)
        output=PROOF/'战役'/directory
        output.mkdir(parents=True,exist_ok=True)
        shutil.copy2(source/'readings.json',output/'readings.json')
        shutil.copy2(LOG/('15-'+log+'.txt'),output/'run.txt')
    (DOCS/'outcomes.json').write_text(json.dumps(summary,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
    for row in summary:print(*(row[k] for k in ['key','result','served','duty','local','early','landed','annex','projects','injured','seconds']))
    web=ROOT/'evidence/地区图.html'
    if web.is_file():
        text=web.read_text('utf8')
        first=text.index('/* CASES */')+len('/* CASES */')
        last=text.index('/* END CASES */',first)
        updated=text[:first]+json.dumps(summary,ensure_ascii=False, separators=(',',':'))+text[last:]
        web.write_text(updated,encoding='utf8')

if __name__=='__main__':collect()
