extends "res://tests/first_morning.gd"
## Guided recording of the same unmodified play session. The director only
## moves the camera. Assignments, clocks and confirmations go to the viewport.
const R=preload("res://camp/rules.gd")
var trip_session
var w
var s
var game
var prior_cue=""
var capture=""
var phase=""

func panel():
	return app.ui if app.ui.visible or not app.expedition else app.expedition.hud

func tick():
	if bad.size():return
	app._process(STEP)
	panel().queue_redraw()
	if not pointer.hold and pointer.age>1.12:
		pointer.opacity=maxf(0.,pointer.opacity-.12)
		if pointer.opacity==0.:panel().mouse=Vector2(-150.,-150.)
	pointer.age+=STEP
	pointer.queue_redraw()
	if app.expedition and prior_cue!=app.expedition.voice_name:
		prior_cue=app.expedition.voice_name
		if prior_cue!="":print("VO ",frame," ",R.clock(app.expedition.s.time)," ",prior_cue)
	frame+=1
	await RenderingServer.frame_post_draw

func cut(tag:String):
	phase=tag
	var file=ProjectSettings.globalize_path("res://.work/field14/movie/"+tag+".png")
	root.get_texture().get_image().save_png(file)
	print("VIEW ",frame," ",R.date(s.time) if s!=null else "menu"," ",tag)

func action(command:String)->Vector2:
	if not bad.is_empty():return Vector2.ZERO
	for item in panel().hit_boxes:
		if item[1]==command and not item[3]:return item[0].get_center()
	print("MISS ",frame," ",command," at ",s.time if s!=null else 0," visible ",panel().hit_boxes.map(func(i):return i[1]+("!" if i[3] else "")))
	bad.append("miss "+command)
	return Vector2.ZERO

func at(point:Vector2):
	var event=InputEventMouseMotion.new()
	event.position=point
	event.relative=point-pointer.at
	pointer.at=point
	pointer.age=.48
	root.push_input(event,true)

func button(down:bool):
	pointer.hold=down
	pointer.age=0.
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=pointer.at
	event.pressed=down
	root.push_input(event,true)

func glide(target:Vector2,effort:int):
	if bad.size():return
	var begin=pointer.at
	if pointer.opacity<=.05 and target.distance_to(begin)>641.:
		begin=target+Vector2(73.,63.)
	for i in effort:
		pointer.opacity=minf(1.,pointer.opacity+.137)
		at(begin.lerp(target,smoothstep(0.,effort,i+1.)))
		await tick()

func touch(spot:Vector2,hold:=.405,effort:=13):
	if bad.size():return
	await glide(spot,effort)
	button(true)
	await see(.115)
	button(false)
	await see(hold)

func choose(command:String,hold:=.416,effort:=13):
	var pick=action(command)
	if bad.size():return
	print("INPUT ",frame," ",R.clock(s.time) if s!=null else "menu"," ",command)
	await touch(pick,hold,effort)

func key_press(k:int,sec:=.1):
	if not bad.is_empty():return
	for down in [true,false]:
		var event=InputEventKey.new()
		event.keycode=k
		event.pressed=down
		root.push_input(event,true)
	await see(sec)

func to_clock(minute:int,code:int,finish:=true):
	if bad.size() or s.time>=minute:return
	if code:await key_press(code)
	var limit=frame+835
	while s.time<minute and frame<limit and bad.is_empty() and trip_session.speed>0. and not s.messages.size():
		await tick()
	if frame>=limit:bad.append("stalled at "+str(s.time))
	if finish and trip_session.speed>0.:await key_press(KEY_SPACE)

