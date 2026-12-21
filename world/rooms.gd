extends RefCounted
## Rooms use local coordinates within the valley. Only the cottage's opaque
## outer shell is swapped for the inner walls during a visit. Boarding rides
## the actual lead coach as it goes through the station.
const Passenger=preload("res://world/people/figure.gd")
const FrostGlass=preload("res://world/window.gdshader")
const Stationery=preload("res://world/architecture/stationery.gd")
const Tool=preload("res://world/forge.gd")
const Calendar=preload("res://data/catalog.gd")
var below
var home:MeshInstance3D
var signature:MeshInstance3D
var ink_for=""
var indoor:ShaderMaterial
var sill=[]
var compartment:Node3D
var cast
var panes=ShaderMaterial.new()
var lamps=[]
var daylight=[]
var location=""
var last_snow=-1.
var last_night=-1.
var was_inside=false
var was_aboard=false

func bulb(parent:Node3D,at:Vector3,tone:String,span:float,energy:float) -> OmniLight3D:
	var lamp=OmniLight3D.new()
	lamp.omni_range=span
	lamp.omni_attenuation=1.24
	lamp.light_energy=energy
	lamp.light_specular=.183
	lamp.shadow_blur=1.235
	lamp.light_color=Color(tone)
	lamp.light_size=.31
	lamp.position=at
	parent.add_child(lamp)
	return lamp

func initialize(town) -> void:
	compartment=Node3D.new()
	compartment.name="Compartments216"
	compartment.hide()
	town.cars[0].add_child(compartment)
	town.cars[0].layers|=Passenger.CABIN_SHADOW
	panes.shader=FrostGlass
	panes.set_shader_parameter("grit",town.grit)
	var mesh=ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.,1.]:
		for j in 8:
			var origin=Vector3((j-3.5)*1.201,3.27,1.487*side)
			for pt in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(1,1),Vector2(0,1),Vector2(0,0)]:
				mesh.surface_set_uv(pt)
				mesh.surface_set_normal(Vector3.BACK*side)
				mesh.surface_add_vertex(origin+Vector3((pt.x-.5)*1.026*side,(.5-pt.y)*1.116,0))
	mesh.surface_end()
	var glass=MeshInstance3D.new()
	glass.mesh=mesh
	glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glass.material_override=panes
	glass.name="SixteenPanes"
	compartment.add_child(glass)
	for x in [-4.804,-2.402,0.,2.402,4.804]:
		var lamp=bulb(compartment,Vector3(x,4.06,.0),"ffdaa8",3.569,1.04)
		lamp.omni_attenuation=1.08
		lamp.light_specular=.144
		lamp.light_size=.231
		lamp.shadow_bias=.019
		lamp.shadow_normal_bias=.213
		# The lamp hangs below an opaque roof. Buildings outside the
		# coach cannot shadow its seats, even if their combined AABB
		# happens to overlap one of the lamp's six shadow views.
		lamp.shadow_caster_mask=Passenger.CABIN_SHADOW
		lamp.shadow_opacity=.68
		lamps.append(lamp)
	# One broad return for each pair of windows. Keep the unlit side of
	# a passenger's face legible as the compartment passes the platform.
	for x in [-3.603,-1.201,1.201,3.603]:
		for side in [-1.,1.]:
			var pane=bulb(compartment,Vector3(x,3.362,1.704*side),"c0deef",2.213,.206)
			pane.light_specular=.192
			pane.light_size=.631
			pane.omni_attenuation=.797
			pane.visible=false
			daylight.append(pane)

func make_home(town) -> void:
	indoor=town.mat.house.duplicate()
	indoor.set_shader_parameter("snow",0.)
	indoor.set_shader_parameter("focus_glow",0.)
	home=MeshInstance3D.new()
	home.mesh=town.lib.get_part("interior")
	home.material_override=indoor
	home.name="CottageInside"
	home.position=town.buildings.house.position
	home.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	town.add_child(home)
	signature=MeshInstance3D.new()
	signature.material_override=indoor
	signature.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	home.add_child(signature)
	sill=[
		bulb(home,Vector3(.02,2.8,.24),"ffdaa3",5.13,1.472),
		bulb(home,Vector3(-2.005,1.758,-.746),"ffdbad",1.89,1.169),
		bulb(home,Vector3(.65,1.01,-1.143),"ff8e4e",2.931,1.117),
		bulb(home,Vector3(-2.79,2.1,-2.62),"aacdec",4.36,.957)
	]
	sill[1].light_specular=.043
	sill[2].light_specular=.043
	if town.quality>0:
		sill[0].shadow_enabled=true
		sill[0].shadow_bias=.022
		sill[0].shadow_normal_bias=.33
		sill[0].shadow_opacity=.63

