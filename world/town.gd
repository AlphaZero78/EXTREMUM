extends Node3D

const Lib=preload("res://world/library.gd")
const Life=preload("res://world/life.gd")
const Airflow=preload("res://sim/air.gd")
const Valley=preload("res://world/valley.gd")
const P=preload("res://data/places.gd")
const Foundry=preload("res://world/foundry.gdshader")
const Land=preload("res://world/ground.gdshader")
const Canopy=preload("res://world/canopy.gdshader")
const Water=preload("res://world/river.gdshader")
const Air=preload("res://world/aurora.gdshader")
const Torch=preload("res://world/torch.gdshader")
const Vapor=preload("res://world/vapor.gdshader")
const Sleet=preload("res://world/sleet.gdshader")
const Signs=preload("res://assets/fonts/NotoSansSC-VF.ttf")
const PAL={ "city":true,"north":true,"boiler":true,"grid":true,"pump":true,"west":true,"old":true,"east":true,"mill":true,"lab":true,"school":true,"hall":true,"clinic":true,"farm":true,"house":true,"coal":true }
signal train_signal(event: String)
var lib=Lib.new()
var cam=Camera3D.new()
var optical=CameraAttributesPractical.new()
var focused_light:OmniLight3D
var last_lens=""
var env=Environment.new()
var sky_mat=ShaderMaterial.new()
var bank_mist:ShaderMaterial
var fog_bank:FogVolume
var ground_mat=ShaderMaterial.new()
var canopy_mat=ShaderMaterial.new()
var water_mat=ShaderMaterial.new()
var sun=DirectionalLight3D.new()
var mat={}
var flecks=ShaderMaterial.new()
var grit:Texture2D
var snow_pack:MultiMeshInstance3D
var people=Life.new()
var rooms=preload("res://world/rooms.gd").new()
var lamps=[]
var chimneys=[]
var light_mat={}
var snow=1.0
var dusk=0.5
var tempest=0.15
var current_weather={}
var baggage
var loaded=false
var title_view=true
var street_mode=false
var selected=""
var train=Node3D.new()
var loco:MeshInstance3D
var cars=[]
var train_fog:MultiMeshInstance3D
var train_kind=""
var elapsed=0.0
var train_time=0.0
var train_status="idle"
var route_start=-210.0
var target=Vector3(0,0,-4)
var yaw=0.24
var pitch=0.81
var zoom=155.0
var goal_target=target
var goal_yaw=yaw
var goal_pitch=pitch
var goal_zoom=zoom
var ease_speed=7.7
var bypass:MeshInstance3D
var black_gold:MeshInstance3D
var lit_sign:Label3D
var plots={}
var plotdata={}
var buildings:Dictionary={}
var trucks=[]
var road_time=[0.,103.34,206.68]
var road_speed=[3.3,3.72,4.14]
var shapes=[]
var sight=[]
var detail_nodes=[]
var park=[]
var road_fit=preload("res://world/industrial/road_contact.gd").new()

var curtain=[]
var proximity={}
var preview:MeshInstance3D
var preview_mat=StandardMaterial3D.new()
var trees=[]
var quiet=false
var quality=2
var render_limit=1.
var antialias=0
var lock_scale=false
var frame_limit=0
var load_step=0
var economical_shadows=false
var shadow_recovery=0
var near_view=false
var worker_lens=false
var tracking_guard=preload("res://world/people/worker_camera.gd").new()
var follow_heading=Vector3.ZERO
var last_budget_step=-1
var budget_elapsed=.0
var budget_frames=0
var clear_intervals=0
var budget_hold=.0
var still_frame=false
var lights_on=true
var last_visibility=""
var extras={}
var steel_wheels=[]
var sign_font=FontVariation.new()
var glass_material:ShaderMaterial
var site_effects={}
var extra_fog=[]
var street_signs=[]
var physics_clock=0.0
var school_ring=0.
var idle_grain:Variant=null
var heat_limit=-1

func _material(shader: Shader) -> ShaderMaterial:
	var m=ShaderMaterial.new()
	m.shader=shader
	if shader!=Torch and shader!=Sleet:
		m.set_shader_parameter("grit",grit)
	return m

func _mesh(id:String,pt:Vector3,material:Material,parent:Node3D=null,rot:=0.0) -> MeshInstance3D:
	var obj=MeshInstance3D.new()
	obj.name=id
	obj.mesh=lib.get_part(id)
	obj.material_override=material
	obj.position=pt
	obj.rotation.y=rot
	if parent==null: add_child(obj)
	else: parent.add_child(obj)
	set_details(obj,id)
	return obj

func set_details(subject:MeshInstance3D,id:String) -> void:
	var piece=lib.get_close(id)
	var closeup=subject.get_node_or_null("Joinery")
	if not piece:
		if closeup:closeup.visible=false
		return
	if closeup==null:
		closeup=MeshInstance3D.new()
		closeup.name="Joinery"
		closeup.material_override=subject.material_override
		subject.add_child(closeup)
		detail_nodes.append(closeup)
	closeup.mesh=piece
	closeup.visible=true
	closeup.visibility_range_end=[36.,61.,86.][quality]
	closeup.visibility_range_end_margin=6.
	closeup.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _label(content:String,pt:Vector3,sc:float,light:=false) -> Label3D:
	var txt=Label3D.new()
	txt.font=sign_font
	txt.font_size=124
	txt.text=content
	txt.pixel_size=sc/124.0
	txt.position=pt
	txt.outline_size=7
	txt.double_sided=false
	txt.shaded=not light
	txt.modulate=Color("f0d7a1")
	txt.outline_modulate=Color("192729")
	txt.visibility_range_end=215
	add_child(txt)
	return txt

