extends "res://camp/education.gd"
## Regional traffic. The local path, the outbound leg and the loaded return
## are separate. No device clock, tween or camera can unload a shipment.
func parties()->Array:
	var result=[]
	for trip in [s.survey,s.second]:
		if trip.size():result.append(trip)
	return result

func team_at(key:String)->Dictionary:
	for trip in [s.survey,s.second]:
		if trip.get("id","")==key:return trip
	return {}

func trip_capacity()->int:
	return 1+int(researched("E1"))

func seal()->bool:
	return c.shift>=D.SEAL and c.shift<D.REOPEN

func road_rank(id:String)->int:
	return c.routes.get(id,{}).get("grade",0)

func wear(id:String)->int:
	var alarm=int(R.season(s.time).q==2)+int(temp_estimate(s.time)< -27.)
	return clampi(A.SITES[id][7]+alarm-int(road_rank(id)>0)-int(milestone("beacon"))-int(researched("F1")),0,2)

func temp_estimate(t:int)->float:
	return D.weather(R.shift(t),H.SEED).temp

func chosen_way(id:String)->String:
	if id in c.routes:return c.routes[id].via
	var parent=A.SITES[id][2]
	if parent!="home" and parent not in s.explored:return "home"
	return parent

func trail_nodes(id:String)->Array:
	var list=[]
	while id!="home" and list.size()<=A.SITES.size():
		list.push_front(id)
		id=chosen_way(id)
	return list

func leg_time(key:String,fast:bool,going_back:=false)->int:
	var d=A.SITES[key]
	var weather=.88 if R.season(s.time).q==0 else 1.19 if R.season(s.time).q==2 else 1.0
	var slow=1.+.15*d[7]
	var mode=1. if not fast else .76
	if milestone("beacon"):mode*=.80
	if researched("E4"):mode*=.72
	if researched("E1"):mode*=.90
	var trip=0.
	if d[4]>100:slow*=1.42
	if key in A.CITIES:slow*=1.14
	for stop in trail_nodes(key):
		var prev=chosen_way(stop)
		var km=A.SITES[stop][4]-(A.SITES[prev][4] if prev!="home" else 0)
		var road=road_rank(stop)
		trip+=km*[1.,.685,.354][road]
	var result=trip*32.*mode*slow*weather*(1.08 if going_back else 1.)
	return maxi(120,ceili(result/60.)*60)

func active_crew()->Array:
	var free=[]
	var ordered=[]
	for w in s.workers:
		if not working(w) or w.get("contract",""):continue
		var duty=record(w.order)
		var priority=int(duty.get("priority",0))
		var weight=(4000 if w.cargo else 0)+priority*100+(50 if w.stage=="labor" else 0)
		ordered.append([weight,w])
	ordered.sort_custom(func(a,b):return a[0]>b[0] if a[0]!=b[0] else a[1].id>b[1].id)
	var kept={}
	for row in ordered:
		var person=row[1]
		if person.order in s.buildings and kept.get(person.order,0)<s.buildings[person.order].lock:
			kept[person.order]=kept.get(person.order,0)+1
		else:free.append(person)
	free.reverse()
	return free

func field_candidates()->Array:
	return active_crew()

func road_cost(key:String,mode:String)->Dictionary:
	var dest=A.SITES[key]
	var step=road_rank(key)+1
	var link=chosen_way(key)
	var reach=dest[4]-(A.SITES[link][4] if link!="home" else 0)
	var base=ceili(reach/6.)+3
	if mode=="pass":base+=3
	var parts=(2+int(base/4.)) if step==1 else (6+int(base/2.))
	var steel=base+(step-1)*(2*base)
	if key=="boreal" and milestone("upper_map"):steel=ceili(steel*.5)
	return {"timber":base*(3 if step==1 else 2),"iron":steel,"parts":parts}

