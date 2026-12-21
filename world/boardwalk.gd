extends Node3D
## Timber paths are built from the physical route. A stack of loose planks
## and a trestle mark the moving work face. Ordinary roads remain passable.
const Forge=preload("res://world/forge.gd")
var surf:Material
var plank
var post
var runs=[]
var head
const Lane=preload("res://sim/lanes.gd")
var active_jobs={}
var ground
var map_key=""
var points_done={}

func prepare(mat:Material,street):
	surf=mat
	ground=street
	var k=Forge.new(81)
	k.block(.0,.023,.0,2.02,.057,.905,Color(.438,.303,.202,.77))
	k.block(.0,.033,-.474,1.96,.044,.044,k.INK)
	for sign_x in [-1.,1.]:
		k.block(.927*sign_x,.066,0.,.069,.046,1.,k.IRON)
		k.block(.76*sign_x,.057,.0,.036,.016,.117,k.STEEL)
	plank=k.finish()
	k=Forge.new(177)
	k.block(.0,.54,.0,.11,1.09,.11,k.WOOD)
	k.block(.0,.37,.0,.131,.043,.131,k.STEEL)
	k.block(.0,.805,.0,.142,.08,.142,k.RED)
	k.block(.0,1.1,.0,.18,.08,.18,k.INK)
	k.block(.0,1.228,.0,.139,.192,.139,k.LAMP)
	k.block(.0,1.357,.0,.22,.067,.22,k.IRON)
	k.block(.0,1.398,.0,.13,.039,.13,k.STEEL)
	post=k.finish()
	head=MeshInstance3D.new()
	head.name="Carpenters"
	head.material_override=surf
	k=Forge.new(252)
	for side in [-1,1]:
		var x=.78*side
		for end in [-1,1]:k.beam(Vector3(x,.003,.22*end),Vector3(x,.872,0.),.078,k.WOOD)
	k.block(0.,.717,.0,1.97,.203,.085,k.CREAM)
	for i in 7:k.block(-.816+i*.265,.715,.0,.128,.213,.097,k.RED,Vector3(.0,.0,-.38))
	k.block(.0,.164,-2.02,1.94,.297,.977,k.WOOD)
	for i in 5:k.block(.0,.348+i*.044,-1.28,2.03,.04,.92,k.tint(k.WOOD))
	for x in [-.67,.67]:k.block(x,.295,-1.28,.065,.603,.955,k.IRON)
	head.mesh=k.finish()
	add_child(head)
	head.hide()

func _new_batch(piece:Mesh,poses:Array)->MultiMeshInstance3D:
	var node=MultiMeshInstance3D.new()
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.mesh=piece
	m.instance_count=poses.size()
	for i in poses.size():m.set_instance_transform(i,poses[i])
	node.multimesh=m
	node.material_override=surf
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func _build(cells:PackedVector2Array,uid:int,open:bool)->Dictionary:
	var mounts=[]
	var lamps=[]
	var indices=[]
	var along=.0
	var lamp_at=2.
	for i in range(1,cells.size()):
		var a=cells[i-1]
		var b=cells[i]
		var edge=Vector2i(a)
		var end=Vector2i(b)
		var toward=b-a
		var angle=atan2(toward.x,toward.y)
		var dist=toward.length()
		along+=dist
		if points_done.has(edge) and points_done.has(end):continue
		var blocks=ceili(dist/.34)
		for j in blocks:
			var center=a.lerp(b,(j+.5)/blocks)
			var level=ground.floor_at(center.x,center.y)
			var rise=ground.floor_at(b.x,b.y)-ground.floor_at(a.x,a.y)
			var tilt=atan2(rise,dist)
			var basis=Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,-tilt)
			var width=1.+.017*sin(3.4*along+2.84*j)
			mounts.append(Transform3D(basis*Basis.from_scale(Vector3(width,1.,dist/blocks+.005)),Vector3(center.x,level+.062,center.y)))
		if along>=lamp_at and minf(absf(b.y),minf(absf(b.y-39.),absf(b.y+39.)))>2.75 and absf(b.y+56.)>5.:
			var side=Vector2(toward.y,-toward.x).normalized()*(1.094 if i%2 else -1.094)
			var pt=b+side
			if ground.valid(Vector2i(pt.round())):
				lamps.append(Transform3D(Basis(Vector3.UP,angle),Vector3(pt.x,ground.floor_at(pt.x,pt.y),pt.y)))
				indices.append(mounts.size())
				lamp_at=along+12.
	if open:
		for p in cells:points_done[Vector2i(p)]=true
	var boards=_new_batch(plank,mounts)
	var poles=_new_batch(post,lamps)
	var run={"panels":boards,"poles":poles,"total":mounts.size(),"thresholds":indices,"index":uid,"frames":mounts}
	runs.append(run)
	return run

func clear_network():
	for run in runs:
		run.panels.queue_free()
		run.poles.queue_free()
		if run.has("trestle"):run.trestle.queue_free()
	runs.clear()
	active_jobs.clear()
	points_done.clear()
	map_key=""

func sync(game):
	var ongoing={}
	var token=game.s.live.network+"#"
	for task in game.s.construction:
		if task.id!="road":continue
		token+="%d;"%task.uid
		ongoing[task.uid]=task
	if token!=map_key:
		clear_network()
		for link in game.s.live.links:_build(link.cells,link.uid,true)
		for task in ongoing.values():
			var site=_build(task.cells,task.uid,false)
			var trestle=MeshInstance3D.new()
			trestle.name="Roadwork"+str(task.uid)
			trestle.material_override=surf
			trestle.mesh=head.mesh
			add_child(trestle)
			site["trestle"]=trestle
			active_jobs[task.uid]=site
		map_key=token
	for uid in ongoing:
		var work=active_jobs[uid]
		work["order"]=ongoing[uid]
		work["working"]=game.time_to_work(work.order)==0
	update_site()

func update_site():
	for active in active_jobs.values():
		if not active.has("order") or active.total<1:continue
		var doc=active.order
		var amount=clampi(floori(active.total*(1.-float(doc.remain)/doc.minutes)),0,active.total)
		active.panels.multimesh.visible_instance_count=amount
		active.poles.multimesh.visible_instance_count=active.thresholds.bsearch(amount,false)
		active.trestle.visible=amount<active.total and (active.working or amount>0)
		if active.trestle.visible:
			var front=Lane.work_front(doc)
			var p=front[0]
			var facing=atan2(front[1].x,front[1].y)
			active.trestle.transform=Transform3D(Basis(Vector3.UP,facing),Vector3(p.x,ground.floor_at(p.x,p.y)+.089,p.y))