func initialize() -> void:
	name="Huifeng"
	sign_font.base_font=Signs
	sign_font.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("weight"):690}
	var noise=FastNoiseLite.new()
	noise.seed=7101
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency=0.021
	noise.fractal_octaves=5
	# Encode noise octaves independently in RGB. Reuse the same tile for all surfaces.
	var f1=noise.get_seamless_image(384,384,false,false,0.23)
	noise.seed=410
	noise.frequency=0.055
	noise.noise_type=FastNoiseLite.TYPE_PERLIN
	var f2=noise.get_seamless_image(384,384,false,false,0.23)
	noise.seed=3030
	noise.frequency=0.175
	var f3=noise.get_seamless_image(384,384,false,false,0.23)
	var texture=Image.create(384,384,false,Image.FORMAT_RGBA8)
	for i in range(384):
		for j in range(384):
			texture.set_pixel(i,j,Color(f1.get_pixel(i,j).r,f2.get_pixel(i,j).r,f3.get_pixel(i,j).r))
	texture.generate_mipmaps()
	grit=ImageTexture.create_from_image(texture)
	for key in PAL:
		mat[key]=_material(Foundry)
	for key in ["city","north","boiler","engine","pump","west","house","mill"]:
		light_mat[key]=_material(Torch)
	ground_mat=_material(Land)
	canopy_mat=_material(Canopy)
	water_mat=_material(Water)
	sky_mat=_material(Air)
	flecks=_material(Sleet)
	light_mat.boiler.set_shader_parameter("tint",Color("ff994d"))
	light_mat.north.set_shader_parameter("tint",Color("ffbf83"))
	light_mat.engine.set_shader_parameter("tint",Color("ffe9b8"))
	_setup_sky()
	var land=_mesh("ground",Vector3.ZERO,ground_mat)
	land.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for part in land.mesh.get_meta("sectors",[]):
		var tile=MeshInstance3D.new()
		tile.mesh=part
		tile.material_override=ground_mat
		tile.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		land.add_child(tile)
	_mesh("water",Vector3.ZERO,water_mat).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mesh("river_works",Vector3.ZERO,mat.city)
	_mesh("rails",Vector3.ZERO,mat.city)
	_mesh("edges",Vector3.ZERO,mat.city)
	_mesh("oldbelt",Vector3.ZERO,mat.city)
	_mesh("pipes",Vector3.ZERO,mat.city)
	bypass=_mesh("bypass",Vector3.ZERO,mat.city)
	bypass.visible=false
	for id in ["north","signal","boiler","coal","mill","pump","grid","school","lab","store","farm","house","hall","clinic"]:
		var mesh=_mesh(id,P.loc(id),mat.get(id,mat.north if id=="signal" else mat.city))
		buildings[id]=mesh
		register_structure(mesh,id)
		_add_shape(id,mesh.position,Vector3(P.PLACES[id][3],P.PLACES[id][5],P.PLACES[id][4]))
	_add_shape("coal",P.loc("coal")+Vector3(-13.2,0,.14),Vector3(6.1,18.3,5.2))
	_add_shape("hall",P.loc("hall")+Vector3(0,0,-.19),Vector3(6.36,16.93,6.36))
	_add_shape("school",P.loc("school")+Vector3(0,0,3.92),Vector3(3.37,15.46,2.13))
	_add_shape("grid",P.loc("grid")+Vector3(0,0,-2.8),Vector3(10.4,13.5,2.3))
	_add_shape("pump",P.loc("pump")+Vector3(9.,0,-.5),Vector3(6.,5.1,10.))
	_add_shape("farm",P.loc("farm")+Vector3(-11.74,0,.88),Vector3(4.4,10.,2.6))
	for id in ["west","old","east"]:
		var j=0
		for pair in P.BLOCKS[id]:
			var pt=Vector3(pair[0],0,pair[1])
			var slot=Lib.Architecture.residence_slot(id,j)
			var rot=0.0 if j%3!=1 else PI
			var residence=_mesh("residence"+str(slot),pt,mat[id],null,rot)
			register_structure(residence,id)
			_add_shape(id,pt,Vector3(12.8,[11.94,12.47,9.44,13.97,12.18,14.36][slot],8.84))
			if slot==3:_add_shape(id,pt+Vector3(-3.158,0,.382).rotated(Vector3.UP,rot),Vector3(3.73,16.68,3.73))
			j+=1
	_add_shape("pipe",Vector3(-48,0,8),Vector3(4,5.4,10))
	_add_shape("gate",Vector3(-114,0,-56),Vector3(12,9,12))
	for i in Valley.SITES.size():
		_add_shape("site_"+str(i),Valley.site(i),Vector3(13,0.63,10.8))
	black_gold=_mesh("reserve",P.loc("coal"),mat.coal)
	baggage=preload("res://world/architecture/baggage.gd").new().install(self)
	_label("试 验 所",Vector3(14,6.1,-6.67),0.78)
	_label("山 谷 学 校",Vector3(16,8.26,54.91),0.81)
	lit_sign=_label("回  风  北  站",Vector3(0,6.54,-41.21),1.29,true)
	_label("回 风 镇",Vector3(10,5.2,17.01),0.63)
	_label("变 电",Vector3(-11,7.21,-9.88),0.55)
	_make_trees()
	_setup_lamps()
	_train_setup()
	_setup_weather()
	_add_fittings()
	_add_avenues()
	people.name="StreetLife"
	add_child(people)
	people.prepare(cam,mat.city)
	rooms.initialize(self)
	for i in 3:
		trucks.append(_mesh("truck",Vector3.ZERO,mat.city))
	for q in P.PARKING:
		park.append(_mesh("truck",Vector3(q[0],0.1,q[1]),mat.city,null,q[2]))
		road_fit.place(park.back(),q[0],q[1],q[2])
	preview_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	preview_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	preview_mat.albedo_color=Color(0.62,0.95,0.84,0.42)
	preview=_mesh("provisional",Vector3.ZERO,preview_mat)
	preview.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	preview.hide()
	tracking_guard.collect(get_children().filter(func(node):return node not in trucks))
	loaded=true
	apply_quality(quality)
	weather({"snow":1.0,"night":0.5,"grid":true,"station":true,"wind":0.62,"storm":0.31,"heat":1.0},true)
	move_camera(0.01,true)

func _add_shape(id:String,pt:Vector3,dim:Vector3) -> void:
	shapes.append([id,AABB(pt-Vector3(dim.x/2,0,dim.z/2),dim)])

func _make_trees() -> void:
	var forest=lib.terrain.trees()
	for kind in forest.size():
		var parcels={}
		for pose in forest[kind]:
			var pos=pose.origin
			# A mountain parcel can overlap the river in plan view. Classify
			# each tree before grouping so a handful of trees on the bank do
			# not force the entire mountainside to use detailed branch tips.
			var riverside=absf(pos.z)<86. and absf(pos.x-Valley.stream(pos.z))<18.
			var key=Vector3i(floori(pos.x/61.),floori(pos.z/61.),int(riverside))
			if not parcels.has(key):parcels[key]=[]
			parcels[key].append(pose)
		for key in parcels:
			var group=parcels[key]
			var base=Vector3.ZERO
			for pose in group:base+=pose.origin
			base/=group.size()
			var on_bank=key.z==1
			var special=group.size()<=7 and base.y>20.
			_tree_cluster(group,kind,0,base,112. if on_bank else (0.0 if special else 95.),0.)
			if not special:
				_tree_cluster(group,kind,2 if on_bank else 1,base,0.,112. if on_bank else 95.)
				# Keep a coherent tree silhouette in the shadow map without
				# drawing individual needles in every sun cascade.
				if on_bank:_tree_cluster(group,kind,1,base,0.,112.,true)

func _tree_cluster(group:Array,id:int,kind:int,base:Vector3,near:float,far:float,shadow_only:=false):
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=lib.get_part("tree"+str(id)+"_"+str(kind))
	batch.instance_count=group.size()
	for i in group.size():
		var pose=group[i]
		pose.origin-=base
		batch.set_instance_transform(i,pose)
	var packed=MultiMeshInstance3D.new()
	packed.multimesh=batch
	packed.material_override=canopy_mat
	packed.position=base
	packed.visibility_range_begin=near
	packed.visibility_range_end=far
	packed.set_meta("foliage",kind)
	packed.set_meta("shadow_only",shadow_only)
	packed.set_meta("low",near)
	packed.set_meta("high",far)
	packed.name="Slopes"
	trees.append(packed)
	add_child(packed)

func _setup_sky() -> void:
	var sky=Sky.new()
	sky.sky_material=sky_mat
	sky.radiance_size=Sky.RADIANCE_SIZE_256
	sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL
	env.sky=sky
	env.background_mode=Environment.BG_SKY
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=4.62
	env.tonemap_exposure=.986
	env.glow_enabled=true
	env.glow_strength=.845
	env.glow_intensity=0.47
	env.glow_bloom=.016
	env.glow_hdr_threshold=1.36
	env.glow_hdr_scale=1.26
	env.glow_hdr_luminance_cap=6.8
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled=true
	env.fog_sky_affect=.17
	env.fog_aerial_perspective=.121
	env.fog_height=4.1
	env.fog_height_density=0.018
	# A shallow volume gives the furnace and platform lights something
	# to scatter through without filling the interior views with blue fog.
	bank_mist=_material(preload("res://world/valley_air.gdshader"))
	fog_bank=FogVolume.new()
	fog_bank.name="RiverMist"
	fog_bank.size=Vector3(338.,51.,267.)
	fog_bank.position=Vector3(.0,15.2,-1.7)
	fog_bank.material=bank_mist
	add_child(fog_bank)
	env.volumetric_fog_density=.0
	env.volumetric_fog_anisotropy=.29
	env.volumetric_fog_gi_inject=0.
	env.volumetric_fog_ambient_inject=.88
	env.volumetric_fog_sky_affect=.08
	env.volumetric_fog_detail_spread=.985
	env.volumetric_fog_temporal_reprojection_enabled=true
	env.volumetric_fog_temporal_reprojection_amount=.66
	env.ssao_enabled=true
	env.ssao_intensity=1.691
	env.ssao_radius=2.64
	env.ssao_power=1.42
	env.ssao_light_affect=.319
	env.ssao_detail=.642
	env.ssao_horizon=.05
	env.adjustment_enabled=true
	env.adjustment_contrast=1.041
	env.adjustment_saturation=.903
	var w=WorldEnvironment.new()
	w.environment=env
	add_child(w)
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance=362.0
	sun.directional_shadow_blend_splits=true
	sun.directional_shadow_split_1=0.18
	sun.directional_shadow_split_2=0.4
	sun.directional_shadow_split_3=0.68
	sun.light_angular_distance=.97
	sun.light_specular=.729
	sun.light_volumetric_fog_energy=.84
	sun.shadow_bias=.027
	sun.shadow_normal_bias=1.04
	sun.shadow_blur=1.184
	add_child(sun)
	cam.name="Camera"
	cam.attributes=optical
	optical.dof_blur_amount=.032
	cam.near=0.125
	cam.far=1740.0
	cam.fov=38.0
	add_child(cam)
	cam.current=true

