extends Node3D
## Shared materials, lens glints, water vapour and local sources for one shot.
const Kit=preload("res://world/depths/steel.gd")
const Crust=preload("res://world/depths/crust.gdshader")
const Steam=preload("res://world/depths/steam.gdshader")
const Flame=preload("res://world/depths/flame.gdshader")
const Motes=preload("res://world/depths/motes.gdshader")

const AMBER=Color(1.,.392,.092)
const BLUE=Color(.217,.597,.95)
const HONEY=Color(1.,.572,.243)

var iron:ShaderMaterial
var flares:ShaderMaterial
var clouds:ShaderMaterial
var dust:ShaderMaterial
var effects:Array[ShaderMaterial]=[]
var dice=RandomNumberGenerator.new()
var haze=[]
var gas=[]
var sparks=[]
var city=false
var environment=Environment.new()

func material(s:Shader,noise:Texture2D)->ShaderMaterial:
	var m=ShaderMaterial.new()
	m.shader=s
	if s!=Motes:m.set_shader_parameter("grit",noise)
	m.set_shader_parameter("township",city)
	effects.append(m)
	return m

func setup(grit:Texture2D,is_city:bool):
	city=is_city
	dice.seed=77412 if city else 8622
	iron=material(Crust,grit)
	flares=material(Flame,grit)
	clouds=material(Steam,grit)
	dust=material(Motes,grit)
	illumination()

func illumination():
	var e=environment
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("172636") if city else Color("5a2215")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("779fc3") if city else Color("5a748d")
	e.ambient_light_energy=.334 if city else .409
	e.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	e.tonemap_mode=Environment.TONE_MAPPER_ACES
	e.tonemap_white=5.1
	e.tonemap_exposure=1.143 if city else 1.183
	e.ssao_enabled=true
	e.ssao_radius=2.31 if city else .936
	e.ssao_intensity=2.43
	e.ssao_power=1.66
	e.ssao_detail=.69
	e.ssao_sharpness=.892
	e.ssao_light_affect=.239
	e.glow_enabled=true
	e.glow_normalized=true
	e.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	e.glow_intensity=.523
	e.glow_bloom=.049
	e.glow_hdr_threshold=.77
	e.glow_hdr_scale=1.19
	e.glow_hdr_luminance_cap=6.4
	e.set_glow_level(1,.24)
	e.set_glow_level(2,.71)
	e.set_glow_level(3,.91)
	e.set_glow_level(4,.87)
	e.set_glow_level(5,.94)
	e.set_glow_level(6,.41)
	e.adjustment_enabled=true
	e.adjustment_contrast=1.049
	e.adjustment_saturation=.93
	e.fog_enabled=true
	e.fog_density=.00133 if city else .0116
	e.fog_light_color=Color("496782") if city else Color("3c505e")
	e.fog_light_energy=.659 if city else .47
	e.fog_sky_affect=.28
	e.volumetric_fog_enabled=true
	e.volumetric_fog_density=.00065 if city else .0066
	e.volumetric_fog_albedo=Color("9ebddd") if city else Color("bbc6d0")
	e.volumetric_fog_length=910. if city else 164.
	e.volumetric_fog_detail_spread=1.54
	e.volumetric_fog_anisotropy=.317
	e.volumetric_fog_ambient_inject=.172
	e.volumetric_fog_temporal_reprojection_enabled=false

func mesh(k:RefCounted,title:String,parent:Node3D=self,mat:ShaderMaterial=iron,shadows:=false)->MeshInstance3D:
	var item=MeshInstance3D.new()
	item.name=title
	item.mesh=k.finish()
	item.material_override=mat
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(item)
	return item

