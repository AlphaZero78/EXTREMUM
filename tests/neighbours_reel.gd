extends SceneTree
## 30 Hz game capture, timed to the last 12 bars of 谷底积寒.
## The two captions quote the working in-game encounters. No photo planes
## or composited actors are used. All motion comes from the production rig.
const Main=preload("res://main.gd")
const CUES=[.0,4.34,10.14,12.86,21.64,26.34,31.27,36.49,41.05,43.55,45.35,51.91,56.74,62.83]
const ENDFRAME=1885
const PUSH=[[1.112,.904],[1.04,.918],[1.09,.967],[1.1,.943],[1.12,1.012],
	[1.019,.947],[1.104,1.002],[1.084,.99],[1.09,.981],[1.07,.961],[1.061,.969],[.904,1.153],[1.,1.]]
var app
var stage=-1
var ceiling:CanvasLayer
var overlay:Control
var fade=1.
var caption=""
var credit=""
var ink=.0
var failed=false

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func letter(x:float,y:float,text:String,pt:int,face:Font,tone:Color):
	var w=face.get_string_size(text,-1,-1,pt).x
	var start=Vector2(roundf(x-w*.5),roundf(y))
	overlay.draw_string(face,start+Vector2(1.,2.),text,HORIZONTAL_ALIGNMENT_LEFT,-1.,pt,Color(.01,.014,.019,.93*ink))
	tone.a*=ink
	overlay.draw_string(face,start,text,HORIZONTAL_ALIGNMENT_LEFT,-1.,pt,tone)

func draw_titles():
	var dims=app.ui.size
	if caption!="" and ink>.0001:
		var width=dims.x
		var floor_y=dims.y
		overlay.draw_texture_rect(app.ui.bottom_shade,Rect2(0.,floor_y-304.,width,304.),false,Color(1.,1.,1.,ink))
		overlay.draw_texture_rect(app.ui.bottom_shade,Rect2(0.,floor_y-215.,width,231.),false,Color(1.,1.,1.,ink*.75))
		var x=width*.5
		var y=floor_y-124.
		var accent=Color("e6c38c")
		var edge=Color(.85,.68,.423,ink*.8)
		var span=app.ui.SANS.get_string_size(credit,-1,-1,18).x*.5+23.
		for s in [-1.,1.]:
			overlay.draw_line(Vector2(x+s*span,y-6),Vector2(x+s*(span+77.),y-6),edge,1.1,true)
			overlay.draw_circle(Vector2(x+s*span,y-6),2.6,edge)
		letter(x,y,credit,18,app.ui.SANS,accent)
		letter(x,y+51,"“"+caption+"”",27,app.ui.serif_bold,Color("fff1d7"))
	if fade>.001:overlay.draw_rect(Rect2(Vector2.ZERO,dims),Color(.012,.018,.026,fade))

func turn(command:String):
	app.street.route(app,command)
	app.street.mask=.0
	app.street.clean=true

func speech(id:String,actor:int,location:String):
	turn(id)
	turn("near_"+str(actor))
	if app.street.nearby.selected!=actor:
		push_error("No one at "+id)
		failed=true
		return
	credit=location+"　 /　"+app.street.nearby.LINES[id][actor][0]
	caption=app.street.nearby.quote

func set_up(index:int):
	caption=""
	credit=""
	match index:
		0:
			app.street.enter(app,"north")
			app.street.clean=true
			app.street.mask=0.
		1:speech("north",0,"回风北站")
		2:turn("detail")
		3:
			speech("school",0,"山谷学校")
			app.street.ring_school(app)
		4:
			turn("boiler")
			turn("near_0")
			app.street.nearby.age=6.37
		5:
			turn("saloon")
			turn("detail")
			if app.town.rooms.cast:app.town.rooms.cast.elapsed=2.1
		6:
			turn("detail")
			if app.town.rooms.cast:app.town.rooms.cast.elapsed=8.79
		7:
			turn("seventh")
			turn("study_1")
			app.town.rooms.below.actors.elapsed=.13
		8:
			turn("study_0")
			app.town.rooms.below.actors.elapsed=2.67
		9:
			turn("study_3")
			app.town.rooms.below.actors.elapsed=4.91
		10:
			turn("study_2")
			app.town.rooms.below.actors.elapsed=6.71
		11:
			turn("alternative")
		12:
			app.street.exit(app)
			app.continue_slot=""
			app.ui.hover=""
			app.ui.title_fade=3.
	print("PORTRAIT ",index," ",CUES[index])

func take(frame:int):
	var t=frame/30.
	if stage+1<CUES.size()-1 and t>=CUES[stage+1]:
		stage+=1
		set_up(stage)
	var local=t-CUES[stage]
	var left=CUES[stage+1]-t
	var u=smoothstep(CUES[stage],CUES[stage+1],t)
	if stage<12:
		var scale=lerpf(PUSH[stage][0],PUSH[stage][1],u)
		app.street.zoom=scale
		app.street.target_zoom=scale
	else:app.ui.audio_title="谷底积寒"
	var intro=.973 if stage==0 else (.094 if stage in [8,9,10] else .206)
	var outro=1.618 if stage==12 else (.094 if stage in [7,8,9] else .221)
	fade=1.-minf(smoothstep(0.,intro,local),smoothstep(0.,outro,left))
	ink=smoothstep(.18,.5,local)*smoothstep(.23,.57,left)
	app._process(1./30.)
	if stage==12:app.ui.audio_title="谷底积寒"
	app.ui.queue_redraw()
	overlay.queue_redraw()

func run():
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	app.prefs.music=0
	root.add_child(app)
	app.set_process(false)
	app.continue_slot=""
	ceiling=CanvasLayer.new()
	ceiling.layer=10
	root.add_child(ceiling)
	overlay=Control.new()
	overlay.size=Vector2(4096.,2304.)
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.draw.connect(draw_titles)
	ceiling.add_child(overlay)
	for i in ENDFRAME+1:
		take(i)
		await RenderingServer.frame_post_draw
	app.sound.shutdown()
	print("PEOPLE REEL END ",("FAIL" if failed else "PASS")," ",root.size)
	await create_timer(.27).timeout
	quit(1 if failed else 0)
