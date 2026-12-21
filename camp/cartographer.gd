extends RefCounted
const R=preload("res://camp/rules.gd")
const A=R.A
const Land=preload("res://camp/portals.gd")
const EXTENT=Vector2(2304,1536)
const CORNER=Vector2(-332,-248)
const SCALE=.75
var g
var vp:SubViewport
var view:Camera3D
var scene:Node3D
var material:ShaderMaterial
var elevation:Image
var regions:Image
var quality=2
var mask=PackedVector4Array()
var names=["home"]
var grid={}
var pins={}
var alpha=0.
var center=Vector2(820.,409.)
var target=center
var drift=Vector2.ZERO
var zoom=1.29
var aim=1.29
var margin=0.
var tilt=.575
var width=1600.
var height=900.
var selected=""
var page="trip"
var legend="terrain"
var hovering=""
var active=false
var age=0.
var moved=false
var routes={}
var selected_kit=false
var selected_workers=-1
var selected_track="valley"
var quota="share"
var prior_eye=[]
var retire=.0
var still=false
var showed=-1
var visible_ids=[]
var hoverpos=Vector2.ZERO
var commands={}
var open_cost=0.
var slots=[]
var land_shader=preload("res://camp/contours.gdshader")
var mouse=Vector2.ZERO
var last_move=0.
var last_layout=0
var last_size=Vector2.ZERO
var plate_hash=""
var taste=0.
var greyout=0.
var glow_time=.0
var day_level=.0
var summer_phase=.0
var wind_shift=.0
var control_mode=.0
var supply_mode=.0
var plates:ShaderMaterial
var vapor:ShaderMaterial
var fans=[]
var trails={}
var viewing=""
var last_gate=""
var shadow_light:DirectionalLight3D

func unpack_map():
	var f=FileAccess.open("res://assets/atlas/fold.dat",FileAccess.READ)
	var magic=f.get_buffer(4).get_string_from_ascii()
	assert(magic=="VER1")
	var w=f.get_32()
	var h=f.get_32()
	for j in 3:
		var compressed=f.get_32()
		var length=f.get_32()
		var bytes=f.get_buffer(compressed).decompress(length,FileAccess.COMPRESSION_DEFLATE)
		var data=Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,bytes)
		if j!=2:data.generate_mipmaps()
		material.set_shader_parameter(["relief","rock","borders"][j],ImageTexture.create_from_image(data))
		if j==0:elevation=data
		if j==2:regions=data
	f.close()

func prepare(root:Node,game,render_scale:int):
	if vp!=null:return
	g=game
	quality=render_scale
	for item in A.SITES:names.append(item)
	for i in names.size():mask.append(Vector4(.0,.0,.0,.0))
	vp=SubViewport.new()
	vp.name="Watershed"
	vp.size=Vector2i(1600,900)
	vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
	vp.own_world_3d=true
	vp.handle_input_locally=false
	vp.gui_disable_input=true
	root.add_child(vp)
	scene=Node3D.new()
	vp.add_child(scene)
	view=Camera3D.new()
	scene.add_child(view)
	view.projection=Camera3D.PROJECTION_ORTHOGONAL
	view.keep_aspect=Camera3D.KEEP_WIDTH
	view.near=4.
	view.far=5820.
	view.current=true
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("74859b")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("afc6df")
	env.ambient_light_energy=.95
	env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	view.environment=env
	var light=DirectionalLight3D.new()
	shadow_light=light
	scene.add_child(light)
	light.rotation=Vector3(-.84,-1.854,.0)
	light.light_color=Color("ffecd5")
	light.light_energy=1.296
	light.shadow_enabled=false
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance=655.
	light.shadow_bias=.026
	light.shadow_normal_bias=.52
	light.shadow_blur=1.08
	material=ShaderMaterial.new()
	material.shader=land_shader
	unpack_map()
	var mesh=PlaneMesh.new()
	mesh.size=EXTENT
	mesh.subdivide_width=767 if quality>0 else 485
	mesh.subdivide_depth=511 if quality>0 else 323
	var ground=MeshInstance3D.new()
	ground.mesh=mesh
	ground.extra_cull_margin=230.
	ground.material_override=material
	ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene.add_child(ground)
	ground.position=Vector3(820,0,520)
	place_miniatures()
	resize(Vector2(width,height))

func release():
	if vp!=null:
		vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
		vp.queue_free()
	vp=null
	scene=null
	view=null
	ground_cache.clear()
	pins.clear()
	fans.clear()
	trails.clear()
	plates=null
	vapor=null
	shadow_light=null
	elevation=null
	regions=null
	material=null
	g=null

