extends "res://tests/admit_people.gd"
## Production pose inspection by default. Supply --alternate explicitly
## to compare a temporary bake in the meshes directory.
const OUTPUT="res://.work/admission_arms8/"
const TIMES=[.12,1.72,2.56,3.61,4.73,5.61,6.84,7.8,8.53,9.38,10.17,10.64,11.34,11.87,12.6,13.44]
const VIEWS={
	"clerk":[Vector3(.636,1.486,.387),Vector3(-.173,1.246,-.566),46.],
	"pen":[Vector3(-1.32,1.39,.16),Vector3(-.293,1.215,-.419),41.],
	"front":[Vector3(.617,1.444,-1.032),Vector3(.451,1.295,.619),35.6],
	"right":[Vector3(-1.234,1.472,.57),Vector3(.131,1.242,.538),41.7],
	"beyond":[Vector3(1.282,1.425,1.585),Vector3(.262,1.202,.606),43.7],
	"cup":[Vector3(1.756,1.389,.057),Vector3(.702,1.074,.62),40.],
	"top":[Vector3(.359,3.264,.153),Vector3(.17,1.199,.022),41.],
	"floor":[Vector3(-2.838,1.612,1.506),Vector3(.0,.964,.074),42.1],
	"opposite":[Vector3(2.848,1.56,-1.382),Vector3(.0,.93,-.024),42.6],
}
var tag="start"
func rig_check():
	var out=FileAccess.open(OUTPUT+tag+"_kinematics.csv",FileAccess.WRITE)
	out.store_line("t,role,arm,Sx,Sy,Sz,Ex,Ey,Ez,Wx,Wy,Wz,dx,dy,dz,q1x,q1y,q1z,q1w,q2x,q2y,q2z,q2w,q3x,q3y,q3z,q3w,elbow_bend,wrist_bend,swivel,reach_loss")
	for i in 14*60+1:
		var t=i/60.
		actors.elapsed=t
		actors.advance(.0,2,true)
		for k in 3:
			var body=actors.actors[k]
			var spine=body.get_bone_global_pose(1)
			for id in [10,13]:
				var s=body.get_bone_global_pose(id)
				var e=body.get_bone_global_pose(id+1)
				var w=body.get_bone_global_pose(id+2)
				var up=(e.origin-s.origin).normalized()
				var lower=(w.origin-e.origin).normalized()
				var hand=(w.basis*Vector3.DOWN).normalized()
				var hinge=(spine.basis.inverse()*up.cross(lower)).normalized()
				var q1=s.basis.get_rotation_quaternion()
				var q2=e.basis.get_rotation_quaternion()
				var q3=w.basis.get_rotation_quaternion()
				var data=PackedStringArray()
				for val in [t,k,id,s.origin.x,s.origin.y,s.origin.z,e.origin.x,e.origin.y,e.origin.z,w.origin.x,w.origin.y,w.origin.z,
							hand.x,hand.y,hand.z,q1.x,q1.y,q1.z,q1.w,q2.x,q2.y,q2.z,q2.w,q3.x,q3.y,q3.z,q3.w,
							rad_to_deg(up.angle_to(lower)),rad_to_deg(lower.angle_to(hand)),rad_to_deg(atan2(hinge.y,hinge.x)),actors.reach_error]:
					data.append("%.7f"%val)
				out.store_line(",".join(data))
	out.close()

func montage(key:String):
	var v=VIEWS[key]
	angle(v[0],v[1],v[2])
	var w=root.size.x
	var h=root.size.y
	var img=Image.create(w*4,h*4,false,Image.FORMAT_RGB8)
	for j in TIMES.size():
		actors.elapsed=TIMES[j]
		actors.advance(.0,2,true)
		for k in (3 if j==0 else 2):await RenderingServer.frame_post_draw
		var sample=root.get_texture().get_image()
		sample.convert(Image.FORMAT_RGB8)
		img.blit_rect(sample,Rect2i(0,0,w,h),Vector2i((j%4)*w,(j/4)*h))
	var error=img.save_png(OUTPUT+tag+"_"+key+".png")
	if error!=OK:fails+=1
	print("ARMS ",tag," ",key," ",img.get_size())

