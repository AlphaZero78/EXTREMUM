extends Node3D
## The water desk, seventh settlement. The local floor is y=0, desk height
## 1.02 and staff side -Z. The host supplies the furniture and all lighting.
## Set elapsed before the first advance() to enter at a specific gesture.
const Figure=preload("res://world/people/figure.gd")
const Uniform=preload("res://world/people/uniform.res")
const SkinFabric=preload("res://world/people/admit_skin.gdshader")
const PERIOD=14.
const PIVOT=Vector3(.0,1.145,.0)
const GRIP=Vector3(-.026,-.127,-.001)
const NIB=Vector3(.023,-.165,.078)
const STAFF_CORNER=Vector3(.034,.0,-.037)
const NEIGHBOUR_CORNER=Vector3(-.034,.0,.037)
const TRAY=Vector3(.05,1.094,-.214)
const EXCHANGE=Vector3(.004,1.223,.005)
const STAFF_REST=Vector3(.109,1.118,-.459)
const GUEST_REST=Vector3(.088,1.128,.409)
const PLAYERS=[
	["clerk",.955,Vector3(-.236,.0,-.701),PI+.125,.167],
	["visitor",.983,Vector3(.239,.0,.724),.091,.674],
	["child",.736,Vector3(.752,.0,.836),.216,.834],
]
var cam:Camera3D
var material:ShaderMaterial
var actors:Array=[]
var forms=MeshInstance3D.new()
var pass_card=MeshInstance3D.new()
var elapsed=.0
var phase=.0
var layer=-1
var assets={}
var reach_error=.0
var last_update=-100.
var _staff_zero=Quaternion(Vector3.UP,PI)*Quaternion(Vector3.RIGHT,PI*.5)
var _guest_zero=Quaternion(Vector3.RIGHT,PI*.5)
var _pen_angle=Quaternion(Vector3.UP,PI+.145)*Quaternion(Vector3.RIGHT,1.529)

func _asset(key:String) -> ArrayMesh:
	if not assets.has(key):assets[key]=load("res://world/people/"+key+".res")
	return assets[key]

func prepare(city_people,camera:Camera3D) -> void:
	cam=camera
	if not actors.is_empty():return
	material=ShaderMaterial.new()
	material.shader=SkinFabric
	if city_people and city_people.material:
		material.set_shader_parameter("grit",city_people.material.get_shader_parameter("grit"))
	for i in PLAYERS.size():
		var row=PLAYERS[i]
		var actor=Figure.new()
		add_child(actor)
		actor.equip(116+i,"admit_"+row[0],Uniform,material,row[1],1.,Vector4(1.,1.,1.,row[4]))
		actor.position=row[2]
		actor.rotation.y=row[3]
		# Feet are fixed to the floor throughout the exchange. Leaning is
		# articulated about the back, never by translating the performer.
		actor.set_bone_pose_position(0,Vector3(.0,.908,.0))
		actor._leg(4,.097,-.042,.0,.007)
		actor._leg(7,.097,.037,.0,.007)
		actors.append(actor)
	for node in [forms,pass_card]:
		add_child(node)
		node.material_override=material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		node.name="AdmissionsRegister" if node==forms else "WaterPass"
		node.mesh=_asset("admit_desk" if node==forms else "admit_ticket")
	_set_detail(2)
	_perform()

func _set_detail(detail:int):
	layer=detail
	for actor in actors:
		actor.visible=detail<3
		if detail<3 and actor.layer!=detail:
			actor.set_detail(detail,_asset(actor.costume+"_"+str(detail)))
	forms.visible=detail<=1
	pass_card.visible=detail<=1

func advance(dt:float,quality:int,inspect:bool) -> void:
	if actors.is_empty() or not is_visible_in_tree() or not is_instance_valid(cam):return
	elapsed+=maxf(.0,dt)
	var distance=cam.global_position.distance_to(to_global(Vector3(.0,1.28,.0)))
	var q=clampi(quality,0,2)
	var close=(5.4 if inspect else 3.85)+q*.892
	var detail=0 if distance<close else (1 if distance<12.+q*2. else (2 if distance<27.+q*5. else 3))
	var changed=detail!=layer
	if changed:_set_detail(detail)
	if layer==3:return
	var step=.0 if layer==0 else (.045 if layer==1 else .139)
	if not changed and elapsed>=last_update and elapsed-last_update<step:return
	_perform()
	last_update=elapsed

