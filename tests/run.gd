extends SceneTree
const Game=preload("res://sim/campaign.gd")
const Pilot=preload("res://tests/pilot.gd")
const Intro=preload("res://sim/lesson.gd")
const D=preload("res://data/catalog.gd")
const Store=preload("res://persistence/archive.gd")
var failures=[]
var passed=0
var archive
var replays={}
var bake=false
var detailed=false
var audit=preload("res://tests/longplay.gd").new()
func _initialize() -> void: call_deferred("run")

func expect(value:Variant,target:Variant,what:String) -> void:
	if value!=target:
		failures.append(what)
		print("FAIL ",what," expected ",target," got ",value)
	else: passed+=1

func run():
	print("BEGIN EXTREMUM")
	archive=Store.new("user://test/qa/")
	var modes=OS.get_cmdline_user_args()
	bake="--chapters" in modes
	detailed="--audit" in modes
	basic()
	if detailed:audit.simple()
	if modes.is_empty() or "--all" in modes:
		modes=PackedStringArray(["thermal","rail","treaty","rule","border","combined","works_rule","civic_rule","trinity","plain"])
	for route in modes:
		if route in ["thermal","rail","treaty","rule","border","combined","works_rule","civic_rule","trinity","plain"]:
			play(route)
	if detailed:
		print("Additional checks ",audit.checks," failures ",audit.failures.size())
		failures.append_array(audit.failures.slice(0,12))
	if bake and failures.is_empty():
		print("REPLAY RECORDS ",replays.keys())
		expect(replays.size(),12,"preset scenes")
		if failures.is_empty():
			var file=FileAccess.open("res://data/chronicles.json",FileAccess.WRITE)
			file.store_string(JSON.stringify(replays,"\t"))
			file.close()
			print("Generated ",replays.keys())
	print("PASS ",passed,"  FAIL ",failures.size(),"  ",failures)
	quit(0 if failures.is_empty() else 1)

func basic():
	var totals=[]
	for letter in "ABCDEF":
		var all=[]
		D.prerequisites(letter+"6",{},all)
		var cost=0
		for k in all: cost+=D.TECH[k][1]
		totals.append(cost)
	expect(totals,[50,53,52,58,56,58],"Research DAG")
	for idx in 4:
		var lesson=Intro.new()
		lesson.start()
		lesson.action("choose","",1)
		var order=["- ML PM P P -","- P P P - -","- PL P P - -","- PL PM PM - -"][idx].split(" ")
		for i in 6:
			if lesson.s.ended: break
			if i>0: lesson.action("clear")
			for letter in order[i]:
				if letter!="-": expect(lesson.action("circuit",letter),"","route %d step %d"%( [idx,i] ))
			if i==1 and idx==0:
				var s1=lesson.s.duplicate(true)
				expect(lesson.action("circuit","P")!="",true,"no third line")
				expect(lesson.action("order","bypass")!="",true,"no unpaid bypass")
				expect(lesson.s,s1,"bad commands leave lesson unchanged")
			if i==3 and idx<2: lesson.action("order","bypass" if idx==0 else "move")
			if i==4 and idx==3: lesson.action("order","bypass")
			var was=lesson.s.duplicate(true) if i==2 else {}
			expect(lesson.output_quote(),lesson.output_quote(),"stable quote")
			if i==2: expect(lesson.s,was,"dry run")
			lesson.step_shift()
			if i==1 and idx==0:
				expect(lesson.s.stock.coal,19,"coal at arrival")
				expect(lesson.s.stock.water,0,"water empty and sufficient")
			if i==2 and idx==0:
				expect(archive.save_slot("third",lesson.s),"","lesson save")
				lesson.s=archive.read_slot("third")
				var alternate=Intro.new()
				alternate.s=archive.read_slot("third")
				alternate.action("order","move")
				alternate.step_shift()
				expect(alternate.s.school_use,true,"branch from save")
		var s=lesson.s
		expect([s.turn,s.failed,s.stock.coal,s.stock.water,s.stock.parts,s.school_use],[[6,false,1,1,0,false],[6,false,1,1,0,true],[5,true,8,3,0,false],[6,false,3,1,0,false]][idx],"lesson %d"%idx)
	var g=Game.new()
	g.start()
	expect(g.s.register.size(),2400,"population")
	expect(g.s.wards,[720,960,720],"census")
	var pre=hash(g.s)
	g.preview_shifts()
	g.preview_shifts()
	expect(hash(g.s),pre,"forecasts have no side effects")
	g.action("choose","",1)
	for i in 28:
		# The ration calibration assumes no demographic changes. The first
		# hand-pump deficit occurs on shift nine. Restore staffing after it.
		if i==9:
			g.action("work","mine",-1)
			g.action("work","water",1)
		if not g.s.events.is_empty(): g.action("choose","",1)
		g.step_shift()
	expect(g.s.resident_total,2400,"stable census")
	expect(g.s.stock.food,16800,"contract")
	expect(g.quota_data().free,0,"shelter full")
	g.s.voluntary=true
	expect(g.quota_data().free,24,"volunteers")
	g.s.seventh_built=true
	expect(g.quota_data().free,80,"capacity after expansion")
	expect([D.clock(2006).year,D.clock(2006).q,D.clock(2006).day],[3,3,1],"date")
	var b=Game.new()
	b.start()
	b.action("choose","",0)
	for i in 30:
		if not b.s.events.is_empty(): b.action("choose","",0)
		b.step_shift()
	expect(archive.save_slot("manual1",b.s),"","full save")
	var c=Game.new()
	c.s=archive.read_slot("manual1")
	for i in 110:
		for a in [b,c]:
			if not a.s.events.is_empty(): a.action("choose","",0)
			a.step_shift()
	expect(hash(b.s),hash(c.s),"load and replay")

