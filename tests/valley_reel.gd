extends "res://tests/first_platform.gd"
## Short reel. It only directs the camera, listens to existing performances
## and elides waiting time. Every store, shift and building comes from the
## normal town, in the same session from departure through first light.
var rig
var caption
var shade
var label
var cue_at=0
var script_cues=[]
var ambient=true
var shots="res://.work/field14/trailer/"

func tick():
	if bad.size():return
	var second=(frame-cue_at)/30.
	var shown=false
	for cue in script_cues:
		if second>=cue[0] and second<cue[1]:
			var edge=smoothstep(.0,.204,second-cue[0])*(1.-smoothstep(cue[1]-.182,cue[1],second))
			caption.text=cue[2]
			caption.modulate=Color(1.,1.,1.,edge)
			caption.position.y=roundf(785.+(1.-edge)*3.5)
			shown=true
			break
	caption.visible=shown
	shade.visible=ambient
	await super.tick()

func lower_third():
	rig=CanvasLayer.new()
	rig.layer=9
	rig.scale=Vector2(root.content_scale_size)/Vector2(1600.,900.)
	root.add_child(rig)
	shade=TextureRect.new()
	rig.add_child(shade)
	shade.texture=app.ui.bottom_shade
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shade.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	shade.position=Vector2(.0,648.)
	shade.size=Vector2(1600.,252.)
	shade.modulate=Color(1.,1.,1.,.63)
	caption=Label.new()
	rig.add_child(caption)
	caption.position=Vector2(140.,785.)
	caption.size=Vector2(1320.,65.)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_override("font",app.ui.sans_bold)
	caption.add_theme_font_size_override("font_size",28)
	caption.add_theme_color_override("font_color",Color("f6eee0"))
	caption.add_theme_color_override("font_shadow_color",Color("090e1c"))
	caption.add_theme_constant_override("shadow_offset_y",3)
	caption.add_theme_color_override("font_outline_color",Color("0c0d16b8"))
	caption.add_theme_constant_override("outline_size",4)
	caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var lens=CanvasLayer.new()
	lens.layer=10
	root.add_child(lens)
	pointer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pointer.size=Vector2(4096.,2304.)
	lens.add_child(pointer)
	veil.size=pointer.size
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.add_child(veil)
	label=Label.new()
	lens.add_child(label)
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.position=Vector2((root.content_scale_size.x-1600.)*.5,322.)
	label.size=Vector2(1600.,223.)
	label.add_theme_font_override("font",app.ui.serif_bold)
	label.add_theme_font_size_override("font_size",99)
	label.add_theme_color_override("font_color",Color("e8e3db"))
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.text="极   点"
	label.hide()

func slate(lines:Array):
	cue_at=frame
	script_cues=lines

func still_frame(tag:String):
	var p=ProjectSettings.globalize_path(shots+tag+".png")
	root.get_texture().get_image().save_png(p)
	print("SHOT ",frame," ",R.date(s.time)," ",tag)

func cut(tag:String):
	still_frame(tag)

func quiet_camera():
	trip_session.hidden=true
	trip_session.hud.hide()
	ambient=true
	pointer.opacity=.0
	app.optics.overlap(.47)

func controls():
	trip_session.close_field()
	trip_session.hidden=false
	trip_session.hud.show()
	ambient=false
	app.optics.overlap(.421)
	w.overview(true)
	await see(.66)

func hold_clock(minute:int):
	if bad.size():return
	trip_session.pause_clock()
	while s.time<minute and not s.ended:
		if not s.messages.is_empty():game.reply(0)
		var old=s.time
		game.advance(mini(137,minute-s.time))
		if s.time==old and s.messages.is_empty():
			bad.append("clock "+str(old))
			return
	trip_session.read_changes()
	if not s.messages.is_empty():game.reply(0)
	trip_session.silence(true)
	trip_session.toast_time=.0

func director(start:Array,end:Array,seconds:float,marker:String):
	var frames=roundi(seconds*30.)
	w.pan_clock=4.
	for j in frames:
		var u=j/float(maxi(frames-1,1))
		var k=lerpf(u,smoothstep(.0,1.,u),.39)
		var t=w.t
		t.goal_target=start[0].lerp(end[0],k)
		t.goal_zoom=lerpf(start[1],end[1],k)
		t.goal_yaw=lerp_angle(start[2],end[2],k)
		t.goal_pitch=lerpf(start[3],end[3],k)
		t.target=t.goal_target;t.zoom=t.goal_zoom
		t.yaw=t.goal_yaw;t.pitch=t.goal_pitch
		if j==0:w.camera(.0,true)
		await tick()
		if j==roundi(frames*.54):still_frame(marker)

func leaving():
	app.begin_settlement("new")
	trip_session=app.expedition
	game=trip_session.game
	s=game.s
	w=trip_session.world
	trip_session.hud.hide()
	app.prefs.calls=false
	slate([[.24,4.36,"天一天天暗下去，去地下城的列车倒是一趟比一趟满。"],[4.37,8.062,"今早那趟开走以后，回风镇还剩七十二个人。"]])
	for j in 258:
		veil.color=Color(.009,.01,.014,1.-smoothstep(.0,22.,j))
		await tick()
		if j==49:still_frame("01-platform")
		if j==169:still_frame("02-departure")
	await key_press(KEY_SPACE,.0)
	if s.tour!=1:bad.append("key");return
	slate([[.27,2.236,"老镇长昨晚走了。"],[2.24,5.517,"他把钥匙留给你，叫我带你认认路。"],[5.53,8.67,"我姓钟，在这儿守了半辈子站。"]])
	await see(3.24)
	still_frame("03-zhong")
	await see(5.78)
	trip_session.walk_tour(R.TOUR.size())
	quiet_camera()
	trip_session.tell("platform",true)
	slate([[.216,2.923,"候车室挤得下三十六个人。"],[2.94,5.416,"剩下的昨晚都睡在站台上。"],[5.427,8.694,"你摸摸这条毯子，背面都结霜了。"]])
	await director([Vector3(-17.5,1.23,-39.78),11.641,.537,.248],[Vector3(-17.986,1.19,-39.851),9.939,.21,.213],3.99,"04-luggage")
	app.optics.overlap(.46)
	await director([Vector3(-6.47,1.421,-37.1),18.67,.653,.201],[Vector3(-7.28,1.29,-36.373),15.47,.271,.173],5.34,"05-cots")

