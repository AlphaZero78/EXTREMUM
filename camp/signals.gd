extends "res://camp/chrome.gd"
## Directional signals use world-space cells and the display clock. They
## remain over the order while the player pans, even when the town is paused.
var feedback=[]
var feedback_serial=0

func position_mark(c:Vector2i,dy:=.35)->Vector2:
	return view.project(R.point(c)+Vector3.UP*dy)

func signal_at(c:Vector2i,dims:Vector2i,tone:Color,kind:String,path:=[],stagger:=0.):
	if c==R.NONE and path.is_empty():return
	var span=.684
	match kind:
		"assign","trip":span=1.217
		"delivery","finish":span=1.02
		"pick","orient","pin","bad":span=.383
		"level","release":span=.74
	if a.host.prefs.still:span=.321;stagger=.0
	var key=kind+str(c)
	for i in range(feedback.size()-1,-1,-1):
		if feedback[i].key==key:feedback.remove_at(i)
	feedback.append({"key":key,"kind":kind,"c":c,"size":dims,"tone":tone,"at":time+stagger,"span":span,"line":path.duplicate()})
	feedback_serial+=1
	if feedback.size()>22:feedback.pop_front()

func order_signal(id:String,kind:="pick",stagger:=.0):
	if id=="" or s==null:return
	if s.zones.has(id):
		for j in s.zones[id].piles.size():
			order_signal(s.zones[id].piles[j],kind,stagger+j*.061)
		return
	var c=R.NONE
	var size1=Vector2i(3,3)
	var path=[]
	var col=WEATHER
	if id in s.stockpiles:
		c=s.stockpiles[id].pos
		col=Color(R.COLORS[s.stockpiles[id].item])
		size1=Vector2i(4,4)
	elif id in s.buildings or id in s.projects:
		var b=s.buildings.get(id,s.projects.get(id))
		c=b.pos
		if b.kind in ["pipe","road"]:
			size1=Vector2i.ONE
			path=b.path
			col=HONEY if b.kind=="pipe" else IVORY
		else:
			size1=g.size_for(b.kind,b.rot)
			col=HONEY
	elif "@" in id:
		c=a.extend_from(id)
		size1=Vector2i.ONE
	if c==R.NONE:return
	if kind in ["assign","trip"] and path.is_empty() and (kind=="trip" or g.people_for(id)>0):
		path=g.route_from_station(g.entry(id))
	if kind in ["bad","release"]:col=DANGER
	if kind=="finish":col=HONEY
	signal_at(c,size1,col,kind,path,stagger)

func finish_signal(id:String,kind:String,trail:Array):
	if kind in ["pipe","road"]:
		if not trail.is_empty():
			signal_at(trail.back(),Vector2i.ONE,HONEY if kind=="pipe" else IVORY,"finish",trail)
	else:order_signal(id,"finish")

func step_stroke(path:Array,head:float,tail:float,tone:Color,thickness:float,height:=.761):
	var n=path.size()-1
	if n<1 or tail>1. or head<.0:return
	var x=clampf(head,.0,1.)*n
	var y=clampf(tail,.0,1.)*n
	var start=mini(n-1,floori(y))
	var finish=mini(n-1,floori(x))
	var from=position_mark(path[start],height)
	for i in range(start,finish+1):
		var to=position_mark(path[i+1],height)
		if from.x> -4000 and to.x> -4000:
			var u=from.lerp(to,clampf(y-i,.0,1.))
			var v1=from.lerp(to,clampf(x-i,.0,1.))
			if u.distance_squared_to(v1)>.16:
				brush.draw_line(u,v1,fade(BLACK,tone.a*.466),thickness+2.11,true)
				brush.draw_line(u,v1,tone,thickness,true)
			if i==finish and head<=1. and v1.x>-.5:
				var dir=from.direction_to(to)
				var wing=dir.orthogonal()*4.2
				brush.draw_polyline(PackedVector2Array([v1-dir*6.+wing,v1+dir*1.6,v1-dir*6.-wing]),tone,thickness*.84,true)
		from=to

func mark_corners(c:Vector2i,dim:Vector2i,tone:Color,margin:float,t:float,arm:float,thick:float):
	var center=R.point(c)+Vector3.UP*.574
	for sx in [-1.,1.]:
		for sz in [-1.,1.]:
			var anchor=center+Vector3(sx*(dim.x+margin),.0,sz*(dim.y+margin))
			var q=view.project(anchor)
			if q.x< -60. or q.x>w+50. or q.y< -70. or q.y>h+50.:continue
			var u=view.project(anchor-Vector3.RIGHT*sx*minf(dim.x+margin,arm))
			var v1=view.project(anchor-Vector3.BACK*sz*minf(dim.y+margin,arm))
			if minf(u.x,v1.x)< -4000.:continue
			var pts=PackedVector2Array([q.lerp(u,t),q,q.lerp(v1,t)])
			brush.draw_polyline(pts,fade(BLACK,tone.a*.56),thick+2.67,true)
			brush.draw_polyline(pts,tone,thick,true)

func draw_feedback():
	var reduced=a.host.prefs.still
	for k in range(feedback.size()-1,-1,-1):
		var e=feedback[k]
		var u=(time-e.at)/e.span
		if u>=1.:
			feedback.remove_at(k)
			continue
		if u<.0:continue
		var active=smoothstep(.0,.19,u)*(1.-smoothstep(.514,1.,u))
		var settle=1.-pow(1.-minf(1.,u*2.23),3)
		var tint=fade(e.tone,.968*active)
		var release=e.kind=="release"
		var bad=e.kind=="bad"
		var path=e.line
		if path.size()>1:
			if not reduced:
				var top=1.223*smoothstep(.0,1.,u+.063)
				var tail=top-.269
				if release:top=1.-u;tail=top-.139
				step_stroke(path,top,tail,tint,3.16 if e.kind in ["assign","trip"] else 4.427)
			elif e.kind!="assign":step_stroke(path,1.,.0,tint,2.58)
		var margin=.12
		if not reduced:
			if release:margin+=u*u*1.117
			elif bad:margin+=.147*sin(17.9*u)
			else:margin+=(1.-settle)*1.224+.277*smoothstep(.743,1.,u)
		mark_corners(e.c,e.size,tint,margin,1. if reduced else .16+.84*settle,2.128,2.34)
		if e.kind in ["finish","pin","bad","delivery","orient"]:
			var center=position_mark(e.c,1.23 if e.size==Vector2i.ONE else 3.)
			var amount=1. if reduced else smoothstep(.063,.469,u)
			if bad:
				for slope in [-1.,1.]:
					var shift=Vector2(6.431,slope*6.431)*amount
					brush.draw_line(center-shift,center+shift,tint,2.481,true)
			elif e.kind=="orient":
				var start=-PI*.8+amount*.8
				brush.draw_arc(center,16.,start,start+3.762*amount,20,tint,2.313,true)
			elif e.kind=="pin":
				diamond(center.x,center.y,5.4+3.6*(1.-amount),tint)
			elif center.x> -200.:
				if not reduced:center.y-=13.*u
				var q=center+Vector2(-2.,4.)
				var left=q+Vector2(-6.,-5.)
				var right=q+Vector2(11.,-12.)
				brush.draw_line(left,left.lerp(q,minf(1.,amount*2.5)),tint,3.18,true)
				if amount>.384:brush.draw_line(q,q.lerp(right,(amount-.384)/.616),tint,3.18,true)
