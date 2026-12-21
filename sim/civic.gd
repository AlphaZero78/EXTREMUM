extends "res://sim/region.gd"
## North Station's ledger is keyed by immutable household IDs. Ticket holders,
## a public waiting list and petitions are separate pieces of evidence.
func open_ledger() -> void:
	if not s.has("command_log"):
		s.command_log=[]
		s.replayable=false
	if not s.has("docket"):
		s.docket={"frozen":[],"waiting":[],"returns":{},"settled":{},"published":-1,
			"cases":[],"rulings":[],"notices":{},"lottery":[],"frozen_at":-1,"selected":{},
			"deferred":[],"priority_seats":[],"second_train":true,"searched":false,
			"thaw":"automatic","bridge":[],"shiftbooks":{},"alerts":[],"right_seal":-1}
		if s.closure and s.waitlist>0:
			# Older saves tracked a count. Reconstruct only the unresolved files.
			s.docket.frozen_at=D.CEASE
			for i in range(39,66):
				if i<s.homes.size() and s.homes[i].status=="local":
					s.docket.frozen.append(i)
					if "witness" not in s.choices:s.docket.waiting.append(i)
			if flag("list_public"):s.docket.published=D.CEASE
			s.waitlist=s.docket.waiting.size()
		if s.objections>0:open_appeals(s.objections,false)
	if not s.has("transcripts"):s.transcripts={}

const StationNotes=preload("res://data/station_notes.gd")
func present(i:int) -> bool:
	return i>=0 and i<s.homes.size() and s.homes[i].status=="local" and family_count(i)>0

func home_size(group:Array) -> int:
	var count=0
	for id in group: count+=family_count(id)
	return count

func register_notice(i:int,what:String,when:=-1) -> void:
	var t=s.turn if when<0 else when
	s.docket.notices[str(i)]=what
	if t==s.turn:detail(i,what)

func stop_admissions() -> void:
	var d=s.docket
	if d.frozen_at>=0:return
	d.frozen_at=s.turn
	var ready=s.services.priority.duplicate()
	for i in d.returns.keys():
		if int(i) not in ready:ready.append(int(i))
	for i in range(39,s.homes.size()):
		if ready.size()>=64:break
		ready.append(i)
	for i in ready:
		if d.frozen.size()>=27:break
		if i in d.frozen or not present(i) or i in s.services.declined:continue
		d.frozen.append(i)
		d.waiting.append(i)
		var h=s.homes[i]
		if not str(i) in d.returns:d.returns[str(i)]=h.address
		if h.cert=="" and i not in s.at_school:h.address="北站临时接待处"
		var scrap=StationNotes.STUBS[d.frozen.size()-1]
		register_notice(i,"退票当天　“"+scrap[0]+"”")
	s.waitlist=d.waiting.size()
	news("普通进城票停发。北站登记 %d 户、%d 人，打开人口页，查看北站安置进度。"%[s.waitlist,home_size(d.waiting)],"north",true)

func publish_files() -> void:
	if s.docket.published>=0:return
	s.docket.published=s.turn
	note("list_public")
	remember("北站退票公示","冻结 %d 户、%d 人。已签发的接收回执依旧有效。"%[s.docket.frozen.size(),home_size(s.docket.frozen)],"departure")
	pulse("paper")

