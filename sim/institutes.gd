extends "res://sim/studies.gd"

func planned(kind:String) -> int:
	var n=0
	for task in s.construction:
		if task.id==kind: n+=1
	return n

func on_lot(site:String) -> Variant:
	return s.budget.get(site,"")

func plot_bonus(site:int) -> String:
	match land(site):
		"rail":return "靠近铁路，工期缩短两成"
		"coal":return "靠近煤场，能省 3 份建材"
		"river":return "临河的水池每 12 小时多收集 180 份净水"
		"sun":return "向阳的温室每 12 小时最多多收 160 份粮"
		"town":return "建在街区里，能帮住宅挡风"
	return ""

const PLACE_PLOT=preload("res://world/valley.gd")
func works_order(id:String,site:=-1) -> Dictionary:
	var plant=D.PLANTS.has(id)
	var r=D.PLANTS.get(id,D.REPAIRS.get(id))
	if r==null: return {"why":"没有这个工程。"}
	var condition=r[4]
	var days=r[3]
	if flag("maintenance_discount") and id in ["manual","maintenance"]: days=maxi(1,days-2)
	var ratio=1.0
	var material=r[1]
	var zone=-1
	if plant and site>=0 and site<32:
		var parts_plan=Link.estimate(site,id,s.services.get("next_link",-1))
		zone=parts_plan.zone
		material+=parts_plan.extra
		days+=parts_plan.extra
		var benefit=land(site)
		if benefit=="rail": days=ceili(days*0.8)
		if benefit=="coal": material-=3
	var cost={"steel":material,"parts":r[2]}
	var why=""
	if not condition.is_empty() and not tech(condition): why="需先完成"+D.TECH[condition][0]
	elif plant and site>=0 and (site>=32 or s.budget.has(str(site)) or s.construction.any(func(j):return j.site==site)): why="地块已占用"
	elif plant and built(id)+planned(id)>=r[6]: why="已达到建设上限"
	elif not plant and (planned(id)>0 or (fixed(id) and not id in ["maintenance","lit","manual"])): why="已完成或正在施工"
	elif id=="maintenance" and s.wear<80: why="机组无需检修"
	elif id=="manual" and not flag("frozen"): why="进水栅未结冰"
	elif id=="lit" and not s.school_use: why="校舍空闲"
	elif id=="lit" and s.at_school.size()>0 and new_beds()<s.at_school.size()*4: why="得先补足正式住房。"
	elif free_crew()<1: why="现在没有空闲工程队。可以调整排班，或等他们干完。"
	else: why=missing(cost)
	return {"id":id,"site":site,"title":r[0],"cost":cost,"duration":days,"zone":zone,"left":days,"why":why,"plant":plant,"where":"site_"+str(site) if plant else r[6]}

func build_order(id:String,site:=-1) -> String:
	var work=works_order(id,site)
	if work.why!="": return work.why
	if work.plant and site<0: return "先在地图上选择地块"
	spend(work.cost)
	s.construction.append(work)
	if work.plant:s.services.next_link=-1
	news(work.title+"已安排。工程队到场后需要"+duration_text(work.left*720)+"。",work.where)
	pulse("build")
	return ""

func cancel_order(i:int) -> String:
	if i<0 or i>=s.construction.size(): return "工程已结束"
	var order=s.construction[i]
	for key in order.cost: s.stock[key]+=floori(float(order.cost[key])*(1.-work_ratio(order))+.000001)
	s.construction.remove_at(i)
	news(order.title+"撤单，退回尚未投入施工的材料。",order.where)
	return ""

func finish_order(work:Dictionary) -> void:
	var id=work.id
	if work.plant:
		var i=work.site
		s.plants[id]=built(id)+1
		s.budget[str(i)]=id
		s.demand_links[str(i)]=work.get("zone",Link.district(i))
		rebuild_links()
		if id=="pit":
			s.strata.stock+=12300
			s.strata.low=false
			s.strata.critical=false
			s.strata.empty=false
			s.strata.reserve_log.append([s.turn,"新建联合煤场",12300])
		if id=="farm" and land(i)=="sun": boost("ration",160)
		if id=="water" and land(i)=="river": boost("pump",180)
		var x=PLACE_PLOT.SITES[i][0]
		boost("wall"+str(0 if x< -20 else 2 if x>45 else 1),1)
		if id=="embassy": improve("seventh",3)
		if id=="dorm": change_trust(3)
	else:
		s.repairs[id]=s.turn
		match id:
			"generator": pulse("power")
			"maintenance": s.wear=0
			"manual": note("frozen",false)
			"lit":
				s.school_use=false
				for who in s.at_school:
					record_certificate(who,"过渡安置",365,"新建职工住宅")
				s.at_school.clear()
	news(work.title+"完工。",work.where,true)
	pulse("done")