func remote_quote(key:String,purpose:="find",fast:=false,mode:="valley",headcount:=-1)->Dictionary:
	if key not in A.SITES or not known_trail(key):return {"why":"先查清通往这里的山路。"}
	var data=A.SITES[key]
	var old=key in s.explored
	var rank=road_rank(key)
	var work=purpose=="link"
	var needs=work and chosen_way(key)!="home" and road_rank(chosen_way(key))<rank+1
	var why=""
	if seal():why="暴风雪封住了山口。春季才能出发。"
	elif trail_nodes(key).any(func(k):return k in c.front):why="沿线正在交战。等队伍回来以后再出发。"
	elif not team_at(key).is_empty():why="已有一队人在这条线上。"
	elif parties().size()>=trip_capacity():why="没有空闲的考察队。"+("试制雪道与修车棚，能多派一队人。" if not researched("E1") else "等一队人回站后再来。")
	elif not old and purpose!="find":why="先派人探明这里。"
	elif old and purpose=="find":why="已经探明，选择回访或接通货线。"
	elif work and rank>=2:why="货运支线已通车。"
	elif work and needs:why="先把"+A.name_of(chosen_way(key))+"的线路修到"+A.LINE[rank+1]+"。"
	elif work and rank==1 and (not researched("E1") or not working_kind("yard")):why="先试制雪道与修车棚，再让货运站场开工。"
	elif purpose=="visit" and s.time-c.visits.get(key,[0])[0]<1440*28:why="上一批货还在归拢。"+R.year_short(c.visits[key][0]+1440*28)+" 以后可回访。"
	var gate=R.EXITS[data[3]]
	var approach=route_minutes(route_from_station(gate))
	if why=="" and not approach:why="北站通向"+A.GATES[data[3]]+"的路断了。"
	var risk=wear(key)
	var basecrew=maxi(2,data[5]-(1 if old and not work else 0))
	var count=clampi(headcount,basecrew,basecrew+2)
	var safe=int(fast)+count-basecrew
	var out=leg_time(key,fast)
	var back=leg_time(key,fast,true)
	var stop=data[6]*60
	if purpose=="visit":stop=ceili(stop*.4/60.)*60
	if work:
		stop=1440*(2+int(data[4]/40)+rank*3)+360*data[7]
		if mode=="pass":stop+=720
		if key=="lodge" and milestone("bridge"):stop=int(stop/2)
		stop=ceili(stop*basecrew/(count*60.))*60
	var extra=maxi(0,risk-safe)*360
	var span=out+stop+back+2*approach+extra
	var reserve=135
	var days=ceili((span+reserve)/1440.)
	var bill={"food":count*days,"water":count*2*days}
	if fast:bill.parts=1+int(data[4]/65)
	if work:
		var extra_cost=road_cost(key,mode)
		for good in extra_cost:bill[good]=bill.get(good,0)+extra_cost[good]
	var free=active_crew().size()
	if why=="" and free<count:why="这班只有 %d 人能走，还缺 %d 人。可等换班或减少留守人数。"%[free,count-free]
	if why=="" and c.shift<D.SEAL and s.time+span+180>=R.OPEN+D.SEAL*720:why="返程会撞上封山。缩短行程，或等开春。"
	if why=="":why=missing(bill)
	return {"id":key,"why":why,"purpose":purpose,"base":basecrew,"count":count,"fast":fast,"mode":mode,
		"total":span,"days":days,"reserve":reserve,"supply":bill,"risk":risk,"extra":extra,"out":out,"back":back,"stop":stop,"gate":gate,
		"free":free,"approach":approach,"via":chosen_way(key),"level":rank+1,"eta":s.time+span,"speedup":safe}

