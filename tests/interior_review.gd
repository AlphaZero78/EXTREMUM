extends SceneTree
## Build static interior sources in memory, without loading a town or save.
## -- before reads the installed meshes. -- source builds from the makers.
## Images and the asset audit stay under .work/interior_review.
const OUT="res://.work/interior_review/"
const Kit=preload("res://world/fittings.gd")
const Foundry=preload("res://world/foundry.gdshader")
const Home=preload("res://world/architecture/interior.gd")
const Hall=preload("res://world/architecture/admission.gd")
const Maker=preload("res://world/industrial/water_instruments.gd")
const Instrument=preload("res://world/industrial/water_meter.gd")
const Canvas=preload("res://world/people/admit_skin.gdshader")
const Desk=preload("res://world/architecture/stationery.gd")
const CABINET=Vector3(3.54,.0,-3.76)
const STATIONS={
	"wide":[Vector3(.16,1.734,4.874),Vector3(.0,2.016,-2.412),54.],
	"wall":[Vector3(2.291,1.602,.211),Vector3(.143,2.638,-4.49),57.],
	"vault":[Vector3(.393,1.316,-2.81),Vector3(-.678,4.675,1.447),68.],
	"entrance":[Vector3(-.703,1.491,1.401),Vector3(.061,1.879,5.437),55.],
	"counter":[Vector3(1.756,1.647,2.492),Vector3(-.263,1.335,-.361),39.],
	"return":[Vector3(-1.321,1.22,-2.045),Vector3(.117,.896,.068),48.],
	"papers":[Vector3(-.675,1.461,.135),Vector3(.004,1.096,.005),42.],
	"phone":[Vector3(1.003,1.541,.917),Vector3(1.409,1.188,-.019),36.],
	"light":[Vector3(-1.064,1.551,.571),Vector3(-1.475,1.279,-.017),49.],
	"enamel":[Vector3(1.318,1.269,.623),Vector3(.991,1.101,.169),29.],
	"letters":[Vector3(-2.002,1.638,-.418),Vector3(-3.812,1.473,-3.525),47.],
	"envelopes":[Vector3(-3.967,1.492,-2.749),Vector3(-3.719,1.574,-3.978),45.],
	"trolley":[Vector3(-3.209,1.328,-1.199),Vector3(-4.36,.636,-2.718),44.],
	"parcels":[Vector3(-2.378,1.155,-1.275),Vector3(-3.166,.447,-2.264),51.],
	"bench":[Vector3(-1.942,1.384,3.893),Vector3(-5.347,1.097,1.075),41.],
	"reading":[Vector3(-4.432,1.206,1.676),Vector3(-5.324,.545,1.379),42.],
	"bags":[Vector3(-3.247,1.175,1.275),Vector3(-4.617,.496,.769),42.],
	"lunch":[Vector3(4.676,1.103,2.452),Vector3(5.427,.635,2.931),39.],
	"map":[Vector3(2.736,1.567,.325),Vector3(6.081,1.67,2.111),51.],
	"floor":[Vector3(.157,1.193,3.982),Vector3(.069,.0,2.531),54.],
	"meter":[CABINET+Vector3(.811,1.851,3.474),CABINET+Vector3(.034,2.042,.401),39.5],
	"machine":[CABINET+Vector3(-1.611,1.42,2.976),CABINET+Vector3(.0,1.629,.211),56.],
	"pipe":[CABINET+Vector3(-1.942,1.591,1.046),CABINET+Vector3(-.834,1.437,.112),64.],
	"glass":[CABINET+Vector3(1.784,1.601,1.603),CABINET+Vector3(.896,1.603,.281),59.],
	"cup":[CABINET+Vector3(.29,1.236,1.213),CABINET+Vector3(-.011,1.063,.478),42.],
	"grate":[CABINET+Vector3(-.358,1.08,1.201),CABINET+Vector3(.005,.876,.517),33.],
	"drain":[CABINET+Vector3(.687,.741,1.711),CABINET+Vector3(.0,.216,.501),43.],
}
const COTTAGE={
	"room":[Vector3(1.37,2.017,2.647),Vector3(-.38,1.63,-.75),57.],
	"side":[Vector3(-2.96,2.17,2.52),Vector3(.11,1.65,-.8),59.],
	"door":[Vector3(-.979,2.04,-1.902),Vector3(-.218,1.739,2.706),63.],
	"vest":[Vector3(.71,1.789,.08),Vector3(3.78,1.634,1.695),49.],
	"clock":[Vector3(.513,2.798,-1.688),Vector3(-.006,2.923,-2.552),45.],
	"stove":[Vector3(1.919,1.615,-.064),Vector3(.651,1.428,-1.774),43.],
	"kettle":[Vector3(.069,2.246,-.901),Vector3(.635,1.795,-1.71),40.],
	"wood":[Vector3(1.286,1.137,-.623),Vector3(1.841,.857,-1.673),42.],
	"bed":[Vector3(.22,1.85,1.63),Vector3(3.12,1.18,-.441),49.],
	"desk":[Vector3(-.47,1.89,1.08),Vector3(-1.42,1.477,-1.073),41.],
	"radio":[Vector3(-1.177,1.786,-.242),Vector3(-1.55,1.495,-1.162),36.],
	"book":[Vector3(-1.315,1.971,-.394),Vector3(-1.31,1.314,-.628),39.],
	"desk_cup":[Vector3(-.411,1.561,-.452),Vector3(-.804,1.34,-.706),38.],
	"specs":[Vector3(-1.699,1.538,-.277),Vector3(-1.944,1.318,-.5),35.],
	"riser":[Vector3(-2.375,1.54,.484),Vector3(-3.725,1.327,-.12),58.],
	"window":[Vector3(-2.602,2.004,1.684),Vector3(-3.858,1.967,-.258),51.],
	"floorboards":[Vector3(-.971,1.625,.665),Vector3(-1.552,.588,1.327),53.],
}
var cam=Camera3D.new()
var env=Environment.new()
var home=Node3D.new()
var hall=Node3D.new()
var current:Node3D
var material=ShaderMaterial.new()
var meter
var grit:Texture2D
var tag="source"
var selected=[]
var findings=[]
var audit:FileAccess

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	for arg in OS.get_cmdline_user_args():
		if arg in ["source","before","recheck"]:tag=arg
		else:selected.append(arg)
	call_deferred("review")

