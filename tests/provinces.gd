extends SceneTree
## This suite branches from unmodified saves from the scripted player.
## Tests use only the same public orders as camp/session. They store their
## own checkpoints under user://test. No live saves are written.
const Game=preload("res://camp/roadbook.gd")
const R=preload("res://camp/rules.gd")
const P=preload("res://data/provinces.gd")
const Book=preload("res://camp/save.gd")
var errors=[]
var checks=0
var book=Book.new()
var archives={}
var run_id="right"

func _initialize():
	call_deferred("main")

func expect(ok:bool,what:String):
	checks+=1
	if not ok:
		errors.append(what)
		print("ERROR ",what)

func raw(key:String,at:="")->Dictionary:
	if at=="":at=run_id
	if not at in archives:
		var source=Book.new()
		source.folder="res://.work/field15/long/"+at+"/"
		source.scan()
		archives[at]=source
	return archives[at].get_slot(key)

func resume(state:Dictionary):
	var g=Game.new()
	g.resume(state)
	return g

func next(g,turns:int,answer:=0):
	var cutoff=g.s.time+turns*720
	var n=0
	while g.s.time<cutoff and not g.s.ended and n<120:
		if g.s.messages.size():
			var tag=g.s.messages.front()
			g.reply(answer if tag.begins_with("conflict:") else 0)
		g.advance(cutoff-g.s.time)
		n+=1
	while g.s.messages.size() and not g.s.ended and n<125:
		g.reply(0)
		n+=1
	expect(not g.s.ended and g.s.time==cutoff,"continuous clock "+str(g.c.shift))

func passed_order(issue:String,what:String)->bool:
	expect(issue.is_empty(),what+" "+issue)
	return issue.is_empty()

func check_storage(g):
	for item in R.ASSETS:
		var n=g.s.start[item]
		for v in g.s.book[item].values():n+=v
		expect(n==g.s.store[item] and n>=0,item+" is conserved")

func check_scenario():
	var seats=Game.apportion(1000,{"home":2800,"grey":1600,"south":900,"white":1200,"north":500})
	expect(seats.values()==[400,229,129,171,71],"thousand allocated proportionally")
	var constrained=Game.apportion(7,{"a":51,"b":31,"c":0},{"a":2,"b":6},{"b":2})
	expect(constrained.values()==[2,5,0],"caps and remainders")
	var whole=P.provision(660,600,60,0)
	var shortage=P.provision(660,600,60,100)
	expect(whole.delivered==600 and whole.free==0 and whole.balance==0,"keep existing promise")
	expect(shortage.delivered==500 and shortage.gap==100 and shortage.balance==0 and shortage.reserved==60,"a transfer keeps the shortage visible")
	var g=resume(raw("bulletin"))
	expect(g.c.closed and g.c.shift>=2006,"post-announcement archive")
	var sets=[g.headroom("seventh",0,0),g.headroom("seventh",1,0),g.headroom("seventh",1,1)]
	expect(sets.map(func(k):return k.extra)==[0,24,80] and sets[-1].water==3050,"water and double counting")
	for id in R.A.CITIES:expect(g.headroom(id,0,0).extra==0 and g.headroom(id,1,0).extra>0,id+" operating capacities")
	print("DATA ",seats," ",shortage," ",sets[-1])
	for key in ["grey","south"]:
		if g.c.towns[key].trust<60:
			passed_order(g.foreign("assist",key),"fulfil "+key)
			next(g,10)
		if not g.c.towns[key].agreement:passed_order(g.foreign("authorize",key),"represent "+key)
	var t=g.c.towns.seventh
	if not t.proof:passed_order(g.foreign("audit","seventh"),"register")
	if g.c.trust<60:passed_order(g.foreign("assist","seventh"),"joint reputation");next(g,18)
	if not passed_order(g.foreign("share","seventh"),"consent"):return
	for method in ["size","share","work","first"]:
		var quoted=g.pact_proposal("seventh",method)
		expect(quoted.total==24 and quoted.full==(method!="first"),"allocation "+method)
		print("OFFER ",method," ",quoted.places)
	expect(g.foreign("sign","seventh","first")!="","refuse unfair division")
	if not passed_order(g.foreign("sign","seventh","size"),"a real agreement"):return
	expect(t.sheltered==0 and t.claim==24 and g.c.moved==0,"signature is not arrival")
	if not passed_order(g.foreign("depart","seventh"),"order train"):return
	next(g,1)
	expect(t.claim==24 and t.sheltered==0 and g.c.transit.size()==1,"departure is not a receipt")
	expect(g.march("take","seventh")!="","cannot dispatch during passenger transfer")
	next(g,160)
	expect(t.claim==0 and t.sheltered==24 and g.headroom("seventh").extra==0,"twenty-four arrivals")
	expect(g.c.moved==g.c.signed.seventh.given.home and g.c.moved<24,"home and allied receipts differ")
	if not g.c.trains:next(g,R.D.clock(g.c.shift).end-g.c.shift)
	if not passed_order(g.foreign("expand","seventh"),"joint expansion"):return
	next(g,65)
	expect(t.expanded and g.headroom("seventh").extra==56,"avoid re-crediting migration")
	expect(g.c.signed.seventh.given.home==g.c.moved,"preserve residents")
	print("RECEIPTS ",g.c.signed.seventh," spaces ",g.headroom("seventh"))
	check_storage(g)

