extends SceneTree
## Isolated local-coordinate camera study of car 216 and the two attendants
## outside. No game world, campaign state, train controller or save paths.
const Kit=preload("res://world/fittings.gd")
const Saloon=preload("res://world/industrial/saloon.gd")
const Coach=preload("res://world/people/carriage_cast.gd")
const Figure=preload("res://world/people/figure.gd")
const Wool=preload("res://world/people/wool.gdshader")
const Paint=preload("res://world/foundry.gdshader")
const Uniform=preload("res://world/people/uniform.res")
var staging=Node3D.new()
var cam=Camera3D.new()
var coach=Coach.new()
var fabric=ShaderMaterial.new()
var metal=ShaderMaterial.new()
var fails=0

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("go")

func lamp(origin:Vector3,color:Color,energy:float,reach:float):
	var light=OmniLight3D.new()
	light.position=origin
	light.light_color=color
	light.light_energy=energy
	light.omni_range=reach
	light.omni_attenuation=1.31
	light.light_size=.186
	light.light_specular=.28
	light.shadow_enabled=absf(origin.x)<1.7
	staging.add_child(light)

func check_seats():
	var error=.0
	for row in coach.cast:
		var body=row.body
		for id in [6,9]:
			var bind=Uniform.get_bind_pose(id)
			for z in [-.146,.075]:
				var rest=Vector3(-.107 if id==6 else .107,.0,z)
				var point=body.to_global(body.get_bone_global_pose(id)*bind*rest)
				error=maxf(error,absf(point.y-Coach.FLOOR_Y))
		if body.get_bone_count()!=Figure.Articulation.COUNT:fails+=1
	if error>.001:fails+=1
	print("CHAIRS ",coach.cast.size()," SOLE max |error| %.3f mm"%(error*1000.))

func angle(eye:Vector3,target:Vector3,fov:float):
	cam.position=eye
	cam.look_at(target,Vector3.UP)
	cam.fov=fov

func shot(tag:String,eye:Vector3,target:Vector3,fov:float,instant:float):
	angle(eye,target,fov)
	coach.elapsed=instant
	if coach.visible:coach.advance(.0,2,true)
	for i in 4:await RenderingServer.frame_post_draw
	var result=root.get_texture().get_image().save_png("res://evidence/coach_"+tag+".png")
	if result!=OK:fails+=1
	print("COACH ",tag," count=",coach.visible_count," close=",coach.near_count," middle=",coach.middle_count)

func portrait(role:String,index:int,idle:int,seconds:float):
	var actor=Figure.new()
	staging.add_child(actor)
	actor.equip(index,role,Uniform,fabric,1.,1.16,Vector4(1.,1.,1.,fposmod(index*.731,1.)))
	actor.set_detail(0,load("res://world/people/"+role+"_0.res"))
	actor.idle_kind=idle
	actor.pose(.0,.0,seconds,.13)
	await shot(role,Vector3(-.484,1.587,-.843),Vector3(.0,1.569,-.067),28.2,.0)
	if role=="keeper":
		await shot("hands",Vector3(-.827,1.42,-.981),Vector3(-.221,1.195,-.316),34.,.0)
	actor.visible=false

func go():
	root.msaa_3d=Viewport.MSAA_4X
	root.add_child(staging)
	staging.add_child(cam)
	cam.current=true
	cam.near=.023
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("546675")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("94afca")
	env.ambient_light_energy=.649
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=5.
	env.tonemap_exposure=.99
	env.ssao_enabled=true
	env.ssao_radius=.52
	env.ssao_intensity=1.02
	cam.environment=env
	var noise=FastNoiseLite.new()
	noise.seed=731
	noise.frequency=.071
	var tile=noise.get_seamless_image(320,320,false,false,.21)
	tile.convert(Image.FORMAT_RGB8)
	tile.generate_mipmaps()
	var grit=ImageTexture.create_from_image(tile)
	metal.shader=Paint
	metal.set_shader_parameter("grit",grit)
	metal.set_shader_parameter("snow",.29)
	fabric.shader=Wool
	fabric.set_shader_parameter("grit",grit)
	for fine in [false,true]:
		var kit=Kit.new(149)
		Saloon.new(kit).build(fine)
		var node=MeshInstance3D.new()
		node.mesh=kit.finish()
		node.material_override=metal
		staging.add_child(node)
		node.add_to_group("saloon")
	staging.add_child(coach)
	coach.prepare({"material":fabric},cam)
	for x in [-3.55,-1.21,1.18,3.6]:
		lamp(Vector3(x,3.67,.0),Color("ffd190"),1.23,3.44)
	for side in [-1.,1.]:
		lamp(Vector3(-1.13,3.63,2.41*side),Color("c4deff"),1.32,4.3)
		lamp(Vector3(1.62,3.11,2.11*side),Color("cce1f1"),.72,3.2)
	await shot("window",Vector3(-1.,3.11,2.41),Vector3(-.60,3.044,.984),28.,1.18)
	check_seats()
	await shot("wave",Vector3(-.937,3.137,2.047),Vector3(-.615,3.025,.962),28.,1.29)
	if "--hands" in OS.get_cmdline_user_args():
		print("COACH CLOSE ",fails)
		quit(fails)
		return
	await shot("letter",Vector3(1.047,3.064,2.383),Vector3(.709,2.971,.958),29.,1.46)
	await shot("reader",Vector3(1.332,3.104,.229),Vector3(.698,2.932,.983),42.,1.46)
	await shot("paired",Vector3(-1.108,2.822,.243),Vector3(-1.174,2.619,-.948),61.,.55)
	await shot("aisle",Vector3(3.19,3.05,.0),Vector3(.04,2.936,.0),57.,1.38)
	await shot("saloon",Vector3(-3.52,3.12,.06),Vector3(-.52,2.927,.1),57.,1.97)
	angle(Vector3(.0,3.07,18.),Vector3(.0,3.1,.0),41.)
	coach.advance(.017,0,false)
	if coach.near_count>0 or coach.middle_count>0:fails+=1
	print("DISTANT ",coach.visible_count," near=",coach.near_count," mid=",coach.middle_count)
	angle(Vector3(.0,3.07,48.),Vector3(.0,3.1,.0),41.)
	coach.advance(.017,2,false)
	if coach.visible_count>0:fails+=1
	coach.visible=false
	for node in get_nodes_in_group("saloon"):node.visible=false
	lamp(Vector3(.57,1.982,-.94),Color("e6ecf2"),1.19,2.95)
	lamp(Vector3(-1.04,1.84,-.47),Color("ffdaac"),.71,2.35)
	lamp(Vector3(-.68,1.874,.61),Color("cae9ff"),1.30,2.58)
	await portrait("keeper",0,1,.0)
	await portrait("traveller",1,2,.0)
	await portrait("foreman",6,0,1.)
	await portrait("medic",4,3,1.)
	print("COACH RESULT ",fails)
	quit(fails)
