"""Printed notices, the town crier and reactions. The call and the particulars
are performed in one breath. Amendments and repeal never claim a new law."""
import write_laws
CAST_CODES="M35 F30 M50 F40 M55 F45 M18 F50 F27 M32 F25 M40 M48 F36 M24 F45 M48 F39 M30 M57 F41 M53 F34 F52".split()
CAST=dict(zip([r["role"] for r in write_laws.rows() if r['id'].startswith('response_')],CAST_CODES,strict=True))
def rows():
    result=[]
    for item in write_laws.rows():
        key=item['id']
        if key.startswith("law_"):
            note=key[4:]
            seq=(int(note[1:3])-1)*2+int(note[-1])
            alt=('New law! New law! ','New law! New law! ','New law! Hear it now! ','New law! New law! ',
                 'New law! Listen in! ','New law! New law! ')
            intro=alt[seq%len(alt)]
            result.append(dict(item,en=intro+item['en'],role="报信人",kind="square",priority=75))
            amend=('The law has changed! ', 'Hear the amendment! ', 'Change in the law! ', 'Amended by council! ')[seq%4]
            result.append(dict(item,id="amend_"+note,role="报信人",en=amend+item['en'],
                         text='修正案生效。'+item['text'].split('。',1)[-1] if '。' in item['text'][:-1] else '修正案生效。'+item['text'],
                         kind="square",priority=75))
        elif key.startswith("response_"):
            result.append(dict(item,kind="aside",priority=46))
        elif key.startswith("repeal_"):
            result.append(dict(item,role="报信人",kind="square",priority=75))
        elif key.startswith(('edict_','expire_')) and key!='edict_denied':
            result.append(dict(item,role="报信人",kind="square",priority=78))
        else:
            result.append(dict(item,role="公议厅书记员",kind="public",priority=70))
    return result
if __name__=='__main__':
    import json,perform
    lines=[]
    for row in rows():
        if row.get("kind")!='square':continue
        key=row['id']
        seed=perform.cast_seed(key)
        who='yard'
        if key.startswith('law_'):
            who='gate' if key[-3:] in ('2_1','3_1','4_0','5_1','6_1','9_0') else 'yard'
        elif key.startswith('amend_'):who='gate'
        elif key.startswith('repeal_'):who='quay'
        elif key.startswith(('edict_','expire_')):who='square'
        lines.append(dict(id=key,seed=seed,en=row['en'],ref=who))
    lines.sort(key=lambda r:(0 if r['id'] in ('law_l01_1','law_l04_0','law_l10_0','law_l07_0','amend_l01_0','repeal_l04_0','edict_repair') else 1))
    (perform.CACHE/'jobs').mkdir(parents=True, exist_ok=True)
    (perform.CACHE/'jobs/decrees.json').write_text(json.dumps(dict(lines=lines,mode='Base',folder='takes'),ensure_ascii=False,indent=2),encoding='utf8')
