extends "res://camp/accord.gd"
## Conflicts are regional civic budgets, resolved on the same calendar as
## the town. A journey can be recalled. A flag alone does not supply a city.
const P=preload("res://data/provinces.gd")

func story_shifts(id:String,inbound:=false)->int:
	return maxi(1,ceili(leg_time(id,false,inbound)/720.))

# Freight is charged at departure. Capacity, deliveries and new authority
# belong to the receiving shift, even if the game is saved along the way.
func schedule_car(id:String,job:String,goods:Dictionary,inbound:=false,duration:=-1)->String:
	var due=c.shift+(duration if duration>0 else story_shifts(id,inbound))
	c.board.append({"kind":job,"to":id,"depart":c.shift,"due":due,"goods":goods.duplicate(),"inbound":inbound})
	changes.append(["freight",id,0])
	return "预计"+D.date(due)+("回到北站。" if inbound else "送达。")

func public_train(key:String)->Dictionary:
	for car in c.board:
		if car.to==key and car.kind in ["supply_handover","public_repair"]:return car
	return {}

func service_state(key:String)->String:
	var t=c.towns[key]
	var car=public_train(key)
	if car:
		if seal():return "封山待运"
		return "补给在途" if car.kind=="supply_handover" else "检修料在途"
	if t.get("repair_at",0)>c.shift:return "检修中"
	if key in c.front:return {"out":"行军","dispute":"冲突中","back":"返程"}[c.front[key].phase]
	if not t.rule:return "已自治" if t.arrived>=0 else "独立"
	if not t.handover:return "待交接"
	if t.scarcity:return "缺供"
	if t.get("crisis",false):return "待检修"
	if t.debt:return "欠料"
	if t.outage>0:return "失联 %d 天"%t.outage
	if t.unrest>=3:return "有争议"
	return "已交接"

func service_deadline(key:String)->String:
	var car=public_train(key)
	if car:return "开山后送达" if seal() else D.date(car.due)+"到"
	var t=c.towns[key]
	if t.get("repair_at",0)>c.shift:return D.date(t.repair_at)+"复工"
	if key in c.front:return D.date(c.front[key].eta)+"回报"
	var alarm=next_protest(key)
	if alarm>=0:return D.date(alarm)+"前派车"
	if t.rule and t.get("crisis",false):return P.DISPATCH[key][2]+"停工"
	if t.rule and t.handover:return "已管理 %d 天"%t.days_held
	return "原名册仍保留"

func depot_note(key:String)->String:
	var t=c.towns[key]
	if not t.get("depot",false):return ""
	var receipt=t.get("depot_receipt",{})
	if not receipt:return "应急仓已开放。"
	var age=D.clock(c.shift)
	var last_winter=(age.year-1)*730+366
	var period="本冬" if age.q==2 else "刚过去的冬天" if age.q==3 else "上个冬天"
	if age.q<2:last_winter-=730
	if not receipt.annual:return "开仓当天拨了 %d 份粮。"%receipt.food
	if receipt.shift!=last_winter:return "最近一次记录在"+D.date(receipt.shift,true)+"。"
	if receipt.food==0:return period+"扣除本地储备后余粮不足，没有开仓。"
	return period+"从当地拨了 %d 份粮。"%receipt.food

func depot_ledger(key:String)->String:
	var t=c.towns[key]
	if not t.get("depot",false):return "未开放" if key in A.SURFACE else "按配额"
	var receipt=t.get("depot_receipt",{})
	if receipt.is_empty():return "旧账未分列"
	if not receipt.annual:return "开仓 %d 份"%receipt.food
	return "%d 份 / %d 人"%[receipt.food,receipt.guests]

func public_delivery(key:String)->String:
	var car=public_train(key)
	if car:
		var cargo="首批补给" if car.kind=="supply_handover" else "检修用料"
		if seal():return cargo+"随车停在山外，开山后送达。"
		return cargo+"已发车，预计"+D.date(car.due)+"到。"
	var t=c.towns[key]
	if t.get("repair_at",0)>c.shift:return "工人正在检修，预计"+D.date(t.repair_at)+"复工。"
	return ""

