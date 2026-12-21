extends SceneTree
## Economic and movement checks for the playable opening. No time skips,
## resource injection or completion flags in these scenarios.
const Game=preload("res://camp/roadbook.gd")
const Pilot=preload("res://tests/valley_player.gd")
const Archive=preload("res://camp/save.gd")
const R=preload("res://camp/rules.gd")
var ok=0
var failures=[]

func _initialize():
	call_deferred("run")

func verify(condition:bool,label:String):
	if condition:ok+=1
	else:
		failures.append(label)
		print("FAILED ",label)

func fresh():
	var g=Game.new()
	g.start()
	g.s.tour=R.TOUR.size()
	return g

func check_balance(g):
	var s=g.s
	for key in s.store:
		var balance=s.start[key]
		for n in s.book[key].values():balance+=n
		verify(balance==s.store[key] and balance>=0 and balance<=g.capacity(key),"sources of "+key)
	for p in s.stockpiles.values():
		var total=p.sent+p.amount
		for w in s.workers:
			if w.get("source","")==p.id:total+=w.cargo
		verify(total==p.start,"goods in transit "+p.id)
	for rec in s.history:
		for key in rec.before:
			var n=rec.before[key]
			for v in rec.book[key].values():n+=v
			verify(n==rec.after[key],"daily history "+key+" day "+str(rec.day))

func inspect(g):
	print(R.date(g.s.time)," | stores ",g.s.store," | beds ",g.beds," warm ",g.warm_count," | work ",g.assigned," | ill ",g.s.sick," | made ",g.s.made," | ",g.advice()[0])

func travel(g,t:int):
	while g.s.time<t and not g.s.ended:
		if g.s.messages.size():
			print("LETTER ",g.s.messages[0]," @ ",R.date(g.s.time))
			g.reply(0)
		var advanced=g.advance(mini(120,t-g.s.time))
		if not advanced and g.s.messages.is_empty():break

func save_check(g):
	var store=Archive.new()
	store.folder="user://test/valley/16simulation/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(store.folder))
	store.scan()
	verify(store.put("manual",g.s),"save")
	var fresh_copy=Game.new()
	var snapshot=store.get_slot("manual")
	verify(snapshot==g.s,"record intact")
	if snapshot.is_empty():return
	fresh_copy.resume(snapshot)
	if g.s.messages.size():return
	g.advance(17)
	fresh_copy.advance(17)
	verify(g.s==fresh_copy.s,"continued after load at "+str(g.s.time))

func build(g,kind:String,point:Vector2i,turn:int=0):
	var j=g.plan_build(kind,point,turn)
	if j.why!="":print(kind," at ",point," ",j.why)
	verify(g.order_construction(j)=="","start "+kind)

func check_places(g):
	var total=g.s.workers.size()+g.s.neighbors.size()
	var without=0
	for resident in g.s.workers+g.s.neighbors:
		if resident.bed=="platform":without+=1
	for b in g.s.buildings.values():
		if b.kind not in ["house","station"]:continue
		verify(b.seats<=(12 if b.kind=="house" else 36),"capacity "+b.id)
		total-=b.seats
	verify(g.s.workers.size()+g.s.neighbors.size()==g.s.population and total==without,"all beds assigned")
	verify(without==maxi(0,g.s.population-g.beds),"platform count")

