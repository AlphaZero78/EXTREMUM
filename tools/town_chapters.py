"""Turn the recorded UI actions into chapter times and an offline Chinese player guide."""
from pathlib import Path
import argparse
import json
import re

ROOT=Path(__file__).resolve().parents[1]
MEDIA=ROOT/'evidence'
VERSION='0.12'
FOLDER=MEDIA/'验收'/VERSION
MOVIE='EXTREMUM-从第一车煤到一千个名额.mp4'
R='交付版/'
P='试玩/'
ROWS=[
('start',0,0,'上任','第三夜，给北站留盏灯',R+'town_water.png','钟远航在等你回话。司机只认得北站的灯。答应他留灯，才有机会让那趟煤车停下来。','发电机修好后只能供两路电。保住水泵，机床可以先停一晚。','先看当下的目标'),
('plan:fold',0,10,'派工','让镇上有水喝',R+'town_workers.png','点开左侧小任务，选「去河东泵房」。全镇每小时喝掉 200 份水，30 名运水工只能打出 150 份。','调来的 10 人一离开煤场，那边就少了人。到岗后，泵房每小时才多出 50 份水。','看看还有多久到岗'),
('objective',0,12,'供电','机床和站灯，哪路先用',P+'v12_electric.png','到旧变电房检修发电机。工程队到场后，要干一整天。机组修好时，水泵和机床先用上电。','第三夜把机床断开，接通北站灯。灯要亮到夏 4 日清晨 6 点，司机才能卸货。','看变电房的开关'),
('page:crew',0,5,'煤仓','第一车煤究竟送来多少',R+'town_coal.png','第三夜点顶栏的煤炭。煤场采了 6 份，北站能卸下 220 份。锅炉要烧掉 6 份，发电还要用 1 份。','原有 324 份，合计入库 226 份，支出 7 份。这一班预计剩 543 份。交班后可以点「上一班」对账。','逐笔看这班的煤'),
('page:tech',0,8,'科研','想建温室，为什么先研究粮仓',R+'town_study.png','按 T，选「余热温室」，点「排入研究计划」。试验所会先补上还不会的技术，第一项是「粮仓与留种」。','下方看整条计划，右侧看眼下正在做的事。研究完成还要留一支工程队和材料试制。','对照课题和总进度'),
('stock:food',0,8,'调度','一车粮进了谁的仓',R+'town_dispatch.png','第一批合同粮在夏 6 日清晨 6 点交货。点口粮，先看什么时候入库，再看三条街分别领了多少。','机修厂缺零件时，可以把做零件的工时调到 70%。先看下一件什么时候做好，再判断能否赶上开工。','看四项生产调节'),
('tab:8',0,7,'配水','温室和工厂，谁先用水',R+'town_allocation.png','饮用水先送到三条街。余下的水不足时，可以优先浇灌温室，或先给机修分厂冷却机器。','融雪会占用锅炉的煤。默认从第一年夏 15 日起，取来的水不够、存水也不足一天才会化雪。','看实际供水与需要量'),
('letter_home',0,5,'来信','窗台上能种葱的屋子',R+'town_districts.png','老镇长的房子有单独的暖管。司炉工一家挤在值班室，林梅母女的床沿却湿了半截。户籍员带来一张空白房证。','故事里能听见他们的顾虑。回到经营时，按 N 就能按街区看人口、在岗人数和水、粮、暖气。','回到三条街'),
('stock:food',1,12,'夏粮','等来第一茬夏粮',R+'town_harvest.png','第一年夏 15 日早上 6 点开收。第一年农站每 10 人每半天能收 725 份夏粮。40 人在岗就是 2,900 份。','按开局的口粮标准，镇里每半天领走 2,400 份。冬天农站转去地窖采蘑菇，每组人每半天只有 225 份。','对照一年的四季收成'),
('page:crew',1,9,'建设','新厂开了，原来的工人去哪儿',R+'town_mine.png','按 R 点「逐栋派人」，再按 B 选联合煤场。这个班表下，新矿开工时从西口煤场调 10 人，原处会剩 20 人。','同样 10 人，转到新矿平时每半天能多采 3 份煤。另外能多存 800 份煤，新矿层里有 12,300 份。','看人手、增产和储量'),
('building:farm',0,8,'选址','温室还有多久能开工',R+'town_build.png','在建设页选温室。这里能看到试验所正做哪项研究，还缺哪些材料。按录制时的安排，温室完工后要从农站调 10 人。','温室有了人，原来的田里就会少一组人。等温室开收以后，再比较两处一共送来多少粮。','看建设页里的研究进度'),
('page:goals',0,10,'路线','回风镇还有几条路',R+'town_goals.png','按 G 选一条路线，把最想跟进的事放在地图上。缺技术就去找导师，缺委托就找地表聚落谈。','地表建城、联合安置和接管地区可以一起推进。它们会用到同一批工人、物资和车次。','展开外交目标'),
('excerpt:summit',0,25,'第五年','一千个名额，该怎么分',P+'chapterinspect_meeting.png','这里进入第五年战役选段。每一格是一个名额。先看本镇与邻镇各自分到多少，再按需要调整。','签字以后还要等居民确认，安排上车、交接工作，再等地下城发来回执。','看分配和最低承诺'),
('register',0,7,'落选者','“我的名字呢？”',P+'chapterinspect_cases.png','去「全镇人口」看申诉。工龄写错和名额确实不够，是两种不同的事情。可以分批复核，也可以先给落选居民发补助。','下一趟列车还没开。打开「北站安置」，先核对本趟能送走多少人，还有哪些岗位要补。','看这次的申诉和用料'),
('page:tech',1,6,'回到镇上','再看一眼回风镇',P+'chapterinspect_map.png','几年过去，镇里有了更多的厂房和工人。每处要留几个人，热从哪儿来，到了冬天还收多少粮，都得重新算。','想从这里继续，可以走标题页的「战役选段」。想看第一车煤能改变多少事，就从头接过提灯。','看第五年的全镇地图')
]

