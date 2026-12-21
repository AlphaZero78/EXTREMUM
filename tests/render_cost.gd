extends "res://tests/release.gd"
## One variable per sample in the same scene. In-memory changes are only
## applied to this independent SceneTree. No preference file is read or saved.
var timer=false
func cost(label:String):
	await frames(12)
	var samples=[]
	var cpu=.0
	var gpu=.0
	var since=Time.get_ticks_usec()
	for i in 56:
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		samples.append((now-since)*.001)
		since=now
		if timer:
			cpu+=RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())
			gpu+=RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
	var avg=samples.reduce(func(a,b):return a+b,0.)/samples.size()
	samples.sort()
	print("%s: %.1f fps, %.2f ms (median %.2f p95 %.2f) draw CPU %.2f GPU %.2f, tris %d calls %d"%[label,1000./avg,avg,samples[28],samples[53],cpu/56.,gpu/56.,Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await frames(5)
	timer=RenderingServer.has_method("viewport_set_measure_render_time") and RenderingServer.has_method("viewport_get_measured_render_time_cpu") and RenderingServer.has_method("viewport_get_measured_render_time_gpu")
	if timer:RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	app.command("street")
	await frames(28)
	var scene=app.town
	await cost("Station live")
	app.set_process(false)
	scene.people.set_process(false)
	await cost("Station static")
	if scene.focused_light:scene.focused_light.shadow_enabled=false
	await cost("Station sun only")
	scene.sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	await cost("Station 2 splits")
	root.msaa_3d=Viewport.MSAA_DISABLED
	await cost("Station FXAA")
	scene.apply_quality(2)
	app.set_process(true)
	scene.people.set_process(true)
	app.command("streetcam:saloon")
	app.command("streetcam:alternative")
	await frames(28)
	await cost("Coach live")
	app.set_process(false)
	scene.people.set_process(false)
	await cost("Coach static")
	if scene.focused_light:scene.focused_light.shadow_enabled=false
	for l in scene.rooms.lamps:l.shadow_enabled=false
	await cost("Coach sun only")
	scene.sun.shadow_enabled=false
	await cost("Coach ambient")
	scene.apply_quality(2)
	app.set_process(true)
	scene.people.set_process(true)
	app.command("streetcam:exit")
	app.command("new")
	app.command("decide:0")
	app.ui.voice_left=0.
	scene.overview(true)
	await frames(33)
	await cost("Summer live")
	app.set_process(false)
	scene.people.set_process(false)
	app.ui.hide()
	await cost("Summer static")
	scene.sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	await cost("Summer two splits")
	scene.sun.shadow_enabled=false
	await cost("Summer no shadows")
	scene.sun.shadow_enabled=true
	root.msaa_3d=Viewport.MSAA_DISABLED
	await cost("Summer FXAA")
	scene.env.ssao_enabled=false
	await cost("Summer FXAA without AO")
	root.scaling_3d_scale=.8
	await cost("Summer FXAA 80%")
	scene.apply_quality(2)
	app.ui.show()
	app.set_process(true)
	scene.people.set_process(true)
	await cost("Summer live control")
	app.sound.shutdown()
	await create_timer(.35).timeout
	quit()
