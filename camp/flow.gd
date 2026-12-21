extends RefCounted
## Scene services for the new opening. No time advances while a letter,
## the station tour, an exit prompt or a settings screen is being read.
const R=preload("res://camp/rules.gd")
const Game=preload("res://camp/roadbook.gd")
const World=preload("res://camp/valley.gd")
const Interface=preload("res://camp/interface.gd")
const MINUTES_PER_SECOND=3.0

var host
var book
var chart=preload("res://camp/cartographer.gd").new()
var desk=""
var archive_focus=""
var old_order=[]
var final_look=false
var old_city=[]
var game=Game.new()
var world
var hud
var weather
var s
var speech
var lines={}
var queue=[]
var voice_clock=0.
var voice_length=0.
var voice_name=""
var cue=""
var auto_tour=false
var return_tour=false
var next_shot=false
var old_positions=[]
var menu=""
var sheet=""
var dialog={}
var speed=0.
var last_speed=1.
var left=0.
var real_seconds=0.
var cadence=0.
var last_auto=-1
var waiting_for=""
var hidden=false
var folded=false
var tool=""
var lens=""
var kind=""
var angle=0
var pointed=""
var focus=""
var anchor=Vector2.ZERO
var moving_from=Vector2.ZERO
var drag=""
var button_down=0
var press=""
var dragged=false
var message_lock=0.
var candidates=[]
var rank=2
var line_start=R.NONE
var end_cell=R.NONE
var ready=false
var plan={}
var last_proposal=[]
var toast_text=""
var toast_time=0.
var toast_bad=false
var live=true
var active_settings=false
var offset_voice=0.
var keep_tempo=false
var moon=false
var motion_keys={}
var regional_only=false
var last_rail_call=-100.
var last_radio_call=-100.
var last_light_change=-100.
var started=false

func begin(owner,archive,snapshot:Dictionary):
	host=owner
	book=archive
	host.ui.state="settlement"
	host.ui.page_to("")
	host.ui.confirm_text=""
	host.ui.hud_visible=false
	host.ui.kinetics.wipe()
	host.ui.visible=false
	host.speech.reset()
	host.menus.clear()
	host.g=null
	if snapshot.size():game.resume(snapshot)
	else:
		game.start()
		game.s.coach=host.prefs.hints
	s=game.s
	if book.branch!="":s.coach=host.prefs.hints
	else:host.prefs.hints=s.coach
	last_auto=s.time
	speech=AudioStreamPlayer.new()
	speech.name="Stationmaster"
	host.add_child(speech)
	var script_path="res://data/arrival.json"
	if FileAccess.file_exists(script_path):
		var guide=JSON.parse_string(FileAccess.get_file_as_string(script_path))
		if guide is Dictionary:lines=guide
	world=World.new()
	host.town.add_child(world)
	world.session=self
	world.install(game,host.town)
	weather=preload("res://camp/weather.gd").new()
	host.ui.get_parent().add_child(weather)
	weather.install(game,host.town.cam)
	hud=Interface.new()
	hud.name="ControlDesk"
	hud.connect_session(self)
	host.ui.get_parent().add_child(hud)
	hud.mouse=host.ui.mouse
	host.sound.start_theme("valley")
	moon=not game.is_day()
	if in_tour():tell(R.TOUR[s.tour][0],true)
	else:
		world.overview(true)
		var back=s.get("camera",[])
		if back.size()==4:
			var t=host.town
			t.goal_target=back[0]
			t.goal_yaw=back[1]
			t.goal_pitch=back[2]
			t.goal_zoom=back[3]
			world.camera(0.,true)
		var position=s.get("regional_view",{})
		if position.size() and not s.ended and (position.id=="" or game.known_trail(position.id)):
			chart.start(host,game,hud.size,host.prefs.still,position.id)
			chart.legend=position.mode
			chart.page=position.sheet
			chart.target=position.point
			chart.aim=chart.limit_scale(position.zoom)
			chart.clamp_focus()
			chart.center=chart.target
			chart.zoom=chart.aim
			chart.moved=true
			chart.visuals(0.,true)
		if s.messages.size():report_call(s.messages[0])
		elif snapshot.size():show_note(book.problem if book.problem!="" else "已回到 "+R.date(s.time)+"。按 "+key("toggle")+" 继续。",book.problem!="")
	started=true
	hud.queue_redraw()

