extends "res://camp/chamber.gd"
const Q=preload("res://data/docket.gd")
const TICK=10000

func train_limit()->int:
	return 3+int(c.flags.get("relief_train",false))+int(c.flags.get("sidetrack",false))+2*int(c.flags.get("spares",false))+2*int(c.flags.get("cars",false) and D.clock(c.shift).season==76)+mini(3,working_kind("yard"))+int(researched("E2"))+int(researched("E3"))+2*int(researched("E5"))+int(milestone("car") and c.routes.values().any(func(r):return r.grade==2))

func has_room()->bool:
	return s.complete and not s.ended and c.shift<D.END

func staff_count(kind:String)->int:
	var n=0
	for b in s.buildings.values():
		if b.kind==kind and b.enabled and arrived(b.id)>0:n+=1
	return n

func lab_seats()->int:
	return staff_count("lab")

func research_rate(stations:int)->float:
	if stations<1:return 0.
	return (2.-pow(.5,stations-1))*(2. if "lab" in running_power else 1.)

func lab_status(id:String)->String:
	if id not in s.buildings or not s.buildings[id].enabled:return "已停用"
	var scientist=lab_contract(id,is_day())
	if scientist.is_empty():return "待招募"
	if scientist.time_off>s.time:return "休养中"
	if scientist.field:return "外出中"
	if not arrived(id):return "交班中" if scientist.stage=="walk" and scientist.order==id else "待到岗"
	if not c.queue.size():return "带教中" if c.classroom.size() else "待选题"
	var first=c.queue.front()
	if c.theory.get(first,0)>=D.TECH[first][1]*TICK:
		return "等试制" if institute_issue(first) else "试制中"
	return "在研"

func research_pause(id:String)->String:
	if not count_kind("lab"):return "待建站"
	if not lab_seats():
		var hired=lab_contract("",is_day())
		if hired.is_empty():return "缺研究员"
		return lab_status(hired.contract)
	if c.theory.get(id,0)>=D.TECH[id][1]*TICK:
		if not working_kind("mill"):return "等机修厂"
		if c.tests.get(id,0)==0 and missing(pilot_cost(id)):return "等材料"
		return "等条件"
	return "等前置"

func lab_issue()->String:
	if not count_kind("lab"):return "还没有科研站。先建一座，再从工程师中招募研究员。"
	if lab_seats()>0:return ""
	var person=lab_contract("",is_day())
	var shift="白班" if is_day() else "夜班"
	if person.is_empty():return shift+"还没聘研究员。打开「招募与培养」，选一个空缺的班次。"
	match lab_status(person.contract):
		"已停用":return shift+"已经聘人，科研站却停了。点击「定位」，再点「恢复值班」。"
		"休养中":return "当班研究员正在休养。可以等他复工，或调回后改聘同事。"
		"外出中":return "当班研究员还在镇外，回来后会接着做。"
		"交班中":return "研究员在去科研站的路上，到站就会接着做。"
	return shift+"研究员还在交接手头的工作，到岗后恢复研究。"

func research_summary()->String:
	var issue=lab_issue()
	if issue:return issue
	if not c.queue.size():return "没有安排课题。选一项技术，加入研究计划。"
	var id=c.queue[0]
	var need=D.TECH[id][1]*TICK
	if c.theory.get(id,0)<need:
		return "%s   %.1f%%   ·   研究速度 %.1f%%"%[D.TECH[id][0],100.*c.theory.get(id,0)/need,100.*research_rate(lab_seats())]
	return D.TECH[id][0]+"   "+(institute_issue(id) if institute_issue(id) else "试制 %.1f%%"%(100.*c.tests.get(id,0)/(2*int(id.right(1)))))

func research_time(id:String)->String:
	if id in c.tech:return "已投产"
	if c.queue.is_empty() or c.queue[0]!=id:return "等待排期" if not id in c.queue else "排在第 %d 项"%(1+c.queue.find(id))
	var speed=research_rate(lab_seats())
	if speed<=0:return "等待研究员到岗"
	var need=D.TECH[id][1]*TICK
	if c.theory.get(id,0)>=need:
		return "试制还需 "+R.hours(ceili(720.*(2*int(id.right(1))-c.tests.get(id,0))))
	var left=maxf(0.,need-c.theory.get(id,0)-c.flags.get("credit",0))
	return "按当前速度，约 %d 天画完图纸"%maxi(1,ceili(91.25*left/(TICK*speed)))

