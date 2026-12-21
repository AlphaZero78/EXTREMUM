extends "res://tests/provinces.gd"
## Branch from a real pre-announcement roster and from the last autumn.
## Nobody is added by a trigger or erased by an order in this script.
func advance_to(g,prefix:String)->bool:
	var before=g.c.shift
	for _j in 10:
		if g.s.ended or g.c.shift>before+88:return false
		if g.s.messages.size():
			if g.s.messages.front().begins_with(prefix):return true
			g.reply(0)
		g.advance(42*720)
	return false

func delivery():
	var t=resume(raw("season","governing"))
	var start=t.s.population
	var locals=t.c.towns.south.total
	var homes=t.responsibility()
	for id in R.A.SITES:
		var note=t.revisit_choices(id)
		expect(note.story.length()>15 and note.options.size()==2,"revisit "+id)
		expect(t.first_choice(id)>=0,"first visit preserved "+id)
	if not passed_order(t.request_trip("south","visit",true),"southern return"):return
	expect(advance_to(t,"signal:south:"),"at farm")
	var cargo=resume(t.s.duplicate(true))
	var source=cargo.c.towns.south.food
	cargo.reply(0)
	var units=cargo.s.survey.cargo.food
	expect(source-cargo.c.towns.south.food==units and units>0,"separate produce shipment")
	expect(advance_to(cargo,"land:south:"),"cargo arrival")
	expect(cargo.s.population==start and cargo.c.returns.back()[3].food==units,"exact receipts")
	check_storage(cargo)
	t.reply(1)
	var n=t.s.survey.people
	expect(n>0 and t.s.population==start and t.c.towns.south.total==locals-n,"leave the sender first")
	expect(t.c.people.size()>=start and t.responsibility()==homes,"new residents not accepted in transit")
	var later=resume(t.s.duplicate(true))
	expect(advance_to(t,"land:south:") and advance_to(later,"land:south:"),"both manifests arrive")
	expect(t.s==later.s,"same return after reload")
	expect(t.s.population==start+n and t.c.towns.south.total==locals-n,"headcount conserved")
	expect(t.waiting_travellers("south")==0,"no repeat passengers this year")
	expect(t.c.visits.south[1]==2 and t.first_choice("south")==1,"first choice not overwritten")
	print("REVISIT ",t.s.population," residents, ",t.c.towns.south.total," at farm, ",n," new arrivals, alternative was ",units," food")
	check_storage(t)

func line_from_east():
	var g=resume(raw("season","governing"))
	if not passed_order(g.request_trip("lodge","link",true,"pass"),"new eastern route"):return
	next(g,36)
	if not g.road_rank("lodge"):expect(false,"road built");return
	expect(g.road_rank("lodge")==1 and g.c.routes.lodge["pass"],"first grade pass")
	if not passed_order(g.staff_route("lodge"),"staff"):return
	expect(g.s.workers.filter(func(w):return w.field=="post:lodge").size()==2,"people left for route")
	next(g,42)
	var r=g.c.routes.lodge
	expect(r.sent>0 and r.run>0 and r.run<=r.sent,"first freight delivery")
	if not passed_order(g.request_trip("lodge","link",true,"pass"),"upgrade eastern route"):return
	next(g,52)
	expect(g.road_rank("lodge")==2 and r.operating,"track upgrade keeps the crew")
	passed_order(g.staff_route("lodge"),"recall staff")
	var n=r.sent
	next(g,40)
	expect(n==r.sent and n==r.run and g.s.workers.filter(func(w):return w.field=="post:lodge").is_empty(),"stop new freight and receive in-transit")
	print("LINE ",r)
	check_storage(g)

func civic():
	var g=resume(raw("last_train","governing"))
	var duty=g.responsibility()
	var prior=g.c.trust
	expect(g.c.towns.seventh.rule and g.c.towns.seventh.handover,"administered council")
	if not passed_order(g.request_trip("seventh","visit",true),"service journey"):return
	expect(advance_to(g,"signal:seventh"),"report")
	if not g.s.survey.size() or not g.s.survey.has("choices"):return
	expect(g.s.survey.choices[1][2]=="courier","only tools and records")
	g.reply(1)
	expect(advance_to(g,"land:seventh"),"return ledger")
	expect(g.responsibility()==duty and g.c.trust==prior,"no double residents and no paid reputation")
	check_storage(g)

func main():
	run_id="governing"
	delivery()
	line_from_east()
	civic()
	print("RETURN ROUTES ",checks," checks, failures ",errors)
	quit(0 if not errors.size() else 1)
