extends SceneTree
## Isolated front and macro review. Add -- --bake to rebuild the static
## body before running. No campaign is started and no save is opened.
const Meter=preload("res://world/industrial/water_meter.gd")
const Foundry=preload("res://world/foundry.gdshader")
const Frame=preload("res://world/forge.gd")
const WaterAccount=preload("res://sim/region.gd")
var cam=Camera3D.new()
var scene=Node3D.new()
var instrument=Meter.new()
var quota=WaterAccount.new()
var errors=[]
var mat={}

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func lamp(at:Vector3,tint:String,power:float,r:float,shadow:=false):
	var l=OmniLight3D.new()
	l.position=at
	l.light_energy=power
	l.light_color=Color(tint)
	l.light_specular=.075 if shadow else .051
	l.light_size=.24
	l.omni_range=r
	l.omni_attenuation=1.22
	l.shadow_enabled=shadow
	l.shadow_bias=.036
	l.shadow_normal_bias=.31
	l.shadow_opacity=.62
	scene.add_child(l)

func room():
	root.add_child(scene)
	root.msaa_3d=Viewport.MSAA_4X
	root.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("263c40")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b3cfda")
	env.ambient_light_energy=.49
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=.99
	env.tonemap_white=5.
	env.glow_enabled=true
	env.glow_strength=.91
	env.glow_intensity=.52
	env.glow_bloom=.035
	env.glow_hdr_threshold=1.24
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN
	env.ssao_enabled=true
	env.ssao_radius=.46
	var world=WorldEnvironment.new()
	world.environment=env
	scene.add_child(world)
	scene.add_child(cam)
	cam.near=.018
	cam.far=43.
	var n=FastNoiseLite.new()
	n.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.fractal_octaves=5
	n.frequency=.021
	n.seed=7101
	var a=n.get_seamless_image(384,384,false,false,.23)
	n.noise_type=FastNoiseLite.TYPE_PERLIN
	n.frequency=.055
	n.seed=410
	var b=n.get_seamless_image(384,384,false,false,.23)
	n.frequency=.175
	n.seed=3030
	var c=n.get_seamless_image(384,384,false,false,.23)
	var grain=Image.create(384,384,false,Image.FORMAT_RGBA8)
	for x in 384:
		for y in 384:
			grain.set_pixel(x,y,Color(a.get_pixel(x,y).r,b.get_pixel(x,y).r,c.get_pixel(x,y).r))
	grain.generate_mipmaps()
	var house=ShaderMaterial.new()
	house.shader=Foundry
	house.set_shader_parameter("grit",ImageTexture.create_from_image(grain))
	house.set_shader_parameter("snow",0.)
	house.set_shader_parameter("patina",.16)
	mat.house=house
	var k=Frame.new()
	k.block(0.,-.117,1.6,15.,.234,8.,Color(.267,.301,.318,1.))
	k.block(0.,2.5,-.752,15.,5.,.222,Color(.185,.218,.22,.85))
	for x in range(-5,6):
		for i in range(8):
			k.block(x*1.24,i*.627+.315,-.631,1.231,.62,.014,Color(.21,.275,.276,1.))
	for x in [-2.58,2.58]:
		k.block(x,2.4,-.456,.28,4.8,.32,Frame.IRON)
		k.block(x,2.4,-.283,.038,4.8,.04,Meter.Parts.BRONZE)
	k.block(0.,.129,-.577,13.,.258,.113,Frame.IRON)
	var space=MeshInstance3D.new()
	space.mesh=k.finish()
	space.material_override=house
	scene.add_child(space)
	lamp(Vector3(-1.123,3.18,2.29),"ffd69c",2.12,4.6,true)
	lamp(Vector3(1.59,2.62,1.326),"a4dbed",.84,3.89)
	lamp(Vector3(.063,3.53,-.207),"ffc781",.54,2.83)

