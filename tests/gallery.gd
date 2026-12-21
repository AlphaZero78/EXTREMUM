extends SceneTree
## Album controls and world composition checks with a real audio graph and renderer.
const Main=preload("res://main.gd")
var app
var pass_count=0
var failures=0
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")
func wait(n:=2):
	for i in n:await RenderingServer.frame_post_draw
func check(yes:bool,desc:String):
	if yes:pass_count+=1
	else:
		failures+=1
		print("FAILED ",desc)
func screenshot(key:String):
	await wait(4)
	root.get_texture().get_image().save_png("res://.work/"+key+".png")
func shot(n:int,lens:Array):
	var eye=Vector3(lens[0],lens[1],lens[2])
	var center=Vector3(lens[3],lens[4],lens[5])
	app.town.cam.position=eye
	app.town.cam.look_at(center)
	app.town.cam.fov=lens[6]
	app.town.snow_pack.position=eye-app.town.cam.global_basis.z*28.
	app.town.people.tick(0.0)
	await screenshot("lens-"+str(n))
func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await wait(8)
	app.command("page:credits")
	app.command("listen:edict")
	await wait()
	var audio=app.sound
	check(audio.current=="edict","select track")
	await screenshot("album")
	app.command("album:pause")
	check(audio.music[audio.deck].stream_paused,"pause")
	app.command("album:pause")
	audio.album_seek(0.65)
	await wait(3)
	var ratio=audio.play_position()
	check(absf(ratio.x/ratio.y-0.65)<0.045,"seek")
	app.command("album:next")
	check(audio.current=="council","skip to next")
	app.command("album:prev")
	check(audio.current=="edict","skip to prior")
	audio.music[audio.deck].stop()
	audio.dj_timer=1.
	await wait(2)
	check(audio.current=="council","autoplay")
	app.command("back")
	app.command("new")
	app.command("decide:0")
	audio.music[audio.deck].stop()
	audio.dj_timer=8.
	await wait(2)
	check(audio.current=="valley2","continue in first summer")
	app.begin_excerpt("seven")
	while app.replay_target!="":app.replay_part()
	check(audio.current=="pole" and audio.queue=="whiteout","winter finale after load")
	for track in audio.ALBUM:
		var path="res://assets/music/"+track+".ogg"
		check(ResourceLoader.exists(path) and load(path).get_length()>10.,"asset "+track)
	if not "--layout" in OS.get_cmdline_user_args():
		app.sound.shutdown()
		await create_timer(0.31).timeout
		print("Sound album ",pass_count," passed, ",failures," failed")
		quit(1 if failures>0 else 0)
		return
	app.command("decide:1")
	app.town.set_train("heat",true,true)
	app.command("step")
	app.refresh(true)
	app.ui.hud_visible=false
	await wait()
	app.set_process(false)
	app.town.people.tick(0.0)
	var lenses=[
		[19.26,3.43,-47.49, -6.62,3.64,-48.16,43.],
		[17.91,3.2,-47.47, -12.6,3.31,-50.96,42.],
		[-20.2,3.16,-48.15, 2.2,3.52,-52.1,42.],
		[9.54,11.75,-49.13, -0.1,10.19,-64.6,33.],
		[-7.2,12.89,-49.8, 1.34,9.95,-63.,34.],
		[1.7,14.53,-35.91, -0.3,10.25,-62.95,33.],
		[32.75,5.75,-48.36, -3.36,3.28,-55.25,37.],
		[24.28,4.5,-51.92, -6.9,3.41,-53.59,40.],
		[34.2,7.05,-60.42, 2.62,3.64,-54.48,39.],
		[36.76,9.27,-64.05, -3.1,4.93,-53.3,31.],
		[20.3,15.76,-69.6, -3.47,3.99,-52.52,38.],
		[-1.4,11.15,-60.5,-15.5,2.7,-49.2,40.],
		[-27.4,7.9,-51.6,-11.7,3.1,-46.8,38.],
		[-9.04,4.95,-45.3,1.7,3.1,-54.8,43.]
	]
	for i in lenses.size():await shot(i,lenses[i])
	app.town.set_train("",false)
	app.town.weather({"snow":0.04,"night":0.18,"grid":false,"station":false,"wind":0.31,"storm":0.16,"heat":1.0},true)
	for i in range(6):await shot(14+i,lenses[i])
	app.sound.shutdown()
	await create_timer(.26).timeout
	print("Sound album ",pass_count," passed, ",failures," failed")
	quit(1 if failures>0 else 0)
