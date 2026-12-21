extends RefCounted
## Each building crew has a named foreperson and a second resident on errands.
## Their paths use the exact cells and times in the simulation. A delivery
## worker can leave while the rest of the group keeps a workplace running.
const Lane=preload("res://sim/lanes.gd")
const Place=preload("res://data/places.gd")
const Valley=preload("res://world/valley.gd")
const TRIPS={"water":["old","west","east"],"mine":["boiler","grid","store"],"food":["store","old","east"],
	"shop":["grid","pump","north"],"care":["west","east","old"],"study":["school","hall","mill"],
	"rail":["store","mill","signal"],"build":["mill","store","grid"],"heat":["pipe","mill","coal"]}
var minute=.0
var people=[]
var leaders={}
var wood={}
var revision=-1
var enabled=false
var paving=0

func clear():
	people.clear()
	leaders.clear()
	wood.clear()
	enabled=false
	revision=-1
	paving=-1

func work_coat(team:Dictionary,helper:bool)->String:
	# The crew, not its position in the renderer's pool, chooses the coat.
	# A miner helping at the pump keeps the same boots, hat and tool case.
	var i=team.uid
	match team.job:
		"care":return "medic" if not helper else "teacher"
		"study":return "teacher" if not helper else "apprentice"
		"food":return ["climber","foreman","traveller","stoker"][(i+int(helper)*2)%4]
		"rail":return "keeper" if not helper else "technician"
		"heat":return "stoker" if not helper else "foreman"
		"build":return "technician" if not helper else "foreman"
		"shop":return ["stoker","foreman","technician"][(i+1+int(helper))%3]
		"":return ["teacher","parent","foreman","climber"][i%4]
	var gear=["technician","foreman","stoker"]
	return gear[(i+(1 if helper else 0))%3]

func sync(game):
	var l=game.s.live
	minute=game.time_now()
	if enabled and l.dispatch==revision and l.paved==paving:return
	var map=game.lanes
	enabled=true
	revision=l.dispatch
	if paving!=l.paved:
		paving=l.paved
		wood=map.built.duplicate()
	leaders.clear()
	people.clear()
	var runners=[]
	for crew in l.teams:
		if crew.members.is_empty():continue
		var uid=crew.uid
		var site=crew.dest
		var home=crew.home
		var point=Vector2(crew.target)
		var target=point
		var project={}
		if site.begins_with("site_"):
			var lot=Valley.SITES[int(site.trim_prefix("site_"))]
			target=Vector2(lot[0],lot[1])
		elif site in Place.PLACES:
			var center=Place.loc(site)
			target=Vector2(center.x,center.z)
		if crew.task>=0: 
			for work in game.s.construction:
				if work.uid==crew.task:project=work
		var facing=(target-point).normalized()
		if facing.length_squared()<.1:facing=Vector2.UP
		var side=Vector2(facing.y,-facing.x)
		var offset=side*([.0,.85,-.85,1.65,-1.65,2.45,-2.45,3.2][crew.slot%8])
		if not map.streets.valid(Vector2i((point+offset).round())):offset=-facing*minf(2.2,crew.slot*.68)
		if crew.job in ["water","shop"] and crew.task<0 and not site.begins_with("site_"):
			# Keep the working area beside the gate clear for arrivals.
			facing=Vector2.UP
			var bay=crew.slot%5
			if crew.job=="water":
				offset=Vector2([34.48,32.47,31.40,29.73,28.23][bay],-3.21)-point
			else:
				offset=Vector2([-33.59,-35.03,-36.49,-37.94,-29.13][bay],-10.41)-point
		var row={"crew":crew,"center":point,"station":point+offset,"look":facing,"active":project,"run":{},"helper":false,"outfit":work_coat(crew,false)}
		leaders[uid]=people.size()
		people.append(row)
		if crew.post=="" or crew.members.size()<2:continue
		var runner=row.duplicate()
		runner.helper=true
		runner.outfit=work_coat(crew,true)
		if site=="pump":
			runner.station=Vector2(29.07-crew.slot*1.09,-4.87)
		else:runner.station-=facing*.91
		var visits=TRIPS.get(crew.job,[home])
		var errand=visits[crew.uid%visits.size()]
		if site==errand:errand=home
		runner.run=map.walk(crew.target,map.door(errand))
		runners.append(runner)
	people.append_array(runners)

