extends "res://tests/voices.gd"
## Rehearse the changes to the new listening room and only the affected council.
const Rolls=preload("res://data/ballots.gd")

func check_archive():
	var g=app.g
	var rec=app.ui.council_record()
	var order_count=g.s.command_log.size()
	var history_before=vo.transcript.size()
	var original=g.s.hearings.back()
	check(rec.yes==original[4] and rec.seats==original[3],"sealed count and votes")
	check(rec.notice==["law_l04_0","response_l04_0"],"original street notice")
	var live=g.vote_info("L04",0).filter(func(a):return a[2]).size()
	print("BALLOT original ",rec.yes," displayed ",rec.seats.filter(func(a):return a[2]).size()," future forecast ",live)
	await click("sub:1")
	check(app.ui.council_record().is_empty(),"other proposal shows forecast")
	await click("sub:0")
	await click("minutes")
	check(app.ui.tab==2 and app.ui.council_record()==rec,"open the signed copy")
	await picture("minutes")
	var old=g.s.register[106].duplicate()
	g.s.register[106][3]="迁出"
	await click("hear:seat:4")
	await frames(9)
	check_line("seat_l04_4")
	g.s.register[106]=old
	await click("hear:minutes")
	await frames(22)
	check_line("law_l04_0")
	await picture("minutes_play")
	await skip_sound()
	check_line("response_l04_0")
	check(vo.deck=="archive" and vo.transcript.size()==history_before,"playback stays out of recents")
	await click("hear:minutes")
	check(vo.active.is_empty() and vo.queue.is_empty(),"pause replay")
	check(g.s.command_log.size()==order_count and g.s.hearings.size()==1 and g.law("L04")==0,"replay does not vote")
	# An in-memory ledger tests rejected amendments and repeal of the
	# historical side without changing the campaign or touching any save.
	var fixture={"choices":{"home":1},"transcripts":{"0":{"key":"home"}},"decisions":[[7]],"hearings":[
		[1,"L03",0,[],2],[2,"L03",0,[],6],[3,"L03",1,[],3],[4,"L03",1,[],8],
		[5,"L03",-1,[],1],[6,"L03",-1,[],7],[7,"L01",1,[],3],[8,"L01",-1,[],5]]}
	var list=Rolls.book(fixture)
	var codes=["vote_lost","law_l03_0","amend_lost","amend_l03_1","repeal_lost","repeal_l03_1","law_l01_1","repeal_l01_1"]
	for i in list.size():
		check(list[i].notice[0]==codes[i] and list[i].notice[0] in vo.bank,"announcement "+codes[i])
	check(list[6].assigned and list[6].passed and not Rolls.full_roll(list[6]),"housing directive and legacy roll")
	print("ARCHIVE ",codes," no new votes, no new recents")

func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.continue_slot=""
	app.ui.title_fade=3.
	vo=app.speech
	vo.speaking.connect(say)
	await frames(12)
	await click("page:credits")
	await picture("credits")
	await click("page:voices")
	await click("tab:2")
	var total={}
	for section in vo.shelves.size():
		var list=vo.shelves[section]
		check(list.size()>0,"empty shelf")
		for k in list:
			check(k not in total,"repeat "+k)
			total[k]=true
			var caption=vo.bank[k].text
			check(caption.length()>6 and "{" not in caption,"full caption "+k)
		print("SHELF ",section," ",vo.SHELVES[section]," ",list.size())
	check(total.size()==vo.bank.size(),"bank sizes")
	await click("hear:group:2")
	await click("more")
	await click("hear:library:seat_l01_7")
	await frames(17)
	check_line("seat_l01_7")
	await picture("all")
	await click("hear:group:4")
	await click("hear:library:water_gap")
	await frames(13)
	check_line("water_gap")
	check(vo.active.text.length()>15,"listen to a dynamic cue without inventing a number")
	await click("back")
	await click("back")
	await click("new")
	await click("decide:0")
	app.speech.cancel()
	app.ui.status_left=.0
	var g=app.g
	var initial=g.council_members()
	check(initial==g.VOTE.IDS,"nine original speaking parts on day one")
	check(g.age(106)==39 and g.s.register[106][2]=="机修厂长","works identity")
	# Older rosters and absence can require several replacements at once.
	var row=g.s.register[106].duplicate()
	var prior=g.s.register[168].duplicate()
	g.s.register[106][1]=-7
	g.s.register[168][3]="迁出"
	var seen={}
	for k in g.council_members():
		check(k not in seen and k>=0 and g.employed(k),"one living member per seat")
		seen[k]=true
	check(not seen.has(106) and not seen.has(168),"not eligible")
	g.s.register[106]=row
	g.s.register[168]=prior
	await click("page:council")
	await click("law:L04")
	await picture("proposals")
	await click("hear:seat:6")
	await frames(28)
	check_line("seat_l04_6")
	await picture("teacher")
	await click("hear:seat:4")
	await frames(17)
	check_line("seat_l04_4")
	check(g.law("L04")==-1,"listening is not voting")
	await click("do:law:L04:0")
	await frames(26)
	check_line("law_l04_0")
	await picture("apprentices")
	await skip_sound()
	check_line("response_l04_0")
	await picture("apprentice")
	await click("back")
	await picture("street_comment")
	await click("page:council")
	await click("law:L04")
	await check_archive()
	await click("tab:1")
	await click("do:edict:night")
	await frames(17)
	await picture("night")
	print("RECEIVER ",total.size()," entries, ",presses," clicks, ",hits," bounds, errors=",bad)
	app.sound.shutdown()
	app.speech.cancel()
	app.queue_free()
	await frames(3)
	quit(0 if bad.is_empty() else 1)
