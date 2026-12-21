extends RefCounted
## Automated players have no access to setters. They use the same commands as
## the HUD. Kept out of the exported game.
const D=preload("res://data/catalog.gd")
var g
var route:String
var notes=[]
var emitted=0
var errors=[]
var fail_log={}
var course=[]
var total=0
var journal=[]
var chapter_cuts={}

func _init(game,way:String):
	g=game
	route=way
	course=["C1","D2","E1","C2","A3","B3","D3","C4","B4","D4","F4","E3"]
	if way in ["thermal","rail","combined","works_rule","trinity"]:
		course+=["A6" if way!="rail" else "E6","D5","C5","C6","E4","F5"]
	else:
		course+=["C5","D5","F5","E5","B5"]

func command(action:String,key:="",number:=0) -> bool:
	var marker=""
	if action=="petition" and g.s.rounds==0 and route=="treaty": marker="summit"
	if action=="agenda" and key=="expand" and route=="treaty" and g.s.events.is_empty() and g.flag("account") and g.missing({"steel":36,"parts":14,"rail":1})=="":marker="aqueduct"
	if action=="choose" and not g.s.events.is_empty():
		var evt=g.s.events[0].get_slice(":",0)
		if evt=="invite" and route=="thermal":marker="invitation"
		elif evt=="explore" and route=="thermal":marker="astride"
		elif evt=="river" and route=="treaty":marker="river"
		elif evt=="drawing" and route=="treaty":marker="drawing"
		elif evt=="last_bell" and route=="trinity":marker="trinity"
		elif evt=="closure" and route=="treaty": marker="closure"
		elif evt=="pumps" and route=="thermal": marker="pumps"
		elif evt=="signed" and route=="rule": marker="signed"
		elif evt=="last" and route=="thermal": marker="last"
		elif evt=="seven" and route=="rail": marker="seven"
	if marker!="" and not chapter_cuts.has(marker):
		chapter_cuts[marker]=[g.s.turn,journal.size()]
	var reason=g.action(action,key,number)
	if reason=="":
		journal.append([g.s.turn,action,key,number])
		total+=1
		return true
	fail_log[action+"/"+key]=reason
	return false

func answer():
	var e=g.s.events[0]
	var tag=e.get_slice(":",0)
	var seats=g.s.right
	var n={"home":1,"arrival":0,"invite":2,"letter":1,"freeze":0,"closure":0,"witness":1,"assembly":1,"autumn":0,"pumps":0,"review":0,"armistice":1 if route in ["rule","trinity","works_rule","civic_rule"] else 2,"drawing":1,"last":1,"pole":1,"seven":1,"mentor":1,"signed":0,"rule":0,"hearing":0,"petition":0}.get(tag,0)
	if g.condition(e,n)!="":
		for j in range(g.event_card()[4].size()):
			if g.condition(e,j)=="": n=j;break
	var success=command("choose","",n)
	if not success: errors.append([g.s.turn,e,n,fail_log])
	return success

func repair(key:String) -> void:
	if g.planned(key)==0 and (key=="maintenance" or not g.fixed(key)) and g.free_crew()>0 and g.works_order(key).why=="":
		command("repair",key)

func build(key:String,want:=1) -> void:
	if g.built(key)+g.planned(key)>=want or g.free_crew()==0: return
	var queue=[2,3,4,5,6,7,8,9,10,0,1,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,12,11,13]
	if key=="farm": queue=[25,26,27,28]+queue
	for index in queue:
		if str(index) in g.s.budget or g.s.construction.any(func(t):return t.site==index): continue
		var q=g.works_order(key,index)
		# Reserve material for the three hearings. Every item is bought or
		# produced as usual. The cut at turn 2006 leaves all replies feasible.
		if route=="treaty" and g.s.turn>=1720 and g.s.turn<2020 and g.s.stock.steel<q.cost.steel+56:return
		if q.why=="": command("build",key,index)
		break

func circuit(items:Array) -> void:
	var chosen=items.slice(0,g.circuit_limit())
	for tag in g.s.set_power.duplicate():
		if tag not in chosen: command("circuit",tag)
	for tag in chosen:
		if tag not in g.s.set_power: command("circuit",tag)

func balance():
	var wanted={"water":2,"food":5,"mine":5,"rail":1,"build":1,"shop":1,"care":1,"study":1}
	if g.built("water")>0: wanted.water=1
	if g.built("farm")>=3: wanted.food=4
	if g.built("pit")>0: wanted.mine=4
	if g.built("lab")>0: wanted.study=2
	if g.built("lab")>1: wanted.study=3
	for id in wanted:
		if id=="shop":
			wanted.shop=clampi(g.max_teams()-(wanted.values().reduce(func(sum,x):return sum+x,0)-wanted.shop),1,3)
		while g.s.jobs[id]>wanted[id]:
			if not command("work",id,-1): break
	for id in ["water","care","mine","food","rail","build","shop","study"]:
		while g.s.jobs[id]<wanted[id] and g.max_teams()>g.team_total():
			if not command("work",id,1): break
	if g.max_teams()>g.team_total() and g.s.jobs.shop<3: command("work","shop",1)

