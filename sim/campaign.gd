extends "res://sim/realtime.gd"
const LABELS=["科技胜利","外交胜利","征服胜利"]
const ROUTE_NAMES=["地表城市","共同安置","管辖权"]

func start(seed_id:=2741,difficulty:=1) -> void:
	foundation(seed_id,difficulty)
	s.command_log=[]
	s.replayable=true
	registry()
	ensure_services()
	due_events()
	s.last=output_quote()

func qualify() -> Dictionary:
	var n=mandate_population()
	var seats=served_population()
	var surface=0
	var deep=0
	var ground=0
	var places=0
	var signed=0
	var activated=0
	var audit=(s.turn>=D.END)
	for i in 3:
		if s.winterbad[i]==0 and s.auditbad[i]==0: surface+=s.wards[i]
	surface=maxi(0,surface-missed_count("peak_misses",true))
	if not s.region_ok: deep=0
	else: deep=s.award
	for key in partners():
		var m=s.mandates[key]
		if m.allocated>=m.min and s.delivered.get(key,0)>=m.allocated: signed+=1
	for place in s.territory:
		var data=s.territory[place]
		if data.active and data.since<=D.REVIEW and data.served*4>=3*data.total and not data.broken:
			if place=="seventh": activated+=1
			else: ground+=1
		places+=1
	var mastery=0
	for id in ["college","springs","seeds"]:
		if id in s.grads and employed(s.grads[id]): mastery+=1
	var spare=0
	for line in s.handover:
		if s.handover[line] and ((line in s.grads and employed(s.grads[line])) or (line=="water" and tech("C4"))): spare+=1
	var common=n>0 and 4*seats>=3*n and spare==4 and at_work("food")>0 and at_work("rail")>0 and (at_work("water")>0 or tech("C4")) and not s.audit_break
	var project=(tech("A6") and built("geo")>0) or (tech("E6") and fixed("train") and built("exchanger")>0)
	var ran=s.services.victory.get("nights",0)>=7
	var tech_ok=project and mastery==3 and s.storm_prep and ran and surface*2>=n
	var treaty_ok=s.rounds>0 and signed>=2 and deep*5>=n and s.objections==0 and s.region_ok and s.services.partners_out.is_empty()
	var rule_ok=activated>0 or ground>=2
	var flags=[tech_ok,treaty_ok,rule_ok]
	var wins=[]
	for i in 3:
		if common and flags[i]: wins.append(LABELS[i])
	return {"u":n,"g":seats,"surface":surface,"deep":deep,"signed":signed,"ground":ground,"activated":activated,"mastery":mastery,"spare":spare,"common":common,"flags":flags,"wins":wins,"project":project,"ran":ran,"final":audit,"rate":float(seats)/maxi(1,n),"places":places}

func finish() -> void:
	var r=qualify()
	s.wins=r.wins
	var why=""
	if not s.wins.is_empty():
		why="北站的时钟走完了第二十个春天。名册已移交给下一班人。"
	elif r.u<=0 or r.rate<0.75:
		why="仍有太多人没有得到连续三十天的保障。"
	elif r.spare<4:
		why="回风镇熬过了风雪，却有关键岗位无人接班。"
	elif not r.common:
		why="名册交到了下一任镇长手里。可有几处岗位还空着，明早谁来开工，没人说得准。"
	else:
		why="我们留住了这座镇子，却没能在封山前建成持续运行的安置方案。"
	if s.wins.is_empty() and r.u>0 and r.rate>=.75:
		note("survived")
	end(why,s.wins.is_empty() and not flag("survived"))

