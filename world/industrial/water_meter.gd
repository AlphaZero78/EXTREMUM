extends Node3D
## Seventh city public water account. Both counters are part of the physical
## machine and share its lighting. This node has no simulation or input loop.
const Parts=preload("res://world/industrial/water_instruments.gd")
const Optics=preload("res://world/industrial/water_optics.gdshader")
const BODY_FILE="res://world/industrial/water_body.res"
const DRIVE_TIME=.82
var casing:MeshInstance3D
var material:ShaderMaterial
var hands:Array[MeshInstance3D]=[]
var wheels:Array[MeshInstance3D]=[]
var column:MeshInstance3D
var indicator:MeshInstance3D
var values=Vector2i(-1,-1)
var _origin=Vector2.ZERO
var _shown=Vector2.ZERO
var _begin:PackedFloat64Array
var _goal:PackedFloat64Array
var _time=0.
var _pending:Dictionary={}

func _mount(part:String,mesh:ArrayMesh,where:Vector3,paint:Material,shadows:=false)->MeshInstance3D:
	var item=MeshInstance3D.new()
	item.name=part
	item.mesh=mesh
	item.material_override=paint
	item.position=where
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	return item

func prepare(town)->void:
	if casing!=null:return
	material=town.mat.house.duplicate()
	material.set_shader_parameter("snow",0.)
	material.set_shader_parameter("grid",1.)
	material.set_shader_parameter("dark",.7)
	material.set_shader_parameter("focus_glow",0.)
	material.set_shader_parameter("surface_detail",.216)
	var build=Parts.new()
	var body=load(BODY_FILE) if ResourceLoader.exists(BODY_FILE) else build.assemble()
	casing=_mount("Waterworks",body,Vector3.ZERO,material,true)
	var glass=ShaderMaterial.new()
	glass.shader=Optics
	_mount("Crystal",build.glazing(),Vector3.ZERO,glass)
	for row in range(2):
		var x=Parts.DIAL_X*(-1. if row==0 else 1.)
		var label="Daily" if row==0 else "Demand"
		var pivot=Vector3(x,Parts.DIAL_Y,.471)
		hands.append(_mount(label+"Hand",build.hand(row==1),pivot,material))
		var drum=build.counter(row==1)
		for j in 4:
			var p=Vector3(x+(j-1.5)*Parts.DRUM_PITCH,Parts.DRUM_Y,Parts.DRUM_Z)
			wheels.append(_mount(label+str(j+1),drum,p,material))
			_begin.append(0.)
			_goal.append(0.)
	var point=Vector3(Parts.GLASS_X,Parts.LEVEL_MIN,Parts.GLASS_Z)
	column=_mount("Volume",build.liquid(),point,material)
	indicator=_mount("Float",build.float_cap(),point,material)
	_pose(0.)
	if not _pending.is_empty():
		set_reading(_pending)
		_pending={}

func set_reading(info:Dictionary)->void:
	# The supplied 'used' already includes voluntary reductions. Do not
	# deduct them a second time. Housing capacity is not ticket eligibility.
	var daily=maxi(0,int(info.get("daily",0)))
	var used=maxi(0,int(info.get("used",0)))
	if casing==null:
		_pending={"daily":daily,"used":used}
		return
	var pair=Vector2i(daily,used)
	if pair==values:return
	var first=values.x<0
	values=pair
	_origin=_shown
	for row in 2:
		var code="%04d"%clampi(values[row],0,9999)
		for j in 4:
			var i=4*row+j
			var current=wheels[i].rotation.x
			var target=float(int(code[j]))*Parts.STEP
			_begin[i]=current
			_goal[i]=current+wrapf(target-current,-PI,PI)
	if first:
		# Install a correct reading even if the game is paused on entry.
		_origin=Vector2(values)
		_time=DRIVE_TIME
	else:
		_time=0.
	_pose(_time)

func advance(dt:float)->void:
	if dt<=0. or values.x<0 or _time>=DRIVE_TIME:return
	_time=minf(_time+dt,DRIVE_TIME)
	_pose(_time)

func _pose(at:float)->void:
	var step=smoothstep(0.,DRIVE_TIME,at)
	var amount=Vector2(values) if values.x>=0 else Vector2.ZERO
	_shown=_origin.lerp(amount,step)
	# Damped motion only while a new value engages. Resting hands are exact.
	var spring=sin(step*PI)*sin(step*TAU)*.043
	for row in 2:
		var actual=_shown[row]+spring*(amount[row]-_origin[row])
		hands[row].rotation.z=Parts.POINTER_START-Parts.SWEEP*clampf(actual/Parts.LIMIT,0.,1.)
		for j in 4:
			var i=row*4+j
			if _begin[i]==_goal[i]:continue
			var delay=.052*(3-j)
			var phase=smoothstep(delay,.575+delay,at)
			wheels[i].rotation.x=lerpf(_begin[i],_goal[i],phase)
	# The top of the column is at 120%, with a fixed red band at 100%.
	var ratio=(_shown.y/_shown.x if _shown.x>0. else (1.2 if _shown.y>0. else 0.))
	var height=Parts.LEVEL_SPAN*clampf(ratio*100./Parts.PERCENT,0.,1.)
	column.visible=height>.0001
	column.scale.y=maxf(height,.0001)
	indicator.position.y=Parts.LEVEL_MIN+height
