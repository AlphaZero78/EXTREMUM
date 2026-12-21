extends "res://camp/terrain.gd"
## Jobs belong to locations. Residents change their own assignment when a
## job finishes or when a locked shift is short of hands. Cargo stays with
## its carrier until the load reaches the station, even after shift change.
var assign_needed=true
var here={}
var skilled={}
var assigned={}
var targets={}
var on_duty=0
var present=0
var moving=0
var at_rest=0
var target_count=0
var gaps=0
var incoming={}
var running_power=[]
var paths={}
var crew_stamp=-1
var glass_order=[]
var glass_duty={}

func standby_spot(i:int)->Vector2:
	var spots=[Vector2(-1.9,-38.9),Vector2(2.17,-39.9),Vector2(15.3,-37.5),Vector2(-16.7,-37.8),
		Vector2(17.1,-38.2),Vector2(-14.,-36.3),Vector2(-11.03,-33.96),Vector2(8.15,-34.),
		Vector2(11.4,-36.1),Vector2(-5.2,-35.44),Vector2(-18.8,-37.5),Vector2(6.3,-34.73)]
	return spots[i]/2. if i<spots.size() else Vector2(R.GATE)+Vector2(sin(i*3.72)*1.6,-1.12-fposmod(i*.81,.396))

func recruit(count:int,day_count:int)->void:
	for i in count:
		var k=s.workers.size()
		var pt=standby_spot(k)
		s.workers.append({"id":k,"day":i<day_count,"contract":"","training":false,"pos":pt,"order":"","stage":"idle","route":[],"step":0,
			"yaw":PI,"effort":0,"next":Vector2i(pt.round()) if i<day_count else R.GATE,"time_off":0,"cargo":0,"item":"","rest":R.GATE,
			"stride":.88+.2*fposmod(k*.61803399,.99),"distance":.0,"move":.0,"field":"","retire":false})
	assign_needed=true

func is_day()->bool:
	return s.time%1440>=360 and s.time%1440<1080

func working(w:Dictionary)->bool:
	return w.day==is_day() and w.time_off<=s.time and w.field.is_empty() and not w.retire and not w.training and not w.get("ticket",false)

func people_for(id:String)->int:
	if id in s.zones:
		var total=0
		for pid in s.zones[id].piles:total+=assigned.get(pid,0)
		return total
	return assigned.get(id,0)

func arrived(id:String)->int:
	if id in s.zones:
		var total=0
		for pid in s.zones[id].piles:total+=here.get(pid,0)
		return total
	return here.get(id,0)

func record(id:String)->Dictionary:
	if id in s.stockpiles:
		var group=s.stockpiles[id].zone
		return s.zones.get(group,{})
	if id in s.zones:return s.zones[id]
	if id in s.buildings:return s.buildings[id]
	if id in s.projects:return s.projects[id]
	return {}

func discover_stock(id:String)->void:
	var row=R.STOCKS[id]
	s.stockpiles[id]={"id":id,"item":row[1],"amount":row[2],"start":row[2],"zone":"","pos":row[3],"door":row[3]+Vector2i.DOWN*2,"sent":0}

func live_piles(lo:Vector2i,hi:Vector2i)->Array:
	var a=Vector2i(mini(lo.x,hi.x),mini(lo.y,hi.y))
	var b=Vector2i(maxi(lo.x,hi.x),maxi(lo.y,hi.y))
	var selection=[]
	for p in s.stockpiles.values():
		if p.amount<=0:continue
		if p.pos.x>=a.x-1 and p.pos.x<=b.x+1 and p.pos.y>=a.y-1 and p.pos.y<=b.y+1:selection.append(p.id)
	return selection

func group_name(members:Array)->String:
	var names=[]
	for id in members:
		var tag=R.NAMES[s.stockpiles[id].item]
		if tag not in names:names.append(tag)
	if members.size()==1:return R.STOCKS[members[0]][0]
	return "、".join(names) if names.size()<4 else str(members.size())+" 处物资"