func request_trip(key:String,purpose:="find",fast:=false,mode:="valley",people:=-1)->String:
	if purpose not in ["find","link","visit"] or mode not in ["valley","pass"]:return "请选择一条可以走的线路。"
	var t=remote_quote(key,purpose,fast,mode,people)
	if t.why!="":return t.why
	var candidates=active_crew()
	pay(t.supply,"修路队带走的物资" if purpose=="link" else "考察队带走的补给")
	c.trip_id+=1
	t.merge({"at":s.time,"team":[],"left":0,"stage":"travel","serial":c.trip_id,"cargo":{},"decision":-1,
		"tag":"","people":0,"workers":0,"total_leg":0,"lost_time":0,"trail":"", "recalled":false})
	if s.survey.is_empty():s.survey=t
	else:s.second=t
	for j in t.count:
		var worker=candidates[j]
		worker.order=""
		worker.field=key
		if not worker.cargo:journey(worker,t.gate,"leaving")
		t.team.append(worker.id)
	s.outbound+=t.count
	changes.append(["dispatch",t.serial])
	stamp("launch",key,{"task":purpose,"mode":mode,"fast":fast,"count":t.count,"bill":t.supply})
	headline("%d 人前往%s，带上%s。预计 %s 回站。"%[t.count,A.name_of(key),R.bill(t.supply),R.date(t.eta)],key,true)
	assign_needed=true
	roster()
	return ""

func party_time(t:Dictionary)->int:
	match t.stage:
		"travel":return maxi(t.out+t.stop+t.back+t.approach+t.extra,t.eta-s.time)
		"out":return t.left+t.stop+t.back+t.approach+t.extra
		"wait":return t.get("rest_out",0)+t.left+t.stop+t.back+t.approach
		"search":return t.left+t.back+t.approach
		"trade":return t.back+t.approach
		"crossing":return t.left+t.approach
		"home":return maxi(0,t.eta-s.time)
	return 0

func party_part(t:Dictionary)->String:
	return {"travel":"离开北站","out":"去程","wait":"避风","search":"筑路中" if t.get("purpose","")=="link" else "搜寻中",
		"trade":"等你回电","crossing":"折返" if t.get("recalled",false) else "返程","home":"即将到站"}.get(t.stage,"在外")

func party_pos(t:Dictionary)->float:
	var ratio=1.-clampf(float(t.left)/maxi(1,t.get("total_leg",1)),0.,1.)
	match t.stage:
		"travel":return .0
		"out":return ratio
		"wait":return 1.-float(t.get("rest_out",0))/maxi(1,t.out)
		"crossing":return (1.-ratio)*t.get("from_fraction",1.)
		"home":return 0.
	return 1.

func begin_leg(t:Dictionary,stage:String,duration:int):
	t.stage=stage
	t.left=duration
	t.total_leg=duration

func path_remaining(w:Dictionary)->int:
	var pt=Vector2(w.pos)
	var left=0.
	for j in range(w.step,w.route.size()):
		var node=w.route[j]
		var d=Vector2(node)-pt
		if d.length_squared()>.000001:left+=d.length()/maxf(.01,walking_speed(w,node,d.normalized())*w.stride)
		pt=Vector2(node)
	return ceili(left)

func party_home(t:Dictionary):
	t.stage="home"
	t.eta=s.time+1
	for id in t.team:
		var w=s.workers[id]
		if not w.cargo:journey(w,R.GATE,"heading")
		t.eta=maxi(t.eta,s.time+path_remaining(w))

func recall(key:=""):
	var t=s.survey if key=="" else team_at(key)
	if t.is_empty() or t.stage in ["home","trade","crossing"]:return
	t["recalled"]=true
	stamp("recall",t.id)
	if t.stage=="travel":
		party_home(t)
		return
	var f=party_pos(t)
	t.from_fraction=f
	begin_leg(t,"crossing",maxi(60,ceili(t.back*f/60.)*60))
	t.eta=s.time+t.left+t.approach

func working_kind(kind:String)->int:
	var heads=0
	for b in s.buildings.values():
		if b.kind==kind and b.enabled:heads+=arrived(b.id)
	return heads

func new_trails(key:String)->Array:
	var arr=[]
	for k in A.SITES:
		if k in s.explored or k in A.START:continue
		if A.SITES[k][2]==key or (k=="south" and s.explored.size()==1):arr.append(A.name_of(k))
	return arr

const Reunion=preload("res://data/revisits.gd")

