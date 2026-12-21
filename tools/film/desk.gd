extends Node3D
## Ten art units to a metre in these macro shots.
const F=preload("res://world/forge.gd")
const Optic=preload("res://tools/film/optic.gd")
const Press=preload("res://tools/film/stationery.gd")
const OXBLOOD=Color(.317,.092,.061,.50)
const SLATE=Color(.129,.207,.228,.50)
const NICKEL=Color(.79,.802,.761,.9)
const BRONZE=Color(.692,.466,.197,.90)
const GOLD=Color(.82,.59,.284,.90)
const LEAF=Color(.855,.767,.59,.5)
const DESK=Color(.46,.302,.199,.77)
const DARK=Color(.102,.108,.129,.89)
const PEN=Color(.057,.066,.072,.91)
const BOUND=Color(.304,.09,.052,.5)
var cam=Camera3D.new()
var optics=CameraAttributesPractical.new()
var lamp:OmniLight3D
var metal:ShaderMaterial
var pulp:ImageTexture
var forms={}
var document:MeshInstance3D
var seconds_hand
var strike
var swing
var plunger
var ticket_sheet
var vellum:ShaderMaterial
var flecks:MultiMeshInstance3D
var particles=[]
var rng=RandomNumberGenerator.new()
var entry:bool=false

func batch(kit,at:=Vector3.ZERO,root:Node3D=null):
	var o=MeshInstance3D.new()
	o.mesh=kit.finish()
	o.material_override=metal
	o.position=at
	(root if root!=null else self).add_child(o)
	return o

func stamp(pattern:String,size:Vector2i):
	if not forms.has(pattern):
		var viewport=SubViewport.new()
		viewport.disable_3d=true
		viewport.transparent_bg=false
		viewport.size=size
		viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
		viewport.msaa_2d=Viewport.MSAA_2X
		add_child(viewport)
		var lines=Press.new()
		lines.form=pattern
		lines.size=Vector2(size)
		viewport.add_child(lines)
		forms[pattern]=viewport
	return forms[pattern].get_texture()

func print_sheet(name_id:String,at:Vector3,root:Node3D,index:int):
	var mesh=PlaneMesh.new()
	var original=Vector2i(1660,2330)
	mesh.size=Vector2(1.83,2.568)
	if name_id=="ticket":
		mesh.size=Vector2(1.51,.671)
		original=Vector2i(1800,800)
	elif name_id=="dial":
		mesh.size=Vector2(.79,.79)
		original=Vector2i(1900,1900)
	if index>=1:
		mesh.subdivide_depth=29
		mesh.subdivide_width=76
	var tex=stamp(name_id,original)
	var back=stamp("last",original) if index==1 else tex
	var paper=MeshInstance3D.new()
	paper.mesh=mesh
	paper.position=at
	paper.material_override=Optic.shader("paper",{"leaf":index,"pigment":tex,"backing":back,"fibres":pulp})
	paper.custom_aabb=AABB(Vector3(-4.,-.12,-2.),Vector3(8.,2.4,4.))
	root.add_child(paper)
	return paper

