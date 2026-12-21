extends "res://tests/run.gd"
## A single acceptance run for the continuous town and the unchanged
## calibration exercises. Test data only. No user saves or desktop input.
func town():
	var g=Game.new()
	g.start()
	g.enable_town()
	g.action("choose","",0)
	g.effects.clear()
	return g

func duration(g,minutes:int,stride:int=720):
	while minutes>0 and not g.s.ended and g.s.events.is_empty():
		var span=mini(minutes,mini(stride,720-g.s.live.minute))
		if g.s.live.minute+span==720:
			if not g.step_shift():return
		else:g.spend_minutes(span)
		minutes-=span

func city_checks():
	var g=town()
	var fresh=g.s.stock.duplicate()
	duration(g,180,7)
	expect(g.s.turn,0,"three hours before shift end")
	expect(g.s.stock.water,fresh.water-150,"rate from start until 09.00")
	expect(g.s.stock.food,fresh.food-600,"rations already consumed at 09.00")
	expect(g.action("transfer","coal,pump"),"","send people")
	expect(g.at_work("water"),3,"no water on the walk")
	expect(g.at_work("mine"),3,"workers already left the pit")
	var moving=g.crew_at("pump").filter(func(t):return not t.trip.is_empty()).front()
	expect(g.crew_at("pump").back().uid,moving.uid,"recall newest team first")
	var trip=moving.eta-g.time_now()
	print("TRAVEL  coal to pump ",trip," minutes / ",moving.trip.get("length",0)," m")
	expect(trip>5,true,"nonzero commute")
	duration(g,int(trip/2),11)
	var p=g.position_of(moving,g.time_now())
	expect(archive.save_slot("manual1",g.s),"","save on foot")
	var reload=Game.new()
	reload.s=archive.read_slot("manual1")
	reload.ensure_services()
	reload.enable_town()
	expect(reload.position_of(reload.crew_at("pump").filter(func(t):return t.uid==moving.uid).front(),reload.time_now()),p,"exact position after load")
	var wait=moving.eta-g.time_now()
	for copy in [g,reload]:
		duration(copy,wait,1 if copy==g else 720)
		expect(copy.at_work("water"),4,"arrivals start work")
		expect(copy.output_quote().water_prod,2400,"actual hourly output")
	expect(g.s==reload.s,true,"save and unequal frame sizes")
	var stats=g.s.stock.duplicate()
	duration(g,98,1)
	duration(reload,98,720)
	expect(absi(g.s.stock.water-stats.water)<=1,true,"production equals use after arrival")
	var gate=g.lanes.door("grid")
	var pump=g.lanes.door("pump")
	var code=g.Lanes.key(gate,pump)
	var plan=g.roads_preview(code)
	if not plan.has("minutes"):
		print("ROAD INVALID ",plan)
		expect(false,true,"road planner")
		return
	var invalid=g.action("road",g.Lanes.key(gate,gate))
	expect(not invalid.is_empty(),true,"invalid road denied")
	expect(hash(g.s),hash(reload.s),"invalid order did not mutate")
	for copy in [g,reload]:
		expect(copy.action("road",code),"","road ordered")
		duration(copy,plan.minutes-1,3 if copy==g else 550)
		expect(copy.s.live.paved,0,"not usable before completion")
		duration(copy,1)
		expect(copy.s.live.paved,plan.metres,"road in service")
	expect(g.s==reload.s,true,"frame independent road delivery")
	var updated=g.lanes.walk(gate,pump)
	expect(updated.minutes<plan.was,true,"path reduces travel time")
	expect(g.roads_preview(code).get("why","")!="",true,"duplicate road blocked")
	print("ROAD ",plan.metres," m, ",plan.cost," ",plan.minutes," min labor; travel ",plan.was," -> ",updated.minutes," minutes")
	var consumed=g.s.stock.steel
	expect(g.action("repair","generator"),"","start repair after road")
	var waiting=g.time_to_work(g.s.construction[0])
	expect(waiting>0,true,"team returns from far end")
	duration(g,waiting+123,13)
	expect(g.s.construction.front().remain,1440-123,"work starts on arrival")
	expect(g.action("assign","grid",-1),"","remove engineers")
	var left=g.s.construction.front().remain
	duration(g,68,7)
	expect(g.s.construction.front().remain,left,"inactive crew does not build")
	expect(g.action("assign","grid",1),"","put crew back")
	duration(g,g.time_to_work(g.s.construction[0])+left-1,13)
	expect(g.fixed("generator"),false,"no early repair")
	duration(g,1)
	expect(g.fixed("generator"),true,"powered exactly when done")
	expect(g.action("circuit","M"),"","switch off")
	expect(g.action("circuit","L"),"","route to north")
	expect("L" in g.s.grid,true,"no latency after switch")
	var before=g.s.duplicate(true)
	var future=g.preview_shifts()
	expect(g.s==before,true,"preview does not move workers or spend stock")
	expect(future.size()>0,true,"forecast")
	duration(g,6*720-g.time_now())
	expect(g.flag("first_delivery"),true,"train arrived")
	for t in g.s.turn:
		var row=g.balance_at(t)
		for i in 6:
			var k=i*6
			expect(row[k]+row[k+1]-row[k+2]-row[k+3]+row[k+4],row[k+5],"ledger "+str([t,i]))
	var played=Game.new()
	played.start()
	for entry in g.s.command_log:
		while played.s.turn<entry[0]:
			if not played.step_shift():break
		expect(played.replay_order(entry),"","timestamped replay")
	duration(played,g.time_now()-played.time_now())
	expect(g.s==played.s,true,"checkpoint-free replay")
	var seen={}
	for t in g.s.live.teams:
		for r in t.members:seen[r]=true
	expect(seen.size(),g.s.live.teams.size()*10,"named roster has no duplicates")
	print("CITY ",game_clock(g)," staff ",seen.size()," / ",g.s.resident_total,"; replay ",g.s.command_log.size()," inputs; dispatch goods ",consumed)
	# Personnel opinions do not end a campaign.
	var council=town()
	council.s.trust=0
	council.s.next_review=1
	duration(council,720)
	expect(council.s.ended,false,"no trust-only defeat")
	expect(council.s.next_review,0,"review held")
	for rescue in [true,false]:
		var x=town()
		x.s.stock.water=0
		x.action("melt","off")
		for i in 3:x.action("work","water",-1)
		duration(x,7*720,71)
		expect(x.s.ended,false,"warn before evacuation")
		expect(x.urgent_problem().get("span",0),7,"visible crisis timing")
		if rescue:
			expect(x.action("relieve","water"),"","emergency melt")
			for j in 3:x.action("work","water",1)
			x.action("transfer","coal,pump")
		duration(x,720)
		expect(x.s.ended,not rescue,"supply determines survival")
		print("SURVIVAL water relief=",rescue," end=",x.s.ended," remaining=",x.s.resident_total," water=",x.s.stock.water," ",x.s.reason)