func advance_building() -> void:
	var nr=mini(s.construction.size(),s.jobs.build)
	for i in range(nr-1,-1,-1):
		var task=s.construction[i]
		task.left-=1
		if task.left<=0:
			s.construction.remove_at(i)
			finish_order(task)

const SPECIALTIES={"A6":"springs","B6":"college","C6":"college","D6":"seeds","E6":"college","F6":"seeds"}
func available_tutor(key:String) -> bool:
	var mentor=s.mentors.get(key,{})
	if not mentor.get("here",false):return false
	var mode=mentor.get("method","本地聘任")
	if mode=="两地合办":return "south" not in s.opponents and s.relations.south>=35
	if mode=="异地进修":return not sealed() and at_work("rail")>0
	return not mentor.has("home") or employed(s.homes[mentor.home].members[0])

func master_available(id:String) -> bool:
	if s.grads.has(id) and employed(s.grads[id]):return true
	return available_tutor(id)

func trial_block(id:String) -> String:
	var r=D.TECH.get(id)
	if r==null:return "请先选一项技术。"
	if tech(id):return "这项技术已经能用了。"
	if not study_complete(id):return "研究还没做完。研究结束后才能试制。"
	for p in r[2]:
		if not tech(p):return "先完成「"+D.TECH[p][0]+"」的试制。"
	if free_crew()<1:return "需要一组空闲的工程队。等工地完工，或再调 10 人去工程队。"
	if id in SPECIALTIES and not master_available(SPECIALTIES[id]):
		var site=SPECIALTIES[id]
		return "缺少"+D.FINDS[site][5]+"导师。去"+D.FINDS[site][0]+"找人，或让本地毕业生接手。"
	var lack=missing(tech_cost(id))
	return lack+"。" if not lack.is_empty() else ""

func verify_tech(id:String) -> String:
	var problem=trial_block(id)
	if problem!="":return problem
	var r=D.TECH[id]
	spend(tech_cost(id))
	s.known[id]=s.turn
	s.theory.erase(id)
	if s.services.has("study_ticks"):s.services.study_ticks.erase(id)
	match id:
		"C4":issue("pumps")
		"B6":boost("factory",1)
		"A1":note("wired")
		"D1":s.corn=true
		"A5":note("thermal")
	if id.right(1) in ["5","6"]:
		remember(r[0]+"试制成功",r[3],"works")
	pulse("research")
	news(r[0]+"试制成功。"+r[3],"lab",true)
	update_studies()
	return ""

func check_trials(report:=false)->bool:
	if s.study_auto.is_empty():return false
	var changed=false
	for id in ready_trials():
		if s.services.get("manual_trials",false):
			if report:news("「"+D.TECH[id][0]+"」研究完成。到科研页安排试制。","lab",true)
			continue
		var before=s.stock.duplicate()
		var problem=verify_tech(id)
		if problem=="":
			Book.record(s,before,"试制"+D.TECH[id][0])
			changed=true
		elif report:news(D.TECH[id][0]+"还没能试制。"+problem,"lab",true)
	if changed and s.study_auto.is_empty():news("试验所的课题都做完了。可以安排下一项研究。","lab",true)
	return changed

func research_season() -> void:
	update_studies()
	if not s.training.is_empty() and law("L04")==0:
		Book.post(s,"food","学徒本季伙食",-mini(s.stock.food,900))
		s.stock.food=maxi(0,s.stock.food-900)
	# Historic chapter logs without a town clock still use their seasonal rules.
	if not has_clock():
		var projects=s.studies.duplicate()
		for i in projects.size():
			var id=projects[i]
			var r=D.TECH[id]
			s.theory[id]=mini(r[1],s.theory.get(id,0)+study_speed(i))
			if s.theory[id]>=r[1]:
				var problem=verify_tech(id)
				if problem!="":news(r[0]+"还没能试制。"+problem,"lab",true)
	if tech("B6"):
		reward({"steel":22,"parts":11})
		Book.post(s,"steel","工业母厂交货",22)
		Book.post(s,"parts","工业母厂交货",11)
	if tech("F2"):
		reward({"steel":8,"parts":3})
		Book.post(s,"steel","回收队带回旧料",8)
		Book.post(s,"parts","回收队带回零件",3)
	update_studies()