func release():
	if not live:return
	live=false
	host.sound.speaking=0.
	speech.stop()
	speech.stream=null
	speech.queue_free()
	hud.hide()
	weather.hide()
	weather.queue_free()
	hud.a=null
	hud.queue_free()
	chart.release()
	if regional_only:host.town.show()
	world.release()
	world.queue_free()
	host.ui.visible=true
	host.ui.hud_visible=true
	host.ui.keypad=""
	host.ui.hover=""
	host.ui.held=""
	host.ui.key_cursor=false
	host.ui.hit_boxes.clear()
	host.ui.queue_redraw()

func key(id:String)->String:
	return host.keyname(id)

func in_tour()->bool:
	return s.tour<R.TOUR.size()

func locked()->bool:
	return in_tour() or s.messages.size()>0 or menu!="" or not dialog.is_empty() or active_settings

func quiet_notes()->bool:
	return (not toast_bad and locked()) or not dialog.is_empty()

func show_note(note:String,bad:=false,hold_sec:=3.75):
	if note=="":return
	toast_text=note
	toast_time=hold_sec
	toast_bad=bad
	if bad:host.sound.effect("alert")

func captions()->int:
	return int(host.prefs.captions)

func transcript(name:String,needed:=false)->String:
	if not lines.has(name):return ""
	if not needed and captions()==0:return ""
	return lines[name][1 if captions()==2 else 0]

func silence(clear_all:=false):
	speech.stop()
	voice_name=""
	voice_clock=0.
	voice_length=0.
	cue=""
	if clear_all:queue.clear()

func tell(name:String,story:=false):
	silence()
	voice_name=name
	if not story:cue=name
	elif s.tour<3:world.residents.begin_words(name)
	var file=("res://assets/dialogue/" if name in host.speech.bank else "res://assets/valley/")+name+".ogg"
	var limit=clampf(float(transcript(name,story).length())/(16. if captions()==2 else 5.7),2.6,10.5)
	voice_length=limit
	if ResourceLoader.exists(file):
		speech.stream=load(file)
		voice_length=maxf(limit,speech.stream.get_length()+.42)
		speech.volume_db=host.sound.level("voice")
		if story or host.prefs.calls:speech.play()
	offset_voice=real_seconds

func relevant(name:String)->bool:
	match name:
		"planks":return game.count_kind("house")+game.staged("house")==0
		"water":return s.time-s.spoken.get(name,s.time)<150
		"pipes":return game.first_cold_home()!="" and not game.staged("pipe")
		"dusk":return s.time<R.DUSK
		"night":return game.beds<s.population and s.time<R.DAWN
		"safe":return game.beds>=s.population and s.time<R.DAWN
		"firstheat":return s.time-s.spoken.get(name,s.time)<230
		"morning","cold":return s.made==0 and s.time<R.DAWN+225
		"emergency":return s.store.water<6
		"stalled":return s.store.coal<2
		"repair":return not s.made
		"trail":return s.survey.is_empty() and not s.explored.has("lodge")
	return true

func next_line():
	while not queue.is_empty():
		var name=queue.pop_front()
		if relevant(name):
			tell(name)
			return

func enqueue(name:String):
	if not host.prefs.calls or name in queue or voice_name==name or not relevant(name):return
	if name=="return" and voice_name in ["emergency","stalled"]:
		queue.push_front(name)
		return
	if name in ["emergency","stalled","morning","cold","return","safe","night","repair","parts"]:
		queue.clear()
		if not in_tour():silence()
	if not voice_name.is_empty():queue.append(name)
	else:tell(name)

func civic_voice(name:String,interrupt:=true):
	if not host.prefs.calls or name not in host.speech.bank:return
	var pick=host.speech.bank[name]
	lines[name]=[pick.text,pick.en]
	if interrupt:silence(true)
	enqueue(name)

func speaker_name()->String:
	if cue in host.speech.bank:return host.speech.bank[cue].role
	return "钟远航    ·    北站"

