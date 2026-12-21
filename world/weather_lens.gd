extends RefCounted
const Air=preload("res://sim/air.gd")
const Survey=preload("res://world/air_survey.gd")
const MODES=["temp","wind","heat"]
const STOPS={
	"wind":["291b58","313a90","1f6ed0","139dc4","40c3bd","d1d78a","ffb345","e96832","bb3150"],
	"temp":["23194b","343284","215cb2","338bcf","68bdd6","bbd5c9","f6c377","ed732e","bc2d27"],
	"absolute":["201646","2c2e75","204c9f","1c6fc7","2998d1","5bbccd","afd6e7","eea559","bc321f"],
	"heat":["303090","2554af","2774c7","2f98da","4ab5ea","85d5ec","ead4ac","ff9d3a","ff4316"]
}
var field=Survey.new()
var preview:Dictionary={}
var wind_town
var wind_at:=-1
var surface:MeshInstance3D
var layer_material:ShaderMaterial
var ramp:={}
var quiver:MultiMeshInstance2D
var arrows:MultiMesh
var points:=PackedVector2Array()
var age:=PackedFloat32Array()
var visible_mode:=""
var mark_extent:=Vector2()
var blend:=0.
var still:=false

func sample(v)->Dictionary:
	return v.estimate if preview.is_empty() else preview

func sync_air(app=null):
	var wanted=-1 if preview.is_empty() else int(preview.at)
	if wanted==wind_at:return
	if wanted>=0 and app!=null:
		wind_town=app.town
		wind_town.outlook_wind({"bearing":preview.weather.wind,"wind":clampf(.25+preview.weather.storm,.24,1.25)})
	elif is_instance_valid(wind_town):
		wind_town.outlook_wind({})
		wind_town=null
	wind_at=wanted

func install(cam:Camera3D,layer:CanvasLayer)->void:
	for name in STOPS:
		var gradient=Gradient.new()
		var stops:=PackedColorArray()
		var offsets:=PackedFloat32Array()
		for j in STOPS[name].size():
			stops.append(Color(STOPS[name][j]))
			offsets.append(float(j)/float(STOPS[name].size()-1))
		gradient.offsets=offsets
		gradient.colors=stops
		var table=GradientTexture1D.new()
		table.width=256
		table.gradient=gradient
		ramp[name]=table
	surface=MeshInstance3D.new()
	surface.name="WeatherLens"
	surface.visible=false
	var quad=QuadMesh.new()
	quad.size=Vector2(2,2)
	surface.mesh=quad
	surface.extra_cull_margin=16384.
	surface.ignore_occlusion_culling=true
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layer_material=ShaderMaterial.new()
	layer_material.shader=preload("res://world/atmosphere.gdshader")
	layer_material.render_priority=119
	layer_material.set_shader_parameter("span",Survey.SPAN)
	surface.material_override=layer_material
	cam.add_child(surface)
	quiver=MultiMeshInstance2D.new()
	quiver.name="WeatherArrows"
	quiver.visible=false
	arrows=MultiMesh.new()
	arrows.transform_format=MultiMesh.TRANSFORM_2D
	arrows.use_colors=true
	var kite:=QuadMesh.new()
	kite.size=Vector2(32,14)
	arrows.mesh=kite
	quiver.multimesh=arrows
	var ink=ShaderMaterial.new()
	ink.shader=preload("res://world/wind_ink.gdshader")
	quiver.material=ink
	layer.add_child(quiver)

func enabled(app)->bool:
	var ui=app.ui
	return ui.layer in MODES and ui.state=="play" and not ui.s.ended and ui.s.events.is_empty() and not app.street.active and not app.looking_back and not app.film.playing() and ui.place_kind=="" and not app.routes.active and app.following<0 and ui.page in ["","inspect","lesson","crew","transfer","relief","works","crew_names","mine"]

func close()->void:
	preview={}
	sync_air()
	visible_mode=""
	surface.visible=false
	quiver.visible=false
	blend=.0