func prepare():
	rng.seed=73643
	entry=get_meta("shot")=="ticket"
	pulp=Optic.grain()
	metal=Optic.shader("brass",{"grit":pulp})
	cam.near=.014
	cam.far=37.
	add_child(cam)
	cam.make_current()
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("283039")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("9ab7d4")
	env.ambient_light_energy=.237
	env.reflected_light_source=Environment.REFLECTION_SOURCE_BG
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=1.068
	env.glow_enabled=true
	env.glow_bloom=.006
	env.glow_intensity=.36
	env.glow_hdr_threshold=1.16
	env.ssao_enabled=true
	env.ssao_radius=.242
	env.ssao_intensity=1.838
	env.ssao_detail=.67
	env.ssao_power=1.2
	env.ssao_light_affect=.57
	env.ssil_enabled=true
	env.ssil_intensity=1.46
	env.ssil_radius=.347
	env.ssr_enabled=true
	env.ssr_max_steps=72
	var w=WorldEnvironment.new()
	w.environment=env
	add_child(w)
	cam.attributes=optics
	optics.dof_blur_near_enabled=true
	optics.dof_blur_far_enabled=true
	optics.dof_blur_amount=.059
	var light=DirectionalLight3D.new()
	add_child(light)
	light.light_color=Color("a6cdf7")
	light.light_energy=.682 if entry else .41
	light.shadow_enabled=true
	light.directional_shadow_max_distance=8.6
	light.shadow_blur=1.6
	light.shadow_normal_bias=.71
	light.shadow_bias=.014
	light.look_at(Vector3(-.79,-.83,1.),Vector3.UP)
	lamp=light_source(Vector3(-2.394,1.293,-1.746),3.9 if entry else 4.64,"ffbb70",.235,9.,true)
	var skylight=light_source(Vector3(2.6,2.67,-4.17),6.8,"b4d9ff",.49,10.)
	skylight.light_specular=.37
	lamp.light_specular=.47
	light_source(Vector3(.819,2.419,2.039),.697,"e2b587",.648,4.48)
	light_source(Vector3(-1.31,.69,1.61),1.1,"c7dde9",.113,3.93)
	table()
	lantern()
	if entry:machine()
	else:
		book()
		pocket()
	particles_setup()

func light_source(location,energy,html,diameter,dist,shadow=false):
	var p=OmniLight3D.new()
	add_child(p)
	p.position=location
	p.omni_range=dist
	p.omni_attenuation=1.33
	p.light_color=Color(html)
	p.light_energy=energy
	p.light_size=diameter
	p.shadow_enabled=shadow
	p.shadow_bias=.012
	p.shadow_normal_bias=.284
	p.shadow_blur=1.223
	return p

func table():
	var k=F.new(8)
	for i in range(-5,6):
		k.block(.0,-.123,i*.989,14.,.245,.982,k.tint(DESK,.82,1.12))
		for x in [-3.63,3.6]:
			for z in [-.33,.33]:
				k.drum(x,-.002,i*.989+z,.053,.006,F.INK,13)
				k.block(x,.002,i*.989+z,.071,.005,.01,F.IRON)
	k.block(.0,.059,-4.28,13.,.246,.31,F.WOOD)
	for i in 2:
		var across=i==0
		for j in range(-3,4):
			k.block(2.42*j if across else .0,.12 if across else 1.84*j,-4.44,.135 if across else 13.,8.25 if across else .096,.1,F.WOOD)
	# Ink bottle beside the nib. The stopper is unfinished from the previous evening.
	k.push(Vector3(2.09,.0,-1.46),.28)
	k.block(.0,.173,.0,.468,.339,.44,F.GLASS)
	k.drum(.0,.381,.0,.204,.116,F.GLASS,20,.119)
	k.drum(.0,.478,.0,.119,.145,F.IRON,18)
	k.drum(.0,.546,.0,.139,.031,BRONZE,32)
	k.drum(.0,.566,.0,.095,.01,PEN,28)
	k.block(.0,.146,.221,.36,.182,.008,LEAF)
	for i in 4:k.block(-.016,.187-i*.028,.226,.26-rng.randf()*.13,.012,.001,F.INK)
	k.pop()
	k.push(Vector3(2.304,.091,.36),-.247)
	k.tube(Vector3(.0,.0,-.669),Vector3(.0,.0,.46),.063,PEN,19,.054)
	k.tube(Vector3(.0,.0,.46),Vector3(.0,.0,.63),.054,BRONZE,24,.009)
	k.tube(Vector3(.0,.0,.612),Vector3(.0,.0,.651),.006,PEN,7)
	k.tube(Vector3(.0,.0,-.741),Vector3(.0,.0,-.213),.067,F.INK,23)
	for d in [-.724,-.676,-.337,-.277,-.228,.391,.444]:
		k.tube(Vector3(.0,.0,d),Vector3(.0,.0,d+.014),.069,BRONZE,23)
	k.block(.048,.057,-.458,.028,.019,.359,GOLD)
	k.pop()
	# Keys, blue carbon copies and a small clip.
	k.push(Vector3(-2.51,.0,1.31),.367)
	for i in 11:k.block(.0,.00435*i,.0,1.48,.004,.92,k.tint(LEAF,.7,1.12),Vector3(0.,rng.randf_range(-.07,.07),.0))
	k.block(.0,.048,.0,1.461,.006,.91,SLATE)
	k.block(-.45,.087,-.388,.262,.075,.163,F.IRON)
	for j in [-1.,1.]:k.beam(Vector3(j*.111-.45,.114,-.411),Vector3(j*.053-.45,.067,-.168),.015,NICKEL)
	k.beam(Vector3(-.503,.067,-.168),Vector3(-.397,.067,-.168),.014,NICKEL)
	k.pop()
	k.push(Vector3(-2.476,.072,1.443),-.519)
	k.ring(Vector3.ZERO,.139,.0,.031,GOLD,36)
	k.ring(Vector3.ZERO,.101,.0,.019,BRONZE,30)
	k.tube(Vector3(.141,.0,.0),Vector3(.731,.0,.0),.031,BRONZE,16)
	for x in [.198,.246,.596,.683]:k.tube(Vector3(x,.0,.0),Vector3(x+.017,.0,.0),.046,GOLD,16)
	k.block(.652,.0,.047,.129,.051,.082,BRONZE)
	k.block(.694,.0,.093,.044,.049,.082,GOLD)
	k.block(.61,.0,.078,.037,.049,.078,GOLD)
	k.pop()
	batch(k)

