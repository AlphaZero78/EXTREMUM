extends "res://tests/seventh.gd"
## Play the voluntary opt-out, once before a departure and once afterwards.
## All four branches use ordinary commands or a real saved chapter state.
const Archive=preload("res://persistence/archive.gd")
func clone(state):
	var game=preload("res://sim/campaign.gd").new()
	game.s=state.duplicate(true)
	game.ensure_services()
	return game

func until(game,t:int):
	while game.s.turn<t and not game.s.ended:
		if not game.step_shift():break
		game.effects.clear()
	verify(game.s.turn==t,"stopped at %d, expected %d: "%[game.s.turn,t]+str(game.s.events))

func cases():
	app.begin_excerpt("aqueduct")
	await wait_chapter("aqueduct")
	var key="water_turn"
	var g=app.g
	var books=Archive.new("user://test/promises/")
	var before=clone(g.s)
	verify(before.action("agenda","share")=="" and before.action("choose","",0)=="","dated agreement")
	var signed=before.s.turn
	until(before,signed+60)
	verify(before.s.events.is_empty() and before.quota_data().volunteers==120 and before.s.services.volunteer_due==signed+1460,"dated path unchanged")
	await click("do:agenda:share")
	await click("decide:1")
	var date=g.s.notes.claim_day
	verify(date==g.s.turn+60 and g.flag("can_withdraw"),"withdrawal stamp")
	verify(g.action("permit")=="","apply")
	until(g,g.s.turn+24)
	var still=clone(g.s)
	verify(still.s.services.pilot_ready==24,"valid authorizations")
	until(still,date)
	verify(still.s.events==["withdraw"] and still.quota_data().free==21,"loss of three positions without boarding")
	verify(still.action("choose","",2)=="","keep earlier certificates")
	verify(still.action("pilot","",24)=="" and still.s.seventh_moved<=21 and still.s.services.pilot_ready==24,"held excess not lost")
	print("Station before departure: authorized ",still.s.services.pilot_ready," boarded ",still.s.seventh_moved," free ",still.quota_data().free)
	var delayed=clone(g.s)
	until(delayed,date-2)
	verify(delayed.action("pilot","",24)=="","just departed")
	until(delayed,date)
	var waiting=delayed.served_population()
	verify(delayed.quota_data().gap==3 and delayed.s.in_transit==24,"outbound water reserved")
	verify(delayed.action("choose","",0)=="" and delayed.served_population()==waiting,"in-transit riders not deducted twice")
	verify(g.action("pilot","",24)=="","boarded")
	until(g,date-1)
	verify(g.s.in_transit==0 and g.s.seventh_moved==24,"24 in residence")
	verify(books.save_slot("manual1",g.s)=="","save on eve of letter")
	var restored=clone(books.read_slot("manual1"))
	verify(restored.s.notes.claim_day==date,"load preserves pledge")
	until(restored,date)
	var served=g.served_population()
	var count=g.s.underground
	var old_ink=g.s.shipments.duplicate(true)
	until(g,date)
	verify(hash(g.s)==hash(restored.s) and g.s.events==["withdraw"],"same letter and hash after restore")
	app.refresh()
	app.drain()
	await frames(6)
	verify(g.quota_data().used==2615 and g.quota_data().volunteers==105,"return fifteen personal water rations")
	verify(g.served_population()==served-3,"lack of three complete water rations")
	verify(g.s.underground==count and g.s.shipments==old_ink,"no one is removed")
	verify(app.ui.event_lines<=app.ui.event_room,"fit new letter")
	app.ui.letter_started=app.ui.time-1.
	await photo("claim")
	var res=clone(g.s)
	var parts=res.s.stock.parts
	var steel=res.s.stock.steel
	verify(res.action("choose","",0)=="","install at once")
	verify(res.s.stock.parts==parts-4 and res.s.stock.steel==steel-12 and res.quota_data().daily==2615 and res.served_population()==served,"auxiliary only once")
	var second=clone(g.s)
	var food=second.s.stock.food
	verify(second.action("choose","",1)=="" and second.s.stock.food==food-3600,"replacement volunteers compensated")
	verify(second.quota_data().daily==2600 and second.quota_data().volunteers==120 and second.served_population()==served,"fifteen replacement voters")
	await click("street:seventh")
	await click("streetcam:detail")
	await frames(27)
	verify(app.street.visit.real==g.quota_data() and app.town.rooms.below.machine.values==Vector2i(2600,2615),"reduced quota on mechanical meter")
	await photo("shortage")
	await click("streetcam:exit")
	await click("decide:2")
	verify(g.filter_available() and g.s.underground==count and g.s.shipments==old_ink,"deferral preserves households")
	app.clear_panels()
	app.open_page("summit")
	await photo("repair")
	await click("do:agenda:filter")
	await frames(9)
	verify(g.quota_data().daily==2615 and g.quota_data().gap==0 and g.served_population()==served,"restore water later")
	var stamp=hash(g.s)
	verify(g.action("agenda","filter")!="" and hash(g.s)==stamp,"no repeated charge")
	await photo("restored")
	var mark=""
	for i in g.s.transcripts:
		if g.s.transcripts[i].key==key:mark=i
	verify(mark!="" and g.s.transcripts[mark].get("post",[]).size()==2,"both household replies")
	app.command("post:"+mark)
	await photo("post")
	app.command("rewind:"+str(g.s.decisions.size()-2),true)
	for i in 750:
		if app.replay_target=="":break
		await process_frame
	verify(app.g.s.turn==date and app.g.s.events==["withdraw"] and not app.g.flag("filter_running"),"rewind keeps the request, forgets later repairs")
	print("Withdrawal ",date," arrived ",count," covered before ",served," then ",served-3," restored ",g.served_population())
	var fixed=clone(g.s)
	var ok=fixed.action("agenda","expand")
	verify(ok=="","fund expansion "+ok)
	if ok=="":
		until(fixed,date+94)
		verify(fixed.s.seventh_built and fixed.quota_data().daily==3050 and fixed.quota_data().free==56 and fixed.quota_data().volunteers==0,"no double counting after expansion")
		print("Expanded ",fixed.quota_data())
func run():
	prefix="v61"
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await frames(8)
	await cases()
	app.stop()
	app.sound.shutdown()
	print("WATER COMMITMENT inputs=",presses," hit regions=",hits," checks=",checks," errors=",bad)
	await create_timer(.48).timeout
	quit(0 if bad.is_empty() else 1)
