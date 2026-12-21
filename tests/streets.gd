extends "res://tests/release.gd"
## Test the street renderer at eye height without storing preferences or progression.
func pose(id:String,plate:int,clean:bool):
	app.street.clean=clean
	app.street.pick(app,id)
	if plate!=app.street.weather_id:app.street.sky(app,plate)
	app.street.mask=0.0
	for i in 4:app.town.advance(0.11,0.)
	await frames(4)

func proof(id:String):
	await frames(3)
	var folder="evidence/" if "--proof" in OS.get_cmdline_user_args() else ".work/"
	var fname="v4_"+id
	root.get_texture().get_image().save_png("res://"+folder+fname+".png")
	print("FRAME ",id," draw ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prim ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func run():
	var quick="--survey" in OS.get_cmdline_user_args()
	var study="--study" in OS.get_cmdline_user_args()
	var started=Time.get_ticks_usec()
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.continue_slot=""
	await frames(4)
	print("BOOT ms ",int((Time.get_ticks_usec()-started)/1000))
	app.ui.title_fade=4.0
	await proof("title")
	await click("street")
	check(app.street.active and app.street.preview,"entered preview")
	await pose("north",0,false)
	await proof("platform")
	if study:
		await click("streetcam:detail")
		check(app.street.detail,"detail toggle")
		app.ui.hover=""
		for where in app.street.IDS:
			await pose(where,0 if where in ["north","house","boiler"] else 1,where!="north")
			app.town.weather(app.town.current_weather,true)
			if where=="school":await frames(12)
			await proof("close_"+where)
		app.street.clean=false
		await frames(5)
		await click("streetcam:detail")
		check(not app.street.detail,"detail return")
		await pose("mill",1,true)
		await proof("mill")
		await pose("valley",1,true)
		await proof("valley")
		await pose("signal",1,true)
		await proof("signal")
		await pose("house",0,false)
		await frames(6)
		await click("streetcam:exit")
		check(app.ui.state=="title" and not app.street.active,"exit close-ups")
		app.stop()
		app.sound.shutdown()
		await create_timer(.48).timeout
		print("MACRO CHECK presses=",presses," problems=",bad)
		quit(1 if bad.size()>0 else 0)
		return
	await click("streetcam:train")
	await pose("train",0,true)
	await proof("engine")
	app.town.set_train("heat",true,true)
	await pose("valley",0,true)
	await proof("valley_night")
	app.street.weather_id=1
	app.street.sky(app,1)
	app.town.weather(app.town.current_weather,true)
	for id in (["house","valley","river","mill"] if quick else ["north","train","signal","house","school","hall","pump","boiler","mill","river","valley"]):
		await pose(id,1,true)
		await proof(id)
	if not quick:
		app.street.architecture=true
		for id in ["north","train","house","hall","school","pump","boiler","mill","river","valley"]:
			await pose(id,1,true)
			await proof("detail_"+id)
		app.street.architecture=false
		app.street.sky(app,2)
		app.town.weather(app.town.current_weather,true)
		for id in ["north","train","house","boiler","river","pump","hall","mill"]:
			await pose(id,2,true)
			await proof("snow_"+id)
		app.street.sky(app,3)
		app.town.weather(app.town.current_weather,true)
		await pose("north",3,false)
		await click("streetcam:dispatch")
		await click("streetcam:refresh")
		check(app.street.weather_id==0,"cycle lighting")
		app.street.clean=true
		await frames(5)
		app.street.clean=false
		await click("streetcam:exit")
		check(app.ui.state=="title" and not app.street.active,"return menu")
		await click("new")
		await click("decide:0")
		app.ui.narrator=0.0
		var prior=hash(app.g.s)
		await click("street")
		await click("streetcam:house")
		await frames(38)
		await proof("visit")
		await click("streetcam:exit")
		check(hash(app.g.s)==prior,"visit is read-only")
		await episode("last")
		app.command("decide:1")
		app.town.overview(true)
		app.ui.status_left=0
		await proof("town")
	app.stop()
	app.sound.shutdown()
	await create_timer(.48).timeout
	print("STREET CHECK presses=",presses," problems=",bad)
	quit(1 if bad.size()>0 else 0)