func batch(title:String,body:Mesh,records:Array,mat:ShaderMaterial,parent:Node3D=self,particles:=false):
	if records.is_empty():return
	var node=MultiMeshInstance3D.new()
	node.name=title
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.material_override=mat
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=particles
	mm.use_custom_data=particles
	mm.mesh=body
	mm.instance_count=records.size()
	if particles:
		for i in records.size():
			mm.set_instance_transform(i,records[i][0])
			mm.set_instance_color(i,records[i][1])
			mm.set_instance_custom_data(i,records[i][2])
		mm.custom_aabb=AABB(-Vector3.ONE*1700.,Vector3.ONE*3400.)
	else:
		for i in records.size():
			mm.set_instance_transform(i,records[i])
	node.multimesh=mm
	parent.add_child(node)

func fill(at:Vector3,range_:float,energy:float,tone:Color,spread:=1.36,mist:=.58,parent:Node3D=self)->OmniLight3D:
	var l=OmniLight3D.new()
	l.position=at
	l.omni_range=range_
	l.omni_attenuation=spread
	l.light_color=tone
	l.light_energy=energy
	l.light_size=.398 if not city else 2.4
	l.light_specular=.372
	l.light_volumetric_fog_energy=mist
	parent.add_child(l)
	return l

func spot(at:Vector3,aim:Vector3,range_:float,angle:float,energy:float,tone:Color,shadow:=false,mist:=.9):
	var l=SpotLight3D.new()
	l.position=at
	l.spot_range=range_
	l.spot_angle=angle
	l.spot_angle_attenuation=1.391
	l.spot_attenuation=1.123
	l.light_color=tone
	l.light_energy=energy
	l.light_size=.36 if not city else 1.82
	l.light_specular=.33
	l.light_volumetric_fog_energy=mist
	l.shadow_enabled=shadow
	l.shadow_bias=.078
	l.shadow_normal_bias=.44
	add_child(l)
	l.look_at(aim,Vector3.RIGHT if absf(at.z-aim.z)<.1 else Vector3.UP)
	return l

func shine(p:Vector3,width:float,tone:Color,gain:=.574,kind:=0.,streak:=.6,into:Array=haze):
	var t=Transform3D(Basis.IDENTITY.scaled(Vector3(width,width,1.)),p)
	into.append([t,tone,Color(kind,gain,streak,dice.randf())])

func shaft(p:Vector3,foot:Vector3,radius:float,tone:Color,gain:=.31):
	var basis=Basis(Vector3.RIGHT*radius,p-foot,Vector3.BACK)
	haze.append([Transform3D(basis,(p+foot)*.5),tone,Color(4.,gain,0.,dice.randf())])

func vapour(p:Vector3,aim:Vector3,wind:Vector3,radius:float,tone:Color,gain:float,period:float,number:=24):
	var offset=dice.randf()
	var basis=Basis(Vector3.RIGHT*radius*.238,aim,wind)
	for i in number:
		var f=fposmod(offset+float(i)/number,.9999)
		var intensity=gain*dice.randf_range(.7,1.3)
		gas.append([Transform3D(basis,p),tone,Color(f,radius,intensity,period)])

func air():
	for i in (1560 if city else 2460):
		var p=Vector3(
			dice.randf_range(-180.,180.) if city else dice.randf_range(-15.,15.),
			.0,
			dice.randf_range(123.,269.) if city else dice.randf_range(-15.,15.))
		var code=Color(dice.randf_range(.02,.107),dice.randf_range(1.,4.37)*(.76 if city else -1.),dice.randf(),.0)
		var tone=AMBER if i%5==0 else BLUE
		tone*=dice.randf_range(.033,.537)
		sparks.append([Transform3D(Basis.IDENTITY,p),tone,code])
	var q=QuadMesh.new()
	batch("Practical glow",q,haze,flares,self,true)
	batch("Condensation plumes",q,gas,clouds,self,true)
	batch("Water in the air",q,sparks,dust,self,true)
	haze.clear()
	gas.clear()
	sparks.clear()

func sync(t:float):
	for m in effects:m.set_shader_parameter("beat",t)
