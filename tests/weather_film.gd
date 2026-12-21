extends "res://tests/first_morning.gd"
## A continuous view of the weather layer controls, followed by the
## three-day practice profile. Simulation inputs stay inside this process.

var paired:=0

func tick():
	await super.tick()
	if app.lens.preview.is_empty() or app.speech.active.is_empty():return
	var strip=app.ui.survey.timeline_bounds(app.ui)
	var voice=app.ui.survey.broadcast_bounds(app.ui)
	if strip.intersects(voice.grow(8.)) and bad.is_empty():bad.append("forecast covered by the radio")
	for box in app.ui.hit_boxes:
		if box[1]=="hear:stop" and not box[3]:
			paired+=1
			if not voice.encloses(box[0]) and bad.is_empty():bad.append("radio outside the reserved area")

func look_at_point(p:Vector3,time:float):
	var start=pointer.at
	for j in roundi(time*30.):
		var f=smoothstep(.0,roundi(time*30.),j+1.)
		pointer.opacity=1.
		pointer.age=.61
		pointer.at=start.lerp(app.town.cam.unproject_position(p),f)
		app.ui.mouse=pointer.at
		app.ui.hover=""
		await tick()
	await see(1.19)

func bell():
	await go("speed:16",.0)
	for i in 88:
		if not app.running or not bad.is_empty():break
		await tick()
	await see(.91)

func survey():
	await see(.97)
	await go("layer:wind",2.37)
	await look_at_point(Vector3(51.,0.,5.),1.41)
	await look_at_point(Vector3(-12.,2.,8.),1.31)
	var yaw=app.town.goal_yaw
	for j in 118:
		app.town.goal_yaw=yaw+1.57*smoothstep(.0,118.,j+1.)
		pointer.opacity=.0
		app.ui.mouse=Vector2(-40.,-40.)
		await tick()
	await see(.84)
	await go("layer:temp",1.86)
	await look_at_point(Vector3(48.2,.0,13.5),1.12)
	await look_at_point(Vector3(-37.,3.,14.),1.14)
	await go("chart:1",1.62)
	await go("chart:4",1.49)
	await go("chart:-1",.76)
	await go("layer:heat",1.53)
	await go("inspect:west",2.25)
	await go("inspect:pipe",2.55)
	for j in 14:
		veil.color=Color(.008,.011,.013,smoothstep(.0,13.,j))
		await tick()
	if not bad.is_empty():return
	app.start_game(true)
	app.command("decide:1")
	pointer.at=Vector2(1043.,318.)
	for j in 25:
		veil.color=Color(.008,.011,.013,1.-smoothstep(2.,24.,j))
		await tick()
	await see(2.27)
	await go("page:forecast",1.88)
	await go("chart:3:heat",2.54)
	if app.lens.preview.get("hot",{}).get("gap",-1)!=4 or app.ui.estimate.hot.gap!=0:bad.append("preview")
	await go("layer:wind",1.46)
	await go("chart:1",1.4)
	await go("layer:temp",1.32)
	await go("chart:3",1.72)
	await go("layer:heat",1.04)
	await go("page:lesson",1.43)
	if app.clock_minutes()!=0 or not app.lens.preview.is_empty():bad.append("preview time")
	await go("layer:heat",.52)
	await go("page:lesson",.83)
	await bell()
	await go("do:circuit:M",1.17)
	await go("do:circuit:L",1.49)
	await bell()
	await go("do:circuit:L",1.17)
	await go("do:circuit:P",1.56)
	await bell()
	await go("layer:heat",3.61)
	var cold=app.ui.estimate.hot
	print("COLD ",cold," ",app.g.s.stock)
	if cold.gap!=4 or app.g.s.turn!=3:bad.append("cold front")
	await go("page:lesson",1.76)
	await go("do:order:bypass",2.32)
	await go("do:circuit:M",1.54)
	await go("back",3.11)
	var service=app.ui.estimate.hot
	print("WARM ",service)
	if service.gap!=0 or service.received!=12 or app.ui.layer!="heat":bad.append("bypass")

func run():
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	root.add_child(app)
	app.set_process(false)
	app.start_game(false)
	app.command("decide:0")
	app.speech.reset()
	app.stop()
	app.ui.title_fade=2.
	var overlay=CanvasLayer.new()
	overlay.layer=10
	root.add_child(overlay)
	pointer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pointer.size=Vector2(4096.,2304.)
	overlay.add_child(pointer)
	veil.size=pointer.size
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.add_child(veil)
	for i in 23:
		veil.color=Color(.009,.01,.014,1.-smoothstep(.0,22.,i))
		await tick()
	await survey()
	for j in 30:
		veil.color=Color(.009,.01,.014,smoothstep(.0,29.,j))
		await tick()
	print("FORECAST WITH CAPTIONS ",paired," frames")
	print("LIVE ",root.size," ",frame," frames, status ",bad)
	app.stop()
	app.ready_to_play=false
	app.speech.exit_voices()
	app.sound.shutdown()
	await create_timer(.28).timeout
	quit(0 if bad.is_empty() else 1)
