extends "res://sim/registry.gd"
## A posting is an actual workplace. Each resident may belong to only one
## crew. Reassignment moves that crew from its current point, even mid-trip.
const Lanes=preload("res://sim/lanes.gd")
const CREW_SIZE=10
const BASES={"mine":"coal","water":"pump","food":"farm","shop":"mill","care":"clinic",
	"build":"grid","study":"lab","rail":"north","heat":"boiler"}
const SATELLITES={"pit":"mine","water":"water","farm":"food","mill":"shop","clinic":"care",
	"lab":"study","yard":"rail","geo":"heat","plant":"heat","exchanger":"heat"}
const TRADES={"mine":["矿工"],"water":["泵工","给水员"],"food":["农艺员"],"shop":["机床工","检修员"],
	"build":["电工","检修员"],"study":["教师","测绘员"],"rail":["列车员","司机"],"heat":["司炉工"],"care":["护理员","医生"]}
const HOME_STOPS=["west","old","east"]
var lanes=Lanes.new()

func max_teams() -> int:
	return maxi(0,mini(ceili(s.resident_total/85.0),s.teams_base+built("dorm")+int(tech("C3"))+int(tech("C4"))+bonus("teams")-s.away-s.callup-s.worker_loss-int(s.sick/145)))

func team_total() -> int:
	var num=0
	for value in s.jobs.values(): num+=value
	return num

func rebalance() -> void:
	var excess=team_total()-max_teams()
	if excess<=0: return
	for id in ["study","shop","rail","build","mine","food","water","care","heat"]:
		if not id in s.jobs:continue
		var n=mini(excess,maxi(0,s.jobs[id]-1))
		s.jobs[id]-=n
		excess-=n
	for id in ["study","shop","rail","build","mine","care","food","water","heat"]:
		if not id in s.jobs:continue
		if excess<=0: break
		if s.jobs[id]>0:
			s.jobs[id]-=1
			excess-=1
	news("有人离岗了。已优先保留供水、口粮和供暖的人手。","hall",true)

func has_clock()->bool:
	return s.has("live")

func enable_town(log_command:=true):
	if has_clock():
		lanes.sync(s.live)
		return
	# The boiler crew was previously implicit. Make it visible, including for
	# an older game, without taking a worker away from another facility.
	s.jobs["heat"]=1
	s.teams_base+=1
	# Earlier saves included automatic attendants at existing heat stations,
	# clinics and railway yards. Give those jobs names from the same roster.
	# A newly constructed facility never supplies its own workers.
	if s.turn>0 and not s.budget.is_empty():
		var needed={}
		for type in s.budget.values():
			if type in SATELLITES:
				var sector=SATELLITES[type]
				needed[sector]=needed.get(sector,0)+1
		for job in needed:
			if s.jobs[job]==0:continue
			var base_required=0 if job=="food" or (job=="water" and tech("C4")) else 1
			var cap=mini(needed[job]+base_required,D.JOBS[job][2])
			if s.jobs[job]>=cap:continue
			var delta=mini(cap-s.jobs[job],maxi(0,ceili(s.resident_total/85.)-team_total()))
			s.jobs[job]+=delta
			s.teams_base+=delta
	s["live"]={"version":2,"minute":0,"opening":{},"accounts":{},"quote":{},"carry":{},
		"paved":0,"network":"","links":[],"teams":[],"next_id":0,"dispatch":0,"present":{},
		"sites":{},"task_id":0,"arrival":-1,"climate":{},"petition_after":0,"recovery":{},
		"next_notice":0,"guide":{},"breaks":[],"day_count":0,"audited":0}
	lanes.sync(s.live)
	rebalance()
	for job in s.jobs:
		for i in s.jobs[job]:add_team(job,BASES[job])
	while s.live.teams.size()<max_teams():add_team("","")
	roster_check()
	for slot in s.budget:
		var post="site_"+str(slot)
		var category=work_type(post)
		if category=="":continue
		var moving=crew_at(BASES[category])
		if moving.is_empty() or moving.size()==1 and not (category=="food" or category=="water" and tech("C4")):continue
		moving.back().post=post
		moving.back().dest=post
		moving.back().at=lanes.door(post)
	sync_employment()
	if log_command and s.get("replayable",false):s.command_log.append([s.turn,"_live","",0])

