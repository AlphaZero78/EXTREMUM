extends SceneTree
## Offline, short lived viewport driver. Rehearse a player's mouse and keyboard
## decisions against actual visible controls. Save files stay inside test/scene.
const Main=preload("res://main.gd")
var app
var desk=""
var slot=""
var last=-1
var run_ok=true
var perf=0
var notes=[]
var stop=false
var frame_count=0
var stale=0
var label=""
var keys={"esc":KEY_ESCAPE,"space":KEY_SPACE,"enter":KEY_ENTER,"left":KEY_LEFT,"right":KEY_RIGHT,"up":KEY_UP,"down":KEY_DOWN,"tab":KEY_TAB,"f1":KEY_F1}

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("play")

func tick(n:=1):
	for i in n:
		app._process(1./30.)
		app.ui.queue_redraw()
		frame_count+=1
		await RenderingServer.frame_post_draw

func at_point(pos:Vector2):
	var motion=InputEventMouseMotion.new()
	motion.position=pos
	root.push_input(motion,true)

func button(pos:Vector2,mouse:int,on:bool):
	var e=InputEventMouseButton.new()
	e.position=pos
	e.button_index=mouse
	e.pressed=on
	root.push_input(e,true)
	
func click(pos:Vector2):
	at_point(pos)
	await tick(2)
	button(pos,MOUSE_BUTTON_LEFT,true)
	button(pos,MOUSE_BUTTON_LEFT,false)
	await tick(3)
	at_point(Vector2(-111.,-72.))

func key(sym:String):
	for press in [true,false]:
		var e=InputEventKey.new()
		e.keycode=keys.get(sym,OS.find_keycode_from_string(sym.to_upper()))
		e.physical_keycode=e.keycode
		e.pressed=press
		root.push_input(e,true)
	await tick(3)

func click_word(tag:String,hover:=false)->bool:
	var edges=app.ui.hit_boxes
	var target=tag.get_slice("|",0)
	var count=tag.get_slice("|",1).to_int() if "|" in tag else 0
	for index in range(edges.size()-1,-1,-1):
		var item=edges[index]
		if item[1]!=target:continue
		if count>0:
			count-=1
			continue
		var pos=item[0].get_center()
		var hit=app.ui.hit_at(pos)
		if hit.is_empty() or hit[1]!=target:
			notes.append(["covered",target,hit[1] if not hit.is_empty() else ""])
			return false
		if hover:
			at_point(pos)
			await tick(3)
		else:
			if hit[3]:
				notes.append(["disabled",target,hit[2]])
				return false
			await click(pos)
		return true
	notes.append(["missing",target])
	return false

func snap(title:String):
	var safe=title.validate_filename()
	label=slot+"_"+safe
	await tick(2)
	var shot=root.get_texture().get_image()
	if shot.save_png(desk+label+".png")!=OK:notes.append(["picture",label])
	notes.append(["shot",label,app.ui.page,app.dial()])

func perform(list,tag):
	notes=[]
	run_ok=true
	for action in list:
		var token=action.get_slice(" ",0)
		var arg=action.substr(token.length()+1)
		match token:
			"exit":stop=true
			"wait_replay":
				for n in 1600:
					if app.replay_target=="":break
					app.replay_part()
				await tick(10)
				if app.g==null:run_ok=false
			"measure":
				var problems=app.ui.get_meta("measure_typesetting",{})
				var file=FileAccess.open(desk+"overflow.json",FileAccess.WRITE)
				file.store_string(JSON.stringify(problems,"  "))
				file.close()
				notes.append(["warnings",problems.size()])
			"key":await key(arg)
			"idle":await tick(maxi(1,arg.to_int()))
			"flow":
				var minutes:int=arg.to_int()
				var from_time=app.clock_minutes()
				var target=from_time+minutes
				while app.is_moving() and app.clock_minutes()<target:
					var old=app.clock_minutes()
					var sec=(6. if app.rate==0 else 60.*app.rate)
					app.flow(minf(2.,float(target-old)/sec))
					if app.clock_minutes()<=old:break
				notes.append(["ran",app.clock_minutes()-from_time])
				await tick(1)
			"click":
				var point=arg.split(",")
				await click(Vector2(float(point[0]),float(point[1])))
			"zoom":
				for i in absi(int(arg)):
					var pos=app.ui.size*Vector2(.562,.479)
					button(pos,MOUSE_BUTTON_WHEEL_UP if arg.to_int()>0 else MOUSE_BUTTON_WHEEL_DOWN,true)
					button(pos,MOUSE_BUTTON_WHEEL_UP if arg.to_int()>0 else MOUSE_BUTTON_WHEEL_DOWN,false)
					await tick(2)
			"drag":
				var start=app.ui.size*Vector2(.551,.535)
				var vec=Vector2(float(arg.get_slice(",",0)),float(arg.get_slice(",",1)))
				button(start,MOUSE_BUTTON_LEFT,true)
				for j in 13:
					at_point(start+vec*float(j+1)/13.)
					await tick(1)
				button(start+vec,MOUSE_BUTTON_LEFT,false)
				await tick(3)
			"hover":run_ok=await click_word(arg,true)
			"photo":await snap(arg)
			"off":at_point(Vector2(-111.,-72.));await tick(1)
			"" : pass
			_:run_ok=await click_word(action)
		if not run_ok or stop:break
	if tag!="" and not stop:await snap(tag)
	var ui=app.ui
	var h=[]
	for item in ui.hit_boxes:
		var pos=item[0].get_center()
		h.append([item[1],int(pos.x),int(pos.y),item[3],item[2]])
	var result={"serial":last,"ok":run_ok,"page":ui.page,"title":ui.state,"layer":ui.layer,"tab":ui.tab,"hour":app.dial(),"time":app.clock_minutes(),"running":app.is_moving(),"message":ui.status_msg if ui.status_left>0 else "","picture":label,"notes":notes,"controls":h}
	if app.g:
		var s=app.g.s
		if s.has("live"):result["alert"]=[s.objections,app.g.ready_trials(),s.live.history.size() if s.live.has("history") else 0]
		result["play"]=[s.turn,s.stock,s.jobs,s.ended,s.events,s.studies,s.get("study_auto",[]),s.get("theory",{}),s.get("known",{}).keys()]
	var file=FileAccess.open(desk+"answer.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(result))
	file.close()
	print("WALK ",slot," ",last," ",list," ",app.dial()," ",ui.page," ",notes)
	
func play():
	slot=OS.get_cmdline_user_args()[0].validate_filename()
	desk="res://.work/field12/"+slot+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(desk))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.set_process(false)
	app.ui.title_fade=2.
	app.ui.set_meta("measure_typesetting",{})
	Engine.max_fps=0
	await tick(11)
	last=0
	await perform([],"title")
	stale=Time.get_ticks_msec()
	while not stop and Time.get_ticks_msec()-stale<1800000:
		Engine.max_fps=6
		await RenderingServer.frame_post_draw
		if not FileAccess.file_exists(desk+"plan.json"):continue
		var orders=JSON.parse_string(FileAccess.get_file_as_string(desk+"plan.json"))
		if orders is Dictionary and orders.serial>last:
			last=int(orders.serial)
			Engine.max_fps=0
			await perform(orders.actions,orders.tag)
			stale=Time.get_ticks_msec()
	app.stop()
	app.ready_to_play=false
	app.speech.exit_voices()
	app.sound.shutdown()
	app.queue_free()
	for i in 5:await RenderingServer.frame_post_draw
	quit()
