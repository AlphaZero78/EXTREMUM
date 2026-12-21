extends Skeleton3D
## The uniform and the two portrait surfaces share 16 joints and one
## bind pose. Beyond the medium view the small head belongs to the coat.
# A second layer lets the ceiling lamp draw shadows only from the
# saloon and its passengers. Keep layer one for the sun and cameras.
const CABIN_SHADOW=1<<12
const Articulation=preload("res://world/people/armature.gd")
static var portraits={}
const BONE_NAMES=["Pelvis","Spine","Neck","Head","HipL","KneeL","BootL","HipR","KneeR","BootR","ShoulderL","ElbowL","GloveL","ShoulderR","ElbowR","GloveR"]
const PARENTS=[-1,0,1,2,0,4,5,0,7,8,1,10,11,1,13,14]
# Ratios are relative to the shared bind skeleton. Scale at the skull
# joint, once, so hat, spectacles, strands and the distant face all follow.
# A young child retains much more head size than limb length. The shorter
# apprentices are adolescents, and the woman in the house wears the same
# jacket as the student but has her own adult proportions.
const CRANIUM={
	"admit_child":Vector3(1.102,1.143,1.107),
	"apprentice":Vector3(1.081,1.101,1.064),
	"coach_pupil":Vector3(1.091,1.105,1.072),
	"admit_clerk":Vector3(1.039,1.015,1.014),
	"admit_visitor":Vector3(1.021,.987,1.),
	"traveller":Vector3(1.054,1.041,1.028),
	"medic":Vector3(1.049,1.012,1.017),
	"parent":Vector3(1.052,1.028,1.024),
	"teacher":Vector3(1.032,1.008,1.013),
	"climber":Vector3(1.039,1.018,1.023),
	"keeper":Vector3(1.019,.987,1.),
	"foreman":Vector3(1.004,.992,1.),
	"stoker":Vector3(1.023,.975,1.),
	"technician":Vector3(1.012,.997,1.),
	"registrar":Vector3(1.038,1.015,1.02),
	"lodger":Vector3(1.071,1.045,1.038),
	"assistant":Vector3(1.035,1.018,1.014),
	"turner":Vector3(1.028,1.,1.013),
	"coach_farewell":Vector3(1.054,1.042,1.024),
	"coach_post":Vector3(1.048,1.029,1.026),
	"coach_reader":Vector3(1.018,.99,1.),
	"coach_porter":Vector3(1.019,1.009,1.012),
	"coach_quarry":Vector3(1.022,1.,1.01),
	"coach_window":Vector3(1.048,1.021,1.019),
	"coach_story":Vector3(1.016,1.,1.),
	"coach_listener":Vector3(1.043,1.011,1.015)
}
const THIGH=0.41210
const SHIN=0.39115
const ANKLE=0.097
const FEET=[4,7]
const ARMS=[10,13]
var body_mesh=MeshInstance3D.new()
var head_mesh:MeshInstance3D
var face_seed=0.
var lip_origin=Vector3(0.,.002,-.119)
var breath_cycle=.0
var breath_id=-1
var features=preload("res://world/people/features.gd").new()
var silhouette:MeshInstance3D
var costume=""
var portrait_id=""
var period=1.16
var height=1.
var layer=-1
var pulse=.0
var idle_kind=0
var work_device:Node3D
var work_anchor:Node3D
var work_arm:MeshInstance3D
var work_contact=Vector3.ZERO
var work_action=""
var tool_hand=-1
var work_bend=.0
var work_slope=.0
var gesture=.0
var pass_book=.0
var left_ground=.0
var right_ground=.0
var planted=[false,false]
var boots=[Vector3.ZERO,Vector3.ZERO]
var marching=false
var gaze=.0
var elevation=.0
# The legs support the pelvis, not the other way round. Foot spacing is
# measured between boot centres, independent of the top of the coat.
var stance_width=.108
var toe_out=.098
var rest_foot=.0
var coat_load=.0
var case_load=.0
var lateral_load=.0
var relaxed_arm=.0
var carrying_angle=.0
var stance_twist=.0
var foot_forward=.0
var lower_back=.0
var swing_gain=1.
var step_width=.076

