extends SceneTree
## Fixed focal length, unscaled tiled floor. These are the same skeletons,
## lighting, costumes and poses for both sides of the figure comparison.
const FIG=preload("res://world/people/figure.gd")
const RIG=preload("res://world/people/uniform.res")
const CREW=preload("res://world/life.gd")
const Desk=preload("res://world/people/admission_cast.gd")
const Coach=preload("res://world/people/carriage_cast.gd")
const TABLEAUX={
	"platform":[0,1,2,8,3],"works":[6,12,4,9,10],"watch":[5,11,7,13],
	"window":[30,32,31],"travellers":[20,21,22],"workers":[23,24,25],
	"return":[26,27,28],"walk":[1,10,3,2],"family":[30,32,31],
}
var view=SubViewport.new()
var camera=Camera3D.new()
var cloth=ShaderMaterial.new()
var cast={}
var plinths=[]
var coach=Coach.new()
var desk=Desk.new()

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("draw_cast")

func lamp(where:Vector3,col:String,power:float,shadows=false):
	var light=DirectionalLight3D.new()
	view.add_child(light)
	light.position=where
	light.look_at(Vector3.ZERO)
	light.light_color=Color(col)
	light.light_energy=power
	light.light_angular_distance=3.
	light.shadow_enabled=shadows
	light.directional_shadow_max_distance=12.
	light.shadow_bias=.023
	light.shadow_normal_bias=.69
	light.shadow_opacity=.62

func box(pos:Vector3,dims:Vector3,col:String,r:=.0):
	var m=MeshInstance3D.new()
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(col)
	mat.roughness=.87
	var block=BoxMesh.new()
	block.size=dims
	block.material=mat
	m.mesh=block
	m.position=pos
	m.rotation.y=r
	view.add_child(m)
	return m

func stage():
	view.size=Vector2i(2432,1368)
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.msaa_3d=Viewport.MSAA_4X
	root.add_child(view)
	view.add_child(camera)
	camera.set_perspective(15.68,.02,30.)
	camera.position=Vector3(.0,.963,-8.)
	camera.look_at(Vector3(.0,.920,.0))
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("23313d")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ebf3ff")
	env.ambient_light_energy=.484
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=4.
	env.ssao_enabled=true
	env.ssao_intensity=2.5
	env.ssao_radius=.28
	env.ssao_power=1.17
	camera.environment=env
	lamp(Vector3(-.834,.99,-.889),"ffdfc8",1.646,true)
	lamp(Vector3(.761,.698,.774),"bbdbff",2.36)
	lamp(Vector3(.346,.09,-.54),"e0ebff",.389)
	box(Vector3(0,-.075,0),Vector3(12,.15,6),"333c41")
	box(Vector3(0,1.5,.976),Vector3(10,3,.1),"222e37")
	for i in 12:
		var y=i*.2
		box(Vector3(0,y,.914),Vector3(10,.002,.004),"39454b")
		box(Vector3(-2.12,y,.913),Vector3(.2,.006,.005),"9c845f")
		box(Vector3(2.12,y,.913),Vector3(.2,.006,.005),"9c845f")
	var noise=FastNoiseLite.new()
	noise.frequency=.069
	noise.seed=46389
	var im=noise.get_seamless_image(256,256,false,false,.21)
	im.convert(Image.FORMAT_RGB8)
	im.generate_mipmaps()
	cloth.shader=load("res://world/people/wool.gdshader")
	cloth.set_shader_parameter("grit",ImageTexture.create_from_image(im))

