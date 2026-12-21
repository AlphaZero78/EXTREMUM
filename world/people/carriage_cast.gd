extends Node3D
## Northern line, coach 216. The parent supplies the camera and controls
## visibility. All seating coordinates remain in the coach's local frame.
## The platform and the interior use the same skeleton and head interface.
const Figure=preload("res://world/people/figure.gd")
const Uniform=preload("res://world/people/uniform.res")
const Fabric=preload("res://world/people/wool.gdshader")
const FLOOR_Y=1.817
const SEAT_Y=2.277
const SEAT_X=1.201
const SEAT_Z=.984
const PELVIS_ABOVE_SEAT=.098
const SHOULDER_PIVOT=Vector3(0.,1.152,0.)
# Chair, coach side, pattern, physical height ratio, idle movement and dye.
const OCCUPANTS=[
	[3,1,"farewell",.952,"wave",Vector3(1.,1.,1.)],
	[4,1,"reader",1.010,"read",Vector3(1.,1.,1.)],
	[3,-1,"post",.937,"talk",Vector3(1.,1.,1.)],
	[4,-1,"pupil",.884,"books",Vector3(1.,1.,1.)],
	[1,1,"porter",1.022,"window",Vector3(1.,1.,1.)],
	[6,1,"quarry",.981,"rest",Vector3(1.,1.,1.)],
	[2,-1,"quarry",1.035,"listen",Vector3(.74,1.04,.73)],
	[5,-1,"porter",.987,"talk",Vector3(.57,.81,1.13)],
	[7,-1,"post",.965,"window",Vector3(1.23,.72,.91)],
]
var cam:Camera3D
var cloth:ShaderMaterial
var cast:Array=[]
var meshes={}
var elapsed=.0
var visible_count=0
var near_count=0
var middle_count=0

func prepare(city_people,camera:Camera3D) -> void:
	cam=camera
	if not cast.is_empty():return
	# Interior clothing uses the same light response and fabric weave, with
	# snow and outside gusts disabled without modifying the town material.
	cloth=ShaderMaterial.new()
	cloth.shader=Fabric
	if city_people and city_people.material:
		cloth.set_shader_parameter("grit",city_people.material.get_shader_parameter("grit"))
	for i in OCCUPANTS.size():
		var row=OCCUPANTS[i]
		var seat:int=row[0]
		var side:float=row[1]
		var facing=1. if seat%2==0 else -1.
		var hue:Vector3=row[5]
		var coat="coach_"+row[2]
		var person=Figure.new()
		add_child(person)
		person.equip(70+i,coat,Uniform,cloth,row[3],1.,Vector4(hue.x,hue.y,hue.z,fposmod(.31+i*.6483,1.)))
		if i>=6:person.portrait_id=["coach_listener","coach_story","coach_window"][i-6]
		person.rotation.y=-PI*.5*facing
		person.position=Vector3((seat-3.5)*SEAT_X-.055*facing,SEAT_Y-(.9-PELVIS_ABOVE_SEAT)*person.height,side*SEAT_Z)
		person.visible=false
		_seat(person,i)
		cast.append({"body":person,"window":side*facing,"idle":row[4],"index":i,
			"tempo":.964+.073*sin(i*83.1),"last":-100.,"priority":.0})

func _seat(person,index:int) -> void:
	# A seated femur nearly parallels the cushion. Fit the distance from knee
	# to deck by adjusting the ankle's rest offset, leaving the boots unscaled.
	# Graduated shin weights in the seated patterns span the difference.
	var floor_local=.90-PELVIS_ABOVE_SEAT-(SEAT_Y-FLOOR_Y)/person.height
	for i in 2:
		var s=-1. if i==0 else 1.
		var id=Figure.FEET[i]
		var offset=sin(.37+index*3.831+s*1.837)
		var thigh=1.499+.014*offset
		var joint=Quaternion(Vector3.RIGHT,thigh)
		var knee=Vector3(.101*s,.90,0.)+joint*Vector3(.006*s,-.412,-.009)
		var ankle=Vector3(.107*s,floor_local+Figure.ANKLE,-.406+.034*offset)
		var down=knee.y-ankle.y
		var dz=ankle.z-knee.z
		var length=sqrt(down*down+dz*dz-.011*.011)
		var pitch=atan2(-dz,down)+atan2(.011,length)
		var lower=Quaternion(Vector3.RIGHT,pitch)
		person.set_bone_pose_rotation(id,joint)
		person.set_bone_pose_rotation(id+1,joint.inverse()*lower)
		person.set_bone_pose_position(id+2,Vector3(.0,-length,.011))
		person.set_bone_pose_rotation(id+2,lower.inverse()*Quaternion(Vector3.UP,-s*(.076+.053*offset)))
		person.boots[i]=ankle-Vector3.UP*Figure.ANKLE
		person.planted[i]=true

