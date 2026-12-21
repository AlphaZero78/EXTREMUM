extends "res://tests/seventh.gd"
## Each scene uses an ordinary camera and the same weather selector as
## the player. No cinematography overrides, placeholder lights or poses.
func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await frames(9)
	var args=OS.get_cmdline_user_args()
	prefix=args[0] if not args.is_empty() else "v8"
	app.continue_slot=""
	app.ui.title_fade=4.
	await photo("title")
	await click("street")
	var r=app.street
	for id in ["north","saloon","interior","train","boiler","pump","valley","river","school","seventh"]:
		await click("streetcam:"+id)
		r.manual=true
		if id=="saloon":await frames(21)
		await frames(7)
		verify(app.town.env.volumetric_fog_enabled==(not id in ["saloon","interior","seventh"] and app.town.quality==2 and app.town.load_step<2),"volume selection "+id)
		if id=="seventh":
			await photo("transfer",5.74,true)
			await click("streetcam:study_1")
			await photo("clerk",4.52,true)
			await click("streetcam:study_3")
			await photo("ticket",5.74,true)
			continue
		await photo(id,-1.,true)
		if id in ["train","boiler","interior","school","saloon","river"]:
			await click("streetcam:alternative")
			await frames(3)
			await photo(id+"_wide",-1.,true)
		if id in ["north","saloon","pump"]:
			await click("streetcam:near_0")
			r.nearby.age=1.68
			await frames(8)
			await photo("meet_"+id+"0",-1.,true)
			await click("streetcam:near_-1")
		if id=="valley":
			for idx in [1,2,3,0]:
				r.sky(app,idx)
				app.town.weather(app.town.current_weather,true)
				await frames(8)
				await photo("valley_"+str(idx),-1.,true)
	print("LIGHT ",checks," errors ",bad)
	app.stop()
	app.sound.shutdown()
	await create_timer(.25).timeout
	quit(1 if not bad.is_empty() else 0)