func evaluate(row:Dictionary):
	var team=row.crew
	var travel=team.trip
	var t=minute-team.leave
	var p=row.station
	var dir=row.look
	var moving=false
	var reverse=false
	var depot=false
	if not travel.is_empty():
		t=clampf(t-(.35 if row.helper else .0),.0,travel.minutes)
	elif not row.active.is_empty() and row.active.id=="road" and row.active.remain>0:
		var task=row.active
		var front=Lane.work_front(task)
		dir=front[1]
		p=front[0]-dir*.556
		p+=Vector2(dir.y,-dir.x)*(.462 if row.helper else -.462)
		moving=true
	elif row.helper and not row.run.is_empty() and row.run.minutes>0:
		var path=row.run
		var duration=path.minutes*2+32.
		var phase=fposmod(minute-team.since+(team.uid*67. if team.since==0 else .0),duration)
		if phase>=17.:
			t=phase-17.
			if t>=path.minutes:
				reverse=true
				t=minf(path.minutes,2.*path.minutes+15.-t)
			travel=path
			depot=true
	if not travel.is_empty():
		p=Lane.position(travel,t)
		dir=(Lane.position(travel,t+.61)-Lane.position(travel,t-.61)).normalized()
		if dir.length_squared()<.05:dir=row.look
		if reverse:dir=-dir
		var across=Vector2(dir.y,-dir.x)
		p+=across*(.36 if row.helper else -.21)
		if not depot:
			var finish=smoothstep(maxf(.0,travel.minutes-maxf(2.45,.71*row.station.distance_to(row.center))),travel.minutes,t)
			p+=(row.station-row.center-across*(.36 if row.helper else -.21))*finish
			dir=dir.lerp(row.look,finish).normalized()
		elif t<1.46:
			p+=(row.station-row.center)*(1.-smoothstep(.0,1.46,t))
		moving=t>.01 and t<travel.minutes-.01
	return [p,dir,moving]

func lift(p:Vector2)->float:
	return .108 if wood.has(Vector2i(p.round())) else .0

func pose(walker:Dictionary,idx:int,dt:float,snap:bool,streets):
	var row=people[idx]
	var status=evaluate(row)
	var point:Vector2=status[0]
	var facing:Vector2=status[1]
	var body=walker.body
	var prev=walker.anchor
	var angle=atan2(-facing.x,-facing.y)
	var fresh=snap or walker.cycle==0 or walker.get("employee",-1)!=row.crew.uid
	if fresh:walker.weight=float(row.crew.uid%13)/13.
	var distance=point.distance_to(prev)
	walker.employee=row.crew.uid
	walker.anchor=point
	walker.motion=1. if status[2] else .0
	if row.crew.dest=="road" and row.crew.trip.is_empty():
		walker.motion=clampf(distance/maxf(.0001,dt)*.38,.0,.61) if dt>0 else .0
	walker.yaw=lerp_angle(walker.yaw,angle,1. if fresh else 1.-exp(-18.*dt))
	body.rotation.y=walker.yaw
	body.position=Vector3(point.x,streets.floor_at(point.x,point.y)+lift(point),point.y)
	if not fresh:
		walker.weight+=minf(distance,dt*3.46)/(body.period*body.height)
	walker.cycle+=1
	var job=row.crew.job
	var at_bench=not row.helper and row.crew.trip.is_empty() and row.crew.task<0 and job in ["water","shop"]
	var assembling=job=="build" and row.crew.trip.is_empty() and not row.active.is_empty()
	walker["device"]="carpenter" if assembling and row.active.id=="road" else "shop" if assembling and not row.helper else job if at_bench else ""
	if at_bench or assembling:
		body.rotation.y=angle
		walker.yaw=angle
	body.idle_kind=0 if at_bench or status[2] else 4 if job in ["build","mine","shop","study"] else 3 if job in ["water","heat","care"] else 1