func report(msg:String):
	print(msg)
	audit.store_line(msg)

func panel(parent:Node3D,mesh:ArrayMesh,paint:Material,casts=true):
	var instance=MeshInstance3D.new()
	instance.mesh=mesh
	instance.material_override=paint
	instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance

func light(p:Vector3,tone:String,span:float,energy:float,shadow=false,spec=.11):
	var bulb=OmniLight3D.new()
	bulb.position=p
	bulb.omni_range=span
	bulb.omni_attenuation=1.18
	bulb.light_energy=energy
	bulb.light_color=Color(tone)
	bulb.light_specular=spec
	bulb.light_size=.214
	bulb.shadow_enabled=shadow
	bulb.shadow_opacity=.634
	bulb.shadow_bias=.037
	bulb.shadow_normal_bias=.314
	current.add_child(bulb)

func build_model(key:String,parts:Array)->ArrayMesh:
	if tag=="before":return load("res://assets/mill/"+key+".res")
	var writer=Kit.new(8123+key.hash()%819)
	for part in parts:
		var start=writer.idx.size()
		var builder=part.new()
		builder.bind(writer,key,false)
		builder.room()
		report("SECTION %s  %d triangles"%[part.resource_path.get_file(),(writer.idx.size()-start)/3])
		if not writer.stack.is_empty() or not writer.frame.is_equal_approx(Transform3D.IDENTITY):
			findings.append("Unbalanced frame "+part.resource_path)
	return writer.finish()