func first_choice(id:String)->int:
	for row in c.returns:
		if row[1]==id:return row[7]
	return -1

func waiting_travellers(id:String)->int:
	var last=c.bunks.get(id,-1)
	if last==R.season(s.time).year:return 0
	var size=6+mini(10,int(A.SITES[id][4]/16))
	if id in A.SURFACE:
		var t=c.towns[id]
		if t.arrived>=0:return 0
		var remain=t.total-24
		for pact in c.signed.values():remain-=pact.waiting.get(id,0)
		size=mini(size,mini(8,maxi(0,remain)))
	return size

func revisit_choices(id:String)->Dictionary:
	var town=c.towns.get(id,{})
	var first=first_choice(id)
	var line=Reunion.caption(id,first)
	var approach="队员循着旧路标找到了约好的交货点。货物已经装箱，只等回风北站确认这趟该接人还是运货。"
	var name=line[0]
	var news=line[1] if first>=0 else approach
	var crate=route_yield(id,2)
	for k in crate:crate[k]=int(crate[k]*1.5)
	var extra="考察队随队带货，北站无需另派专列。"
	var people=waiting_travellers(id)
	if id in A.SURFACE:extra="队伍回到北站后，当地对回风镇的信任提高 5 点。"
	if id in A.CITIES:extra="把回执带回北站后，地下声望提高 5 点。"
	if id=="seventh" and people:news+="想来回风的几家人带着口粮，水在隧道口的地表水站装车。"
	if town.get("rule",false):
		var report="公所的人把昨天的发放记录送到车边，%d 人领到了口粮。"%town.get("last_supply",town.total)
		if town.get("crisis",false):report="公所的求援信还摆在接待站。当地的修缮用料要从北站另拨。"
		news=report+("从前的约定也记在账上。" if id in c.signed else "公所委托考察队把值班记录交回北站。")
		extra="带回本周的值班簿。要送去抢修用的材料，还得另派专列。"
		people=0
	if id in A.CITIES and not town.get("proof",false):extra+="附上原始配额单。"
	if id in c.towns and "food" in crate:
		crate.food=mini(crate.food,maxi(0,town.food-town.reserve))
		if crate.food==0:crate.erase("food")
	if not crate.size():crate={"parts":3}
	var option=["接回避寒的人",{"food":people*7,"water":people*5,"parts":3},"guests","接回 %d 人，其中 %d 人能上工。"%[people,int(people*.5)],people,int(people*.5)]
	if not people:
		option=["带回公所的信" if town.size() else "带回修配工具",{"parts":8,"iron":37},"courier","带回原始记录和工具。"+("当地争议降低一级。" if town.get("rule",false) and town.unrest>0 else ""),0,0]
	elif id in A.CITIES:news+="入口外有一批地表居民想去回风镇。"
	elif id not in A.POST:news+="另有一队赶路的人想跟车进镇。"
	else:news+="当地有几户人家想去回风镇安家。"
	return {"title":name,"story":news,"options":[["运回这车货",crate,"revisit",extra,0,0],option]}

func field_call(t:Dictionary):
	var id=t.id
	var at=A.SITES[id]
	var call=A.CALLS[id]
	var tag="signal:"+id+":"+str(t.serial)
	var options=[call[2],call[3]]
	var title=call[0]
	var story=call[1]
	if id=="seventh" and t.purpose=="find" and c.towns[id].proof:
		title="柜台两边的账"
		story="“你带来的副本我认得。”办事员从柜台底下翻出原件，“我可以替两边核一遍，也可以带你们去检修水厂。回程的水去隧道口装，地表铁路还留着一辆净水车。”"
		options=options.duplicate(true)
		options[0][0]="请办事员核对原件"
		options[0][3]="确认原来那本水账仍然有效。地下声望提高 5 点。"
		options[1][3]="水账原件保留，参加检修后地下声望提高 10 点。"
	if t.purpose=="visit":
		var visit=revisit_choices(id)
		title=visit.title
		story=visit.story
		options=visit.options
	t.stage="trade"
	t.choices=options.duplicate(true)
	t.signal=tag
	var details=[]
	for row in options:
		var note=row[3]
		if row[4]>0:
			var beds_left=maxi(0,s.population+row[4]-beds)
			if beds_left:note+="安顿后缺 %d 个床位。"%beds_left
		var cargo=choice_note(row[0],{},row[1],note,"返程带回")
		details.append(cargo)
	var sent="考察队出发时已领走 "+R.bill(t.supply)+"。两种安排都不另扣物资，等队伍回到北站再收货。"
	write_decision(tag,title,story,sent,"field" if id=="lodge" else at[9],details,at[0]+"    /    考察队来电")

