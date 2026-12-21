extends "res://tests/release.gd"
## A continuous obstructed commute from the west pit, with a fresh camera
## selected beside the boiler room. Only sample the actual game's cameras.
func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.set_process(false)
	app.start_game(false)
	app.command("decide:0")
	app.stop()
	app.command("do:transfer:coal,pump")
	var group=app.g.crew_at("pump").back()
	var duration=group.eta-app.g.time_now()
	var l=app.g.lanes
	for address in app.g.BASES.values():check(not l.walk(l.door("grid"),l.door(address)).is_empty(),"missing street "+address)
	for i in app.g.lanes.V.SITES.size():check(not l.walk(l.door("grid"),l.door("site_"+str(i))).is_empty(),"missing street "+str(i))
	var road=app.g.roads_preview(l.key(l.door("grid"),l.door("pump")))
	print("WALK ",duration," min, ",group.trip.length," m. ROAD ",road.get("metres",-1)," m ",road.get("was",-1)," -> ",road.get("will",-1)," work ",road.get("minutes",-1)," min")
	var camera=app.town.cam
	var town=app.town
	var guard=town.tracking_guard
	var snapshots=[.0,7.,10.,14.,19.,20.,25.,31.,36.,37.,42.,float(duration)]
	var written=0
	var difficult=0
	var tested=0
	var min_height=999.
	var visible=0
	var last_delta=.0
	var before=Vector3.ZERO
	var max_turn=.0
	var prior=0.
	var time_used=0
	for i in range(duration*6+1):
		var t=i/6.
		if i%6==0 and i>0:
			app.g.spend_minutes(1)
			app.refresh()
		app.accumulator=fposmod(t,1.)
		if i in [0,108]:
			app.command("follow:"+str(group.uid))
			app.dial_light()
			town.move_camera(.1,true)
		var start=Time.get_ticks_usec()
		app.dial_light()
		for step in 5:town.move_camera(1./16.)
		time_used+=Time.get_ticks_usec()-start
		var pose=town.people.duty.evaluate(town.people.duty.people[town.people.duty.leaders[group.uid]])
		var pos=pose[0]
		var focus=Vector3(pos.x,town.people.routes.floor_at(pos.x,pos.y)+1.,pos.y)
		var wall=guard.obstacle(focus,camera.position)
		var high=guard.obstacle(focus+Vector3.UP*.54,camera.position)
		var aim=(camera.position-focus).normalized()
		var turn=0. if before.is_zero_approx() or i==108 else rad_to_deg(aim.angle_to(before))
		before=aim
		if turn>max_turn:max_turn=turn;prior=t
		if turn>39.:print("TURN ",t," deg ",turn," bias ",guard.bias," goal ",guard.goal)
		if wall=="" and high=="":visible+=1
		else:
			difficult+=1
			if difficult<12:print("OCCLUDED t=",t," at=",pos," camera=",camera.position," hit=",wall," / ",high)
		min_height=minf(min_height,camera.position.y-focus.y)
		tested+=1
		app.ui.queue_redraw()
		await frames(1)
		if snapshots.has(t):
			written+=1
			await frames(2)
			var key="res://evidence/v10_route_%02d.png"%int(t)
			root.get_texture().get_image().save_png(key)
			print("MILE ",t," pos ",pos," lens ",camera.position," terrain ",camera.position.y-focus.y)
	print("SIGHT ",visible,"/",tested," torso and eyes; frames ",written," angle peak ",snappedf(max_turn,.01)," at ",prior,"; views without a clear angle ",guard.failed,"; probes ",guard.count," ms/resolve ",snappedf(.001*time_used/guard.count,.01)," cached ",guard.colliders.size())
	app.ready_to_play=false
	app.speech.exit_voices()
	app.sound.shutdown()
	await frames(9)
	app.queue_free()
	await frames(3)
	print("CONNECTIONS ",l.V.SITES.size()," errors ",bad)
	quit(1 if difficult>0 or not bad.is_empty() else 0)
