extends RefCounted
## Camera clearance at pedestrian height. District picking boxes are much
## wider than the walls and include empty courtyards, so this uses the
## actual triangles of each nearby structure. It only runs in close views.
const EXCLUDE=["ground","water","rime","drifts","brush","reserve","provisional","shell"]
const SWEEPS=[
	Vector2(.0,.0), Vector2(.0,.23),
	Vector2(.38,.0),Vector2(-.38,.0), Vector2(.0,.47),
	Vector2(.76,.0),Vector2(-.76,.0), Vector2(.54,.32),Vector2(-.54,.32),
	Vector2(.0,.81),Vector2(1.19,.0),Vector2(-1.19,.0),
	Vector2(1.65,.09),Vector2(-1.65,.09),Vector2(.0,1.13),
	Vector2(2.19,.0),Vector2(-2.19,.0),Vector2(PI,.0),
	Vector2(1.43,.71),Vector2(-1.43,.71),Vector2(PI,.65)]
var fixed=[]
var plots=[]
var local=[]
var colliders={}
var center=Vector3.INF
var last_subject=-1
var bias=Vector2.ZERO
var goal=Vector2.ZERO
var recovery=.0
var reach=1.0
var count=0
var inside=0
var failed=0

func collect(objects:Array):
	fixed.clear()
	for item in objects:
		if not item is MeshInstance3D or not item.mesh:continue
		if item.name in EXCLUDE or item.name.begins_with("truck"):continue
		var box=item.global_transform*item.mesh.get_aabb()
		if box.position.y>12. or box.end.y<.35:continue
		store_object(item,fixed)
	center=Vector3.INF

func store_object(item:MeshInstance3D,out:Array):
	if not item.mesh or item.mesh.get_surface_count()==0:return
	var box=item.global_transform*item.mesh.get_aabb()
	out.append([item,box.grow(.06),item.global_transform.affine_inverse()])
	var detail=item.get_node_or_null("Joinery")
	if detail and detail.mesh:store_object(detail,out)

func placed(all:Dictionary):
	plots.clear()
	for item in all.values():
		if item.visible:store_object(item,plots)
	center=Vector3.INF

func nearby(aim:Vector3):
	if aim.distance_squared_to(center)<4.:return
	center=aim
	local.clear()
	var reach=AABB(aim-Vector3(12.,2.5,12.),Vector3(24.,14.,24.))
	for model in [fixed,plots]:
		for part in model:
			if reach.intersects(part[1]):local.append(part)

func obstacle(start:Vector3,eye:Vector3)->String:
	for hull in local:
		var box:AABB=hull[1]
		if not box.has_point(start) and box.intersects_segment(start,eye)==null:continue
		var node:MeshInstance3D=hull[0]
		if not node.visible or not node.get_parent().visible:continue
		var mesh=node.mesh
		if not colliders.has(mesh):
			colliders[mesh]=mesh.generate_triangle_mesh()
		var solid:TriangleMesh=colliders[mesh]
		if solid==null:continue
		var inverse:Transform3D=hull[2]
		var hit=solid.intersect_segment(inverse*start,inverse*eye)
		if not hit.is_empty():return str(node.name)
	return ""

func clear(aim:Vector3,eye:Vector3,whole:bool)->bool:
	if obstacle(aim,eye)!="":return false
	if obstacle(aim+Vector3.UP*.54,eye)!="":return false
	if not whole:return true
	if obstacle(aim-Vector3.UP*.56,eye)!="":return false
	var side=(eye-aim).cross(Vector3.UP).normalized()*.214
	if obstacle(aim+side,eye)!="":return false
	if obstacle(aim-side,eye)!="":return false
	return true

func position(aim:Vector3,dist:float,yaw:float,pitch:float,offset:Vector2)->Vector3:
	var tilt=clampf(pitch+offset.y,.14,1.405)
	var turn=yaw+offset.x
	return aim+dist*Vector3(sin(turn)*cos(tilt),sin(tilt),cos(turn)*cos(tilt))

func consider(aim:Vector3,dist:float,yaw:float,pitch:float,advance:Vector3,strict:bool)->Vector2:
	# Favor a small angle change on the same side of the street. Begin
	# turning *before* a fast-moving worker disappears behind a corner.
	var cost=1.e6
	var best=Vector2.INF
	for candidate in SWEEPS:
		var score=(absf(candidate.x)+candidate.y+.83*candidate.y*candidate.y)*.58+candidate.distance_to(bias)*.42
		if score>=cost:continue
		var from=position(aim,dist,yaw,pitch,candidate)
		if not clear(aim,from,strict):continue
		if advance.length_squared()>.01 and not clear(aim+advance,from+advance,false):score+=1.66
		if score<cost:
			cost=score
			best=candidate
	return best

func reset(uid:=-1):
	reach=1.
	last_subject=uid
	bias=Vector2.ZERO
	goal=Vector2.ZERO
	center=Vector3.INF
	recovery=.0

func resolve(aim:Vector3,dist:float,yaw:float,pitch:float,forward:Vector3,dt:float)->Vector3:
	nearby(aim)
	count+=1
	var free=position(aim,dist,yaw,pitch,Vector2.ZERO)
	var from=position(aim,dist,yaw,pitch,goal)
	if not clear(aim,from,true) or (forward.length_squared()>.01 and not clear(aim+forward,from+forward,false)):
		var change=consider(aim,dist,yaw,pitch,forward,true)
		if not change.is_finite():change=consider(aim,dist,yaw,pitch,Vector3.ZERO,false)
		if change.is_finite():goal=change
		recovery=.0
	elif goal.length_squared()>.0001 and clear(aim,free,true) and clear(aim+forward,free+forward,false):
		recovery+=dt
		if recovery>.41:goal=Vector2.ZERO
	else:recovery=.0
	# The boom swings around a post gradually. In the short interval
	# before it clears, move towards the subject instead of cutting to a
	# different side of the street.
	var arc=clampf(angle_difference(bias.x,goal.x),-dt*1.53,dt*1.53)
	bias.x+=arc
	bias.y=move_toward(bias.y,goal.y,dt*1.34)
	reach=move_toward(reach,1.,dt*.61)
	var result=position(aim,dist*reach,yaw,pitch,bias)
	if clear(aim,result,false):return result
	inside+=1
	for fraction in [.92,.84,.74,.65,.54,.43,.34]:
		if fraction>reach:continue
		var short=position(aim,dist*fraction,yaw,pitch,bias)
		if clear(aim,short,false):
			reach=fraction
			return short
	for direction in [Vector2(.0,.28),Vector2(.31,.0),Vector2(-.31,.0),Vector2(.0,.61),Vector2(.58,.0),Vector2(-.58,.0)]:
		var short=position(aim,dist*.48,yaw,pitch,bias+direction)
		if clear(aim,short,false):
			bias+=direction
			reach=.48
			return short
	bias=goal
	result=position(aim,dist,yaw,pitch,bias)
	if clear(aim,result,false):
		reach=1.
		return result
	failed+=1
	return result
