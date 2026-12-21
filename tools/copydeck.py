"""Build a compact Chinese editing deck. Nothing here reads binary assets, preferences or saves."""
import json
import re
import sys
from pathlib import Path
from collections import defaultdict, Counter

BASE=Path(__file__).resolve().parents[1]
HAN=re.compile(r"[\u3400-\u9fff]")
QUOTED=re.compile(r'"((?:[^"\\]|\\.)*)"')
TOKEN=re.compile(r"%(?:[-+.#0-9]*[sdfxX]|%)")
BOOKS=["生产与规则","营建与民生","任务与引导","地区科研公议","来信与选项","来信回话与镇志","正文与旅途","配音字幕","界面短词"]
def chapter(rel,body):
    k=rel.stem
    if k in ("speech","captions"):return 7
    if k in ("goals","objectives"):return 2
    if k in ("production","receipts","wording","accounts"):return 0
    if k in ("studies","research"):return 3
    if k in ("population","worksites","roads"):return 1
    if k=="dispatches":return 4
    if k in ("replies","station_notes","story"):return 5
    if k in ("prologue","voices","ballots","songs","encounters","chronicle","spoken","voice_cues","streets","water_visit"):return 6
    if len(body)<6 and "%" not in body and not re.search(r"[\d+\-]",body):return 8
    if k in ("offices","institutes","region","civic","acts","water_window","registry","valley_life","allotment"):return 3
    if k in ("tutorial","main","campaign","hud","lesson","survey","instruments","control","controls","crisis","reckoning","folio"):return 2
    if k in ("catalog","networks","connections","core","realtime","records","workforce","air","places"):return 0
    return 1

def visible(path):
    if path.name=="captions.json":
        for idx,subtitle in enumerate(json.loads(path.read_text("utf8")),1):
            yield subtitle[2],"PV"+str(idx)
        return
    if path.name=="speech.json":
        for idx,(code,record) in enumerate(json.loads(path.read_text("utf8")).items()):
            yield record["text"],code
        return
    seq=0
    for line,txt in enumerate(path.read_text("utf8").splitlines(),1):
        if txt.strip().startswith("#"): continue
        for m in QUOTED.finditer(txt):
            value=m[1]
            if not HAN.search(value) or value.startswith(("res://","user://")):continue
            seq+=1
            yield value,str(line)

def build(destination,src=None):
    root=Path(src) if src else BASE
    keys={}
    ledger=defaultdict(list)
    files=sorted([*(root/"data").glob("*.gd"),*(root/"persistence").glob("*.gd"),*(root/"sim").glob("*.gd"),*(root/"ui").glob("*.gd"),*(root/"world").rglob("*.gd"),root/"main.gd",root/"data"/"speech.json",root/"assets"/"prologue"/"captions.json"])
    for path in files:
        if not path.is_file():continue
        rel=path.relative_to(root)
        for text,ref in visible(path):
            if text not in keys:
                key=f"{len(keys)+1:04d}"
                keys[text]=dict(id=key,original=text,section=chapter(rel,text),places=[])
            keys[text]["places"].append(rel.as_posix()+"@"+ref)
    for info in keys.values():
        source=info["places"][0].split("/")[-1].split("@")[0].split(".")[0]
        ledger[info["section"]].append(info["id"]+"\t"+source+"\t"+info["original"].replace("\t"," ").replace("\n","\\n"))
    destination=Path(destination)
    destination.mkdir(parents=True,exist_ok=True)
    total=0
    for id,values in sorted(ledger.items()):
        document="\n".join(values)+"\n"
        (destination/f"{id+1:02d}-{BOOKS[id]}.tsv").write_text(document,encoding="utf-8")
        print(BOOKS[id],len(values),len(document.encode("utf8")))
        total+=len(document.encode("utf8"))
    print("unique",len(keys),"bytes",total)
    (destination.parent/(destination.name+"-locations.json")).write_text(json.dumps(list(keys.values()),ensure_ascii=False,indent=1),encoding="utf8")
if __name__=="__main__":
    build(sys.argv[1],sys.argv[2] if len(sys.argv)>2 else None)