func quarter_end() -> void:
	var prev=D.clock(s.turn-1)
	research_season()
	if flag("visiting"):
		note("visiting",false)
		news("本季教师外派，跟班学习要往后推。","school")
	else: graduate()
	if s.services.guests>0:
		s.teams_base-=1
		s.services.guests=0
		rebalance()
	region_season()
	if tech("C4"): s.handover.water=true
	if s.notes.get("bridge_seasons",0)>0:
		s.notes.bridge_seasons-=1
		s.notes.transition=maxi(0,s.notes.get("transition",0)-7)
		for k in mini(7,s.docket.bridge.size()):
			var household_id=s.docket.bridge.pop_front()
			if present(household_id):
				record_certificate(household_id,"转岗结业",0,"机修厂职工宿舍 "+str(household_id+1)+" 号")
		if s.notes.bridge_seasons==0:
			s.worker_loss=0
			news("过渡班结业，十四户的安置也复核完了。","pump",true)
	if prev.q==2:
		s.winter.append(s.winter_low)
		s.winter_low=100
		if flag("frozen"): note("frozen",false)
		change_trust(3 if s.winter.back()>=95 else 0)
	if prev.q==3 and s.turn<D.END:
		annual_registry(prev.year+1)
		if s.wear>1850: news("旧炉磨损，出力上限正在下降。可安排检修。","boiler")
		rebalance()
		if s.trust<40 and not s.school_use: change_trust(2)
	if s.ration=="lean": change_trust(-2)
	if law("L03")==0: s.corn=true
	if law("L06")==1:
		reward({"steel":6})
		Book.post(s,"steel","图纸许可收入",6)
	if tech("D1") and not s.corn and s.stock.food>14400:
		s.stock.food-=7200
		Book.post(s,"food","为下季留种",-7200)
		s.corn=true
	var entry=[s.turn,s.stock.duplicate(),s.resident_total,s.trust,s.lost,s.known.size(),s.underground]
	s.quarter.append(entry)
	if s.turn<D.END:
		news("第 %d 年%s季结算，镇内 %d 人，结存 %d 份煤。"%[prev.year,D.SEASONS[prev.q],s.resident_total,s.stock.coal],"hall",false)
		pulse("season")

func replay_order(entry:Array)->String:
	if entry[1]=="_live":
		enable_town()
		return ""
	if entry.size()>=5 and has_clock():
		var at=int(entry[4])
		if at<s.live.minute or at>=PERIOD:return "操作时间和存档对不上"
		if at>s.live.minute:spend_minutes(at-s.live.minute)
	if entry[1]=="_pause":
		if has_clock():
			if not warn_if_needed(output_quote()):return "没有找到对应的供给预警"
			s.command_log.append(entry.duplicate())
			return ""
		if step_shift(true) or not s.events.is_empty():return "风险预警已经改变"
		return ""
	return action(entry[1],entry[2],int(entry[3]))

func warn_in_time()->bool:
	if not has_clock() or s.ended or not s.events.is_empty():return false
	if not warn_if_needed(output_quote()):return false
	if not previewing and s.replayable:s.command_log.append([s.turn,"_pause","",0,s.live.minute])
	return true

func step_shift(check_risk:=false,stand_by:=false) -> bool:
	if s.ended or (not s.events.is_empty() and not stand_by): return false
	hold=false
	var turn=s.turn
	var q={}
	if has_clock():
		if check_risk and s.live.minute==0 and warn_in_time():return false
		q=live_receipt()
	else:
		q=output_quote()
		if check_risk and warn_if_needed(q):
			if not previewing and s.replayable:s.command_log.append([s.turn,"_pause","",0])
			return false
	operate(q)
	if s.ended:
		close_shift(turn,q)
		s.turn+=1
		return true
	if not has_clock():advance_building()
	s.turn+=1
	if q.calendar.end==s.turn:
		quarter_end()
	if s.turn>=D.END:
		close_shift(turn,q)
		finish()
		return true
	var old_objections=s.objections
	var arrivals=not s.travel.is_empty()
	region_tick()
	due_events()
	services_tick()
	if old_objections!=s.objections:update_appeals(old_objections,"deferred")
	if arrivals:registry_afterwards()
	if s.turn%14==0: rebalance()
	if has_clock():enter_period()
	close_shift(turn,q)
	return true

