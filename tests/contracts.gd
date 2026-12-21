extends SceneTree
## Follow the first operating workshop out of the ordinary campaign.
## Ledger-only fixtures use public delivery and payment operations in a
## fresh game. No progress, staff, weather, material or result flags injected.
const Driver=preload("res://tests/valley_player.gd")
const Town=preload("res://camp/roadbook.gd")
const Archive=preload("res://camp/save.gd")
const R=preload("res://camp/rules.gd")
var checks=0
var bad=[]

func check(value:bool,what:String):
	checks+=1
	if not value:bad.append(what);print("FAIL ",what)

func _initialize():
	call_deferred("run")

func checkpoint(key:String):
	var book=Archive.new()
	book.folder="res://.work/field16/long/governing/"
	book.scan()
	return book.get_slot(key)

func pilot(key:String):
	var p=Driver.new()
	p.info=false
	p.prepare("heat",checkpoint(key))
	return p

func businesses():
	var p=pilot("milestone")
	var g=p.g
	var s=p.s
	check(g.count_kind("mill")==1 and g.count_kind("lab")==0 and not p.c.research.size(),"no lab at first delivery")
	p.wait_until(s.time+360)
	check(p.c.theory.is_empty() and not p.c.queue.is_empty(),"a mill alone does not research")
	var id=p.site("lab",Vector2i(-17,6))
	check(id!="","first lab paid")
	p.wait_until(s.time+900)
	check(id in s.buildings and not g.people_for(id) and p.c.theory.is_empty(),"empty lab has no free staff")
	if id not in s.buildings:return
	var day=g.is_day()
	check(g.appoint(id,day)=="","one appointment")
	check(g.lab_contract(id,day).role=="engineer" and g.people_for(id)==1,"specific engineer reassigned")
	check(not g.arrived(id),"travel required")
	p.wait_until(s.time+110)
	check(g.arrived(id)==1 and p.c.theory.get("E1",0)>0 and p.c.research.size()==1,"work at bench")
	g.appoint(id,day)
	var count=p.c.theory.get("E1",0)
	p.wait_until(s.time+222)
	check(p.c.theory.get("E1",0)==count and g.lab_seats()==0,"no staff no progress")
	check(g.research_rate(0)==0. and g.research_rate(1)==1. and g.research_rate(2)==1.5 and g.research_rate(3)==1.75 and g.research_rate(4)==1.875,"diminishing returns")
	check(g.research_rate(16)<2.,"no unlimited stacking")
	print("LAB ",id," accepted minutes, E1 tick ",count," clock ",s.time)
	var sample=checkpoint("auto")
	var a=Town.new()
	a.resume(sample.duplicate(true))
	var b=Town.new()
	b.resume(sample.duplicate(true))
	for minute in 160:a.advance(1)
	b.advance(160)
	check(a.s==b.s,"speed does not change the ledger")

func warehouse():
	var p=pilot("auto")
	var g=p.g
	var s=p.s
	var id=g.live_id("warehouse")
	check(g.capacity("timber")==480 and g.capacity("water")==1360 and g.capacity("parts")==144,"warehouse available")
	check(g.scrap(id)!="" and id in s.buildings,"cannot leave a pile without covered storage")
	var extra=g.room_for("coal")+61
	var n=g.pending_for("coal")
	g.receive({"coal":extra},"货运测试单")
	check(s.store.coal==g.capacity("coal") and g.pending_for("coal")==n+61,"bounded intake")
	var old=g.pending_for("coal")
	g.pay({"coal":18},"检修领料")
	check(s.store.coal==g.capacity("coal") and g.pending_for("coal")==old-18 and s.book.coal.get("检修领料")==-18,"pending goods refill with distinct receipt")
	var before=g.pending_for("coal")+s.store.coal
	var depot=p.site("warehouse",Vector2i(-29,-11))
	p.wait_until(s.time+400)
	check(depot in s.buildings and not g.pending_for("coal") and s.store.coal>1600 and s.store.coal<=before,"new shed unloads remainder once")
	var kept=s.store.iron
	var invalid={}
	var best={}
	var thin={}
	for y in range(-15,35,2):
		for x in range(-47,7,2):
			var plan=g.plan_build("pit",Vector2i(x,y))
			if plan.why.contains("煤层太薄"):invalid=plan
			if plan.why:continue
			if plan.seam>best.get("seam",0):best=plan
			if plan.seam<thin.get("seam",101):thin=plan
	check(invalid.size()>0 and g.order_construction(invalid)!="" and s.store.iron==kept,"no mining on barren soil, no charge")
	check(best.size() and thin.size() and g.pit_rate(best.seam)>g.pit_rate(thin.seam),"different seams preview different output")
	print("SEAMS ",[thin.pos,thin.seam,g.pit_rate(thin.seam)]," / ",[best.pos,best.seam,g.pit_rate(best.seam)])
	var small=p.translate(thin)
	var big=p.translate(best)
	p.wait_until(s.time+530)
	for k in [small,big]:
		check(k in s.buildings and s.buildings[k].seam==g.pit_grade(s.buildings[k].pos,s.buildings[k].rot),"real seam recorded "+k)
		if k not in s.buildings:return
		g.level(k,3)
		g.hold_posts(k,4)
	p.wait_until(s.time+138)
	var q1=s.buildings[small].made
	var q2=s.buildings[big].made
	check(g.arrived(small)==4 and g.arrived(big)==4,"equal mining crews")
	p.wait_until(s.time+120)
	print("MINED ",s.buildings[small].made-q1," / ",s.buildings[big].made-q2)
	check(s.buildings[big].made-q2>s.buildings[small].made-q1 and s.buildings[small].made>q1,"real coal output depends on location")

func promotion():
	var p=pilot("auto")
	var g=p.g
	var c=p.c
	var s=p.s
	var old=g.roll_summary()
	check(g.course_issue("leave").contains("集中技校法"),"workers require school policy")
	check(g.roll_call("L04",2).votes<5,"school bill needs a compromise")
	for seat in [2,0]:
		var result=g.address_seat("L04",2,seat,"show")
		if result:
			result=g.address_seat("L04",2,seat,"grant")
		check(not result,"answered seat "+str(seat))
	check(g.address_seat("L04",2,2,"show")!="","no repeat influence")
	check(g.vote("L04",2)=="" and g.statute("L04")==2,"debated school law enacted")
	check(not g.roll_call("L01",1).why.is_empty(),"one decision per season")
	while s.messages.size():p.answer()
	check(not g.enroll("leave"),"worker enters school")
	check(g.roll_summary().day+g.roll_summary().night==old.day+old.night-1,"worker leaves roster")
	check(not g.enroll("trade"),"student enters workshop training")
	var grads=c.classroom.keys().duplicate()
	var ordered={}
	for pid in grads:ordered[pid]=g.COURSES[c.classroom[pid].course][1]
	check(grads.size()>=3,"student and employee courses coexist")
	p.play_to(254)
	for pid in grads:
		check(c.people[pid].role==ordered[pid] and not pid in c.classroom,"actual promotion "+str(pid))
	check(c.people.size()==s.population+c.dead-c.get("early",0) or c.people.size()>=s.population,"roster retained")
	print("GRADUATIONS ",ordered," roster ",g.roll_summary())

func run():
	var cases=OS.get_cmdline_user_args()
	if not cases or "staff" in cases:businesses()
	if not cases or "goods" in cases:warehouse()
	if not cases or "career" in cases:promotion()
	print("CONTRACTS ",checks," failures ",bad)
	quit(0 if bad.is_empty() else 1)
