"""Attach chapter markers and an optional English subtitle track to a recorded run.
The in-game Chinese captions are part of the real-time image. These markers
and the second caption language are timed exclusively by the input log.
"""
from pathlib import Path
from textwrap import wrap
from argparse import ArgumentParser
import json
import re
import subprocess
import shutil

ROOT=Path(__file__).resolve().parents[1]
DEFAULT_ENCODER=ROOT/".work/venv/Lib/site-packages/imageio_ffmpeg/binaries/ffmpeg-win-x86_64-v9.0.2.exe"
POINTS=[
    ("start","末班车开走了"),
    ("hint:pick:well","框选东井和红棚车"),
    ("hint:pick:coal","人手和优先级"),
    ("goods:timber","查收支，选房址"),
    ("pipes","接通暖气"),
    ("roads","铺木板路"),
    ("dusk","入夜换班"),
    ("layer:wind","风场和气温"),
    ("morning","第一夜的晨报"),
    ("after_mill","修复机修厂"),
    ("parts","第一箱零件"),
]

def timestamp(ms):
    return f'{ms//3600000:02}:{ms//60000%60:02}:{ms//1000%60:02},{ms%1000:03}'

def children(file,start,end):
    while start+8<=end:
        file.seek(start)
        length=int.from_bytes(file.read(4),'big')
        box=file.read(4)
        if length<8 or start+length>end:
            raise ValueError("Invalid atom size in movie")
        yield box,start+8,start+length
        start+=length

def optional_subtitle(path):
    # The MOV muxer enables the first subtitle even when disposition = 0.
    # Clear just the enabled bit of the sbtl track header, preserving all
    # audio, picture and chapter atoms. Never patch an arbitrary source.
    with path.open("r+b") as f:
        table={k:(a,b) for k,a,b in children(f,0,path.stat().st_size)}
        heads=[]
        for kind,a,b in children(f,*table[b'moov']):
            if kind!=b'trak':continue
            track={k:(c,d) for k,c,d in children(f,a,b)}
            media={k:(c,d) for k,c,d in children(f,*track[b'mdia'])}
            f.seek(media[b'hdlr'][0]+8)
            if f.read(4)==b'sbtl':heads.append(track[b'tkhd'][0])
        if len(heads)!=1:raise ValueError("Expected one subtitle track")
        f.seek(heads[0]+3)
        flags=f.read(1)[0]
        f.seek(heads[0]+3)
        f.write(bytes([flags & ~1]))

def make(folder,ffmpeg):
    log=(folder/'record.txt').read_text(encoding='utf-8-sig')
    assert not (folder/'record.err').stat().st_size, 'Review render errors'
    assert '1920×1080 @ 30 FPS' in log
    length=int(re.search(r'LIVE .*? (\d+) frames, status \[\]',log).group(1))
    duration=round(length*1000/30)
    actions={'start':0}
    lines=json.loads((ROOT/'data/arrival.json').read_text(encoding='utf8'))
    timing=json.loads((ROOT/'evidence/验收/0.14/记录/spoken.json').read_text(encoding='utf8'))
    voices=[]
    for row in log.splitlines():
        if not row.startswith(('INPUT ','VO ')):continue
        kind,frame,time,action=row.split()
        now=round(int(frame)*1000/30)
        actions.setdefault(action,now)
        if kind=='VO':voices.append((now,action))
    metadata=[';FFMETADATA1','title=极点','artist=EXTREMUM','comment=回风镇开局实机录像']
    chapters=[]
    for index,(key,title) in enumerate(POINTS):
        start=actions[key]
        end=actions[POINTS[index+1][0]] if index+1<len(POINTS) else duration
        assert start<end
        metadata.extend(('[CHAPTER]','TIMEBASE=1/1000',f'START={start}',f'END={end}',f'title={title}'))
        chapters.append([timestamp(start),title])
    subtitles=[]
    for i,(start,tag) in enumerate(voices):
        end=min(duration, voices[i+1][0]-90 if i+1<len(voices) else duration, start+round(timing[tag]["seconds"]*1000))
        subtitles.extend((str(i+1),timestamp(start)+' --> '+timestamp(end),'\n'.join(wrap(lines[tag][1],58,break_long_words=False)),''))
    info=folder/'markers.ffmeta'
    srt=folder/'english.srt'
    info.write_text('\n'.join(metadata)+'\n',encoding='utf8')
    srt.write_text('\n'.join(subtitles)+'\n',encoding='utf8')
    dest=ROOT/'evidence/极点-风雪里的回风镇.mp4'
    subprocess.run([str(ffmpeg),'-v','error','-nostdin','-y','-i',str(folder/'city.mp4'),'-f','ffmetadata','-i',str(info),'-i',str(srt),'-map','0:v:0','-map','0:a:0','-map','2:s:0','-map_metadata','1','-map_chapters','1','-c:v','copy','-c:a','copy','-c:s','mov_text','-metadata:s:s:0','language=eng','-disposition:s:0','0','-movie_timescale','1000','-movflags','+faststart',str(dest)],check=True)
    optional_subtitle(dest)
    proof=ROOT/'evidence/验收/0.14'
    shutil.copy2(folder/'record.txt',proof/'记录/movie.txt')
    shots=ROOT/'.work/field14/movie'
    for name in re.findall(r'VIEW \d+ .*? ([0-9]+-[a-z]+)\s*$',log,flags=re.M):shutil.copy2(shots/(name+'.png'),proof/'实机片段'/(name+'.png'))
    summary=dict(seconds=round(duration/1000,3),voice_cues=len(voices),chapters=chapters,size=dest.stat().st_size)
    (proof/'记录/movie.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    # The file viewer works offline, so chapter times are inlined in it.
    viewer=ROOT/'evidence/回风镇.html'
    if viewer.is_file():
        page=viewer.read_text(encoding='utf8')
        start=page.index('/* OPENING */')+len('/* OPENING */')
        stop=page.index('/* END */', start)
        playlist=[[actions[key]/1000,title] for key,title in POINTS]
        viewer.write_text(page[:start]+json.dumps(playlist,ensure_ascii=False)+page[stop:],encoding='utf8')
    print(json.dumps(summary,ensure_ascii=False))

if __name__=='__main__':
    p=ArgumentParser()
    p.add_argument('folder',type=Path)
    p.add_argument('--ffmpeg',type=Path,default=DEFAULT_ENCODER)
    options=p.parse_args()
    make(options.folder,options.ffmpeg)