func settle_waiting(plan:String) -> void:
	var d=s.docket
	for i in d.waiting.duplicate():
		d.waiting.erase(i)
		if not present(i):continue
		var house=s.homes[i]
		var keep=house.cert in ["家庭居住权法","长期居住证","岗位配房法"]
		var address=d.returns.get(str(i),house.address)
		if not keep:
			match plan:
				"school":
					address="山谷学校"
					if i not in s.at_school:s.at_school.append(i)
				"street":address=D.DISTRICT_NAMES[house.zone]+"借住 "+str(i+1)+" 号"
				"dorm":address="新建职工住宅 "+str(i+1)+" 号"
				"relief":address="暖房周转处 "+str(i+1)+" 号"
			record_certificate(i,"候车安置" if plan!="dorm" else "职工住宅",182 if plan in ["street","school","relief"] else 0,address)
		else:house.address=address
		d.settled[str(i)]=[s.turn,address]
		var place=d.frozen.find(i)
		var reply="　“"+StationNotes.STUBS[place][1]+"”" if place>=0 and place<StationNotes.STUBS.size() else ""
		register_notice(i,"住进"+address+"。"+reply)
	s.waitlist=d.waiting.size()
	if plan=="school" and s.at_school.size()>0:s.school_use=true
	var record_places=[0,3,26]
	var receipts=0
	for slot in record_places:
		if slot>=d.frozen.size():continue
		var which=d.frozen[slot]
		var paper=d.settled.get(str(which),[])
		if paper.is_empty() or paper[0]!=s.turn:continue
		var name_at=household(which)
		var memo=StationNotes.STUBS[slot]
		annotate("closure",name_at+"　·　"+paper[1],"“"+memo[0]+"”\n“"+memo[1]+"”")
		receipts+=1
	if receipts==0 and s.waitlist==0:annotate("closure","候车室","临时登记簿上最后一个名字也有了新地址。")
	news("候车居民的住处安排好了。到「全镇人口」的「北站安置」页可以核对人数。","north",true)

func ballot_households(keep_workers:bool) -> Array:
	var found=[]
	var pool=[]
	for k in [3,4,7,8,9,10,11,12,13,14,15,16,17,18,19,20]:
		if not keep_workers or k not in [3,4]:pool.append(k)
	pool.append_array(s.services.priority)
	for k in range(21,s.homes.size()):pool.append(k)
	for k in pool:
		if k in found or k in s.services.declined or not present(k) or family_count(k)!=4:continue
		if keep_workers and k in [3,4,5]:continue
		found.append(k)
		if found.size()==6: break
	return found

func drawing_offer() -> bool:
	if s.standing<45 or s.territory.has("seventh") or "seventh" in s.opponents:return false
	if quota_data().free<24:return false
	var group=ballot_households(false)
	if group.size()<6:return false
	# The invitation is an explicit permit, and does not add to an existing
	# permit for the same seats. Any boarding still checks physical capacity.
	s.services.pilot_ready=maxi(s.services.pilot_ready,s.services.pilot_used+24)
	s.docket.lottery=group
	s.docket.right_seal=s.turn
	for i in group:register_notice(i,"第七城核准整户团聚名额。等本人确认。")
	return true

func drawing_workers(group:Array) -> Array:
	var names=[]
	for id in s.pump_workers:
		if employed(id) and s.register[id][0] in group:names.append(person_name(id))
	return names

func confirm_drawing(mode:int) -> void:
	var group=ballot_households(mode==1)
	for i in s.docket.lottery:
		if i not in group or mode==2:
			register_notice(i,"暂缓登车，保留现有住址与岗位。")
	if mode==2:return
	var n=board(group,"pilot",7)
	s.seventh_moved+=n
	s.services.pilot_used+=n
	rebalance()

func open_appeals(count:int,misprints:=true) -> void:
	if count<=0:return
	var file=s.docket
	var skip={}
	for complaint in file.cases:skip[complaint.home]=true
	for i in s.services.declined:skip[i]=true
	for i in candidates(mini(s.right,s.resident_total)):skip[i]=true
	var n=0
	for k in s.homes.size():
		if n>=count:break
		var i=posmod(40+k+59*s.rounds,s.homes.size())
		if skip.has(i) or not present(i):continue
		var wrong=misprints and n<2
		var title="工龄抄录有误" if wrong else ["家里有人要照顾","原来的住处还能留吗","值班次序再核一遍","还要等多久"][(i+s.rounds)%4]
		file.cases.append({"home":i,"kind":title,"at":s.turn,"round":s.rounds,"mismatch":wrong})
		register_notice(i,title+"　“"+StationNotes.CASES.get(title,"请再替我查一遍。")+"”")
		n+=1
	if n<count:s.objections=maxi(0,s.objections-(count-n))

