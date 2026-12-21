extends "res://sim/story.gd"
## Additional acts follow the player's public commitments. An existing save
## acquires these fields lazily; no retroactive event is injected on load.
const SIDE_CALENDAR={
	2066:"relay",2720:"basin",4124:"teacher_travel",5242:"bridge",
	8492:"clinic",10804:"remains",14296:"whiteout",14538:"last_bell"
}
func ensure_services() -> void:
	initialize_seams()
	if not s.has("services"):
		s["services"]={"pilot_ready":0,"pilot_used":0,"accepted":0,"pending":0,"priority":[],"declined":[],"reserve":"normal","aid_year":0,"guests":0,"sold":0,"lost_service":[0,0,0],"victory":{},"repairs_due":-1,"archive":[]}
	if not s.has("tracking"): s.tracking=-1
	if not s.has("counters"):s.counters={}
	if not s.has("site"):s.site={}
	if not s.services.has("partners_out"):
		s.services["partners_out"]=[]
		s.services["allied_history"]=[]
		s.services["water_orders"]="未接管"
		s.services["reissue_at"]=-1
		s.services["people_left"]={}
		s.services["evacuations"]=0
		s.services["first_known"]=0
		for slip in s.shipments:
			if slip[1]=="invited":s.services.first_known+=slip[2]
	if not s.services.has("setpoints"):s.services.setpoints=[0,0,0]
	if not s.services.has("first"):s.services.first=0
	if not s.services.has("next_link"):s.services.next_link=-1
	rebuild_links()
	open_ledger()
	init_neighbor()

func family_mark(house:int,mode:int) -> String:
	if house<0 or house>=s.homes.size(): return "名册中没有这户"
	var member=s.homes[house]
	if member.status!="local": return "该户已经启程或落户"
	if family_count(house)==0: return "该户没有可登记的成员"
	var queue=s.services.priority
	var declines=s.services.declined
	if mode==1:
		if house in queue: return "已列入优先申请"
		if queue.size()>=12: return "本批优先申请最多十二户"
		queue.append(house)
		declines.erase(house)
		detail(house,"已登记为下一批自愿申请。")
	elif mode==2:
		if house not in declines: declines.append(house)
		queue.erase(house)
		detail(house,"家庭希望留在地表，暂不参与抽签。")
	else:
		declines.erase(house)
		queue.erase(house)
		detail(house,"恢复参与公开分配。")
	pulse("paper")
	return ""

func seventh_permit() -> String:
	if not s.closure: return "这次没有开放额外接收名额。"
	if "seventh" in s.territory: return "由接管地的居民大会负责"
	if "seventh" in s.opponents: return "先恢复联络"
	if s.standing<50: return "地下声望至少 50"
	var d=quota_data()
	var held=maxi(0,s.services.pilot_ready-s.services.pilot_used)
	var free=d.free-held
	if free<=0: return "有空间，但还没获批"
	if s.services.get("pilot_due",0)>s.turn: return "审批正在进行"
	var cost={"parts":4,"steel":8}
	var msg=missing(cost)
	if msg!="":return msg
	spend(cost)
	s.services["pilot_due"]=s.turn+24
	s.services.pending=free
	remember("新增准入申请","向第七地壳城提交 "+str(free)+" 个新增名额的接收申请，十二天后答复。","under")
	news("听证安排在 "+D.date(s.turn+24)+"。","signal",true)
	return ""

func board_pilot(batch:int) -> String:
	if sealed():return "封山期间停运"
	if s.rail<=0 or at_work("rail")==0 or "L" not in s.grid:return "需要一个车次、运输工班和站灯"
	if s.turn<D.SEAL and s.turn+8>=D.SEAL: return "末班车无法及时抵达"
	var allowed=mini(batch,mini(s.services.pilot_ready-s.services.pilot_used,quota_data().free))
	if allowed<=0:return "需先取得第七城准入"
	var who=candidates(allowed)
	if who.is_empty():return "暂时没有符合整户条件的家庭"
	var n=board(who,"pilot",8)
	s.seventh_moved+=n
	s.services.pilot_used+=n
	s.rail-=1
	rebalance()
	return ""

