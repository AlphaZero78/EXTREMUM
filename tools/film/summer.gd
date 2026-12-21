extends Node3D
const F=preload("res://world/forge.gd")
const Optic=preload("res://tools/film/optic.gd")
var sky:ShaderMaterial
var wind:ShaderMaterial
var camera=Camera3D.new()
var optics=CameraAttributesPractical.new()
var rng=RandomNumberGenerator.new()
var sun=DirectionalLight3D.new()
var line=F.new(314)
var dust:MultiMeshInstance3D
var seeds=[]

func prepare():
	rng.seed=4825
	camera.near=.04
	camera.far=2800.
	add_child(camera)
	camera.make_current()
	optics.dof_blur_near_enabled=true
	optics.dof_blur_near_distance=2.65
	optics.dof_blur_near_transition=1.73
	optics.dof_blur_far_enabled=false
	optics.dof_blur_amount=.042
	camera.attributes=optics
	var env=Environment.new()
	env.sky=Sky.new()
	sky=Optic.shader("overcast",{"grains":Optic.grain()})
	env.background_mode=Environment.BG_SKY
	env.sky.process_mode=Sky.PROCESS_MODE_REALTIME
	env.sky.radiance_size=Sky.RADIANCE_SIZE_256
	env.sky.sky_material=sky
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=.83
	env.glow_enabled=true
	env.glow_bloom=.036
	env.glow_hdr_threshold=.73
	env.glow_intensity=.31
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b1cbdb")
	env.ambient_light_energy=.34
	env.fog_enabled=true
	env.fog_light_color=Color("61758c")
	env.fog_light_energy=1.19
	env.fog_density=.00165
	env.fog_sun_scatter=.046
	env.fog_sky_affect=.0
	env.fog_aerial_perspective=.48
	env.fog_height=11.
	env.fog_height_density=.0033
	var w=WorldEnvironment.new()
	w.environment=env
	add_child(w)
	add_child(sun)
	sun.look_at(Vector3(-.042,-.118,1.),Vector3.UP)
	sun.light_energy=.782
	sun.light_color=Color("ffe2b5")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=37.
	sun.light_angular_distance=.85
	sun.shadow_bias=.017
	sun.shadow_normal_bias=.58
	wind=Optic.shader("ears",{})
	landscape()
	for j in 3:fields(j)
	pollen()

func ground(x:float,z:float)->float:return -.12+sin(x*.13+z*.61)*.024+.074*cos(x*.49-z*.12)+.048*cos(z*.27)

func fields(level:int):
	var kit=F.new(level+341)
	var mat=Color("cc9853")
	var leaf=Color("827242")
	var crown=Color("e2b668")
	var detail=level==0
	var pieces=9 if detail else 4
	for i in pieces:
		var p=Vector3(0,i*.98/pieces,0)
		var q=Vector3(0,(i+1)*.98/pieces,0)
		kit.tube(p,q,.0049,mat,4,.0037,false)
	for k in (3 if detail else 2):
		var sign=1 if k%2==0 else -1
		var root=Vector3(0,.328+.206*k,0)
		var last=root
		var n=8 if detail else 3
		for i in n:
			var f=float(i+1)/n
			var point=root+Vector3(sign*f*.168,f*.47-.345*f*f,.048*f)
			kit.beam(last,point,.0033,leaf,(1.-f)*.021+.002)
			last=point
	if level==0:
		for k in 16:
			var yaw=k*2.421
			var axis=Vector3(cos(yaw),0,sin(yaw))
			var p=Vector3(.0,.894+.00988*k,0)
			var q=p+axis*.0146+Vector3(.0,.031,.0)
			kit.tube(p,q,.005,mat if k%4 else crown,4,.008,false)
			kit.tube(q,q+axis*.003+Vector3.UP*.017,.007,crown,4,.0006,false)
			kit.tube(q,q+axis*.024+Vector3.UP*.081,.00142,crown,3,.00021,false)
	else:
		kit.tube(Vector3(0,.9,0),Vector3(0,1.08,0),.016,mat,5,.006,false)
		for j in 4:kit.beam(Vector3(0,.966+j*.013,0),Vector3(.021*(1 if j%2 else -1),1.041+j*.013,0),.008,crown)
	var group=MultiMeshInstance3D.new()
	var bunch=MultiMesh.new()
	bunch.transform_format=MultiMesh.TRANSFORM_3D
	bunch.mesh=kit.finish()
	var count=[1970,3980,5810][level]
	bunch.instance_count=count
	var distance=[.995,6.21,19.4,63.99]
	for i in count:
		var z=-rng.randf_range(distance[level],distance[level+1])
		var x=(rng.randf()-.5)*(-1.11*z+5.)
		var y=ground(x,z)-.024
		var len=rng.randf_range(.681,1.133)
		if x>1.58 and x<2.47 and z< -3.:len*=.6
		var rot=Basis.from_euler(Vector3(rng.randf_range(-.14,.14),rng.randf()*TAU,rng.randf_range(-.16,.15)))
		bunch.set_instance_transform(i,Transform3D(rot.scaled(Vector3(1.,len,1.)),Vector3(x,y,z)))
	group.multimesh=bunch
	group.material_override=wind
	group.custom_aabb=AABB(Vector3(-84.,-1.,-91.),Vector3(168.,4.,95.))
	if level>0:group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(group)

