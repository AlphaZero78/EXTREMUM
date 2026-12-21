extends RefCounted
## Surveying is local UI state. Only the order with the four chosen
## coordinates reaches the simulation or consumes building materials.
const Lanes=preload("res://sim/lanes.gd")
const Places=preload("res://data/places.gd")
const NONE=Vector2i(-999,-999)
var active=false
var a=NONE
var b=NONE
var first=""
var last=""
var candidate=NONE
var examined={}
var last_code=""
var last_version=-1

func cancel():
	active=false
	a=NONE
	b=NONE
	first=""
	last=""
	candidate=NONE
	examined={}
	last_code=""
	last_version=-1

func begin(app):
	app.clear_panels()
	app.ui.status_left=.0
	active=true
	app.ui.layer=""
	app.town.overview()
	app.town.goal_zoom=206.
	app.town.goal_pitch=1.085
	app.ui.hud_visible=true
	app.sound.effect("open")

func back(app):
	if b!=NONE:b=NONE;last=""
	elif a!=NONE:a=NONE;first=""
	else:cancel()
	app.ui.queue_redraw()

func point_at(app,p:Vector2)->Vector2i:
	var world=app.town
	var ground=world.ground_point(p)
	var approx=Vector2i(roundi(ground.x),roundi(ground.z))
	if not app.g.lanes.streets.roads.region.has_point(approx):return NONE
	if not app.g.lanes.streets.valid(approx):
		var near=app.g.lanes.near(approx)
		if Vector2(approx-near).length()>6.:return NONE
		approx=near
	return approx

func choose(app,p:Vector2i,title:String):
	if p==NONE:
		app.ui.message("这里是河道、陡坡或铁路。请在路边的空地上选点。",true)
		return
	if a==NONE:
		a=p
		first=title
	elif p==a:
		app.ui.message("起点已标出。再点另一个地点。")
		return
	else:
		b=p
		last=title
		examined=app.g.roads_preview(Lanes.key(a,b))
	app.sound.effect("tap")
	app.ui.queue_redraw()

func choose_ground(app,p:Vector2):
	var who=app.town.pick(p)
	if who!="" and (not who.begins_with("site_") or who.trim_prefix("site_") in app.g.s.budget):
		choose(app,app.g.lanes.door(who),app.g.place_title(who))
	else:choose(app,point_at(app,p),"路口")

func handle(app,id:String):
	if not active:return
	if id.begins_with("pin_"):
		var name_id=id.trim_prefix("pin_")
		choose(app,app.g.lanes.door(name_id),app.g.place_title(name_id))
	elif id=="exit":cancel()
	elif id=="undo":back(app)
	elif id=="exchange":
		var hold=a
		a=b
		b=hold
		var prior=first
		first=last
		last=prior
	elif id=="confirm" and a!=NONE and b!=NONE:
		app.do_it("road",Lanes.key(a,b))

func trace(view,vertices:PackedVector2Array,tone:Color,thickness:float,progress:=1.):
	if vertices.size()<2:return
	var pts=PackedVector2Array()
	var last_dir=Vector2.ZERO
	var end=clampi(ceili((vertices.size()-1)*progress),0,vertices.size()-1)
	for i in range(end+1):
		var p=vertices[i]
		var dir=vertices[i+1]-p if i<end else Vector2.ZERO
		if dir==last_dir and i>0 and i<end and i%9:continue
		last_dir=dir
		var v=Vector3(p.x,view.world.people.routes.floor_at(p.x,p.y)+.26,p.y)
		if view.world.cam.is_position_behind(v):
			if pts.size()>1:view.draw_polyline(pts,tone,thickness,true)
			pts.clear()
			continue
		pts.append(view.world.cam.unproject_position(v))
	if pts.size()<2:return
	view.draw_polyline(pts,Color("100e10c2"),thickness+3.,true)
	view.draw_polyline(pts,tone,thickness,true)

func flag(view,pos:Vector2i,order:String):
	if pos==NONE:return
	var v=Vector3(pos.x,view.world.people.routes.floor_at(pos.x,pos.y)+.38,pos.y)
	if view.world.cam.is_position_behind(v):return
	var p=view.world.cam.unproject_position(v)
	view.draw_circle(p,11.,view.INK)
	view.draw_circle(p,9.,view.BRIGHT)
	view.mid(p.x-11.,p.y+5.,22.,order,14,view.INK,view.sans_bold)