func make_plume(parent:Node3D,id:String,pt:Vector3):
	var vapor_mesh=QuadMesh.new()
	vapor_mesh.size=Vector2(18.,32.)
	vapor_mesh.center_offset=Vector3(0.,16.,0.)
	var vent=MeshInstance3D.new()
	vent.mesh=vapor_mesh
	vent.position=pt
	vent.rotation.x=-.46
	vent.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vent.material_override=vapor
	vent.extra_cull_margin=22.
	vent.set_instance_shader_parameter("seed",pt.x*.265+pt.z*.37)
	parent.add_child(vent)
	trails[vent]=id

func install_landmark(site:Node3D,id:String):
	site.material_override=plates
	site.rotation.y=.003
	site.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	if id=="boreal":
		var hub=Land.new(571).propeller()
		for loc in Land.FAN_PLACES:
			var wheel=MeshInstance3D.new()
			wheel.position=loc
			wheel.mesh=hub
			wheel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			wheel.material_override=plates
			site.add_child(wheel)
			fans.append(wheel)
	for pt in Land.EXHAUST[id]:make_plume(site,id,pt)

func place_miniatures():
	plates=ShaderMaterial.new()
	plates.shader=preload("res://camp/papercity.gdshader")
	vapor=ShaderMaterial.new()
	vapor.shader=preload("res://camp/vent.gdshader")
	var surface=StandardMaterial3D.new()
	surface.vertex_color_use_as_albedo=true
	surface.vertex_color_is_srgb=true
	surface.roughness=.73
	surface.cull_mode=BaseMaterial3D.CULL_DISABLED
	for id in names:
		var m=MeshInstance3D.new()
		var kit=Land.new(735+posmod(id.hash(),99991))
		var point=A.point(id)
		m.mesh=kit.settlement(id,mini(14,g.s.buildings.size()-2))
		m.position=Vector3(point.x,level_at(point)+.52,point.y)
		m.material_override=surface
		m.rotation.y=sin(id.hash())*.29
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible=false
		scene.add_child(m)
		pins[id]=m
		if id in A.CITIES:install_landmark(m,id)
		var base=MeshInstance3D.new()
		var skirt=PlaneMesh.new()
		skirt.size=Vector2(63,47) if id=="home" else Vector2(65,57) if id in A.CITIES else Vector2(43,36)
		base.mesh=skirt
		base.position=Vector3(.8,.11,1.2)
		var ink=ShaderMaterial.new()
		ink.shader=preload("res://camp/foundation.gdshader")
		base.material_override=ink
		m.add_child(base)
	showed=g.s.buildings.size()

func resize(size:Vector2):
	width=size.x
	height=size.y
	if last_size!=size:
		var amount=1.14 if quality>1 else 1. if quality else .83
		vp.size=Vector2i(roundi(width*amount),roundi(height*amount))
		last_size=size

func level_at(point:Vector2)->float:
	if elevation==null:return .0
	var pix=(point-CORNER)/SCALE
	return 182.*elevation.get_pixel(clampi(roundi(pix.x),0,3071),clampi(roundi(pix.y),0,2047)).r

var ground_cache={}
func along_route(key:String,predicted:=false)->PackedVector2Array:
	var source=g.chosen_way(key)
	var alt=g.c.routes.get(key,{}).get("pass",false)
	var trip=g.team_at(key)
	if trip.get("purpose","")=="link":alt=trip.mode=="pass"
	if key==selected and predicted:alt=selected_track=="pass"
	var tag=key+str(alt)+source
	if tag in ground_cache:return ground_cache[tag]
	var line=A.along(key,source,alt)
	ground_cache[tag]=line
	return line

func path_to(key:String,hint:=false)->PackedVector2Array:
	var list=PackedVector2Array()
	for id in g.trail_nodes(key):
		var trail=along_route(id,hint and id==key)
		if not list.is_empty():list.append_array(trail.slice(1))
		else:list.append_array(trail)
	return list

func project(pt:Vector2,up:=.0)->Vector2:
	return Vector2(width,height)*.5+(plane(pt,up)-center)*zoom

func plane(pt:Vector2,up:=.0)->Vector2:
	return Vector2(pt.x,pt.y*cos(tilt)-(level_at(pt)+up)*sin(tilt))

func screen(pt:Vector2)->Vector2:
	return (pt-Vector2(width,height)*.5)/zoom+center

func unproject(pt:Vector2)->Vector2:
	var flat=screen(pt)
	var guess=Vector2(flat.x,flat.y/cos(tilt))
	for k in 5:guess.y=lerpf(guess.y,(flat.y+level_at(guess)*sin(tilt))/cos(tilt),.625)
	return guess

