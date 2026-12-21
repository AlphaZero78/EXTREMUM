"""Fetch only the CC0 orchestral notes used by the local score renderer."""
import concurrent.futures, hashlib, json, pathlib, re, time, urllib.parse, urllib.request

BASE = pathlib.Path(__file__).resolve().parents[1]/'.work'/'orchestra'
REV = '440300901dfe9275fd84e0b7763af1f8443ae62e'
ORIGIN = 'https://raw.githubusercontent.com/sgossner/VSCO-2-CE/'+REV+'/'
LIBRARY = {
 'cello': ('Strings/Cello Section/susvib', r'_v[13]_1\.wav'),
 'short': ('Strings/Cello Section/spic', r'_v[12]_RR1\.wav'),
 'cellotrem': ('Strings/Cello Section/trem', r'_v1_1\.wav'),
 'viola': ('Strings/Viola Section/susvib', r'_v[12]_1\.wav'),
 'violin': ('Strings/Violin Section/susVib',r'_v[12]\.wav'),
 'spic': ('Strings/Violin Section/Spic',r'_v[12]_rr1\.wav'),
 'trem': ('Strings/Violin Section/Trem',r'_v[12]\.wav'),
 'bass': ('Strings/Solo Contrabass/SusNV',r'_v[13]_rr1\.wav'),
 'horn': ('Brass/F Horn/sus',r'_v[13]_1\.wav'),
 'trombone': ('Brass/Tenor Trombone/sus',r'_v[13]_1\.wav'),
 'oboe': ('Woodwinds/Oboe/Sus',r'_v1_Main\.wav'),
 'flute': ('Woodwinds/Flute/susvib',r'_v1_1\.wav'),
 'piano': ('Keys/Upright Nr1',r'UR1_[CFG][1-6]_(pp|mf)_RR1\.wav'),
 'harp': ('Strings/Harp',r'_[ACF][1-6]_mf\.wav'),
 'drum': ('VSCO 1 Percussion/drums/bass',r'bdrum_(mp|muted_ff|f|pp)_1\.wav'),
 'gong': ('VSCO 1 Percussion/varMetal/Gong',r'gong_hit_(f|p|mf)\.wav'),
 'cym': ('VSCO 1 Percussion/varMetal/Cymbals/susp',r'susp_hit_softmall_(mp|f|roll2_cresc)\.wav'),
 'tim': ('Percussion/Timpani',r'Timpani[12345]_Hit_v[13]_rr1_Sum\.wav'),
 'roll': ('Percussion/Timpani/Rolls',r'Timpani[13]_Roll_v3_rr1_Sum\.wav')
}
def fetch(args):
    instrument,item=args
    name = item['path'].split('/')[-1]
    local=BASE/instrument/name
    local.parent.mkdir(exist_ok=True,parents=True)
    for trial in range(3):
        try:
            if local.exists() and local.stat().st_size==item['size']: return local.stat().st_size
            data=urllib.request.urlopen(ORIGIN+urllib.parse.quote(item['path']),timeout=45).read()
            if hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest() != item['sha']:
                raise RuntimeError('checksum')
            local.write_bytes(data)
            return len(data)
        except Exception as e:
            if trial==2: print('Skipped',name,type(e).__name__,str(e)[:80],flush=True)
            else: time.sleep(2+trial)
    return 0
if __name__=='__main__':
    BASE.mkdir(exist_ok=True,parents=True)
    tree=BASE/'tree.json'
    if not tree.exists():
        tree.write_bytes(urllib.request.urlopen('https://api.github.com/repos/sgossner/VSCO-2-CE/git/trees/'+REV+'?recursive=1').read())
    info=json.loads(tree.read_text(encoding='utf-8-sig'))
    assert info['sha']==REV
    fetches=[]
    for name,(prefix,rx) in LIBRARY.items():
        fetches += [(name,item) for item in info['tree'] if item['path'].rsplit('/',1)[0]==prefix and re.search(rx,item['path'],flags=re.I)]
    print('Files',len(fetches),'MiB',sum(v['size'] for k,v in fetches)//1048576,flush=True)
    with concurrent.futures.ThreadPoolExecutor(5) as pool:
        print('Loaded',sum(pool.map(fetch,fetches))//1048576,'MiB')
