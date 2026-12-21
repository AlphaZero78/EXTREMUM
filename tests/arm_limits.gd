extends SceneTree
## Offline motion bounds in bind-frame coordinates. Use sampled *relative*
## rotations to catch twist as well as backwards flexion and one-frame flips.
const Figure=preload("res://world/people/figure.gd")
const Coach=preload("res://world/people/carriage_cast.gd")
const Life=preload("res://world/life.gd")
const Uniform=preload("res://world/people/uniform.res")
const Endpoints=preload("res://world/people/admission_cast.gd")
const FPS=60
const DURATION=17
var report={}
var recent={}
var samples=0
var catches=[]
var totals={}
var stage=Node3D.new()
var camera=Camera3D.new()
var material=ShaderMaterial.new()

func _initialize():
	call_deferred("run")

func peak(row:Dictionary,what:String,value:float,t:float):
	if not row.has(what) or row[what][0]<value:row[what]=[value,t]

func inspect(who:String,body:Skeleton3D,t:float):
	samples+=1
	for arm in 2:
		var j=10+3*arm
		var name_id=who+("/R" if arm else "/L")
		if not report.has(name_id):report[name_id]={}
		var entry=report[name_id]
		var root_pose=body.get_bone_global_pose(1).affine_inverse()
		var shoulder=root_pose*body.get_bone_global_pose(j)
		var elbow=root_pose*body.get_bone_global_pose(j+1)
		var hand=root_pose*body.get_bone_global_pose(j+2)
		var upper_segment=elbow.origin-shoulder.origin
		var lower_segment=hand.origin-elbow.origin
		var u=upper_segment.normalized()
		var v=lower_segment.normalized()
		var fingers=Vector3(.0,-1.,-.145).normalized()
		if who.begins_with("office"):fingers=Vector3.DOWN
		var palm=(hand.basis*fingers).normalized()
		var wrist=body.get_bone_pose_rotation(j+2)
		var axial=body._twist(wrist,body.get_bone_rest(j+2).origin.normalized())
		peak(entry,"wrist",rad_to_deg(wrist.angle_to(Quaternion.IDENTITY)),t)
		peak(entry,"bend",rad_to_deg(v.angle_to(palm)),t)
		peak(entry,"axial",absf(rad_to_deg(axial)),t)
		peak(entry,"flex",rad_to_deg(u.angle_to(v)),t)
		peak(entry,"shoulder",rad_to_deg(body.get_bone_pose_rotation(j).angle_to(Quaternion.IDENTITY)),t)
		var expected=Vector2(body.get_bone_rest(j+1).origin.length(),body.get_bone_rest(j+2).origin.length())
		var actual=Vector2(upper_segment.length(),lower_segment.length())
		peak(entry,"length_error_mm",1000.*expected.distance_to(actual),t)
		var p=hand.origin+hand.basis*Vector3(.0,-.081,-.014)
		# Separation of the glove centre from the expanded torso envelope.
		var clearance=Vector2(p.x/.223,p.z/.22).length()
		peak(entry,"palm_body",maxf(0.,1.-clearance) if p.y<.295 and p.y>-.38 else 0.,t)
		var prev=recent.get(name_id,[])
		var joints=[]
		for i in range(j,j+3):joints.append(body.get_bone_pose_rotation(i))
		if prev.size()==3:
			for n in 3:peak(entry,["step_shoulder","step_elbow","step_wrist"][n],rad_to_deg(prev[n].angle_to(joints[n])),t)
		recent[name_id]=joints

func work():
	for idx in Life.DUTY.size()+Life.CITIZENS.size()+1:
		var moving=idx>=Life.DUTY.size()
		var row=["keeper"] if idx==Life.DUTY.size() else Life.DUTY[idx] if not moving else [Life.CITIZENS[idx-Life.DUTY.size()-1]]
		var body=Figure.new()
		stage.add_child(body)
		body.equip(idx,row[0],Uniform,material,1.,1.16,Vector4.ONE)
		body.layer=1
		body.idle_kind=0 if moving else row[7]
		var ident=("walk" if moving else "street")+str(idx)+"/"+row[0]
		for i in (FPS*(6 if moving else DURATION)):
			var t=i/float(FPS)
			var intensity=smoothstep(.0,.72,t)*(1.-smoothstep(4.37,5.81,t)) if moving else .0
			body.pose(fposmod(t*.972,.998),intensity,t,.31+.29*sin(2.*t))
			inspect(ident,body,t)

func cabin():
	var coach=Coach.new()
	stage.add_child(coach)
	coach.prepare({},camera)
	for row in coach.cast:
		var body=row.body
		body.layer=1
		for i in FPS*DURATION:
			coach.elapsed=float(i)/FPS
			coach._animate(row)
			inspect("coach"+str(row.index)+"/"+row.idle,body,coach.elapsed)

func desk():
	var counter=Endpoints.new()
	stage.add_child(counter)
	counter.prepare({},camera)
	counter.layer=1
	for i in FPS*14+1:
		counter.elapsed=i/float(FPS)
		counter._perform()
		for p in counter.actors:inspect("office/"+p.costume,p,counter.elapsed)

func run():
	root.add_child(stage)
	stage.add_child(camera)
	var args=OS.get_cmdline_user_args()
	if not "--desk-only" in args:
		work()
		cabin()
	if "--desk" in args or "--desk-only" in args:desk()
	var id="start" if args.is_empty() else args[0]
	var path="res://.work/logs/arm-metrics-"+id+".json"
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	for label in report:
		var row=report[label]
		for what in row:
			if not totals.has(what) or totals[what][0]<row[what][0]:
				totals[what]=[row[what][0],label,row[what][1]]
		if row.bend[0]>63. or row.wrist[0]>68. or row.step_wrist[0]>11. or row.step_elbow[0]>9. or row.length_error_mm[0]>.03:
			catches.append(label)
	for what in totals:print(what,"  %.3f   %s   t=%.3f"%totals[what])
	print("Arm poses ",samples," sides ",report.size()," flagged ",catches.size()," file ",path)
	quit(1 if "--strict" in args and not catches.is_empty() else 0)
