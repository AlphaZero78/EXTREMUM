extends "res://sim/institutes.gd"

const WaterScale=preload("res://data/allotment.gd")
func quota_data() -> Dictionary:
	var records=s.get("notes",{})
	return WaterScale.read(s.seventh_moved,s.voluntary,s.seventh_built,records.get("restored_units",0),records.get("filter_running",false))

func filter_available()->bool:
	return s.voluntary and not s.seventh_built and not flag("filter_running") and s.notes.get("restored_units",0)>0 and s.choices.has("withdraw")

func seventh_note()->String:
	var data=quota_data()
	if s.seventh_built:
		return "水厂每天供 3,050 份，每人每天领五份。住处和伙食最多容纳 600 人。增加名额得另外办批文。"
	if data.gap>0:
		return "十五人已经领回了第五格的水。每天缺 %d 份水，%d 人尚未得到足额保障。已迁入的家庭留在原处。请启用备用净水机，或者扩建水厂。"%[data.used-data.daily,data.gap]
	if filter_available():
		return "十五人领回了第五格的水，仍有 %d 人自愿减量。还能再接 %d 人。启用备用净水机可补回每日十五份。"%[data.volunteers,data.free]
	if flag("filter_running"):
		return "备用机每日补十五份水。还有 %d 人自愿少领水，扩建后会把第五格还给他们，备用机就可以停下了。"%data.volunteers
	if s.choices.has("withdraw"):
		return "十五名住户领回了原来的水票。另有十五人签了名。加起来仍有 %d 人自愿少领水。"%data.volunteers
	if s.choices.get("water_turn",-1)==1:
		return "水票背面盖了“随时可退”。有住户领回第五格的水时，先给已经上车的家庭留出位置，再按余量安排新的车次。"
	if s.voluntary:
		return "120 名住户各少领一份水，省下的水够 24 人用。扩建完成，人人恢复五份，另可增加 56 席。"
	return "每名住户原定每天领 5 份水，120 名居民同意各少领 1 份后才可新增 24 席。水厂扩建可恢复原标准，再增加 56 席。空位还要单独取得授权。"

func new_trips() -> int:
	return (2+at_work("rail")+int(tech("E2"))+int(tech("E3"))+2*int(tech("E5"))+operating("yard")+bonus("rail_base")) if at_work("rail")>0 else 0

func expedition_plan(id:String) -> Dictionary:
	var item=D.FINDS[id]
	var cost={"food":1600,"coal":14,"parts":1}
	var days=item[4]
	if s.visited.has(id):
		cost={"food":900,"coal":8}
		days=ceili(days*0.68)
	if tech("E4"): days=ceili(days*0.7)
	var why=missing(cost)
	if sealed(): why="封山期间不能派出考察队"
	elif s.turn<D.SEAL and s.turn+days*2>=D.SEAL: why="回程晚于封山"
	elif id in s.exploring: why="考察队正在途中"
	elif s.exploring.size()>=1+int(tech("E1")): why="没有空闲考察队"
	elif s.visited.has(id) and D.clock(s.turn).season==s.visited[id]: why="报告尚在整理，下季可以重访"
	elif D.FINDS[id][4]>10 and not tech("E1"): why="需要 E1 雪道与修车棚"
	return {"cost":cost,"days":days,"why":why,"at":s.turn+days*2}

func send_party(id:String) -> String:
	if not D.FINDS.has(id): return "地点不存在"
	var plan=expedition_plan(id)
	if not plan.why.is_empty(): return plan.why
	spend(plan.cost)
	s.exploring[id]={"depart":s.turn,"at":plan.at,"phase":"scout","back":0,"result":-1}
	s.away+=1
	rebalance()
	news("考察队出发前往"+D.FINDS[id][0]+"。","gate")
	pulse("telegraph")
	return ""

func recall(id:String) -> String:
	if id not in s.exploring or s.exploring[id].phase!="scout": return "无法召回"
	var entry=s.exploring[id]
	entry.phase="return"
	entry.back=s.turn+maxi(1,mini(s.turn-entry.depart,10))
	return ""

