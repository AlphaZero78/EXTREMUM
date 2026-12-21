extends "res://camp/last_winter.gd"
## One timeline at every UI speed. After the first few days the valley
## processes routine work in fixed intervals. UI frames never choose them.
func interval()->int:
	if not s.complete or s.time<R.OPEN+1440*4:return 1
	if s.survey.size() or s.second.size():
		# The crew on the valley path must reach the gate before the train
		# leaves. Keep the last few metres accurate at every play speed.
		for trip in parties():
			if trip.stage in ["travel","home"]:return 1
		return 20
	if s.projects.size():return 20
	if s.time<R.OPEN+1440*10:return 30
	if s.sick or c.lost_since>=0 or c.shift>=D.SEAL-14:return 60
	return 180

func flush_clock():
	if c.get("accounted",s.time)<s.time and not (s.ended or s.messages.size()):
		var pending=s.time-c.accounted
		s.time=c.accounted
		step_local(pending)
		c.accounted=s.time
	c.deadline=s.time

func minute()->bool:
	return advance(1)>0

func advance(minutes:int,break_on_change:=false)->int:
	var start_time=s.time
	var target=mini(start_time+minutes,R.OPEN+D.END*720)
	while s.time<target and not s.ended and s.messages.is_empty() and s.tour>=R.TOUR.size():
		if c.get("deadline",0)<=s.time:
			c.accounted=s.time
			var grid=interval()
			c.deadline=s.time+grid-posmod(s.time-R.OPEN,grid)
			for trip in parties():
				if trip.left>0 and trip.stage not in ["travel","trade","home"]:c.deadline=mini(c.deadline,s.time+trip.left)
		if target<c.deadline:
			s.time=target
			break
		var duration=c.deadline-c.accounted
		s.time=c.accounted
		step_local(duration)
		c.accounted=s.time
		if break_on_change and changes.size():break
	return s.time-start_time

func rapid_position(w:Dictionary,elapsed:int):
	w.move=.0
	if w.stage in ["idle","rest","labor","survey"]:return
	if w.stage=="gather" or w.cargo or w.order in s.stockpiles:
		for _j in elapsed:
			step_person(w)
			if w.stage in ["idle","rest","labor","survey"]:break
		return
	# Spend the elapsed budget on the polyline, stopping exactly at the door.
	step_person(w,elapsed)

func post_progress(dt:int):
	var done=[]
	for id in s.projects:
		var order=s.projects[id]
		if not order.enabled:continue
		order.done+=arrived(id)*dt
		if order.done>=order.labor:done.append(id)
	for id in done:finish(id)
	if done.size():identify_citizens("construction")
	return done.size()

func step_local(dt:int):
	if assign_needed:roster()
	if dt==1:
		for w in s.workers:step_person(w)
		routine()
	else:
		for w in s.workers:rapid_position(w,dt)
		for neighbor in s.neighbors:
			if neighbor.stage in ["on_foot","heading_home"]:
				step_person(neighbor,dt)
				if neighbor.route.is_empty() and round_cell(neighbor)==neighbor.next:
					if neighbor.stage=="on_foot":
						neighbor.stage="standing"
						neighbor.until=s.time+dt+10+posmod(neighbor.id*13,17)
					else:
						neighbor.stage="outside" if neighbor.bed=="platform" else "inside"
						neighbor.until=s.time+dt+35
			elif neighbor.stage=="standing":
				if s.time>=neighbor.until:send_walker(neighbor,neighbor.bed,neighbor.rest)
			elif is_day() and posmod(neighbor.id+s.time/60,13)==0 and neighbor.bed!="station" and s.time%1440<1000:
				neighbor.visit+=1
				send_walker(neighbor,"station",R.GATE)
	tally()
	var finished=post_progress(dt)
	if dt>1 or s.time%5==0 or finished>0 or assign_needed:heat_supply()
	if c.shift>=D.REVIEW:
		if not c.has("on_watch"):c.on_watch={}
		if working_kind("station"):c.on_watch.station=true
		if working_kind("glass")>0:c.on_watch.food=true
		if working_kind("pump")>0 or researched("C4") and "pump" in running_power:c.on_watch.water=true
		if not sources.is_empty():c.on_watch.heat=true
	fuel_tick(dt)
	refresh_production(dt)
	research_tick(dt)
	consume(dt)
	s.time+=dt
	pulse+=dt
	if s.ended:return
	# Production up to 06:00 closes yesterday. Morning arrivals, seasonal
	# payments and decisions below already carry today's timestamp.
	if posmod(s.time-R.OPEN,R.DAILY)==0 and s.time<R.OPEN+D.END*720:close_stock_day()
	# A returned crate and its receipt belong to the same minute. A crew
	# arriving at dawn doesn't get counted as working the preceding night.
	survey_tick(dt)
	if s.time%60==0:line_tick()
	if s.time%15==0 or dt>1:assign_needed=true
	var boundary=posmod(s.time-R.OPEN,720)==0
	if boundary:
		var old=c.shift
		c.shift=R.shift(s.time)
		record_watch(old)
		if s.ended:return
		if c.shift>=D.END:
			close_campaign()
			return
		if c.shift in [D.CEASE-2,D.SEAL-36,D.SEAL-2]:
			changes.append(["save","before" if c.shift<D.CEASE else "last_train" if c.shift==D.SEAL-36 else "winter"])
		process_receipts()
		if c.shift%730 in [0,366,546]:
			var new_date=D.clock(c.shift)
			changes.append(["season_start",new_date.year,new_date.q])
		if c.shift==D.CEASE:end_admissions()
		exchange_tick()
		front_tick()
		timetable()
		station_offer()
		if s.complete:public_wires()
		if c.shift%2==1:
			if s.time==R.DUSK:
				say("night" if beds<s.population else "safe")
				changes.append(["save","evening"])
			if c.shift<9:headline("夜班来接手了。炉房先留人，其余工人按优先级补缺。","station")
		else:start_day()
		assign_needed=true
		if s.complete and dt>=20:watch_supply()
	elif s.time%1440==1020:say("dusk")
	var update_heat=boundary or dt>1 or s.time%10==0
	if update_heat:set_climate()
	if assign_needed:roster()
	# The previous watch is settled. Display the current temperature,
	# reserves and crew, including anyone still on the walk to work.
	if update_heat:heat_supply()
	if c.flags.has("documents"):handover_mail()
	check_goal()

func watch_supply():
	if c.shift<10 or c.lost_since>=0:return
	for good in ["water","food","coal"]:
		var supply=s.store[good]+incoming.get(good,0)
		var low=need_per_hour(good)*4
		if supply>low or low<=0:continue
		if c.shift-c.alerts.get(good,-40)<10:continue
		c.alerts[good]=c.shift
		changes.append(["alarm",good,"北站的"+R.NAMES[good]+"不足四小时用量。检查人手和生产。"])
		return
