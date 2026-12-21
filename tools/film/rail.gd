extends Node3D
const Town=preload("res://world/town.gd")
const Campaign=preload("res://sim/campaign.gd")
const Optic=preload("res://tools/film/optic.gd")
const F=preload("res://world/forge.gd")
const Rail=preload("res://world/industrial/rail.gd")
var town=Town.new()
var crew
var lifting:Node3D
var crates:Node3D
var before=-.0333
var marker=-1
var pump=false
var g
var master
var stream:MeshInstance3D
var flow:MultiMeshInstance3D
var splash:MultiMeshInstance3D
var studio=[]
var glints=[]

func prepare():
	pump=get_meta("shot")=="pump"
	town.quality=2
	add_child(town)
	town.initialize()
	town.title_view=false
	town.street_mode=true
	town.quiet=false
	town.env.ssao_enabled=true
	town.env.glow_bloom=.025
	town.env.glow_intensity=.641
	town.cam.make_current()
	town.people.set_process(false)
	if pump:
		g=Campaign.new()
		g.start(2741)
		g.enable_town()
		town.use_workplaces(g)
		town.weather(g.vision(),true)
		town.work_minute(.0)
		var idx=town.people.duty.leaders[g.crew_at("pump").front().uid]
		master=town.people.units[town.people.DUTY.size()+idx]
		town.people._walk(master,0.,true)
		var anchor:Node3D=master.body.work_anchor
		print("PUMP ",master.role," ",master.body.position," tap ",anchor.global_position," ",anchor.global_basis)
		anchor.get_child(1).visible=false
		flow=mist(anchor,.0017,.012,63,"86b6cd")
		var jet=CylinderMesh.new()
		jet.height=.46
		jet.radial_segments=20
		jet.rings=87
		jet.top_radius=.019
		jet.bottom_radius=.014
		jet.cap_top=false
		jet.cap_bottom=false
		stream=MeshInstance3D.new()
		stream.mesh=jet
		stream.material_override=Optic.shader("stream",{})
		stream.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		anchor.add_child(stream)
		stream.position=Vector3(.0,.778,-.274)
		splash=mist(anchor,.00326,.006,42,"92b8c7")
	else:
		lifting=Node3D.new()
		town.add_child(lifting)
		lifting.visible=false
		build_lift()
	for i in 3:
		var light=OmniLight3D.new()
		town.add_child(light)
		light.light_specular=.423
		light.shadow_enabled=i==0
		light.shadow_bias=.024
		light.shadow_normal_bias=.363
		light.light_size=.55 if i else 1.
		light.omni_attenuation=1.13
		light.visible=false
		studio.append(light)

func fill(index,place,html,power,range_m):
	var l=studio[index]
	l.position=place
	l.light_color=Color(html)
	l.light_energy=power
	l.omni_range=range_m
	l.visible=true

func mist(parent:Node3D,width:float,height:float,n:int,html:String):
	var spray=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	var mesh=SphereMesh.new()
	mesh.radius=width
	mesh.height=height
	mesh.radial_segments=6
	mesh.rings=4
	var paint=StandardMaterial3D.new()
	paint.albedo_color=Color(html)
	paint.emission_enabled=true
	paint.emission=Color("6d8598")
	paint.emission_energy_multiplier=.062
	paint.metallic=.46
	paint.roughness=.186
	paint.metallic_specular=.476
	mesh.material=paint
	mm.mesh=mesh
	mm.instance_count=n
	spray.multimesh=mm
	spray.custom_aabb=AABB(Vector3(-.4,0.,-.72),Vector3(1.,1.12,1.))
	spray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(spray)
	return spray

func splash_frame(t:float):
	stream.material_override.set_shader_parameter("seconds",t)
	# Ballistic water at the hand-pump. A 46 cm drop takes 0.31 seconds.
	for i in flow.multimesh.instance_count:
		var u=fposmod(i*.17214+t/.31,1.)
		var time=u*.31
		var speed=.48+.33*cos(TAU*(t-time-.835)/1.5)
		var x=.0114*sin(i*21.74)+.0065*sin(time*26.+i*.127)
		var z=.0157*cos(i*17.61)-time*.072
		var y=.778-4.91*time*time
		var dim=maxf(.14,speed+.21*sin(i*.447))
		var p=Vector3(x,y,-.274+z)
		var rot=Basis(Vector3.FORWARD,.095*cos(i*77.+time)).scaled(Vector3(.76+dim,1.+.74*u,.76+dim))
		flow.multimesh.set_instance_transform(i,Transform3D(rot,p))
	for j in splash.multimesh.instance_count:
		var u=fposmod(t/.284+j*.2496,1.)
		var age=.284*u
		var h=.318+age*1.381-age*age*4.91
		var strength=.54+.44*cos(TAU*(t-age-1.145)/1.5)
		var q=Vector3(cos(j*7.47)*age*.36,h,-.3+sin(j*7.47)*age*.42)
		splash.multimesh.set_instance_transform(j,Transform3D(Basis(Vector3.RIGHT,j*.38).scaled(Vector3.ONE*strength),q))