func teach_seats()->int:
	return mini(3,staff_count("lab")+int(statute("L04")==2 and working_kind("lab")>0))

func research_list(key:String)->Array:
	var needed=[]
	if key in D.TECH:D.prerequisites(key,c.tech,needed)
	return needed

func study_plan(key:String)->String:
	if s.ended or c.shift>=D.END:return "交班已经结束，只能查阅研究记录。"
	if not has_room():return "先让机修厂交出第一箱零件，安顿好居民。"
	if not key in D.TECH:return "没有找到这项研究。"
	if key in c.tech:return "这项试制已经通过了。"
	if key in c.plans:
		c.plans.erase(key)
	else:c.plans[key]=s.time
	return update_order(key)

func prioritize(key:String)->String:
	if not key in D.TECH or researched(key):return "先选一个未完成的课题。"
	var next={key:s.time}
	next.merge(c.plans)
	c.plans=next
	return update_order(key)

func update_order(key:String)->String:
	c.queue.clear()
	for goal in c.plans:
		for id in research_list(goal):
			if not id in c.queue:c.queue.append(id)
	stamp("study",key)
	for id in c.research.keys():
		if not id in c.queue:c.research.erase(id)
	fill_desks()
	return ""

func pilot_cost(id:String)->Dictionary:
	var size=int(id.right(1))
	return {"iron":size*2,"parts":size}

func institute_issue(id:String)->String:
	if id in c.tech:return ""
	if id not in D.TECH:return "未登记课题。"
	var first=[]
	for k in D.TECH[id][2]:
		if not researched(k):first.append(D.TECH[k][0])
	if first.size():return "先完成"+"、".join(first)+"。"
	if not lab_seats():return lab_issue()
	if c.theory.get(id,0)<D.TECH[id][1]*TICK:return ""
	if not working_kind("mill"):
		if s.buildings.values().any(func(b):return b.kind=="mill" and b.enabled and people_for(b.id)):return "机修厂正在交班，等工人到岗就能继续试制。"
		return "机修厂没有人值班。到厂里把「每班保留」调到 1，试制才能继续。"
	var fee=missing(pilot_cost(id)) if c.tests.get(id,0)==0 else ""
	if fee:return "试制"+fee
	if id.ends_with("6"):
		var line={"A6":"heat","B6":"cold","C6":"cold","D6":"grow","E6":"heat","F6":"cold"}[id]
		if line not in c.archives:return "还缺"+H.STUDY[line]+"档案，去"+A.name_of(H.EXPERTS[line][1])+"考察。"
		if c.samples<8:return "资料不够，再进行一季实地观测。"
		if not staff_count("lab"):return "给科研站派一位老师。"
	return ""

func fill_desks():
	c.research.clear()
	if c.queue.is_empty() or lab_seats()==0:return
	var id=c.queue.front()
	if not researched(id) and D.TECH[id][2].all(func(key):return researched(key)):c.research[id]=true

func research_tick(dt:int):
	if not s.complete or (c.queue.is_empty() and c.classroom.is_empty()):
		c.research.clear()
		return
	var starts=[]
	for lab in s.buildings.values():
		if lab.kind=="lab" and lab.enabled and arrived(lab.id)>0:
			starts.append(clampi(lab.get("arrived_at",s.time)-s.time,0,dt))
	starts.sort()
	var work=0.
	for i in starts.size():
		var until=starts[i+1] if i+1<starts.size() else dt
		if until<=starts[i]:continue
		classes_tick(i+1,until-starts[i])
		work+=research_rate(i+1)*(until-starts[i])
	fill_desks()
	if not c.research.size() or work<=0.:return
	var id=c.queue.front()
	var need=D.TECH[id][1]*TICK
	if c.theory.get(id,0)<need:
		var cal=D.clock(c.shift)
		var minutes=720.*(cal.end-((cal.year-1)*730+D.PLANNING[cal.q]))
		var credit=mini(need-c.theory.get(id,0),c.flags.get("credit",0))
		c.flags.credit=c.flags.get("credit",0)-credit
		var gross=c.shifts_done.get(id,0.)+work*TICK/minutes
		c.shifts_done[id]=gross-floorf(gross)
		c.theory[id]=mini(need,c.theory.get(id,0)+floori(gross)+credit)
		if c.theory[id]>=need:
			c.tests[id]=0.
			headline("「"+D.TECH[id][0]+"」的图纸画好了。"+("机修厂将领料试制。" if institute_issue(id)=="" else institute_issue(id)),"station",true)
		return
	if institute_issue(id)!="":return
	if c.tests.get(id,0)==0:pay(pilot_cost(id),"机修厂试制 · "+D.TECH[id][0])
	c.tests[id]=c.tests.get(id,0.)+(dt-starts.front())/720.
	if c.tests[id]+.00001<2*int(id.right(1)):return
	c.tech[id]=s.time+dt
	c.research.clear()
	c.queue.pop_front()
	c.plans.erase(id)
	fill_desks()
	entry_note(D.TECH[id][0]+"试制通过",Q.SCIENCE[id],"station","specialists")
	changes.append(["discovery",id])
	if id=="C4":c.flags.rotations=2
	assign_needed=true

