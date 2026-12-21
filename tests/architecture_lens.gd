extends SceneTree
## Reproducible street-level lenses, rendered by the normal town and shaders.
## Run with --position 2800,200 --resolution 1920x1080 --audio-driver Dummy
## --script res://tests/architecture_lens.gd. Optionally append -- --only=<key>.
const Town=preload("res://world/town.gd")
const Arch=preload("res://world/architecture.gd")
var town
var selected=""
var failed=false

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):selected=arg.trim_prefix("--only=")
	call_deferred("run")

func snap(id:String,eye:Vector3,subject:Vector3,fov:float,frames:=7):
	if selected!="" and id not in selected.split(","):return
	town.cam.position=eye
	town.cam.look_at(subject,Vector3.UP)
	town.cam.fov=fov
	for i in frames:
		town.advance(.033,.031)
		town.snow_pack.position=eye-town.cam.global_basis.z*28.
		await RenderingServer.frame_post_draw
	var path="res://evidence/architecture_"+id+".png"
	var err=root.get_texture().get_image().save_png(path)
	if err!=OK:failed=true
	print("ARCH LENS ",id," ",root.size,"  draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," triangles=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func weather(dusk:float,snow:float,storm:float,station:bool):
	town.weather({"snow":snow,"night":dusk,"grid":true,"station":station,"wind":.162,"storm":storm,"heat":1.,"people":1.,"clock":9418},true)

func report():
	for key in Arch.KEYS:
		var counts=[]
		for part in [town.lib.get_part(key),town.lib.get_close(key)]:
			if not part or part.get_surface_count()!=1:
				counts.append(0)
				continue
			var data=part.surface_get_arrays(0)
			var bounds=part.get_aabb()
			counts.append(data[Mesh.ARRAY_INDEX].size()/3)
			if not bounds.position.is_finite() or not bounds.size.is_finite() or bounds.size.length()>77:
				print("Invalid mesh bounds ",key,"  ",bounds)
				failed=true
		print("ARCH MESH ",key,"  primary=",counts[0],"  joinery=",counts[1])
		if counts.has(0):failed=true

func run():
	town=Town.new()
	root.add_child(town)
	town.initialize()
	town.street_mode=true
	town.title_view=false
	town.close_focus(true)
	report()
	town.set_train("",false)
	weather(.14,.19,.1,false)
	await snap("aisle_day",Vector3(18.46,3.44,-47.48),Vector3(-6.61,3.43,-49.08),43,22)
	await snap("clock",Vector3(6.811,11.64,-48.88),Vector3(-.205,10.111,-64.256),35)
	await snap("station_house",Vector3(23.416,8.246,-54.463),Vector3(0,7.691,-68.138),45)
	await snap("platform_front",Vector3(13.231,4.514,-27.21),Vector3(-1.2,4.573,-44.09),42)
	await snap("cottage",Vector3(-17.394,3.814,23.84),Vector3(-10.04,2.664,13.21),37.)
	await snap("school",Vector3(27.1,7.65,70.94),Vector3(15.691,6.557,51.35),43)
	await snap("clinic",Vector3(31.736,6.7,25.446),Vector3(22,4.147,11.817),40)
	await snap("council",Vector3(3.502,8.656,22.185),Vector3(10.169,6.342,11.741),59.)
	await snap("street",Vector3(-87.394,4.645,39.735),Vector3(-61.322,5.093,29.423),44.)
	await snap("district",Vector3(-102.553,24.101,50.152),Vector3(-66.131,3.715,12.952),43.)
	await snap("roofs",Vector3(-16.101,17.616,51.245),Vector3(-8.355,5.106,29.416),44.)
	weather(.81,.941,.375,true)
	town.set_train("passenger",true,true)
	await snap("aisle",Vector3(18.46,3.44,-47.48),Vector3(-6.61,3.43,-49.08),43.)
	await snap("baggage",Vector3(14.061,2.691,-47.764),Vector3(9.809,2.124,-44.857),42.)
	await snap("clock_night",Vector3(8.762,11.559,-49.046),Vector3(-.31,10.032,-63.788),35)
	await snap("door",Vector3(-13.51,2.594,19.411),Vector3(-10.2,1.91,15.55),49)
	await snap("home",Vector3(-19.13,5.51,26.21),Vector3(-9.76,2.6,13),37)
	await snap("town",Vector3(61.25,65.89,115.22),Vector3(-13,3,-2),38.)
	print("ARCHITECTURE ",("FAIL" if failed else "PASS"))
	quit(1 if failed else 0)
