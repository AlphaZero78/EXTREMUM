extends RefCounted
## Orders only. This driver has no command to award inventory, inhabitants,
## research, votes, standing, time, control or victory.
const Game=preload("res://camp/guidance.gd")
const R=preload("res://camp/rules.gd")
const D=R.D
const A=R.A
var g
var s
var c
var route="heat"
var info=true
var errors=[]
var start_us=0
var attempts={}
var turn=0
var flags={}
var targets=[]
var last_visit=-1
var spare_slot=0
var hold_at=""
var trace=[]
var capture=[]
var rep=0
var next_order=0
var auto_slot=null

func prepare(wish:String,snapshot:={}):
	g=Game.new()
	if snapshot.size():g.resume(snapshot)
	else:
		g.start()
		g.s.tour=R.TOUR.size()
	s=g.s
	c=g.c
	route=wish
	start_us=Time.get_ticks_msec()

func good(value:bool,label:String):
	if not value:
		print("FAILED ",route," ",label," @ ",R.date(s.time)," ",s.store)
		errors.append(label)

func pictures(id:String):
	if info:print(route,"  ",R.date(s.time)," ",id,"  people ",s.population," warm ",g.warm_count," beds ",g.beds,"  ",s.store," ill ",s.sick,"  labor ",g.assigned)

func translate(plan:Dictionary,strict:=true)->String:
	if plan.why!="":
		if strict:good(false,str(plan.kind)+" "+str(plan.pos)+" "+plan.why)
		return ""
	var reason=g.order_construction(plan)
	if strict:good(reason=="","job "+plan.kind+" "+reason)
	if not reason:return s.projects.keys().back()
	return ""

func answer():
	var id=s.messages[0]
	if id=="failure" or id=="final":return
	var opt=0
	if id.begins_with("signal:"):
		var k=id.get_slice(":",1)
		if k in ["south","ridge"]:opt=1
		if k in ["north","grey","white","campus","seed","delta","seventh","springs","basalt"]:opt=0
	if id=="lobby":opt=1
	if id=="branches":opt=1 if route=="treaty" else 2 if route.begins_with("rule") else 0
	if id=="year4":opt=0
	if id=="year7":opt=1
	if id in c.telegrams and c.telegrams[id].get("details",[]).size()>opt and c.telegrams[id].details[opt].blocked:
		for i in c.telegrams[id].details.size():
			if not c.telegrams[id].details[i].blocked:opt=i;break
	if id in ["closed","seal","peak","thaw","review","branches","dawn","arrival_done"] or id.begins_with("control:"):pictures(id)
	if id.begins_with("relief:"):pictures("ALERT")
	g.reply(opt)

func wait_until(t:int):
	while s.time<t and not s.ended:
		while s.messages.size() and not s.ended:
			if hold_at==s.messages[0]:return
			answer()
		if s.ended:return
		var passed=g.advance(t-s.time)
		g.changes.clear()
		if passed<=0 and s.messages.is_empty():good(false,"stuck");return
	while s.messages.size() and not s.ended:
		if hold_at==s.messages[0]:return
		answer()

func build(kind:String,x:int,y:int,turns:=0)->String:
	return translate(g.plan_build(kind,Vector2i(x,y),turns))

func plumb(id:String)->String:
	var door=g.entry(id)
	if door in g.heat_links and door in s.pipes:return ""
	var start=R.GATE
	for end in g.heat_links:
		if end==door or end not in s.pipes:continue
		if door.distance_squared_to(end)<door.distance_squared_to(start):start=end
	return translate(g.line_plan("pipe",start,door),false)

