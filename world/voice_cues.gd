extends RefCounted
## Translate accepted simulation changes into short, interruptible sequences.
## No simulation RNG, command log changes, history reconstruction or UI polling.
const D=preload("res://data/catalog.gd")
const Ballots=preload("res://data/ballots.gd")
var vo
var next_time={}
var cycles={}
var quiet_until=.0
var fast_clock=.0
var recall=false

func clear():
	next_time.clear()
	cycles.clear()
	quiet_until=.0
	fast_clock=.0
	recall=false

func card_key(raw:String,game)->String:
	var tag=raw.get_slice(":",0)
	var item=raw.get_slice(":",1)
	var id="letter_"+tag
	if tag=="signed" and item=="seventh":return "letter_signed_seventh"
	if tag=="explore" and id+"_"+item in vo.bank:return id+"_"+item
	if tag=="letter":
		var nameplate=game.event_card()[2]
		if "林岚" in nameplate:return "letter_letter_lan"
		if "葛进" in nameplate:return "letter_letter_ge"
	if tag=="mentor":
		return vo.mentor_line(id,game.s.mentors.get(item,{}).get("name",""))
	return id

func shot_key(scene:String,index:int,title:String,game)->String:
	var s=game.s
	if scene=="finish":
		if index==0:
			if recall:return "recall_passed"
			return "film_room_empty" if s.certificates.is_empty() else "film_room_key"
		if index==1:
			if s.register[1][3]!="":return "film_lan_lost"
			if s.homes[0].status=="train":return "film_lan_train"
			if s.homes[0].status!="local":return "film_lan_else"
			return "film_lan_young" if game.age(1)<18 else "film_lan_grown"
		match title:
			"运夏线":return "film_rail"
			"岩层深处":return "film_geo"
			"共同安置":return "film_seats"
			"同一份公报":return "film_control"
			_:
				if s.failed:return "film_failed"
				var q=game.qualify()
				return "film_sheltered" if q.u==q.g else "film_unsettled"
	if scene=="seven":
		if game.g_source():return "film_seven_heat"
		if game.built("geo")>0:return "film_seven_geo"
	return "film_"+("joint" if scene=="steady" else scene)+"_"+str(index)

func snapshot(s:Dictionary)->Dictionary:
	var table=s.last
	return {"hearings":s.hearings.size(),"decree":s.emergency,"revision":s.next_review,
		"cert":s.homes[0].cert,"pending":s.get("services",{}).get("pending",0),
		"school":s.school_use,"pump":table.get("pump",false),"lamp":"L" in s.grid,
		"heat":table.get("hot",{}).get("gap",table.get("hot",{}).get("unmet",0)),
		"water":table.get("water_gap",0),"food":table.get("food_gap",0)}

func issue(keys:Array,replay:=false):
	for i in keys.size():
		var key=keys[i]
		var wait=.315 if i else .21 if key.begins_with("repeal_") else .17
		if key.ends_with("_lost"):wait=.145
		if replay and i==0:wait=.0
		vo.line(key,"archive" if replay else ("reaction" if i else "notice"),"","","",wait)

func signed_reply(answer:Array,channel:String,delay:float=.16)->bool:
	if answer.size()<3:return false
	var id=vo.match_speech(answer[2])
	if id=="":return false
	if id.begins_with("reply_mentor_"):id=vo.mentor_line(id,answer[1])
	var picture=""
	if answer[0]>=0 and answer[0]<9:
		var photo=answer[0]
		picture=("representatives/" if photo<6 else "specialists/")+str(photo%6)
	return vo.line(id,channel,answer[2],answer[1],picture,delay)