func fit_stance(index:int):
	# Carrying side and habits are stable per person on this shift. There
	# is no random walk at rest. Values refer to the 1.76 m bind body.
	var pack=costume in ["traveller","climber"]
	var case=costume in ["parent","technician"]
	var slight=costume in ["medic","teacher","apprentice","traveller","parent"]
	var broad=costume in ["stoker","foreman","technician"]
	var young=costume=="apprentice"
	var variant=sin(1.821*index+1.45)
	stance_width=(.129 if broad else (.094 if slight else .11))+.007*variant
	toe_out=(.145 if broad else (.066 if young else .104))+.022*variant
	step_width=.082 if broad else (.068 if slight else .074)
	rest_foot=1. if variant>.0 else -1.
	coat_load=(1. if costume=="traveller" else .807) if pack else .0
	case_load=(1. if costume=="technician" else .836) if case else .0
	lateral_load=-.013*case_load-.008*coat_load
	relaxed_arm=(-.048 if slight else (.006 if broad else -.026))+.005*variant
	carrying_angle=1. if costume=="keeper" else .52 if young else .0
	stance_twist=variant*.043+.025*carrying_angle
	foot_forward=.047+.045*absf(variant)+.027*case_load
	lower_back=-.075*coat_load-.033*case_load-(.037 if costume=="foreman" else .0)
	swing_gain=(.848 if broad else 1.)-.139*coat_load-.165*case_load


func equip(index:int,role:String,skin:Skin,mat:Material,scale_y:float,pace:float,dye:Vector4):
	name="Resident_%02d_%s"%[index,role]
	costume=role
	fit_stance(index)
	portrait_id=role
	height=scale_y
	period=pace
	pulse=index*5.69314+1.4
	face_seed=fposmod(pulse*.713,.974)
	features.configure(face_seed,role)
	gesture=0.78+fposmod(index*2.461,.42)
	var points:PackedVector3Array=skin.get_meta("joint_origins")
	for id in BONE_NAMES.size():
		add_bone(BONE_NAMES[id])
		var parent=PARENTS[id]
		var delta=points[id]
		if parent>=0:
			set_bone_parent(id,parent)
			delta-=points[parent]
		set_bone_rest(id,Transform3D(Basis.IDENTITY,delta))
	var extended=Articulation.attach(self,skin)
	reset_bone_poses()
	body_mesh.name="Uniform"
	if role.begins_with("coach_"):body_mesh.layers|=CABIN_SHADOW
	add_child(body_mesh)
	body_mesh.skeleton=NodePath("..")
	body_mesh.skin=extended
	body_mesh.material_override=mat
	body_mesh.custom_aabb=AABB(Vector3(-.83,-.24,-1.1),Vector3(1.66,2.33,2.08))
	body_mesh.set_instance_shader_parameter("dye",dye)
	scale=Vector3.ONE*height

func set_detail(lod:int,uniform:Mesh):
	layer=lod
	var skull:Vector3=CRANIUM.get(portrait_id,Vector3.ONE)
	set_bone_pose_scale(3,skull)
	body_mesh.mesh=uniform
	if lod<2:
		if head_mesh==null:
			head_mesh=MeshInstance3D.new()
			head_mesh.name="Portrait"
			head_mesh.layers=body_mesh.layers
			add_child(head_mesh)
			head_mesh.skeleton=NodePath("..")
			head_mesh.skin=body_mesh.skin
			head_mesh.custom_aabb=body_mesh.custom_aabb
		var part=portrait_id+"_"+str(lod)
		if not portraits.has(part):portraits[part]=load("res://world/people/heads/"+part+".res")
		head_mesh.mesh=portraits[part]
		lip_origin=head_mesh.mesh.get_meta("breath_origin",Vector3(.0,.002,-.119))
		head_mesh.visible=true
		head_mesh.set_instance_shader_parameter("blink",0.)
		head_mesh.set_instance_shader_parameter("eye_target",Vector2.ZERO)
		head_mesh.set_instance_shader_parameter("expression",Vector3.ZERO)
		for channel in ["eyelids","accents","labial"]:
			head_mesh.set_instance_shader_parameter(channel,Vector4.ZERO)
	elif head_mesh:head_mesh.visible=false
	# Keep eyelashes, welts, fingers and fasteners in the visible surface.
	# Only the middle-distance silhouette is needed for the light passes.
	if lod==0 and silhouette==null:
		silhouette=MeshInstance3D.new()
		silhouette.name="Silhouette"
		silhouette.layers=body_mesh.layers
		silhouette.mesh=load("res://world/people/"+costume+"_1.res")
		silhouette.custom_aabb=body_mesh.custom_aabb
		silhouette.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		add_child(silhouette)
		silhouette.skeleton=NodePath("..")
		silhouette.skin=body_mesh.skin
	if silhouette:silhouette.visible=lod==0
	body_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if lod==1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func eye_focus(offset:Vector2,seconds:=.0):
	if layer!=0:return
	idle_look=offset
	features.focus(offset,seconds)
	head_mesh.set_instance_shader_parameter("eye_target",features.look)
	head_mesh.set_instance_shader_parameter("blink",features.blink)