func study_rate(at:int)->int:
	var cal=D.clock(at)
	var length=cal.end-((cal.year-1)*730+D.PLANNING[cal.q])
	var n=at-cal.end+length
	return int((n+1)*TICK/length)-int(n*TICK/length)

func lab_step(shift:int):
	var portion=study_rate(shift)
	if c.skills.get("start",-1)>=0 and c.hand.size()<4:
		var present={"rail":working_kind("station")>0,"water":working_kind("pump")>0 or researched("C4") and "pump" in running_power,
			"heat":not sources.is_empty(),"food":working_kind("glass")>0}
		for line in H.LOCKS:
			if line in c.hand or not present[line]:continue
			c.skills[line]=c.skills.get(line,0)+portion
			if c.skills[line]>=TICK*2:
				c.hand[line]=s.time
				entry_note(H.QUALIFICATIONS[line]+"有人接班了","这批学徒跟过两季工班，今天起能独立值班。","station","blackboard",false)
	if c.academy.size()>0:
		var taken=0
		var ceiling=teach_seats()
		for line in c.academy.keys():
			if taken>=ceiling:break
			if not line in c.teachers or c.flags.get("leave",0)>c.shift:continue
			taken+=1
			c.academy[line]+=portion
			if c.academy[line]>=training_goal():
				c.academy.erase(line)
				c.graduates[line]=s.time
				entry_note(H.STUDY[line]+"带教完成",H.EXPERTS[line][0]+"从操作台前让开了。今天这一班，学徒自己守。","station","blackboard")
				headline(H.STUDY[line]+"试验通过。已有本镇学徒独立当班。","station",true)
	if c.flags.get("trial_until",0)>shift:
		if not special_heat or warm_count<s.population or not route_powered():
			c.flags.trial_until=0
			entry_note("试车中断","有暖气送不到的屋子，或新热源停了。先查供热图，再重新试车。","station","stoker")
			headline("试车中断，打开供热图检查线路。","station",true)
		elif c.flags.trial_until==shift+1:
			c.flags.tested=true
			entry_note("一周的试车结束了","新热源带着镇里的住宅连续跑了七天。接下来还有封山那九十天。","station","works")

func training_goal()->int:
	return 15000 if statute("L04")==1 and c.stipend>0 else 20000

func train_reason(line:String)->String:
	if not line in H.STUDY:return "没有这个专业。"
	if line in c.graduates:return "已经有人可以独立值守。"
	if line in c.academy:return "学徒正在跟班。"
	if line not in c.archives:return "去"+A.name_of(H.EXPERTS[line][1])+"带回档案。"
	if line not in c.teachers:return "还缺讲师。向邻镇聘请合作导师。"
	if not lab_seats():return lab_issue()
	return missing({"iron":18,"parts":8,"food":78})

func train(line:String)->String:
	var fail=train_reason(line)
	if fail:return fail
	pay({"iron":18,"parts":8,"food":78},H.STUDY[line]+"实习")
	c.academy[line]=0
	stamp("mentor",line)
	entry_note("让学徒跟班",H.EXPERTS[line][0]+"开始带教"+H.STUDY[line]+"。","station","blackboard")
	return ""

