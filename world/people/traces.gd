extends Node3D
## Render-only tracks and condensed breath. GPU instances are pooled and never
## serialized into a save, collected by the simulation or used as colliders.
const ShaderFile=preload("res://world/people/signs.gdshader")
const BreathShader=preload("res://world/people/condensation.gdshader")
const COUNT=164
const MAX_PUFFS=126
var releases=PackedVector3Array()
var speeds=PackedVector3Array()
var ages=PackedFloat32Array()
var life=PackedFloat32Array()
var opacity=PackedFloat32Array()
var seeds=PackedFloat32Array()
var head=0
const TRACE_TIME=18.
var feet:MultiMesh
var fog:MultiMesh
var tracks:MultiMesh
var fog_mat:ShaderMaterial
var step_mat:ShaderMaterial
var veil=.0
var chill=.0
var gust=.0
var elapsed=.0
var mark=0
var stamped=0
var vapor=0
var weight=0
var eye=Vector3.ZERO
var fine=true
var flat=Basis(Vector3.RIGHT,-PI*.5)
var trail=Basis(Vector3.RIGHT,-PI*.5).scaled(Vector3(.147,1.,.302))
var contact=Basis(Vector3.RIGHT,-PI*.5).scaled(Vector3(1.27,1.,.80))
var sole=Basis(Vector3.RIGHT,-PI*.5).scaled(Vector3(.331,1.,.52))
var darkness=.3
func batch(size:int,paint:Material) -> MultiMesh:
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_custom_data=true
	if paint==fog_mat:
		var puff=SphereMesh.new()
		puff.radius=.5
		puff.height=1.
		puff.radial_segments=11
		puff.rings=6
		m.mesh=puff
	else:m.mesh=QuadMesh.new()
	m.instance_count=size
	m.visible_instance_count=0
	m.custom_aabb=AABB(Vector3(-130,-4,-110),Vector3(260,17,222))
	var node=MultiMeshInstance3D.new()
	node.multimesh=m
	node.material_override=paint
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return m
func prepare(grit:Texture2D):
	fog_mat=ShaderMaterial.new()
	fog_mat.shader=BreathShader
	fog_mat.set_shader_parameter("grit",grit)
	releases.resize(MAX_PUFFS)
	speeds.resize(MAX_PUFFS)
	opacity.resize(MAX_PUFFS)
	seeds.resize(MAX_PUFFS)
	life.resize(MAX_PUFFS)
	ages.resize(MAX_PUFFS)
	ages.fill(4.)
	step_mat=ShaderMaterial.new()
	step_mat.shader=ShaderFile
	step_mat.set_shader_parameter("grit",grit)
	feet=batch(234,step_mat)
	fog=batch(MAX_PUFFS,fog_mat)
	tracks=batch(COUNT,step_mat)
func conditions(snow:float,storm:float,night:float,wind:float,quality:int):
	veil=snow
	darkness=.35+.071*night+.124*storm
	chill=snow*(1.+storm*.83)
	gust=wind
	fine=quality>0
	for m in [fog_mat,step_mat]:
		m.set_shader_parameter("night",night)
		m.set_shader_parameter("wind",wind)
		m.set_shader_parameter("snow",veil)
func begin_frame(dt:float,camera:Vector3):
	eye=camera
	vapor=0
	weight=0
	elapsed+=dt
	for i in MAX_PUFFS:
		if ages[i]>=life[i]:continue
		ages[i]+=dt
		if not fine or chill<.37 or ages[i]>=life[i]:continue
		var t=ages[i]/life[i]
		var start=releases[i]
		if start.distance_squared_to(eye)>368.:continue
		var seed=seeds[i]
		var carried=Vector3(gust*(.112+.167*seed),.168+.041*seed,.048*sin(seed*28.))
		# Velocity is in world space. A puff already released must not
		# stay glued to the actor's face when the actor turns or steps.
		var pos=start+speeds[i]*(1.-exp(-3.28*t))+carried*t*t
		pos.y+=.012*sin(4.9*t+23.*seed)*t
		var radius=(.052+.213*t+.051*t*t)*(.854+.224*seed)
		var form=Basis(Vector3.UP,seed*9.7+gust*t).scaled(Vector3(1.26,1.+t*.18,.967)*radius)
		var fade=smoothstep(.0,.183,t)*(1.-smoothstep(.24,1.,t))
		fog.set_instance_transform(vapor,Transform3D(form,pos))
		fog.set_instance_custom_data(vapor,Color(t,opacity[i]*fade,.0,seed))
		vapor+=1
	step_mat.set_shader_parameter("clock",elapsed)
func render(figure,orientation:Basis,phase:float):
	var origin=figure.position
	var dist=eye.distance_squared_to(origin)
	if dist>2304.:return
	feet.set_instance_transform(weight,Transform3D(orientation*contact,origin+Vector3.UP*.019))
	feet.set_instance_custom_data(weight,Color(0.,darkness,.0,.0))
	weight+=1
	if dist<454.:
		for j in 2:
			var foot=origin+orientation*figure.boots[j]*figure.height
			var v=darkness*(.76 if figure.marching and not figure.planted[j] else 1.86)
			feet.set_instance_transform(weight,Transform3D(orientation*sole,foot+Vector3.UP*.009))
			feet.set_instance_custom_data(weight,Color(0.,v,.0,.0))
			weight+=1
	if not fine or chill<.40 or dist>320.:return
	var cycle=figure.breath_cycle
	var within=fposmod(cycle,1.)
	var index=floori(cycle)*4+mini(3,floori(within/.064))
	if within>.22 or index==figure.breath_id:return
	if dist>71. and posmod(index,2)==1:return
	figure.breath_id=index
	var skull=figure.get_bone_global_pose(3)
	var dir=-(orientation*skull.basis).z
	var pos=figure.to_global(skull*figure.lip_origin)
	var seed=fposmod(phase*.35773+index*.4161,1.)
	var side=orientation.x*(seed-.5)*.075
	var towards=maxf(.0,dir.dot((eye-pos).normalized()))
	var voice=figure.line_time>=.0
	var opening=figure.last_amount.z
	var extent=.178+.033*seed+(.059*opening if voice else .0)
	# Keep a direct-address plume low, out of the eyes. It is subtler
	# under cover and separates into small eddies in an exposed street.
	releases[head]=pos+dir*.011
	speeds[head]=dir*extent+side-Vector3.UP*(.013+.089*towards)
	ages[head]=.0
	life[head]=.736+seed*.367
	opacity[head]=(.118+.064*seed)*clampf(chill,.0,1.19)*(1.-.69*towards)
	seeds[head]=seed
	head=(head+1)%MAX_PUFFS
func stamp(origin:Vector3,orientation:Basis):
	if not fine or veil<.35 or eye.distance_squared_to(origin)>760.:return
	if origin.y>.96 and origin.z< -42.:return
	tracks.set_instance_transform(mark,Transform3D(orientation*trail,origin+Vector3.UP*.011))
	tracks.set_instance_custom_data(mark,Color(1.,elapsed,.0,.0))
	mark=(mark+1)%COUNT
	stamped=mini(COUNT,stamped+1)
func end_frame():
	feet.visible_instance_count=weight
	fog.visible_instance_count=vapor
	tracks.visible_instance_count=stamped if veil>.35 else 0
