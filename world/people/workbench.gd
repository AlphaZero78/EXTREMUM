extends RefCounted
## Reusable devices, in the same metre scale as the skeleton. Stationary
## workers can move their arms without dragging the machine along with them.
const Forge=preload("res://world/forge.gd")
const PIVOT=Vector3(.0,1.177,-.918)
const ARM=.486
const REACH=.272
var meshes={}
var metal:Material

func _pump():
	var k=Forge.new(136)
	k.block(0.,.006,.0,.448,.058,.45,k.IRON)
	k.drum(.0,.069,.0,.191,.105,k.CAST,18,.148)
	k.drum(.0,.28,.0,.114,.36,k.IRON,16,.089)
	k.drum(.0,.659,.0,.095,.443,k.BLUE,20,.079)
	k.drum(.0,.934,.0,.112,.204,k.IRON,16)
	k.drum(.0,1.079,.0,.036,.145,k.STEEL,12)
	for y in [.149,.435,.825,.969,1.031]:
		k.drum(.0,y,.0,.13 if y<.9 else .12,.038,k.BRASS if y==.435 else k.CAST,16)
	for i in 8:
		var a=i*PI*.25
		k.drum(sin(a)*.161,.103,cos(a)*.161,.014,.041,k.STEEL,6)
	for d in [-1.,1.]:
		k.block(.044*d,1.114,.0,.018,.206,.068,k.IRON)
		k.block(d*.18,.044,-.176,.033,.02,.032,k.STEEL)
	k.tube(Vector3(-.074,PIVOT.y,.0),Vector3(.074,PIVOT.y,.0),.028,k.BRASS,12)
	k.tube(Vector3(.0,.898,.0),Vector3(.0,.92,-.264),.046,k.CAST,12)
	k.tube(Vector3(.0,.921,-.264),Vector3(.0,.787,-.274),.044,k.BRASS,12)
	k.drum(.0,.786,-.274,.054,.029,k.IRON,14)
	# Galvanized pail beneath the spout. A dark interior and a separate
	# water surface keep the rim visible in the overhead view.
	k.drum(.0,.163,-.318,.118,.317,k.STEEL,18,.146)
	k.drum(.0,.323,-.318,.136,.006,k.INK,18)
	k.ring(Vector3(.0,.0,-.318),.146,.322,.012,k.BRASS,18)
	k.ring(Vector3(.0,.0,-.318),.123,.05,.012,k.IRON,18)
	for edge in [-1.,1.]:k.beam(Vector3(.143*edge,.268,-.318),Vector3(.062*edge,.415,-.202),.008,k.CAST)
	k.tube(Vector3(-.064,.414,-.201),Vector3(.064,.414,-.201),.012,k.WOOD,8)
	meshes.water=k.finish()
	k=Forge.new(139)
	k.tube(Vector3(.0,.0,-.09),Vector3(.0,.0,ARM),.025,k.IRON,12,.015)
	k.tube(Vector3(-.111,.0,ARM),Vector3(.111,.0,ARM),.021,k.WOOD,12)
	for d in [-1.,1.]:
		k.tube(Vector3(.101*d,.0,ARM),Vector3(.115*d,.0,ARM),.024,k.BRASS,10)
	k.tube(Vector3(.0,.0,.297),Vector3(.0,.0,.324),.023,k.STEEL,10)
	meshes.lever=k.finish()
	k=Forge.new(140)
	k.drum(.0,-.225,.0,.013,.466,Color(.51,.695,.732,.3),7,.021)
	meshes.jet=k.finish()