func update_appeals(previous:int,why:String) -> void:
	var added=s.objections-previous
	if added>0:open_appeals(added,why=="entry")
	elif added<0:
		var pending=s.docket.cases
		for turn in mini(-added,pending.size()):
			var complaint=pending.pop_front()
			file_verdict(complaint,why)

func file_verdict(item:Dictionary,why:String) -> void:
	var i=item.home
	var result=""
	if item.mismatch:
		result="原件与工龄表不一致，已更正。"
		if present(i) and i not in s.services.declined and i not in s.docket.priority_seats:s.docket.priority_seats.append(i)
	elif why=="correction":result="登记与原件相符，保留原次序。"
	else:result="已核实原件，保留下一次申请权。"
	if why=="relief":result+="已领取过冬补助。"
	if why=="moved":result="已签收安置回执，本户撤回申诉。"
	s.docket.rulings.append([s.turn,i,item.kind,result,item.at])
	register_notice(i,result)

func hear_family(house:int,kind:String) -> String:
	var found=-1
	for k in s.docket.cases.size():
		if s.docket.cases[k].home==house:found=k;break
	if found<0:return "这户没有待处理的档案"
	var item=s.docket.cases[found]
	if kind=="correction" and not item.mismatch:return "工龄与原件相符。这户申请的是安置。"
	var cost={"steel":1,"food":250} if kind=="relief" else {"food":120}
	var failure=missing(cost)
	if failure!="":return failure
	spend(cost)
	s.docket.cases.remove_at(found)
	s.objections=maxi(0,s.objections-1)
	file_verdict(item,kind)
	if s.objections==0:change_trust(3)
	pulse("law")
	return ""

func court_order(kind:String,id:String,n:int) -> String:
	match kind:
		"publish":
			if not s.closure:return "北站仍开放登记"
			if s.docket.published>=0:return "已经公示"
			publish_files()
			change_trust(2)
		"appeal":return hear_family(n,id)
		"resettle":
			if s.docket.waiting.is_empty():return "所有候车家庭已有住处"
			if new_beds()<home_size(s.docket.waiting):return "尚无足够的职工住房"
			settle_waiting("dorm")
		"melt":
			if id not in ["automatic","always","off"]:return "请选择缺水融雪的时机。"
			s.docket.thaw=id
		"grain_car":
			if s.turn>=23 or not s.docket.second_train:return "第二趟车已经结清"
			s.docket.second_train=false
			improve("south",10)
			remember("支援南坡","第二车粮留在南坡了。南坡对我们的信任上升 10 点，镇里要另筹口粮。","harvest")
			pulse("telegraph")
		_:return "没有这项手续。"
	return ""

func registry_afterwards() -> void:
	var archive=s.docket
	# Resolve a complaint only after the new address has acknowledged receipt.
	for k in range(archive.cases.size()-1,-1,-1):
		var item=archive.cases[k]
		if s.homes[item.home].status!="resident":continue
		archive.cases.remove_at(k)
		s.objections=maxi(0,s.objections-1)
		file_verdict(item,"moved")
	for i in archive.waiting.duplicate():
		if not present(i):archive.waiting.erase(i)
	s.waitlist=archive.waiting.size()

func work_queue(subject:String) -> Array:
	var result=[]
	var d=s.docket
	match subject:
		"closure","witness","relay":result=d.frozen.duplicate()
		"invite":
			result=[0,1]
			for i in s.services.priority+candidates(4):
				if not i in result:result.append(i)
		"letter":
			for h in s.homes:
				if h.status=="resident":result.append(h.id)
		"home","original":result=[0,1]
		"pumps","aging":result=range(3,21)
		"drawing":result=d.lottery.duplicate()
		"petition","appeal","queue":
			for item in d.cases:result.append(item.home)
		"mentor":
			for mentor in s.mentors.values():
				if mentor.has("home"):result.append(mentor.home)
	return result