func countersign(key:String,goods:Dictionary):
	var town=c.towns[key]
	town.food+=goods.get("food",0)
	town.deliveries+=1
	if not town.rule:
		entry_note(A.name_of(key)+"签收补给","当地已恢复自治。物资交给公所，管辖权没有改变。",key,"archive")
		return
	town.handover=true
	town.unrest=1 if town.debt or town.get("crisis",false) else 0
	if not town.get("incident",false):town.incident_at=c.shift+240
	town.service=c.shift
	town.control_start=c.shift
	town.days_held=0
	town.broken=c.shift>D.REVIEW
	if key in A.CITIES:town.proof=true
	var people=P.people(town)
	var report="公所签收了"+R.bill(goods)+"。原班人员留任，%d 人仍按原配额领取。每年入冬由回风镇拨付"%people+R.bill(upkeep(key))+"。"
	entry_note(A.name_of(key)+"办完交接",report,key,"archive",false)
	var who=A.name_of(key)+"    /    公所签收"
	if key in A.CITIES:
		var seats=maxi(0,headroom(key).extra-town.claim)
		write_wire("signed_over:"+key+":"+str(town.arrived),"值班簿上的第二个名字","公所把两份名册并排放好。原先签字的值班员没走，指着名单最后一行问：“外头还在等的人呢？是照旧发，还是算算还能多住几个人？”",report+"按现行标准还可安排 %d 人。"%seats,"handover",["核对配额与扩建","维持现有配额"],who)
	else:
		var story=P.RECEIPTS[key]
		var tag="signed_over:"+key+":"+str(town.arrived)
		if town.get("depot",false):
			write_wire(tag,"应急仓的旧钥匙","公所把原来那串钥匙交回了仓管员。邻村留在屋里的几床被子还铺在原处。",report+"应急仓继续开放。","vigil",["查公所收支","知道了"],who)
		else:
			write_wire(tag,story[0],story[1],report+"开放应急仓要从当地领 36 份口粮，能给 12 人管三天饭。",story[2],["核对应急仓库","先留给当地住户"],who)

func deliver_story_car(order:Dictionary)->bool:
	if order.kind not in ["supply_handover","public_repair"]:return super.deliver_story_car(order)
	var key=order.to
	var town=c.towns[key]
	if order.kind=="supply_handover":
		countersign(key,order.goods)
	else:
		town.food+=order.goods.get("food",0)
		town.debt=maxi(0,town.debt-order.goods.get("food",0))
		town.deliveries+=1
		town.repair_at=c.shift+2
		entry_note(A.name_of(key)+"收到了检修料","公所签收了"+R.bill(order.goods)+"。今天拆换旧件，预计"+D.date(town.repair_at)+"复工。",key,"works")
	return true

func staffed_or_changing(kind:String)->bool:
	for b in s.buildings.values():
		if b.kind==kind and b.enabled and (arrived(b.id)>0 or people_for(b.id)>0):return true
	return false

func yard_issue()->String:
	if working_kind("yard"):return ""
	if staffed_or_changing("yard"):return "站场正在交班，开表等工人到岗就能发车。"
	if count_kind("yard"):return "给货运站场排班，至少留一人。"
	if not researched("E1"):return "先研究「雪道与修车棚」，也可以直接修雪橇道。"
	return "在「建设」的「工业与科研」里建货运站场，或沿途修雪橇道。"

func next_protest(key:String)->int:
	# Only the morning dispatch changes local supply. Check on the first
	# morning two weeks after capture, then every seven days.
	var t=c.towns[key]
	if not t.rule or t.handover or public_train(key):return -1
	var first=t.arrived+28+posmod(t.arrived,2)
	if first>c.shift:return first
	return first+14*(1+int((c.shift-first)/14))

