extends "res://tests/edition.gd"
## One set of user input events covers the new indoor scene, dialogue, the
## pencil calculator and the normal permit / boarding / receipt timeline.
const Lines=preload("res://data/replies.gd")
var checks=0
var proof=[]
var fast=false
var prefix="v6"
func verify(value,what:String):
	checks+=1
	check(value,what)
func photo(tag:String,phase:float=-1.,clean:=false):
	stage=tag
	app.ui.mouse=Vector2(-100,-100)
	app.ui.hover=""
	app.ui.queue_redraw()
	if app.street.active:
		app.street.clean=clean
		app.street.mask=0.
	if phase>=0:
		app.town.rooms.below.actors.elapsed=phase-5./30.
	await frames(5)
	var region=Rect2(-1,-1,app.ui.size.x+2,app.ui.size.y+2)
	for item in app.ui.hit_boxes:
		verify(region.encloses(item[0]),"not in frame: "+item[1])
		hits+=1
	if not fast:root.get_texture().get_image().save_png("res://evidence/"+prefix+"_"+tag+".png")
	proof.append(tag)
	print("SNAP ",tag," phase ",snappedf(app.town.rooms.below.actors.phase,.01) if app.street.underground() else -1)
	if clean:
		app.street.clean=false
		app.ui.queue_redraw()
		await frames(2)

func check_answers():
	inspect_typesetting()
	var n=0
	for id in Cards.CARDS:
		var choices=Cards.CARDS[id][4]
		if id in ["invite","letter","neighbor_letter","original"]:
			n+=choices.size()
			continue
		var replies=Lines.ANSWERS.get(id,[-1,"",[]])[2]
		verify(choices.size()==replies.size(),"responses "+id)
		for txt in replies:
			verify(app.ui.lines_for("“"+txt+"”",502.,18,app.ui.SERIF).size()<=2,"long response "+id+": "+txt)
			n+=1
	print("REPLIES ",n," base choices including 4 context-dependent cards")

func paper(key:String,expected:Vector2i,left:int):
	await click("streetcam:pencil_"+key)
	var v=app.street.visit
	var mechanism=app.town.rooms.below.machine
	verify(mechanism.values==expected,"counter target "+key)
	verify(Vector2i(v.reading.daily,v.reading.used)==expected,"ledger "+key)
	verify(v.reading.free==left,"available positions "+key)
	verify(v.approved==0,"pencil cannot grant approval")

func wait_chapter(key:String):
	for i in 1320:
		if app.replay_target=="":break
		await process_frame
	verify(app.g!=null and app.excerpt==key,"hand over "+key)

func seek_steps(count:int):
	for j in count:
		if not app.g.s.events.is_empty() or app.g.s.ended:break
		app.advance(false)
	app.refresh(true)
	await frames(5)

func look():
	app.continue_slot=""
	app.ui.title_fade=4.
	await photo("title")
	await click("page:credits")
	await click("listen:cup")
	verify(app.sound.current=="cup" and app.sound.ALBUM.size()==20,"soundtrack")
	await photo("album")
	await click("back")
	await click("street")
	await click("streetcam:seventh")
	verify(app.street.underground() and app.town.rooms.below.visible,"desk loaded")
	verify(app.town.cam.far==24. and app.town.env.fog_height_density==0.,"no exterior fog")
	verify(app.sound.room_playing and app.sound.layers.has("underground"),"sound in hall")
	await photo("window",5.7)
	await click("streetcam:alternative")
	await photo("hall",4.4,true)
	for i in 6:
		await click("streetcam:study_"+str(i))
		await photo(["transfer","clerk","family","ticket","cup","letters"][i],[5.74,4.52,9.42,5.74,7.13,10.11][i],true)
	await click("streetcam:ask")
	await photo("ask",4.52)
	await click("streetcam:question1")
	await click("streetcam:question2")
	await click("streetcam:detail")
	await photo("meter")
	await paper("train",Vector2i(2600,2720),0)
	verify(app.street.visit.reading.gap==24,"refuse dry beds")
	await frames(27)
	await photo("deficit")
	await paper("share",Vector2i(2600,2600),0)
	await paper("build",Vector2i(3050,2720),56)
	await frames(27)
	await photo("works")
	await paper("fill",Vector2i(3050,3000),0)
	await paper("one",Vector2i(3050,3005),0)
	verify(app.street.visit.reading.gap==1,"beds bind before water")
	await paper("minus",Vector2i(3050,3000),0)
	await paper("original",Vector2i(2600,2600),0)
	await click("streetcam:take_desk")
	await wait_chapter("aqueduct")
	verify(not app.street.active and app.ui.page=="summit" and app.ui.tab==0,"start from reception")
	verify(app.town.cam.far>500. and app.town.env.fog_height_density>.01,"exterior restored")
	verify(not app.town.rooms.below.visible and not app.sound.room_playing,"no chamber sound or mesh in town")
