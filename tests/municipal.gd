extends "res://tests/regional_walk.gd"
## Run in a hidden Godot window. All input stays in this SceneTree. Captions
## and story decisions are rendered by the same code as the live campaign.
var film=false
var opts=[]
var manifest=[]

func frame(id:String,wait:=11):
	move(Vector2(15.,220.))
	await photo(id,wait,false)

func movements():
	app.begin_settlement("new")
	settle()
	await hold(13)
	await mark("end_tour",21)
	a.silence(true)
	guard("108 residents, 42 on day shift",g.s.population==108 and g.on_duty==42 and g.s.workers.size()==66)
	guard("four roles",g.roll_summary().worker==54 and g.roll_summary().engineer==12 and g.roll_summary().child==24 and g.roll_summary().student==18)
	await mark("population")
	await frame("01-people")
	await mark("close")
	await mark("build")
	await frame("02-plans")
	await mark("close")
	await mark("goods:coal")
	await frame("03-ledger")
	await mark("close")
	if notes.size():return
	g.zone(["well","wagon","coal","wood","metal"])
	a.read_changes()
	a.silence(true)
	a.toast_time=0.
	shot(Vector3(7.5,.82,-33.4),29.,-.19,.664)
	a.dispatch("hud")
	move(Vector2(-30.,-30.))
	await hold(18)
	a.change_speed(1.)
	var find=-1
	var shots=folder+"walk/"
	if film:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(shots))
	for p in g.s.workers:
		if p.order=="well" and p.route.size()>=11 and find<0:find=p.id
	guard("located a water carrier",find>=0)
	if find<0:return
	var steps=[]
	var minutes=[]
	var prev=Vector3.ZERO
	for tick in (151 if film else 83):
		await RenderingServer.frame_post_draw
		var body=w.residents.models[find].body
		var p=body.position
		if film:
			var image=root.get_texture().get_image()
			image.save_jpg(shots+("%04d.jpg"%tick),.971)
		if tick==37:root.get_texture().get_image().save_png(folder+"04-working.png")
		if tick>8 and tick<80 and g.s.workers[find].stage=="walk":
			steps.append(p.distance_to(prev))
			minutes.append(g.s.time)
			manifest.append([tick,g.s.time,snappedf(a.left,.001),p.x,p.z,body.visible])
		prev=p
	a.pause_clock()
	await hold(4)
	var frozen=w.residents.models[find].body.position
	await hold(10)
	guard("pause freezes walking",frozen.is_equal_approx(w.residents.models[find].body.position))
	var stills=steps.filter(func(d):return d<.0001).size()
	if steps.size():
		print("MOTION ",find," frames ",steps.size()," stops ",stills," min ",steps.min()," max ",steps.max()," avg ",steps.reduce(func(sum,e):return sum+e,.0)/steps.size()," first ",minutes.front()," last ",minutes.back())
	guard("smooth walk between simulation minutes",steps.size()>=52 and not stills and steps.max()<.191 and minutes.back()-minutes.front()<=9)
	var report=FileAccess.open(folder+"motion.json",FileAccess.WRITE)
	report.store_string(JSON.stringify(manifest," "))
	report.close()
	a.dispatch("hud")

func debate_day():
	await restore("governing","milestone")
	await frame("05-city")
	guard("day mode on strip and no 48x hit target",h.hit_boxes.any(func(v):return v[1]=="long" and v[0].end.y<=64.) and not h.hit_boxes.any(func(v):return v[1]=="speed:48"))
	await mark("long")
	guard("day mode enabled",g.c.long_mode)
	await mark("long")
	await mark("desk:warmth")
	await frame("06-heat")
	var home=g.live_id("house")
	var warm=g.warm_count
	await mark("warm:"+home+":-6")
	guard("partial supply changes residents",g.warm_count==warm-6 and g.thermal_gap>=6)
	await frame("07-shortage")
	await mark("layer:heat")
	await frame("08-grid")
	await mark("desk:warmth")
	await mark("auto_heat")
	guard("automatic heating restored",g.warm_count==warm)
	await mark("desk:study")
	await frame("09-no-lab")
	guard("no science from mill",not g.lab_seats() and g.c.research.is_empty() and g.c.theory.values().all(func(u):return u==0))
	await mark("desk:vote")
	await mark("law:L01")
	await frame("10-bills")
	await mark("floor:L01:1")
	guard("time held for the assembly",a.desk=="debate" and a.speed==0)
	guard("minority proposal starts at four",g.roll_call("L01",1).votes==4)
	await mark("seat:1")
	guard("speaker and caption match live seat",a.cue=="seat_l01_1" and a.speaker_name()==R.D.SPEAKERS[1])
	await frame("11-chamber")
	await mark("argue:show")
	await mark("accept")
	guard("an opposition seat changed sides",g.roll_call("L01",1).votes==5 and g.rounds_left()==2)
	await mark("seat:7")
	await mark("argue:promise")
	await mark("accept")
	await mark("seat:2")
	await mark("argue:grant")
	await mark("accept")
	guard("bounded three interventions",g.rounds_left()==0 and g.roll_call("L01",1).votes==7)
	if notes.size():return
	a.toast_time=0.
	await frame("12-terms")
	var water=g.s.store.water
	await mark("vote:L01:1")
	await frame("13-confirm")
	await mark("accept")
	guard("legislation debits agreed grants only upon passing",g.statute("L01")==1 and g.s.store.water==water-48 and g.c.pledges.size()==1)
	await frame("14-law")
	await mark("reply:0")
	a.silence(true)
	await mark("leave_desk")
	await mark("trips",25)
	await mark("region:lodge",25)
	await mark("launch:lodge:find")
	if notes.size():return
	g.advance(3600)
	a.read_changes()
	await hold(20)
	guard("incoming exchange",g.s.messages.size() and str(g.s.messages[0]).begins_with("signal:lodge:"))
	await frame("15-east",15)
	if notes.size():return
	var supplies=g.s.store.duplicate()
	await mark("reply:0")
	guard("goods remain on expedition",g.s.survey.cargo.food==216 and not g.s.explored.has("lodge") and supplies==g.s.store)
	g.advance(4510)
	a.read_changes()
	await frame("16-return",22)
	guard("eight passengers arrive",g.s.population==116 and not g.s.outbound)
	await mark("arrived")
	if a.chart.active:await mark("city")
	if notes.size():return
	g.advance(1440*15)
	a.read_changes()
	a.silence(true)
	await frame("17-houses",22)
	guard("annual homes story",g.s.messages.size()>0 and g.s.messages[0]=="year1")
	if notes.size():return
	var boards=g.s.store.timber+g.pending_for("timber")
	print("BEFORE DOORS ",g.s.store.timber," + ",g.pending_for("timber"))
	await mark("reply:0")
	print("AFTER DOORS ",g.s.store.timber," + ",g.pending_for("timber")," ledger ",g.s.book.timber)
	guard("documented houses and actual material cost",g.s.store.timber+g.pending_for("timber")==boards-8 and g.s.book.timber.get("第一排木板房",0)==-8 and g.c.people.any(func(q):return q.cert>0))
	g.advance(1440*6)
	a.read_changes()
	guard("representative returns to check the promise",g.c.pledges[0].result!="pending")
	print("REVIEW ",g.c.pledges[0])