func handover_mail():
	if not c.flags.has("documents") or s.messages.size() or s.ended:return
	var papers=c.flags.documents
	for key in papers.keys():
		var town=c.towns[key]
		var doc=papers[key]
		if not town.rule or town.handover or public_train(key):
			papers.erase(key)
			continue
		# A routine watch change should not block the very action the notice offers.
		if office_status()=="正在交班" and c.shift==doc.shift:continue
		var place=A.name_of(key)
		var message="从%s回来的 %d 人把交接簿送到了北站。"%[place,doc.count]+("其中 %d 名伤员要休养两天。"%doc.hurt if doc.hurt else "全员平安。")
		if key=="south":message+="育种员把春播的麦种单独列了出来，等回风镇的粮车进站。"
		elif key=="grey":message+="澡堂后半夜的班有人接了，炉房还在等第一车补给。"
		else:message+="值班员摊开物资单，等你给第一趟补给车排班。"
		var quote=force_budget(key,"relieve")
		var detail="需"+R.bill(quote.fee)+"和一趟专列。"
		if quote.why:detail+=quote.why
		else:detail+="最早"+D.date(c.shift+story_shifts(key))+"送到。"
		var alarm=next_protest(key)
		if alarm>=0:detail+="到"+D.date(alarm)+"还没发车，争议会升一级。"
		write_wire("files:"+key+":"+str(doc.shift),place+"的交接簿到了",message,detail,"archive" if key not in ["grey","south"] else ("railfolk" if key=="grey" else "provisions"),["查看交接单","稍后办理"],place+"    /    车队返站")
		papers.erase(key)
		break
	if papers.is_empty():c.flags.erase("documents")

func pressure_weeks(id:String)->int:
	if id not in A.CITIES:return 2
	return 3+int(id in ["basalt","delta"])

func upkeep(id:String)->Dictionary:
	return {"parts":5 if id in A.CITIES else 3,"coal":60 if id in ["basalt","north"] else 24}

func free_ranks()->Array:
	return active_crew().filter(func(w):return w.cargo==0)

func war_consequences(key:String)->String:
	var t=c.towns[key]
	var terms="地下声望 %d → %d。当地信任 %d → %d。"%[c.trust,maxi(0,c.trust-16),t.trust,maxi(0,t.trust-(40 if key in A.SURFACE else 36))]
	if t.agreement:terms+="当地会撤回谈判委托。"
	if c.signed.values().any(func(contract):return contract.active and (key in contract.signers)) or (key in c.signed and c.signed[key].active):
		terms+="有关安置列车将暂停发车，已落户的住户继续领配额。"
	var teachers=c.teachers.values().count(key)
	var engineers=c.people.filter(func(p):return p.origin==key and p.where=="town" and p.get("role","")=="engineer").size()
	if engineers:terms+="镇上有 %d 名来自这里的工程师，已学会的技术会保留。"%engineers
	elif teachers:terms+="这里曾为回风镇带教，已取得的资料仍然有效。"
	elif key=="south" and s.flags.get("south_seed",false):terms+="温室还在种南坡给的种子，两地将停运。"
	return terms