func _glow(pos:Vector3,category:String,size:float,node:Node3D=null) -> void:
	var item=MeshInstance3D.new()
	var q=QuadMesh.new()
	q.size=Vector2.ONE*size
	item.mesh=q
	item.position=pos
	item.material_override=light_mat[category]
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if node: node.add_child(item)
	else: add_child(item)

func _omni(at:Vector3,distance:float,energy:float,col:Color,id:String,parent_node:Node3D=null) -> void:
	var lamp=OmniLight3D.new()
	lamp.omni_range=distance
	lamp.light_size=.418
	lamp.light_specular=.092 if id=="north" else .12
	lamp.light_color=col.lerp(Color("fff3dd"),.21 if id=="north" else .123)
	lamp.light_volumetric_fog_energy=1.371 if id in ["north","boiler"] else .646
	lamp.omni_attenuation=1.297
	lamp.light_energy=energy
	lamp.shadow_enabled=false
	lamp.position=at
	if parent_node: parent_node.add_child(lamp)
	else: add_child(lamp)
	lamps.append([lamp,id,energy])

func _setup_lamps() -> void:
	for x in [-50,-21,14,42,80]:
		_glow(Vector3(x+1.39,5.87,-43),"city",5.89)
	for x in [-90,-74,-55,-21,-1,17,31,72,92]:
		for z in [2.6,41.66]:
			_glow(Vector3(x-1.39,5.09,z),"city",6.71)
			_omni(Vector3(x-1.39,4.81,z),9.3,5.45,Color("ffaf59"),"city")
	for z in [-33,-21,-9,13,31,48,62]:
		_glow(Vector3(1.39,5.47,z),"city",6.12)
		_omni(Vector3(1.39,5.2,z),9.8,4.7,Color("ffc983"),"city")
	for i in range(5):
		var x=(i*2.0-4.5)*4.87+1.75
		for z in [-44.62,-50.34]:
			_glow(Vector3(x,4.14,z),"north",5.24)
			_omni(Vector3(x,3.88,z),8.57,3.29,Color("ffb865"),"north")
	for x in [-39.9,-37.5,-35.1]:
		_glow(Vector3(x,1.47,21.97),"boiler",4.56)
	_omni(Vector3(-37.65,2.15,23.15),9.8,4.274,Color("ffa85c"),"boiler")
	_omni(Vector3(-9.19,1.9,16.55),8.95,4.7,Color("ffac4e"),"house")
	_omni(Vector3(13.29,2.6,15.66),10.65,5.9,Color("ffbc66"),"city")
	_omni(Vector3(36,3.72,-5.96),11.31,5.12,Color("92dcff"),"pump")
	_omni(Vector3(-35,3.76,-16),11.31,5.73,Color("ff992e"),"mill")
	for p in [[-38.3,27.71,4.2],[-30.11,31.3,4.9],[-46,20,-26],[-30,16.11,-49]]:
		_glow(Vector3(p[0],p[1],p[2]),"boiler",3.34)

func _cloud(pos:Vector3,kind:float,breadth:float,strength:float,id:String,parent_node:Node3D=null) -> MultiMeshInstance3D:
	var paste=_material(Vapor)
	paste.set_shader_parameter("breadth",breadth)
	paste.set_shader_parameter("soot",kind)
	paste.set_shader_parameter("intensity",strength)
	var puff=_particles(30,paste,85*breadth,parent_node)
	puff.position=pos
	chimneys.append([puff,id,strength])
	return puff

func _particles(amount:int,m:Material,span:float,parent_node:Node3D=null) -> MultiMeshInstance3D:
	var r=MultiMesh.new()
	r.transform_format=MultiMesh.TRANSFORM_3D
	r.mesh=QuadMesh.new()
	r.instance_count=amount
	for i in amount:
		r.set_instance_transform(i,Transform3D.IDENTITY)
	r.custom_aabb=AABB(-Vector3.ONE*span,Vector3.ONE*span*2)
	var obj=MultiMeshInstance3D.new()
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	obj.multimesh=r
	obj.material_override=m
	if parent_node: parent_node.add_child(obj)
	else: add_child(obj)
	return obj

func _setup_weather() -> void:
	_cloud(Vector3(-38.3,27.41,4.2),0.94,1.02,0.77,"boiler")
	_cloud(Vector3(-29.7,30.36,4.2),0.78,1.42,0.69,"boiler")
	_cloud(Vector3(-46,20.06,-26),0.84,0.89,0.52,"mill")
	_cloud(Vector3(28.3,10.7,-21),0.03,0.52,0.46,"pump")
	_cloud(Vector3(24.5,7.1,-11),0.04,0.7,0.38,"city")
	_cloud(Vector3(-10,5.66,11),0.31,0.38,0.53,"house")
	for s in [-1.,1.]:
		_cloud(Vector3(16.+6.691*s,12.97,48.623),.32,.49,.27,"school")
		_cloud(Vector3(10.+3.686*s,12.081,9.48),.18,.39,.26,"hall")
		_cloud(Vector3(9.579*s,10.256,-70.026),.33,.51,.29,"north")
	_cloud(Vector3(25.46,9.384,9.733),.21,.49,.35,"clinic")
	_cloud(Vector3(-48.12,4.9,6.1),0.01,0.31,0.71,"boiler")
	for p in [[-111,34,-74],[-111,30,-44],[-100,25,-89],[-53,19,-92],[96,24,-87],[-112,23,76]]:
		_cloud(Vector3(p[0],p[1],p[2]),0.68,1.43,0.57,"city")
	for area in P.BLOCKS:
		for i in range(1,7,2):
			var p=P.BLOCKS[area][i]
			var slot=Lib.Architecture.residence_slot(area,i)
			var rot=0.0 if i%3!=1 else PI
			var cap=Lib.Architecture.chimney_cap(slot)
			_cloud(Vector3(p[0],0,p[1])+cap.rotated(Vector3.UP,rot),0.52,0.49,0.31,area)
	snow_pack=_particles(12400,flecks,222)
	
func _train_setup() -> void:
	add_child(train)
	train.position=Vector3(0,0.306,-54)
	loco=_mesh("engine",Vector3.ZERO,mat.north,train)
	for i in 7: cars.append(_mesh("cargo",Vector3(-14.45-i*13.2,0,0),mat.north,train))
	train_fog=_cloud(Vector3(-3.67,5.28,0),0.6,0.59,0.7,"engine",train)
	_glow(Vector3(6.68,4.93,0),"engine",5.02,train)
	# An outward beam illuminates the track. Omnidirectional cab lights
	# would bounce straight back through the driver's windows.
	var headlight=SpotLight3D.new()
	headlight.spot_range=35.
	headlight.spot_attenuation=1.32
	headlight.spot_angle=29.
	headlight.light_energy=8.81
	headlight.light_volumetric_fog_energy=.686
	headlight.light_size=.33
	headlight.light_color=Color("ffd79a")
	headlight.light_specular=.26
	headlight.position=Vector3(6.88,4.88,0)
	headlight.rotation=Vector3(-.219,-PI/2.,0)
	train.add_child(headlight)
	train.hide()

