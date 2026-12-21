extends RefCounted
## Two rotating files for every time point. Check the whole record before
## selecting which file may be overwritten on the next save.
const R=preload("res://camp/rules.gd")
const FORMAT=16
const SLOTS={"auto":"最近进度","evening":"第一夜换班","dawn":"天亮时","manual":"手动存档","milestone":"机修厂复工","season":"上季交班","before":"公告前夕","bulletin":"停收公告","last_train":"末车之前","winter":"终冬前夕","final":"春末交接"}
const HEAD_SIZE=52
var folder=""
var branch=""
var branch_label=""
var previous=""
var headers={}
var recent=""
var problem=""
var damaged={}
var reserved={}

func bind(sandbox:bool):
	previous=""
	folder="user://test/valley/16/" if sandbox else "user://valley/16/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	scan()

func source(key:String,slot:int)->String:
	return folder+key+str(slot)+".rail"

func read_copy(key:String,side:int)->Dictionary:
	var path=source(key,side)
	if not FileAccess.file_exists(path):return {}
	var f=FileAccess.open(path,FileAccess.READ)
	if f==null or f.get_length()<HEAD_SIZE or f.get_length()>33554432:
		damaged[key]=true
		return {}
	var format=f.get_32()
	if format>FORMAT:
		reserved[key]=true
		return {}
	var stamp=f.get_64()
	var tick=f.get_32()
	var pop=f.get_32()
	var signature=f.get_buffer(32)
	var bytes=f.get_buffer(f.get_length()-f.get_position())
	var h=HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(bytes)
	if h.finish()!=signature or format!=FORMAT:
		damaged[key]=true
		return {}
	var state=bytes_to_var(bytes)
	if not state is Dictionary or state.get("version",0)!=format or state.get("time",0)!=tick or state.get("population",0)!=pop:
		damaged[key]=true
		return {}
	for attr in ["workers","buildings","stockpiles","messages","projects","store","tour","book","start","flags","explored","survey","journal"]:
		if not state.has(attr):
			damaged[key]=true
			return {}
	if tick<R.OPEN or pop<1 or state.tour<0 or state.tour>R.TOUR.size() or not state.buildings.has("station"):
		damaged[key]=true
		return {}
	if format==FORMAT and (not state.has("country") or not state.has("second") or not state.country is Dictionary or not state.country.has("shift") or not state.country.has("people") or not state.country.has("towns")):
		damaged[key]=true
		return {}
	var description="跟着老站长认路" if state.tour<R.TOUR.size() else "在镇里找物资"
	if state.get("complete",false):description="机修厂已交货"
	elif state.get("made",0)>0:description="已做出零件"
	elif state.flags.get("factory_plan",false):description="机修厂动工"
	elif tick>=R.DAWN:description="天亮以后"
	elif tick>=R.DUSK:description="守夜"
	elif state.flags.get("house",false):description="安顿居民"
	if state.has("country") and state.complete:
		var ch=state.country
		description="已探明 %d 处"%state.explored.size()
		if ch.closed:description="普通名额已冻结"
		if ch.front.size():description="地区冲突"
		if ch.shift>=R.D.SEAL and ch.shift<R.D.REOPEN:description="山口封闭"
	if state.survey.size():description="考察队在外"
	if state.messages.size():description="有信待回"
	if state.ended:
		var wins=state.country.get("victory",[])
		description="、".join(wins) if wins else "交接未通过" if key=="final" else "北站纪事"
	return {"slot":side,"stamp":stamp,"time":tick,"population":pop,"stage":description,"data":state}

func scan():
	headers={}
	damaged={}
	reserved={}
	recent=""
	var latest=-1
	for name in SLOTS:
		for side in [0,1]:
			var item=read_copy(name,side)
			if item.is_empty():continue
			if name in headers and headers[name].stamp>=item.stamp:continue
			item.erase("data")
			headers[name]=item
			if item.stamp>latest:latest=item.stamp;recent=name

func put(key:String,state:Dictionary)->bool:
	if not SLOTS.has(key) or state.get("version",0)!=FORMAT:return false
	problem=""
	if key in reserved:
		problem="这里有更高版本的进度，已保留原件。"
		return false
	var side=1-headers.get(key,{"slot":1}).slot
	var path=source(key,side)
	var blob=var_to_bytes(state)
	var hash=HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(blob)
	var f=FileAccess.open(path,FileAccess.WRITE)
	if f==null:problem="无法写入存档，请检查磁盘空间。";return false
	var now=maxi(int(Time.get_unix_time_from_system()*1000.),headers.get(recent,{"stamp":0}).stamp+1)
	f.store_32(FORMAT)
	f.store_64(now)
	f.store_32(state.time)
	f.store_32(state.population)
	f.store_buffer(hash.finish())
	f.store_buffer(blob)
	f.flush()
	var good=f.get_error()==OK
	f.close()
	var result=read_copy(key,side)
	if not good or result.is_empty() or result.stamp!=now:
		problem="写入存档时出了问题，旧进度仍然保留。"
		return false
	result.erase("data")
	headers[key]=result
	damaged.erase(key)
	recent=key
	return true

func get_slot(key:String)->Dictionary:
	problem=""
	if not SLOTS.has(key):return {}
	var slot=headers.get(key,{"slot":0}).slot
	for n in 2:
		var item=read_copy(key,(slot+n)%2)
		if item.is_empty():continue
		var state=item.data
		item.erase("data")
		headers[key]=item
		if n>0 or key in damaged:problem="有一份存档已损坏。现在读到的是最近还完好的进度。"
		return state
	problem="存档来自更高版本，原件仍然保留。" if key in reserved else "这份存档读不出来。请换一个时间点。"
	return {}