func lantern():
	var k=F.new(17)
	k.drum(0.,.025,0.,.476,.051,F.IRON,40)
	k.drum(.0,.197,.0,.45,.31,F.IRON,32,.317)
	for j in 3:k.drum(.0,.348+.044*j,.0,.353-j*.018,.037,BRONZE if j==0 else F.INK,32)
	k.drum(.0,.691,.0,.225,.58,F.LAMP,42,.19)
	k.drum(.0,1.0,.0,.326,.106,F.INK,27,.278)
	k.drum(.0,1.127,.0,.301,.156,BRONZE,27,.143)
	k.drum(.0,1.235,.0,.137,.142,F.IRON,18)
	k.drum(.0,1.306,.0,.169,.026,F.INK,22)
	for i in 8:
		var f=i*PI/4.
		var v=Vector3(cos(f),0.,sin(f))
		k.beam(v*.292+Vector3.UP*.427,v*.241+Vector3.UP*.963,.014,F.INK)
	k.ring(Vector3.ZERO,.282,.622,.017,F.IRON,30)
	k.ring(Vector3.ZERO,.271,.907,.013,F.IRON,30)
	for d in [-1.,1.]:
		k.beam(Vector3(.299*d,.249,.0),Vector3(.46*d,.464,.0),.048,F.CAST)
		k.beam(Vector3(.46*d,.464,.0),Vector3(.46*d,1.05,.0),.048,F.CAST)
		k.beam(Vector3(.46*d,1.05,.0),Vector3(.15*d,1.219,.0),.048,F.CAST)
	var l=batch(k,Vector3(-2.57,.0,-1.878))
	l.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func particles_setup():
	flecks=MultiMeshInstance3D.new()
	var group=MultiMesh.new()
	group.transform_format=MultiMesh.TRANSFORM_3D
	var mesh=SphereMesh.new()
	mesh.radius=.0024
	mesh.height=.0071
	mesh.rings=3
	mesh.radial_segments=4
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("d8a573")
	mesh.material=mat
	group.mesh=mesh
	group.instance_count=276
	for i in group.instance_count:
		particles.append(Vector3(rng.randf_range(-4.,4.),rng.randf_range(.32,3.47),rng.randf_range(-4.,2.51)))
	flecks.multimesh=group
	flecks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flecks)