func set_train(kind:String,stop:bool,instant:=false) -> void:
	if kind=="":
		train.hide()
		train_status="idle"
		return
	train.visible=true
	for j in cars.size():
		var role=kind
		if j==0 and kind=="passenger":role="saloon"
		if j>3 and kind=="passenger": role="cargo"
		cars[j].mesh=lib.get_part(role)
		set_details(cars[j],role)
	train_kind=kind
	train_time=0.0
	train_status="wait" if instant else ("approach" if stop else "through")
	train.position.x=18.0 if instant else -152.0
	if not instant: train_signal.emit("whistle")

func wheels(node:MeshInstance3D,distance_covered:float) -> void:
	node.set_instance_shader_parameter("odometer",distance_covered)
	if node.has_node("Joinery"):
		node.get_node("Joinery").set_instance_shader_parameter("odometer",distance_covered)

func _move_train(delta:float) -> void:
	if not train.visible: return
	var before=train_time
	train_time+=delta
	var tx=train_time
	if train_status=="wait":
		train.position.x=18.
	elif train_status=="approach":
		if tx>=5.8 and before<5.8: train_signal.emit("brakes")
		if tx<9.0: train.position.x=18.0-170.0*pow(1.-tx/9.,1.81)
		else:
			train.position.x=18.0
			train_status="unload"
			train_time=0.0
			train_signal.emit("coal" if train_kind=="cargo" else "steam")
	elif train_status=="unload":
		if tx>10.0:
			train_status="depart"
			train_time=0.0
			train_signal.emit("whistle")
	elif train_status=="depart":
		train.position.x=18.0+tx*tx*2.33
		if train.position.x>224.0: set_train("",false)
	else:
		train.position.x=-152+tx*29.0
		if train.position.x>225: set_train("",false)
	if train_status!="wait" and train_status!="idle":
		var shift=train.position.x+152.0
		wheels(loco,shift)
		for car in cars:wheels(car,shift)

func apply_quality(q:int) -> void:
	if quality!=q:
		load_step=0
		economical_shadows=false
		shadow_recovery=0
	quality=q
	render_settings()
	for group in trees:
		var tier=group.get_meta("foliage",0)
		if group.get_meta("shadow_only",false):
			group.visible=q==2
			group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		else:
			group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if tier==1 and q==2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var scale_factor=[0.38,0.74,1.0][q]
		group.visibility_range_begin=group.get_meta("low",0.)*scale_factor
		group.visibility_range_end=group.get_meta("high",0.)*scale_factor
	for detail in detail_nodes: detail.visibility_range_end=[36.,61.,86.][q]
	if loaded: weather(current_weather,true)

func in_coach()->bool:
	return rooms.location=="saloon" and rooms.passenger_present(self)

func sun_filter(cloud:float):
	# A single filtered sunlight pass suffices for a covered aisle.
	# Keep true area shadows on the local lights and in the open valley.
	var under_roof=in_coach()
	var disk=quality==2 and not economical_shadows and load_step<2 and not under_roof
	sun.light_angular_distance=(.879+.932*cloud) if disk else .0
	sun.shadow_blur=1.81 if under_roof else (1.184 if disk else 1.499+.48*cloud)

func adjust_shadow_range():
	var inside=in_coach() or rooms.location in ["interior","seventh"]
	var two=near_view or quality<2 or load_step>0 or economical_shadows
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if two else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	var distance=minf([188.,265.,300.][quality],[300.,265.,231.,195.][load_step])
	if economical_shadows:distance=minf(255.,distance)
	sun.directional_shadow_max_distance=(26. if inside else 84.) if near_view else distance
	sun.directional_shadow_split_1=(.32 if inside else .153) if near_view else (.36 if two else .18)
	sun.directional_shadow_blend_splits=load_step<2
	sun.directional_shadow_split_2=.275 if near_view else .4
	sun.shadow_normal_bias=.612 if near_view else .89
	if near_view and in_coach():
		sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance=23.
	sun_filter(clampf(.045+tempest*.932,.0,1.))
	air_quality()

func air_quality():
	var interior=in_coach() or rooms.location in ["interior","seventh"]
	var scattering=quality==2 and load_step<2 and not interior
	if fog_bank:fog_bank.visible=scattering
	if env.volumetric_fog_enabled!=scattering:env.volumetric_fog_enabled=scattering
	env.volumetric_fog_length=113. if near_view else 296.
	env.volumetric_fog_temporal_reprojection_amount=.56 if near_view else .728
	env.ssao_radius=(.52 if near_view else 2.45) if not interior else .249
	env.ssao_intensity=1.495 if near_view else 1.691
	env.ssao_detail=.739 if near_view else .642
	env.ssao_light_affect=.409 if near_view else .319

func weather_particles():
	if not snow_pack:return
	var volume=[4100,8200,12400][quality]
	snow_pack.multimesh.visible_instance_count=int((.23+tempest*.77)*volume*[1.,.95,.83,.72][load_step])

func render_settings():
	# Keep the UI at native resolution. No population, character quality,
	# traffic, light power or weather state is driven by this feedback loop.
	var view=get_viewport()
	if not view:return
	var ratios=[[.72,.692,.66,.635],[.89,.842,.783,.709],[1.,.916,.838,.75]]
	var ratio=clampf(render_limit*ratios[2 if lock_scale else quality][load_step],.5,1.)
	# 0 follows the quality preset. Explicit selections survive load changes.
	var aa=antialias
	if aa==0:aa=3 if quality==2 and load_step==0 else 2
	view.msaa_3d=Viewport.MSAA_4X if aa==4 else (Viewport.MSAA_2X if aa==3 else Viewport.MSAA_DISABLED)
	view.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA if aa==2 else Viewport.SCREEN_SPACE_AA_DISABLED
	view.scaling_3d_mode=Viewport.SCALING_3D_MODE_FSR if ratio<.999 else Viewport.SCALING_3D_MODE_BILINEAR
	view.scaling_3d_scale=ratio
	view.fsr_sharpness=.74
	env.ssao_enabled=quality>=1 and load_step<3
	env.glow_enabled=quality>0
	sun.shadow_enabled=true
	adjust_shadow_range()
	weather_particles()
	budget_elapsed=0.
	budget_frames=0
	clear_intervals=0
	budget_hold=.47
	last_budget_step=load_step

func budget_frame(dt:float,adaptive:bool):
	if still_frame:return
	if not adaptive:
		if load_step!=0 or economical_shadows:
			load_step=0
			economical_shadows=false
			shadow_recovery=0
			render_settings()
		return
	if not visible or dt>.128 or dt<=0. or not loaded:return
	if budget_hold>0.:
		budget_hold-=dt
		return
	budget_elapsed+=dt
	budget_frames+=1
	if budget_elapsed<1.22 or budget_frames<22:return
	var mean=budget_elapsed*1000./budget_frames
	budget_elapsed=0.
	budget_frames=0
	var next=load_step
	# One dropped frame cannot trigger a transition. Climb back more slowly
	# than we step down, avoiding resolution changes on every camera cut.
	var ceiling=1000./frame_limit if frame_limit>0 else 0.
	# Keep the selected raster for modest, sustained pressure. Filter a
	# smaller sun shadow map range before resorting to full-scene scaling.
	# Never treat an intentional 30 fps cap as a slow GPU, or use a quiet
	# indoor shot as a reason to turn on more expensive outdoor shadows.
	if quality==2 and not in_coach() and not rooms.location in ["interior","seventh"]:
		if not economical_shadows and mean>maxf(18.39,ceiling+1.848):
			economical_shadows=true
			shadow_recovery=0
			adjust_shadow_range()
			budget_hold=.37
			if mean<maxf(29.,ceiling+8.):return
		elif economical_shadows and load_step==0:
			shadow_recovery=shadow_recovery+1 if mean<maxf(13.32,ceiling-.253) else 0
			if shadow_recovery>=6:
				shadow_recovery=0
				economical_shadows=false
				adjust_shadow_range()
				budget_hold=.51
	# Keep a thirty-frame cap stable. On a desktop that can almost keep
	# sixty, use the first adaptive step (FXAA, 91.6% on High) before a
	# sustained slow frame develops. Explicit display locks take priority.
	var threshold=maxf(24.5,ceiling+4.)
	if load_step==0 and not lock_scale and quality==2 and antialias==0:
		threshold=maxf(18.54,ceiling+1.94)
	if mean>threshold:
		clear_intervals=0
		next=mini(3,load_step+(2 if mean>maxf(32.,ceiling+10.) else 1))
	elif mean<(maxf(15.12,ceiling-.12) if load_step==1 and quality==2 else maxf(17.35,ceiling+1.5)) and load_step>0:
		clear_intervals+=1
		if clear_intervals>=7:next=load_step-1
	else:clear_intervals=0
	if next!=load_step:
		load_step=next
		render_settings()