func populate():
	view.add_child(coach)
	coach.prepare({"material":cloth},camera)
	for row in coach.cast:cast[20+row.index]=row.body
	view.add_child(desk)
	desk.prepare({"material":cloth},camera)
	desk._set_detail(0)
	desk.elapsed=9.228
	desk._perform()
	desk.forms.visible=false
	desk.pass_card.visible=false
	for i in 3:cast[i+30]=desk.actors[i]
	for i in CREW.DUTY.size():
		var d=CREW.DUTY[i]
		var a=FIG.new()
		view.add_child(a)
		var alt=CREW.STAFF.get(d[1]+"/"+d[0],[d[0],Vector3.ONE])
		var c=alt[1]
		a.equip(i,d[0],RIG,cloth,d[6],1.16,Vector4(c.x,c.y,c.z,.45))
		a.idle_kind=d[7]
		a.portrait_id=alt[0]
		cast[i]=a
	for id in cast:
		var a=cast[id]
		if id<30:a.set_detail(0,load("res://world/people/"+a.costume+"_0.res"))
		a.hide()
	for i in 3:plinths.append(box(Vector3.ZERO,Vector3(.7,.453,.466),"354549"))

func draw_cast():
	var args=OS.get_cmdline_user_args()
	var tag=args[0] if not args.is_empty() else "v9"
	stage()
	populate()
	for scene in TABLEAUX:
		if args.size()>1 and not scene in args:continue
		for a in cast.values():a.hide()
		for p in plinths:p.hide()
		var crew=TABLEAUX[scene]
		var seated=crew[0]>=20 and crew[0]<30
		var focus=scene=="family"
		camera.position=Vector3(.0,.952,-5.81 if seated else (-6.075 if crew.size()==3 else -8.))
		camera.look_at(Vector3(.0,.694 if seated else (.9 if crew.size()==3 else .92),.0))
		camera.fov=15.7 if crew.size()!=3 or seated else 18.15
		for i in crew.size():
			var id=crew[i]
			var a=cast[id]
			a.show()
			var x=((crew.size()-1)*.5-i)*(.878 if seated else (.826 if crew.size()==3 else 3.721/crew.size()))
			if id<20:
				a.pose(.331*i,.89 if scene=="walk" else .0,1.229+2.*i,.22)
				a.position=Vector3(x,.0,.0)
			elif seated:
				coach.elapsed=2.387+i
				coach._animate(coach.cast[id-20])
				a.position=Vector3(x,Coach.SEAT_Y-Coach.FLOOR_Y-(.9-Coach.PELVIS_ABOVE_SEAT)*a.height,.144)
				plinths[i].position=Vector3(x,.225,.066)
				plinths[i].show()
			else:
				a.position=Vector3(x,.0,.0)
				if not focus:
					for j in [1,2,3,10,11,12,13,14,15]:a.set_bone_pose_rotation(j,Quaternion.IDENTITY)
					for j in [10,13]:
						a.set_bone_pose_position(j,a.get_bone_rest(j).origin)
						a._commit_arm(j,Quaternion.IDENTITY,Quaternion(Vector3.RIGHT,.137),Quaternion(Vector3.RIGHT,.137),Quaternion.IDENTITY)
				else:
					desk.actors[0].position=Desk.PLAYERS[0][2]
					desk.actors[1].position=Desk.PLAYERS[1][2]
					desk.actors[2].position=Desk.PLAYERS[2][2]
					for j in 3:desk.actors[j].rotation.y=Desk.PLAYERS[j][3]
					desk._perform()
					for j in 3:desk.actors[j].position=Vector3([.808,-.808,.0][j],.0,.0)
					desk.pass_card.visible=true
					desk.pass_card.transform=Transform3D(Basis(Vector3.UP,-.06),Vector3(-.808,0,0))*Transform3D(Basis(Vector3.UP,Desk.PLAYERS[1][3]),Desk.PLAYERS[1][2]).affine_inverse()*desk.pass_card.transform
			a.rotation.y=1.05 if scene=="walk" else ((i-1)*.171 if seated else .09*(i-crew.size()*.5+.5))
		if focus:
			for j in 3:desk.actors[j].rotation.y=[.31,-.06,-.28][j]
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var path="res://evidence/"+tag+"_measure_"+scene+".png"
		var frame=view.get_texture().get_image()
		assert(frame.save_png(path)==OK)
		print("COSTUME ",scene," ",path)
	quit()
