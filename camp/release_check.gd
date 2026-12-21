extends RefCounted
## Optional packaged smoke run. Called only by --verify-opening in an
## isolated profile. The driver uses this window's event queue exclusively.
const R=preload("res://camp/rules.gd")
var app
var root
var stage
var game
var path=""
var tests=[]
var bad=[]

func wait_frames(number:int):
	for i in number:await RenderingServer.frame_post_draw

func check(condition:bool,label:String):
	if condition:tests.append(label)
	else:bad.append(label);print("FAIL | ",label)

func keyboard(k:int):
	var event=InputEventKey.new()
	event.keycode=k
	event.pressed=true
	root.push_input(event,true)
	event=event.duplicate()
	event.pressed=false
	root.push_input(event,true)
	await wait_frames(3)

func click(cmd:String):
	var panel=app.ui if app.ui.visible else stage.hud
	var hitbox=[]
	for entry in panel.hit_boxes:
		if entry[1]==cmd and not entry[3]:hitbox=entry;break
	if not hitbox.size():
		check(false,"Control missing "+cmd)
		return
	var pt=hitbox[0].get_center()
	var move=InputEventMouseMotion.new()
	move.position=pt
	root.push_input(move,true)
	await wait_frames(1)
	for down in [true,false]:
		var event=InputEventMouseButton.new()
		event.position=pt
		event.pressed=down
		event.button_index=MOUSE_BUTTON_LEFT
		root.push_input(event,true)
	await wait_frames(3)

func still(filename:String):
	# Keep scripted presses early. Capture documentation only once the
	# photographed controls have reached their resting positions.
	var settle=Time.get_ticks_msec()+486
	await wait_frames(4)
	while Time.get_ticks_msec()<settle:await wait_frames(1)
	var frame=root.get_texture().get_image()
	check(frame.save_png(path+filename+".png")==OK,"image "+filename)

func measure(turn:=false,label:=""):
	await wait_frames(30)
	var target=app.town.goal_target
	var angle=app.town.goal_yaw
	var times=[]
	var start=Time.get_ticks_usec()
	for i in 150:
		if turn:
			app.town.goal_yaw=angle+.383*sin(i*TAU/150.)
			app.town.goal_target=target+Vector3(8.61*sin(i*TAU/150.),0.,4.31*(1.-cos(i*TAU/150.)))
		await RenderingServer.frame_post_draw
		var end=Time.get_ticks_usec()
		times.append(float(end-start)/1000.)
		start=end
	times.sort()
	var mean=times.reduce(func(total,n):return n+total,.0)/times.size()
	if turn:
		app.town.goal_target=target
		app.town.goal_yaw=angle
		stage.world.camera(.0,true)
	print("PERF "+label+" | " if label else "PERF rotating | " if turn else "PERF steady | ",root.size," | ",RenderingServer.get_current_rendering_method()," | ",RenderingServer.get_video_adapter_name()," | ",OS.get_processor_name()," | quality ",app.prefs.quality," | viewport scale ",root.scaling_3d_scale," | %.2f fps %.2f ms avg %.2f ms p95"%[1000./mean,mean,times[142]])

