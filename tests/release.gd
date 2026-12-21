extends SceneTree
## Off-screen renderer acceptance run. Commands are sent by the game's event
## handler. No pointer capture, no desktop screenshots, no ordinary save slots.
const Main=preload("res://main.gd")
var app
var stage=""
var bad=[]
var hits=0
var presses=0
var last=""
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")
func frames(n:=3):
	for i in n:await RenderingServer.frame_post_draw
func check(ok:bool,where:String):
	if ok:return
	print("FAILED ",stage,"  ",where)
	bad.append(where)
func snapshot(tag:String):
	stage=tag
	app.ui.hover=""
	app.ui.mouse=Vector2(-100,-100)
	await frames()
	var screen=Rect2(-1,-1,app.ui.size.x+2,app.ui.size.y+2)
	for hit in app.ui.hit_boxes:
		check(screen.encloses(hit[0]),"outside "+hit[1])
		hits+=1
	root.get_texture().get_image().save_png("res://.work/field12/oldrelease/v12_"+tag+".png")
func click(cmd:String):
	await frames(2)
	for j in range(app.ui.hit_boxes.size()-1,-1,-1):
		var hit=app.ui.hit_boxes[j]
		if hit[1]!=cmd:continue
		var pos=hit[0].get_center()
		check(app.ui.hit_at(pos)[1]==cmd,"overlap "+cmd)
		check(not hit[3],"disabled "+cmd)
		var motion=InputEventMouseMotion.new()
		motion.position=pos
		root.push_input(motion,true)
		for v in [true,false]:
			var ev=InputEventMouseButton.new()
			ev.position=pos
			ev.button_index=MOUSE_BUTTON_LEFT
			ev.pressed=v
			root.push_input(ev,true)
		presses+=1
		last=cmd
		await frames(2)
		return
	check(false,"missing "+cmd+" from "+app.ui.page+" after "+last)
func episode(key:String):
	if app.film.playing():app.film.finish()
	app.open_title()
	await click("page:chapters")
	await click("excerpt:"+key)
	for j in 1090:
		if app.replay_target=="":break
		await process_frame
	check(app.g!=null and app.excerpt==key,"excerpt "+key)
	if not app.g:return
	print("Replayed ",key," ",app.g.s.turn," ",app.g.s.events)
func sample(tag:String,amount:int):
	app.ui.status_left=0.
	await frames(24)
	var start=Time.get_ticks_usec()
	var times=[]
	var t0=app.g.s.turn
	for i in amount:
		app.town.goal_yaw+=0.0006
		await RenderingServer.frame_post_draw
		var finish=Time.get_ticks_usec()
		times.append((finish-start)*0.001)
		start=finish
	var avg=times.reduce(func(a,v):return a+v,0.)/amount
	times.sort()
	print("BENCH ",tag," size=",root.size," n=",amount," shift=",t0,"..",app.g.s.turn," fps=%.2f avg=%.2fms p95=%.2fms p99=%.2fms max=%.2fms static=%.1fMB video=%.1fMB"%[1000./avg,avg,times[int(.95*amount)],times[int(.99*amount)],times[-1],Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.,Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.])
func photo_film(tag:String,idx:int,where:String):
	if not app.film.playing():app.film.begin(app,tag,true)
	while app.film.index<idx and app.film.playing():app.film.next()
	app.film.at=2.7
	await snapshot(where)
func to_event():
	var init=app.g.s.turn
	for i in 50:
		if app.g.s.events.size()!=0 or app.g.s.ended:break
		app.advance(false)
	app.refresh(true)
	check(app.g.s.turn>init,"advance")