func manage():
	var s=g.s
	var t=s.turn
	var win=D.clock(t)
	if t<2:
		repair("generator")
		return
	if t==2: circuit(["P","L"])
	if t==6: circuit(["P","M"])
	if t>=10:
		if g.built("geo")>0: circuit(["P","V","G","L","M"])
		elif g.tech("D4"): circuit(["P","G","L","M","V"])
		else: circuit(["P","M","L","G","V"])
		balance()
	for key in course:
		if s.study_auto.size()>=3: break
		if not g.tech(key) and key not in s.study_auto: command("course",key)
	for key in s.theory.keys():
		if s.theory[key]>=D.TECH[key][1] and g.missing(g.tech_cost(key))=="" and g.free_crew()>0: command("trial",key)
	if s.wear>1350: repair("maintenance")
	if s.strata.stock<4200 and g.mine_quote().why=="": command("mine","survey")
	if t>=10:
		repair("bypass")
		build("grain")
		build("dorm")
		build("grain",2)
		build("pit")
		build("water")
		build("mill")
		repair("rewire")
		if s.stock.parts>15 or win.year>=3:
			repair("jacket")
			build("farm",3)
			build("lab")
			build("plant")
			build("clinic")
			build("yard")
			build("dorm",3)
			build("lab",2)
			if route in ["rule","border","works_rule","civic_rule","trinity"]: build("foundry")
			if route in ["treaty","combined","civic_rule","trinity"]: build("embassy")
			if route in ["thermal","combined","works_rule","trinity"]: build("geo")
			if route=="rail":
				build("exchanger",2)
				repair("train")
			build("farm",4)
			build("pit",2)
			build("water",2)
	if t>370 and win.season!=s.vote_season:
		for key in ["L04","L02","L08","L09","L10","L06","L03"]:
			if g.open_law(key) and g.law(key)<0:
				command("law",key,0)
				break
	if s.school_use and g.new_beds()>0: repair("lit")
	if route=="rail" and t>=13140 and s.services.reserve=="normal": command("heat_mode","seal")
	if t>450:
		for k in ["heat","food","water","rail","college","springs","seeds"]:
			if k not in s.grads and k not in s.training and (k not in D.FINDS or k in s.mentors):
				if s.stock.parts>14:
					command("train",k)
	if t>1870 and route in ["thermal","rail","combined","works_rule","trinity"] and (t%92==0 or s.exploring.is_empty()):
		for k in ["college","springs","seeds"]:
			if not s.exploring.has(k) and not s.mentors.has(k):
				if g.expedition_plan(k).why=="": command("explore",k)
				break
	if t>2060 and route in ["treaty","combined","civic_rule","trinity"]:
		if not g.flag("account"): command("agenda","inspect")
		for k in ["seventh","south","grey"]:
			if k in s.opponents or k in s.territory:continue
			if s.relations[k]<60 and s.rail>0 and s.stock.parts>8: command("aid",k)
			if k!="seventh" and s.relations[k]>=60 and k not in s.mandates: command("sponsor",k)
		if s.standing>=50 and not s.seventh_built and not g.flag("water_works"): command("agenda","expand")
		if s.rounds<2 and g.meeting_failure()=="": command("petition","equal")
		if not s.events.is_empty(): return
		if s.objections and s.stock.food>20000: command("agenda","objection")
		if s.award+s.in_transit<780 and s.right>3 and s.rail>0: command("board","",200)
	if t>(8140 if route in ["civic_rule","trinity"] else 2570) and route in ["rule","border","works_rule","civic_rule","trinity"] and g.built("foundry"):
		if s.callup<1: command("agenda","callup")
		if s.security>=80 and s.conflict.is_empty() and s.callup>0:
			var targets=["seventh"] if route!="border" else ["north","white"]
			for id in targets:
				if id not in s.territory:
					command("control",id)
					break
		for loc in s.territory:
			if s.territory[loc].served<s.territory[loc].total: command("relief",loc)

func tick() -> bool:
	if g.s.ended: return false
	while not g.s.events.is_empty():
		if not answer(): return false
	if g.s.turn<70 or g.s.turn%4==0: manage()
	while not g.s.events.is_empty():
		if not answer(): return false
	var before=g.s.turn
	g.step_shift()
	g.effects.clear()
	if g.s.turn%730==0 or g.s.ended:
		var s=g.s
		notes.append([s.turn,s.resident_total,s.lost,s.trust,s.known.size(),s.stock.parts,s.stock.coal,s.stock.food,s.sick,s.studies.duplicate(),s.construction.size(),s.school_use])
	if before==g.s.turn and not g.s.ended: return false
	return true
