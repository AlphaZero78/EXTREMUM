extends SceneTree
## Local inspection for exterior structures only. It never writes to assets/mill.
## --script res://tests/structure_review.gd -- --cached  (the shipped cache)
## --script res://tests/structure_review.gd --           (current generators)
const Library=preload("res://world/library.gd")
const Arch=preload("res://world/architecture.gd")
const D=preload("res://data/catalog.gd")
const Paint=preload("res://world/foundry.gdshader")
const Canopy=preload("res://world/canopy.gdshader")
const Glass=preload("res://world/dome.gdshader")
const OUT="res://.work/structure_v8/"
const SKIP=["admission","interior","truck","engine","cargo","passenger","heat","saloon"]
const GROUPS=[
	["north","signal","registry","house","hall","clinic","school","residence0","residence1","residence2","residence3","residence4"],
	["residence5","boiler","pump","grid","mill","coal","lab","store","farm","lifter","hoist","reserve"],
	["plot_clinic","plot_dorm","plot_embassy","plot_exchanger","plot_farm","plot_foundry","plot_geo","plot_grain","plot_lab","plot_mill","plot_pit","plot_plant"],
	["plot_water","plot_yard","provisional","building","frame","domes","shell","blade","anemometer","bypass","covered","westfield"],
	["tree0_0","tree0_1","tree0_2","tree1_0","tree1_1","tree1_2","tree2_0","tree2_1","tree2_2","clock_hour","clock_minute","oldbelt"]
]
const VIEWS=[
	["quay",Vector3(79,6.2,-35),Vector3(55,2.38,-56.5),41.],
	["middle",Vector3(29,4.62,16.71),Vector3(48.94,.6,.11),48.],
	["south",Vector3(36.1,4.13,52.9),Vector3(47.41,.11,39),44.],
	["east",Vector3(108.22,23.23,80.66),Vector3(75.7,4.1,28.5),54.],
	["rail",Vector3(23.6,9.75,-34.1),Vector3(10.61,5.,-54.),44.],
	["concourse",Vector3(19.7,3.04,-46.76),Vector3(-2.9,3.07,-45.24),42.],
	["door",Vector3(-16.38,3.47,21.14),Vector3(-10.07,2.08,14.6),44.],
	["court",Vector3(1.44,3.57,21.5),Vector3(13.51,4.13,11.92),54.],
	["street",Vector3(-89.72,4.01,38.76),Vector3(-59.31,5.06,29.49),44.],
	["forge",Vector3(-15.,9.34,31.76),Vector3(-36.,5.,12.1),44.],
	["pipes",Vector3(-63.52,7.68,3.4),Vector3(-36.,4.27,1.32),46.],
	["mines",Vector3(-106.7,13.7,-14.9),Vector3(-76.,5.79,-35.1),52.],
	["factory",Vector3(-48.6,8.01,-1.91),Vector3(-31.,5.19,-25.9),47.],
	["power",Vector3(-19.56,6.1,-.11),Vector3(-10.,5.,-16.),48.],
	["river",Vector3(47.14,6.48,-3.91),Vector3(31.87,2.74,-12.6),49.],
	["farm",Vector3(70.54,6.86,62.73),Vector3(82.1,2.74,48.91),47.],
	["tract",Vector3(-91.44,12.1,-29.9),Vector3(-112.41,4.68,-56.34),53.],
	["north",Vector3(-49.33,23.8,-44.9),Vector3(-12.32,5.67,-82.36),48.],
	["city",Vector3(61.25,65.89,115.22),Vector3(-13.,3.,-2.),38.],
	["ice",Vector3(-20.8,12.26,39.76),Vector3(-8.34,5.46,28.97),46.],
	["vault",Vector3(45.44,11.1,39.16),Vector3(10.9,7.,28.53),49.],
	["post",Vector3(17.01,4.96,-32.02),Vector3(.44,4.77,-44.64),41.],
	["school",Vector3(27.44,6.56,66.41),Vector3(15.91,5.72,50.46),42.],
	["station",Vector3(-10.61,8.72,-50.14),Vector3(.11,7.69,-68.45),44.]
]
var args=OS.get_cmdline_user_args()
var cached="--cached" in args
var prefix="base_" if cached else "final_"
var library=Library.new()
var stage=Node3D.new()
var cam=Camera3D.new()
var inventory={}
var book={}
var mat=ShaderMaterial.new()
var leaf=ShaderMaterial.new()
var shell=ShaderMaterial.new()
var light=DirectionalLight3D.new()
var studio=Node3D.new()
var labels=[]
var failures=[]
var bytes:FileAccess

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	call_deferred("run")

