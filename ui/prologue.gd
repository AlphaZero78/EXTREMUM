extends RefCounted
## One local picture reel, three sound stems and switchable subtitle tracks.
## The first campaign state is constructed only after the projection ends.
const REEL="res://assets/prologue/prologue.ogv"
const WORDS="res://assets/prologue/captions.json"
const LENGTH=112.
const TRACKS=["narration","overture","foley"]
const LEVELS=["voice","music","ambience"]
var playing:=false
var paused:=false
var next:=""
var finished:=false
var curtain:ColorRect
var picture:VideoStreamPlayer
var voices:Array[AudioStreamPlayer]=[]
var held:Array[AudioStreamPlayer]=[]
var subtitles=[]
var at:=.0
var caption:=1
var gui:=.0
var stall:=.0
var sync_check:=.0
var corrections:=0
var shown:=false
var starting:=false
var sound_live:=false
var skip_controls:=false
var frame_rect:=Rect2()

func install(layer:CanvasLayer)->void:
	curtain=ColorRect.new()
	curtain.color=Color.BLACK
	curtain.name="Projection"
	curtain.visible=false
	curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(curtain)
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	picture=VideoStreamPlayer.new()
	picture.name="Picture"
	picture.expand=true
	picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
	curtain.add_child(picture)
	picture.finished.connect(end_of_reel)
	for key in TRACKS:
		var speaker:=AudioStreamPlayer.new()
		speaker.name=key.capitalize()
		curtain.add_child(speaker)
		voices.append(speaker)
	if FileAccess.file_exists(WORDS):
		var lines=JSON.parse_string(FileAccess.get_file_as_string(WORDS))
		if lines is Array:subtitles=lines

func available()->bool:
	return ResourceLoader.exists(REEL) and not subtitles.is_empty() and DisplayServer.get_name()!="headless"

func request(app,destination:String)->bool:
	if playing:return true
	var manual=destination=="menu"
	if not manual and (app.prefs.still or app.prefs.prologue_seen or app.testing and not app.has_meta("preview_pv")):return false
	if not available():return false
	var film=load(REEL) as VideoStream
	if film==null:return false
	app.stop()
	app.speech.cancel()
	held.clear()
	for node in app.sound.get_children():
		if node is AudioStreamPlayer and node.playing and not node.stream_paused:
			held.append(node)
			node.stream_paused=true
	next=destination
	playing=true
	paused=false
	finished=false
	shown=false
	starting=true
	sound_live=false
	skip_controls=false
	held_input(app)
	app.ui.page_to("")
	# The front menu draws on retained canvas items. Ordinary redraws only
	# replace the HUD's own commands, leaving those items over the movie.
	app.ui.kinetics.wipe()
	app.ui.brush=app.ui
	app.ui.confirm_text=""
	app.ui.hud_visible=true
	app.ui.status_left=0.
	app.ui.hit_boxes.clear()
	app.ui.borders.clear()
	app.lens.close()
	app.town.visible=false
	app.town.people.set_process(false)
	caption=app.prefs.captions
	at=.0
	stall=.0
	sync_check=.0
	corrections=0
	gui=3.75
	curtain.show()
	layout(app.ui)
	for i in voices.size():
		voices[i].stream=load("res://assets/prologue/"+TRACKS[i]+".ogg")
		voices[i].stream_paused=false
		voices[i].volume_db=-80.
	picture.stream=film
	picture.paused=false
	picture.play()
	app.ui.queue_redraw()
	return true

func held_input(app):
	app.left_down=false
	app.drag_intent=false
	app.drag=0
	app.pressed_cmd=""
	app.ui.hover=""
	app.ui.held=""

func layout(v):
	# Preserve the camera gate on a 4:3, 16:9 or ultrawide monitor. The
	# controls and the translation stay in the two unexposed margins.
	var size:Vector2=v.size
	var scale:=minf(size.x/1920.,(size.y-164.)/816.)
	var dims:=(Vector2(1920.,816.)*scale).round()
	frame_rect=Rect2(((size-dims)*.5).round(),dims)
	picture.size=frame_rect.size
	picture.position=frame_rect.position

func end_of_reel():
	finished=true

func silence():
	picture.paused=false
	picture.stop()
	picture.stream=null
	for p in voices:
		p.stream_paused=false
		p.stop()
		p.stream=null
	sound_live=false
	curtain.hide()

func leave(app,proceed:=true):
	if not playing:return
	var path=next
	playing=false
	finished=false
	next=""
	silence()
	held_input(app)
	for p in held:
		if is_instance_valid(p):p.stream_paused=false
	held.clear()
	app.town.people.set_process(true)
	app.town.visible=true
	app.ui.hover=""
	app.ui.mouse=Vector2(-222.,-222.)
	app.ui.hit_boxes.clear()
	app.ui.borders.clear()
	app.ui.queue_redraw()
	if proceed and shown:
		app.prefs.prologue_seen=true
		app.save_preferences()
	if not proceed or path=="menu":
		app.ui.title_fade=.0
		return
	app.from_prologue=true
	if path=="valley":app.begin_settlement("new")
	else:app.start_game(false,{},path=="practice")
	app.from_prologue=false

func toggle():
	if not playing:return
	gui=3.1
	paused=not paused
	picture.paused=paused
	if sound_live:
		for p in voices:p.stream_paused=paused

