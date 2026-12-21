extends SceneTree
## Independent bind-pose lighting view, using the production skeleton, skin,
## clothing, head, eye and hair data. Does not inspect or touch saved games.
const F=preload("res://world/people/figure.gd")
const RIG=preload("res://world/people/uniform.res")
const SWEATER=preload("res://world/people/wool.gdshader")
const DESK=preload("res://world/people/admit_skin.gdshader")
const STUDY=[["admit_clerk","admit_visitor","admit_child"],["traveller","keeper","coach_reader"],["coach_farewell","coach_pupil","coach_post"],["coach_quarry","coach_porter","stoker"],["technician","apprentice","teacher"],["foreman","climber","medic"],["parent","registrar","assistant"],["lodger","turner","coach_listener"],["coach_story","coach_window","admit_clerk"]]
const TAILOR={"registrar":"keeper","assistant":"medic","lodger":"apprentice","turner":"foreman","coach_listener":"coach_quarry","coach_story":"coach_porter","coach_window":"coach_post"}
const POSES=[Vector2(-2.,1.),Vector2(29.,-4.),Vector2(-67.,8.),Vector2(-17.,3.)]
const TILE=532
const FRAME=.367
var view=SubViewport.new()
var coats=[]
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("study")

func lamp(pos,colour,energy,shadows=false):
	var light=DirectionalLight3D.new()
	view.add_child(light)
	light.position=pos
	light.look_at(Vector3.ZERO)
	light.light_color=Color(colour)
	light.light_energy=energy
	light.shadow_enabled=shadows
	light.directional_shadow_max_distance=3.5
	light.shadow_bias=.013
	light.shadow_normal_bias=.67

func study():
	view.size=Vector2i(TILE*4,TILE)
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.msaa_3d=Viewport.MSAA_4X
	root.add_child(view)
	var cam=Camera3D.new()
	view.add_child(cam)
	cam.set_orthogonal(FRAME,.04,6.)
	cam.position=Vector3(0.,0.,-2.)
	cam.look_at(Vector3.ZERO)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#354048")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#e0ebff")
	env.ambient_light_energy=.29
	cam.environment=env
	lamp(Vector3(.53,.8,-.63),"#ffdcc0",1.57,true)
	lamp(Vector3(-.6,.13,-.58),"#accfff",.52)
	lamp(Vector3(-.3,.79,.77),"#f5ddc3",1.58)
	var cloth=Image.create(16,16,false,Image.FORMAT_RGB8)
	cloth.fill(Color(.5,.5,.5))
	for item in [DESK,SWEATER]:
		var fabric=ShaderMaterial.new()
		fabric.shader=item
		fabric.set_shader_parameter("grit",ImageTexture.create_from_image(cloth))
		coats.append(fabric)
	var groups=OS.get_cmdline_user_args()
	if groups.is_empty():groups=PackedStringArray(["0","1"])
	for group in groups:
		var idx=int(group)
		var image=Image.create(TILE*4,TILE*3,false,Image.FORMAT_RGBA8)
		for j in 3:
			var rack=Node3D.new()
			view.add_child(rack)
			var portrait=STUDY[idx][j]
			var role=TAILOR.get(portrait,portrait)
			for i in 4:
				var pose=POSES[i]
				var pivot=Node3D.new()
				rack.add_child(pivot)
				pivot.position=Vector3(1.5-i,0.,0.)*FRAME
				pivot.basis=Basis(Vector3.RIGHT,deg_to_rad(-pose.y))*Basis(Vector3.UP,deg_to_rad(pose.x))
				var actor=F.new()
				pivot.add_child(actor)
				actor.equip(j*4+i,role,RIG,coats[0 if role.begins_with("admit") else 1],1.,1.,Vector4(1.,1.,1.,.4))
				actor.portrait_id=portrait
				actor.position=Vector3(0.,-1.618,.038)
				actor.set_detail(0,load("res://world/people/"+role+"_0.res"))
				if i==1:
					actor.eye_focus(Vector2(1.9,-.71),1.42)
					actor.expression(.94,.41,.67)
				elif i==2:actor.eye_focus(Vector2(-1.,1.),.89)
				elif i==3:actor.head_mesh.set_instance_shader_parameter("blink",1.)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var row=view.get_texture().get_image()
			row.convert(Image.FORMAT_RGBA8)
			image.blit_rect(row,Rect2i(0,0,TILE*4,TILE),Vector2i(0,j*TILE))
			rack.queue_free()
		var p="res://.work/cast8-check-"+str(idx)+".png"
		image.save_png(p)
		print("Cast view ",p)
	quit()