func sync(app,delta:float)->void:
	if not enabled(app):
		if visible_mode!="":close()
		return
	var v=app.ui
	sync_air(app)
	var change:=field.update(v,app.town.lib.terrain)
	var mode:String=v.layer
	if visible_mode!=mode:
		layer_material.set_shader_parameter("channel",MODES.find(mode))
		layer_material.set_shader_parameter("homes",field.heat_map)
		layer_material.set_shader_parameter("traces",field.wind_map)
		visible_mode=mode
	layer_material.set_shader_parameter("colours",ramp["absolute" if mode=="temp" and field.fixed_range else mode])
	surface.visible=true
	quiver.visible=mode=="wind"
	blend=1. if v.reduce else minf(blend+delta*6.,1.)
	layer_material.set_shader_parameter("alpha_scale",blend)
	layer_material.set_shader_parameter("extents",field.scale)
	layer_material.set_shader_parameter("shares",field.heat)
	layer_material.set_shader_parameter("furnace",field.works)
	layer_material.set_shader_parameter("pressure_ratio",field.district_scale)
	layer_material.set_shader_parameter("weather",Vector3(field.ambient,field.pressure,field.sun))
	layer_material.set_shader_parameter("dark",field.night)
	var served:=Vector3(1.,0.,0.)
	if not v.lesson:
		var hot:Dictionary=sample(v).hot
		for j in 3:served[j]=float(hot.need[j]>0)
	layer_material.set_shader_parameter("serving",served)
	if mode=="wind":
		if mark_extent!=v.size or v.reduce!=still or change:
			mark_extent=v.size
			still=v.reduce
			reset_flow()
		move_arrows(app.town.cam,delta)

func reset_flow()->void:
	var count:=clampi(roundi(mark_extent.x*mark_extent.y/1672.),430,1920)
	points.resize(count)
	arrows.instance_count=count
	age.resize(count)
	for i in count:
		reseed(i,0.,true)

func reseed(i:int,clock_value:float,uniformly:bool)->void:
	var across:=maxi(1,roundi(sqrt(float(points.size())*mark_extent.x/mark_extent.y)))
	var down:=maxi(1,ceili(float(points.size())/across))
	var jitter:=fposmod(clock_value*.001987+float(i)*.61803,.83)
	var v:=fposmod(float(i)*.3747+clock_value*.002174,.77)
	points[i]=Vector2((i%across+.085+jitter)*mark_extent.x/across,(floori(float(i)/across)+.115+v)*mark_extent.y/down)
	age[i]=fposmod(float(i)*.31817,1.) if uniformly else 0.

func move_arrows(cam:Camera3D,delta:float)->void:
	# The visible angle is the derivative of the perspective projection.
	# A north wind therefore still blows south after rotating the camera.
	var origin:=cam.global_position
	var right:=cam.global_basis.x
	var upper:=cam.global_basis.y
	var forward:=-cam.global_basis.z
	var step:=2.*tan(deg_to_rad(cam.fov*.5))/mark_extent.y
	var half:=mark_extent*.5
	var bounds:=Rect2(Vector2(-21,-21),mark_extent+Vector2(42,42))
	var clock_value:=float(Time.get_ticks_msec())
	for i in points.size():
		var p:=points[i]
		var film:=(p-half)*step
		var ray:=forward+right*film.x-upper*film.y
		if ray.y>=-.025:
			arrows.set_instance_color(i,Color(0.,0.,0.,0.))
			continue
		var hit:=origin-ray*(origin.y/ray.y)
		var sample:=Survey.bilinear(field.current,Vector2(hit.x,hit.z)/Survey.STEP+Vector2(Survey.MID,Survey.MID))
		var wind:=Vector3(sample.r,0.,sample.g)
		var depth:=forward.dot(wind)
		var dir:=Vector2(right.dot(wind)-film.x*depth,-upper.dot(wind)-film.y*depth).normalized()
		var reach:=maxf(absf(hit.x),absf(hit.z))
		var speed:=clampf(wind.length(),.12,1.84)
		var fraction:=clampf(speed*field.pressure/field.scale.y,.0,1.)
		if not still:
			age[i]+=delta*(.38+.115*speed)
			p+=dir*delta*(12.+(22.+field.pressure*1.63)*speed)
			points[i]=p
			if age[i]>=1. or not bounds.has_point(p):
				reseed(i,clock_value,false)
				arrows.set_instance_color(i,Color(0.,0.,0.,0.))
				continue
		var a:=.89 if still else smoothstep(.0,.13,age[i])*(1.-smoothstep(.72,1.,age[i]))
		a*=(1.-smoothstep(161.,208.,reach))*blend
		var len:=.67+.55*fraction
		var transform:=Transform2D(dir*len,Vector2(-dir.y,dir.x)*(.89+.22*fraction),p)
		arrows.set_instance_transform_2d(i,transform)
		arrows.set_instance_color(i,Color(.94,.983,1.,a))