func build_lift():
	var k=F.new(470)
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			k.beam(Vector3(x*2.64,4.03,z*.944),Vector3(x*1.7,5.47,z*.613),.047,F.IRON)
			k.beam(Vector3(x*1.7,5.44,z*.613),Vector3(x*.73,6.94,.0),.047,F.BLACK)
			k.drum(x*2.64,3.96,z*.944,.081,.253,F.BRASS,10)
			k.tube(Vector3(x*.73,7.,.0),Vector3(x*.73,24.,.0),.029,F.INK,8)
			k.tube(Vector3(x*.73,7.,.0),Vector3(x*.73,19.,.24),.036,F.CAST,8)
	k.block(.0,5.51,.0,4.05,.206,1.587,F.RUST)
	for j in 19:k.block((j-9)*.196,5.51,.795,.066,.199,.016,F.INK,Vector3(.0,.0,.357))
	k.block(.0,6.951,.0,2.425,.263,.33,F.CAST)
	var m=MeshInstance3D.new()
	m.mesh=k.finish()
	m.material_override=town.mat.city
	lifting.add_child(m)

func machinery():
	var f=F.new(395)
	var r=Rail.new(f)
	r.chassis(false,false)
	r.chassis(false,true)
	for j in 14:
		f.block((j-6.5)*.872,1.533,.0,.848,.082,2.906,f.tint(F.WOOD))
	for j in range(-4,5):f.block(j*1.39,1.576,.0,.161,.15,3.02,F.IRON)
	var dark=Color(.154,.227,.239,.90)
	f.block(.0,1.755,.0,8.56,.221,2.32,F.IRON)
	for z in [-1.,1.]:
		f.block(.0,1.827,z*1.059,8.55,.219,.226,F.CAST)
		for j in 21:
			var x=(j-10)*.392
			f.drum(x,1.976,z*1.013,.048,.105,F.STEEL,7)
	f.tube(Vector3(-3.62,2.985,.0),Vector3(2.907,2.985,.0),1.108,dark,42)
	for i in 54:
		var x=-3.365+i*.10
		f.tube(Vector3(x,2.985,.0),Vector3(x+.035,2.985,.0),1.173,F.CAST if i%10==0 else dark,46)
	for x in [-3.58,-2.612,1.484,2.016,2.95]:
		f.tube(Vector3(x-.114,2.985,.0),Vector3(x+.111,2.985,.0),1.236,F.TEAL if x<2.7 else F.IRON,52)
		for j in 28:
			var v=Vector3(.0,2.985+1.17*sin(TAU*j/28.),1.17*cos(TAU*j/28.))
			f.tube(v+Vector3(x+.105,.0,.0),v+Vector3(x+.166,.0,.0),.039,F.STEEL,6)
	f.tube(Vector3(2.89,2.985,.0),Vector3(3.4,2.985,.0),1.089,F.TEAL,43,.811)
	f.tube(Vector3(3.37,2.985,.0),Vector3(3.66,2.985,.0),.29,F.BRASS,32)
	f.tube(Vector3(3.57,2.985,.0),Vector3(4.2,2.985,.0),.177,F.STEEL,24)
	for i in 18:
		var a=TAU*i/18.
		f.beam(Vector3(3.453,2.985+.312*sin(a),.312*cos(a)),Vector3(3.387,2.985+.756*sin(a),.756*cos(a)),.038,F.BLACK)
	f.block(-.14,3.,1.217,2.696,1.014,.057,F.IRON)
	f.block(-.14,3.,1.254,2.528,.829,.036,F.BRASS)
	for j in [-1,1]:
		for i in [-1,1]:f.tube(Vector3(-.14+j*1.144,3.+i*.311,1.273),Vector3(-.14+j*1.144,3.+i*.311,1.317),.032,F.IRON,7)
	for x in [-3.846,-1.748,1.499,3.174]:
		for z in [-1.,1.]:
			f.beam(Vector3(x,1.71,z*1.43),Vector3(x,3.021,z*1.184),.084,F.RUST)
			f.beam(Vector3(x,3.021,z*1.184),Vector3(x,4.103,z*.644),.082,F.RUST)
		f.block(x,4.106,.0,.084,.084,1.34,F.RUST)
	f.block(-2.804,2.597,1.052,.877,1.25,.54,F.TEAL)
	for i in 6:f.block(-2.804,2.796-i*.083,1.327,.67,.034,.042,F.IRON)
	f.block(2.38,3.996,.0,.837,.507,.46,F.BRASS)
	for j in 3:
		f.drum(2.38+.264*(j-1),4.448,.0,.077,.493,F.IRON,9)
		for k in 4:f.drum(2.38+.264*(j-1),4.327+.075*k,.0,.113,.034,F.CREAM,11)
	# Select the first flatbed so it passes the camera at the same speed as the engine.
	var car=town.cars[0]
	car.mesh=f.finish()
	car.get_node("Joinery").hide()
	var tag=Label3D.new()
	tag.font=town.sign_font
	tag.text="回风电厂\n发电机  03"
	tag.font_size=54
	tag.pixel_size=.00498
	tag.outline_size=0
	tag.modulate=Color("1b242b")
	tag.position=Vector3(-.136,3.01,1.279)
	tag.no_depth_test=false
	tag.shaded=true
	car.add_child(tag)
	return tag