func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.work/field12/oldrelease/"))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.continue_slot=""
	await frames(55)
	app.ui.title_fade=4.
	await snapshot("menu")
	await click("page:credits")
	await click("listen:edict")
	await snapshot("album")
	await click("album:next")
	check(app.sound.current=="council","album next")
	await click("back")
	await click("new")
	await photo_film("arrival",1,"platform")
	await click("skipfilm")
	await click("decide:0")
	app.ui.narrator=0.
	await click("objective")
	await click("do:transfer:coal,pump")
	await click("inspect:grid")
	await click("do:repair:generator")
	await click("back")
	app.command("step")
	app.command("step")
	await click("objective")
	await click("do:circuit:M")
	await click("do:circuit:L")
	await click("back")
	app.town.overview(true)
	app.command("speed:16")
	await sample("summer",214)
	app.stop()
	await snapshot("summer")
	await click("register")
	await snapshot("population")
	check(app.ui.population.brief.districts.size()==3,"three district rollups")
	await click("tab:1")
	await snapshot("labor")
	await click("tab:3")
	await click("batch:10")
	check(app.ui.population.case_size==10,"batch size")
	await click("tab:4")
	await snapshot("admission")
	await click("back")
	await click("page:supply")
	await snapshot("supply")
	await click("tab:3")
	await snapshot("forecast")
	await click("page:history:4")
	await snapshot("balance")
	await click("sheet:-")
	await click("sheet:+")
	app.clear_panels()
	await click("page:chapters" if app.ui.state=="title" else "page:goals")
	await snapshot("goals")
	app.clear_panels()
	app.open_title()
	await click("page:chapters")
	await snapshot("chapters")
	await episode("closure")
	await photo_film("closure",1,"broadcast")
	await click("skipfilm")
	await snapshot("decree")
	await click("event_roster")
	await snapshot("waiting")
	check(app.g.s.docket.frozen.size()>0 and app.ui.population.brief.shelter==app.g.home_size(app.g.s.docket.waiting),"frozen queue size")
	await click("return_event")
	await click("decide:0")
	to_event()
	await snapshot("white")
	await click("decide:1")
	to_event()
	await click("decide:1")
	to_event()
	await click("decide:1")
	await click("page:region")
	await click("visit:white")
	await snapshot("region")
	await click("page:white")
	await snapshot("neighbor")
	await click("river_families")
	await frames()
	check(app.g.s.white.homes.size()==4 and app.ui.tab==2,"incoming residents by district")
	await episode("pumps")
	await click("decide:0")
	await click("page:council")
	await click("law:L09")
	await snapshot("assembly")
	await episode("summit")
	await snapshot("summit")
	await click("sub:0")
	await click("do:petition:equal")
	await click("decide:1")
	await click("page:region")
	await click("page:summit")
	await click("tab:2")
	await snapshot("timetable")
	await click("waiting:appeals")
	await snapshot("appeal")
	var old=app.g.s.objections
	await click("batch:5")
	await click("do:review_cases:correction:5")
	check(app.g.s.objections<old,"batch correction")
	await snapshot("answer")
	await episode("signed")
	await snapshot("toll")
	await episode("last")
	await click("decide:1")
	app.town.overview(true)
	app.ui.status_left=0.
	await snapshot("city")
	await click("page:tech")
	await click("study:A6")
	await snapshot("science")
	await click("page:school")
	await snapshot("school")
	app.clear_panels()
	await click("page:supply")
	await click("tab:4")
	await snapshot("trial")
	await episode("seven")
	await snapshot("peak")
	await photo_film("seven",0,"blizzard")
	await click("skipfilm")
	await click("decide:1")
	app.town.overview(true)
	await snapshot("snow")
	app.command("speed:16")
	await sample("storm",228)
	app.stop()
	for k in 254:
		if app.g.s.ended:break
		if app.g.s.events.is_empty():app.g.step_shift()
		else:app.g.action("choose","",0)
		app.g.effects.clear()
	app.refresh(true)
	app.end_scene()
	check(app.g.s.wins==["科技胜利"],"finale")
	for i in 4:await photo_film("finish",i,"outro_"+str(i))
	if app.film.playing():app.film.finish()
	await snapshot("conclusion")
	await click("page:history")
	await click("tab:4")
	await snapshot("spring_book")
	await click("sheet:alert-")
	await snapshot("alert")
	app.open_title()
	app.prefs.font=2
	app.settings_apply()
	await click("page:chapters")
	await snapshot("large")
	app.stop()
	app.sound.shutdown()
	await create_timer(.44).timeout
	print("APP RELEASE CHECK buttons=",hits," inputs=",presses," issues=",bad.size())
	print("QA ",bad.slice(0,8))
	quit(1 if bad.size()>0 else 0)