func zone(members:Array,priority:=2)->String:
	var list=[]
	for id in members:
		if id in s.stockpiles and s.stockpiles[id].amount>0 and id not in list:list.append(id)
	if not list.size():return ""
	var name=group_name(list)
	for id in list:
		var pile=s.stockpiles[id]
		if pile.zone in s.zones:
			var region=s.zones[pile.zone]
			region.piles.erase(id)
			if not region.piles.size():s.zones.erase(pile.zone)
			else:region.name=group_name(region.piles)
	var key=new_id("zone")
	s.zones[key]={"id":key,"piles":list,"name":name,"priority":priority,"enabled":priority>0,"lock":0}
	for pid in list:s.stockpiles[pid].zone=key
	s.flags.marked=true
	assign_needed=true
	roster()
	revision+=1
	return key

func unmark(group:String):
	if group not in s.zones:return
	var z=s.zones[group]
	for pid in z.piles:s.stockpiles[pid].zone=""
	s.zones.erase(group)
	assign_needed=true
	roster()
	revision+=1

func level(id:String,n:int)->String:
	var job=record(id)
	if job.is_empty():return "先划出工作区。"
	job.priority=clampi(n,0,3)
	job.enabled=job.priority>0
	revision+=1
	if not job.enabled:job.lock=0
	assign_needed=true
	roster()
	heat_supply()
	return ""

func hold_posts(id:String,n:int)->String:
	if id not in s.buildings:return "先等房子建好。"
	var b=s.buildings[id]
	if b.kind=="lab":return "请到科研站的招募页，分别聘任白班和夜班研究员。"
	var cap=R.SPECS[b.kind][5]
	b.lock=clampi(n,0,cap)
	revision+=1
	if b.lock>0:
		b.enabled=true
		b.priority=maxi(1,b.priority)
	assign_needed=true
	roster()
	return ""

func order_construction(plan:Dictionary)->String:
	if plan.why!="":return plan.why
	# Check the actual footprint and material balance again on acceptance.
	# The town keeps moving while the preview or a confirmation is open.
	if plan.kind in ["pipe","road"]:
		if plan.path.size()<2:return "先选好两头。"
		plan=line_plan(plan.kind,plan.path.front(),plan.path.back())
	else:plan=plan_build(plan.kind,plan.pos,plan.rot)
	if plan.why!="":return plan.why
	register_construction(plan)
	map_changed()
	return ""

func register_construction(plan:Dictionary):
	var ongoing=plan.duplicate(true)
	var id=new_id("job")
	ongoing.merge({"id":id,"priority":3,"enabled":true,"lock":0,"done":0,"at":s.time})
	pay(plan.cost,"施工 · "+R.SPECS[plan.kind][0])
	s.projects[id]=ongoing
	if plan.kind in ["mill","repair"]:s.flags.factory_plan=true
	if plan.kind=="house":s.flags.house=true
	if plan.kind=="pipe":s.flags.pipe=true
	if plan.kind=="road":s.flags.road=true
	changes.append(["planned",id])

func order_street(proposal:Dictionary)->String:
	if proposal.why!="":return proposal.why
	var pending=proposal.works
	if pending.is_empty():return "先选好一处工地。"
	# The controller recalculates on release and again at confirmation.
	# Reserve all individual jobs before the next staffing pass.
	var batch=s.serial+1
	for work in pending:
		if work.kind=="pipe" and proposal.get("branches",0)>1:
			work.pipe_lot=batch
			work.lot_meters=proposal.length
		register_construction(work)
	map_changed()
	return ""

func map_changed():
	index_layout()
	for w in s.workers:
		if w.stage in ["walk","carry","return","leaving","heading"]:
			journey(w,w.next,w.stage)
		elif w.stage in ["rest","idle"] and not ground(round_cell(w)):
			come_home(w)
	assign_needed=true
	roster()

func unspent_pipe(task:Dictionary)->int:
	return floori(task.length*(1.-float(task.done)/maxi(1,task.labor))+.0001)

func unspent_materials(task:Dictionary)->Dictionary:
	var paid={}
	if task.has("pipe_lot"):
		# Finished branches stay in the cut list. Only a complete unused
		# length can go back on the shelf, regardless of cancellation order.
		var saved=ceili(task.lot_meters/10.)-ceili((task.lot_meters-unspent_pipe(task))/10.)
		if saved>0:paid.iron=saved
	else:
		for key in task.cost:
			var amount=floori(task.cost[key]*(1.-float(task.done)/maxi(1,task.labor))+.0001)
			if amount>0:paid[key]=amount
	return paid