func draw_area(keys:Array):
	var rect=Rect2(w.project(R.point(s.stockpiles[keys[0]].pos)),Vector2.ZERO)
	for id in keys:rect=rect.expand(w.project(R.point(s.stockpiles[id].pos)))
	rect=rect.grow(39.)
	await glide(rect.position,18)
	button(true)
	await glide(rect.end,31)
	await see(.36)
	if keys.has("well"):cut("03-drag")
	button(false)
	await see(1.75)
	var zone=game.zone_of(keys[0])
	if zone=="" or not keys.all(func(k):return game.zone_of(k)==zone):bad.append("wrong area "+str(keys))
	print("ZONE ",frame," ",s.zones," ",game.assigned)

func tour_opening():
	await see(1.1)
	await choose("settle:new",.85,18)
	if bad.size() or not app.expedition:bad.append("no game");return
	trip_session=app.expedition
	s=trip_session.s
	game=trip_session.game
	w=trip_session.world
	for i in R.TOUR.size():
		if s.tour!=i:bad.append("bad tour stage "+str(i));return
		await see(1.77)
		if i in [0,1,3,5]:cut("0"+str(i)+"-tour")
		await see(maxf(.0,trip_session.voice_length-trip_session.voice_clock+.37))
		await key_press(KEY_SPACE,.31)
	await see(1.36)
	cut("01-start")

func get_supplies():
	await choose("hint:pick:well",1.01,16)
	await draw_area(["well","wagon"])
	await choose("hint:toggle",.67)
	await choose("speed:4",.43)
	w.centre(Vector3(19.,.97,-18.),22.)
	app.town.goal_yaw=-.432
	app.town.goal_pitch=.469
	await see(1.78)
	cut("04-water")
	await to_clock(452,0)
	await see(1.16)
	await choose("hint:pick:coal",1.2)
	await draw_area(["coal","wood","metal"])
	await choose("staff",1.25)
	var area=game.zone_of("wood")
	await choose("priority:"+area+":3",1.1)
	cut("05-ranking")
	await choose("priority:"+area+":2",.49)
	await choose("select:station",1.1)
	await choose("lock:station:1",1.22)
	await choose("lock:station:-1",.56)
	await choose("close")
	await key_press(KEY_HOME,1.05)
	await choose("speed:8",.37)
	await to_clock(678,0)
	await choose("goods:timber",1.41)
	cut("06-receipts")
	await see(1.54)
	await choose("close")
	print("AVAILABLE ",s.store)

func house(pos:Vector2i,rotation:int,first:bool):
	if first:await choose("hint:place:house",.28)
	else:
		await choose("build",.48,11)
		await choose("place:house",.21,11)
	await touch(w.project(R.point(pos)),.74,18)
	for i in rotation:await key_press(KEY_F,.374)
	if first:
		cut("07-house")
		await see(.66)
	await choose("order",.69)
	if trip_session.tool!="":bad.append("building order "+str(pos))

func establish():
	await house(Vector2i(3,-15),0,true)
	await house(Vector2i(-3,-15),0,false)
	await house(Vector2i(3,-10),2,false)
	await choose("speed:8",.34)
	w.centre(Vector3(0,.87,-27.74),52.)
	app.town.goal_yaw=.18
	await see(2.19)
	cut("08-worksites")
	await to_clock(846,0)
	if game.count_kind("house")!=3:bad.append("beds "+str(game.beds));return
	await see(1.12)
	await key_press(KEY_HOME,.98)
	await choose("pipes",.731)
	await touch(w.project(R.point(R.GATE)+Vector3.UP*.7),.48)
	await touch(w.project(R.point(Vector2i(3,-13))+Vector3.UP*.7),.58,23)
	cut("09-heat")
	await choose("order",.36)
	await to_clock(s.time+67,KEY_4)
	for index in 2:
		var cold=game.first_cold_home()
		if cold=="":break
		if game.staged("pipe"):await to_clock(s.time+29,KEY_4)
		await see(.27)
		cold=game.first_cold_home()
		if cold=="":break
		await choose("hint:pipe_home:"+cold,1.03)
		await choose("branch",.87)
		await choose("order",.34)
		await to_clock(s.time+53,KEY_4)
	if game.warm_count<72:await to_clock(s.time+42,KEY_3)
	if game.warm_count<72:bad.append("cold "+str(game.warm_count));return
	await key_press(KEY_HOME,.99)
	await choose("layer:heat",1.11)
	cut("10-fed")
	await see(1.54)
	await choose("layer:heat")
	await choose("roads",.679)
	await glide(w.project(R.point(R.GATE)+Vector3.UP*.7),18)
	button(true)
	await glide(w.project(R.point(s.stockpiles.well.door)+Vector3.UP*.7),28)
	button(false)
	await see(.85)
	await choose("order",.66)
	print("EVENING ",R.date(s.time)," ",game.warm_count," ",s.store)

