extends "res://camp/guidance.gd"
## The same tasks drive the pinned advice, the route ledger and the jump
## to the correct tool. Displaying a task never modifies the simulation.
func climate_warning()->Array:
	if c.lost_since>=0:
		var expire=c.lost_since+14*1440
		return hint("议会要求限期补救","在 "+R.date(expire)+" 前补足水和粮、接通暖气。生病的人要少于全镇三成。","查看居民","population",true)
	for key in ["water","food","coal"]:
		if s.store[key]+cargo_on_road(key)>maxi(1,ceili(need_per_hour(key)*6.)):continue
		var link=need_item(key)
		var word=R.NAMES[key]
		var reason="先安排生产。"
		var act=link[1].get_slice(":",1)
		if act in s.buildings:reason=job_text(act)
		elif key=="water":reason="井水有限。去河边建汲水站，先让两个人守着。"
		elif key=="food":reason="去红棚车和老粮窖找粮。自己建温室后，得接上暖气才能收菜。"
		else:reason="去锅炉旧址拾煤。西山队回来以后，建采煤场才能过冬。"
		if key=="food" and first_chilly("glass")!="":
			var id=first_chilly("glass")
			return hint("温室停产，粮快吃完了",job_text(id),"去看温室","select:"+id,true)
		return hint(word+"不够再用六小时",reason,link[0],link[1],true)
	if beds<s.population:
		var type="dorm" if researched("C1") else "house"
		if not staged(type):return hint("还有人等着搬家","还缺 %d 张床。新屋盖好以后记得接通暖气。"%(s.population-beds),"选一块住宅地","place:"+type,true)
	return []

func first_chilly(type:String)->String:
	for b in s.buildings.values():
		if b.kind==type and b.enabled and not b.warm:return b.id
	return ""

func need_heat_beyond()->Array:
	var id=first_cold_home()
	var kind=first_chilly("glass")
	if id=="" and kind!="":id=kind
	if id=="" and thermal_gap>0:
		for home in heat_clients():
			if home.heat_need>home.heat_sent:id=home.id;break
	if id=="" or staged("pipe"):return []
	var room=s.buildings[id]
	if not room.connected:return hint(title(id)+"还没接暖气","点下方按钮，再点「预览最近的接法」，预览材料后确认。","从门前接管","pipe_home:"+id,true)
	for b in s.buildings.values():
		if b.kind in R.BOILERS and b.kind!="station" and not b.connected:
			return hint("炉房还没接到住处",title(b.id)+"的管子没接出门。把它和现有暖管接起来。","接入暖管","pipe_home:"+b.id,true)
	if room.door not in safe_doors:return hint("这条管线不热","管道已接好。查看供暖图，给上游炉房留人和煤。","看供热图","layer:heat",true)
	if room.vouchers>=0 and room.vouchers<room.heat_need or thermal_room>=thermal_load and heat_clients().any(func(b):return b.vouchers>=0):
		return hint(heat_title(id)+"没领够暖券","本班还少 %d 张。查看这栋楼的手动配额，或恢复自动分配。"%(room.heat_need-room.heat_sent),"调拨暖券","desk:warmth:"+id,true)
	if s.buildings.station.lock<4 and arrived("station")<4:
		return hint("北站的炉火不够","本班还有 %d 张暖券没送到。给北站多留一名司炉工，最多能留四人。"%thermal_gap,"安排司炉工","select:station")
	if not staged("heater") and not staged("plant"):return hint("暖气用完了","建锅炉房以后，接一段暖管到缺热的那片管网。","增建小锅炉","place:heater",true)
	return []

func next_place(key:String)->String:
	if known_trail(key):return key
	return next_place(A.SITES[key][2])

func search_hint(key:String,title1:String,why:String)->Array:
	var place=next_place(key)
	var team=team_at(place)
	if team.size():return hint(A.name_of(place)+"的队伍在外","回到北站约需 "+R.span(party_time(team))+"。可以先做别的安排，抵达时会收到电报。","追踪考察队","region:"+place)
	if key!=place:why="先去"+A.name_of(place)+"找线索。"+why
	return hint(title1,why,"去"+A.name_of(place),"region:"+place)

