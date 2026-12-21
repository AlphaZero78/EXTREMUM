extends SceneTree
## In-world vehicle model and suspension inspection. Intentionally bypasses
## the six rolling stock caches. Writes only to the local .work directory.
const Town = preload("res://world/town.gd")
const Kit = preload("res://world/industrial.gd")
const Yard = preload("res://world/fittings.gd")
const Contact = preload("res://world/industrial/road_contact.gd")
const OUT = "res://.work/rolling/"
const SIZE = Vector2i(960,540)
var city
var viewport := SubViewport.new()
var errors := []
var requested := []
var page: Image
var slot := 0


func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	create_timer(90.).timeout.connect(func():quit(2))
	call_deferred("run")


func inspect_rolling(key:String, mesh:ArrayMesh, fine:bool):
	var arr=mesh.surface_get_arrays(0)
	var positions:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
	var uv:PackedVector2Array=arr[Mesh.ARRAY_TEX_UV2]
	var norm:PackedVector3Array=arr[Mesh.ARRAY_NORMAL]
	var faces:PackedInt32Array=arr[Mesh.ARRAY_INDEX]
	var rolling={}
	var free=100.
	var marked=0
	var max_r=0.
	var angle={}
	var flange=100.
	var car=key!="truck"
	for i in positions.size():
		var p=positions[i]
		var marker=uv[i]
		if not p.is_finite() or not norm[i].is_finite() or norm[i].length_squared()<.77:
			errors.append("bad normal or vertex "+key+" "+str(i))
			break
		if marker.x==216.:
			marked+=1
			if absf(p.x)<5.65 and p.y>1.854 and p.y<3.84:free=minf(free,absf(p.z))
			continue
		if absf(marker.y)<.4:continue
		rolling[Vector2(marker.x,signf(p.z))]=true
		var radius=absf(marker.y)
		var radial=Vector2(p.x-marker.x,p.y-(radius+.0725 if car else .468))
		if car and radial.length()>radius+.008:flange=minf(flange,1.025-absf(p.z))
		if fine:continue
		if car and absf(absf(p.z)-1.025)>.0862:continue
		max_r=maxf(max_r,radial.length())
		if absf(radial.length()-radius)<.00002 and absf(p.z)>.71:
			angle[snappedf(fposmod(radial.angle(),TAU),.00001)]=true
	var need=12 if key=="engine" else 6 if not car else 8
	if rolling.size()!=need:errors.append("wheel count "+key+" "+str(rolling.size()))
	if key=="saloon":
		if not marked or free<.499:errors.append("aisle "+str(free))
		var crossed={}
		for i in range(0,faces.size(),3):
			var a=positions[faces[i]]
			var b=positions[faces[i+1]]
			var c=positions[faces[i+2]]
			if maxf(a.y,maxf(b.y,c.y))<2.84 or minf(a.y,minf(b.y,c.y))>3.61:continue
			for j in 8:
				var x=(j-3.5)*1.201
				if x<minf(a.x,minf(b.x,c.x)) or x>maxf(a.x,maxf(b.x,c.x)):continue
				for side in [-1.,1.]:
					for y in [2.859,3.31,3.588]:
						if Geometry3D.segment_intersects_triangle(Vector3(x,y,side*1.271),Vector3(x,y,side*1.668),a,b,c)!=null:
							crossed[str([j,side,y])]=true
		if not crossed.is_empty():errors.append(["blocked apertures",crossed])
		print("216 ", "detail" if fine else "body", " aisle width ", 2.*free, " m; rays ",48-crossed.size(),"/48; sheltered vertices ",marked)
	if fine:return
	var aabb=mesh.get_aabb()
	var expected=.529 if key=="engine" else .478 if car else .472
	var angles=angle.keys()
	angles.sort()
	var widest=0.
	for i in angles.size():
		var next=angles[(i+1)%angles.size()]+(TAU if i==angles.size()-1 else 0.)
		widest=maxf(widest,next-angles[i])
	var bounce=(expected-max_r*cos(widest*.5))*1000.
	print(key," ",aabb," wheels ",rolling.size()," radial error %.4f mm, worst phase lift %.3f mm"%[(max_r-expected)*1000.,bounce])
	if absf(max_r-expected)>.00002 or bounce>2.32:errors.append("profile "+key)
	if car and flange<.081:errors.append("flange overlaps head "+key)
	if key=="engine" and (aabb.size.x>15.951 or aabb.size.z>3.581):errors.append("engine dimensions")
	if car and key!="engine" and (aabb.size.x>13.201 or aabb.size.z>3.391):errors.append("car dimensions "+key)