# The track contains aperture, lip roundness and closure, sampled at
# 40 Hz from each finished performance. Scripted phrase timing remains
# available for editorial previews and unvoiced development dialogue.
var mouth=PackedByteArray()
var articulation=Vector3.ZERO
func voice_track(track:PackedByteArray,duration:float):
	mouth=track
	line_end=duration
	line_time=.0
	phrases.clear()

func pose_sample(t:float)->Vector3:
	if mouth.is_empty() or t<.0 or t>=line_end:return Vector3.ZERO
	var p=clampf(t*40.,.0,mouth.size()/3.-1.)
	var a=3*int(p)
	var b=mini(a+3,mouth.size()-3)
	return Vector3(mouth[a],mouth[a+1],mouth[a+2]).lerp(Vector3(mouth[b],mouth[b+1],mouth[b+2]),p-floorf(p))/255.

var listener=Vector3.ZERO
var line_time=-1.
var line_mood=0.
var phrases=PackedVector3Array()
var line_end=0.
var pickup=.0
var idle_look=Vector2.ZERO
var gaze_release=-1.
var out_neck=Quaternion.IDENTITY
var out_head=Quaternion.IDENTITY
var out_viseme=Vector3.ZERO
var out_eye=Vector2.ZERO
var last_amount=Vector3.ZERO
func begin_line(text:String,emotion:float):
	pickup=.4 if line_time>0. else 0.
	line_time=0.
	gaze_release=-1.
	line_mood=emotion
	mouth=PackedByteArray()
	phrases.clear()
	line_end=.46-pickup*.53
	var beats=0
	for letter in text:
		if letter in ["…","。","！","？","，","、","；"," "]:
			line_end+=.205 if letter in ["，","、"] else .38
			beats=0
			continue
		if letter in ["“","”","「","」","《","》"]:continue
		var weight=.82+.18*sin(5.31*phrases.size()+pulse)
		var dt=.186+.048*cos(1.2*beats+.63*pulse)
		var amplitude=weight*(.91 if beats==0 else .72)
		phrases.append(Vector3(line_end,dt,amplitude))
		line_end+=dt
		beats+=1

func end_line():
	if line_time>=.0 and layer==0:
		out_neck=get_bone_pose_rotation(2)
		out_head=get_bone_pose_rotation(3)
		out_eye=features.look
		out_viseme=last_amount
		gaze_release=.0
	line_time=-1.
	mouth=PackedByteArray()
	articulation=Vector3.ZERO
	phrases.clear()