func teach(branch:String) -> String:
	if not branch in ["heat","water","food","rail","college","springs","seeds"]: return "没有这个专业"
	if branch in s.training or branch in s.grads: return "已有班级或已完成带教"
	if s.school_use and law("L04")!=0: return "先恢复校舍，或通过带薪学徒法"
	if branch in D.FINDS:
		if built("lab")==0: return "需要一所分院安置师生"
		if branch not in s.mentors: return "先考察"+D.FINDS[branch][0]+"，取得专业档案和导师"
		if not available_tutor(branch):return "带教中断了。检查导师、交通和协作条件。"
	elif s.handover.get(branch,false): return "已有人接班"
	var limit=1+built("lab")+int(law("L04")==1)+bonus("lesson_slots")
	if s.training.size()>=limit: return "教师已经排满，分院或技校可以多开平行班"
	var method=s.mentors.get(branch,{}).get("method","本地聘任")
	var cost={"steel":5,"parts":3}
	if method=="异地进修":
		cost["rail"]=1
		cost["food"]=2400
	if method=="两地合办":cost["steel"]=3
	var why=missing(cost)
	if why!="": return why
	var idx=-1
	for p in range(24,s.register.size(),4):
		if employed(p) and age(p)<52 and p not in s.apprentices:
			idx=p
			break
	if idx<0: return "没有可用的学徒"
	spend(cost)
	s.training[branch]=[3 if method!="本地聘任" else 2,idx]
	s.apprentices.append(idx)
	var teacher=s.mentors.get(branch,{}).get("name","本镇师傅")
	detail(s.register[idx][0],person_name(idx)+"跟随"+teacher+"学习"+DUTY[branch]+"。")
	remember("带教 · "+DUTY[branch],teacher+"登记学员"+person_name(idx)+"。"+method+"，预计 %d 季。"%s.training[branch][0],"archive")
	pulse("order")
	return ""

const DUTY={"heat":"司炉","water":"泵站","food":"农务","rail":"调度","college":"低温材料","springs":"深层能源","seeds":"受控农业"}
func graduate() -> void:
	for key in s.training.keys():
		if s.school_use and law("L04")!=0: continue
		if key in D.FINDS and not available_tutor(key):
			if not s.mentors[key].get("warned",false):
				news(DUTY[key]+"导师不在岗，试岗顺延。可重访原址或恢复合作。","school",true)
				s.mentors[key]["warned"]=true
			continue
		var who=s.training[key][1]
		if not employed(who):
			s.training.erase(key)
			news(person_name(who)+"离开了试岗，得另排接班。","school",true)
			continue
		s.training[key][0]-=1
		if s.training[key][0]>0: continue
		s.grads[key]=who
		s.trained+=1
		s.register[who][2]=DUTY[key]+"技师"
		if key in s.handover: s.handover[key]=true
		s.training.erase(key)
		var line=person_name(who)+"通过"+DUTY[key]+"试岗。"
		detail(s.register[who][0],line)
		news(line,"school",true)
		if key=="heat" and s.worker_loss>0 and int(s.notes.get("bridge_seasons",0))==0:s.worker_loss=0
	for key in s.grads.keys():
		if not employed(s.grads[key]):
			s.grads.erase(key)
			if key in s.handover: s.handover[key]=false
			news(DUTY[key]+"技师离岗，接班人出现空缺。","school",true)

func open_law(id:String) -> bool:
	return D.LAWS.has(id) and (D.clock(s.turn).year>=D.LAW_YEAR[int(id.right(2))-1] or (id=="L09" and tech("C4")))

const VOTE=preload("res://data/voices.gd")

# Reserve all sitting members before looking up a substitute. The old
# roster may hold a retired, absent or under-age original specialist.
# Resolving the same seats in order guarantees one vote per resident.
func council_members()->Array:
	var chosen=VOTE.IDS.duplicate()
	for i in chosen.size():
		var id=chosen[i]
		if employed(id):continue
		var zone=VOTE.DISTRICTS[i]
		chosen[i]=-1
		for j in 110:
			var k=posmod(id+33+i*449+j*53,s.register.size())
			if k in chosen or not employed(k):continue
			if home_for_person(k).zone==zone:
				chosen[i]=k
				break
	return chosen

