extends "res://tests/cinematography.gd"
## Focused visual contract. Avoid forced world synchronisation while checking
## cold starts: a building that is finished this tick must be dark until fed.
func audit(condition:bool,what:String):
	if not condition:notes.append(what)
	print("CHECK ",what," ",condition)

func inspect_supply(expected:int):
	var count=0
	var visual=0
	for id in g.s.buildings:
		var item=g.s.buildings[id]
		if item.kind!="house":continue
		if item.warm:count+=1
		var appearance=w.forms[id].get_instance_shader_parameter("powered")
		if appearance!=null and appearance>.866:visual+=1
		if not item.warm:audit(appearance!=null and appearance<.038,"unlit "+id)
	audit(count==expected and visual==count,"warm rooms %d visible %d expected %d"%[count,visual,expected])

func held_click(cmd:String):
	var target=aim(cmd)
	var width=.0
	for item in h.hit_boxes:
		if item[1]==cmd:width=item[0].size.x
	target.x+=width*.5-5.
	move(target)
	for down in [true,false]:
		var click=InputEventMouseButton.new()
		click.pressed=down
		click.position=target
		click.button_index=MOUSE_BUTTON_LEFT
		root.push_input(click,true)
		await hold(5)

func run():
	label="close"
	folder+=label+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.settlement_book.folder="user://test/close14/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=4.
	await hold(10)
	await enter()
	await hold(17)
	await tap("next")
	await hold(49)
	var arm=w.residents.elder
	var last=arm.get_bone_global_pose(12).origin
	var max_motion=.0
	var max_stretch=.0
	for i in 142:
		await hold(1)
		var now=arm.get_bone_global_pose(12).origin
		max_motion=maxf(max_motion,last.distance_to(now))
		last=now
		for link in [11,12,14,15]:
			var dist=arm.get_bone_global_pose(link).origin.distance_to(arm.get_bone_global_pose(link-1).origin)
			max_stretch=maxf(max_stretch,absf(dist-arm.get_bone_rest(link).origin.length()))
		if i in [11,29,55,81,105]:
			await photo("offer"+str(i),0,false)
	print("PASS max wrist step %.5f m, max arm length error %.6f m"%[max_motion,max_stretch])
	audit(max_motion<.05 and max_stretch<.0015,"arm continuity")
	await tap("end_tour")
	await hold(16)
	await tap("build")
	await hold(1)
	await held_click("place:house")
	audit(a.tool=="placing","held click during drawer travel")
	a.close_field()
	g.zone(["well","wagon"])
	g.zone(["wood","coal","metal"])
	upto(662)
	order("house",Vector2i(3,-15))
	order("house",Vector2i(-3,-15))
	order("house",Vector2i(3,-10),2)
	await hold(6)
	upto(845)
	a.hidden=true
	shot(Vector3(1.07,1.712,-27.7),45.,.442,.386)
	await photo("cold",21,false)
	inspect_supply(0)
	var pt=R.GATE
	for b in g.s.buildings.values().duplicate():
		if b.kind!="house":continue
		var result=g.order_construction(g.line_plan("pipe",pt,b.door))
		if result!="":notes.append(result)
		pt=b.door
		upto(g.s.time+67)
	await photo("hot",33,false)
	inspect_supply(3)
	g.level("station",0)
	g.heat_supply()
	await photo("out",36,false)
	inspect_supply(0)
	await check_restore()
	print("RESULT close ",notes)
	app.ready_to_play=false
	if app.expedition:app.expedition.release();app.expedition=null
	app.sound.shutdown();app.speech.exit_voices()
	await create_timer(.36).timeout
	app.queue_free()
	await hold(5)
	quit(0 if notes.is_empty() else 1)

func check_restore():
	a.save_progress("manual")
	app.begin_settlement("manual")
	a=app.expedition
	h=a.hud
	w=a.world
	g=a.game
	await hold(18)
	inspect_supply(0)
	app.prefs.still=true
	t.quiet=true
	await tap("build")
	await hold(2)
	audit(h.kinetics.on.has("drawer") and h.kinetics.on.drawer.xform==Transform2D.IDENTITY,"reduced motion")