func scrap(id:String)->String:
	if id in s.projects:
		var task=s.projects[id]
		if task.kind in ["mill","repair"]:s.flags.factory_plan=false
		var paid=unspent_materials(task)
		if task.has("pipe_lot"):
			var left=task.lot_meters-unspent_pipe(task)
			for other in s.projects.values():
				if other.get("pipe_lot",-1)==task.pipe_lot:other.lot_meters=left
		for key in paid:add(key,paid[key],"停工退料")
		s.projects.erase(id)
		headline(R.SPECS[task.kind][0]+"的工单已撤回。"+("退回 "+R.bill(paid)+"。" if not paid.is_empty() else "已领的材料都用上了。"),"station")
	elif id in s.buildings:
		var b=s.buildings[id]
		if b.kind in ["station","ruin"]:return "这里有留给镇上的设备。"
		if b.kind=="warehouse":
			var why=warehouse_issue()
			if why:return why
		if b.kind=="lab":
			for w in s.workers:
				if w.contract==id:w.contract=""
		if b.kind=="mill":
			s.flags.factory_plan=false
			s.flags.factory=false
			# The lathe remains in its shed. It can be restored or transferred.
			s.buildings["ruin"]=structure("ruin","ruin",b.pos,b.rot)
			if b.progress>0:headline("车间停工。已经下料的那箱零件没能做完。")
		var refunded={}
		var base=b.get("paid",price_of(b.kind))
		s.buildings.erase(id)
		if b.kind=="warehouse":warehouses=count_kind("warehouse")
		for item in base:
			var count=floori(base[item]*.45)
			if count:refunded[item]=count;add(item,count,"拆回的材料")
		headline("工人拆下了"+R.SPECS[b.kind][0]+"，带回 "+R.bill(refunded)+"。","station")
	else:return "这处工程已经结束。"
	map_changed()
	shelter()
	heat_supply()
	return ""

func lift_line(kind:String,at:Vector2i)->String:
	var net=s.roads if kind=="road" else s.pipes
	if not net.has(at):return "这段还没有完工。"
	var owner=net[at]
	var count=0
	for c in net.keys():
		if net[c]==owner:net.erase(c);count+=1
	if count>=8:add("timber" if kind=="road" else "iron",int(count/8),"拆回的材料")
	map_changed()
	heat_supply()
	return ""

func finish(id:String):
	if not s.projects.has(id):return
	var j=s.projects[id]
	var kind=j.kind
	s.projects.erase(id)
	var key=id
	var title=R.SPECS[kind][0]
	if kind in ["pipe","road"]:
		var net=s.roads if kind=="road" else s.pipes
		for c in j.path:
			if not net.has(c):net[c]=id
		key="station"
		headline("%d 米%s铺好了。"%[j.length,title],key)
	else:
		if kind in ["mill","repair"]:
			s.buildings.erase("ruin")
			kind="mill"
			title="机修厂"
			s.flags.factory=true
			say("repair")
		var b=structure(id,kind,j.pos,j.rot)
		b.paid=j.cost.duplicate()
		s.buildings[id]=b
		if kind=="lab":headline("科研站的仪器已经就位。点选科研站，从工程师中招募两班研究员。",id,true)
		if kind=="mill":b.lock=2
		if kind=="plant":b.lock=2
		if kind in ["geo","exchanger"]:b.lock=1
		if kind=="heater":b.lock=1
		if kind=="house":say("pipes")
		headline(title+"完工了。"+("门口有个铜接头，把暖管接到那儿。" if kind=="house" and not b.door in heat_links else ""),id,true)
	map_changed()
	shelter()
	heat_supply()
	if kind=="warehouse":unload();headline("新仓库开门了。各类物资都多了一座北站的库位。",id,true)
	changes.append(["complete",key,kind,j.get("path",[])])

func round_cell(w:Dictionary)->Vector2i:
	return Vector2i(roundi(w.pos.x),roundi(w.pos.y))

func journey(w:Dictionary,dest:Vector2i,stage:String)->void:
	var curr=round_cell(w)
	var path=[]
	if s.complete:
		if nav_stamp!=crew_stamp:paths.clear();crew_stamp=nav_stamp
		var token=Vector4i(curr.x,curr.y,dest.x,dest.y)
		if not paths.has(token):
			if paths.size()>=2048:paths.clear()
			paths[token]=walking_path(curr,dest)
		path=paths[token]
	else:path=walking_path(curr,dest)
	w.route=path
	w.step=0
	w.next=dest
	w.stage=stage
	w.effort=0
	if path.size()>1 and curr==path[0] and Vector2(curr).distance_to(w.pos)<.08:w.step=1

