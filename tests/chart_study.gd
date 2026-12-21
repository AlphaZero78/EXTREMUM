extends "res://tests/cinematography.gd"
const Driver=preload("res://tests/valley_player.gd")
var reach=Driver.new()
var save_loc=""
var shift0=0

func mark(code:String,n:=15):
	if notes.size():return
	await tap(code)
	await hold(n)
	if notes.size():print("WANTED ",code," available ",h.hit_boxes.map(func(r):return r[1]+("!" if r[3] else "")))

func arrive():
	app.begin_settlement("new")
	t=app.town
	a=app.expedition
	h=a.hud
	g=a.game
	w=a.world
	a.walk_tour(R.TOUR.size())
	a.silence(true)
	move(Vector2(879.,589.))
	await hold(14)
	h.set_meta("measure_typesetting",{})
	await mark("trips",27)
	await photo("01-out",4,false)
	await mark("region:lodge",25)
	move(Vector2(667.,705.))
	await photo("02-east",8,false)
	await mark("launch:lodge:find",26)
	if g.s.survey.is_empty():notes.append("party missing")
	await photo("03-road",3,false)
	await mark("city",17)
	var saved=a.book.folder
	if not a.save_progress("manual"):notes.append("save")
	app.begin_settlement("manual")
	h=app.expedition.hud
	if app.expedition.s.survey.get("id","")!="lodge":notes.append("survey reload")
	if saved!=app.expedition.book.folder:notes.append("save folder")
	await hold(12)

func sample_from(tick:int,policy:String):
	reach.info=false
	reach.prepare(policy)
	reach.opening()
	reach.play_to(tick)
	if reach.errors or reach.s.ended:notes.append("driver")
	if not app.settlement_book.put("manual",reach.s):notes.append("manual save")
	app.begin_settlement("manual")
	a=app.expedition
	g=a.game
	t=app.town
	h=a.hud
	w=a.world
	shift0=a.game.c.shift
	a.silence(true)
	a.toast_time=0.
	h.set_meta("measure_typesetting",{})
	move(Vector2(740.,605.))
	await hold(25)

func map_site():
	await photo("04-valley",7,false)
	await mark("trips",20)
	await mark("map_all",25)
	move(Vector2(72.,505.))
	await photo("05-chart",10,false)
	await mark("region:seventh",25)
	await photo("06-city",6,false)
	await mark("sheet_at:command",15)
	await photo("07-rule",5,false)
	await mark("sheet_at:link",13)
	await photo("08-way",6,false)
	await mark("city",22)
	print("CROP ",h.get_meta("measure_typesetting"))

func run():
	var opts=OS.get_cmdline_user_args()
	var args=opts[0] if opts.size() else "study"
	folder="res://.work/field15/"+args+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.settlement_book.folder="user://test/horizon/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=3.
	await hold(14)
	if not "late" in opts:await arrive()
	if not notes.size() and not "first" in opts:
		await sample_from(544,"rule")
		await map_site()
	app.open_title()
	await hold(7)
	print("ATLAS RESULT ",root.size," ",notes)
	app.ready_to_play=false
	app.sound.shutdown();app.speech.exit_voices()
	await hold(6)
	app.queue_free()
	await hold(4)
	quit(0 if notes.is_empty() else 1)
