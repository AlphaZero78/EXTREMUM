extends Node
## Two music decks, a separate cue deck, diegetic loops and a bounded one-shot pool.
const NAMES={
	"station":"北站亮灯","cup":"第五格水票","valley":"南坡有麦","valley2":"修表铺","valley3":"向阳坡以北",
	"winter":"午夜换班","winter2":"谷底积寒","winter3":"风向变了","edict":"退回的车票","council":"第九张选票",
	"march":"点名之后","pole":"极点","thaw":"那列车把夏天带回来","forge":"换热站投产","explore":"山口之外",
	"lost":"没有回信","light":"灯火次第","farewell":"请勿倚门","treaty":"共同签署","overture":"名册的最后一页"
}
const BASE={
	"underground":-5.,"counter":-.5,"enamel":0.,
	"wind":-7.9,"town":-10.2,"works":-10.5,"rail":-7.5,"river":-10.0,"blizzard":-5.4,"fire":-9.0,
	"brakes":-3.0,"whistle":-2.5,"bridge":-5.0,"power":-2.0,"done":-2.8,"bell":-3.7,
	"open":-0.8,"close":-0.8,"hover":-7.2,"tap":-1.3,"alert":-2.2,"law":-2.3
}
const LOOPS=["wind","blizzard","works","town","river","rail","fire","underground"]
var music=[]
var deck=0
var cue_player:AudioStreamPlayer
var layers={}
var one_shots=[]
var idx=0
var current=""
var cue_name=""
var elapsed=0.0
var cooldown={}
var pinned=0.0
var settings={"music":80,"effects":86,"ambience":78,"volume":90}
const PROGRAM={
	"station":["station"],
	"valley":["valley","valley2","valley3","forge","valley","explore","valley3","valley2"],
	"winter":["winter","winter2","winter3","winter2","winter","forge","winter3"],
	"whiteout":["pole","winter2","winter3","pole","winter"],
	"spring":["thaw","valley3","station","valley"],
	"silence":[]
}
const ALBUM=["station","valley","light","valley2","winter","farewell","edict","cup","council","explore","valley3","winter2","forge","treaty","march","winter3","lost","pole","thaw","overture"]
var rotations={}
var queue="station"
var album=false
var album_index=0
var room_playing=false
var upper_track={}
var last_hand=.0
var short_fade=false
var dj_timer=0.0
var gains=[0.0,0.0]
var effects_cache={}
var silent=false
var speaking=.0
var paused_by_game=false
var rng=RandomNumberGenerator.new()

func _ready() -> void:
	silent=DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args().has("--muted")
	if silent: return
	for i in 2: music.append(player())
	cue_player=player()
	for i in 14: one_shots.append(player())
	for tag in LOOPS:
		var path="res://assets/sfx/"+tag+".ogg"
		if not ResourceLoader.exists(path): continue
		var clip=load(path).duplicate()
		clip.loop=true
		var p=player()
		p.stream=clip
		p.play()
		layers[tag]=p
	rng.randomize()

func player() -> AudioStreamPlayer:
	var p=AudioStreamPlayer.new()
	p.volume_db=-80
	add_child(p)
	return p

func shutdown() -> void:
	silent=true
	for p in get_children():
		if p is AudioStreamPlayer:
			p.stop()
			p.stream=null
	effects_cache.clear()

func level(channel:String) -> float:
	var val=float(settings.get(channel,80))/100.0*float(settings.get("volume",90))/100.0
	return -80.0 if val<=0.001 else 20*log(val)/log(10)

func effect(tag:String) -> void:
	if silent: return
	if tag in ["light","farewell","treaty"]: cue(tag);return
	if elapsed-cooldown.get(tag,-40.)<(0.09 if tag in ["hover","tap"] else 0.23): return
	cooldown[tag]=elapsed
	var path="res://assets/sfx/"+tag+".ogg"
	if not ResourceLoader.exists(path): return
	if not effects_cache.has(tag): effects_cache[tag]=load(path)
	var p=one_shots[idx]
	idx=(idx+1)%one_shots.size()
	p.stream=effects_cache[tag]
	p.volume_db=maxf(-80.,level("effects")+BASE.get(tag,0.0)-2.75*speaking)
	p.pitch_scale=rng.randf_range(0.97,1.04) if tag in ["hover","tap","order","paper","open","build","close"] else 1.0
	p.play()

func cue(tag:String) -> void:
	if silent or not ResourceLoader.exists("res://assets/music/"+tag+".ogg"): return
	cue_player.stop()
	cue_name=tag
	cue_player.stream=load("res://assets/music/"+tag+".ogg")
	cue_player.volume_db=level("music")-6.0
	cue_player.play(0.0)

func track(tag:String,force:=false,lock:=0.0,from:=0.0,restart:=false) -> void:
	if silent or (pinned>0.0 and not force): return
	if tag==current and music[deck].playing and from<0.01 and not restart:
		pinned=maxf(pinned,lock)
		return
	var path="res://assets/prologue/overture.ogg" if tag=="overture" else "res://assets/music/"+tag+".ogg"
	if not ResourceLoader.exists(path): return
	current=tag
	pinned=lock
	deck=1-deck
	short_fade=album
	var p=music[deck]
	p.stop()
	p.stream_paused=false
	p.stream=load(path)
	p.volume_db=-70
	gains[deck]=0.0
	p.play(from)
	dj_timer=0.0

