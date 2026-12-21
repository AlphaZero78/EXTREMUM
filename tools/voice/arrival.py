"""Offline performances for the new opening, reusing the synthetic stationmaster."""
from perform import ROOT, cast_seed, perform
import json, sys

sheet=json.loads((ROOT/'data/arrival.json').read_text('utf8'))
work=ROOT/'.work'/'field13'/'voice'
style="Older British railwayman, same familiar listener, husky and unhurried. "
def render():
    jobs=[]
    for key,(text,en,act) in sheet.items():
        take=TAKES.get(key,1)
        jobs.append(dict(id=key,ref='dean',en=en,read=en.replace("Name's Zhong","Name's Jong"),seed=cast_seed("depot_"+key,take),temp=.798,acting=style+act))
    perform(jobs,work,'Base')
TAKES={}
if __name__=='__main__': render()