func handle(app,code:String):
	match code:
		"skip":leave(app)
		"pause":toggle()
		"captions":
			gui=3.1
			caption=(caption+1)%3
		"return":
			leave(app,false)
			app.open_title()

func input(app,event:InputEvent):
	var v=app.ui
	if event is InputEventKey and event.pressed and not event.echo:
		var key=event.keycode
		if key in [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER]:leave(app)
		elif key==app.shortcuts.toggle or key==KEY_SPACE:toggle()
		elif key==KEY_C:handle(app,"captions")
		elif key==app.shortcuts["flip:full"]:app.toggle_fullscreen()
		elif key==app.shortcuts.photo:app.photo()
		elif key==app.shortcuts.hud:
			skip_controls=not skip_controls
			if not skip_controls:gui=3.6
	elif event is InputEventMouseMotion or event is InputEventMouseButton:
		gui=3.4
		skip_controls=false
		v.mouse=event.position
		var cell=v.hit_at(v.mouse)
		var code:String=cell[1] if not cell.is_empty() else ""
		v.hover=code
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed:
				app.pressed_cmd=code
				app.left_down=true
				app.down=v.mouse
				v.held=code
			elif app.left_down:
				app.left_down=false
				v.held=""
				if code==app.pressed_cmd and app.down.distance_to(v.mouse)<7.:
					if code.begins_with("pv:"):handle(app,code.get_slice(":",1))
					elif frame_rect.has_point(v.mouse):toggle()
	v.queue_redraw()

func mix_at(app):
	if app.sound.silent:return
	var duck=.0
	for cue in subtitles:
		if cue[0]>at+.321:break
		if cue[1]<at-.85:continue
		duck=maxf(duck,smoothstep(cue[0]-.32,cue[0],at)*(1.-smoothstep(cue[1],cue[1]+.84,at)))
	for i in voices.size():
		var level:float=app.sound.level(LEVELS[i])
		var gain:float=[.77,-1.-5.4*duck,-1.71][i]
		voices[i].volume_db=maxf(-80.,level+gain)

func tick(app,dt:float):
	layout(app.ui)
	if finished:
		leave(app)
		return
	if not paused:
		gui=maxf(0.,gui-dt)
		var position:=maxf(0.,picture.stream_position)
		if position>at+.00001:
			at=position
			stall=.0
			if at>.066:shown=true
			if starting:
				starting=false
				mix_at(app)
				if not app.sound.silent:
					for player in voices:player.play(at)
					sound_live=true
		else:stall+=minf(dt,.2)
		if stall>2.8 or at>LENGTH+.5:
			# A missing decoder or interrupted movie must never trap a save.
			leave(app)
			return
		sync_check+=dt
		if sound_live and (sync_check>=.118 or dt>.065):
			# The three stems share one audio device clock. Anchor to the
			# decoder after a hitch instead of letting a missed frame push
			# the next line of speech into another shot.
			sync_check=.0
			var ref:=voices[0].get_playback_position()
			if absf(ref-at)>.108 and at<LENGTH-.35:
				for player in voices:player.seek(at)
				corrections+=1
		mix_at(app)
	app.ui.queue_redraw()

func line_at(seconds:float)->Array:
	if caption==0:return []
	for row in subtitles:
		if seconds<row[0]:break
		if seconds<row[1]:return row
	return []

func draw(v):
	var width:float=v.w
	var h:float=v.h
	var line=line_at(at)
	if not line.is_empty():
		var fade=minf(smoothstep(line[0],line[0]+.07,at),1.-smoothstep(line[1]-.075,line[1],at))
		var loc:float=frame_rect.end.y+(h-frame_rect.end.y)*.49
		var body:String=line[caption+1]
		var pt=30 if caption==1 else 26
		var font=v.SERIF if caption==1 else v.SANS
		while pt>18 and font.get_string_size(body,-1,-1,pt).x>width-96.:pt-=1
		v.mid(20.,loc+pt*.35,width-40.,body,pt,v.fade(Color("f2efea"),fade),font)
	if (gui<=.0 or skip_controls) and not paused:return
	var y=clampf(frame_rect.position.y*.5-19.,14.,63.)
	var label="序章    /    北站的往事" if next=="menu" else "序章    /    接任之前"
	v.text(36.,y+27.,label,18,v.ASH,-1,0,v.serif_bold)
	v.text(284.,y+26.,v.host.sound.time_label(at)+"   /   01:52",17,v.MUTE)
	v.button(width-511.,y,146.,40.,"继续" if paused else "暂停","pv:pause",4,"play" if paused else "pause","",false,17)
	v.button(width-355.,y,149.,40.,["字幕关","中文","English"][caption],"pv:captions",4,"","",false,17)
	v.button(width-196.,y,163.,40.,"返回    Esc" if next=="menu" else "跳过    Esc","pv:skip",2,"","",false,17)
	if paused and next!="menu":v.button(width-683.,y,162.,40.,"返回标题","pv:return",4,"back","",false,17)
	var progress=clampf(at/LENGTH,.0,1.)
	v.fill(0.,frame_rect.end.y-2.,width,2.,v.fade(v.RAIL,.64))
	v.fill(0.,frame_rect.end.y-2.,width*progress,2.,v.GOLD)
