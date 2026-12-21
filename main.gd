extends Node
## The town and the HUD share one advancing clock. Work, travel, storage
## and consumption are integrated up to the minute of each order.
const Town=preload("res://world/town.gd")
const WeatherChart=preload("res://sim/weather_chart.gd")
const Conductor=preload("res://world/conductor.gd")
const Campaign=preload("res://sim/campaign.gd")
const Lesson=preload("res://sim/lesson.gd")
const Store=preload("res://persistence/archive.gd")
const Hud=preload("res://ui/hud.gd")
const D=preload("res://data/catalog.gd")
const P=preload("res://data/places.gd")
const Keys=preload("res://data/controls.gd")
const DEFAULT_KEYS=Keys.DEFAULTS
const Settlement=preload("res://camp/session.gd")
var settlement_book=preload("res://camp/save.gd").new()
var case_shelf=preload("res://camp/checkpoints.gd").new()
var expedition
var classic=false
var key_titles=Keys.TITLES.duplicate()
var shortcuts=DEFAULT_KEYS.duplicate()
const DisplayOptions=preload("res://ui/display_options.gd")
var display=DisplayOptions.new()
var save_size_at=0
var prefs={"voice":94,"captions":1,"calls":true,"music":80,"effects":86,"ambience":78,"volume":90,"difficulty":1,"still":false,"hints":true,"prologue_seen":false}
var g
var street=preload("res://world/streets.gd").new()
var film=preload("res://world/chronicle.gd").new()
var prologue=preload("res://ui/prologue.gd").new()
var from_prologue=false
var backgrounded=false
var looking_back=false
var ui
var town
var sound
var speech=preload("res://world/spoken.gd").new()
var arc
var accumulator:=0.0
var rate=1
var run_fast=false
var running=false
var reply_resume=false
var check_stores=false
var drag_intent=false
var practice=false
var practice_slot=""
var winter_minute=0
var lens=preload("res://world/weather_lens.gd").new()
var tutor=preload("res://ui/tutorial.gd").new()
var routes=preload("res://ui/roads.gd").new()
var workforce_focus=-1
var following=-1
var continue_slot=""
var saved={}
var checkpoint=""
var previews=[]
var trial_report={}
var forecasts=[]
var heat_forecast=[]
var in_pause=false
var now_dialog=""
var left_down=false
var down=Vector2.ZERO
var motion=Vector2.ZERO
var pressed_cmd=""
var drag=0
var suppress=false
var flags={}
var testing=false
var launch_seed=2741
var menus=[]
var has_focus=true
var ready_to_play=false
var optics=preload("res://ui/optics.gd").new()
var replay_target=""
var replay_ratio=0.0
var replaying
var replay_index=0
var rewind_record={}
var chapters={}
var excerpt=""
var base_dir=Store.FOLDER
var show_preset_saves=false
var first_light=false
var visibility_dirty=false
var gallery={}
var header_timer=0.0

func _ready() -> void:
	testing=OS.get_cmdline_user_args().has("--inspect") or has_meta("automated") or OS.get_cmdline_user_args().has("--verify-build")
	classic=OS.get_cmdline_user_args().has("--classic") or OS.get_cmdline_user_args().has("--verify-build")
	if OS.get_cmdline_user_args().has("--verify-opening"):testing=true
	if not classic:
		key_titles.merge({"page:crew":"划工作区","page:tech":"铺暖管","page:council":"查看住处","page:region":"打开地区图","register":"安排人手","heat":"供暖图","page:goals":"目标","street":"标记物资","focus":"转向或拉近"},true)
	settlement_book.bind(testing)
	if testing:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		# Keep normal device timing in a sound check without playing on
		# the desktop or changing the user's system mixer.
		if OS.get_cmdline_user_args().has("--quiet-check"):
			AudioServer.set_bus_mute(0,true)
			print("AUDIO CHECK | %d Hz, output latency %.3f s, game mix muted"%[AudioServer.get_mix_rate(),AudioServer.get_output_latency()])
	base_dir="user://test/scene/" if testing else Store.FOLDER
	arc=Store.new(base_dir)
	if FileAccess.file_exists("res://data/chronicles.json"):
		var footnotes=JSON.parse_string(FileAccess.get_file_as_string("res://data/chronicles.json"))
		if footnotes is Dictionary:chapters=footnotes
	prefs.merge(DisplayOptions.DEFAULTS)
	display.read_monitor(get_window())
	get_window().min_size=display.minimum()
	get_tree().auto_accept_quit=false
	if not testing: load_preferences()
	setup_input()
	sound=Conductor.new()
	sound.name="Soundscape"
	sound.settings=prefs
	add_child(sound)
	speech.name="People"
	add_child(speech)
	speech.install(self)
	town=Town.new()
	town.quality=prefs.quality
	town.quiet=prefs.still
	add_child(town)
	town.train_signal.connect(_train_audio)
	town.initialize()
	var layer=CanvasLayer.new()
	layer.name="ControlRoom"
	add_child(layer)
	optics.install(self,layer)
	lens.install(town.cam,layer)
	prologue.install(layer)
	ui=Hud.new()
	ui.host=self
	ui.world=town
	ui.reduce=prefs.still
	layer.add_child(ui)
	get_window().size_changed.connect(sync_render_size)
	settings_apply(true,false,false)
	headings()
	open_title()
	ready_to_play=true
	if OS.get_cmdline_user_args().has("--verify-opening"):call_deferred("verify_opening")
	elif OS.get_cmdline_user_args().has("--verify-build"):call_deferred("verify_build")

func verify_opening():
	var check=preload("res://camp/release_check.gd").new()
	await check.run(self)

func setup_input() -> void:
	for action in shortcuts:
		var act=action if action.begins_with("move_") else "valley_"+str(action).replace(":","_")
		if InputMap.has_action(act):InputMap.action_erase_events(act)
		else:InputMap.add_action(act)
		var event=InputEventKey.new()
		event.keycode=shortcuts[action]
		InputMap.action_add_event(act,event)

func keyname(id:String)->String:
	return Keys.label(shortcuts[id]) if id in shortcuts else ""

func bind_key(event:InputEventKey):
	var id=ui.keypad
	var key=int(event.keycode)
	if key==KEY_ESCAPE or id not in shortcuts:
		ui.keypad=""
		return
	if not Keys.allowed(key) or event.ctrl_pressed or event.alt_pressed or event.meta_pressed or event.shift_pressed:
		ui.message("请按一个普通按键。Esc 和回车保留给取消和确认。",true)
		return
	ui.keypad=""
	if shortcuts[id]==key:return
	var other=shortcuts.find_key(key)
	if other!=null:
		ask("swap:"+str(key)+":"+id,"「%s」已经用在%s上。要把%s改成「%s」，把%s改成「%s」吗？"%[keyname(other),key_titles[other],key_titles[id],keyname(other),key_titles[other],keyname(id)])
		return
	apply_key(id,key)

func apply_key(id:String,key:int):
	if id not in shortcuts or not Keys.allowed(key):return
	var old=shortcuts.find_key(key)
	if old!=null:shortcuts[old]=shortcuts[id]
	shortcuts[id]=key
	setup_input()
	ui.message(key_titles[id]+"    "+keyname(id))
	save_preferences()
	ui.queue_redraw()

func controls_path()->String:
	return "user://test/scene/screen-qa.ini" if testing else "user://controls.ini"

func load_preferences() -> void:
	var cfg=ConfigFile.new()
	if cfg.load(controls_path())!=OK: return
	for k in prefs:
		var val=cfg.get_value("preferences",k,prefs[k])
		if typeof(val)==typeof(prefs[k]): prefs[k]=val
	shortcuts=Keys.read(cfg)
	for k in ["volume","music","effects","ambience","voice"]:prefs[k]=clampi(prefs[k],0,100)
	prefs.captions=clampi(prefs.captions,0,2)
	prefs.difficulty=clampi(prefs.difficulty,0,2)
	display.validate(prefs)

func save_preferences()->void:
	if display.end_time>0 or (testing and not has_meta("test_window")):return
	var file=ConfigFile.new()
	for k in prefs:file.set_value("preferences",k,prefs[k])
	for k in shortcuts:file.set_value("keys",k,shortcuts[k])
	if file.save(controls_path())!=OK:ui.message("设置已经生效，但没能保存到本机的配置文件。",true)

func sync_render_size()->void:
	if not is_instance_valid(town) or not is_instance_valid(ui):return
	if ready_to_play and not testing:save_size_at=Time.get_ticks_msec()+640
	var target=display.draw_scale(prefs,get_window())
	if not is_equal_approx(town.render_limit,target):
		town.render_limit=target
		town.render_settings()
	ui.hover=""
	ui.held=""
	ui.mouse=Vector2(-250,-250)
	ui.queue_redraw()

func remember_window_size()->void:
	save_size_at=0
	var win=get_window()
	if display.end_time>0 or prefs.full or win.mode!=Window.MODE_WINDOWED:return
	var before=prefs.resolution
	display.sync_window(win,prefs)
	if prefs.resolution==before:return
	if ui.page=="settings" and not display.draft.is_empty() and display.draft.resolution==before:
		display.draft.resolution=display.fit_window(prefs.resolution,display.draft.borderless)
		display.refresh_sizes()
		ui.queue_redraw()
	save_preferences()

func settings_apply(resize:=false,restore:=false,save:=true) -> void:
	var win=get_window()
	if not testing or has_meta("test_window"):
		if resize:display.apply_window(win,prefs,restore,testing)
		Engine.max_fps=8 if backgrounded else prefs.framerate
		var sync=DisplayServer.VSYNC_ENABLED if prefs.sync else DisplayServer.VSYNC_DISABLED
		if DisplayServer.window_get_vsync_mode()!=sync:DisplayServer.window_set_vsync_mode(sync)
	sound.settings=prefs
	town.render_limit=display.draw_scale(prefs,win)
	town.antialias=prefs.antialias
	town.lock_scale=not prefs.adaptive or (prefs.full and prefs.full_height>0)
	town.frame_limit=prefs.framerate
	if not prefs.adaptive or resize:
		town.load_step=0
		town.economical_shadows=false
		town.shadow_recovery=0
	town.apply_quality(prefs.quality)
	town.quiet=prefs.still
	ui.reduce=prefs.still
	win.content_scale_size=[Vector2i(1904,1071),Vector2i(1696,954),Vector2i(1600,900)][prefs.font]
	if save:save_preferences()
	ui.queue_redraw()

func preview_display()->void:
	if display.end_time or not display.changed(prefs):return
	ui.status_left=.0
	ui.status_error=false
	var resize=display.preview(get_window(),prefs)
	settings_apply(resize)
	if resize:
		ui.status_left=.0
		ask("keep_display","保留当前显示设置？")
	else:
		display.begin(get_window(),prefs)
		if not ui.status_error:ui.message("画面设置已保存")

func close_preview(keep:bool)->void:
	if display.end_time==0:return
	ui.confirm_text=""
	ui.confirm_action=""
	display.finish(prefs,keep)
	if not keep:settings_apply(true,true,false)
	display.begin(get_window(),prefs)
	if keep:save_preferences()
	ui.hover=""
	ui.queue_redraw()

func toggle_fullscreen()->void:
	display.sync_window(get_window(),prefs)
	prefs.full=not prefs.full
	settings_apply(true)
	if ui.page=="settings":display.begin(get_window(),prefs)

func headings() -> void:
	saved.clear()
	for id in Store.SLOTS:saved[id]=arc.header(id)
	continue_slot=arc.latest()
	if not g:practice_slot=Store.new(base_dir+"practice/").latest()

func begin_settlement(slot:String,directory=null,snapshot:={}):
	var book=directory if directory!=null else settlement_book
	if slot!="new" and snapshot.is_empty():
		snapshot=book.get_slot(slot)
		if snapshot.is_empty():
			var issue=book.problem if book.problem else "没找到这份进度，换个时间点看看。"
			if expedition:expedition.show_note(issue,true)
			else:ui.message(issue,true)
			return
	optics.overlap(.45)
	if expedition:expedition.release()
	stop()
	lens.close()
	clear_panels()
	drag=0
	left_down=false
	drag_intent=false
	pressed_cmd=""
	ui.game=null
	expedition=Settlement.new()
	expedition.begin(self,book,snapshot)

