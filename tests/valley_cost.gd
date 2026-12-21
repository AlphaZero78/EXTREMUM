extends "res://tests/cinematography.gd"
## Profile isolated layers during the same opening with a local, disposable
## preferences map. Do not persist these diagnostic quality overrides.
func measure(name1:String,duration:=54):
	await hold(16)
	var times=[]
	var render=.0
	var gpu=.0
	var start=Time.get_ticks_usec()
	for i in duration:
		await RenderingServer.frame_post_draw
		var end=Time.get_ticks_usec()
		times.append(.001*(end-start))
		start=end
		render+=RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())
		gpu+=RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
	times.sort()
	var ms=times.reduce(func(acc,x):return acc+x,0.)/duration
	print("FIELD ",name1,"  %.1f fps  %.2f ms avg  %.2f median  %.2f p95 | render %.2f GPU %.2f ms | %d triangles %d calls"%[1000./ms,ms,times[int(duration*.5)],times[floori(.95*(duration-1))],render/duration,gpu/duration,Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])

func run():
	label="lens"
	folder+=label+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.settlement_book.folder="user://test/field14-optics/"+str(Time.get_ticks_usec())+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(app.settlement_book.folder))
	app.settlement_book.scan()
	Engine.max_fps=0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	app.ui.title_fade=2.2
	await photo("title",24)
	await enter()
	if a:
		print("GPU ",RenderingServer.get_video_adapter_name()," scale ",root.scaling_3d_scale," viewport ",root.size," quality ",t.quality," fps cap ",Engine.max_fps)
		await photo("platform",26)
		await tap("next")
		await photo("keeper",21)
		await measure("keeper",37)
		await tap("end_tour")
		await hold(18)
		w.overview(true)
		g.zone(["well","wagon"])
		g.zone(["wood","coal","metal"])
		a.change_speed(1.)
		await measure("morning",76)
		print("HUD ",h.ui_paints," draws, ",h.saved_paints," retained areas")
		await photo("morning")
		await tap("layer:wind")
		await measure("wind",42)
		await photo("wind",3,false)
		print("HUD ",h.ui_paints," draws, ",h.saved_paints," retained areas")
		await tap("layer:wind")
		a.hidden=true
		await measure("map_only",42)
		a.pause_clock()
		app.set_process(false)
		await measure("retained_frame",36)
		t.sun.shadow_enabled=false
		await measure("no_shadows",36)
		t.sun.shadow_enabled=true
		app.set_process(true)
		t.apply_quality(1)
		a.change_speed(1.)
		a.hidden=false
		await measure("standard",44)
		t.apply_quality(2)
		a.pause_clock()
		a.hidden=true
		shot(Vector3(32.,1.36,12.),13.,-.692,.237)
		await photo("lorry")
		shot(Vector3(-15.536,1.437,-38.373),11.61,.454,.246)
		await photo("heat")
		shot(Vector3(14.6,3.22,-52.08),66.59,.926,.071)
		await photo("crown")
		shot(Vector3(26.,2.37,-28.),18.,.32,.286)
		await photo("station_east")
		app.open_title()
		await hold(5)
	print("DIAGNOSTIC ",notes)
	app.ready_to_play=false
	app.sound.shutdown()
	app.speech.exit_voices()
	await hold(5)
	app.queue_free()
	await hold(4)
	quit(0 if notes.is_empty() else 1)