func check(built:bool,give:bool,moved:int,expected:Vector2i):
	quota.s={"seventh_built":built,"voluntary":give,"seventh_moved":moved}
	var info=quota.quota_data()
	instrument.set_reading(info)
	if instrument.values!=expected:errors.append("wrong pair: "+str(info))
	for i in 60:
		instrument.advance(1./60.)
		instrument.set_reading(info)
	var observed=[]
	for row in 2:
		var arm=instrument.hands[row].transform.basis.x
		var angle=atan2(arm.y,arm.x)
		var estimate=roundi(3500.*fposmod(1.25*PI-angle,TAU)/(1.5*PI))
		if estimate!=expected[row]:errors.append(["hand",row,estimate])
		var printed=0
		for j in 4:
			var basis=instrument.wheels[4*row+j].transform.basis
			var local=basis.inverse()*Vector3.BACK
			var shown=posmod(roundi(10.*atan2(local.y,local.z)/TAU),10)
			printed=printed*10+shown
		if printed!=expected[row]:errors.append(["counter",row,printed])
		observed.append(printed)
	var pct=120.*(instrument.indicator.position.y-.906)/1.383
	if absf(pct-100.*expected.y/expected.x)>.001:errors.append(["level",pct])
	print("water account ",observed,"  dial and drum targets ",expected,"  fill %.2f%%"%pct,"  free ",info.free,"  faults ",errors)

func shot(label:String,eye:Vector3,aim:Vector3,angle:float):
	cam.position=eye
	cam.look_at(aim)
	cam.fov=angle
	for i in 6:await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	if pic.save_png("res://evidence/water_meter_"+label+".png")!=OK:errors.append(label)

func run():
	room()
	if "--bake" in OS.get_cmdline_user_args():
		var begin=Time.get_ticks_msec()
		var body=Meter.Parts.new().assemble()
		var status=ResourceSaver.save(body,Meter.BODY_FILE,ResourceSaver.FLAG_COMPRESS)
		if status!=OK:errors.append(["cache",status])
		print("Waterworks casting ",Time.get_ticks_msec()-begin,"ms")
	scene.add_child(instrument)
	var start=Time.get_ticks_msec()
	instrument.prepare(self)
	print("prepare: ",Time.get_ticks_msec()-start,"ms")
	check(false,false,0,Vector2i(2600,2600))
	var bounds=AABB()
	var n=0
	for m in instrument.get_children():
		n+=int(m.mesh.surface_get_array_index_len(0)/3.)
		bounds=bounds.merge(m.transform*m.mesh.get_aabb())
	if not AABB(Vector3(-1.38,-.0001,-.64),Vector3(2.76,3.2602,1.28)).encloses(bounds):errors.append(["bounds",bounds])
	print("water meter bounds ",bounds,"  tri ",n,"  children ",instrument.get_child_count())
	await shot("hall",Vector3(-1.325,1.84,4.418),Vector3(.047,1.58,0.),44.)
	await shot("cup",Vector3(.279,1.225,1.186),Vector3(-.011,1.057,.478),40.)
	check(false,true,0,Vector2i(2600,2480))
	await shot("concession",Vector3(.14,2.092,2.433),Vector3(.035,2.137,.425),36.)
	await shot("float",Vector3(.938,2.09,1.736),Vector3(.986,2.129,.334),36.)
	check(false,true,24,Vector2i(2600,2600))
	check(false,false,24,Vector2i(2600,2720))
	check(true,true,24,Vector2i(3050,2720))
	await shot("expanded",Vector3(.811,1.851,3.474),Vector3(.034,2.069,.401),38.)
	check(true,false,0,Vector2i(3050,2600))
	await shot("dial",Vector3(-.718,2.127,1.616),Vector3(-.397,2.121,.435),50.)
	check(true,false,80,Vector2i(3050,3000))
	print("Water meter faults ",errors)
	quit(0 if errors.is_empty() else 1)
