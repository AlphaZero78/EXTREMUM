extends "res://sim/workforce.gd"
## Failure measures the duration and extent of a real breakdown in service.
## No choice, trust threshold or speech can increment these counters.
const ESSENTIAL={
	"water":["净水",8,"pump","给泵房调人或接通水泵。急用时，可烧煤融雪。"],
	"food":["口粮",20,"store","先开仓调粮，给南坡发电报。检查农田和温室还有没有人手。"],
	"heat":["供暖",10,"boiler","检查锅炉有没有人值守、煤仓还有多少煤。看供热图找出堵住的支管。"]
}

func snapshot_crisis(q:Dictionary,kind:String)->Dictionary:
	var n=maxi(0,s.resident_total)
	var absent=0
	var at=ESSENTIAL[kind][2]
	var start=0
	match kind:
		"water":
			absent=mini(n,int(q.water_gap))
			start=int(q.water_time if q.has("water_time") else 720)
		"food":
			absent=mini(n,int(q.food_gap))
			start=int(q.food_time if q.has("food_time") else 720)
		"heat":
			if q.weather.temp<0:
				for z in 3:
					if q.hot.need[z]>0 and q.hot.short[z]*2>=q.hot.need[z]:
						absent+=s.wards[z]
						start=maxi(start,int(q.get("cold_time",[720,720,720])[z]))
				if q.hot.source_gap<=0:at="pipe"
	var major=n>0 and 2*absent>n and start>=360
	var limit=ESSENTIAL[kind][1]
	return {"kind":kind,"affected":absent,"major":major,"limit":limit,"place":at}

func urgent_problem()->Dictionary:
	if not has_clock():return {}
	var worst={}
	var ratio=.0
	for rec in s.live.climate.values():
		if rec.span<=0:continue
		var severity=float(rec.span)/rec.limit
		if severity<=ratio:continue
		ratio=severity
		worst=rec
	return worst

func survival_tick(q:Dictionary):
	if not has_clock() or s.ended or s.resident_total<=0:return
	var l=s.live
	var any_gap=q.water_gap>0 or q.food_gap>0 or q.hot.gap>0
	if s.notes.get("watchmen",false):
		s.notes.supplied_for=0 if any_gap else s.notes.get("supplied_for",0)+1
		if s.notes.supplied_for>=6:
			s.teams_base+=1
			note("watchmen",false)
			news("各街连续三天领齐了水、粮和燃料。核查物资的工人已回镇待命。","hall",true)
	var fatal={}
	var alert=false
	var local_mandate=s.resident_total*2>maxi(0,mandate_population()-s.lost)
	for id in ESSENTIAL:
		var next=snapshot_crisis(q,id)
		var prior=l.climate.get(id,{})
		var streak=int(prior.get("span",0))
		next["span"]=streak+1 if next.major else 0
		next["since"]=prior.get("since",s.turn) if streak>0 else s.turn
		next["local_mandate"]=local_mandate
		l.climate[id]=next
		var what=ESSENTIAL[id][0]
		if not next.major:
			if streak>0:
				news("撤离暂缓。"+what+"还有缺口，请继续补足。" if next.affected>0 else what+"恢复供应，撤离警报已解除。",next.place,true)
			continue
		if next.span>=next.limit and local_mandate:
			if fatal.is_empty():fatal=next
		elif next.span in [1,int(next.limit/2),next.limit-2,next.limit-1]:
			alert=true
	record_alarm()
	if not fatal.is_empty():
		# A chronicle may say how many people left. It cannot mark everyone
		# dead, nor change the existing register to fabricate a new outcome.
		note("collapse",fatal.kind)
		var days=int(fatal.limit/2)
		var why=breakdown_factor(fatal.kind,q)
		l.disaster["cause"]=why
		var reason="过半居民连续 %d 天缺少%s。最后一次点名，仍有 %d 人受困。各街决定分头撤离，回风镇停止运转。"%[days,ESSENTIAL[fatal.kind][0],fatal.affected]
		remember("回风镇的最后一次点名",why+reason,"empty")
		end(reason)
		return
	if alert:
		var worst=urgent_problem()
		var line="%s告急，%d 人受影响。"%[ESSENTIAL[worst.kind][0],worst.affected]
		if local_mandate:line+="如果供给没有好转，%d 小时后全镇撤离。"%[maxi(0,worst.limit-worst.span)*12]
		news(line,worst.place,true)
		pulse("evacuation",worst.kind)
	if not any_gap and s.trust<25 and s.turn%4==3:change_trust(1)

# A water or food unit covers one person. Rotate the place at which a
# finite delivery runs out, so one street never absorbs all the shortage.
# The allocator runs only on days with a shortfall. It uses the register
# before deaths, transfers or the next train change the local population.
func record_deliveries(q:Dictionary):
	if not has_clock():return
	var l=s.live
	if q.water_gap<=0 and q.food_gap<=0 and q.hot.gap<=0:
		if l.has("shortages"):l.shortages={}
		return
	var homes={}
	var wards=[[0,0,0],[0,0,0],[0,0,0]]
	var n=maxi(1,s.resident_total)
	var supplies=[mini(q.water_gap,n),mini(q.food_gap,n)]
	var count=0
	for z in 3:
		for j in 2:
			var deficit=int(supplies[j])
			wards[z][j]=int((count+s.wards[z])*deficit/n)-int(count*deficit/n)
		if q.hot.short[z]>0:wards[z][2]=s.wards[z]
		count+=s.wards[z]
	var remaining=wards.duplicate(true)
	var start=posmod(s.seed*19+s.turn*67,s.homes.size())
	for i in s.homes.size():
		var key=(i+start)%s.homes.size()
		var house=s.homes[key]
		if house.status!="local":continue
		var pending=remaining[house.zone]
		if pending[0]+pending[1]+pending[2]<=0:continue
		var people=family_count(key)
		if people==0:continue
		var need=[0,0,0]
		for j in 3:
			need[j]=mini(pending[j],people)
			pending[j]-=need[j]
		homes[key]=need
	l["shortages"]={"at":s.turn,"homes":homes,"wards":wards,"hot":q.hot.received.duplicate(),"need":q.hot.need.duplicate()}