func return_exploration(id:String,which:int) -> void:
	if id not in s.exploring: return
	var mission=s.exploring[id]
	mission.phase="return"
	mission.back=s.turn+maxi(2,int((mission.at-mission.depart)*0.4))
	mission.result=which
	s.visited[id]=D.clock(s.turn).season

func complete_exploration(id:String,which:int) -> void:
	s.away=maxi(0,s.away-1)
	var result="全员归队，可将工班重新派往原岗位。"
	if which==0:
		if id in ["college","springs","seeds"]:
			var key=["college","springs","seeds"].find(id)
			var who=D.MENTORS[key]
			var original=s.mentors.get(id,{})
			var local=original.get("home",-1)
			if local>=0 and not employed(s.homes[local].members[0]):
				who=["方映雪","徐行舟","邹文嘉"][key]
				local=-1
			if local<0:
				s.mentors[id]={"here":true,"since":s.turn,"name":who,"reason":"带着专业档案抵达镇上","method":"本地聘任"}
				var h=new_home(1,3,"local",s.turn)
				s.added+=3
				s.register[s.homes[h].members[0]][1]=D.clock(s.turn).year-[37,44,39][key]
				s.register[s.homes[h].members[0]][2]=D.DISCIPLINES[key]+"导师"
				s.mentors[id]["home"]=h
				if not s.has("signed_names"):s.signed_names={}
				s.signed_names[s.homes[h].members[0]]=who
				detail(h,"受邀来镇执教，家属住进老城街。")
			else:
				s.mentors[id].here=true
				s.mentors[id]["warned"]=false
				s.mentors[id].method="本地聘任"
				who=s.mentors[id].name
				reward({"parts":4,"steel":7})
			result=who+"带回"+D.DISCIPLINES[key]+"档案，可在分院带教。"
		elif id=="village":
			var i=new_home(2,4,"local",s.turn)
			s.added+=4
			detail(i,"随北溪考察队到达，医生在镇立诊所上岗。")
			boost("clinic",16)
			result="医生和家人回到河滩街，新增 16 张病床。"
		elif id=="siding":
			if not flag("found_yard"):
				boost("rail_base",1)
				s.rail+=1
				note("found_yard")
			reward({"steel":16,"coal":72})
			result="编组站恢复装卸，带回 16 份建材和 72 份煤。"
		else:
			for place in D.CONTACTS: improve(place,5)
			improve("seventh",5)
			result="转播台重新通了。四个地表聚落和第七城对我们的信任各上升 5 点。"
	elif which==1:
		reward({"steel":27,"parts":10,"coal":81})
		result="带回 27 份建材、10 个零件和 81 份煤。"
	elif which>=2 and id in ["college","springs","seeds"]:
		var key=["college","springs","seeds"].find(id)
		var method="两地合办" if which==2 else "异地进修"
		var data=s.mentors.get(id,{"since":s.turn,"name":D.MENTORS[key]})
		data.method=method
		data.here=true
		data["warned"]=false
		data.reason=method
		s.mentors[id]=data
		result=data.name+"同意"+method+"。带回专业档案，三季可完成带教。"
	elif which==2:
		reward({"food":15600,"trust":4})
		improve("south",5)
		result="南坡接手现场，送回 15,600 份口粮。"
	news(D.FINDS[id][0]+"  /  "+result,"gate",true)
	remember("考察 · "+D.FINDS[id][0],result,D.FINDS[id][3])
	pulse("done")

func incoming(id:String,kind:="trade")->Dictionary:
	if kind=="mutual":return {"coal":140,"food":14400}
	if kind!="trade":return {}
	if id=="white":
		if not s.white.hospital:return {"water":4200}
		return {"water":7600,"parts":9 if s.white.shop=="白河中转仓" else 5}
	return {"south":{"food":29600},"grey":{"coal":330},"north":{"steel":21,"parts":9},"seventh":{"steel":14,"parts":8}}.get(id,{})