func open_title() -> void:
	if expedition:
		optics.overlap(.42)
		expedition.release()
		expedition=null
		town.visible=true
		settlement_book.scan()
	if prologue.playing:prologue.leave(self,false)
	lens.close()
	if film.playing():film.finish()
	speech.reset()
	looking_back=false
	stop()
	reply_resume=false
	practice=false
	routes.cancel()
	workforce_focus=-1
	following=-1
	town.clear_workplaces()
	excerpt=""
	replay_target=""
	replaying=null
	arc=Store.new(base_dir)
	show_preset_saves=false
	in_pause=false
	menus.clear()
	now_dialog=""
	ui.state="title"
	ui.confirm_text=""
	ui.page_to("")
	ui.title_fade=1.2 if optics.old.visible else 0.0
	ui.layer=""
	ui.status_left=0.
	ui.game=null
	ui.voice_left=0.
	ui.letter_id=""
	ui.s={}
	ui.lesson=false
	ui.place_kind=""
	ui.hud_visible=true
	g=null
	town.title_view=true
	town.mark("")
	town.ghost(-1)
	town.weather({"snow":1.0,"night":0.72,"grid":true,"station":true,"wind":0.73,"storm":0.42,"heat":1.0},true)
	if not classic:
		town.sky_mat.set_shader_parameter("lower_sun",true)
		town.sky_mat.set_shader_parameter("front_view",true)
		town.sky_mat.set_shader_parameter("dawn",.267)
		town.sky_mat.set_shader_parameter("stratus_drift",.0)
		town.sky_mat.set_shader_parameter("heading",Vector2(-.863,.431))
	town.set_train("passenger",true,true)
	town.sync_plots({})
	town.move_camera(0.,true)
	headings()
	sound.start_theme("station")

func start_game(training:bool,from_save:Dictionary={},guided:=false) -> void:
	lens.close()
	if film.playing():film.finish()
	speech.reset()
	looking_back=false
	stop()
	town.clear_workplaces()
	routes.cancel()
	workforce_focus=-1
	following=-1
	practice=guided or from_save.get("practice",false)
	if practice:
		arc=Store.new(base_dir+"practice/")
		saved.clear()
		for id in Store.SLOTS:saved[id]=arc.header(id)
	menus.clear()
	ui.state="play"
	ui.lesson=training
	ui.confirm_text=""
	ui.page_to("")
	ui.selected=""
	ui.layer=""
	ui.active_lot=-1
	ui.place_kind=""
	ui.hud_visible=true
	ui.status_left=0.
	ui.stamp=-1
	ui.narrator=0.
	first_light=false
	rate=1 if training else 0
	accumulator=0.
	now_dialog=""
	g=Lesson.new() if training else Campaign.new()
	if from_save.is_empty():
		g.start(launch_seed,prefs.difficulty)
	else:
		g.s=from_save
		if not training: g.ensure_services()
		first_light=g.s.get("repairs",{}).has("generator")
		g.effects.clear()
	winter_minute=int(g.s.get("winter_minute",0))
	if not training:
		g.enable_town()
		if guided and from_save.is_empty():
			g.s["practice"]=true
			tutor.begin(g)
		check_stores=true
		town.use_workplaces(g)
	reply_resume=not training and from_save.is_empty() and not practice
	ui.game=g
	ui.voice_left=0.
	ui.letter_id=""
	ui.population.reset()
	town.title_view=false
	town.mark("")
	town.ghost(-1)
	town.overview(true)
	town.set_train("",false)
	if g.s.turn>=D.SEAL-26 and g.s.turn<=D.REOPEN and not training: town.set_train("heat" if g.g_source() else "cargo",true,true)
	var theme="winter" if training or D.clock(g.s.turn).q==2 else "valley"
	if not training and g.sealed():theme="whiteout"
	if not training and g.s.turn>=D.REOPEN:theme="spring"
	sound.start_theme(theme)
	if theme=="whiteout" and g.s.turn>=14402 and not g.s.ended and not "seven" in g.s.events:
		sound.track("pole",true,60.,149.)
	refresh(true)
	drain()
	if not g.s.events.is_empty(): arrival()
	if g.s.ended: end_scene()
	elif training and g.s.events.is_empty(): ui.page_to("lesson")
	elif practice:tutor.update(self)

func save(id:String,silent:=false) -> void:
	if not g: return
	if ui.lesson:g.s["winter_minute"]=winter_minute
	var err=arc.save_slot(id,g.s)
	if err!="": ui.message(err,true);return
	saved[id]=arc.header(id)
	if not ui.lesson and not practice:continue_slot=id
	if not silent:
		ui.message("已写入  ·  "+Store.NAMES[Store.SLOTS.find(id)])
		sound.effect("save")

func restore(id:String) -> void:
	var sample=arc.read_slot(id)
	if sample.is_empty():
		ui.message(arc.problem,true)
		return
	if show_preset_saves: excerpt="loaded"
	start_game(sample.mode=="lesson",sample)
	if id=="emergency" and g.s.events.is_empty() and not g.s.ended:open_page("relief")
	var line1=arc.problem if arc.problem!="" else "已读入  ·  "+Store.NAMES[Store.SLOTS.find(id)]
	ui.message(line1,arc.problem!="")
	sound.effect("paper")

func refresh(jump:=false) -> void:
	if not g: return
	ui.refresh()
	var v=g.vision()
	if not ui.lesson and g.s.notes.has("collapse"):
		v=town.evacuated(v,film.playing() and film.index<film.reel.size()-1)
	town.weather(v,jump)
	town.sync_plots(v.plots)
	if not ui.lesson:town.sync_workplaces(g)
	if ui.page=="supply" and not ui.lesson:
		ui.accounts.prepare(g)
		if ui.tab==3:previews=g.preview_shifts()
		if ui.tab==4:trial_report=g.thermal_trial()
	if ui.page=="forecast": generate_forecast()

func generate_forecast() -> void:
	forecasts=WeatherChart.days(g,ui.estimate,ui.lesson)
	heat_forecast=[]
	if ui.lesson:return
	for day in forecasts:
		for window in day.shifts:
			if window.at<g.s.turn:continue
			var sample=WeatherChart.compare(g,ui.estimate,false,window)
			if sample.hot.gap==0:continue
			var advice=g.shortage_reason(sample.hot,-1,ui.estimate.next.coal)
			heat_forecast=[window.at,advice[0],advice[1],advice[2],advice[3]]
			return

func show_outlook(at:int,channel:String) -> void:
	if not g or g.s.ended or not g.s.events.is_empty() or ui.state!="play":return
	var mode=channel if channel in lens.MODES else (ui.layer if ui.layer in lens.MODES else "temp")
	var was_map=ui.layer in lens.MODES
	if at>=0 and at>g.s.turn:
		generate_forecast()
		var index=int(at/2)-int(g.s.turn/2)
		if index<0 or index>=forecasts.size():return
		var window=forecasts[index].shifts[at%2]
		if window.at!=at:return
		lens.preview=WeatherChart.compare(g,ui.estimate,ui.lesson,window)
	else:lens.preview={}
	stop()
	clear_panels()
	ui.status_left=.0
	ui.narrator=.0
	ui.layer=mode
	if not was_map or town.goal_zoom<26.:
		town.goal_zoom=maxf(town.goal_zoom,210.)
		town.goal_target=Vector3(-11,0,2)
		town.goal_pitch=maxf(town.goal_pitch,.98)
	lens.sync(self,.016)
	sound.effect("tap")
	ui.queue_redraw()

func _train_audio(tag:String) -> void:
	if ui and (ui.state!="title" or street.active) and town.rooms.location!="seventh":sound.effect(tag)

func stop() -> void:
	running=false
	accumulator=fposmod(accumulator,1.)
	run_fast=false
	if ui:
		if g and ui.state=="play" and ui.game==g and g.s.has("live"):ui.refresh()
		ui.pause_state=true
		ui.fast=false

func clear_panels() -> void:
	following=-1
	routes.cancel()
	menus.clear()
	ui.page_to("")
	ui.place_kind=""
	ui.keypad=""
	ui.site_at=-1
	town.ghost(-1)
	town.mark("")
	ui.selected=""

func set_running(mult:int,fast_mode:=false) -> void:
	if not g or g.s.ended or not g.s.events.is_empty():return
	running=true
	run_fast=fast_mode
	rate=clampi(mult,0,48)
	ui.pause_state=false
	ui.fast=fast_mode
	ui.speed=rate
	sound.effect("tap")

func can_flow()->bool:
	if prologue.playing or not lens.preview.is_empty():return false
	if not g or ui.state!="play" or g.s.ended or not g.s.events.is_empty():return false
	if street.active or film.playing() or looking_back or replay_target!="" or not ui.confirm_text.is_empty():return false
	return ui.page in ["","inspect","crew","build","works","lesson","mine","relief","transfer","route","crew_names"]

func is_moving()->bool:
	return running and can_flow()

func clock_minutes()->int:
	if not g:return 0
	return g.s.turn*720+(winter_minute if ui.lesson else int(g.s.live.minute))

func dial()->String:
	var t=posmod(clock_minutes()+360,1440)
	return "%02d:%02d"%[int(t/60),t%60]

func flow(delta:float)->int:
	if not is_moving():return 0
	accumulator+=delta*(.52 if following>=0 else (6. if rate==0 else 60.*rate))
	var available=mini(2880,int(accumulator))
	var elapsed=0
	var changed=false
	var before=clock_minutes()
	while available>0 and is_moving():
		if check_stores and not ui.lesson:
			check_stores=false
			if g.warn_in_time():
				stop()
				drain()
				break
		var current=winter_minute if ui.lesson else g.s.live.minute
		var minutes=mini(available,720-current)
		if not ui.lesson:minutes=mini(minutes,g.minutes_to_change())
		if minutes<=0:break
		available-=minutes
		accumulator-=minutes
		if current+minutes>=720:
			if ui.lesson:winter_minute=0
			if not advance(false):break
			changed=true
		elif ui.lesson:winter_minute+=minutes
		else:
			var stamp=g.s.live.dispatch
			g.spend_minutes(minutes)
			if stamp!=g.s.live.dispatch:
				changed=true
				check_stores=true
			if not g.effects.is_empty():drain()
		elapsed+=minutes
		if practice:tutor.update(self)
	if changed and g:refresh()
	elif g and not ui.lesson and int(before/30)!=int(clock_minutes()/30):ui.refresh()
	if g and not ui.lesson and elapsed>0 and (changed or int(before/30)!=int(clock_minutes()/30)):
		town.stock_scene(g.field_stage(),float(g.s.stock.food)/maxi(1,g.capacity().food))
	return elapsed

func dial_light():
	if not g or town.title_view or street.active or film.playing():return
	var hour=fposmod(6.+(clock_minutes()+minf(.999,accumulator))/60.,24.)
	var snow=town.current_weather.get("snow",0.)
	var cloud=town.current_weather.get("storm",.0)
	var twilight=clampf(snow+.15*cloud,.0,1.)
	var daylight=smoothstep(4.2+1.72*twilight,7.4+1.34*twilight,hour)*(1.-smoothstep(16.6-1.17*twilight,20.3-1.94*twilight,hour))
	town.current_weather.night=lerpf(.914,.035+.21*snow+.07*cloud,daylight)
	town.work_minute(clock_minutes()+minf(.999,accumulator))
	if following>=0 and not town.follow_worker(following):following=-1
	if following<0:town.follow_heading=Vector3.ZERO