func verify_movement():
	var palms=[]
	var minimum=[10.,10.,10.]
	var when=[.0,.0,.0]
	var clothing=[10.,10.,10.]
	var contact=[.0,.0,.0]
	for actor in actors.actors:palms.append(points_for(actor))
	var worst=.0
	var peak=.0
	var gap=.0
	var shoe=.0
	var ink=.0
	var forearm=.0
	for step in 141:
		var t=step*.1
		actors.elapsed=t
		actors.advance(.0,2,true)
		if actors.reach_error>worst:
			worst=actors.reach_error
			peak=t
		for index in 3:
			var body=actors.actors[index]
			var hand=body.transform*body.get_bone_global_pose(12)
			if index<2 and t>=5.42 and t<=6.11:
				var corner=Cast.STAFF_CORNER if index==0 else Cast.NEIGHBOUR_CORNER
				gap=maxf(gap,(hand*Cast.GRIP).distance_to(actors.pass_card.transform*corner))
			if index==0 and t>=1.1 and t<=2.9:
				var nib=body.transform*body.get_bone_global_pose(15)*Cast.NIB
				ink=maxf(ink,absf(nib.y-1.03925))
			if index==1 and t>=8.24 and t<=10.72:
				var joint=body.get_bone_global_pose(11).origin
				var wrist=body.get_bone_global_pose(12).origin
				var pivot=body.get_bone_global_pose(1)
				for sample in 8:
					var point=pivot.affine_inverse()*joint.lerp(wrist,sample/7.)
					if absf(point.x)<.158:
						forearm=maxf(forearm,point.z+.182)
			for id in [12,15]:
				var pose=body.transform*body.get_bone_global_pose(id)
				for p in palms[index][id]:
					var world=pose*p
					if absf(world.z)<=.42 and world.y-1.02<minimum[index]:
						minimum[index]=world.y-1.02
						when[index]=t
			var poses=[]
			for id in body.get_bone_count():poses.append(body.transform*body.get_bone_global_pose(id))
			for links in palms[index].sleeves:
				var point=Vector3.ZERO
				for link in links:point+=link[1]*(poses[link[0]]*link[2])
				var sep=maxf(point.y-1.02,absf(point.z)-.42)
				if sep<clothing[index]:
					clothing[index]=sep
					contact[index]=t
			for id in [6,9]:
				var p=body.get_bone_global_pose(id)*body.body_mesh.skin.get_bind_pose(id)*Vector3(-.107 if id==6 else .107,.0,-.042)
				shoe=maxf(shoe,absf((body.transform*p).y))
	for i in 3:
		if minimum[i]<10.:
			print("ADMIT PALM ",i," min %.2f mm at %.2f s"%[minimum[i]*1000.,when[i]])
		else:print("ADMIT PALM ",i," outside counter footprint")
		print("ADMIT CUFF ",i," min %.2f mm at %.2f s"%[clothing[i]*1000.,contact[i]])
		if clothing[i]<-.001:fails+=1
		if minimum[i]<-.001:fails+=1
	print("ADMIT SOLVE reach error %.3f mm at %.1f s / shared grip error %.3f mm / nib %.3f mm / floor %.3f mm"%[worst*1000.,peak,gap*1000.,ink*1000.,shoe*1000.])
	print("ADMIT JACKET arm inside central zone %.2f mm"%(forearm*1000.))
	if forearm>.005:fails+=1
	if worst>.002 or gap>.001 or shoe>.001 or ink>.001:fails+=1


func go():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	if not only.is_empty():tag=only[0]
	root.msaa_3d=Viewport.MSAA_2X
	root.add_child(scene)
	scene.add_child(camera)
	camera.current=true
	camera.near=.019
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("394852")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("9ab0bf")
	env.ambient_light_energy=.68
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=5.
	env.tonemap_exposure=.99
	camera.environment=env
	var noise=FastNoiseLite.new()
	noise.seed=713
	noise.frequency=.071
	var tile=noise.get_seamless_image(320,320,false,false,.21)
	tile.convert(Image.FORMAT_RGB8)
	tile.generate_mipmaps()
	var material=ShaderMaterial.new()
	material.shader=Surface
	material.set_shader_parameter("grit",ImageTexture.create_from_image(tile))
	box(Vector3(.0,.993,.0),Vector3(4.,.054,.84),Color("5e6361"))
	box(Vector3(.0,-.039,.0),Vector3(14.,.078,14.),Color("515e64"))
	lamp(Vector3(-.817,2.37,.187),Color("ffe0b2"),1.33,3.94,false)
	lamp(Vector3(.623,2.34,-1.43),Color("9acef3"),1.08,3.71,false)
	lamp(Vector3(.978,2.074,1.06),Color("ffd8a0"),.779,3.41,false)
	scene.add_child(actors)
	angle(Vector3(-2.,1.45,.0),Vector3(.0,1.13,.0),36.)
	for record in Cast.PLAYERS:
		for detail in 3:
			var key="admit_"+record[0]+"_"+str(detail)
			var file=OUTPUT+"meshes/"+key+".res"
			if "--alternate" in only and FileAccess.file_exists(file):
				actors.assets[key]=load(file)
	actors.prepare({"material":material},camera)
	actors.advance(.0,2,true)
	rig_check()
	if tag!="start":verify_movement()
	if not "numbers" in only:
		for view in VIEWS:
			if only.size()<2 or view in only:await montage(view)
	print("ARMS RESULT ",fails)
	quit(fails)
