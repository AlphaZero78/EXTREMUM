extends "res://tests/release.gd"
## New chapter handoffs, the original decision reached by rewind, and its backup.
func second_page(which:String):
	app.open_title()
	await click("page:chapters")
	await click("tab:1")
	if which=="invitation":await snapshot("selection")
	await click("excerpt:"+which)
	for i in 880:
		if app.replay_target=="":break
		await process_frame
	check(app.g!=null and app.excerpt==which,"load "+which)
	if not app.g:return
	check(app.g.s.turn==int(app.chapters[which].at),"turn "+which)
	print("Reached ",which," ",app.g.s.turn," ",app.g.s.events," page=",app.ui.page)
	await snapshot(which)

func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await frames(6)
	for key in ["invitation","astride","river","aqueduct","drawing","trinity"]:
		await second_page(key)
		if key=="invitation":
			await click("event_roster")
			await click("readhouse:0")
			await click("do:nominate:2:0")
			await click("back")
			await click("return_event")
			check(app.g.condition("invite",0)!="","withdrawal blocks boarding")
			await click("decide:2")
			check(app.g.s.homes[0].status=="local" and app.g.s.in_transit>0,"alternate family")
		if key=="astride":
			var id=app.g.s.events[0].get_slice(":",1)
			await click("decide:3")
			for i in 56:
				if not app.g.s.events.is_empty() or app.g.s.exploring.is_empty():break
				app.advance(false)
			check(app.g.s.mentors.get(id,{}).get("method","")=="异地进修","off-site study")
		if key=="aqueduct":
			check(app.g.quota_data().free==0,"unmodified water allowance")
			if app.g.s.events.is_empty() and app.g.s.rail>0:
				await click("do:agenda:share")
				if not app.g.s.events.is_empty():await click("decide:0")
				check(app.g.quota_data().free==24,"voluntary capacity")
				app.command("page:summit")
				await snapshot("volunteer")
		if key=="drawing":
			check(app.g.s.docket.lottery.size()==6 and app.g.home_size(app.g.s.docket.lottery)==24,"24 real people on lottery list")
			await click("event_roster")
			await snapshot("names")
			await click("return_event")
			await click("decide:0")
			check(app.g.s.in_transit==24,"lottery train")
	check(app.g.s.events==["last_bell"],"final signature")
	await click("decide:0")
	for i in 64:
		if app.g.s.ended:break
		app.advance(false)
	app.refresh(true)
	check(app.g.s.wins.size()==3,"combined ending")
	await snapshot("triple_result")
	await click("page:handoff")
	await snapshot("names_end")
	await click("tab:1")
	await snapshot("foreign_end")
	await click("tab:2")
	await snapshot("review")
	var code=app.ui.document_for("seven")
	await click(code)
	await snapshot("seven_letter")
	var item=app.ui.choice
	await click("rewind:"+item)
	await snapshot("rewind")
	await click("confirm")
	for i in 800:
		if app.replay_target=="":break
		await process_frame
	check(app.g.s.turn==14402 and app.g.s.events==["seven"],"rewind before the night")
	if app.g.s.turn==14402:
		app.town.set_train("heat",true,false)
		app.town.train_time=5.87
		app.film.begin(app,"seven",true)
		app.film.at=5.87
		await snapshot("train")
		app.film.finish()
		app.command("decide:0")
		app.command("step")
		check(app.g.s.choices.seven==0,"new choice")
		check(app.arc.read_slot("origin").wins.size()==3,"previous ending kept")
		await click("pause")
		await click("page:load")
		await snapshot("previous")
		await click("load:origin")
		await click("confirm")
		check(app.g.s.wins.size()==3 and app.g.s.choices.seven==1,"restore after branch")
	app.stop()
	app.sound.shutdown()
	await create_timer(.45).timeout
	print("BRANCH CHECK controls=",hits," clicks=",presses," issues=",bad.size())
	print("QA ",bad.slice(0,8))
	quit(1 if bad.size()>0 else 0)