func delegate_index(i:int) -> int:
	return council_members()[i]

func vote_info(id:String,side:int) -> Array:
	var voices=[]
	var votes=VOTE.BASE[id]
	var args=VOTE.DEBATE[id]
	var chamber=bonus("forum")-1
	var popularity=clampi(int((s.trust-47)/16.),-2,2)
	var stance=side if side>=0 else (1 if law(id)==0 else 0)
	var council=council_members()
	for i in 9:
		var speaker=council[i]
		var group=VOTE.PROFILES[i]
		var complaint=""
		var adjustment=0
		if i<3 and s.cold[i]>0: complaint="本街失温，需先补热";adjustment=-2
		if i==3 and s.stock.coal<120:complaint="要求先把煤仓补足。";adjustment=-1
		if i==4 and s.jobs.shop==0:complaint="机修厂没有工班";adjustment=-2
		if i==5 and s.rail==0:complaint="没有剩余车次";adjustment=-1
		if i==6 and s.school_use and id!="L04":complaint="等候学校复课";adjustment=-2
		if i==7 and s.sick>s.clinic:complaint="诊所已住满";adjustment=-2
		if i==8 and s.thirst>0:complaint="水厂仍在断供";adjustment=-2
		var score=votes[i]*(1 if stance==0 else -1)+popularity+adjustment
		var consulted=chamber>=0 and i in VOTE.TRADEOFFS[chamber][3]
		if consulted: score+=3
		var yea=score>0 or (score==0 and (i+int(id.right(2))+s.hearings.size())%2==0)
		var why=args[stance] if yea else args[stance+2]
		if consulted: why="补偿已发放" if yea else "仍有保留意见"
		if complaint!="" and not yea: why=complaint
		if speaker<0: yea=false;why="本席空缺"
		voices.append([person_name(speaker) if speaker>=0 else "空席",group[1],yea,why,speaker,group[2] if speaker==VOTE.IDS[i] else "由本街在岗代表接任。此前的约定继续有效。"])
	return voices

func arrange_hearing(which:int) -> String:
	if which<0 or which>=VOTE.TRADEOFFS.size(): return "没有这项会前安排"
	if bonus("forum")>0: return "会前条件已登记"
	if s.vote_season==D.clock(s.turn).season:return "本季表决已结束"
	var proposition=VOTE.TRADEOFFS[which]
	var need=missing(proposition[2])
	if need!="":return need
	spend(proposition[2])
	s.counters.forum=which+1
	remember("听证 · "+proposition[0],proposition[1],"meeting")
	return ""

func enact(id:String,side:int) -> String:
	if not open_law(id): return "议题还未开放"
	if side< -1 or side>1 or law(id)==side: return "此项已经生效"
	var season=D.clock(s.turn).season
	if season==s.vote_season: return "本季议会已经表决"
	var votes=vote_info(id,side)
	var count=votes.filter(func(v):return v[2]).size()
	s.vote_season=season
	s.counters["forum"]=0
	var label=D.LAWS[id][1+2*side] if side>=0 else "废除"+D.LAWS[id][0]+"旧法"
	s.hearings.append([s.turn,id,side,votes,count])
	if count<5:
		change_trust(-1)
		news(label+"仅获 %d 票。下季可再提案。"%count,"hall",true)
		pulse("reject")
		return ""
	if side>=0: s.laws[id]=side
	else: s.laws.erase(id)
	if id=="L01" and side>=0: allocate_house(side)
	if id=="L03" and side==0: s.corn=true
	if id=="L08" and side==0:
		for town in D.CONTACTS: improve(town,2)
	if id=="L09" and side==1: s.worker_loss=0
	if id=="L12" and side==0: s.objections=maxi(0,s.objections-8)
	if id=="L06" and side==0:
		improve("north",4)
		improve("grey",4)
	if id=="L07":
		s.set_power=(["P","L","M","G","V"] if side==0 else ["M","P","G","V","L"]).slice(0,maxi(2,circuit_limit()))
	remember(label,"公议厅以 %d 票通过。已有证件按原期限执行。"%count,"meeting")
	news("%d / 9 票通过  ·  "%count+label,"hall",true)
	pulse("law")
	return ""