func arrival_time(id:String)->int:
	var days=D.TOWNS[id][4]
	return s.turn+2*ceili(days*(.6 if tech("F6") else .7 if tech("E4") else 1.))

func room_warning(id:String,q:Dictionary)->String:
	var supply=incoming(id)
	var returned={}
	var arrives=arrival_time(id)
	for entry in s.voyages:
		if entry.id==id:
			if entry.kind!="trade":return ""
			arrives=entry.at
	var span=arrives-s.turn-(float(s.live.minute)/720. if has_clock() else 0.)
	for item in supply:
		var pace={"water":q.water_prod-q.water_use-q.for_works,"food":q.food_prod-q.food_use,"parts":q.parts_rate/float(SHOP_SCALE),"steel":q.metal_rate/float(SHOP_SCALE),"coal":q.coal_prod-q.hot.burn-q.melt-q.gen}.get(item,0)
		var already=s.stock[item]+floori(pace*span)
		if item=="food":
			if s.turn<10 and arrives>=10:already+=25200
			if s.turn<24 and arrives>=24 and s.docket.second_train:already+=25200
		var missing_room=supply[item]+clampi(already,0,q.cap[item])-q.cap[item]
		if missing_room>0:returned[item]=missing_room
	if returned.size():return "照现在的收支，预计有 "+Words.price(returned)+" 放不下，得原车退回。"
	return ""

func arrived_trade(job:Dictionary) -> void:
	var to=job.id
	var item=D.TOWNS[to]
	if job.kind in ["trade","mutual"]:
		var full=incoming(to,job.kind)
		var capacity_now=capacity()
		var label=item[0]+("送来互助物资" if job.kind=="mutual" else "贸易到货")
		var received={}
		var surplus={}
		for key in full:
			var grant=mini(full[key],maxi(0,capacity_now[key]-s.stock[key])) if job.kind=="trade" or has_clock() else full[key]
			if grant>0:received[key]=grant
			if grant<full[key]:
				surplus[key]=full[key]-grant
				# The actual addition is posted by the normal voyage journal.
				# Show the rest on both sides without counting it as inventory.
				Book.post(s,key,label,full[key]-grant)
				Book.post(s,key,"仓库装不下，退回"+item[0],grant-full[key])
		reward(received)
		if job.kind=="trade":
			improve(to,5)
			if to=="seventh": note("account",true)
			else: improve("seventh",2)
		var report=item[0]+"送来 "+Words.price(full)+"。"
		if surplus.is_empty():report+="已经全部入库。"
		elif received.is_empty():report+="仓库已满，整车退回。"
		else:report+="收下 "+Words.price(received)+"，仓库装不下的 "+Words.price(surplus)+"已退回。"
		news(report,"north",true)
	elif job.kind=="aid":
		if to=="white":
			s.white.assisted=true
			s.white.hospital=true
			s.white.wood+=13
			s.white.parts+=4
			s.white.coal+=26
			s.white.late=0
		improve(to,10)
		change_trust(1)
		if to=="seventh":note("account",true)
		else:improve("seventh",3)
		news(item[0]+"收到了援助物资。"+("地下声望" if to=="seventh" else "当地信任")+"上升 10 点。","gate",true)
	elif job.kind=="reparation":
		improve(to,15)
		s.truce.erase(to)
		s.opponents.erase(to)
		news(item[0]+"同意恢复通行。","gate",true)
	s.deals[("last_"+to)]=s.turn
	pulse("train","cargo")