func come_home(w:Dictionary):
	w.order=""
	var p=Vector2i(standby_spot(w.id).round()) if working(w) else w.rest
	if not ground(p):p=R.GATE
	journey(w,p,"return")

func idle_goal(w:Dictionary)->Vector2i:
	var p=w.rest if not working(w) else Vector2i(standby_spot(w.id).round())
	if not ground(p):p=R.GATE
	return p

func take_post(w:Dictionary,id:String):
	w.order=id
	journey(w,entry(id),"walk")

const LOTS={"water":12,"food":12,"timber":8,"coal":8,"iron":8,"parts":1}

func default_goal(item:String)->int:
	if s.complete:
		match item:
			"water":return s.population*(9 if researched("F3") else 5)
			"food":return s.population*(14 if researched("D1") else 7)
			"coal":return 1400 if researched("A3") else 720
			"iron","timber":return 360
			"parts":return 180 if researched("B2") else 78
	match item:
		"water":return s.population*2
		"food":return s.population*3
		"coal","iron":return 144
		"timber":return 180
		"parts":return 20
	return 1

func stock_goal(item:String)->int:
	return mini(capacity(item)-winter_stock(item),s.limits.get(item,default_goal(item)))

func set_goal(item:String,delta:int):
	if not LOTS.has(item):return
	if delta==0:s.limits.erase(item)
	else:
		var unit=LOTS[item]
		var limit=capacity(item)-winter_stock(item)
		s.limits[item]=clampi(stock_goal(item)+unit*delta,mini(unit,limit),limit)
	assign_needed=true
	roster()

func vacancy(b:Dictionary)->int:
	if not b.enabled:return 0
	match b.kind:
		"station":
			var demand=mini(s.population,36+12*count_kind("house")+36*count_kind("dorm"))+6*(count_kind("glass")+count_kind("ward"))
			return clampi(ceili(demand/36.),2,4)
		"heater":return 1+int(count_kind("house")>=3)
		"mill":return 5 if s.store.iron>=2 and s.store.coal>=1 and s.store.parts<stock_goal("parts") or b.progress>0 else b.lock
		"pump":
			if researched("C4") and "pump" in running_power:return int(statute("L09")==2)
			if s.store.water<stock_goal("water"):return 3
			if c.shift>=D.REVIEW:
				for pump in s.buildings.values():
					if pump.kind=="pump" and pump.enabled:return maxi(b.lock,int(pump.id==b.id))
			return b.lock
		"ward":return mini(s.sick,3) if s.sick>0 else b.lock
		"glass":return maxi(b.lock,glass_duty.get(b.id,0))
		"pit":return 4 if (s.store.coal<stock_goal("coal") or (b.priority==3 and room_for("coal")>0)) else b.lock
		"reuse":return 3 if s.store.timber<stock_goal("timber") or s.store.iron<stock_goal("iron") else b.lock
		"lab":return 0
		"office","yard":return 1
		"foundry":return 3 if c.budgets.get("mobilise",false) and c.industry<240 else b.lock
		"plant","geo":return 2
		"exchanger":return 2 if c.heat_store>0 or c.train else 1
	return 0

func plan_greenhouses():
	pass