func select(town,where:String):
	location=where
	town.adjust_shadow_range()
	if where=="seventh":
		if not below:
			below=load("res://world/seventh.gd").new()
			town.add_child(below)
			below.prepare(town)
		below.activate(town)
	elif below and below.opened:below.deactivate(town)
	if where=="interior" and not home:make_home(town)
	if home:home.visible=where=="interior"
	town.buildings.house.visible=where!="interior"

func fill_in(g,affected:=-1):
	if not signature:return
	if affected>=0 and g!=null:
		fill_shortage(g,affected)
		return
	if g==null or g.s.certificates.is_empty():
		signature.hide()
		return
	var cert=g.s.certificates[0]
	var who=g.household(cert[1])
	var date=Calendar.date(cert[0],true) if g.s.mode!="lesson" else "冬季　第一夜"
	if ink_for!=who+"|"+date:
		var writer=Stationery.new()
		var tool=Tool.new()
		writer.bind(tool,"receipt",false)
		writer.sign_receipt(who,date)
		signature.mesh=tool.finish()
		ink_for=who+"|"+date
	signature.show()

func fill_shortage(g,hid:int):
	var report=g.s.live.shortages
	var house=g.s.homes[hid]
	var subject=g.s.notes.collapse
	var amount=report.homes[hid][g.ESSENTIAL.keys().find(subject)]
	var missing=str(amount)+(" 人失温" if subject=="heat" else " 份")
	var stamp=Calendar.date(report.at,true)
	var name_id=g.household(hid)
	var key="warning|"+stamp+"|"+name_id+"|"+house.address+"|"+subject+missing
	if ink_for!=key:
		var tool=Tool.new()
		var writer=Stationery.new()
		writer.bind(tool,"receipt",false)
		writer.relief_sheet(name_id,house.address,stamp,g.ESSENTIAL[subject][0],missing)
		signature.mesh=tool.finish()
		ink_for=key
	signature.show()

func passenger_present(town)->bool:
	return town.train.visible and town.train_kind=="passenger" and town.train.position.x> -107. and town.train.position.x<124.

func animate_home(town):
	var power=town.power("city")
	var warmth=clampf(town.power("house"),0.,1.)
	var night=town.dusk
	var fire=1.+.07*sin(town.elapsed*4.1)+.039*sin(town.elapsed*13.8)
	sill[0].light_energy=(1.025+night*.378)*power
	sill[1].light_energy=.694*power
	sill[2].light_energy=.922*fire*warmth
	sill[3].light_energy=1.293-.738*night
	indoor.set_shader_parameter("heat",warmth)
	indoor.set_shader_parameter("grid",power)
	indoor.set_shader_parameter("dark",night*.74)
	indoor.set_shader_parameter("patina",town.mat.house.get_shader_parameter("patina"))
	town.snow_pack.hide()

func advance(town,dt:float) -> void:
	if location=="seventh":
		compartment.hide()
		was_inside=true
		below.advance(town,dt)
		return
	var aboard=location=="saloon" and passenger_present(town)
	if aboard!=was_aboard:
		was_aboard=aboard
		town.adjust_shadow_range()
	var inside=aboard or (home and home.visible)
	if was_inside and not inside:town._light()
	was_inside=inside
	if home and home.visible:animate_home(town)
	var distance=town.cars[0].global_position.distance_squared_to(town.cam.global_position)
	var draw=town.train.visible and town.train_kind=="passenger" and (aboard or distance<112.*112.)
	compartment.visible=draw
	if not draw:return
	if aboard:town.snow_pack.hide()
	if absf(last_snow-town.snow)>.014:
		last_snow=town.snow
		panes.set_shader_parameter("cold",last_snow)
	if absf(last_night-town.dusk)>.014:
		last_night=town.dusk
		panes.set_shader_parameter("night",last_night)
		for lamp in lamps:lamp.light_energy=.908+last_night*.22
		for lamp in daylight:lamp.light_energy=.431-last_night*.235
	var return_light=aboard and town.quality>0
	for lamp in daylight:
		if lamp.visible!=return_light:lamp.visible=return_light
	# The lamp over the reader is the key light. The others still light the
	# entire aisle but no longer redraw every skinned mesh from six angles.
	var nearest=-1
	if aboard and town.quality==2:
		var here=town.cars[0].to_local(town.cam.global_position-town.cam.global_basis.z*.94)
		nearest=clampi(roundi(here.x/2.402)+2,0,4)
	for i in lamps.size():
		var lamp=lamps[i]
		var key=i==nearest
		if key!=lamp.shadow_enabled:lamp.shadow_enabled=key
	var near_enough=aboard or distance<50.*50.
	if near_enough and not cast and ResourceLoader.exists("res://world/people/carriage_cast.gd"):
		cast=load("res://world/people/carriage_cast.gd").new()
		compartment.add_child(cast)
		cast.prepare(town.people,town.cam)
	if cast:
		cast.visible=near_enough
		if near_enough:cast.advance(dt,town.quality,aboard)