func _arm(person,id:int,spine:Quaternion,wrist:Vector3,orientation:Basis) -> void:
	var s=-1. if id==10 else 1.
	var rising=smoothstep(1.176,1.48,wrist.y)
	var paper=person.costume=="coach_reader" or (person.costume=="coach_farewell" and id==13)
	# Support the page slightly wider at the elbows. Hands remain fitted
	# to the identical page frame, including throughout its return sweep.
	var reach=.84 if paper else .365-.142*rising
	var pole=Vector3(s*reach,-1.03,.538-.32*rising)
	person.reach_arm(id,spine,wrist,orientation.get_rotation_quaternion(),pole)

func _grip(s:float) -> Basis:
	# Same axes as paper_grip() in gloves.py. The tips and the thumb sit
	# either side of the paper. Moving one page frame keeps both hands on it.
	var st=sin(.42)
	var ct=cos(.42)
	var sp=sin(.19)
	var cp=cos(.19)
	return Basis(Vector3(st,0.,-s*ct),Vector3(s*ct*cp,-sp,st*cp),
			Vector3(-s*ct*sp,-cp,-st*sp))

func _lap_hand(s:float,angle:float,tilt:float) -> Basis:
	# Palm down. The wrist is a little higher than the knuckles.
	var back=Vector3(.345,s,-.11).normalized()
	var inward=Vector3(s*sin(angle),tilt,cos(angle)).normalized()
	var edge=back.cross(inward).normalized()
	return Basis(back,edge.cross(back).normalized(),edge)

