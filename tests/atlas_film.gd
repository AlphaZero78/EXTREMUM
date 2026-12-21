extends "res://tests/valley_reel.gd"
## Documentary sequence. The director joins actual playable chapters with
## title cards. Controls are local Godot events. No inventory, votes, outcomes
## or calendar variables are set by the camera. Ellipses use advance().
const Archive=preload("res://camp/save.gd")
var chapter_number=0

func present():
	trip_session=app.expedition
	if trip_session==null:bad.append("no campaign");return
	w=trip_session.world
	game=trip_session.game
	s=game.s
	prior_cue=""
	print("BEGIN ",frame," ",R.date(s.time)," population ",s.population," treasury ",s.store)

func wait_message(prefix:String,limit:=920):
	if bad.size():return
	var end=frame+limit
	while s.messages.is_empty() and frame<end and trip_session.speed>0. and not bad.size():
		await tick()
	if not s.messages.size() or not s.messages[0].begins_with(prefix):
		bad.append("expected "+prefix+" got "+str(s.messages)+" at "+R.date(s.time));return
	print("EVENT ",frame," ",s.messages.front()," ",R.date(s.time))
	await see(.68)

func listen(seconds:float):
	if bad.size():return
	await see(seconds)
	var stop=frame+640
	while not bad.size() and trip_session.voice_name!="" and frame<stop:await tick()

func titlecard(name:String,sub:String):
	if bad.size():return
	chapter_number+=1
	print("CHAPTER ",frame," ",name," ",sub)
	for j in 12:
		pointer.opacity=0.
		veil.color=Color(.019,.032,.052,smoothstep(0.,11.,j))
		await tick()
	var second=Label.new()
	label.get_parent().add_child(second)
	second.position=Vector2(.0,481.)
	second.size=Vector2(root.content_scale_size.x,58.)
	second.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	second.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	second.add_theme_font_override("font",app.ui.sans_bold)
	second.add_theme_font_size_override("font_size",23)
	second.add_theme_color_override("font_color",Color("dca974"))
	second.text=sub
	label.text=name
	label.position.y=274.
	label.add_theme_font_size_override("font_size",67)
	label.visible=true
	second.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for j in 71:
		var a=smoothstep(.0,10.,j)*(1.-smoothstep(61.,70.,j))
		label.modulate.a=a
		label.position.y=277.-3.*a
		second.modulate.a=a
		await tick()
	label.hide()
	second.queue_free()

func jump(name:String):
	if bad.size():return
	if name in ["winter","final"]:
		var rec=Archive.new()
		rec.folder="res://.work/field15/long/governing/"
		rec.scan()
		var saved=rec.get_slot(name)
		if not saved.size():bad.append("checkpoint "+name);return
		app.begin_settlement("episode",app.settlement_book,saved)
	else:
		app.case_shelf.start(app,name,"start","",true)
	present()
	trip_session.toast_time=.0
	pointer.opacity=.0
	ambient=false
	await see(.66)
	for j in 14:
		veil.color=Color(.019,.032,.052,1.-smoothstep(0.,13.,j))
		await tick()

func east_bank():
	print("CHAPTER ",frame," 东岸的灯 第一年夏天")
	ambient=false
	for j in 19:
		veil.color=Color(.019,.032,.052,1.-smoothstep(.0,18.,j))
		await tick()
	await see(.72)
	await choose("settle:episodes",1.48,14)
	await choose("episode:lamps:start",1.24,14)
	if bad.size():return
	present()
	cut("01-lamps")
	await see(1.18)
	await choose("long",.53)
	await choose("launch:lodge:find",.86,17)
	await choose("speed:4",.53)
	await see(1.33)
	cut("02-party")
	await wait_message("signal:lodge")
	if bad.size():return
	await listen(3.28)
	cut("03-telegram")
	await choose("reply:0",.71)
	await choose("speed:4",.58)
	await wait_message("land:lodge")
	if bad.size():return
	if s.population!=80:bad.append("arrivals");return
	cut("04-eight")
	await listen(2.35)
	await choose("arrived",1.03)
	quiet_camera()
	await director([Vector3(1.,1.,-29.),53.,.22,.528],[Vector3(-5.,1.,-29.),37.,-.29,.397],3.5,"05-station")

func pass_network():
	await titlecard("河谷以外","第一年春天      /      山口的路标")
	await jump("routes")
	await see(1.67)
	await choose("region:ridge",2.83,17)
	cut("06-link")
	await choose("map_filter:terrain",.53)
	await choose("map_all",2.62)
	cut("07-atlas")
	await choose("map_filter:control",2.16)
	cut("08-claims")
	for key in ["seventh","boreal","basalt","delta"]:
		await choose("region:"+key,.91,15)
		await choose("gate_closeup",1.07,16)
		cut("09-"+key)
		await see(1.76)
		await choose("map_all",.89,16)

