extends "res://camp/chronicle.gd"
## Call once for each completed 12-hour shift. Non-delivery follows people
## through a move, not just whichever room happens to be cold on the last day.
func current_welfare()->Dictionary:
	var fewer=maxi(int(c.need.get("food",0)),ceili(c.need.get("water",0)/2.))
	var cold=maxi(maxi(0,s.population-warm_count-s.outbound-c.forces),c.need.get("cold",0))
	var count=mini(s.population,maxi(fewer,cold))
	var in_town=s.population-count
	var separated=0
	var annex=0
	var behind=0
	for key in A.POST:
		var city=c.towns[key]
		if city.arrived>=0:
			var people=city.base+city.get("guest_count",0)
			annex+=people
			behind+=mini(people,city.scarcity)
		if city.scarcity>0 and key in c.signed:separated+=mini(city.scarcity,c.signed[key].given.get("home",0))
	return {"short":count,"surface":in_town,"annex":annex,"bad":behind,"deep":separated,"cold":cold,"deficit":fewer}

func audit_households(result:Dictionary):
	var missed=int(result.short)
	if missed:
		for actors in [s.neighbors,s.workers]:
			for person in actors:
				if missed<=0:break
				if person.field=="":c.audit[person.pid]=c.shift;missed-=1
	if result.deep:
		var skip=result.deep
		for person in c.people:
			if person.where in A.CITIES and c.towns[person.where].scarcity>0 and skip>0:
				c.audit[person.id]=c.shift;skip-=1
	for group in c.stranded:
		for id in group.ids:c.audit[id]=c.shift
	for key in A.POST:
		var town=c.towns[key]
		if town.arrived<0:continue
		var n=town.base+town.get("guest_count",0)
		town.audit_min=mini(town.audit_min,maxi(0,n-town.scarcity))
		if not town.rule or not town.handover or town.control_start>D.REVIEW:
			town.broken=true
		if town.rule and town.handover:town.given+=1
	c.review+=1

func scorecard()->Dictionary:
	var n=responsibility()
	var valid_local=0
	var underground=0
	var surface=0
	var government=0
	var towns=0
	var own=0
	var cared=0
	var active_seats=0
	var contracts=0
	var serviced=true
	var signatories={}
	var controlled=[]
	var denied=0
	for person in c.people:
		if person.status in ["natural","season_end"]:continue
		if person.id in c.audit or person.where in ["rail","lost"]:continue
		if person.where=="town":
			valid_local+=1
			surface+=1
		elif person.where=="early":valid_local+=1
		elif person.where in A.CITIES:
			valid_local+=1
			if not c.towns[person.where].rule:underground+=1
	for key in A.POST:
		var district=c.towns[key]
		if district.arrived>=0:
			var initial=district.base+district.get("guest_count",0)
			own+=initial
			cared+=mini(initial,district.audit_min)
			var holds=district.given>=60 and district.control_start<=D.REVIEW and not district.broken
			if district.rule and district.handover and holds and district.audit_min*4>=3*initial:
				controlled.append(key)
				if key in A.CITIES:government+=1
				else:towns+=1
		if key not in c.signed or district.rule:continue
		var accord=c.signed[key]
		contracts+=1
		active_seats+=maxi(0,accord.given.get("home",0)-district.get("by_office",0))
		for id in accord.signers:
			var local=c.towns[id]
			var hold=not local.rule and local.agreement and local.trust>=60
			if hold and accord.given.get(id,0)>=accord.pledged[id] and accord.given.get(id,0)>=H.GROUND[id][1]:signatories[id]=true
			else:serviced=false;denied+=1
		if district.claim or district.scarcity:serviced=false
	var alive=valid_local+cared
	var limit=int(ceil(.75*n))
	var duty=not c.get("audit_gap",false) and c.hand.size()==4 and c.review>=60
	var ok=n>0 and alive*4>=3*n and duty
	var lab=c.graduates.size()==3 and c.flags.get("tested",false)
	var base=c.flags.get("ready",false)
	var eligible=mini(surface,c.get("served",surface))
	var qualified=base and lab and c.peak==7 and c.peak_bad<0 and eligible*2>=n
	var contracted=mini(underground,active_seats)
	var legal=serviced and contracts>0 and signatories.size()>=2 and not c.objections and contracted*5>=n
	var control=(government>=1 or towns>=2) and own>0 and 4*cared>=3*own
	var wins=[]
	var tests=[qualified,legal,control]
	for i in 3:
		if tests[i] and ok:wins.append(H.NAME[i])
	return {"u":n,"g":alive,"limit":limit,"quota":ceili(.2*n),"surface":eligible,
		"req":ceili(.5*n),"spare":c.hand.size(),"graduates":c.graduates.size(),"tech":base,"peak":c.peak,
		"deep":contracted,"allies":signatories.size(),"missing":denied,"pledge":serviced,"mandates":partners().size(),
		"ground":towns,"below":government,"annex":own,"governed":cared,"held":controlled,"flags":tests,
		"common":ok,"wins":wins,"shift":c.shift,"duration":c.review,"checked":duty}

