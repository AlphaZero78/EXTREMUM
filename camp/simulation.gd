extends "res://camp/utilities.gd"
## The inhabited part of the valley. One pass through minute() advances
## every person, including those who are outside the camera or on survey.
func map_changed():
	super.map_changed()
	if s.has("neighbors"):trace_updates()

func start():
	var stock={"water":54,"food":36,"coal":22,"timber":12,"iron":4,"parts":0}
	s={"version":16,"time":R.OPEN,"population":108,"waiting":[],"store":stock,"start":stock.duplicate(),"gathered":{},
		"book":{},"history":[],"workers":[],"stockpiles":{},"zones":{},"buildings":{},"projects":{},"serial":0,
		"pipes":{},"roads":{},"tracks":{},"flags":{},"spoken":{},"journal":[],"messages":[],"survey":{},"explored":{},
		"limits":{},"sick":0,"lost":0,"suffering":0.,"health_pool":0.,"short":{"food":0,"water":0,"cold":0},"shelter":0,
		"demand":{"water":0,"food":0},"owed":{"water":0,"food":0},"rough":0,"ended":false,"complete":false,
		"first":{"chill":0,"warm":0,"samples":0,"water":0,"food":0,"rescued":0},"outbound":0,"made":0,"stop_work":false,
		"tour":0,"coach":true,"seen":{},"prior":0,"cancelled":false,"van":0,"last_note":{},"lodge":0,"goal":"",
		"weather":[],"letters":[],"recovery":0,"rumour":false}
	init_country()
	for k in stock:
		s.gathered[k]=0
		s.book[k]={}
	s.buildings.station=structure("station","station",Vector2i(0,-24))
	s.buildings.station.lock=2
	s.buildings.station.priority=3
	s.buildings.ruin=structure("ruin","ruin",Vector2i(-18,-6))
	for key in R.STOCKS:
		if R.STOCKS[key][5]=="":discover_stock(key)
	index_layout()
	recruit(66,42)
	for i in 2:
		var w=s.workers[i]
		w.order="station"
		w.stage="labor"
		w.pos=Vector2(R.GATE)
	for w in s.workers:
		if not working(w):w.stage="rest"
	shelter()
	identify_citizens("start")
	roster()
	set_climate()
	heat_supply()
	headline("末班车开走了。回风镇还剩 108 人。工人和工程师分两班，白天 42 人，夜里 24 人。","station")
	changes=[]

func resume(state:Dictionary):
	s=state
	init_country()
	# Pre-fix saves can contain the tail of a six-unit batch over capacity.
	if c.industry>240 and not s.ended:c.industry=240
	if not s.has("limits"):s.limits={}
	index_layout()
	shelter()
	identify_citizens("start")
	tally()
	set_climate()
	# Restore power and warmth before estimating vacancies. Automatic
	# pumps must not recruit an extra crew while the game is paused.
	heat_supply()
	roster(true)
	changes=[]

func day()->int:
	return 1+int((s.time-R.OPEN)/R.DAILY)

func temp_at(t:int)->float:
	var hour=float(t%1440)/60.
	var date=int(t/1440)
	var front=-3.2 if date%5 in [2,3] else 0.
	var long_wave=cos((hour-13.2)*TAU/24.)
	var mild=-1.2+7.8*long_wave+front+1.2*sin(date*1.7)
	if date<6:return mild
	var turn=R.shift(t)
	var report=D.weather(turn,c.seed)
	if turn>=D.SEAL and turn<D.REOPEN:return float(report.temp)
	var predicted=report.temp+(3.84*long_wave-(1.67 if turn%2==0 else -2.1))
	return lerpf(mild,predicted,smoothstep(6.,12.,date))

func set_climate():
	air.update(s.time,s.buildings,nav_stamp)
	temperature=temp_at(s.time-s.time%10)
	s.rough=int(temperature< -7.8)
	if (s.time%20==0 and (day()<=5 or s.time%180==0)) or s.weather.is_empty():
		s.weather=[]
		for i in 9:
			var next=s.time-s.time%60+i*180
			s.weather.append([next,roundi(temp_at(next))])

func shelter():
	beds=36+count_kind("house")*12+count_kind("dorm")*36
	resident_places()
	if c.get("people",[]).size()==s.population:
		identify_citizens("town")

func need_per_day(key:String)->int:
	return maxi(0,s.population-s.outbound-c.forces)*(2 if key=="water" else 1)

func stock_day(item:String)->int:
	if item=="coal":return 24*burn
	if item in ["food","water"]:return need_per_day(item)
	return 0

