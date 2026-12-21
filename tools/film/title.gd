extends Node3D
const F=preload("res://world/forge.gd")
const Optic=preload("res://tools/film/optic.gd")
const SERIF=preload("res://assets/fonts/NotoSerifSC-VF.ttf")
const SANS=preload("res://assets/fonts/NotoSansSC-VF.ttf")
var mats=[]
var orbit
var c=Camera3D.new()
var steel=Node3D.new()
var rng=RandomNumberGenerator.new()
var flakes
var origins=[]
var name_parts=[]

func prepare():
	rng.seed=4183
	var grain=Optic.grain()
	add_child(c)
	c.make_current()
	var globe=Environment.new()
	globe.background_mode=Environment.BG_SKY
	globe.sky=Sky.new()
	orbit=Optic.shader("evening",{"grit":grain})
	globe.sky.sky_material=orbit
	globe.tonemap_mode=Environment.TONE_MAPPER_ACES
	globe.tonemap_exposure=.925
	globe.glow_enabled=true
	globe.glow_bloom=.006
	globe.glow_intensity=.35
	var air=WorldEnvironment.new()
	air.environment=globe
	add_child(air)
	add_child(steel)
	for i in 4:mats.append(Optic.shader("nameplate",{"grain":grain,"kind":i}))
	for i in 2:
		var id=MeshInstance3D.new()
		var tool=F.new(i)
		var raw=FileAccess.get_file_as_bytes("res://.work/pv11/vector/type%d.bin"%i).to_float32_array()
		assert(raw.size()>4500)
		for j in range(0,raw.size(),9):
			var p=Vector3(raw[j],raw[j+1],raw[j+2])
			var a=Vector3(raw[j+3],raw[j+4],raw[j+5])
			var b=Vector3(raw[j+6],raw[j+7],raw[j+8])
			if (a-p).cross(b-p).z<.0:tool.tri(p,b,a,F.WHITE)
			else:tool.tri(p,a,b,F.WHITE)
		var relief=tool.finish()
		id.mesh=relief
		var middle=relief.get_aabb().get_center()
		id.position=Vector3(.0,.0,.0)-middle
		id.material_override=mats[0]
		steel.add_child(id)
		name_parts.append([id,id.position])
	var nameplate=MeshInstance3D.new()
	var nameid=TextMesh.new()
	nameid.text="E  X  T  R  E  M  U  M"
	nameid.font=SANS
	nameid.font_size=104
	nameid.pixel_size=.00191
	nameid.depth=.018
	nameplate.mesh=nameid
	nameplate.material_override=mats[3]
	nameplate.position=Vector3(.0,-1.047,.0)-nameid.get_aabb().get_center()
	steel.add_child(nameplate)
	var f=F.new()
	var orange=F.new()
	for s in [-1.,1.]:
		f.block(s*1.782,-1.047,0.,.867,.006,.012,F.WHITE)
		orange.block(s*2.239,-1.047,.0,.039,.039,.027,F.BRASS)
	for j in 78:
		var a=PI*j/78.
		var b=PI*(j+1)/78.
		orange.beam(Vector3(.201*cos(a),.997+.201*sin(a),.0),Vector3(.201*cos(b),.997+.201*sin(b),.0),.027,Color.WHITE)
		f.beam(Vector3(.318*cos(a),.997+.318*sin(a),.0),Vector3(.318*cos(b),.997+.318*sin(b),.0),.007,Color.WHITE)
		if j%3==0:
			f.beam(Vector3(.344*cos(a),.997+.344*sin(a),.0),Vector3(.366*cos(a),.997+.366*sin(a),.0),.009,Color.WHITE)
	f.block(0,.997,0,1.179,.012,.016,F.WHITE)
	for pair in [[f,1],[orange,2]]:
		var k=MeshInstance3D.new()
		k.mesh=pair[0].finish()
		k.material_override=mats[pair[1]]
		steel.add_child(k)
	particles()

func particles():
	var instance=MultiMeshInstance3D.new()
	var speck=SphereMesh.new()
	speck.radius=.00456
	speck.height=.013
	speck.rings=2
	speck.radial_segments=3
	var stone=StandardMaterial3D.new()
	stone.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	stone.albedo_color=Color("9faea9")
	speck.material=stone
	flakes=MultiMesh.new()
	flakes.transform_format=MultiMesh.TRANSFORM_3D
	flakes.use_colors=true
	flakes.mesh=speck
	flakes.instance_count=1640
	for i in flakes.instance_count:
		origins.append(Vector3(rng.randf_range(-14.,11.),rng.randf_range(-5.,8.),rng.randf_range(-7.,6.)))
	instance.multimesh=flakes
	add_child(instance)

func frame(t:float):
	orbit.set_shader_parameter("age",t)
	for mat in mats:mat.set_shader_parameter("age",t)
	var distance=10.842-.873*exp(-t*.732)+.143*t
	Optic.set_camera(c,Vector3(.127-.144*t/8.,.278-.294*t/8.,distance),Vector3(0,.033,0),26.2)
	steel.rotation.y=-.184*exp(-t*1.471)
	for i in 2:
		name_parts[i][0].position=name_parts[i][1]+Vector3((2*i-1)*(.933+.099*smoothstep(.0,7.4,t)),0,0)
	for i in flakes.instance_count:
		var p=origins[i]
		var extent=.6+.31*sin(i*.314)+.32*cos(i*.726)
		p+=Vector3(.538*t+.176*sin(i*5.67+t*.526),-.57*t+.26*cos(t*1.76+i*.64),t*.21)*(.6+.77*extent)
		var size=.48+extent*.38
		if p.z>0.:size*=.613
		if absf(p.x)<2.2 and absf(p.y)<1.17:size*=.38
		flakes.set_instance_transform(i,Transform3D(Basis(Vector3.BACK,.369+t*1.24+i).scaled(Vector3.ONE*size),p))