func _animate(row:Dictionary) -> void:
	var person=row.body
	var t=elapsed*row.tempo
	var phase=row.index*1.937
	var outside:float=row.window
	var breathe=sin(t*1.63+phase)
	var small=sin(t*.87+phase)
	var glance=sin(t*.67+phase+.5)
	var attention=smoothstep(.09,.92,glance)
	var speaking=.5+.5*sin(t*1.19+phase+.32*cos(t*.34+phase))
	var offer=pow(speaking,3.)*(.57+.43*smoothstep(-.8,.5,sin(.64*t+phase)))
	var tilt=-.081+.021*small
	var yaw=.12*small
	var roll=.047*glance
	var lean=-.069-.012*breathe
	# The cushion and both boots are fixed. Let the thorax approach the
	# letter or the window while the arms still land on their own targets.
	var brace=.0
	var eyes=Vector2.ZERO
	var left=Vector3(-.168,1.184+.002*small,-.203)
	var right=Vector3(.164,1.181+.002*breathe,-.204)
	var turn_l=_lap_hand(-1.,.54,.108)
	var turn_r=_lap_hand(1.,.52,.14)
	match row.idle:
		"wave":
			# Recognition, a little pause, then two small waves. The wrist
			# leads on the return to the knee rather than retracing the lift.
			var cycle=sin(.62*t+.51+.103*sin(.73*t))
			var look=smoothstep(-.79,-.12,sin(.62*t+.78))
			var wave=smoothstep(.013,.83,cycle)
			var salute=sin(5.1*t+.4+.36*sin(1.84*t))*smoothstep(.64,.92,cycle)
			yaw=-outside*(.14+1.089*look+.049*small)
			tilt=lerpf(-.285,-.038,look)+.022*small
			roll=.054*small+.024*salute
			lean=-.059-.012*breathe-.038*look
			brace=-.042*outside*look
			eyes=Vector2(outside*.85*look,-1.61*(1.-look))
			var lift=wave*(1.-wave)
			left=Vector3(-.184,1.081,-.248).lerp(
					Vector3(-.343+.009*salute,1.447+.009*breathe,-.282+.023*salute),wave)
			left+=Vector3(-.116,.027,-.228)*lift
			# Lift the fingers first. As the elbow rises, open the palm
			# toward the window. Interpolating the entire rotation in
			# one step used to wind the cuff around the wrist.
			var long_axis=(-turn_l.y).lerp(Vector3(-.142+.142*salute,.977,-.179-.071*salute),wave)
			long_axis+=Vector3(-.51,.0,-.83)*lift
			var opening=turn_l.x.lerp(Vector3(-.669,.014,-.776),wave)
			turn_l=person._hand_frame(long_axis,opening,-1.)
			var envelope=Basis(Vector3.BACK,.116+.012*breathe)*Basis(Vector3.RIGHT,-.74+.026*small)
			right=Vector3(.004,1.169+.006*breathe,-.364)+envelope*Vector3(.184,-.047,.042)
			turn_r=envelope*_grip(1.)
		"read":
			# Read each line with a brief return sweep. The head settles on
			# the next line, then turns to the glass when the train moves.
			var peer=smoothstep(.64,.94,sin(.56*t-.84))
			var dip=.006*breathe+.009*attention
			var sway=.004*small
			var line=fposmod(t*.534,.999)
			var scan=smoothstep(.02,.88,line)-smoothstep(.88,.999,line)
			yaw=-outside*.738*peer+.029*small+.037*(scan-.5)
			tilt=-.351+.267*peer-.021*offer
			lean=-.152+.095*peer-.012*breathe
			brace=.026*small-.017*peer*outside
			eyes=Vector2((scan-.5)*2.07,-1.74*(1.-peer))
			var page=Basis(Vector3.BACK,-.038+.017*small)*Basis(Vector3.RIGHT,-.481+.024*breathe)
			var centre=Vector3(sway,1.269+dip,-.394+.012*peer)
			left=centre+page*Vector3(-.196,-.047,.042)
			right=centre+page*Vector3(.196,-.047,.042)
			turn_l=page*_grip(-1.)
			turn_r=page*_grip(1.)
		"talk":
			var nod=pow(.5+.5*cos(t*2.97+phase),5.)
			tilt=-.021-.073*nod
			yaw=.063*small+.113*outside
			right+=Vector3(.012,.126,-.086)*offer
			turn_r=turn_r.slerp(Basis.from_euler(Vector3(1.812,.612,.046)),offer)
			roll=.026*small-.023*offer
			brace=.046*outside+.018*small-.029*offer
			eyes=Vector2(-outside*.51,-.35*nod)
		"listen":
			tilt=-.044-.122*pow(.5+.5*sin(2.37*t),4.)
			yaw=-.18*outside*small
			lean=.041-.013*breathe
			brace=.041*outside
			left.y-=.004
			right.y-=.003
		"books":
			tilt=-.29+.243*attention+.035*small
			yaw=-outside*(.094+.693*attention)
			lean=-.123-.016*breathe+.039*attention
			brace=.039*outside*attention-.021
			right+=Vector3(-.027,.012,-.019)*offer
			left+=Vector3(.032,-.023,-.026)
			right+=Vector3(-.023,-.022,-.032)
			eyes=Vector2(.7*small,-1.33*(1.-attention))
		"window":
			yaw=-outside*(.74+.416*attention+.112*small)
			tilt=-.07+.113*small
			eyes=Vector2(1.1*outside,.117*breathe)
			brace=-outside*(.063+.045*attention)
		"rest":
			tilt=-.224-.117*attention
			roll=.132*small
			lean=.086-.016*breathe
			brace=.061*outside+.018*small
			left.y-=.005
			right.y-=.004
			eyes=Vector2(.3*small,-1.41)
	var spine=Quaternion.from_euler(Vector3(lean,yaw*.153+.013*small,brace+.008*breathe+.009*small))
	person.set_bone_pose_rotation(1,spine)
	person.set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(-lean*.41+tilt*.32,.274*yaw,.28*roll-.361*brace)))
	person.set_bone_pose_rotation(3,Quaternion.from_euler(Vector3(.68*tilt-.01*breathe,.56*yaw,.72*roll)))
	person.eye_focus(eyes,t)
	if person.layer==0:
		match row.idle:
			"wave":
				var recognition=smoothstep(-.48,.7,sin(.64*t+.56))
				person.expression(1.092*recognition-.174,.291+.42*recognition,.054+.239*recognition)
			"read":person.expression(-.26+.26*attention,.26+.369*attention,.021+.063*absf(small))
			"talk":person.expression(.24+.57*small,.42*offer,.16+.71*absf(sin(6.42*t+small)))
			"listen":person.expression(.26+.14*small,.61*attention,.048)
			_:person.expression(.15*small,.23*breathe,.035+.031*breathe)
	# These offsets follow the top of the bound objects, not the top
	# of the sitter's knees. Keep natural breathing in the free hand.
	match person.costume:
		"coach_pupil":
			left.y-=.026
			right.y-=.014
		"coach_post","coach_porter":
			left.y-=.018
			right.y+=.004
		"coach_quarry":
			left.y-=.019
			right.y-=.005
	_arm(person,10,spine,left,turn_l)
	_arm(person,13,spine,right,turn_r)