func mesh_data(key:String,m:ArrayMesh):
	if not m or m.get_surface_count()!=1:
		failures.append(key+" surface")
		return
	var p=m.get_aabb()
	if not p.position.is_finite() or not p.size.is_finite():failures.append(key+" bounds")
	var data=m.surface_get_arrays(0)
	var v:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var ix:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	if not v.size() or not ix.size() or ix.size()%3!=0 or v.size()!=n.size():failures.append(key+" topology")
	inventory[key]=[v.size(),int(ix.size()/3),[p.position.x,p.position.y,p.position.z],[p.end.x,p.end.y,p.end.z]]
	bytes.store_pascal_string(key)
	bytes.store_32(v.size())
	bytes.store_32(ix.size())
	bytes.store_buffer(v.to_byte_array())
	bytes.store_buffer(n.to_byte_array())
	bytes.store_buffer(ix.to_byte_array())

func inspect():
	var names=[]
	for file in DirAccess.get_files_at(Library.CACHE):
		if not file.ends_with(".res"):continue
		var key=file.get_basename()
		if key.trim_prefix("detail_") in SKIP or key.begins_with("detail_"):continue
		names.append(key)
	var expected=Library.STREET_KEYS.duplicate()
	expected.append_array(Arch.KEYS)
	for id in D.PLANTS:expected.append("plot_"+id)
	for group in GROUPS:
		for key in group:
			if not key.begins_with("clock_"):expected.append(key)
	for key in expected:
		if key not in names:
			failures.append(key+" missing in cache")
			names.append(key)
	bytes=FileAccess.open(OUT+prefix+"surface.bin",FileAccess.WRITE)
	for key in names:
		var primary=load(Library.CACHE+key+".res") if cached else library.build(key)
		book[key]=primary
		mesh_data(key,primary)
		if key=="ground":
			var i=0
			for part in primary.get_meta("sectors",[]):
				i+=1
				mesh_data("terrain_%02d"%i,part)
			if i!=35:failures.append("terrain tile count")
		var near_path=Library.CACHE+"detail_"+key+".res"
		var detail=null
		if cached:
			if ResourceLoader.exists(near_path):detail=load(near_path)
		else:detail=library.get_close(key)
		if detail:
			book["detail_"+key]=detail
			mesh_data("detail_"+key,detail)
		elif ResourceLoader.exists(near_path):
			failures.append("missing detail "+key)
	for id in ["clock_hour","clock_minute"]:
		var hand=Arch.District.hand_mesh(id=="clock_hour")
		book[id]=hand
		mesh_data(id,hand)
	bytes.close()
	var out=FileAccess.open(OUT+prefix+"list.json",FileAccess.WRITE)
	out.store_string(JSON.stringify(inventory,"  "))
	out.close()
	print("Surface inventory ",names.size()," primary + ",book.size()-names.size()-2," detail + 2 clock hands + 35 linked terrain sectors")
	var placements=library.terrain.trees()
	var trees=FileAccess.open(OUT+prefix+"trees.csv",FileAccess.WRITE)
	for species in placements.size():
		for pose in placements[species]:
			var pos=pose.origin
			trees.store_line("%s,%.5f,%.5f,%.5f,%.5f"%[species,pos.x,pos.y,pos.z,pose.basis.get_scale().y])
	trees.close()

