extends Node3D
const R=preload("res://camp/rules.gd")
const Kit=preload("res://camp/outskirts.gd")
const Figures=preload("res://world/life.gd")
const Face=preload("res://world/people/figure.gd")
const WEAR=["foreman","climber","technician","apprentice","stoker","teacher","parent","medic","traveller","keeper"]
var t
var g
var models=[]
var bags={}
var time=0.
var ticks=0
var nearest=0
var count=0
var elder
var gate_key=preload("res://camp/ward_key.gd").new()
var waiting=[]
var people=[]
var sled_mesh
var off_duty=[]
var tracks=[]
var last_clock=-1
var last_tour=-1
var voice_tracks={}
var voice_position=-1.
const PLATFORM=Vector3(-.4,.107,-36.66)
var renderers=[]
var boot_shade:MultiMeshInstance3D
var placed_shadows=0
var captain
var last_move=0.
var angle=0.
var trail=[]

func prepare(town,simulation):
	g=simulation
	t=town
	var ink=ShaderMaterial.new()
	ink.shader=preload("res://world/footfall.gdshader")
	boot_shade=t._particles(124,ink,141.,self)
	boot_shade.multimesh.visible_instance_count=0
	var kit=Kit.new(903)
	kit.sled()
	sled_mesh=kit.finish()
	for item in R.ASSETS:
		var model=Kit.new(1201)
		model.cargo(item)
		bags[item]=model.finish()
	sync()
	elder=make(67,"keeper",.986)
	elder.portrait_id="zhong"
	elder.add_child(gate_key)
	gate_key.install(t.mat.city)
	elder.lower_back=-.047
	elder.position=PLATFORM
	var path="res://data/arrival_motion.json"
	if FileAccess.file_exists(path):
		voice_tracks=JSON.parse_string(FileAccess.get_file_as_string(path))
	elder.rotation.y=PI-.21
	for j in 6:
		var body=make(72+j,["teacher","apprentice","parent","medic","traveller","climber"][j],.89+(j%3)*.051)
		body.position=Vector3((4.6+j%3*2.915)*(-1. if j<3 else 1.),.097,-33.748-.31*cos(float(j)))
		body.rotation.y=PI+float(j)*.65
		waiting.append(body)

func make(i:int,id:String,h:float):
	var body=Face.new()
	add_child(body)
	var tint=[Vector3(1.13,.82,.71),Vector3(.91,.98,1.07),Vector3(.81,.83,.86),Vector3(1.12,1.012,.91)][i%4]
	body.equip(i,id,Figures.Uniform,t.people.material,h,1.+.054*sin(i*3.1),Vector4(tint.x,tint.y,tint.z,fposmod(i*.193,.91)))
	body.idle_kind=posmod(i,5)
	body.set_detail(2,t.people._mesh(id,2))
	return body

func sync():
	while models.size()<g.s.workers.size():
		var id=models.size()
		var role="technician" if g.s.workers[id].role=="engineer" else WEAR[(id*7+3)%WEAR.size()]
		var body=make(id,role,.973+.062*cos(id*2.39))
		var load=MeshInstance3D.new()
		load.material_override=t.mat.city
		load.position=Vector3(0,.321,1.021)
		load.visible=false
		body.add_child(load)
		var sled=MeshInstance3D.new()
		sled.mesh=sled_mesh
		sled.material_override=t.mat.city
		body.add_child(sled)
		sled.visible=false
		models.append({"sled":sled,"body":body,"role":role,"load":load,"freight":.0,"last_turn":.0,"distance":0.,"last":Vector2.ZERO,"stage":"","pos":Vector3.ZERO,"phase":id*.341,"motion":0.,"yaw":.0})

func show_body(body,role:String,position1:Vector3,heading:float,move:float,stride:float,force:bool):
	var eye=t.cam.global_position
	var d=position1.distance_squared_to(eye)
	if d>47000. or not t.cam.is_position_in_frustum(position1+Vector3.UP):
		body.visible=false
		return
	var prev=body.visible
	body.visible=true
	body.position=position1
	body.rotation.y=heading
	if d<10404. and placed_shadows<124 and not body==elder:
		var patch=Transform3D(Basis(Vector3.UP,heading),position1+Vector3.UP*.016)
		boot_shade.multimesh.set_instance_transform(placed_shadows,patch)
		placed_shadows+=1
	var tier=0 if d<298. and nearest<10 else 1 if d<2401. else 2
	if tier==0:nearest+=1
	var changed=body.layer!=tier
	if changed:body.set_detail(tier,t.people._mesh(role,tier))
	count+=1
	if move<.015 and not force and prev and not changed and tier==2 and (count+ticks)%5!=0:return
	if move<.015 and tier==1 and prev and not changed and (count+ticks)%2==0 and not force:return
	body.pose(stride,move,time+(float(body.get_index())*.755),.32+g.s.rough*.6)