func identify(pt:Vector2)->String:
	if regions==null:return ""
	var world=unproject(pt)
	var px=(world-CORNER)/SCALE
	if px.x<0. or px.x>3071 or px.y<0 or px.y>2047:return ""
	var id=names[regions.get_pixel(int(px.x),int(px.y)).r8]
	if id!="home" and g.team_at(id).is_empty():
		if legend=="control" and id not in A.POST:return ""
		if legend=="supply" and not id in g.s.explored:return ""
	return id if id in visible_ids else ""

func visible_screen()->Vector2:
	return Vector2(width-(460. if selected!="" else .0),height)

func clamp_focus():
	var margin_x=width*.5/aim
	var margin_y=height*.5/aim
	var near_limit=CORNER.y*cos(tilt)+margin_y
	var far_limit=(EXTENT.y+CORNER.y)*cos(tilt)-margin_y-23.
	target.x=clampf(target.x,CORNER.x+margin_x+6.,CORNER.x+EXTENT.x-margin_x-6.)
	target.y=clampf(target.y,near_limit+4.,maxf(near_limit+5.,far_limit))

func by(d:Vector2):
	viewing=""
	target-=d/zoom
	clamp_focus()
	center=target
	last_move=age
	moved=true

func zoom_at(p:Vector2,factor:float):
	var pt=screen(p)
	if selected in A.CITIES and selected in g.s.explored and p.distance_to(project(A.point(selected)))<100. and factor>1. and aim>2.1:
		viewing=selected
	viewing="" if aim*factor<2.2 else viewing
	aim=limit_scale(aim*factor)
	if viewing!="" and viewing==selected:
		target=plane(A.point(viewing))+Vector2(201./aim,-5.)
		clamp_focus()
		moved=true
		last_move=age
		return
	target=pt-(p-Vector2(width,height)*.5)/aim
	clamp_focus()
	moved=true
	last_move=age

func limit_scale(value:float)->float:
	return clampf(value,maxf(.73,maxf(width/2270.,height/(1480.*cos(tilt)))),18.74 if selected in A.CITIES and selected in g.s.explored else 4.51)

func inspect_entrance():
	if not active or selected not in A.CITIES or selected not in g.s.explored:return
	if aim>5.:
		aim=1.39
		where(selected)
		return
	viewing=selected
	aim=limit_scale(15.96)
	target=plane(A.point(selected))+Vector2(201./aim,-5.)
	clamp_focus()
	moved=true

func where(key:String):
	viewing=""
	if aim>4.48:aim=1.39
	if key=="" or key=="home":
		home()
		return
	var place=A.point(key)
	aim=limit_scale(maxf(1.41 if place.x>1210. or place.y<175. else 1.24,aim))
	target=plane(place)+Vector2(204./aim,-39./aim)
	clamp_focus()
	moved=true

func frame_journey(id:String):
	viewing=""
	var origin=plane(A.HOME)
	var end=plane(A.point(id))
	aim=limit_scale(minf(1.47,minf((width-784.)/maxf(484.,absf(end.x-origin.x)+80.),(height-364.)/maxf(260.,absf(end.y-origin.y)+105.))))
	target=(origin+end)*.5+Vector2(167./aim,-54./aim)
	clamp_focus()
	moved=true

func home():
	viewing=""
	selected=""
	aim=limit_scale(maxf(1.12,minf(width/1186.,height/663.)))
	target=plane(A.HOME)+Vector2(-21.,-12.)
	clamp_focus()
	moved=false

func whole():
	viewing=""
	aim=limit_scale(minf(width/1930.,height/1181.))
	target=Vector2(823.,399.)
	clamp_focus()
	moved=true

func choose(id:String):
	if id!=selected or id!="" and g.team_at(id).is_empty():
		selected_kit=false
		selected_workers=-1
		selected_track="pass" if g.c.routes.get(id,{}).get("pass",false) else "valley"
	selected=id
	page="trip"
	if id!="":
		if not g.team_at(id).size() and id in g.s.explored:
			page="command" if id in g.c.front or id in g.c.towns and g.c.towns[id].rule else "relations" if id in A.POST else "link"
		where(id)
		if id in g.c.front or g.team_at(id).size():frame_journey(id)

func start(host,game,canvas:Vector2,instant:bool,point:=""):
	prepare(host,game,host.town.quality)
	resize(canvas)
	still=instant
	if not active:
		if not moved:
			if g.s.explored.size()>=4:whole()
			else:home()
		if not still and age<=.002:
			zoom=aim*1.5
			center=target+Vector2(34.,12.)
		else:center=target;zoom=aim
		active=true
		vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	if point!="":choose(point)
	visuals(0.,true)

func hide_chart():
	active=false
	if vp:vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
	hovering=""