func time_now()->int:
	return s.turn*720+int(s.live.minute if has_clock() else 0)

func time_label(mins:int)->String:
	var value=posmod(mins+360,1440)
	return "%02d:%02d"%[int(value/60),value%60]

func duration_text(minutes:int)->String:
	var t=maxi(0,minutes)
	if t<60:return str(t)+" 分钟"
	if t<1440:return str(int(t/60))+" 小时"+(" %d 分"%(t%60) if t%60 else "")
	return str(int(t/1440))+" 天"+(" %d 小时"%int((t%1440)/60) if t%1440>=60 else "")

func work_type(location:String)->String:
	if location in BASES.values():return BASES.find_key(location)
	if not location.begins_with("site_"):return ""
	return SATELLITES.get(s.budget.get(location.trim_prefix("site_"),""),"")

func place_title(post:String)->String:
	if post=="road":return "修路现场"
	if post.begins_with("site_"):
		var key=post.trim_prefix("site_")
		var id=s.budget.get(key,"")
		return (D.PLANTS[id][0] if id in D.PLANTS else "工地")+" %02d"%(int(key)+1)
	return PLACE.title(post) if not post.is_empty() else "待命"

func crew_at(post:String)->Array:
	if not has_clock():return []
	var list=[]
	for member in s.live.teams:
		if member.post==post:list.append(member)
	# A minus click recalls the latest dispatch before removing a veteran.
	list.sort_custom(func(a,b):return a.uid<b.uid if a.assigned==b.assigned else a.assigned<b.assigned)
	return list

func at_work(job:String)->int:
	return s.live.present.get(job,0) if has_clock() else int(s.jobs.get(job,0))

func operating(kind:String)->int:
	if not has_clock() or not kind in SATELLITES:return built(kind)
	var total=0
	for key in s.budget:
		if s.budget[key]==kind and s.live.sites.has("site_"+str(key)):total+=1
	return total

func land(site:int)->String:
	if site<0 or site>=Lanes.V.SITES.size():return ""
	var p=Lanes.V.SITES[site]
	if p[1]<=-32:return "rail"
	if p[0]<=-65:return "coal"
	if p[0]>=57:return "river"
	if p[1]>=47:return "sun"
	return "town"

func legacy_gain(kind:String)->int:
	# In older saves, the event gain and the location bonuses used a
	# common counter. Only staffed sites should earn a land bonus now.
	var gain=bonus("pump" if kind=="water" else "ration")
	if gain==0:return 0
	for key in s.budget:
		if s.budget[key]!=kind:continue
		if kind=="water" and land(int(key))=="river":gain-=180
		elif kind=="farm" and land(int(key))=="sun":gain-=160
	return gain

func site_yield(kind:String,only:int)->int:
	if not has_clock():return bonus("pump" if kind=="water" else "ration")
	var gain=0
	for key in s.budget:
		if s.budget[key]!=kind or not s.live.sites.has("site_"+str(key)):continue
		var place=land(int(key))
		if (kind=="water" and place=="river") or (kind=="farm" and place=="sun"):gain+=only
	return gain

func add_team(job:String,post:String):
	var l=s.live
	var uid=l.next_id
	l.next_id+=1
	var origin=lanes.door(post if post!="" else HOME_STOPS[uid%3])
	l.teams.append({"uid":uid,"members":[],"job":job,"post":post,"dest":post,
		"at":origin,"trip":{},"leave":0,"eta":0,"slot":0,"run":{},"target":origin,
		"since":time_now(),"task":-1,"home":HOME_STOPS[uid%3],"assigned":0})

func roster_check():
	# The roster is checked on arrival/departure, illness or the change of
	# year. It never invents an employee when a named person has emigrated.
	var claimed={}
	var vacancies=[]
	for team in s.live.teams:
		var ids=[]
		for pid in team.members:
			if not claimed.has(pid) and employed(pid):
				ids.append(pid)
				claimed[pid]=true
		team.members=ids
		if ids.size()<CREW_SIZE:vacancies.append(team)
	if vacancies.is_empty():return
	for team in vacancies:
		var skills=TRADES.get(team.job,[])
		for attempt in [0,1]:
			var offset=(team.uid*139+13)%s.register.size()
			for j in s.register.size():
				if team.members.size()>=CREW_SIZE:break
				var pid=(j+offset)%s.register.size()
				if claimed.has(pid) or not employed(pid):continue
				if attempt==0 and s.register[pid][2] not in skills:continue
				team.members.append(pid)
				claimed[pid]=true
			if team.members.size()>=CREW_SIZE:break
		if not team.members.is_empty():
			team.home=HOME_STOPS[home_for_person(team.members[0]).zone]
	s.live.dispatch+=1

