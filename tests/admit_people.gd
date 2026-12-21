extends SceneTree
## Independent grey counter, no town, campaign or archive access.
const Cast=preload("res://world/people/admission_cast.gd")
const Surface=preload("res://world/people/admit_skin.gdshader")
var scene=Node3D.new()
var actors=Cast.new()
var camera=Camera3D.new()
var fails=0
var only=OS.get_cmdline_user_args()

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("go")

func box(at:Vector3,size:Vector3,tone:Color):
	var material=StandardMaterial3D.new()
	material.albedo_color=tone
	material.roughness=.831
	var item=MeshInstance3D.new()
	var mesh=BoxMesh.new()
	mesh.size=size
	item.mesh=mesh
	item.material_override=material
	item.position=at
	scene.add_child(item)

func lamp(at:Vector3,tone:Color,energy:float,reach:float,shaded:bool):
	var item=OmniLight3D.new()
	item.position=at
	item.light_color=tone
	item.light_energy=energy
	item.omni_range=reach
	item.omni_attenuation=1.18
	item.light_specular=.31
	item.light_size=.236
	item.shadow_enabled=shaded
	scene.add_child(item)

func angle(eye:Vector3,focus:Vector3,fov:float):
	camera.position=eye
	camera.look_at(focus,Vector3.UP)
	camera.fov=fov

func capture(tag:String,t:float,eye:Vector3,focus:Vector3,fov:float):
	if not only.is_empty() and not tag in only:return
	angle(eye,focus,fov)
	actors.elapsed=t
	actors.advance(.0,2,true)
	for j in 4:await RenderingServer.frame_post_draw
	var file="res://evidence/admit_"+tag+".png"
	var code=root.get_texture().get_image().save_png(file)
	if code!=OK:fails+=1
	print("ADMIT VIEW ",tag," t=",t,"  detail=",actors.layer)

func points_for(actor) -> Dictionary:
	var arrays=actor.body_mesh.mesh.surface_get_arrays(0)
	var xyz:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var colors:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	var joints:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
	var weights:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
	var points={12:PackedVector3Array(),15:PackedVector3Array()}
	var sleeves=[]
	for i in range(0,xyz.size(),9):
		var id=joints[4*i]
		# The connected torso shares its first two slots with the spine.
		if id<10 and not (joints[4*i+2]>=10 and weights[4*i+2]+weights[4*i+3]>.01):continue
		if id in [12,15] and floori(colors[i].a*16.)==1:
			points[id].append(actor.body_mesh.skin.get_bind_pose(id)*xyz[i])
		else:
			var links=[]
			for j in 4:
				var w=weights[i*4+j]
				if w<.00001:continue
				var part=joints[i*4+j]
				links.append([part,w,actor.body_mesh.skin.get_bind_pose(part)*xyz[i]])
			sleeves.append(links)
	points.sleeves=sleeves
	return points

func verify():
	var palms=[]
	var minimum=[10.,10.,10.]
	var when=[.0,.0,.0]
	var clothing=[10.,10.,10.]
	var contact=[.0,.0,.0]
	for actor in actors.actors:palms.append(points_for(actor))
	var worst=.0
	var peak=.0
	var gap=.0
	var shoe=.0
	var ink=.0
	var forearm=.0
	for step in 141:
		var t=step*.1
		actors.elapsed=t
		actors.advance(.0,2,true)
		if actors.reach_error>worst:
			worst=actors.reach_error
			peak=t
		for index in 3:
			var body=actors.actors[index]
			var hand=body.transform*body.get_bone_global_pose(12)
			if index<2 and t>=5.42 and t<=6.11:
				var corner=Cast.STAFF_CORNER if index==0 else Cast.NEIGHBOUR_CORNER
				gap=maxf(gap,(hand*Cast.GRIP).distance_to(actors.pass_card.transform*corner))
			if index==0 and t>=1.1 and t<=2.9:
				var nib=body.transform*body.get_bone_global_pose(15)*Cast.NIB
				ink=maxf(ink,absf(nib.y-1.03925))
			if index==1 and t>=8.24 and t<=10.72:
				var joint=body.get_bone_global_pose(11).origin
				var wrist=body.get_bone_global_pose(12).origin
				var pivot=body.get_bone_global_pose(1)
				for sample in 8:
					var point=pivot.affine_inverse()*joint.lerp(wrist,sample/7.)
					if absf(point.x)<.158:
						forearm=maxf(forearm,point.z+.182)
			for id in [12,15]:
				var pose=body.transform*body.get_bone_global_pose(id)
				for p in palms[index][id]:
					var world=pose*p
					if absf(world.z)<=.42 and world.y-1.02<minimum[index]:
						minimum[index]=world.y-1.02
						when[index]=t
			var poses=[]
			for id in body.get_bone_count():poses.append(body.transform*body.get_bone_global_pose(id))
			for links in palms[index].sleeves:
				var point=Vector3.ZERO
				for link in links:point+=link[1]*(poses[link[0]]*link[2])
				var sep=maxf(point.y-1.02,absf(point.z)-.42)
				if sep<clothing[index]:
					clothing[index]=sep
					contact[index]=t
			for id in [6,9]:
				var p=body.get_bone_global_pose(id)*body.body_mesh.skin.get_bind_pose(id)*Vector3(-.107 if id==6 else .107,.0,-.042)
				shoe=maxf(shoe,absf((body.transform*p).y))
	for i in 3:
		if minimum[i]<10.:
			print("ADMIT PALM ",i," min %.2f mm at %.2f s"%[minimum[i]*1000.,when[i]])
		else:print("ADMIT PALM ",i," outside counter footprint")
		print("ADMIT CUFF ",i," min %.2f mm at %.2f s"%[clothing[i]*1000.,contact[i]])
		if clothing[i]<-.001:fails+=1
		if minimum[i]<-.001:fails+=1
	print("ADMIT SOLVE reach error %.3f mm at %.1f s / shared grip error %.3f mm / nib %.3f mm / floor %.3f mm"%[worst*1000.,peak,gap*1000.,ink*1000.,shoe*1000.])
	print("ADMIT JACKET arm inside central zone %.2f mm"%(forearm*1000.))
	if forearm>.005:fails+=1
	if worst>.002 or gap>.001 or shoe>.001 or ink>.001:fails+=1