func honors(line:String)->String:
	var key=H.EXPERTS[line][1]
	if line in c.graduates:return "能独立值守"
	if line in c.academy:return "带教 %d%%"%mini(100,int(100.*c.academy[line]/training_goal()))
	if not line in c.archives:return "去"+A.name_of(key)
	if not line in c.teachers:return "待聘导师"
	return "可安排带教"

func route_powered()->bool:
	return (operating_geo and researched("A6")) or (operating_rail and c.train and researched("E6"))

func trial_issue()->String:
	var reason=""
	if count_kind("geo") and researched("A6"):
		if not working_kind("geo"):reason="井群还没人到岗。换班时等人走到井口，缺人时给井群每班留人。"
		elif not "geo" in running_power:reason="井群没分到电。去调度页给井群优先供电。"
		else:reason="井群已产热，但没送进有人住的房子。打开供热图，沿着暖管查到住宅。"
	if count_kind("exchanger") and c.train and researched("E6"):
		if reason:reason+=" "
		if c.heat_store<=0:reason+="储库已经空了，先补足储热。"
		elif temperature> -7:reason+="储库等气温降到零下 7 度才放热。"
		elif not working_kind("exchanger"):reason+="储库还没人到岗。给它每班留人，等值班员到站。"
		else:reason+="储库的热还没送进住宅。检查管线和暖券。"
	return reason if reason else "先投入一座有供电的井群，或修好运夏线和储库。"

func route_ready()->bool:
	return (count_kind("geo")>0 and researched("A6")) or (count_kind("exchanger")>0 and c.train and researched("E6"))

func vote(id:String,choice:int)->String:
	var result=roll_call(id,choice)
	if result.why:return result.why
	var last=statute(id)
	var label=law_name(id,choice)
	var passed=result.votes>=5
	var terms=argument_rows(id,choice)
	var details=ratify_terms(id,choice,label) if passed else ""
	c.vote=R.season(s.time).season
	c.votes.append([s.time,id,choice,result.votes,terms.size(),passed,result.rows,terms.duplicate(true)])
	stamp("budget" if id=="mobilise" else "law",id,{"way":choice,"debate":terms,"votes":result.rows,"passed":passed})
	if id=="mobilise":
		var message="%d 票赞成，%d 票反对。"%[result.votes,9-result.votes]
		if passed:
			pay(MOBILISATION[2],label)
			c.trains-=MOBILISATION[3]
			c.budgets.mobilise=true
			assign_needed=true
			stamp("fund",id,MOBILISATION[2])
			message+="北站已拨出"+R.bill(MOBILISATION[2])+"，安排一趟专列。军工厂可以开工，没人会因此离镇。"+details
		else:message+="经费和附带拨款都没有动，专列仍可调度。下季可再提案。"
		var heading=label+("通过" if passed else "未通过")
		entry_note(heading,message,"station","decree",false)
		write_wire("vote:"+str(c.vote),heading,message,"这次表决记在本季议事簿上。","decree",["查看动员预算"],"回风镇议会   /   表决结果")
		return ""
	if passed:
		if choice==0:c.laws.erase(id)
		else:c.laws[id]=choice
		c.law_start[id]=s.time
		if id=="L01":
			for person in s.workers+s.neighbors:
				var who=c.people[person.pid]
				if who.cert==0 and choice==1:person.remap=true
			shelter()
			identify_citizens("town")
		if id=="L02":heat_supply()
		if id=="L03" and result.food.amount>0:
			c.seed_food=result.food.amount
			add("food",-c.seed_food,"公约储备")
		if id=="L07":c.lines_on.clear()
		if id=="L04" and result.food.amount>0:
			add("food",-result.food.amount,"学徒津贴")
			c.stipend=1
		details+=result.food.detail
		changes.append(["statute",id,choice,last])
		assign_needed=true
	var msg="%d 票赞成，%d 票反对。"%[result.votes,9-result.votes]
	if passed:msg+=Q.BILLS[id][choice-1] if choice else "已经签发的证件仍能用到原先约定的日期。"
	else:msg+="议案附带的拨款和承诺都不生效，仍按原来的办法办。下季可以再提一次。"
	msg+=details
	entry_note(label+("通过" if passed else "未通过"),msg,"station","decree")
	write_wire("vote:"+str(c.vote),label+("通过了" if passed else "没有通过"),msg,"下一次常规会议在下季举行。可在议会查看仍然有效的条款。","decree",["回到议会"],"回风镇议会   /   表决结果")
	return ""