func shortages_and_response():
	# Keep the opening seed, weather, market and inventory untouched. The
	# controls used here are also on the live building and supply screens.
	for hazard in ["water","food","heat"]:
		var game=town()
		if hazard=="water":
			for j in 3:game.action("assign","pump",-1)
		else:game.action("transfer","coal,pump")
		if hazard=="food":
			for j in 4:game.action("assign","farm",-1)
		var earlier=-1
		var sum_check=false
		for i in 510:
			if game.s.ended:break
			if not game.s.events.is_empty():
				var kind=game.s.events[0].get_slice(":",0)
				game.action("choose","",1 if kind in ["home","million","autumn"] else 0)
				continue
			if hazard=="heat" and game.s.turn==304:game.action("assign","boiler",-1)
			game.step_shift()
			if earlier<0 and game.s.live.get("disaster",{}).get("kind","")==hazard:
				earlier=game.s.turn
				var report=game.s.live.shortages
				var need=[0,0,0]
				for home in report.homes:
					for j in 3:need[j]+=report.homes[home][j]
				var required=[0,0,0]
				for row in report.wards:
					for j in 3:required[j]+=row[j]
				expect(need,required,"per-home "+hazard+" count")
				expect(required[game.ESSENTIAL.keys().find(hazard)]>game.s.resident_total/2,true,"real unmet deliveries before alarm "+hazard)
				sum_check=true
				expect(archive.save_slot("emergency",game.s),"","alarm checkpoint "+hazard)
		expect(sum_check,true,hazard+" first warning")
		expect(game.s.notes.get("collapse",""),hazard,"neglect "+hazard)
		expect(game.s.failed,true,"evacuated "+hazard)
		print("NEGLECT ",hazard," first warning ",earlier," collapse ",game.s.turn," deaths ",game.s.lost," peak ",game.s.live.get("disaster",{}).get("peak",0))
		if earlier<0:continue
		var limit=game.s.turn
		var attempt=Game.new()
		attempt.s=archive.read_slot("emergency")
		attempt.ensure_services()
		attempt.enable_town()
		if hazard=="water":
			attempt.action("relieve","water")
			for j in 3:attempt.action("assign","pump",1)
			attempt.action("transfer","coal,pump")
		if hazard=="food":
			if not attempt.s.events.is_empty():attempt.action("choose","",1)
			attempt.action("relieve","food")
			for j in 4:attempt.action("assign","farm",1)
		if hazard=="heat":attempt.action("assign","boiler",1)
		for i in 45:
			if attempt.s.ended or attempt.s.turn>limit:break
			if attempt.s.events.is_empty():attempt.step_shift()
			else:attempt.action("choose","",1)
		expect(attempt.s.turn>=limit and not attempt.s.ended,true,"saved from "+hazard)
		expect(attempt.urgent_problem().is_empty(),true,"recovered "+hazard)
		print("RETRY ",hazard," t=",attempt.s.turn," survived=",not attempt.s.ended," affected=",attempt.urgent_problem().get("affected",0)," deaths ",attempt.s.lost)