func opening(first_factory:=false):
	g.zone(["well","wagon"])
	g.zone(["metal","wood","coal"])
	wait_until(646)
	if first_factory:
		build("repair",0,0)
		wait_until(734)
	var homes=[]
	for k in [[3,-15,0],[-3,-15,0],[3,-10,2],[-3,-10,2],[-8,-15,0],[8,-15,0]]:
		if g.missing(g.price_of("house")):wait_until(s.time+82)
		homes.append(build("house",k[0],k[1],k[2]))
	wait_until(s.time+213)
	for home in homes:
		if not home in s.buildings:continue
		plumb(home)
		wait_until(s.time+68)
	if not first_factory:build("repair",0,0)
	wait_until(1840)
	pictures("factory")
	good(s.complete and s.made>0,"mill at dawn")
	if not s.complete:return
	g.zone(["beams","coal2","pantry","iron2"],1)
	g.hold_posts("station",4)
	g.hold_posts(g.live_id("mill"),1)
	build("pump",16,-10)
	var glass=site("glass",Vector2i(4,-4))
	wait_until(2080)
	if glass:plumb(glass)
	var extra=site("house",Vector2i(-9,-5))
	wait_until(2330)
	if extra:plumb(extra)
	wait_until(2560)
	if g.live_id("pump") in s.buildings:g.hold_posts(g.live_id("pump"),2)
	if g.live_id("glass") in s.buildings:g.hold_posts(g.live_id("glass"),2)
	pictures("growing")
	good(g.live_id("pump") in s.buildings and g.live_id("glass") in s.buildings,"permanent supply")
	good(g.warm_count>=s.population,"heat network")
	for k in ["E1","C1","B3","D2","F1","A3","B4"]:
		g.study_plan(k)
	if route in ["heat","blend","rail","switch"]:g.study_plan("E6" if route=="rail" else "A6")
	g.study_plan("D3")
	g.study_plan("C4")
	g.study_plan("C5")
	g.study_plan("B5")

func site(kind:String,anchor:Vector2i,max_radius:=23)->String:
	var block=g.grade(kind)
	if block or g.missing(g.price_of(kind))!="":return ""
	for radius in range(0,max_radius,2):
		for y in range(-radius,radius+1,2):
			for x in range(-radius,radius+1,2):
				if maxi(absi(x),absi(y))!=radius:continue
				if x<0 and radius and y>0 and radius>7:continue
				for rot in [0,2,1,3]:
					var plan=g.plan_build(kind,anchor+Vector2i(x,y),rot)
					if plan.why=="":return translate(plan)
	return ""

func needs(kind:String,many:=1)->bool:
	return g.count_kind(kind)+g.staged(kind)<many

func post(kind:String,count:int,priority:=2):
	for b in s.buildings.values():
		if b.kind==kind:
			if b.lock!=count:g.hold_posts(b.id,count)
			if b.priority!=priority:g.level(b.id,priority)

func work():
	if needs("reuse"):site("reuse",Vector2i(-25,-6))
	if needs("pit") and "ridge" in s.explored:site("pit",Vector2i(-34,12))
	if g.count_kind("pit"):post("pit",2)
	if g.count_kind("reuse"):post("reuse",1)
	for b in s.buildings.values():
		if b.kind in ["house","dorm","glass","ward","plant","heater","geo","exchanger"] and not b.connected and not g.staged("pipe"):
			plumb(b.id)
			return
	if s.projects.size()>0:return
	if g.count_kind("pit") and needs("warehouse"):site("warehouse",Vector2i(-24,4));return
	if s.population+8>=g.beds and g.beds<300:
		if g.researched("C1"):site("dorm",Vector2i(2,3))
		else:site("house",Vector2i(6,-3))
		return
	if g.thermal_room<g.thermal_load+24 and needs("heater") and g.count_kind("pit"):
		site("heater",Vector2i(-6,-1))
		return
	if g.count_kind("pit") and needs("lab"):
		site("lab",Vector2i(-17,6))
		return
	if s.population>85 and needs("pump",2):site("pump",Vector2i(17,1));return
	if s.population>97 and needs("glass",2):site("glass",Vector2i(8,3));return
	if g.count_kind("lab") and needs("office"):site("office",Vector2i(12,4));return
	if needs("ward") and g.count_kind("lab"):site("ward",Vector2i(8,-5));return
	if not g.count_kind("pit"):return
	if g.thermal_room<g.thermal_load+15 and g.researched("A2"):site("plant",Vector2i(-8,5));return
	if needs("yard") and g.researched("E1"):site("yard",Vector2i(-32,-13));return
	if needs("plant") and g.researched("A2"):site("plant",Vector2i(-12,11));return
	if needs("foundry") and g.researched("B3") and route in ["rule","surface","switch"]:site("foundry",Vector2i(-28,14));return
	if needs("geo") and g.researched("A6"):site("geo",Vector2i(-13,19));return
	if needs("exchanger") and g.researched("A5") and route=="rail":site("exchanger",Vector2i(-21,19));return
	if s.population>138 and needs("glass",3):site("glass",Vector2i(-2,11));return
	if s.population>143 and needs("pit",2):site("pit",Vector2i(-36,24))
	if s.population>=156 and needs("warehouse",2):site("warehouse",Vector2i(8,17));return;return
	if s.population>=110 and needs("lab",2):site("lab",Vector2i(7,14));return
	if g.thermal_room<g.thermal_load+40 and c.shift>360 and needs("heater",2):site("heater",Vector2i(4,9))

