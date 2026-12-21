"""Rebuild a single portable copy-review edition using only the game's current text."""
from pathlib import Path
import csv, io, json, re, zipfile
import copydeck
import hashlib

ROOT = Path(__file__).resolve().parents[1]
VERSION = re.search(r'config/version="(\d+\.\d+)\.', (ROOT/'project.godot').read_text('utf-8')).group(1)
DIR = ROOT/'.work'/('word-book-'+VERSION)
DEST = ROOT/'build'
NAME = '极点-'+VERSION+'-文案册'
SECTIONS = copydeck.BOOKS
# All reading is local. No recordings, user saves, addresses or account data.
def archive(overview, summary):
    data = json.loads((DIR/'text-locations.json').read_text('utf8'))
    files = {}
    guide=ROOT/'tools'/'copy_brief.md'
    if guide.is_file():files['综合润色任务.md']=guide.read_bytes()
    matches={}
    proof=ROOT/'evidence'/'验收'/VERSION/'文案对照.tsv'
    if proof.is_file():
        for src,previous,current in list(csv.reader(io.StringIO(proof.read_text("utf-8-sig")),delimiter="\t"))[1:]:
            matches.setdefault(current,[]).append((src,previous))
        files['新旧文案对照.tsv']=proof.read_bytes()
    view = []
    counts = [0] * len(SECTIONS)
    for section in range(len(SECTIONS)):
        content = io.StringIO()
        text = csv.writer(content,delimiter='\t',lineterminator='\r\n')
        text.writerow(['编号','现行文案','来源','改稿','复核意见'])
        for row in data:
            if row['section']!=section:continue
            context = '、'.join(row['places'])
            label = row['original']
            text.writerow([row['id'],label,context,'',''])
            older=list(dict.fromkeys(previous for source,previous in matches.get(label,[]) if any(k.startswith(source+"@") for k in row['places'])))
            view.append([row['id'],section,label,context,older])
            counts[section]+=1
        files['审校表/%02d-%s.tsv' % (section+1,SECTIONS[section])] = content.getvalue().encode('utf-8-sig')
    pack = json.dumps([SECTIONS,view],ensure_ascii=False,separators=(',',':')).replace('<','\\u003c').replace('>','\\u003e').replace('&','\\u0026')
    page = overview.replace('{INDEX}',pack).replace('{VERSION}',VERSION)
    files[NAME+'.html'] = page.encode('utf-8')
    files['审校说明.txt'] = summary.encode('utf-8-sig')
    (DEST/(NAME+'.html')).write_bytes(files[NAME+'.html'])
    archive_name=DEST/(NAME+'.zip')
    with zipfile.ZipFile(archive_name,mode='w',compression=zipfile.ZIP_DEFLATED,compresslevel=7) as output:
        for name,value in files.items():output.writestr('极点 文案册/'+name,value)
    stats={'version':VERSION,'previous':sum(bool(line[4]) for line in view),'entries':len(view),'sections':dict(zip(SECTIONS,counts)),'placements':sum(len(row['places']) for row in data),'sha256':hashlib.sha256(archive_name.read_bytes()).hexdigest()}
    (DIR/'stats.json').write_text(json.dumps(stats,ensure_ascii=False,indent=2),encoding='utf8')
    print(json.dumps(stats,ensure_ascii=False))

NOTES="""《极点》中文文案审校

用浏览器打开压缩包里的 HTML 文件，可离线查找文字。要改稿，在“审校表”里选对应一卷，按编号填写末两列。
勾选“只看新旧对照”，可查看有逐条原稿记录的部分，也能从旧说法搜到新说法。新增页面和整段重写未必有逐句对照。\n同一段话如果用在多个地方，表中会列出全部位置。台词、按钮、数值模板、句子片段和固定名称分别保留。
原文里的 %d、%s、%.1f 是游戏填入数字或名称的位置。%% 表示一个百分号。改稿时保留顺序与数量。
来源一栏中，@ 后是脚本行号或音频编号。改动中文配音字幕时，请同时核对英文原声和人物当时的处境。

这轮审校按同一套要求处理九卷。保留回风镇、铁路、分布式热网、地下城和三条胜利路线。
每条经营提示要交代哪件事出了问题，影响多大，去哪里处理。数字要写清物资、单位、时间和去向。
事件里的人有自己的工作和牵挂。写出他们为什么来，答应他们要做什么，哪些结果现在还不能保证。
分开写现在、预计、已签、发车和收到回执。照顾人的选择不替玩家评判对错。
人口管理按街区、行业和人数汇总。故事可以保留当事人的名字、语气和经历。
核对可用按键、工程条件、费用、研究依赖、运行中的库存和菜单上的用词。所有表格只含游戏文字。
"""