func arrival() -> void:
	if g.s.events.is_empty():return
	var tag=g.s.events[0]
	if tag==now_dialog:return
	now_dialog=tag
	speech.wake_event(tag)
	ui.voice_left=0.
	if running:reply_resume=true
	if tag.get_slice(":",0) in ["closure","pole","seven","last","hearing","gate_notice","witness"]:reply_resume=false
	stop()
	clear_panels()
	ui.layer=""
	ui.status_left=0
	ui.narrator=0
	ui.hud_visible=true
	match tag.get_slice(":",0):
		"closure":
			town.focus("north",false,68.)
			sound.track("edict",true,55.)
		"pole":
			sound.queue="whiteout"
			sound.track("pole",true,65.)
			town.overview()
		"seven":
			sound.track("pole",true,70.,149.)
		"spring":
			sound.queue="spring"
			sound.track("thaw",true,62.)
		"audit","water_turn","withdraw","no_transfer","steady","joint","review","gate_notice":
			sound.track("cup",true,35.)
		"assembly","table","witness","hearing","petition":
			sound.track("council",false,25.)
		"rule","signed": sound.track("march",false,33.)
		"explore": sound.track("explore",false,45.)
		"last":
			town.focus("north",false,65.)
			town.set_train("heat" if g.g_source() else "cargo",true,false)
		"home","original": town.focus("house",false,94.)
		_: pass
	sound.effect("paper")
	if not ui.lesson and not ((practice or from_prologue) and tag=="arrival"):
		film.begin(self,tag.get_slice(":",0))

func end_scene() -> void:
	stop()
	clear_panels()
	ui.hud_visible=true
	ui.layer=""
	ui.narrator=0.
	ui.status_left=0.
	town.focus("north",false,62)
	sound.queue="silence" if g.s.failed else "spring"
	sound.track("lost" if g.s.failed else "thaw",true,50.)
	var recall=speech.cues.recall
	speech.cancel()
	if not ui.lesson:
		if g.s.notes.has("collapse"):film.begin(self,"withdrawal")
		elif not film.begin(self,"finish") and recall:speech.line("recall_passed","notice")
	elif not g.s.wins.is_empty():speech.line("news_lesson_win_0","notice")
	else:speech.line("news_lesson_loss_0","notice")
	headings()

func drain() -> void:
	if not g:return
	for effect in g.effects:
		var code=effect[0]
		var value=effect[1]
		speech.cues.effect(code,value,g.s)
		match code:
			"news":
				if value[2] or ui.lesson:ui.message(value[0])
			"end": end_scene()
			"action": sound.effect("order")
			"research": sound.effect("done")
			"first_alarm":
				if not g.s.ended:save("emergency",true)
			"evacuation":
				stop()
				reply_resume=false
				sound.effect("alert")
				if not ui.lesson and g.s.events.is_empty():
					clear_panels()
					ui.page_to("relief",value)
			"arrive_work":
				if not ui.lesson and not g.s.ended and (ui.selected==value or (ui.status_left>0. and ui.status_msg.begins_with("已出发去"+g.place_title(value)))):
					ui.message(g.place_title(value)+"的工人到了。")
			"crew":
				workforce_focus=value[0]
				if not ui.lesson and value[2]>0:
					ui.message("已出发去"+g.place_title(value[1])+"，约 "+g.duration_text(value[2])+" 后到。")
				elif not ui.lesson:ui.message("已到"+g.place_title(value[1])+"上工。")
			"train":
				if value!="through" or not town.train.visible:town.set_train("cargo" if value=="through" else value,value!="through",false)
			"event": pass
			"season":
				if not g.s.ended:
					save("auto",true)
					var c=D.clock(g.s.turn)
					if c.q==2:
						if g.s.turn!=D.SEAL:sound.ambient_theme("winter",true)
						sound.effect("ice")
					if c.q==3 and g.s.turn!=D.REOPEN: sound.ambient_theme("valley",true)
					if c.q==0:
						town.school_ring=4.4
						sound.effect("bell")
			"power":
				sound.effect("power")
				if not first_light:
					sound.cue("light")
					first_light=true
			"march":sound.track("march",true,30.)
			"farewell":
				sound.cue("farewell")
				if g.s.arrival_no==1 and g.s.events.is_empty():film.begin(self,"farewell")
			"storm":sound.effect("ice")
			"build":
				sound.effect(code)
				if not ui.lesson and g.s.plants.size()>=4 and g.s.plants.size()%3==1: sound.track("forge",false,39.)
			_:sound.effect(code)
	g.effects.clear()
	if g.s.ended:return
	if not g.s.events.is_empty():arrival()
	else:now_dialog=""

func advance(auto_mode:bool) -> bool:
	if not g or g.s.ended or g.s.events.size()>0: stop();return false
	var old=g.s.turn
	if not ui.lesson:
		if old==D.CEASE-1: save("notice",true)
		if old==14209: save("last",true)
		if old==D.SEAL-1: save("storm",true)
	var before=speech.cues.snapshot(g.s)
	var ok=g.step_shift(auto_mode)
	if ok or g.s.ended:speech.cues.after_shift(g,before,ui.lesson)
	if ui.lesson and g.s.turn==3:save("third",true)
	if not ui.lesson:check_stores=true
	drain()
	if not ok or g.s.ended or not g.s.events.is_empty():stop()
	if ui.lesson and not g.s.ended and (g.s.turn in [1,2,3] or g.coach()[2]!="toggle" or g.s.notes.last_gap.max()>0):
		stop()
		menus.clear()
		ui.page_to("lesson")
	if not ui.lesson and g.s.turn==5 and g.flag("want_coal") and "L" not in g.s.grid:
		stop()
		ui.message("煤车天亮前过桥。北站还没亮灯，点变电房接通站灯。",true)
	if run_fast and g.hold:stop()
	return ok

func _process(delta:float) -> void:
	if not ready_to_play:return
	optics.advance(delta)
	if display.end_time>0 and display.seconds_left()<=0:close_preview(false)
	if save_size_at>0 and Time.get_ticks_msec()>=save_size_at:remember_window_size()
	if expedition:
		expedition.update(delta)
		return
	if prologue.playing:
		prologue.tick(self,delta)
		return
	var dt=minf(delta,0.13)
	if replay_target!="":replay_part()
	flow(delta)
	ui.pause_state=not is_moving()
	if ui.state=="play" and not ui.blocked and not street.active and not film.playing() and not looking_back and ui.confirm_text=="" and replay_target=="":
		var axis=Vector2(Input.get_axis("move_a","move_d"),Input.get_axis("move_w","move_s"))
		if axis.length()>0.1:
			following=-1
			town.pan(axis.normalized()*dt*336)
			if practice:tutor.update(self,"pan")
		town.goal_yaw+=Input.get_axis("move_q","move_e")*dt*1.16
	dial_light()
	var activity=dt if ui.state=="title" else (.0 if not is_moving() else dt*(1. if following>=0 else minf(3.4,sqrt(float(maxi(1,rate))))))
	if film.playing():activity=dt
	if street.active:
		activity=dt
		street.advance(self,dt)
	# Full-page illustrations and documents cover every pixel. Keep the
	# clock and environmental mix, but avoid rendering the hidden town.
	var covered=ui.page in ["chapters","council","forum","tech","school","history","document","register","control","goals","white","supply","shortages","forecast","voices","credits","summit","region","handoff","pause","guide","settings","load","save"]
	if g and ui.state=="play" and not g.s.events.is_empty() and ui.page=="":covered=true
	var wanted=not covered or film.playing() or street.active or looking_back
	if town.visible!=wanted:town.visible=wanted
	if not backgrounded and (not testing or OS.get_cmdline_user_args().has("--benchmark-scenes")):
		town.budget_frame(delta,prefs.adaptive)
	speech.step(dt)
	sound.speaking=speech.attenuation
	town.advance(dt,activity)
	speech.after_pose()
	if film.playing():film.advance(dt)
	ui.audio_title=Conductor.NAMES.get(sound.current,"")
	ui.speed=rate
	lens.sync(self,dt)
	ui.update_hud(dt)
	sound.cycle(dt,town,ui.state=="title",ui.blocked and ui.state!="title" and not street.active,not is_moving() and not street.active)

func open_page(key:String,init:="",slot:=0) -> void:
	if key not in ["pause","settings","guide","load","save"]:following=-1
	if (ui.state=="settlement" and key=="settings") or (ui.state=="title" and ui.page=="" and key!=ui.page):optics.overlap(.247)
	if ui.page=="settings" or ui.state=="title":ui.status_left=.0
	if ui.lesson and key in ["build","crew","tech","region","supply","council","school","goals","summit","control","works","relief"]:key="lesson"
	if routes.active:routes.cancel()
	if ui.place_kind!="":
		ui.place_kind=""
		town.ghost(-1)
	if key in ["save","load"]: headings()
	if ui.page!="" and ui.page!=key and not (ui.page=="inspect" and key=="lesson"):
		if menus.size()<8:menus.append([ui.page,ui.choice,ui.tab,ui.index,ui.subindex])
	ui.page_to(key,init,slot)
	if key=="settings":display.begin(get_window(),prefs)
	ui.hud_visible=true
	if key=="works":ui.tab=2
	if key=="summit":ui.reset_seats()
	if key=="goals":
		ui.refresh()
		ui.missions.open(init,slot)
	if key=="history":ui.sheet_turn=-1
	if key=="credits":sound.enter_album()
	if key=="supply":
		ui.refresh()
		ui.accounts.prepare(g,true,init)
		if ui.tab==3:previews=g.preview_shifts()
		if ui.tab==4:trial_report=g.thermal_trial()
	if key=="forecast":
		ui.refresh()
		generate_forecast()
	if key=="register":
		ui.selected_house=0
		ui.population.reset()
	if key=="region":
		if init=="": ui.choice="south"
		if g.s.exploring.size()>0:sound.track("explore",false,40.)
	if key=="council" and g.s.turn>100: sound.track("council",false,20.)
	sound.effect("open")

func back() -> void:
	if not lens.preview.is_empty():
		show_outlook(-1,ui.layer)
		return
	if display.end_time>0:
		close_preview(false)
		return
	if routes.active:
		routes.back(self)
		return
	if ui.page=="settings" and not display.picker:ui.status_left=.0
	if ui.page=="settings" and display.picker:
		display.picker=false
		if ui.key_cursor:ui.hover="screen:picker"
		ui.queue_redraw()
		return
	if ui.page in ["voices","settings","document","council"]:
		speech.discard("archive")
		speech.discard("sample")
	if street.active:
		if street.nearby.selected>=0:street.route(self,"near_-1")
		elif street.underground() and street.visit.asked>=0:street.route(self,"silence")
		elif street.underground() and street.detail:street.route(self,"detail")
		else:street.exit(self)
		return
	if film.playing():film.finish();return
	if looking_back:looking_back=false;return
	if replay_target!="":
		replaying=null
		replay_target=""
		rewind_record={}
		return
	if ui.page=="load" and ui.state=="title" and show_preset_saves:
		arc=Store.new(base_dir)
		show_preset_saves=false
		headings()
	if ui.confirm_text!="":
		ui.confirm_text="";ui.confirm_action="";return
	if ui.keypad!="":ui.keypad="";return
	if ui.place_kind!="":
		var id=ui.place_kind
		clear_panels()
		open_page("build",id)
		return
	if ui.page!="":
		if ui.state in ["settlement","title"] and menus.is_empty():optics.overlap(.236)
		if ui.page=="credits" and ui.state=="title":sound.start_theme("station")
		if menus.is_empty():
			clear_panels()
		else:
			var prior=menus.pop_back()
			ui.page_to(prior[0],prior[1],prior[2])
			ui.index=prior[3];ui.subindex=prior[4]
			if ui.page=="supply":
				ui.refresh()
				ui.accounts.prepare(g)
				if ui.tab==3:previews=g.preview_shifts()
		sound.effect("close")
		return
	if following>=0:following=-1;town.overview();return
	if ui.layer!="":ui.layer="";lens.close();ui.queue_redraw();return
	if not ui.hud_visible: ui.hud_visible=true;return
	if ui.state=="title":
		ask("quit","关闭《极点》并退出到桌面。")
	elif g and g.s.ended:
		command("title")
	elif g and not g.s.events.is_empty():open_page("pause")
	else: open_page("pause")