func run(main):
	app=main
	root=app.get_tree().root
	path="user://test/opening16/"+str(root.size.x)+"/"
	app.settlement_book.folder=path+"progress/"+str(Time.get_ticks_usec())+"/"
	app.settlement_book.previous=""
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=5.
	await wait_frames(5)
	print("OPENING | ",ProjectSettings.get_setting("application/config/version")," | ",Engine.get_version_info().string," | ",ProjectSettings.globalize_path(path))
	check(app.ui.state=="title" and not app.ui.hover and not app.classic,"unselected opening menu")
	check(not app.ui.front_items().any(func(option):return option[1]=="street"),"no street")
	if "--winter-only" in OS.get_cmdline_user_args():
		await winter()
		await finish()
		return
	await click("settle:new")
	if app.ui.confirm_text!="":await click("confirm")
	stage=app.expedition
	if not stage:
		check(false,"new settlement not reachable")
		await finish()
		return
	game=stage.game
	check(game.s.tour==0 and game.s.population==108 and game.beds==36 and game.roll_summary().engineer==12 and game.roll_summary().student==18,"railway handover")
	check(stage.lines.size()==22 and stage.world.residents.voice_tracks.size()==3,"station dialogue")
	var loaded=0
	for id in stage.lines:
		var voice_file="res://assets/valley/"+id+".ogg"
		if ResourceLoader.exists(voice_file) and load(voice_file).get_length()>0.:loaded+=1
	check(loaded==22,"packaged voice resources")
	await click("next")
	await wait_frames(21)
	check(stage.world.residents.elder.mouth.size()>25,"close-up performance")
	while stage.voice_clock<2.84:await wait_frames(1)
	check(stage.world.residents.gate_key.visible and stage.world.residents.elder.pass_book>.72,"key and book presented")
	await still("handover")
	await click("end_tour")
	await wait_frames(33)
	check(stage.speed==0 and game.s.time==R.OPEN,"paused at the keys")
	await click("menu")
	await click("settings")
	check(app.ui.page=="settings","settings from game")
	await click("tab:2")
	await click("bind:page:crew")
	await keyboard(KEY_U)
	check(app.keyname("page:crew")=="U","change action with colon")
	await click("bind:page:tech")
	await keyboard(KEY_U)
	check(app.ui.confirm_text!="","key conflict prompt")
	if app.ui.confirm_text!="":await click("confirm")
	check(app.shortcuts["page:crew"]==KEY_T and app.shortcuts["page:tech"]==KEY_U,"swap conflicting keys")
	await still("keyboard")
	await click("keys_default")
	await keyboard(KEY_ESCAPE)
	await wait_frames(3)
	await click("menu_back")
	await keyboard(KEY_R)
	check(stage.tool=="zone" and game.s.time==360,"new key profile active")
	await keyboard(KEY_ESCAPE)
	await click("goods:water")
	var base=game.stock_goal("water")
	await click("reserve:water:-1")
	check(game.stock_goal("water")==base-12,"adjust reserve")
	await still("water")
	await click("reserve:water:0")
	await click("close")
	stage.world.overview(true)
	await still("overview")
	var first=game.zone(["wagon","well"])
	game.zone(["wood","metal","coal"])
	await click("staff")
	await click("priority:"+first+":3")
	check(game.s.zones[first].priority==3,"priority remains on group")
	await click("priority:"+first+":2")
	await click("select:station")
	await click("lock:station:1")
	check(game.s.buildings.station.lock==3,"post lock")
	await click("lock:station:-1")
	await click("close")
	stage.world.overview(true)
	await keyboard(KEY_1)
	await measure()
	await measure(true)
	await keyboard(KEY_SPACE)
	check(game.s.time>R.OPEN and stage.speed==0,"continuous clock")
	game.advance(maxi(0,715-game.s.time))
	check(game.s.gathered.water>0 and game.s.gathered.food>0,"real deliveries")
	for p in [Vector2i(-3,-15),Vector2i(3,-15),Vector2i(3,-10),Vector2i(-3,-10),Vector2i(-8,-15),Vector2i(8,-15)]:
		var plan=game.plan_build("house",p,0 if p.y!= -10 else 2)
		check(game.order_construction(plan)=="","housing "+str(p))
	game.advance(194)
	stage.read_changes()
	check(game.count_kind("house")==6,"housing complete")
	await wait_frames(3)
	check(house_lights(0),"unheated windows stay dark")
	for b in game.s.buildings.values().duplicate():
		if b.kind!="house":continue
		stage.dispatch("pipe_home:"+b.id)
		await wait_frames(3)
		await click("branch")
		check(stage.ready and stage.plan.get("why","invalid")=="","nearest branch "+b.id)
		await click("order")
		game.advance(82)
		stage.read_changes()
	stage.world.overview(true)
	stage.silence(true)
	stage.toast_time=0.
	check(game.warm_count==game.s.population,"all homes warm")
	await keyboard(KEY_H)
	app.town.goal_yaw+=PI/2.
	app.town.goal_target=Vector3(0,0,-28.)
	app.town.goal_zoom=85.
	stage.world.camera(0.,true)
	await still("side")
	check(house_lights(game.room_goal()),"windows after heat delivery")
	check(stage.world.camp_beds.all(func(cot):return not cot.visible),"camp beds cleared after construction")
	await keyboard(KEY_H)
	stage.world.overview(true)
	game.advance(maxi(0,1380-game.s.time))
	stage.read_changes()
	stage.silence(true)
	stage.toast_time=0.
	await still("night")
	await keyboard(KEY_TAB)
	await still("night_scene")
	await keyboard(KEY_TAB)
	await click("layer:temp")
	await still("temperature")
	await click("layer:wind")
	await still("wind")
	await click("layer:wind")
	var hide_by=Time.get_ticks_msec()+418
	while Time.get_ticks_msec()<hide_by:await wait_frames(1)
	check(not stage.weather.visible and stage.weather.arrows==.0,"wind to map exit")
	game.advance(600)
	stage.read_changes()
	await wait_frames(5)
	check("dawn" in game.s.messages and game.s.first.samples==720,"dawn report")
	stage.message_lock=0.
	await click("after_mill")
	await click("restore_mill")
	game.advance(560)
	stage.read_changes()
	await wait_frames(6)
	check(game.s.complete and game.s.made>0,"opening completion")
	await still("first_parts")
	stage.message_lock=0.
	await click("reply:0")
	await keyboard(KEY_TAB)
	stage.world.centre(Vector3(-36.,2.23,-7.3),19.02)
	app.town.goal_yaw=.223
	app.town.goal_pitch=.26
	stage.world.cycle(.016,0.,true)
	await still("mill_floor")
	await keyboard(KEY_TAB)
	check(FileAccess.file_exists("res://assets/atlas/fold.dat"),"packaged relief")
	await keyboard(KEY_M)
	if stage.chart.active:
		check(stage.chart.visible_ids.size()==4,"three visible leads and home")
		await still("atlas")
		await click("region:lodge")
		await still("lodge")
		check(stage.chart.selected=="lodge","picked east bank")
		await keyboard(KEY_M)
	else:check(false,"M opens regional map")
	await click("desk:study")
	await still("study")
	await click("leave_desk")
	var previous=game.s.store.duplicate()
	check(stage.save_progress("manual"),"write manual slot")
	app.open_title()
	await wait_frames(5)
	await click("settle:load")
	await click("settle:manual")
	stage=app.expedition
	check(stage!=null and stage.s.store==previous and stage.s.complete,"manual restored after title")
	if stage and not stage.s.pipes.is_empty():
		var end=stage.s.pipes.keys().back()
		stage.run_command("lift:pipe@"+str(end.x)+","+str(end.y))
		check(not stage.s.pipes.has(end) and not stage.world.craft.rollups.is_empty(),"conduit removal")
		await wait_frames(6)
	if bad.is_empty():await episodes(previous)
	await finish()