func facility_hint(kind:String,note:String)->Array:
	var id=live_id(kind)
	if id in s.projects:return hint(title(id)+"正在施工",job_text(id),"查看进度","select:"+id)
	if id in s.buildings:return hint("让"+title(id)+"开工",job_text(id),"安排人手","select:"+id)
	if grade(kind)!="" and kind in R.REQUIRE:return hint("还缺一项技术",grade(kind),"安排科研","desk:study:"+R.REQUIRE[kind])
	var shortage=missing(price_of(kind))
	if shortage!="":return hint("先备好"+R.SPECS[kind][0]+"的材料",shortage+"可以查看现有收支，或从外面运回来。","看建设用料","page_plan:"+kind)
	return hint("建"+R.SPECS[kind][0],note,"选择位置","place:"+kind)

func responsibility_hint()->Array:
	# Use the same service state as the district's own panel, even if
	# the currently pinned campaign path is science or diplomacy.
	for key in A.POST:
		var town=c.towns[key]
		if not town.rule or key in c.front:continue
		var place=A.name_of(key)
		var open="region:"+key+":command"
		if public_delivery(key) and not town.scarcity:continue
		if town.scarcity:
			return hint(place+"有人没领到补给","公所报了 %d 人的缺口。先核对当地口粮和公共设施，再决定送哪种物资。"%town.scarcity,"查看公所","region:"+key+":government",true)
		if not town.handover:
			if not working_kind("office") and not staffed_or_changing("office"):
				return facility_hint("office","先建联络处，每班安排一人交接。"+place+"的补给单在等签字。")
			var when=next_protest(key)
			var why=force_budget(key,"relieve").why
			var note=why if why else "到管辖页派车，第一批补给签收后办完交接。"
			if when>=0:note+=D.date(when)+"前未发车，争议升一级。"
			return hint(place+"在等交接",note,"核对交接单",open,true)
		if town.get("crisis",false) or town.debt:
			return hint(place+"申请检修","公所要修"+P.DISPATCH[key][2]+"。需"+R.bill(repair_cost(key))+"和一趟专列。","核对修理单",open,true)
		if town.outage>=2 and not working_kind("office"):return facility_hint("office",place+"与北站的联络中断了。让联络处每班留一人。")
	return []

func winter_dues()->Dictionary:
	var cost={}
	for key in A.POST:
		var t=c.towns[key]
		if not t.rule or not t.handover:continue
		var bill=upkeep(key)
		for good in bill:cost[good]=cost.get(good,0)+bill[good]
	return cost

func district_advice()->Array:
	var entries=[]
	var protected_people=0
	for key in A.POST:
		var town=c.towns[key]
		if town.rule and town.handover:
			entries.append(key)
			protected_people+=P.people(town)
		var tracking=public_delivery(key)
		if tracking:return hint(A.name_of(key)+"的交接",tracking,"看公所","region:"+key+":government")
	if c.front:
		var key=c.front.keys().front()
		for other in c.front:
			if c.front[other].eta<c.front[key].eta:key=other
		var front=c.front[key]
		var action={"out":"正在赶路","dispute":"民用货运暂停","back":"正在返程"}[front.phase]
		var health="其中 %d 人受伤。"%front.wounded if front.wounded else ""
		return hint(A.name_of(key)+"的消息","%d 人在外。"%front.team.size()+health+action+"，"+D.date(front.eta)+("班返站。" if front.phase=="back" else "班再来电。"),"查看队伍","region:"+key+":command")
	if entries.is_empty():return []
	var when=D.clock(c.shift)
	var supplies=winter_dues()
	var open="desk:handover"
	if when.q<2:
		var left=ceili((366-c.shift%730)/2.)
		var warning=missing(supplies)
		var note="%d 天后要给 %d 处公所拨出%s。"%[left,entries.size(),R.bill(supplies)]
		if warning:
			var kind="parts" if s.store.parts<supplies.parts else "coal"
			return hint("先备好辖区越冬用料",note+warning,"核对"+R.NAMES[kind],"goods:"+kind,true)
		return hint("辖区有 %d 人要过冬"%protected_people,note+"目前库存足够，联络处每班留一人。","查公所收支",open)
	if when.q==2:
		var paid=entries.filter(func(k):return c.towns[k].get("paid_up",-1)>=(when.year-1)*730+366).size()
		var delivered=0
		for k in entries:delivered+=c.towns[k].get("last_supply",0)
		var bill_notice="本冬 %d 处公所的用料都已拨付。"%paid if paid==entries.size() else "还有 %d 处缺越冬用料。"%(entries.size()-paid)
		return hint("各地的冬季值守",bill_notice+"昨天合计发了 %d 份粮。"%delivered,"查公所收支",open,paid!=entries.size())
	return hint("公所的春季清点","%d 处公所，%d 人在册。可以查各地库存和上个冬天的应急粮。"%[entries.size(),protected_people],"看辖区记录",open)