func pylon(centre:Vector3):
	line.push(centre,-.28)
	for pole in [-1,1]:
		for axis in [-1,1]:
			var a=Vector3(pole*2.45,0.,axis*2.45)
			var b=Vector3(pole*.96,15.42,axis*.96)
			line.beam(a,b,.195,F.CAST)
			line.block(a.x,1.,a.z,.74,2.,.74,F.CONCRETE)
			line.beam(b,b+Vector3(0.,8.,0.),.121,F.CAST)
			for i in 12:
				var f=float(i)/12.
				var g=float(i+1)/12.
				var p=a.lerp(b,minf(1.,1.5*f))
				var q=a.lerp(b,minf(1.,1.5*g))
				p.y=f*23.4
				q.y=g*23.4
				var sign1=Vector3(-1.,1.,1.) if axis==pole else Vector3(1.,1.,-1.)
				line.beam(p,q*sign1,.109,F.IRON)
				line.beam(q,p*sign1,.073,F.IRON)
				line.beam(q,q*sign1,.075,F.CAST)
	for i in 3:
		var y=16.21+3.36*i
		var span=6.6 if i!=1 else 5.2
		for sign_x in [-1,1]:
			var x=span*sign_x
			for sz in [-.43,.43]:
				line.beam(Vector3(.82*sign_x,y,sz),Vector3(x,y,sz),.142,F.CAST)
				line.beam(Vector3(.82*sign_x,y+1.4,sz),Vector3(x,y,sz),.121,F.CAST)
				for k in 5:
					var u=k*.20+.1
					line.beam(Vector3(x*u,y+1.49*(1.-u),sz),Vector3(x*(u+.16),y,sz),.061,F.CAST)
			line.drum(x,y-.75,0.,.064,1.59,F.IRON,6)
			for k in 7:line.drum(x,y-.21-k*.192,.0,.133,.098,F.GLASS,7)
			for sign_z in [-1,1]:
				line.wire(Vector3(x,y-1.583,.0),Vector3(x,y-1.583,146.*sign_z),6.1,.042,F.BLACK,36)
	line.pop()

func contour(n,x,z):
	var f=-z
	var h=smoothstep(96.,180.,f)*.045+smoothstep(241.,427.,f)*.052+smoothstep(390.,661.,f)*.041
	var q=maxf(.02,h+.19*n.get_noise_2d(x*1.9,f)+.027*cos(x*.021-.027*z)+.023*sin(z*.065+.0178*x))
	var edge=absf(x/f-.052)
	q=minf(.066+smoothstep(.023,.23,edge)*.173,q)
	var detail=absf(n.get_noise_2d(x*6.8,f*3.52))
	return -6.+(q+.025*detail)*f