func foot_y(p:Vector2,c:Vector2i)->float:
	var y=t.lib.terrain.ground_height(p.x,p.y)+.012
	if c in g.s.roads:y=maxf(y,.211)
	if c in g.s.pipes and not c in g.s.roads:y=maxf(y,.36)
	if g.near_river(c) and (absf(p.y)<4. or absf(p.y-39.)<3.):y=maxf(y,.147)
	if c==R.GATE:y=maxf(y,.176)
	return y

# The session keeps the unconsumed fraction of a game minute, including
# while paused. Draw the continuous trajectory between accounting ticks.
var fraction=.0
func animate(dt:float,rate:float,instant:=false):
	sync()
	ticks+=1
	var clk=g.s.time
	var changed=last_clock!=clk or instant
	last_clock=clk
	nearest=0;count=0;placed_shadows=0
	var during=g.s.tour<R.TOUR.size()
	time+=dt*(1. if during or rate>0 else 0.)
	var interp=1.-exp(-dt*clampf(12.+rate,12.,45.))
	var occupied={}
	var pending=clk-g.c.get("accounted",clk)+fraction
	for i in range(g.s.workers.size(),models.size()):models[i].body.hide()
	for i in g.s.workers.size():
		var w=g.s.workers[i]
		var m=models[i]
		var body=m.body
		if m.get("person",-1)!=w.pid or m.get("duty","")!=w.role:
			var coat="technician" if w.role=="engineer" else WEAR[(w.pid*7+3)%WEAR.size()]
			if coat!=m.role:
				m.role=coat
				body.costume=coat
				body.portrait_id=coat
				body.fit_stance(w.pid)
				body.features.configure(body.face_seed,coat)
				body.set_detail(body.layer,t.people._mesh(coat,body.layer))
			m.person=w.pid
			m.duty=w.role
			m.stage=""
		if w.stage in ["rest","survey"] or w.stage=="idle" and i>=12:
			body.visible=false
			m.stage=w.stage
			continue
		var c=g.round_cell(w)
		var motion=w.move>.01 and w.stage in ["walk","carry","leaving","heading","return"]
		var location=w.pos*2.
		var desired_yaw=w.yaw+PI
		if pending>0 and w.stage in ["walk","carry","leaving","heading","return"]:
			var reached=g.travel_sample(w,pending)
			location=Vector2(reached.x,reached.y)*2.
			c=Vector2i((location*.5).round())
			desired_yaw=reached.z+PI
			motion=location.distance_squared_to(w.pos*2.)>.000001 and Vector2(m.pos.x,m.pos.z).distance_squared_to(location)>.000001
		var stationary=w.stage in ["gather","labor"]
		var indoors=false
		var bench=false
		var active=true
		if stationary:
			var at=occupied.get(w.order,0)
			occupied[w.order]=at+1
			if w.order in g.s.stockpiles:
				var a=(at*.702-1.37)
				var center=Vector2(g.s.stockpiles[w.order].pos)*2.
				var normal=Vector2(sin(a),cos(a))
				location=center+normal*(3.13/maxf(.81,maxf(absf(normal.x),absf(normal.y))))
				desired_yaw=a
			else:
				var post=g.s.buildings.get(w.order,g.s.projects.get(w.order,{}))
				var rot=post.get("rot",0)
				var shift=Vector2.ZERO
				var turn=.0
				var kind=post.get("kind","")
				if w.order in g.s.projects:
					if kind in ["road","pipe"]:
						var ahead=clampf(float(post.done)/maxi(1,post.labor),.0,1.)
						var step=clampi(int((post.path.size()-1)*ahead)+int(at)-1,0,post.path.size()-1)
						var tile=Vector2(post.path[step])
						var side=Vector2(post.path[mini(step+1,post.path.size()-1)]-post.path[maxi(0,step-1)]).normalized().orthogonal()
						if at%2:side=-side
						location=tile*2.+side*.665
						turn=atan2(side.x,side.y)
					else:
						var width=R.SPECS[kind][2].x
						var span=float(width-1)
						var regions=[-.61,.55,-.279,.873,.171,-.88]
						var local_x=regions[at%regions.size()]*span
						shift=Vector2(local_x,-.917+.09*cos(w.id*2.7))
						turn=-.09*local_x/maxf(span,1.)
				else:
					active=post.get("active",false)
					match kind:
						"station":
							shift=Vector2((at*2-1)*1.13,.45)
							indoors=at>1
							if indoors:shift=Vector2(-1.,-1.964)
						"mill":
							bench=at<2
							if at==0:shift=Vector2(-3.684,-1.317)
							elif at==1:shift=Vector2(4.659,-1.336)
							else:indoors=true;shift=Vector2(-.38,-3.468)
						"ward":indoors=true;shift=Vector2(.0,-2.01)
						_:
							indoors=at>0
							shift=Vector2(0.,-1.893) if indoors else Vector2(1.037,-.088)
				location+=shift.rotated(-rot*PI/2.)
				desired_yaw=rot*PI/2.+turn
		elif w.stage=="idle":
			location=g.standby_spot(i)*2.
			desired_yaw=float(i%5)*.73+2.61
		else:
			location+=Vector2(.285*((i%3)-1),.04*(i%5-2)).rotated(PI-desired_yaw)
		var destination=Vector3(location.x,foot_y(location,c),location.y)
		if instant or m.stage in ["","survey","rest"] or m.pos.distance_to(destination)>13.:
			m.pos=destination
			m.yaw=desired_yaw
		if rate>0 or instant or changed or during:
			var old=m.pos
			var next=m.pos.lerp(destination,interp)
			var limit=dt*maxf(3.1,rate*5.6)*(20. if g.c.long_mode else 1.)
			m.pos=next if instant else m.pos.move_toward(next,limit)
			m.yaw=lerp_angle(m.yaw,desired_yaw,1.-exp(-dt*12.))
			var dist=old.distance_to(m.pos)
			var speed=dist/maxf(.0001,dt)
			m.motion=move_toward(m.motion,1. if motion or speed>.42 else .0,dt*6.)
			m.phase+=minf(dist,dt*3.8)/1.49
		if indoors and (instant or m.pos.distance_to(destination)<.53):
			m.stage="inside"
			m.pos=destination
			m.motion=.0
			m.body.hide()
			continue
		if w.stage=="gather" and not motion:m.pos.y=destination.y+.021*sin(time*3.11+i*.81)
		var cargo=w.cargo>0 and w.item in bags
		var target=1. if cargo else .0
		if instant or t.quiet or rate>=16.:m.freight=target
		elif rate>0.:m.freight=move_toward(m.freight,target,dt*3.876*sqrt(rate))
		if cargo and m.load.mesh!=bags[w.item]:m.load.mesh=bags[w.item]
		m.load.visible=m.freight>.01 and m.load.mesh!=null
		m.sled.visible=cargo or m.load.visible or w.order in g.s.stockpiles and w.stage in ["walk","gather"]
		if m.sled.visible:
			var turn_load=clampf(angle_difference(m.yaw,desired_yaw)*.346,-.38,.38)
			if instant or t.quiet:m.last_turn=.0
			elif rate>0:m.last_turn=lerpf(m.last_turn,turn_load,1.-exp(-dt*13.))
			m.sled.rotation.y=-m.last_turn
			var pulse=sin(4.*PI*m.phase)*.018*m.motion if not t.quiet else .0
			m.sled.position.y=pulse
			if m.load.visible:
				var lift=1.-smoothstep(.0,1.,m.freight)
				m.load.position=Vector3(.211*lift,.323+pulse+.416*lift,1.023-.39*lift).rotated(Vector3.UP,-m.last_turn)
				m.load.rotation=Vector3(.071*lift,-m.last_turn,.135*lift+pulse*.72)
		if stationary and active and not indoors and w.order!="station" and m.motion<.38:
			var ph=time*(2.5+.37*fposmod(i*.49,1.))+i*3.086
			var stoop=.5+.5*sin(ph)
			body.work_action="collect" if w.stage=="gather" else "labor"
			body.work_bend=.136+.212*stoop
			body.tool_hand=0 if m.role in ["parent","technician"] else 1
			body.work_contact=Vector3((1. if body.tool_hand else -1.)*.278,1.185-.334*stoop,-.381-.109*stoop)
			body.work_slope=-.18+cos(ph)*.24
			if bench:
				body.work_bend=.125+.026*stoop
				body.work_contact=Vector3((1. if body.tool_hand else -1.)*.167,1.093+.069*cos(ph),-.355-.048*sin(ph))
		else:
			body.work_action=""
			body.tool_hand=-1
			body.work_bend=0.
		m.stage=w.stage
		show_body(body,m.role,m.pos,m.yaw,m.motion,m.phase,instant)
	if not during:habits(dt,rate,instant,changed)
	else:
		for actor in people:actor.body.hide()
	# The old keeper remains in the foreground at the handover. As the
	# waiting room empties, the platform clears without reusing workers.
	if during and g.s.tour<3:
		var p=PLATFORM
		if last_tour!=g.s.tour:
			begin_words(R.TOUR[g.s.tour][0])
			last_tour=g.s.tour
		elder.listener=t.cam.position
		elder.line_time=voice_position if voice_position>=0 else elder.line_time+dt
		var beat=elder.line_time
		elder.pass_book=smoothstep(1.741,2.891,beat)*(1.-smoothstep(4.317,5.784,beat)) if g.s.tour==1 else .0
		show_body(elder,"keeper",p,PI-.29,.0,.0,true)
		gate_key.visible=g.s.tour==1
		if gate_key.visible:gate_key.follow(elder,beat,elder.pass_book)
	else:elder.visible=false
	for i in waiting.size():
		var actor=waiting[i]
		if not during or g.s.tour==1:actor.visible=false
		else:
			var pt=actor.position
			pt.y=t.lib.terrain.ground_height(pt.x,pt.z)+.014
			show_body(actor,actor.costume,pt,actor.rotation.y,.0,i*.183,instant)
	boot_shade.multimesh.visible_instance_count=placed_shadows