func weather(time_of_day:float,cover:float,gust:float,on:=true,travel:=false):
	var state={"grid":on,"night":time_of_day,"station":on,"pump":on,"mill":on,"snow":cover,"wind":.74,"storm":gust,"migrate":travel,"waiting":17 if travel else 0,"people":1.,"heat":.92 if on else .29,"coal":.68}
	town.weather(state,true)
	town.env.tonemap_exposure=1.09
	town.env.adjustment_contrast=1.098
	town.env.ssao_enabled=true

func pose(eye:Vector3,aim:Vector3,fov:float,key:String):
	Optic.set_camera(town.cam,eye,aim,fov)
	town.snow_pack.position=eye+eye.direction_to(aim)*22.
	town.street_lighting(key,aim,eye.distance_to(aim),fov)

func train(at:float):
	town.train.position.x=at
	town.wheels(town.loco,at+152.)
	for car in town.cars:town.wheels(car,at+152.)
	return town.cars[0].global_position

func scene(n:int):
	if marker==n:return
	print("RAIL SHOT ",n)
	marker=n
	for lamp in studio:lamp.visible=false
	town.close_focus(n in [0,2,6,7])
	if lifting:lifting.visible=n==2
	if n==0:
		town.set_train("passenger",true,true)
		town.rooms.select(town,"saloon")
		weather(.56,.388,.149,true,true)
		town.rooms.advance(town,.0)
		town.rooms.cast.elapsed=.125
	elif n==1:
		town.rooms.select(town,"north")
		if town.train_kind!="passenger":town.set_train("passenger",true,true)
		weather(.74,.851,.327,true,true)
	elif n==2:
		town.set_train("cargo",true,true)
		town.rooms.compartment.hide()
		crates=machinery()
		weather(.362,.774,.474,true)
		fill(0,Vector3(-39.,8.,-47.),"ffd1a1",6.84,15.)
		fill(1,Vector3(-44.,4.7,-56.),"dfeeff",3.5,8.)
		fill(2,Vector3(-34.5,7.,-59.),"ffe3b3",3.4,9.6)
	elif n==3:
		town.set_train("",false)
		weather(.851,.854,.275,true)
	elif n==4:
		town.set_train("",false)
		weather(.977,.854,.275,false)
		town.env.tonemap_exposure=.89
	elif n==5:
		weather(.342,.235,.128,false)
		town.env.tonemap_exposure=1.233
		town.env.fog_density=.000908
		town.lit_sign.modulate=Color("a3aeb1")
	elif n==6:
		town.set_train("",false)
		weather(.472,.254,.267,false)
		fill(0,Vector3(10.34,3.886,-46.72),"ffd092",1.29,5.6)
		fill(1,Vector3(7.89,2.82,-43.67),"badaff",1.1,4.8)
	elif n==7:
		town.env.tonemap_exposure=1.28
		town.env.ssao_enabled=true
		town.env.ssao_power=1.19
		fill(0,Vector3(36.3,3.41,-5.38),"ffd8ab",2.86,6.6)
		fill(1,Vector3(33.357,2.493,-.79),"98c0db",1.24,5.67)
		fill(2,Vector3(32.39,1.974,-5.99),"ffe2bb",.873,4.3)

