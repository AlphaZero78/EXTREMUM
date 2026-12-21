extends SceneTree
## Exercise the real input path, in a test save namespace. No OS cursor hooks.
const Entry=preload("res://main.gd")
var app
var out="res://evidence/"
var missed=0
var seq=0
var clips=[]
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("play")

func wait_frames(n:int):
	for j in n: await RenderingServer.frame_post_draw

func shot(label:String,frames:=2):
	await wait_frames(frames)
	var im=root.get_texture().get_image()
	im.save_png(out+label+".png")
	print(label," ",im.get_size()," ",app.ui.state,"/",app.ui.page," hits ",app.ui.hit_boxes.size())

func click(id:String,where:=0) -> bool:
	await wait_frames(2)
	var found=app.ui.hit_boxes.filter(func(obj):return obj[1]==id)
	if found.is_empty() or found.size()<=where:
		print("FAIL  ",id," not on ",app.ui.state,"/",app.ui.page,"  ",app.ui.hit_boxes.map(func(obj):return obj[1]))
		missed+=1
		return false
	var r=found[where]
	var motion=InputEventMouseMotion.new()
	motion.position=r[0].get_center()
	root.push_input(motion,true)
	for down in [true,false]:
		var event=InputEventMouseButton.new()
		event.position=motion.position
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		root.push_input(event,true)
	seq+=1
	await wait_frames(1)
	return true
func play():
	app=Entry.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await wait_frames(20)
	app.ui.title_fade=2.
	await shot("menu")
	await click("lesson")
	await shot("first_key")
	await click("decide:1")
	await shot("lesson")
	await click("step")
	await click("do:circuit:M")
	await click("do:circuit:L")
	await shot("ml")
	await click("step")
	await click("do:circuit:L")
	await click("do:circuit:P")
	await click("step")
	await click("do:circuit:M")
	await click("do:order:bypass")
	await shot("bypass")
	await click("step")
	await click("step")
	await click("do:circuit:P")
	await click("step")
	await shot("lesson_end")
	if not app.g.s.ended or app.g.s.failed or app.g.s.stock.coal!=1:
		print("FAIL lesson state ",app.g.s.turn,app.g.s.stock,app.g.s.ended)
		missed+=1
	await click("load:third")
	await click("do:circuit:M")
	await click("do:order:move")
	await click("step")
	await click("step")
	await click("do:circuit:P")
	await click("step")
	if not app.g.s.ended or not app.g.s.school_use:
		print("FAIL lesson saved branch")
		missed+=1
	await click("title")
	await click("new")
	await shot("first")
	await click("decide:0")
	app.ui.narrator=0.
	await shot("newtown")
	await click("objective")
	await shot("generator",19)
	await click("do:repair:generator")
	await click("step")
	await click("step")
	await click("do:circuit:M")
	await click("do:circuit:L")
	await shot("lights")
	await click("back")
	app.town.overview(true)
	for k in ["page:crew","page:tech","page:council","page:region","register","page:supply","page:goals"]:
		await click(k)
		await shot(k.replace(":","_"),7)
		await click("back")
	await click("page:build")
	await shot("build_page")
	await click("building:grain")
	await click("place:grain")
	app.town.move_camera(1,true)
	await shot("building")
	await click("lot:5")
	await click("confirmplot")
	await shot("afterbuild")
	await click("pause")
	await click("page:save")
	await click("save:manual1")
	if app.ui.confirm_text!="":await click("confirm")
	await shot("savepage")
	app.clear_panels()
	app.restore("manual1")
	if app.g.s.construction.is_empty(): 
		missed+=1
		print("FAIL manual construction reload")
	app.command("layer:heat")
	app.town.move_camera(1,true)
	await shot("heat")
	app.command("layer:heat")
	for name in ["settings","guide","credits","forecast","history","control","school","summit"]:
		app.clear_panels()
		app.open_page(name)
		await shot("pg_"+name,3)
	print("Completed input ",seq," failed=",missed)
	app.sound.shutdown()
	await create_timer(0.24).timeout
	quit(1 if missed else 0)