func reply_axes(defaults:Vector3)->Vector3:
	var t=line_time
	var fade_in=smoothstep(.0,.51,t+pickup)
	var speaking=fade_in*(1.-smoothstep(line_end,line_end+.29,t))
	var reply=Vector3.ZERO
	for part in phrases:
		if part.x>t:break
		if part.x+part.y*1.39<t:continue
		var u=clampf((t-part.x)/part.y,.0,1.39)
		var a=smoothstep(.0,.43,u)*(1.-smoothstep(.51,1.39,u))
		reply.z=maxf(reply.z,part.z*a)
	if not mouth.is_empty():
		articulation=pose_sample(t)
		reply.z=articulation.x
		fade_in=smoothstep(.0,.062,t+pickup)
	# Solve for the listener in chest space. Relative rotation from an
	# existing idle (especially looking out of a window) can leave the
	# eyes off target by a quarter turn. Never disturb an anchored hand.
	var focus=to_local(listener)
	var spine=get_bone_global_pose(1)
	var head=get_bone_global_pose(3)
	var local=spine.basis.inverse()*(focus-head.origin)-Vector3.UP*.073
	var yaw=clampf(atan2(-local.x,-local.z),-1.421,1.421)
	var pitch=clampf(atan2(local.y,Vector2(local.x,local.z).length()),-.64,.66)
	var glance=sin(1.255*t+pulse*.173)
	var off=pow(maxf(.0,glance),9.)*.146
	var nod=sin(4.2*t+pulse)*.019*speaking-.052*exp(-38.*pow(t-.59,2.))
	var azimuth=yaw*(.821+.047*speaking-.446*off)+.029*glance
	var desired=Quaternion.from_euler(Vector3(.911*pitch+nod-off*.379,azimuth,.029*glance))
	# Cervical motion absorbs the larger angle. The top joint finishes
	# earlier, then settles while the speaker waits for an answer.
	var release=1.-smoothstep(line_end+.73,line_end+2.28,t)
	var neck_in=smoothstep(.052,.722,t+pickup)*release
	var head_in=smoothstep(.018,.583,t+pickup)*release
	var neck=get_bone_pose_rotation(2).slerp(Quaternion.IDENTITY.slerp(desired,.401),neck_in)
	var skull=get_bone_pose_rotation(3).slerp(Quaternion.IDENTITY.slerp(desired,.599),head_in)
	set_bone_pose_rotation(2,neck)
	set_bone_pose_rotation(3,skull)
	# Solve again after the neck pivot has changed the eye position.
	var ahead=get_bone_global_pose(3).affine_inverse()*focus-Vector3(.0,.076,-.118)
	var residual=Vector2(atan2(ahead.x,-ahead.z),atan2(ahead.y,Vector2(ahead.x,ahead.z).length()))*11.82
	var target=residual.limit_length(3.93)
	target+=Vector2(.107*sin(t*4.21+pulse),.127*glance-off*7.174)
	var u=smoothstep(.011,.157,t+pickup)*(1.-smoothstep(line_end+.63,line_end+1.857,t))
	var eyes=idle_look.lerp(target,u)
	if release>.0:eye_focus(eyes,t+2.18)
	var thinking=smoothstep(.18,.92,t)*(1.-smoothstep(1.02,2.13,t))
	reply.x=line_mood*(.84+.22*glance)+.085*glance
	reply.y=.12*glance+.285*thinking+.086*reply.z
	# Hold a closed mouth at the end of the line, even when the idle
	# gesture normally involves calling out across a busy platform.
	var rest=Vector3(defaults.x,defaults.y,minf(.052,defaults.z))
	return defaults.lerp(rest.lerp(reply,release),fade_in)

func expression(lips:float,brows:float,jaw:float):
	if layer!=0:return
	var amount=Vector3(lips,brows,jaw)
	if line_time>=0.:
		amount=reply_axes(amount)
	elif gaze_release>=.0:
		# A player can dismiss a line in the middle of a vowel. Return
		# smoothly to the ongoing performance instead of snapping back.
		var dt=get_process_delta_time()
		gaze_release+=clampf(dt,.001,.075)
		var r=smoothstep(.0,.453,gaze_release)
		set_bone_pose_rotation(2,out_neck.slerp(get_bone_pose_rotation(2),r))
		set_bone_pose_rotation(3,out_head.slerp(get_bone_pose_rotation(3),r))
		features.look=out_eye.lerp(features.look,smoothstep(.0,.18,gaze_release))
		head_mesh.set_instance_shader_parameter("eye_target",features.look)
		amount=out_viseme.lerp(amount,smoothstep(.0,.29,gaze_release))
		if r>=1.:gaze_release=-1.
	last_amount=amount
	var axis=get_bone_global_pose(3).basis.orthonormalized()
	head_mesh.set_instance_shader_parameter("up_axis",axis.y)
	head_mesh.set_instance_shader_parameter("side_axis",axis.x)
	head_mesh.set_instance_shader_parameter("expression",amount)
	features.perform(amount,line_time,line_end,line_mood)
	if line_time>=0. and not mouth.is_empty():
		features.labial.x=maxf(features.labial.x,articulation.z*.91)
		features.labial.z=articulation.y*.96
	head_mesh.set_instance_shader_parameter("eyelids",features.eyelids)
	head_mesh.set_instance_shader_parameter("accents",features.accents)
	head_mesh.set_instance_shader_parameter("labial",features.labial)