func posted_to(person:int)->Dictionary:
	if not has_clock():return {}
	for team in s.live.teams:
		if person in team.members:return team
	return {}

func crew_name(team:Dictionary)->String:
	if team.members.is_empty():return "还缺人"
	return person_name(team.members[0])

func position_of(team:Dictionary,when_min:float)->Vector2:
	if team.trip.is_empty():return Vector2(team.at)
	return Lanes.position(team.trip,when_min-team.leave)

func walk_to(team:Dictionary,dest:String,door:Vector2i,force:=false)->bool:
	if not force and team.dest==dest and team.target==door:return true
	var here=lanes.near(Vector2i(position_of(team,time_now()).round()))
	var trip=lanes.walk(here,door)
	if trip.is_empty():return false
	team.dest=dest
	team.at=here
	team.target=door
	team.leave=time_now()
	team.eta=time_now()+trip.minutes
	team.trip=trip if trip.minutes>0 else {}
	team.since=team.eta
	team.run={}
	s.live.dispatch+=1
	return true

func recount():
	var l=s.live
	var current=s.jobs.duplicate()
	for job in current:current[job]=0
	l.arrival=-1
	l.sites.clear()
	# Reserve bays while travelling. Arrivals should not shuffle a whole
	# row of people from one workbench to the next.
	var occupied={}
	var new_postings=[]
	for team in l.teams:
		if team.post=="":team["bay"]="";continue
		if not occupied.has(team.post):occupied[team.post]={}
		if team.get("bay","")==team.post and not occupied[team.post].has(team.slot):
			occupied[team.post][team.slot]=true
		else:new_postings.append(team)
	for team in new_postings:
		var idx=0
		while occupied[team.post].has(idx):idx+=1
		team.slot=idx
		team["bay"]=team.post
		occupied[team.post][idx]=true
	for team in l.teams:
		if not team.trip.is_empty():
			if team.eta>time_now():
				if l.arrival<0 or team.eta<l.arrival:l.arrival=team.eta
				continue
			team.at=team.target
			team.trip={}
			if team.post!="":pulse("arrive_work",team.post)
			l.dispatch+=1
		if team.post=="" or team.members.is_empty():continue
		l.sites[team.post]=l.sites.get(team.post,0)+1
		current[team.job]+=1
	l.present=current

func sync_employment(force_people:=false):
	if not has_clock():return
	var l=s.live
	lanes.sync(l)
	var size=max_teams()
	if team_total()>size:rebalance()
	# A statutory change can remove posts without a player command.
	var left=s.jobs.duplicate()
	for t in l.teams:
		if t.job=="":continue
		if left.get(t.job,0)>0:left[t.job]-=1
		else:
			t.job=""
			t.post=""
			t.task=-1
	var revised=l.teams.size()!=size
	for i in range(l.teams.size()-1,-1,-1):
		if l.teams.size()<=size:break
		if l.teams[i].post=="":l.teams.remove_at(i)
	while l.teams.size()<size:add_team("","")
	if force_people or revised:roster_check()
	var engineers=[]
	for t in l.teams:
		if t.job=="build":engineers.append(t)
	var open=[]
	for order in s.construction:
		if not order.has("uid"):
			l.task_id+=1
			order["uid"]=l.task_id
			if not order.has("minutes"):
				order["minutes"]=int(order.duration)*720
				order["remain"]=int(order.left)*720
		order["worker"]=-1
		for t in engineers:
			if t.task==order.uid:order.worker=t.uid
		if order.worker<0:open.append(order)
	var idle=[]
	for t in engineers:
		if s.construction.any(func(k):return k.worker==t.uid):continue
		t.task=-1
		idle.append(t)
	for task in open:
		if idle.is_empty():break
		var next=idle[0]
		if task.id=="road":
			var front=lanes.near(Vector2i(Lanes.work_front(task)[0].round()))
			var dispatch=nearest_engineer(idle,front)
			if dispatch.is_empty():continue
			next=dispatch.team
		next.task=task.uid
		task.worker=next.uid
		idle.erase(next)
	for t in l.teams:
		var destination=t.post if t.post!="" else t.home
		var point=lanes.door(destination)
		if t.job=="build" and t.task>=0:
			for order in s.construction:
				if order.worker!=t.uid:continue
				destination=order.where
				point=lanes.near(Vector2i(Lanes.work_front(order)[0].round())) if order.id=="road" else lanes.door(destination)
				break
		walk_to(t,destination,point)
	recount()
	l.dispatch+=1

