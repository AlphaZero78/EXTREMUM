extends SceneTree
## Offline movie recorder. Uses the production HUD and genuine command histories.
## The only changes during recording are camera, menu, shot lengths and music.
## Run with --fixed-fps 30 --write-movie <file>.avi --resolution 1920x1080
const Main=preload("res://main.gd")
const Pilot=preload("res://tests/pilot.gd")
const RATE=30
const FADE=[5.0,16.8,36.9,42.5,53.8,59.5,63.3,67.6,72.6,76.3,80.35,88.0,91.2,96.2,101.5,107.1]
var app
var curtain
var failed=false
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func check(success:bool,where:String):
	if not success:
		failed=true
		push_error("Capture "+where)
func chapter(which:String):
	if app.film.playing():app.film.finish()
	app.begin_excerpt(which)
	while app.replay_target!="":app.replay_part()
	check(app.excerpt==which,which+" replay")
	print("REEL ",which," shift ",app.g.s.turn," ",app.g.s.events)
	app.ui.hover=""

func silent_title():
	app.open_title()
	# Use the first-run title layout without looking at real local saves.
	app.continue_slot=""
	app.ui.hover=""
func film(kind:String,n:=0):
	app.ui.hud_visible=true
	app.film.begin(app,kind,true)
	for i in n:app.film.next()
	app.film.advance(0.)
func cmd(id:String):
	app.ui.hover=""
	app.command(id)
func station():
	app.town.goal_target=Vector3(-16.,3.6,-55.0)
	app.town.goal_zoom=67.
	app.town.goal_yaw=0.626
	app.town.goal_pitch=0.55
func cut_to_end():
	var pilot=Pilot.new(app.g,"rail")
	while pilot.tick():pass
	check(app.g.s.wins==["科技胜利"],"finish")
	app.refresh(true)
	app.end_scene()
	film("finish")
	for j in 4:app.film.reel[j][4]=[5.,5.3,5.6,5.5][j]

func take(k:int):
	match k:
		131:app.ui.hover=""
		150:
			cmd("new")
			film("arrival")
		504:
			if app.film.playing():app.film.finish()
		567:app.ui.hover="decide:0"
		590:cmd("decide:0")
		624:app.town.goal_yaw=0.45
		679:app.ui.hover="objective"
		704:
			cmd("inspect:grid")
			app.ui.narrator=0.
			app.ui.voice_left=0.
		746:app.ui.hover="do:repair:generator"
		766:cmd("do:repair:generator")
		790,812:cmd("step")
		836:app.ui.hover="do:circuit:M"
		852:cmd("do:circuit:M")
		861:app.ui.hover="do:circuit:L"
		874:
			cmd("do:circuit:L")
			check("L" in app.g.s.set_power,"lighting")
		894:
			cmd("back")
			station()
		896,904,912,921:cmd("step")
		922:check(app.g.s.turn==6 and app.town.train_kind=="cargo","freight")
		939:app.ui.hud_visible=false
		1107:
			app.ui.hud_visible=true
			cmd("page:build")
			cmd("building:pit")
		1142:app.ui.hover="place:pit"
		1156:cmd("place:pit")
		1188:cmd("lot:17")
		1199:cmd("do:zone::2")
		1214:app.ui.hover="confirmplot"
		1231:cmd("confirmplot")
		1233:check(app.g.planned("pit")==1,"mine")
		1275:
			chapter("closure")
			film("closure",1)
			app.film.reel[1][4]=5.6
			app.film.reel[2][4]=5.7
		1614:
			if app.film.playing():app.film.finish()
			app.sound.effect("paper")
		1730:app.ui.hover="decide:0"
		1779:cmd("decide:0")
		1785:
			app.ui.status_left=0.
			cmd("page:goals")
		1899:
			app.clear_panels()
			cmd("page:council")
			cmd("law:L09")
		1971:cmd("law:L02")
		2028:chapter("summit")
		2054:app.ui.hover="sub:2"
		2071:cmd("sub:2")
		2102:app.ui.hover="seat:south:up"
		2111:cmd("seat:south:up")
		2140:cmd("sub:0")
		2153:app.ui.hover="do:petition:equal"
		2178:chapter("signed")
		2289:
			chapter("last")
			cmd("decide:1")
			app.town.overview(true)
			app.ui.status_left=0.
			app.ui.voice_left=0.
			app.town.goal_target=Vector3(-1,6,21)
			app.town.goal_pitch=0.47
			app.town.goal_zoom=111.
			app.town.goal_yaw=0.65
			app.town.ease_speed=0.74
		2411:
			app.town.ease_speed=6.
			chapter("seven")
			film("seven")
		2640:
			if app.film.playing():app.film.finish()
			cmd("decide:1")
			app.ui.status_left=0.
			app.ui.voice_left=0.
			app.town.overview(true)
			cmd("step")
			app.town.weather(app.g.vision(),true)
		2736:cut_to_end()
	if k>934 and k<1107:
		app.town.goal_yaw+=0.0008
		if k>1040:app.town.goal_target.x+=0.25
	if k>2640 and k<2736:
		app.town.goal_zoom-=0.22
		app.town.goal_yaw+=0.0018
	var t=float(k)/RATE
	var alpha=maxf(1.-t/0.84,1.-(112.28-t)/1.3)
	for f in FADE:
		var len=0.32 if f<60. or f>80. else 0.19
		alpha=maxf(alpha,1.-absf(f-t)/len)
	curtain.color=Color(0.015,0.023,0.032,clampf(alpha,0.,1.))
	if k%300==0:print("REEL ",k," ",t,"s")

func run():
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	app.prefs.music=0
	root.add_child(app)
	silent_title()
	var top=CanvasLayer.new()
	top.layer=10
	root.add_child(top)
	curtain=ColorRect.new()
	curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
	curtain.size=Vector2(4200,2600)
	top.add_child(curtain)
	for i in 3373:
		take(i)
		await RenderingServer.frame_post_draw
	app.stop()
	app.sound.shutdown()
	print("REEL END ",("FAIL" if failed else "PASS"),"  ",root.size)
	await create_timer(0.28).timeout
	quit(1 if failed else 0)
