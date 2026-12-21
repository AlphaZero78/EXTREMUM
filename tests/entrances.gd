extends "res://tests/regional_shelf.gd"

func run():
	folder="res://.work/field15/gates/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.settlement_book.folder="user://test/gates/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.previous=""
	app.settlement_book.scan()
	app.ui.set_meta("measure_typesetting",crops)
	app.ui.title_fade=3.
	await hold(18)
	move(Vector2(142.,482.))
	await photo("00-title",4,false)
	await mark("settle:episodes",22)
	await photo("01-shelf",5,false)
	await play_shot("frontier")
	move(Vector2(28.,385.))
	if not notes.size():
		await photo("02-board",5,false)
		for id in R.A.CITIES:
			if notes.size():break
			await mark("region:"+id,19)
			await mark("gate_closeup",28)
			move(Vector2(57.,488.))
			await photo("03-"+id,3,false)
			guard("focused "+id,a.chart.active and a.chart.selected==id and a.chart.zoom>10. and a.chart.page=="command")
			if id=="basalt":
				await key_local(KEY_TAB)
				await photo("04-valley",3,false)
				guard("hide icons only",a.chart.active and a.hidden and not h.hit_boxes.size())
				await key_local(KEY_TAB)
			await mark("map_all",27)
		if not notes.size():
			await mark("region:seventh",24)
			await mark("war:take:seventh:",19)
			await mark("accept")
			g.advance(4*720)
			a.read_changes()
			a.toast_time=.0
			move(Vector2(60.,500.))
			await photo("05-movement",15,false)
			await mark("war:cease:seventh:")
			await mark("accept")
			g.advance(6*720)
			a.read_changes()
			guard("ceasefire",g.c.peace==1 and g.c.towns.seventh.treaty>g.c.shift and not g.c.towns.seventh.rule)
			await home()
	print("ENTRANCES ",root.size," ",checks," checks | ",notes," TEXT ",crops)
	if app.expedition:app.open_title()
	app.ready_to_play=false
	await hold(6)
	app.sound.shutdown()
	app.speech.exit_voices()
	a=null;g=null;w=null;h=null;t=null
	var tail=Time.get_ticks_msec()+450
	while Time.get_ticks_msec()<tail:await hold(1)
	app.queue_free()
	await hold(6)
	quit(0 if notes.is_empty() else 1)

func key_local(code):
	for down in [true,false]:
		var key=InputEventKey.new()
		key.keycode=code
		key.pressed=down
		root.push_input(key,true)
	await hold(15)
