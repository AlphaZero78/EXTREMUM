extends "res://camp/neighbors.gd"
## Stable resident numbers survive rotations of the on-duty arrays.
var warm_count=0
var beds=0

func entry_note(subject:String,body:String,where:="station",art:="archive",announce:=true):
	c.next+=1
	c.log.push_front({"no":c.next,"date":s.time,"place":where,"title":subject,"text":body,"art":art})
	if announce:headline(subject+"。"+body,where,false)
	revision+=1

func stamp(action:String,target:String,values:={}):
	c.next+=1
	c.orders.append([s.time,c.next,action,target,values.duplicate(true)])
	revision+=1

func write_wire(tag:String,title:String,body:String,extra:String,art:String,choices:Array,place:="回风北站"):
	if tag in s.letters:return
	var answers=[]
	for i in choices.size():answers.append([choices[i],"reply:"+str(i)])
	c.telegrams[tag]={"title":title,"text":body,"foot":extra,"choices":answers,"place":place,"art":art,"at":s.time}
	post(tag)

func choice_note(label:String,fee:Dictionary,delivery:Dictionary,reason:String,when:="可以获得")->Dictionary:
	var payment="从镇里拨出 "+R.bill(fee) if fee.size() else ""
	var gain=when+" "+R.bill(delivery) if delivery.size() else ""
	if delivery.size()>=3:
		var list=[]
		for item in delivery:list.append(R.amount(item,delivery[item]))
		gain=when+" "+"、".join(list.slice(0,2))+"，\n另有"+"和".join(list.slice(2))+"。"
	var restock={}
	for item in fee:
		var amount=stock_after(item,fee[item])-maxi(0,s.store[item]-fee[item])
		if amount>0:restock[item]=amount
	if restock.size():reason+="腾出的库位会从站台补进 "+R.bill(restock)+"。"
	if not gain and not payment:payment="无需另拨物资"
	return {"label":label,"payment":payment,"gain":gain,"reason":reason,"blocked":missing(fee)}

func write_decision(id:String,title:String,story:String,foot:String,painting:String,notes:Array,place:String):
	var labels=notes.map(func(row):return row.label)
	write_wire(id,title,story,foot,painting,labels,place)
	c.telegrams[id].details=notes

func post(key:String):
	if key in s.messages or key in s.letters:return
	s.messages.append(key)
	s.letters.append(key)
	changes.append(["event",key])

func init_country():
	if not s.has("country"):
		s.country=H.ledger()
		s.second={}
		s.version=16
		c=s.country
		c.shift=R.shift(s.time)
		c.closed=c.shift>=D.CEASE
	else:c=s.country

func identify_citizens(origin:String):
	var n=0
	for who in [s.workers,s.neighbors]:
		var labor=is_same(who,s.workers)
		for person in who:
			if person.has("pid"):continue
			var pid=c.people.size()
			person.pid=pid
			var years=20+posmod(7*pid+1,30) if labor else posmod(3*pid+4,18)
			if origin=="born":years=0
			var role="worker" if labor else ("student" if years>=12 else "child")
			if origin=="start":
				var first=R.opening_resident(pid)
				years=first[0]
				role=first[1]
			elif labor and origin!="born" and pid%6==0:role="engineer"
			var group=100+int((pid-108)/2)
			if origin=="start":group=pid%36
			c.people.append({"id":pid,"family":group,"born":s.time-525600*years,
				"origin":origin,"since":s.time,"last":s.time,"home":person.get("bed","station"),
				"where":"town","worker":labor,"role":role,"day":person.get("day",false),"cert":0,"migrated":0,"status":"local"})
			n+=1
	for person in s.workers+s.neighbors:
		var rec=c.people[person.pid]
		person.role=rec.role
		rec.home=person.bed
		rec.day=person.get("day",false)
	return n