func run():
	var g=fresh()
	verify(g.s.population==108 and g.beds==36 and g.on_duty==42,"residents and shifts")
	verify(g.s.buildings.size()==2 and g.s.pipes.is_empty() and g.s.roads.is_empty(),"build from scratch")
	inspect(g)
	check_places(g)
	g.zone(["well","wagon"])
	g.zone(["metal","wood","coal"])
	g.advance(15)
	verify(g.s.gathered.water==0,"walking before yield")
	g.advance(103)
	inspect(g)
	save_check(g)
	travel(g,715)
	build(g,"house",Vector2i(3,-15),0)
	build(g,"house",Vector2i(-3,-15),0)
	build(g,"house",Vector2i(3,-10),2)
	build(g,"house",Vector2i(-3,-10),2)
	build(g,"house",Vector2i(-8,-15),0)
	build(g,"house",Vector2i(8,-15),0)
	inspect(g)
	travel(g,889)
	var guide=Pilot.new()
	guide.g=g;guide.s=g.s;guide.c=g.c
	for b in g.s.buildings.values().duplicate():
		if b.kind!="house":continue
		verify(guide.plumb(b.id)!="","feed "+b.id)
		travel(g,g.s.time+65)
	inspect(g)
	build(g,"repair",R.GATE)
	travel(g,1400)
	inspect(g)
	save_check(g)
	travel(g,1840)
	inspect(g)
	print("FIRST NIGHT ",g.s.first," homes ",g.count_kind("house")," pipes ",g.s.pipes.size()," clock ",g.s.time)
	check_balance(g)
	verify(g.s.first.get("ill",-1)<=2 and g.s.made>0 and g.s.complete,"first night and first parts")
	verify(g.s.messages.is_empty() and "arrival_done" in g.s.letters,"one combined morning report")
	if not g.s.ended:bring_neighbors(g)
	second_start()
	verify_supply_and_saves()
	var abandoned=fresh()
	abandoned.advance(2700)
	if abandoned.s.messages.front()=="dawn":abandoned.reply(0)
	abandoned.advance(2700)
	verify(abandoned.s.ended and not abandoned.s.complete and abandoned.s.messages==["failure"],"neglect")
	print("NEGLECT ",R.date(abandoned.s.time)," ",abandoned.s.sick," ",abandoned.s.get("reason",""))
	print("SETTLEMENT ",ok," checks ",failures)
	quit(0 if failures.is_empty() else 1)

func wait_for(g,stage:String,site:String)->bool:
	var key=stage+":"+site+":"
	var t=g.s.time+1440*20
	while not g.s.ended and g.s.time<t:
		if g.s.messages.size():
			if g.s.messages[0].begins_with(key):return true
			g.reply(0)
		var step=g.advance(t-g.s.time)
		if not step and not g.s.messages.size():break
	return false

func bring_neighbors(g):
	g.zone(["beams","iron2","coal2","pantry"],1)
	g.hold_posts("station",4)
	g.hold_posts(g.live_id("mill"),1)
	verify(g.request_trip("lodge")=="","can travel")
	verify(g.s.survey.get("total",0)>1440,"east bank takes longer than a day")
	var assistant=Pilot.new()
	assistant.g=g;assistant.s=g.s;assistant.c=g.c
	build(g,"pump",Vector2i(16,-10))
	assistant.site("glass",Vector2i(4,-4))
	var home=assistant.site("house",Vector2i(-9,-5))
	var until=g.s.time+468
	while g.s.time<until and g.s.projects.size() and not g.s.ended:travel(g,g.s.time+30)
	print("FACILITIES ",R.date(g.s.time), " ", g.s.projects.keys()," ",g.assigned," ",g.s.store)
	var pump=g.live_id("pump")
	var glass=g.live_id("glass")
	verify(pump in g.s.buildings and glass in g.s.buildings,"second day essentials")
	g.hold_posts(pump,2)
	g.hold_posts(glass,2)
	if glass in g.s.buildings:
		verify(assistant.plumb(glass)!="","greenhouse heat")
	travel(g,g.s.time+97)
	verify(assistant.plumb(home)!="","extra home heat")
	travel(g,g.s.time+140)
	verify(g.s.population==108 and not g.s.stockpiles.has("depot"),"no premature discoveries")
	if not wait_for(g,"signal","lodge"):verify(false,"first message");return
	g.reply(0)
	verify(g.s.population==108 and g.s.survey.people==8 and g.s.survey.cargo.food==216,"returning team")
	save_check(g)
	if not wait_for(g,"land","lodge"):verify(false,"east bank unload");return
	verify(g.s.population==116 and g.s.workers.size()==69 and g.s.stockpiles.has("depot"),"people came back")
	g.reply(0)
	g.zone(["depot"],2)
	g.zone(["rail"],1)
	travel(g,g.s.time+95)
	check_balance(g)
	print("SELF SUPPLY ",g.s.store," ",g.warm_count," personnel ",g.assigned)
	verify(g.gaps==0 and g.warm_count==116,"new residents warm")
	assistant.site("warehouse",Vector2i(-22,4))
	travel(g,g.s.time+480)
	onward(g)