func business():
	await restore("governing","auto")
	var view=g.s.buildings.values().filter(func(b):return b.kind=="warehouse")
	guard("real warehouse in first town",view.size()>0)
	if notes.size():return
	var depot=view[0]
	var point=R.point(depot.pos)
	shot(point+Vector3.UP*1.87,24.3,.277+depot.rot*PI/2.,.526)
	a.dispatch("hud")
	await frame("18-warehouse",23)
	a.dispatch("hud")
	a.select_site(depot.id)
	await frame("19-capacity",19)
	await mark("goods:coal")
	await frame("20-coal")
	await mark("close")
	await mark("build")
	await mark("chapter:1")
	await mark("place:pit",30)
	w.camera(0.,true)
	var spot=Vector2i.ZERO
	for key in g.seams:
		if g.seams[key]<83:continue
		var test=g.plan_build("pit",key,0)
		if test.why=="":spot=key;break
	guard("open coal site",spot!=Vector2i.ZERO)
	var cursor=w.project(R.point(spot))
	move(cursor)
	await hold(14)
	await photo("21-coal-map",5,false)
	guard("map shows seam and actual grade",a.plan.has("seam") and a.plan.seam>=48 and a.weather.visible and a.weather.geology>.99)
	print("PIT ",spot," ",a.plan.get("seam",0)," predicted ",g.pit_rate(a.plan.get("seam",0)))
	if notes.size():return
	await mark("close")
	await mark("desk:study")
	await frame("22-science")
	await mark("desk:hiring")
	await frame("23-faculty")
	var id=g.live_id("lab")
	guard("hired real engineers",id in g.s.buildings and g.roll_summary().hired>=2)
	if notes.size():return
	var roster=g.roll_summary()
	await mark("appoint:"+id+":night")
	guard("released a researcher",roster.hired==g.roll_summary().hired+1)
	await mark("appoint:"+id+":night")
	guard("filled night research post",roster.hired==g.roll_summary().hired)
	if not g.course_issue("trade"):
		var started=g.c.classroom.size()
		await mark("course:trade")
		await mark("accept")
		guard("enrol via HUD",started+1==g.c.classroom.size())
	await mark("desk:mentors")
	await frame("24-teaching")
	await mark("desk:power")
	await frame("25-electric")
	await mark("desk:routes")
	await frame("26-goals")
	await mark("leave_desk")
	await restore("governing","season")
	await mark("desk:study")
	await frame("27-speed")
	await mark("desk:hiring")
	await frame("28-hires")

func run():
	opts=OS.get_cmdline_user_args()
	film="film" in opts
	folder="res://.work/field16/"+(opts[0] if opts.size() else "window")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.settlement_book.folder="user://test/municipal/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=3.
	await hold(10)
	if "all" in opts or "walk" in opts:await movements()
	if "all" in opts or "vote" in opts:await debate_day()
	if "all" in opts or "work" in opts:
		if notes:print("EARLIER ",notes);crops["earlier"]=notes.duplicate();notes.clear()
		await business()
		if "earlier" in crops:notes.append_array(crops.earlier)
	print("TEXT ",crops)
	print("MUNICIPAL RESULT ",root.size," ",checks," checks, errors ",notes)
	app.open_title()
	await hold(9)
	app.ready_to_play=false
	app.sound.shutdown()
	app.speech.exit_voices()
	await hold(10)
	app.queue_free()
	await hold(4)
	quit(0 if notes.is_empty() else 1)