func _table():
	var k=Forge.new(156)
	for x in [-.327,.327]:
		for z in [-.214,.214]:
			k.block(x,.411,z,.064,.839,.063,k.WOOD,Vector3(.0,.0,-x*.115))
			k.block(x,.082,z,.074,.094,.07,k.CAST)
		k.beam(Vector3(x,.172,-.215),Vector3(x,.172,.215),.064,k.WOOD)
	k.block(.0,.19,.0,.706,.069,.071,k.WOOD)
	for i in 5:k.block(.0,.852,(i-2)*.119,.838,.079,.115,k.tint(k.WOOD))
	for x in [-.394,.394]:k.block(x,.864,.0,.029,.102,.601,k.CAST)
	k.block(.0,.912,-.26,.83,.137,.032,k.WOOD)
	k.block(.0,.902,.165,.596,.028,.212,k.IRON)
	k.block(.0,.92,.164,.524,.011,.179,k.CAST)
	for x in [-.194,.195]:
		k.drum(x,.943,.165,.059,.049,k.IRON,12)
		k.drum(x,.971,.165,.029,.022,k.STEEL,8)
	for j in 4:
		k.tube(Vector3(.134,.924,-.171+.061*j),Vector3(.32,.924,-.171+.061*j),.027,k.BRASS if j==1 else k.IRON,8)
	k.block(-.194,.955,-.097,.25,.134,.198,k.BLUE)
	k.block(-.194,1.02,-.097,.267,.021,.208,k.CAST)
	k.block(-.194,.987,.011,.057,.044,.014,k.BRASS)
	meshes.shop=k.finish()
	k=Forge.new(150)
	k.tube(Vector3(.0,.0,.117),Vector3(.0,-.026,-.115),.021,k.WOOD,9)
	k.block(.0,-.026,-.111,.117,.044,.039,k.STEEL)
	k.block(.0,-.022,.105,.047,.031,.028,k.BRASS)
	meshes.tool=k.finish()

func _place(parent:Node3D,key:String):
	var m=MeshInstance3D.new()
	m.name=key
	m.material_override=metal
	m.mesh=meshes[key]
	parent.add_child(m)
	return m

func available_hand(body)->int:
	return 0 if body.costume in ["technician","parent"] else 1

func prepare(body,job:String):
	if job=="":
		if body.work_device:
			body.work_device.visible=false
			body.work_action=""
		return
	if job!=body.work_action:
		if not body.work_device:
			body.work_device=Node3D.new()
			body.work_device.name="Tools"
			body.add_child(body.work_device)
		var base=body.work_device
		base.visible=true
		for node in base.get_children():node.visible=false
		if meshes.is_empty():
			_pump()
			_table()
		var hand=available_hand(body)
		var offset=REACH if hand==1 else -REACH
		if not base.has_node(NodePath(job)):
			var machine=Node3D.new() if job=="carpenter" else _place(base,job)
			if job=="carpenter":
				machine.name="carpenter"
				base.add_child(machine)
			if job=="water":
				machine.position=Vector3(offset,.0,PIVOT.z)
				_place(machine,"lever").position=Vector3(.0,PIVOT.y,.0)
				_place(machine,"jet").position=Vector3(.0,.779,-.274)
			else:
				machine.position=Vector3(offset*.71,.0,-.658)
				_place(machine,"tool")
		body.work_anchor=base.get_node(NodePath(job))
		body.work_anchor.position.x=offset if job=="water" else offset*.71
		body.work_anchor.visible=true
		body.work_action=job
		body.tool_hand=hand
		body.work_arm=body.work_anchor.get_child(0)

static func gesture(body,moment:float):
	var arm=body.work_arm
	var cycle=moment*(3.4+.206*sin(body.pulse))+body.pulse
	var sign_x=-1. if body.tool_hand==0 else 1.
	if body.work_action=="water":
		var phase=sin(cycle+.08*sin(cycle))
		var angle=.213*phase+.02
		arm.rotation.x=angle
		body.work_contact=arm.position+body.work_anchor.position+arm.basis*Vector3(.0,.0,ARM)
		var speed=clampf(.63+.43*sin(cycle-.91),.16,1.)
		body.work_anchor.get_child(1).scale=Vector3(speed,1.,speed)
		body.work_bend=.087+.049*phase
		body.work_slope=-.061-.085*phase
	elif body.work_action in ["shop","carpenter"]:
		var wave=.5+.5*sin(cycle*1.42)
		arm.rotation.x=.12+.76*wave
		arm.position=Vector3(sign_x*.054,1.004+.071*wave,.208+.014*cos(cycle*1.42))
		body.work_contact=body.work_anchor.position+arm.position
		body.work_bend=.123+.039*(1.-wave)
		body.work_slope=-.322+.29*wave
