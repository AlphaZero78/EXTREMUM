extends SceneTree
## Player-command playthrough with protected .rail checkpoints. The archive
## is separate from both the installed game and the user's early save format.
const Pilot=preload("res://tests/valley_player.gd")
const Book=preload("res://camp/save.gd")
const R=preload("res://camp/rules.gd")
var p
var book=Book.new()
var seen={}
var quarters={}
var remember={}
var finish=14600
var run_id=""
var mode=""
var sample_count=0
var expected={"heat":["科技胜利"],"rail":["科技胜利"],"rule":["征服胜利"],"surface":["征服胜利"],"treaty":["外交胜利"],"blend":["科技胜利","外交胜利"],"switch":["征服胜利"],"none":[]}

func _initialize():
	call_deferred("play")

func snapshot(key:String):
	if seen.has(key):return
	seen[key]=p.c.shift
	var ok=book.put(key,p.s)
	if not ok:p.good(false,"archive "+key)
	print("CHECKPOINT ",key," ",R.date(p.s.time)," ",p.c.shift," ",ok)

func watch(driver):
	var s=driver.s
	var c=driver.c
	if c.shift>=16:snapshot("auto")
	if c.shift>=560:snapshot("season")
	if c.shift>=1986:snapshot("before")
	if c.shift>=2020:snapshot("bulletin")
	if c.shift>=14185:snapshot("last_train")
	if c.shift>=14236:snapshot("winter")
	for id in c.front:
		if c.front[id].phase=="out":snapshot("manual")
	if mode in ["treaty","blend"] and c.signed.size():snapshot("manual")
	if mode in ["rail","heat"] and c.flags.get("tested",false):snapshot("manual")
	if c.quarter.size()>0 and not c.quarter.size() in remember:
		var i=c.quarter.size()
		remember[i]=JSON.stringify(c.quarter[-1])
		p.good(c.people.size()>=s.population,"permanent resident ids")
		p.good(s.population==s.neighbors.size()+s.workers.size(),"no duplicate inhabitants")
		p.good(c.shift==R.shift(s.time),"clock")
		p.good(s.workers.filter(func(r):return r.field in R.A.SITES or r.field=="returning").size()==s.outbound,"field teams")
		p.good(s.workers.filter(func(r):return r.field.begins_with("front:")).size()==c.forces,"mobilisation")
		p.good(s.workers.filter(func(r):return r.field.begins_with("post:")).size()==c.routes.values().filter(func(rr):return rr.operating).size()*2,"staffed lines")
		p.good(c.research.size()<=1,"single project")
		p.good(s.workers.all(func(w):return w.role in ["worker","engineer"] and (not w.contract or (w.role=="engineer" and w.contract in s.buildings))),"only engineers contracted")
		p.good(s.neighbors.all(func(w):return w.role in ["student","child"]),"dependents")
		p.good(p.g.thermal_served<=p.g.thermal_room and p.g.thermal_served<=p.g.thermal_load,"heat conserved")
		for item in R.ASSETS:
			var total=s.start[item]
			for delta in s.book[item].values():total+=delta
			p.good(total==s.store[item] and total>=0 and total<=p.g.capacity(item),"balanced "+item)
		for k in c.routes:
			p.good(c.routes[k].run<=c.routes[k].sent,"loads")
		sample_count+=1

func play():
	var args=OS.get_cmdline_user_args()
	mode=args[0] if args.size() else "rule"
	run_id=args[1] if args.size()>1 else mode
	book.folder="res://.work/field16/long/"+run_id+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(book.folder))
	book.scan()
	print("CASE ",mode," ",run_id," ",Time.get_datetime_string_from_system(true))
	p=Pilot.new()
	p.auto_slot=watch
	if args.size()>2 and args[2].is_valid_int():finish=clampi(int(args[2]),1,R.D.END)
	if "branch" in args:
		var base=Book.new()
		base.folder="res://.work/field16/long/"+args[args.find("branch")+1]+"/"
		base.scan()
		var restored=base.get_slot(args[args.find("branch")+2])
		if not restored.size():print("MISSING BRANCH");quit(3);return
		p.prepare(mode,restored)
		if mode=="blend":p.g.study_plan("A6")
		if mode=="rail":p.g.study_plan("E6")
		if mode=="heat":p.g.study_plan("A6")
		if mode=="switch":p.g.study_plan("A6")
		print("RESUMED ",R.date(p.s.time)," ",p.g.c.shift)
	else:
		p.prepare(mode)
		p.opening("mill" in args)
		snapshot("milestone")
	if not p.errors.size():p.play_to(finish)
	if p.c.quarter.size()>0:watch(p)
	p.report()
	var report=p.g.scorecard()
	p.good(p.c.shift==finish,"clock reached target")
	if finish==R.D.END:
		p.good(p.s.ended and p.c.review==60,"full closing audit")
		p.good(p.c.winters.size()==20 and p.c.quarter.size()==80,"complete seasons")
		p.good(p.c.counts.size()==20 and p.c.counts.all(func(row):return row.size()==7300),"every shift recorded")
		p.good(p.c.victory==expected[mode],"independent ending "+mode)
		p.good(p.c.closed,"bulletin")
		p.good(p.c.early>0,"pre-bulletin receipt")
		p.good(p.c.telegrams.get("closed",{}).get("at",0)==R.OPEN+R.D.CEASE*720,"bulletin at 2006")
		p.good(p.c.orders.all(func(row):return row[0]<=p.s.time),"time ordering")
		snapshot("final")
		var end=book.get_slot("final")
		p.good(end.size()>0 and end==p.s,"saved evidence")
	var trace=FileAccess.open(book.folder+"readings.json",FileAccess.WRITE)
	var counts={"verdict":report,"route":mode,"population":p.s.population,"checkpoints":seen,"events":p.c.memory,"years":p.c.winters,
		"trains":p.c.departed,"signed":p.c.signed,"returns":p.c.returns,"projects":p.c.tech,"births":p.c.births,"teachers":p.c.graduates,
		"towns":p.c.towns,"losses":p.c.losses,"waiting":p.c.objections,"count":sample_count,"turns":p.c.shift,"orders":p.c.orders,"terms":p.c.quarter,"issues":p.errors}
	trace.store_string(JSON.stringify(counts," ",true,false))
	trace.close()
	print("GUARDS ",sample_count," quarters | elapsed seconds ",(Time.get_ticks_msec()-p.start_us)/1000.," errors ",p.errors)
	quit(0 if p.errors.is_empty() else 1)