func remap_compare(base:String,wait1:int,wait2:int):
	var s=raw(base)
	var u=resume(s.duplicate(true))
	var v=resume(s.duplicate(true))
	u.advance(wait1)
	expect(book.put("manual",u.s),"store "+base)
	var r=resume(book.get_slot("manual"))
	for i in range(0,wait1,7):v.advance(mini(7,wait1-i))
	expect(u.s==v.s,base+" incremental reads do not change physics")
	diff(r.s,u.s,"initial "+base)
	u.advance(wait2)
	r.advance(wait2)
	for i in range(0,wait2,37):v.advance(mini(37,wait2-i))
	diff(r.s,u.s,"reload "+base)
	expect(u.s==v.s,base+" long and short increments")
	expect(u.s==r.s,base+" reload at offset "+str(wait1))

func diff(a:Dictionary,b:Dictionary,tag:String):
	if a==b:return
	for k in a:
		if a[k]==b.get(k):continue
		match typeof(a[k]):
			TYPE_DICTIONARY:
				var wrong=[]
				for x in a[k]:
					if a[k][x]!=b[k].get(x):wrong.append(x)
				print("DIFF ",tag," ",k," ",wrong.slice(0,7))
			TYPE_ARRAY:
				for i in mini(a[k].size(),b[k].size()):
					if a[k][i]!=b[k][i]:
						print("DIFF ",tag," ",k," ",str(a[k][i]).left(260)," VS ",str(b[k][i]).left(260));break
			_:print("DIFF ",tag," ",k," ",a[k]," vs ",b.get(k))

func old_save():
	var source=Book.new()
	source.folder="user://valley/"
	source.scan()
	if not source.headers.size():
		print("No legacy file installed. Skipping external read.")
		return
	var r=source.get_slot(source.recent)
	var b=r.duplicate(true)
	expect(r.version==13,"read prior save")
	var game=resume(r)
	expect(game.s.version==15 and game.s.country.shift==R.shift(b.time),"convert valley day")
	expect(game.s.population==b.population and game.s.store==b.store and game.s.explored==b.explored,"keep legacy deliveries")
	expect(source.get_slot(source.recent)==b,"legacy unmodified")
	expect(book.put("manual",game.s) and book.get_slot("manual")==game.s,"write only isolated copy")
	print("MIGRATION ",b.time," ",b.population," ",b.version," → ",game.s.version)

func deploy(saved:Dictionary,id:String,action:="take"):
	var g=resume(saved.duplicate(true))
	var n=g.c.industry
	var duty=g.on_duty
	var issue=g.march(action,id)
	if not passed_order(issue,"mobilise "+id+" "+action):return null
	var req=4 if action=="levy" else 8 if id in R.A.CITIES else 5
	expect(g.c.forces==req and g.on_duty==duty-req and g.c.industry<n,"absent people "+id)
	expect(g.s.workers.filter(func(w):return w.field=="front:"+id).size()==req,"no duplicate shift "+id)
	expect(g.need_per_day("food")==g.s.population-req-g.s.outbound,"no double food charges")
	expect(g.remote_quote(id,"visit").why!="","civilian visits blocked")
	return g