func validate(name:String,mesh:ArrayMesh):
	var vertices=0
	var triangles=0
	var bad=0
	for k in mesh.get_surface_count():
		var arrays=mesh.surface_get_arrays(k)
		var v=arrays[Mesh.ARRAY_VERTEX]
		var normals=arrays[Mesh.ARRAY_NORMAL]
		var indices=arrays[Mesh.ARRAY_INDEX]
		vertices+=v.size()
		triangles+=indices.size()/3
		for i in v.size():
			if not v[i].is_finite() or not normals[i].is_finite():bad+=1
		if name!="admission":continue
		var active=[
			AABB(Vector3(-.8,1.02012,-.42),Vector3(1.6,1.831,.84)),
			AABB(Vector3(-1.65,.008,.4201),Vector3(3.3,2.94,1.1398)),
			AABB(Vector3(-1.65,.008,-1.6199),Vector3(3.3,2.94,1.1998)),
			AABB(Vector3(-3.9,.008,1.56),Vector3(8.5,2.95,2.54)),
			AABB(Vector3(2.13,.008,-4.42),Vector3(2.82,3.292,6.07))]
		var hits={}
		for i in range(0,indices.size(),3):
			var a=v[indices[i]]
			var b=v[indices[i+1]]
			var c=v[indices[i+2]]
			var lo=a.min(b).min(c)
			var hi=a.max(b).max(c)
			if lo.y>3.3 or hi.y<.008:continue
			var shape=AABB(lo,hi-lo)
			for j in active.size():
				if active[j].intersects(shape):
					hits[j]=hits.get(j,0)+1
		report("CLEARANCE %s"%str(hits))
		if not hits.is_empty():findings.append(hits)
	report("MESH %s %d triangles %d vertices %d invalid AABB %s"%[name,triangles,vertices,bad,str(mesh.get_aabb())])
	if vertices==0 or bad:findings.append(name)

func init_light():
	root.msaa_3d=Viewport.MSAA_2X
	root.add_child(cam)
	root.add_child(home)
	root.add_child(hall)
	cam.current=true
	cam.near=.026
	cam.far=24.
	cam.environment=env
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("607b94")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("a7c0d1")
	env.ambient_light_energy=.475
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=5.
	env.tonemap_exposure=.99
	env.ssao_enabled=true
	env.ssao_radius=.369
	env.ssao_intensity=1.04
	env.glow_enabled=true
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_intensity=.48
	env.glow_strength=.66
	var noise=FastNoiseLite.new()
	noise.seed=7101
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency=.021
	noise.fractal_octaves=5
	var x0=noise.get_seamless_image(384,384,false,false,.23)
	noise.seed=410
	noise.frequency=.055
	noise.noise_type=FastNoiseLite.TYPE_PERLIN
	var x1=noise.get_seamless_image(384,384,false,false,.23)
	noise.seed=3030
	noise.frequency=.175
	var x2=noise.get_seamless_image(384,384,false,false,.23)
	var tex=Image.create(384,384,false,Image.FORMAT_RGBA8)
	for i in 384:
		for j in 384:tex.set_pixel(i,j,Color(x0.get_pixel(i,j).r,x1.get_pixel(i,j).r,x2.get_pixel(i,j).r))
	tex.generate_mipmaps()
	grit=ImageTexture.create_from_image(tex)
	material.shader=Foundry
	material.set_shader_parameter("grit",grit)
	material.set_shader_parameter("snow",0.)
	material.set_shader_parameter("dark",.35)
	material.set_shader_parameter("surface_detail",.42)

