extends "res://tests/regional_walk.gd"

func play_shot(id:String,resume:=false):
	if not app.ui.page=="valley_episodes":await mark("settle:episodes",20)
	await mark("episode:"+id+(":resume" if resume else ":start"),18)
	if app.ui.confirm_text!="":await mark("confirm")
	if not app.expedition:guard("entered "+id,false);return
	settle()
	guard("isolated book "+id,a.book.branch==id and not is_same(a.book,app.settlement_book))
	guard("stopped "+id,not a.speed and g.s.messages.is_empty())
	await hold(15)

func home():
	await mark("menu",10)
	await mark("save_title",21)
	guard("back on platform",app.ui.state=="title" and not app.expedition)
	app.settlement_book.scan()
	guard("no main saves created",app.settlement_book.headers.is_empty())

func run():
	folder="res://.work/field15/showcase/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.settlement_book.folder="user://test/episodes15/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.previous=""
	app.settlement_book.scan()
	app.ui.set_meta("measure_typesetting",crops)
	app.ui.title_fade=3.
	await hold(18)
	move(Vector2(142.,482.))
	await mark("settle:episodes",23)
	await photo("00-episodes",7,false)
	guard("six valid records",app.case_shelf.books.size()==6)
	for k in ["frontier","council","lamps","routes","radio","blizzard"]:
		if notes.size():break
		await play_shot(k)
		if notes.size():break
		await photo(k,5,false)
		match k:
			"frontier":
				guard("all eight options",R.A.POST.all(func(key):return g.force_budget(key,"take").why==""))
				await mark("region:boreal",21)
				await photo("01-north",4,false)
				await mark("war:take:boreal:")
				await mark("accept")
				if notes.size():break
				guard("mobilised",g.c.forces==8 and g.c.front.has("boreal"))
				g.advance(4*720)
				a.read_changes()
				await hold(32)
				await photo("02-journey",5,false)
				await mark("menu")
				await mark("manual")
				await hold(10)
				if a.menu:await mark("menu_back")
				var time=g.s.time
				await home()
				if notes.size():break
				await play_shot("frontier",true)
				guard("return to map",g.s.time==time and a.chart.active and a.chart.selected=="boreal" and a.chart.legend=="control" and a.chart.page=="command" and g.c.forces==8)
				await mark("war:return:boreal:")
				await mark("accept")
				g.advance(6*720)
				a.read_changes()
				await hold(15)
				guard("stood down",g.c.forces==0 and g.c.front.is_empty() and not g.c.towns.boreal.rule)
				await mark("menu")
				await mark("load_menu")
				await photo("03-folio",4,false)
				await mark("load:manual")
				await mark("accept",23)
				settle()
				guard("manual chapter kept its directory",g.s.time==time and g.c.forces==8 and a.book.branch=="frontier")
			"council":
				guard("unsigned tickets",g.c.towns.seventh.expanded and not g.c.signed.size())
				await mark("quota:first")
				guard("no mandate for all-local plan",not g.pact_proposal("seventh","first").full)
				await mark("quota:share")
				await mark("pact:sign:seventh:share")
				await mark("accept")
				await hold(19)
				await photo("04-signed",4,false)
				guard("all eighty reserved",g.c.towns.seventh.claim==80 and g.c.towns.seventh.sheltered==0)
			"lamps":
				guard("new expedition",g.s.explored.is_empty() and a.chart.selected=="lodge")
				await mark("launch:lodge:find")
				await photo("05-lamps",6,false)
				guard("residents left",g.s.outbound==3)
			"routes":
				await mark("region:ridge",30)
				await photo("06-supply",7,false)
				guard("operating",g.c.routes.ridge.operating)
			"radio":guard("three years",g.c.shift<2006 and g.c.early>0)
			"blizzard":guard("final autumn",g.c.shift<R.D.SEAL and g.c.flags.ready if g.c.flags.has("ready") else g.c.flags.tested)
		if notes.size():break
		await home()
	print("SHELF ",root.size," ",checks," checks | ",notes," TEXT ",crops)
	if app.expedition:app.open_title()
	app.ready_to_play=false
	await hold(6)
	app.sound.shutdown()
	app.speech.exit_voices()
	a=null;g=null;w=null;h=null;t=null
	var fade=Time.get_ticks_msec()+450
	while Time.get_ticks_msec()<fade:await hold(1)
	app.queue_free()
	await hold(7)
	quit(0 if notes.is_empty() else 1)