func ambient_theme(tag:String,instant:=false) -> void:
	if silent or album or not PROGRAM.has(tag): return
	queue=tag
	var group=PROGRAM[tag]
	if group.is_empty():return
	if not instant and (music[deck].playing or pinned>0.0):return
	var pos=rotations.get(tag,0)%group.size()
	var piece=group[pos]
	if group.size()>1 and piece==current:
		pos=(pos+1)%group.size()
		piece=group[pos]
	rotations[tag]=pos+1
	track(piece,instant)

func start_theme(tag:String) -> void:
	if silent:return
	room_playing=false
	upper_track={}
	album=false
	paused_by_game=false
	cue_player.stop()
	cue_name=""
	for p in music:
		if p.stream_paused:p.stop()
		p.stream_paused=false
	pinned=0.
	dj_timer=0.
	rotations.clear()
	queue=tag
	if not PROGRAM[tag].is_empty():
		rotations[tag]=1
		track(PROGRAM[tag][0],true)

func enter_album() -> void:
	if silent:return
	album=true
	paused_by_game=false
	album_index=maxi(0,ALBUM.find(current))
	pinned=0.
	dj_timer=0.
	if not music[deck].playing:select_album(album_index)

func select_album(number:int) -> void:
	if silent or not album:return
	album_index=posmod(number,ALBUM.size())
	paused_by_game=false
	if music[deck].stream_paused:music[deck].stop()
	track(ALBUM[album_index],true,0.,0.,true)

func album_control(kind:String) -> void:
	if silent or not album:return
	match kind:
		"prev":select_album(album_index-1)
		"next":select_album(album_index+1)
		"pause":
			if not music[deck].playing and not paused_by_game:
				select_album(album_index)
				return
			paused_by_game=not paused_by_game
			music[deck].stream_paused=paused_by_game
			if paused_by_game:music[1-deck].stop()

func play_position() -> Vector2:
	if silent or music.is_empty() or not music[deck].stream:return Vector2.ZERO
	var p=music[deck]
	var size=p.stream.get_length()
	return Vector2(clampf(p.get_playback_position(),0.,size),size)

func album_seek(ratio:float) -> void:
	if silent or not album:return
	var p=music[deck]
	var duration=play_position().y
	if duration<=0.:return
	p.seek(clampf(ratio,0.,0.999)*duration)
	if paused_by_game:p.stream_paused=true

func time_label(seconds:float) -> String:
	return "%02d:%02d"%[int(seconds)/60,int(seconds)%60]

func chamber_music(below:bool) -> void:
	if album or below==room_playing:return
	room_playing=below
	if below:
		upper_track={}
		if current!="cup":
			var place=play_position()
			if music[deck].playing and place.y-place.x>3.:
				upper_track={"name":current,"position":place.x,"lock":pinned}
			track("cup",true,0.)
		last_hand=0.
	elif not upper_track.is_empty():
		if current=="cup":track(upper_track.name,true,upper_track.lock,upper_track.position,true)
		upper_track={}

func cycle(dt:float,world:Node3D,menu:bool,reading:bool,paused:bool) -> void:
	if silent: return
	elapsed+=dt
	pinned=maxf(0.,pinned-dt)
	var below=world.rooms.location=="seventh"
	chamber_music(below)
	if below:
		var phase=world.rooms.below.actors.phase
		if phase>=6.42 and last_hand<6.42:effect("enamel")
		last_hand=phase
	var soften=0.27 if cue_player.playing else (0.78 if reading else 1.0)
	var tr=world.proximity.get("train",0.0)
	var stop=world.train_status in ["wait","unload","idle"]
	var r=world.proximity.get("river",0.0)
	var drive=world.proximity.get("works",0.0)
	var town=world.proximity.get("town",0.0)
	var blizzard=world.tempest*world.snow
	var engine=world.power("mill")
	var target={
		"wind":0.67+world.tempest*0.27,"blizzard":blizzard*blizzard,
		"town":(0.23+town*0.66)*world.people.density*(1.0-world.dusk*0.6),
		"works":(0.08+drive*0.83)*engine,"river":r*r*(1.0-world.snow*0.79),
		"fire":world.proximity.get("stove",drive)*world.power("boiler")*0.87,"rail":tr*(0.08 if stop else 1.0)
	}
	target["underground"]=0.
	if below:
		for id in target:target[id]=0.
		target.underground=.97
		target.town=.058
	for id in layers:
		var p=layers[id]
		var vol=target[id]*(0.53 if reading else 1.0)*(0.62 if paused and not menu else 1.)
		p.volume_db=move_toward(p.volume_db,clampf(level("ambience")+BASE[id]-4.1*speaking+linear_to_db(maxf(0.001,vol)),-80.,0.),dt*35.)
	if cue_player.playing: cue_player.volume_db=level("music")-7.5-6.1*speaking
	for i in 2:
		var p=music[i]
		if not p.playing: continue
		gains[i]=move_toward(gains[i],soften if i==deck else 0.0,dt*(2.4 if short_fade else (1.53 if cue_player.playing else 0.48)))
		p.volume_db=maxf(-80.0,level("music")-6.0-6.4*speaking+linear_to_db(maxf(0.0001,gains[i])))
		if i!=deck and gains[i]<0.002: p.stop()
	if not music[deck].playing and not cue_player.playing and not paused_by_game:
		dj_timer+=dt
		if album:
			if dj_timer>=0.72:select_album(album_index+1)
		elif below:
			if dj_timer>8.:track("cup",true,.0,.0,true)
		elif dj_timer>(3.0 if menu else 7.8) and pinned<=0.0:
			dj_timer=0.0
			ambient_theme(queue)
