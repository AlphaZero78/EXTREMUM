extends Node
## The voice track lives entirely outside campaign state. Only committed
## decisions and live performances may enqueue sound. No polling of history.
const PATH="res://assets/dialogue/"
const GUIDE="res://data/speech.json"
const MENTOR={"邵璧":"","江海川":"male","李珺":"water","方映雪":"relief","徐行舟":"man","邹文嘉":"sub"}
const SHELVES=["法案传令","散会以后","九席意见","街景交谈","接待大厅","战役来信","决定回话","旁白广播","日常呼声"]
var shelves=[[],[],[],[],[],[],[],[],[]]
var shelf=0
var selected_id=""
const EXAMPLES=["law_l01_1","law_l04_0","law_l10_0","edict_night","repeal_l04_0","film_closure_1","near_saloon_0_a","water_stamp"]
const EXAMPLE_NAMES=["暖房证","学徒工资","整户抽签","增开夜班","废止法案","满员广播","隔窗告别","接收回执"]
var cues=preload("res://world/voice_cues.gd").new()
var app
var bank={}
var lookup={}
var fragments=[]
var take=AudioStreamPlayer.new()
var queue=[]
var active={}
var speaker
var pending=""
var deck=""
var entry=""
var elapsed=.0
var position=.0
var span=.0
var tail=.0
var meter=PackedByteArray()
var attenuation=.0
var headless=false
var timeline=false
var serial=0
var performed=0
var example=0
var transcript=[]
var heard={}
var last_phrase={}
var close_subject=""
var sample_log=false
signal speaking(key:String)

func install(main):
	app=main
	headless=DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args().has("--muted")
	timeline=headless or main.testing or Engine.get_write_movie_path()!=""
	take.name="English"
	add_child(take)
	if FileAccess.file_exists(GUIDE):
		var setlist=JSON.parse_string(FileAccess.get_file_as_string(GUIDE))
		if setlist is Dictionary:bank=setlist
	for id in bank:
		var part=bank[id]
		var section={"response":1,"seat":2,"near":3,"water":4,"letter":5,"reply":6,"field":6,"film":7,"news":8}.get(id.get_slice("_",0),0)
		shelves[section].append(id)
		if part.has("alias"):continue
		if id.begins_with("water_") or (id.begins_with("near_") and id.get_slice("_",3) not in ["a","b"]):
			fragments.append([part.get("fragment",part.text),id])
		elif id.begins_with("near_") or id.begins_with("reply_") or id.begins_with("field_"):
			lookup[part.text]=id
	cues.vo=self

func reset():
	cancel()
	cues.clear()
	close_subject=""
	last_phrase={}
	pending=""
	heard.clear()
	transcript.clear()
	attenuation=.0

func cancel():
	queue.clear()
	pending=""
	stop_take()

func stop_take():
	take.stop()
	take.stream=null
	active={}
	speaker=null
	deck=""
	entry=""
	position=.0
	span=.0
	tail=.0
	meter=PackedByteArray()

func exit_voices():
	reset()
	cues.vo=null
	app=null

func _exit_tree():
	cues.vo=null

func match_speech(words:String)->String:
	if words in lookup:return lookup[words]
	if words.ends_with("上车了。等对面车站报了平安，我再来告诉您。"):return "reply_invite_2"
	if words.begins_with("改过的地方我另起一页。最早这张写着"):return "reply_original_0"
	for rule in fragments:
		if rule[0] in words:return rule[1]
	return ""

func mentor_line(key:String,person:String)->String:
	var version=MENTOR.get(person,"")
	if version!="" and key+"_"+version in bank:return key+"_"+version
	return key

func line(key:String,kind:String,caption:="",role:="",face:="",wait:=.0)->bool:
	if key not in bank:
		if key!="":push_warning("Unknown performance "+key)
		return false
	var p=bank[key]
	var item={"id":key,"deck":kind,"delay":wait,"text":caption if not caption.is_empty() else p.text,
		"role":role if not role.is_empty() else p.role,"face":face if face!="" else p.face}
	queue.append(item)
	return true

