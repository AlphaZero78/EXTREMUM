extends RefCounted
## A draft is independent from the live preferences until Apply. A screen
## change is not written to disk until the player accepts the preview.
const DEFAULTS={
	"full":false,"borderless":false,"resolution":Vector2i(1440,810),
	"full_height":0,"framerate":0,"sync":true,"antialias":0,
	"quality":2,"font":1,"adaptive":true,
}
const MODES=["窗口","无边框窗口","全屏"]
const FPS=[30,60,90,120,144,165,240,0]
const HEIGHTS=[540,600,720,810,900,1080,1200,1440,1600,1800,2160,2400,2880,3240,4320]
const SIZES=[
	Vector2i(960,540),Vector2i(1024,576),Vector2i(1024,640),Vector2i(1152,648),
	Vector2i(1280,720),Vector2i(1280,800),Vector2i(1280,960),Vector2i(1366,768),
	Vector2i(1440,810),Vector2i(1440,900),Vector2i(1536,864),Vector2i(1600,900),
	Vector2i(1680,1050),Vector2i(1728,972),Vector2i(1920,810),Vector2i(1920,1080),
	Vector2i(1920,1200),Vector2i(2048,1152),Vector2i(2160,1440),Vector2i(2304,1296),
	Vector2i(2560,1080),Vector2i(2560,1440),Vector2i(2560,1600),Vector2i(2880,1620),
	Vector2i(2880,1800),Vector2i(3200,1800),Vector2i(3440,1440),Vector2i(3840,1600),
	Vector2i(3840,2160),Vector2i(5120,2160),Vector2i(5120,2880),Vector2i(7680,4320),
]
const SECONDS=15
var draft={}
var original={}
var sizes=[]
var monitor=Vector2i(1920,1080)
var usable=Rect2i(0,0,1920,1040)
var trim=Vector2i(16,40)
var offset=Vector2i(8,32)
var restore_position=Vector2i.ZERO
var was_maximized=false
var picker=false
var end_time=0
var screen_id=-1

static func pretty(v:Vector2i)->String:
	return "%d × %d"%[v.x,v.y]

func read_monitor(win:Window)->void:
	var id=win.current_screen
	var screen=DisplayServer.screen_get_size(id)
	var rect=DisplayServer.screen_get_usable_rect(id)
	if screen.x<640 or rect.size.y<360:return
	screen_id=id
	monitor=screen
	usable=rect
	if not win.borderless and win.mode==Window.MODE_WINDOWED:
		trim=(win.get_size_with_decorations()-win.size).clamp(Vector2i.ZERO,Vector2i(160,160))
		offset=(win.position-win.get_position_with_decorations()).clamp(Vector2i.ZERO,trim)

func room(flat:bool)->Vector2i:
	return usable.size if flat else usable.size-trim

func minimum()->Vector2i:
	return Vector2i(960,540).min(room(false)).max(Vector2i(480,270))

func fit_window(want:Vector2i,flat:bool)->Vector2i:
	var limit=room(flat)
	if want.x<=0 or want.y<=0:want=DEFAULTS.resolution
	var ratio=minf(1.,minf(float(limit.x)/want.x,float(limit.y)/want.y))
	return Vector2i((Vector2(want)*ratio).round()).clamp(minimum(),limit)

func full_size(height:int)->Vector2i:
	if height<=0 or height>=monitor.y:return monitor
	return Vector2i(roundi(float(monitor.x)*height/monitor.y),height)

func validate(data:Dictionary)->void:
	for key in ["font","quality"]:data[key]=clampi(data[key],0,2)
	data.antialias=clampi(data.antialias,0,4)
	if data.framerate not in FPS:data.framerate=0
	data.resolution=fit_window(data.resolution,data.borderless)
	if data.full_height not in HEIGHTS or data.full_height>=monitor.y or data.full_height*2<monitor.y:
		data.full_height=0

func sync_window(win:Window,prefs:Dictionary)->void:
	read_monitor(win)
	if win.mode==Window.MODE_WINDOWED and not prefs.full:
		prefs.resolution=fit_window(win.size,prefs.borderless)
	validate(prefs)

