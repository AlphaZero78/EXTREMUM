extends SceneTree
## Movie maker uses the ordinary city, a separate test profile and the
## real game clock. All commands are selected from current HUD rectangles.
const Main=preload("res://main.gd")
const STEP=1./30.
var app
var frame=0
var bad=[]
var veil=ColorRect.new()
var pointer=Pointer.new()
var rescue=false

class Pointer extends Control:
	var at=Vector2(985.,650.)
	var age=1.
	var opacity=.0
	var hold=false
	func _draw():
		if opacity<.01:return
		if age<.41:
			draw_arc(at,10.+age*56.,.0,TAU,44,Color(1.,.67,.31,(.84-age*2.)*opacity),2.3,true)
		var points=PackedVector2Array()
		for v in [Vector2(.0,.0),Vector2(1.,21.),Vector2(6.3,15.6),Vector2(10.7,24.7),Vector2(14.3,22.9),Vector2(10.1,14.6),Vector2(18.,14.3),Vector2(.0,.0)]:
			points.append(at+v*1.05)
		draw_polyline(points,Color(.03,.03,.04,opacity),3.2,true)
		draw_colored_polygon(points.slice(0,-1),Color(1.,.81 if hold else .97,.52 if hold else .92,opacity))

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func voice(tag:String):
	print("VOICE ",frame," ",tag," ",app.speech.active.role)

func tick():
	app._process(STEP)
	app.ui.queue_redraw()
	pointer.age+=STEP
	if pointer.age>1.5 and not pointer.hold:pointer.opacity=maxf(.0,pointer.opacity-.065)
	pointer.queue_redraw()
	frame+=1
	await RenderingServer.frame_post_draw

func see(seconds:float):
	for k in roundi(seconds*30.):await tick()

func go(command:String,after:=.52,effort:=12):
	if not bad.is_empty():return
	var hit=[]
	for cell in app.ui.hit_boxes:
		if cell[1]!=command or cell[3]:continue
		if hit.is_empty() or (command.begins_with("inspect:") and cell[0].position.y>85.):hit=cell
	if hit.is_empty():
		bad.append("Hidden action %s at frame %d on %s"%( [command,frame,app.ui.page] ))
		print("MISS ",app.ui.hit_boxes.map(func(box):return box[1]).slice(0,44))
		return
	var beginning=pointer.at
	var goal=hit[0].get_center()
	for j in effort:
		var t=smoothstep(.0,float(effort),j+1)
		pointer.at=beginning.lerp(goal,t)
		pointer.opacity=minf(1.,pointer.opacity+.17)
		pointer.age=1.
		app.ui.mouse=pointer.at
		if j==effort-4:app.ui.hover=command
		await tick()
	pointer.hold=true
	app.ui.held=command
	pointer.age=.0
	await see(.1)
	print("ACTION ",frame," ",app.dial()," ",command)
	app.ui.held=""
	app.command(command)
	pointer.hold=false
	app.ui.hover=""
	app.ui.mouse=Vector2(-120.,-120.)
	await see(after)

func pan():
	var start=Vector2(app.ui.size)*Vector2(.62,.54)
	pointer.at=start
	pointer.hold=true
	pointer.age=0.
	pointer.opacity=1.
	var last=start
	for j in 33:
		var to=start+Vector2(-118.,55.)*smoothstep(.0,32.,float(j))
		app.town.grab_map(last,to)
		if j==8:app.tutor.update(app,"pan")
		pointer.at=to
		last=to
		await tick()
	pointer.hold=false

func guided(at:int,watch:=.55):
	if not bad.is_empty():return
	for j in 525:
		if app.g.s.live.guide.at>=at or not app.running:break
		await tick()
	if app.g.s.live.guide.at!=at:bad.append("Stage %d stopped at %d"%[at,app.g.s.live.guide.at])
	else:print("PRACTICE ",frame," stage=",at," stores=",app.g.s.stock," minutes=",app.clock_minutes())
	await see(watch)

