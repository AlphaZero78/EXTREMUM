extends "res://tests/city_desk.gd"
## Mouse and key paths run in the isolated process with the same widgets
## and 3D camera the player uses. No writes to normal campaign slots.
const Air=preload("res://sim/air.gd")
var mode=""
var width_stamp=""

func buttons_live(tag:String):
	var n=0
	for box in app.ui.hit_boxes:
		if box[1]==tag and not box[3] and app.ui.hit_at(box[0].get_center())[1]==tag:n+=1
	return n>0

func teaching_projection():
	app.set_meta("preview_pv",true)
	expect(app.prologue.available() and app.prologue.subtitles.size()==21,"film resources")
	app.prefs.prologue_seen=false
	await click("pv:watch")
	await frames(6)
	expect(app.prologue.playing and app.prologue.next=="menu" and app.g==null,"manual playback leaves the game clean")
	await tap(KEY_SPACE)
	var f=app.prologue
	var at=f.at
	await tap(KEY_C)
	expect(f.caption==2 and f.paused and f.at==at and app.g==null,"English caption and pause")
	await click("pv:captions")
	expect(f.caption==0 and f.line_at(3.).is_empty(),"hide subtitles")
	await click("pv:captions")
	expect(f.caption==1 and not f.line_at(3.).is_empty(),"Chinese subtitles")
	await click("pv:pause")
	await frames(83)
	await tap(KEY_SPACE)
	await snap("reel")
	expect(f.paused and f.at>at+1.9 and f.voices[0].stream_paused,"audio and video stop together")
	await tap(KEY_ESCAPE)
	expect(not f.playing and app.ui.state=="title" and app.g==null and app.town.visible,"title restored")
	expect(f.voices.all(func(p):return not p.playing and p.stream==null),"film stems released")
	app.prefs.prologue_seen=false
	await click("tutorial")
	await click("teach:begin")
	if app.ui.confirm_text!="":await click("confirm")
	await frames(10)
	expect(f.playing and app.g==null and f.next=="practice","first guided viewing")
	await click("pv:pause")
	await click("pv:return")
	expect(app.g==null and app.ui.state=="title" and not app.prefs.prologue_seen,"cancel a new practice before it begins")
	await click("new")
	await frames(8)
	expect(f.playing and app.g==null,"new campaign begins with prologue")
	await click("pv:skip")
	expect(app.g!=null and app.clock_minutes()==0 and app.g.s.events==["arrival"] and not app.film.playing(),"skip goes directly to first letter")
	app.open_title()
	await frames(3)
	await click("new")
	expect(not f.playing and app.g!=null and app.g.s.turn==0,"subsequent entry")
	app.open_title()
	await frames(5)
	await click("page:credits")
	await click("listen:overture")
	expect(app.sound.current=="overture" and app.sound.play_position().y>111.9,"play the new cue on its own")
	await snap("overture",9)
	await click("back")
	await frames(3)

func point(point2:Vector2):
	var motion=InputEventMouseMotion.new()
	motion.position=point2
	root.push_input(motion,true)
	await frames(4)

func vectors():
	var lens=app.lens
	var field=lens.field
	var c=app.town.cam
	var count=0
	var total=0.
	for i in lens.arrows.instance_count:
		var transform=lens.arrows.get_instance_transform_2d(i)
		if lens.arrows.get_instance_color(i).a<.4:continue
		var p=app.town.ground_point(transform.origin)
		if abs(p.x)>154 or abs(p.z)>154:continue
		var flow=field.reading(Vector2(p.x,p.z)).flow
		var dest=c.unproject_position(p+Vector3(flow.x,0.,flow.y)*.1)
		total+=transform.x.normalized().dot((dest-transform.origin).normalized())
		count+=1
	print("FIELD ",lens.arrows.instance_count," active=",count," dot=",total/maxi(1,count)," yaw=",app.town.yaw," speed=",field.pressure," bearing=",field.bearing)
	expect(count>=300 and total/maxi(count,1)>.976,"projected arrows follow the ground after orbit")