func telegram_voice(name:String,gap:=18.):
	if real_seconds-last_radio_call<gap or not voice_name.is_empty() or locked() or desk!="":return
	last_radio_call=real_seconds
	civic_voice(name,false)

func chapter_sound(tag:String):
	match tag:
		"closed":
			host.sound.track("edict",true,31.)
			civic_voice("film_closure_0")
			civic_voice("film_closure_1",false)
			civic_voice("film_closure_2",false)
		"branches":host.sound.track("council",true,15.)
		"seal":host.sound.track("winter",true,31.);civic_voice("film_pole_0")
		"peak":
			host.sound.track("pole",true,21.)
			civic_voice("film_pole_1")
			if game.operating_geo:civic_voice("film_seven_geo",false)
			elif game.c.train:civic_voice("film_seven_heat",false)
		"thaw":
			host.sound.track("thaw",true,20.)
			civic_voice("film_spring_0")
		"final":
			host.sound.track("thaw" if game.c.victory.size() else "lost",true,52.)
			silence(true)
			if "科技胜利" in game.c.victory:civic_voice("film_geo" if game.operating_geo else "film_rail",false)
			if "外交胜利" in game.c.victory:civic_voice("film_seats",false)
			if "征服胜利" in game.c.victory:civic_voice("film_control",false)

func report_call(name:String):
	if name=="dawn":enqueue("cold" if s.first.chill else "morning")

func voice_tick(dt:float):
	speech.stream_paused=active_settings or not dialog.is_empty() or menu!=""
	if not speech.stream_paused:
		voice_clock+=dt
		if in_tour():
			if auto_tour and voice_clock>=voice_length+.6 and not speech.playing:walk_tour(s.tour+1)
		elif voice_length>0 and (voice_clock>voice_length and not speech.playing or voice_clock>voice_length+1.25):
			silence()
			next_line()
	host.sound.speaking=lerpf(host.sound.speaking,1. if speech.playing and not speech.stream_paused else .0,1.-exp(-dt*7.))
	speech.volume_db=host.sound.level("voice")

func walk_tour(index:int):
	var cut=index!=s.tour and (index in [0,1,2] or s.tour in [0,1])
	if cut:host.optics.overlap(.411)
	if index>=R.TOUR.size():
		silence(true)
		s.tour=R.TOUR.size()
		if return_tour and old_positions.size()==4:
			var t=host.town
			t.goal_target=old_positions[0];t.goal_yaw=old_positions[1]
			t.goal_pitch=old_positions[2];t.goal_zoom=old_positions[3]
			old_positions=[]
		else:
			world.overview()
			if not host.prefs.hints:show_note("按 "+key("page:guide")+" 查看老站长的交代。按 "+key("toggle")+" 继续时间。")
			save_progress("auto")
		return_tour=false
		if cut:world.camera(.0,true)
		pause_clock()
	else:
		s.tour=clampi(index,0,R.TOUR.size()-1)
		world.tour_at(s.tour,host.prefs.still or cut)
		tell(R.TOUR[s.tour][0],true)
	hud.hit_boxes.clear()
	hud.held=""
	hud.queue_redraw()

func review_station():
	var t=host.town
	old_positions=[t.goal_target,t.goal_yaw,t.goal_pitch,t.goal_zoom]
	pause_clock()
	silence(true)
	return_tour=true
	walk_tour(0)

func settle_elapsed():
	if not live or not started or s.ended or s.messages.size() or in_tour():return
	if game.c.get("accounted",s.time)>=s.time:return
	# Long-mode batches may be part way through a shift. Post the elapsed
	# work now, before showing frozen stocks or pricing the next order.
	game.flush_clock()
	read_changes()
	hud.queue_redraw()

func pause_clock():
	var was_running=speed>0.
	if was_running:last_speed=speed
	speed=0.
	if was_running:settle_elapsed()

func change_speed(value:float):
	if locked() or s.ended:return
	speed=value if value>0. else .5
	last_speed=speed
	if hidden:hidden=false

func toggle_clock():
	if locked():return
	if speed>0.:pause_clock()
	else:change_speed(last_speed)