func frame(t:float):
	var delta=clampf(t-before,.0,.067)
	before=t
	var u=.0
	town.street_mode=true
	town.advance(delta,delta)
	if pump:
		scene(7)
		town.street_mode=false
		# The shot follows one real work crew. Run the same action and arm
		# constraints with the lever stop aligned to the sound of each stroke.
		var cycle=1.491+TAU*(t-.8)/1.5+4.*TAU
		var pulse=master.body.pulse
		var moment=(cycle-pulse)/(3.4+.206*sin(pulse))
		town.people.clock=moment/master.rhythm
		var lift=smoothstep(4.73,5.71,t)
		master.body.gaze=.446*lift
		master.body.elevation=.368*lift
		splash_frame(t)
		var machine:Node3D=master.body.work_anchor
		var source=machine.global_position
		if t<2.372:
			u=t/2.372
			var off=Vector3(.745+.107*u,.478+.219*u,-1.144-.123*u)
			var point=Vector3(.0,.563+.041*u,-.254)
			pose(source+off,source+point,35.92-2.37*u,"spout")
			town.optical.dof_blur_far_distance=1.57
			town.optical.dof_blur_far_transition=.8
		else:
			u=(t-2.372)/(6.-2.372)
			var eye=source+Vector3(-1.14-.262*u,1.344+.356*u,-1.437-.439*u)
			var look=source+Vector3(-.337,1.33+.02*u,.671)
			pose(eye,look,28.4+u*5.1,"pump")
	else:
		if t<4.23:
			scene(0)
			u=t/4.23
			var base=train(18.+.71*u+1.26*u*u)
			var eye=base+Vector3(-1.021+.37*u,3.151+.059*u,2.121+.474*u)
			var aim=base+Vector3(-.614,3.064,.976)
			pose(eye,aim,31.92-.39*u,"saloon")
			town.rooms.cast.elapsed=.17+t
			town.rooms.advance(town,.0)
		elif t<8.:
			scene(1)
			u=(t-4.23)/3.77
			train(22.+23.47*u+29.*u*u)
			pose(Vector3(78.25-10.*u,16.23-u*4.9,-30.47),Vector3(39.58+u*14.,4.3,-53.75),36.3+.92*u,"bridge")
		elif t<12.68:
			scene(2)
			u=(t-8.)/4.68
			train(-25.55+1.53*smoothstep(.81,1.,u))
			lifting.position=Vector3(-40.+3.57*smoothstep(.51,1.,u),3.834*smoothstep(.16,.93,u),-54.)
			var eye=Vector3(-35.71+u*1.91,5.192-.91*u,-45.52-1.16*u)
			pose(eye,Vector3(-40.18+.693*u,3.66,-54.),35.57+u*3.28,"flatbed")
		elif t<16.5:
			scene(3 if t<14.5 else 4)
			town.extras.hand0.rotation.z=-TAU*12./60.
			town.extras.hand1.rotation.z=-TAU*252./720.
			if t>=14.5:town.lit_sign.modulate=Color("455059")
			u=(t-12.68)/3.82
			pose(Vector3(28.42-8.0*u,19.77-1.54*u,-14.85+u*4.08),Vector3(-2.09,4.82,-53.21),34.8+u*1.42,"lights")
		elif t<21.1:
			scene(5)
			u=(t-16.5)/4.6
			pose(Vector3(113.1-u*17.7,97.5-14.*u,127.8-u*19.),Vector3(-14.,4.36,-14.74),43.71+u,"dawn")
		else:
			scene(6)
			u=(t-21.1)/3.9
			pose(Vector3(10.85-.62*u,1.488+.218*u,-42.31+1.009*u),Vector3(9.65-.51*u,1.395+.37*u,-44.86),29.06+u*4.15,"suitcases")
			town.optical.dof_blur_far_distance=3.57
			town.optical.dof_blur_far_transition=2.99
	town.people._update_units(delta,delta,false)
	town.people.step=0.
	if pump:
		master.body.work_anchor.get_child(1).visible=false

func release():
	town.clear_workplaces()