func begin_words(tag:String):
	if not elder:return
	elder.begin_line("",.27 if tag=="key" else .18)
	if tag in voice_tracks:
		var clip=voice_tracks[tag]
		elder.voice_track(Marshalls.base64_to_raw(clip.pose),clip.seconds)
func habits(dt:float,rate:float,instant:bool,changed:bool):
	# Keep a small pool of full skeletons. Off-camera residents still
	# go about their day's errands in neighbors.gd.
	var visible_ids={}
	var eye=t.cam.global_position
	for p in g.s.neighbors:
		if p.stage=="inside":continue
		if p.stage=="outside" and (not g.is_day() or p.id%3==2):continue
		var pos=p.pos*2.
		var yaw=p.yaw+PI
		var walking=p.stage in ["on_foot","heading_home"]
		if walking:
			var reached=g.travel_sample(p,g.s.time-g.c.get("accounted",g.s.time)+fraction)
			pos=Vector2(reached.x,reached.y)*2.
			yaw=reached.z+PI
		if p.stage=="outside":
			var spot=posmod(int(p.id/3)*2+p.id%3,12)
			pos.x=(1. if spot%2 else -1.)*(5.463+int(spot/2)%3*3.09)
			pos.y=-34.28+int(spot/6)*.66
			pos.x+=.32*cos(p.id*1.85)
			yaw=PI+sin(p.id*1.38)
		elif p.stage=="standing":
			var b=g.s.buildings.get(p.at,{})
			var rot=b.get("rot",0)
			var side=1.01 if p.id%2==0 else -1.04
			pos+=Vector2(side,.693+(p.id%3)*.332).rotated(-rot*PI*.5)
			yaw=rot*PI*.5+side*.37
		else:pos+=Vector2(.341*(p.id%3-1),.061*(p.id%5-2)).rotated(PI-yaw)
		var dst=Vector3(pos.x,foot_y(pos,g.round_cell(p)),pos.y)
		if dst.distance_squared_to(eye)>26900. or not t.cam.is_position_in_frustum(dst+Vector3.UP):continue
		visible_ids[p.id]=[dst,yaw,walking]
	for m in people:
		if m.id not in visible_ids:m.body.hide();m.id=-1
	for id in visible_ids:
		var row=visible_ids[id]
		var pos=row[0]
		var yaw=row[1]
		var walk=row[2]
		var person=g.s.neighbors[id]
		var child=person.role=="child"
		var years=(g.s.time-g.c.people[person.pid].born)/525600.
		var role="apprentice" if child else ["traveller","parent","apprentice","climber"][person.pid%4]
		var unit={}
		for m in people:
			if m.id==id and m.role!=role:m.body.hide();m.id=-1
			if m.id==id:unit=m;break
			if m.id<0 and m.role==role:unit=m
		if unit.is_empty():
			var body=make(112+id,role,.916+.072*absf(cos(1.321*id)))
			unit={"id":-1,"role":role,"body":body,"yaw":yaw,"pos":pos,"stride":.0,"motion":.0}
			people.append(unit)
		var stature=clampf(.585+years*.023,.64,.85) if child else .891+.087*absf(cos(1.321*person.pid))
		unit.body.scale=Vector3.ONE*stature
		if unit.id!=id or unit.get("pid",-1)!=person.pid or instant or unit.pos.distance_to(pos)>6.:
			unit.pid=person.pid
			unit.id=id;unit.pos=pos;unit.yaw=yaw
		if rate>0 or changed:
			var prior=unit.pos
			unit.pos=unit.pos.move_toward(unit.pos.lerp(pos,1.-exp(-dt*clampf(12.+rate,12.,45.))),dt*maxf(3.1,rate*5.6)*(20. if g.c.long_mode else 1.))
			unit.stride+=minf(unit.pos.distance_to(prior),dt*3.6)/(1.376*stature)
			unit.motion=move_toward(unit.motion,1. if walk and unit.pos.distance_to(prior)>dt*.19 else .0,dt*6.)
			unit.yaw=lerp_angle(unit.yaw,yaw,1.-exp(-dt*12.))
		show_body(unit.body,unit.role,unit.pos,unit.yaw,unit.motion,unit.stride,instant)