func roster(keep_orders:=false):
	if not assign_needed and not keep_orders:return
	plan_greenhouses()
	# A load can rebuild staffing targets, but only a live tick or a new
	# order may send people to a different job or change a walking route.
	assign_needed=keep_orders
	var posts=[]
	targets={}
	for b in s.buildings.values():
		if not b.enabled:continue
		if b.kind=="lab":continue
		var need=maxi(b.lock,vacancy(b))
		for j in need:
			var score=b.priority*1000+45-j*45
			if s.complete:
				# Life support still observes the player's priorities and locks.
				if b.kind in R.BOILERS and j<2:score+=402
				if b.kind in ["pump","glass","pit"] and j<2:score+=280
				if b.kind in ["yard","office","lab","reuse","mill"] and j<1:score+=74
				if b.kind=="ward" and s.sick>0:score+=220
			posts.append([b.id,100000-j*50+b.priority if j<b.lock else score])
	for id in s.projects:
		var job=s.projects[id]
		if job.enabled:
			var cap=6 if job.kind in ["mill","repair"] else 3 if job.kind in ["road","pipe"] else 4
			for j in cap:posts.append([id,job.priority*1000+25-j*48])
	for key in s.zones:
		var zone_data=s.zones[key]
		if not zone_data.enabled:continue
		for id in zone_data.piles:
			var p=s.stockpiles[id]
			if p.amount<=0:continue
			var limit=R.SLOTS[p.item]
			# A store with a full reserve suspends collection. Materials left on
			# the ground can still be collected after that reserve is used.
			var reserve=stock_goal(p.item)
			if not room_for(p.item) or (s.store[p.item]>=reserve and zone_data.priority<3):continue
			for j in mini(limit,ceili(float(p.amount)/R.LOAD[p.item])):
				posts.append([id,zone_data.priority*1000-j*45])
	posts.sort_custom(func(a,b):return a[1]>b[1] if a[1]!=b[1] else a[0]<b[0])
	var specialists=0
	var attached={}
	on_duty=0
	for w in s.workers:
		if working(w):
			on_duty+=1
			if w.contract!="" and w.contract in s.buildings and s.buildings[w.contract].enabled:
				attached[w.contract]=1
				specialists+=1
	var left=on_duty-specialists
	var promised=0
	for post in posts:
		if post[1]>90000:promised+=1
		if left>0:
			targets[post[0]]=targets.get(post[0],0)+1
			left-=1
	target_count=posts.size()+specialists
	gaps=maxi(0,promised-on_duty+specialists)
	var required=targets.duplicate()
	targets.merge(attached)
	if keep_orders:return
	# Retain workers already on the site. A finished load is never lost.
	var idle=[]
	for w in s.workers:
		if not w.field.is_empty():continue
		if not working(w):
			if w.stage=="carry":w.order=""
			if w.stage=="idle":w.stage="rest"
			if w.stage!="carry" and (w.order!="" or w.next!=idle_goal(w)):come_home(w)
			continue
		if w.stage=="rest":w.stage="idle"
		if w.contract in attached:
			if w.stage=="carry":w.order=""
			elif w.order!=w.contract:take_post(w,w.contract)
			continue
		if w.order!="" and required.get(w.order,0)>0:
			required[w.order]-=1
			continue
		if w.stage=="carry":
			w.order=""
			continue
		idle.append(w)
	for id in required:
		for j in required[id]:
			if idle.is_empty():break
			var target=Vector2(entry(id))
			var best=0
			var score=1.0e9
			for k in idle.size():
				var dist=idle[k].pos.distance_squared_to(target)
				if id in s.buildings and s.buildings[id].kind=="mill" and idle[k].get("role","")=="engineer":dist-=20000.
				if dist<score:score=dist;best=k
			take_post(idle.pop_at(best),id)
	for w in idle:
		if w.order!="" or w.next!=idle_goal(w):come_home(w)
	tally()

func tally():
	here={}
	skilled={}
	assigned={}
	incoming={}
	moving=0
	present=0
	at_rest=0
	for w in s.workers:
		if w.order!="" and w.field=="":
			assigned[w.order]=assigned.get(w.order,0)+1
			if w.stage in ["labor","gather"]:
				here[w.order]=here.get(w.order,0)+1
				if w.role=="engineer":skilled[w.order]=skilled.get(w.order,0)+1
				present+=1
		elif working(w):at_rest+=1
		if w.cargo:incoming[w.item]=incoming.get(w.item,0)+w.cargo
		if w.stage in ["walk","carry","leaving","heading"]:moving+=1

# Both simulation and display follow exactly the same distance along the
# same road. Reading a fractional position never changes the manifest.
func walking_speed(w:Dictionary,to:Vector2i,direction:Vector2)->float:
	var speed=(1.03 if to in s.roads else .54)*air.delay(to,direction)
	if w.cargo>0:speed*=.84
	if researched("C3"):speed*=1.24
	if statute("L01")==1:speed*=1.1
	if s.rough>0:speed*=.82
	return speed