func answer_field(tag:String,which:int)->bool:
	var id=tag.get_slice(":",1)
	var trip=team_at(id)
	if trip.is_empty() or trip.stage!="trade" or trip.get("signal","")!=tag:return false
	if which<0 or which>=trip.choices.size():return false
	var chosen=trip.choices[which]
	trip.cargo=chosen[1].duplicate()
	trip.decision=which
	trip.tag=chosen[2]
	trip.people=chosen[4]
	trip.workers=chosen[5]
	trip.choice=chosen[0]
	if trip.purpose=="visit" and id in c.towns:
		var town=c.towns[id]
		if trip.tag=="guests" and id in A.SURFACE:
			town.total-=trip.people
			trip.moved=true
		if trip.tag=="revisit" and trip.cargo.get("food",0)>0:town.food-=trip.cargo.food
	stamp("reply",id,{"answer":which})
	begin_leg(trip,"crossing",trip.back)
	trip.eta=s.time+trip.back+trip.approach
	headline("回电已发。队伍带着"+R.bill(trip.cargo)+"启程，预计 "+R.date(trip.eta)+" 回站。",id,true)
	return true

func survey_tick(duration:=1):
	for trip in parties():
		var key=trip.id
		var name=A.name_of(key)
		if trip.stage=="travel":
			if trip.team.all(func(id):return s.workers[id].stage=="survey"):
				begin_leg(trip,"out",trip.out)
				headline("队伍已经离开"+A.GATES[A.station(key)]+"，正在往"+name+"赶。",key)
		elif trip.stage=="home":
			if trip.team.all(func(id):return s.workers[id].field=="returning"):arrive_party(trip)
			elif trip.eta<=s.time:
				for id in trip.team:trip.eta=maxi(trip.eta,s.time+maxi(1,path_remaining(s.workers[id])))
		elif trip.stage!="trade":
			var step=duration
			while step>0 and trip.stage not in ["trade","home"]:
				var delta=mini(step,trip.left)
				trip.left-=delta
				step-=delta
				if trip.stage=="out" and trip.extra and trip.left<=trip.out*.32:
					trip.rest_out=trip.left
					trip.lost_time=trip.extra
					begin_leg(trip,"wait",trip.extra)
					trip.extra=0
					headline("去"+name+"的队伍正避风，约 "+R.span(trip.left)+" 后再走。",key,true)
				if trip.left>0:break
				match trip.stage:
					"wait":
						begin_leg(trip,"out",trip.out)
						trip.left=trip.rest_out
					"out":
						begin_leg(trip,"search",trip.stop)
						headline("队伍到了"+name+"，"+("开始修路。" if trip.purpose=="link" else "正在查找能带走的东西。"),key,true)
					"search":
						if trip.purpose=="link":
							open_line(trip)
							begin_leg(trip,"crossing",trip.back)
						else:field_call(trip)
					"crossing":party_home(trip)
					_:break
		if trip.stage not in ["trade","home"]:trip.eta=s.time+party_time(trip)