func population_change(how_many:int,labor:int,from:String,engineers:=0):
	if how_many<1:return
	s.population+=how_many
	if from=="born":c.births+=how_many
	else:c.joined+=how_many
	recruit(mini(how_many,labor),ceili(labor*.6))
	shelter()
	identify_citizens(from)
	for index in mini(labor,engineers):
		var hire=s.workers[s.workers.size()-1-index]
		hire.role="engineer"
		c.people[hire.pid].role=hire.role
	roster()
	heat_supply()
	revision+=1

func uncommitted(ids:Array,sort_work:=false)->Array:
	var free=[]
	for person in s.neighbors:
		if person.pid not in ids and person.pid not in c.classroom:free.append([0,person.pid])
	for w in s.workers:
		if w.field=="" and w.cargo==0 and w.time_off<=s.time and w.pid not in ids and not w.get("contract","") and w.pid not in c.classroom:
			var weight=(0 if sort_work else 1)+(3 if w.order in s.buildings and s.buildings[w.order].lock else 0)
			free.append([weight,w.pid])
	free.sort_custom(func(a,b):return a[0]<b[0] if a[0]!=b[0] else a[1]>b[1])
	return free.map(func(pair):return pair[1])

func roster_ids():
	var remap={}
	for i in s.workers.size():
		var w=s.workers[i]
		remap[w.id]=i
		w.id=i
	for j in s.neighbors.size():s.neighbors[j].id=j
	for squad in [s.survey,s.second]:
		if not squad.is_empty():
			for k in squad.team.size():squad.team[k]=remap[squad.team[k]]
	s.sick=mini(s.sick,s.population)
	assign_needed=true
	shelter()
	identify_citizens("town")
	roster()
	heat_supply()
	revision+=1

func transfer(ids:Array,to:String,kind:String):
	if ids.is_empty():return
	for circle in [s.workers,s.neighbors]:
		for j in range(circle.size()-1,-1,-1):
			var rec=circle[j]
			if rec.pid not in ids:continue
			var p=c.people[rec.pid]
			p.last=s.time
			c.classroom.erase(p.id)
			p.where=to
			p.status=kind
			if to=="rail":p.migrated=s.time
			circle.remove_at(j)
			s.population-=1
	roster_ids()

func come_back(ids:Array):
	var restored=[]
	for pid in ids:
		var p=c.people[pid]
		if p.where=="town":continue
		p.where="town";p.status="local";p.last=s.time
		s.population+=1
		if p.worker:
			recruit(1,int(p.day))
			s.workers.back().pid=pid
		else:restored.append(pid)
	shelter()
	var first=s.neighbors.size()-restored.size()
	for j in restored.size():s.neighbors[j+first].pid=restored[j]
	roster_ids()

func census_day():
	var age_up=[]
	var elders=[]
	for j in range(s.neighbors.size()-1,-1,-1):
		var person=s.neighbors[j]
		var p=c.people[person.pid]
		var age=int((s.time-p.born)/525600.)
		if age>=12 and p.role=="child":
			p.role="student"
			person.role=p.role
		if age>=18 and age<35 and not p.worker and p.id not in c.classroom:
			s.neighbors.remove_at(j)
			recruit(1,1 if p.id%5<3 else 0)
			s.workers.back().pid=p.id
			p.worker=true
			p.role="worker"
			age_up.append(p.id)
		elif age>=85:elders.append(p.id)
	if not age_up.is_empty():roster_ids()
	if elders.size()>0:
		c.dead+=elders.size()
		transfer(elders,"past","natural")
	var seats=beds-s.population if warm_count>=s.population else 0
	var added=mini(maxi(0,seats),maxi(1,int(s.population/34))) if s.sick<=s.population/10 and c.lost_since<0 and s.store.water>=s.population and s.store.food>=s.population else 0
	if added>0:population_change(added,0,"born")
	c.census.append([s.time,s.population,added,age_up.size(),elders.size()])
	if added+age_up.size()+elders.size()>0:
		entry_note("北站换了新名册","这一年添了 %d 个孩子，%d 人开始轮班，%d 人离世。镇里现在有 %d 人。"%[added,age_up.size(),elders.size(),s.population],"station","home",false)