func onward(g):
	check_places(g)
	for key in g.s.stockpiles:
		var p=g.s.stockpiles[key]
		if p.amount>0:verify(not g.walking_path(R.GATE,p.door).is_empty(),"Can reach "+key)
	for key in R.EXITS:
		verify(not g.walking_path(R.GATE,R.EXITS[key]).is_empty(),"trail to "+key)
	verify(g.plan_build("house",R.STOCKS.pit[3]).blocked,"cannot build over unknown deposit")
	for key in ["ridge","high"]:
		var issue=g.request_trip(key)
		print("TRIP ",key," start ",R.date(g.s.time)," ",issue)
		verify(issue=="","allowed "+key)
		if wait_for(g,"signal",key):g.reply(0)
		if wait_for(g,"land",key):g.reply(0)
		verify(g.s.explored.has(key) and g.s.survey.is_empty(),"round trip "+key)
		var items=[]
		for id in R.STOCKS:
			if R.STOCKS[id][5]!=key:continue
			var cell=R.STOCKS[id][3]
			verify(cell in g.passable and g.s.stockpiles.has(id) and g.walking_path(R.GATE,g.entry(id)).size()>0,"new stock "+id)
			g.zone([id],3)
			items.append(id)
		save_check(g)
		var until=g.s.time+722
		while g.s.time<until and not g.s.ended:
			if items.all(func(id):return g.s.stockpiles.get(id,{}).get("sent",0)>0):break
			travel(g,g.s.time+45)
		print("UNLOAD ",key," ",R.date(g.s.time)," ",g.assigned," ",g.s.store," sick ",g.s.sick)
		for id in items:
			verify(g.s.stockpiles.get(id,{}).get("sent",0)>0,"brought home "+id)
			g.level(id,2)
	var issue=g.request_trip("south")
	verify(issue=="","send for outside help "+issue)
	if issue!="":return
	verify(wait_for(g,"signal","south") and g.s.survey.stage=="trade","received telegram")
	verify(not g.s.flags.has("south_food"),"no remote credit")
	if g.s.messages.is_empty():return
	var food_route=Game.new()
	food_route.resume(g.s.duplicate(true))
	food_route.reply(0)
	g.reply(1)
	save_check(g)
	for f in [g,food_route]:
		verify(wait_for(f,"land","south") and f.s.survey.is_empty(),"returned with goods")
		print("SOUTH ",f.s.store," ",f.s.messages," flags ",f.s.flags.get("south_food",-1)," food per harvest ",f.greenhouse_yield())
		if not f.s.messages.is_empty():f.reply(0)
	verify(g.s.flags.get("south_food",0)==432 and food_route.s.flags.get("south_food",0)==896,"separate harvests")
	verify(g.greenhouse_yield()==8 and food_route.greenhouse_yield()==6,"seed stock saved")
	check_balance(g)

