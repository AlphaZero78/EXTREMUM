extends "res://tests/first_morning.gd"
## Two real save contexts. Show the opening weeks and then enter the
## council chapter using the chapter browser. Simply advance the game clock.
func advance_to(when:int,pace:int):
	if not bad.is_empty():return
	await go("speed:"+str(pace),.17,11)
	for i in 570:
		if not app.is_moving() or app.clock_minutes()>=when:break
		await tick()
	if app.is_moving():await go("toggle",.63,6)
	if app.clock_minutes()<when:
		bad.append("Stopped at "+str(app.clock_minutes())+" before "+str(when))

func dissolve(dark:bool,n:=19):
	for j in n:
		var t=smoothstep(.0,n-1.,j)
		veil.color=Color(.009,.01,.014,t if dark else 1.-t)
		await tick()

func opening():
	await see(1.08)
	await go("new",6.12,15)
	await go("decide:0",1.15,14)
	await go("toggle",.57)
	await go("plan:fold",1.38)
	await go("plan:open:water:0",2.86)
	await go("plan:go:0",2.25)
	await go("do:transfer:coal,pump",1.37)
	await advance_to(166,1)
	if not bad.is_empty():return
	await go("back",.64)
	await go("objective",1.61)
	await go("do:repair:generator",.98)
	await advance_to(1800,4)
	await go("do:circuit:M",.81)
	await go("do:circuit:L",1.21)
	await go("back",.48)
	await go("page:crew",1.67)
	await go("crew_site:north",1.53)
	await advance_to(3675,8)
	if not bad.is_empty():return
	await go("stock:coal",4.08,17)
	await go("back",.48)
	await advance_to(4470,4)
	await see(1.38)
	if not app.g.flag("first_delivery"):bad.append("No coal arrived.")
	await go("back",.5)
	await go("page:tech",1.2)
	await go("study:D2",1.29)
	await go("do:course:D2",2.44)
	await go("study:D1",2.47)
	await go("back",.62)
	await advance_to(6640,8)
	await go("stock:food",3.98)
	await go("tab:7",3.81)
	await go("tab:6",2.21)
	await go("do:dispatch:parts_share:70",1.91)
	await go("tab:8",2.5)
	await go("back",.36)
	if not bad.is_empty():return
	await advance_to(8640,8)
	await see(3.38)
	await go("decide:1",.92)
	await advance_to(20340,16)
	if not bad.is_empty():return
	await go("stock:food",.76)
	await go("account:period:4",3.25)
	await go("crew_site:farm",3.08)
	await go("back",.44)
	await go("page:crew",.93)
	await go("tab:1",2.56,16)
	await go("back",.48)
	await go("page:build",.91)
	await go("building:pit",3.92)
	await go("building:farm",3.22)
	await go("back",.48)
	await go("page:goals",1.93)
	await go("plan:tab:1",2.7)
	await go("plan:tab:2",2.95)
	if not bad.is_empty():return
	await dissolve(true)
	app.open_title()
	app.ui.title_fade=3.
	app.ui.page_to("chapters")
	await tick()
	await dissolve(false)
	await go("excerpt:summit",.4,17)
	for i in 700:
		if app.replay_target=="":break
		app.replay_part()
		if i%5==0:await tick()
	await see(2.59)
	await go("sub:0",.82)
	await go("do:petition:equal",4.81)
	await go("decide:1",.96)
	await go("register",2.65)
	await go("tab:3",2.61)
	await go("do:review_cases:correction:5",1.86)
	await go("tab:4",2.42)
	await go("back",.6)
	if not bad.is_empty():return
	await go("page:tech",2.73)
	await go("back",1.07)
	await go("layer:tags",3.44)
	await go("layer:tags",1.17)
	await go("speed:1",.77)
	await pan()
	await see(1.58)
