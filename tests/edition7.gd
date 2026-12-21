extends "res://tests/seventh.gd"
## Final story stills for this cast. Confirm dialogue follows the active
## district and phase and never mutates the campaign, even after replays.
func view(person:String,where:String,clue:String,tag:String):
	var before=hash(app.g.s)
	await click("street")
	await click("streetcam:"+where)
	await click("streetcam:near_"+person)
	var r=app.street.nearby
	verify(r.selected>=0 and r.quote.contains(clue),"line "+where+" / "+clue)
	verify(app.ui.lines_for("“"+r.quote+"”",674,18,app.ui.SERIF).size()<=2,"wrapped "+where)
	r.age=2.13
	await frames(12)
	await photo(tag)
	app.back()
	await frames(2)
	verify(app.street.active and r.selected==-1,"back to street")
	await click("streetcam:exit")
	verify(hash(app.g.s)==before,"inspection cannot change the campaign")

func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	prefix="v7"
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
	print("STORY 0.7 inputs=",presses," hit regions=",hits," checks=",checks," errors=",bad)
	app.stop()
	app.sound.shutdown()
	await create_timer(.34).timeout
	quit(0 if bad.is_empty() else 1)
