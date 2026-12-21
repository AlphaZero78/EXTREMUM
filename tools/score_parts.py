"""Performance directions shared between cues. Bar numbers are zero based."""
from score_engine import Score, chord, note, draw
import math


def voicings(score, text):
    """A row is one measure. First note is bass, then engraved inner parts."""
    rows = [chord(row) for row in text.replace("\n","|").split("|") if row.strip()]
    if len(rows) != score.bars:
        raise ValueError((score.key, "bars",len(rows),score.bars))
    return rows


def bed(score, rows, first, last, curve, parts=None, tie=2, shape="ten", attack=.27, **kw):
    """Play individually voiced lines. Tie repeated notes within natural breaths."""
    parts=parts or [("bass",0,1.),("cello",1,.81),("viola",2,.72),("violin",3,.63)]
    for k,index,ratio,*octaves in parts:
        bar = first
        while bar < last:
            p=rows[bar][index]
            count=1
            while count<tie and bar+count<last and rows[bar+count][index]==p:
                count+=1
            vel=draw(bar+count*.5,curve)*ratio
            score.n(k, bar*score.meter,p+(octaves[0] if octaves else 0),
                    count*score.meter-.037,vel,shape=shape,attack=attack,**kw)
            bar+=count


def swell(score,k,b,d,p,v,**kw):
    score.n(k,b,p,d,v,shape="rise",attack=.27,**kw)


def timp(score,t,p,v,d=1.5,**kw):
    p=note(p)
    while p<39:
        p+=12
    while p>55:
        p-=12
    score.n("tim",t,p,d,v,**kw)


def rumble(score,t,p,v,d):
    p=note(p)
    while p<38:
        p+=12
    while p>51:
        p-=12
    score.n("roll",t,p,d,v,shape=((0,.025),(.4,.22),(.73,.57),(.965,1),(1,.76)),release=.18)


def boom(score,t,v,large=False,pitch=0):
    score.hit("drum",t,v,2 if large else (1 if v>.39 else 0),pitch,3.8)
    if large:
        score.hit("drum",t+.026,.63*v,1,pitch-3.8,4.9,pan=.14)
        score.hit("drum",t-.016,.42*v,3,pitch+1.7,1.9,pan=-.24)


def gong(score,t,v,large=False):
    score.hit("gong",t,v,2 if large else 0,-1.5 if large else -.5,10.,shape="fall")


def silver(score,t,v,large=False):
    score.hit("cym",t,v,1 if large else 0,-.7 if large else 1.1,7.,shape="fall")


def rolled(score,t,tones,v,spacing=.062,k="harp",d=2.6,**kw):
    for j,p in enumerate(tones):
        score.n(k,t+j*spacing,p,d,v*(1.-.13*j/len(tones)),**kw)


def pulse(score, row, t, grid, v, k="short", duration=.62, shift=0, **kw):
    for beat,index,velocity in grid:
        p=row[index]+shift
        if k=="spic":
            while p<55: p+=12
        else:
            while p<37: p+=12
        score.n(k,t+beat,p,duration,v*velocity,**kw)


def octave(score,k,start,melody,v,pan,**kw):
    score.line(k,start,melody,v,pan=pan,oct=1,**kw)


def run(score,k,start,tones,step,v,d=None,**kw):
    """An articulated rising/falling figure or arpeggio."""
    tones=chord(tones) if isinstance(tones,str) else tones
    for i,p in enumerate(tones):
        amp=draw(i,[(0,v[0]),(len(tones)-1,v[1])]) if isinstance(v,tuple) else v
        score.n(k,start+i*step,p,d if d is not None else step*.94,amp,**kw)