func expeditions():
	if not g.is_day():return
	var order=["ridge","lodge","high","south","village","springs","siding","grey","white","campus","seed","north","seventh","radio","boreal","wind","delta","deep","arc","basalt"]
	if route in ["rule","treaty"]:order=["ridge","lodge","south","siding","grey","seventh","high","village","springs","white","campus","seed","radio","north","wind","delta","deep","arc","basalt","boreal"]
	for id in order:
		if id in s.explored or not g.known_trail(id) or g.team_at(id).size():continue
		if g.parties().size()>=g.trip_capacity():break
		if s.explored.size()>3 and s.store.food<120:break
		var fast=s.store.parts>16
		var issue=g.request_trip(id,"find",fast)
		if issue=="":pictures("LEFT "+id)
		else:attempts[id]=issue
		break
	if s.explored.size()>=8 and not g.road_rank("ridge") and not g.team_at("ridge").size() and g.parties().size()<g.trip_capacity():
		g.request_trip("ridge","link",false,"pass")
	if g.road_rank("ridge") and not c.routes.ridge.operating:g.staff_route("ridge")

func directions():
	if s.ended or not s.complete:return
	work()
	if c.shift<1000:expeditions()
	if g.count_kind("office"):post("office",1)
	if g.count_kind("yard"):post("yard",1)
	if g.count_kind("plant"):post("plant",2)
	for b in s.buildings.values():
		if b.kind!="lab":continue
		for shift in [true,false]:
			if g.lab_contract(b.id,shift).is_empty():g.appoint(b.id,shift)
	if "educated" not in flags and not g.course_issue("college"):
		if not g.enroll("college"):flags.educated=true
	if g.count_kind("geo"):post("geo",2)
	if g.count_kind("exchanger"):post("exchanger",2)
	if g.count_kind("foundry"):post("foundry",0)
	if not c.skills.has("start"):g.fund("apprentice")
	if c.shift>20 and c.vote<0:g.vote("L01",2)
	if c.shift>209 and not g.statute("L04"):g.vote("L04",1)
	if c.shift>400 and not g.statute("L02"):g.vote("L02",1)
	if s.explored.size()>=5:
		for line in g.H.STUDY:
			if line in c.archives and line not in c.academy and line not in c.graduates:
				if not line in c.teachers:g.fund("teach")
				else:g.train(line)
	if route in ["heat","rail","blend","switch"]:
		if route=="rail" and g.researched("E6") and not c.train:g.fund("summer")
		if g.route_ready() and not c.flags.get("tested",false):
			var why=g.fund("trial")
			if why!=attempts.get("trial","pending") and c.shift<D.SEAL:print("Trial ",c.shift," ",why," source ",g.route_powered()," heated ",g.warm_count,"/",s.population," grid ",g.running_power)
			attempts.trial=why
	if not c.closed:return
	if route in ["treaty","blend"] or route=="switch" and c.shift<2700:
		for id in ["south","grey"]:
			if c.towns[id].trust<60:attempts[id]=g.foreign("assist",id)
			elif not c.towns[id].agreement:attempts[id]=g.foreign("authorize",id)
		var city=c.towns.seventh
		if not city.proof:attempts.proof=g.foreign("audit","seventh")
		if c.trust<60:g.foreign("assist","seventh")
		if not city.expanded:attempts.expand=g.foreign("expand","seventh")
		elif not "seventh" in c.signed:attempts.treaty=g.foreign("sign","seventh","share")
		elif not c.signed.seventh.active and city.claim:attempts.train=g.foreign("depart","seventh")
		# A growing town can outgrow its original agreement. Keep one more
		# family of seats in reserve by negotiating with a second city.
		if "seventh" in c.signed and not city.claim and (g.waiting_space()+6>c.signed.seventh.given.get("home",0) or "boreal" in c.signed):
			var north=c.towns.boreal
			if not north.proof:attempts.boreal=g.foreign("audit","boreal")
			elif not north.volunteer and not north.expanded:attempts.boreal=g.foreign("share","boreal")
			elif "boreal" not in c.signed:attempts.boreal=g.foreign("sign","boreal","share")
			elif not c.signed.boreal.active and north.claim:attempts.boreal=g.foreign("depart","boreal")
		if c.objections:attempts.lodge=g.fund("counsel")
	if route in ["rule","surface"] or route=="switch" and c.shift>=2800:
		if not c.budgets.get("mobilise",false):attempts.factory=g.fund("mobilise")
		for id in (["south","grey"] if route=="surface" else ["seventh"]):
			if not id in c.front and not c.towns[id].rule:attempts.march=g.march("take",id)
			elif c.towns[id].rule and not c.towns[id].handover:attempts.change=g.march("relieve",id)
			elif c.towns[id].unrest>2 and c.towns[id].rule:g.march("repair",id)
	g.changes.clear()

