extends "res://tests/edition7.gd"
## One continuous input audit. Includes menu, live story, replies,
## community seating ledger and clean close views from the album.
func show_panel(tag:String):
	app.ui.letter_started=app.ui.time-.75
	await photo(tag)

func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	prefix="v8"
	app.continue_slot=""
	app.ui.title_fade=4.
	await frames(14)
	# A fresh title with no save, then the passenger coach and counter.
	await click("page:settings")
	await photo("display_hd")
	await click("screen:framerate:60")
	await click("screen:apply")
	await click("screen:mode:1")
	await click("screen:apply")
	verify(app.display.end_time>0 and app.ui.status_left==0.,"no stale saved toast in preview")
	await photo("confirm_hd")
	await click("unconfirm")
	await click("back")
	await click("street")
	await photo("platform",-1.,true)
	await click("streetcam:detail")
	await photo("north",-1.,true)
	await click("streetcam:detail")
	await click("streetcam:boiler")
	await click("streetcam:near_0")
	app.street.nearby.age=2.46
	await frames(12)
	await photo("meet_boiler0",-1.,true)
	await click("streetcam:near_-1")
	await click("streetcam:saloon")
	await frames(31)
	await photo("saloon",-1.,true)
	await click("streetcam:alternative")
	await photo("saloon_wide",-1.,true)
	await click("streetcam:detail")
	await photo("saloon_near",-1.,true)
	await click("streetcam:detail")
	for district in ["house","interior","pump","train"]:
		await click("streetcam:"+district)
		if district=="interior":
			await click("streetcam:alternative")
			await photo("interior_wide",-1.,true)
			await click("streetcam:alternative")
		await click("streetcam:detail")
		await photo(district+"_near",-1.,true)
		await click("streetcam:detail")
	await click("streetcam:exit")
	await look()
	check_answers()
	await live()
	app.open_title()
	app.continue_slot=""
	await click("new")
	if app.film.playing():app.film.finish()
	await photo("arrival")
	await click("decide:0")
	if app.film.playing():app.film.finish()
	app.ui.voice_left=0.
	await click("page:tech")
	await click("study:E6")
	await photo("science")
	await click("back")
	app.command("page:history")
	app.command("document:0")
	await photo("record")
	app.clear_panels()
	await frames(4)
	await view("0","north","信号灯","no_power")
	await view("0","pump","人力压水","hand_pump")
	await episode("closure")
	if app.film.playing():app.film.finish()
	await photo("decree")
	await click("event_roster")
	await photo("waiting")
	await click("return_event")
	await click("decide:1")
	if app.film.playing():app.film.finish()
	app.ui.voice_left=0.
	if app.g.s.events.is_empty():
		await view("0","north","退票","frozen")
	else:
		print("Continued letters ",app.g.s.events)
	app.open_title()
	await click("page:chapters")
	await photo("chapters")
	await click("tab:1")
	await show_panel("scenes")
	await click("excerpt:invitation")
	for j in 926:
		if app.replay_target=="":break
		await process_frame
	await show_panel("tickets")
	await click("decide:0")
	if app.film.playing():app.film.finish()
	await click("street")
	await click("streetcam:interior")
	await click("streetcam:detail")
	app.street.clean=true
	await photo("receipt",-1.,true)
	check(app.town.rooms.signature.visible and app.town.rooms.ink_for.begins_with("林梅"),"signed book")
	await click("streetcam:exit")
	await episode("summit")
	await show_panel("summit")
	var regions=app.g.partners()
	var previous=app.g.s.right
	var first=app.ui.seat_sheet.duplicate()
	await click("step_seat:10")
	await click("seat:"+regions[0]+":up")
	await click("step_seat:1")
	await click("seat:"+regions[1]+":down")
	var edited=app.ui.seat_sheet.duplicate()
	var rule=app.ui.proposed_key
	check(edited.local==first.local-9 and edited[regions[0]]==first[regions[0]]+10 and edited[regions[1]]==first[regions[1]]-1,"9 seat transfer")
	await show_panel("compare")
	await click("do:petition:"+rule)
	check(app.g.s.right==previous+edited.local and app.g.s.events.front().begins_with("petition"),"custom round signed")
	await show_panel("petition")
	await click("decide:1")
	await episode("seven")
	if app.film.playing():app.film.finish()
	await show_panel("seven")
	print("STORY 0.8 inputs=",presses," hit regions=",hits," checks=",checks," errors=",bad)
	app.stop()
	app.sound.shutdown()
	await create_timer(.34).timeout
	quit(0 if bad.is_empty() else 1)