func nearest_engineer(candidates:Array,gate:Vector2i)->Dictionary:
	var best={}
	for t in candidates:
		if t.job!="build" or t.task>=0:continue
		var here=lanes.near(Vector2i(position_of(t,time_now()).round()))
		var trip=lanes.walk(here,gate)
		if not trip.is_empty() and (best.is_empty() or trip.minutes<best.minutes):
			best={"team":t,"minutes":trip.minutes}
	return best

func roads_preview(code:String)->Dictionary:
	lanes.sync(s.live)
	var q=lanes.survey(code)
	if q.why!="":return q
	if s.construction.any(func(task):return task.id=="road" and lanes.overlaps(task.cells,q.cells)):q.why="这段已经有人在铺了。换个终点，或者从路口分出去。"
	elif free_crew()<1:q.why="工程队都在忙。可以调派一组人来帮工。"
	else:q.why=missing(q.cost)
	if q.why=="":
		var dispatch=nearest_engineer(s.live.teams,q.start)
		if dispatch.is_empty():q.why="工程队到不了这个路口。"
		else:
			q["arrival"]=dispatch.minutes
			q["chief"]=crew_name(dispatch.team)
	return q

func order_road(code:String)->String:
	if not has_clock():return "得先进入城镇。"
	var project=roads_preview(code)
	if project.why!="":return project.why
	spend(project.cost)
	s.construction.append(project)
	news("工程队开始铺路。这段路长 %d 米。"%project.metres,"grid")
	pulse("build")
	return ""

func open_road(task:Dictionary):
	var l=s.live
	l.links.append({"cells":task.cells,"length":task.metres,"at":time_now(),"uid":task.uid})
	l.paved+=task.metres
	l.network+="|"+Lanes.key(task.start,task.finish)
	lanes.sync(l)
	for team in l.teams:
		if team.trip.is_empty():continue
		var here=lanes.near(Vector2i(position_of(team,time_now()).round()))
		var next=lanes.walk(here,team.target)
		if not next.is_empty() and next.minutes<team.eta-time_now():walk_to(team,team.dest,team.target,true)
	news("新路通了。走这段路能省 "+duration_text(maxi(0,task.was-task.will))+"。","grid",true)
	pulse("done")
func office_limit(address:String)->int:
	var job=work_type(address)
	if job=="":return 0
	return 1 if address.begins_with("site_") else D.JOBS[job][2]

func eligible_target(address:String)->String:
	var job=work_type(address)
	if job=="":return "这里没有可调配的岗位。"
	if crew_at(address).size()>=office_limit(address):return "这处岗位已经满了。"
	return ""

func change_post(worker:Dictionary,dest:String)->String:
	var new_job=work_type(dest)
	if dest!="":
		var why=eligible_target(dest)
		if why!="":return why
		if worker.job!=new_job and s.jobs[new_job]>=D.JOBS[new_job][2]:return "该行业的人手已满。可在同类建筑之间调人。"
		var start=lanes.near(Vector2i(position_of(worker,time_now()).round()))
		if lanes.walk(start,lanes.door(dest)).is_empty():return "道路不通，这组工人无法到达。"
	var prior=worker.job
	if prior!="":s.jobs[prior]-=1
	worker.post=dest
	worker.job=new_job
	worker.task=-1
	worker.assigned=s.serial
	if new_job!="":
		s.jobs[new_job]+=1
		if new_job=="water" and s.jobs.water>=4:note("sent_water")
	sync_employment()
	if dest!="":
		pulse("crew",[worker.uid,dest,worker.eta-time_now()])
	return ""