func _leg(id:int,ankle_y:float,z:float,pitch:float,drop:float):
	# Reach the ankle in the sagittal plane, bend toward the front of the
	# coat and remove thigh + calf rotation before pitching the sole.
	var down=.90-drop-ankle_y
	var dist=clampf(sqrt(down*down+z*z),.26,THIGH+SHIN-.00012)
	var alpha=atan2(-z,down)
	var bend=acos(clampf((dist*dist+THIGH*THIGH-SHIN*SHIN)/(2.*dist*THIGH),-1.,1.))
	var knee=acos(clampf((dist*dist-THIGH*THIGH-SHIN*SHIN)/(2.*THIGH*SHIN),-1.,1.))
	var top=alpha+bend-.02184
	var low=-knee+.04997
	set_bone_pose_rotation(id,Quaternion(Vector3.RIGHT,top))
	set_bone_pose_rotation(id+1,Quaternion(Vector3.RIGHT,low))
	set_bone_pose_rotation(id+2,Quaternion(Vector3.RIGHT,pitch-top-low))

func _feet(progress:float,move:float,drop:float):
	for side in 2:
		var t=fposmod(progress+side*.5,1.)
		var front=.0
		var lift=.0
		var z=.0
		var ground=left_ground if side==0 else right_ground
		if t<.56:
			# During stance the boot moves in model space by exactly the
			# amount the body translates. The point of contact stays planted.
			z=(t-.28)*period
			front=.128*(1.-smoothstep(.0,.102,t))-.313*smoothstep(.446,.56,t)
			lift=.073*maxf(0.,front)+.186*maxf(0.,-front)
		else:
			var u=(t-.56)/.44
			z=.28*period*cos(PI*u)+.047*sin(TAU*u)
			var turn=smoothstep(.16,.94,u)
			front=lerpf(-.313,.128,turn)-.121*sin(PI*u)
			lift=.11*pow(maxf(0.,sin(PI*u)),1.22)+lerpf(.058,.009,turn)
		var sign_x=-1. if side==0 else 1.
		var stance=sign_x*rest_foot*foot_forward*.64
		z=lerpf(stance,z,move)
		var ankle=ANKLE+ground+lift*move
		var hip=get_bone_pose_position(0)
		var weight=get_bone_pose_rotation(0)
		var across=lerpf(stance_width,step_width,move)
		var roll_x=sign_x*across-hip.x
		var target=weight.inverse()*Vector3(roll_x,.0,z)
		var offset=target.x-sign_x*.107
		var leg=FEET[side]
		var down=.90-drop-ankle
		var cant=atan2(offset,down)
		_leg(leg,ankle+down-sqrt(down*down+offset*offset),target.z,front*move,drop)
		# Bring the stepping foot beneath the body. Counter-rotate at
		# the ankle so a planted heel and toe still lie on the floor.
		var bank=Quaternion(Vector3.BACK,cant)
		var thigh=bank*get_bone_pose_rotation(leg)
		set_bone_pose_rotation(leg,thigh)
		var pointing=-sign_x*toe_out*(1.-.53*move)
		var sole=Quaternion(Vector3.UP,pointing)*Quaternion(Vector3.RIGHT,front*move)
		set_bone_pose_rotation(leg+2,(weight*thigh*get_bone_pose_rotation(leg+1)).inverse()*sole)
		var grounded=t<.52 and move>.88
		planted[side]=grounded
		boots[side]=Vector3(sign_x*across-.041*sin(pointing),ground+.005,z-.041*cos(pointing))

func _twist(rotation:Quaternion,axis:Vector3)->float:
	var spin=Vector3(rotation.x,rotation.y,rotation.z).dot(axis)
	if absf(spin)+absf(rotation.w)<.00001:return 0.
	return wrapf(2.*atan2(spin,rotation.w),-PI,PI)