func beyond_advice()->Array:
	var checks=climate_warning()
	if checks.size():return checks
	var concern=responsibility_hint()
	if concern:return concern
	if c.shift>=D.SEAL and c.shift<D.REOPEN:
		var peak=ceili((D.REOPEN-c.shift)/2.)
		if peak<=7:
			return hint("最后七夜","已经守过 %d 夜。"%c.peak+"还要保证热源、供电和暖管一起运转。" if c.act=="heat" else "山口再封 %d 天。检查水、粮和暖气。" % peak,"看供热图","layer:heat",true)
		return hint("山口封闭","还有 %d 天开山。考察队和货车过不来，检查电泵、温室和热源。"%peak,"看本地供给","desk:power")
	if c.shift>=D.REVIEW:
		return hint("春末交接","还要值守 %d 班。北站、汲水站、温室、热源都要有人接班，电泵可自动供水。"%maxi(0,D.END-c.shift),"看交班记录","desk:records:review",true)
	if c.shift>=D.REOPEN:
		return hint("山口重新开放","再过 %d 天开始逐班交接。先在「带教」核对四个接班岗位，别让水、饭和暖气断了。"%ceili((D.REVIEW-c.shift)/2.),"查接班情况","desk:mentors")
	if c.shift>=D.SEAL-60:
		return hint("山口即将封闭","还有 %d 天。趁现在接回考察队，补足过冬的储备。封山后列车停开 90 天。"%ceili((D.SEAL-c.shift)/2.),"看本地供给","desk:power",true)
	if s.projects.size():
		var order=s.projects.values().front()
		return hint("工地 · "+title(order.id),job_text(order.id)+"可以先安排其他工作。","去工地","select:"+order.id)
	var warm=need_heat_beyond()
	if warm.size():return warm
	if not count_kind("pump"):return facility_hint("pump","东井的水会用完。沿河找块平地，汲水站建好以后给它留人。")
	if not count_kind("glass"):return facility_hint("glass","种菜要有水和暖气。选一处离暖管近的空地。")
	if not "ridge" in s.explored and not team_at("ridge").size():
		return search_hint("ridge","去西山找煤","卸煤台的煤会搬完。派考察队到西山旧道。等煤层图送回北站，就能在含煤的地块上开井。")
	if "ridge" in s.explored and not count_kind("pit"):return facility_hint("pit","点「选择位置」打开煤层图。把井场移到西坡，橙红色的煤层最厚。确认前看一眼满班产量。")
	if not count_kind("reuse"):return facility_hint("reuse","镇上的木料和废钢有限。工场能持续回收，给温室、房子和管线备料。")
	if s.waiting.size() and not count_kind("warehouse"):
		var crate=s.waiting.front()
		return hint("北站等着卸货","站台上还压着 "+R.amount(crate.item,pending_for(crate.item))+"。腾出库位，或加盖一座仓库，就能把货卸下来。","建仓库","place:warehouse")
	for promise in c.pledges:
		if promise.result=="pending":
			var subject=topic_for_record(promise)
			var result=check_seat(subject)
			if result[0]:continue
			var link=FloorBook.TERMS[subject][3]
			return hint(D.SPEAKERS[promise.seat]+"等你兑现承诺",R.date(R.OPEN+promise.due*720)+" 前，"+promise.goal+"。"+result[1],"去安排",link,true)
	if not count_kind("lab"):return facility_hint("lab","研究员要有地方画图、做实验。建好科研站，白班和夜班各聘一位工程师。")
	if not lab_seats() and not s.workers.any(func(w):return w.contract!="" and w.day==is_day() and w.contract in s.buildings and s.buildings[w.contract].enabled):
		return hint("科研站缺人",lab_issue(),"查科研班表","desk:hiring")
	if not c.queue.size() and c.tech.size()<4:return hint("重开技术室","先排「雪道与修车棚」，就能多派一队。点未完成的项目，会一起列出前置。","看科研进度","desk:study:E1")
	if not "start" in c.skills and c.hand.size()<4:return hint("有人会做，也要有人接班","给四个关键岗位安排学徒。正式交班前，学徒要在岗学满两季。","安排带教","desk:plans:apprentice")
	if c.shift<260 and c.vote<0:return hint("开第一次镇议会","选一份草案进入议场，点反对的代表听取质询。本季有三次发言机会，争取五票就能通过。","去议会","desk:vote")
	if not s.explored.has("lodge") and garrison_empty() and c.shift<28:
		return search_hint("lodge","东岸有人点了灯","去东岸护路屋看看。先备好要带的水和粮，找到人后再决定怎么帮他们。")
	if c.flags.get("debt_end",0)>c.shift:
		return hint("给灰岭留好钢材",R.year_short(R.OPEN+c.flags.debt_end*720)+" 早班要付 45 块废钢。现在仓里有 %d 块。"%s.store.iron,"看废钢收支","goods:iron")
	if not c.closed and c.act!="heat":
		if c.act=="treaty" and not count_kind("office"):return facility_hint("office","联络处建好后，给它留一名值班员。可以先和邻镇通电报，派车送货。")
		return hint("北站还在等车","眼下偶有几张车票。可以先同邻镇联系，送一趟急需的货物。","看地区图","trips")
	if c.hand.size()<4 and c.shift>D.SEAL-730:
		return hint("有人还没学会接班","只剩 %d 天封山。检查还缺哪个岗位，给对应设施留足人手。"%ceili((D.SEAL-c.shift)/2.),"查接班情况","desk:mentors")
	if c.objections and c.signed and not c.stranded and c.lost_since<0:
		return hint("落选者的安置",pilot_quote("counsel").body,"核对安置单","desk:plans:counsel")
	if c.act=="rule" and c.front.size():
		return district_advice()
	var steps=route_tasks(c.act)
	for row in steps:
		if row[0]:continue
		if row[5].begins_with("desk:study:") and row[5].get_slice(":",2) in c.queue:
			var goal=row[5].get_slice(":",2)
			return hint(D.TECH[goal][0]+"已排入","排在第 %d 项。当前在做「%s」，等前面的试制通过会自动接上。"%[c.queue.find(goal)+1,D.TECH[c.queue[0]][0]],"查当前课题","desk:study:"+c.queue[0])
		if c.act=="heat" and row[5]=="layer:heat" and c.shift<D.SEAL:
			var gap=ceili((D.SEAL-c.shift)/2.)
			var notice="还有 %d 天。井群要电，储库要蓄热。先核对冬天的用量和接班人手。"%gap
			if c.queue.is_empty() and c.tech.size()<D.TECH.size():return hint("研究计划已完成","距封山还有 %d 天。科研站空下来了，可以安排下一个课题。"%gap,"安排科研","desk:study")
			return hint("封山前的准备",notice,"看本地供给","desk:power")
		return hint(row[1],row[3],row[4],row[5])
	if c.shift<D.CEASE:return hint("随时留意北站来电","旧车次偶尔还有空位。考察远方的聚落，看看谁愿意和回风镇互通有无。","看地区图","trips")
	if c.hand.size()<4:
		return hint("上岗前先跟班","水、热、口粮和铁路已有 %d 项学成。学徒要跟当班工人练习，给缺人的岗位留一名熟手。"%c.hand.size(),"看接班进度","desk:mentors")
	if c.act=="rule":
		var care=district_advice()
		if care:return care
	if c.queue.is_empty() and c.tech.size()<D.TECH.size():return hint("科研站等新课题","已经完成 %d 项试制。现在没有在研课题，可以安排下一项。"%c.tech.size(),"选研究课题","desk:study")
	if c.act=="treaty":
		var score=scorecard()
		var capacity_margin=score.deep*5-score.u
		if capacity_margin<=8:return hint("新名额快不够了","回风已有 %d 人凭新协议落户。受托居民再增加 %d 人，就需要更多名额。"%[score.deep,maxi(1,capacity_margin+1)],"核对各城名额","desk:routes:treaty")
		var remaining=ceili((D.SEAL-c.shift)/2.)
		return hint("守住安置协议","已落户 %d 人，现需 %d 人。距封山还有 %d 天。两镇信任要守住 60，最后 30 天逐班核对供给。"%[score.deep,score.quota,remaining],"看安置回执","desk:records:trains")
	return hint("准备过冬","协议和工程仍要有人照管。"+heat_estimate(),"看供热和用电","desk:power")

