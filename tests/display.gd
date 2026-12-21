extends "res://tests/release.gd"
## One isolated input and windows pass. The game never sets focus, jumps
## the mouse, changes desktop resolution or uses a real preferences file.
var checks=0
func expect(ok,what):
	checks+=1
	check(ok,what)

func point(p):
	var event=InputEventMouseMotion.new()
	event.position=p
	root.push_input(event,true)

func press(key):
	var event=InputEventKey.new()
	event.keycode=key
	event.pressed=true
	root.push_input(event,true)
	event.pressed=false
	root.push_input(event,true)

func record(tag):
	stage=tag
	point(Vector2(6,6))
	await frames(4)
	var screen=Rect2(Vector2(-1,-1),app.ui.size+Vector2(2,2))
	for item in app.ui.hit_boxes:
		expect(screen.encloses(item[0]),"out of bounds "+item[1])
	root.get_texture().get_image().save_png("res://evidence/v8_"+tag+".png")

func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.continue_slot=""
	app.ui.title_fade=4.
	await frames(9)
	expect(app.ui.hover=="","unselected on boot")
	var first=app.ui.hit_boxes[0][0].get_center()
	point(first)
	expect(app.ui.hover=="new","hover start")
	point(Vector2(20,18))
	press(KEY_ENTER)
	expect(app.ui.hover=="" and app.ui.state=="title" and not app.film.playing(),"empty Enter")
	await record("title")
	press(KEY_DOWN)
	expect(app.ui.hover=="new","explicit keyboard input")
	press(KEY_DOWN)
	expect(app.ui.hover=="lesson","keyboard navigation")
	point(Vector2(10,6))
	app.continue_slot="sample"
	await frames(2)
	press(KEY_ENTER)
	expect(app.ui.hover=="" and app.ui.state=="title","save present, blank")
	await record("continue")
	await click("page:settings")
	app.set_meta("test_window",true)
	print("SCREEN monitor ",app.display.monitor," work ",app.display.usable," client ",root.size," trim ",app.display.trim)
	await record("settings")
	press(KEY_DOWN)
	expect(app.ui.hover=="tab:0","settings focus starts on active tab")
	press(KEY_RIGHT)
	press(KEY_ENTER)
	await frames(3)
	expect(app.ui.tab==1,"keyboard tab change")
	press(KEY_LEFT)
	press(KEY_ENTER)
	await frames(3)
	expect(app.ui.tab==0,"keyboard tab return")
	await click("screen:picker")
	await record("resolutions")
	press(KEY_ESCAPE)
	expect(not app.display.picker and app.ui.page=="settings","close picker")
	await click("screen:mode:2")
	await click("screen:step:-1")
	var chosen=app.display.resolution()
	expect(chosen.y<app.display.monitor.y and absf(float(chosen.x)/chosen.y-float(app.display.monitor.x)/app.display.monitor.y)<.002,"fullscreen ratio")
	await record("fullscreen")
	if "--check-fullscreen" in OS.get_cmdline_user_args():
		var start_size=root.size
		var start_pos=root.position
		var original_monitor=app.display.monitor
		# Keep the physical desktop available to its owner throughout.
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH,true)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		app.display.change("adaptive",0)
		app.command("screen:apply")
		await frames(4)
		var raster=Vector2i((Vector2(root.size)*root.scaling_3d_scale).round())
		print("FULL mode ",root.mode," output ",root.size," 3D ",raster," target ",chosen)
		expect(root.mode==Window.MODE_FULLSCREEN and root.size==original_monitor,"desktop fullscreen")
		expect(raster==chosen,"actual full render cap")
		expect(DisplayServer.screen_get_size()==original_monitor,"desktop size unchanged")
		press(KEY_ENTER)
		await frames(2)
		press(KEY_F11)
		root.position=start_pos
		await frames(5)
		expect(root.mode==Window.MODE_WINDOWED and root.size==start_size,"F11 returns to original client size")
		print("RESTORE ",root.mode," ",root.size)
		app.command("screen:adaptive")
		app.command("screen:apply")
		await frames(4)
		app.command("screen:mode:2")
		app.command("screen:step:1")
		await frames(2)
	var copy=app.display.draft.duplicate()
	copy.full_height=root.size.y/2
	expect(is_equal_approx(app.display.draw_scale(copy,root),.5),"full 3D cap")
	if app.display.changed(app.prefs):await click("screen:reset")
	await click("tab:1")
	await click("vol:volume:-5")
	expect(app.prefs.volume==85,"volume changed")
	await record("sound")
	await click("tab:2")
	await record("keys")
	await click("tab:0")
	var previous=root.size
	var target=Vector2i(1280,720) if 1280<previous.x else Vector2i(1024,576)
	if target not in app.display.sizes:target=app.display.sizes[0]
	var idx=app.display.sizes.find(target)
	await click("screen:picker")
	await click("screen:size:"+str(idx))
	await click("screen:framerate:60")
	await click("screen:antialias:4")
	await click("screen:adaptive")
	await click("screen:sync")
	await click("screen:apply")
	await record("preview")
	print("PREVIEW target ",target," client ",root.size," logical ",app.ui.size," AA ",root.msaa_3d," fps ",Engine.max_fps," vsync ",DisplayServer.window_get_vsync_mode())
	expect(root.size==target and app.display.end_time>0,"physical window and deadline")
	expect(not app.prefs.sync and Engine.max_fps==60 and root.msaa_3d==Viewport.MSAA_4X and root.scaling_3d_scale==1.,"live render settings")
	var cfg=ConfigFile.new()
	expect(cfg.load(app.controls_path())==OK and cfg.get_value("preferences","resolution",null)==previous,"preview not saved")
	press(KEY_ESCAPE)
	await frames(4)
	expect(root.size==previous and app.display.end_time==0 and app.prefs.sync and app.prefs.adaptive,"Esc rolled back")
	await click("screen:mode:1")
	await click("screen:apply")
	expect(root.borderless and app.display.end_time>0,"borderless")
	app.display.end_time=Time.get_ticks_msec()-1
	await frames(5)
	expect(not root.borderless and root.size==previous and app.ui.confirm_text=="","timed recovery")
	await click("screen:picker")
	await click("screen:size:"+str(app.display.sizes.find(target)))
	await click("screen:font:2")
	await click("screen:apply")
	await click("confirm")
	await frames(3)
	expect(root.size==target and app.display.end_time==0 and root.content_scale_size==Vector2i(1600,900),"accepted")
	app.prefs.resolution=Vector2i.ZERO
	app.prefs.font=1
	app.load_preferences()
	expect(app.prefs.resolution==target and app.prefs.font==2,"disk round trip")
	await click("back")
	expect(app.ui.hover=="" and app.ui.page=="","no stale highlight")
	await record("small")
	print("DISPLAY ",checks," checks, ",presses," clicks. Failures ",bad)
	app.sound.shutdown()
	quit(0 if bad.is_empty() else 1)