func place_arm(id:int,spine:Quaternion,arm:Vector3,forearm:Vector3,orientation:Quaternion)->void:
	# Transport the palm frame *along the arm*. Aligning both bones to
	# independent world axes loses the hinge whenever the forearm turns up.
	var bind_upper=get_bone_rest(id+1).origin.normalized()
	var bind_lower=get_bone_rest(id+2).origin.normalized()
	var u=arm.normalized()
	var v=forearm.normalized()
	var first=Quaternion(spine*bind_upper,u)*spine
	var ref=(first*bind_lower).slide(u).normalized()
	var plane=v.slide(u)
	var flex=acos(clampf(u.dot(v),-1.,1.))
	var amount=smoothstep(.20,.94,flex)
	if plane.length_squared()>.00001:
		var angle=ref.signed_angle_to(plane.normalized(),u)
		var axial=clampf(angle*.82,-.941,.941)*amount
		first=Quaternion(u,axial)*first
	var natural=Quaternion(first*bind_lower,v)*first
	var roll=_twist(orientation*natural.inverse(),v)
	# Share the longitudinal spin between humerus and radius. Recompute
	# the hinge afterwards so the target positions remain invariant.
	var shoulder_share=clampf(roll*(.32-.19*amount),-.409,.409)
	first=(Quaternion(u,shoulder_share)*first).normalized()
	natural=(Quaternion(first*bind_lower,v)*first).normalized()
	roll=_twist(orientation*natural.inverse(),v)
	var second=(Quaternion(v,clampf(.91*roll,-1.72,1.72))*natural).normalized()
	_commit_arm(id,(spine.inverse()*first).normalized(),(first.inverse()*natural).normalized(),
			(first.inverse()*second).normalized(),(second.inverse()*orientation).normalized())

func _commit_arm(id:int,upper:Quaternion,hinge:Quaternion,fore:Quaternion,palm:Quaternion)->void:
	set_bone_pose_rotation(id,upper)
	set_bone_pose_rotation(id+1,fore)
	set_bone_pose_rotation(id+2,palm)
	if layer<2:Articulation.frames(self,id,upper,hinge,fore,palm)

func reach_arm(id:int,spine:Quaternion,point:Vector3,hand:Quaternion,pole:Vector3)->void:
	# point and pole are in skeleton space. A softly biased pole chooses
	# a single elbow on the circle of exact two-link solutions.
	var root=get_bone_rest(1).origin+get_bone_rest(0).origin
	var shoulder=root+spine*get_bone_pose_position(id)
	var a=get_bone_rest(id+1).origin.length()
	var b=get_bone_rest(id+2).origin.length()
	var delta=point-shoulder
	var ray=delta.normalized()
	var distance=clampf(delta.length(),absf(a-b)+.018,a+b-.0013)
	var along=(a*a-b*b+distance*distance)/(2.*distance)
	var radius=sqrt(maxf(0.,a*a-along*along))
	var bias=pole.slide(ray)
	if bias.length_squared()<.0001:bias=Vector3.RIGHT.slide(ray)
	var upper=ray*along+bias.normalized()*radius
	place_arm(id,spine,upper,ray*distance-upper,hand)

func _hand_frame(axis:Vector3,inside:Vector3,sign_x:float)->Basis:
	var y=-axis.normalized()
	var x=-sign_x*inside.slide(y).normalized()
	return Basis(x,y,x.cross(y))