func book():
	var k=F.new(102)
	k.block(.0,.086,.0,.18,.162,2.771,OXBLOOD)
	for ix in [-1,1]:
		k.block(ix*.958,.024,.0,1.934,.045,2.735,OXBLOOD)
		k.block(ix*.945,.118,.0,1.832,.138,2.568,LEAF)
		for j in 38:
			var dx=rng.randf_range(-.009,.008)
			k.block(ix*(.941+dx),.052+j*.00383,rng.randf_range(-.004,.005),1.844,.00381,2.566,k.tint(LEAF,.79,1.04))
		for side in [-1.,1.]:
			k.block(ix*1.85,.044,1.336*side,.154,.037,.047,BRONZE)
			k.block(ix*1.892,.044,1.282*side,.046,.035,.089,BRONZE)
			k.drum(ix*1.86,.067,1.341*side,.019,.01,F.STEEL,12)
	k.block(.167,.076,1.307,.092,.008,.518,F.RED)
	batch(k)
	print_sheet("penultimate",Vector3(-.925,.212,.0),self,3)
	print_sheet("note",Vector3(.925,.212,.0),self,2)
	document=print_sheet("residents",Vector3(.925,.254,.0),self,1)
	vellum=document.material_override

func pocket():
	var watch=Node3D.new()
	add_child(watch)
	watch.position=Vector3(-2.553,.0,-.095)
	watch.rotation.y=.233
	var k=F.new(4)
	k.drum(.0,.069,.0,.463,.103,BRONZE,82,.455)
	k.drum(.0,.119,.0,.447,.027,F.IRON,76)
	for j in 7:
		k.ring(Vector3.ZERO,.392+j*.01,.138+.009*sin(j*PI/7.),.0122,[BRONZE,GOLD,BRONZE,F.IRON,NICKEL,GOLD,BRONZE][j],91)
	for j in 120:
		var a=TAU*j/120.
		var p=Vector3(cos(a),0,sin(a))
		k.beam(p*.427+Vector3(0,.141,0),p*.452+Vector3(0,.144,0),.0061,BRONZE)
	k.drum(.0,.146,.0,.026,.021,F.IRON,31)
	k.drum(.0,.162,.0,.016,.018,BRONZE,24,.009)
	for j in 2:
		var f=TAU*(.35 if j==0 else .2)
		var d=Vector3(sin(f),0,-cos(f))
		var a=Vector3(.0,.155+j*.008,.0)
		var radius=.214 if j==0 else .319
		k.beam(a-d*.065,a+d*radius,.012-j*.006,PEN)
		k.beam(a-d*.039,a+d*(radius-.073),.023-j*.011,DARK,.004)
		k.drum((d*radius*.77).x,a.y,(d*radius*.77).z,.023-j*.009,.008,PEN,14)
		k.drum((d*radius*.77).x,a.y+.004,(d*radius*.77).z,.011-j*.005,.003,GOLD,14)
	k.tube(Vector3(.0,.07,-.444),Vector3(.0,.07,-.563),.031,F.CAST,16)
	for i in 8:
		var z=-.493-.0097*i
		k.tube(Vector3(.0,.07,z),Vector3(.0,.07,z-.0071),.046+.012*sin(PI*i/8.),GOLD,24)
	k.ring(Vector3(.0,.064,-.599),.119,.0,.021,BRONZE,44)
	for i in 53:
		var p0=Vector3(-.024-.68*sin(i*.069),.03+maxf(0.,.031-i*.004),-.652-.03*i+.16*cos(i*.227))
		var p1=Vector3(-.024-.68*sin((i+1)*.069),.03,-.652-.03*(i+1)+.16*cos((i+1)*.227))
		var dx=p0.direction_to(p1)
		var cross=Vector3.UP if i%2==0 else Vector3.UP.cross(dx).normalized()
		for j in 12:
			var u=j*TAU/12.
			var v=(j+1)*TAU/12.
			k.beam(p0+dx*.049*cos(u)+cross*.024*sin(u),p0+dx*.049*cos(v)+cross*.024*sin(v),.011,GOLD)
	batch(k,Vector3.ZERO,watch)
	print_sheet("dial",Vector3(0,.137,0),watch,-1)

