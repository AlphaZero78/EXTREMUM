extends "res://tests/release.gd"
## End-to-end city controls use real hit rectangles and viewport events.
## Simulated input stays inside this process. No real pointer, saves or prefs.
var root_path="res://.work/field12/controls/"
var only=""
var tested=0
var moves=0
var drags=0
var suffix=""

func expect(ok:bool,label:String):
	tested+=1
	check(ok,label)
	if not ok:
		print("AT ",app.ui.page," ",app.dial()," guide=",app.g.s.live.guide if app.practice else "")
		print("HITS ",app.ui.hit_boxes.map(func(q):return q[1]).slice(0,41))

func tap(code:Key,shift:=false):
	for on in [true,false]:
		var input=InputEventKey.new()
		input.keycode=code
		input.physical_keycode=code
		input.shift_pressed=shift
		input.pressed=on
		root.push_input(input,true)
	moves+=1
	await frames(3)

func snap(name_tag:String,n:=3):
	stage=name_tag
	app.ui.hover=""
	app.ui.mouse=Vector2(-120.,-120.)
	app.ui.queue_redraw()
	await frames(n)
	var view=Rect2(-1.,-1.,app.ui.size.x+2.,app.ui.size.y+2.)
	for item in app.ui.hit_boxes:
		expect(view.encloses(item[0]),"offscreen "+item[1])
		hits+=1
	var path=root_path+"v12_"+name_tag+suffix+".png"
	expect(root.get_texture().get_image().save_png(path)==OK,"image "+name_tag)
	print("VIEW ",name_tag," ",app.ui.state,"/",app.ui.page," ",app.dial()," ",app.g.s.live.guide.get("at",-1) if app.practice else -1," active=",app.is_moving())

func swipe():
	var v=app.ui.size
	var begin=v*Vector2(.562,.666)
	var before=app.town.goal_target
	for move in 8:
		if move==0 or move==7:
			var e=InputEventMouseButton.new()
			e.position=begin+Vector2(15.,8.)*(6 if move else 0)
			e.button_index=MOUSE_BUTTON_LEFT
			e.pressed=move==0
			root.push_input(e,true)
		else:
			var event=InputEventMouseMotion.new()
			event.relative=Vector2(15.,8.)
			event.position=begin+event.relative*move
			event.button_mask=MOUSE_BUTTON_MASK_LEFT
			root.push_input(event,true)
		await frames(1)
	drags+=1
	expect(before.distance_to(app.town.goal_target)>1.,"left drag pans the camera")
	expect(app.drag==0 and not app.left_down,"left release clears capture")

func settings():
	await click("page:settings")
	await click("tab:2")
	await click("bind:page:build")
	expect(app.ui.keypad=="page:build","full command identifier")
	await tap(KEY_K)
	expect(app.shortcuts["page:build"]==KEY_K and not app.shortcuts.has("page"),"write building key")
	var prefs=ConfigFile.new()
	expect(prefs.load(app.controls_path())==OK and prefs.get_value("keys","page:build",0)==KEY_K,"persist on the test account")
	await click("bind:page:region")
	await tap(KEY_K)
	expect(app.ui.confirm_text!="" and app.shortcuts["page:region"]==KEY_M,"confirm occupied")
	await snap("exchange")
	await tap(KEY_ESCAPE)
	expect(app.shortcuts["page:build"]==KEY_K and app.shortcuts["page:region"]==KEY_M,"swap cancelled")
	await click("bind:page:build")
	await tap(KEY_R)
	await click("confirm")
	expect(app.shortcuts["page:crew"]==KEY_K and app.shortcuts["page:build"]==KEY_R,"swap kept")
	await click("bind:page:tech")
	await tap(KEY_SHIFT)
	expect(app.ui.keypad=="page:tech","reserved modifier rejected")
	await tap(KEY_ESCAPE)
	expect(app.ui.keypad=="" and app.ui.page=="settings","cancel only capture")
	await click("bind:flip:full")
	await tap(KEY_F10)
	expect(app.shortcuts["flip:full"]==KEY_F10,"full screen command saved")
	await click("keys_default")
	await snap("bindings")
	await click("sub:1")
	await click("bind:move_w")
	await tap(KEY_K)
	expect(app.shortcuts.move_w==KEY_K,"camera keys editable")
	await click("keys_default")
	expect(app.shortcuts==app.DEFAULT_KEYS,"reset committed")
	await snap("camera")
	await click("back")
	await click("page:credits")
	await snap("album")
	await click("listen:cup")
	expect(app.sound.ALBUM[app.sound.album_index]=="cup","music and notes synchronized")
	await snap("water_music")
	await click("page:voices")
	await snap("archive")
	await click("back")
	await click("back")

