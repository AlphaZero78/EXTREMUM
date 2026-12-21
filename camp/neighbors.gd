extends "res://camp/crews.gd"
## Each person gets one bed or one space on the platform. Those who cannot
## work make short trips for meals and care. They never fill a job slot.

func platform_place(pair:int)->Vector2i:
	var side=1 if pair%2 else -1
	var p=Vector2i(side*(3+int(pair/2)%4),-17)
	return p if ground(p) else R.GATE

func resident_places():
	var starts=["station"]
	for id in s.buildings:
		if s.buildings[id].kind in ["house","dorm"]:starts.append(id)
	var free=[]
	for id in starts:
		var home=s.buildings[id]
		home.seats=0
	# Keep a household's own rooms when construction elsewhere changes.
	var reserved={}
	if s.has("neighbors"):
		for person in s.workers+s.neighbors:
			var home=person.get("bed","")
			if home in starts and reserved.get(home,0)<R.CAPACITY[s.buildings[home].kind] and not person.get("remap",false):
				reserved[home]=reserved.get(home,0)+1
				person.assigned_house=home
	for id in starts:
		for j in R.CAPACITY[s.buildings[id].kind]-reserved.get(id,0):free.append(id)
	var pool=0
	var count=s.population-s.workers.size()
	if not s.has("neighbors"):s.neighbors=[]
	while s.neighbors.size()<count:
		var i=s.neighbors.size()
		var p=platform_place(i)
		s.neighbors.append({"id":i,"pos":Vector2(p),"bed":"","rest":p,"action":"","order":"","next":p,
			"stage":"inside","yaw":i*.759,"route":[],"step":0,"effort":0,"stride":.72+.189*fposmod(i*.413,1.),
			"distance":.0,"move":.0,"cargo":0,"until":0,"at":"platform","visit":0,"field":""})
	# Workers on both shifts share the first 36 permanent places with
	# residents who cannot work. The next 12 are placed as each home opens.
	var order=[]
	for j in maxi(s.workers.size(),s.neighbors.size()):
		if j<s.workers.size():order.append(j)
		if j<s.neighbors.size():order.append(s.workers.size()+j)
	for i in order:
		var worker=i<s.workers.size()
		var person=s.workers[i] if worker else s.neighbors[i-s.workers.size()]
		var index=person.id
		var id=person.get("assigned_house","")
		if id=="":
			id=free[pool] if pool<free.size() else "platform"
			pool+=1
		person.erase("remap")
		person.erase("assigned_house")
		var bed=platform_place(index) if id=="platform" else s.buildings[id].door
		if id!="platform":s.buildings[id].seats+=1
		var placed=person.get("bed","")
		person.bed=id
		person.rest=bed
		if worker:
			if id!=placed and person.field=="" and not working(person) and person.stage in ["rest","return"]:
				if s.time==R.OPEN:person.pos=Vector2(bed);person.next=bed;person.stage="rest"
				else:come_home(person)
			continue
		if placed=="" and s.time==R.OPEN:
			person.pos=Vector2(bed)
			person.next=bed
			person.at=id
			if id=="platform":person.stage="outside"
		elif placed!=id and person.stage in ["inside","outside","heading_home"]:
			send_walker(person,id,bed)
		elif person.stage in ["on_foot","standing"] and ((person.at not in s.buildings and person.at!="platform") or not ground(person.next)):
			send_walker(person,id,bed)

func send_walker(person:Dictionary,id:String,goal:Vector2i):
	person.at=id
	var going_back=id==person.bed and goal==person.rest
	journey(person,goal,"heading_home" if going_back else "on_foot")

func try_visit(person:Dictionary):
	var i=person.id
	var local=s.time%1440
	if local<373 or local>1090:return
	var clinic=i<s.sick
	var due=posmod(local-402-i*83,310)
	if due!=0 and not (clinic and local==486+i*2):return
	var target="station"
	if clinic:
		for b in s.buildings.values():
			if b.kind=="ward" and b.warm and b.enabled:target=b.id;break
	if not clinic and person.get("role","")=="student" and local<946:
		for b in s.buildings.values():
			if b.kind=="lab" and b.enabled and arrived(b.id)>0:target=b.id;break
	if target==person.bed:
		var options=[]
		for b in s.buildings.values():
			if b.kind in ["house","dorm","ward","glass"] and b.warm:options.append(b.id)
		if options.is_empty():return
		target=options[posmod(i+int(s.time/310.),options.size())]
	if target==person.bed:return
	person.visit+=1
	send_walker(person,target,entry(target))

func routine():
	for p in s.neighbors:
		match p.stage:
			"inside","outside":
				if s.time>=p.until:try_visit(p)
			"standing":
				if s.time>=p.until:send_walker(p,p.bed,p.rest)
			"on_foot","heading_home":
				step_person(p)
				if p.route.size() or round_cell(p)!=p.next:continue
				if p.stage=="on_foot":
					p.stage="standing"
					p.until=s.time+10+posmod(p.id*13,17)
				else:
					p.stage="outside" if p.bed=="platform" else "inside"
					p.until=s.time+35

func trace_updates():
	for p in s.neighbors:
		if p.stage in ["on_foot","heading_home"]:
			if not ground(p.next):send_walker(p,p.bed,p.rest)
			else:journey(p,p.next,p.stage)