func environment():
	root.add_child(studio)
	studio.add_child(cam)
	cam.current=true
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=3.23
	cam.position=Vector3(0,0,5.)
	cam.look_at(Vector3.ZERO)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("405562")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b7c8d2")
	env.ambient_light_energy=.7
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=5.
	cam.environment=env
	light.rotation_degrees=Vector3(-43.,-25.,0.)
	light.light_color=Color("ffdbb4")
	light.light_energy=1.89
	light.light_specular=.26
	studio.add_child(light)
	var noise=FastNoiseLite.new()
	noise.seed=731
	noise.frequency=.046
	var tile=noise.get_seamless_image(320,320,false,false,.21)
	tile.convert(Image.FORMAT_RGB8)
	tile.generate_mipmaps()
	mat.shader=Paint
	leaf.shader=Canopy
	shell.shader=Glass
	var grit=ImageTexture.create_from_image(tile)
	for m in [mat,leaf,shell]:m.set_shader_parameter("grit",grit)
	mat.set_shader_parameter("snow",.24)
	for i in 12:
		var label=Label.new()
		root.add_child(label)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",19)
		label.modulate=Color("d4e0e4")
		labels.append(label)
	studio.add_child(stage)

func piece(key:String,index:int,fine:bool):
	var center=Node3D.new()
	stage.add_child(center)
	var bound=book[key].get_aabb()
	for name in [key,"detail_"+key]:
		if not book.has(name) or (name!=key and not fine):continue
		var item=MeshInstance3D.new()
		item.mesh=book[name]
		bound=bound.merge(item.mesh.get_aabb())
		item.material_override=(leaf if key.begins_with("tree") else (shell if key=="shell" else mat))
		center.add_child(item)
	var basis=Basis.from_euler(Vector3(.237 if fine else .394,-.59 if fine else 2.541,0))
	var box=Transform3D(basis,Vector3.ZERO)*bound
	var scale=.873/maxf(box.size.x,box.size.y)
	var origin=Vector3((index%4-1.5)*1.073,(1.-int(index/4))*1.074+.031,0)
	center.transform=Transform3D(basis.scaled(Vector3.ONE*scale),origin-box.get_center()*scale)
	var label=labels[index]
	var view=root.get_visible_rect().size
	var cell=view/Vector2(4,3)
	label.size=Vector2(cell.x,32)
	label.position=Vector2(cell.x*(index%4),cell.y*(1+int(index/4))-33)
	label.text=key

func sheet(group:int,fine:bool):
	for old in stage.get_children():
		old.free()
	for i in 12:
		piece(GROUPS[group][i],i,fine)
	for i in 2:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+prefix+"parts_%d_%d.png"%[group,int(fine)])

func world_pass():
	studio.visible=false
	for l in labels:l.visible=false
	var Town=load("res://world/town.gd")
	if not Town or not Town.can_instantiate():
		failures.append("town not ready")
		return
	var town=Town.new()
	root.add_child(town)
	# The test uses the same assets for standalone studies and the town.
	for key in book:
		if key.begins_with("detail_"):town.lib.closeups[key.trim_prefix("detail_")]=book[key]
		else:town.lib.meshes[key]=book[key]
	town.initialize()
	town.cam.current=true
	town.street_mode=true
	town.title_view=false
	town.close_focus(true)
	var w={"snow":.21,"night":.13,"grid":true,"station":true,"wind":.18,"storm":.04,
		"heat":1.,"people":1.,"clock":9418,"lifter":true,"gauge":true}
	town.weather(w,true)
	town.set_train("passenger",true,true)
	for j in VIEWS.size():
		if j==19:
			w.merge({"snow":.923,"night":.45,"storm":.157,"covered":true,"registry":true,"domes":true},true)
			town.weather(w,true)
		var view=VIEWS[j]
		town.cam.position=view[1]
		town.cam.look_at(view[2],Vector3.UP)
		town.cam.fov=view[3]
		for i in 4:
			town.advance(.033,.031)
			town.snow_pack.position=view[1]-town.cam.global_basis.z*28.
			await RenderingServer.frame_post_draw
		var photo=root.get_texture().get_image()
		photo.resize(1200,900,Image.INTERPOLATE_LANCZOS)
		photo.save_png(OUT+prefix+"world_"+view[0]+".png")
	print("World viewpoints ",VIEWS.size())

func run():
	root.msaa_3d=Viewport.MSAA_2X
	inspect()
	if DisplayServer.get_name()!="headless":
		environment()
		for group in GROUPS.size():
			for fine in [true,false]:await sheet(group,fine)
		await world_pass()
	print("Structure check ",failures)
	quit(1 if not failures.is_empty() else 0)