func second_start():
	var g=fresh()
	check_places(g)
	verify(not g.known_trail("south"),"do not reveal external route")
	for k in ["well","wood","metal","coal","wagon","beams","pantry"]:g.zone([k])
	travel(g,784)
	build(g,"mill",Vector2i(-4,3),1)
	travel(g,1100)
	verify(g.s.buildings.has(g.live_id("mill")) and not g.s.buildings.has("ruin"),"relocate mill")
	verify(not g.plan_build("house",Vector2i(-18,-6)).blocked,"old lot free")
	save_check(g)
	var what=g.live_id("mill")
	if what!="":
		g.hold_posts(what,3)
		g.level(what,1)
		travel(g,1300)
		verify(g.people_for(what)>=3,"night lock held")
	verify(not g.request_trip("high"),"outbound party")
	g.advance(26)
	g.recall()
	g.advance(285)
	verify(g.s.survey.is_empty() and not g.s.explored.has("high"),"recall before discovery")
	var data=g.plan_build("house",Vector2i(-3,-14))
	verify(not g.order_construction(data),"sample construction")
	var id=g.s.projects.keys().back()
	g.advance(47)
	var refund=floori((1.-float(g.s.projects[id].done)/270.)*8.)
	var timber=g.s.store.timber
	g.scrap(id)
	verify(timber+refund==g.s.store.timber,"partial refund")
	var next_goal=g.line_plan("road",Vector2i(6,-13),Vector2i(7,-13))
	verify(g.order_construction(next_goal)=="","short road")
	g.advance(75)
	verify(g.s.roads.size()==2,"road completed")
	verify(g.lift_line("road",Vector2i(6,-13))=="" and not g.s.roads.size(),"road lifted")
	check_balance(g)
	check_places(g)

func verify_supply_and_saves():
	var g=fresh()
	g.set_goal("water",-1)
	verify(g.stock_goal("water")==204,"adjust store target")
	for n in 14:g.set_goal("water",-1)
	g.zone(["well"])
	verify(g.people_for("well")==0,"suspend at selected target")
	g.advance(14)
	verify(g.people_for("well")==0,"does not churn at full supply")
	var area=g.zone_of("well")
	g.level(area,3)
	verify(g.people_for("well")>0,"urgent district overrides reserve")
	g.level(area,2)
	g.set_goal("water",0)
	verify(g.people_for("well")==5,"reset reserve")
	var example=g.line_plan("pipe",R.GATE,Vector2i(0,-14))
	verify(example.why=="" and example.length==10 and example.cost.iron==1,"pay for exactly ten metres")
	var road=g.line_plan("road",R.GATE,Vector2i(0,-15))
	verify(road.why=="" and road.length==8 and road.cost.timber==1,"pay for exactly eight metres")
	var a=Archive.new()
	a.folder="user://test/valley/16restore/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(a.folder))
	a.scan()
	verify(a.put("manual",g.s),"first manual")
	var snapshot=g.s.duplicate(true)
	g.advance(70)
	verify(a.put("manual",g.s),"second manual")
	var side=a.headers.manual.slot
	# Corrupt only this dedicated test slot. No regular progress files
	# can be reached through this archive's fixed test directory.
	var file=FileAccess.open(a.source("manual",side),FileAccess.READ_WRITE)
	file.seek(57)
	var one=file.get_8()
	file.seek(57)
	file.store_8(one^0x41)
	file.close()
	a.scan()
	verify(a.get_slot("manual")==snapshot and a.problem!="","bad file falls back to prior state")
	verify(a.headers.manual.slot!=side,"good copy is current")
	verify(a.put("manual",g.s) and a.headers.manual.slot==side,"next write repairs bad side")
	verify(a.get_slot("manual")==g.s and not a.problem,"both records readable")
	# A busy courier can volunteer. The cargo is unloaded before departure.
	for key in ["metal","wagon","wood","coal","beams","pantry"]:g.zone([key],3)
	g.advance(21)
	var old=g.s.store.food
	var reason=g.request_trip("ridge")
	verify(not reason,"can find field workers")
	g.recall()
	g.advance(253)
	check_balance(g)
	verify(g.s.survey.is_empty(),"recall keeps boxes and refunds no travel costs")