func visuals(dt:float,snap:=false):
	if not active:return
	age+=dt
	var blend=1. if still else 1.-exp(-dt*8.783)
	zoom=lerpf(zoom,aim,blend)
	center=center.lerp(target,blend)
	view.size=width/zoom
	if selected in A.CITIES and selected in g.s.explored:last_gate=selected
	var close=smoothstep(3.8,10.,zoom) if last_gate!="" else .0
	var visual_tilt=tilt+.357*close
	var offset=.0
	var ground_level=Vector4.ZERO
	if close>0.:
		var place=A.point(last_gate)
		var base=level_at(place)
		ground_level=Vector4(place.x,base,place.y,close)
		offset=place.y*cos(visual_tilt)-base*sin(visual_tilt)-plane(place).y
	shadow_light.shadow_enabled=close>.02
	view.near=lerpf(4.,86.,close)
	view.far=lerpf(5820.,937.,close)
	var look=Vector3(center.x,0,(center.y+offset)/cos(visual_tilt))
	view.position=look+Vector3(0,cos(visual_tilt),sin(visual_tilt))*lerpf(2800.,499.,close)
	material.set_shader_parameter("basin",ground_level)
	material.set_shader_parameter("coast",1. if last_gate=="delta" else .0)
	view.look_at(look)
	var time=R.season(g.s.time)
	var flow=1. if still or snap else 1.-exp(-dt*5.)
	control_mode=lerpf(control_mode,1. if legend=="control" else .0,flow)
	supply_mode=lerpf(supply_mode,1. if legend=="supply" else .0,flow)
	var fog=clampf((g.air.gust-5.)/11.,.015,.84)
	visible_ids=["home"]
	for i in names.size():
		var key=names[i]
		var known=key=="home" or key in g.s.explored
		var available=known or g.known_trail(key)
		var high=selected==key or hovering==key
		var active_duty=key in g.c.front
		var tint=.85 if active_duty else .6 if key in g.c.towns and g.c.towns[key].rule else .0
		var sight=1. if known else .543 if available else .0
		if not known and available and not g.team_at(key).is_empty():sight=.76
		if available and key!="home":visible_ids.append(key)
		var policy=.0
		if key in g.c.towns and known:
			var t=g.c.towns[key]
			policy=.46 if key in A.CITIES else .22
			if t.agreement or t.get("guard",false) or key in g.c.signed:policy=-.85
			if t.rule:policy=.76 if t.handover and t.unrest<3 else 1.
			if active_duty:policy=1.
		if legend=="supply":
			policy=.0
			if key in g.c.routes:
				var route=g.c.routes[key]
				policy=1. if g.route_loss(key) else -.86 if route.operating else .42
		var next_mask=Vector4(sight,1. if high else 0.,tint,policy)
		mask[i]=mask[i].lerp(next_mask,flow)
		pins[key].visible=known
	if showed!=g.s.buildings.size():
		var kit=Land.new(843)
		pins.home.mesh=kit.settlement("home",mini(14,g.s.buildings.size()-2))
		showed=g.s.buildings.size()
	material.set_shader_parameter("districts",mask)
	material.set_shader_parameter("clock",0. if still else age)
	material.set_shader_parameter("scales",zoom)
	var light=1. if snap else 1.-exp(-dt*(1.44 if g.c.long_mode else 6.))
	wind_shift=lerpf(wind_shift,.83 if g.seal() else fog*.73,light)
	summer_phase=lerpf(summer_phase,[.84,.49,.0,.27][time.q],light)
	day_level=lerpf(day_level,0. if g.is_day() else 1.,light)
	glow_time=lerpf(glow_time,sin(float(g.s.time%1440)*TAU/1440.),light)
	material.set_shader_parameter("overlay",Vector2(control_mode,supply_mode)*(1.-close))
	material.set_shader_parameter("gale",wind_shift)
	material.set_shader_parameter("thaw",summer_phase)
	material.set_shader_parameter("twilight",day_level)
	material.set_shader_parameter("light_angle",glow_time)
	plates.set_shader_parameter("twilight",day_level)
	plates.set_shader_parameter("zoom",zoom)
	vapor.set_shader_parameter("twilight",day_level)
	vapor.set_shader_parameter("gale",wind_shift)
	vapor.set_shader_parameter("presence",smoothstep(1.03,3.46,zoom))
	vapor.set_shader_parameter("clock",0. if still else age)
	for vent in trails:
		vent.visible=zoom>1.04 and not g.c.towns[trails[vent]].get("crisis",false)
	if not still and zoom>1.76 and not g.c.towns.boreal.get("crisis",false):
		for i in fans.size():fans[i].rotate_y((1.52+.23*i)*dt)