# Ten integers per shift remain readable in earlier saves. Only interrupted
# shifts need a separate account of the peak shortfall before the handover.
func watch_gap_text(shift:int,n:int)->String:
	if n<=0:return "全班的饭、水和暖屋都够。"
	var gap=c.get("watch_gaps",{}).get(shift,{})
	if gap.is_empty():
		if s.owed.water==0 and s.owed.food==0:return "班中一度有 %d 人没住暖，水和饭都发齐了。"%n
		return "班中有 %d 人缺过供给，旧账没有分项。"%n
	var details=[]
	if gap.get("cold",0)>0:
		var stamp=R.clock(gap.cold_at)+" " if gap.has("cold_at") else ""
		var note=stamp+"有 %d 人没住暖"%gap.cold
		if gap.get("missing_beds",0)>0:note+="，还缺 %d 张床"%gap.missing_beds
		if gap.get("unconnected",0)>0:note+="，有房子没接通暖管"
		elif gap.get("vouchers",0)>0:note+="，全镇少供 %d 张暖券"%gap.vouchers
		details.append(note)
	if gap.get("water",0)>0:details.append("少发 %d 桶净水"%gap.water)
	if gap.get("food",0)>0:details.append("少发 %d 份口粮"%gap.food)
	return "。".join(details)+"。" if details else "这班有 %d 人缺过供给。"%n

func district_roll()->Array:
	var fin=[]
	for key in A.POST:
		var t=c.towns[key]
		if t.rule and t.handover:
			fin.append([key,P.people(t),t.scarcity,t.unrest])
	return fin

func handover_report()->Dictionary:
	var rows=[]
	var registered=0
	var held=0
	var dues={}
	var passed=0
	var anomalies=0
	var supply_period=(D.clock(c.shift).year-1)*730+366
	if c.shift<supply_period:supply_period-=730
	for k in A.POST:
		var t=c.towns[k]
		if not t.rule and t.arrived<0:continue
		var service=t.rule and t.handover
		var bill=upkeep(k)
		var state=service_state(k)
		var sent=t.get("paid_up",-1)==supply_period and supply_period>=0
		var owing=t.get("last_bill",-1)==supply_period and supply_period>=0 and not sent
		var residents=P.people(t)
		var warn=bool(t.rule and (not service or t.unrest>=3 or t.scarcity or t.outage or t.get("crisis",false) or t.debt))
		if service:
			held+=1
			registered+=residents
			for item in bill:dues[item]=dues.get(item,0)+bill[item]
			if sent:passed+=1
		if warn:anomalies+=1
		var phases="已付" if sent else "欠付" if owing else "未到期" if service else "未接手" if t.rule else "已移交"
		var route="government" if service and not warn else "command" if t.rule else "relations"
		var emergency=depot_ledger(k)
		var info=service_deadline(k)
		if service and t.get("by_office",0)>0:
			info+="。在册 %d 人里有 %d 人凭公所名额从回风镇迁来"%[residents,t.by_office]
		if service and t.get("depot",false):info+="。"+depot_note(k)
		if service and t.get("last_waste",0)>0:info+="。昨天有 %d 份粮超出当地库容。"%t.last_waste
		rows.append({"key":k,"place":A.name_of(k),"population":residents,"state":state,"note":info,
			"stock":t.food,"yielded":t.get("last_yield",0),"served":t.get("last_supply",0),"missing":t.scarcity,
			"unrest":t.unrest,"due":bill,"paid":phases,"depot":emergency,"warn":warn,"route":"region:"+k+":"+route})
	return {"places":rows,"residents":registered,"held":held,"dues":dues,"paid":passed,"problems":anomalies}

