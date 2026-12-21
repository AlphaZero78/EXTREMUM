extends "res://tests/atlas_film.gd"
## All orders go through the game window. A title card marks each change
## of playthrough. No resource counts or vote results are set by the film.
func return_to(slot:String):
	if bad.size():return
	var rec=Archive.new()
	rec.folder="res://.work/field16/long/governing/"
	rec.scan()
	var saved=rec.get_slot(slot)
	if saved.is_empty():bad.append("missing "+slot);return
	app.begin_settlement("episode",app.settlement_book,saved)
	present()
	trip_session.toast_time=0.
	ambient=false
	pointer.opacity=.0
	await see(.44)
	for j in 18:
		veil.color=Color(.019,.032,.052,1.-smoothstep(0.,17.,j))
		await tick()

func early():
	app.begin_settlement("new")
	present()
	trip_session.hud.hide()
	ambient=true
	slate([[.14,2.904,"末班车开走以后，我拿着花名册又点了一遍。"],[2.92,7.065,"连你我算上，镇上还剩一百零八个人。"]])
	for i in 221:
		veil.color=Color(.009,.01,.014,1.-smoothstep(.0,18.,i))
		await tick()
	trip_session.walk_tour(R.TOUR.size())
	await controls()
	await choose("population",2.42)
	await choose("close")
	await choose("zone",.357)
	await draw_area(["well","wagon"])
	await choose("speed:1",.216)
	if bad.size():return
	quiet_camera()
	ambient=false
	await director([Vector3(6.,1.01,-35.),29.2,-.254,.636],[Vector3(17.7,1.002,-24.1),23.7,-.491,.423],6.2,"01-walk")
	app.optics.overlap(.37)
	await director([Vector3(19.56,1.36,-18.372),17.593,.647,.33],[Vector3(20.1,1.08,-17.83),14.71,.179,.279],4.48,"02-well")
	trip_session.pause_clock()
	print("MOTION FILM END ",frame)
	trip_session.hud.show()
	trip_session.hidden=false

func debate():
	await titlecard("谁先领暖券","夏 2 日     /     北站夜班")
	await return_to("milestone")
	if bad.size():return
	await choose("layer:heat",1.76)
	await choose("desk:warmth",1.417)
	var id=game.live_id("house")
	await choose("warm:"+id+":-6",1.84)
	if game.thermal_gap<6:bad.append("no shortage");return
	await choose("auto_heat",1.15)
	await choose("desk:vote",.67)
	await choose("law:L02",1.87)
	await choose("floor:L02:2",.87)
	if bad.size():return
	await listen(1.15)
	cut("03-floor")
	await choose("argue:show",1.35)
	await choose("accept",1.88)
	await choose("vote:L02:2",1.36)
	await choose("accept",.63)
	if game.statute("L02")!=2:bad.append("no majority");return
	await listen(3.3)
	await choose("reply:0")
	await choose("leave_desk")

func calls():
	await titlecard("桥那头有人接了电话","东岸     /     离北站二十四公里")
	await jump("lamps")
	if bad.size():return
	await choose("long",.62)
	await choose("launch:lodge:find",.89)
	await choose("speed:4",.42)
	await wait_message("signal:lodge")
	if bad.size():return
	await see(5.85)
	cut("04-signal")
	await choose("reply:0",.55)
	await choose("speed:4",.51)
	await wait_message("land:lodge")
	if bad.size():return
	if s.population!=116:bad.append("no arrivals");return
	await listen(3.87)
	await choose("arrived",.91)

func valley_industry():
	await titlecard("西山的煤层图","夏 9 日     /     井场、仓库与科研站")
	await return_to("auto")
	if bad.size():return
	await choose("build",.29)
	await choose("chapter:1",.72)
	await choose("place:pit",1.)
	if bad.size():return
	await glide(w.project(R.point(Vector2i(-41,-1))),20)
	await see(1.94)
	await glide(w.project(R.point(Vector2i(-37,4))),32)
	await see(2.16)
	cut("05-seam")
	await choose("close")
	var b=s.buildings[game.live_id("warehouse")]
	var target=R.point(b.pos)+Vector3.UP*1.72
	var heading=b.rot*PI/2.
	quiet_camera()
	ambient=false
	await director([target,29.1,heading+.584,.636],[target,22.2,heading+.166,.41],3.35,"06-shed")
	await controls()
	await choose("desk:study",2.32)
	await choose("desk:hiring",2.12)
	await choose("course:trade",1.48)
	await choose("accept",1.58)
	await choose("leave_desk")
	if bad.size():return
	await titlecard("一座镇子，一项研究","次年入夏前     /     两座科研站合力绘图")
	await return_to("season")
	await choose("desk:study",2.62)
	cut("07-institute")
	await choose("leave_desk",.41)
	quiet_camera()
	ambient=false
	await director([Vector3(-23.,1.,-8.),72.,.61,.67],[Vector3(-8.,.6,-19.),99.,.314,.51],4.04,"08-town")

func run():
	shots="res://.work/field16/film/"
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
	app.settlement_book.folder="user://test/townfilm/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=2.
	lower_third()
	await early()
	if not bad.size():await debate()
	if not bad.size():await calls()
	if not bad.size():await valley_industry()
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