func adjust_stock_day(item:String,direction:int):
	if not stock_day(item):return
	var limit=capacity(item)-winter_stock(item)
	s.limits[item]=clampi(stock_goal(item)+signi(direction)*stock_day(item),mini(LOTS[item],limit),limit)
	assign_needed=true
	roster()

func need_per_hour(key:String)->float:
	if key=="coal":return burn
	return need_per_day(key)/24.

func connected(kind:String)->int:
	var count=0
	for b in s.buildings.values():
		if b.kind==kind and b.connected:count+=1
	return count

func storage_summary()->String:
	var full=storage_limit()
	if full>0:return "已存 %d / %d 份热"%[c.heat_store,full]
	if s.projects.values().any(func(order):return order.kind=="exchanger"):return "正在施工"
	return "尚未建造"

func comfort(b:Dictionary)->String:
	if b.kind=="mill":return "车床自带小炉子。开工要有废钢和煤。"
	if b.kind=="ruin":return R.SPECS.ruin[6]
	if b.kind in R.BOILERS:
		if not b.enabled:return "已停用。点选一个优先级即可恢复值班。"
		if arrived(b.id)==0:
			if people_for(b.id):return "工人正在赶来接班。"+("余热还能维持一会儿。" if b.active else "到岗后重新供热。")
			return "没人值班。每班至少留一人，再等工人到岗。"
		if b.kind!="station" and not b.connected:return "热源还没接进管网。点下方「从这里接暖管」，再选「预览最近的接法」。"
		if b.kind=="geo" and not "geo" in running_power:return "深井泵没电。给热电站安排至少两人，再检查供电顺序。"
		if b.kind=="exchanger":return "全镇存了 %d 份热。降到零下 7 度开始放热，每名值班员每小时用 1 份。"%c.heat_store
		if b.kind=="geo":return "深井泵靠电运转。本班可供 %d 张暖券。"%b.available
		if not b.active:return "煤烧完了，先去煤场派人。"
		return "每小时烧 %d 筐煤。本班可供 %d 张暖券，每位居民需要 1 张。"%[b.rate,b.available]
	if b.kind in ["house","dorm"] and not b.heat_need:return "还没人搬来。空房不领暖券，有人入住后再按人数发放。"
	if b.kind in CLIENTS:return "本班需要 %d 张暖券，实收 %d 张。%s。"%[b.heat_need,b.heat_sent,heat_reason(b)]
	if b.warm:return "暖气已经接通。"
	if not b.connected:return "暖管还没接上。可以从门前接到北站，也可以接到现有暖管上。"
	if b.door not in safe_doors:return "管子接好了，炉子没烧起来。看看值班人手和煤够不够。"
	return "炉子供不过来。多派一名司炉工，或者在附近建小锅炉房。"

func reply(option:int):
	if not s.messages.size():return
	var id=s.messages.pop_front()
	if id.begins_with("signal:"):
		answer_field(id,option)
		revision+=1
		return
	if id=="arrival_done":s.flags.continue_play=true
	if id=="dawn":s.flags.dawn_seen=true
	revision+=1
	check_goal(id=="dawn")

func close_stock_day():
	var record={"day":day()-1,"before":s.start.duplicate(),"after":s.store.duplicate(),"book":s.book.duplicate(true)}
	s.history.append(record)
	if s.history.size()>28:s.history.pop_front()
	s.start=s.store.duplicate()
	for k in s.book:s.book[k]={}

func start_day():
	if day()==2:
		s.first["morning_people"]=s.population
		s.first["ill"]=s.sick
		s.first["beds"]=beds
		s.first["warm_now"]=warm_count
		s.first["outside"]=maxi(0,s.population-beds)
		s.first["moved"]=s.gathered.duplicate()
		if s.first.chill==0:say("morning")
		else:say("cold")
		post("dawn")
		changes.append(["save","dawn"])
	else:
		if day()<=6 or day()%30==0:changes.append(["save","auto"])
		if s.time>R.DAWN and s.time<R.DAWN+3000 and not s.explored.has("lodge") and s.survey.is_empty():say("trail")