func power(id:String) -> float:
	match id:
		"engine": return 1.0
		"north": return float(current_weather.get("station",true))
		"boiler","house": return float(current_weather.get("heat",1.0))
		"pump","mill": return float(current_weather.get(id,current_weather.get("grid",false)))
		_: return float(current_weather.get("grid",false))

func evacuated(snapshot:Dictionary,leaving:bool)->Dictionary:
	var silent=snapshot.duplicate()
	silent.merge({"station":false,"heat":.0,"westheat":.0,"vpower":false,
		"grid":false,"mill":false,"pump":false,"migrate":leaving,
		"people":.37 if leaving else .0,"waiting":0,"crowded":false,
		"empty_town":true,"dest":[]},true)
	return silent

func wind_direction(v:Dictionary)->Vector2:
	if v.has("bearing"):return Airflow.downwind(v.bearing)
	return Vector2(signf(v.get("wind",.6)),-.21).normalized()

func outlook_wind(data:Dictionary)->void:
	# The survey changes only the rendered wind. Do not dispatch residents,
	# create snow, move the train or write a forecast into current_weather.
	var reading=current_weather if data.is_empty() else data
	var direction=wind_direction(reading)
	var speed=absf(reading.get("wind",.56))
	for m in mat.values()+[flecks,canopy_mat]:
		m.set_shader_parameter("heading",direction)
		m.set_shader_parameter("wind",speed)
	for obj in chimneys:
		obj[0].material_override.set_shader_parameter("heading",direction)
		obj[0].material_override.set_shader_parameter("wind",speed)
	for stack in extra_fog:
		stack.material_override.set_shader_parameter("heading",direction)
		stack.material_override.set_shader_parameter("wind",speed)

func weather(snapshot:Dictionary,jump:=false) -> void:
	current_weather=snapshot
	var flow=wind_direction(snapshot)
	if bank_mist:bank_mist.set_shader_parameter("drift",clampf(absf(snapshot.get("wind",.56)),.0,1.5))
	if jump:
		dusk=snapshot.get("night",0.15)
		snow=snapshot.get("snow",1.0)
		tempest=snapshot.get("storm",0.1)
	bypass.visible=snapshot.get("bypass",false)
	black_gold.scale.y=clampf(snapshot.get("coal",0.67),0.04,1.1)
	people.migrate=snapshot.get("migrate",false)
	people.conditions(snapshot)
	people.dispatch(snapshot.get("dest",[]))
	people.density=[0.33,0.71,1.0][quality]*clampf(snapshot.get("people",1.0),0.0,1.0)
	for id in mat:
		mat[id].set_shader_parameter("grid",power(id))
		mat[id].set_shader_parameter("wind",absf(snapshot.get("wind",0.56)))
		mat[id].set_shader_parameter("heading",flow)
		mat[id].set_shader_parameter("surface_detail",0.48 if quality==0 else 1.)
		mat[id].set_shader_parameter("patina",clampf(float(snapshot.get("clock",0))/14600.,0.06,1.))
		var warm=snapshot.get("heat",1.0)
		if id=="west": warm=snapshot.get("westheat",warm)
		mat[id].set_shader_parameter("heat",warm)
	lit_sign.modulate=Color("ffdf94")*1.43 if snapshot.get("station",false) else Color("b2bebd")
	_year_markers(snapshot)
	for obj in chimneys:
		var id=obj[1]
		var load_val=power(id)
		if id in ["west","old","east","city"]: load_val=snapshot.get("heat",0.8)
		obj[0].visible=load_val>0.01 and (quality>0 or obj[2]>0.49)
		obj[0].material_override.set_shader_parameter("intensity",load_val*obj[2])
		obj[0].material_override.set_shader_parameter("wind",absf(snapshot.get("wind",0.61)))
		obj[0].material_override.set_shader_parameter("heading",flow)
	for m in [flecks,canopy_mat]:
		m.set_shader_parameter("wind",absf(snapshot.get("wind",0.61)))
		m.set_shader_parameter("heading",flow)
	if jump: _light()

func _light() -> void:
	var factor=clampf(dusk,0.,1.)
	# Only one direct celestial source is above the valley. The same vector
	# drives the disc, the scattered light, reflections and cast shadows.
	var evening=smoothstep(.367,.778,factor)
	var sun_dir=Vector3(.73-.248*factor,.505-.256*factor,-.69).lerp(Vector3(-.93,.115,-.448),evening).normalized()
	var cloud=clampf(.045+tempest*.932,.0,1.)
	bank_mist.set_shader_parameter("night",factor)
	bank_mist.set_shader_parameter("storm",tempest)
	sun.look_at(-sun_dir,Vector3.UP)
	sun.light_color=Color("ffe4be").lerp(Color("afc9de"),factor).lerp(Color("cedee7"),cloud*.55)
	sun.light_energy=(1.564-1.217*factor)*(1.-.713*cloud)*(1.-.12*sin(evening*PI))
	sun_filter(cloud)
	sun.shadow_opacity=.843-.39*cloud
	env.ambient_light_color=Color("a9c1d2").lerp(Color("738ea7"),factor)
	env.ambient_light_energy=(.622-.273*factor)*(1.+cloud*.194)
	env.fog_light_color=Color("c4d3db").lerp(Color("647f97"),factor)
	env.fog_light_energy=.701-.364*factor
	env.fog_density=.000539+tempest*tempest*.00205
	env.fog_sun_scatter=.115
	env.glow_intensity=(.385+factor*.336)*(.789 if street_mode else 1.)
	sky_mat.set_shader_parameter("night",factor)
	sky_mat.set_shader_parameter("storm",tempest)
	sky_mat.set_shader_parameter("disc",sun_dir)
	ground_mat.set_shader_parameter("snow",snow)
	canopy_mat.set_shader_parameter("snow",snow)
	ground_mat.set_shader_parameter("dark",factor)
	water_mat.set_shader_parameter("ice",smoothstep(0.34,1.0,snow))
	water_mat.set_shader_parameter("dark",factor)
	extras.drifts.visible=snow>0.21
	extras.drifts.scale.y=maxf(0.033,smoothstep(0.11,1.,snow))
	for surf in mat.values():
		surf.set_shader_parameter("dark",factor)
		surf.set_shader_parameter("snow",snow)
	for id in light_mat:
		light_mat[id].set_shader_parameter("power",(.631+1.374*factor)*power(id))
	for i in lamps.size():
		var info=lamps[i]
		var val=(.107+factor*1.138)*info[2]*power(info[1])
		info[0].visible=val>0.1 and (quality!=0 or i%3==1)
		info[0].light_energy=val
	for item in chimneys:
		item[0].material_override.set_shader_parameter("night",factor)
	snow_pack.visible=snow>0.19 and tempest>0.05
	flecks.set_shader_parameter("amount",clampf(tempest*2.3+0.09,0.,1.))
	flecks.set_shader_parameter("dark",factor)
	weather_particles()

var boardwalk:Node3D

func use_workplaces(game):
	if not is_instance_valid(boardwalk):
		boardwalk=preload("res://world/boardwalk.gd").new()
		boardwalk.name="ServiceLanes"
		add_child(boardwalk)
		boardwalk.prepare(mat.city,people.routes)
	sync_workplaces(game)