func network(view):
	for r in view.s.live.links:trace(view,r.cells,view.BRIGHT,3.25)
	for task in view.s.construction:
		if task.id!="road":continue
		trace(view,task.cells,view.ASH,2.5)
		trace(view,task.cells,view.BRIGHT,5.,view.game.work_ratio(task))

func draw(view):
	var app=view.host
	var g=app.g
	var m=view.mouse
	network(view)
	candidate=NONE
	if b==NONE and a!=NONE and m.y>86. and m.y<view.h-155.:
		candidate=point_at(app,m)
		if view.hover.begins_with("route:pin_"):candidate=g.lanes.door(view.hover.trim_prefix("route:pin_"))
	var end=b if b!=NONE else candidate
	var survey={}
	if a!=NONE and end!=NONE and end!=a:
		var token=Lanes.key(a,end)
		var fingerprint=token+"#"+str(g.s.stock.steel)+"|"+str(g.time_now() if g.s.live.arrival>=0 else -1)
		if last_code!=fingerprint or last_version!=g.s.live.dispatch:
			examined=g.roads_preview(token)
			last_code=fingerprint
			last_version=g.s.live.dispatch
		survey=examined
		if survey.has("cells"):trace(view,survey.cells,view.GOLD if survey.why=="" else view.DANGER,5.5)
	var guides=["grid","pump","coal","north","old","west","east","farm","lab","school","mill","boiler","store"]
	for site in g.s.budget:guides.append("site_"+str(site))
	for id in guides:
		var pos=g.lanes.door(id)
		var selected=pos==a or pos==b
		var mark="①  " if pos==a else ("②  " if pos==b else "")
		view.pin(id,mark+g.place_title(id),view.BRIGHT if selected else view.CHALK,"点选"+g.place_title(id)+"门口","route:pin_"+id)
	flag(view,a,"1")
	flag(view,b,"2")
	var w=930.
	var x=roundf((view.w-w)*.5)
	var y=view.h-161.
	var rect=Rect2(x,y,w,141.)
	view.occupy(rect)
	view.metal(rect,Color("14151afc"),view.BRASS,7.,true)
	view.brushed(rect.grow(-5.),.19)
	view.etching("work",Vector2(x+48.,y+48.),26.,true,true)
	var heading="修木板路" if a==NONE else first+"   →   "+(last if b!=NONE else "选择终点")
	view.text(x+91.,y+41.,heading,22,view.IVORY,559.,0,view.serif_bold)
	var desc="先点一座建筑或一处空地，确定从哪儿开始修。"
	var reason="工人会挑最近的路去上工。每铺 25 米用 1 份建材，不足 25 米也用 1 份。"
	if a!=NONE:desc="再点一处空地或建筑。道路会绕开房屋，经桥过河。"
	if survey.has("cost"):
		desc="铺 %d 米    建材要 %d 份，现有 %d 份    工期 %s"%[survey.metres,survey.cost.steel,g.s.stock.steel,g.duration_text(survey.minutes)]
		reason="换岗原来要 "+g.duration_text(survey.was)+"，修好后要 "+g.duration_text(survey.will)
		if survey.has("chief"):
			reason+="。工程队"+(g.duration_text(survey.arrival)+"后到。" if survey.arrival>0 else "就在起点。")
	if survey.get("why","")!="":reason=survey.why
	view.text(x+91.,y+77.,desc,17,view.PAPER,583.)
	view.text(x+26.,y+116.,reason,16,view.DANGER if survey.get("why","")!="" else view.GOLD,644.)
	var fail=b==NONE or survey.get("why","")!=""
	view.button(x+679.,y+17.,230.,50.,"开工铺路","route:confirm",1,"work",survey.get("why","请先标出道路的两端。"),fail)
	view.button(x+679.,y+79.,107.,43.,"上一步","route:undo",4,"back","",a==NONE,16)
	view.button(x+797.,y+79.,112.,43.,"退出","route:exit",4,"close","",false,16)