func begin(win:Window,prefs:Dictionary)->void:
	sync_window(win,prefs)
	draft.clear()
	for k in DEFAULTS:draft[k]=prefs[k]
	picker=false
	refresh_sizes()

func mode()->int:
	return 2 if draft.full else int(draft.borderless)

func resolution()->Vector2i:
	return full_size(draft.full_height) if draft.full else draft.resolution

func refresh_sizes()->void:
	sizes.clear()
	if draft.full:
		for ht in HEIGHTS:
			if ht<monitor.y and ht*2>=monitor.y:sizes.append(full_size(ht))
		sizes.append(monitor)
	else:
		var limit=room(draft.borderless)
		for s in SIZES:
			if s.x<=limit.x and s.y<=limit.y and s.x>=minimum().x and s.y>=minimum().y:
				sizes.append(s)
		if limit not in sizes:sizes.append(limit)
		if draft.resolution not in sizes:sizes.append(draft.resolution)
		sizes.sort_custom(func(a,b):return a.x*a.y<b.x*b.y)

func set_mode(i:int)->void:
	draft.full=i==2
	if i!=2:draft.borderless=i==1
	validate(draft)
	refresh_sizes()

func choose(index:int)->void:
	picker=false
	if sizes.is_empty():return
	var value=sizes[posmod(index,sizes.size())]
	if draft.full:draft.full_height=0 if value==monitor else value.y
	else:draft.resolution=value

func change(key:String,n:int)->void:
	match key:
		"mode":set_mode(n)
		"picker":picker=not picker
		"size":choose(n)
		"step":choose(sizes.find(resolution())+n)
		"sync","adaptive":draft[key]=not draft[key]
		"defaults":
			draft=DEFAULTS.duplicate()
			validate(draft)
			refresh_sizes()
		"quality","antialias","font","framerate":draft[key]=n

func changed(prefs:Dictionary)->bool:
	for k in draft:
		if prefs[k]!=draft[k]:return true
	return false

func preview(win:Window,prefs:Dictionary)->bool:
	validate(draft)
	var resize=prefs.full!=draft.full or (prefs.full and prefs.full_height!=draft.full_height)
	if not draft.full:
		resize=resize or prefs.borderless!=draft.borderless or prefs.resolution!=draft.resolution
	if resize:
		restore_position=win.position
		was_maximized=win.mode==Window.MODE_MAXIMIZED
		original.clear()
		for k in DEFAULTS:original[k]=prefs[k]
		end_time=Time.get_ticks_msec()+SECONDS*1000
	for k in draft:prefs[k]=draft[k]
	return resize

func seconds_left()->int:
	return maxi(0,ceili((end_time-Time.get_ticks_msec())*.001))

func finish(prefs:Dictionary,keep:bool)->void:
	if not keep:
		for k in original:prefs[k]=original[k]
	original.clear()
	end_time=0
	picker=false

func apply_window(win:Window,prefs:Dictionary,restore:=false,hidden:=false)->void:
	if prefs.full:
		if win.mode!=Window.MODE_FULLSCREEN:win.mode=Window.MODE_FULLSCREEN
		return
	if win.mode!=Window.MODE_WINDOWED:win.mode=Window.MODE_WINDOWED
	if win.borderless!=prefs.borderless:win.borderless=prefs.borderless
	read_monitor(win)
	prefs.resolution=fit_window(prefs.resolution,prefs.borderless)
	var limit=room(prefs.borderless)
	var inset=Vector2i.ZERO if prefs.borderless else offset
	var pos=usable.position+inset+(limit-prefs.resolution)/2
	if restore:pos=restore_position.clamp(usable.position+inset,usable.position+inset+limit-prefs.resolution)
	if win.size!=prefs.resolution:win.size=prefs.resolution
	if not hidden:win.position=pos
	if restore and was_maximized and not hidden:win.mode=Window.MODE_MAXIMIZED

func draw_scale(prefs:Dictionary,win:Window)->float:
	if not prefs.full or prefs.full_height<=0:return 1.
	return clampf(float(prefs.full_height)/maxi(1,win.size.y),.5,1.)