func sync_workplaces(game):
	# A labelled case belongs to its household, never to a later tenant.
	baggage.visible=not game.s.closure and game.s.homes[0].status=="local" and game.s.homes[game.s.register[32][0]].status=="local"
	people.duty.sync(game)
	for key in game.BASES.values():people.on_staff[key]=game.s.live.sites.get(key,0)
	boardwalk.sync(game)

func work_minute(t:float):
	if not people.duty.enabled:return
	people.duty.minute=t
	boardwalk.update_site()

func clear_workplaces():
	baggage.visible=true
	people.duty.clear()
	people.on_staff.clear()
	if is_instance_valid(boardwalk):boardwalk.clear_network()

func follow_worker(uid:int)->bool:
	var d=people.duty
	if not d.enabled or not d.leaders.has(uid):return false
	var look=d.evaluate(d.people[d.leaders[uid]])
	var point=look[0]
	follow_heading=Vector3(look[1].x,.0,look[1].y)*.91 if look[2] else Vector3.ZERO
	goal_target=Vector3(point.x,people.routes.floor_at(point.x,point.y)+1.01,point.y)
	return true

func show_worker(uid:int):
	var d=people.duty
	if not d.enabled or not d.leaders.has(uid):return
	tracking_guard.reset(uid)
	var data=d.evaluate(d.people[d.leaders[uid]])
	goal_target=Vector3(data[0].x,1.2,data[0].y)
	# Choose the open side of a street, with room in front of the worker.
	# The player can orbit and zoom without breaking the tracking shot.
	var row=d.people[d.leaders[uid]]
	var street_side=atan2(-data[1].x,-data[1].y)
	var best=-INF
	for turn in [-1.36,1.36,-.72,.72,-2.,2.,.0,PI]:
		var candidate=street_side+turn
		var score=.53*(1.-absf(cos(turn)))
		for distance in [1.7,3.2,4.8,6.]:
			var patch=Vector2(data[0])+Vector2(sin(candidate),cos(candidate))*distance
			if people.routes.valid(Vector2i(patch.round())):score+=1.
		if score>best:
			best=score
			goal_yaw=candidate
	if row.crew.trip.is_empty() and row.crew.job in ["water","shop"]:
		var walker=people.units[people.DUTY.size()+d.leaders[uid]]
		var angle=1.021 if row.crew.job=="water" else 1.145
		goal_yaw=angle if people.tools.available_hand(walker.body)==1 else -angle
	goal_pitch=.256 if row.crew.trip.is_empty() else .329
	goal_zoom=4.75 if row.crew.trip.is_empty() else 5.18
	
func sync_plots(data:Dictionary) -> void:
	if data==plotdata: return
	plotdata=data.duplicate(true)
	for key in plots: plots[key].hide()
	sight=sight.filter(func(rec):return not rec[1].begins_with("site_"))
	for key in data:
		var id=data[key]
		if not plots.has(key):
			plots[key]=_mesh("provisional",Valley.site(int(key)),mat.city)
		plots[key].show()
		var asset=id if id in ["building","frame"] else "plot_"+id
		plots[key].mesh=lib.get_part(asset)
		set_details(plots[key],asset)
		register_structure(plots[key],"site_"+key)
	tracking_guard.placed(plots)
		
func ghost(idx:int,key:String="",valid:=true) -> void:
	preview.visible=idx>=0 and not key.is_empty()
	if not preview.visible: return
	preview.position=Valley.site(idx)
	preview.mesh=lib.get_part("plot_"+key)
	preview_mat.albedo_color=Color(0.48,0.92,0.78,0.52) if valid else Color(0.97,0.23,0.18,0.47)

func locate(id:String) -> Vector3:
	if id.begins_with("site_"): return Valley.site(int(id.trim_prefix("site_")))
	return P.loc(id)

func focus(id:String,pinned:=false,dist:=65.) -> void:
	var height:float={"boiler":11.5,"coal":7.5,"lab":7.5,"mill":8.,"grid":6.,"pump":4.,"store":5.,"hall":6.4,"school":6.2}.get(id,3.2)
	if id.begins_with("site_") and plots.has(id.trim_prefix("site_")):height=clampf(plots[id.trim_prefix("site_")].mesh.get_aabb().end.y*.45,3.,11.)
	goal_target=locate(id)+Vector3(0,height,0)
	goal_zoom=dist
	if pinned: goal_target+=Vector3(cos(goal_yaw),0,-sin(goal_yaw))*dist*0.112
	if id=="north": goal_pitch=0.54

func mark(id:String) -> void:
	if selected==id: return
	selected=id
	for key in mat:
		mat[key].set_shader_parameter("focus_glow",0.31 if id==key else 0.0)

func overview(jump:=false) -> void:
	goal_target=Vector3(-5,2,-4)
	goal_yaw=0.26
	goal_pitch=0.772
	goal_zoom=156
	if jump: move_camera(0,true)

func orbit(delta:Vector2) -> void:
	goal_yaw-=delta.x*0.006
	goal_pitch=clampf(goal_pitch+delta.y*0.0046,0.21,1.48)

func ground_point(screen:Vector2) -> Vector3:
	var ray=cam.project_ray_normal(screen)
	var origin=cam.project_ray_origin(screen)
	return origin+ray*minf(2000.0,origin.y/maxf(0.03,-ray.y))

func dolly(toward:Vector2,mult:float) -> void:
	var prev=goal_zoom
	goal_zoom=clampf(goal_zoom*mult,4.2 if prev<14.5 else 14.5,334.)
	if mult<1:
		var pt=ground_point(toward)
		goal_target=goal_target.lerp(pt,clampf(1-goal_zoom/prev,0,1))
	else:
		goal_target.y*=0.72

func grab_map(prior:Vector2,current:Vector2):
	# Keep the picked point beneath the pointer, including when the camera
	# is turned. Bound the horizon where the ground ray becomes parallel.
	var offset=ground_point(prior)-ground_point(current)
	offset.y=0.
	var cap=prior.distance_to(current)*maxf(1.,zoom)*.0048
	if offset.is_finite() and offset.length()<=cap:
		var old=goal_target
		goal_target+=offset
		goal_target.x=clampf(goal_target.x,-106.,107.)
		goal_target.z=clampf(goal_target.z,-83.,83.)
		target+=goal_target-old
	else:pan(prior-current)

func pan(delta:Vector2) -> void:
	var right=Vector3(cos(goal_yaw),0,-sin(goal_yaw))
	var back=Vector3(sin(goal_yaw),0,cos(goal_yaw))
	goal_target+=(right*delta.x+back*delta.y/maxf(0.47,sin(goal_pitch)))*goal_zoom*0.00079

func pick(at:Vector2,plots_only:=false) -> String:
	var origin=cam.project_ray_origin(at)
	var normal=cam.project_ray_normal(at)
	var closest=9000.
	var result=""
	for shape in shapes:
		var id=shape[0]
		var lot=id.begins_with("site_")
		if plots_only and not lot: continue
		var hitbox:AABB=shape[1]
		if lot and plots.has(id.trim_prefix("site_")):hitbox.size.y=maxf(2.,plots[id.trim_prefix("site_")].mesh.get_aabb().end.y)
		var pt=hitbox.intersects_ray(origin,normal)
		if pt!=null and pt.distance_to(origin)<closest:
			closest=pt.distance_to(origin)
			result=id
	return result