func duty_summary()->Array:
	var live=c.get("on_watch",{})
	var positions=[
		["北站","rail","station",working_kind("station")>0],
		["净水","water","pump",working_kind("pump")>0 or (researched("C4") and "pump" in running_power)],
		["口粮","food","food",working_kind("glass")>0],
		["供热","heat","heat",not sources.is_empty()]]
	var result=[]
	for part in positions:
		var trained=part[1] in c.hand
		var watch_key="water" if part[1]=="water" else part[2]
		var covered=part[3] or live.get(watch_key,false)
		var status="已接班" if trained else "待培养"
		if s.ended:
			if c.get("audit_gap",false) and c.flags.has("watch_fault") and not c.flags.watch_fault[1].get(watch_key,false):status="曾缺岗"
		elif trained:
			status="在岗" if part[3] else "本班已值守" if covered else "待到岗"
			if part[1]=="water" and researched("C4") and "pump" in running_power:status="自动供水"
		result.append([part[0],status,trained and status not in ["待到岗","曾缺岗"]])
	return result

func winter_roll(cold:Array)->String:
	var areas=[]
	if cold.size()>7:
		for row in cold[7]:
			var note=A.name_of(row[0])+" %d 人"%row[1]
			if row[2]>0:note+="（%d 人缺供）"%row[2]
			if row[3]>0:note+="（争议 %d / 8）"%row[3]
			areas.append(note)
		return "冬末另管辖"+"、".join(areas)+"。" if areas else ""
	# A pre-revision ledger only proves the original roll for a continuous
	# handover. Do not ascribe today's stock or later arrivals to past years.
	var cutoff=(int(cold[0])-1)*730+546
	for key in A.POST:
		var t=c.towns[key]
		if t.rule and t.handover and t.control_start>=0 and t.control_start<cutoff:
			areas.append(A.name_of(key)+" %d 人"%t.get("registered",t.base))
	return "当时已交接，原名册有"+"、".join(areas)+"。" if areas else ""