func rail_height(mesh:ArrayMesh,z:float):
	var arr=mesh.surface_get_arrays(0)
	var pos=arr[Mesh.ARRAY_VERTEX]
	var ix=arr[Mesh.ARRAY_INDEX]
	var highest=-100.
	for i in range(0,ix.size(),3):
		var a=pos[ix[i]]
		var b=pos[ix[i+1]]
		var c=pos[ix[i+2]]
		if a.y>.56 or absf(a.z-z)>1.14:continue
		var hit=Geometry3D.segment_intersects_triangle(Vector3(3.183,.65,z),Vector3(3.183,0.,z),a,b,c)
		if hit!=null:highest=maxf(highest,hit.y)
	return highest


func check_track():
	var rails=city.lib.get_part("rails")
	var shoulders=city.lib.get_part("railkit")
	var expected=city.train.position.y+.0725
	for s in [-1.,1.]:
		var z=city.train.position.z+s*1.025
		var y=rail_height(rails,z)
		var edge=rail_height(shoulders,z+.075*s)
		print("rail contact: wheel ",expected," rails ",y," shoulder ",edge)
		if absf(y-expected)>.001 or absf(edge-expected)>.001:errors.append("rail profile "+str(s))
	for q in 3:
		city.apply_quality(q)
		for n in [city.loco,city.cars[0],city.trucks[0]]:
			if n.get_node("Joinery").visibility_range_end!=[36.,61.,86.][q]:errors.append("level "+str(q))
	city.set_train("passenger",true,false)
	for delta in [1.,5.,1.65,1.45]:
		city._move_train(delta)
		var previous=city.loco
		for next in city.cars:
			var spacing=previous.position.x-next.position.x
			var gap=spacing+previous.mesh.get_aabb().position.x-next.mesh.get_aabb().end.x
			if absf(gap)>.0007:errors.append("coupler "+str(gap))
			previous=next
		for body in [city.loco,city.cars[0],city.cars[6]]:
			var travel=city.train.position.x+152.
			for node in [body,body.get_node("Joinery")]:
				if absf(node.get_instance_shader_parameter("odometer")-travel)>.0001:errors.append("wrong travel")
	print("Checked 7 couplings in motion and wheel odometers, last state ",city.train_status)
	city.set_train("passenger",true,true)
	city._move_train(1.)
	if absf(city.train.position.x-18.)>.0001:errors.append("creep while halted")


func truck_measure(node:MeshInstance3D):
	var worst=0.
	var travel=0.
	var pose:Vector3=node.get_meta("road_pose")
	var axis=Vector3(cos(pose.y),0.,-sin(pose.y))
	var lateral=Vector3(-axis.z,0.,axis.x)
	var shifts=[node.get_instance_shader_parameter("tyre_left"),node.get_instance_shader_parameter("tyre_right")]
	for i in 2:
		var sign_z=-1. if i==0 else 1.
		for axle in 3:
			var x=Contact.AXLES[axle]
			var z=sign_z*Contact.TRACK
			var p=Vector3(pose.x,0.,pose.z)+axis*x+lateral*z
			var surface=city.road_fit.support(p.x,p.z)
			var offset=shifts[i][axle]
			var hub=node.transform*Vector3(x,Contact.HUB_HEIGHT+offset,z)
			var error=hub.y-Contact.TYRE*sqrt(1.-node.basis.z.y*node.basis.z.y)-surface
			worst=maxf(worst,absf(error))
			travel=maxf(travel,absf(offset))
	return Vector2(worst,travel)