func play(route:String):
	var g=Game.new()
	g.start()
	var player=Pilot.new(g,route)
	var beginning=Time.get_ticks_msec()
	var stats=[]
	while player.tick():
		if route=="combined" and detailed and g.s.quarter.size()>stats.size():stats.append(audit.season_digests(g))
	if detailed and route=="combined":audit.copied_seasons(player,stats)
	if detailed and route=="treaty" and player.chapter_cuts.has_all(["closure","summit"]):audit.story_checks(player)
	var r=g.qualify()
	var want={"plain":[],"rail":["科技胜利"],"thermal":["科技胜利"],"treaty":["外交胜利"],"combined":["科技胜利","外交胜利"],"rule":["征服胜利"],"border":["征服胜利"],"works_rule":["科技胜利","征服胜利"],"civic_rule":["外交胜利","征服胜利"],"trinity":["科技胜利","外交胜利","征服胜利"]}[route]
	var s=g.s
	if bake:
		expect(g.s.command_log,player.journal,"exact public inputs "+route)
		for marker in player.chapter_cuts:
			var args=player.chapter_cuts[marker]
			replays[marker]={"seed":s.seed,"difficulty":s.difficulty,"at":args[0],"inputs":player.journal.slice(0,args[1])}
	print("ROUTE ",route," turn=",s.turn," results=",s.wins," U=",r.u," G=",r.g," ended=",s.reason," orders=",player.total," elapsed=",Time.get_ticks_msec()-beginning)
	if s.wins!=want or s.turn!=14600 or player.errors.size()>0:
		print("stats ",r,"  failed=",player.errors,"  refused=",player.fail_log,"  laws=",s.laws)
		print("jobs ",s.jobs," plants ",s.plants," known ",s.known.keys(),"  crew ",g.team_total(),"/",g.max_teams(),"  duty ",s.handover," grads ",s.grads)
		print("output ",s.last," recent ",s.ledger.slice(-5))
		print("timeline ",player.notes)
	expect(player.errors.size(),0,"events "+route)
	expect(s.turn,D.END,"20 years "+route)
	expect(s.wins,want,"win "+route)