func machine():
	var k=F.new(14)
	k.block(.0,.059,-.158,2.082,.102,1.327,DARK)
	k.block(.0,.117,-.158,2.016,.054,1.271,F.IRON)
	k.block(.0,.148,-.158,1.961,.028,1.212,BRONZE)
	k.block(.0,.163,.0,1.902,.008,.821,SLATE)
	k.block(.0,.177,-.367,1.928,.042,.061,BRONZE)
	for side in [-1.,1.]:
		k.block(side*.875,.162,-.576,.126,.041,.419,F.IRON)
		k.drum(side*.889,.183,.36,.038,.043,BRONZE,12)
		k.block(side*.889,.204,.36,.009,.003,.061,DARK)
		for i in 40:k.block(side*(i*.021+.04),.163,.438,.003,.003,.036 if i%5 else .059,DARK)
	k.drum(.39,.168,.016,.074,.006,PEN,40)
	k.drum(.39,.47,-.605,.144,.698,F.INK,24)
	k.drum(.39,.212,-.605,.223,.137,DARK,24,.194)
	for y in [.292,.563,.798]:k.drum(.39,y,-.605,.16,.024,BRONZE,28)
	for side in [-1.,1.]:
		var x=.39+side*.117
		k.beam(Vector3(x,.55,-.58),Vector3(x,.72,-.281),.048,NICKEL)
		k.beam(Vector3(x,.752,-.517),Vector3(x,.698,-.069),.072,DARK)
	k.block(.39,.702,-.264,.318,.184,.539,F.IRON)
	k.drum(.39,.66,.016,.141,.287,BRONZE,31)
	k.drum(.39,.67,.016,.145,.169,DARK,32)
	k.drum(.39,.571,.016,.164,.045,GOLD,32)
	k.drum(.39,.803,.016,.175,.035,F.STEEL,32)
	for i in 14:
		var a=TAU*i/14.
		k.drum(.39+.149*cos(a),.829,.016+.149*sin(a),.012,.019,DARK,7)
	k.tube(Vector3(.196,.86,-.591),Vector3(.592,.86,-.591),.072,BRONZE,32)
	k.tube(Vector3(.19,.86,-.591),Vector3(.591,.86,-.591),.038,PEN,32)
	for i in range(4):
		k.block(-.61,.032+i*.054,-1.577,1.424,.053,.819,k.tint(LEAF),Vector3(.0,.06*i,.0))
	for side in [-1,1]:
		for i in 7:
			var x=1.18+.47*rng.randf()
			var z=.24-.81*rng.randf()
			k.drum(side*x,.007,z,.033,.011,k.tint(LEAF),13)
	batch(k)
	ticket_sheet=print_sheet("ticket",Vector3(-.16,.174,.0),self,0)
	vellum=ticket_sheet.material_override
	var tool=F.new(15)
	tool.drum(.0,.322,.0,.059,.636,NICKEL,25)
	tool.drum(.0,.029,.0,.038,.062,F.IRON,34)
	tool.drum(.0,.089,.0,.074,.081,F.CAST,30)
	tool.drum(.0,.137,.0,.089,.027,BRONZE,28)
	for j in 7:
		tool.drum(.0,.165+j*.027,.0,.082,.009,F.IRON,23)
	tool.drum(.0,.814,.0,.061,.568,F.STEEL,24)
	tool.drum(.0,.773,.0,.086,.048,F.IRON,24)
	plunger=batch(tool)
	var lid=F.new(16)
	lid.beam(Vector3(.0,.0,.0),Vector3(.0,.0,.734),.078,F.IRON)
	lid.beam(Vector3(.0,.0,.624),Vector3(.0,.219,1.073),.069,NICKEL)
	lid.tube(Vector3(-.174,.215,1.089),Vector3(.174,.215,1.089),.066,DESK,24)
	for d in [-1.,1.]:
		lid.tube(Vector3(.155*d,.215,1.089),Vector3(.174*d,.215,1.089),.073,BRONZE,26)
	swing=batch(lid,Vector3(.39,.86,-.591))
	var scrap=F.new(22)
	scrap.drum(.0,.0,.0,.037,.0036,LEAF,27)
	strike=batch(scrap)