func arrive_party(t:Dictionary):
	var key=t.id
	var place=A.name_of(key)
	for id in t.team:
		var w=s.workers[id]
		w.field=""
		w.stage="idle"
		w.order=""
		w.route=[]
		w.next=R.GATE
	if is_same(t,s.survey):
		s.survey=s.second;s.second={}
	else:s.second={}
	s.outbound-=t.team.size()
	assign_needed=true
	roster()
	if t.recalled:
		entry_note("考察队折返","去"+place+"的队伍平安回来。没有新发现，带走的补给已经用掉。",key)
		headline("考察队已回到北站，可以重新排班。","station",true)
		return
	if t.purpose=="link":
		headline("修路班回到北站。点开"+place+"，可以派驻工人送货。",key,true)
		return
	var fresh=not s.explored.has(key)
	var prior_leads=A.SITES.keys().filter(func(id):return known_trail(id)) if fresh else []
	var prior_trust=c.towns[key].trust if key in A.SURFACE else c.trust
	var prior_teachers=c.teachers.keys()
	var prior_archives=c.archives.keys()
	s.explored[key]=s.time
	c.visits[key]=[s.time,c.visits.get(key,[0,0,0])[1]+1,t.decision]
	c.tags[t.tag]=s.time
	var mark=t.tag
	if mark in ["seeds","remote_grow"]:s.flags.south_seed=true
	if key=="south":s.flags.south_food=t.cargo.get("food",0)
	if t.people>0:
		if key=="lodge":s.lodge=t.people;say("return")
		population_change(t.people,t.workers,key,mini(t.workers,3) if mark.begins_with("teacher_") else 0)
	if mark=="guests":c.bunks[key]=R.season(s.time).year
	if mark=="courier" and key in c.towns and c.towns[key].rule:
		c.towns[key].unrest=maxi(0,c.towns[key].unrest-1)
	if key in A.SURFACE:
		if not t.get("moved",false):c.towns[key].total=maxi(24,c.towns[key].total-t.people)
		if not c.towns[key].rule:c.towns[key].trust=mini(100,c.towns[key].trust+(10 if fresh else 5)+(10 if mark in ["boat","north_wire","hoist"] else 0))
	if mark=="shelter":c.towns.north.trust=mini(100,c.towns.north.trust+10)
	if key in A.CITIES:
		if mark==H.LIMITS[key][8] or mark in ["upper_map","courier","revisit"]:c.towns[key].proof=true
		if not c.towns[key].rule:c.trust=mini(100,c.trust+(10 if mark in ["pact","air_aid","hot_aid","fish_aid"] else 5))
	if mark=="operator":c.towns.seventh.proof=true
	for line in H.EXPERTS:
		if key in H.EXPERTS[line] or key=="deep" and line=="heat" or mark.ends_with("_"+line):
			c.archives[line]=key
		if mark in ["teacher_"+line,"remote_"+line]:c.teachers[line]=key
	var cache={}
	if fresh:
		for id in R.STOCKS:
			if R.STOCKS[id][5]==key and not id in s.stockpiles:
				discover_stock(id)
				cache[R.STOCKS[id][1]]=R.STOCKS[id][2]
		map_changed()
	var origin="考察 · "+place
	if key=="seventh" and t.cargo.get("water",0)>0:origin="七号隧道地表水站"
	var receipt=receive(t.cargo,origin)
	c.returns.append([s.time,key,t.serial,t.cargo,t.people,t.at,t.supply,t.decision])
	var text=receipt
	if t.people:text+="有 %d 人跟车到站，其中 %d 人能上工。"%[t.people,t.workers]
	if cache.size():text+="队员还在近郊标出一批旧物资，可另划工作区。"
	var report=[]
	if key=="seventh" and t.cargo.get("water",0)>0:report.append("水来自隧道口的地表净水车。")
	if fresh:
		var perks={"pit":"已在采煤场选址图上标出煤层。","cable":"煤层图已送到。西山货线每趟多运一半。","medic":"白河医护到岗后，救护所照护效率翻倍。","spring":"汲水站每个岗位每小时多送一桶水。","seeds":"换用南坡菜种，每次收成多两份。","remote_grow":"菜种已入库，温室每轮多收两份。","bridge":"八人留下守桥。东岸筑路的现场工期减半。","beacon":"电台恢复风报，考察队在外的路程省时两成。","monitor":"有了井场记录，建热岩井群少用一半零件。","car":"接通货运支线后每季多开一班车。","tanks":"储热罐的容量增加一半。","operator":"报务员交来了第七城的原始水账。"}
		if mark in perks:report.append(perks[mark])
	for line in H.STUDY:
		if line in c.teachers and line not in prior_teachers:report.append(H.STUDY[line]+"已有导师，可以安排带教。")
		elif line in c.archives and line not in prior_archives:report.append("已归档"+H.STUDY[line]+"资料。")
	if key in A.SURFACE:
		report.append(place+"信任 %d → %d。"%[prior_trust,c.towns[key].trust])
	if key in A.CITIES:
		report.append("地下声望 %d → %d。"%[prior_trust,c.trust]+("现在可核对原始配额。" if c.towns[key].proof else "仍需联席核账。"))
	if report.size():text+="\n"+"".join(report)
	var leads=A.SITES.keys().filter(func(id):return id not in prior_leads and id not in s.explored and known_trail(id)) if fresh else []
	var next="下一次回访要等 28 天。"
	if not road_rank(key):next+="接通雪橇道、派人驻守后，驻点可以定期送货。"
	if leads.size():next="新线索指向"+"、".join(leads.map(func(id):return A.name_of(id)))+"。"+next
	if t.people and beds<s.population:next="还缺 %d 张床。先盖好房子，接上暖气。"%(s.population-beds)+next
	var tag="land:"+key+":"+str(t.serial)
	entry_note(place+"回执",text+" "+next,key,A.SITES[key][9])
	write_wire(tag,place+"的队伍回来了",text,next,A.SITES[key][9],["回到镇上","查看"+A.name_of(leads[0]) if leads.size() else "查看"+place],"回风北站    /    "+R.date(s.time))
	c.telegrams[tag]["destination"]=leads[0] if leads.size() else key
	changes.append(["freight",key,t.serial])