func force_budget(id:String,action:String)->Dictionary:
	if id not in A.POST:return {"why":"这里没有常住聚落。"}
	var town=c.towns[id]
	var below=id in A.CITIES
	var count=8 if below else 5
	var ceiling=146 if below else 84
	var cost=0
	var cars=1
	var funds={}
	var words=""
	var label=""
	var issue=""
	var travel=maxi(3,ceili(leg_time(id,false)/720.))
	if action in ["take","levy"]:
		var small=action=="levy"
		if small:count=4;ceiling=44
		var supplies=travel+7*(1 if small else pressure_weeks(id))+1
		funds={"food":count*supplies,"water":count*supplies*2,"parts":7 if small else 22 if below else 16,"coal":52 if small else 176 if below else 114}
		cost=ceiling
		cars=1 if small else 2
		label="发起掠夺" if small else "向"+A.name_of(id)+"进军"
		words="%d 人离岗，约 %d 天抵达，冲突预计持续 %d 周。"%[count,ceili(travel/2.),1 if small else pressure_weeks(id)]
		words+="带回的货物会从当地仓储里扣除。不能取得管辖权。" if small else "接管后要继续供养当地 %d 人。战争会中断两地运输，造成伤病和离散。"%P.people(town)
		if not c.closed:issue="联合政府尚未停收，议会不受理地区动员。"
		elif not c.budgets.get("mobilise",false):issue="先建军工厂，再去「工程」提交动员预算，请议会表决。"
		elif c.front.size()>=2:issue="已经有两支队伍在外。"
		elif town.rule:issue="已经在本镇管辖下。"
		elif id in c.front:issue="队伍已经出发。"
		elif public_delivery(id):issue="先等上批补给办完交接。"
		elif c.industry<cost:issue="还缺 %d 点军工产能，检查军工厂的人手和用料。"%(cost-c.industry)
		elif free_ranks().size()<count:issue="需要 %d 人，能立即离岗的只有 %d 人。"%[count,free_ranks().size()]
		elif c.shift<town.treaty:issue="停战约定还没到期。"
		elif not road_rank(id) and not working_kind("yard"):issue=yard_issue()
		elif c.shift<D.SEAL and c.shift+travel*2+(14 if small else pressure_weeks(id)*14)>=D.SEAL:issue="剩下的通车时间不够往返。"
		elif not team_at(id).is_empty():issue="让正在此处的考察队先回来。"
		elif town.get("guard",false):issue="还和这里有互保约定。先在公所解除互保。"
		elif passengers_in_motion(id)>0:issue="先让已经发车的人到站。"
	elif action=="return":
		label="召回部队";cars=0
		words="队伍按已走过的路程折返。已用掉的物资不会退回。"
		if id not in c.front or c.front[id].phase=="back":issue="没有能召回的部队。"
	elif action=="cease":
		label="谈判停战";cars=0
		words="停战 90 天，队伍返程。两地仍要承担此前的损失。"
		funds={"food":96,"parts":6}
		if id not in c.front or c.front[id].phase=="back":issue="当前没有交战。"
	elif action=="relieve":
		label="接管公共供给"
		funds={"food":ceili(town.total*.7),"iron":30,"parts":15}
		words="原值班员留任，配额不变。每年入冬由回风镇拨付"+R.bill(upkeep(id))+"。联络处须有人当班。"
		if not town.rule or town.handover:issue="不需要重复交接。"
		elif id in c.front:issue="等队伍和移交文件到站，再核准交接。"
		elif not working_kind("office"):issue=office_issue()
	elif action=="local":
		label="恢复地方自治";cars=0
		words="发电报确认，交还当地公所。已经安顿的居民继续领取配额，受托人口仍保留，终局不再计入本镇管辖。"
		if not town.rule:issue="这里仍由当地人管理。"
		elif id in c.front or passengers_in_motion(id):issue="等最后一班车抵达再移交。"
	elif action=="repair":
		label="修复"+P.DISPATCH[id][2] if town.get("crisis",false) else "修复公共设施"
		funds=repair_cost(id)
		words="给"+P.DISPATCH[id][2]+"运去检修料，抵达后用一天拆换旧件。值班员继续留任。"
		if not town.rule or not town.handover:issue="要先办完供给交接。"
		elif not town.get("crisis",false) and not (town.unrest or town.debt or town.scarcity or town.outage):issue="公所已正常运转。"
	elif action=="withdraw":
		label="解除两地互保";cars=0
		words="将不再为对方预留避难床位。当地信任降低 8 点。"
		if not town.get("guard",false):issue="没有互保约定。"
	elif action=="shelter":
		label="开放应急仓库";cars=0
		words="公所现在接待 12 位来避寒的邻居，管三天饭。往后每年入冬，留足当地储备后，公所再拨 36 份粮接待 12 人。当地信任提高 6 点。"
		if below or not town.handover or not town.rule:issue="由接管后的地表公所办理。"
		elif town.get("depot",false):issue="应急仓库已经开放。"
		elif town.food<town.reserve+36:issue="留足当地 %d 份储备后，还差 %d 份口粮。"%[town.reserve,town.reserve+36-town.food]
	elif action=="guard":
		label="互保与自卫"
		cost=16;cars=0
		funds={"food":36}
		words="约定共用临时住处。下一次风灾，先把人带到最近的暖屋。当地仍然独立。"
		if town.rule or town.get("guard",false):issue="已经有常设安排。"
		elif id in c.front:issue="两地还在交战。"
		elif c.industry<cost:issue="需要 16 点军工产能。"
	else:issue="没有这样的地区行动。"
	if action in ["relieve","repair","local"]:
		var pending=public_delivery(id)
		if pending:issue=pending
		elif action!="local":
			var due=c.shift+story_shifts(id)
			words+="预计"+D.date(due)+"到站，"+("签收后开始计算交接天数。" if action=="relieve" else D.date(due+2)+"复工。")
			if not issue and c.shift<D.SEAL and due>=D.SEAL:issue="列车来不及在封山前抵达，开春后才能发车。"
			if not issue and due>=D.END:issue="春末交班前已经来不及送到。"
	if s.ended:issue="已经交班。"
	elif id not in s.explored:issue="要先派考察队与当地取得联系。"
	elif cars>0 and seal():issue="封山期间不能跨山派队。"
	if not issue and c.trains<cars:issue="这季还差 %d 趟车。"%(cars-c.trains)
	if not issue:issue=missing(funds)
	return {"why":issue,"label":label,"body":words,"fee":funds,"cars":cars,"rank":cost,"troops":count if action in ["take","levy"] else 0,"time":travel,
		"local_food":36 if action=="shelter" else 0,"local_stock":town.food}