func move_camera(dt:float,instant:=false) -> void:
	if worker_lens and (title_view or goal_zoom>=9.):
		worker_lens=false
		close_focus(false)
	if title_view:
		var t=0.0 if quiet else elapsed*0.041
		cam.fov=37.7
		cam.position=Vector3(56.5+7.83*cos(t),15.07+2.1*sin(t),-25.81+2.96*sin(t))
		cam.look_at(Vector3(-7.99,10.19,-57.3+2.38*sin(t*0.62)),Vector3.UP)
	else:
		goal_target.x=clampf(goal_target.x,-106,107)
		goal_target.z=clampf(goal_target.z,-83,83)
		var f=1.0 if (instant or quiet) else 1.0-exp(-ease_speed*dt)
		target=target.lerp(goal_target,f)
		zoom=lerpf(zoom,goal_zoom,f)
		yaw=lerp_angle(yaw,goal_yaw,f)
		pitch=lerpf(pitch,goal_pitch,f)
		var look=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))
		var pos=target+look*zoom
		pos.y=maxf(pos.y,lib.terrain.y_at(pos.x,pos.z)+(1.57 if zoom<14.5 else 3.71))
		# Beneath the utility bridges, use street-level clearance. The
		# overhead camera's full-building bounds would raise the eye into
		# the pipes directly above a pedestrian.
		if goal_zoom<9. and zoom<9.:
			var eye=tracking_guard.resolve(target,zoom,yaw,pitch,follow_heading,dt)
			eye.y=maxf(eye.y,lib.terrain.y_at(eye.x,eye.z)+1.23)
			cam.position=eye
			cam.fov=37.+12.*(1.-smoothstep(1.59,4.,eye.distance_to(target)))
			if not worker_lens:
				worker_lens=true
				close_focus(true)
			street_lighting("crew",target,zoom,cam.fov)
		else:
			cam.position=exterior(pos,.35 if zoom<14.5 else 1.29)
			cam.fov=38.
		cam.look_at(target,Vector3.UP)
		update_sight()
	snow_pack.position=cam.position-cam.global_basis.z*min(58.0,34.0 if title_view else zoom*0.6)

func advance(dt:float,sim_dt:float) -> void:
	if not loaded: return
	elapsed+=dt
	if rooms.location=="seventh":
		rooms.advance(self,dt)
		return
	if not street_mode:move_camera(dt)
	var a=minf(1.0,dt*1.23)
	var n=current_weather.get("night",0.0)
	var t=current_weather.get("storm",0.0)
	var s=current_weather.get("snow",0.0)
	if abs(dusk-n)>0.002 or abs(tempest-t)>0.002 or abs(snow-s)>0.002:
		dusk=lerpf(dusk,n,a)
		tempest=lerpf(tempest,t,a)
		snow=lerpf(snow,s,a*0.68)
		_light()
	_move_train(dt if street_mode or title_view else sim_dt)
	rooms.advance(self,dt)
	people.tick(sim_dt)
	_update_fittings(sim_dt,dt)
	for i in trucks.size():
		var desired=3.3+i*.42
		var prior=trucks[i]
		# Brake in advance of a pedestrian in the current lane. Decorative
		# vehicles never move a person or alter the simulation headcount.
		if sim_dt>0. and prior.position!=Vector3.ZERO:
			for person in people.units:
				if person.category!="street" or person.post=="north":continue
				var gap=person.body.position-prior.position
				if gap.length_squared()>90.:continue
				var ahead=gap.rotated(Vector3.UP,-prior.rotation.y)
				if ahead.x>1.0 and absf(ahead.z)<1.67:desired=minf(desired,maxf(0.,(ahead.x-4.15)*1.07))
		road_speed[i]=move_toward(road_speed[i],desired,sim_dt*(1.12 if desired>road_speed[i] else 4.62))
		road_time[i]+=sim_dt*road_speed[i]
		var dist=road_time[i]
		var lane=[-39.53,0.,39.][i]
		var tr=trucks[i]
		var radius=1.26
		var run=50.7 if i==0 else 164.
		var length=run+PI*radius
		var at=fposmod(dist,length*2.)
		var x0=-18.7 if i==0 else -85.+i*3.6
		var turn_angle=0.
		var st=0.
		if at<run:st=at
		elif at<length:
			turn_angle=(at-run)/radius
			st=run+sin(turn_angle)*radius
		elif at<length+run:
			turn_angle=PI
			st=run-(at-length)
		else:
			turn_angle=PI+(at-length-run)/radius
			st=sin(turn_angle)*radius
		var x=x0+st
		var z=lane-cos(turn_angle)*radius
		if i==0:
			# The old loading street is a single track beside the stairs.
			z=lerpf(-39.52,z,maxf(smoothstep(27.,31.8,x),smoothstep(59.,74.,-x)))
		road_fit.place(tr,x,z,-turn_angle)
		wheels(tr,dist)
		tr.visibility_range_end=274.0
		# A lorry that passes between a close lens and its subject should
		# not completely obscure the worker. Other traffic stays visible.
		var obstructed=false
		if worker_lens and not street_mode:
			var lens_pos=Vector2(cam.position.x,cam.position.z)
			var b=Vector2(target.x,target.z)
			var center=Vector2(x,z)
			var near=Geometry2D.get_closest_point_to_segment(center,lens_pos,b)
			obstructed=absf(center.x-near.x)<3.91 and absf(center.y-near.y)<1.95
		tr.visible=not obstructed and not current_weather.get("empty_town",false)
	proximity={"river":distance(locate("pump")),"town":distance(locate("old")),"works":distance(locate("boiler")),"train":distance(train.position) if train.visible else 0.0}

func distance(pos:Vector3) -> float:
	return clampf(1.12-cam.position.distance_to(pos)/243.0,0.0,1.0)
func _add_avenues() -> void:
	for part in Lib.STREET_KEYS:
		var mesh=_mesh(part,Vector3.ZERO,mat.city)
		extras[part]=mesh
		if part in ["kerbs","railkit","brush","drifts"]:mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for item in Lib.Avenues.SIGNS:
		for i in 2:
			var pos=Vector3(0.,3.375-.557*i,.122).rotated(Vector3.UP,item[2])+Vector3(item[0],0.,item[1])
			var placard=_label(item[i+3],pos,.29,true)
			placard.rotation.y=item[2]
			placard.visibility_range_end=49.
			placard.outline_size=4
			placard.modulate=Color("e5d3aa")
			street_signs.append(placard)

func _add_fittings() -> void:
	_mesh("cables",Vector3.ZERO,mat.city)
	_mesh("westfield",Vector3.ZERO,mat.city)
	extras.covered=_mesh("covered",Vector3.ZERO,mat.city)
	extras.rime=_mesh("rime",Vector3.ZERO,mat.city)
	extras.domes=_mesh("domes",Vector3(8,0,30),mat.old)
	glass_material=_material(preload("res://world/dome.gdshader"))
	extras.shell=_mesh("shell",Vector3(8,0,30),glass_material)
	extras.shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extras.lifter=_mesh("lifter",Vector3(29.1,0,-56.5),mat.north,null,PI/2.)
	extras.hoist=_mesh("hoist",Vector3(29.1,14.28,-56.5),mat.north,null,PI/2.)
	extras.registry=_mesh("registry",Vector3(0,0,-38.23),mat.north)
	extras.gauge=_mesh("anemometer",Vector3(9.,17.39,-15.6),mat.lab)
	extras.farm_wheel=_mesh("farm_wheel",P.loc("farm")+Vector3(-11.74,7.35,.88),mat.farm)
	for key in ["farm_sprout","farm_ripe","farm_stubble","store_low","store_mid","store_high"]:
		var food=key.begins_with("farm")
		extras[key]=_mesh(key,P.loc("farm" if food else "store"),mat.farm if food else mat.city)
		extras[key].visible=false
	extras.closed=_label("迁 入 暂 停",Vector3(0.,7.51,-41.18),0.55,true)
	extras.closed.outline_size=15
	for i in 2:
		var b=_mesh("blade",Vector3(-25.03,4.27+1.43*i,8.4+i*4.6),mat.boiler)
		steel_wheels.append(b)
	var clock=Node3D.new()
	add_child(clock)
	clock.position=Vector3(0,9.22,-62.57)
	clock.name="ClockHands"
	for j in 2:
		var hand=MeshInstance3D.new()
		hand.mesh=Lib.Architecture.District.hand_mesh(j==0)
		hand.material_override=mat.north
		var node=Node3D.new()
		clock.add_child(node)
		node.add_child(hand)
		hand.position.z=.012 if j==0 else -.056
		node.rotation.z=-(.39 if j==0 else 4.74)
		extras["hand"+str(j)]=node
	for i in 6:
		var p=_cloud(Vector3.ZERO,0.09,0.51,0.6,"city")
		p.hide()
		extra_fog.append(p)
		chimneys.pop_back()