func inspect(id:String,zoom:=true) -> void:
	if not lens.preview.is_empty():
		if id=="":return
		show_outlook(-1,ui.layer)
		ui.message("已回到此刻，按当前人手和库存调度。")
	following=-1
	if id=="road":
		for item in g.s.construction:
			if item.id=="road":
				command("job_site:"+str(item.uid))
				return
		command("inspect_road")
		return
	if routes.active:routes.cancel()
	if id=="":
		clear_panels()
		return
	menus.clear()
	ui.page_to("inspect")
	ui.selected=id
	ui.place_kind=""
	ui.hud_visible=true
	town.ghost(-1)
	town.mark(id)
	if zoom: town.focus(id,true,59. if id!="pipe" else 75.)
	sound.effect("open")

func ask(action:String,text:String) -> void:
	ui.confirm_action=action
	ui.confirm_text=text
	sound.effect("paper")

func do_it(action:String,key:="",n:=0) -> void:
	if not g:return
	var was=g.s.events.front() if g.s.events.size() else ""
	var order_index=str(g.s.decisions.size())
	var previous=speech.cues.snapshot(g.s)
	var prior_law=g.s.laws.get(key,-1)
	var response=g.action(action,key,n)
	if not response.is_empty():
		if action=="edict":speech.cues.reject(response)
		ui.message(response,true)
		sound.effect("reject")
		return
	if not ui.lesson:check_stores=true
	var voiced=speech.cues.decision(g.s,previous,prior_law,action,key,n,was,order_index,ui.lesson)
	refresh()
	drain()
	if g.s.events.size()>0:return
	if action=="choose":
		if reply_resume and not ui.lesson:
			reply_resume=false
			set_running(rate if was=="arrival" else 1)
		if ui.lesson:reply_resume=false
		if ui.lesson: 
			open_page("lesson")
			town.overview()
		else:
			if was in ["arrival","home","closure","original"]:town.overview()
			var response_line=g.s.transcripts.get(order_index,{}).get("reply",[])
			if voiced:ui.voice_left=0.
			elif not response_line.is_empty():ui.show_reply(response_line)
			else:ui.message("已记进镇志　·　按 J 可重读这封信")
	elif action=="road":
		var metres=g.s.construction.back().metres
		clear_panels()
		ui.message("工程队接了活，要铺 %d 米木板路。"%metres)
	elif action=="build":
		clear_panels()
		ui.message("已开工   ·   "+D.PLANTS[key][0])
	elif action=="repair":ui.message(g.s.construction.back().title+"已交给工程队。")
	elif action=="cancel":ui.message("工程已取消，剩下的材料已送回仓库。")
	elif action=="relieve":ui.message("应急物资已经入库。")
	elif action=="law" and not g.s.hearings.is_empty():
		var record=g.s.hearings.back()
		var result="通过" if record[4]>=5 else "未通过"
		var subject=D.LAWS[key][1+2*n] if n>=0 else ("废止"+D.LAWS[key][1+2*maxi(0,prior_law)])
		ui.message("%s    ·    %d 票赞成，%s"%[subject,record[4],result])
	elif action in ["course","prioritize"]:
		var goal=D.TECH[key][0]
		var early=g.study_plan(key)
		if key not in g.s.study_auto:ui.message("已取消目标「"+goal+"」，做过的研究会保留。")
		elif g.study_slots()==0:ui.message("先派 10 人去工务试验所，才能开始研究。",true)
		elif early.size()>1:ui.message("已安排「"+goal+"」。先做「"+D.TECH[early[0]][0]+"」。")
		else:ui.message("已把「"+goal+"」排进研究计划。")
	elif action=="trial":ui.message("「"+D.TECH[key][0]+"」试制成功。")
	elif action=="exchange":ui.message({"fuel":"旧料场送来 107 份煤。","food":"向山外换来的 15,000 份口粮已入库。","parts":"机修厂送来了 5 个零件。"}[key])
	elif action in ["trade","aid","reparation"]:
		ui.message("已安排"+D.TOWNS[key][0]+"的列车，预计 "+g.display_moment(g.arrival_time(key)*720)+" 抵达。")
	elif action=="sponsor":ui.message(D.TOWNS[key][0]+"已签委托，分配时至少要留 80 席。")
	elif action=="train":ui.message(g.DUTY[key]+"开课了。完成带教还要 %d 季。"%g.s.training[key][0])
	elif action=="explore":ui.message("考察队已经出发，预计 "+D.date(g.s.exploring[key].at)+" 抵达"+D.FINDS[key][0]+"。")
	elif action=="agenda":
		ui.message({"expand":"水厂已经开工，47 天后通水。","filter":"备用净水机已经启动。","callup":"已调出 10 人。记得核对各厂和农站的人手。","standdown":"10 人已经复员，可以重新派工。","objection":"补偿已发放，还有 %d 户等答复。"%g.s.objections}.get(key,""))
	elif action=="board":ui.message("列车已发出，4 天后核对接收回执。")
	elif action in ["talk","control","peace","relief"]:ui.message("交接有了新进展。到镇志查看记录。")
	if action in ["assign","transfer","work","priority","circuit","food","melt","nominate","dispatch","test_policy"]: sound.effect("tap")
	if action=="publish":ui.message("北站贴出了退票名单。")
	if action=="resettle":ui.message("钥匙已经发下去，候车居民都有住处了。")
	if action=="grain_car":ui.message("第二车粮已留给南坡。"+g.donate_warning())
	if action=="review_cases":ui.message("这批申诉已经答复。还有 %d 户待办。"%g.s.objections)
	if action=="talk" and ui.page=="forum": back()