func through_night():
	await to_clock(1029,KEY_3)
	await see(1.11)
	await to_clock(1088,KEY_2,false)
	await to_clock(1224,KEY_3)
	await see(.73)
	await choose("layer:wind",.39)
	await glide(Vector2(.744,.391)*panel().size,22)
	cut("11-wind")
	await see(1.12)
	await choose("layer:temp",.36)
	await glide(w.project(R.point(Vector2i(-3,-15))+Vector3.UP*2.5),25)
	cut("12-heatmap")
	await see(1.18)
	await choose("layer:temp",.26)
	await key_press(KEY_TAB)
	w.centre(Vector3(.4,1.94,-28.),51.)
	app.town.goal_pitch=.476
	app.town.goal_yaw=-.46
	await see(1.43)
	cut("13-night")
	await see(1.4)
	await key_press(KEY_TAB)
	await key_press(KEY_HOME,1.05)
	await to_clock(1800,KEY_5)
	if not "dawn" in s.messages:bad.append("no dawn");return
	await see(2.21)
	cut("14-morning")
	await see(4.2)

func old_works():
	await choose("after_mill",2.5)
	cut("15-mill")
	await choose("restore_mill",1.07)
	await choose("speed:8",.619)
	await to_clock(1901,0,false)
	cut("16-scaffold")
	await key_press(KEY_2,.106)
	await to_clock(2216,0)
	if not s.complete or not s.made:bad.append("not complete");return
	await see(1.31)
	cut("17-arrival")
	await see(6.99)
	await choose("reply:0",.43)
	await key_press(KEY_1)
	await key_press(KEY_TAB)
	w.centre(Vector3(-35.61,3.731,-12.62),32.92)
	app.town.goal_pitch=.337
	app.town.goal_yaw=.46
	await see(1.81)
	cut("18-mill")
	await see(2.21)

func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.work/field14/movie"))
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	root.add_child(app)
	app.set_process(false)
	app.settlement_book.folder="user://test/reel14/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=2.
	var lens=CanvasLayer.new()
	lens.layer=10
	root.add_child(lens)
	pointer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pointer.size=Vector2(4096.,2304.)
	lens.add_child(pointer)
	veil.size=pointer.size
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.add_child(veil)
	for i in 19:
		veil.color=Color(.009,.01,.014,1.-smoothstep(.0,18.,i))
		await tick()
	await tour_opening()
	if not bad.size():await get_supplies()
	if not bad.size():await establish()
	if not bad.size():await through_night()
	if not bad.size():await old_works()
	if bad.size():print("STOPPED AFTER ",phase)
	for j in 39:
		veil.color=Color(.009,.01,.014,smoothstep(.0,38.,j))
		await tick()
	print("LIVE ",root.size," ",frame," frames, status ",bad)
	if trip_session:print("FACTORY ",s.made," ",R.date(s.time)," ",game.warm_count," warm, population ",s.population)
	app.ready_to_play=false
	if app.expedition:app.expedition.release();app.expedition=null
	app.speech.exit_voices()
	app.sound.shutdown()
	await create_timer(.28).timeout
	quit(0 if bad.is_empty() else 1)