func road_teams():
	var game=town()
	var yard=game.lanes
	var gate=yard.door("grid")
	var pump=yard.door("pump")
	var mine=yard.door("coal")
	var mill=yard.door("mill")
	var primary=yard.key(gate,pump)
	var branch=yard.key(mine,mill)
	var inventory=game.s.stock.steel
	expect(game.action("transfer","coal,grid"),"","second engineer")
	expect(game.action("road",primary),"","city street")
	var first=game.s.construction[0]
	expect(game.time_to_work(first),0,"closest crew starts at gate")
	expect(game.action("road",yard.key(pump,gate))!="",true,"do not order same segment twice")
	expect(game.action("road",branch),"","new independent branch")
	if game.s.construction.size()!=2:return
	var second=game.s.construction[1]
	expect(first.worker!=second.worker,true,"different crews")
	expect(game.time_to_work(second),0,"second crew at pit before crossing")
	expect(game.s.stock.steel,inventory-first.cost.steel-second.cost.steel,"each receipt once")
	duration(game,64,4)
	expect([first.minutes-first.remain,second.minutes-second.remain],[64,64],"both crews building")
	var west=game.crew_for(second)
	expect(west.at!=second.start,true,"construction position moves")
	var old=west.at
	expect(game.action("assign","grid",-1),"","send latest engineering crew off")
	expect(west.at,old,"leave from work front")
	var left=second.remain
	duration(game,12,3)
	expect(second.remain,left,"parked project holds")
	expect(game.action("assign","grid",1),"","send crew back")
	expect(game.crew_for(second).target,old,"return to current end")
	var before=game.s.stock.steel
	var refund=floori(second.cost.steel*(1.-game.work_ratio(second))+.000001)
	expect(game.action("cancel","",1),"","cancel branch")
	expect(game.s.stock.steel-before,refund,"unused material only")
	duration(game,first.remain)
	expect(game.s.live.paved,first.metres,"completed original independently")
	print("PARALLEL two crews / two sites, held west at ",old,"; refund ",refund,"; connected ",game.s.live.paved," m")

