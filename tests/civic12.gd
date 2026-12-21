extends SceneTree
## Inspect the unlabelled buildings in the ordinary town
## and at common scale, with and without the joinery pass and with snow.
const Town=preload("res://world/town.gd")
const Arch=preload("res://world/architecture.gd")
const F=preload("res://world/forge.gd")
const Places=preload("res://data/places.gd")
const HOMES=["residence0","residence1","residence4","residence3","residence2","residence5"]
const SERVICES=["house","hall","clinic","school","plot_embassy","plot_clinic"]
const PLOTS=["plot_clinic","plot_dorm","plot_embassy"]
const OUT="res://evidence/civic12/"
var town
var bad=[]
var set_name=""
var items={}
var stage:Node3D
var cam:Camera3D
var mat:ShaderMaterial
var daylight:DirectionalLight3D

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	var args=OS.get_cmdline_user_args()
	if not args.is_empty():set_name=args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	call_deferred("run")

func audit():
	var counts=[0,0]
	for key in Arch.KEYS+["rime"]:
		var sizes=[0,0]
		for lev in 2:
			if lev==1 and key=="rime":continue
			var name=("detail_" if lev else "")+key
			var mesh=town.lib.get_close(key) if lev else town.lib.get_part(key)
			if mesh==null or mesh.get_surface_count()!=1:
				bad.append("Missing "+name)
				continue
			items[name]=mesh
			var arrays=mesh.surface_get_arrays(0)
			var vertices=arrays[Mesh.ARRAY_VERTEX]
			var normals=arrays[Mesh.ARRAY_NORMAL]
			var indices=arrays[Mesh.ARRAY_INDEX]
			var invalid=0
			for i in vertices.size():
				if not vertices[i].is_finite() or not normals[i].is_finite() or normals[i].length_squared()<.94:invalid+=1
			if invalid>0:bad.append(name+" invalid points or normals: "+str(invalid))
			if not mesh.get_aabb().size.is_finite() or indices.is_empty() or indices.size()%3:bad.append(name+" geometry")
			sizes[lev]=int(indices.size()/3)
			counts[lev]+=sizes[lev]
			if key.begins_with("residence") and not lev:
				var cap=Arch.chimney_cap(int(key.right(1)))
				if not mesh.get_aabb().grow(.03).has_point(cap):bad.append("Stack "+key)
		print("CIVIC ",key," main ",sizes[0]," near ",sizes[1]," bounds ",items[key].get_aabb())
	var old=[]
	for district in Places.BLOCKS:
		var row=[]
		for j in Places.BLOCKS[district].size():
			var slot=Arch.residence_slot(district,j)
			row.append(slot)
			var matches=0
			for entry in town.sight:
				if entry[1]!=district or entry[0].mesh!=items["residence"+str(slot)]:continue
				var site=Places.BLOCKS[district][j]
				if entry[0].position.is_equal_approx(Vector3(site[0],0.,site[1])):matches+=1
			if matches!=1:bad.append("Dwelling mismatch "+district+" "+str(j))
		if row in old:bad.append("Repeated district "+district)
		old.append(row)
		print("STREET ",district," ",row)
	print("MESH TOTAL ",counts)