func projected_receipt()->Dictionary:
	# Compare the current instant with twelve hours from now, including
	# mid-shift arrivals, scheduled shipments and planned construction.
	# A choice on the way stops this projection before its consequences.
	if not has_clock() or s.ended or not s.events.is_empty():return {}
	var before=s
	var prior=Book.now(before)
	var keep_hold=hold
	var save_effects=effects
	var past_preview=preview_at
	var origin=time_now()
	var until=mini(D.END*720,origin+PERIOD)
	var slip=Book.start(s.stock,s.turn)
	var detail=[]
	effects=[]
	s=before.duplicate(true)
	previewing=true
	preview_at=s.turn
	while time_now()<until and not s.ended and s.events.is_empty():
		var interval=mini(720-s.live.minute,until-time_now())
		if interval<=0:break
		var end=time_now()+interval
		var closed=s.live.minute+interval>=720
		if closed:
			if not step_shift(false):break
		else:spend_minutes(interval)
		var part=s.live.history.back().duplicate(true) if closed else Book.now(s)
		if prior.size()>0:
			for item in prior.lines:
				for source in prior.lines[item]:Book.add(part,item,source,-prior.lines[item][source])
			prior={}
		Book.join(slip,part)
		if time_now()<end:break
	if not slip.has("end"):slip["end"]=s.stock.duplicate()
	slip["span"]=time_now()-origin
	slip["start_minute"]=origin
	slip["until"]=time_now()
	slip["stopped"]=not s.events.is_empty() and time_now()<until
	previewing=false
	preview_at=past_preview
	s=before
	lanes.sync(s.live)
	effects=save_effects
	hold=keep_hold
	return slip

func preview_shifts(span:=4) -> Array:
	# The shadow state executes the ordinary shift including works, transfers,
	# seasonal boundaries and actual heat limits. A pending choice ends the preview.
	var before=s
	var keep_hold=hold
	var save_effects=effects
	effects=[]
	s=before.duplicate(true)
	previewing=true
	preview_at=s.turn
	var out=[]
	for count in mini(span,D.END-s.turn):
		if s.ended or not s.events.is_empty():break
		if not step_shift(false):break
		var quote=s.last
		quote.next=s.stock.duplicate()
		for key in quote.next:
			quote.delta[key]=quote.next[key]-quote.prev[key]
		out.append(quote)
	previewing=false
	s=before
	if has_clock():lanes.sync(s.live)
	effects=save_effects
	hold=keep_hold
	return out

func action(code:String,key:String="",n:int=0) -> String:
	if s.ended: return "战役已结算"
	if not s.events.is_empty() and code!="choose":
		if not (code=="nominate" and s.events[0].get_slice(":",0) in ["invite","drawing"]):
			return "先处理当前来信"
	var prior_objections=s.objections
	var before=s.stock.duplicate()
	var label=Book.command(self,code,key,n) if has_clock() else ""
	var reason=""
	match code:
		"choose":
			var pending=s.events[0].get_slice(":",0) if not s.events.is_empty() else ""
			reason=choose(n)
			if reason=="":closure_choice(pending,n)
		"work": reason=staff(key,n)
		"assign":reason=staff_site(key,n)
		"transfer":reason=transfer_people(key)
		"road":reason=order_road(key)
		"relieve":reason=relief(key)
		"circuit": reason=circuit_command(key)
		"repair": reason=build_order(key)
		"build": reason=build_order(key,n)
		"cancel": reason=cancel_order(n)
		"course": reason=plan_course(key)
		"prioritize": reason=prioritize_study(key)
		"test_policy": s.services["manual_trials"]=(n>0)
		"trial": reason=verify_tech(key)
		"train": reason=teach(key)
		"law": reason=enact(key,n)
		"talk": reason=arrange_hearing(n)
		"edict": reason=emergency_order(key)
		"explore": reason=send_party(key)
		"recall": reason=recall(key)
		"trade","aid","reparation": reason=launch_exchange(key,code)
		"sponsor": reason=sponsor(key)
		"petition": reason=civic_round(key)
		"board": reason=dispatch_seats(n)
		"review_cases":reason=review_cases(key,n)
		"agenda": reason=agenda(key)
		"peace","relief","requisition","control": reason=region_order(key,code)
		"priority":
			if key not in ["works","families"]: return "没有这项安排"
			s.fuel_priority=key
		"food":
			if key not in ["lean","full","rich"]: return "这个口粮标准不能用。"
			s.ration=key
			s.services.erase("meal_percent")
		"dispatch":
			reason=production_policy(key,n)
		"exchange":
			if key=="fuel":
				if s.stock.steel<15: return "拆旧料需要 15 份建材。"
				if s.stock.coal+107>capacity().coal:return "煤仓放不下 107 份煤。先用掉一部分，或建联合煤场扩仓。"
				reward({"steel":-15,"coal":107})
			elif key=="food":
				if has_clock() and sealed():return "山口封了，暂时换不到山外的口粮。"
				if s.stock.coal<140: return "换粮需要 140 份煤。"
				if s.stock.food+15000>capacity().food:return "粮仓装不下 15,000 份口粮。先腾出位置，或加建筒仓。"
				reward({"coal":-140,"food":15000})
			elif key=="parts":
				if s.stock.steel<18: return "制作零件需要 18 份建材。"
				if s.stock.parts+5>capacity().parts:return "仓库还放不下 5 个零件。先用掉一部分，或建机修分厂。"
				reward({"steel":-18,"parts":5})
		_:reason=act_extra(code,key,n)
	if reason=="":
		if code not in ["appeal","review_cases"] and prior_objections!=s.objections:
			update_appeals(prior_objections,"entry" if code=="petition" else ("relief" if code=="agenda" else "settle"))
		s.serial+=1
		if has_clock():
			close_interval()
			Book.record(s,before,label)
			if code not in ["assign","transfer","work","tracking","zone","nominate"]:
				sync_employment(code in ["board","choose","explore","recall","control","aid","travel"])
			synchronize_power()
			if s.replayable:s.command_log.append([s.turn,code,key,n,s.live.minute])
		elif s.replayable:s.command_log.append([s.turn,code,key,n])
		hold=true
		update_studies()
		if code!="choose": pulse("action",code)
	return reason