func handover_delivery():
	# Isolated accounting case for a missing cup. Set the opening store to
	# exactly 599 units; the three crews produce a further 1800.
	var village=town()
	village.s.turn=village.D.REVIEW
	village.s.stock.water=599
	village.action("melt","off")
	var q=village.output_quote()
	expect(q.water_gap,1,"one missing cup")
	village.record_deliveries(q)
	village.review_deliveries(q)
	expect(village.s.live.review_misses.size(),1,"one name in handover")
	var pid=village.s.live.review_misses.keys()[0]
	var hid=village.s.register[pid][0]
	expect(village.s.live.shortages.homes.has(hid),true,"check the affected household")
	expect(village.qualify().g,2399,"one name is not three districts")
	expect(village.qualify().surface,2399,"one name on the surface")
	village.review_deliveries(q)
	expect(village.qualify().g,2399,"one person once")
	expect(village.s.failed,false,"one cup does not end a campaign")
	expect(archive.save_slot("manual2",village.s),"","review names saved")
	var after=Game.new()
	after.s=archive.read_slot("manual2")
	after.enable_town()
	expect(after.qualify().g,2399,"same review after loading")
	print("HANDOVER ",village.s.homes[hid].address," one missed cup; served=",village.qualify().g," of ",village.qualify().u,", three streets remain recorded")

func old_save():
	# Read-only pre-0.10 fixture from prior isolated QA. A clean checkout
	# without the fixture still exercises header and schema migration.
	var old=Store.new("user://test/contract/seasons/")
	var prior=old.read_slot("manual4")
	if prior.is_empty() or prior.has("live"):
		var data=Game.new()
		data.start()
		data.s.schema=4
		expect(archive.save_slot("manual3",data.s),"","legacy fixture")
		prior=archive.read_slot("manual3")
	var test=Game.new()
	test.s=prior
	var numbers=[prior.turn,prior.resident_total,prior.stock.duplicate(),prior.command_log.size()]
	test.ensure_services()
	test.enable_town()
	expect([test.s.turn,test.s.resident_total,test.s.stock,test.s.command_log.size()],[numbers[0],numbers[1],numbers[2],numbers[3]+1],"older save and replay marker")
	expect(test.s.live.teams.size(),test.max_teams(),"migration day workers")
	expect(archive.save_slot("manual3",test.s),"","upgraded save to new slot")
	expect(archive.read_slot("manual3")==test.s,true,"upgraded save roundtrip")
	print("LEGACY turn=",test.s.turn," roster=",test.s.resident_total," teams=",test.s.live.teams.size()," version=",test.s.schema)

func game_clock(g)->String:
	return str(g.s.turn)+" "+g.time_label(g.time_now())

