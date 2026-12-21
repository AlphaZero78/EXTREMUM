extends SceneTree
## Run with --position 2800,200 --resolution 1920x1080 --audio-driver Dummy
## --script res://tests/interior_lens.gd. Use -- --only=radio,ledger to limit.
const Town=preload("res://world/town.gd")
var town
var selected=""
var failed=false

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):selected=arg.trim_prefix("--only=")
	call_deferred("run")

func snap(id:String,eye:Vector3,subject:Vector3,fov:float):
	if selected!="" and id not in selected.split(","):return
	var home=town.rooms.home
	town.cam.position=home.to_global(eye)
	town.cam.look_at(home.to_global(subject),Vector3.UP)
	town.cam.fov=fov
	for j in 8:
		town.advance(.033,.031)
		await RenderingServer.frame_post_draw
	var path="res://evidence/interior_"+id+".png"
	var err=root.get_texture().get_image().save_png(path)
	if err!=OK:failed=true
	print("ROOM LENS ",id," ",root.size,"  ",eye," -> ",subject,"  ",fov)

func run():
	town=Town.new()
	root.add_child(town)
	town.initialize()
	town.street_mode=true
	town.title_view=false
	town.close_focus(true)
	town.weather({"snow":.71,"night":.61,"grid":true,"station":true,"wind":.162,"storm":.23,"heat":1.,"people":1.,"clock":1668},true)
	var start=Time.get_ticks_msec()
	var mesh=town.lib.build("interior")
	town.lib.meshes["interior"]=mesh
	town.rooms.select(town,"interior")
	var triangles=mesh.surface_get_array_index_len(0)/3
	var bounds=mesh.get_aabb()
	print("ROOM MESH ",triangles," triangles, ",mesh.surface_get_array_len(0)," vertices, ",bounds,", ",Time.get_ticks_msec()-start," ms")
	if triangles<18000 or not bounds.position.is_finite() or not bounds.size.is_finite() or bounds.size.length()>14.:failed=true
	await snap("room",Vector3(1.37,2.017,2.647),Vector3(-.38,1.63,-.75),57.)
	await snap("radio",Vector3(-.47,1.89,1.08),Vector3(-1.42,1.477,-1.073),41.)
	await snap("ledger",Vector3(-1.06,1.831,-.17),Vector3(-1.281,1.317,-.625),37.)
	await snap("register",Vector3(-1.315,1.971,-.394),Vector3(-1.31,1.314,-.628),39.)
	await snap("broadcast",Vector3(-1.177,1.786,-.242),Vector3(-1.55,1.495,-1.162),36.)
	await snap("stove",Vector3(1.919,1.615,-.064),Vector3(.651,1.428,-1.774),43.)
	await snap("bed",Vector3(.22,1.85,1.63),Vector3(3.12,1.18,-.441),49.)
	await snap("overcoat",Vector3(.71,1.789,.08),Vector3(3.78,1.634,1.695),49.)
	town.weather({"snow":.34,"night":.13,"grid":true,"station":true,"wind":.164,"storm":.124,"heat":1.,"people":1.,"clock":1668},true)
	await snap("wide",Vector3(-2.96,2.17,2.52),Vector3(.11,1.65,-.8),59.)
	await snap("family",Vector3(-.082,2.064,2.799),Vector3(.064,1.746,-1.548),58.)
	await snap("door",Vector3(-.979,2.04,-1.902),Vector3(-.218,1.739,2.706),63.)
	print("INTERIOR ",("FAIL" if failed else "PASS"))
	quit(1 if failed else 0)
