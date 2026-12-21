extends "res://tests/capture.gd"
## Recorded entirely from the playable aqueduct episode. Title selection,
## camera choices and cut lengths are staged. Calls to the normal campaign
## queue set every quantity, name and date. No simulation state is edited.
const END_FRAME=2580
const CUTS=[138,288,397,444,496,607,763,1127,1180,1335,1434,1550,1671,1810,1985,2153,2321]
var house_id=-1
var received=0
var delta_ledger=0

func visit(where:String):
	cmd("street:"+where)
	app.street.mask=0.
	check(app.street.active,"can visit "+where)
func button(what:String):
	cmd("streetcam:"+what)
	app.street.mask=0.
func document(key:String):
	for pos in app.g.s.transcripts:
		if app.g.s.transcripts[pos].key==key:
			check(not app.g.s.transcripts[pos].get("post",[]).is_empty(),"postcard for "+key)
			cmd("post:"+pos)
			return
	check(false,"letter missing "+key)

func take(k:int):
	match k:
		0:
			cmd("page:chapters")
			cmd("tab:1")
			app.ui.hover="excerpt:aqueduct"
		138:
			chapter("aqueduct")
			check(app.g.s.turn==2976 and app.g.quota_data().free==0,"unmodified water ledger")
			delta_ledger=hash(app.g.s)
		222:app.ui.hover="street:seventh"
		288:
			visit("seventh")
			button("alternative")
			app.street.clean=true
			app.town.rooms.below.actors.elapsed=0.
		397:button("study_0")
		444:button("study_3")
		496:button("study_2")
		607:
			app.street.clean=false
			button("ask")
		733:app.ui.hover="streetcam:detail"
		763:button("detail")
		805:app.ui.hover="streetcam:pencil_train"
		824:button("pencil_train")
		890:app.ui.hover="streetcam:pencil_share"
		912:button("pencil_share")
		986:app.ui.hover="streetcam:pencil_build"
		1006:button("pencil_build")
		1052:button("pencil_fill")
		1105:app.ui.hover="streetcam:filewater"
		1127:
			button("filewater")
			check(hash(app.g.s)==delta_ledger,"calculator is read only")
		1146:app.ui.hover="do:agenda:share"
		1180:
			cmd("do:agenda:share")
			check(app.g.s.events==["water_turn"],"neighbors agree")
		1309:app.ui.hover="decide:0"
		1335:
			cmd("decide:0")
			app.town.overview(true)
			check(app.g.s.services.pilot_ready==0 and app.g.quota_data().free==24,"hearing still required")
		1434:
			cmd("page:summit:3")
			app.ui.hover="do:permit"
		1463:
			cmd("do:permit")
			check(app.g.s.services.pending==24,"twenty four requested")
		1550:
			for j in 24:app.advance(false)
			app.refresh(true)
			app.ui.status_left=0.
			check(app.g.s.turn==3000 and app.g.s.services.pilot_ready==24,"twelve day permit")
		1591:app.ui.hover="do:pilot::24"
		1619:
			received=app.g.s.underground
			cmd("do:pilot::24")
			check(app.g.s.in_transit==24,"train departs")
		1654:app.ui.hover="street:seventh"
		1671:
			visit("seventh")
			button("question2")
			app.town.rooms.below.actors.elapsed=2.28
			house_id=app.street.visit.family_id
			check(house_id>=0 and app.street.visit.reply.contains("路上"),"no receipt before arrival")
			print("Departure ",app.g.s.turn," ",app.street.visit.reply)
		1810:
			button("exit")
			visit("north")
			app.street.clean=true
			app.town.weather(app.g.vision(),true)
		1985:
			button("exit")
			for j in 8:app.advance(false)
			app.refresh(true)
			visit("seventh")
			button("question2")
			app.town.rooms.below.actors.elapsed=1.81
			check(app.g.s.underground-received==24 and app.g.s.turn==3008,"four days from station")
			check(app.street.visit.family_id==house_id and app.street.visit.recorded==24,"signed by the same family")
			print("Arrival ",app.g.s.turn," ",app.street.visit.reply)
		2153:
			button("exit")
			app.clear_panels()
			document("audit")
		2321:
			visit("seventh")
			button("alternative")
			app.street.clean=true
			app.town.rooms.below.actors.elapsed=.59
			app.town.rooms.below.study=0
	# Lens moves are small and stay in the original 3D space.
	if (k>=288 and k<397) or k>=2321:
		var phase=clampf((k-288.)/109.,0.,1.) if k<397 else clampf((k-2321.)/259.,0.,1.)
		var ratio=1.-.134*phase if k<397 else .912+.24*smoothstep(.0,1.,phase)
		app.street.target_zoom=ratio
		app.street.zoom=ratio
	if k>=1810 and k<1985:
		app.street.architecture=true
		app.street.zoom=.99-.083*float(k-1810)/175.
		app.street.target_zoom=app.street.zoom
	var fade=1.-minf(smoothstep(.0,32.,k),smoothstep(.0,70.,END_FRAME-k))
	for start in CUTS:
		var width=3. if start in [397,444,496] else 7.
		fade=maxf(fade,1.-smoothstep(0.,width,absf(k-start)))
	curtain.color=Color(.014,.021,.027,fade)
	app.ui.queue_redraw()
	if k%300==0:print("Seventh City ",k," / ",END_FRAME)

func run():
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	app.prefs.music=0
	root.add_child(app)
	silent_title()
	var top=CanvasLayer.new()
	top.layer=10
	root.add_child(top)
	curtain=ColorRect.new()
	curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
	curtain.size=Vector2(4200,2600)
	top.add_child(curtain)
	for i in END_FRAME+1:
		take(i)
		await RenderingServer.frame_post_draw
	app.stop()
	app.sound.shutdown()
	print("WATER REEL END ",("FAIL" if failed else "PASS"),"  ",root.size)
	await create_timer(.25).timeout
	quit(1 if failed else 0)
