extends "res://sim/records.gd"
## A shift is a dated accounting record. City time and actual stores advance
## within it. A change in rate closes only the time already worked. Between
## changes, quantities derive from one fixed origin, never from frame count.
const PERIOD=720
const STREAMS=["coal","gen","melt","burn","water","drinking","industrial","food",
	"rations","steel","parts","charge","discharge"]
const BLANK_STOCK={"coal":0,"water":0,"food":0,"steel":0,"parts":0,"heat":0}

func synchronize_power():
	if not has_clock():return
	var powered=output_quote().electric
	if powered==s.grid:return
	var was="L" in s.grid
	s.grid=powered
	if was!=("L" in powered):pulse("power" if not was else "blackout")

func start_interval():
	Book.open(s)
	var live=s.live
	if live.opening.is_empty():
		live.opening=s.stock.duplicate()
		live.accounts={"totals":{},"lost":BLANK_STOCK.duplicate(),"thirst":0,"hunger":0,
			"need":[0,0,0],"got":[0,0,0],"deficit":[0,0,0],"cold_time":[0,0,0],
			"water_time":0,"food_time":0,"heat_source":0,"heat_from_ground":0}
		for tag in STREAMS:live.accounts.totals[tag]=0
	var q=output_quote()
	var available=maxi(0,s.strata.stock-live.accounts.totals.coal)
	# Output rates are expressed per twelve hours. At a full bunker we
	# credit only coal that actually has somewhere to go.
	var rates=[q.get("potential_coal",q.coal_prod),q.gen,q.melt,q.hot.burn,q.water_prod,
		q.water_use,q.for_works,q.food_prod,q.food_use,q.metal_rate,q.parts_rate,q.charge,q.hot.discharge]
	live.quote={"start":live.minute,"initial":s.stock.duplicate(),"rates":rates,
		"available":available,"q":q,"observed":{},"remainder":{},"loss":{}}
	s.grid=q.electric.duplicate()

func compute_amounts():
	var live=s.live
	var slice=live.quote
	var origin=slice.initial
	var interval=live.minute-slice.start
	var done=slice.observed
	for i in STREAMS.size():
		var key=STREAMS[i]
		var fixed_amount=int(live.carry.get(key,0))+int(slice.rates[i])*interval
		var denominator=PERIOD*SHOP_SCALE if key in ["steel","parts"] else PERIOD
		done[key]=int(fixed_amount/denominator)
		slice.remainder[key]=fixed_amount%denominator
	done.coal=mini(slice.available,done.coal)
	var fuel=origin.coal+done.coal
	done.gen=mini(fuel,done.gen)
	fuel-=done.gen
	done.melt=mini(fuel,done.melt)
	fuel-=done.melt
	done.burn=mini(fuel,done.burn)
	fuel-=done.burn
	done.discharge=mini(origin.heat,done.discharge)
	var fresh=origin.water+done.water-done.drinking
	done.industrial=mini(done.industrial,maxi(0,fresh))
	var edible=origin.food+done.food-done.rations
	var value={"coal":fuel,"water":fresh-done.industrial,"food":edible,
		"steel":origin.steel+done.steel,"parts":origin.parts+done.parts,
		"heat":origin.heat+done.charge-done.discharge}
	slice["thirst"]=maxi(0,-fresh)
	slice["hunger"]=maxi(0,-edible)
	for key in value:
		var cap=slice.q.cap[key]
		slice.loss[key]=maxi(0,value[key]-cap)
		s.stock[key]=clampi(value[key],0,cap)
	var returned=mini(done.coal,slice.loss.coal)
	slice.loss.coal-=returned
	done.coal-=returned

func close_interval():
	if not has_clock() or s.live.quote.is_empty():return
	var l=s.live
	var part=l.quote
	var mins=l.minute-part.start
	if mins<=0:
		l.quote={}
		return
	var book=l.accounts
	Book.credit(Book.open(s),part)
	for key in STREAMS:book.totals[key]+=part.observed[key]
	for key in part.loss:book.lost[key]+=part.loss[key]
	book.thirst+=part.thirst
	book.hunger+=part.hunger
	if part.thirst>0:book.water_time+=mins
	if part.hunger>0:book.food_time+=mins
	for i in 3:
		book.need[i]+=part.q.hot.need[i]*mins
		book.got[i]+=part.q.hot.received[i]*mins
		book.deficit[i]+=part.q.hot.short[i]*mins
		if part.q.hot.short[i]>0:book.cold_time[i]+=mins
	book.heat_source+=part.q.hot.source_gap*mins
	book.heat_from_ground+=part.q.hot.geo*mins
	l.carry=part.remainder
	l.quote={}