func delivery_info(need:Array)->String:
	var list=[]
	if need[0]:list.append("少领了 %d 份水"%need[0])
	if need[1]:list.append("少领了 %d 份口粮"%need[1])
	if need[2]:list.append("家里的暖气不足")
	return "，".join(list)

func live_deadline(entry:Dictionary)->String:
	if entry.is_empty() or entry.get("span",0)==0:return ""
	return duration_text(maxi(0,(entry.limit-entry.span)*720-s.live.minute))

func record_alarm():
	var l=s.live
	var urgent=urgent_problem()
	if urgent.is_empty():
		if l.has("disaster") and not l.disaster.is_empty():
			var report=l.disaster
			l["recovered"]={"at":s.turn,"since":report.at,"lost":s.lost-report.lost,"cause":report.kind}
			for i in report.sample:
				if s.homes[i].status=="local" and family_count(i)>0:
					detail(i,"街道收回了撤离通知。")
			l.disaster={}
		return
	var snapshot=l.get("shortages",{})
	if not l.has("disaster") or l.disaster.is_empty():
		var key=hash([s.seed,s.turn,s.command_log,s.stock,s.resident_total])
		l["disaster"]={"at":s.turn,"key":key,"kind":urgent.kind,"lost":s.lost,"sick":s.sick,"sample":[],"trend":[],"peak":0}
		for i in snapshot.get("homes",{}):
			detail(i,delivery_info(snapshot.homes[i])+"。街道发来撤离预警。")
			l.disaster.sample.append(i)
		pulse("first_alarm")
	var dossier=l.disaster
	dossier.peak=maxi(dossier.peak,s.sick)
	if dossier.trend.size()>=48:dossier.trend.pop_front()
	dossier.trend.append([s.turn,urgent.kind,urgent.affected,s.sick,s.lost-dossier.lost])

func breakdown_factor(kind:String,q:Dictionary)->String:
	match kind:
		"water":
			if at_work("water")==0 and not q.pump:return "泵房没人值守，水池也见了底。"
			if flag("frozen"):return "进水栅还冻着，水流不到住户那里。"
			if not q.pump:return "机械水泵停着，靠人打水赶不上用水。"
			return "净水池空了，泵房送来的水不够分。"
		"food":
			if at_work("food")==0:return "农站没有人干活，粮仓里的存粮吃完了。"
			if sealed():return "山口封了，粮车进不来。镇上的存粮已经用完。"
			if q.weather.temp<0 and not q.hot.greenhouse:return "温室没有分到足够的暖气。最后的存粮也吃完了。"
			return "粮仓已经见底。农站和外面送来的粮食赶不上消耗。"
		"heat":
			if at_work("heat")==0:return "炉前空着，没人接班。"
			if s.stock.coal==0:return "煤仓已空，锅炉和备用热源都供不上了。"
			if q.hot.source_gap>0:return "锅炉供不出这么多热，热水送不到街尾。"
			return "锅炉还在烧。支管太细，住家分不到足够的暖气。"
	return ""
# Keep exact resident ids for the two overlapping handover windows. A lone
# missing ration never invalidates a street. Repeat shortages do not deduct
# the same individual twice. Earlier shifts stay in the normal ledger.
func review_deliveries(q:Dictionary):
	if not has_clock() or s.turn<D.REOPEN-14:return
	var supply=s.live.get("shortages",{})
	if supply.is_empty():return
	var ids={}
	for hid in supply.homes:
		var home=s.homes[hid]
		var loss=supply.homes[hid]
		var unheated=s.cold[home.zone]>0 and loss[2]>0
		if not unheated and loss[0]+loss[1]==0:continue
		var count=family_count(hid)
		if count<=0:continue
		var member=0
		for pid in home.members:
			if s.register[pid][3]!="":continue
			var seq=posmod(member+s.turn+hid,count)
			member+=1
			var missed=(1 if seq<loss[0] else 0)|(2 if seq<loss[1] else 0)|(4 if unheated else 0)
			if missed:ids[pid]=missed
	# Reserved food for travelling households is consumed before ordinary
	# distribution. Only a shortfall larger than the entire town reaches it.
	var travellers=maxi(0,q.food_gap-s.resident_total)
	if travellers>0:
		for car in s.travel:
			for hid in car.families:
				for pid in s.homes[hid].members:
					if travellers==0:break
					if s.register[pid][3]!="":continue
					ids[pid]=2
					travellers-=1
	if ids.is_empty():return
	var live=s.live
	if not live.has("peak_misses"):live["peak_misses"]={}
	if not live.has("review_misses"):live["review_misses"]={}
	var note_homes={}
	for pid in ids:
		if not live.peak_misses.has(pid):live.peak_misses[pid]=[s.turn,ids[pid]]
		if s.turn<D.REVIEW or live.review_misses.has(pid):continue
		live.review_misses[pid]=[s.turn,ids[pid]]
		var home=s.register[pid][0]
		if not note_homes.has(home):note_homes[home]=[]
		note_homes[home].append(person_name(pid))
	for hid in note_homes:
		var reason=delivery_info(supply.homes[hid]) if hid in supply.homes else "途中口粮不足"
		detail(hid,"春末核账，"+"、".join(note_homes[hid])+"未领齐补给。"+reason+"。")