func frame(label:String,settle:=4,in_valley:=true):
	for n in settle:
		if in_valley:
			town.advance(.033,.022)
			town.snow_pack.position=town.cam.position-town.cam.global_basis.z*27.
		await RenderingServer.frame_post_draw
	var picture=root.get_texture().get_image()
	if picture.save_png(OUT+label+".png")!=OK:bad.append("Snapshot "+label)
	print("LENS ",label," ",picture.get_size()," tris ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func view(label:String,eye:Vector3,subject:Vector3,fov:float):
	town.cam.position=eye
	town.cam.look_at(subject)
	town.cam.fov=fov
	await frame(label,6)

func light(snow:float,night:float,dusk:bool):
	town.weather({"snow":snow,"night":night,"storm":.138,"bearing":1,"wind":.391,"heat":1.,"grid":true,"station":dusk,"clock":410,"people":.74},true)

func check_targets():
	# Exercise the same screen-to-ray test used by pointer clicks, keeping
	# the default town angle and panning to each roof.
	town.title_view=false
	town.overview(true)
	var picks=[]
	var fixed={
		"north":Vector3(1.,9.1,-.8),
		"signal":Vector3(.0,9.432,6.4),
		"hall":Vector3(.0,16.23,-.19),
		"school":Vector3(.0,14.88,3.923),
		"clinic":Vector3(.0,8.792,.0),
		"house":Vector3(-2.267,4.837,2.339)
	}
	for id in fixed:picks.append([id,Places.loc(id)+fixed[id]])
	for id in Places.BLOCKS:
		for i in Places.BLOCKS[id].size():
			var slot=Arch.residence_slot(id,i)
			var site=Places.BLOCKS[id][i]
			var roof=Vector3(site[0],0.,site[1])
			var top=items["residence"+str(slot)].get_aabb().end.y
			picks.append([id,roof+Vector3(0.,top-1.9,.0)])
			if slot==3:
				picks.append([id,roof+Vector3(-3.158,16.51,.382).rotated(Vector3.UP,.0 if i%3!=1 else PI)])
	town.sync_plots({"0":"clinic","1":"dorm","2":"embassy"})
	for id in town.plots:
		var label="site_"+id
		var roof=town.locate(label)
		var mesh=town.plots[id].mesh
		if mesh!=items[PLOTS[int(id)]]:bad.append("Plot "+id)
		picks.append([label,roof+Vector3(.0,mesh.get_aabb().end.y-1,.0)])
	var clicks=0
	for hit in picks:
		town.cam.position=hit[1]+town.cam.global_basis.z*58.
		var screen=town.cam.unproject_position(hit[1])
		var actual=town.pick(screen)
		if actual==hit[0]:clicks+=1
		else:bad.append("Picked "+actual+" on "+hit[0]+" "+str(hit[1]))
	print("TARGETS ",clicks,"/",picks.size())

func city():
	town.cam.current=true
	town.street_mode=true
	town.title_view=false
	town.close_focus(false)
	town.set_train("",false)
	town.overview(true)
	light(.143,.112,false)
	await frame("town",14)
	await view("public",Vector3(11.31,39.74,56.31),Vector3(6.561,6.17,9.966),32.47)
	await view("west",Vector3(-94.,46.,66.),Vector3(-64.,5.1,9.),41.)
	await view("old",Vector3(19.,34.,62.),Vector3(-3.,4.,29.),45.)
	await view("east",Vector3(105.,42.,65.5),Vector3(76.,5.,8.),41.)
	town.close_focus(true)
	await view("council",Vector3(16.2,13.5,25.73),Vector3(10.0,9.621,11.),68.4)
	await view("clinic",Vector3(35.734,15.125,23.899),Vector3(22.,4.974,10.),36.)
	await view("cottage",Vector3(-19.97,7.413,25.24),Vector3(-10.,2.721,12.5),31.)
	await view("school",Vector3(27.777,12.468,73.1),Vector3(15.74,7.5,50.842),46.)
	await view("platform",Vector3(18.46,3.44,-47.48),Vector3(-6.61,3.43,-49.08),43.)
	light(.882,.298,true)
	await view("clock",Vector3(20.4,10.96,-51.74),Vector3(-.29,8.472,-66.743),41.)
	town.set_train("passenger",true,true)
	await view("station",Vector3(34.6,32.77,-15.1),Vector3(.0,6.09,-53.71),37.11)
	light(.945,.625,true)
	town.close_focus(false)
	town.overview(true)
	await frame("snow",8)
	await view("public_snow",Vector3(-6.917,34.358,44.041),Vector3(8.177,6.538,9.792),38.41)
	await view("school_snow",Vector3(24.991,19.748,67.843),Vector3(15.719,8.06,49.713),38.24)
	town.title_view=true
	town.move_camera(.0,true)
	await frame("title",8)

func studio():
	town.hide()
	stage=Node3D.new()
	root.add_child(stage)
	cam=Camera3D.new()
	root.add_child(cam)
	cam.current=true
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.near=46.
	cam.far=165.
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("445561")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b9cbdd")
	env.ambient_light_energy=.736
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=4.96
	env.tonemap_exposure=1.129
	env.ssao_enabled=true
	env.ssao_intensity=1.513
	env.ssao_radius=1.114
	env.ssao_power=1.344
	env.glow_enabled=true
	env.glow_intensity=.426
	cam.environment=env
	daylight=DirectionalLight3D.new()
	daylight.rotation_degrees=Vector3(-51.8,28.7,0.)
	daylight.light_color=Color("ffecd8")
	daylight.light_energy=1.512
	daylight.light_specular=.336
	daylight.shadow_enabled=true
	daylight.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	daylight.directional_shadow_max_distance=183.
	daylight.shadow_blur=2.38
	root.add_child(daylight)
	mat=town.mat.city.duplicate()
	mat.set_shader_parameter("dark",.241)
	mat.set_shader_parameter("grid",1.)
	mat.set_shader_parameter("wind",.29)
	var floor0=MeshInstance3D.new()
	var surface=PlaneMesh.new()
	surface.size=Vector2(520,520)
	floor0.mesh=surface
	var matte=StandardMaterial3D.new()
	matte.albedo_color=Color("35454e")
	matte.roughness=.94
	floor0.material_override=matte
	floor0.position.y=-.048
	root.add_child(floor0)

func sheet(label:String,list:Array,snow:float,tilt:float,yaw:float,details:bool):
	for item in stage.get_children():item.queue_free()
	var rows=ceili(list.size()/3.)
	cam.size=48.3 if rows==2 else 32.8
	cam.position=Vector3(.0,100.*sin(tilt),100.*cos(tilt))
	cam.look_at(Vector3.ZERO)
	mat.set_shader_parameter("snow",snow)
	var width=cam.size*float(root.size.x)/root.size.y
	var margin=.959
	var reference=Basis(Vector3.UP,yaw)
	for i in list.size():
		var unit=Node3D.new()
		stage.add_child(unit)
		for key in [list[i],"detail_"+list[i]]:
			if key.begins_with("detail") and not details:continue
			var item=MeshInstance3D.new()
			unit.add_child(item)
			item.mesh=items[key]
			item.material_override=mat
			item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if key==list[i] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var projected=Transform3D(Basis(Vector3.RIGHT,tilt)*reference,Vector3.ZERO)*items[list[i]].get_aabb()
		var at=projected.get_center()
		unit.basis=reference
		unit.position.x=(i%3-1)*(width/3.)*margin-at.x
		unit.position.z=(at.y+(floori(i/3.)-(rows-1)*.5)*cam.size*.954/rows)/sin(tilt)
	await frame(label,6,false)

func run():
	root.content_scale_size=root.size
	town=Town.new()
	root.add_child(town)
	town.initialize()
	audit()
	if set_name in ["","city"]:
		await city()
		check_targets()
	if set_name!="city":
		studio()
		if set_name in ["","housing","plates"]:
			await sheet("housing",HOMES,.121,.486,-.591,true)
			await sheet("housing_snow",HOMES,.974,.802,-.271,false)
			await sheet("backs",HOMES,.134,.453,2.48,true)
		if set_name in ["","services","plates"]:
			await sheet("landmarks",SERVICES,.133,.529,-.461,true)
			await sheet("landmarks_snow",SERVICES,.952,.833,-.34,false)
			await sheet("plots",PLOTS,.231,.461,-.549,true)
			await sheet("landmarks_north",SERVICES,.122,.69,2.593,true)
	print("CIVIC12 ",("PASS" if bad.is_empty() else "FAIL")," ",bad)
	quit(0 if bad.is_empty() else 1)