func vision() -> Dictionary:
	var w=temp_forecast(s.turn)
	var cl=D.clock(s.turn)
	var pulse_now=s.grid
	var rendered={}
	for idx in s.budget: rendered[idx]=s.budget[idx]
	var crew_paths=[]
	for order in s.construction:
		if order.id!="road" and not has_clock():crew_paths.append(order.where)
		if order.site>=0: rendered[str(order.site)]="building" if work_ratio(order)<.5 else "frame"
	return {"crop":field_stage(),"sacks":float(s.stock.food)/maxi(1,capacity().food),"snow":w.snow,"bearing":w.wind,"wind":(w.storm*1.15+0.32)*(-1 if w.wind in [4,5,6] else 1),"night":0.89 if cl.night else (0.04+0.21*w.snow+0.067*w.storm),"storm":w.storm,"grid":not pulse_now.is_empty(),"heat":1.0 if (s.stock.coal>0 and at_work("heat")>0) or s.last.get("hot",{}).get("geo",0)>0 else .0,"westheat":0.16 if s.cold[0]>0 else 1.0,"pump":"P" in pulse_now and (at_work("water")>0 or tech("C4")),"station":"L" in pulse_now,"mill":"M" in pulse_now and at_work("shop")>0,"bypass":fixed("bypass"),"coal":clampf(float(s.stock.coal)/1300.,0.0,1.0),"people":clampf(s.resident_total/2400.,0.,1.),"plots":rendered,"dest":crew_paths,"covered":tech("C3"),"domes":tech("C6") and "V" in pulse_now,"lifter":fixed("train") or built("exchanger")>0,"registry":built("embassy")>0,"gauge":tech("F1"),"closed":s.closure,"occupation":s.territory.size(),"vpower":"V" in pulse_now,"clock":s.turn,"stress":s.cold.max(),"migrate":s.in_transit>0,"waiting":s.waitlist,"school_use":s.school_use,"crowded":s.objections>0 or (s.closure and s.turn<D.CEASE+60)}