func play_to(last:int):
	while c.shift<last and not s.ended:
		var jump=1 if c.shift<38 else 2 if c.shift<700 or c.front.size() or c.shift>=D.SEAL-20 else 12
		if jump!=1 and c.shift%2:jump=1
		if g.is_day() and s.time%1440<555:wait_until(s.time+195)
		if s.ended:break
		if g.is_day() or c.shift<14:directions()
		if c.shift!=0 and c.shift%730<jump and c.shift>12 and c.shift-last_visit>13:
			pictures("year "+str(D.clock(c.shift).year)+" tech "+str(c.tech.size())+" study "+str(c.queue.size())+" county "+str(c.graduates.size())+" offices "+str(c.hand.size())+" population "+str(g.responsibility()))
			last_visit=c.shift
		if c.shift<40 and c.shift%4==0:pictures("first")
		var next_time=R.OPEN+mini(last,c.shift+jump)*720
		if auto_slot!=null:auto_slot.call(self)
		wait_until(next_time)
		if s.time<next_time and hold_at!="":return
		if not s.ended and s.time<next_time:good(false,"blocked");break

func report():
	if s.ended and c.shift<14600:
		for b in s.buildings.values():print("SITE ",b.id," ",b.kind," ",b.door," network ",g.districts.get(b.door,"none")," link ",b.connected," heat ",b.warm," work ",g.people_for(b.id),"/",g.arrived(b.id)," output ",b.made," active ",b.active," progress ",b.progress)
		for row in s.history:
			if row.day%3==0:print("HISTORY ",row.day," ",row.book.food)
	var verdict=g.scorecard()
	print("TUTORS ",c.teachers," FILES ",c.archives," LEARNING ",c.academy," CARE ",c.flags," WINTERS ",c.winters)
	print("RESULT ",route," ",c.shift," @ ",R.date(s.time)," time ",(Time.get_ticks_msec()-start_us)/1000.," visits ",s.explored.size()," tech ",c.tech.keys()," facilities ",s.buildings.values().map(func(b):return b.kind)," queue ",c.queue," fields ",c.hand," enrolled ",c.graduates," tried ",attempts," live ",s.store," welfare ",s.short," end ",s.get("reason",""),"\n",verdict)
