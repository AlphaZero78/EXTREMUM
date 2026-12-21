extends SceneTree
## QA harness, uses the same cutscene controller and choice paths as the release.
const Main=preload("res://main.gd")
const Pilot=preload("res://tests/pilot.gd")
var app
var failure=[]
var stage_key="begin"
var buttons=0
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")
func tick(n:int=1):
	for j in n:await RenderingServer.frame_post_draw
func check(text:String,ok:bool):
	if not ok:
		failure.append(text)
		print("FAIL ",text)
func shot(key:String):
	stage_key=key
	await tick(3)
	var path="res://evidence/"+key+".png"
	root.get_texture().get_image().save_png(path)
	audit()

func audit():
	var win=Rect2(Vector2(-0.5,-0.5),app.ui.size+Vector2.ONE)
	for item in app.ui.hit_boxes:
		var r=item[0]
		if not win.encloses(r):
			check("outside: "+stage_key+" "+item[1]+" "+str(r),false)
		buttons+=1

func input_at(cmd:String,up:bool=true):
	await tick(2)
	var hit=app.ui.hit_boxes.filter(func(m):return m[1]==cmd)
	if hit.is_empty(): check(stage_key+" missing "+cmd+" on "+app.ui.page,false);return
	var r=hit.back()[0]
	var event=InputEventMouseMotion.new()
	event.position=r.get_center()
	root.push_input(event,true)
	for key in [true,false]:
		var ev=InputEventMouseButton.new()
		ev.position=r.get_center()
		ev.pressed=key
		ev.button_index=MOUSE_BUTTON_LEFT
		root.push_input(ev,true)
	await tick(2)

func quit_after_run():
	app.stop()
	app.sound.shutdown()
	await create_timer(.3).timeout
	print("UI_AUDIT hits ",buttons," faults ",failure.size())
	quit(1 if failure.size()>0 else 0)

func run():
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("enable_films",true)
	root.add_child(app)
	await tick(28)
	app.ui.title_fade=3.0
	await shot("live_00")
	await input_at("new")
	await tick(6)
	app.film.at=3.4
	await shot("live_01")
	app.film.next()
	app.film.at=2.6
	await shot("live_02")
	await input_at("skipfilm")
	await input_at("decide:0")
	app.ui.narrator=0.0
	await shot("live_03")
	await input_at("stock:coal")
	await shot("live_04")
	await input_at("back")
	await input_at("page:build")
	await input_at("building:pit")
	await input_at("place:pit")
	app.town.move_camera(1.,true)
	await tick(2)
	await input_at("lot:17")
	await input_at("do:zone::2")
	await shot("live_05")
	await input_at("confirmplot")
	for j in range(13):
		if app.g.s.events.is_empty():app.advance(false)
	app.refresh(true)
	await input_at("decide:1")
	for j in range(24):
		if app.g.s.events.is_empty():app.advance(false)
	app.refresh(true)
	app.clear_panels()
	for tag in ["page:supply:0","page:supply:1","page:supply:2","page:supply:3","page:supply:4","page:supply:5","page:settings:1","page:guide","page:history:3","page:register","page:council:2","page:control","page:goals","page:school","page:tech","page:forum","page:region","page:forecast"]:
		app.clear_panels()
		app.command(tag)
		await tick(3)
		stage_key=tag
		audit()
		if tag in ["page:supply:5","page:tech","page:goals","page:register"]:await shot("live_"+tag.replace(":","_"))
	app.clear_panels()
	app.command("layer:heat")
	app.town.move_camera(1,true)
	await shot("live_heat")
	app.open_title()
	app.command("page:chapters")
	app.command("excerpt:seven")
	for j in 900:
		await process_frame
		if app.replay_target=="":break
	if not app.g:
		check("replay",false)
		await quit_after_run()
		return
	app.film.at=3.
	app.town.train_time=8.
	await shot("live_06")
	if app.film.playing():app.film.finish()
	app.command("decide:1")
	app.town.overview(true)
	app.ui.status_left=0
	await shot("live_07")
	var pilot=Pilot.new(app.g,"rail")
	while pilot.tick(): pass
	check("final campaign qualified",app.g.s.wins==["科技胜利"])
	app.refresh(true)
	app.end_scene()
	var i=0
	while app.film.playing():
		app.film.at=3.0
		await shot("live_end_"+str(i))
		app.film.next()
		i+=1
	await shot("live_end")
	await input_at("review")
	await shot("live_archive")
	await quit_after_run()
