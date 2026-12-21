extends SceneTree
const Main=preload("res://main.gd")
const D=preload("res://data/catalog.gd")
var app
var errors=0
var record="res://evidence/"
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("go")
func frames(n:int):
	for i in n: await RenderingServer.frame_post_draw
func snap(id:String):
	await frames(3)
	var im=root.get_texture().get_image()
	im.save_png(record+id+".png")
	print("Captured ",id," ",app.ui.hit_boxes.size()," controls")
func go():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await frames(21)
	app.ui.title_fade=3.
	await snap("v2_menu")
	app.command("page:chapters")
	await snap("v2_selection")
	for id in ["closure","pumps","summit","signed","last","seven"]:
		app.command("excerpt:"+id)
		for j in 820:
			await process_frame
			if app.replay_target=="":break
		if app.ui.state!="play" or app.g==null:
			print("FAIL replay ",id," ",app.ui.status_msg)
			errors+=1
			continue
		print("CHAPTER ",id," restored at ",app.g.s.turn," events ",app.g.s.events)
		await snap("v2_"+id)
		if not app.g.s.events.is_empty():
			var pick=0
			while app.g.condition(app.g.s.events[0],pick)!="" and pick<4:pick+=1
			app.command("decide:"+str(pick))
		app.clear_panels()
		if id=="pumps":
			app.command("page:council")
			app.command("law:L09")
			await snap("v2_debate")
		if id=="summit":
			app.command("page:region")
			await snap("v2_region")
		if id=="last":
			app.town.overview(true)
			await snap("v2_city")
			app.command("page:supply:4")
			await snap("v2_forecast")
		if id=="seven":
			app.town.overview(true)
			await frames(12)
			await snap("v2_peak")
			app.town.goal_target=Vector3(6,5.,-52)
			app.town.goal_zoom=58.
			app.town.goal_yaw=0.663
			app.town.goal_pitch=0.42
			app.town.move_camera(0.,true)
			app.ui.hud_visible=false
			await snap("v2_heattrain")
		app.open_title()
		app.command("page:chapters")
		await frames(2)
	print("CHAPTERS END failures=",errors)
	app.sound.shutdown()
	await create_timer(0.25).timeout
	quit(1 if errors else 0)