func next_up(dt:float):
	if not active.is_empty() or queue.is_empty():return
	var msg=queue[0]
	if msg.delay>.0:
		msg.delay-=dt
		if msg.delay>.0:return
	queue.pop_front()
	start(msg)

func start(msg):
	stop_take()
	active=msg
	entry=msg.id
	deck=msg.deck
	var p=bank[entry]
	span=p.duration
	tail=.0 if deck=="shot" else .397
	meter=Marshalls.base64_to_raw(p.wave)
	position=.0
	if not headless:
		var path=PATH+entry+".ogg"
		if ResourceLoader.exists(path):
			take.stream=load(path)
			take.volume_db=app.sound.level("voice")
			take.play()
			take.stream_paused=false
		else:push_warning("Missing dialogue master "+path)
	if deck not in ["sample","shot","close","archive"]:
		last_phrase=active.duplicate()
	if deck not in ["archive","sample"] and app.ui.state=="play":
		var turn=app.g.s.turn
		transcript.push_front({"id":entry,"role":active.role,"face":active.face,"text":active.text,"turn":turn})
		if transcript.size()>40:transcript.pop_back()
	heard[entry]=elapsed
	if sample_log:print("VOICE %d  %s  %s"%[serial,entry,deck])
	performed+=1
	serial+=1
	speaking.emit(entry)
	app.ui.queue_redraw()

func discard(channel:String):
	queue=queue.filter(func(q):return q.deck!=channel)
	if deck==channel:stop_take()

func hear_seat(index:int):
	if not app.g or app.ui.page!="council" or app.ui.tab not in [0,2] or index<0 or index>8:return
	var sheet=app.ui.council_record()
	var key=app.ui.choice
	var signed=false
	if not sheet.is_empty():
		if not app.ui.Ballots.full_roll(sheet):return
		key=sheet.topic
		signed=sheet.seats[index][4]==app.g.VOTE.IDS[index]
	elif app.ui.tab==0:signed=app.g.delegate_index(index)==app.g.VOTE.IDS[index]
	if not signed:return
	var id="seat_"+key.to_lower()+"_"+str(index)
	if id not in bank:return
	var again=entry==id
	cancel()
	if not again:
		line(id,"archive" if app.ui.tab==2 else "seat")
		next_up(.0)

func hear_minutes():
	if not app.g or app.ui.page!="council" or app.ui.tab!=2:return
	var sheet=app.ui.council_record()
	if sheet.is_empty() or sheet.notice.is_empty():return
	for key in sheet.notice:
		if key not in bank:return
	var again=deck=="archive" and entry in sheet.notice
	cancel()
	if not again:
		cues.issue(sheet.notice,true)
		next_up(.0)

func preview(index:int):
	example=posmod(index,EXAMPLES.size())
	var key=EXAMPLES[example]
	cancel()
	line(key,"sample")
	if key.begins_with("law_"):line("response_"+key.trim_prefix("law_"),"sample","","","",.215)
	next_up(0.)

func library(key:String):
	if key not in bank or app.ui.page!="voices":return
	cancel()
	selected_id=key
	line(key,"sample")
	next_up(.0)

func archive(index:int):
	if index<0 or index>=transcript.size():return
	var r=transcript[index]
	cancel()
	line(r.id,"archive",r.text,r.role,r.face)
	next_up(0.)

func repeat():
	if app.street.active:
		close_subject=""
		return
	var msg=active if not active.is_empty() else last_phrase
	if msg.is_empty() or msg.deck=="shot":return
	msg=msg.duplicate()
	msg.delay=.0
	if active.is_empty():msg.deck="archive"
	start(msg)

func wake_event(tag:String):
	if tag=="":return
	discard("card")
	discard("news")
	pending=tag

func check_card():
	if pending.is_empty() or app.film.playing() or app.street.active or app.ui.page!="" or not app.g:return
	if app.g.s.events.is_empty() or app.g.s.events.front()!=pending:
		pending=""
		return
	var key=cues.card_key(pending,app.g)
	pending=""
	if key in bank:
		var label=""
		if key.begins_with("letter_mentor"):
			label=app.g.s.mentors.get(str(app.g.s.events.front()).get_slice(":",1),{}).get("name","")
		line(key,"card","",label,"",.26)

