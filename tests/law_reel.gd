extends SceneTree
## Unmodified gameplay cameras and audio busses. This operator issues
## commands at fixed frames and only adds optical fades at scene changes.
const MAIN=preload("res://main.gd")
const TOTAL=1824
const STEP=1./30.
var app
var fade=.0
var veil=ColorRect.new()
var frame=0
var spoken=[]
var bad=[]
var measured={}
var voice
const ORDER=[
	"seat_l04_6","law_l04_0","response_l04_0",
	"near_north_0_a","near_saloon_0_a","water_stamp"
]

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func receipt(tag:String):
	spoken.append(tag)
	print("VOICE ",frame," ",tag," ",app.speech.span," ",app.speech.active.role)

func hover(cmd:String):
	app.ui.hover=cmd
	app.ui.mouse=Vector2(-1,-1)
	if cmd!="":app.sound.effect("hover")

func action(cmd:String):
	app.ui.held=""
	app.command(cmd)
	hover("")

func street(cmd:String,clean:bool):
	app.street.route(app,cmd)
	app.street.mask=.0
	app.street.clean=clean
	app.street.manual=true
	hover("")

func glide(a:int,b:int,start:float,end:float):
	if frame<a or frame>=b:return
	var z=lerpf(start,end,smoothstep(a,b,frame))
	app.street.zoom=z
	app.street.target_zoom=z

func inspect_frame():
	var track=app.speech
	if track.deck!="close" or not is_instance_valid(track.speaker):return
	var id=track.entry
	var person=track.speaker
	if id not in measured:measured[id]=[.0,.0,.0,.0,.0]
	var row=measured[id]
	row[0]=maxf(row[0],person.last_amount.z)
	row[1]=maxf(row[1],person.features.labial.z)
	row[2]=maxf(row[2],person.features.labial.x)
	row[3]=maxf(row[3],absf(person.line_time-track.position))
	row[4]=maxf(row[4],person.features.blink)

func direct():
	match frame:
		16:hover("hear:seat:6")
		27:action("hear:seat:6")
		165:hover("do:law:L04:0")
		178:app.ui.held="do:law:L04:0"
		183:action("do:law:L04:0")
		237:hover("minutes")
		248:app.ui.held="minutes"
		252:action("minutes")
		275:
			var sheet=app.ui.council_record()
			if app.ui.tab!=2 or sheet.is_empty() or sheet.yes!=app.g.s.hearings.back()[4]:
				bad.append("Sealed vote")
			else:print("MINUTES ",sheet.name," ",sheet.yes," / 9 ",sheet.notice)
		351:action("back")
		582:
			if app.g.law("L04")!=0:bad.append("Vote")
			app.open_title()
			app.street.enter(app,"north")
			app.street.clean=true
			app.street.mask=.0
		640:street("near_0",false)
		815:
			street("saloon",true)
			app.town.rooms.cast.elapsed=9.31
		887:street("near_0",false)
		1122:
			street("seventh",true)
			street("study_1",true)
			app.town.rooms.below.actors.elapsed=3.48
		1200:street("study_0",true)
		1263:street("study_2",true)
		1346:
			street("study_1",true)
			street("question2",false)
			app.town.rooms.below.actors.elapsed=.18
		1563:
			street("north",true)
			street("alternative",true)
			app.town.set_train("passenger",true,false)
		1686:
			app.street.exit(app)
			app.ui.title_fade=2.
			app.continue_slot=""
			hover("")
	if frame>=582:
		glide(582,640,1.08,.974)
		glide(640,815,.968,.801)
		glide(815,887,1.043,.938)
		glide(887,1122,.997,.792)
		glide(1122,1200,.93,.798)
		glide(1200,1263,1.,.934)
		glide(1263,1346,.998,.885)
		glide(1346,1563,.967,.771)
		glide(1563,1686,.894,1.099)
	var light=smoothstep(0,18,frame)*smoothstep(0,37,TOTAL-frame)
	for cut in [582,815,887,1122,1200,1263,1346,1563,1686]:
		var t=absi(frame-cut)
		var width=13 if cut in [582,1122,1686] else 6
		if t<width:light*=smoothstep(.0,float(width),float(t))
	veil.color=Color(.008,.009,.012,1.-light)
	app._process(STEP)
	app.ui.queue_redraw()
	inspect_frame()

func run():
	app=MAIN.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	root.add_child(app)
	app.set_process(false)
	app.continue_slot=""
	app.start_game(false)
	app.do_it("choose","",0)
	app.speech.cancel()
	app.ui.status_left=.0
	app.command("page:council")
	app.command("law:L04")
	app.speech.speaking.connect(receipt)
	var curtain=CanvasLayer.new()
	curtain.layer=10
	root.add_child(curtain)
	veil.size=Vector2(4096,2304)
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	curtain.add_child(veil)
	for j in TOTAL:
		frame=j
		direct()
		await RenderingServer.frame_post_draw
	for key in measured:
		var data=measured[key]
		print("MOTION ",key,"  jaw / round / press / skew / blink   ",data)
		if data[0]<.41 or data[1]<.29 or data[2]<.23 or data[3]>.051:bad.append(key)
	if spoken!=ORDER:bad.append("sequence")
	print("LIVE ",root.size," ",TOTAL," frames, status ",bad)
	app.speech.cancel()
	app.sound.shutdown()
	await create_timer(.21).timeout
	quit(0 if bad.is_empty() else 1)