func district_brief()->Dictionary:
	# The player allocates resources by district. Individual records still
	# determine actual demand and remain available to the story and save file.
	var districts=[]
	for z in 3:districts.append({"population":s.wards[z],"children":0,"adults":0,"older":0,"working":0,"homes":0,"registered":0,"waiting":0})
	var booked={}
	for t in s.live.teams:
		for id in t.members:booked[id]=true
	for i in s.homes.size():
		var h=s.homes[i]
		if h.status!="local":continue
		var district=districts[h.zone]
		var alive=0
		for id in h.members:
			if id<0 or id>=s.register.size() or s.register[id][3]!="":continue
			var years=age(id)
			if years<18:district.children+=1
			elif years<60:district.adults+=1
			else:district.older+=1
			if booked.has(id):district.working+=1
			alive+=1
		if alive>0:
			district.homes+=1
			if h.cert!="":district.registered+=1
			if i in s.docket.waiting:district.waiting+=alive
	var cases={}
	var mistakes=0
	for record in s.docket.cases:
		if record.mismatch:mistakes+=1
		cases[record.kind]=cases.get(record.kind,0)+1
	var patients=(36*at_work("care")+56*operating("clinic")+bonus("clinic")) if at_work("care")>0 else 0
	var movers=0
	for team in s.live.teams:
		if team.post!="" and not team.trip.is_empty():movers+=10
	return {"districts":districts,"patients":patients,"on_way":movers,"cases":cases,"errors":mistakes,"overflow":maxi(0,s.sick-patients),"shelter":home_size(s.docket.waiting),"school":home_size(s.at_school)}

func review_plan(kind:String,n:int)->Dictionary:
	var eligible=[]
	for row in s.docket.cases:
		if row.mismatch==(kind=="correction"):eligible.append(row.home)
	var count=mini(maxi(0,n),eligible.size())
	var cost={"food":count*120} if kind=="correction" else {"steel":count,"food":count*250}
	var why=missing(cost)
	if count==0:why="这类申诉已经处理完了。"
	elif why!="":why+="。可以先处理较小的一批。"
	return {"targets":eligible.slice(0,count),"cost":cost,"why":why,"total":eligible.size()}

func review_cases(kind:String,count:int)->String:
	if kind not in ["correction","relief"] or count not in [1,5,10,25,10000]:return "请选择要办理的事项和批量。"
	var plan=review_plan(kind,count)
	if not plan.why.is_empty():return plan.why
	spend(plan.cost)
	for id in plan.targets:
		for i in s.docket.cases.size():
			if s.docket.cases[i].home==id:
				var item=s.docket.cases.pop_at(i)
				file_verdict(item,kind)
				break
	s.objections=maxi(0,s.objections-plan.targets.size())
	if s.objections==0:change_trust(3)
	var report="已按原始记录更正 %d 户的工龄，重新排入候补。"%plan.targets.size() if kind=="correction" else "已给 %d 户发放补助。下次开放申请时，他们仍有资格。"%plan.targets.size()
	remember("迁居复核" if kind=="correction" else "安置补助",report+"本次用了 "+Words.price(plan.cost)+"。","petitioners")
	news(report,"hall")
	pulse("law")
	return ""

func passenger_preview(limit:int)->Dictionary:
	var group=candidates(maxi(0,limit))
	var members=0
	var streets=[0,0,0]
	var work={}
	var assigned={}
	if has_clock():
		for team in s.live.teams:
			for id in team.members:assigned[id]=team.job
	for hid in group:
		var size=family_count(hid)
		members+=size
		streets[s.homes[hid].zone]+=size
		for id in s.homes[hid].members:
			if not assigned.has(id) or id>=s.register.size() or s.register[id][3]!="":continue
			var job=assigned[id]
			work[job]=work.get(job,0)+1
	return {"homes":group.size(),"people":members,"work":work,"streets":streets}