func setup_hall():
	current=hall
	var mesh=build_model("admission",[Hall.Tunnel,Hall.Intake,Hall.Counter,Hall.Post,Hall.Benches])
	validate("admission",mesh)
	panel(hall,mesh,material)
	var writing=ShaderMaterial.new()
	writing.shader=Canvas
	writing.set_shader_parameter("grit",grit)
	var forms=load("res://world/people/admit_desk.res")
	validate("papers",forms)
	panel(hall,forms,writing,false)
	light(Hall.WELL_LIGHT,"abd3f6",7.41,1.72)
	for s in [-1.,1.]:
		light(Hall.PENDANT_LIGHT*Vector3(s,1.,1.),"ffd294",6.6,1.25)
		light(Hall.ARCH_LIGHT*Vector3(s,1.,1.),"9ecfe6",3.45,1.)
	light(Hall.CEILING_LIGHT,"b4dff3",6.24,1.11)
	light(Hall.DESK_LIGHT,"ffc58b",1.91,.363,false,.033)
	light(Vector3(-1.059,2.063,.012),"ffdfbd",3.52,1.044,true,.29)
	light(Vector3(.618,1.996,-1.102),"8ac7ff",3.04,1.03)
	light(Vector3(1.119,2.083,1.451),"ffcb89",3.06,.85)
	light(CABINET+Vector3(-1.123,3.18,2.29),"ffd69c",4.6,2.12,true,.075)
	light(CABINET+Vector3(1.59,2.62,1.326),"a4dbed",3.89,.84,false,.051)
	meter=Instrument.new()
	hall.add_child(meter)
	meter.position=CABINET
	meter.prepare({"mat":{"house":material}})
	if tag!="before":meter.casing.mesh=Maker.new().assemble()
	validate("water_body",meter.casing.mesh)
	for item in meter.get_children():
		if item!=meter.casing:validate(item.name,item.mesh)
	for pair in [[2600,2600],[2600,2480],[3050,2600],[2600,2600]]:
		meter.set_reading({"daily":pair[0],"used":pair[1]})
		meter.advance(1.)
		for q in range(2):
			var target=Maker.POINTER_START-Maker.SWEEP*float(pair[q])/Maker.LIMIT
			if absf(wrapf(meter.hands[q].rotation.z-target,-PI,PI))>.0001:findings.append("pointer")
			for i in 4:
				var shown=posmod(roundi(meter.wheels[4*q+i].rotation.x/Maker.STEP),10)
				if shown!=int(("%04d"%pair[q])[i]):findings.append("drum")
		var target=Maker.LEVEL_MIN+Maker.LEVEL_SPAN*float(pair[1])/pair[0]*100./Maker.PERCENT
		if absf(meter.indicator.position.y-target)>.0001:findings.append("column")

func setup_home():
	current=home
	var mesh=build_model("interior",[Home.Shell,Home.Desk,Home.Hearth,Home.Bedding,Home.Garments])
	validate("interior",mesh)
	panel(home,mesh,material)
	var slip=Kit.new()
	var sheet=Desk.new()
	sheet.bind(slip,"receipt",false)
	sheet.sign_receipt("林梅家","第一年 夏季 第三日")
	var ink=slip.finish()
	validate("signature",ink)
	panel(home,ink,material,false)
	light(Vector3(.02,2.8,.24),"ffc47b",5.3,1.46,true,.14)
	light(Vector3(-2.005,1.758,-.746),"ffd08b",1.77,.97,false,.043)
	light(Vector3(.65,1.01,-1.143),"ff6b25",2.86,1.13,false,.043)
	light(Vector3(-2.79,2.1,-2.62),"8db7da",3.8,.72)

func gallery(list:Dictionary):
	for key in list:
		if not selected.is_empty() and key not in selected:continue
		var v=list[key]
		cam.position=current.position+v[0]
		cam.look_at(current.position+v[1],Vector3.UP)
		cam.fov=v[2]
		for j in 3:await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(OUT+tag+"_"+key+".png")!=OK:findings.append(key)

func review():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	audit=FileAccess.open(OUT+tag+".log",FileAccess.WRITE)
	init_light()
	hall.position=Vector3(.0,-82.,.0)
	setup_hall()
	await gallery(STATIONS)
	hall.hide()
	setup_home()
	await gallery(COTTAGE)
	report("INTERIOR REVIEW "+str(findings))
	audit.close()
	quit(0 if findings.is_empty() else 1)
