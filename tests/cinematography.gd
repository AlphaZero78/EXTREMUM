extends SceneTree
## Local render study. Uses the actual HUD, layout, jobs and population.
## Scenic stills may use directed cameras. No inventory or time injection.
const Main=preload("res://main.gd")
const R=preload("res://camp/rules.gd")
var app
var a
var w
var g
var h
var t
var folder="res://.work/field14/"
var label="proof"
var notes=[]
var quick=false
var study=false

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func hold(frames:int):
	for i in frames:await RenderingServer.frame_post_draw

func photo(id:String,frames:=6,instant:=true):
	if w and instant:w.cycle(0.,0.,true)
	await hold(frames)
	var image=root.get_texture().get_image()
	if image.save_png(folder+id+".png")!=OK:notes.append(id)
	print("STILL ",id," ",Engine.get_frames_drawn()," | ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," batches ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," tris")

func shot(target:Vector3,zoom:float,yaw:float,pitch:float):
	t.goal_target=target;t.goal_zoom=zoom;t.goal_yaw=yaw;t.goal_pitch=pitch
	w.camera(0.,true)

func aim(cmd:String):
	var u=app.ui if app.ui.visible else h
	for item in u.hit_boxes:
		if not item[3] and item[1]==cmd:return item[0].get_center()
	notes.append(cmd)
	return Vector2(-200.,-200.)

func move(pt:Vector2):
	var event=InputEventMouseMotion.new()
	event.position=pt
	root.push_input(event,true)

func tap(cmd:String):
	var p=aim(cmd)
	move(p)
	await hold(1)
	for down in [true,false]:
		var event=InputEventMouseButton.new()
		event.position=p;event.pressed=down;event.button_index=MOUSE_BUTTON_LEFT
		root.push_input(event,true)
	await hold(1)

func enter():
	t=app.town
	await tap("settle:new")
	if not app.expedition:
		notes.append("No session")
		return
	a=app.expedition
	g=a.game
	w=a.world
	h=a.hud

func tour():
	await photo("station",34)
	await tap("next")
	await photo("keeper",25)
	if not quick:
		for i in [2,3,4,5,6]:
			await tap("tour:"+str(i))
			await photo("tour"+str(i),26)
	await tap("end_tour")
	await hold(25)
	move(Vector2(1211.,515.))
	w.overview(true)
	await photo("morning",9)
	
func move_ui():
	await tap("build")
	await photo("drawer2",1,false)
	await photo("drawer5",3,false)
	await photo("drawer12",7,false)
	await tap("place:house")
	await photo("tools",4,false)
	await photo("site",12,false)
	await tap("close")
	await tap("goods:coal")
	await photo("coal",11,false)
	await tap("staff")
	await photo("switch",4,false)
	await photo("shift",8,false)
	await tap("close")
	await tap("menu")
	await photo("pause",10,false)
	await tap("settings")
	await photo("settings",11,false)
	await tap("tab:2")
	await photo("keymap",10,false)
	await tap("back")
	await hold(10)
	await tap("menu_back")
	await hold(12)
	if h and a:
		print("MOTION ",h.kinetics.on.keys()," exits ",h.kinetics.spent.size()," hovered ",h.hover," errors ",notes)

func upto(value:int):
	while g.s.time<value and not g.s.ended:
		if g.s.messages.size():g.reply(0)
		g.advance(mini(value-g.s.time,225))
	a.read_changes()
	a.silence(true)
	a.toast_time=0.

func order(kind:String,pt:Vector2i,rot:=0):
	var why=g.order_construction(g.plan_build(kind,pt,rot))
	if why:notes.append([kind,why])

