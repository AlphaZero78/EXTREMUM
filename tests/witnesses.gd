extends "res://tests/proportions.gd"
## A matching bronze-lit profile from the actual talking part. No external
## portraits, no live extra camera and no extra facial rig while playing.
const ORDER=[0,1,2,8,5,11,6,12,4,10,3,9,7,13,20,21,22,23,24,25,30]
const FACE_ANGLES=[.43,-.42,-.32,.27,-.23,.39,.27,-.28,.39,-.34,.394,-.23,.26,-.32,-.37,.38,.27,-.32,.36,-.37,.34]
const TILE=288

func draw_cast():
	stage()
	populate()
	for object in view.get_children():
		if object is MeshInstance3D and object.mesh is BoxMesh and object.mesh.size.y<.01:object.hide()
	view.size=Vector2i(TILE,TILE)
	view.msaa_3d=Viewport.MSAA_8X
	camera.environment.ambient_light_energy=.328
	for lamp_node in view.get_children():
		if lamp_node is DirectionalLight3D and lamp_node.shadow_enabled:
			lamp_node.light_color=Color("ffe4ce")
			lamp_node.light_energy=1.91
			lamp_node.light_angular_distance=4.4
	var album=Image.create(TILE*7,TILE*3,false,Image.FORMAT_RGB8)
	camera.set_orthogonal(.393,.014,6.)
	for i in ORDER.size():
		var id=ORDER[i]
		var person=cast[id]
		person.rotation.y=.0
		person.position=Vector3(0,0,0)
		person.reset_bone_poses()
		person.set_detail(0,person.body_mesh.mesh)
		if id<20:person.pose(.31,.0,3.281+.44*i,.13)
		var theta=FACE_ANGLES[i]
		person.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(-.042,theta*.22,.0)))
		person.set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(.014,theta*.28,.0)))
		person.set_bone_pose_rotation(3,Quaternion.from_euler(Vector3(.014*sin(i*7.01),theta*.47,.038*sin(i*3.71))))
		person.eye_focus(Vector2(.263*sin(4*i),.017),.0)
		person.expression(.12+.225*sin(.63+i*2.78),.12+.16*cos(i),.046)
		person.head_mesh.set_instance_shader_parameter("blink",.0)
		person.show()
		var h=person.height
		var target=Vector3(.0,1.621,-.048)*h
		camera.size=.415*h if id<14 else .391*h
		camera.position=target+Vector3(.0,.035,-1.37)
		camera.look_at(target)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var frame=view.get_texture().get_image()
		frame.convert(Image.FORMAT_RGB8)
		album.blit_rect(frame,Rect2i(0,0,TILE,TILE),Vector2i(i%7,i/7)*TILE)
		print(i," ",person.portrait_id)
		person.hide()
	var err=album.save_png("res://assets/art/witnesses.png")
	print("WITNESSES ",ORDER.size(),"  code ",err)
	quit(err)