func go():
	root.msaa_3d=Viewport.MSAA_4X
	root.add_child(scene)
	scene.add_child(camera)
	camera.current=true
	camera.near=.023
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("384950")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("9ab0bf")
	env.ambient_light_energy=.61
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=5.
	env.tonemap_exposure=.99
	env.ssao_enabled=true
	env.ssao_radius=.42
	env.ssao_intensity=.97
	camera.environment=env
	var noise=FastNoiseLite.new()
	noise.seed=713
	noise.frequency=.071
	var tile=noise.get_seamless_image(320,320,false,false,.21)
	tile.convert(Image.FORMAT_RGB8)
	tile.generate_mipmaps()
	var material=ShaderMaterial.new()
	material.shader=Surface
	material.set_shader_parameter("grit",ImageTexture.create_from_image(tile))
	box(Vector3(.0,.51,.0),Vector3(4.,1.02,.84),Color("6b7475"))
	box(Vector3(.0,-.039,.0),Vector3(11.,.078,11.),Color("515e64"))
	lamp(Vector3(-.817,2.37,.187),Color("ffe0b2"),1.33,3.94,true)
	lamp(Vector3(.623,2.34,-1.43),Color("9acef3"),1.08,3.71,true)
	lamp(Vector3(.978,2.074,1.06),Color("ffd8a0"),.779,3.41,false)
	scene.add_child(actors)
	angle(Vector3(-2.,1.45,.0),Vector3(.0,1.13,.0),36.)
	actors.prepare({"material":material},camera)
	actors.advance(.0,2,true)
	verify()
	await capture("desk",5.72,Vector3(-2.21,1.539,.99),Vector3(-.032,1.257,.009),32.6)
	await capture("profile",5.72,Vector3(-2.198,1.461,-.112),Vector3(.0,1.35,.0),29.5)
	await capture("badge",4.53,Vector3(-.762,1.425,.294),Vector3(-.213,1.325,-.571),23.3)
	await capture("writing",1.846,Vector3(-.852,1.348,.007),Vector3(-.453,1.101,-.298),28.4)
	await capture("ticket",5.74,Vector3(-.579,1.397,.15),Cast.EXCHANGE,26.2)
	await capture("clerk",4.52,Vector3(-.041,1.564,.343),Vector3(-.167,1.501,-.534),31.)
	await capture("register",1.69,Vector3(-.97,1.617,.067),Vector3(-.271,1.244,-.37),47.)
	await capture("family",9.38,Vector3(.646,1.501,-1.056),Vector3(.518,1.291,.622),32.2)
	await capture("bag",11.18,Vector3(-.56,1.64,.083),Vector3(.18,1.0,.521),34.)
	await capture("child",9.42,Vector3(.187,1.394,-.097),Vector3(.757,1.134,.58),35.)
	await capture("room",5.708,Vector3(-1.83,1.849,2.32),Vector3(.037,1.185,.024),33.8)
	angle(Vector3(.0,1.55,8.),Vector3(.0,1.12,.0),40.)
	actors.advance(.1,2,true)
	if actors.layer!=1:fails+=1
	angle(Vector3(.0,1.55,21.),Vector3(.0,1.12,.0),40.)
	actors.advance(.1,2,true)
	if actors.layer!=2:fails+=1
	print("ADMIT RESULT ",fails)
	quit(fails)