func landscape():
	var noise=FastNoiseLite.new()
	noise.seed=9832
	noise.frequency=.006
	noise.fractal_octaves=6
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX
	var grid=SurfaceTool.new()
	grid.begin(Mesh.PRIMITIVE_TRIANGLES)
	var xs=342
	var zs=280
	for j in zs:
		for i in xs:
			var z=-94.-(605.*j/zs)
			var x=(float(i)/(xs-1)-.5)*-z*1.29
			grid.add_vertex(Vector3(x,contour(noise,x,z),z))
			if i>0 and j>0:
				var base=xs*j+i
				for n in [base-xs-1,base-1,base-xs,base-xs,base-1,base]:
					grid.add_index(n)
	grid.generate_normals()
	var rock=MeshInstance3D.new()
	rock.mesh=grid.commit()
	rock.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rock.material_override=Optic.shader("peaks",{"grains":Optic.grain()})
	add_child(rock)
	var groups=[[],[],[]]
	for k in 3870:
		var z=-rng.randf_range(115.,353.)
		var x=(rng.randf()-.5)*(-.93*z)
		var y=contour(noise,x,z)
		if y< -2.4 or y>21.+4.*sin(x*.018):continue
		if absf(x/z+.054)<.047 and y/(-z)>.041:continue
		var factor=rng.randf_range(.38,1.12)
		var rot=Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*factor)
		groups[k%3].append(Transform3D(rot,Vector3(x,y-1.1,z)))
	for j in 3:
		var trees=MultiMeshInstance3D.new()
		var cluster=MultiMesh.new()
		cluster.transform_format=MultiMesh.TRANSFORM_3D
		cluster.mesh=preload("res://world/forest.gd").crown(j,1 if j==0 else 0)
		cluster.instance_count=groups[j].size()
		for i in groups[j].size():cluster.set_instance_transform(i,groups[j][i])
		trees.multimesh=cluster
		trees.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var foliage=StandardMaterial3D.new()
		foliage.vertex_color_use_as_albedo=true
		foliage.vertex_color_is_srgb=true
		foliage.albedo_color=Color("667386")
		foliage.cull_mode=BaseMaterial3D.CULL_DISABLED
		trees.material_override=foliage
		add_child(trees)
	line.block(.0,-.72,-62.,192.,1.,132.,F.WOOD)
	pylon(Vector3(-18.9,.0,-89.))
	pylon(Vector3(21.45,.0,-229.3))
	for i in 12:
		var p=Vector3(-47.+i*7.6,0.,-54.+i*2.1)
		line.drum(p.x,.728,p.z,.095,1.73,F.INK,6)
		if i<11:
			for k in 2:line.wire(p+Vector3(0.,.87+.47*k,.0),p+Vector3(7.6,.87+.47*k,2.1),.13,.025,F.IRON)
	var model=MeshInstance3D.new()
	model.mesh=line.finish()
	var paint=StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo=true
	paint.vertex_color_is_srgb=true
	paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	model.material_override=paint
	add_child(model)

func pollen():
	dust=MultiMeshInstance3D.new()
	var disc=SphereMesh.new()
	disc.height=.011
	disc.radius=.0031
	disc.rings=3
	disc.radial_segments=4
	var material=StandardMaterial3D.new()
	material.albedo_color=Color("d6c288")
	material.emission_enabled=true
	material.emission=Color("ffe2a7")
	material.emission_energy_multiplier=.52
	disc.material=material
	var motes=MultiMesh.new()
	motes.transform_format=MultiMesh.TRANSFORM_3D
	motes.mesh=disc
	motes.instance_count=222
	for i in 222:seeds.append(Vector3(rng.randf_range(-24.,21.),rng.randf_range(.45,5.2),rng.randf_range(-26.,-1.44)))
	dust.multimesh=motes
	dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust)
func frame(t:float):
	var u=t/9.
	wind.set_shader_parameter("seconds",t)
	sky.set_shader_parameter("seconds",t)
	sun.light_energy=.98-.52*u
	var p=Vector3(-.63+u*1.41,.703+.527*smoothstep(.1,.92,u),1.32-u*2.23)
	var look=Vector3(-.041+u*.059,.059+.034*u,-1.)
	Optic.set_camera(camera,p,p+look,28.37-6.86*u,.003)
	for i in seeds.size():
		var p0=seeds[i]+Vector3((.67+.36*sin(i*.21))*t,.27*sin(t*1.13+i*.28)+.043*t,.13*t)
		dust.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.FORWARD,.66*t+i*3.605),p0))