func decision(s:Dictionary,old:Dictionary,old_side:int,action:String,key:String,n:int,was:String,order_index:String,training:bool)->bool:
	var said=false
	if action in ["choose","law","talk","edict"]:
		vo.cancel()
		quiet_until=vo.elapsed+3.4
	if action=="choose":
		var reply=s.get("transcripts",{}).get(order_index,{}).get("reply",[])
		var housing=was.get_slice(":",0)=="home"
		if housing and n in [0,1] and s.laws.get("L01",-1)==n:
			var code="l01_"+str(n)
			vo.line("law_"+code,"notice","","","",.17)
			said=signed_reply(reply,"answer",.14)
			vo.line("response_"+code,"reaction","","","",.293)
		else:
			said=signed_reply(reply,"answer")
			if housing and n==2 and s.homes[0].cert=="临时暖房证" and s.homes[0].cert!=old.cert:
				vo.line("home_temporary","notice","","","",.24)
		if training and not said and not housing:return false
	elif action=="law":
		# enact() returns "" even for a failed vote. The new hearing is
		# authoritative. Old side is required once repeal has erased the law.
		if s.hearings.size()<=old.hearings:return false
		var record=s.hearings.back()
		if record[1]!=key or record[2]!=n:return false
		if record[4]<5 or s.laws.get(key,-1)==n:
			issue(Ballots.announcement(key,n,old_side,record[4]>=5))
	elif action=="talk":vo.line("forum_"+str(n),"notice","","","",.14)
	elif action=="edict" and key==s.emergency:vo.line("edict_"+key,"notice","","","",.15)
	elif action=="explore":short("dispatch",2,19.)
	elif s.get("services",{}).get("pending",0)>old.pending:short("relief",1,12.)
	return said

func reject(why:String):
	if why=="公信不足 13 点，议会拒绝授权" and vo.elapsed-vo.heard.get("edict_denied",-30.)>12.:
		vo.cancel()
		vo.line("edict_denied","notice","","","",.18)

func short(key:String,variants:int,rest:=75.,important:=false)->bool:
	# Dropping obsolete alerts is preferable to reporting a shortage
	# after it has been resolved, especially in fast forward.
	var now=vo.elapsed
	if vo.app.run_fast or vo.app.replay_target!="" or vo.app.street.active or vo.app.film.playing():return false
	if not vo.queue.is_empty() or not vo.active.is_empty() or not vo.pending.is_empty():return false
	if now<next_time.get(key,-1.) or (now<quiet_until and not important):return false
	if not vo.app.prefs.get("calls",true):return false
	var pick=cycles.get(key,0)%variants
	var id="news_"+key+"_"+str(pick)
	if not vo.line(id,"news","","","",.17):return false
	cycles[key]=pick+1
	next_time[key]=now+rest
	quiet_until=now+(7. if important else 12.)
	return true

func after_shift(game,old:Dictionary,lesson:bool):
	var s=game.s
	# Never play a trial or a forecast. Process a timer only on its edge.
	if old.revision>0 and s.next_review==0:
		recall=s.failed and "罢免" in s.reason
		if not recall and not s.ended and not s.notes.get("watchmen",false):vo.line("recall_withdrawn","notice")
	if s.ended:return
	if old.decree!="" and s.emergency=="":
		if vo.deck=="news":vo.discard("news")
		vo.discard("reaction")
		vo.line("expire_"+old.decree,"notice","","","",.21)
	if old.cert=="临时暖房证" and s.homes[0].cert=="待复审":
		vo.line("home_expired","notice","","","",.26)
	if not s.events.is_empty():return
	var current=snapshot(s)
	for what in ["water","heat","food"]:
		if current[what]>0 and old[what]<=0:
			if short("short_"+what,2,28.,true):return
	if lesson:
		if not old.school and current.school:short("lesson_move",1,8.,true)
		if s.repairs.get("bypass",-1)==s.turn:short("lesson_pipe",1,8.,true)
	elif old.school and not current.school:short("school_open",1,50.)
	if current.lamp and not old.lamp:short("lamp",1,126.)
	if current.pump and not old.pump:short("pump",1,118.)

func effect(code:String,value,s:Dictionary):
	if s.ended or not s.events.is_empty() or vo.app.ui.state!="play":return
	match code:
		"train":
			match value:
				"cargo":short("cargo",3,54.)
				"through":short("through",2,48.)
				"passenger":short("passenger",2,49.)
				"heat":
					if cycles.get("heat",0)>cycles.get("winter_train",0):short("winter_train",1,50.)
					else:short("heat",1,50.)
		"season":
			var quarter=D.clock(s.turn).q
			short(["summer","autumn","winter","spring"][quarter],3 if quarter==2 else 2,92.)
		"power":short("power",3,58.)
		"blackout":short("black",3,38.,true)
		"research":short("research",3,37.)
		"build":short("building",4,36.)
		"storm":short("storm",2,75.,true)