func temporary_crew() -> String:
	if law("L05")!=1:return "尚未通过流动工证法"
	if s.services.guests>0:return "本季已经聘了工班"
	if sealed() or (s.turn<D.SEAL and s.turn+70>=D.SEAL):return "封山前来不及返程"
	var cost={"rail":1,"food":3100}
	var reason=missing(cost)
	if reason!="":return reason
	spend(cost)
	s.teams_base+=1
	s.services.guests=1
	news("临时受聘工班抵镇，季末按约返回原聚落。","north",true)
	return ""

func mutual_aid(id:String) -> String:
	if law("L08")!=0: return "需先通过山谷互保法"
	if s.services.aid_year==D.clock(s.turn).year: return "本年已经申请过支援"
	if id not in D.CONTACTS or s.relations.get(id,0)<60: return "需由信任达到 60 的地表盟镇批准"
	if sealed() or id in s.opponents or id in s.territory:return "这条线已经停运"
	var cost={"rail":1}
	var m=missing(cost)
	if m!="":return m
	spend(cost)
	s.services.aid_year=D.clock(s.turn).year
	s.voyages.append({"id":id,"at":s.turn+6,"kind":"mutual","from":s.turn})
	improve(id,-4)
	news("互保支援已送出，三天后接车。","north",true)
	return ""

# The date exists only for commitments signed with the withdrawal clause.
# During a pre-0.6.1 rewind the original ledger has no intervening request.
var legacy_water_replay=false

func water_request() -> void:
	if s.turn!=s.notes.get("claim_day",-1) or not flag("can_withdraw"):return
	if not s.voluntary or s.seventh_built or "withdraw" in s.choices:return
	note("restored_units",WaterScale.RETURNING)
	annotate("water_turn","许秋的便条","十五张盖过章的水票摆在我面前。今天已经让他们领足五份。水厂缺的那一截，等您回话。")
	issue("withdraw")

func services_tick() -> void:
	var t=s.turn
	if s.ended: return
	delegate_movement()
	water_request()
	river_tick()
	if t==13140 and (g_source() or built("exchanger")>0): issue("autumn_depot")
	if t==14210 and g_source() and s.stock.heat<1250: news("蓄热储量不足。可以在北站调入储热模块。","north",true)
	if t in SIDE_CALENDAR:
		var card=SIDE_CALENDAR[t]
		if card!="basin" or (not s.school_use and bonus("wall2")<2): issue(card)
	if t==14314 and g_source(): issue("nighttrain")
	if t==14356 and s.underground>0: issue("shelter_appeal")
	if t==s.services.get("pilot_due",-1):
		if s.standing>=45 and "seventh" not in s.opponents:
			var reserved=maxi(0,s.services.pilot_ready-s.services.pilot_used)
			var admitted=mini(s.services.pending,maxi(0,quota_data().free-reserved))
			s.services.pilot_ready+=admitted
			if admitted>0:
				annotate("audit","听证回信","批文到了，准接 %d 人。上车前先把各家的箱子系上同一种绳，免得到站时领错。"%admitted)
			news("第七城来电。新批准 %d 席，可安排专列。"%admitted,"signal",true)
			remember("第七城的听证回信","本次批准 "+str(admitted)+" 名居民进城。发车前还得确认城里有地方接收。","under")
		else:
			news("第七城要求先恢复合作，再申请名额。","gate",true)
		s.services.pending=0
	if s.voluntary and not s.seventh_built and t==s.services.get("volunteer_due",-1):
		issue("review")
	if s.rounds>0 and not flag("disputed") and s.objections>0 and t>=s.pledges.get("due",D.END)-32:
		note("disputed")
		issue("queue")
	if built("geo")>0: issue("geotrial")
	if built("exchanger")>0 and tech("A5"): issue("storage")
	if s.callup>0 and not flag("war_council"):
		note("war_council")
		issue("ink")
	if s.territory.size()>0 and not flag("returned") and s.turn>=s.territory.values()[0].since+142:
		note("returned")
		issue("returners")
	if t>=D.SEAL and t<D.REOPEN and g_source() and s.turn%14==1:
		pulse("train","heat")
	if t>D.REOPEN-14 and t<=D.REOPEN and (t-1)%2==1:
		if s.last.hot.geo>0 and tech("A6"):s.services.victory["geo"]=true
		if s.last.hot.discharge>0 and g_source():s.services.victory["heat"]=true
		if (s.last.hot.discharge>0 and g_source()) or (s.last.hot.geo>0 and tech("A6")):
			s.services.victory["nights"]=s.services.victory.get("nights",0)+1
	if t<D.SEAL and t>400 and t%730==0:
		s.services.archive.append([t,s.known.size(),s.trust,s.underground,s.resident_total,s.lost])
	if t%30==0 and s.turn>0 and t<D.SEAL and "L" in s.grid and at_work("rail")>0 and s.visited.size()>1:
		pulse("train","through")