func save_progress(slot:String)->bool:
	if s.ended and slot!="final":return false
	var t=host.town
	if not in_tour():
		s.camera=[t.goal_target,t.goal_yaw,t.goal_pitch,t.goal_zoom]
		s.regional_view={"id":chart.selected,"mode":chart.legend,"sheet":chart.page,"point":chart.target,"zoom":chart.aim} if chart.active and not s.ended else {}
	if return_tour:
		s.camera=old_positions.duplicate()
		var cache=s.duplicate()
		cache.tour=R.TOUR.size()
		if book.put(slot,cache):return true
	elif book.put(slot,s):return true
	if book.problem!="":show_note(book.problem,true,6.5)
	return false

func preserve_on_blur():
	pause_clock()
	# Keep the last committed state even on an OS battery alert. A second
	# focus event at the same time must not cycle both automatic copies.
	if not live or not started or in_tour() or s.ended or s.time<=last_auto:return
	if save_progress("auto"):last_auto=s.time

func do_save():
	if s.ended:return
	settle_elapsed()
	if save_progress("manual"):
		menu=""
		pause_clock()
		show_note("进度已保存。    "+R.date(s.time))
		host.sound.effect("done")

func read_changes():
	if game.changes.is_empty():return
	var save_points=[]
	var planned=0
	for change in game.changes:
		match change[0]:
			"news":
				if change.size()>3 and change[3]:show_note(change[1],false,4.15)
			"talk":
				if change[1]=="water":host.sound.effect("enamel")
				if change[1]=="firstheat":host.sound.effect("steam")
				enqueue(change[1])
			"event":
				var id=change[1]
				pause_clock()
				cancel_pointer()
				message_lock=.24
				hidden=false
				toast_time=.0
				hud.hit_boxes.clear()
				if id=="failure":
					silence(true)
					host.sound.track("lost",true,10.)
				elif id.begins_with("control:"):
					var place=id.get_slice(":",1)
					if place in R.A.CITIES:civic_voice("film_gate_notice_0")
					elif place=="south":civic_voice("reply_signed_1")
					else:host.sound.effect("paper")
				elif id.begins_with("signal:"):
					if voice_name.begins_with("news_dispatch_"):silence(true)
					host.sound.effect("paper")
				elif id=="dawn":host.sound.effect("bell")
				elif id=="arrival_done":host.sound.cue("light")
				elif id in ["closed","branches","seal","peak","thaw","final"]:chapter_sound(id)
				else:host.sound.effect("paper")
			"complete":
				hud.finish_signal(change[1],change[2],change[3])
				host.sound.effect("done")
				if change[2]=="mill":host.sound.track("forge",true,9.)
				elif change[2]=="plant":telegram_voice("news_power_0")
				elif change[2]=="pump":telegram_voice("news_pump_0")
			"planned":
				hud.order_signal(change[1],"assign",minf(.48,planned*.052))
				if planned==0:host.sound.effect("build")
				planned+=1
			"first_box":
				hud.order_signal(game.live_id("mill"),"delivery")
				host.sound.effect("power")
			"save":save_points.append(change[1])
			"alarm":
				if speed>0:pause_clock()
				show_note(change[2],true,6.8)
			"train","freight":
				if not locked() and real_seconds-last_rail_call>(6. if change[0]=="train" else 17.):
					host.sound.effect("whistle")
					last_rail_call=real_seconds
				if change[0]=="train" and not (game.c.long_mode and speed>=4.):telegram_voice("film_farewell_0",35.)
				world.signal_service(change[0])
			"march":
				host.sound.track("explore",true,8.)
			"statute":
				host.sound.effect("bell")
				civic_voice("repeal_"+change[1].to_lower()+"_"+str(maxi(0,change[3]-1)) if change[2]==0 else "law_"+change[1].to_lower()+"_"+str(change[2]-1))
			"discovery":
				host.sound.effect("done")
				telegram_voice("news_research_"+str(game.c.tech.size()%3),28.)
			"treaty":host.sound.effect("done")
			"dispatch":telegram_voice("news_dispatch_"+str(change[1]%2),12.)
			"grant":
				if change[1]=="seventh":civic_voice("film_water_turn_0")
			"season_start":
				if change[1]<20 and change[2] in [0,2,3]:
					var set_id={0:"summer",2:"winter",3:"spring"}[change[2]]
					telegram_voice("news_"+set_id+"_"+str(change[1]%(3 if change[2]==2 else 2)),50.)
	game.changes.clear()
	for slot in save_points:
		save_progress(slot)
		last_auto=s.time

