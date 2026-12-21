extends RefCounted
## Suspension for the parked and moving valley lorries. All six contact
## patches use the same indexed height field as the rendered terrain.
const Valley = preload("res://world/valley.gd")
const Road = preload("res://world/avenues.gd")
const AXLES = Vector3(-1.959, -.726, 1.682)
const CENTRE_X = (AXLES.x + AXLES.y + AXLES.z) / 3.
const OFFSETS = AXLES - Vector3.ONE * CENTRE_X
const TRACK = .917
const TYRE = .472
const HUB_HEIGHT = .468
const UP = Vector3.UP
var terrain := Valley.new()
var spans := [Vector3(Valley.stream(0.), 0., 16.), Vector3(Valley.stream(39.), 39., 16.5)]


func _at_edge(height: float, gap: float) -> float:
	# A round tyre meets the lip before the axle crosses the deck edge.
	if gap <= 0.:return height
	return height - TYRE + sqrt(maxf(0., TYRE*TYRE - gap*gap))


func support(x: float, z: float) -> float:
	var height := terrain.ground_height(x,z)
	for bridge: Vector3 in spans:
		if absf(z-bridge.y) > (4.4 if bridge.y==0. else 3.45):continue
		var gap := absf(x-bridge.x) - bridge.z
		if gap < TYRE:height=maxf(height,_at_edge(.12,gap))
	for hatch in Road.HATCHES:
		var dx: float = x - hatch[0]
		if absf(dx)>1.04:continue
		var dz: float = z - hatch[1]
		if absf(dz)>1.04:continue
		var radius := sqrt(dx*dx + dz*dz)
		height=maxf(height,maxf(_at_edge(.111,radius-.586),_at_edge(.134,radius-.484)))
	return height


func place(node: MeshInstance3D, x: float, z: float, yaw: float) -> void:
	var pose := Vector3(x,yaw,z)
	if node.has_meta(&"road_pose") and node.get_meta(&"road_pose")==pose:return
	node.set_meta(&"road_pose",pose)
	var forward := Vector3(cos(yaw),0.,-sin(yaw))
	var right := Vector3(-forward.z,0.,forward.x)
	var left_ground := Vector3.ZERO
	var right_ground := Vector3.ZERO
	for axis in 3:
		var offset := forward * AXLES[axis]
		left_ground[axis]=support(x+offset.x-TRACK*right.x,z+offset.z-TRACK*right.z)
		right_ground[axis]=support(x+offset.x+TRACK*right.x,z+offset.z+TRACK*right.z)
	# Least-squares body pitch and roll. The axle travel handles the residual
	# rather than making a rigid six-wheeler teeter on the highest two tyres.
	var mid := (left_ground+right_ground)*.5
	var slope := clampf(mid.dot(OFFSETS)/OFFSETS.length_squared(),-.083,.083)
	var bank := clampf((right_ground-left_ground).dot(Vector3.ONE)/(6.*TRACK),-.069,.069)
	forward=(forward+UP*slope).normalized()
	var up := (right+UP*bank).cross(forward).normalized()
	right=forward.cross(up)
	var profile := TYRE*sqrt(maxf(0.,1.-right.y*right.y))-HUB_HEIGHT*up.y
	var y := mid.dot(Vector3.ONE)/3. - CENTRE_X*forward.y + profile
	node.transform=Transform3D(Basis(forward,up,right),Vector3(x,y,z))
	var centre := Vector3.ONE*(y-profile)+AXLES*forward.y
	var left := (left_ground-centre+Vector3.ONE*(TRACK*right.y))/up.y
	var right_shift := (right_ground-centre-Vector3.ONE*(TRACK*right.y))/up.y
	node.set_instance_shader_parameter(&"tyre_left",left)
	node.set_instance_shader_parameter(&"tyre_right",right_shift)
	var detail := node.get_node_or_null(^"Joinery") as MeshInstance3D
	if detail:
		detail.set_instance_shader_parameter(&"tyre_left",left)
		detail.set_instance_shader_parameter(&"tyre_right",right_shift)
