extends RefCounted
## One wind field for the weather map, route estimates and the walkers.
## Cells are in town coordinates. The river accelerates the current, solid
## buildings cast a tapered wake. The values are fictional game weather.
const V=preload("res://world/valley.gd")
const R=preload("res://camp/rules.gd")
var epoch=-1
var base=Vector2.LEFT
var exposed={}
var gust=0.
var lee={}
var current={}
var last_revision=-1
var last_wind=-1

func update(minute:int,buildings:Dictionary,stamp:int):
	var cycle=20 if minute<7560 else 180 if minute<43560 else 720
	var t=minute-posmod(minute-360,cycle)
	if t==epoch and last_revision==stamp:return
	var layout_same=stamp==last_revision
	if t!=epoch:
		var angle=.32+.27*sin(float(t)*.005)
		base=Vector2(-cos(angle),sin(angle))
		gust=4.63+1.79*sin(.0052*t-1.79)+2.88*smoothstep(913.,1112.,float(t%1440))+1.4*sin(float(t)*.0137)
		if int(t/1440)%5 in [2,3]:gust+=2.55
		if t>=7560:
			var shift=R.shift(t)
			var quarter=R.season(t)
			var direction=posmod(int((shift+8)/33)+quarter.season*3,8)
			base=Vector2.LEFT.rotated(direction*PI*.25)
			if quarter.q==2:gust+=3.5
			if shift>=14236 and shift<14416:gust+=5.3
			if layout_same and epoch>=7560 and direction==last_wind:
				current.clear()
				epoch=t
				return
			last_wind=direction
	epoch=t
	last_revision=stamp
	current.clear()
	lee.clear()
	for b in buildings.values():
		var d=R.SPECS[b.kind][2]
		if b.rot%2:d=Vector2i(d.y,d.x)
		var side=base.orthogonal()
		var center=Vector2(b.pos)
		var span=Vector2(d)*.5
		var along=span.dot(base.abs())
		var cross=span.dot(side.abs())
		var length=8. if b.kind in ["house","pump","ward","glass"] else 12.
		var top=clampf((length-4.)/11.,.48,.78)
		if b.kind=="ruin":top*=.62
		for step in range(-1,int(length)+1):
			var at=center+base*(along+float(step))
			var fade=(1.-smoothstep(.0,length,float(step)))
			for x in range(-ceili(cross)-3,ceili(cross)+4):
				var n=Vector2i((at+side*float(x)).round())
				if not R.BOUNDS.has_point(n):continue
				var shade=fade*(1.-smoothstep(maxf(0.,cross-.86),cross+2.,absf(float(x))))*top
				if shade>.005:lee[n]=maxf(lee.get(n,0.),shade)

func terrain(p:Vector2i)->Vector2:
	if p in exposed:return exposed[p]
	var x=p.x*2.
	var z=p.y*2.
	var channel=1.-smoothstep(3.,31.,absf(x-V.stream(z)))
	var slope=sin(.073*x-.050*z)+.42*cos(.021*x+.173*z)
	var bank=cos(z*.116+.071*x)*.136
	var record=Vector2(channel,slope+bank)
	if R.BOUNDS.has_point(p):exposed[p]=record
	return record

func vector(p:Vector2i)->Vector2:
	if p in current:return current[p]
	var ground=terrain(p)
	var shelter=lee.get(p,0.)
	var angle=.277*sin(float(p.y)*.216+float(p.x)*.038)+.157*ground.y+.289*shelter-.43*ground.x
	var local=clampf((gust+4.29*ground.x+1.67*ground.y)*(1.-shelter),.67,17.)
	var answer=base.rotated(angle)*local
	if R.BOUNDS.has_point(p):current[p]=answer
	return answer

func delay(p:Vector2i,along:Vector2)->float:
	var v=vector(p)
	# A handcart moving against a gale takes longer on open snow.
	return 1.-.19*smoothstep(6.,14.,-v.dot(along))

func outdoor(p:Vector2i,ambient:float)->float:
	var ground=terrain(p)
	var shadow=lee.get(p,0.)
	return ambient-1.86*ground.x+.82*ground.y+.63*shadow-.18