func city():
	a.close_field()
	a.hidden=true
	if study:
		a.hidden=false
		a.create_zone(["well","wagon"])
		await photo("assignment",14,false)
		a.hidden=true
	else:g.zone(["well","wagon"])
	g.zone(["wood","coal","metal"])
	upto(458)
	shot(Vector3(18.5,1.2,-18.8),22.,-.532,.363)
	await photo("well",10)
	if "detail" in OS.get_cmdline_user_args():
		shot(Vector3(-17.945,1.12,-39.97),9.33,.217,.219)
		await photo("luggage")
		shot(Vector3(32.,1.453,11.947),13.149,-.516,.29)
		await photo("truck")
		shot(Vector3(-51.,6.716,-78.153),72.,.94,.219)
		await photo("perimeter",12)
		shot(Vector3(47.2,-.05,17.51),23.1,.246,.31)
		await photo("jetty")
		shot(Vector3(-4.69,3.137,-36.09),17.21,.21,.241)
		await photo("cot")
	if not quick:
		shot(Vector3(-36.,3.91,-13.),34.,.791,.344)
		await photo("ruin")
		shot(Vector3(53.,1.54,9.81),57.,.273,.322)
		await photo("banks")
		shot(Vector3(0.,1.3,-39.),23.,-.716,.13)
		await photo("platform")
		shot(Vector3(2.,2.,-33.),143.,.43,.349)
		await photo("basin")
	upto(662)
	w.overview(true)
	await photo("noon",10)
	order("house",Vector2i(3,-15))
	order("house",Vector2i(-3,-15))
	order("house",Vector2i(3,-10),2)
	if study:
		upto(696)
		shot(Vector3(1.,1.83,-26.9),44.12,.491,.449)
		await photo("build",11)
		await check_site()
		await photo("resumed",7)
	upto(846)
	var pt=R.GATE
	for b in g.s.buildings.values().duplicate():
		if b.kind!="house":continue
		var issue=g.order_construction(g.line_plan("pipe",pt,b.door))
		if issue!="":notes.append(issue)
		pt=b.door
		var later=g.s.time+65
		if study and g.s.time==846:
			upto(855)
			shot(Vector3(3.,1.263,-33.3),25.8,.56,.693)
			await photo("laying")
		upto(later)
	g.order_construction(g.line_plan("road",R.GATE,g.entry("well")))
	upto(1130)
	shot(Vector3(1.,2.26,-27.),66.,.612,.491)
	await photo("blue",14)
	if not quick:
		shot(Vector3(-45.,3.12,-24.),102.,1.32,.214)
		await photo("sunset",9)
	upto(1380)
	a.hidden=false
	w.overview(true)
	await photo("night",17)
	a.hidden=true
	shot(Vector3(.41,1.925,-28.),51.,-.46,.476)
	await photo("fires",16)
	if not quick:
		shot(Vector3(-7.,1.49,-25.83),19.,.403,.19)
		await photo("window")
		shot(Vector3(45.,2.885,1.),53.,1.81,.173)
		await photo("bridge")
		shot(Vector3(0.,2.,-39.),124.,.17,.49)
		await photo("late")
	a.hidden=false
	w.overview(true)
	upto(1800)
	await photo("morning_letter",18)
	g.reply(0)
	order("repair",R.GATE)
	upto(1890)
	a.hidden=true
	shot(Vector3(-36.,3.6,-12.),42.,.479,.411)
	await photo("repair",15)
	upto(2170)
	a.hidden=true
	shot(Vector3(-35.61,3.731,-12.62),32.92,.46,.337)
	await photo("factory",19)
	print("ECONOMY ",g.s.time," ",g.s.store," pop ",g.s.population," warm ",g.warm_count," made ",g.s.made," sick ",g.s.sick)

func run():
	var opts=OS.get_cmdline_user_args()
	if opts.size() and opts[0].is_valid_identifier():label=opts[0]
	quick="fast" in opts
	study="study" in opts
	folder+=label+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.settlement_book.folder="user://test/film-research/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=3.
	await photo("title",22)
	await enter()
	if a:
		await tour()
		if "motion" in opts:await move_ui()
		if study:await actions()
		if not "only_ui" in opts:await city()
		app.open_title()
		await hold(5)
	print("RESULT ",label," ",notes)
	app.ready_to_play=false
	app.sound.shutdown()
	app.speech.exit_voices()
	await hold(6)
	app.queue_free()
	await hold(4)
	quit(0 if notes.is_empty() else 1)
func check_site():
	var before={}
	for key in g.s.projects:before[key]=g.s.projects[key].done
	if before.is_empty():notes.append("no partial site");return
	var store=a.book.folder
	if not a.save_progress("manual"):notes.append("save");return
	app.begin_settlement("manual")
	a=app.expedition
	g=a.game
	w=a.world
	h=a.hud
	a.hidden=true
	a.toast_time=.0
	a.silence(true)
	await hold(17)
	if store!=a.book.folder:notes.append("slot")
	for key in before:
		if key not in w.craft.yard or key not in g.s.projects or g.s.projects[key].done!=before[key]:
			notes.append("site "+key)
		elif absf(w.craft.yard[key].progress-float(before[key])/g.s.projects[key].labor)>.003:notes.append("stage "+key)
	print("RESTORE ",before," visible ",w.craft.yard.size()," ",notes)

func actions():
	await tap("layer:wind")
	await photo("wind_begin",3,false)
	await photo("wind",11,false)
	await tap("layer:temp")
	await photo("weather_change",4,false)
	await photo("degrees",10,false)
	await tap("layer:temp")
	await hold(12)
	if a.weather.visible or a.weather.arrows!=0.:notes.append("stale wind")
	await tap("goals")
	await hold(9)
	await tap("step:3")
	await photo("expand",2,false)
	await photo("expanded",9,false)
	await tap("close")
	await tap("build")
	await hold(7)
	await tap("place:house")
	move(w.project(R.point(Vector2i(3,-15))))
	await hold(11)
	await tap("turn")
	await photo("turn",2,false)
	await photo("turned",10,false)
	a.back()
	a.close_field()
	w.overview(true)
	await hold(8)
	print("ACTION ",a.lens," ",a.tool," ",h.kinetics.trigger_count," strikes ",h.feedback_serial," notes ",notes)