func maps():
	app.start_game(false)
	app.command("decide:0")
	app.stop()
	app.speech.reset()
	await frames(6)
	var original=app.g.s.duplicate(true)
	var lens=app.lens
	await click("layer:wind")
	await frames(39)
	expect(lens.surface.visible and lens.quiver.visible and app.ui.layer=="wind","enter velocity filter")
	vectors()
	var a=lens.points[21]
	await frames(7)
	expect(a!=lens.points[21],"animated arrows while inspecting a paused map")
	await snap("wind",4)
	var c=app.town.cam
	var spot=app.town.cam.unproject_position(Vector3(49.,0.,-2.))
	await point(spot)
	var here=app.ui.survey.local_probe(app.ui,lens.field,false)
	expect("m/s" in here[1],"point wind readout")
	var focus=app.town.goal_target
	var heading=app.town.goal_yaw
	app.town.goal_yaw+=PI*.5
	app.town.move_camera(.0,true)
	await frames(7)
	vectors()
	await snap("wind_turn")
	await click("layer:temp")
	var field=lens.field
	expect(heading!=app.town.goal_yaw and app.town.goal_target==focus,"switching layers respects the camera")
	expect(not lens.quiver.visible and field.mode=="temp" and field.scale.x<field.ambient and field.scale.y>field.ambient,"temperature legend")
	var river=field.reading(Vector2(49,0))
	var boiler=field.reading(Vector2(-34,13))
	print("AIR river %.2f C, %.2f m/s, boiler %.2f C, %.2f m/s"%[river.air,river.speed,boiler.air,boiler.speed])
	expect(boiler.air>river.air and river.speed>boiler.speed,"river and heated plant")
	await click("scale")
	expect(field.fixed_range and field.scale==Vector2(-54.,18.),"fixed temperature range")
	await click("scale")
	app.town.goal_yaw=heading
	app.town.move_camera(.0,true)
	await frames(4)
	await snap("temperature")
	await click("mapview:heat")
	await snap("hot")
	expect(lens.visible_mode=="heat" and buttons_live("inspect:west"),"visible pipe approach")
	await click("inspect:west")
	await frames(20)
	await click("inspect:pipe")
	expect(app.ui.selected=="pipe" and buttons_live("do:repair:bypass"),"physical pipe link to repair")
	await tap(KEY_ESCAPE)
	await tap(KEY_ESCAPE)
	expect(app.ui.layer=="" and not lens.surface.visible,"no lingering filter")
	expect(app.g.s==original,"surveying has no side effects")
	var prev=field.field(0)
	var other=field.field(4)
	expect(prev!=other and prev.get_pixel(35,48).g>0 and other.get_pixel(35,48).g<0,"north and south wind")
	for n in 8:
		var out=Air.downwind(n)
		expect(Air.compass(out)==Air.NAMES[(n+4)%8],"meteorological direction "+str(n))
	await click("page:supply")
	await click("tab:2")
	await snap("supply_heat")
	await click("mapview:heat")
	expect(app.ui.page=="" and lens.surface.visible,"supply sheet opens heat filter")
	await tap(KEY_ESCAPE)
	app.command("do:assign:boiler:-1")
	await frames(2)
	await tap(KEY_H)
	if app.g.s.live.sites.get("boiler",0)==0:
		var why=app.ui.survey.reason(app.ui)
		print("HEAT diagnosis ",why)
		expect(why[3]=="inspect:boiler" and app.ui.estimate.hot.gap>0,"empty boiler registration")
		await snap("boiler_out",12)
		await click("inspect:boiler")
		await click("do:assign:boiler:1")
		expect(app.ui.layer=="heat" and app.g.s.jobs.heat==1,"use remedy directly on heat map")
	else:expect(false,"expected to remove initial furnace crew")
	app.open_title()
	await frames(4)

func run_order(commands:Array):
	for key in commands:
		await click(key)
		if not bad.is_empty():return

func to_bell():
	await click("speed:16")
	for i in 72:
		if not app.running:break
		await frames(1)
	await frames(2)