func route_yield(key:String,level:=-1)->Dictionary:
	var rank=road_rank(key) if level<0 else level
	var cargo={}
	if not rank:return cargo
	var row=A.SITES[key]
	var factor=1. if rank==1 else 2.15
	if key=="ridge" and milestone("cable"):factor*=1.5
	if researched("E2"):factor*=1.20
	if researched("E3"):factor*=1.23
	if researched("E5") and rank==2:factor*=1.35
	if R.season(s.time).q==2 and not researched("E5"):
		factor*=.94 if c.routes.get(key,{}).get("pass",false) else .67
	if c.towns.has(key) and c.towns[key].scarcity>0:factor*=.75
	for k in row[12]:
		cargo[k]=maxi(1,floori(row[12][k]*factor))
	return cargo

func open_line(t:Dictionary):
	var key=t.id
	var now=c.routes.get(key,{"operating":false,"sent":0,"intake":{},"last":0,"start":s.time,"next":0,"short":"","run":0,"use":true})
	now.grade=t.level
	now.via=t.via
	now["pass"]=t.mode=="pass"
	c.routes[key]=now
	entry_note(A.name_of(key)+A.LINE[t.level]+"通了","线路从"+A.name_of(t.via)+"接出。"+("工人仍在岗。" if now.operating else "在地图上派驻 2 名工人，货物就能每周运回。"),key,"works")
	headline(A.name_of(key)+"的"+A.LINE[t.level]+"已经通了。",key,true)
	changes.append(["freight",key,0])