func _gesture(side:int,move:float,phase:float,t:float,wind:float):
	var s=-1. if side==0 else 1.
	var id=ARMS[side]
	var spine=get_bone_pose_rotation(1)
	var pivot=Vector3(.0,1.152,.0)
	var swing=.331*s*cos(phase-.238)*move*swing_gain
	var shift=sin(t*.85+pulse+side)
	var still=1.-move
	var offer=pow(.5+.5*sin(t*.83+pulse),3.)*gesture*still
	var raised=.0
	var out=relaxed_arm+.018*move+.005*shift
	var elbow=.106+.122*move+.025*shift
	var wrist=-.065
	var swivel=.0
	var turn=.0
	var lateral=-s*.041
	if not work_action.is_empty() and side==tool_hand:
		# Both the grip and lever share a world-space contact. Undo pelvis
		# sway before using the arm solver, preserving the glove's orientation.
		var grip=_hand_frame(Vector3(-.042*s,work_slope,-1.),Vector3(-s*.39,-1.,.06),s)
		var pose0=get_bone_pose_rotation(0).inverse()
		var wrist_target=work_contact-grip*Vector3(-s*.018,-.093,-.008)
		var at=get_bone_rest(0).origin+pose0*(wrist_target-get_bone_pose_position(0))
		reach_arm(id,spine,at,pose0*grip.get_rotation_quaternion(),Vector3(s*.385,-1.,.178))
		return
	if side==1 and costume in ["parent","technician"]:
		# A load hangs vertically even when the body pitches into the wind.
		swing*=.18
		out=.045+.007*shift
		elbow=.038
		wrist=-swing-elbow+.042*shift
		turn=-spine.get_euler().y
	elif side==0 and costume in ["keeper","apprentice"]:
		# Carry the board in front of the body. Both the paper and its
		# pinch move with the hand and share the same point of support.
		var p=Vector3(-.169-.027*move,1.146+.038*offer+.013*shift-.095*move,
			-.413+.065*move-.028*offer+.017*swing)
		var palm=Quaternion.from_euler(Vector3(1.23+.121*offer-.085*move,-.37-.038*shift,-.043))
		if pass_book>.0:
			p=p.lerp(Vector3(-.151,1.387+.007*shift,-.446),pass_book)
			palm=palm.slerp(Quaternion.from_euler(Vector3(1.446,-.577,-.064)),pass_book)
		reach_arm(id,spine,pivot+spine*(p-pivot),spine*palm,spine*Vector3(-.869,-1.04,.291))
		return
	elif side==0 and costume in ["traveller","climber"]:
		# The weight of the pack rests on the strap. A real contact drives
		# the wrist in both walking and standing poses; the elbow can swing.
		var basis=_hand_frame(Vector3(.553,.771,-.397),Vector3(.86,.02,.73),s)
		var loop=Vector3(-.108,1.361,-.244)
		var p=loop-basis*Vector3(.011,-.101,-.016)
		reach_arm(id,spine,pivot+spine*(p-pivot),spine*basis.get_rotation_quaternion(),
				spine*Vector3(-.627+.103*swing,-1.,.186+.037*shift))
		return
	elif idle_kind==3 and still>.99:
		var p=Vector3(s*(.111+.006*shift),1.184+.016*shift+s*.018,-.332+.017*shift)
		var palm=_hand_frame(Vector3(-s*.54,.36+.14*shift,-.75),Vector3(-s,.06,.13),s)
		reach_arm(id,spine,pivot+spine*(p-pivot),spine*palm.get_rotation_quaternion(),
				spine*Vector3(s*.645,-1.,.11))
		return
	elif idle_kind==1 and side==1:
		raised=.107*still+.355*offer
		elbow+=.27*still+.74*offer
		out+=.195*offer
		swivel=s*.289*offer
		wrist=-.184*offer
	elif idle_kind==4 and side==0:
		# The shoulder turns before the elbow straightens to point.
		raised=.143*still+.914*offer
		elbow+=.418*still-.162*offer
		out+=.114*still
		swivel=-.195*still
		turn=-.304*offer
	else:
		elbow+=wind*.216
		raised=-.074+.039*shift-.041*coat_load
	# Flex around the hinge. Side-to-side gestures originate in the
	# shoulder; pronation is applied around the actual forearm axis.
	var upper=Quaternion.from_euler(Vector3(raised+swing,swivel,s*out))
	var hinge=Quaternion(Vector3.RIGHT,elbow)
	var fore=hinge*Quaternion(get_bone_rest(id+2).origin.normalized(),turn)
	var palm=Quaternion.from_euler(Vector3(wrist,.046*shift,lateral))
	_commit_arm(id,upper,hinge,fore,palm)

