extends RefCounted
## Double-buffered checkpoints. A damaged newest copy never overwrites the
## other one on load. The loader never instantiates encoded objects.
const VERSION=5
const FOLDER="user://winter/"
const SLOTS=["manual1","manual2","manual3","manual4","auto","notice","last","storm","lesson","third","origin","emergency"]
const NAMES=["手动存档  01","手动存档  02","手动存档  03","手动存档  04","自动 · 季初","停收公告前","末班车前","极点降温前","冬季演练","演练 · 寒潮前","回溯前的战役","首次撤离预警"]
var root_path=FOLDER
var problem=""

func _init(path:String=FOLDER) -> void:
	root_path=path
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root_path))

func _file(slot:String,page:int) -> String:
	return root_path+slot+"_"+str(page)+".ice"

func _digest(blob:PackedByteArray) -> PackedByteArray:
	var ctx=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(blob)
	return ctx.finish()

func _read(path:String,header_only:bool) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var f=FileAccess.open(path,FileAccess.READ)
	if f==null: return {}
	if f.get_length()<52 or f.get_length()>134217728: return {}
	var tag=f.get_buffer(4).get_string_from_ascii()
	if tag!="HFTW": return {}
	var version=f.get_32()
	if version>VERSION:
		problem="存档来自更高版本，已保留原件。"
		return {}
	var size=f.get_32()
	if size<4 or size>10000: return {}
	var head=bytes_to_var(f.get_buffer(size))
	if not head is Dictionary or not head.has("seq"): return {}
	if header_only: return head
	var hash_value=f.get_buffer(32)
	var length=f.get_32()
	if length<=0 or length!=f.get_length()-f.get_position(): return {}
	var body=f.get_buffer(length)
	if _digest(body)!=hash_value: return {}
	var data=bytes_to_var(body)
	if not data is Dictionary or not data.has_all(["turn","register","stock","mode","schema","homes"]): return {}
	if data.schema not in [4,VERSION] or head.turn!=data.turn:return {}
	if data.schema==4:data.schema=VERSION
	if data.has("live"):
		if not data.live is Dictionary or not data.live.has_all(["minute","quote","teams","links","accounts","sites","present","guide"]):return {}
		if data.live.minute<0 or data.live.minute>=720:return {}
	if data.turn<0 or data.turn>14600 or data.mode not in ["campaign","lesson"]: return {}
	return data

func header(slot:String) -> Dictionary:
	if slot not in SLOTS: return {}
	var a=_read(_file(slot,0),true)
	var b=_read(_file(slot,1),true)
	return a if a.get("seq",-1)>b.get("seq",-1) else b

func latest(lesson:=false) -> String:
	var high=-1
	var key=""
	for id in SLOTS:
		if id in ["origin","emergency"]:continue
		var head=header(id)
		if head.is_empty() or (head.mode=="lesson")!=lesson: continue
		if head.stamp>high:
			high=head.stamp
			key=id
	return key

func save_slot(slot:String,data:Dictionary) -> String:
	if slot not in SLOTS: return "未知存档位"
	problem=""
	var last=header(slot)
	if problem!="": return problem
	var next=last.get("seq",0)+1
	# Skip a corrupt page rather than replacing a good fallback with it.
	if not last.is_empty() and _read(_file(slot,(next-1)%2),false).is_empty(): next+=1
	var head=var_to_bytes({"seq":next,"turn":data.turn,"minute":data.get("live",{}).get("minute",data.get("winter_minute",0)),"warning_key":data.get("live",{}).get("disaster",{}).get("key",0),"stamp":Time.get_unix_time_from_system(),"mode":data.mode,"town":data.resident_total,"trust":data.trust,"difficulty":data.difficulty,"headline":data.ledger.back()[1] if not data.ledger.is_empty() else "回风镇"})
	var bytes=var_to_bytes(data)
	var path=_file(slot,next%2)
	var file=FileAccess.open(path,FileAccess.WRITE)
	if not file: return "无法写入存档，原有副本保持不变"
	file.store_buffer("HFTW".to_ascii_buffer())
	file.store_32(VERSION)
	file.store_32(head.size())
	file.store_buffer(head)
	file.store_buffer(_digest(bytes))
	file.store_32(bytes.size())
	file.store_buffer(bytes)
	file.flush()
	var err=file.get_error()
	file.close()
	if err!=OK or _read(path,false).is_empty(): return "存档校验失败，请读取上一份副本"
	return ""

func read_slot(slot:String) -> Dictionary:
	problem=""
	var last=header(slot)
	if last.is_empty():
		if problem=="": problem="此槽位暂无可读取的数据"
		return {}
	var data=_read(_file(slot,last.seq%2),false)
	if not data.is_empty(): return data
	data=_read(_file(slot,1-(last.seq%2)),false)
	problem="最新记录损坏，已读取前一份副本。" if not data.is_empty() else "文件校验失败，保留原件。"
	return data