func region_tick() -> void:
	for key in s.exploring.keys():
		var op=s.exploring[key]
		if op.phase=="scout" and s.turn>=op.at:
			op.phase="report"
			issue("explore:"+key+":"+str(op.depart))
		elif op.phase=="return" and s.turn>=op.back:
			var before=s.stock.duplicate()
			complete_exploration(key,op.result)
			Book.record(s,before,D.FINDS[key][0]+"考察队带回")
			s.exploring.erase(key)
	for i in range(s.voyages.size()-1,-1,-1):
		var op=s.voyages[i]
		if op.at>s.turn: continue
		if sealed(): 
			op.at=D.REOPEN+1
			continue
		if "L" not in s.grid and at_work("rail")<2:
			op.at+=2
			if not op.get("delayed",false):
				op.delayed=true
				news("货车停在山外。给北站亮灯，或者给运输增派第二个工班。","north",true)
			continue
		if op.id in s.opponents and op.kind!="reparation":
			news(D.TOWNS[op.id][0]+"因地区冲突暂停履约。","gate",true)
			improve(op.id,-8)
		else:
			var before=s.stock.duplicate()
			arrived_trade(op)
			Book.record(s,before,D.TOWNS[op.id][0]+("送来互助物资" if op.kind=="mutual" else "贸易到货"))
		s.voyages.remove_at(i)
	station_receipts()
	if not s.conflict.is_empty() and s.turn>=s.conflict.due:
		var item=s.conflict
		issue("rule:"+item.id+":"+str(item.due))
	if s.pledges.get("due",-1)==s.turn and s.objections>0:
		news("安置复审到期，落选者提交了联名书。","hall",true)
		issue("appeal:"+str(s.turn))
	for place in s.territory:
		var v=s.territory[place]
		if not v.active: continue
		if s.turn>=D.REVIEW and v.served<v.total*0.75: v.broken=true
		if s.turn%60==0 and v.total>v.served:
			change_trust(-2)
			v.legitimacy-=4
			if v.legitimacy<=0:
				v.active=false
				v.broken=true
				news(D.TOWNS[place][0]+"的公共机构中断交接。管辖失效。","gate",true)

func exchange_issue(id:String,kind:String)->String:
	if not D.TOWNS.has(id):return "请先选一座聚落。"
	if sealed():return "山口封了，解冻前不能派车。"
	if not s.closure and id=="seventh":return "北站还联系不上第七城。可以先和地表各镇往来。"
	if s.rail<1:return "本季的车次用完了。下季再派车，或给北站增派人手。"
	if at_work("rail")<=0:return "去北站派 10 人接车。"
	if s.voyages.any(func(v):return v.id==id):return "上一车还没到，等对方签收再安排下一趟。"
	var last=s.deals.get("last_"+id,-100)
	if s.turn-last<24:return "刚完成交付。"+D.date(last+24)+"可以再签新约。"
	if id in s.opponents and kind!="reparation":return "双方还没恢复往来。先停战并赔偿。"
	if kind=="reparation" and s.conflict.get("id","")==id:return "停战后才能商谈赔偿。"
	if id in s.territory and s.territory[id].active:return "这里由回风镇管辖。物资调拨请到地区管辖页办理。"
	var cost=trade_cost(id,kind)
	if law("L08")==1 and s.stock.food-cost.get("food",0)<s.resident_total*6 and cost.get("food",0)>0:
		return "本地储备法要求留足本镇三天的口粮。"
	var bad=missing(cost)
	if bad!="":return bad+"。"
	if s.turn<D.SEAL and arrival_time(id)>=D.SEAL:return "来不及了。列车赶不上封山前的最后一班。"
	return ""

func launch_exchange(id:String,kind:String) -> String:
	var why=exchange_issue(id,kind)
	if why!="":return why
	var at=arrival_time(id)
	spend(trade_cost(id,kind))
	s.voyages.append({"id":id,"at":at,"kind":kind,"from":s.turn})
	news("已为"+D.TOWNS[id][0]+"留车。预计 "+D.date(at)+" 到站。","north")
	pulse("order")
	return ""

