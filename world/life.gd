extends Node3D
## The street scene is a sample of the active population. Simulation owns
## headcounts and assignments. This renderer keeps representative workers
## near the facilities and assigns separate crews to active orders.
const Figure=preload("res://world/people/figure.gd")
const Street=preload("res://world/people/street.gd")
const Traces=preload("res://world/people/traces.gd")
const Uniform=preload("res://world/people/uniform.res")
const Fabric=preload("res://world/people/wool.gdshader")
const Assets="res://world/people/"
const DUTY=[
	# Uniform, post, x, z, facing x, facing z, height scale, gesture.
	["keeper","north",8.43,-46.73,.475,-.88,1.012,1],
	["traveller","north",8.67,-48.15,.374,.927,.937,2],
	["parent","house",-9.72,17.59,.32,.94,.952,0],
	["medic","pump",32.77,-5.06,-.26,.97,.945,3],
	["stoker","boiler",-37.08,23.50,.48,.87,1.021,3],
	["keeper","hall",7.83,18.62,-.95,.33,.983,0],
	["teacher","school",14.65,56.93,-.15,.986,.959,4],
	["technician","mill",-32.12,-12.30,.707,.707,1.021,4],
	["apprentice","house",-11.05,17.59,.88,.49,.902,0],
	["foreman","pump",31.27,-5.04,.604,.797,1.006,4],
	["climber","boiler",-35.50,23.46,-.52,.85,.965,2],
	["medic","hall",6.58,18.37,.316,.948,.941,2],
	["apprentice","school",15.92,57.22,-.967,.256,.911,0],
	["foreman","mill",-30.54,-12.52,-.411,.906,1.014,1],
]
# Different residents can use the same uniform. Their face and dye follow
# the post, so the clerk at the hall is not the inspector at the station.
const STAFF={
	"hall/keeper":["registrar",Vector3(.79,1.024,.847)],
	"hall/medic":["assistant",Vector3(.858,.923,1.165)],
	"house/apprentice":["lodger",Vector3(.887,.794,1.195)],
	"mill/foreman":["turner",Vector3(1.11,.764,.697)]
}
const CREW=["technician","foreman","stoker"]
const CITIZENS=["teacher","climber","parent","traveller","foreman","apprentice","technician","stoker","medic"]
const SUPPORT=[
	["parent","depart",-10.4,-46.78,.19,-.93,.944,0],
	["climber","depart",-7.5,-46.78,.12,-.94,.992,2],
	["medic","depart",-5.35,-46.78,.07,-.92,.936,3],
	["traveller","depart",-3.95,-46.78,.34,-.95,.948,2],
	["foreman","depart",-2.03,-46.78,-.29,-.87,1.03,3],
	["apprentice","petition",4.56,18.6,.97,.23,.902,0],
	["parent","petition",3.68,17.66,.95,.215,.975,0],
	["teacher","petition",2.85,18.89,.91,-.21,.929,1],
	["traveller","petition",1.06,18.67,.953,-.14,.929,2],
	["climber","school_beds",20.1,56.61,.115,-.91,.974,2],
	["parent","school_beds",21.34,56.42,-.52,-.856,.923,0],
	["apprentice","school_beds",22.32,56.89,-.773,-.628,.870,1],
]
var units=[]
var clock=.0
var density=1.
var departing=false
var on_staff={}
var migrate=false
var cam:Camera3D
var material:ShaderMaterial
var routes
var tools=preload("res://world/people/workbench.gd").new()
var duty=preload("res://world/people/on_duty.gd").new()
var traces=Traces.new()
var active_sites=[]
var ward={}
var uniforms={}
var frames=0
var cold=.0
var snow=.0
var storm=.0
var closed=false
var crowded=false
var shelters=false
var waiting=0
var quality=2
var step=.0
var using_assets=false
var passengers=false
var attended=0
var detailed=0
var middle=0

func viewpoint(id:String) -> Array:
	return Street.VIEWS.get(id,[]).duplicate()
func _mesh(tag:String,detail:int) -> ArrayMesh:
	var key=tag+"_"+str(detail)
	if not uniforms.has(key):uniforms[key]=load(Assets+key+".res")
	return uniforms[key]