func g_source() -> bool:
	return fixed("train") and built("exchanger")>0 and tech("E6")

func act_extra(kind:String,id:String,n:int) -> String:
	match kind:
		"nominate":return family_mark(n,int(id))
		"permit":return seventh_permit()
		"pilot":return board_pilot(n)
		"guest":return temporary_crew()
		"reopen":return reopening(id)
		"mine":return mine_order(id)
		"mutual":return mutual_aid(id)
		"zone":
			if n not in [-1,0,1,2]:return "这里不是街区"
			s.services.next_link=n
		"setpoint":
			var district=int(id)
			if district not in [0,1,2] or n not in [-2,0,2]:return "这个温度超出了阀门的调节范围。"
			s.services.setpoints[district]=n
		"serve":
			if n not in [0,1,2]:return "这个优先顺序无效。"
			s.services.first=n
		"reroute":
			var site=id
			if site not in s.budget or n not in [0,1,2]:return "无法改接"
			if not tech("A3"):return "需要 A3 分区热网。"
			if s.demand_links.get(site,-1)==n:return "已接入该区"
			var cost={"steel":5+Link.estimate(int(site),s.budget[site],n).extra,"parts":2}
			var err=missing(cost)
			if err!="":return err
			spend(cost)
			s.demand_links[site]=n
			rebuild_links()
			news("改接成功  /  "+D.PLANTS[s.budget[site]][0]+"接入"+D.DISTRICT_NAMES[n],"site_"+site)
		"tracking":
			if n not in [-1,0,1,2]:return "目标不存在"
			s.tracking=n
			if id=="":s.services.erase("pin")
			else:s.services.pin=id
		"heat_mode":
			if not id in ["normal","reserve","seal"]:return "没有这项调度"
			s.services.reserve=id
		_:return court_order(kind,id,n)
	return ""

func closure_choice(card:String,i:int) -> void:
	match card:
		"signed":
			if "seventh" in s.territory and not flag("gate_signed"):issue("gate_notice")
		"gate_notice":
			note("gate_signed")
			match i:
				0: s.services.water_orders="按原标准停止接收"
				1:
					s.services.water_orders="居民同意让出"
					s.voluntary=true
					s.services.pilot_ready=maxi(s.services.pilot_ready,quota_data().free+s.seventh_moved)
				2:
					s.services.water_orders="扩建后再开放"
					s.services.reissue_at=s.turn+60
					note("water_works")
					s.notes.works_due=s.turn+60
		"autumn_depot":s.services.reserve=["seal","reserve","normal"][i]
		"basin":
			if i==1:
				for h in range(422,452):
					if s.homes[h].status=="local" and h not in s.at_school:
						record_certificate(h,"河堤安置",92,"山谷学校")
						s.at_school.append(h)
				s.school_use=true
		"teacher_travel":
			if i==0:note("visiting",true)
		"water_turn":
			annotate("audit","第七城居民会","一百二十个人各让了一份水。食堂里多摆了二十四把椅子，发车那一栏还空着。")
			note("can_withdraw",i==1)
			if i==1 and not legacy_water_replay:note("claim_day",s.turn+60)
			s.services["volunteer_due"]=s.turn+1460
		"withdraw":
			if i==0:
				note("filter_running")
				annotate("water_turn","第七城水厂","旧净水机今天重新开起来了，每天补十五份。送回来的十五张票都盖上了新章。")
			elif i==1:
				note("restored_units",0)
				annotate("water_turn","接收窗口","换了十五个名字。退回来的那十五张票已经发还原主。")
			else:
				var view=quota_data()
				var detail_text="后面的三个位置先空着。已经拿到的批文还算数，等水够了再发车。"
				if view.gap>0:
					detail_text="已经上车的家庭照常接收。每天还缺 %d 份水，得给 %d 人补足。"%[view.used-view.daily,view.gap]
				annotate("water_turn","许秋的回信",detail_text)
				news(detail_text,"signal",true)
		"queue":
			if i==0:s.objections=maxi(0,s.objections-2)
			else:s.objections+=2
		"summit_debt":
			if i==0:note("floor_guaranteed")
		"bridge":
			if i==0:note("maintenance_discount")
		"returners":
			if i==0:
				for district in s.territory.values(): district.legitimacy=mini(100,district.legitimacy+17)