func command(raw:String,approved:=false) -> void:
	if raw=="": return
	if ui.kinetics.live and ui.key_cursor:ui.kinetics.down(raw,ui.time)
	var args=raw.split(":")
	var cmd=args[0]
	if cmd not in ["plan","objective","aim"]:ui.missions.mark=""
	var a=args[1] if args.size()>1 else ""
	var b=args[2] if args.size()>2 else ""
	var n=int(args[3]) if args.size()>3 else 0
	if not lens.preview.is_empty() and cmd not in ["chart","scale","layer","mapview","heat","inspect","photo","hud","flip","overview","back","hear"]:
		show_outlook(-1,ui.layer)
	match cmd:
		"episode":case_shelf.start(self,a,b,raw,approved)
		"settle":
			if a=="episodes":
				case_shelf.open_shelf(settlement_book.folder)
				open_page("valley_episodes")
			elif a=="load":
				settlement_book.scan()
				open_page("valley_files")
			elif a=="new" and settlement_book.recent!="" and not approved:
				ask(raw,"从末班车离开时重新开始？新的进度会更新自动存档，手动存档仍保留。")
			elif a=="new":
				if not prologue.request(self,"valley"):begin_settlement("new")
			else:begin_settlement(settlement_book.recent if a=="continue" else a)
		"chart":show_outlook(int(a),b)
		"street":street.enter(self,a if a!="" else ui.selected)
		"streetcam":street.route(self,a)
		"skipfilm": film.finish()
		"hear":
			match a:
				"stop":speech.cancel()
				"repeat":speech.repeat()
				"preview":speech.preview(int(b))
				"seat":speech.hear_seat(int(b))
				"minutes":speech.hear_minutes()
				"archive":speech.archive(int(b))
				"library":speech.library(b)
				"group":
					speech.discard("sample")
					speech.shelf=clampi(int(b),0,speech.SHELVES.size()-1)
					speech.selected_id=""
					ui.index=0
				"reply":
					var reply=g.s.get("transcripts",{}).get(b,{}).get("reply",[])
					speech.cancel()
					speech.cues.signed_reply(reply,"archive")
				"return":
					speech.discard("sample")
					speech.discard("archive")
					back()
		"review":looking_back=true;town.overview()
		"end_again":looking_back=false
		"epilogue":looking_back=false;film.begin(self,"withdrawal" if g.s.notes.has("collapse") else "finish",true)
		"revisit":town.focus(a,false,53.)
		"new":
			if practice or excerpt!="":
				excerpt=""
				show_preset_saves=false
				arc=Store.new(base_dir)
				headings()
			if not prologue.request(self,"campaign"):start_game(false)
		"pv":
			if a=="watch":
				if not prologue.request(self,"menu"):ui.message("放映机没能启动。过一会儿再试试。",true)
			else:prologue.handle(self,a)
		"tutorial":open_page("intro")
		"teach":
			if a=="resume":
				var store=Store.new(base_dir+"practice/")
				var state=store.read_slot(store.latest())
				if state.is_empty():ui.message("没有可用的教学进度。",true)
				else:start_game(false,state,true)
			elif a=="winter":
				arc=Store.new(base_dir)
				headings()
				start_game(true)
			elif a=="begin":
				if practice_slot!="" and not approved:ask(raw,"重新开始教学？正式战役保留，教学的自动进度会更新。")
				elif not prologue.request(self,"practice"):start_game(false,{},true)
			else:tutor.handle(self,a)
		"lesson":start_game(true)
		"roads":
			if not ui.lesson and g and g.s.events.is_empty() and not g.s.ended:
				if routes.active:routes.cancel()
				else:routes.begin(self)
		"route":routes.handle(self,a)
		"relief":open_page("relief",a)
		"send":
			do_it("transfer",a+","+b)
			if g.s.events.is_empty():inspect(b,false)
		"workforce","workforce_list":open_page("transfer",a)
		"rescue":ui.choice=a
		"roads_panel":
			if not ui.lesson:routes.begin(self)
		"follow":
			workforce_focus=int(a)
			clear_panels()
			ui.layer=""
			following=workforce_focus
			town.show_worker(workforce_focus)
		"unfollow":
			following=-1
			town.overview()
		"crew_site":
			clear_panels()
			inspect(a)
		"formation":
			if a=="map":
				clear_panels()
				ui.layer="people"
				town.overview()
				town.goal_zoom=227.
		"job_site":
			for item in g.s.construction:
				if item.uid!=int(a):continue
				if item.id!="road":inspect(item.where);break
				clear_panels()
				ui.layer="lanes"
				workforce_focus=item.worker
				var front=g.Lanes.work_front(item)[0]
				town.goal_target=Vector3(front.x,1.2,front.y)
				town.goal_zoom=24.
				town.goal_pitch=.769
				break
		"inspect_road":
			town.overview()
			clear_panels()
			ui.layer="lanes"
		"continue": restore(continue_slot)
		"excerpt":begin_excerpt(a)
		"load_excerpts":
			show_preset_saves=not show_preset_saves
			arc=Store.new(base_dir+"chapters/" if show_preset_saves else base_dir)
			headings()
		"back","unconfirm": back()
		"confirm":
			var target=ui.confirm_action
			ui.confirm_text="";ui.confirm_action=""
			command(target,true)
		"restart":
			if not approved:ask(raw,"确定重新开始？手动存档会保留。")
			else:start_game(ui.lesson,{},practice)
		"title":
			if not approved and not g.s.ended: ask(raw,"返回标题画面？未保存的本季进度将丢失。")
			else:
				if practice and not g.s.ended:save("auto",true)
				open_title()
		"quit":
			if approved:
				if practice and g and not g.s.ended:save("auto",true)
				finish_session()
			else:ask(raw,"关闭《极点》？"+("请先保存想要保留的进度。" if ui.state!="title" else ""))
		"load":
			if g and not approved and not g.s.ended: ask(raw,"读取此进度？当前尚未保存的决定将丢失。")
			else: restore(a)
		"save":
			if not saved.get(a,{}).is_empty() and not approved:ask(raw,"覆盖这个位置的上次记录？仍会保留一份可恢复的副本。")
			else: save(a)
		"page": open_page(a,"",int(b))
		"rewind":
			if not approved:
				ask(raw,"回到这次决定之前？当前进度会保存在“回溯前的战役”，替换该位置上次的记录。手动存档保持不变。")
			else:rewind_from(int(a))
		"post","document":
			if ui.page=="document":ui.choice=a;sound.effect("paper")
			else:open_page("document",a)
			ui.subindex=1 if cmd=="post" else 0
		"register": open_page("register")
		"return_event":clear_panels()
		"river_families":open_page("register","",2)
		"batch":ui.population.case_size=int(a)
		"manifest":
			ui.population.sample=int(a)
			ui.choice="pilot" if int(a)==2 else "treaty"
		"shortages":
			if ui.page=="shortages":ui.choice=a;ui.index=0
			else:open_page("shortages",a)
		"employee_home":open_page("register")
		"crew_names":open_page("crew")
		"home_file":
			open_page("register","",5)
			ui.selected_house=clampi(int(a),0,g.s.homes.size()-1)
		"event_roster":
			var topic=g.s.events.front().get_slice(":",0) if g.s.events.size() else ""
			open_page("register","",4 if topic in ["invite","closure","drawing","witness","ticket","hearing","appeal"] else 0)
		"waiting":open_page("register","",3 if a=="appeals" else 4)
		"board_list":open_page("register",a,4)
		"old_receipt":
			open_page("supply",a)
			ui.accounts.period=2
			ui.accounts.recall(g,g.s.turn-1-int(b))
		"sheet":
			var delta=-1 if a.ends_with("-") else 1
			var t=ui.sheet_turn
			if a.begins_with("season"):t=g.change_season(t,delta)
			elif a.begins_with("year"):t+=730*delta
			elif a.begins_with("alert"):t=g.next_strain(t,delta)
			elif a=="last":t=g.s.turn-1
			else:t+=delta
			ui.sheet_turn=clampi(t,0,maxi(0,g.s.turn-1))
			sound.effect("tap")
		"donate":ask("do:grain_car","要把第二车粮留给南坡吗？镇里将少收 25,200 份口粮。"+g.donate_warning()+"送出后不能撤回。")
		"bind":
			var id=raw.trim_prefix("bind:")
			if ui.page=="settings" and ui.tab==2 and id in shortcuts:
				ui.keypad=id
				ui.status_left=.0
		"swap":
			if approved and ui.page=="settings":apply_key(raw.trim_prefix("swap:"+a+":"),int(a))
		"keys_default":
			shortcuts=DEFAULT_KEYS.duplicate()
			setup_input()
			save_preferences()
			ui.keypad=""
			ui.message("快捷键已恢复默认。")
		"screen":
			if a=="apply":preview_display()
			elif a=="reset":display.begin(get_window(),prefs)
			else:display.change(a,int(b))
		"keep_display":close_preview(true)
		"flip":
			if a=="full":toggle_fullscreen()
			else:
				prefs[a]=not prefs[a]
				if a=="hints" and expedition:expedition.s.coach=prefs.hints
				settings_apply()
		"vol":
			prefs[a]=clampi(prefs[a]+int(b),0,100)
			settings_apply()
			sound.effect("tap")
		"volume":
			prefs[a]=clampi(roundi((ui.mouse.x-ui.front_x-309.)/403.*100.),0,100)
			settings_apply()
		"pref":
			prefs[a]=int(b)
			settings_apply()
		"listen":
			if a in Conductor.ALBUM:sound.select_album(Conductor.ALBUM.find(a))
		"album":
			if a=="seek":sound.album_seek((ui.mouse.x-ui.album_bar.position.x)/ui.album_bar.size.x)
			else:sound.album_control(a)
		"decide": do_it("choose","",int(a))
		"do":do_it(a,b,n)
		"stock":
			if practice and a=="water" and tutor.active(self):inspect("pump")
			elif ui.lesson:open_page("lesson")
			else:open_page("supply",a)
		"account":ui.accounts.handle(ui,a,b)
		"receipt_hint":pass
		"inspect":inspect(a)
		"pause":open_page("pause")
		"winter_flow":command("toggle")
		"toggle":
			if running:stop()
			else:set_running(rate)
		"step":
			if not testing:return
			stop()
			winter_minute=0
			if advance(false): refresh()
			if ui.lesson and not g.s.ended and g.s.events.is_empty() and ui.page=="":open_page("lesson")
		"speed":
			following=-1
			set_running(int(a))
		"next":
			if run_fast:stop()
			else:set_running(48,true)
		"minutes":
			if ui.page=="council":command("tab:2")
		"prev","more":
			if ui.page=="council" and ui.tab==2:
				speech.discard("archive")
				ui.subindex=0
			ui.index=maxi(0,ui.index+(-1 if cmd=="prev" else 1))
		"home":open_page("register")
		"seat":ui.move_seats(a,1 if b=="up" else -1)
		"step_seat":ui.seat_size=clampi(int(a),1,50);sound.effect("tap")
		"reset_seats":ui.reset_seats();sound.effect("paper")
		"sub":
			if ui.page=="council" and ui.tab==2:speech.discard("archive")
			if ui.page=="summit" and ui.tab==1:ui.reset_seats()
			ui.subindex=int(a)
			sound.effect("tap")
		"tab":
			ui.keypad=""
			speech.discard("seat")
			if ui.page=="council":speech.discard("archive")
			if ui.page=="voices":
				speech.discard("sample")
				speech.discard("archive")
			ui.tab=int(a);ui.index=0;ui.subindex=0;ui.choice=""
			if ui.page=="supply":
				if ui.tab==3:previews=g.preview_shifts()
				if ui.tab==4:trial_report=g.thermal_trial()
			sound.effect("tap")
		"study","law","theater":
			if cmd=="law":speech.discard("seat")
			ui.choice=a;ui.subindex=0
			sound.effect("tap")
		"visit":
			if ui.page=="region":ui.choice=a;sound.effect("tap")
			else:open_page("region",a)
		"building":
			if ui.page!="build": open_page("build",a)
			else:ui.choice=a;sound.effect("tap")
		"place":
			g.action("zone","",-1)
			clear_panels()
			ui.layer=""
			ui.place_kind=a
			ui.active_lot=-1
			ui.site_at=-1
			town.overview()
			town.goal_zoom=314.
			town.goal_target=Vector3(-4.,2.,21.)
			town.goal_pitch=.77
			town.goal_yaw=.04
			town.goal_pitch=1.025
		"lot":
			ui.active_lot=int(a)
			town.ghost(int(a),ui.place_kind)
			sound.effect("order")
		"confirmplot":do_it("build",ui.place_kind,ui.active_lot)
		"canceljob":
			if not approved:ask(raw,"停止此处施工？只退还尚未投入工程的材料。")
			else:do_it("cancel","",int(a))
		"conflict":
			if not approved:ask(raw,"确认对"+D.TOWNS[b][0]+"采取行动？双方会停止贸易和委托，可能出现伤亡，也有人会离开。")
			else:do_it(a,b)
		"leave_reply":
			ui.voice_left=0.
			speech.discard("answer")
		"dismiss":ui.stamp=g.s.headlines[0][0]+1
		"notice":
			var id=g.s.headlines[0][2]
			ui.stamp=g.s.headlines[0][0]+1
			if id!="":inspect(id)
			else:open_page("history","",1)
		"research":open_page("tech",a)
		"aim":
			ui.layer=""
			command("objective")
		"plan":ui.missions.handle(self,a,b,n,args[3] if args.size()>3 else "")
		"objective":
			if not ui.lesson and not ui.missions.focus_step.is_empty():
				ui.missions.jump(self,ui.missions.focus_step)
				return
			var obj=g.objective()
			if obj[4]=="inspect": inspect(obj[1])
			elif obj[4]=="heatmap":command("mapview:heat")
			elif obj[4].begins_with("construct:"):open_page("build",obj[4].get_slice(":",1))
			elif obj[4].begins_with("research:"):open_page("tech",obj[4].get_slice(":",1))
			elif obj[4].begins_with("region:"):open_page("region",obj[4].get_slice(":",1))
			elif obj[4].begins_with("summit:"):open_page("summit","",int(obj[4].get_slice(":",1)))
			elif obj[4]=="waiting":command("waiting")
			elif obj[4]=="works_rail":open_page("build","",1)
			else:open_page(obj[4])
		"track":
			do_it("tracking","",-1 if g.s.tracking==int(a) else int(a))
			clear_panels()
			ui.message("已恢复自动提示。" if g.s.tracking<0 else "已跟踪「"+g.ROUTE_NAMES[g.s.tracking]+"」。其它路线照常推进。")
		"scale":
			lens.field.fixed_range=not lens.field.fixed_range
			lens.sync(self,.0)
			sound.effect("tap")
		"heat":command("layer:heat")
		"layer","mapview":
			if a not in lens.MODES:lens.close()
			var was_survey=ui.layer in lens.MODES
			var close_layer=cmd=="layer" and ui.layer==a
			clear_panels()
			ui.layer="" if close_layer else a
			if ui.layer in lens.MODES:
				if not was_survey or town.goal_zoom<26.:
					town.goal_zoom=maxf(town.goal_zoom,210.)
					town.goal_target=Vector3(-11,0,2)
					town.goal_pitch=maxf(town.goal_pitch,.98)
				lens.sync(self,.016)
			elif ui.layer!="":
				town.overview()
				town.goal_zoom=252.
				town.goal_target=Vector3(-5.,2.,8.)
				town.goal_pitch=.86
			else:lens.close()
			sound.effect("tap")
		"focus":
			if ui.selected!="":town.focus(ui.selected,true,43.)
			else:town.focus("north",false,76.)
		"overview":following=-1;town.overview()
		"hud":ui.hud_visible=not ui.hud_visible
		"photo":photo()
	if practice and g and not ui.lesson:tutor.update(self,raw)
	ui.queue_redraw()

func photo() -> void:
	if town.still_frame:return
	if prologue.playing:
		# With no 3D pass there is nothing to supersample. Release the
		# render thread as soon as we own the pixels.
		await RenderingServer.frame_post_draw
		var image=get_viewport().get_texture().get_image()
		var file="user://Prologue_"+Time.get_datetime_string_from_system().replace(":","-")+".png"
		var task=WorkerThreadPool.add_task(image.save_png.bind(file))
		while not WorkerThreadPool.is_task_completed(task):await get_tree().process_frame
		WorkerThreadPool.wait_for_task_completion(task)
		return
	var previous_step=town.load_step
	var prior_shadow=town.economical_shadows
	town.still_frame=true
	if previous_step>0 or prior_shadow:
		town.load_step=0
		town.economical_shadows=false
		town.render_settings()
		await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var path="user://Huifeng_"+Time.get_datetime_string_from_system().replace(":","-")+".png"
	var result=get_viewport().get_texture().get_image().save_png(path)
	if (previous_step>0 or prior_shadow) and prefs.adaptive:
		town.load_step=previous_step
		town.economical_shadows=prior_shadow
		town.render_settings()
	town.still_frame=false
	if expedition:
		expedition.show_note("画面已保存到  "+ProjectSettings.globalize_path(path) if result==OK else "无法写入截图。",result!=OK)
		return
	if result==OK:ui.message("画面已保存到  "+ProjectSettings.globalize_path(path))
	else:ui.message("截图没能写入。请检查磁盘剩余空间。",true)

# Move only after explicit keyboard input, using the visible hit rectangles.
# The mouse immediately retakes visual focus when it moves or clicks.
func settings_key(key:int,shift:bool)->bool:
	if ui.page!="settings" or key not in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_TAB,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:return false
	var active=[]
	var current=-1
	for box in ui.hit_boxes:
		if box[3] or box[1].begins_with("volume:"):continue
		if display.picker and box[1]=="screen:picker":continue
		if box[1]==ui.hover:current=active.size()
		active.append(box)
	if not active.size():return true
	if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		if current>=0:
			var dest=active[current][1]
			command(dest)
			if dest=="screen:picker" and display.picker:
				ui.hover="screen:size:"+str(display.sizes.find(display.resolution()))
			if dest.begins_with("screen:size:"):ui.hover="screen:picker"
			ui.key_cursor=true
		return true
	var candidate=current
	if current<0:
		candidate=0
		for i in active.size():
			if active[i][1]=="tab:"+str(ui.tab):candidate=i
	elif key==KEY_TAB:candidate=posmod(current+(-1 if shift else 1),active.size())
	else:
		var axis={KEY_UP:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_LEFT:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT}[key]
		var center=active[current][0].get_center()
		var best=INF
		for i in active.size():
			var rect=active[i][0]
			var delta=rect.get_center()-center
			var along=delta.dot(axis)
			var side=absf(delta.cross(axis))
			if along<6.:continue
			var edge=rect.size.x if axis.y!=0. else rect.size.y
			var distance=along+maxf(0.,side-edge*.5)*3.7+side*.19
			if distance<best:
				best=distance
				candidate=i
	ui.hover=active[candidate][1]
	ui.key_cursor=true
	ui.mouse=Vector2(-250,-250)
	ui.queue_redraw()
	return true