func season_review(was:Dictionary):
	var grid=c.shift
	# A report for the completed spring is due. There is no following
	# summer shift to open, requisition supplies for or enrol residents in.
	if grid>=D.END:
		c.quarter.append([grid,s.population,s.store.duplicate(),c.tech.size(),c.trust,c.moved,c.industry])
		return
	c.trains=train_limit()
	if c.flags.get("relief_train",false):
		c.flags.erase("relief_train")
		entry_note("见习车开出北站","新班组接下了这一季多开的一趟专列。","station","departure",false)
	c.samples+=1
	c.stipend=0
	if c.flags.get("seasonal",[]).size():
		var ids=c.flags.seasonal
		var ready=uncommitted([])
		var able=ids.filter(func(pid):return pid in ready)
		if able.size():
			transfer(able,"outside","season_end")
			c.flags.seasonal=ids.filter(func(pid):return pid not in able)
			c.joined-=able.size()
			entry_note("季工回程","送走 %d 名季工，临时岗位交回当班工人。"%able.size(),"station","departure",false)
	if statute("L04")==1 and s.store.food>=24 and (c.academy.size() or c.classroom.size()):add("food",-24,"学徒津贴");c.stipend=1
	if statute("L06")==2 and working_kind("office"):add("iron",6,"图纸许可费")
	if statute("L03")==1 and was.q==2 and c.seed_food:
		add("food",c.seed_food*3,"开春留种收成")
		c.seed_food=0
	if was.q==1 and statute("L03")>0 and not c.seed_food and s.store.food>=s.population*2:
		c.seed_food=s.population
		add("food",-c.seed_food,"保留越冬粮")
	if researched("F2"):
		add("iron",8,"观测队回收");add("parts",3,"观测队回收")
	if researched("B6") and working_kind("mill") and s.store.iron>=12 and s.store.coal>=3:
		pay({"iron":12,"coal":3},"工业母厂领料")
		add("parts",11,"工业母厂检修")
	if c.flags.get("rotations",0)>0:
		c.flags.rotations-=1
		if statute("L09")==1 and s.store.food>=14:
			add("food",-14,"转岗期间的口粮")
			if c.flags.rotations==0 and (working_kind("pump") or (researched("C4") and "pump" in running_power)):c.hand.water=s.time
	for person in c.people:
		if person.where!="town":continue
		if statute("L01")==2 and s.time-person.since>=3*525600 and person.home!="platform" and not person.cert:person.cert=s.time
		if statute("L05")==1 and person.origin not in ["start","born"] and s.time-person.since>=525600 and not person.cert:person.cert=s.time
	c.quarter.append([grid,s.population,s.store.duplicate(),c.tech.size(),c.trust,c.moved,c.industry])
	if was.q==3:census_day()
	if s.time>=R.OPEN+10*1440 and R.season(s.time).season>0:changes.append(["save","season"])

func needed_mentor()->String:
	for id in H.STUDY:
		if id in c.archives and not id in c.teachers:return id
	return ""

func first_partner()->String:
	for id in A.SURFACE:
		if id in s.explored and c.towns[id].trust>=60 and not c.towns[id].rule and c.towns[id].food>=c.towns[id].reserve+2*s.population:return id
	return ""