func hands():
	await controls()
	await choose("zone",.313,10)
	await draw_area(["well","wagon"])
	await choose("speed:4",.21,9)
	quiet_camera()
	await director([Vector3(19.126,1.521,-19.33),26.,-.69,.441],[Vector3(19.06,1.216,-18.21),20.243,-.432,.319],6.624,"06-water")
	trip_session.pause_clock()
	var second=game.zone(["coal","wood","metal"])
	if not second:bad.append("yard");return
	hold_clock(669)
	await controls()
	await choose("build",.406,11)
	await choose("place:house",.217,11)
	await touch(w.project(R.point(Vector2i(3,-10))),.556,17)
	await key_press(KEY_F,.512)
	await key_press(KEY_F,.582)
	still_frame("07-rotate")
	await choose("order",.5,11)
	if s.projects.size()!=1:bad.append("order");return
	for at in [Vector2i(-3,-15),Vector2i(3,-15)]:
		var issue=game.order_construction(game.plan_build("house",at))
		if issue:bad.append(issue);return
	trip_session.read_changes()
	await key_press(KEY_3,.21)
	quiet_camera()
	await director([Vector3(-.86,1.71,-27.092),41.6,.689,.493],[Vector3(1.241,1.82,-26.361),50.427,.142,.433],7.47,"08-building")
	trip_session.pause_clock()
	if game.count_kind("house")!=3:bad.append("unfinished");return
	for id in s.buildings:
		if s.buildings[id].kind!="house":continue
		var light=w.forms[id].get_instance_shader_parameter("powered")
		if light==null or light>.02 or s.buildings[id].warm:bad.append("premature light "+id)
		print("UNHEATED ",id," ",light)
	still_frame("08-unheated")
	print("ERECTED ",s.time," ",s.store)
func warmth():
	var inlet=R.GATE
	for point in [Vector2i(3,-15),Vector2i(-3,-15),Vector2i(3,-10)]:
		var b=s.buildings[game.owners[point]]
		if b.warm:continue
		var issue=game.order_construction(game.line_plan("pipe",inlet,b.door))
		if issue!="":bad.append(issue);return
		inlet=b.door
		hold_clock(s.time+65)
	var road=game.order_construction(game.line_plan("road",R.GATE,game.entry("well")))
	if road:bad.append(road);return
	hold_clock(1114)
	if game.warm_count!=s.population:bad.append("cold");return
	print("EVENING ",s.time," ",s.store," warm ",game.warm_count)
	await controls()
	for id in s.buildings:
		if s.buildings[id].kind!="house":continue
		var light=w.forms[id].get_instance_shader_parameter("powered")
		if light==null or light<.871 or not s.buildings[id].warm:bad.append("missing light "+id)
		print("HEATED ",id," ",light)
	await choose("layer:wind",.81,12)
	await glide(Vector2(.633,.422)*panel().size,17)
	still_frame("09-wind")
	await choose("layer:temp",.92,14)
	still_frame("10-temperature")
	await choose("layer:temp",.273,12)
	quiet_camera()
	hold_clock(1196)
	await director([Vector3(50.2,1.631,12.522),46.91,.771,.269],[Vector3(42.856,1.181,7.24),41.16,.412,.211],3.91,"11-river")
	app.optics.overlap(.61)
	hold_clock(1370)
	trip_session.tell("safe",true)
	slate([[.15,2.09,"我刚挨间看过了。"],[2.11,4.12,"一个也没落在外头。"]])
	await director([Vector3(-5.,1.984,-30.35),20.624,.571,.254],[Vector3(-3.17,2.312,-28.731),27.647,.239,.324],5.26,"12-hearth")
	app.optics.overlap(.59)
	await director([Vector3(.4,1.92,-28.),44.381,-.451,.43],[Vector3(1.23,2.46,-29.17),69.234,-.612,.373],4.671,"13-last")
	for j in 149:
		var t=j/30.
		veil.color=Color(.019,.024,.036,smoothstep(.0,1.4,t))
		label.show()
		label.modulate=Color(1.,1.,1.,smoothstep(.61,1.926,t)*(1.-smoothstep(3.413,4.581,t)))
		label.position.y=(root.content_scale_size.y-900.)*.5+322.+8.*(1.-smoothstep(.69,2.723,t))
		await tick()

func run():
	var path=ProjectSettings.globalize_path(shots)
	DirAccess.make_dir_recursive_absolute(path)
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	root.add_child(app)
	app.set_process(false)
	app.prefs.font=2
	root.content_scale_size=Vector2i(1600,900)
	app.settlement_book.folder="user://test/rail_reel14/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=2.
	lower_third()
	await leaving()
	if not bad.size():await hands()
	if not bad.size():await warmth()
	print("LIVE ",root.size," ",frame," frames, status ",bad)
	app.ready_to_play=false
	if app.expedition:app.expedition.release();app.expedition=null
	app.speech.exit_voices()
	app.sound.shutdown()
	await create_timer(.41).timeout
	quit(0 if bad.is_empty() else 1)