func _person(person:Dictionary,paint:Vector4):
	var model=Figure.new()
	add_child(model)
	var index=units.size()
	var detail=STAFF.get(person.post+"/"+person.role,[]) if person.get("category","")=="duty" else []
	if not detail.is_empty():paint=Vector4(detail[1].x,detail[1].y,detail[1].z,paint.w)
	model.equip(index,person.role,Uniform,material,person.scale,person.period,paint)
	if not detail.is_empty():model.portrait_id=detail[0]
	model.idle_kind=person.idle
	model.set_detail(2,_mesh(person.role,2))
	person.body=model
	person["usual_coat"]=person.role
	person.last_foot=[false,false]
	person.at=person.get("at",0.)
	person.v=person.get("v",0.)
	person.side=person.get("side",-1)
	person.category=person.get("category","street")
	person.index=index
	person.yaw=0.
	person.weight=.0
	person.cycle=0
	person.motion=0.
	person.anchor=Vector2.ZERO
	# Individual timing offsets suppress involuntary synchronized gestures.
	person.rhythm=1.+.11*sin(index*6.317)
	units.append(person)

func _resident(post:Array,extra:=false):
	var point=Vector2(post[2],post[3])
	var data={"role":post[0],"post":post[1],"stand":point,"facing":Vector2(post[4],post[5]).normalized(),"scale":post[6],"idle":post[7],"period":1.16,"category":"extra" if extra else "duty"}
	_person(data,Vector4(1.,1.,1.,fposmod(units.size()*.731,1.)))
	var actor=data.body
	data.anchor=point
	if data.index==0:
		actor.gaze=.264
		actor.elevation=-.042
	elif data.index==1:
		actor.gaze=-.332
		actor.elevation=.146
	elif post[1]=="house":
		actor.gaze=-.23 if data.index==2 else .124
		actor.elevation=.068 if data.index!=2 else -.04
	actor.position=Vector3(point.x,routes.floor_at(point.x,point.y),point.y)
	actor.rotation.y=atan2(-post[4],-post[5])
	actor.pose(.0,.0,.0,.0)
	if not ward.has(post[1]):ward[post[1]]=[]
	ward[post[1]].append(data.index)

func prepare(camera:Camera3D,city_paint:Material) -> void:
	cam=camera
	tools.metal=city_paint
	quality=int(camera.get_parent().get("quality")) if camera.get_parent().get("quality")!=null else 2
	var grit:Texture2D=city_paint.get_shader_parameter("grit")
	material=ShaderMaterial.new()
	material.shader=Fabric
	material.set_shader_parameter("grit",grit)
	var lib=camera.get_parent().get("lib")
	routes=Street.new(lib.terrain if lib else null)
	add_child(traces)
	traces.prepare(grit)
	for post in DUTY:_resident(post)
	var random=RandomNumberGenerator.new()
	random.seed=21985
	for j in 40:
		var is_station=j>=36
		var role=CREW[j%3] if j<12 else CITIZENS[posmod(j*5+1,CITIZENS.size())]
		if is_station:role=["medic","climber","foreman","traveller"][j-36]
		var track:Dictionary
		if is_station:
			var z=-46.78 if j%2 else -48.04
			track=routes.lane([Vector2(-14.37,z),Vector2(5.48,z)])
		else:
			track=routes.homeward(j)
		var speed=random.randf_range(.93,1.29)
		var length=track.length
		var st=random.randf_range(.0,1.)
		if is_station:
			st=[.08,.32,.79,.59][j-36]
			speed*=.66
		var scale_y=random.randf_range(.959,1.045) if role in CREW else random.randf_range(.908,.984)
		var length_step=random.randf_range(1.071,1.192)
		var data={"role":role,"post":"north" if is_station else "route","idle":0,"scale":scale_y,"period":length_step,"footway":track,"usual":track,"side":5 if is_station else j,"at":st*length*2.,"home_phase":st,"v":speed,"crew":j<12,"orders":""}
		var shift=random.randf_range(.8,1.16)
		_person(data,Vector4(shift*random.randf_range(.84,1.11),shift*random.randf_range(.84,1.1),shift*random.randf_range(.82,1.08),fposmod(st,1.)))
	for post in SUPPORT:_resident(post,true)
	# Process after the scene's game and cinematic cameras have settled. The
	# final eye, not the hidden map camera, determines the LOD for the frame.
	process_priority=53
	using_assets=true
	_update_units(.0,.0,true)

func conditions(snapshot:Dictionary) -> void:
	if not using_assets:return
	var owner=cam.get_parent()
	quality=int(owner.get("quality")) if owner.get("quality")!=null else 2
	snow=clampf(snapshot.get("snow",0.),.0,1.)
	storm=clampf(snapshot.get("storm",0.),.0,1.)
	cold=clampf(.37*snow+.63*storm*snow,0.,1.)
	var dark=clampf(snapshot.get("night",.0),.0,1.)
	var wind=clampf(snapshot.get("wind",.0),-1.4,1.4)
	material.set_shader_parameter("night",dark)
	material.set_shader_parameter("frosting",snow)
	material.set_shader_parameter("gale",storm)
	traces.conditions(snow,storm,dark,wind,quality)
	closed=snapshot.get("closed",false)
	crowded=snapshot.get("crowded",false)
	shelters=snapshot.get("school_use",false)
	waiting=snapshot.get("waiting",0)
	passengers=migrate or waiting>0 or crowded
	departing=snapshot.get("empty_town",false)