func passengers_in_motion(id:String)->int:
	var many=0
	for ride in c.transit:
		if id in [ride.source,ride.target]:many+=ride.number
	return many

func march(action:String,id:String)->String:
	var quote=force_budget(id,action)
	if quote.why:return quote.why
	pay(quote.fee,quote.label)
	c.industry-=quote.rank
	c.trains-=quote.cars
	stamp("district",id,{"action":action,"paid":quote.fee,"trains":quote.cars})
	var town=c.towns[id]
	var before=war_consequences(id) if action in ["take","levy"] else ""
	match action:
		"levy","take":
			var crew=free_ranks()
			var team=[]
			for j in quote.troops:
				var w=crew[j]
				w.field="front:"+id
				w.order=""
				journey(w,entry(id),"leaving")
				team.append(w.pid)
			c.forces+=team.size()
			c.front[id]={"at":c.shift,"eta":c.shift+quote.time,"duration":quote.time,"phase":"out","action":action,
				"team":team,"progress":0,"cargo":{},"since":c.shift,"wounded":0,"permit":false}
			town.agreement=false
			if c.routes.has(id):c.routes[id].short="沿线停运"
			town.trust=maxi(0,town.trust-36)
			c.trust=maxi(0,c.trust-16)
			town.last_war=c.shift
			c.mandates.erase(id)
			for k in c.signed:
				if id==k or id in c.signed[k].signers:c.signed[k].active=false
			for k in A.SURFACE:
				if not c.towns[k].rule:c.towns[k].trust=maxi(0,c.towns[k].trust-4)
			changes.append(["march",id])
			if id in c.teachers.values() or id=="south" and s.flags.get("south_seed",false):
				var response="有人把盖着南坡印章的种箱推回了架子深处。“这茬收了，给他们留点种子吧。”"
				if id in c.teachers.values():response="下课铃响了，老师没有擦掉黑板上的地名。他问站务员：“寄给家里的信，还能跟下一趟车走吗？”"
				entry_note(A.name_of(id)+"停运的消息传到了镇里",response+"两地货运已停，资料仍在科研站。",id,"blackboard",false)
		"cease","return":
			if action=="cease":
				c.peace+=1
				town.treaty=c.shift+180
				town.trust=mini(100,town.trust+8)
			return_column(id)
		"relieve":
			schedule_car(id,"supply_handover",quote.fee)
		"local":
			town.rule=false
			town.independent=true
			town.handover=false
			town.treaty=c.shift+180
			town.trust=48
			town.days_held=0
			town.control_start=-1
		"repair":
			schedule_car(id,"public_repair",quote.fee)
		"withdraw":town.guard=false;town.trust=maxi(0,town.trust-8)
		"shelter":
			town.depot=true
			town.food-=quote.local_food
			town.refuge=town.get("refuge",0)+12
			town.depot_opened=c.shift
			town.depot_receipt={"shift":c.shift,"food":quote.local_food,"guests":12,"annual":false}
			town.unrest=maxi(0,town.unrest-1)
			town.trust=mini(100,town.trust+6)
		"guard":town.guard=true;town.trust=mini(100,town.trust+8)
	assign_needed=true
	roster()
	var debit=R.bill(quote.fee) if quote.fee else ""
	if quote.cars:debit+=("、" if debit else "")+"%d 趟专列"%quote.cars
	if quote.rank:debit+=("、" if debit else "")+"%d 点产能"%quote.rank
	if debit:debit="本次动用"+debit+"。"
	if quote.local_food:debit="当地仓库拨出 %d 份，余 %d 份。北站没有领料。"%[quote.local_food,town.food]
	entry_note(quote.label,A.name_of(id)+"。"+quote.body+debit+before,id,"representatives")
	return ""