func travel_sample(w:Dictionary,minutes:float)->Vector3:
	var pos=Vector2(w.pos)
	var yaw=w.yaw
	var budget=minutes*w.stride
	if budget<=.000001 or w.step>=w.route.size():return Vector3(pos.x,pos.y,yaw)
	for i in range(w.step,w.route.size()):
		var to=w.route[i]
		var d=Vector2(to)-pos
		var length=d.length()
		if length<.0001:continue
		var speed=walking_speed(w,to,d/length)
		var spend=minf(length,budget*speed)
		yaw=atan2(d.x,d.y)
		pos+=d*(spend/length)
		budget-=spend/speed
		if budget<=.000001:break
	return Vector3(pos.x,pos.y,yaw)

func step_person(w:Dictionary,elapsed:=1):
	w.move=.0
	if w.stage in ["idle","rest","labor","survey"]:return
	if w.stage=="gather":
		var p=s.stockpiles.get(w.order,{})
		if p.is_empty() or p.amount<1 or not room_for(p.item):come_home(w);assign_needed=true;return
		w.effort+=1
		if w.effort<R.LABOR[p.item]:return
		w.item=p.item
		w["source"]=w.order
		w.cargo=mini(room_for(p.item),mini(p.amount,R.LOAD[p.item]))
		p.amount-=w.cargo
		if p.amount==0:
			owners.erase(p.pos)
			for c in cells(p.pos,Vector2i(3,3)):
				if owners.get(c)==p.id:owners.erase(c)
			doors.erase(p.door)
			nav_stamp+=1
			walk.set_point_solid(p.pos,false)
			layout.set_point_solid(p.pos,false)
			revision+=1
			s.flags["empty_"+p.item]=true
			headline(title(p.id)+"已经搬空。工人会去别处帮忙。",p.id,true)
			assign_needed=true
		elif p.amount<R.LOAD[p.item]*R.SLOTS[p.item]:assign_needed=true
		journey(w,R.GATE,"carry")
		return
	var was:Vector2=w.pos
	var budget=w.stride*elapsed
	while budget>.00001 and w.step<w.route.size():
		var to:Vector2i=w.route[w.step]
		var d=Vector2(to)-w.pos
		var remaining=d.length()
		if remaining<.0001:w.step+=1;continue
		var speed=walking_speed(w,to,d/remaining)
		var advance=minf(budget*speed,remaining)
		w.pos+=d*(advance/remaining)
		w.distance+=advance*2.
		w.move+=advance*2.
		w.yaw=atan2(d.x,d.y)
		budget-=advance/speed
		if advance>=remaining-.0001:w.step+=1
	if w.move>0:
		var n=ceili(w.move*2.) if elapsed==1 else 1
		for j in range(1,n+1):
			var cell=Vector2i((was.lerp(w.pos,float(j)/n)*4.).round())
			s.tracks[cell]=mini(14,s.tracks.get(cell,0)+1)
	if w.step<w.route.size():return
	if w.route.is_empty() and round_cell(w)!=w.next:
		journey(w,w.next,w.stage)
		return
	w.route=[]
	match w.stage:
		"walk":
			if w.order in s.stockpiles:w.stage="gather"
			elif w.order in s.buildings or w.order in s.projects:
				w.stage="labor"
				if w.contract and w.order==w.contract:s.buildings[w.order].arrived_at=s.time+elapsed-ceili(maxf(0.,budget/w.stride))
			else:come_home(w);assign_needed=true
		"carry":
			var old=w.order
			var name=R.NAMES[w.item]+"送抵北站"
			var source=w.get("source",old)
			if source in s.stockpiles:
				s.stockpiles[source].sent+=w.cargo
				name=title(source)
			add(w.item,w.cargo,name)
			if w.item=="water":say("water")
			if w.item=="timber":say("planks")
			w.cargo=0
			w.item=""
			if w.field!="" and w.field in A.SITES:
				var team=s.survey if s.survey.get("id","")==w.field else s.get("second",{})
				if team.get("stage","")=="home":w.field="returning";w.stage="idle"
				else:journey(w,R.EXITS[A.station(w.field)],"leaving")
			elif working(w) and old in s.stockpiles and s.stockpiles[old].amount>0:take_post(w,old)
			else:come_home(w)
			assign_needed=true
		"return":
			w.stage="idle" if working(w) else "rest"
		"leaving":w.stage="survey"
		"heading":
			w.stage="idle";w.field="returning";assign_needed=true

func say(key:String):
	if s.spoken.has(key):return
	s.spoken[key]=s.time
	changes.append(["talk",key])

func heat_supply():
	pass

func shelter():
	pass
