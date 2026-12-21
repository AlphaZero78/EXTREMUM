extends SceneTree
## The six permanent industrial landmarks in the actual game world.
## This test uses only a Town node and its regular materials. It neither
## creates a campaign nor writes to any player's storage or settings.
const Town=preload("res://world/town.gd")
const Place=preload("res://data/places.gd")
const DEST="res://evidence/utilities12/"
const SPOTS={
	"boiler":[Vector3(14.,41.,38.),Vector3(-.384,13.688,-1.747),44.3],
	"pump":[Vector3(21.4,18.64,15.215),Vector3(1.91,3.64,-.626),40.5],
	"grid":[Vector3(10.331,15.991,20.443),Vector3(.1,5.694,-.43),41.52],
	"mill":[Vector3(17.63,24.261,26.971),Vector3(.173,9.141,.261),43.06],
	"coal":[Vector3(-7.5,25.2,23.1),Vector3(-2.163,7.262,.16),44.623],
	"lab":[Vector3(11.684,23.277,24.317),Vector3(.018,8.04,.0),47.214]
}
var world
var seen=0
var mistakes=[]
var only=[]

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func verify_mesh(id:String,m:ArrayMesh):
	if not m or m.get_surface_count()!=1:
		mistakes.append("missing "+id)
		return 0
	var a=m.surface_get_arrays(0)
	var ext=m.get_aabb()
	var n=a[Mesh.ARRAY_NORMAL]
	var degenerate=0
	for i in n:
		if not i.is_finite() or i.length_squared()<.97:degenerate+=1
	var face_count=m.surface_get_array_index_len(0)/3
	print("UTILITY ",id," triangles ",face_count," aabb ",ext," invalid normals ",degenerate)
	if degenerate!=0 or not ext.position.is_finite() or not ext.size.is_finite():mistakes.append("non-finite mesh "+id)
	return face_count

func surface(coverage:float,night:float,cloud:float,switched:=true):
	world.weather({"snow":coverage,"night":night,"storm":cloud,"wind":.69,"bearing":7,"grid":switched,"mill":switched,"pump":switched,"station":switched,"heat":1.,"coal":.911,"gauge":switched,"clock":580},true)

func capture(name_tag:String,eye:Vector3,look:Vector3,fov:float)->Image:
	world.cam.position=eye
	world.cam.look_at(look,Vector3.UP)
	world.cam.fov=fov
	world.snow_pack.position=eye+eye.direction_to(look)*minf(33.,eye.distance_to(look)*.61)
	for j in 10:
		world._update_fittings(.04,.04)
		world.people.tick(.04)
		await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	if name_tag!="" and img.save_png(DEST+name_tag+".png")!=OK:mistakes.append(name_tag)
	seen+=1
	return img

func run():
	only=Array(OS.get_cmdline_user_args())
	world=Town.new()
	root.add_child(world)
	world.initialize()
	world.title_view=false
	world.overview(true)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	var main=0
	var extra=0
	for key in SPOTS:
		main+=verify_mesh(key,world.lib.get_part(key))
		extra+=verify_mesh("detail_"+key,world.lib.get_close(key))
	print("UTILITY total base ",main," near ",extra)
	var panel=Image.create(2460,924,false,Image.FORMAT_RGB8)
	for key in SPOTS:
		if only.size()>0 and key not in only:continue
		var pt=Place.loc(key)
		var pose=SPOTS[key]
		surface(.294,.178,.095)
		var photo=await capture(key,pt+pose[0],pt+pose[1],pose[2])
		if only.is_empty():
			photo.resize(816,459,Image.INTERPOLATE_LANCZOS)
			photo.convert(Image.FORMAT_RGB8)
			var i=SPOTS.keys().find(key)
			panel.blit_rect(photo,Rect2i(0,0,816,459),Vector2i(820*(i%3)+2,462*(i/3)+2))
	if only.is_empty():
		if panel.save_png(DEST+"six.png")!=OK:mistakes.append("montage")
		await comparison(panel)
	if only.is_empty() or "district" in only:
		surface(.271,.148,.095)
		await capture("district",Vector3(10.,104.,80.),Vector3(-25.,4.,-10.),37.)
		surface(.188,.181,.278,false)
		world.overview(true)
		await capture("morning",world.cam.position,world.target,world.cam.fov)
		surface(.938,.234,.242)
		await capture("ice",Vector3(10.,104.,80.),Vector3(-25.,4.,-10.),37.)
		surface(.751,.896,.13)
		await capture("lights",Vector3(-45.,82.,-79.),Vector3(-17.,5.,-12.),43.)
	if only.is_empty() or "close" in only:
		surface(.174,.141,.087)
		await capture("sheaves",Vector3(-76.12,19.52,-22.169),Vector3(-89.73,14.82,-34.07),34.8)
		await capture("intake",Vector3(50.54,7.669,-2.717),Vector3(36.748,4.972,-13.048),38.)
		await capture("power",Vector3(-6.256,15.276,-2.11),Vector3(-11.691,7.935,-15.784),44.)
		await capture("instrument",Vector3(24.451,13.909,-1.454),Vector3(16.534,9.89,-11.185),38.)
		await capture("hook",Vector3(-26.872,6.376,-6.322),Vector3(-33.327,4.917,-15.465),42.)
		await capture("fire",Vector3(-24.513,20.18,30.79),Vector3(-34.435,8.877,13.236),43.)
	print("UTILITY views ",seen," issues ",mistakes)
	quit(0 if mistakes.is_empty() else 1)
func comparison(current:Image):
	# Optional side-by-side proof with the last shipping mesh archive. All
	# other scenery remains unchanged. Each top row is the older mesh.
	const BEFORE="res://.work/previous/before12/mill/"
	if not FileAccess.file_exists(BEFORE+"boiler.res"):return
	var prior={}
	for key in SPOTS:
		for slot in [key,"detail_"+key]:
			if not FileAccess.file_exists(BEFORE+slot+".res"):return
			var archive=ResourceLoader.load(BEFORE+slot+".res","ArrayMesh",ResourceLoader.CACHE_MODE_IGNORE)
			if not archive:return
			prior[slot]=archive
	for key in SPOTS:
		var object=world.buildings[key]
		object.mesh=prior[key]
		object.get_node("Joinery").mesh=prior["detail_"+key]
	var poster=Image.create(2460,1860,false,Image.FORMAT_RGB8)
	for key in SPOTS:
		var i=SPOTS.keys().find(key)
		var p=Place.loc(key)
		var pose=SPOTS[key]
		var frame=await capture("",p+pose[0],p+pose[1],pose[2])
		frame.resize(816,459,Image.INTERPOLATE_LANCZOS)
		frame.convert(Image.FORMAT_RGB8)
		var x=820*(i%3)+2
		var y=462*(i/3)+2
		var target_y=936*(i/3)+2
		poster.blit_rect(frame,Rect2i(0,0,816,459),Vector2i(x,target_y))
		poster.blit_rect(current,Rect2i(x,y,816,459),Vector2i(x,target_y+462))
	if poster.save_png(DEST+"revision.png")!=OK:mistakes.append("comparison")
	for key in SPOTS:
		var object=world.buildings[key]
		object.mesh=world.lib.get_part(key)
		object.get_node("Joinery").mesh=world.lib.get_close(key)