func opening():
	await see(1.42)
	await go("tutorial",5.95,19)
	await go("teach:begin",7.86)
	await go("decide:0",2.56)
	if not bad.is_empty():return
	await pan()
	await see(1.04)
	await go("inspect:pump",2.26,18)
	var leader=app.g.crew_at("pump").front()
	await go("follow:"+str(leader.uid),1.)
	await go("toggle",4.48)
	await go("toggle",.42)
	await go("unfollow",.88)
	await go("inspect:pump",1.02)
	await go("do:transfer:coal,pump",1.38)
	await go("toggle",5.37)
	var group=app.g.crew_at("pump").back()
	await go("follow:"+str(group.uid),5.35)
	await go("unfollow",.56)
	await guided(4,1.61)
	await go("roads",1.25,19)
	await go("route:pin_grid",1.)
	await go("route:pin_pump",2.34,17)
	await go("route:confirm",.97)
	await go("toggle",.92)
	await go("toggle",.34)
	if bad.is_empty() and not app.g.s.construction.is_empty():
		var road=app.g.s.construction.front()
		await go("page:build",.27)
		await go("tab:2",1.12)
		await go("follow:"+str(road.worker),.99)
		await go("toggle",1.05)
		var staff=app.town.people
		var focus=staff.units[staff.DUTY.size()+staff.duty.leaders[road.worker]]
		if focus.role!="technician" or focus.body.work_action!="carpenter":bad.append("Road foreperson")
		print("SITE ",frame," role=",focus.role," tool=",focus.body.work_action," planks=",road.remain)
		await see(3.13)
		await go("unfollow",.35)
	await guided(6,1.67)
	await go("inspect:grid",1.88)
	await go("do:repair:generator",1.38,18)
	await go("speed:4")
	await guided(8,1.93)
	await go("do:circuit:M",1.22)
	await go("do:circuit:L",1.42)
	await go("speed:4")
	await guided(10,1.95)
	if not app.g.flag("first_delivery"):bad.append("Missing coal train")
	await go("page:build",1.17)
	await go("building:grain",1.26)
	await go("place:grain",1.81)
	await go("lot:5",1.33)
	await go("confirmplot",2.12)
	await go("layer:wind",4.81)
	await go("layer:temp",4.13)
	await go("layer:heat",4.76)
	await go("inspect:west",4.51)
	await go("inspect:pipe",4.16)
	await go("teach:finish",1.11)
	if app.g.planned("grain")<1 or not app.g.s.live.guide.finished:bad.append("Silo or lesson")
	print("MORNING ",app.g.s.live.paved," m, ",app.g.s.stock," ",app.g.s.grid)

func continue_until(turn:int,pace:int):
	if not bad.is_empty():return
	for i in 10:
		if app.g.s.turn>=turn or app.g.s.ended or not bad.is_empty():return
		if not app.running:await go("speed:"+str(pace),.12,10)
		for j in 900:
			if not app.running or app.g.s.turn>=turn or app.g.s.ended:break
			await tick()
		if app.g.s.turn<turn:await see(1.77)
	if app.g.s.turn<turn:bad.append("Clock stopped")

func emergency():
	await see(1.01)
	await go("decide:1",.39)
	await go("toggle",.43)
	await go("inspect:pump",1.18)
	for j in 3:await go("do:assign:pump:-1",.36 if j<2 else 1.26,9 if j==0 else 4)
	await go("back",.79)
	await continue_until(3,4)
	if not bad.is_empty():return
	var alarm=app.g.s.stock.duplicate()
	var mark=app.g.s.turn
	await see(2.13)
	await go("shortages:all",2.31)
	await go("shortages:0",2.12)
	await go("shortages:all",.68)
	await go("back",.86)
	await continue_until(10,8)
	if not bad.is_empty():return
	if not app.g.s.ended or not app.g.s.notes.has("collapse"):
		bad.append("Town did not evacuate.")
		return
	print("EVACUATED ",app.g.s.turn," ",app.g.s.lost," ",app.g.s.sick)
	await see(3.17)
	await go("epilogue",.21)
	for j in 805:
		if not app.film.playing():break
		await tick()
	await see(1.45)
	await go("load:emergency",1.63)
	if app.g.s.turn!=mark or app.g.s.stock!=alarm:
		bad.append("Different warning")
		return
	await go("do:relieve:water",1.32)
	await go("inspect:pump",.87)
	for j in 3:await go("do:assign:pump:1",.43,9 if j==0 else 5)
	await go("do:transfer:coal,pump",1.19)
	await go("back",.35)
	await continue_until(10,8)
	if not bad.is_empty():return
	if app.running:await go("toggle",.23,6)
	await go("inspect:pump",2.42)
	print("SURVIVED ",app.g.s.turn," ",app.g.s.resident_total," ",app.g.s.stock," ",app.g.urgent_problem())
	if app.g.s.ended or not app.g.urgent_problem().is_empty() or app.g.s.resident_total!=2400:bad.append("City did not recover")

func run():
	rescue=OS.get_cmdline_user_args().has("rescue")
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	root.add_child(app)
	app.set_process(false)
	app.ui.title_fade=2.
	app.continue_slot=""
	app.practice_slot=""
	app.speech.speaking.connect(voice)
	if rescue:app.start_game(false)
	var lens=CanvasLayer.new()
	lens.layer=10
	root.add_child(lens)
	pointer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pointer.size=Vector2(4096.,2304.)
	lens.add_child(pointer)
	veil.size=pointer.size
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.add_child(veil)
	for i in 16:
		veil.color=Color(.009,.01,.014,1.-smoothstep(.0,15.,i))
		await tick()
	if rescue:await emergency()
	else:await opening()
	for j in 34:
		veil.color=Color(.009,.01,.014,smoothstep(.0,33.,j))
		await tick()
	print("LIVE ",root.size," ",frame," frames, status ",bad)
	app.stop()
	app.ready_to_play=false
	app.speech.exit_voices()
	app.sound.shutdown()
	await create_timer(.28).timeout
	quit(0 if bad.is_empty() else 1)
