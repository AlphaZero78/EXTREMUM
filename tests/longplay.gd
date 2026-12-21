extends RefCounted
## An independent replay clock consumes the public commands. Its alternate
## campaigns use no state setters apart from legitimate, validated save loads.
const Game=preload("res://sim/campaign.gd")
const D=preload("res://data/catalog.gd")
const Store=preload("res://persistence/archive.gd")
var failures=[]
var checks=0
func check(value:bool,id:String)->bool:
	if value:checks+=1
	else:
		if failures.size()<6:print("CONTRACT FAIL ",id)
		failures.append(id)
	return value
func make_game():
	var g=Game.new()
	g.start()
	return g
func sample_early(cancel:bool):
	var g=make_game()
	g.action("choose","",1)
	if cancel:g.action("grain_car")
	var first_water=[]
	var first_food=[]
	for j in 28:
		if j==9:
			g.action("work","mine",-1)
			g.action("work","water",1)
		if not g.s.events.is_empty():g.action("choose","",1)
		var q=g.output_quote()
		if q.water_gap>0 and first_water.is_empty():first_water=[g.s.turn+1,q.water_gap]
		if q.food_gap>0 and first_food.is_empty():first_food=[g.s.turn+1,q.food_gap]
		g.step_shift()
	check(g.s.resident_total==2400,"constant population for contract")
	check(first_water==[9,600],"Ninth shift 600 water, got "+str(first_water))
	check(first_food==([25,1200] if cancel else []),"First food shortage "+str(first_food))
	check(g.s.stock.food==(0 if cancel else 16800),"First summer rations")
	check(g.balance_at(8).size()==g.STRIDE and g.balance_at(8)[38]==600,"Ledger deficit")
	check(g.balance_at(23)[16]==(0 if cancel else 25200),"Second train posted once")

func simple():
	sample_early(false)
	sample_early(true)
	var g=make_game()
	g.action("choose","",0)
	check(g.s.transcripts["0"].get("reply",[]).size()==3,"Station master's response filed")
	g.action("repair","generator")
	var start=var_to_bytes(g.s)
	var signals=g.effects.duplicate(true)
	var q=g.preview_shifts()
	check(q.size()==4 and "P" in q[2].electric,"Preview includes repair")
	check(start==var_to_bytes(g.s) and signals==g.effects,"Preview isolated")
	check(g.action("nominate","2",0)=="" and not 0 in g.candidates(4,0),"Respect declines")
	var old=Store.new("user://test/contract/recovery/")
	check(old.save_slot("manual2",g.s)=="","Write prior save")
	var a=old.header("manual2")
	g.step_shift()
	check(old.save_slot("manual2",g.s)=="","Write new save")
	# Deliberately damage only a throwaway QA copy, never a player file.
	var b=old.header("manual2")
	var f=FileAccess.open(old._file("manual2",b.seq%2),FileAccess.READ_WRITE)
	f.seek_end(-2)
	var current=f.get_8()
	f.seek_end(-2)
	f.store_8(current^3)
	f.close()
	check(old.read_slot("manual2").turn==a.turn and old.problem!="","Recover previous copy")
	check(old.save_slot("manual2",g.s)=="" and old.read_slot("manual2").turn==g.s.turn,"Rewrite damaged page only")

func restored(stream:Array,at:int,command_count:int):
	var g=make_game()
	var i=0
	while g.s.turn<=at:
		while i<command_count and stream[i][0]==g.s.turn:
			var op=stream[i]
			if not check(g.action(op[1],op[2],op[3])=="","Chapter command "+str(op)):return null
			i+=1
		if g.s.turn==at and i==command_count:return g
		if not g.step_shift():
			check(false,"Chapter interrupted at "+str(g.s.turn))
			return null
		g.effects.clear()
	return null

