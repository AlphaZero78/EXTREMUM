extends SceneTree
## Production camera reel. No image cutouts, transformations or composited actors.
## The score starts just before bar 36 of 北站亮灯. Frames are locked to 30 Hz.
const Main=preload("res://main.gd")
const CUES=[0.,4.16,7.49,10.78,14.04,17.32,20.65,24.05,27.51,31.04,34.64,38.52,42.9,47.11,51.47,56.,60.75,65.81,73.4]
const RATE=30
var app
var world
var screen
var last=-1
var position_a
var position_b
var frame_at=0
var reel=0

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func place(start:Array,stop:Array):
	position_a=start
	position_b=stop

func angle(id:String,build:bool,pan:float,push:float,scale:=1.):
	var rig=app.street
	rig.architecture=build
	rig.index=rig.IDS.find(id)
	var info=rig.lens(world)
	var fwd=(info[1]-info[0]).normalized()
	var right=fwd.cross(Vector3.UP)
	place([info[0]-right*pan*.5,info[1]-right*pan*.12,info[2]*scale],
		[info[0]+right*pan*.5+fwd*push,info[1]+right*pan*.12,info[2]*scale*.991])

func seat_angle(closeup:bool):
	var rig=app.street
	world.rooms.select(world,"saloon")
	rig.detail=closeup
	if world.rooms.cast:world.rooms.cast.elapsed=.0
	angle("saloon",not closeup,.014 if closeup else .09,.053 if closeup else .65,1.112 if closeup else 1.03)
	rig.detail=false

func light(mode:int):
	app.street.sky(app,mode)
	world.weather(world.current_weather,true)

func setup(shot:int):
	print("CHAMBER ",shot," ",frame_at)
	world.rooms.select(world,"")
	app.street.detail=false
	match shot:
		0:
			light(0)
			place([Vector3(71.48,61.34,133.26),Vector3(-20.7,5,-10.3),39.],[Vector3(54.61,60.11,122.2),Vector3(-12.26,6.2,-15.6),37.])
		1:
			angle("signal",false,1.8,1.26,1.09)
			app.sound.effect("bell")
		2:
			angle("north",true,.32,2.06,.98)
		3:
			app.street.detail=true
			angle("north",false,.095,.119,1.19)
		4:
			light(3)
			angle("train",false,-.89,.27,1.127)
			app.sound.effect("whistle")
		5:
			light(1)
			seat_angle(false)
		6:
			seat_angle(true)
		7:
			app.street.detail=true
			angle("pump",false,-.28,.11,1.043)
		8:
			angle("school",true,1.88,1.5,1.108)
		9:
			angle("mill",false,.16,.23,1.084)
		10:
			light(2)
			app.street.detail=true
			angle("boiler",false,-.074,.048,1.147)
		11:
			world.set_train("heat",true,false)
			world.train_time=3.653
			place([Vector3(15.46,10.48,-60.53),Vector3(-21.73,3.98,-53.65),36.],[Vector3(10.94,10.63,-60.5),Vector3(-6.54,3.981,-52.65),41.])
		12:
			angle("train",true,-1.39,.51,1.11)
			app.sound.effect("steam")
		13:
			light(0)
			angle("house",true,.76,.63,1.082)
		14:
			world.rooms.select(world,"interior")
			angle("interior",true,.135,.32,1.021)
		15:
			world.set_train("passenger",true,true)
			world.rooms.select(world,"saloon")
			if world.rooms.cast:world.rooms.cast.elapsed=.0
			angle("saloon",false,-.071,.032,1.184)
		16:
			place([Vector3(8.762,11.559,-49.046),Vector3(-.31,10.032,-63.788),35.],[Vector3(5.294,11.33,-48.681),Vector3(-.43,10.23,-63.64),31.5])
		17:
			app.street.exit(app)
			app.continue_slot=""
			app.ui.title_fade=2.0
			app.ui.audio_title="北站亮灯"
			app.ui.hover=""
			world.elapsed=.34

func tick(i:int):
	frame_at=i
	var t=float(i)/RATE
	var delta=1./RATE
	while reel<CUES.size()-2 and t>=CUES[reel+1]: reel+=1
	var t0=CUES[reel]
	var t1=CUES[reel+1]
	if reel!=last:
		setup(reel)
		last=reel
	var u=(t-t0)/(t1-t0)
	var f=clampf(lerpf(u,smoothstep(0.,1.,u),.41),0.,1.)
	if reel<17:
		var p=position_a[0].lerp(position_b[0],f)
		var q=position_a[1].lerp(position_b[1],f)
		world.cam.position=p
		world.cam.look_at(q,Vector3.UP)
		world.cam.fov=lerpf(position_a[2],position_b[2],f)
		world.snow_pack.position=p-world.cam.global_basis.z*29.
		world.close_focus(reel!=0)
		world.street_lighting(str(reel),q,q.distance_to(p),world.cam.fov)
	world.advance(delta,delta)
	app.sound.cycle(delta,world,true,false,false)
	app.ui.queue_redraw()
	var cross=0.29 if reel>=12 else 0.145
	var a=1.-smoothstep(.0,1.2 if reel==0 else cross,t-t0)
	var b=1.-smoothstep(.0,1.53 if reel==17 else cross,t1-t)
	screen.color=Color(0.018,0.026,0.035,maxf(a,b))

func run():
	app=Main.new()
	app.set_meta("automated",true)
	app.prefs.music=0
	root.add_child(app)
	app.set_process(false)
	world=app.town
	app.street.enter(app,"north")
	app.street.clean=true
	app.street.mask=0.
	var cover=CanvasLayer.new()
	cover.layer=10
	root.add_child(cover)
	screen=ColorRect.new()
	screen.size=Vector2(4096,2304)
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	cover.add_child(screen)
	var proof="--draft" in OS.get_cmdline_user_args()
	var done=-1
	for i in range(2203):
		tick(i)
		if proof:
			if float(i)/RATE>(CUES[reel]+CUES[reel+1])*.5 and reel!=done:
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://.work/survey-"+str(reel)+".png")
				done=reel
			elif i%30==0:await process_frame
		else:await RenderingServer.frame_post_draw
	app.sound.shutdown()
	await create_timer(.41).timeout
	print("STREET REEL COMPLETE ",root.size)
	quit()
