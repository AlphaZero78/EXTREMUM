"""Package the district playthrough. Both picture and mix come from the
same capture, the index and optional English subtitles from its action log.
"""
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path
from textwrap import wrap

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools'))
from opening_film import DEFAULT_ENCODER, optional_subtitle, timestamp
from verify_session import verify

PROOF = ROOT / 'evidence/验收/0.15'
MOVIE = ROOT / 'evidence/极点-从东岸到地下城.mp4'


def publish(folder):
    folder = Path(folder).resolve()
    assert folder.parent == ROOT / '.work' and folder.name.startswith('record-')
    log = (folder / 'record.txt').read_text('utf-8-sig')
    if ((folder / 'record.err').stat().st_size or "1920×1080 @ 30 FPS" not in log or
            '征服胜利' not in log or 'FINISH ' not in log):
        raise RuntimeError('Review capture before publishing')
    total = int(re.search(r'LIVE .*? (\d+) frames, status \[\]', log)[1])
    duration = round(total * 1000 / 30)
    clips = json.loads((ROOT / 'data/speech.json').read_text('utf-8-sig'))
    earlier = json.loads((ROOT / 'data/arrival.json').read_text('utf-8-sig'))
    takes = json.loads((ROOT / 'evidence/验收/0.14/记录/spoken.json').read_text('utf-8-sig'))
    meta = [';FFMETADATA1', 'title=极点', 'comment=实机选段  从东岸到地下城']
    chapters = []
    points = []
    scene = []
    voices = []
    for row in log.splitlines():
        if row.startswith('CHAPTER '):
            _, stamp, title, moment = row.split(maxsplit=3)
            points.append((round(int(stamp)*1000/30),title,moment))
        elif row.startswith('VO '):
            _, stamp, _, code = row.split()
            text, secs = ((clips[code]['en'], clips[code]['duration']) if code in clips else
                          (earlier[code][1], takes[code]['seconds']))
            voices.append((round(int(stamp)*1000/30), round(secs*1000), text, code))
        elif row.startswith('SHOT '):
            name = row.split()[-1]
            if not re.fullmatch(r'[a-z0-9-]+',name):
                raise ValueError(name)
            scene.append((name,int(row.split()[1])))
    assert len(points) == 7 and len(voices) >= 9 and len(scene) >= 30
    for index, (a, title, moment) in enumerate(points):
        b = points[index+1][0] if index+1 < len(points) else duration
        chapters.append(dict(start=a/1000, end=b/1000, title=title, moment=moment))
        meta += ['[CHAPTER]', 'TIMEBASE=1/1000', 'START='+str(a), 'END='+str(b), 'title='+title]
    subs = []
    for i, (a, span, dialogue, code) in enumerate(voices):
        b = voices[i+1][0] if i+1 < len(voices) else duration
        if b - a + 110 < span:
            raise RuntimeError('Truncated '+code)
        end = min(a+span+296, b-55)
        subs += [str(i+1), timestamp(a)+' --> '+timestamp(end), '\n'.join(wrap(dialogue,58,break_long_words=False)), '']
    info = folder/'markers.ffmeta'
    srt = folder/'english.srt'
    info.write_text('\n'.join(meta)+'\n',encoding='utf8')
    srt.write_text('\n'.join(subs)+'\n',encoding='utf8')
    subprocess.run([str(DEFAULT_ENCODER), '-v','error','-nostdin','-y','-i',str(folder/'city.mp4'),'-f','ffmetadata','-i',str(info),'-i',str(srt),
                    '-map','0:v:0','-map','0:a:0','-map','2:s:0','-map_metadata','1','-map_chapters','1','-c:v','copy','-c:a','copy','-c:s','mov_text',
                    '-metadata:s:s:0','language=eng','-disposition:s:0','0','-movie_timescale','1000','-movflags','+faststart',str(MOVIE)],check=True)
    optional_subtitle(MOVIE)
    docs = PROOF/'记录'
    gallery = PROOF/'实机录像'
    docs.mkdir(parents=True,exist_ok=True)
    gallery.mkdir(parents=True,exist_ok=True)
    for name, _ in scene:
        shutil.copy2(ROOT/'.work/field15/film'/(name+'.png'),gallery/(name+'.png'))
    result = dict(seconds=duration/1000,frames=total,chapters=chapters,shots=scene,english=len(voices),bytes=MOVIE.stat().st_size)
    (docs/'movie.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    shutil.copy2(folder/'record.txt',docs/'movie.txt')
    print('Chapters', [(i['title'],i['start']) for i in chapters])
    print('Size', result['bytes'])
    verify(MOVIE,folder/'record.txt',docs/'movie-audio.json',DEFAULT_ENCODER)


if __name__ == '__main__':
    publish(sys.argv[1])