func can_grab(point:Vector2,code:String)->bool:
	if ui.state!="play" or not g or g.s.ended or street.active or film.playing() or looking_back or replay_target!="":return false
	if ui.blocked or ui.confirm_text!="" or not g.s.events.is_empty():return false
	if not ui.hud_visible:return true
	for pane in ui.borders:
		if pane.has_point(point):return false
	return code=="" or code.begins_with("lot:") or code.begins_with("inspect:") or code.begins_with("route:pin_") or code.begins_with("follow:")

func _input(event:InputEvent) -> void:
	if not ready_to_play: return
	if expedition and ui.page!="settings":
		expedition.handle(event)
		if event is InputEventKey or event is InputEventMouseButton:get_viewport().set_input_as_handled()
		return
	ui.queue_redraw()
	if prologue.playing:
		prologue.input(self,event)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key=event.keycode
		if replay_target!="":
			if key==KEY_ESCAPE:back()
			return
		if ui.keypad!="":
			bind_key(event)
			get_viewport().set_input_as_handled()
			return
		if key==KEY_ESCAPE: back();return
		if film.playing():
			if key in [KEY_SPACE,KEY_ENTER]:film.next()
			return
		if ui.confirm_text!="":
			if key in [KEY_ENTER,KEY_KP_ENTER]:command("confirm")
			return
		if settings_key(key,event.shift_pressed):return
		if ui.page=="settings" and ui.tab==0 and display.picker:return
		if ui.state=="play" and g and not g.s.events.is_empty() and ui.page=="" and key in [KEY_1,KEY_2,KEY_3,KEY_4]:
			command("decide:"+str(key-KEY_1));return
		if key==shortcuts["flip:full"]: command("flip:full");return
		if key==shortcuts.photo: command("photo");return
		if not lens.preview.is_empty() and key in [KEY_LEFT,KEY_RIGHT] and key not in shortcuts.values():
			var now=g.s.turn
			var last=forecasts.back().at+1
			show_outlook(clampi(lens.preview.at+(-1 if key==KEY_LEFT else 1),now,last),ui.layer)
			return
		if street.active:
			if street.underground() and key in [KEY_1,KEY_2,KEY_3]:
				street.route(self,["pencil_keep","pencil_share","pencil_build"][key-KEY_1] if street.detail else "question"+str(key-KEY_1))
			elif key==shortcuts.focus:street.route(self,"alternative")
			elif key==KEY_C:street.route(self,"detail")
			elif key in [KEY_LEFT,shortcuts.move_q]:street.skip(self,-1)
			elif key in [KEY_RIGHT,shortcuts.move_e]:street.skip(self,1)
			elif key==shortcuts.overview:street.reset_angle()
			elif key==shortcuts.hud:street.route(self,"blank")
			elif key==shortcuts.toggle:street.route(self,"auto")
			elif key==shortcuts.street:street.exit(self)
			return
		if classic and key==shortcuts.street and ui.page in ["","inspect"] and (ui.state=="title" or (g!=null and (not g.s.ended or looking_back))):
			command("street")
			return
		if ui.state=="title":
			if ui.page=="intro" and key in [KEY_ENTER,KEY_KP_ENTER]:
				command("teach:resume" if practice_slot!="" else "teach:begin")
				return
			if ui.page=="credits":
				if key==KEY_SPACE:command("album:pause")
				if key==KEY_LEFT:command("album:prev")
				if key==KEY_RIGHT:command("album:next")
				return
			if ui.page.is_empty():
				if key in [KEY_UP,KEY_DOWN]:ui.move_front(-1 if key==KEY_UP else 1)
				elif key in [KEY_ENTER,KEY_KP_ENTER]:
					for item in ui.front_items():
						if ui.hover==item[1]:
							command(item[1])
							break
			return
		if not g or g.s.ended:return
		if not g.s.events.is_empty():
			if ui.page=="" and key in [KEY_1,KEY_2,KEY_3,KEY_4]:command("decide:"+str(key-KEY_1))
			return
		if can_flow() or not lens.preview.is_empty():
			if key==shortcuts.toggle:command("toggle");return
			for option in ["speed:0","speed:1","speed:4","speed:8","speed:16","speed:48"]:
				if key==shortcuts[option]:command(option);return
		if ui.page!="" and ui.blocked:return
		if routes.active and key in [KEY_ENTER,KEY_KP_ENTER]:
			command("route:confirm")
			return
		if ui.place_kind!="":
			if key in [KEY_ENTER,KEY_KP_ENTER] and ui.active_lot>=0:command("confirmplot")
			return
		for act in shortcuts:
			if key==shortcuts[act] and not act.begins_with("move_"):command(act);return
	if event is InputEventMouseMotion:
		ui.key_cursor=false
		ui.mouse=event.position
		var hit=ui.hit_at(event.position)
		var name_id=hit[1] if not hit.is_empty() else ""
		if name_id!=ui.hover and name_id!="" and not hit[3] and drag==0 and (ui.state=="title" or ui.blocked):sound.effect("hover")
		ui.hover=name_id
		if left_down and drag_intent and drag==0 and ui.mouse.distance_to(down)>=6.:
			drag=MOUSE_BUTTON_LEFT
			ui.held=""
			motion=down
			pressed_cmd=""
		if drag==MOUSE_BUTTON_LEFT:
			ui.hover=""
			if not ui.blocked and not film.playing() and not street.active:
				following=-1
				town.grab_map(motion,ui.mouse)
				motion=ui.mouse
				if practice:tutor.update(self,"pan")
			return
		if drag==MOUSE_BUTTON_RIGHT:
			if street.active:street.orbit(event.relative)
			else:town.orbit(event.relative)
		if drag==MOUSE_BUTTON_MIDDLE:
			following=-1
			town.grab_map(ui.mouse-event.relative,ui.mouse)
			if practice:tutor.update(self,"pan")
		if ui.place_kind!="" and not ui.in_panel(ui.mouse):
			var loc=town.pick(ui.mouse,true)
			ui.site_at=int(loc.trim_prefix("site_")) if loc!="" else -1
			if ui.active_lot<0:town.ghost(ui.site_at,ui.place_kind)
	elif event is InputEventMouseButton:
		ui.key_cursor=false
		var point=event.position
		ui.mouse=point
		var hit=ui.hit_at(point)
		var code=hit[1] if not hit.is_empty() else ""
		var wheel=event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]
		if not event.pressed and event.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
			if drag==event.button_index:drag=0
			return
		if street.active and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
			drag=MOUSE_BUTTON_RIGHT
			return
		if wheel and event.pressed:
			var up=event.button_index==MOUSE_BUTTON_WHEEL_UP
			if street.active:
				street.dolly(up)
				return
			if ui.page=="history" and ui.tab==4:
				command("sheet:-" if up else "sheet:+")
			elif ui.page in ["register","history","white","shortages"] or (ui.page=="council" and ui.tab==2):
				command("prev" if up else "more")
			elif not ui.in_panel(point) and ui.state=="play":
				town.dolly(point,0.861 if up else 1.164)
			return
		if event.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE] and event.pressed:
			if can_grab(point,code) and not left_down:drag=event.button_index
		if event.button_index!=MOUSE_BUTTON_LEFT: return
		if event.pressed:
			down=point
			drag_intent=can_grab(point,code)
			pressed_cmd=code
			left_down=drag==0
			ui.held=code
			return
		ui.held=""
		drag_intent=false
		if drag==MOUSE_BUTTON_LEFT:
			drag=0
			left_down=false
			return
		if not left_down:return
		left_down=false
		if pressed_cmd!=code and not classic and ui.state in ["title","settlement"]:
			hit=ui.finish_press(point,down,pressed_cmd)
			code=hit[1] if not hit.is_empty() else ""
		if drag!=0 or point.distance_to(down)>8. or code!=pressed_cmd: return
		if code!="":
			if ui.keypad!="" and not code.begins_with("bind:"):
				ui.keypad=""
				if code=="back":return
			if hit[3]:
				if hit[2]!="":ui.message(hit[2],true)
				return
			command(code)
			return
		if ui.in_panel(point) or ui.state!="play" or not ui.hud_visible or looking_back or film.playing():return
		if routes.active:
			routes.choose_ground(self,point)
			if practice:tutor.update(self)
			return
		var target=town.pick(point,ui.place_kind!="")
		if ui.place_kind!="":
			if target.begins_with("site_"): command("lot:"+target.trim_prefix("site_"))
			else:ui.message("请选择带编号的预留地块。",true)
		else:inspect(target,false)
		if practice:tutor.update(self)

func _notification(what):
	if not ready_to_play:return
	if what==NOTIFICATION_APPLICATION_FOCUS_IN and backgrounded:
		backgrounded=false
		Engine.max_fps=prefs.framerate
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if expedition:expedition.close_request();return
		if prologue.playing:prologue.leave(self,false)
		if display.end_time:close_preview(false)
		if street.active:street.exit(self)
		if film.playing():film.finish()
		if replay_target!="":back()
		looking_back=false
		command("quit")
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT,NOTIFICATION_WM_MOUSE_EXIT]:
		ui.hover=""
		ui.held=""
		if expedition:expedition.clear_hover()
		if what!=NOTIFICATION_WM_MOUSE_EXIT:ui.keypad=""
		ui.mouse=Vector2(-250,-250)
		ui.queue_redraw()
		drag=0
		left_down=false
		drag_intent=false
		if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not testing and not backgrounded:
			backgrounded=true
			Engine.max_fps=8
			if expedition:expedition.preserve_on_blur()
			stop()
			if prologue.playing and not prologue.paused:prologue.toggle()

func finish_session() -> void:
	if not ready_to_play:return
	stop()
	ready_to_play=false
	if expedition:
		expedition.release()
		expedition=null
	if prologue.playing:prologue.leave(self,false)
	speech.exit_voices()
	sound.shutdown()
	await get_tree().create_timer(0.24).timeout
	get_tree().quit()

func benchmark_image(title:String) -> void:
	var times=[]
	for j in 74:await RenderingServer.frame_post_draw
	var resolution_start=get_viewport().scaling_3d_scale
	var shadow_start=town.economical_shadows
	var start=Time.get_ticks_usec()
	var before=g.s.turn if g else -1
	for j in 210:
		if not street.active:town.goal_yaw+=0.00065
		await RenderingServer.frame_post_draw
		var stop_at=Time.get_ticks_usec()
		times.append((stop_at-start)*.001)
		start=stop_at
	var avg=times.reduce(func(a,b):return a+b,0.)/times.size()
	times.sort()
	print("AUTO SHADOW ",title," ",shadow_start," -> ",town.economical_shadows)
	print("QUALITY ",title," supported preset ",prefs.quality," auto ",prefs.adaptive," geometry scale %.3f .. %.3f"%( [resolution_start,get_viewport().scaling_3d_scale] ))
	print("BENCH ",title," ",get_window().size," shifts ",before,"..",g.s.turn if g else -1," fps %.2f mean %.2f ms p95 %.2f ms max %.2f ms VRAM %.1f MB static %.1f MB  triangles %d calls %d"%[1000./avg,avg,times[199],times.back(),Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.,Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])