func dispatch(sites:Array) -> void:
	if active_sites==sites or not using_assets:return
	active_sites=sites.duplicate()
	for j in 12:
		var person=units[DUTY.size()+j]
		var index=int(j/3)
		var assignment=sites[index] if index<sites.size() else ""
		if person.orders==assignment:continue
		person.orders=assignment
		var track=person.usual if assignment=="" else routes.worksite(assignment,j%3)
		person.footway=track
		var offset=person.home_phase*track.length*2. if assignment=="" else maxf(.0,track.length-(j%3)*1.154-1.28)
		person.at=offset-clock*person.v
		person.motion=.0
		person.cycle=0

func tick(dt:float) -> void:
	step+=dt
	clock+=dt

func _process(delta:float) -> void:
	if not using_assets:return
	_update_units(step,minf(.127,delta))
	step=.0

func _can_show(person:Dictionary) -> bool:
	if density<=.001:return false
	if departing:return person.post in ["depart","north"]
	if person.category=="duty":
		if duty.enabled and not cam.get_parent().street_mode and on_staff.has(person.post) and on_staff[person.post]==0:return false
		# Render a representative worker at the inspected place even on the
		# economy setting. A genuinely empty town has no local cast.
		return person.index<8 or density>.29 or person.post=="north"
	if person.category=="extra":
		match person.post:
			"depart":return passengers
			"petition":return crowded
			"school_beds":return shelters
		return false
	if person.side==5 and person.post=="north":return person.index<DUTY.size()+38 or passengers
	if duty.enabled and person.index-DUTY.size()<mini(36,duty.people.size()):return true
	if person.orders!="":return true
	return person.index-DUTY.size()<36.*density

func dress(person:Dictionary,coat:String):
	if person.role==coat:return
	var actor=person.body
	if not actor.work_action.is_empty():tools.prepare(actor,"")
	person.role=coat
	actor.costume=coat
	actor.portrait_id=coat
	actor.fit_stance(person.index)
	actor.features.configure(actor.face_seed,coat)
	if actor.silhouette:actor.silhouette.mesh=_mesh(coat,1)
	actor.set_detail(actor.layer,_mesh(coat,actor.layer))

func _walk(person:Dictionary,dt:float,immediate:bool):
	var route_index=person.index-DUTY.size()
	if duty.enabled and route_index>=0 and route_index<mini(36,duty.people.size()):
		dress(person,duty.people[route_index].outfit)
		duty.pose(person,route_index,dt,immediate,routes)
		tools.prepare(person.body,person.get("device",""))
		return
	if not person.body.work_action.is_empty():tools.prepare(person.body,"")
	dress(person,person.usual_coat)
	var body=person.body
	var track=person.footway
	var length=track.length
	if length<.4:
		person.motion=.0
		person.anchor=track.track.front()
		return
	# Ease the arrival, hold at the door, then turn around. Progress is
	# measured in metres, including the gentle acceleration at either end.
	var dwell=(1.46 if person.orders=="" else 5.1)*person.v
	var span=length+dwell
	var t=fposmod(person.at+clock*person.v,span*2.)
	var back=t>=span
	var travel=fposmod(t,span)
	var moving=travel<length
	var d=clampf(travel,.0,length)
	var along=length-d if back else d
	var pos=routes.at(track,along)
	var front=routes.at(track,along+.55)
	var behind=routes.at(track,along-.55)
	var direction=(front-behind).normalized()
	if back:direction=-direction
	var angle=atan2(-direction.x,-direction.y)
	if not moving:
		angle+=smoothstep(.46,.98,(travel-length)/dwell)*PI
	var past=person.anchor
	person.anchor=pos
	var stopped=1.-smoothstep(.0,.45,travel)*smoothstep(.0,.48,length-travel)
	person.motion=1.-stopped
	var turn=1. if immediate or person.cycle==0 else 1.-exp(-10.*dt)
	person.yaw=lerp_angle(person.yaw,angle,turn)
	body.rotation.y=person.yaw
	body.position=Vector3(pos.x,routes.floor_at(pos.x,pos.y),pos.y)
	if not immediate and person.cycle>0:
		var delta=minf(pos.distance_to(past),dt*1.55)
		person.weight+=delta/(body.period*body.height)
	else:person.weight=fposmod(person.at,1.)
	person.cycle+=1
	body.idle_kind=4 if person.orders!="" and not moving and not back else 0