func _span(a:float,b:float) -> float:
	return smoothstep(a,b,phase)

func _during(a:float,b:float,c:float,d:float) -> float:
	return _span(a,b)*(1.-_span(c,d))

func _nod(center:float,width:float) -> float:
	var x=(phase-center)/width
	return exp(-x*x)

func _spine(actor,pitch:float,yaw:float,roll:float) -> Quaternion:
	var orientation=Quaternion.from_euler(Vector3(pitch,yaw,roll))
	actor.set_bone_pose_rotation(1,orientation)
	return orientation

func _look(actor,spine:Quaternion,focus:Vector3,nod:float,roll:float,mood:Vector3):
	var origin=PIVOT+spine*Vector3(.0,.473,-.053)
	var aim=actor.transform.affine_inverse()*focus-origin
	var yaw=clampf(atan2(-aim.x,-aim.z),-1.22,1.22)
	var pitch=clampf(atan2(aim.y,Vector2(aim.x,aim.z).length()),-.91,.54)
	var turn=spine.get_euler()
	var glance=Vector3(pitch*.748-turn.x-nod,yaw*.78-turn.y,roll-turn.z)
	actor.set_bone_pose_rotation(2,Quaternion.from_euler(glance*.34))
	actor.set_bone_pose_rotation(3,Quaternion.from_euler(glance*.66))
	if layer==0:
		actor.eye_focus(Vector2(-yaw*2.59,pitch*2.24+.71*nod),elapsed)
		actor.expression(mood.x,mood.y,mood.z)

func _arm(actor,id:int,spine:Quaternion,target:Vector3,orientation:Quaternion,pole:Vector3,bias:=.614):
	# Solve both segments in model space. Each endpoint is an authored
	# contact, not a guessed elbow rotation, so a common pass fits both hands.
	var s=-1. if id==10 else 1.
	var upper=Vector3(.052*s,-.307,.026)
	var fore=Vector3(.024*s,-.267,-.070)
	# The clavicle protracts with reach, and the whole shoulder rolls towards
	# the opposite pocket when the neighbour turns the ticket to his child.
	var reach_forward=smoothstep(.175,.591,-target.z)
	var cross=smoothstep(-.137,.062,-target.x*s)
	var width=.219 if actor==actors[1] else (.197 if actor==actors[0] else .192)
	var socket=Vector3((width-.019*cross)*s,.248+.012*reach_forward-.024*cross,
						-.014-.034*reach_forward-.029*cross)
	# Let the hand travel across the counter before the torso follows it.
	# Pushing the shoulder up to the paper left too little space for two
	# straight bones and a winter sleeve, forcing the elbow down towards
	# the ledger. Both wrists still meet the exact corners of one pass.
	if id==10 and actor!=actors[2]:
		var exchange=_during(3.84,5.34,6.22,7.38) if actor==actors[0] else _during(4.,5.39,6.49,7.86)
		socket.z+=(.023 if actor==actors[0] else .012)*exchange
		socket.y+=.005*exchange
	actor.set_bone_pose_position(id,socket)
	var joint=PIVOT+spine*socket
	var delta=target-joint
	var axis=delta.normalized()
	var reach=clampf(delta.length(),.054,upper.length()+fore.length()-.0006)
	reach_error=maxf(reach_error,actor.height*absf(reach-delta.length()))
	var along=(upper.length_squared()-fore.length_squared()+reach*reach)/(2.*reach)
	var radius=sqrt(maxf(.0,upper.length_squared()-along*along))
	# On the elbow's circle, favour a low elbow clear of the rib cage.
	# Also guide it backwards along the hand's true metacarpal direction.
	# The closer the palm lies to the reach axis, the less defined its plane
	# is, so fade that constraint out before it can make the elbow flip.
	var side=pole.slide(axis).normalized()
	var forearm_guide=(orientation*Vector3.UP).slide(axis)
	var strength=smoothstep(.13,.706,forearm_guide.length())*bias
	if strength>.0001:
		var swing=side.signed_angle_to(forearm_guide.normalized(),axis)
		side=side.rotated(axis,clampf(strength*swing,-1.05,1.05))
	var arm=along*axis+radius*side
	actor.place_arm(id,spine,arm,axis*reach-arm,orientation)

