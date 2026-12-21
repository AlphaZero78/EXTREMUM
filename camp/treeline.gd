extends RefCounted
## Trees at water's edge belong to several shadow and distance batches.
## Classify the roots once and filter all tiers together on a layout change.
const R=preload("res://camp/rules.gd")
const V=preload("res://world/valley.gd")
var game
var layers=[]
var needles
var t

func install(w):
	t=w.t
	game=w.g
	needles=t._material(preload("res://world/pine.gdshader"))
	for group in t.trees:
		var batch=group.multimesh
		var at=group.position
		var near_bank=absf(at.x-V.stream(at.z))<34. and absf(at.z)<129.
		if not near_bank and not (at.z< -60. and at.z> -142. and absf(at.x)<162.):continue
		var records=[]
		for i in batch.instance_count:
			var pose=batch.get_instance_transform(i)
			var p=pose.origin+at
			# The old service truck needs the same clearance as the stockpile.
			var blocked=absf(p.x-32.3)<5.177 and absf(p.z-12.1)<4.42
			if p.z< -69.:
				if (p.x> -69. and p.x< -26. and p.z> -92.8) or (p.x>79. and p.x<114. and p.z> -93.):blocked=true
				if absf(p.x-25.42)<13.2 and absf(p.z+82.12)<8.421:blocked=true
				if absf(p.x+91.87)<13.2 and absf(p.z+77.62)<8.443:blocked=true
			if blocked:continue
			records.append([pose,game.as_point(p)])
		var local=MultiMesh.new()
		local.transform_format=MultiMesh.TRANSFORM_3D
		local.mesh=batch.mesh
		local.instance_count=records.size()
		var old=group.material_override
		layers.append([group,batch,local,records,old])
		group.multimesh=local
		if group.get_meta("foliage")==2:group.material_override=needles
	reconcile()

func reconcile():
	for layer in layers:
		var batch=layer[2]
		var count=0
		for entry in layer[3]:
			var cell=entry[1]
			if R.BOUNDS.has_point(cell):
				var claimed=false
				for step in [Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var tile=cell+step
					if tile in game.owners or tile in game.doors or tile in game.s.pipes or tile in game.s.roads or tile in game.jobs_on_line:
						claimed=true
						break
				if claimed:continue
			batch.set_instance_transform(count,entry[0])
			count+=1
		batch.visible_instance_count=count

func light(wind:Vector2):
	needles.set_shader_parameter("heading",wind)
	needles.set_shader_parameter("wind",.3+t.tempest*.812)
	needles.set_shader_parameter("snow",t.snow)
	needles.set_shader_parameter("night",t.dusk)

func release():
	for layer in layers:
		if not is_instance_valid(layer[0]):continue
		layer[0].multimesh=layer[1]
		layer[0].material_override=layer[4]
	layers.clear()
	t=null
	game=null
	needles=null