func trade_cost(id:String,kind:String) -> Dictionary:
	if kind=="reparation": return {"rail":1,"parts":8,"steel":20,"food":5000}
	if kind=="aid": return {"rail":1,"steel":9 if law("L06")==0 and id!="seventh" else 13,"parts":4,"coal":26}
	match id:
		"south": return {"rail":1,"parts":3,"steel":5}
		"grey": return {"rail":1,"food":5400,"parts":2}
		"white": return {"rail":1,"steel":7}
		"north": return {"rail":1,"coal":52,"food":3200}
	return {"rail":1,"food":4600,"coal":40}
func sponsor(id:String) -> String:
	if not s.closure: return "等联合政府宣布停收后，各镇才会决定委托谁去谈判。"
	if id not in D.CONTACTS or id in s.territory or id in s.opponents: return "这个聚落目前不能单独签委托。可以联系其他地表聚落。"
	if s.relations[id]<60: return "当地信任要达到 60 点。按约交货能多 5 点，送到援助物资能多 10 点。"
	if id in s.mandates: return "这个聚落已经签过委托书。"
	s.mandates[id]={"since":s.turn,"min":80,"allocated":0}
	remember("地表授权",D.TOWNS[id][0]+"推举你当代表，条件是至少给 80 席。","meeting")
	news(D.TOWNS[id][0]+"签署委托书。","hall",true)
	pulse("law")
	return ""

func partners() -> Array:
	var active=[]
	for key in s.mandates:
		if s.relations[key]>=45 and key not in s.opponents and key not in s.territory:
			active.append(key)
	return active

func allocation(rule:String) -> Dictionary:
	var list=["local"]+partners()
	if rule.begins_with("seats~"):
		var entries=rule.split("~")
		if entries.size()!=list.size()+1:return {}
		var written={}
		var count=0
		for i in range(1,entries.size()):
			var pair=entries[i].split(".")
			if pair.size()!=2 or pair[0] not in list or written.has(pair[0]):return {}
			var n=int(pair[1])
			if n<0 or n>1000 or str(n)!=pair[1]:return {}
			written[pair[0]]=n
			count+=n
		if count!=1000:return {}
		# Canonical partner order is independent of a restored dictionary's
		# storage order. The round can be replayed from the command alone.
		var exact={}
		for who in list:exact[who]=written[who]
		return exact
	if rule not in ["equal","priority","floor","work"]:return {}
	var weights=[]
	for id in list:
		var n=s.resident_total if id=="local" else maxi(0,D.TOWNS[id][3]-(s.white.moves if id=="white" else 0)-s.granted.get(id,0))
		match rule:
			"equal": weights.append(n)
			"work": weights.append(90 if id=="local" else 10+int(s.relations[id]/3.0))
			"priority": weights.append(900 if id=="local" else 25)
			"floor": weights.append(2 if id=="local" else 1)
	var total=0
	for n in weights: total+=n
	var left=1000
	var result={}
	var remainders=[]
	for i in range(list.size()):
		var n=weights[i]*1000
		result[list[i]]=int(n/maxi(1,total))
		left-=result[list[i]]
		remainders.append(n%maxi(1,total))
	while left>0:
		var idx=remainders.find(remainders.max())
		result[list[idx]]+=1
		remainders[idx]=-1
		left-=1
	return result

func seat_order(seats:Dictionary) -> String:
	var lines=PackedStringArray(["seats"])
	for who in ["local"]+partners():
		if not seats.has(who):return ""
		lines.append(who+"."+str(seats[who]))
	return "~".join(lines)

func waiting_abroad(who:String) -> int:
	if who=="local":return maxi(0,s.resident_total-s.right)
	return maxi(0,D.TOWNS[who][3]-(s.white.moves if who=="white" else 0)-s.granted.get(who,0))

func expected_objections(local:int) -> int:
	var left=s.objections+maxi(1,int((s.resident_total-local)/68))
	return maxi(0,left-12) if law("L12")==0 else left