func governance():
	var prep=resume(raw("bulletin"))
	if not prep.c.budgets.get("mobilise",false):
		if not passed_order(prep.fund("mobilise"),"appropriation"):return
	next(prep,62)
	print("SUPPLY ",R.date(prep.s.time)," ",prep.c.industry," ",prep.c.trains," ",prep.s.store," ",prep.free_ranks().size())
	if prep.c.industry<146 or prep.c.trains<2:return expect(false,"local industrial quota")
	var base=prep.s.duplicate(true)
	for key in R.A.POST:
		var g=deploy(base,key)
		if g==null:continue
		var force=g.c.front[key]
		var old= g.responsibility()
		var size=g.c.towns[key].total
		var stop=force.duration*2+14*g.pressure_weeks(key)+2
		next(g,stop)
		var t=g.c.towns[key]
		expect(t.rule and not t.handover and not g.c.front.has(key),"handover waits for "+key)
		expect(g.c.forces==0 and g.c.losses>=2,"return "+key)
		expect(g.responsibility()==old+size,"inhabitants registered once "+key)
		expect(g.scorecard().wins.is_empty(),"no immediate win "+key)
		var no_help=resume(g.s.duplicate(true))
		next(no_help,134)
		expect(not no_help.c.towns[key].rule and no_help.c.towns[key].broken,"ungoverned district can become independent "+key)
		expect(no_help.responsibility()==no_help.local_responsibility()+size,"no erasure "+key)
		if not passed_order(g.march("relieve",key),"complete handover "+key):continue
		if key=="seventh":
			passed_order(g.foreign("share",key),"consent under new office")
			passed_order(g.foreign("register",key),"civil registration")
			if not g.c.trains:next(g,113)
			passed_order(g.foreign("depart",key),"civil train")
			next(g,180)
			expect(t.sheltered==24 and t.get("by_office",0)==24 and g.c.moved==24,"local passage granted and documented")
			expect(g.scorecard().deep==0,"occupied city is not a free partner")
		elif key=="south":
			var before=t.food
			passed_order(g.march("shelter",key),"let refugees in")
			expect(t.food==before-36 and t.refuge==12,"relief comes from stores")
		if key=="north":
			next(g,244)
			expect(t.get("incident",false) and not t.crisis and t.repaired==1,"automatic reimbursement chosen")
		passed_order(g.march("local",key),"civil self-government")
		expect(not t.rule and t.independent and g.responsibility()==g.local_responsibility()+size,"self government preserves duty "+key)
		check_storage(g)
		print("DISTRICT ",key," ",size," residents ",g.c.losses," injuries ",stop," shifts")
	for option in ["cease","return","levy","letter"]:
		var g=deploy(base,"seventh","levy" if option=="levy" else "take")
		if g==null:continue
		var t=g.c.towns.seventh
		if option in ["return","cease"]:
			next(g,2)
			passed_order(g.march(option,"seventh"),option)
			expect(g.c.front.seventh.phase=="back" and g.c.front.seventh.eta-g.c.shift==2,"distance on recall")
			next(g,3)
			expect(g.c.forces==0 and (g.c.peace==1)==(option=="cease"),"stand-down "+option)
		elif option=="levy":
			var due=g.c.front.seventh.duration
			next(g,due+13)
			var before=t.food
			next(g,1)
			var cargo=g.c.front.seventh.cargo.get("food",0)
			expect(cargo>0 and t.food<before and not g.s.book.food.has("第七地壳城车队返程"),"raid deducted at source first")
			next(g,due+1)
			var sent=g.s.book.food.get("第七地壳城车队返程",0)
			for day in g.s.history:sent+=day.book.food.get("第七地壳城车队返程",0)
			expect(g.c.raids==1 and sent==cargo,"raid arrival matches source")
		else:next(g,90,1)
		expect(not t.rule and g.c.front.is_empty() and g.c.forces==0,"preserve independence "+option)
		check_storage(g)

func main():
	var args=OS.get_cmdline_user_args()
	if args.size() and args[0]!="all":run_id=args[0]
	book.folder="user://test/province15/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(book.folder))
	book.scan()
	if args.size()<2 or "history" in args:
		old_save()
		for row in [["milestone",3,910],["auto",167,1167],["before",439,3056],["manual",177,3714],["winter",27,1108]]:
			remap_compare(row[0],row[1],row[2])
	if args.size()<2 or "supply" in args:check_scenario()
	if args.size()<2 or "control" in args:governance()
	print("PROVINCES ",checks," checks, failures ",errors)
	quit(0 if errors.is_empty() else 1)
