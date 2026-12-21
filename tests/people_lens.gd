extends SceneTree
## In-world camera and gait study. No screenshots of the desktop or save writes.
const Town=preload("res://world/town.gd")
var town
var people
var failures=0
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("go")
func frames(count:int):
	for i in count:
		town.advance(1./30.,1./30.)
		await RenderingServer.frame_post_draw
func snap(key:String):
	await frames(6)
	var file="res://evidence/people_"+key+".png"
	var code=root.get_texture().get_image().save_png(file)
	if code!=OK:failures+=1
	print("VIEW ",key," visible ",people.attended," near ",people.detailed," mid ",people.middle)
func angle(view:Array):
	town.cam.position=view[0]
	town.cam.look_at(view[1],Vector3.UP)
	town.cam.fov=view[2]
	town.snow_pack.position=view[0]-town.cam.global_basis.z*28.
func inspect_boot(contact):
	var worst=.0
	for i in people.ward[contact]:
		var skel=people.units[i].body
		for j in 2:
			var bone=6 if j==0 else 9
			var point=Vector3(-.107 if j==0 else .107,.0,-.04)
			var bind=skel.body_mesh.skin.get_bind_pose(bone)
			var world=skel.to_global(skel.get_bone_global_pose(bone)*bind*point)
			var clearance=world.y-people.routes.floor_at(world.x,world.z)
			worst=maxf(worst,absf(clearance))
	print("SOLE ",contact," max |gap| = %.1f mm"%(worst*1000.))
	if worst>.034:failures+=1
func camera(post:String):
	var view=people.viewpoint(post)
	angle(view)
	if town.has_method("street_lighting"):town.street_lighting(post,view[1],view[0].distance_to(view[1]),view[2])
func run_bench(tag:String):
	await frames(32)
	var data=[]
	for i in 130:
		var now=Time.get_ticks_usec()
		await frames(1)
		data.append((Time.get_ticks_usec()-now)*.001)
	data.sort()
	print(tag," ",root.size," mean=%.2f ms p95=%.2f ms"%( [data.reduce(func(a,b):return a+b,0.)/data.size(),data[123]] ))
func go():
	town=Town.new()
	root.add_child(town)
	town.initialize()
	if not town.loaded:
		print("The town cannot be loaded.")
		quit(1)
		return
	people=town.people
	town.title_view=false
	town.street_mode=true
	town.close_focus(true)
	var v={"night":.13,"grid":true,"people":1.,"station":true,"heat":1.,"pump":true,"mill":true,"snow":.52,"wind":.32,"storm":.15,"dest":["grid","site_17"]}
	town.weather(v,true)
	town.set_train("passenger",true,true)
	await frames(8)
	for tag in ["north","house","boiler","pump","school","mill","hall"]:
		camera(tag)
		await snap(tag)
		inspect_boot(tag)
	camera("north")
	angle([Vector3(11.17,2.57,-47.40),Vector3(8.51,2.39,-47.47),27.3])
	await snap("faces")
	angle([Vector3(8.4,2.55,-51.4),Vector3(8.72,2.08,-48.02),36.6])
	await snap("traveller")
	angle([Vector3(18.38,3.44,-47.42),Vector3(-11.72,3.33,-49.26),42.])
	await snap("aisle")
	v.night=.87
	v.storm=.78
	v.snow=1.
	v.crowded=true
	v.migrate=true
	v.waiting=27
	v.school_use=true
	v.dest=["boiler"]
	town.weather(v,true)
	camera("north")
	await snap("night")
	camera("hall")
	await snap("assembly")
	camera("boiler")
	await snap("nightshift")
	camera("school")
	await snap("shelter")
	camera("north")
	await run_bench("Station")
	town.street_mode=false
	town.close_focus(false)
	town.overview(true)
	await run_bench("Map")
	if people.detailed>1:failures+=1
	print("PEOPLE FINAL ",failures)
	quit(1 if failures>0 else 0)
