extends "res://tests/release.gd"
## Screen and focus proof for the station, indoor cutaways and dispatch reader.
## Every choice goes through the same hit tests as a live campaign.
func show_panel(tag:String):
	stage=tag
	app.ui.mouse=Vector2(-90,-90)
	app.ui.hover=""
	app.ui.queue_redraw()
	if app.street.active:
		app.street.mask=0.
		app.town.weather(app.town.current_weather,true)
	await frames(3)
	app.ui.letter_started=app.ui.time-.77
	await frames(5)
	var canvas=Rect2(-1,-1,app.ui.size.x+2,app.ui.size.y+2)
	for hit in app.ui.hit_boxes:
		check(canvas.encloses(hit[0]),"outside "+hit[1])
		hits+=1
	var file="res://evidence/v5_"+tag+".png"
	var stats=""
	if app.ui.state=="play" and app.ui.page=="" and not app.g.s.events.is_empty():
		var ui=app.ui
		check(ui.event_room>=ui.event_lines,"overrunning paper")
		stats=" lines %d of %d"%[ui.event_lines,ui.event_room]
	print("v5 ",tag,stats)
	root.get_texture().get_image().save_png(file)

func room(tag:String):
	await click("streetcam:"+tag)
	app.street.clean=true
	if tag=="saloon":
		await frames(34)
		check(app.town.rooms.cast and app.town.rooms.cast.visible_count>=1,"coach has occupants")
	await show_panel(tag)
	app.street.route(app,"alternative")
	await show_panel(tag+"_wide")
	app.street.route(app,"detail")
	await show_panel(tag+"_near")
	app.street.route(app,"detail")
	app.street.route(app,"alternative")
	app.street.clean=false
	app.ui.queue_redraw()
	await frames(5)

func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.continue_slot=""
	app.ui.title_fade=4.0
	await frames(15)
	var args=OS.get_cmdline_user_args()
	if "--indoors" in args or "--all" in args:
		await click("street")
		await click("streetcam:detail")
		await show_panel("north")
		await click("streetcam:detail")
		await room("saloon")
		await room("interior")
		for where in ["boiler","house","pump","train"]:
			app.street.pick(app,where)
			app.street.detail=true
			app.street.clean=true
			await show_panel(where+"_near")
		app.street.detail=false
		app.street.clean=false
		await frames(4)
		await click("streetcam:exit")
	if "--paper" in args or "--all" in args:
		await show_panel("menu")
		await click("new")
		if app.film.playing():app.film.finish()
		await show_panel("arrival")
		await click("decide:0")
		app.ui.narrator=0
		app.town.overview(true)
		await show_panel("map")
		await click("page:tech")
		await show_panel("science")
		await click("back")
		await click("page:council")
		await show_panel("council")
		await click("back")
		await episode("closure")
		await show_panel("decree")
		await click("event_roster")
		await show_panel("people")
		await click("back")
		await click("decide:1")
		app.ui.narrator=0.
		await show_panel("dayafter")
		app.prefs.font=2
		app.settings_apply()
		await episode("last")
		if app.film.playing():app.film.finish()
		await show_panel("last")
		await episode("seven")
		if app.film.playing():app.film.finish()
		await show_panel("seven")
		app.open_title()
		await click("page:chapters")
		await click("tab:1")
		await show_panel("scenes")
		await click("excerpt:invitation")
		for i in 910:
			if app.replay_target=="":break
			await process_frame
		if app.film.playing():app.film.finish()
		await show_panel("tickets")
		app.open_title()
		await click("lesson")
		await show_panel("lesson")
		await click("decide:1")
		await show_panel("lesson_board")
	app.stop()
	app.sound.shutdown()
	await create_timer(.48).timeout
	print("GALLERY hits=",hits," inputs=",presses," issues=",bad)
	quit(1 if bad.size() else 0)