func record_watch(shift:int):
	var date=D.clock(shift)
	var status=current_welfare()
	var safety=100 if not s.population else floori(100.*status.surface/s.population)
	if date.q==2:
		c.worst=mini(c.worst,safety)
		c.coldest=mini(c.coldest,roundi(temperature))
	if s.complete:
		lab_step(shift)
		review_pledges()
	if shift==D.SEAL-1:
		c.flags.ready=route_ready() and c.graduates.size()==3 and c.flags.get("tested",false)
		c.flags.closed_years=c.returns.size()
	if shift>=D.SEAL+167:
		var cold=shift<D.REOPEN
		var ready=route_powered() or (not cold and c.train and count_kind("exchanger") and working_kind("exchanger")>0 and warm_count>=s.population)
		if cold and shift%2==1 and ready:c.peak+=1
		var actual=mini(status.surface,coverage if cold or operating_geo else status.surface)
		c.served=mini(c.get("served",actual),actual)
		if (not ready or actual*2<responsibility()) and c.peak_bad==-1:c.peak_bad=shift
	if shift>=D.REVIEW:
		audit_households(status)
		var have=working_kind("station")>0 and (working_kind("pump")>0 or researched("C4") and "pump" in running_power) and working_kind("glass")>0 and not sources.is_empty()
		var bench=c.get("on_watch",{})
		var viable=have or (bench.get("station",false) and bench.get("water",false) and bench.get("food",false) and bench.get("heat",false))
		if not viable and not c.get("audit_gap",false):
			c.audit_gap=true
			c.flags.watch_fault=[shift,bench.duplicate()]
	var used=[]
	for good in R.ASSETS:used.append(s.store[good])
	if not c.has("counts"):c.counts=[]
	if shift%730==0 or c.counts.is_empty():c.counts.append(PackedInt32Array())
	c.counts[-1].append_array(PackedInt32Array(used+[status.short,s.population,warm_count,s.sick]))
	if status.short:
		if not c.has("watch_gaps"):c.watch_gaps={}
		var gap=c.need.duplicate()
		gap.cold=status.cold
		c.watch_gaps[shift]=gap
	c.need={}
	c.on_watch={}
	c.interrupted=false
	if shift==date.end-1:
		if date.q==2:
			c.winters.append([date.year,c.worst,c.coldest,s.population,c.moved,c.early,c.tech.size(),district_roll()])
			c.worst=100;c.coldest=0
		season_review(date)
	if shift%2==1:
		c.days_stable=c.days_stable+1 if safety>=100 and not s.sick else 0
		local_day()
	if c.lost_since>=0:
		if s.sick*10<3*s.population and warm_count>=s.population and s.store.food>0 and s.store.water>0:
			c.lost_since=-1
			entry_note("动议撤回","住处暖和了，镇里又能按时发饭。代表们撤回罢免动议。","station","meeting")
		elif s.time-c.lost_since>=14*1440:
			c.votes.append([s.time,"recall",1,7,false,true])
			s.reason="两周过去，镇里仍有 %d 人生病，%d 人没住进暖屋。七位代表投票要求换人，北站收回了钥匙。"%[s.sick,s.population-warm_count]
			s.ended=true
			c.report=scorecard()
			s.messages.clear()
			post("failure")

func last_town_count()->int:
	# The first campaign format could start a new season after the last
	# audit. Show both figures without changing the filed result.
	if c.shift==D.END and c.get("counts",[]).size()==20 and c.counts[-1].size()==7300:
		return c.counts[-1][-3]
	return s.population

func closing_note(report:Dictionary)->String:
	if not report.wins:return s.get("reason","")
	var parts=[]
	if report.flags[0]:
		# On reload the crew may be between shifts. Use the completed
		# plant, not momentary heat output, to identify the project.
		var wells=count_kind("geo")>0 and researched("A6")
		var modules=count_kind("exchanger")>0 and c.train and researched("E6")
		var heat="封山九十天，暖管里的水一直热着。"
		if wells and not modules:heat="封山九十天，井群把热水送进了镇子。"
		elif modules and not wells:heat="封山九十天，储热库把夏天留下的热送到了最后一夜。"
		parts.append(heat)
	if report.flags[1]:
		parts.append("北站收到了落户回执。%d 名回风镇居民凭新协议在地下安了家。"%report.deep)
	if report.flags[2]:
		var roll=[]
		for id in report.held:roll.append(A.name_of(id))
		if roll.size()>3:parts.append("%d 处公所把最后一班的供给单送回了北站。"%roll.size())
		elif roll:parts.append("、".join(roll)+"把最后一班的供给单送回了北站。")
		else:parts.append("各地公所把最后一班的供给单送回了北站。")
		if c.losses:parts.append("交接簿里还夹着一张伤员名单。冲突中，先后有 %d 人次受伤。"%c.losses)
	var end="".join(parts)
	if report.wins.size()>1:return end+"北站最后一盏灯留给了接班的人。"
	if report.flags[0]:return end+"天亮时，值夜班的人开了窗。窗台上的雪化了一小块，顺着砖缝往下淌。"
	if report.flags[1]:return end+"站务员把回信按镇名分好。发往地表各镇的头一班车，又挂上了邮袋。"
	return end+"老钟把第一年的名册往旁边挪了挪，给接班的人腾出一把椅子。"