func _grasp(actor,spine:Quaternion,card:Transform3D,corner:Vector3,neutral:Quaternion,idle:Vector3,
			 hold:float,open:float,arc:float):
	var basis=card.basis.get_rotation_quaternion()*neutral
	var hand=card*corner-basis*(GRIP*actor.height)
	var point=idle.lerp(hand,hold)
	point.y+=arc
	var guest=actor==actors[1]
	var relaxed=neutral*Quaternion(Vector3.UP,-.848)*Quaternion(Vector3.RIGHT,-.112)
	if guest:
		relaxed=Quaternion(Vector3.UP,-.438)*neutral*Quaternion(Vector3.UP,-.671)*Quaternion(Vector3.RIGHT,.127)
	var wrist=relaxed.slerp(basis,hold)
	var relative=actor.quaternion.inverse()*wrist
	var target=actor.transform.affine_inverse()*point
	var pole=Vector3(-.38,-1.,.133) if guest else Vector3(-.427,-1.,.286)
	if guest:pole.z-=.41*smoothstep(-.083,.07,target.x)
	_arm(actor,10,spine,target,relative,pole,.618 if guest else .45)
	if layer<=1:
		var spread=.0117*open*(.58+.42*hold)
		actor.body_mesh.set_instance_shader_parameter("thumb_axis",relative*Vector3(.0023*open,.0,-spread))