func check_allocation(result:Dictionary)->String:
	if result.is_empty():return "请为本轮的每个聚落分配名额，合计一千席。"
	for who in result:
		if who=="local":continue
		if result[who]>waiting_abroad(who):return D.TOWNS[who][0]+"还有 %d 人在等，座位多分了 %d 个。"%[waiting_abroad(who),result[who]-waiting_abroad(who)]
		if result[who]<80 and flag("floor_guaranteed"):return "已经签过保底协议。"+D.TOWNS[who][0]+"还差 %d 席。"%(80-result[who])
	return ""

func meeting_failure() -> String:
	if not s.closure: return "联合政府尚未停收"
	if built("embassy")==0: return "建造联络公馆后方能接待代表"
	if partners().size()<2: return "需要至少两个独立地表聚落的委托"
	if s.standing<60: return "地下声望需达到 60"
	if not s.seventh_built: return "先完成第七城供水扩建试点"
	if sealed(): return "封山期间暂停签发"
	if s.rounds>=3: return "三批联合安置计划已签完"
	if D.clock(s.turn).season==s.notes.get("session",-1): return "下季可提交新方案"
	return missing({"steel":24,"parts":8,"rail":1})

func civic_round(rule:String) -> String:
	var why=meeting_failure()
	if why!="": return why
	var result=allocation(rule)
	why=check_allocation(result)
	if why!="":return why
	if rule.begins_with("seats~") and result.local>waiting_abroad("local"):return "本镇等车的人没有这么多。"
	spend({"steel":24,"parts":8,"rail":1})
	s.quota_policy=rule
	s.rounds+=1
	s.notes["session"]=D.clock(s.turn).season
	var loss=0
	for town in result:
		if town=="local": continue
		var m=s.mandates[town]
		m.allocated+=result[town]
		s.granted[town]=s.granted.get(town,0)+result[town]
		if result[town]<m.min:
			loss+=1
			improve(town,-25)
		else:
			improve(town,4)
		var n=result[town]
		var eta=2*D.TOWNS[town][4]
		s.services.partners_out.append({"from":town,"round":s.rounds,"count":n,"depart":s.turn+4,"at":s.turn+4+eta,"left":false,"waiting":false})
	s.offered+=result.local
	s.right+=result.local
	s.objections=expected_objections(result.local)
	if law("L12")==1: change_trust(3)
	s.pledges["due"]=s.turn+60
	if loss>0: improve("seventh",-12)
	change_trust(-clampi(int(s.objections/10),1,8))
	var distribution=[]
	for town in result:
		distribution.append(("回风镇" if town=="local" else D.TOWNS[town][0])+" %d 席"%result[town])
	var promise="各镇都拿到了托付给我们的最低份额。" if loss==0 else "有 %d 个镇没拿到当初约定的份额。"%loss
	remember("一千个名额","、".join(distribution)+"。"+promise,"meeting")
	issue("petition:"+str(s.rounds))
	if s.rounds==1 and result.local>600: issue("summit_debt")
	pulse("treaty")
	return ""

func dispatch_seats(batch:int) -> String:
	if sealed(): return "封山后不能跨山发车"
	if "L" not in s.grid: return "请先给北站灯送电，等站台亮灯再发车。"
	if s.rail<=0 or at_work("rail")==0: return "需要一班运输人员和一个可用车次"
	if s.right<=0: return "还没有已批准、尚未使用的名额"
	if s.turn<D.SEAL and s.turn+8>=D.SEAL: return "赶不上末班车"
	var seats=mini(s.right,mini(batch,240))
	var list=candidates(seats)
	if list.is_empty(): return "剩下的席位坐不下一整户人家"
	var sent=board(list,"treaty",8)
	s.right-=sent
	s.rail-=1
	rebalance()
	return ""