func garrison_empty()->bool:
	return parties().size()<trip_capacity() and team_at("lodge").is_empty()

# Review the frozen result. No prospective construction orders or new
# diplomatic offers belong on the routes page after handover.
func reviewed_tasks(route:String,score:Dictionary)->Array:
	var rows=[]
	var account=result_notes(score)
	var finished=score.duration>=60
	var checked=not c.get("audit_gap",false) and score.spare==4 and finished
	rows.append([checked,"交接班表","%d / 60 班"%score.duration,account[0],"查交接班","desk:records:review"])
	rows.append([score.u>0 and score.g>=score.limit and finished,"全镇受托居民","%d / %d 人"%[score.g,score.u],"有 %d 人得到保障，最低要求 %d 人。各地原有居民和从镇里迁去的人分别登记，每人只计一次。"%[score.g,score.limit],"交接总表","desk:handover"])
	if route=="heat":
		rows.append([score.graduates==3,"专业带教","%d / 3 个专业"%score.graduates,"低温材料、深层能源和受控农业都需要能独立当班的毕业生。","查带教","desk:mentors"])
		rows.append([score.tech,"封山前的工程验收","完成" if score.tech else "未完成","封山前要完成专业带教，建成热岩井群或运夏线，并通过连续一周的试车。","查供热","desk:power"])
		rows.append([score.flags[0],"末七夜至春末","%d / 7 夜"%score.peak if score.tech else "未参加验收",account[1],"冬季记录","desk:records:winters"])
	elif route=="treaty":
		rows.append([score.allies>=2,"聚落委托","%d / 2 处"%score.allies,"按约拿到份额、交接时仍在履约的聚落才能计入。","看外镇来信","desk:records:public"])
		rows.append([score.deep>=score.quota and score.deep>0,"新协议落户人数","%d / %d 人"%[score.deep,score.quota],account[2],"查落户回执","desk:records:trains"])
		var deals=score.pledge and not c.objections and score.allies>=2
		var disputes="还有 %d 人在等安置答复。"%c.objections if c.objections else "没有待处理的安置申诉。"
		if score.allies<2:disputes="交接时，有效的聚落委托还差 %d 份。"%(2-score.allies)+disputes
		rows.append([deals,"协议履行与安置","已办结" if deals else "未达成",("尚有未履行的协议。" if not score.pledge else "")+disputes,"决定和来信","desk:records"])
	else:
		var kept=[]
		for id in score.held:kept.append(A.name_of(id))
		var list="完成交接的是"+"、".join(kept)+"。" if kept else "没有地区完成连续交接。"
		rows.append([score.below>=1 or score.ground>=2,"连续交接的地区","地下 %d    地表 %d"%[score.below,score.ground],list+"要守住一座地下城或两座地表聚落。","公所收支","desk:handover"])
		var least=ceili(score.annex*.75)
		rows.append([score.annex>0 and score.governed>=least and finished,"当地原有居民","%d / %d 人"%[score.governed,score.annex] if score.annex else "没有接管",account[3],"各地来信","desk:records:public"])
	return rows