func close_period(last:Dictionary)->Dictionary:
	close_interval()
	var q=last.duplicate(true)
	var l=s.live
	var a=l.accounts
	var t=a.totals
	q.prev=l.opening.duplicate()
	q.next=s.stock.duplicate()
	q.lost=a.lost.duplicate()
	q.coal_prod=t.coal
	q.water_prod=t.water
	q.water_use=t.drinking
	q.water_gap=a.thirst
	q.food_prod=t.food
	q.food_use=t.rations
	q.food_gap=a.hunger
	q.for_works=t.industrial
	q.gen=t.gen
	q.melt=t.melt
	q.steel=t.steel
	q.parts=t.parts
	q.charge=t.charge
	q.hot.discharge=t.discharge
	q.hot.burn=t.burn
	q.hot.geo=roundi(a.heat_from_ground/720.)
	q.hot.gap=0
	q.hot.gross=0
	q.hot.people=0
	q.hot.source_gap=ceili(a.heat_source/720.)
	for i in 3:
		q.hot.need[i]=roundi(a.need[i]/720.)
		q.hot.short[i]=mini(q.hot.need[i],ceili(a.deficit[i]/720.))
		q.hot.received[i]=q.hot.need[i]-q.hot.short[i]
		q.hot.gross+=q.hot.need[i]
		q.hot.gap+=q.hot.short[i]
		if q.hot.short[i]>0:q.hot.people+=s.wards[i]
	q["cold_time"]=a.cold_time
	q["water_time"]=a.water_time
	q["food_time"]=a.food_time
	q["external"]={}
	var production={"coal":t.coal,"water":t.water,"food":t.food,"steel":t.steel,"parts":t.parts,"heat":t.charge}
	var consumption={"coal":t.gen+t.melt+t.burn,"water":t.drinking+t.industrial-a.thirst,"food":t.rations-a.hunger,"steel":0,"parts":0,"heat":t.discharge}
	for key in q.next:
		q.delta[key]=q.next[key]-q.prev[key]
		q.external[key]=q.delta[key]-production[key]+consumption[key]+a.lost[key]
	l.opening={}
	l.accounts={}
	return q

func progress_orders(amount:int):
	for project in s.construction:
		var crew=crew_for(project)
		if crew.is_empty() or not crew.trip.is_empty():continue
		project.remain=maxi(0,project.remain-amount)
		project.left=ceili(project.remain/720.)
		if project.id=="road":
			crew.at=lanes.near(Vector2i(Lanes.work_front(project)[0].round()))
			crew.target=crew.at

func complete_work()->bool:
	var changed=false
	for i in range(s.construction.size()-1,-1,-1):
		var project=s.construction[i]
		if project.remain>0:continue
		if not changed:close_interval()
		changed=true
		s.construction.remove_at(i)
		if project.id=="road":
			var team=crew_for(project)
			if not team.is_empty():
				team.at=project.finish
				team.target=project.finish
				team.trip={}
			open_road(project)
		else:
			finish_order(project)
			if project.plant:post_new_site(project.id,project.site)
	if changed:sync_employment()
	return changed

func minutes_to_change()->int:
	var delta=mini(PERIOD-s.live.minute,study_change())
	if s.live.arrival>time_now():delta=mini(delta,s.live.arrival-time_now())
	for order in s.construction:
		if time_to_work(order)==0:delta=mini(delta,order.remain)
	return maxi(1,delta)

func spend_minutes(count:int)->Dictionary:
	# Main loop, projected budgets and replays call this same integrator.
	# Its caller posts the dated deliveries when minute 720 is reached.
	var target=mini(PERIOD,s.live.minute+count)
	var report={}
	while s.live.minute<target:
		if s.live.quote.is_empty():start_interval()
		var moving=mini(target-s.live.minute,minutes_to_change())
		report=s.live.quote.q
		progress_orders(moving)
		s.live.minute+=moving
		compute_amounts()
		var ready=study_minutes(moving)
		var changed=complete_work()
		if s.live.arrival>=0 and s.live.arrival<=time_now():
			close_interval()
			recount()
			changed=true
		if ready or changed or s.live.minute==PERIOD:
			if ready:close_interval()
			if check_trials(ready):
				changed=true
				s.live.dispatch+=1
			if ready:
				changed=true
				s.live.dispatch+=1
		if changed:
			update_studies()
			if s.live.minute<PERIOD:synchronize_power()
	return report

func live_receipt()->Dictionary:
	var q=spend_minutes(PERIOD-s.live.minute)
	if q.is_empty():q=output_quote()
	var result=close_period(q)
	s.live.minute=0
	return result

func enter_period():
	var city=s.live
	var total=city.teams.size()
	if total!=max_teams() or city.get("population",-1)!=s.resident_total or s.turn%730==0:
		sync_employment(true)
		city["population"]=s.resident_total
	if not s.study_auto.is_empty():update_studies()
	# A rate change can also come from weather, contracts or a new law.
	if s.ended:return
	synchronize_power()