func live():
	app.prefs.font=2
	app.settings_apply()
	var g=app.g
	var book=app.street.visit
	var before=hash(g.s)
	await photo("ledger")
	await click("street:seventh")
	await click("streetcam:ask")
	verify(book.can_file and not book.pretend and g.s.turn==2976,"contact from water book")
	await click("streetcam:question2")
	await photo("news",4.52)
	await click("streetcam:detail")
	await paper("share",Vector2i(2600,2480),24)
	await frames(27)
	await photo("balance")
	verify(hash(g.s)==before and g.quota_data().free==0,"trial leaves campaign unchanged")
	await click("streetcam:filewater")
	verify(not app.street.active and app.ui.page=="summit" and app.ui.tab==0,"back to meeting")
	await click("do:agenda:share")
	verify(g.s.events.front()=="water_turn" and g.quota_data().free==24,"new space authorized by volunteers")
	app.film.begin(app,"water_turn",true)
	app.film.at=4.81
	app.town.rooms.below.actors.elapsed=5.55
	await photo("deskfilm")
	await click("skipfilm")
	await photo("promise")
	before=hash(g.s)
	await click("street:seventh")
	verify(app.street.underground() and not book.can_file,"read during event")
	await click("streetcam:detail")
	await paper("train",Vector2i(2600,2600),0)
	await click("streetcam:exit")
	verify(hash(g.s)==before and g.s.events==["water_turn"] and not app.street.active,"return to same letter")
	await click("decide:0")
	verify(g.s.services.pilot_ready==0 and g.quota_data().free==24,"still no permit")
	app.open_page("summit","",3)
	await click("do:permit")
	verify(g.s.services.pending==24 and g.s.services.pilot_ready==0,"pending 12 days")
	await photo("application")
	await seek_steps(24)
	print("AUTHORISED ",g.s.turn," events ",g.s.events," permits ",g.s.services.pilot_ready," rail ",g.s.rail," grid ",g.s.grid)
	verify(g.s.services.pilot_ready==24,"permit after hearing")
	if g.s.events.is_empty() and g.s.services.pilot_ready==24:
		if "L" not in g.s.grid:
			app.command("do:circuit:L")
			await seek_steps(1)
		if app.ui.page!="summit":app.open_page("summit","",3)
		await click("do:pilot::24")
		var riders=g.s.seventh_moved
		var amount=g.s.underground
		verify(riders>0 and riders<=24 and g.s.in_transit==riders,"passengers in transit")
		await click("street:seventh")
		verify(book.recorded==0 and book.family_id>=0 and book.reply.contains("路上"),"unarrived household")
		var h=book.family_id
		await click("streetcam:ask")
		await click("streetcam:question2")
		await photo("train",4.58)
		await click("streetcam:exit")
		verify(app.ui.page=="summit" and app.ui.tab==3,"recover train tab")
		await seek_steps(8)
		verify(g.s.underground==amount+riders and g.s.homes[h].status=="resident","receipt confirmed")
		await click("street:seventh")
		verify(book.recorded==riders and book.family_id==h,"receipt in clerk's file for same family")
		await click("streetcam:ask")
		await click("streetcam:question2")
		await photo("received",4.51)
		await click("streetcam:household")
		verify(app.ui.selected_house==book.family_id and app.ui.page=="register","matching file")
		print("ARRIVAL ",riders," people, household ",h," documented at ",g.s.turn)
	app.clear_panels()
	var closure=""
	var audit=""
	for id in g.s.transcripts:
		var card=g.s.transcripts[id]
		if card.key=="closure":closure=id
		if card.key=="audit":audit=id
	var notes=g.s.transcripts[closure].get("post",[])
	verify(notes.size()==3,"waiting household slips")
	verify(g.s.transcripts["0"].has("post"),"third night outcome")
	verify(g.s.transcripts[audit].get("post",[]).size()>=2,"water receipts")
	app.open_page("history")
	app.command("document:"+closure)
	await click("post:"+closure)
	await photo("post")
	await click("document:"+closure)
	verify(app.ui.subindex==0 and app.ui.choice==closure,"original answer intact")
	app.command("post:"+audit)
	await photo("audit")
	app.command("post:0")
	await photo("lantern")
	await click("rewind:0")
	await click("confirm")
	for i in 450:
		if app.replay_target=="":break
		await process_frame
	verify(app.g.s.turn==0 and app.g.s.events==["arrival"] and app.g.s.transcripts.is_empty(),"no future post after rewind")
	await click("decide:1")
	await seek_steps(6)
	var next=app.g.s.transcripts["0"].post
	verify(next.size()==1 and next[0][2].contains("照说好的"),"alternate outcome")
	print("REWIND ",app.g.s.turn," ",next)

func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await frames(10)
	var args=OS.get_cmdline_user_args()
	if "--quick" in args:fast=true
	if "--live" in args:
		await click("street")
		await click("streetcam:seventh")
		await photo("window",5.7)
		await photo("transfer",5.74,true)
		await click("streetcam:study_5")
		await photo("letters",8.3,true)
		await click("streetcam:exit")
		app.begin_excerpt("aqueduct")
		await wait_chapter("aqueduct")
	else:
		await look()
		check_answers()
	if not "--photos" in args and app.g:await live()
	print("SEVENTH inputs=",presses," hit regions=",hits," checks=",checks," errors=",bad)
	app.stop()
	app.sound.shutdown()
	await create_timer(.5).timeout
	quit(1 if not bad.is_empty() else 0)