HTML=r'''<!doctype html>
<html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>极点 · 回风镇文案册</title>
<style>
:root{color-scheme:dark;--gold:#ebbd87;--ink:#1b1d22;--line:#424349;--paper:#e5e6ea;--muted:#b5bbc4}
*{box-sizing:border-box}body{max-width:1120px;margin:auto;padding:2rem 30px 5rem;color:var(--paper);background:#14161b;
font:16px/1.82 "Source Han Sans SC","Microsoft YaHei",sans-serif}header{border-top:3px double #97785b;padding-top:24px}
h1{font:700 clamp(28px,4vw,46px)/1.15 "Source Han Serif SC","Songti SC",SimSun,serif;letter-spacing:.04em;color:#f7e7d3;margin:.32em 0 .48em}
small,.by{font-size:14px;color:var(--gold);letter-spacing:.14em}p{margin:.5em 0}nav{position:sticky;top:0;background:#14161b;padding:15px 0 11px;
border-bottom:1px solid var(--line);display:flex;gap:10px;flex-wrap:wrap;align-items:center}button,input,select{font:inherit;border-radius:4px;
border:1px solid #585960;min-height:44px;color:var(--paper);padding:6px 15px;background:#23262d}input[type=search]{flex:1;min-width:180px}input[type=checkbox]{min-height:0;accent-color:var(--gold)}
button:hover:not(:disabled),select:hover,input:focus{border-color:var(--gold)}button:enabled{cursor:pointer}button:disabled{opacity:.38}
aside,details{font-size:14px;color:var(--muted)}summary{cursor:pointer}summary:hover{color:var(--paper)}article{display:grid;grid-template-columns:178px auto;gap:25px;padding:20px 8px;border-bottom:1px solid var(--line)}
article .before{color:#b3b8c3;border-left:2px solid var(--line);margin:8px 0 12px;padding-left:14px;font-size:15px}article .context{font-size:13px;font-weight:500;color:var(--gold);margin-right:10px}article p{font-size:17px;white-space:pre-line;line-height:1.8;margin:0 0 .3em;overflow-wrap:anywhere}article details{overflow-wrap:anywhere}code{font-family:Consolas,monospace;color:#b9d7eb}footer{display:flex;align-items:center;justify-content:center;gap:1em;margin-top:25px}
#result{margin:4px 0 5px;font-size:15px;color:#b4ccdf}b{font-weight:400;letter-spacing:.01em;color:var(--muted)}label{color:var(--muted);font-size:14px}
@media(max-width:680px){body{padding:1rem}article{display:block}article small{display:inline-block;margin-bottom:7px}nav{gap:6px}select{max-width:140px}input,select,button{font-size:15px}}
</style>
<header><small>回风镇　/　市政档案　　　{VERSION}</small><h1>极点　文案册</h1>
<aside>在九卷里查找来信、回答、经营说明和字幕。带 <code>%d</code> 或 <code>%s</code> 的地方，游戏会填入当时的数字和名称。</aside></header>
<nav><input type="search" id="find" placeholder="试试搜「煤车」「温室」「试制」" aria-label="搜索文字"><select id="topic" aria-label="所在卷"><option value="">全部九卷</option></select>
<label><input type="checkbox" id="short">包括短词</label><label><input type="checkbox" id="pairs">只看新旧对照</label><button id="clean">重置</button></nav>
<p id="result" role="status"></p><main id="list"></main>
<footer><button id="prev">上一页</button><span id="where"></span><button id="next">下一页</button></footer>
<script type="application/json" id="contents">{INDEX}</script>
<script>
"use strict";
const get=id=>document.getElementById(id);
const [sections,rows]=JSON.parse(get('contents').textContent);
const size=45;
let pageIndex=0,filtered=[];
function element(tag,body){let item=document.createElement(tag);item.textContent=body;return item;}
sections.forEach((title,num)=>get('topic').add(new Option(String(num+1).padStart(2,'0')+'　'+title,num)));
function display(){
 const n=filtered.length,pages=Math.max(1,Math.ceil(n/size));
 get("where").textContent=(pageIndex+1)+" / "+pages;
 get("prev").disabled=pageIndex===0;get("next").disabled=pageIndex>=pages-1;
 get('result').textContent=n?'找到 '+n.toLocaleString('zh-CN')+' 条　·　显示第 '+(pageIndex*size+1)+' 至 '+Math.min(n,(pageIndex+1)*size)+' 条':'没有找到文字，换个词试试。';
 const listing=document.createDocumentFragment();
 for(const [num,cat,value,source,old] of filtered.slice(pageIndex*size,(pageIndex+1)*size)){
   let section=element('article',''),left=element('div',''),body=element('div','');
   left.append(element('small',sections[cat]),element('br',''),element('code',num));
   let info=element('details','');info.append(element('summary','查看来源'),element('code',source));
   const line=element('p',value.replaceAll('\\n','\n'));
   if(old.length){
     let note=element('p','');note.className='before';
     for(let was of old){let mark=element('span','0.11');mark.className='context';note.append(mark,was.replaceAll('\\n','\n'),element('br',''))}
     const key=element('span','0.12');key.className='context';line.prepend(key);body.append(note)
   }
   body.append(line,info);section.append(left,body);listing.append(section);
 }
 get('list').replaceChildren(listing);
}
function search(){
 let name=get('find').value.trim().toLowerCase(),cat=get('topic').value;
 const pairs=get("pairs").checked;
 filtered=rows.filter(([id,i,line,src,old])=>(!pairs||old.length)&&(!cat||i===+cat)&&(name||pairs||get('short').checked||line.length>=6)&&(!name||line.toLowerCase().includes(name)||id===name||src.toLowerCase().includes(name)||old.some(q=>q.toLowerCase().includes(name))));
 pageIndex=0;display();window.scrollTo(0,0);
}
get('find').oninput=search;get('short').onchange=search;get('topic').onchange=search;get('pairs').onchange=search;
get('prev').onclick=()=>{pageIndex--;display();window.scrollTo(0,0)};get('next').onclick=()=>{pageIndex++;display();window.scrollTo(0,0)};
get('clean').onclick=()=>{get('short').checked=false;get('pairs').checked=false;get('find').value='';get('topic').value='';search()};
search();
</script></html>'''

if __name__ == "__main__":
    copydeck.build(DIR/'text')
    archive(HTML,NOTES)