func route_tasks(route:String)->Array:
	if s.ended and c.report:return reviewed_tasks(route,c.report)
	var tasks=[]
	var score=scorecard()
	if route=="heat":
		var stations=count_kind("lab")
		var employed=s.workers.filter(func(w):return w.contract!="").size()
		tasks.append([stations>0 and employed>0,"建科研站，招研究员","已聘 %d 人"%employed,"从工程师中分别招募两班人手。全镇研究同一项，第二站提速 50%，第三站再加 25%。","招募与培养" if stations else "建科研站","desk:hiring" if stations else "place:lab"])
		var schools=c.graduates.size()
		var topic=""
		for k in H.STUDY:
			if k not in c.graduates and k not in c.academy:topic=k;break
		var button="desk:mentors"
		var action="看带教"
		var instructions="三个专业都有人能独立当班了。"
		if topic:
			var subject=H.STUDY[topic]
			if topic not in c.archives:
				var end=H.EXPERTS[topic][1]
				var site=next_place(end)
				button="region:"+site
				action="去"+A.name_of(site)
				instructions="先到"+A.name_of(site)+"，再去"+A.name_of(end)+"找"+subject+"的老师和资料。" if end!=site else "派考察队到"+A.name_of(site)+"，找"+subject+"的老师和资料。"
			elif topic not in c.teachers:
				action="聘请老师";button="desk:plans:teach";instructions="已带回"+subject+"资料。到工程页聘请合作导师。"
			else:instructions="已找到"+subject+"老师和资料。打开带教页，给这个专业安排学徒。"
		elif schools<3:
			instructions="%d 个专业还在上课。保持科研站有人值班，毕业时北站会收到消息。"%c.academy.size()
		tasks.append([schools>=3,"培养三种专业人才","%d / 3"%schools,instructions,action,button])
		var rails=c.train or (not researched("A6") and (researched("E6") or "E6" in c.plans))
		var focus="E6" if rails else "A6"
		var planned=focus in c.queue
		var details="选「深层热岩井群」或「运夏线」，再点「排入研究」。所需的基础技术会依次排在前面。"
		if planned:details="「"+D.TECH[focus][0]+"」排在第 %d 项，前面的课题试制完成后自动开始。"%[c.queue.find(focus)+1]
		if researched(focus):details="已完成「"+D.TECH[focus][0]+"」试制，可以动工了。"
		tasks.append([researched(focus),"选一条供热方案","已试制" if researched(focus) else "已排入" if planned else "热岩井或运夏线",details,"看研究顺序" if planned else "打开技术室","desk:study:"+focus])
		var target="exchanger" if rails else "geo"
		var choice="place:"+target
		if count_kind(target):choice="select:"+live_id(target)
		if not count_kind("plant") and not rails:choice="place:plant"
		if rails and count_kind("exchanger") and not c.train:choice="desk:plans:summer"
		tasks.append([route_ready(),"把热源接到住宅","已建成" if route_ready() else "待施工","深井要电和暖管。运夏线需要货运站场和换热储库，再到工程页安排通车。","看热源工程",choice])
		tasks.append([c.flags.get("tested",false),"试车七天","通过" if c.flags.get("tested",false) else "还要试车","在封山之前，让有暖气的住宅连续使用新设备一周。储库要到零下 7 度才放热。","安排试车","desk:plans:trial"])
		tasks.append([c.peak>=7 and c.peak_bad<0,"撑过最后七夜","%d / 7 夜"%c.peak,"最后七夜至春末，地表供热要照顾至少 %d 人。"%score.req,"查看热网","layer:heat"])
	elif route=="treaty":
		var dest="seventh"
		for key in A.CITIES:
			if key in s.explored:dest=key;break
		var point=next_place(dest)
		var friend="south"
		var allied=partners()
		for key in A.SURFACE:
			if key not in allied:friend=next_place(key);break
		var issue=""
		for city in c.signed:
			if c.towns[city].rule:continue
			for signer in c.signed[city].signers:
				if signer in allied:continue
				friend=signer
				var town=c.towns[signer]
				if town.rule:issue=A.name_of(signer)+"已由本镇接管。交还自治后才能恢复原来的委托。"
				elif signer in c.front:issue=A.name_of(signer)+"的交通中断了。先停战，再恢复委托。"
				elif town.trust<60:issue="%s的信任降到 %d。送去急需的物资，签收后再查是否恢复到 60。"%[A.name_of(signer),town.trust]
				else:issue=A.name_of(signer)+"还没续签委托。去联络页请他们重新授权。"
				break
			if issue:break
		var local_office=live_id("office")
		var office_note=office_issue()
		if office_note=="":office_note="联络处有人接听电报。现在可以去地区图签委托、查水账。"
		tasks.append([count_kind("office")>0,"建联络处",office_status(),office_note,"看联络处" if local_office!="" else "选位置","select:"+local_office if local_office!="" else "place:office"])
		tasks.append([allied.size()>=2 and not issue,"恢复签约镇的委托" if issue else "取得两个聚落的委托","待恢复" if issue else "%d / 2"%allied.size(),issue if issue else "探明地表聚落。在联络页给他们送货，信任到 60 后，请他们签委托。","去"+A.name_of(friend),"region:"+friend])
		tasks.append([c.trust>=60 and dest in s.explored,"同地下城取得联系","声望 %d / 60"%c.trust,"公告附有第七城的地址。派考察队去接待站，核账或派车履约，提高地下声望。" if c.closed else "先走东岸护路屋和编组站，找到第七城。派车履约或核账，提高地下声望。","去"+A.name_of(point),"region:"+point])
		tasks.append([not c.signed.is_empty(),"争取空位，分给各镇","%d 城签字"%c.signed.size(),"谈让渡或扩容，点「试分名额」先看保底份额。双方都签字后再按名单发车。","核对接待站","region:"+point])
		var order="给接待站送交名单，安排专列。只有收到落户回执才计数，早年车票另记。"
		var target_city=point
		var booked=0
		var pending=""
		for key in c.signed:
			if c.towns[key].rule:continue
			booked+=c.signed[key].pledged.get("home",0)
			if c.towns[key].claim:pending=key
		if issue:
			target_city=friend
			order=issue
		elif pending!="":
			target_city=pending
			var pact=c.signed[pending]
			var timing=waiting_plan(pact)
			if not timing.waiting:order="乘客都上车了，等%s发回 %d 人的回执。"%[A.name_of(pending),c.towns[pending].claim]
			elif pact.get("delay",""):order=pact.delay
			elif not pact.active:order="名单已经签好。到%s的联络页点「按名单发车」，还有 %d 人等车。"%[A.name_of(pending),timing.waiting]
			elif not c.trains:order="本季专列已用完。%d 人还在等车，下一季会继续发车。"%timing.waiting
			else:order="列车已经排好。%d 人还在等车，至少要 %d 趟，各地分开发车。"%[timing.waiting,timing.trips]
		elif booked>0 and booked<score.quota:
			var candidates=[]
			for key in A.CITIES:
				if key not in s.explored or c.towns[key].rule:continue
				var vacant=headroom(key).extra
				if vacant>0 and pact_proposal(key,"share").local>0:
					candidates.push_front(key)
				elif not c.towns[key].expanded:candidates.append(key)
			var gap=score.quota-booked
			if candidates.is_empty():
				for key in A.CITIES:
					if key not in s.explored:target_city=next_place(key);break
				order="回风还差 %d 席。先去%s，找另一座有余地的地下城。"%[gap,A.name_of(target_city)]
			else:
				target_city=candidates.front()
				var station_name=A.name_of(target_city)
				if headroom(target_city).extra>0 and pact_proposal(target_city,"share").local>0:
					order="回风还差 %d 席。%s尚有 %d 个空位，点「试分名额」再谈一轮。"%[gap,station_name,headroom(target_city).extra]
				elif c.towns[target_city].get("expand_at",0)>0:order="回风还差 %d 席。%s正在扩建。机修厂要有人值班，完工后再签。"%[gap,station_name]
				else:order="回风还差 %d 席。去%s核账，协商让渡或合建扩容工程。"%[gap,station_name]
		elif score.deep>=score.quota and score.pledge:
			order="已有 %d 人凭协议落户。继续保持各镇信任，回风镇每多承担 5 人，就要多准备 1 个名额。"%score.deep
		elif not score.pledge:
			for city in c.signed:
				if c.towns[city].scarcity:
					target_city=city
					order=A.name_of(city)+"未能供足居民所需。去联络页核对配额和供应。"
					break
		var done=score.deep>=score.quota and score.allies>=2 and score.pledge and not issue
		tasks.append([done,"发车并取得回执","%d / %d 人"%[score.deep,score.quota],order,"看北站回执" if done else "去"+A.name_of(target_city),"desk:records:trains" if done else "region:"+target_city])
		var settled=not c.objections and not c.signed.is_empty()
		var note="本轮的安置申请已经办完。下次签约后，留意新的申请。" if settled else "让本地居民有暖屋，再拨出粮食和铺盖。"
		tasks.append([settled,"安排没上车的人","已办结" if settled else "%d 人在等"%c.objections if c.objections else "等分配名额",note,"查看安置记录" if settled else "拨安置费","desk:plans:counsel"])
	else:
		var place="seventh"
		var controlled=0
		var ground=0
		var copied=0
		var priority=0
		for key in A.POST:
			var t=c.towns[key]
			var urgency=0
			if t.rule:
				if key in A.CITIES:controlled+=1
				else:ground+=1
				if t.handover:copied+=1
				urgency=1
				if t.unrest>2 or t.scarcity or t.get("crisis",false):urgency=4
				if not t.handover:urgency=5 if not public_train(key) else 3
			if key in c.front:urgency=2
			if urgency>priority:
				place=key
				priority=urgency
		var authority=controlled>=1 or ground>=2
		var handed=ground+controlled>0 and copied==ground+controlled
		if not authority and ground==1 and priority==1:
			for key in A.SURFACE:
				if key in s.explored and not c.towns[key].rule:
					place=key
					break
				if known_trail(key) and not c.towns[key].rule:place=key
		var route_to=next_place(place)
		var path="region:"+route_to+":command"
		var destination=A.name_of(route_to)
		var approved=c.budgets.get("mobilise",false)
		var foundry=live_id("foundry")
		tasks.append([researched("B3"),"试制耐寒合金","已试制" if researched("B3") else "等待试制","先在科研页安排耐寒合金。试制时要给机修厂留人和用料。","查看科研","desk:study:B3"])
		tasks.append([count_kind("foundry")>0 or approved,"建军工厂","%d 座"%count_kind("foundry"),"军工厂和机修厂共用工人、钢材和煤。","看军工厂" if foundry else "去选址","select:"+foundry if foundry else "place:foundry"])
		var funding="议会已授权。满 240 点停工，领用后再生产。" if approved else "停收后到工程页提出预算。议会九席中要有五席赞成。"
		tasks.append([approved,"核准动员经费","产能 %d / 240"%c.industry,funding,"查看预算","desk:plans:mobilise"])
		var ready=place in s.explored and (g_can_move(place) or c.towns[place].rule or place in c.front)
		var how="沿线已能通车。出发前检查可用车次和补给。"
		var button="查看管辖"
		var action=path
		if place not in s.explored:
			how="派队前往"+destination+("找线索。" if route_to!=place else "，等队伍回来后再安排车次。")
			button="去"+destination
		elif not ready:
			how=yard_issue()
			if live_id("yard"):
				button="看货运站场"
				action="select:"+live_id("yard")
			elif not researched("E1"):
				button="研究雪道"
				action="desk:study:E1"
			else:
				button="建货运站场"
				action="place:yard"
		elif not road_rank(place) and staffed_or_changing("yard") and not working_kind("yard"):
			how="线路已通。站场正在换班，等值班员走到站台即可发车。"
		tasks.append([ready,"打通前往外地的线路","专列 %d 趟"%c.trains,how,button,action])
		var why="在管辖页接管一座地下城或两个地表聚落。掠夺与自卫都不算接管。"
		if place in c.front:why="队伍在外。"+D.date(c.front[place].eta)+"会收到下一份电报。"
		elif not authority and ready and approved:
			var issue=force_budget(place,"take").why
			if issue:why=issue
		elif authority:why="最后 60 班要维持管辖，原居民中至少四分之三要持续得到供养。"
		tasks.append([authority,"地区管辖","地下 %d    地表 %d"%[controlled,ground],why,"去"+destination,path])
		var note="等交接簿到站，在管辖页派车送去首批补给。"
		var link=path
		var label="办交接"
		if public_delivery(place):note=public_delivery(place)
		elif place in c.front and c.front[place].phase=="back":note="交接簿在返程车上。可先核对联络处值班情况。"
		elif not handed and c.towns[place].rule and place not in c.front and not working_kind("office"):
			note=office_issue()
			label="看联络处" if live_id("office") else "建联络处"
			link="select:"+live_id("office") if live_id("office") else "place:office"
		elif handed:
			note="每年入冬拨出"+R.bill(winter_dues())+"。保持联络，及时处理缺口。"
			link="desk:handover";label="查各地收支"
		tasks.append([handed,"移交公所和日常供给","已交接 %d / %d 处"%[copied,ground+controlled],note,label,link])
	return tasks

func g_can_move(place:String)->bool:
	return staffed_or_changing("yard") or road_rank(place)>0