func guided(step_index:int,cap:int=470):
	for i in cap:
		if app.g.s.live.guide.at==step_index or not app.running:break
		await frames(1)
	expect(app.g.s.live.guide.at==step_index,"expected tutorial step "+str(step_index))
	if not bad.is_empty():return
	await frames(3)

func learn():
	await click("tutorial")
	await snap("intro")
	await click("teach:begin")
	if app.ui.confirm_text!="":await click("confirm")
	if not app.g or not app.practice:
		expect(false,"practice started")
		return
	await snap("letter",11)
	await click("decide:0")
	await snap("welcome",14)
	var time0=app.clock_minutes()
	await swipe()
	expect(app.clock_minutes()==time0 and app.ui.page=="","dragging is not a click")
	if not bad.is_empty():return
	await snap("where",12)
	await click("inspect:pump")
	await snap("pump",25)
	await click("do:transfer:coal,pump")
	expect(app.g.s.jobs.water==4 and app.g.at_work("water")==3,"crew en route")
	await frames(25)
	await click("toggle")
	await snap("walk",118)
	var worker=app.g.crew_at("pump").back()
	var before=app.g.position_of(worker,app.g.time_now())
	expect((before-Vector2(worker.at)).length()>1. and not worker.trip.is_empty(),"actual work party moved")
	expect(app.g.s.stock.water<4800 and app.g.s.turn==0,"actual intraday water change")
	await click("follow:"+str(worker.uid))
	expect(app.following==worker.uid,"follow selected resident")
	await snap("following",46)
	await click("unfollow")
	await guided(4)
	if not bad.is_empty():return
	await snap("road_begin",13)
	await click("roads")
	await frames(22)
	await click("route:pin_grid")
	await click("route:pin_pump")
	await snap("road_plan")
	if not bad.is_empty():return
	await click("route:confirm")
	await click("toggle")
	await snap("road_works",45)
	await guided(6)
	if not bad.is_empty():return
	expect(app.g.s.live.paved>0 and app.town.boardwalk.runs.size()==1,"street mesh built")
	await snap("road_done",25)
	await click("inspect:grid")
	await click("do:repair:generator")
	await click("speed:4")
	await snap("repair",50)
	await guided(8)
	if not bad.is_empty():return
	await snap("electric",10)
	await click("do:circuit:M")
	await click("do:circuit:L")
	await click("speed:16")
	await guided(10)
	if not bad.is_empty():return
	expect(app.g.flag("first_delivery") and app.g.s.turn==6,"third night coal delivery")
	await snap("coal",25)
	await click("page:build")
	await snap("construction")
	await click("building:grain")
	await click("place:grain")
	await frames(37)
	await click("lot:5")
	await snap("plot")
	await click("confirmplot")
	expect(app.g.s.live.guide.at==11 and app.g.planned("grain")==1,"guided project")
	await snap("learned",12)
	if not bad.is_empty():return
	await click("layer:wind")
	expect(app.g.s.live.guide.at==12 and app.lens.quiver.visible,"wind selected during lesson")
	await snap("learn_wind",19)
	await click("page:forecast")
	await snap("detour")
	await click("teach:return")
	expect(app.ui.layer=="wind" and app.ui.page=="" and app.g.s.live.guide.at==12,"return to interrupted teaching")
	await click("layer:temp")
	await snap("learn_temp",12)
	await click("layer:heat")
	expect(app.g.s.live.guide.at==14 and app.ui.layer=="heat","inspection target after selecting heat")
	await snap("learn_heat",22)
	await click("inspect:west")
	expect(app.g.s.live.guide.at==15 and app.ui.selected=="west","look up home delivery")
	await snap("learn_west",29)
	await click("inspect:pipe")
	expect(app.g.s.live.guide.at==16 and app.ui.selected=="pipe","trace to pipe")
	await snap("learn_pipe",28)
	await click("teach:next_lesson")
	await click("stock:food")
	expect(app.g.s.live.guide.at==18 and app.ui.page=="supply","supply ledger")
	await snap("learn_ledger",4)
	await click("tab:7")
	expect(app.g.s.live.guide.at==19,"seasons")
	await snap("learn_seasons",4)
	await click("teach:studies")
	expect(app.ui.page=="tech" and app.g.s.live.guide.at==20,"reach study plan")
	await snap("learn_tech",4)
	await click("do:course:D2")
	expect(app.g.s.studies==["D1"] and app.g.s.live.guide.at==21,"research prerequisites")
	await snap("learn_plan",4)
	await click("study:D1")
	await snap("learn_progress",3)
	await click("teach:plans")
	expect(app.ui.page=="goals" and app.ui.missions.subject=="food" and app.g.s.live.guide.at==23,"read task")
	await snap("learn_goals",6)
	await click("teach:keep_food")
	await frames(8)
	expect(app.g.s.services.get("pin","")=="food","pin saves preference")
	expect(app.is_moving(),"play continues")
	await tap(KEY_ESCAPE)
	await click("title")
	if app.ui.confirm_text!="":await click("confirm")
	expect(app.g==null and app.continue_slot!=app.practice_slot or app.g==null and not app.practice,"practice is separate")
	await click("tutorial")
	await click("teach:resume")
	expect(app.g!=null and app.practice and app.g.planned("grain")==1,"practice resumed")
	app.open_title()
	await frames(5)