func tracked_step() -> Array:
	if s.tracking<0 or s.turn>=D.SEAL:return []
	var report=qualify_route_data()
	if s.tracking==0:
		if not tech("E1"):return ["科技 · 旧世界的线索","lab","修好雪道，再派考察队寻找镇上缺少的专业知识。","研究 E1","research:E1"]
		for id in ["college","springs","seeds"]:
			if not master_available(id):
				if id in s.exploring:return ["等待考察队","gate","考察队已出发。收到电报后选择带回人员和专业档案。","查看考察","region:"+id]
				return ["科技 · "+D.FINDS[id][5],"gate","在"+D.FINDS[id][0]+"寻找导师和档案，等待考察队返镇。","派出考察队","region:"+id]
		if built("lab")<1:return ["科技 · 分院","lab","建分院接纳导师。每个专业需要一名本地学员。","建设技术分院","construct:lab"]
		if not tech_ready():return ["科技 · 本地试点","school","找齐三门专业的导师，再送本地人去跟班。每门课要学两季。","查看试岗","school"]
		if tech("A6") and built("geo")==0:return ["科技 · 深层热源","boiler","建设热岩井，并给深井泵留出供电。","建造热井","construct:geo"]
		if tech("E6") and not fixed("train"):return ["科技 · 夏天进站","north","建设换热储库，再在原址改造蓄热列车。","查看改造","works_rail"]
		if not report.project:return ["科技 · 两种工程","lab","研究 A6 深井或 E6 运夏线。开工时间要早于封山。","选择科研目标","tech"]
		if built("geo")>0 and not "V" in s.set_power:return ["科技 · 深井尚未供电","grid","为热岩井留一路电。末七夜将检查实际运行。","安排供电","inspect"]
		if fixed("train") and built("exchanger")<1:return ["科技 · 储存余热","north","新建换热储库，储存夏季的热量。","规划换热储库","construct:exchanger"]
	if s.tracking==1:
		if built("embassy")<1:return ["外交 · 恢复联络","hall","需要公馆接待地表代表团，备好来年会谈的物资。","建设联络公馆","construct:embassy"]
		if partners().size()<2:return ["外交 · 聚落授权","gate","与外镇贸易或援助。信任达到 60 后，争取至少两份委托。","接洽地表聚落","region"]
		if not s.seventh_built or s.standing<60:return ["外交 · 地下水账","signal","向第七城申请扩建，取得 60 点地下声望。","查看水务账","summit"]
		if s.objections>0:return ["外交 · 名单外的家庭","hall","尚有 %d 户在等申诉结果，可拨款安置或复核。"%s.objections,"办理安置","summit:2"]
		if s.right>3 and s.award*5<mandate_population():return ["外交 · 安置专列","north","点亮北站灯，核对待发车人数和已落户家庭。","安排专列","summit:2"]
		if s.award*5<mandate_population():return ["外交 · 联席会议","hall","取得迁入协议，让至少两成受托居民落户。","协商份额","summit:1"]
	if s.tracking==2:
		if not tech("B3"):return ["管辖 · 寒区工业","mill","先研究耐寒合金，保留民用工班和粮食。","研究 B3","research:B3"]
		if built("foundry")<1:return ["管辖 · 工厂转产","mill","军工要占用民用生产能力。决定是否投入。","建设军工厂","construct:foundry"]
		if not report.control:return ["管辖 · 地区责任","gate","接管后要恢复供养。可选一座地下城或两个外部聚落。","地区管辖","control"]
	if s.handover.values().has(false):return ["关键岗位交接","school","四类岗位都得有人接班。早点给学徒安排试岗。","安排带教","school"]
	return ["等待极点降温","hall","路线的主要条件已经齐了。接下来准备越冬物资，复核资格和所有安置。","核对进展","goals"]

func qualify_route_data() -> Dictionary:
	var active=0
	for id in s.territory:
		var district=s.territory[id]
		if district.active and district.served*4>=district.total*3:active+=2 if id=="seventh" else 1
	return {"project":(tech("A6") and built("geo")>0) or g_source(),"control":active>=2}