func _ground(body,orient:Basis,detail:int):
	if detail>0:
		body.left_ground=.0
		body.right_ground=.0
		return
	var pos=body.position
	for side in 2:
		var p=pos+orient*(body.boots[side]*body.height)
		var floor_y=routes.floor_at(p.x,p.z)
		if duty.enabled:floor_y+=duty.lift(Vector2(p.x,p.z))
		var offset=clampf((floor_y-pos.y)/body.height,-.044,.045)
		if side==0:body.left_ground=offset
		else:body.right_ground=offset

func _update_units(dt:float,delta:float,imm:=false):
	var view=cam.global_position
	var axes=cam.global_basis.transposed()
	var port=cam.get_viewport().get_visible_rect().size
	var half_y=tan(deg_to_rad(cam.fov*.5))
	var half_x=half_y*port.x/maxf(1.,port.y)
	frames+=1
	var q=.8 if quality==0 else 1.
	# Keep a full figure at the window and preserve the animated middle
	# rig for passers-by viewed through glass on the far platform.
	var rooms=cam.get_parent().get("rooms")
	var through_window=rooms!=null and rooms.location=="saloon"
	var valley=cam.get_parent()
	var escort=valley.get("worker_lens")==true and not valley.street_mode
	var tracking=duty.leaders.get(valley.tracking_guard.last_subject,-1) if escort else -1
	var focal_length=cam.position.distance_to(valley.target) if escort else .0
	attended=0
	detailed=0
	middle=0
	traces.begin_frame(delta,view)
	for p in units:
		var body=p.body
		if not _can_show(p):
			body.visible=false
			continue
		var walk=p.category=="street"
		if walk:_walk(p,dt,imm or not body.visible)
		var position=body.position
		var d=position.distance_squared_to(view)
		# Keep passers-by out of the foreground in authored portrait shots.
		if walk and cam.get_parent().get("street_mode")==true and d<29.:
			var direction=position+Vector3.UP-view
			if d<1.71 or direction.normalized().dot(-cam.global_basis.z)>.734:
				body.visible=false
				continue
		# Routes keep advancing out of sight. Cull before updating a skeleton,
		# with a generous margin for raised arms and off-camera shadows.
		var eye=axes*(position+Vector3.UP-view)
		if escort and d<100. and p.index!=DUTY.size()+int(tracking):
			# The map camera may pass behind another person's shoulder as
			# the foreperson joins a team at a gate. Leave their simulation
			# and route intact and clear the foreground for the close shot.
			var radius=.41 if -eye.z>1.68 else .81
			if eye.z>-.01-focal_length+.58 and absf(eye.x)<radius and absf(eye.y)<1.34 and eye.z<.91:
				body.visible=false
				continue
		var edge=12. if d<55.*55. else 3.
		if d>78840. or (not imm and (eye.z>edge or absf(eye.x)>edge-eye.z*half_x or absf(eye.y)>edge-eye.z*half_y)):
			body.visible=false
			continue
		var return_now=not body.visible
		body.visible=true
		var cutoff=q*(14.3 if body.layer==0 else 12.6)
		if through_window and body.line_time<.0:
			var threshold=1.967 if body.layer==0 else 1.721
			cutoff=minf(cutoff,body.height*threshold/maxf(.15,half_y))
		var farther=q*(55.5 if body.layer==1 else 49.5)
		var tier=0 if d<cutoff*cutoff else (1 if d<farther*farther else 2)
		if tier==0 and detailed>=13:tier=1
		if tier==0 and duty.enabled and walk and body.line_time<.0 and (eye.z>1.6 or absf(eye.x)>1.6-eye.z*half_x or absf(eye.y)>1.8-eye.z*half_y):tier=1
		if tier==0:detailed+=1
		elif tier==1:middle+=1
		var changed=body.layer!=tier
		if changed:body.set_detail(tier,_mesh(p.role,tier))
		attended+=1
		var now=changed or imm or return_now or tier==0 or ((frames+p.index)%(3 if tier==1 else 6)==0)
		var orient=Basis(Vector3.UP,body.rotation.y)
		if now:
			_ground(body,orient,tier)
			var exposure=cold*(.24 if p.post=="north" else 1.)
			if not body.work_action.is_empty():tools.gesture(body,clock*p.rhythm)
			body.pose(p.weight,p.motion,traces.elapsed*p.rhythm,exposure)
			if walk and tier==0:
				for side in 2:
					if body.planted[side] and not p.last_foot[side] and dt>0.:
						traces.stamp(position+orient*body.boots[side]*body.height,orient)
					p.last_foot[side]=body.planted[side]
		if tier!=2:traces.render(body,orient,body.pulse)
	traces.end_frame()