func result_notes(report:Dictionary)->Array:
	var duty="有接班人的岗位 %d / 4，已核对 %d / 60 班。至少要保障 %d 人。"%[report.spare,report.duration,report.limit]
	if s.ended and last_town_count()!=s.population:duty+="旧档末班镇内 %d 人，存档时 %d 人。"%[last_town_count(),s.population]
	if c.get("audit_gap",false) and c.flags.has("watch_fault"):
		duty+="首次缺岗在"+D.date(c.flags.watch_fault[0])+"班。"
	var tech=""
	if c.shift<D.SEAL:tech="离任时还没到封山的日子，地表工程没有参加七夜验收。"
	elif not report.tech:
		if report.graduates<3:tech="封山前，有学徒毕业的专业只有 %d 个。地表工程未参加七夜验收。"%report.graduates if report.graduates else "封山前，三个专业都还没人毕业。地表工程未参加七夜验收。"
		elif not c.flags.get("tested",false):tech="封山前没能通过为期一周的工程试车。"
		else:tech="封山前，热岩井群和运夏线都没能达到试运行要求。"
		if c.winters.size()>=20:tech+="终冬最难的一班，镇里有 %d%% 的人领齐了水、口粮，也住得暖。"%c.winters[-1][1]
	else:
		tech="地表工程守住 %d / 7 个极寒夜。连续保障 %d 人，最低要求 %d 人。"%[report.peak,report.surface,report.req]
		if c.peak_bad>=0:tech+="首次未达标在"+D.date(c.peak_bad)+"班。"
	var public_seats=0
	for id in A.CITIES:public_seats+=c.towns[id].get("by_office",0)
	var pact="新协议落户 %d 人，至少需要 %d 人。"%[report.deep,report.quota]
	if public_seats or c.early:
		var excluded=[]
		if c.early:excluded.append("停收前 %d 人"%c.early)
		if public_seats:excluded.append("公所登记 %d 人"%public_seats)
		pact+="、".join(excluded)+"不计入新协议。"
	if report.allies<2:pact+="有效委托 %d / 2。"%report.allies
	else:pact+="已兑现 %d 个聚落的份额。"%report.allies
	if c.objections:pact+="还有 %d 人在等安置。"%c.objections
	elif not report.pledge:pact+="还有未兑现的协议。"
	var rule="需要持续管辖一座地下城或两座地表聚落。这一局没有接管外地公所。"
	if report.annex>0:
		rule="连续交接的地下城 %d 座，地表聚落 %d 处。原名册有 %d 人，保障 %d 人，至少需要 %d 人。"%[report.below,report.ground,report.annex,report.governed,ceili(.75*report.annex)]
		if not report.below and report.ground<2:rule+="须有一座地下城或两处地表聚落完成交接。"
	return [duty,tech,pact,rule]

func close_campaign():
	var result=scorecard()
	c.victory=result.wins.duplicate()
	c.report=result
	var why=""
	if c.victory.size():why=closing_note(result)
	elif result.g<result.limit:why="最后 30 天，还有 %d 人缺过水、口粮或暖和的住处。"%[result.u-result.g]
	elif c.hand.size()<4:why="天已经亮了。交班表上还有 %d 个岗位没有合格的接班人。"%(4-c.hand.size())
	elif c.get("audit_gap",false):why="这座镇子留了下来。可是最后一个月，至少有一班的公共供给无人值守。"
	else:why="屋檐下的雪化了，镇子还有人住。可地表工程、联合安置和管辖交接都没能赶在春末完成。"
	s.ended=true
	s.reason=why
	s.messages.clear()
	write_wire("final","、".join(c.victory) if c.victory.size() else "交班的早晨",why,
		"最后 30 天，%d 名受托居民中，%d 人持续得到保障。累计安置 %d 人到地下城。"%[result.u,result.g,c.early+c.moved],"thaw" if c.victory.size() else "empty",["回顾战役","回到北站","载入存档"],"第二十年    /    春末")
	changes.append(["save","final"])