func at_actor(id:String,actor,words:String,title:String):
	if id=="":return
	cancel()
	line(id,"close",words,title)
	next_up(.0)
	speaker=actor
	if is_instance_valid(actor):
		if actor.line_time<.0:actor.begin_line(words,.12)
		actor.voice_track(Marshalls.base64_to_raw(bank[id].mouth),span)

func close_view():
	var st=app.street
	var person=null
	var words=""
	var who=""
	var key=""
	if st.active and st.nearby.selected>=0 and is_instance_valid(st.nearby.speaker):
		person=st.nearby.speaker
		words=st.nearby.quote
		who=st.nearby.LINES[st.nearby.site][st.nearby.selected][0]
		key=st.nearby.site+"_"+str(st.nearby.selected)+"/"+words
	elif st.active and st.underground() and st.visit.asked>=0:
		person=app.town.rooms.below.actors.actors[0]
		words=st.visit.details[st.visit.asked]
		who="第七城值班员"
		key="desk_"+str(st.visit.asked)+"/"+words
	if key!=close_subject:
		close_subject=key
		discard("close")
		if key!="":at_actor(match_speech(words),person,words,who)
	if deck=="close" and (not st.active or not is_instance_valid(person) or person!=speaker):discard("close")

func say_shot(kind:String,i:int,v:Array)->void:
	var key=cues.shot_key(kind,i,v[0],app.g)
	if key not in bank:return
	# A cinematic is in control of its own cuts. A long reading adds a
	# little room to that shot only, without changing a simulation clock.
	queue.clear()
	stop_take()
	v[4]=maxf(v[4],bank[key].duration+.921)
	line(key,"shot",v[1],"","",.335)

func end_shot():
	discard("shot")

func paused()->bool:
	if app.ui.confirm_text!="":return true
	if app.ui.page=="voices" and deck not in ["sample","archive"]:return true
	if app.ui.page in ["settings","save","load","pause","guide","credits","chapters"] and deck!="sample":
		return true
	if deck=="card" and app.ui.page!="":return true
	return false

func envelope(phase:float)->float:
	if meter.is_empty():return .0
	var f=clampf(phase*24.,.0,float(meter.size()-1))
	return lerpf(meter[int(f)],meter[mini(int(f)+1,meter.size()-1)],f-floorf(f))/255.

func step(dt:float):
	elapsed+=dt
	if not app or bank.is_empty():return
	close_view()
	if app.ui.page not in ["settings","voices"] and (deck=="sample" or (not queue.is_empty() and queue[0].deck=="sample")):
		discard("sample")
	if deck=="seat" and app.ui.page!="council":discard("seat")
	if deck=="archive" and app.ui.page not in ["voices","document","history","","council","forum"]:discard("archive")
	check_card()
	var hold=paused()
	if active.is_empty() and not queue.is_empty() and queue[0].deck in ["sample","archive"]:hold=false
	if take.stream and take.stream_paused!=hold:take.stream_paused=hold
	if not hold:
		if not active.is_empty():
			if take.stream:
				take.volume_db=app.sound.level("voice")
			if timeline or not take.stream:
				position+=dt
			elif take.playing:
				var clock=take.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency()
				position=maxf(position,minf(span,clock))
			else:position+=dt
			if position>=span+tail:
				stop_take()
				app.ui.queue_redraw()
		next_up(dt)
	if is_instance_valid(speaker) and deck=="close":speaker.line_time=position
	var talking=not active.is_empty() and not hold and position<span and not headless and app.prefs.voice>0
	attenuation=move_toward(attenuation,1. if talking else .0,dt*(7.7 if talking else 2.53))

func after_pose():
	if not is_instance_valid(speaker) or deck!="close":return
	if app.street.underground():app.street.reply_time=position
	elif app.street.nearby.selected>=0:app.street.nearby.age=position