func return_column(key:String):
	var f=c.front[key]
	var delta=mini(f.duration,maxi(1,c.shift-f.at))
	f.phase="back"
	f.since=c.shift
	f.eta=c.shift+delta
	f.travelled=float(delta)/f.duration

func front_tick():
	for key in A.POST:
		var district=c.towns[key]
		if district.get("repair_at",0)>0 and district.repair_at<=c.shift:
			district.erase("repair_at")
			restore_services(key)
	if seal():return
	for key in c.front.keys():
		var front=c.front[key]
		var town=c.towns[key]
		var place=A.name_of(key)
		if c.shift<front.eta:continue
		if front.phase=="out":
			front.phase="dispute"
			front.since=c.shift
			front.eta=c.shift+14
			headline("队伍到了"+place+"，民用货运中断。还可以提出停战。",key,true)
		elif front.phase=="dispute":
			front.progress+=1
			front.eta+=14
			var injury=1+int(key in A.CITIES and front.progress==2)
			front.wounded=mini(front.team.size(),front.wounded+injury)
			c.losses+=injury
			town.unrest+=1
			if front.action=="levy":
				var cargo=mini(3*town.total,maxi(0,town.food-town.reserve))
				town.food-=cargo
				front.cargo={"food":cargo}
				c.raids+=1
				town.debt+=cargo
				entry_note(place+"撤下了站牌","征调了 %d 份粮食，仍在返程。当地库存同时减少。"%cargo,key,"empty")
				return_column(key)
			elif front.progress==1:
				var voice=P.DISPATCH[key]
				var condition="本周有 %d 人受伤。把人送回镇上后，伤员要休养两天才能回去上工。"%front.wounded
				write_decision("conflict:"+key+":"+str(front.at),voice[0],voice[1],condition,voice[3],[
					choice_note("继续接管",{},{},"民用货运继续停驶。接管后，回风镇要负责当地 %d 人的口粮和供热。"%P.people(town)),
					choice_note("把队伍接回来",{},{},"全队带伤员返回北站。当地公所仍由原来的人管理，已用掉的补给不会退回。")],place+"    /    公所来电")
			elif front.progress>=pressure_weeks(key):
				town.rule=true
				town.independent=false
				town.agreement=false
				town.arrived=c.shift
				town.control_start=-1
				town.handover=false
				town.days_held=0
				town.broken=false
				town.base=maxi(town.get("registered",0),town.total)
				town.registered=town.base
				town.unrest=2
				if c.shift<=D.REVIEW:town.audit_min=town.total+town.get("guest_count",0)
				else:town.broken=true
				if key in A.CITIES:town.proof=true
				var scene=P.HANDOFF[key]
				var roll="%d 名原居民"%town.total+("和 %d 名新住户"%town.sheltered if town.sheltered else "")
				entry_note(place+"更换了署名",roll+"都已登记。交接前的欠账和口粮仍得照付。",key,scene[2])
				return_column(key)
				var note=place+"的"+roll+"都在册。交接簿预计"+D.date(front.eta)+"班送回北站。请给联络处留人，再留一趟车送补给。"
				write_wire("control:"+key+":"+str(front.at),scene[0],scene[1],note,scene[2],["追踪返程队伍","查看联络处"],place+"    /    移交")
		elif front.phase=="back":
			var hurt=int(front.wounded)
			for w in s.workers:
				if w.pid in front.team:
					w.field=""
					if hurt>0:w.time_off=s.time+2880;hurt-=1
					come_home(w)
			s.sick=mini(s.population,s.sick+front.wounded)
			c.forces-=front.team.size()
			for k in front.cargo:add(k,front.cargo[k],place+"车队返程")
			entry_note(place+"的车队回来了","出发的 %d 人中，有 %d 人需要两天护理。"%[front.team.size(),front.wounded],key,"vigil")
			c.front.erase(key)
			if town.rule and not town.handover:
				if not c.flags.has("documents"):c.flags.documents={}
				c.flags.documents[key]={"shift":c.shift,"count":front.team.size(),"hurt":front.wounded}
			assign_needed=true