func thermal_trial() -> Dictionary:
	# Representative conditions, no future weather samples or event RNG.
	var real=s
	var work=real.duplicate()
	work.stock=real.stock.duplicate()
	work.strata=real.strata.duplicate()
	s=work
	var report={"stores":[],"coal_start":s.stock.coal,"heat_start":s.stock.heat,"delivered":0,"deficits":0,"worst":0,"first":-1,"at_peak":0,"discharge":0,"critical":-1,"short":0}
	var circuits=s.set_power.slice(0,circuit_limit())
	var stock=work.stock
	var id=0
	for phase in [[30,-32],[53,-39],[7,-50]]:
		var days=phase[0]
		var start_coal=stock.coal
		var start_heat=stock.heat
		var local_worst=0
		var fuel_short=0
		var peak_capacity=0
		for j in days*2:
			s.turn=D.SEAL+id
			var virtual={"temp":phase[1]+(4 if j%2==0 else 0),"wind":3,"storm":1.0}
			var mining=extraction_shift(virtual,s.turn)
			var burn=ceili(circuits.size()/2.)
			var coal=stock.coal+mining
			var grid_ok=coal>=burn
			if not grid_ok: fuel_short+=1
			if grid_ok:coal-=burn
			var r=heat_report(virtual,circuits if grid_ok else [],coal,stock.heat)
			var left=capacity().coal
			work.strata.stock-=mining-mini(mining,maxi(0,coal-r.burn-left))
			stock.coal=mini(left,coal-r.burn)
			stock.heat=maxi(0,stock.heat-r.discharge)
			peak_capacity=maxi(peak_capacity,r.gross)
			if id==166:report.at_peak=stock.heat+r.discharge
			if r.discharge>0:
				report.delivered+=1
				report.discharge+=r.discharge
			if id>=166 and (r.discharge>0 or r.geo>0) and j%2==1:report.short+=1
			if r.gap>0:
				report.deficits+=1
				if report.first<0: report.first=id
				if r.gap>report.worst: report.critical=r.short.find(r.short.max())
				report.worst=maxi(report.worst,r.gap)
				local_worst=maxi(local_worst,r.gap)
			id+=1
		report.stores.append([start_coal,stock.coal,start_heat,stock.heat,local_worst,peak_capacity,fuel_short])
	s=real
	return report
func delegate_movement() -> void:
	var all=s.services.partners_out
	if s.services.reissue_at==s.turn:
		s.services.water_orders="水厂扩建，重新开放接纳"
		s.seventh_built=true
		s.voluntary=false
		s.services.pilot_ready=maxi(s.services.pilot_ready,quota_data().free+s.seventh_moved)
		news("新准入公告张贴在站台，可到单城专列安排迁居。","north",true)
	for index in range(all.size()-1,-1,-1):
		var item=all[index]
		var town=item.from
		if s.turn<item.depart:continue
		if town in s.opponents or sealed():
			if not item.waiting:
				item.waiting=true
				news(D.TOWNS[town][0]+"的客运暂停，合同未履行。","signal",true)
			continue
		if item.waiting:
			item.waiting=false
			item.at=s.turn+2*D.TOWNS[town][4]
		if not item.left:
			item.left=true
			s.services.people_left[town]=s.services.people_left.get(town,0)+item.count
			news("%s发来电报，%d 人已离站。"%[D.TOWNS[town][0],item.count],"signal")
		if s.turn<item.at:continue
		s.delivered[town]=s.delivered.get(town,0)+item.count
		s.services.allied_history.append([town,item.round,item.count,item.depart,s.turn])
		news("%s第 %d 批的 %d 份接收回执已核准。"%[D.TOWNS[town][0],item.round,item.count],"signal")
		all.remove_at(index)
		if all.is_empty():news("全部签约聚落交回落户凭证。","signal",true)

func reopening(which:String) -> String:
	if "seventh" not in s.territory:return "尚未接管"
	if which=="open":
		if quota_data().free<=0:return "需在原标准下留出空位，或另行扩容"
		s.services.water_orders="按实际余量放行"
		s.services.pilot_ready=maxi(s.services.pilot_ready,quota_data().free+s.seventh_moved)
	else:
		s.services.water_orders="按原标准停止接收"
		s.services.pilot_ready=s.services.pilot_used
		# Never discard residents to satisfy the new announcement.
		if s.seventh_moved==0:s.voluntary=false
	return ""