func emergency_order(id:String) -> String:
	if s.decree_until>s.turn: return "紧急令尚在执行"
	if id not in ["relief","repair","night"]: return "没有此类紧急令"
	if s.trust<13: return "公信不足 13 点，议会拒绝授权"
	if s.turn<int(s.notes.get("cooldown",0)): return "上次补偿尚在复审"
	if id=="relief":
		if s.school_use: return "学校已经接纳居民"
		s.school_use=true
		for i in range(21,66):
			if s.homes[i].status=="local":
				s.at_school.append(i)
				record_certificate(i,"临时安置令",60,"学校临时宿舍")
	elif id=="repair":
		s.wear=0
		note("frozen",false)
	elif id=="night":
		s.teams_base+=2
	s.emergency=id
	s.decree_until=s.turn+60
	note("cooldown",s.turn+180)
	change_trust(-6)
	remember("宣布紧急令",{"relief":"学校临时接纳失温住户","repair":"征调人手检修，清除冰塞。","night":"各工班同意短期加班"}[id]+"，期限 30 天。","meeting")
	return ""


func shortage_reason(h:Dictionary,zone:=-1,coal:=-1)->Array:
	# Use the actual limiting component of each district's heat balance.
	# The map, supply ledger, forecast and task board all read the same answer.
	var z=zone if zone>=0 else h.short.find(h.short.max())
	if z<0 or h.short[z]<=0:return []
	var title=D.DISTRICT_NAMES[z]
	var cap=maxi(0,h.max[z]-h.loss[z])
	var title_line="%s还缺 %d 份热"%[title,h.short[z]]
	var detail="每半天要 %d 份，管路最多送到 %d 份。"%[h.need[z],cap]
	if h.need[z]>cap and h.received[z]>=cap:
		if z==0 and not fixed("bypass"):
			if planned("bypass")>0:return [title_line,detail+"旁路在施工，先调低本街的供暖目标。","看旁路工期","page:works",""]
			return [title_line,detail+"给西口街再铺一条管，能多送 6 份热。","查看旧支管","inspect:pipe","do:repair:bypass"]
		if fixed("jacket"):
			return [title_line,detail+"先调低这条街的温度，或把工厂改接到别处。","调节阀门","page:supply:5","do:setpoint:"+str(z)+":-2"]
		if planned("jacket")>0:return [title_line,detail+"管网正在更换，等工程完工再查供热。","看更换进度","page:works",""]
		if not tech("C2"):return [title_line,detail+"先研究保温干管，每条街都能多送 2 份热。","研究保温干管","research:C2","do:course:C2"]
		return [title_line,detail+"更换三街管网，每条街还能多送 5 份热。","查看管网工程","inspect:"+D.ZONES[z],"do:repair:jacket"]
	var team=workers_here("boiler")
	if team==0:
		for crew in crew_at("boiler"):
			if not crew.trip.is_empty():return [title_line,"下一组司炉工还要 "+duration_text(maxi(0,crew.eta-time_now()))+" 才能到岗。先把余热分给最冷的街区。","看司炉工","inspect:boiler",""]
		return [title_line,"炉边没人。点一号锅炉房，派 10 人去烧炉，到岗后才能恢复供热。","调派司炉工","inspect:boiler","workforce:boiler"]
	if coal==0 and h.limit>h.burn*(4+int(tech("B4"))):
		return [title_line,"存煤用完了。先用 15 份旧建材换 107 份煤，再给煤场增派工人。","应急补煤","relief:heat","do:relieve:heat"]
	if h.limit<=38+14*operating("plant")+bonus("reserve_boiler")+6*(team-1)-2 and s.wear>1600 and planned("maintenance")==0:
		return [title_line,"锅炉用久了，烧同样多的煤也供不出足够的热。留一支工程队检修机组。","去检修机组","inspect:boiler","do:repair:maintenance"]
	if crew_at("boiler").size()<office_limit("boiler"):
		var more="do:assign:boiler:1" if team_total()<max_teams() and s.jobs.heat<D.JOBS.heat[2] else "workforce:boiler"
		return [title_line,"热源供不上。再派 10 人去锅炉房，每半天能多供 6 份热。也可以先调整供热顺序。","去锅炉房","inspect:boiler",more]
	return [title_line,"锅炉已经满负荷。先给最冷的街区送暖，或建热电分厂补足热量。","调整分区阀门","page:supply:5","do:serve::"+str(z)]
