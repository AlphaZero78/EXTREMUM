extends SceneTree
## Take six playable, signed checkpoints from the unmodified twenty-year
## runs. Advance a few weeks through the same player order path to land
## immediately before the two decisions that benefit from a close view.
const R=preload("res://camp/rules.gd")
const Pilot=preload("res://tests/valley_player.gd")
const Book=preload("res://camp/save.gd")
var errors=[]
var out=Book.new()
var source=Book.new()

func _initialize():
	call_deferred("select")

func example(name:String,key:String,stage:String):
	source.folder="res://.work/field16/long/"+name+"/"
	source.scan()
	var a=source.get_slot(key)
	if not a.size():errors.append("No file "+name+" "+key);return
	if key=="bulletin":
		var pilot=Pilot.new()
		pilot.prepare("rule" if name=="governing" else "treaty",a)
		pilot.wait_until(R.OPEN+2068*720+195)
		if pilot.errors.size():errors.append_array(pilot.errors);return
		if stage=="council":
			var ready=pilot.g.foreign_order("sign","seventh","share")
			if ready.why:errors.append(ready.why);return
			print("UNSIGNED ",pilot.g.pact_proposal("seventh","share"))
		if stage=="frontier":
			for id in R.A.POST:
				var ready=pilot.g.force_budget(id,"take")
				if ready.why:errors.append(id+" "+ready.why);return
			print("ARMISTICE WINDOW ",pilot.c.trains," ",pilot.c.industry)
		a=pilot.s
	if a.messages.size() or a.ended or not a.complete or a.version!=16:errors.append(stage+" unsuitable");return
	var saved=Book.new()
	saved.folder="res://.work/field16/staging/"+stage+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(saved.folder))
	if not saved.put("manual",a):errors.append(saved.problem);return
	var input=FileAccess.get_file_as_bytes(saved.source("manual",0))
	var dest=FileAccess.open(out.source(stage,0),FileAccess.WRITE)
	if not dest:errors.append("No access "+stage);return
	dest.store_buffer(input)
	dest.close()
	if out.read_copy(stage,0).get("data",{})!=a:errors.append("bad destination "+stage)
	print("SIGNED ",stage," ",R.date(a.time)," population ",a.population," explored ",a.explored.size()," claims ",a.country.towns.seventh.claim," archive bytes ",input.size())

func select():
	out.folder="res://assets/atlas/chapters/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.folder))
	example("governing","milestone","lamps")
	example("governing","season","routes")
	example("governing","before","radio")
	example("joint","bulletin","council")
	example("governing","bulletin","frontier")
	example("geothermal","last_train","blizzard")
	print("STAGES ",errors)
	quit(0 if not errors.size() else 2)