func lens(eye:Vector3,target:Vector3,fov:float,roll:float,range0:float,range1:float):
	Optic.set_camera(cam,eye,target,fov,roll)
	var focal=eye.distance_to(target)
	optics.dof_blur_near_distance=maxf(.03,focal-range0)
	optics.dof_blur_far_distance=focal+range0
	optics.dof_blur_near_transition=range1
	optics.dof_blur_far_transition=range1*1.5

func frame(t:float):
	var flicker=1.+.049*sin(3.32*t)+.032*sin(9.137*t+.02)+.013*sin(t*18.)
	lamp.light_energy=flicker*(3.9 if entry else 4.64)
	metal.set_shader_parameter("flame",flicker)
	for i in particles.size():
		var p=particles[i]+Vector3(.021*t,.16*sin(t*.841+i*.67),.03*t)
		flecks.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.BACK,t*.4+1.38*i),p))
	if entry:
		var u=t/7.5
		var fall=smoothstep(3.276,3.519,t)-smoothstep(3.753,4.009,t)
		var hit=.009*exp(-abs(t-3.531)*24.)*sin((t-3.5)*77.)
		var rise=4.935
		var leave=smoothstep(rise,7.08,t)
		ticket_sheet.position.x=-.16-.764*leave
		ticket_sheet.position.z=.017*leave
		ticket_sheet.rotation.y=-.192*leave
		vellum.set_shader_parameter("cut_ticket",t>=3.504)
		plunger.position=Vector3(.39,.174+.171*(1.-fall)+hit,.016)
		swing.rotation.x=-.048-.285*(1.-fall)
		strike.visible=t>3.82
		var dart=clampf((t-3.82)/.59,.0,1.)
		strike.position=Vector3(.392+.481*dart,.18+.247*4.*dart*(1.-dart),.015+.31*dart)
		strike.rotation=Vector3(TAU*dart,PI*dart,.0)
		if t<2.9:
			lens(Vector3(-.664+u*.74,1.86,.887-.314*u),Vector3(-.172+.21*u,.19,.026),32.-3.3*u,-.169,.188,.817)
		else:
			var local=(t-2.9)/4.6
			lens(Vector3(.072+.31*local,.569+.31*local,1.29+.32*local),Vector3(.369-.29*leave,.224,.0),25.7+12.*leave,.033-.052*local,.069,.48)
	else:
		var turn=smoothstep(9.31,10.79,t)
		vellum.set_shader_parameter("turn",turn)
		if t<7.:
			var u=t/7.
			lens(Vector3(-2.84+u*.467,1.267+.336*u,1.063-.706*u),Vector3(-2.497,.135,-.11),36.17-2.28*u,-.112+.123*u,.123,.49)
		elif t<15.:
			var u=(t-7.)/8.
			lens(Vector3(-.432+u*1.51,4.61-.451*u,2.369-.61*u),Vector3(.03+.39*u,.215,.023),42.76-u*6.94,-.096+.046*u,.421,2.74)
		else:
			var u=(t-15.)/7.
			lens(Vector3(.927-u*.136,3.193-.353*u,1.084-.195*u),Vector3(.893,.232,-.045+.091*u),25.8+.342*u,-.042+.029*u,.167,.61)