func objective() -> Array:
	# Headline, place, explanation, action, panel
	if s.resident_total<=0: return ["核对安置回执","north","在名册中检查所有家庭的接收情况。","查看名册","register"]
	var crisis=urgent_problem()
	if not crisis.is_empty():
		var when="照这样下去，"+live_deadline(crisis)+"后撤离。" if crisis.get("local_mandate",true) else "检查留在镇里的家庭。"
		return [ESSENTIAL[crisis.kind][0]+"告急",crisis.place,"%d 人受影响。"%crisis.affected+when,"组织救济","relief"]
	if s.next_review>0:return ["三街听证会","hall",D.date(s.next_review,true)+" 前查清水、粮和供暖，缺什么先补什么。","检查供给","supply"]
	if s.turn<6 and s.jobs.water<4 and not fixed("generator"):
		return ["先让镇上有水喝","pump","泵房只靠人打水。去河东泵房，从煤场调一组人帮忙。","去泵房调人","inspect"]
	if s.turn<6 and flag("want_coal") and not fixed("generator"):
		return ["赶在煤车前通电","grid","派人修好发电机。第三天入夜前，记得给北站留一路电。","前往变电房","inspect"] if planned("generator")==0 else ["发电机检修中","grid","工人正赶修机组。试车后，先断开机床，再接通站灯。","查看工单","works"]
	if s.turn<6 and flag("want_coal") and "L" not in s.set_power:
		return ["点亮北站灯","grid","先断开机床，再接通北站灯。第三夜让灯一直亮到天明。","安排电路","inspect"]
	if s.last.get("water_gap",0)>0 or (s.turn<9 and s.jobs.water<4 and "P" not in s.set_power.slice(0,circuit_limit())):
		return ["补足净水","pump","去河东泵房，从煤场调一组人帮忙，或给水泵通电。","去泵房","inspect"]
	if s.last.get("food_gap",0)>0: return ["筹集口粮","farm","开温室、向南坡换粮，或到仓库动用应急储备。","查看供给","supply"]
	if s.last.get("hot",{}).get("gap",0)>0: return ["沿热网查找缺口","pipe","检查支管容量、燃煤和旧炉压力。失温后可用校舍救急。","查看热网","heatmap"]
	if filter_available() and quota_data().gap>0:
		return ["第七城缺水","signal","有 %d 人领不齐水。用 12 份建材、4 个零件启用备用机，或等水厂扩建通水。"%quota_data().gap,"去水务室","summit"]
	if not fixed("generator"): return ["恢复供电","grid","派工程队检修发电机。机组试车合格后才能供电。","前往变电房","inspect"]
	if s.strata.stock<4700 and s.strata.survey<0 and s.strata.explored<4 and not sealed():
		return ["矿层储量预警","coal","地底尚可开采 %d 份煤。调研新矿层，或与灰岭签订联采合约。"%s.strata.stock,"查看井下储量","mine"]
	if s.closure and s.waitlist>0 and s.turn>=2013 and not s.school_use:
		return ["候车家庭的新住处","north","还有 %d 户暂住北站。安排职工住宅，并在候车室发放钥匙。"%s.waitlist,"去候车室","waiting"]
	if s.tracking>=0 and s.closure:
		var next=tracked_step()
		if not next.is_empty():return next
	if s.study_auto.is_empty() and not tech("D2"): return ["给留种和温室排期","lab","选中 D2 余热温室，分院会按顺序补完前面的研究。","制定研究计划","tech"]
	if not fixed("bypass") and not planned("bypass"): return ["西口街的旧管","pipe","天冷前得再铺一条管。旧管这么细，炉子烧得再旺也送不到家。","查看支管","inspect"]
	if built("grain")==0 and not planned("grain"): return ["为秋粮腾地方","store","一座筒仓能多存 18 万份粮，留给整整 90 天的冬季。","规划筒仓","build"]
	if built("farm")==0 and tech("D2") and not planned("farm"): return ["让蔬菜过冬","farm","在向阳坡建余热温室，严寒中也能收获。","建造温室","build"]
	if s.turn<D.CEASE:
		return ["第一批入城名额" if s.turn<865 else "等待山外来信","north","北站还收申请。仓里存够粮和煤，就能等下一封信。","检查安置","register"]
	if not flag("account"): return ["空着的床为什么不能住","signal","找第七城的许秋问一问，先看看那里的水够几个人用。","联席会议","summit"]
	if s.turn>=D.REVIEW: return ["春末核验","hall","再过 %d 天就要交班。看看谁家少了水和煤，谁还没等到接班的人。"%maxi(1,ceili((D.END-s.turn)/2.)),"查看交班进度","goals"]
	if sealed(): return ["第 20 年 · 极点","boiler","跨山运输停运。检查热网和可用储备。","查看热网","heatmap"]
	if s.turn>=D.REOPEN: return ["春季清点","hall","核对回执、安置与接班人。","查看终局","goals"]
	if s.turn>10200 and qualify().spare<4: return ["让下一班接手","school","四种岗位都需要接班人。学徒要跟着师傅学两个季度。","安排带教","school"]
	return ["回风镇的出路","hall","在地表立足、与地下谈判或争取地区管辖。多项可以并行。","查看三条路线","goals"]