func story_checks(pilot):
	var freeze=pilot.chapter_cuts.closure
	var before=restored(pilot.journal,freeze[0],freeze[1])
	if not before:return
	check(before.s.docket.frozen.size()==27 and before.s.waitlist==27 and before.s.closure,"Freeze 27 real homes")
	var separate=Store.new("user://test/contract/decision/")
	check(separate.save_slot("manual1",before.s)=="","Save closure")
	for response in 3:
		var p=Game.new()
		p.s=separate.read_slot("manual1")
		p.ensure_services()
		check(p.s.events==["closure"] and p.s.docket.frozen==before.s.docket.frozen,"Exactly one announcement")
		p.action("choose","",2 if response==2 else 0)
		if response==2:p.action("publish")
		var until=D.CEASE+97
		while p.s.turn<until and not p.s.ended:
			if not p.s.events.is_empty():
				var tag=p.s.events[0]
				var ix=1 if tag in ["assembly","relay","witness"] else 0
				if tag=="river":ix=response
				var why=p.action("choose","",ix)
				if not check(why=="","River branch "+str([tag,ix,why,p.s.stock])):break
			elif not p.step_shift():break
		check(p.s.docket.settled.size()==27 and p.s.waitlist==0,"Sheltered families")
		check(p.s.white.beds>=p.s.white.need and p.s.white.at==3,"White River solved")
		check(p.s.white.moves==(16 if response==1 else 0),"Cross-town population")
		check((p.s.white.relay>0)==(response!=0),"Autonomous response")
		check(p.s.docket.published>=D.CEASE,"Public list")
		check(p.s.wards.reduce(func(a,b):return a+b,0)==p.s.resident_total,"Census recheck")
		check(p.s.register.size()==p.s.resident_total+p.s.underground+p.s.natural+p.s.lost+p.s.in_transit,"No double counts")
	var cut=pilot.chapter_cuts.summit
	var g=restored(pilot.journal,cut[0],cut[1])
	if not g:return
	var allocation=g.allocation("equal")
	for key in ["priority","floor","equal","work"]:
		check(g.allocation(key).values().reduce(func(a,c):return a+c,0)==1000,"Allocate 1000 "+key)
	var negotiation=restored(pilot.journal,cut[0],cut[1])
	if negotiation:
		var attendees=negotiation.partners()
		var initial=hash(negotiation.s)
		for wrong in ["seats~local.1000","seats~local.5~local.5~south.990","seats~local.-16~grey.376~south.640","seats~local.50~grey.250~south.699","seats~local.400~grey.400~absent.200","typo"]:
			check(negotiation.action("petition",wrong)!="" and hash(negotiation.s)==initial,"Invalid list leaves the town unchanged")
		var draft=allocation.duplicate()
		draft[attendees[0]]+=17
		draft.local-=17
		var agreement=negotiation.seat_order(draft)
		check(negotiation.allocation(agreement)==draft,"Edited table survives command encoding")
		var previous=negotiation.s.right
		var complaints=negotiation.expected_objections(draft.local)
		check(negotiation.action("petition",agreement)=="","Sign custom distribution")
		check(negotiation.s.right==previous+draft.local,"Custom allocation credited to town")
		check(negotiation.s.objections==complaints,"Custom allocation feedback")
		check(negotiation.s.command_log.back()[2]==agreement,"Manual allocation in input log")
		var again=restored(negotiation.s.command_log,negotiation.s.turn,negotiation.s.command_log.size())
		check(again and hash(again.s)==hash(negotiation.s),"Identical manual seat replay")
	check(g.action("petition","equal")=="" and g.s.award==0 and g.s.right>0,"Signature is not arrival")
	var wrong=g.s.docket.cases.filter(func(e):return e.mismatch)
	check(wrong.size()==2,"Two incorrect employee records")
	check(g.action("choose","",1)=="","Promise a review")
	if g.s.docket.cases.size()>=6:
		var ids=g.s.docket.cases.slice(0,6)
		for item in ids:
			var okay=g.action("appeal","correction",item.home)
			check((okay=="")==bool(item.mismatch),"No fictitious mistakes in "+str(item.home))
		check(g.s.docket.rulings.size()==2 and g.s.docket.priority_seats.size()==2,"Correct two only")
	check(g.action("board","",80)=="" and g.s.in_transit>0 and g.s.award==0,"In transit before receipt")
	var count=g.s.in_transit
	for i in 10:
		if not g.s.events.is_empty():g.action("choose","",0)
		g.step_shift()
	check(g.s.award==count and g.s.in_transit==0,"Single acknowledgement after 4 days")

func season_digests(g) -> Array:
	var d=g.s
	return [hash(d.register),hash(d.homes),hash(d.stock),hash(d.known),hash(d.choices),hash(d.jobs),hash(d.docket),hash(d.transcripts),hash(d.territory),hash(d.services),hash(d.quarter),hash(d.white),hash(d)]

func copied_seasons(pilot,reference:Array) -> void:
	var g=make_game()
	var save=Store.new("user://test/contract/seasons/")
	var cursor=0
	var results=0
	var restores=0
	var journal=pilot.journal
	var targets=[9,1749,2006,3270,8107,11700,14210,14403,14549]
	var until=D.END
	var bytes=0
	var turns=0
	while not g.s.ended and g.s.turn<until:
		# Simulate the same shift boundaries under variable per-frame budgets.
		var batch=[1,4,8,16][int(g.s.turn/116)%4]
		for j in batch:
			if g.s.ended or g.s.turn>=until:break
			var t=g.s.turn
			if t in targets:
				if not check(save.save_slot("manual4",g.s)=="","Checkpoint "+str(t)):return
				var loaded=Game.new()
				loaded.s=save.read_slot("manual4")
				loaded.ensure_services()
				if not check(loaded.s==g.s,"Reload equality "+str(t)):return
				g=loaded
				restores+=1
			while cursor<journal.size() and journal[cursor][0]==t:
				var op=journal[cursor]
				var status=g.action(op[1],op[2],op[3])
				if status!="":
					check(false,"Divergence "+str(op)+" "+status)
					return
				cursor+=1
			if not check(g.step_shift(),"Replay halted at "+str(t)):return
			g.effects.clear()
			if D.clock(t).end==g.s.turn:
				var stamp=season_digests(g)
				if results>=reference.size() or stamp!=reference[results]:
					check(false,"Different season "+str([g.s.turn,stamp,reference[results] if results<reference.size() else []]))
					return
				results+=1
			var row=g.balance_at(t)
			if not check(row.size()==g.STRIDE,"Missing row "+str(t)):return
			for k in 6:
				var p=k*6
				if row[p]+row[p+1]-row[p+2]-row[p+3]+row[p+4]!=row[p+5]:
					check(false,"Out of balance "+str([t,k,row.slice(p,p+6)]))
					return
			turns+=1
	bytes=var_to_bytes(g.s).size()
	check(results==80 and restores==targets.size() and cursor==journal.size() and g.s==pilot.g.s,"Full state equality")
	print("REPLAY  seasons=",results,"  restored=",restores,"  shifts=",turns,"  accounted cells=",turns*6,"  bytes=",bytes,"  commands=",cursor,"  result=",g.s.wins)