func pilot_quote(key:String)->Dictionary:
	if not key in Q.PILOTS:return {"why":"没有这项安排。"}
	var spec=Q.PILOTS[key]
	var body=spec[1]
	var fee=spec[2].duplicate()
	var cars=spec[3]
	var why=""
	match key:
		"apprentice":
			if c.hand.size()==4 or "start" in c.skills:why="接班培训已经安排。"
		"mobilise":
			why=mobilisation_issue()
			if not why:why=missing(motion_cost(key,review_fee(key,1)))
		"summer":
			if c.train:why="运夏线已经通车。"
			elif not researched("E6"):why="先完成运夏线的工程试点。"
			elif not count_kind("exchanger") or not working_kind("yard"):why="先建换热储库，让货运站场开工。"
		"trial":
			if c.flags.get("tested",false):why="已经通过一周试车。"
			elif c.flags.get("trial_until",0)>c.shift:why="试车中，还需 %d 班。"%(c.flags.trial_until-c.shift)
			elif not route_ready():why="先投运热岩井群或运夏线。"
			elif not route_powered():why=trial_issue()
			elif warm_count<s.population:why="有人没有暖气。先检查暖管和住处。"
			elif c.graduates.size()<3:why="先完成三个专业的学徒带教。"
			elif c.shift+14>D.SEAL:why="封山前已来不及完成试车。"
		"teach":
			if needed_mentor()=="":why="没有缺老师的档案。先让考察队带回新资料。"
			elif not working_kind("lab"):why="先让科研站开课。"
		"counsel":
			if c.objections:
				body="还有 %d 人在等安置答复。"%c.objections
				if beds<s.population:body+="先添 %d 张床，接上暖管，再发口粮和铺盖。"%(s.population-beds)
				elif warm_count<s.population:body+="床位够了，还有 %d 人没住暖。请先查暖管和暖券。"%(s.population-warm_count)
				else:body+="全镇都住暖了。给名单上的人发口粮和铺盖就能办结。"
			if not c.signed.size():why="先签订安置协议，或在接管的地下城登记一批居民。"
			elif not c.objections:why="等待安置的人已经有了去处。"
			elif warm_count<s.population:why="要给留下的人都接上暖气。"
			if statute("L12")==1:
				for k in fee:fee[k]=int(fee[k]/2)
		"hearing":
			if not c.closed:why="等新公告到达。"
			elif c.hearing and A.CITIES.all(func(city):return city not in s.explored or c.towns[city].proof):why="所有能核对的账目已经公开。"
			elif not working_kind("office"):why="联络处还没建好。" if not count_kind("office") else "等联络处值班员到岗后再开会。"
		"relief":
			if statute("L08")!=1:why="先表决山谷互保法。"
			elif c.relief==R.season(s.time).year:why="今年的救济列车已经来过。"
			elif first_partner()=="":why="需要有余粮的独立盟镇，信任至少 60。"
		"season":
			if statute("L05")!=2:why="先表决流动工证法。"
			elif c.flags.get("seasonal",[]).size():why="上一批季工还在镇里。"
			elif beds<s.population+4:why="先备四个铺位。"
	if s.ended or c.shift>=D.END:why="交班已经结束，工程账目已经封存。"
	elif not has_room():why="机修厂交货、镇里安稳下来后再安排。"
	elif cars>0 and seal():why="山口已经封闭。"
	elif why=="" and c.trains<cars:why="这季需要多留 %d 趟车。"%(cars-c.trains)
	elif why=="":why=missing(fee)
	return {"why":why,"fee":fee,"cars":cars,"label":spec[0],"body":body}

func fund(key:String)->String:
	if key=="mobilise":return "动员经费要在议会讨论并表决，至少五票赞成才拨款。"
	var plan=pilot_quote(key)
	if plan.why:return plan.why
	pay(plan.fee,plan.label)
	c.trains-=plan.cars
	stamp("fund",key,plan.fee)
	match key:
		"apprentice":c.skills.start=c.shift
		"summer":c.train=true
		"trial":c.flags.trial_until=c.shift+14
		"teach":c.teachers[needed_mentor()]="聘任"
		"counsel":
			c.flags.last_housing={"at":s.time,"people":c.objections,"fee":plan.fee.duplicate()}
			c.objections=0
			c.flags.settled=true
		"hearing":
			c.hearing=true
			c.trust=mini(100,c.trust+10)
			for city in A.CITIES:
				if city in s.explored:c.towns[city].proof=true
		"relief":
			var source=first_partner()
			c.relief=R.season(s.time).year
			c.towns[source].food-=s.population*2
			c.board.append({"to":source,"due":c.shift+3,"depart":c.shift,"inbound":true,"kind":"relief","goods":{"food":s.population*2}})
		"season":
			var n=c.people.size()
			population_change(4,4,"season")
			c.flags.seasonal=range(n,n+4)
	var receipt=plan.body
	if key=="counsel":receipt="北站给没能上车的 %d 人发了口粮和铺盖。这一批已安置。"%c.flags.last_housing.people
	if plan.fee.size():receipt+=" 北站拨出了"+R.bill(plan.fee)+"。"
	if plan.cars>0:receipt+=" 占用 %d 趟专列。"%plan.cars
	entry_note(plan.label,receipt,"station","meeting")
	return ""