func pose(progress:float,movement:float,seconds:float,exposure:float):
	marching=movement>.4
	# Breathing and lip motion share the same underlying rhythm even
	# if a spoken reply temporarily overrides the head pose.
	var breath_t=seconds*(1.+.104*cos(features.phase))+features.phase
	breath_cycle=(breath_t*1.718+.49*sin(.367*seconds+features.phase)-PI*.48)/TAU
	var phase=progress*TAU
	var harmonic=cos(phase-.177)
	var heartbeat=sin(seconds*1.86+pulse)
	var small=sin(seconds*.81+pulse)
	var drop=lerpf(.008+.00094*heartbeat+.0018*case_load,.016+.059*harmonic*harmonic,movement)
	drop+=maxf(.0,-minf(left_ground,right_ground)-.001)
	var rest=1.-movement
	var change=sin(.401*seconds+pulse)
	var ease_on=rest_foot*(.018+.008*change)
	var sway=-.026*sin(phase-.128)*movement+rest*(ease_on+.0025*small)+lateral_load
	var shift=.028*movement*sin(phase)+stance_twist*.512*rest
	set_bone_pose_position(0,Vector3(sway,.915-drop,0.))
	set_bone_pose_rotation(0,Quaternion(Vector3.UP,shift))
	var lean=-.017-.081*exposure-.036*movement-.009*heartbeat+lower_back
	var rotation_y=.092*harmonic*movement+(.035*small+stance_twist)*rest
	if not work_action.is_empty():
		lean-=work_bend
		rotation_y+=.078 if tool_hand==0 else -.078
	# A case pulls on one arm. The carrier leans away, while the pack
	# wearer pitches forward and braces the strap against the chest.
	var shoulder_roll=sway*.742+.053*case_load+.027*coat_load-.016*carrying_angle
	set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(lean,rotation_y,shoulder_roll)))
	if layer<2:
		# Neck and gaze turn independently of walking direction.
		var look=gaze+(.056*sin(seconds*.879+pulse)+.075*sin(seconds*.37+pulse))*(.57 if gaze!=0. else 1.)
		var look_down=elevation-.036*exposure-.024*heartbeat-.059*pow(.5+.5*sin(seconds*.8+pulse),4.)
		# At the counter both follow the waybill briefly, then raise their
		# eyes before their head. The listener nods a fraction of a beat later.
		if not work_action.is_empty():
			look_down-=.245+work_bend*.41
			look+=.15 if tool_hand==0 else -.15
		var eyes=Vector2.ZERO
		var nod=.0
		if costume=="keeper" or costume=="traveller":
			var clerk=costume=="keeper"
			var moment=.79*seconds-(.0 if clerk else .43)
			var attend=(1.-movement)*smoothstep(.53,.96,sin(moment-.16))
			nod=.073*pow(.5+.5*cos(2.52*seconds+pulse),7.)*attend
			look_down-=(.221 if clerk else .158)*attend
			look+=(.16 if clerk else .103)*attend
			eyes=Vector2(-.96,-1.96)*smoothstep(.56,.85,sin(moment))*(1.-movement)
		if pass_book>.0:
			look_down-=.137*pass_book
			eyes=eyes.lerp(Vector2(-.37,-1.673),pass_book)
		eye_focus(eyes,seconds)
		set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(-lean*.674-nod*.43,look*.31,-.017*heartbeat-shoulder_roll*.482)))
		set_bone_pose_rotation(3,Quaternion.from_euler(Vector3(look_down-nod*.57,look*(1.-.43*movement)-.42*rotation_y,.038*small)))
	if layer==0:
		var glance=.5+.5*sin(seconds*.79-.51)
		var warmth=.11*small-exposure*.37
		var brows=.16*heartbeat+exposure*.21
		var murmur=.026*(heartbeat+1.)
		if idle_kind==1 or idle_kind==4:
			brows+=.45*pow(glance,4.)
			murmur+=smoothstep(.25,.68,glance)*absf(sin(seconds*6.7+pulse))*.76
		if costume in ["keeper","traveller"] and movement<.24:
			warmth+=(.27 if costume=="keeper" else .62)*(1.-glance)
			brows+=.3*glance
		expression(warmth,brows,murmur)
		head_mesh.set_instance_shader_parameter("wind_chill",exposure)
	_feet(progress,movement,drop)
	for side in 2:_gesture(side,movement,phase,seconds,exposure)