func free_city():
	await click("new")
	await click("decide:0")
	var g=app.g
	if not g:
		expect(false,"campaign")
		return
	await frames(19)
	expect(app.is_moving() and app.clock_minutes()>0,"runs after first decision")
	await snap("town")
	for place in ["pump","mill"]:
		var worker=g.crew_at(place).front()
		if place=="pump":await click("inspect:"+place)
		else:
			await tap(KEY_R)
			await click("crew_site:"+place)
		await click("follow:"+str(worker.uid))
		expect(app.following==worker.uid and app.is_moving(),"follow time")
		await snap("working" if place=="pump" else "mending",59)
		var entry=app.town.people.duty.leaders[worker.uid]
		var actor=app.town.people.units[app.town.people.DUTY.size()+entry].body
		expect(actor.work_action==worker.job and actor.layer==0,"physical workplace "+place)
		var grip=actor.work_contact
		var hand=actor.get_bone_global_pose(12 if actor.tool_hand==0 else 15)
		var contact=hand*Vector3(.018 if actor.tool_hand==0 else -.018,-.093,-.008)
		print("TOOL ",place," worker=",actor.name," base=",actor.position," arm=",actor.tool_hand," contact gap mm=",snappedf(grip.distance_to(contact)*1000,.01))
		expect(grip.distance_to(contact)<.036,"glove on tool "+place)
		await frames(18)
		expect(grip.distance_to(actor.work_contact)>.003,"moving handle "+place)
		if place=="pump":
			await click("page:crew")
			await snap("crew")
			await click("register")
			await click("tab:1")
			await snap("staffing")
			expect(app.ui.population.brief.districts.size()==3 and app.ui.tab==1,"worker to town employment")
			await click("crew_site:pump")
			await click("follow:"+str(worker.uid))
		await click("unfollow")
		if not bad.is_empty():return
	var early=app.clock_minutes()
	await click("page:crew")
	await snap("staff",7)
	await click("tab:1")
	await snap("workplaces",5)
	await click("more")
	expect(app.ui.index==1,"last workplaces accessible")
	await click("prev")
	await click("tab:2")
	expect(app.ui.tab==2,"filter unstaffed sites")
	await click("tab:1")
	await click("do:assign:coal:-1")
	await click("do:assign:pump:1")
	expect(g.crew_at("pump").size()==4 and g.crew_at("coal").size()==3,"reassign one team at two different worksites")
	await snap("workplace_walk",2)
	await click("tab:0")
	await click("back")
	expect(app.clock_minutes()>early and app.running,"work does not pause")
	early=app.clock_minutes()
	await click("inspect:grid")
	await click("do:repair:generator")
	await frames(3)
	expect(app.clock_minutes()>early and app.running,"repair does not pause")
	await click("back")
	await tap(KEY_SPACE)
	early=app.clock_minutes()
	var stock=g.s.stock.duplicate()
	await frames(9)
	expect(app.clock_minutes()==early and g.s.stock==stock,"manual pause")
	await tap(KEY_R)
	await click("formation:map")
	await snap("commute",28)
	await tap(KEY_ESCAPE)
	var incoming=g.crew_at("pump").back()
	if not incoming.trip.is_empty():
		await click("inspect:pump")
		await click("follow:"+str(incoming.uid))
		await tap(KEY_SPACE)
		await snap("journey",68)
		await tap(KEY_SPACE)
		await click("unfollow")
	await tap(KEY_B)
	await snap("build")
	await tap(KEY_ESCAPE)
	await tap(KEY_SPACE)
	early=app.clock_minutes()
	await click("pause")
	await frames(8)
	expect(not app.is_moving(),"pause menu")
	var frozen=app.clock_minutes()
	await frames(7)
	expect(app.clock_minutes()==frozen,"menu clock")
	await click("back")
	await frames(5)
	expect(app.clock_minutes()>frozen and app.running,"resumed from menu")
	await tap(KEY_SPACE)
	await click("inspect:pump")
	await click("workforce_list:pump")
	await snap("transfer")
	await click("back")
	await click("back")
	await click("page:supply")
	await click("tab:3")
	await snap("forecast")
	await click("back")
	await tap(KEY_F1)
	await snap("guide")
	await tap(KEY_ESCAPE)
	await tap(KEY_Y)
	expect(app.routes.active,"road key")
	await swipe()
	expect(app.routes.active and app.routes.a==app.routes.NONE,"road pan cannot place a node")
	await click("route:exit")
	await tap(KEY_SPACE)
	app.flow(3.0)
	app.stop()
	var timestamp=app.clock_minutes()
	var exact=g.s.stock.duplicate()
	app.save("manual2",true)
	app.restore("manual2")
	await frames(4)
	expect(app.clock_minutes()==timestamp and app.g.s.stock==exact,"midday manual restore")
	app.open_title()
	await frames(3)