func episodes(before:Dictionary):
	app.open_title()
	await wait_frames(8)
	await click("settle:episodes")
	await still("shelf")
	check(app.case_shelf.books.size()==6,"six playable episodes")
	if app.case_shelf.books.size()!=6:return
	await click("episode:frontier:start")
	stage=app.expedition
	if not stage:
		check(false,"launch region from title")
		return
	game=stage.game
	check(stage.book.branch=="frontier" and game.s.explored.size()==20 and game.c.industry>=146,"prepared province")
	await still("all_posts")
	check(stage.chart.active and stage.chart.legend=="control" and R.A.POST.all(func(id):return game.force_budget(id,"take").why==""),"eight city councils")
	if root.size.x>=1920:await measure(false,"region")
	await click("region:seventh")
	await still("city_panel")
	if stage.chart.selected!="seventh":
		check(false,"seventh city pickup");return
	await click("gate_closeup")
	await still("seven_water")
	check(stage.chart.zoom>11. and stage.chart.vapor!=null,"near scene")
	await click("gate_closeup")
	await still("order")
	await click("war:take:seventh:")
	await still("review")
	await click("accept")
	check(game.c.forces==8 and game.c.front.has("seventh"),"troops dispatched by HUD")
	if not game.c.front.has("seventh"):return
	game.advance(4*720)
	stage.read_changes()
	stage.toast_time=.0
	await still("march")
	check(stage.save_progress("manual"),"write chapter only")
	var issued=game.s.time
	var active=stage.book
	app.open_title()
	await wait_frames(6)
	await click("settle:episodes")
	await wait_frames(12)
	await click("episode:frontier:resume")
	await wait_frames(9)
	stage=app.expedition
	if not stage:check(false,"resume chapter");return
	game=stage.game
	check(stage.book.folder==active.folder and game.s.time==issued and stage.chart.active and stage.chart.selected=="seventh" and game.c.forces==8,"resume march from shelf")
	check(app.settlement_book.get_slot("manual").store==before,"main campaign untouched")
	app.open_title()
	await wait_frames(7)
	await winter()