func animate_input(dt:float):
	if locked():return
	var axis=Vector2(Input.get_axis("move_a","move_d"),Input.get_axis("move_w","move_s"))
	if chart.active:
		if axis.length_squared()>.01:chart.by(-axis.normalized()*dt*518.)
		return
	if desk!="":return
	if axis.length_squared()>.01:host.town.pan(axis.normalized()*dt*385.)
	host.town.goal_yaw+=Input.get_axis("move_q","move_e")*dt*1.31

func run_clock(delta:float):
	if speed<=0 or locked():return
	left+=minf(delta,.34)*speed*MINUTES_PER_SECOND*(20. if s.complete and game.c.long_mode else 1.)
	var n=floori(left)
	if n<=0:return
	left-=n
	var advanced=0
	# Flush at the exact minute of each clock checkpoint, even at 48x.
	while advanced<n:
		var passed=game.advance(n-advanced,true)
		if passed<=0:break
		advanced+=passed
		if game.changes.size():read_changes()
		if speed<=0 or locked():break
	if advanced<n:left=0.
	if moon==game.is_day():
		moon=not game.is_day()
		var immediate=not (s.complete and game.c.long_mode) and real_seconds-last_light_change>50. and host.sound.pinned<=0. and not locked()
		host.sound.ambient_theme("winter" if moon else "valley",immediate)
		if immediate:last_light_change=real_seconds
	read_changes()
	if s.time-last_auto>=(40320 if game.c.long_mode else 1440 if s.complete else 240) and not locked() and not s.ended:
		save_progress("auto")
		last_auto=s.time

func update(dt_raw:float):
	if not live:return
	var dt=minf(.125,dt_raw)
	real_seconds+=dt
	message_lock=maxf(.0,message_lock-dt_raw)
	if not locked() or toast_bad:toast_time=maxf(.0,toast_time-dt_raw)
	active_settings=host.ui.page=="settings"
	if host.ui.visible!=active_settings:
		host.ui.visible=active_settings
		hud.visible=not active_settings
		host.town.visible=not active_settings
		if not active_settings:
			hud.mouse=host.ui.mouse
			host.ui.kinetics.wipe()
			host.ui.hit_boxes.clear()
			hud.hit_boxes.clear()
			hud.queue_redraw()
	if not active_settings:
		if not host.testing and not host.backgrounded:host.town.budget_frame(dt_raw,host.prefs.adaptive)
		animate_input(dt)
		run_clock(dt_raw)
		world.aiming=not hidden and tool in ["placing","pipes","roads"]
		world.craft.ghost_aim=not hidden and tool=="placing" and not plan.is_empty()
		world.site_selected=focus
		var film_position=voice_clock
		if speech.playing and not speech.stream_paused and not host.testing:film_position=maxf(0.,speech.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())
		world.residents.voice_position=film_position if in_tour() else -1.
		# A regional view owns its own viewport. Its simulation still runs,
		# but there is no reason to draw several million hidden city triangles.
		var show_chart=chart.active
		if regional_only!=show_chart or host.town.visible==show_chart:
			regional_only=show_chart
			host.town.visible=not regional_only
			if not regional_only:world.cycle(0.,0.,true)
		if not regional_only:world.cycle(dt,0. if locked() else speed)
		post_camera()
		if chart.active:
			chart.still=host.prefs.still
			chart.resize(hud.size)
			chart.visuals(dt)
		weather.tick(("coal" if tool=="placing" and kind=="pit" else lens) if not in_tour() and not hidden and not chart.active and desk=="" else "",dt,host.prefs.still)
		hud.update(dt)
	else:
		host.speech.step(dt)
		host.ui.update_hud(dt)
	voice_tick(dt)
	host.sound.cycle(dt,host.town,false,locked() and not in_tour(),speed==0. and not in_tour())

func cancel_pointer():
	drag=""
	press=""
	button_down=0
	dragged=false
	if hud!=null:hud.held=""

func post_camera():
	pass