func winter():
	await click("tutorial")
	await click("teach:winter")
	await click("decide:1")
	app.speech.reset()
	expect(app.ui.page=="lesson" and app.g.coach()[2]=="toggle","already selected repairs lead to time")
	await snap("winter_begin")
	await click("layer:heat")
	expect(app.ui.layer=="heat" and buttons_live("page:lesson"),"heat layer has way back")
	await click("page:lesson")
	await click("winter_flow")
	for i in 410:
		if not app.running:break
		await frames(1)
	expect(app.g.s.turn==1 and app.g.coach()[2]=="do:circuit:M" and not app.running,"first evening")
	await run_order(["do:circuit:M","do:circuit:L"])
	if not bad.is_empty():return
	await snap("winter_lamps")
	app.command("speed:8")
	for i in 66:
		if not app.running:break
		await frames(1)
	expect(app.g.s.turn==2 and app.g.s.stock.coal==19 and app.g.s.stock.parts==1 and app.g.coach()[2]=="do:circuit:L","coal arrival and pump instructions")
	expect("断开北站灯" in app.ui.survey.reason(app.ui)[2],"map explicitly says to disconnect the lamp")
	await run_order(["do:circuit:L","do:circuit:P","speed:4"])
	for i in 113:
		if not app.running:break
		await frames(1)
	expect(app.g.s.turn==3 and app.g.coach()[2]=="do:order:bypass","enough parts for pipe")
	if not bad.is_empty():return
	app.speech.reset()
	if app.ui.layer!="heat":await click("layer:heat")
	await snap("chill",26)
	expect(app.ui.layer=="heat" and app.lens.surface.visible,"thermal reading under winter guidance")
	expect(app.ui.estimate.hot.received==8 and app.ui.estimate.hot.demand==12,"real shortfall")
	await click("page:lesson")
	await snap("winter_guide")
	await click("do:order:bypass")
	await snap("winter_full")
	expect(app.lens.field.heat.x==1. and app.lens.surface.visible,"updated fraction on assignment")
	expect(app.g.coach()[2]=="do:circuit:M" and app.ui.estimate.hot.received==12,"restored heat and disable machine")
	expect("断开机床" in app.ui.survey.reason(app.ui)[2],"no contradictory turn-on label after the repair")
	await run_order(["do:circuit:M","speed:16"])
	for i in 75:
		if not app.running:break
		await frames(1)
	expect(app.g.s.turn==5 and app.g.coach()[2]=="do:circuit:P","use last water from the tank")
	await run_order(["do:circuit:P","speed:16"])
	for i in 45:
		if not app.running:break
		await frames(1)
	expect(app.g.s.ended and not app.g.s.failed and app.g.s.stock.coal==1 and app.g.s.stock.water==1,"finish with one coal and one water")
	print("WINTER ",app.g.s.history)
	app.open_title()
	await frames(4)
	await school()
	await missed_train()

func missed_train():
	app.start_game(true)
	await click("decide:1")
	await to_bell()
	await run_order(["do:circuit:P","do:circuit:M"])
	expect(app.g.coach()[2]=="do:circuit:P" and "断开净水泵" in app.ui.survey.reason(app.ui)[2],"can recover a light before departure")
	await to_bell()
	await to_bell()
	var s=app.g.s
	expect(s.turn==3 and s.stock.parts==2 and s.stock.coal==11 and s.stock.water==4,"missed the train with two working circuits")
	expect(app.g.coach()[2]=="do:order:move" and "13 份煤" in app.g.coach()[1],"fuel for remaining three shifts includes pumping")
	app.speech.reset()
	await click("layer:heat")
	await snap("coal_instead",16)
	await run_order(["page:lesson","do:order:move","do:circuit:M"])
	expect(app.ui.estimate.hot.received==8 and app.ui.estimate.hot.demand==8,"relocate instead of raising load")
	await to_bell()
	expect(app.g.s.turn==4 and app.g.coach()[2]=="do:circuit:P","enough water for last day")
	await click("do:circuit:P")
	await to_bell()
	expect(app.g.s.ended and not app.g.s.failed and app.g.s.school_use,"keep people warm with no train")
	print("NO TRAIN ",app.g.s.history)
	app.open_title()
	await frames(4)

func school():
	app.start_game(true)
	await click("decide:1")
	await to_bell()
	await click("do:circuit:P")
	await to_bell()
	await to_bell()
	expect(app.g.s.turn==3 and app.g.coach()[2]=="do:order:move","fallback to school")
	app.speech.reset()
	await click("layer:heat")
	await snap("chill_no_parts",14)
	await run_order(["page:lesson","do:order:move"])
	expect(app.ui.estimate.hot.demand==8 and app.ui.estimate.hot.unmet==0,"school reduces demand")
	await to_bell()
	await click("do:circuit:P")
	await to_bell()
	expect(app.g.s.ended and not app.g.s.failed and app.g.s.school_use,"school ending")
	app.open_title()
	await frames(4)