func repair_cost(key:String)->Dictionary:
	var town=c.towns[key]
	var price=P.DISPATCH[key][5].duplicate()
	if town.debt:price.food=price.get("food",0)+mini(240,town.debt)
	if town.scarcity:price.food=price.get("food",0)+town.scarcity
	return price

func restore_services(key:String):
	var town=c.towns[key]
	town.unrest=0
	town.outage=0
	town.crisis=false
	town.service=c.shift
	town.repaired=town.get("repaired",0)+1
	entry_note(A.name_of(key)+"恢复值班",P.REPAIRED[key]+"下一次交班后可到公所核对配发记录。",key,P.DISPATCH[key][3],false)

func winter_provision(key:String,t:Dictionary):
	if not t.rule and t.get("guard",false):
		t.trust=mini(100,t.trust+3)
		t.mutual=t.get("mutual",0)+1
		t.food=maxi(t.reserve,t.food-36) if t.food>=t.reserve else t.food
		if t.mutual==1:entry_note(A.name_of(key)+"腾出暖屋","这次降温，有 12 人住进了互保约定预留的房间。",key,"home")
		return
	if not t.rule or not t.handover:return
	var due=upkeep(key)
	t.last_bill=c.shift
	if missing(due)!="":
		t.unrest+=3
		t.debt+=26
		entry_note(A.name_of(key)+"缺少越冬用料","公所缺"+R.bill(due)+"。从地区图打开「管辖」，补修公共设施。",key,"works")
		changes.append(["alarm",key,A.name_of(key)+"的越冬用料还没备齐。打开「管辖」查看维修单。"])
	else:
		pay(due,A.name_of(key)+"越冬用料")
		t.paid_up=c.shift
		t.annual=t.get("annual",0)+1
	if t.get("depot",false):
		var can_open=t.food>=t.reserve+36
		t.depot_receipt={"shift":c.shift,"food":36 if can_open else 0,"guests":12 if can_open else 0,"annual":true}
		if can_open:
			t.food-=36
			t.refuge=t.get("refuge",0)+12
			t.unrest=maxi(0,t.unrest-1)
		else:
			entry_note(A.name_of(key)+"没能开仓","公所先留足了当地的储备，凑不齐给邻村的 36 份粮。本冬暂时不能接待新来的人。",key,"vigil")