func route_run(route:String):
	var g=Game.new()
	g.start()
	g.enable_town()
	var pilot=preload("res://tests/live_policy.gd").new(g,route)
	var clock=Time.get_ticks_msec()
	var mismatches=0
	var cold=0
	var problems=0
	var restores=0
	var cold_zones={}
	var missing_lines=0
	while pilot.tick():
		var t=g.s.turn-1
		var row=g.balance_at(t)
		if row.size()!=52:mismatches+=1
		else:
			for i in 6:
				var n=i*6
				if row[n]+row[n+1]-row[n+2]-row[n+3]+row[n+4]!=row[n+5]:mismatches+=1
		if g.s.live.history.back().get("unexplained",false):missing_lines+=1
		if g.s.last.hot.gap>0:
			cold+=1
			var q=g.s.last
			for z in 3:
				if q.hot.short[z]<=0:continue
				var reason="管道上限" if q.hot.need[z]+q.hot.loss[z]>q.hot.max[z] else ("缺煤" if q.next.coal==0 else "热源不足")
				var key="%d年%s %s %s"%[q.calendar.year,D.SEASONS[q.calendar.q],D.DISTRICT_NAMES[z],reason]
				if key not in cold_zones:cold_zones[key]=[0,t,t,0]
				var row_cold=cold_zones[key]
				row_cold[0]+=1
				row_cold[2]=t
				row_cold[3]=maxi(row_cold[3],q.hot.short[z])
		if g.s.last.water_gap>0 or g.s.last.food_gap>0:problems+=1
		if route=="combined" and g.s.turn in [5,1749,2006,3270,8107,11700,14210,14403,14549]:
			expect(archive.save_slot("manual4",g.s),"","season checkpoint")
			var recovered=Game.new()
			recovered.s=archive.read_slot("manual4")
			recovered.ensure_services()
			recovered.enable_town()
			expect(recovered.s==g.s,true,"complete session "+str(g.s.turn))
			g=recovered
			pilot.g=g
			restores+=1
	var wins={"thermal":["科技胜利"],"rail":["科技胜利"],"treaty":["外交胜利"],"combined":["科技胜利","外交胜利"],"rule":["征服胜利"],"border":["征服胜利"],"works_rule":["科技胜利","征服胜利"],"civic_rule":["外交胜利","征服胜利"],"trinity":["科技胜利","外交胜利","征服胜利"],"plain":[]}
	for t in [0,9,23,183,184,2006,7274,14236,14520,14599]:
		if t>=g.s.turn:continue
		var slip=g.detailed_at(t)
		expect(slip.is_empty(),false,route+" archived receipt "+str(t))
		if slip.is_empty():continue
		for key in Game.ACCOUNTS:
			var receipts=Game.Book.balance(slip,key)
			expect(slip.before[key]+receipts.x-receipts.y,slip.end[key],route+" detail matches "+key+" "+str(t))
	print("HEAT ",route," ",cold_zones)
	expect(missing_lines,0,route+" named sources")
	expect(mismatches,0,route+" actual material balances")
	expect(pilot.errors.size(),0,route+" decisions")
	expect(g.s.turn,14600,route+" duration")
	expect(g.s.wins,wins[route],route+" result")
	if route=="plain":expect([g.s.failed,g.flag("survived")],[false,true],"no route is not a dead city")
	print("ROUTE ",route," t=",g.s.turn," winners=",g.s.wins," population=",g.s.resident_total," lost=",g.s.lost," stockouts=",problems," heat deficit=",cold," accounts=",g.s.turn*6," drift=",mismatches," saved=",restores," orders=",pilot.total," ms=",Time.get_ticks_msec()-clock)
	if g.s.turn<14600 or g.s.wins!=wins[route]:
		print("RESULT ",g.s.reason," ",g.qualify())
		print("STAFF ",g.s.jobs," plants ",g.s.plants," staffed ",g.s.live.sites)
		print("TRAINING ",g.s.handover," ",g.s.grads," refusal ",pilot.fail_log," errors ",pilot.errors)
		print("YEARS ",pilot.notes)

func run():
	archive=Store.new("user://test/realtime/")
	var modes=OS.get_cmdline_user_args()
	print("EXTREMUM CITY / 0.12")
	if modes.is_empty() or "clock" in modes:
		city_checks()
	if "roads" in modes:road_teams()
	if "handover" in modes:handover_delivery()
	if "emergency" in modes:shortages_and_response()
	if "legacy" in modes:old_save()
	if "baseline" in modes:
		basic()
		audit.simple()
		print("BASELINE ",audit.checks," checks ",audit.failures.size()," errors")
		failures.append_array(audit.failures.slice(0,10))
	if failures.is_empty():
		for label in ["thermal","rail","treaty","rule","border","combined","works_rule","civic_rule","trinity","plain"]:
			if label in modes or "all" in modes:route_run(label)
	print("CHECKS ",passed," ok, ",failures.size()," failed ",failures)
	quit(0 if failures.is_empty() else 1)
