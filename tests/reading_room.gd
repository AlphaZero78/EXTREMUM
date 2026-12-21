extends "res://tests/regional_walk.gd"
## Typesetting only. Render alternative texts in an isolated view of a saved
## town, never counted as a playthrough. Each control is measured by Skin.
var examples=0
var max_bottom=.0

func clear_scene():
	g.s.messages.clear()
	g.changes.clear()
	a.silence(true)
	a.toast_time=0.

func inspect_message(code:String):
	if g.s.messages.is_empty():
		notes.append("no letter "+code)
		return
	h.queue_redraw()
	await hold(2)
	var choices=0
	for row in h.hit_boxes:
		if row[1].begins_with("reply:") and not row[3]:choices+=1
		if row[0].end.y>h.h or row[0].position.y<0:notes.append("outside "+code)
		max_bottom=maxf(max_bottom,row[0].end.y)
	if choices<1:notes.append("no answer "+code)
	examples+=1
	clear_scene()

func proof():
	await restore("governing","milestone")
	if notes.size():return
	app.prefs.still=true
	app.prefs.calls=false
	clear_scene()
	a.close_field()
	await hold(3)
	for k in R.A.SITES:
		var note={"id":k,"serial":examples+100,"purpose":"find","supply":{"water":182,"food":91,"parts":2}}
		g.field_call(note)
		await inspect_message(k)
		for choice in 2:
			g.c.visits[k]=[g.s.time,1,choice]
			g.c.returns=[[g.s.time,k,note.serial,{},0,g.s.time,{},choice]]
			note.purpose="visit"
			note.serial+=1
			g.field_call(note)
			await inspect_message(k+"/"+str(choice))
	for year in g.MS.YEARS:
		g.local_news(year)
		await inspect_message("year "+str(year))
	for city in R.A.POST:
		g.incident(city,g.c.towns[city])
		await inspect_message("notice "+city)
	clear_scene()
	a.open_desk("debate")
	for locale in [1,2]:
		app.prefs.captions=locale
		for law in R.D.LAWS:
			a.law_view=law
			for j in 9:
				a.delegate=j
				h.queue_redraw()
				await hold(1)
				examples+=1
	app.prefs.captions=1
	a.open_desk("vote")
	a.law_view="L01"
	for i in [1,7,2]:
		var method={1:"show",7:"promise",2:"grant"}[i]
		var why=g.address_seat("L01",1,i,method)
		if why:notes.append("motion "+why)
		a.open_desk("debate")
		a.delegate=i
		h.queue_redraw()
		await hold(4)
		if i==7:await photo("promise",4,false)
	a.open_desk("warmth")
	await photo("district",4,false)
	a.close_field()
	a.sheet_to("guide")
	for j in 11:
		h.page_row=j;h.queue_redraw()
		await hold(2)
		examples+=1
	await restore("governing","auto")
	app.prefs.still=true
	a.sheet_to("staff")
	for j in ceili(h.staff_items().size()/5.):
		h.page_row=j;h.queue_redraw();await hold(2)
		examples+=1
	for k in g.s.buildings:
		a.select_site(k)
		h.queue_redraw()
		await hold(2)
		examples+=1
	for key in R.ASSETS:
		a.dispatch("goods:"+key)
		h.queue_redraw()
		await hold(2)
		examples+=1
	a.open_desk("hiring")
	await photo("hiring",5,false)

func run():
	folder="res://.work/field16/letters/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.settlement_book.folder="user://test/reading_room/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	app.ui.title_fade=3.
	await hold(10)
	await proof()
	print("TEXT ",crops)
	print("READING ROOM ",root.size," ",examples," drawn. Maximum control y ",max_bottom," of ",h.h," errors ",notes)
	app.open_title()
	await hold(9)
	app.ready_to_play=false
	app.sound.shutdown()
	app.speech.exit_voices()
	await hold(10)
	app.queue_free()
	await hold(4)
	quit(0 if notes.is_empty() and crops.is_empty() else 1)