func staff_site(address:String,amount:int)->String:
	if not has_clock() or absi(amount)!=1 or work_type(address)=="":return "这里没有可调配的岗位。"
	if amount<0:
		var chosen=crew_at(address)
		if chosen.is_empty():return "这里已经没有工人。"
		return change_post(chosen.back(),"")
	var free=crew_at("")
	if free.is_empty():return "没有待命的工人。先选一处可以少派人的建筑。"
	var next=free.back()
	for worker in free:
		if worker.assigned>next.assigned:next=worker
	return change_post(next,address)

func transfer_people(code:String)->String:
	if not has_clock():return "请先回到城镇。"
	var pair=code.split(",")
	if pair.size()!=2 or pair[0]==pair[1] or work_type(pair[1])=="":return "请选择两个不同的工作地点。"
	var from_here=crew_at(pair[0])
	if from_here.is_empty():return "这里已经没有工人。"
	return change_post(from_here.back(),pair[1])

func staff(job:String,dir:int)->String:
	if not D.JOBS.has(job) or not s.jobs.has(job) or absi(dir)!=1:return "请先选一个岗位。"
	if has_clock():
		var base=BASES[job]
		if dir<0 and crew_at(base).is_empty():
			for unit in s.live.teams:
				if unit.job==job:return change_post(unit,"")
		if dir>0:
			for key in s.budget:
				var site="site_"+str(key)
				if work_type(site)==job and crew_at(site).is_empty() and not crew_at(base).is_empty():
					return staff_site(site,1)
		return staff_site(base,dir)
	var after=s.jobs[job]+dir
	if after<0:return "这里已经没有工人。"
	if after>D.JOBS[job][2]:return "岗位已满。"
	if dir>0 and team_total()>=max_teams():return "先从其他岗位调出一组。"
	s.jobs[job]=after
	if job=="water" and after>=4:note("sent_water")
	return ""

func opening_crew(kind:String)->Dictionary:
	if not has_clock() or not SATELLITES.has(kind):return {}
	var job=SATELLITES[kind]
	var standby=crew_at("")
	if not standby.is_empty() and s.jobs[job]<D.JOBS[job][2]:return standby.back()
	var origin=crew_at(BASES[job])
	return origin.back() if origin.size()>1 else {}

func opening_notice(kind:String)->String:
	if not SATELLITES.has(kind):return "建成后不用另派工人。"
	var group=opening_crew(kind)
	if group.is_empty():return "照现在的排班，完工后还缺 10 人。可从别处调人。"
	if group.post=="":return "照现在的排班，完工后会派 10 名待命工人来。"
	var from_post=place_title(group.post)
	var left=(crew_at(group.post).size()-1)*10
	return "照现在的排班，完工后从%s调 10 人，原处还剩 %d 人。"%[from_post,left]

func post_new_site(kind:String,site:int):
	if not has_clock() or not SATELLITES.has(kind):return
	var post="site_"+str(site)
	if not crew_at(post).is_empty():return
	var next=opening_crew(kind)
	if next.is_empty():
		news(place_title(post)+"已建好。还缺 10 人，点建筑就能调派。",post,true)
		return
	var source=place_title(next.post) if next.post!="" else "待命工人"
	var moved=change_post(next,post)
	if moved!="":news(place_title(post)+"已建好。"+moved,post,true)
	else:news(place_title(post)+"建好了。"+source+"中有 10 人调到这里，到岗后开工。",post)

func crew_for(order:Dictionary)->Dictionary:
	if not has_clock() or not order.has("worker"):return {}
	for team in s.live.teams:
		if team.uid==order.worker:return team
	return {}

func time_to_work(order:Dictionary)->int:
	var group=crew_for(order)
	if group.is_empty():return -1
	return maxi(0,group.eta-time_now())

func work_ratio(order:Dictionary)->float:
	if order.has("minutes"):return 1.-float(order.remain)/order.minutes
	return 1.-float(order.left)/order.duration

func expected_finish(order:Dictionary)->String:
	if not order.has("minutes"):return duration_text(order.left*720)
	var gap=time_to_work(order)
	if gap<0:return "等工程队"
	return duration_text(gap+order.remain)
