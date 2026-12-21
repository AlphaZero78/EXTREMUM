extends SceneTree
## Fixed camera, phase and wardrobe for sleeve, contact and twist inspection.
## --reference reads a local pre-fix snapshot if available, never packaged.
const DRESS=preload("res://world/people/wool.gdshader")
const UNIFORM=preload("res://world/people/uniform.res")
const DUTIES=preload("res://world/life.gd").DUTY
const PRIOR="res://.work/previous/arm-input7/"
const NOW="res://world/people/"
const TILE=Vector2i(480,540)
const BOARDS={
	"wave":[[0,9.515,-49,11],[0,10.044,-49,11],[0,10.371,-49,11],[0,11.571,-49,11],
			[0,1.733,0,10],[0,1.733,-66,14],[0,1.733,-112,3],[0,1.733,152,8]],
	"cabin":[[1,2.42,22,19],[1,2.42,-59,20],[1,2.42,80,9],[1,2.42,144,16],
			[2,4.42,-20,21],[3,3.34,30,27],[4,1.34,-25,17],[5,2.61,15,17]],
	"outdoor":[[10,2.4,-31,13],[11,2.7,4,5],[13,2.3,-46,8],[14,3.39,29,15],
			[16,4.16,61,12],[17,4.9,-29,18],[19,6.61,49,19],[20,1.91,-98,17]],
	"office":[[30,3.04,72,22],[30,5.68,32,21],[31,8.91,25,18],[31,10.50,83,10],
			[32,6.43,34,9],[32,8.367,94,19],[32,9.233,32,6],[32,10.62,-51,6]],
	"joints":[[0,1.733,-74,8],[1,2.38,17,23],[11,2.1,-61,14],[19,6.6,-34,9],
			[31,9.33,12,5],[31,10.50,-17,18],[32,8.35,74,11],[30,3.02,-33,5]]
}
var view=SubViewport.new()
var cam=Camera3D.new()
var actors=[]
var cabin
var desk
var people={}
var reference=false
var detail=0
var material=ShaderMaterial.new()

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func part(tag:String)->ArrayMesh:
	var path=(PRIOR+"original/" if reference else NOW)+tag+".res"
	return load(path)

func add_person(id:int,person):
	people[id]=person
	person.set_detail(detail,part(person.costume+"_"+str(detail)))
	if reference and detail==0:person.silhouette.mesh=part(person.costume+"_1")
	person.visible=false

func cast():
	var base=PRIOR if reference else NOW
	var pattern=load(base+"figure.gd")
	var animation=load(base+"carriage_cast.gd")
	var office=load(base+"admission_cast.gd")
	cabin=animation.new()
	view.add_child(cabin)
	cabin.prepare({"material":material},cam)
	for row in cabin.cast:add_person(int(row.index),row.body)
	desk=office.new()
	view.add_child(desk)
	desk.prepare({"material":material},cam)
	desk.layer=detail
	desk.forms.visible=false
	for i in 3:add_person(30+i,desk.actors[i])
	for i in [0,1,3,4,6,7,9,10]:
		var row=DUTIES[i]
		var actor=pattern.new()
		view.add_child(actor)
		actor.equip(i,row[0],UNIFORM,material,1.,1.16,Vector4(1.,1.,1.,.2))
		actor.idle_kind=row[7]
		add_person(10+i,actor)

func light(where,energy,tone,shadows:=false):
	var sun=DirectionalLight3D.new()
	view.add_child(sun)
	sun.position=where
	sun.look_at(Vector3.ZERO,Vector3.UP)
	sun.light_color=Color(tone)
	sun.light_energy=energy
	sun.shadow_enabled=shadows
	sun.shadow_normal_bias=.67
	sun.shadow_bias=.018
	sun.shadow_opacity=.51
	sun.directional_shadow_max_distance=5.2

func settings():
	view.size=TILE
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.msaa_3d=Viewport.MSAA_4X
	root.add_child(view)
	view.add_child(cam)
	cam.current=true
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("273845")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e2edfa")
	env.ambient_light_energy=.61
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=4.6
	env.tonemap_exposure=.99
	env.ssao_enabled=true
	env.ssao_radius=.203
	env.ssao_intensity=1.67
	cam.environment=env
	light(Vector3(-.71,.73,-.91),1.28,"ffdbba",true)
	light(Vector3(.63,.61,.64),1.58,"d8eaff")
	light(Vector3(.64,.24,-.46),.48,"d2dcf6")
	var surface=FastNoiseLite.new()
	surface.seed=46389
	surface.frequency=.0672
	var data=surface.get_seamless_image(256,256,false,false,.21)
	data.convert(Image.FORMAT_RGB8)
	data.generate_mipmaps()
	material.shader=DRESS
	material.set_shader_parameter("grit",ImageTexture.create_from_image(data))

func render_entry(entry):
	var id=entry[0]
	var body=people[id]
	if id<10:
		cabin.elapsed=entry[1]
		cabin._animate(cabin.cast[id])
	elif id<30:
		body.pose(.13,.0,entry[1],.24)
	else:
		desk.elapsed=entry[1]
		desk._perform()
	desk.pass_card.visible=id in [30,31] and desk.phase<11.84
	body.visible=true
	var yaw=deg_to_rad(entry[2])
	var pitch=deg_to_rad(entry[3])
	var target=body.to_global(Vector3(.0,1.266 if id>=10 else 1.268,-.168))
	var dir=Vector3(sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch))
	cam.set_orthogonal(1.254*body.height,.033,8.)
	cam.global_position=target+body.global_basis.orthonormalized()*dir*2.8
	cam.look_at(target,Vector3.UP)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var frame=view.get_texture().get_image()
	frame.convert(Image.FORMAT_RGB8)
	body.visible=false
	return frame

func run():
	var args=OS.get_cmdline_user_args()
	reference=args.has("--reference")
	detail=1 if args.has("--middle") else 0
	if reference and not FileAccess.file_exists(PRIOR+"original/keeper_0.res"):
		push_error("Reference snapshot is not present.")
		quit(1)
		return
	settings()
	cast()
	for tag in BOARDS:
		if args.has("--one") and tag!="joints":continue
		var sheet=Image.create(4*TILE.x,2*TILE.y,false,Image.FORMAT_RGB8)
		for i in 8:
			var frame=await render_entry(BOARDS[tag][i])
			sheet.blit_rect(frame,Rect2i(Vector2i.ZERO,TILE),Vector2i(TILE.x*(i%4),TILE.y*(i/4)))
		var name=("old" if reference else "v8")+"_arms_"+tag+("_mid" if detail==1 else "")
		var err=sheet.save_png("res://evidence/"+name+".png")
		print("Staged ",name," ",error_string(err))
		if err!=OK:quit(1);return
	quit()