func outlook():
	app.start_game(false)
	await click("decide:0")
	app.stop()
	app.speech.reset()
	await frames(4)
	var original=app.g.s.duplicate(true)
	var time=app.clock_minutes()
	var field=app.lens.field
	await click("layer:wind")
	await click("page:forecast")
	await snap("bulletin",4)
	expect(app.forecasts.size()==7 and app.forecasts[3].shifts[0].seasonal,"seven days, limited forecast beyond day 3")
	await click("chart:3:wind")
	if not bad.is_empty():return
	await snap("next_wind",13)
	var p=app.lens.preview
	expect(not p.is_empty() and p.at==3 and p.calendar.night and p.error==4,"second night with uncertainty")
	expect(not app.can_flow() and not app.running and app.ui.page=="" and app.lens.visible_mode=="wind","preview pauses the live clock")
	var pressure=field.scale
	await click("chart:10")
	expect(field.scale==pressure and app.lens.preview.seasonal and app.lens.preview.weather.wind==app.ui.estimate.weather.wind,"future wind uses indicated bearing and common scale")
	await click("layer:temp")
	var spread=field.scale
	await tap(KEY_LEFT)
	expect(app.lens.preview.at==9 and field.scale==spread,"forecast key respects same temperature scale")
	await click("chart:1")
	expect(field.ambient==app.lens.preview.weather.temp and app.lens.preview.at==1 and field.scale==spread,"evening comparison")
	await snap("next_temperature",7)
	await click("scale")
	expect(field.scale==Vector2(-54,18) and app.lens.preview.at==1,"absolute and local scale preserve time")
	await click("scale")
	await click("mapview:heat")
	expect(app.lens.preview.at==1 and app.lens.visible_mode=="heat" and app.ui.estimate.weather==app.g.output_quote().weather,"forecast independent of today's readouts")
	await tap(KEY_ESCAPE)
	expect(app.ui.layer=="heat" and app.lens.preview.is_empty() and app.lens.wind_at==-1 and not app.is_moving(),"Esc back to real heat map")
	await click("layer:temp")
	await click("chart:1")
	await click("inspect:pump")
	expect(app.lens.preview.is_empty() and app.ui.selected=="pump" and app.ui.page=="inspect","open present pump from a prediction")
	await tap(KEY_ESCAPE)
	expect(app.clock_minutes()==time and app.g.s==original,"forecast doesn't change any household, job or stock")
	print("OUTLOOK summer shifts ",app.forecasts.size()*2," temperature span ",spread," wind span ",pressure," elapsed minutes ",app.clock_minutes()-time)
	app.start_game(true)
	await click("decide:1")
	app.speech.reset()
	await frames(4)
	original=app.g.s.duplicate(true)
	await click("page:forecast")
	await snap("winter_chart")
	await click("chart:3:heat")
	await snap("winter_outlook",15)
	var warning=app.ui.survey.reason(app.ui)
	expect(app.forecasts.size()==3 and app.lens.preview.weather.temp==-21 and app.lens.preview.hot.gap==4 and app.ui.estimate.hot.gap==0,"forecast sees shortage before the cold front")
	expect("西口街" in warning[0] and warning[3]=="page:lesson","anticipate who needs heat and where to go")
	await click("layer:wind")
	expect(field.bearing==7,"winter wind turns northwest")
	await click("chart:1")
	expect(field.bearing==0 and app.lens.preview.hot.gap==0,"first night wind and full heat")
	await click("layer:temp")
	var winter_span=field.scale
	await click("chart:3")
	expect(field.scale==winter_span and field.ambient==-21 and field.scale.y> -12 and field.scale.x< -21,"same scale across the nine-degree cold front")
	await snap("winter_outlook_air",5)
	await click("layer:heat")
	await click("page:lesson")
	expect(app.ui.layer=="heat" and app.lens.preview.is_empty() and app.ui.page=="lesson","return to work order with current data")
	expect(app.g.s==original and app.ui.estimate.hot.received==8 and app.lens.field.ambient==-12 and app.clock_minutes()==0,"winter forecast is side effect free")
	print("OUTLOOK winter Δ 9 °C, ",warning," shared span ",winter_span," now ",app.ui.estimate.hot.received," / ",app.ui.estimate.hot.demand)
	app.open_title()
	await frames(3)

func run():
	var opts=OS.get_cmdline_user_args()
	mode=opts[0] if opts.size() else ""
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	suffix="_720" if root.size.x<=1280 else ""
	app.ui.title_fade=2.
	await frames(12)
	await snap("menu")
	if mode in ["","show"]:await teaching_projection()
	if mode in ["","learn"] and bad.is_empty():await learn()
	if mode in ["","maps"] and bad.is_empty():await maps()
	if mode in ["","winter"] and bad.is_empty():await winter()
	if mode in ["","outlook"] and bad.is_empty():await outlook()
	if mode=="recheck":
		await maps()
		await school()
	print("CLIMATE ",root.size," ",presses," clicks, ",moves," key taps, ",drags," drags, ",hits," hit regions, ",tested," checks, errors=",bad)
	app.stop()
	if app.prologue.playing:app.prologue.leave(app,false)
	app.ready_to_play=false
	app.speech.exit_voices()
	app.sound.shutdown()
	await frames(16)
	app.queue_free()
	await frames(6)
	quit(0 if bad.is_empty() else 1)