func broadcast():
	await titlecard("北站的最后几张票","第三年冬末      /      停收前夕")
	await jump("radio")
	await see(.79)
	await choose("long",.32)
	await choose("speed:16",.45)
	await wait_message("offer:")
	if bad.size():return
	cut("10-tickets")
	await listen(2.98)
	await choose("reply:0",.55)
	await choose("speed:4",.37)
	await wait_message("closed")
	if bad.size():return
	await see(1.16)
	cut("11-closed")
	await listen(10.25)
	await choose("reply:0",.68)
	print("FROZEN ",game.c.stranded.size()," groups at reception, ",game.c.early," earlier arrivals")
	await titlecard("一份分配表","第三年春天      /      共同安置")
	await jump("council")
	await see(2.34)
	cut("12-share")
	await choose("quota:size",2.25)
	await choose("quota:first",1.80)
	cut("13-lost")
	await choose("quota:share",1.6)

func command_column():
	await titlecard("山口的调令","同年春天      /      另一种选择")
	await jump("frontier")
	await see(1.46)
	cut("14-free")
	await choose("region:seventh",2.71,15)
	cut("15-mandate")
	await choose("long",.42)
	await choose("war:take:seventh:",2.5,16)
	cut("16-order")
	await choose("accept",.73)
	if bad.size():return
	if game.c.forces!=8:bad.append("order not accepted");return
	await choose("speed:16",.38,15)
	await see(2.71)
	cut("17-out")
	await see(3.49)
	cut("18-arrive")
	await choose("speed:48",.24)
	await wait_message("conflict:")
	if bad.size():return
	await see(2.51)
	cut("19-civil")
	await see(1.95)
	await choose("reply:0",.72)
	await choose("speed:48",.86)
	await wait_message("control:")
	if bad.size():return
	await see(1.12)
	cut("20-control")
	await listen(3.35)
	await choose("reply:0",.68)
	var target=R.OPEN+game.c.front.seventh.eta*720+240
	await to_clock(target,KEY_4)
	if bad.size():return
	cut("21-ready")
	await see(1.32)
	await choose("war:relieve:seventh:",2.49)
	await choose("accept",2.36)
	if bad.size():return
	if not game.c.towns.seventh.handover:bad.append("no public handover");return
	cut("22-local")
	await see(1.39)
	await choose("map_all",2.78,19)
	cut("23-region")

func snow():
	await titlecard("最后七夜","第二十年冬天      /      已经封山八十三天")
	await jump("winter")
	if bad.size():return
	game.advance((R.D.REOPEN-game.c.shift)*720)
	trip_session.read_changes()
	await wait_message("peak")
	if bad.size():return
	cut("24-peak")
	await listen(3.57)
	await choose("reply:0",.65)
	await choose("long",.48)
	await choose("speed:16",.54)
	quiet_camera()
	await director([Vector3(0.,2.,-12.),104.,-.34,.821],[Vector3(-8.,2.,-21.),62.,-.65,.583],5.82,"25-storm")
	await director([Vector3(-8.,2.,-21.),62.,-.65,.583],[Vector3(-6.,1.,-27.),48.,-.86,.491],2.86,"26-beacon")
	trip_session.hud.show()
	trip_session.hidden=false
	ambient=false
	await wait_message("thaw")
	if bad.size():return
	await listen(2.43)
	cut("27-thaw")
	await choose("reply:0",.45)
	await titlecard("从前那一本名册","春末      /      核对最后三十天")
	game.advance((R.D.END-game.c.shift+1)*720)
	trip_session.read_changes()
	await wait_message("review")
	if bad.size():return
	for j in 14:
		veil.color=Color(.019,.032,.052,1.-smoothstep(0.,13.,j))
		await tick()
	await see(2.17)
	await choose("reply:0",.74)
	app.optics.overlap(.45)
	game.advance((R.D.END-game.c.shift+1)*720)
	trip_session.read_changes()
	await wait_message("final")
	if bad.size():return
	if game.c.victory!=["征服胜利"]:bad.append("no handover "+str(game.c.victory));return
	await listen(2.48)
	cut("28-verdict")
	await choose("settled:results",3.67)
	cut("29-archive")
	await choose("leave_desk",.7)
	quiet_camera()
	await director([Vector3(-18.,1.,-28.),39.,-.384,.366],[Vector3(1.,1.,-31.),52.,.09,.435],4.62,"30-platform")
	print("FINISH ",frame," ",game.c.report)

func run():
	shots="res://.work/field15/film/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(shots))
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	root.add_child(app)
	app.set_process(false)
	app.prefs.calls=true
	app.prefs.captions=1
	app.prefs.font=2
	root.content_scale_size=Vector2i(1600,900)
	app.settlement_book.folder="user://test/campaignfilm/"+str(Time.get_ticks_usec())+"/"
	app.settlement_book.previous=""
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=2.
	lower_third()
	await east_bank()
	if not bad.size():await pass_network()
	if not bad.size():await broadcast()
	if not bad.size():await command_column()
	if not bad.size():await snow()
	for j in 40:
		veil.color=Color(.009,.01,.014,smoothstep(.0,39.,j))
		await tick()
	print("LIVE ",root.size," ",frame," frames, status ",bad)
	app.ready_to_play=false
	if app.expedition:app.expedition.release();app.expedition=null
	app.speech.exit_voices()
	app.sound.shutdown()
	trip_session=null;game=null;w=null;s=null
	await create_timer(.46).timeout
	quit(0 if bad.is_empty() else 1)