func incident(key:String,t:Dictionary):
	var detail=P.DISPATCH[key]
	t.incident=true
	t.crisis=true
	t.incident_on=c.shift
	t.unrest+=1
	var order=force_budget(key,"repair")
	var cost=order.fee
	var ok=not order.why
	var delay="每拖两周，争议就会升级。稍后可以到「管辖」页补送材料。"
	var wait=choice_note("先用当地库存",{},{},"暂时由当地公所维持供给。")
	var terms=[wait]
	var plan=choice_note("装车送去检修料",cost,{},"占用 1 趟专列。预计"+D.date(c.shift+story_shifts(key))+"送到，再用一天修好"+detail[2]+"。")
	if ok:terms.push_front(plan)
	else:delay=order.why+delay
	write_decision("civic:"+key+":"+str(c.shift),detail[2]+"停下来了",detail[4],delay,detail[3],terms,A.name_of(key)+"    /    公所急电")

func maintain_council(key:String,t:Dictionary):
	if t.handover:
		t.days_held+=1
		if working_kind("office")==0:t.outage+=1
		else:t.outage=maxi(0,t.outage-1)
		if t.outage>=7:t.unrest+=1;t.outage=0
		if not t.get("incident",false) and c.shift>=t.get("incident_at",D.END+1) and not seal():incident(key,t)
		if t.get("crisis",false) and c.shift>t.incident_on and (c.shift-t.incident_on)%28==0 and not public_delivery(key):t.unrest+=1
	elif c.shift-t.arrived>=28 and (c.shift-t.arrived)%14<2 and public_train(key).is_empty():t.unrest+=1
	if t.scarcity>0:t.unrest+=1
	var level=P.hardship(t)
	if level>t.get("risk",0) and level>=2 and t.unrest<8 and t.get("incident_on",-1)!=c.shift:
		var issue="需要补修公共设施。" if t.handover else "还没有交接日常供给。"
		if t.handover and t.scarcity:issue="供养还缺 %d 人。"%t.scarcity
		if level==3:issue="公所准备收回管理权。"
		changes.append(["alarm",key,A.name_of(key)+issue+"打开地区图的「管辖」页。"])
		entry_note(A.name_of(key)+"来电",issue+"当地争议已达 %d / 8。"%t.unrest,key,"petitioners",false)
	t.risk=level
	if t.unrest>=8:
		t.rule=false
		t.broken=true
		t.independent=true
		t.handover=false
		t.agreement=false
		t.days_held=0
		t.treaty=c.shift+120
		t.risk=0
		t.unrest=3
		entry_note(A.name_of(key)+"中止交接","当地公所已恢复自治。已接收的人仍在册，未兑现的承诺也保留。",key,"empty")
		headline(A.name_of(key)+"已恢复自治。",key,true)

func local_day():
	var autumn=R.season(s.time).q
	var winter=c.shift%730==366
	for key in A.POST:
		var t=c.towns[key]
		if winter:winter_provision(key,t)
		var count=P.people(t)
		var produced=count
		if t.rule and not t.handover:produced=int(count*.85)
		if t.rule and t.get("crisis",false):produced=int(count*.6)
		if key in c.front and c.front[key].phase=="dispute":produced=int(count*.65)
		if t.food<28*count and t.unrest<4 and (t.independent or t.handover):produced+=ceili(count*.08)
		if key=="south" and autumn in [0,1]:produced+=52
		var start=t.food
		var account=P.provision(start+produced,count,0,0)
		t.food=mini(account.balance,count*48)
		t.last_supply=account.delivered
		t.last_yield=produced
		t.last_waste=maxi(0,account.balance-t.food)
		t.last_stock=start
		t.scarcity=account.gap
		if key in A.CITIES:t.scarcity=maxi(t.scarcity,headroom(key).gap)
		if t.rule:maintain_council(key,t)
