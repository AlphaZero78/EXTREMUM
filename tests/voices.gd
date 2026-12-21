extends "res://tests/release.gd"
## One integrated session through public controls. No desktop mouse or real
## save, one fast-forward of the audio-only clock for the long branch cases.
var vo
var played=[]
var report={}
var minimal=false

func check_line(id:String):
	check(vo.entry==id,"expected "+id+" heard "+vo.entry)
	if id not in vo.bank:return
	check(vo.take.stream!=null,"stream "+id)
	check(vo.meter.size()>12,"waveform "+id)
	check(vo.active.get("text","")!="","caption "+id)
	check(vo.active.get("face","")!="","face "+id)
	if vo.entry==id:
		check(absf(vo.take.stream.get_length()-vo.span)<.09,"duration "+id)
		check(vo.take.playing or vo.timeline,"play "+id)

func picture(id:String):
	stage=id
	app.ui.mouse=Vector2(-120.,-120.)
	app.ui.hover=""
	app.ui.queue_redraw()
	await frames(4)
	var border=Rect2(-1.,-1.,app.ui.w+2.,app.ui.h+2.)
	for entry in app.ui.hit_boxes:
		if not border.encloses(entry[0]):check(false,"outside "+entry[1])
		hits+=1
	var file="res://evidence/v9_"+id+".png"
	var e=root.get_texture().get_image().save_png(file)
	check(e==OK,"snapshot "+id)
	report[id]=[vo.entry,vo.position,vo.span,vo.active.get("role","")]
	print("VIEW ",id," ",report[id])

func say(id:String):
	played.append(id)

func skip_sound():
	if vo.active.size():vo.position=vo.span+.61
	await frames(2)
	if not vo.queue.is_empty():vo.queue[0].delay=.0
	await frames(8)

func confirm_catalogue():
	var seen={}
	var faces={}
	var lengths=.0
	var n=0
	var chapters=preload("res://data/dispatches.gd").CARDS
	for key in chapters:check("letter_"+key in vo.bank,"missing card "+key)
	var replies=preload("res://data/replies.gd").ANSWERS
	for key in replies:
		for word in replies[key][2]:check(vo.match_speech(word)!="","missing answer "+key)
	for key in vo.bank:
		var p=vo.bank[key]
		check(app.ui.voice_art(p.face)!=null,"atlas "+key)
		var addr=p.face.get_slice("/",0)
		var grid=app.ui.GRIDS[addr]
		check(int(p.face.get_slice("/",1))<grid.x*grid.y,"tile "+key)
		check(ResourceLoader.exists(vo.PATH+key+".ogg"),"resource "+key)
		var clip=load(vo.PATH+key+".ogg")
		if not clip:continue
		check(clip is AudioStreamOggVorbis and not clip.loop,"master "+key)
		check(absf(clip.get_length()-p.duration)<.1,"length "+key)
		if key.begins_with("near_") or key.begins_with("water_"):
			var trace=Marshalls.base64_to_raw(p.mouth)
			check(trace.size()%3==0 and absf(trace.size()/120.-p.duration)<.08,"mouth "+key)
			n+=1
		faces[p.face]=true
		seen[key]=true
		lengths+=p.duration
	for i in 12:
		for seat in 9:check("seat_l%02d_%d"%[i+1,seat] in seen,"council part")
		for j in 2:
			var suffix="l%02d_%d"%[i+1,j]
			for prefix in ["law_","amend_","repeal_","response_"]:check(seen.has(prefix+suffix),"part "+prefix+suffix)
	print("BANK ",seen.size()," clips / ",roundf(lengths*10.)/10.," s / ",faces.size()," portraits / ",n," close")