func staff_route(key:String)->String:
	if not key in c.routes:return "要先把路修通。"
	var route=c.routes[key]
	var token="post:"+key
	if route.operating:
		for w in s.workers:
			if w.field==token:w.field="";come_home(w)
		route.operating=false
		route.next=0
		route.short=""
		headline(A.name_of(key)+"的驻点暂时歇工，在途的货照常运回。",key)
	else:
		if seal():return "封山期间不能派人翻山。"
		if trail_nodes(key).any(func(k):return k in c.front):return "沿线正在交战，暂时不能派驻工人。"
		var available=active_crew().filter(func(w):return not w.cargo)
		if available.size()<2:return "找不到两名可以离岗的工人，等到换班或送完这一趟货。"
		for i in 2:
			var w=available[i]
			w.field=token
			w.order=""
			journey(w,entry(key),"leaving")
		route.operating=true
		route.next=s.time+leg_time(key,false)+1440
		route.short=""
		headline("两名工人前往"+A.name_of(key)+"驻点。每七天装一批货。",key)
	stamp("staff",key,{"active":route.operating})
	assign_needed=true
	roster()
	return ""

func route_loss(key:String)->String:
	if seal():return "山口封闭"
	if key in c.front:return "沿线停运"
	for spot in trail_nodes(key):
		if spot in c.front:return "上游停运"
		if spot in c.towns and c.towns[spot].unrest>=4:return "工班离岗"
	if c.routes.get(key,{}).get("grade",0)==2 and working_kind("yard")==0:return "站场缺岗"
	return ""

func line_load(key:String)->Dictionary:
	# The depot and its next dispatch share one quote. Full shelves for one
	# resource never prevent useful cargo in the other compartments.
	var cargo=route_yield(key)
	var held=[]
	for item in cargo.keys():
		var room=room_for(item)-cargo_on_road(item)-pending_for(item)
		var wanted=stock_goal(item)*2-s.store[item]-cargo_on_road(item)-pending_for(item)
		var allowance=maxi(0,mini(room,wanted))
		var reason="库满" if room<=0 else "已备足"
		if item=="food" and key in c.towns:
			var town=c.towns[key]
			var surplus=maxi(0,town.food-town.reserve)
			if surplus<allowance:reason="留给当地过冬"
			allowance=mini(allowance,surplus)
		var loaded=mini(cargo[item],allowance)
		if loaded<cargo[item]:
			held.append(R.NAMES[item]+(reason if loaded==0 else "限装 "+str(loaded)+R.UNITS[item]))
		if loaded==0:cargo.erase(item)
		else:cargo[item]=loaded
	return {"cargo":cargo,"held":held}

func line_tick():
	if seal():return
	for k in c.routes:
		var r=c.routes[k]
		if not r.operating or s.time<r.next:continue
		r.short=route_loss(k)
		if not r.short.is_empty():continue
		var quote=line_load(k)
		var stock=quote.cargo
		if stock.is_empty():
			r.short="、".join(quote.held) if quote.held else "北站备足了"
			r.next=s.time+1440
			continue
		if k in c.towns and stock.has("food"):c.towns[k].food-=stock.food
		r.last_load=stock.duplicate()
		var eta=s.time+ceili(leg_time(k,false,true)*(.6 if researched("F6") else 1.))
		c.next+=1
		c.deliveries.append({"key":k,"cargo":stock,"depart":s.time,"eta":eta,"no":c.next,"delay":false})
		r.next=s.time+1440*7
		r.sent+=1
	for i in range(c.deliveries.size()-1,-1,-1):
		var parcel=c.deliveries[i]
		if s.time<parcel.eta or trail_nodes(parcel.key).any(func(k1):return k1 in c.front):continue
		var here=c.routes[parcel.key]
		var receipt=receive(parcel.cargo,A.SITES[parcel.key][11])
		for k in parcel.cargo:
			here.intake[k]=here.intake.get(k,0)+parcel.cargo[k]
		here.run+=1
		here.last=s.time
		here.last_load=parcel.cargo
		if here.run==1:headline(A.name_of(parcel.key)+"的第一批货到了。"+receipt,parcel.key,true)
		changes.append(["freight",parcel.key,parcel.no])
		c.deliveries.remove_at(i)

func cargo_on_road(item:String)->int:
	var amount=incoming.get(item,0)
	for team in parties():amount+=team.get("cargo",{}).get(item,0)
	for batch in c.deliveries:amount+=batch.cargo.get(item,0)
	return amount