func _year_markers(v:Dictionary) -> void:
	for k in ["covered","domes","registry","lifter","gauge"]:extras[k].visible=v.get(k,false)
	stock_scene(v.get("crop","stubble"),v.get("sacks",.42))
	extras.shell.visible=extras.domes.visible
	extras.hoist.visible=extras.lifter.visible
	extras.rime.visible=v.get("snow",0.0)>0.61
	extras.closed.visible=v.get("closed",false) and not v.get("registry",false)
	extras.closed.modulate=Color("ed8555")
	glass_material.set_shader_parameter("frost",v.get("snow",0.))
	var pl=v.get("plots",{})
	var i=0
	for key in pl:
		if pl[key] not in ["geo","exchanger","plant","foundry","mill"]: continue
		if i>=extra_fog.size():break
		var t=extra_fog[i]
		t.position=Valley.site(int(key))
		var id=pl[key]
		t.position+=Vector3(-3.3,6.,-1.5) if id=="geo" else (Vector3(-4.6,20.5,-4.45) if id=="plant" else (Vector3(3.5,6.7,0.) if id=="exchanger" else Vector3(-4.,14.,3.9)))
		t.visible=not v.get("empty_town",false) and (v.get("vpower",false) if id=="geo" else true)
		t.material_override.set_shader_parameter("soot",0.71 if id in ["plant","foundry","mill"] else 0.05)
		t.material_override.set_shader_parameter("wind",absf(v.get("wind",0.71)))
		t.material_override.set_shader_parameter("heading",wind_direction(v))
		t.material_override.set_shader_parameter("night",v.get("night",0.))
		i+=1
	while i<extra_fog.size():
		extra_fog[i].hide()
		i+=1

func stock_scene(crop:String,fill:float)->void:
	for phase in ["sprout","ripe","stubble"]:
		extras["farm_"+phase].visible=phase==crop
	extras.store_low.visible=fill>0.
	extras.store_mid.visible=fill>=1./3.
	extras.store_high.visible=fill>=2./3.

func _update_fittings(simdt:float,dt:float) -> void:
	if idle_grain!=quiet:
		idle_grain=quiet
		mat.farm.set_shader_parameter("crop_motion",0. if quiet else 1.)
	if not quiet:
		extras.farm_wheel.rotation.z=fposmod(extras.farm_wheel.rotation.z+simdt*clampf(absf(current_weather.get("wind",.1))*.56,.04,.86),TAU)
	physics_clock+=simdt
	if school_ring>0.:
		school_ring=maxf(0.,school_ring-dt)
		var strike=4.4-school_ring
		var decay=exp(-strike*.831)*smoothstep(.0,.61,school_ring)
		var swing=Vector2(.396*sin(strike*5.238),.572*sin(strike*5.993))
		mat.school.set_shader_parameter("bell_swing",swing*decay if not quiet else Vector2.ZERO)
	for j in steel_wheels.size():
		steel_wheels[j].rotation.x+=simdt*power("boiler")*(1.36+j*0.42)
	extras.gauge.rotation.y+=dt*current_weather.get("wind",1.0)*3.16
	var angle=sin(physics_clock*0.29)
	extras.hoist.position.z=-56.5+4.85*angle
	extras.hoist.position.y=14.32+0.29*sin(physics_clock*0.58)
	if power("north")>0.1:
		if people.duty.enabled and not title_view:
			var minutes=fposmod(people.duty.minute+360.,720.)
			extras.hand0.rotation.z=-TAU*minutes/60.
			extras.hand1.rotation.z=-TAU*minutes/720.
		else:
			extras.hand0.rotation.z=-(physics_clock*0.071+0.39)
			extras.hand1.rotation.z=-(physics_clock*0.071/12.+4.74)
	elif current_weather.get("clock",-1)==0:
		extras.hand0.rotation.z=-TAU*12./60.
		extras.hand1.rotation.z=-TAU*252./720.
func register_structure(part:MeshInstance3D,id:String) -> void:
	var a=part.global_transform*part.get_aabb()
	if id in ["boiler","coal"]:a.size.y=minf(12.,a.size.y)
	if id=="grid":a.size.y=minf(10.,a.size.y)
	if id=="mill":a.size.y=minf(11.,a.size.y)
	if id in ["old","west","east","house"]:a.size.y=maxf(4.3,a.size.y-2.33)
	if id=="lab":a.size.y=minf(10.,a.size.y)
	sight.append([part,id,a])

func exterior(eye:Vector3,gap:float) -> Vector3:
	if eye.y>36.:return eye
	for hull in sight:
		var cuboid=hull[2]
		var nearest=Vector2(clampf(eye.x,cuboid.position.x,cuboid.end.x),clampf(eye.z,cuboid.position.z,cuboid.end.z))
		var horizontal=nearest.distance_to(Vector2(eye.x,eye.z))
		if horizontal<4.2+gap:
			var base=cuboid.end.y+gap-2.23*maxf(horizontal-gap,0.)
			eye.y=maxf(eye.y,base)
	return eye

func reset_sight() -> void:
	for old in curtain:
		old.transparency=0.
		if old.has_node("Joinery"):old.get_node("Joinery").transparency=0.
	curtain.clear()

func close_focus(enable:bool) -> void:
	var close=enable and quality>0
	if not close:
		last_lens=""
		optical.dof_blur_far_enabled=false
		if is_instance_valid(focused_light):focused_light.shadow_enabled=false
	near_view=close
	adjust_shadow_range()
	env.glow_intensity=(.385+dusk*.336)*(.789 if street_mode else 1.)

func street_lighting(id:String,look:Vector3,distance_to_focus:float,field:float) -> void:
	if quality==0:return
	optical.dof_blur_far_enabled=distance_to_focus<16. and field<55. and quality==2
	if optical.dof_blur_far_enabled:
		optical.dof_blur_far_distance=maxf(4.,distance_to_focus*1.13+.35)
		optical.dof_blur_far_transition=maxf(7.,distance_to_focus*1.86)
		optical.dof_blur_amount=clampf(.041*(36./field),.022,.061)
		if distance_to_focus<2.35 and (rooms.location in ["seventh","saloon"] or field<39.):
			# A shallow plane behind close portraits softens the distant
			# windows without obscuring the letter or the admission pass.
			optical.dof_blur_far_distance=maxf(1.24,1.08*distance_to_focus+.18)
			optical.dof_blur_far_transition=maxf(1.31,1.42*distance_to_focus)
			optical.dof_blur_amount=clampf(.043*(32./field),.025,.052)
	if id==last_lens:return
	last_lens=id
	if is_instance_valid(focused_light):focused_light.shadow_enabled=false
	focused_light=null
	if quality<2 or rooms.location in ["saloon","interior","seventh"]:return
	var closest=62.
	for obj in lamps:
		var lamp=obj[0]
		if lamp.get_parent()!=self:continue
		var dist=lamp.position.distance_squared_to(look)
		if dist>=closest:continue
		closest=dist
		focused_light=lamp
	if focused_light:
		focused_light.shadow_bias=.026
		focused_light.shadow_normal_bias=.39
		focused_light.shadow_blur=1.264
		focused_light.shadow_opacity=.693
		focused_light.shadow_enabled=true

func update_sight() -> void:
	var fade=[]
	if zoom<80 and selected!="":
		var stop=locate(selected)+Vector3.UP*3.42
		for data in sight:
			var subj=data[0]
			if data[1]==selected:continue
			if data[2].intersects_segment(cam.position,stop)!=null:
				subj.transparency=0.7
				if subj.has_node("Joinery"):subj.get_node("Joinery").transparency=0.78
				fade.append(subj)
	for old in curtain:
		if not old in fade:
			old.transparency=0.0
			if old.has_node("Joinery"):old.get_node("Joinery").transparency=0.
	curtain=fade
