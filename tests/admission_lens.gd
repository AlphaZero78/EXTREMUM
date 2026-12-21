extends SceneTree
## Inspect the empty chamber before adding the mechanical plant or cast.
## --position 2800,200 --resolution 1920x1080 --audio-driver Dummy
## --script res://tests/admission_lens.gd [-- --only=arrival,letters]
const Hall=preload("res://world/architecture/admission.gd")
const Yard=preload("res://world/fittings.gd")
const Town=preload("res://world/town.gd")
const ORIGIN=Vector3(.0,-82.,.0)
var town
var hall=Node3D.new()
var selected=""
var faults=[]
var shadow:OmniLight3D

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):selected=arg.trim_prefix("--only=")
	call_deferred("run")

func light(pos:Vector3,tone:String,d:float,energy:float,spec:=.11):
	var bulb=OmniLight3D.new()
	bulb.position=pos
	bulb.light_color=Color(tone)
	bulb.light_size=.26
	bulb.light_energy=energy
	bulb.light_specular=spec
	bulb.omni_range=d
	bulb.omni_attenuation=1.18
	hall.add_child(bulb)
	return bulb

func setup():
	town=Town.new()
	root.add_child(town)
	town.initialize()
	town.street_mode=true
	town.title_view=false
	town.close_focus(true)
	town.weather({"snow":.57,"night":.41,"grid":true,"heat":1.,"clock":2773},true)
	town.add_child(hall)
	hall.position=ORIGIN
	town.sun.hide()
	town.snow_pack.hide()
	town.cam.far=24.
	town.env.fog_density=.0016
	town.env.fog_height_density=0.
	town.env.fog_light_color=Color("a1bcc6")
	town.env.fog_light_energy=.39
	town.env.ambient_light_color=Color("a7c0d1")
	town.env.ambient_light_energy=.53
	town.env.glow_intensity=.51
	light(Hall.WELL_LIGHT,"abd3f6",7.41,1.72)
	for side in [-1.,1.]:
		var mirror=Vector3(side,1.,1.)
		light(Hall.PENDANT_LIGHT*mirror,"ffd294",6.6,1.25)
		light(Hall.ARCH_LIGHT*mirror,"9ecfe6",3.45,1.)
	light(Hall.CEILING_LIGHT,"b4dff3",6.24,1.11)
	light(Hall.DESK_LIGHT,"ffb562",1.88,.82,.033)
	shadow=light(Vector3(-.68,2.89,1.025),"ffe4b9",4.53,1.52)
	shadow.shadow_bias=.038
	shadow.shadow_normal_bias=.31
	shadow.shadow_opacity=.73
	shadow.shadow_enabled=true
	light(Vector3(2.82,2.63,-1.85),"fbe0b8",4.84,1.72,.076)

func model():
	var desk=Hall.new()
	var k=Yard.new(8123+"admission".hash()%819)
	var start=Time.get_ticks_msec()
	desk.bind(k,"admission",false)
	desk.room()
	var mesh=k.finish()
	var count=mesh.surface_get_array_index_len(0)/3
	print("ADMISSION MESH ",count," triangles, ",mesh.surface_get_array_len(0)," vertices; ",mesh.get_aabb(),"; generation ",Time.get_ticks_msec()-start," ms")
	var instance=MeshInstance3D.new()
	instance.mesh=mesh
	var mat=town.mat.house.duplicate()
	mat.set_shader_parameter("grid",1.)
	mat.set_shader_parameter("snow",0.)
	mat.set_shader_parameter("heat",1.)
	mat.set_shader_parameter("dark",.35)
	instance.material_override=mat
	instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	hall.add_child(instance)
	if count<26000 or not k.stack.is_empty():faults.append("incomplete")
	# Keep the actor and appliance footprints open. The brass floor inlay has
	# its own tolerance. Include the corridor in the same check as the machine.
	var slots=[
		AABB(Vector3(-.80,1.0201,-.42),Vector3(1.6,1.83,.84)),
		AABB(Vector3(-1.65,.008,.4201),Vector3(3.3,2.94,1.1398)),
		AABB(Vector3(-1.65,.008,-1.6199),Vector3(3.3,2.94,1.1998)),
		AABB(Vector3(-3.9,.008,1.56),Vector3(8.5,2.95,2.54)),
		AABB(Vector3(2.13,.008,-4.42),Vector3(2.82,3.292,6.07))]
	var arrays=mesh.surface_get_arrays(0)
	var v=arrays[Mesh.ARRAY_VERTEX]
	var idx=arrays[Mesh.ARRAY_INDEX]
	var obstruction={}
	for i in range(0,idx.size(),3):
		var a=v[idx[i]]
		var b=v[idx[i+1]]
		var c=v[idx[i+2]]
		var lo=a.min(b).min(c)
		var hi=a.max(b).max(c)
		if lo.y>3.3 or hi.y<.008:continue
		var shape=AABB(lo,hi-lo)
		for j in slots.size():
			if shape.intersects(slots[j]) and not obstruction.has(j):
				obstruction[j]=shape
	for j in obstruction:faults.append([j,obstruction[j]])
	print("ADMISSION clearance ",slots.size()-obstruction.size(),"/",slots.size(),"   ",obstruction)

func snap(id:String,eye:Vector3,target:Vector3,fov:float):
	if selected!="" and id not in selected.split(","):return
	town.cam.position=ORIGIN+eye
	town.cam.look_at(ORIGIN+target,Vector3.UP)
	town.cam.fov=fov
	for j in 7:await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://evidence/admission_"+id+".png")!=OK:faults.append(id)
	print("ADMISSION ",id,"  ",eye," -> ",target," FOV ",fov)

func run():
	setup()
	model()
	await snap("arrival",Vector3(.16,1.734,4.874),Vector3(.0,2.016,-2.412),54.)
	await snap("arches",Vector3(.075,1.56,5.045),Vector3(.0,2.376,-2.643),66.)
	await snap("hall",Vector3(-1.234,1.664,4.358),Vector3(.042,1.716,-2.652),61.)
	await snap("counter",Vector3(1.756,1.647,2.492),Vector3(-.263,1.335,-.361),39.)
	await snap("clerk",Vector3(-1.505,1.61,2.443),Vector3(.127,1.395,-.583),41.)
	await snap("portrait",Vector3(.342,1.588,2.116),Vector3(.0,1.39,-.467),42.)
	await snap("transfer",Vector3(.063,1.71,2.837),Vector3(.0,1.367,-.453),42.)
	await snap("archive",Vector3(3.937,1.977,3.238),Vector3(-1.277,1.556,-1.616),49.)
	await snap("journey",Vector3(-3.47,2.316,3.625),Vector3(.447,1.614,-1.121),53.)
	await snap("letters",Vector3(-2.002,1.638,-.418),Vector3(-3.812,1.473,-3.525),47.)
	await snap("phone",Vector3(1.004,1.647,1.155),Vector3(1.415,1.196,-.029),34.)
	await snap("bench",Vector3(-1.942,1.384,3.893),Vector3(-5.347,1.097,1.075),41.)
	await snap("reverse",Vector3(1.553,1.69,-2.525),Vector3(-.513,1.512,2.307),58.)
	await snap("sign",Vector3(.314,2.228,.667),Vector3(-.163,3.142,-3.916),38.)
	print("ADMISSION ",("PASS" if faults.is_empty() else "FAIL")," ",faults)
	quit(0 if faults.is_empty() else 1)