func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.continue_slot=""
	app.ui.title_fade=2.
	vo=app.speech
	vo.speaking.connect(say)
	await frames(13)
	stage="library"
	confirm_catalogue()
	await picture("menu")
	await click("page:settings")
	await click("tab:1")
	await picture("sound")
	await click("vol:voice:-5")
	check(app.prefs.voice==89,"voice slider")
	await click("vol:voice:5")
	await click("pref:captions:2")
	await click("page:voices")
	await click("hear:preview:0")
	await frames(18)
	check_line("law_l01_1")
	await picture("english")
	app.prefs.captions=1
	check(vo.transcript.size()==0 and app.g==null,"audition is separate")
	await picture("receiver")
	await skip_sound()
	check_line("response_l01_1")
	await picture("seamstress")
	await click("hear:preview:7")
	await frames(11)
	check_line("water_stamp")
	check(vo.active.get("text","").length()>22,"full-length desk preview")
	await click("hear:preview:3")
	await frames(7)
	check_line("edict_night")
	await click("back")
	check(vo.entry=="","preview stopped")
	await click("back")
	await click("street")
	await click("streetcam:near_0")
	await frames(24)
	check_line("near_north_0_a")
	check(vo.speaker!=null and vo.speaker.mouth.size()>200,"rig reads real track")
	check(absf(vo.speaker.line_time-vo.position)<.05,"sound sync")
	await picture("station")
	await click("hear:repeat")
	check(vo.position<.21,"replay starts at zero")
	await click("streetcam:near_1")
	await frames(19)
	check_line("near_north_1_a")
	await picture("pack")
	await click("streetcam:near_-1")
	check(vo.entry=="","leave breaks speech")
	await click("streetcam:saloon")
	await frames(33)
	await click("streetcam:near_0")
	await frames(52)
	check_line("near_saloon_0_a")
	await picture("window")
	await click("streetcam:seventh")
	await click("streetcam:ask")
	await frames(19)
	check_line("water_beds")
	await click("streetcam:question2")
	await frames(27)
	check_line("water_stamp")
	await picture("stamp")
	await click("streetcam:exit")
	check(vo.entry=="" and vo.queue.is_empty(),"title clears player")
	await click("new")
	await frames(32)
	check_line("letter_arrival")
	await picture("arrival")
	await click("decide:0")
	await frames(20)
	check_line("reply_arrival_0")
	await picture("reply")
	await click("hear:stop")
	await picture("town")
	await click("page:council")
	await click("law:L04")
	var seen={}
	for member in app.g.council_members():
		check(member>=0 and member not in seen,"one resident per seat")
		seen[member]=true
	check(seen.has(106) and app.g.age(106)==39,"appointed works delegate")
	await picture("proposals")
	await click("hear:seat:6")
	await frames(28)
	check_line("seat_l04_6")
	check(app.g.law("L04")==-1,"speaking does not vote")
	await picture("teacher")
	var legis="do:law:L04:0"
	await click(legis)
	await frames(24)
	check(app.g.law("L04")==0,"actual apprenticeship law")
	check_line("law_l04_0")
	await picture("apprentices")
	var id_count=vo.performed
	app.do_it("law","L04",0)
	check(vo.performed==id_count,"repeated command ignored")
	app.ui.status_left=.0
	await skip_sound()
	check_line("response_l04_0")
	await picture("apprentice")
	await click("back")
	await picture("street_comment")
	await click("page:council")
	await click("tab:1")
	await click("do:edict:night")
	await frames(23)
	check_line("edict_night")
	await picture("night")
	var short=app.g.s.decree_until-app.g.s.turn
	check(short==60,"thirty-day order")
	await click("back")
	app.command("page:history")
	app.command("document:0")
	await frames(6)
	await click("hear:reply:0")
	await frames(15)
	check_line("reply_arrival_0")
	await picture("record")
	app.open_title()
	await click("lesson")
	await frames(16)
	check_line("letter_home")
	await click("decide:1")
	await frames(19)
	check_line("law_l01_1")
	await picture("housing")
	await skip_sound()
	check_line("response_l01_1")
	await picture("curtains")
	app.open_title()
	app.set_meta("enable_films",true)
	app.start_game(false)
	await frames(50)
	check_line("film_arrival_0")
	await picture("prologue")
	app.film.next()
	await frames(42)
	check_line("film_arrival_1")
	app.film.finish()
	await frames(28)
	check_line("letter_arrival")
	app.do_it("choose","",0)
	await frames(12)
	app.open_page("voices","",1)
	await frames(4)
	await click("hear:archive:0")
	await frames(14)
	await picture("listen_again")
	app.open_title()
	app.remove_meta("enable_films")
	await episode("closure")
	if app.g:
		await frames(26)
		check_line("letter_closure")
		await picture("closure")
		app.film.begin(app,"closure",true)
		app.film.next()
		await frames(45)
		check_line("film_closure_1")
		await picture("announcement")
		app.film.finish()
	app.open_title()
	# Exercise other possible outcomes against the actual vote code.
	app.start_game(false)
	app.do_it("choose","",0)
	app.g.s.trust=14
	app.g.s.vote_season=-1
	app.do_it("law","L03",0)
	await frames(14)
	check_line("vote_lost")
	check(app.g.law("L03")==-1,"lost vote stayed off the books")
	await picture("vote_lost")
	app.g.s.trust=98
	app.g.s.vote_season=-1
	app.g.s.laws.L07=1
	app.do_it("law","L03",0)
	await frames(15)
	check_line("law_l03_0")
	app.g.s.vote_season=-1
	app.do_it("law","L03",1)
	await frames(15)
	check_line("amend_l03_1")
	app.g.s.vote_season=-1
	app.do_it("law","L03",-1)
	await frames(15)
	check_line("repeal_l03_1")
	app.do_it("edict","night")
	await frames(12)
	check_line("edict_night")
	vo.cancel()
	var s=app.g.s
	var before=vo.cues.snapshot(s)
	s.turn=s.decree_until
	app.g.due_events()
	vo.cues.after_shift(app.g,before,false)
	await frames(18)
	check_line("expire_night")
	app.open_title()
	print("VOICES ",presses," clicks ",hits," bounds ",played.size()," performances, errors=",bad)
	var file=FileAccess.open("res://.work/logs/voice9-report.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"views":report,"performed":played,"errors":bad},"\t"))
	file.close()
	app.sound.shutdown()
	app.queue_free()
	await frames(4)
	quit(0 if bad.is_empty() else 1)