func check_road():
	var worst=Vector2.ZERO
	for node in city.park:worst=worst.max(truck_measure(node))
	var node=city.trucks[0]
	var microseconds=0
	var count=0
	for lane in [-39.52,0.,39.]:
		for angle in [.0,PI]:
			for i in 99:
				var x=lerpf(-81.,31. if lane<0. else 81.,i/98.)
				var z=lane if lane<0. else lane-1.26*cos(angle)
				var start=Time.get_ticks_usec()
				city.road_fit.place(node,x,z,angle)
				microseconds+=Time.get_ticks_usec()-start
				count+=1
				worst=worst.max(truck_measure(node))
	print("road ",city.park.size()," parked + ",count," moving poses. residual %.4f mm, peak travel %.2f mm, %.1f us / lorry."%[worst.x*1000.,worst.y*1000.,float(microseconds)/count])
	if worst.x>.001 or worst.y>.165:errors.append("suspension "+str(worst))
	city.advance(.03,.03)

func weather(snow:float,dusk:float):
	city.weather({"snow":snow,"night":dusk,"wind":.28,"storm":.117,"heat":1.,"station":true,"mill":true,"pump":true,"grid":true,"coal":.91,"clock":608},true)


func snap(eye:Vector3,target:Vector3,fov:float,inside:=false,empty:=false):
	if slot==0:page=Image.create(SIZE.x*2,SIZE.y*3,false,Image.FORMAT_RGB8)
	var frame=city.cars[0].global_position if inside else Vector3.ZERO
	city.rooms.location="saloon" if inside else ""
	city.cam.position=frame+eye
	city.cam.look_at(frame+target,Vector3.UP)
	city.cam.fov=fov
	city.cam.near=.023
	city.snow_pack.position=city.cam.position-city.cam.global_basis.z*23.
	city.snow_pack.visible=false
	city.adjust_shadow_range()
	city.rooms.advance(city,.036)
	if empty and city.rooms.cast:city.rooms.cast.visible=false
	city.people.tick(.036)
	for i in 4:await RenderingServer.frame_post_draw
	var image=viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	page.blit_rect(image,Rect2i(Vector2i.ZERO,SIZE),Vector2i((slot%2)*SIZE.x,(slot/2)*SIZE.y))
	slot+=1


func save_page(name:String):
	if slot!=6 or page.save_png(OUT+name+".png")!=OK:errors.append("save "+name)
	print("Saved ",OUT+name+".png")
	slot=0


func selected(what:String):
	return requested.is_empty() or what in requested