func winter():
	await click("settle:episodes")
	await wait_frames(11)
	await click("episode:blizzard:start")
	stage=app.expedition
	if not stage:check(false,"load last autumn");return
	game=stage.game
	# The last train still needs an order six days into this saved autumn.
	# Take the same public choice as the full-length reference run.
	var limit=R.OPEN+R.D.SEAL*720
	game.advance(limit-game.s.time)
	stage.read_changes()
	check(game.s.messages==["year20"],"last passenger or equipment decision")
	if game.s.messages==["year20"]:
		await still("last_service")
		stage.message_lock=.0
		await click("reply:0")
		game.advance(limit-game.s.time)
		stage.read_changes()
	print("CLOSURE | ",game.c.shift," | ",game.s.messages)
	check("seal" in game.s.messages,"winter pass closed")
	if not "seal" in game.s.messages:return
	await still("sealed")
	stage.message_lock=.0
	await click("reply:0")
	game.advance(166*720)
	stage.read_changes()
	check("peak" in game.s.messages,"seven nights")
	if not "peak" in game.s.messages:return
	await still("peak")
	stage.message_lock=.0
	await click("reply:0")
	game.advance(720+161)
	stage.read_changes()
	stage.silence(true)
	stage.toast_time=.0
	await keyboard(KEY_1)
	await still("winter")
	await measure(false,"winter")
	await keyboard(KEY_SPACE)
	await keyboard(KEY_TAB)
	await still("whiteout")
	await keyboard(KEY_TAB)
	var consent=[]
	while not game.s.ended and consent.size()<8:
		if game.s.messages.size():
			consent.append(game.s.messages.front())
			game.reply(0)
		var elapsed=game.advance(R.OPEN+R.D.END*720-game.s.time)
		if not elapsed and not game.s.messages.size():break
	stage.read_changes()
	check(game.s.ended and game.c.victory==["科技胜利"] and game.c.review==60 and game.c.peak==7,"packaged full winter and receipts")
	if game.s.ended:
		await still("final")
		stage.message_lock=.0
		await click("settled:results")
		await still("scorecard")
		check(stage.desk=="results","review actions")
		print("FINISH | ",game.c.report)

func house_lights(wanted:int)->bool:
	var lit=0
	var total=0
	for id in stage.s.buildings:
		var home=stage.s.buildings[id]
		if home.kind!="house":continue
		total+=1
		if not id in stage.world.forms:return false
		var value=stage.world.forms[id].get_instance_shader_parameter("powered")
		if value==null or absf(value-float(home.warm))>.095:return false
		if value>.905:lit+=1
	print("WINDOWS | ",total," homes | lit ",lit," / ",wanted)
	return total==game.room_goal() and lit==wanted

func finish():
	print("OPENING-CHECK | ",tests.size()," checks | failed ",bad)
	app.ready_to_play=false
	if app.expedition:app.expedition.release();app.expedition=null
	app.speech.exit_voices()
	app.sound.shutdown()
	var tail=Time.get_ticks_msec()+450
	while Time.get_ticks_msec()<tail:await wait_frames(1)
	app.get_tree().quit(0 if bad.is_empty() else 1)
