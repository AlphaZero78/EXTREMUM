extends SceneTree
## Conservative pose audit. All passengers start from their own current
## activity. View positions come directly from the encounter cameras.
const Figure=preload("res://world/people/figure.gd")
const Uniform=preload("res://world/people/uniform.res")
const Cabin=preload("res://world/people/carriage_cast.gd")
const Counter=preload("res://world/people/admission_cast.gd")
const People=preload("res://world/life.gd")
const Replies=preload("res://world/encounters.gd")
const Desk=preload("res://world/seventh.gd")
const View=preload("res://world/people/wool.gdshader")
const FPS=60.
var root3=Node3D.new()
var coach=Cabin.new()
var counter=Counter.new()
var cam=Camera3D.new()
var camera_rail=Replies.new()
var world_ref:Node3D
var fabric=ShaderMaterial.new()
var checked={}
var cases=[]
var faults=[]
var count=0
var front_miss=.0
var neck_jump=.0
var max_tilt=.0

func _initialize():
	call_deferred("run")

func asset(actor):
	var label=actor.portrait_id
	if checked.has(label):return
	checked[label]=true
	for level in [0,1]:
		var mesh: ArrayMesh=load("res://world/people/heads/"+label+"_"+str(level)+".res")
		if mesh.get_surface_count()!=2 or not mesh.has_meta("breath_origin"):
			faults.append(label+" surfaces")
			continue
		var matrix=mesh.surface_get_arrays(0)
		var ctl=matrix[Mesh.ARRAY_CUSTOM1]
		if ctl==null or ctl.size()!=matrix[Mesh.ARRAY_VERTEX].size()*4:faults.append(label+" controls")
		var bb=mesh.get_aabb()
		if not (bb.position.is_finite() and bb.size.is_finite()):faults.append(label+" bounds")
		var groom=mesh.surface_get_arrays(1)
		if groom[Mesh.ARRAY_CUSTOM0].size()!=groom[Mesh.ARRAY_VERTEX].size()*4:faults.append(label+" stubble")

func observe(actor,place:String,index:int,row:Dictionary):
	asset(actor)
	var notes=[.0,.0,.0,.0,.0]
	var checks=0
	var sentence=Replies.LINES[place][index] if place!="seventh" else ["柜台",.0,-.07,"你把收据拿近点看。发车的章盖在左边，到站的盖在右边。隔着一座山，有时候要差上四天。"]
	var base=.68 if place=="saloon" else 1.91
	actor.begin_line(sentence[3],sentence[2])
	camera_rail.speaker=actor
	camera_rail.selected=index
	camera_rail.site=place
	if place=="seventh":actor.listener=Desk.STUDIES[1][1]
	else:actor.listener=camera_rail.lens(world_ref)[0]
	var prev:Quaternion
	var times=ceili((actor.line_end+2.43)*FPS)
	for j in times:
		var t=j/FPS
		actor.line_time=t
		if place=="saloon":
			coach.elapsed=t+base
			coach._animate(row)
		elif place=="seventh":
			counter.elapsed=t+base
			counter._perform()
		else:actor.pose(.13,.0,t+base,.56)
		var head=actor.get_bone_global_pose(3)
		var quat=head.basis.get_rotation_quaternion()
		var f=actor.features
		if not quat.is_finite() or not f.look.is_finite() or not f.accents.is_finite() or not f.labial.is_finite():
			faults.append("non-finite "+actor.portrait_id)
			break
		if t>.95 and t<actor.line_end-.15:
			var v=head.affine_inverse()*actor.to_local(actor.listener)-Vector3(.0,.076,-.118)
			var expect=Vector2(atan2(v.x,-v.z),atan2(v.y,Vector2(v.x,v.z).length()))
			var miss=rad_to_deg((expect-f.look/11.82).length())
			notes[0]=maxf(notes[0],miss)
			notes[1]=maxf(notes[1],absf(rad_to_deg(head.basis.get_euler().z)))
			checks+=1
		if j>0:notes[2]=maxf(notes[2],rad_to_deg(quat.angle_to(prev)))
		notes[3]=maxf(notes[3],f.blink)
		notes[4]=maxf(notes[4],actor.last_amount.z)
		prev=quat
		count+=1
	front_miss=maxf(front_miss,notes[0])
	max_tilt=maxf(max_tilt,notes[1])
	neck_jump=maxf(neck_jump,notes[2])
	if checks<60 or notes[0]>13. or notes[1]>10. or notes[2]>7. or notes[3]<.721 or notes[4]<.47 or actor.last_amount.z>.059:
		faults.append([place,index,notes,actor.last_amount.z])
	cases.append([place,index,actor.portrait_id,notes])
	actor.end_line()

func run():
	root.add_child(root3)
	root3.add_child(cam)
	root3.add_child(coach)
	root3.add_child(counter)
	coach.prepare({},cam)
	counter.prepare({},cam)
	counter._set_detail(0)
	fabric.shader=View
	var fake=WorldMock.new()
	root3.add_child(fake)
	fake.rooms={"cast":coach}
	var roles={}
	for i in People.DUTY.size():
		var data=People.DUTY[i]
		var id=data[1]
		var idx=roles.get(id,0)
		roles[id]=idx+1
		var b=Figure.new()
		root3.add_child(b)
		b.equip(i,data[0],Uniform,fabric,data[6],1.,Vector4(1.,1.,1.,.36))
		var post=id+"/"+data[0]
		if People.STAFF.has(post):b.portrait_id=People.STAFF[post][0]
		b.set_detail(0,load("res://world/people/"+data[0]+"_0.res"))
		b.idle_kind=data[7]
		b.rotation.y=atan2(-data[4],-data[5])
		world_ref=fake
		observe(b,id,idx,{})
	for row in coach.cast:
		var actor=row.body
		actor.set_detail(0,coach._uniform(actor.costume,0))
		asset(actor)
		if row.index<6:observe(actor,"saloon",row.index,row)
	for actor in counter.actors:asset(actor)
	observe(counter.actors[0],"seventh",0,{})
	if checked.size()!=26 or cases.size()!=21:faults.append([checked.size(),cases.size()])
	print("FACE assets ",checked.size()," LODs 2. Spoken views ",cases.size()," frames ",count," worst focus error %.2f deg, tilt %.2f deg, one-frame rotation %.2f deg"%[front_miss,max_tilt,neck_jump])
	var fp=FileAccess.open("res://.work/logs/performance8.json",FileAccess.WRITE)
	fp.store_string(JSON.stringify({"cases":cases,"errors":faults},"\t"))
	print("Face errors ",faults)
	quit(0 if faults.is_empty() else 1)

class WorldMock extends Node3D:
	var rooms={}
	var dusk=.7
