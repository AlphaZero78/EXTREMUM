extends "res://tests/gallery_town.gd"
## Use the public interface once per scenario. No mouse warp, no ordinary saves.
const Cards=preload("res://data/dispatches.gd")
func inspect_typesetting():
	var ui=app.ui
	var found=0
	for key in Cards.CARDS:
		var item=Cards.CARDS[key]
		var section=item[3]
		var options=item[4]
		var pt=23
		var spacing=37.
		var lines=ui.lines_for(section,614.,pt,ui.SERIF)
		while pt>17 and lines.size()*spacing+options.size()*85+220.>836.:
			pt-=1
			spacing=pt*1.56
			lines=ui.lines_for(section,614.,pt,ui.SERIF)
		check(lines.size()*spacing+options.size()*85+220.<=836.,"body "+key)
		for line in lines:check(ui.SERIF.get_string_size(line,-1,-1,pt).x<641.,"line "+key)
		check(ResourceLoader.exists("res://assets/art/"+item[1]+".png"),"painting "+key)
		for opt in options:
			var title=ui.sans_bold.get_string_size(opt[0],-1,-1,18).x
			var costs=[]
			for kind in opt[2]:
				if (kind=="rail" or kind in app.g.D.GOODS) and opt[2][kind]<0:
					costs.append(str(-opt[2][kind])+("车次" if kind=="rail" else app.g.D.GOODS[kind]))
			var cost=ui.SANS.get_string_size("  ".join(costs),-1,-1,15).x
			check(title+cost<=544.,"choice "+key+" "+opt[0])
			found+=1
	print("CARDS ",Cards.CARDS.size()," choices ",found)

func last_interior(action:String):
	app.film.begin(app,action,true)
	if action in ["closure","farewell","home"]:app.film.next()
	app.film.at=1.2
	await frames(8)
	await show_panel(action+"_film")
	await click("skipfilm")
	check(not app.town.street_mode and app.town.buildings.house.visible,"exit "+action)

func run():
	if "--typeset" in OS.get_cmdline_user_args():
		var page=preload("res://ui/hud.gd").new()
		root.add_child(page)
		app={"ui":page,"g":{"D":preload("res://data/catalog.gd")}}
		inspect_typesetting()
		print("TYPESET issues=",bad)
		quit(1 if bad.size() else 0)
		return
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.continue_slot=""
	app.ui.title_fade=4.
	await frames(12)
	await show_panel("menu")
	await click("new")
	if app.film.playing():app.film.finish()
	inspect_typesetting()
	await show_panel("arrival")
	await click("decide:0")
	await show_panel("map")
	check(app.ui.voice_left>0.,"visible reply")
	await click("leave_reply")
	await click("page:tech")
	await click("study:E6")
	await show_panel("science")
	await click("back")
	await click("page:supply")
	await show_panel("supply")
	await click("back")
	await click("page:council")
	await show_panel("council")
	await click("back")
	await click("page:region")
	await frames(6)
	await show_panel("region")
	app.clear_panels()
	app.command("page:history")
	app.command("document:0")
	await show_panel("record")
	app.clear_panels()
	app.open_title()
	await click("street")
	await click("streetcam:detail")
	await show_panel("north")
	await click("streetcam:detail")
	await room("saloon")
	await room("interior")
	await click("streetcam:exit")
	await click("page:chapters")
	await show_panel("chapters")
	await click("tab:1")
	await show_panel("scenes")
	await click("excerpt:invitation")
	for j in 926:
		if app.replay_target=="":break
		await process_frame
	await show_panel("tickets")
	await click("decide:0")
	if app.film.playing():app.film.finish()
	await last_interior("farewell")
	await click("street")
	await click("streetcam:interior")
	await click("streetcam:detail")
	app.street.clean=true
	await show_panel("receipt")
	check(app.town.rooms.signature.visible and app.town.rooms.ink_for.begins_with("林梅"),"signed book")
	app.street.exit(app)
	await episode("closure")
	await last_interior("closure")
	await show_panel("decree")
	await click("event_roster")
	await show_panel("waiting")
	await click("return_event")
	await click("decide:1")
	await show_panel("dayafter")
	app.prefs.font=2
	app.settings_apply()
	await episode("summit")
	await show_panel("summit")
	var regions=app.g.partners()
	var previous=app.g.s.right
	var first=app.ui.seat_sheet.duplicate()
	await click("step_seat:10")
	await click("seat:"+regions[0]+":up")
	await click("step_seat:1")
	await click("seat:"+regions[1]+":down")
	var edited=app.ui.seat_sheet.duplicate()
	var rule=app.ui.proposed_key
	check(edited.local==first.local-9 and edited[regions[0]]==first[regions[0]]+10 and edited[regions[1]]==first[regions[1]]-1,"9 seat transfer")
	await show_panel("compare")
	await click("do:petition:"+rule)
	check(app.g.s.right==previous+edited.local and app.g.s.events.front().begins_with("petition"),"custom round signed")
	await show_panel("petition")
	await click("decide:1")
	await click("page:goals")
	await show_panel("goals")
	await episode("last")
	await show_panel("last")
	await episode("seven")
	await show_panel("seven")
	app.open_title()
	await click("lesson")
	await show_panel("lesson")
	await click("decide:1")
	await show_panel("lesson_board")
	app.stop()
	app.sound.shutdown()
	await create_timer(.56).timeout
	print("EDITION hits=",hits," inputs=",presses," problems=",bad)
	quit(1 if bad.size() else 0)