SHOTS=['看站务长的信','看泵房这一步','看变电房的开关','逐笔看这班的煤','看试验所的进度','看机修厂的工时','看各处领到的水','看看那张空白房证','看农站的收成','看人手、增产和储量','看温室还缺什么','看各镇的信任','看分配和最低承诺','看申诉和补助','看第五年的回风镇']

def chapters(log):
    trace=log.read_text('utf-8-sig')
    live=re.search(r'LIVE .*? (\d+) frames, status \[\]',trace)
    if not live:raise ValueError('No successful recording')
    frames=int(live[1])
    marks={'start':[0]}
    for line in trace.splitlines():
        args=line.split()
        if len(args)<4 or args[0] not in ['ACTION','VOICE']:continue
        marks.setdefault(args[3] if args[0]=='ACTION' else args[2],[]).append(int(args[1]))
    output=[]
    tags=[';FFMETADATA1','title=极点　从第一车煤到一千个名额']
    for code,num,pad,section,title,shot,lead,reading,button in ROWS:
        pos=marks[code][num]-pad
        assert pos>=0 and (not output or pos>output[-1]['frame']) and (FOLDER/shot).is_file(),(code,shot)
        number=len(output)
        picture='录像帧/%02d.png'%(number+1)
        captured=(FOLDER/picture).is_file()
        content='验收/'+VERSION+'/'
        output.append(dict(frame=pos,section=section,title=title,shot=content+(picture if captured else shot),lead=lead,reading=reading,button=SHOTS[number] if captured else button))
    for idx,item in enumerate(output):
        end=output[idx+1]['frame'] if idx+1<len(output) else frames
        tags.extend(['[CHAPTER]','TIMEBASE=1/30','START='+str(item['frame']),'END='+str(end),'title='+item['title']])
    return frames,output,'\n'.join(tags)+'\n'

def main():
    cmd=argparse.ArgumentParser(description=__doc__)
    cmd.add_argument('log',type=Path)
    opt=cmd.parse_args()
    frames,entries,meta=chapters(opt.log)
    book=(ROOT/'tools/town_guide.html').read_text('utf8')
    html=book.replace('@CHAPTERS@',json.dumps(entries,ensure_ascii=False,separators=(',',':')).replace('<','\\u003c'))
    html=html.replace('@TITLE@',MOVIE).replace('@STEPS@',str(len(entries))).replace('@TIME@','%d 分 %02d 秒'%divmod(round(frames/30),60))
    (MEDIA/'回风镇实机导览.html').write_text(html,encoding='utf8')
    (FOLDER/'录像章节.txt').write_text(meta,encoding='utf8')
    (FOLDER/'录制动作.txt').write_text('\n'.join(x for x in opt.log.read_text('utf8').splitlines() if x.startswith(('LIVE ','VOICE ','ACTION ')))+'\n',encoding='utf8')
    print(len(entries),'chapters',frames,'frames',round(frames/30,2),'seconds')
    for row in entries:print('%3ds'%round(row['frame']/30),row['title'])

if __name__=='__main__':main()