func works():
	await click("new")
	await click("decide:0")
	await tap(KEY_SPACE)
	await click("inspect:grid")
	await click("workforce_list:grid")
	await click("send:coal:grid")
	await click("back")
	if not bad.is_empty():return
	for pair in [["grid","pump"],["coal","mill"]]:
		await tap(KEY_Y)
		await frames(22)
		await click("route:pin_"+pair[0])
		await click("route:pin_"+pair[1])
		await click("route:confirm")
		if not bad.is_empty():return
	var g=app.g
	expect(g.s.construction.size()==2 and app.town.boardwalk.active_jobs.size()==2,"two independent road sites")
	if not bad.is_empty():return
	await tap(KEY_1)
	await frames(24)
	await tap(KEY_SPACE)
	var west=g.s.construction[1]
	for job in g.s.construction:
		var row=app.town.boardwalk.active_jobs[job.uid]
		expect(row.trestle.visible and row.panels.multimesh.visible_instance_count>0,"planks and trestle "+str(job.uid))
	await tap(KEY_B)
	await click("tab:2")
	await snap("two_sites",6)
	await click("job_site:"+str(west.uid))
	await snap("road_location",34)
	expect(app.ui.layer=="lanes" and app.town.goal_zoom<30.,"focus actual road")
	await tap(KEY_B)
	await click("tab:2")
	await click("follow:"+str(west.worker))
	await tap(KEY_SPACE)
	await snap("carpentry",55)
	expect(app.following==west.worker,"watch site worker")
	await tap(KEY_ESCAPE)
	app.open_title()
	await frames(3)