func consume(dt:=1):
	for good in ["water","food"]:
		var due=s.demand[good]+dt*need_per_day(good)
		var units=int(due/1440)
		s.demand[good]=due%1440
		if units>0:
			if good=="food" and s.store.food<units and c.seed_food>0 and statute("L03")==2:
				add("food",c.seed_food,"开启储备粮")
				c.seed_food=0
			if good=="food" and s.store.food<units and (winter_stock("food")>0 or s.waiting.any(func(load):return load.get("sealed",false))):
				open_for_the_pass(true)
			var delivered=mini(units,s.store[good])
			if delivered:add(good,-delivered,"居民饮水" if good=="water" else "居民用餐")
			var gap=units-delivered
			if gap>0:
				s.owed[good]+=gap
				if s.time<R.DAWN:s.first[good]+=gap
				c.need[good]=c.need.get(good,0)+gap
				if not c.need.has("first"):c.need.first=s.time
				s.suffering+=gap*(1.2 if good=="water" else .45)
				if s.short[good]==0:
					if good=="water":say("emergency")
					headline("水桶见底了。先派人去东井。" if good=="water" else "粮仓里没吃的了，去红棚车或老粮窖找粮。","well" if good=="water" else "wagon",true)
				s.short[good]+=gap
			else:s.short[good]=0
	var unsafe=maxi(0,s.population-warm_count)
	var chilled=0
	if temperature<0:
		chilled=maxi(0,unsafe-s.outbound-c.forces)
		if chilled:
			if not c.need.has("first"):c.need.first=s.time
			if chilled>c.need.get("cold",0):
				c.need.cold=chilled
				c.need.cold_at=s.time
				c.need.missing_beds=maxi(0,s.population-beds-s.outbound-c.forces)
				c.need.unconnected=unconnected
				c.need.vouchers=thermal_gap
		s.suffering+=chilled*clampf(-temperature/8.,.12,1.2)*.00091*dt
	if s.time>=R.DUSK and s.time<R.DAWN:
		s.first.samples+=1
		s.first.chill+=chilled
		s.first.warm+=warm_count
		s.first.shelter=maxi(s.first.get("shelter",0),maxi(0,s.population-beds))
	if s.time%60==0 or dt>=60:s.short.cold=chilled
	while s.suffering>=4.:
		s.suffering-=4.
		if s.sick<s.population:
			s.sick+=1
			if s.sick==1:
				var reason="受凉了，%d 人还没住暖。"%chilled if chilled>0 else "没喝到水，缺了 %d 桶。"%s.short.water if s.short.water else "挨了饿，缺了 %d 份口粮。"%s.short.food if s.short.food else "前几班没能吃饱或住暖。"
				s.flags.last_illness={"time":s.time,"reason":reason}
				headline("有人病倒了。"+reason,"station",true)
			if s.sick%2==0:
				for w in s.workers:
					if w.time_off<=s.time and w.field=="" and w.cargo==0 and not w.retire:
						w.time_off=s.time+960
						assign_needed=true
						break
	if s.sick>0:
		# One point per three full minutes of safe rest. Carry fractions
		# through pauses and changes between short and long time slices.
		if s.short.water==0 and s.short.food==0 and chilled==0:
			var rested=s.flags.get("rest_minutes",0)+dt
			s.flags.rest_minutes=rested%3
			s.recovery+=int(rested/3)
		if s.recovery>=120:
			var healed=mini(s.sick,int(s.recovery/120))
			s.recovery-=healed*120
			s.sick-=healed
			if s.sick==0:
				s.recovery=0
				s.flags.rest_minutes=0
				s.flags.last_recovery=s.time
				headline("最后一位病人也康复了。工班会重新排班。","station")
			assign_needed=true
			for w in s.workers:
				if healed>0 and w.time_off>s.time:
					w.time_off=s.time
					assign_needed=true
					healed-=2
	if s.population>0 and (s.short.water>=need_per_day("water") or s.short.food>=2*need_per_day("food") or s.sick>=ceili(s.population*.6)):
		if s.complete and c.lost_since<0:
			c.lost_since=s.time
			write_wire("relief:"+str(s.time),"请给回风镇一点时间","“靠车站这几间屋子，已经连着好几天有人起不来了。还在值班的人要一个准话。能不能把水和粮送到，能不能让大家住暖？”","镇议会给了十四天。恢复吃饭、饮水和供热，病人降到全镇的三成以下，就能撤销罢免动议。","petitioners",["去安排救济"])
			return
		if s.complete:return
		s.ended=true
		s.messages.clear()
		var reason="镇里已经一天没领到水。" if s.short.water>=need_per_day("water") else "镇里已经两天没有口粮。" if s.short.food>=2*need_per_day("food") else "病倒的居民已经过半。"
		s.reason=reason+"大伙儿带上剩下的行李，沿铁路往南走了。"
		post("failure")

func ready_to_finish()->bool:
	return s.time>=R.DAWN and s.made>=1 and s.store.water>=6 and s.store.food>=3 and s.store.coal>=2 and warm_count>=s.population

func check_goal(with_morning:=false):
	if s.ended or s.complete or not s.flags.get("dawn_seen",false):return
	if ready_to_finish():
		s.complete=true
		s.prior=s.time
		if with_morning:
			s.flags.continue_play=true
			s.letters.append("arrival_done")
		else:post("arrival_done")
		changes.append(["save","milestone"])