func _uniform(role:String,detail:int) -> ArrayMesh:
	var key=role+"_"+str(detail)
	if not meshes.has(key):meshes[key]=load("res://world/people/"+key+".res")
	return meshes[key]

func _nearer(a:Dictionary,b:Dictionary) -> bool:
	return a.priority<b.priority

# The seat backs occupy two narrow strips, leaving the aisle and windows
# completely open. A segment through the solid interior of a backrest may
# lower detail on the far side. Never cull a passenger on this estimate.
static func _behind_back(eye:Vector3,point:Vector3)->bool:
	var vector=point-eye
	if absf(vector.x)<1.13:return false
	for j in 8:
		var face=1. if j%2==0 else -1.
		var plane=(j-3.5)*SEAT_X-.285*face
		var t=(plane-eye.x-.087*face*(eye.y-2.717))/(vector.x+.087*face*vector.y)
		if t<=.043 or t>=.926:continue
		var height=eye.y+t*vector.y
		if height<2.337 or height>3.114:continue
		if absf(absf(eye.z+t*vector.z)-SEAT_Z)<.327:return true
	return false

func advance(dt:float,quality:int,inspect:bool) -> void:
	if not is_visible_in_tree() or not is_instance_valid(cam):return
	elapsed+=clampf(dt,.0,.17)
	visible_count=0
	near_count=0
	middle_count=0
	var here=to_local(cam.global_position)
	var half_fov=maxf(.146,tan(deg_to_rad(cam.fov*.5)))
	var q=clampi(quality,0,2)
	var range_end=25.+q*8.
	var near_range=(5.7 if inspect else 3.47)+.81*q
	var mid_range=12.+2.5*q
	var near_budget=(2+q) if inspect else 1+q
	var middle_budget=4+q*2
	var sorted:Array=[]
	for row in cast:
		var person=row.body
		var chest=person.position+Vector3.UP*(1.313*person.height)
		var distance=chest.distance_to(here)
		if distance>range_end:
			person.visible=false
			continue
		var centre=to_global(chest)
		if not cam.is_position_in_frustum(centre) and not cam.is_position_in_frustum(centre+Vector3.UP*.329) and not cam.is_position_in_frustum(centre-Vector3.UP*.315):
			person.visible=false
			continue
		row.distance=distance
		var opposite=absf(here.z)>1.5 and here.z*chest.z<0.
		# A 59 degree shot through the carriage previously rendered four
		# entire sets of close eyelashes, fingernails and stitching, even
		# for figures behind seats. Keep the same near detail for dialogue,
		# window close-ups and anyone occupying a meaningful part of frame.
		var talking=person.line_time>=.0
		var screened=inspect and not talking and distance>1.7 and absf(here.z)<1.47 and _behind_back(here,chest) and _behind_back(here,chest+Vector3.UP*(.286*person.height))
		var metres=distance*half_fov/person.height
		var small=metres>(1.664 if person.layer==0 else 1.445)
		row.in_focus=talking or (not screened and not small)
		row.priority=distance+(3.6 if opposite else .0)+(.0 if person.layer==0 else .19)+(1.82 if screened else .0)-(12. if talking else .0)
		sorted.append(row)
	sorted.sort_custom(_nearer)
	for row in sorted:
		var person=row.body
		var layer=2
		if row.in_focus and near_count<near_budget and row.distance<near_range:
			layer=0
			near_count+=1
		elif middle_count<middle_budget and row.distance<mid_range:
			layer=1
			middle_count+=1
		var changed=not person.visible or person.layer!=layer
		if person.layer!=layer:person.set_detail(layer,_uniform(person.costume,layer))
		person.visible=true
		visible_count+=1
		if changed or layer==0 or (layer==1 and elapsed-row.last>.071):
			_animate(row)
			row.last=elapsed