func scenes():
	weather(.17,.255)
	city.set_train("passenger",true,true)
	if selected("stock"):
		await snap(Vector3(32.69,3.612,-60.033),Vector3(21.712,2.726,-54.394),39.)
		await snap(Vector3(30.616,1.818,-52.815),Vector3(24.319,2.623,-54.023),54.)
		await snap(Vector3(18.434,1.223,-58.242),Vector3(22.347,1.285,-54.153),32.)
		await snap(Vector3(10.199,1.15,-56.88),Vector3(10.143,1.472,-54.541),42.)
		await snap(Vector3(-3.061,3.924,-61.12),Vector3(-10.01,2.86,-54.291),39.)
		city.set_train("passenger",true,false)
		city._move_train(7.36)
		await snap(Vector3(17.166,6.499,-65.12),Vector3(5.129,2.732,-54.5),40.)
		save_page("stock")
	if selected("saloon"):
		weather(.37,.482)
		city.set_train("passenger",true,true)
		await snap(Vector3(5.42,3.276,-.03),Vector3(-2.31,3.13,.082),59.,true)
		await snap(Vector3(1.332,3.104,.229),Vector3(.698,2.932,.983),42.,true)
		await snap(Vector3(-1.574,2.986,-.217),Vector3(-.346,2.704,-.963),48.,true,true)
		await snap(Vector3(-1.914,3.829,.251),Vector3(.006,4.041,-1.013),36.,true,true)
		await snap(Vector3(3.148,3.279,.237),Vector3(6.11,3.194,.037),52.,true,true)
		await snap(Vector3(-.351,3.081,.355),Vector3(-1.201,2.82,1.247),45.,true,true)
		save_page("saloon")
	if selected("work"):
		weather(.18,.154)
		city.set_train("cargo",true,true)
		await snap(Vector3(10.199,6.892,-60.534),Vector3(-3.181,3.537,-54.),38.)
		city.set_train("heat",true,true)
		weather(.614,.667)
		await snap(Vector3(11.812,8.827,-62.016),Vector3(1.426,3.572,-54.133),36.)
		weather(.13,.29)
		city.set_train("",false)
		await snap(Vector3(17.711,1.752,6.584),Vector3(20.402,1.33,4.037),65.)
		await snap(Vector3(-62.749,2.247,-22.928),Vector3(-58.549,1.421,-26.411),41.)
		var tr=city.trucks[1]
		city.road_fit.place(tr,33.908,-1.26,.0)
		city.wheels(tr,117.228)
		await snap(Vector3(38.147,1.051,2.471),Vector3(34.393,.881,-1.069),38.)
		city.road_fit.place(tr,47.039,-1.26,.0)
		city.wheels(tr,130.359)
		await snap(Vector3(42.917,2.254,2.591),Vector3(46.617,1.203,-1.287),39.)
		save_page("work")
	if selected("distance"):
		weather(.325,.319)
		city.set_train("passenger",true,true)
		for row in 3:
			for on in [true,false]:
				for n in [city.loco,city.cars[0],city.park[1]]:
					n.get_node("Joinery").visible=on
				if row==0:await snap(Vector3(32.218,4.031,-64.682),Vector3(20.467,2.978,-54.082),31.)
				elif row==1:await snap(Vector3(9.074,3.997,-62.832),Vector3(3.089,2.924,-54.235),35.)
				else:await snap(Vector3(-63.529,2.026,-22.914),Vector3(-58.24,1.353,-26.41),40.)
		save_page("distance")


func run():
	requested=Array(OS.get_cmdline_user_args())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	viewport.size=SIZE
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	city=Town.new()
	viewport.add_child(city)
	for key in Kit.TRAIN+["truck"]:
		var k=Yard.new(3547+key.hash()%1369)
		Kit.new().close_detail(k,key)
		var body=city.lib.build(key)
		var near=k.finish()
		city.lib.meshes[key]=body
		city.lib.closeups[key]=near
		print(key," triangles ",body.surface_get_array_index_len(0)/3," + ",near.surface_get_array_index_len(0)/3)
		if requested.is_empty():
			inspect_rolling(key,body,false)
			inspect_rolling(key,near,true)
	for key in ["rails","railkit"]:
		city.lib.meshes[key]=city.lib.build(key)
	if not city.rooms:
		push_error("Cannot instantiate the town rooms.")
		quit(1)
		return
	city.initialize()
	if not city.loaded:
		push_error("Town failed to initialise")
		quit(1)
		return
	city.title_view=false
	city.street_mode=true
	city.close_focus(true)
	city.overview(true)
	city.cam.current=true
	if requested.is_empty():
		check_track()
		check_road()
	else:
		city.apply_quality(2)
		city.advance(.03,.03)
	await scenes()
	print("ROLLING REVIEW " if requested.is_empty() else "ROLLING CAPTURE ",errors)
	quit(0 if errors.is_empty() else 1)