func check_projection(folder:String)->bool:
	var old=Engine.max_fps
	Engine.max_fps=60
	set_meta("preview_pv",true)
	var seen={}
	var plates={}
	var sample_times=[4.,14.,21.,27.,35.,45.,53.,60.4,65.92,73.,78.,85.,95.4,102.,106.]
	var frames=0
	var latest=.0
	var worst=.0
	var drift_log=[]
	var usable=true
	var started=Time.get_ticks_msec()
	command("new")
	while prologue.playing and Time.get_ticks_msec()-started<139000:
		usable=usable and g==null and prologue.picture.visible and prologue.voices.size()==3
		frames+=1
		latest=prologue.at
		if latest>1. and latest<111. and frames%25==0:
			var drift=absf(latest-prologue.voices[0].get_playback_position())
			worst=maxf(drift,worst)
			drift_log.append(drift)
		if not sample_times.is_empty() and latest>=sample_times.front():
			var t=sample_times.pop_front()
			seen[t]=latest
			# Delay PNG compression until projection ends. The decoder and
			# the three live tracks keep their ordinary frame pacing.
			plates[t]=get_viewport().get_texture().get_image()
		await RenderingServer.frame_post_draw
	var elapsed=float(Time.get_ticks_msec()-started)/1000.
	drift_log.sort()
	if not drift_log.is_empty():
		print("SYNC | ",drift_log.size()," samples, p95 %.3f s | automatic resync "%drift_log[floori(drift_log.size()*.95)],prologue.corrections)
	for key in plates:
		if plates[key].save_png(folder+"opening_%03d.png"%roundi(key))!=OK:usable=false
	plates.clear()
	if prologue.playing:prologue.leave(self,false)
	remove_meta("preview_pv")
	Engine.max_fps=old
	usable=usable and latest>111.45 and elapsed>111.0 and elapsed<122. and worst<.33 and sample_times.is_empty()
	usable=usable and g!=null and g.s.turn==0 and clock_minutes()==0 and g.s.events==["arrival"] and not film.playing() and not running
	print("PRELUDE | frames ",frames," last %.3f movie time %.3f max drift %.3f | "%[latest,elapsed,worst],seen," | ",usable)
	open_title()
	return usable

func record_town_view(folder:String,tag:String) -> bool:
	for j in 6:await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image().save_png(folder+"town_"+tag+".png")==OK

func verify_town_book(folder:String)->Dictionary:
	# A clean opening using only normal player commands and the game's own clock.
	start_game(false)
	command("decide:0")
	stop()
	command("plan:open:water")
	var ok=await record_town_view(folder,"water")
	command("plan:go:0")
	ok=ok and ui.page=="inspect" and ui.selected=="pump"
	command("do:transfer:coal,pump")
	ok=ok and g.crew_at("pump").size()==4 and g.workers_here("pump")==3 and ui.missions.focus_step.wait
	command("page:crew:1")
	var labor=await record_town_view(folder,"workers")
	ok=ok and labor
	clear_panels()
	command("do:repair:generator")
	command("research:D2")
	command("do:course:D2")
	command("page:supply:6")
	command("do:dispatch:parts_share:70")
	var dispatch=await record_town_view(folder,"dispatch")
	ok=ok and dispatch and g.s.services.get("parts_share",0)==70 and "D1" in g.s.studies
	clear_panels()
	var train=0
	var food=0
	var check_water=false
	for at in 28:
		if g.s.turn==3:
			command("do:circuit:M")
			command("do:circuit:L")
		if g.s.turn==5:
			command("stock:coal")
			var forecast=ui.accounts.outlook
			train=forecast.get("lines",{}).get("coal",{}).get("第三夜北站卸煤",0)
			var fuel=await record_town_view(folder,"coal")
			ok=ok and fuel and train==220
			clear_panels()
		if g.s.turn==12 and g.s.events==["home"]:
			refresh(true)
			var letter=await record_town_view(folder,"home")
			ok=ok and letter
			command("decide:1")
			stop()
		if not g.step_shift():
			ok=false
			break
		if g.s.turn==1:check_water=g.workers_here("pump")==4
		g.effects.clear()
	refresh(true)
	if g.s.turn==28:
		command("old_receipt:food:9")
		food=ui.accounts.stored.get("lines",{}).get("food",{}).get("南坡首批合同粮",0)
		var old=await record_town_view(folder,"contract")
		command("tab:7")
		var fields=await record_town_view(folder,"harvest")
		command("tab:8")
		var drinking=await record_town_view(folder,"allocation")
		command("research:D2")
		var study=await record_town_view(folder,"study")
		command("register")
		var local=await record_town_view(folder,"districts")
		command("plan:open:mandates")
		var negotiation=await record_town_view(folder,"goals")
		command("building:farm")
		var preview=await record_town_view(folder,"build")
		command("building:pit")
		var mine=await record_town_view(folder,"mine")
		command("building:clinic")
		var clinic=await record_town_view(folder,"clinic")
		ok=ok and clinic and mine and old and fields and drinking and study and local and negotiation and preview
		ok=ok and check_water and food==25200 and g.s.stock.food==16800 and g.output_quote().agri.field==2900 and g.study_percent("D1")>0 and g.s.wards.size()==3
	var report="Town book | %s | shift %d | pump arrived %s | train %d coal | first contract %d food | remaining %d | farm next 12h %d | D1 %s"%["PASS" if ok else "FAIL",g.s.turn,str(check_water),train,food,g.s.stock.food,g.output_quote().agri.field,g.study_label("D1")]
	print(report)
	open_title()
	return {"ok":ok,"text":report}