func agenda(task:String) -> String:
	if not s.closure: return "停收公告发布后，才能提上议程。"
	var cost={}
	match task:
		"inspect": cost={"steel":4,"food":1500}
		"share": cost={"food":3800,"parts":4}
		"expand": cost={"steel":36,"parts":14,"rail":1}
		"filter": cost={"steel":12,"parts":4}
		"objection": cost={"food":6500,"steel":11}
		"callup": cost={"coal":80,"steel":19,"parts":6}
		"standdown": cost={"food":2600}
		_: return "没有这个提案"
	var m=missing(cost)
	if m!="": return m
	match task:
		"inspect":
			if flag("account"): return "水账已交付"
			note("account")
			issue("audit")
		"share":
			if not flag("account"): return "先取得原始配给单"
			if s.voluntary or s.seventh_built: return "已经办完让渡手续。"
			if s.standing<45: return "地下声望至少为 45，还得安抚居民。"
			s.voluntary=true
			issue("water_turn")
			improve("seventh",6)
			news("120 名居民同意减少配额。新增 24 个实际空位。","signal",true)
		"filter":
			if not filter_available():return "只有在居民退还配额后、扩建完成前，才能启用一次备用机。"
			note("filter_running")
			var current=quota_data()
			var report="备用净水机开了，日供增加十五份。今天排在最后的人也领齐了。"
			annotate("withdraw","水厂维修班",report)
			annotate("water_turn","水厂维修班",report)
			news("净水机已接入。今日可供 %d 份，尚可安顿 %d 人。"%[current.daily,current.free],"signal",true)
			remember("把杯子接满","第七城维修班重新启用了旧净水机，将每天十五份水补回水账。","water")
		"expand":
			if not flag("account") or s.standing<50: return "需取得水账，地下声望至少 50"
			if s.seventh_built or flag("water_works"): return "扩建工程已经提交"
			if sealed(): return "封山期间无法施工"
			note("water_works")
			s.notes["works_due"]=s.turn+94
			news("第七城扩建预定于 "+D.date(s.turn+94)+" 完工。","signal",true)
		"objection":
			if s.objections<=0 and s.at_school.is_empty(): return "目前没有申诉"
			s.objections=maxi(0,s.objections-32-12*built("dorm"))
			change_trust(5)
			news("安置申诉复核完毕，仍有 %d 户等待。"%s.objections,"hall")
		"callup":
			if built("foundry")==0: return "先建军工厂"
			if s.callup>=3: return "已达最高动员规模"
			s.callup+=1
			s.security+=18
			rebalance()
			change_trust(-3)
		"standdown":
			if s.callup<=0: return "没有动员工班"
			if not s.conflict.is_empty(): return "应先停战"
			s.callup-=1
			change_trust(4)
	spend(cost)
	pulse("order")
	return ""

func war_price(mode:String) -> Dictionary:
	match mode:
		"peace": return {"food":4000,"parts":5}
		"relief": return {"coal":120,"food":8400,"steel":12}
		"requisition": return {"coal":45,"steel":10,"rail":1}
	return {"coal":176,"steel":31,"parts":10,"rail":2}

func region_order(id:String,mode:String) -> String:
	if not D.TOWNS.has(id): return "地区不存在"
	if not s.closure or sealed(): return "当前边界状态不允许这项行动"
	var cost=war_price(mode)
	var msg=missing(cost)
	if msg!="": return msg
	if mode=="relief":
		if id not in s.territory: return "没有管辖权"
		var v=s.territory[id]
		if v.served==v.total and v.active: return "住户已经全部安置"
		v.served=mini(v.total,v.served+ceili(v.total*0.35))
		v.legitimacy=mini(100,v.legitimacy+28)
		v.active=true
		if s.turn<D.REVIEW: v.broken=false
		change_trust(2)
		news("接管辖区已有 %d / %d 人获供养。"%[v.served,v.total],"hall",true)
	elif mode=="peace":
		if s.conflict.get("id","")!=id: return "未与此地交战"
		s.truce[id]=s.turn
		s.conflict.clear()
		news("双方同意停战。完成赔偿可重新缔约。","gate",true)
	else:
		if built("foundry")==0 or s.callup<=0: return "需要军工厂和动员预算"
		if id in s.territory: return "已经接管该地区"
		if not s.conflict.is_empty(): return "另有地区冲突等待处置"
		if s.security<30: return "地区议会要求组织能力至少 30"
		if s.turn<D.SEAL and s.turn+60>=D.SEAL: return "封山临近，列车无法返程"
		var date=s.turn+(14 if mode=="requisition" else 56)
		s.conflict={"id":id,"mode":mode,"due":date,"start":s.turn,"effort":s.security}
		if id not in s.opponents: s.opponents.append(id)
		s.mandates.erase(id)
		improve(id,-30)
		improve("seventh",-15)
		change_trust(-8)
		remember("地区冲突","议会批准对"+D.TOWNS[id][0]+"的行动。已中止当地运输合同。","embers")
		news("本镇进入冲突状态，届时须核对伤亡与安置责任。","gate",true)
		pulse("march")
	spend(cost)
	return ""