func _perform() -> void:
	phase=fposmod(elapsed,PERIOD)
	reach_error=.0
	var beat=TAU*phase/PERIOD
	var clerk=actors[0]
	var neighbour=actors[1]
	var child=actors[2]
	# The clerk leans over the ledger. Her pen uses the real nib as its
	# motion pivot, leaving the wrist and the nails above the register.
	var check=_during(.26,1.06,3.13,4.19)
	var offer=_span(3.71,5.36)
	var staff_forward=_during(3.69,5.31,6.27,7.52)
	var visitor_forward=_during(3.94,5.39,6.51,7.92)
	var show=_during(8.06,9.11,9.76,10.73)
	var attend=_during(2.79,3.78,7.32,8.47)
	var writing=_during(.73,1.08,2.91,3.34)
	var line=_span(1.02,2.93)
	var staff_breath=sin(beat*4.)
	var customer_breath=sin(beat*5.+1.358)
	var bend=-.087-.223*check-.048*staff_forward+.011*staff_breath
	var bend2=-.087-.100*visitor_forward-.049*show+.011*customer_breath
	var staff_spine=_spine(clerk,bend,.084*check+.024*staff_forward,.011*staff_breath-.032*check+.006*staff_forward)
	var visitor_spine=_spine(neighbour,bend2,-.192*show+.128*visitor_forward,.013*customer_breath+.024*visitor_forward-.039*show)
	var child_spine=_spine(child,-.045-.091*show+.014*sin(beat*6.),.155*show+.036*sin(beat*2.),.036+.052*show)
	var nib=Vector3(-.505+.098*line+.0018*sin(beat*27.)*writing,
					1.03925+.019*(1.-writing)+.007*attend,
					-.251+.0027*writing*sin(beat*32.))
	nib.x=lerpf(nib.x,-.505,_span(8.,10.))
	var pen_yaw=.162*(line-_span(8.,10.)-.5)+.021*sin(beat*28.)*writing
	var pen_pitch=.044*sin(beat*21.)*writing+.146*attend
	var pen=Quaternion(Vector3.UP,pen_yaw)*_pen_angle*Quaternion(Vector3.RIGHT,pen_pitch)
	var pen_hand=nib-pen*(NIB*clerk.height)
	_arm(clerk,13,staff_spine,clerk.transform.affine_inverse()*pen_hand,
			clerk.quaternion.inverse()*pen,Vector3(.379,-1.,.246))
	# The top card is drawn off a sloping brass rest. Both actors share the
	# same transform at the handoff. The giver releases only after the other
	# thumb and index finger close on the opposite corner.
	var take=_span(1.55,2.43)
	var lift=_span(2.81,3.63)
	var shared=_span(3.97,5.39)
	var leave=_span(6.13,7.24)
	var draw=_span(6.42,7.88)
	var store=_span(9.81,10.95)
	var insert=_span(11.,11.63)
	var emerge=_span(11.91,12.41)
	var reset=_span(12.46,13.68)
	var pick=TRAY.lerp(Vector3(.042,1.194,-.201),lift).lerp(EXCHANGE,offer)
	pick.y+=.047*sin(PI*offer)
	var pick_angle=Vector3(.281*(1.-lift),-.095*sin(PI*offer),.133*sin(PI*lift)+.062*sin(PI*offer))
	var presented=Transform3D(Basis.from_euler(pick_angle),pick)
	# The receiving wrist carries the ticket. Lift its far edge to read,
	# bring it across the chest, then turn the short edge into the bag.
	# This keeps the fingers pointing along the forearm throughout, instead
	# of bending the hand vertically down while the elbow is below it.
	var explain=_span(8.06,9.11)
	var local_pass=Vector3(-.021,1.265,-.389).lerp(Vector3(.186,1.276,-.398),explain)
	local_pass=local_pass.lerp(Vector3(.031,1.117,-.211),store)
	local_pass=local_pass.lerp(Vector3(.025,1.014,-.199),insert)
	var returning=EXCHANGE.lerp(neighbour.transform*local_pass,draw)
	returning.y+=.021*sin(PI*draw)
	var mouth=neighbour.transform*Vector3(.0,.977,-.199)
	var read_angle=Vector3(.30,-.74,-.10).lerp(Vector3(.26,-.94,-.98),explain)
	read_angle=read_angle.lerp(Vector3(-.132,-PI*.5,-PI*.5),store)
	read_angle.x=lerpf(read_angle.x,-.297,insert)
	var angle=Quaternion.IDENTITY.slerp(neighbour.quaternion*Quaternion.from_euler(read_angle),draw)
	var receiving=Transform3D(Basis(angle),returning)
	pass_card.transform=presented if phase<5.74 else receiving
	if phase>11.649:
		# Gravity finishes the last few centimetres once both pads release.
		var drop=phase-11.649
		pass_card.position.y-=minf(.145,4.905*drop*drop)
	# The first card remains completely inside the bag before the next
	# ticket appears over the identical top impression of the paper stack.
	pass_card.visible=layer<=1 and phase<11.84
	var staff_hold=take*(1.-leave)
	var open_staff=1.-_during(2.398,2.79,5.83,6.115)
	var rest_staff=STAFF_REST+Vector3(.011*staff_breath,-.019*_during(7.63,8.71,12.61,13.75),.006*sin(beat*2.))
	_grasp(clerk,staff_spine,presented,STAFF_CORNER,_staff_zero,rest_staff,staff_hold,
			open_staff,.035*sin(PI*take)+.049*sin(PI*leave))
	var open_visitor=1.-_during(5.391,5.733,11.57,11.723)
	# Palm contact occludes a few millimetres of paper on both faces of
	# the pass. Use the same opening envelopes as the fingers themselves.
	if layer<=1:
		var contact=Vector2(staff_hold*(1.-open_staff),shared*(1.-open_visitor))
		pass_card.set_instance_shader_parameter("contact",contact)
	var lift_out=receiving
	lift_out.origin+=neighbour.quaternion*Vector3(-.048,.061,-.038)*emerge
	var rest_guest=GUEST_REST+Vector3(.013*sin(2.*beat),.007*customer_breath,.009*sin(beat*3.))
	_grasp(neighbour,visitor_spine,lift_out,NEIGHBOUR_CORNER,_guest_zero,rest_guest,
			shared*(1.-reset),open_visitor,.052*sin(PI*shared)+.055*sin(PI*reset))
	# Use the low attachment of the strap, beside the opening. Holding the
	# buckle at chest height forced the elbow high beside the child's head.
	var strap=Vector3(.147,1.031+.014*show,-.16+.007*show)
	var hold=Quaternion.from_euler(Vector3(1.196+.031*show,.546,.126))*Quaternion(Vector3.UP,.49)
	var bag_hand=strap-hold*Vector3(.0,-.109,-.023)
	_arm(neighbour,13,visitor_spine,bag_hand,hold,Vector3(.343,-.793,.389))
	# The handle locates the cup; its moving base locates the supporting hand.
	# This common frame also allows a very small tilt as the child peers up.
	var tilt=Quaternion.from_euler(Vector3(-.073*show+.024*sin(beat*3.),.075*show,.043*sin(beat*2.)))
	var cup=Vector3(.008-.022*show,1.395+.016*sin(beat*4.)+.055*show,-.393-.028*show)
	var handle_angle=Quaternion.from_euler(Vector3(2.195,.428,.0))
	var base_angle=Quaternion.from_euler(Vector3(1.763,-.846,.0))
	var handle=cup+tilt*(Vector3(.125,.0,.0)-handle_angle*Vector3(.007,-.119,-.014))
	var support=cup+tilt*(Vector3(-.032,-.09,.014)-base_angle*Vector3(-.003,-.107,-.021))
	_arm(child,10,child_spine,support,tilt*base_angle,Vector3(-.40,-1.,.24),.59)
	_arm(child,13,child_spine,handle,tilt*handle_angle,Vector3(.43,-1.,.41),.59)
	# Glances anticipate the gesture. The two adults nod at different
	# moments and glance towards the child after the transfer.
	var staff_face=Vector3(-.188,1.538,-.553)
	var guest_face=Vector3(.219,1.588,.562)
	var kid_face=Vector3(.686,1.193,.65)
	var staff_focus=guest_face.lerp(nib,check).lerp(TRAY,_during(1.93,2.56,3.26,3.86))
	staff_focus=staff_focus.lerp(kid_face,_during(7.87,8.83,10.43,11.53))
	var follow=Vector3(.0,1.18,.0).lerp(receiving.origin,draw)
	var guest_focus=staff_face.lerp(follow,_during(3.18,4.07,7.67,8.56)).lerp(kid_face,show)
	guest_focus=guest_focus.lerp(mouth,_during(10.13,10.89,11.54,12.53))
	var kid_focus=staff_face.lerp(EXCHANGE,_during(3.96,5.45,6.71,7.87))
	kid_focus=kid_focus.lerp(follow,_during(7.04,8.39,9.528,10.164))
	kid_focus=kid_focus.lerp(guest_face,_during(10.13,10.86,12.23,13.79))
	var words=_during(3.47,3.961,5.26,5.66)+_during(8.45,8.97,9.51,10.12)
	var reply=_during(.22,.69,1.14,1.56)+_during(5.96,6.37,7.482,7.879)
	var smile=.112+.518*attend+.497*show
	var syllable=.42+.31*sin(beat*17.)+.223*sin(beat*24.)
	_look(clerk,staff_spine,staff_focus,.09*_nod(4.71,.25)+.133*_nod(6.36,.244),
			-.046*words+.019*staff_breath,Vector3(smile,.32*words-.18*check,words*syllable))
	_look(neighbour,visitor_spine,guest_focus,.143*_nod(6.97,.24)+.087*_nod(7.63,.211),
			.062*show-.029*customer_breath,Vector3(.11+.55*show+.28*reply,.16*reply,reply*syllable))
	_look(child,child_spine,kid_focus,.062*_nod(9.34,.25),.079*sin(beat*2.)-.073*show,
			Vector3(.303+.536*show,.51*show,.21*show))