func verify_build() -> void:
	# Shipping build smoke mode never reads or writes a player's save slots.
	for j in 95: await RenderingServer.frame_post_draw
	var path="user://test/scene/"
	get_viewport().get_texture().get_image().save_png(path+"title.png")
	var city_report=""
	var profiling=OS.get_cmdline_user_args().has("--benchmark-scenes")
	var scene_pass=not town.people.uniforms.is_empty() and chapters.size()==12
	scene_pass=scene_pass and prologue.available() and prologue.subtitles.size()==21 and sound.ALBUM.size()==20
	if OS.get_cmdline_user_args().has("--verify-intro"):
		var theatre=await check_projection(path)
		scene_pass=scene_pass and theatre
	var voice_seconds=.0
	var voice_faces={}
	var voice_count=0
	var voice_chamber=0
	var tracks=0
	for phrase in speech.bank:
		var item=speech.bank[phrase]
		if not ResourceLoader.exists(speech.PATH+phrase+".ogg"):continue
		voice_count+=1
		voice_seconds+=item.duration
		if phrase.begins_with("seat_"):voice_chamber+=1
		if item.has("mouth"):tracks+=1
		voice_faces[item.face]=true
	for addr in voice_faces:
		if not ResourceLoader.exists("res://assets/art/"+addr.get_slice("/",0)+".png"):scene_pass=false
	scene_pass=scene_pass and voice_count==speech.bank.size() and voice_count>=657 and voice_chamber==108 and tracks==76
	var voice_note="Dialogue | %d English performances | %.1f seconds | %d portraits | %d near performances | %d chamber lines"%[voice_count,voice_seconds,voice_faces.size(),tracks,voice_chamber]
	var rig_note=""
	if profiling:
		command("street")
		await benchmark_image("North Station")
		scene_pass=scene_pass and town.people.detailed>0 and street.active
		get_viewport().get_texture().get_image().save_png(path+"north.png")
		command("streetcam:near_0")
		for j in 34:await RenderingServer.frame_post_draw
		var worker=street.nearby.speaker
		scene_pass=scene_pass and speech.entry=="near_north_0_a" and not speech.meter.is_empty() and speech.take.stream!=null
		scene_pass=scene_pass and worker!=null and worker.visible and worker.line_time>0.
		if worker!=null:
			scene_pass=scene_pass and worker.get_bone_count()==worker.Articulation.COUNT
			scene_pass=scene_pass and worker.head_mesh!=null and worker.head_mesh.mesh!=null and worker.head_mesh.mesh.get_surface_count()==2
			scene_pass=scene_pass and worker.body_mesh.mesh.get_meta("articulated",false)
			rig_note="Resident | %d controls, %d deformation helpers | %d stations | %d interactive views"%[worker.Articulation.BASE,worker.get_bone_count()-worker.Articulation.BASE,street.nearby.LINES.size(),street.nearby.LINES.values().reduce(func(amount,rows):return amount+rows.size(),0)]
		get_viewport().get_texture().get_image().save_png(path+"resident.png")
		command("streetcam:saloon")
		command("streetcam:alternative")
		await benchmark_image("Passenger Coach")
		if town.rooms.cast:
			print("Cabin visible ",town.rooms.cast.visible_count," near ",town.rooms.cast.near_count," middle ",town.rooms.cast.middle_count," platform near ",town.people.detailed)
		scene_pass=scene_pass and town.rooms.cast!=null and town.rooms.cast.visible_count>0
		get_viewport().get_texture().get_image().save_png(path+"saloon.png")
		command("streetcam:interior")
		for j in 42:await RenderingServer.frame_post_draw
		scene_pass=scene_pass and town.rooms.home.visible and not town.buildings.house.visible
		get_viewport().get_texture().get_image().save_png(path+"inside.png")
		command("streetcam:seventh")
		await benchmark_image("Seventh City")
		scene_pass=scene_pass and street.underground() and town.rooms.below.visible and town.rooms.below.actors.actors.size()==3
		scene_pass=scene_pass and town.rooms.below.machine.values==Vector2i(2600,2600) and sound.current=="cup"
		get_viewport().get_texture().get_image().save_png(path+"seventh.png")
		command("streetcam:detail")
		command("streetcam:pencil_share")
		for j in 65:await RenderingServer.frame_post_draw
		scene_pass=scene_pass and town.rooms.below.machine.values==Vector2i(2600,2480) and street.visit.real.free==0 and street.visit.reading.free==24
		get_viewport().get_texture().get_image().save_png(path+"meter.png")
		command("streetcam:exit")
		scene_pass=scene_pass and not street.active and town.sun.visible and town.cam.far>500.
		command("new")
		for j in 47:await RenderingServer.frame_post_draw
		scene_pass=scene_pass and ui.event_lines>0 and ui.event_lines<=ui.event_room
		get_viewport().get_texture().get_image().save_png(path+"handover.png")
		command("decide:0")
		stop()
		var pump_foreman=g.crew_at("pump").front()
		command("follow:"+str(pump_foreman.uid))
		command("toggle")
		for i in 72:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"pumping.png")
		stop()
		command("unfollow")
		command("do:transfer:coal,pump")
		var moving=g.crew_at("pump").back()
		var journey=moving.eta-g.time_now()
		var prior=g.s.stock.water
		command("speed:1")
		flow(.31)
		stop()
		var traveling=g.at_work("water")==3 and not moving.trip.is_empty() and g.s.stock.water<prior and g.s.turn==0
		command("follow:"+str(moving.uid))
		command("toggle")
		for i in 94:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"footpath.png")
		stop()
		command("unfollow")
		command("speed:1")
		flow(1.)
		stop()
		var on_site=g.at_work("water")==4 and moving.trip.is_empty()
		command("roads")
		command("route:pin_grid")
		command("route:pin_pump")
		for j in 47:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"plans.png")
		command("route:confirm")
		command("speed:4")
		flow(1.25)
		stop()
		var pavement=g.s.live.paved
		command("do:repair:generator")
		command("speed:4")
		flow(6.4)
		stop()
		var power=g.fixed("generator")
		town.focus("north",false,68.)
		town.goal_yaw=.34
		town.goal_pitch=.632
		town.move_camera(0.,true)
		ui.hud_visible=false
		for j in 65:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"station_day.png")
		command("do:circuit:M")
		command("do:circuit:L")
		command("speed:4")
		flow(2.12)
		stop()
		for j in 85:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"station_lit.png")
		ui.hud_visible=true
		command("mapview:wind")
		await benchmark_image("Wind Field")
		scene_pass=scene_pass and lens.quiver.visible and lens.arrows.instance_count>600
		get_viewport().get_texture().get_image().save_png(path+"wind.png")
		var before_map=hash(g.s)
		command("page:forecast")
		for j in 6:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"bulletin.png")
		var test_time=g.s.turn+2
		command("chart:"+str(test_time)+":wind")
		for j in 18:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"outlook.png")
		var fixed_time=not running and lens.preview.get("at",-1)==test_time and lens.quiver.visible and forecasts.size()==7
		command("mapview:heat")
		for j in 8:await RenderingServer.frame_post_draw
		fixed_time=fixed_time and not lens.preview.get("hot",{}).is_empty()
		command("back")
		for j in 3:await RenderingServer.frame_post_draw
		var same_state=before_map==hash(g.s) and lens.preview.is_empty() and lens.wind_at==-1 and lens.visible_mode=="heat"
		print("FORECAST | seven days | preview ",fixed_time," unchanged ",same_state)
		scene_pass=scene_pass and fixed_time and same_state
		command("mapview:temp")
		for j in 11:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"temperature.png")
		command("mapview:heat")
		town.goal_yaw+=PI*.5
		town.move_camera(0.,true)
		for j in 22:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"heating.png")
		command("heat")
		town.overview(true)
		city_report="Town | walk %d min, en route %s, arrived %s, planks %d m, generator %s, station %s, time %s"%[journey,str(traveling),str(on_site),pavement,str(power),str("L" in g.s.grid),dial()]
		print(city_report)
		scene_pass=scene_pass and traveling and on_site and pavement>0 and power and "L" in g.s.grid
		command("speed:16")
		await benchmark_image("First Summer")
		scene_pass=scene_pass and g.s.turn>2
		stop()
		town.goal_target=Vector3(-16.,3.6,-55.0)
		town.goal_zoom=67.
		town.goal_yaw=.746
		town.goal_pitch=.55
		town.move_camera(0.,true)
		command("place:pit")
		for j in 47:await RenderingServer.frame_post_draw
		command("lot:17")
		for j in 8:await RenderingServer.frame_post_draw
		scene_pass=scene_pass and ui.active_lot==17
		get_viewport().get_texture().get_image().save_png(path+"lot.png")
		open_title()
	command("lesson")
	command("decide:1")
	if OS.get_cmdline_user_args().has("--verify-forecast"):
		var before_voice=hash(g.s)
		command("chart:3:heat")
		var control=Rect2()
		for j in 154:
			await RenderingServer.frame_post_draw
			if speech.active.is_empty() or speech.position<.39:continue
			for region in ui.hit_boxes:
				if region[1]=="hear:stop":control=region[0]
			if control.has_area():break
		var caption=ui.survey.broadcast_bounds(ui)
		var chooser=ui.survey.timeline_bounds(ui)
		var clear=control.has_area() and caption.encloses(control) and not caption.grow(9.).intersects(chooser)
		get_viewport().get_texture().get_image().save_png(path+"forecast_voice.png")
		command("hear:stop")
		for j in 4:await RenderingServer.frame_post_draw
		var stays=speech.active.is_empty() and lens.preview.get("at",-1)==3 and lens.preview.get("hot",{}).get("gap",0)==4 and not is_moving()
		command("back")
		command("layer:heat")
		command("page:lesson")
		var unaltered=before_voice==hash(g.s) and lens.preview.is_empty() and ui.estimate.hot.gap==0
		print("FORECAST VOICE | separated ",clear," selector preserved ",stays," town unchanged ",unaltered)
		scene_pass=scene_pass and clear and stays and unaltered
	command("step")
	command("do:circuit:M")
	command("do:circuit:L")
	command("step")
	for j in 63: await RenderingServer.frame_post_draw
	var valid=scene_pass and g.s.turn==2 and g.s.stock.coal==19 and g.s.stock.water==0 and g.s.stock.parts==1
	get_viewport().get_texture().get_image().save_png(path+"station.png")
	var teaching=g.s.stock.duplicate()
	open_title()
	var town_record=""
	if OS.get_cmdline_user_args().has("--verify-town"):
		var receipt=await verify_town_book(path)
		town_record=receipt.text
		valid=valid and receipt.ok
	var water_build=OS.get_cmdline_user_args().has("--verify-water")
	var water_receipt=""
	if water_build:
		command("page:chapters")
		begin_excerpt("aqueduct")
		while replay_target!="":replay_part()
		valid=valid and g!=null and g.s.turn==2976
		if valid:
			command("do:agenda:share")
			command("decide:1")
			command("do:permit")
			for j in 60:
				if j==24:command("do:pilot::24")
				if not advance(false):valid=false;break
			refresh(true)
			for j in 24:await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(path+"withdraw.png")
			valid=valid and g.s.turn==3036 and g.s.events==["withdraw"] and g.quota_data().gap==3 and g.s.seventh_moved==24
			var before=g.served_population()
			command("decide:2")
			command("do:agenda:filter")
			var after=g.served_population()
			valid=valid and after==before+3 and g.quota_data().gap==0 and g.quota_data().daily==2615
			var records=0
			for ix in g.s.transcripts:
				if g.s.transcripts[ix].key=="water_turn":
					records=g.s.transcripts[ix].get("post",[]).size()
					command("post:"+ix)
					break
			valid=valid and records==3
			for j in 9:await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(path+"postmark.png")
			water_receipt="Water terms | 24 moved | coverage %d -> %d | %d letters | daily %d"%[before,after,records,g.quota_data().daily]
			print(water_receipt)
		open_title()
	command("page:chapters")
	begin_excerpt("seven")
	for i in 680:
		if replay_target.is_empty():break
		await get_tree().process_frame
	valid=valid and g!=null and g.s.turn==14402 and g.s.events==["seven"]
	get_viewport().get_texture().get_image().save_png(path+"seven.png")
	if valid:
		command("decide:1")
		if profiling:
			command("speed:16")
			await benchmark_image("Final storm")
			stop()
			get_viewport().get_texture().get_image().save_png(path+"storm.png")
		# Walk the last seven nights and spring with policies left in place.
		var remaining=222
		while not g.s.ended and remaining>0:
			if not g.s.events.is_empty():
				var tag=g.s.events[0]
				var index=0
				while index<g.event_card()[4].size() and g.condition(tag,index)!="":index+=1
				if index>=g.event_card()[4].size():break
				g.action("choose","",index)
			else:
				if not g.step_shift():break
			remaining-=1
		g.effects.clear()
		refresh(true)
		end_scene()
		valid=valid and g.s.turn==14600 and "科技胜利" in g.s.wins
		film.begin(self,"finish",true)
		film.next()
		film.at=3.1
		for j in 11: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"farewell.png")
		film.finish()
		for j in 6: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path+"ending.png")
	# Check dynamically referenced resources in the exported PCK, including
	# residents who were not on screen in the timed sequence. Keep these
	# loads outside the recorded performance windows and the normal game.
	var asset_report=""
	if profiling and town.rooms.cast and town.rooms.below:
		var faces={}
		var clothes={}
		for row in town.people.DUTY:
			faces[row[0]]=true
			clothes[row[0]]=true
		for item in town.people.STAFF.values():faces[item[0]]=true
		for row in town.rooms.cast.cast:
			faces[row.body.portrait_id]=true
			clothes[row.body.costume]=true
		for body in town.rooms.below.actors.actors:
			faces[body.portrait_id]=true
			clothes[body.costume]=true
		var baked_heads=0
		var baked_coats=0
		for tag in faces:
			for lod in 2:
				var mesh=load("res://world/people/heads/"+tag+"_"+str(lod)+".res") as ArrayMesh
				if mesh and mesh.get_surface_count()==2 and mesh.has_meta("breath_origin") and mesh.get_meta("skin_triangles",0)>0:
					baked_heads+=1
		for tag in clothes:
			for lod in 3:
				var coat=load("res://world/people/"+tag+"_"+str(lod)+".res") as ArrayMesh
				if coat and coat.get_surface_count()>0 and coat.has_meta("articulated") and coat.get_meta("articulated")== (lod<2):baked_coats+=1
		valid=valid and faces.size()==26 and clothes.size()==19 and baked_heads==52 and baked_coats==57
		asset_report="Cast %d faces / %d meshes | %d costumes / %d meshes | campaign shift %d"%[faces.size(),baked_heads,clothes.size(),baked_coats,g.s.turn if g else -1]
	var record=FileAccess.open(path+"verification.txt",FileAccess.WRITE)
	record.store_line("EXTREMUM %s | %s | %s | %s | Episodes %d | %s"%[Engine.get_version_info().string,"PASS" if valid else "FAIL",get_viewport().get_visible_rect().size,teaching,chapters.size(),str(g.s.wins) if g else "none"])
	record.store_line("Baked meshes %d base + %d near | %d loaded street LOD meshes | %d locations | %d coach passengers"%[town.lib.cached_primary,town.lib.cached_near,town.people.uniforms.size(),street.IDS.size(),town.rooms.cast.cast.size() if town.rooms.cast else 0])
	record.store_line(voice_note)
	if city_report!="":record.store_line(city_report)
	if town_record!="":record.store_line(town_record)
	if rig_note!="":record.store_line(rig_note)
	if asset_report!="":record.store_line(asset_report)
	if water_build:record.store_line(water_receipt)
	if profiling:record.store_line("Underground desk | %d actors | %d local camera views | water meter %s | %d music tracks"%[town.rooms.below.actors.actors.size(),town.rooms.below.STUDIES.size()+2,str(town.rooms.below.machine.values),sound.ALBUM.size()])
	record.close()
	finish_session()
func rewind_from(pos:int) -> void:
	if not g or ui.lesson or replay_target!="" or not g.s.get("replayable",false):return
	var record=g.s.transcripts.get(str(pos),{})
	var count=int(record.get("at_input",-1))
	if count<0 or count>=g.s.command_log.size():return
	stop()
	rewind_record={"at":g.s.decisions[pos][0],"key":record.key,"inputs":g.s.command_log.slice(0,count),"number":pos}
	replay_target="rewind"
	replaying=Campaign.new()
	replaying.start(g.s.seed,g.s.difficulty)
	replaying.legacy_water_replay=g.s.choices.get("water_turn",-1)==1 and not g.s.notes.has("claim_day")
	replay_index=0
	replay_ratio=0.
	sound.effect("telegraph")

func begin_excerpt(id:String) -> void:
	if not chapters.has(id) or replay_target!="": return
	replay_target=id
	replaying=Campaign.new()
	replaying.start(int(chapters[id].seed),int(chapters[id].difficulty))
	replay_index=0
	replay_ratio=0.0
	sound.effect("telegraph")

func replay_part() -> void:
	if not replaying or replay_target.is_empty():return
	var record=rewind_record if replay_target=="rewind" else chapters[replay_target]
	var target=int(record.at)
	var inputs=record.inputs
	var deadline=Time.get_ticks_usec()+12000
	while Time.get_ticks_usec()<deadline:
		var now=replaying.s.turn
		while replay_index<inputs.size() and int(inputs[replay_index][0])==now:
			var op=inputs[replay_index]
			var failure=replaying.replay_order(op)
			if failure!="":
				ui.message("第 %d 班无法还原。"%now+failure,true)
				replaying=null
				replay_target=""
				return
			replay_index+=1
		if now==target and replay_index==inputs.size():
			var key=replay_target
			var handoff=replaying.s
			replaying=null
			replay_target=""
			if key=="rewind":
				rewind_record={}
				if handoff.events.is_empty() or handoff.events[0]!=record.key or handoff.decisions.size()!=record.number:
					ui.message("回溯的事件与记录对不上。已保留现在的战役。",true)
					return
				var problem=arc.save_slot("origin",g.s)
				if problem!="":
					ui.message(problem,true)
					return
				headings()
				start_game(false,handoff)
				return
			excerpt=key
			arc=Store.new(base_dir+"chapters/")
			headings()
			start_game(false,handoff)
			if key=="summit":open_page("summit","",1)
			elif key=="aqueduct":open_page("summit","",0)
			elif key=="seven":
				town.set_train("heat",true,false)
			return
		if now>=target or not replaying.step_shift():
			ui.message("这个预设和现行规则不兼容，已停止还原。",true)
			replay_target=""
			replaying=null
			return
		replaying.effects.clear()
		replay_ratio=float(now+1)/maxi(1,target)