func resolve_war(id:String,option:int) -> void:
	if s.conflict.get("id","")!=id: return
	var region=D.TOWNS[id]
	var kind=s.conflict.mode
	var strength=s.conflict.effort
	s.conflict.clear()
	if option==1:
		s.truce[id]=s.turn
		change_trust(2)
		return
	losses(3+roll(104,8)+(9 if id=="seventh" else 0),"地区冲突")
	s.security=maxi(0,s.security-15)
	if kind=="requisition":
		var given={"coal":105,"steel":42,"parts":18}
		if not s.supplied.has(id): s.supplied[id]={"coal":270,"steel":120,"parts":53}
		for key in given:
			given[key]=mini(s.supplied[id][key],given[key])
			s.supplied[id][key]-=given[key]
		reward(given)
		news("掠夺来的物资已经入账。"+delta_text(given)+"当地仍由原来的机构管辖。","gate",true)
		return
	var obstacle=78 if id=="seventh" else 49
	if strength<obstacle:
		change_trust(-5)
		s.truce[id]=s.turn
		news("地区冲突未取得管辖。征调停止，居民要求追责。","hall",true)
		return
	var count=maxi(0,region[3]-(s.services.first_known if id=="seventh" else s.services.people_left.get(id,0)))
	if count==0:
		news("对方居民均已迁出，空置地块未计入管辖。","gate",true)
		return
	s.territory[id]={"total":count,"served":floori(count*(0.56+bonus("citizen")*0.01)),"legitimacy":52,"active":true,"broken":s.turn>=D.REVIEW,"since":s.turn}
	s.outlying+=count
	remember("接管 · "+region[0],"登记原住民 %d 人。补齐供给之前，当地仍有近一半人缺少保障。"%count,"under" if id=="seventh" else "embers")
	issue("signed:"+id)
	pulse("law")

func region_season() -> void:
	s.rail_limit=new_trips()
	s.rail=s.rail_limit
	s.security=mini(100,s.security+built("foundry")*s.callup*7)
	if s.callup>0:
		var c=s.callup
		Book.post(s,"steel","本季动员开支",-mini(s.stock.steel,3*c))
		Book.post(s,"parts","本季动员开支",-mini(s.stock.parts,c))
		s.stock.steel=maxi(0,s.stock.steel-3*c)
		s.stock.parts=maxi(0,s.stock.parts-c)
		if built("foundry")>0 and c>=2: change_trust(-1)
	for place in s.territory:
		var v=s.territory[place]
		if not v.active: continue
		var owing=ceili(v.total/150.0)+bonus("district_upkeep")
		if s.stock.steel>=owing:
			s.stock.steel-=owing
			Book.post(s,"steel",D.TOWNS[place][0]+"公共设施维护",-owing)
		else:
			v.served=maxi(0,v.served-int(v.total*0.11))
			news("未能按季交付建材，"+D.TOWNS[place][0]+"的供给中断。","gate",true)
	if s.objections>0 and s.turn>s.pledges.get("due",D.END):
		change_trust(-mini(6,ceili(s.objections/12.0)))