func run_until_hold(mult:int,cap:=160):
	await click("speed:"+str(mult))
	for j in cap:
		if not app.running or app.g.s.ended:break
		await frames(1)
	await frames(3)

func shortage():
	# Use the unmodified public opening inventory. All orders pass through
	# visible controls. The train decision remains identical on both paths.
	await click("new")
	await click("decide:1")
	await tap(KEY_SPACE)
	await click("inspect:pump")
	for i in 3:await click("do:assign:pump:-1")
	await click("back")
	var city=app.g
	expect(city.at_work("water")==0 and city.s.stock.water>=4799,"withdraw only workers")
	for j in 8:
		if not city.urgent_problem().is_empty():break
		await run_until_hold(48)
	expect(app.ui.page=="relief" and city.urgent_problem().get("span",0)==1,"warning from actual shortages")
	if not bad.is_empty():return
	await snap("urgent",8)
	var t=city.s.turn
	var raw=city.s.stock.duplicate()
	var h=app.saved.get("emergency",{})
	expect(h.get("turn",-1)==t,"saved the first withdrawal warning")
	await click("shortages:all")
	await snap("neighbours",6)
	await click("shortages:0")
	var home=city.s.live.shortages.homes.keys().filter(func(key):return city.s.homes[key].zone==0)
	home.sort()
	await click("stock:water")
	await snap("missed")
	expect(home.size()>0 and app.ui.accounts.item=="water","trace district shortage to water ledger")
	await click("back")
	await click("back")
	for j in 9:
		if city.s.ended:break
		await run_until_hold(48)
		if not bad.is_empty():return
	expect(city.s.ended and city.s.failed and city.s.notes.get("collapse","")=="water","city evacuation")
	if not bad.is_empty():return
	await snap("stopped",8)
	var final_turn=city.s.turn
	await click("epilogue")
	expect(app.film.playing() and app.film.finish_event=="withdrawal","specific early ending")
	app.film.next()
	await snap("last_list",35)
	await tap(KEY_ESCAPE)
	await click("load:emergency")
	city=app.g
	expect(city.s.turn==t and city.s.stock==raw and not city.s.ended,"restored identical emergency")
	if not bad.is_empty():return
	await click("do:relieve:water")
	expect(city.s.stock.water>=2400,"emergency melt delivered")
	await click("inspect:pump")
	for j in 3:await click("do:assign:pump:1")
	await click("do:transfer:coal,pump")
	await click("back")
	await click("speed:4")
	for i in range(255):
		if city.s.turn>=final_turn:break
		if city.s.ended or not city.s.events.is_empty():break
		if not app.running:await click("speed:4")
		await frames(3)
	if app.running:await tap(KEY_SPACE)
	expect(not city.s.ended and city.s.turn>=final_turn and city.urgent_problem().is_empty(),"successful retry by changing work and supply alone")
	await click("inspect:pump")
	await snap("saved",35)
	print("RESCUE first=",t," collapse=",final_turn," same letter, rescue turn=",city.s.turn," available=",city.s.stock," people=",city.s.resident_total," beds=",city.s.clinic," sick=",city.s.sick)
	app.open_title()
	await frames(3)

func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root_path))
	var opts=OS.get_cmdline_user_args()
	only=opts[0] if opts.size()>0 else ""
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.set_meta("test_window",true)
	app.ui.title_fade=2.
	await frames(10)
	await snap("menu")
	if only in ["","settings"]:await settings()
	if only in ["","learn","streets"] and bad.is_empty():await learn()
	if only in ["","city","workers"] and bad.is_empty():await free_city()
	if only in ["","loss","workers"] and bad.is_empty():await shortage()
	if only in ["","roads","streets"] and bad.is_empty():await works()
	print("CONTROL ",presses," clicks, ",moves," key taps, ",drags," left drags, ",hits," regions, ",tested," checks, errors=",bad)
	app.stop()
	app.ready_to_play=false
	app.speech.exit_voices()
	app.sound.shutdown()
	await frames(9)
	app.queue_free()
	await frames(4)
	quit(0 if bad.is_empty() else 1)
