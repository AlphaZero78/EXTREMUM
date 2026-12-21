extends Node3D
## All indoor positions are local, in metres. The room is below the valley.
## It has no independent clock or stock and never updates a residence.
const Hall=preload("res://world/architecture/admission.gd")
const Figure=preload("res://world/people/figure.gd")
const Skinning=preload("res://world/people/uniform.res")
const Fabric=preload("res://world/people/wool.gdshader")
const Anchor=Vector3(0.,-82.,0.)
const Cabinet=Vector3(3.54,0.,-3.76)
var visitors=[]
var actors
var machine
var inner_mat:ShaderMaterial
var uniforms:ShaderMaterial
var clerk_light:OmniLight3D
var sky_light:OmniLight3D
var key_light:OmniLight3D
var elapsed=.0
var old_far=1740.
var old_sun=true
var old_height_fog=.018
var old_reflection=Environment.REFLECTION_SOURCE_SKY
var opened=false
const STUDIES=[
	["递票窗口",Vector3(-1.255,1.499,.018),Vector3(-.035,1.357,-.084),49.2],
	["值班员",Vector3(-.533,1.558,.486),Vector3(-.121,1.472,-.557),31.6],
	["陪家人来",Vector3(.646,1.501,-1.056),Vector3(.518,1.291,.622),32.2],
	["水票",Vector3(-.675,1.461,.135),Vector3(.004,1.205,.005),38.4],
	["搪瓷杯",Cabinet+Vector3(.29,1.236,1.213),Cabinet+Vector3(-.011,1.063,.478),42.],
	["来信柜",Vector3(-2.002,1.638,-.418),Vector3(-3.812,1.473,-3.525),47.],
]
var study=0

func bulb(pos:Vector3,tone:String,range_m:float,strength:float,falloff:float=1.18):
	var l=OmniLight3D.new()
	l.omni_range=range_m
	l.omni_attenuation=falloff
	l.light_color=Color(tone)
	l.light_energy=strength
	l.light_specular=.153
	l.light_size=.39
	l.position=pos
	add_child(l)
	l.shadow_bias=.024
	l.shadow_normal_bias=.238
	l.shadow_opacity=.71
	l.shadow_blur=1.37
	return l

func prepare(town):
	name="SeventhCity"
	position=Anchor
	inner_mat=town.mat.house.duplicate()
	inner_mat.set_shader_parameter("snow",0.)
	inner_mat.set_shader_parameter("grid",1.)
	inner_mat.set_shader_parameter("heat",1.)
	inner_mat.set_shader_parameter("focus_glow",0.)
	inner_mat.set_shader_parameter("dark",.35)
	inner_mat.set_shader_parameter("surface_detail",.42)
	var building=MeshInstance3D.new()
	building.name="TheIntakeHall"
	building.mesh=town.lib.get_part("admission")
	building.material_override=inner_mat
	building.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	add_child(building)
	sky_light=bulb(Hall.WELL_LIGHT,"c8dfed",8.39,1.63,.99)
	for side in [-1.,1.]:
		var mirror=Vector3(side,1.,1.)
		bulb(Hall.PENDANT_LIGHT*mirror,"ffdaac",6.33,1.06)
		bulb(Hall.ARCH_LIGHT*mirror,"aecddc",4.01,.804)
	bulb(Hall.CEILING_LIGHT,"c3deec",6.24,.95)
	bulb(Hall.DESK_LIGHT,"ffca92",1.87,.253).light_specular=.091
	# Broad, diffused pool above the exchange. Both pairs of hands share
	# the same real shadow source. The pale tiled well returns a cool fill.
	clerk_light=bulb(Vector3(-1.313,2.309,.196),"ffe6cb",3.97,1.08,1.12)
	clerk_light.light_size=.237
	clerk_light.shadow_bias=.009
	clerk_light.shadow_normal_bias=.163
	clerk_light.light_specular=.442
	clerk_light.shadow_opacity=.77
	bulb(Vector3(.723,2.272,-1.473),"bfd9eb",3.68,.826)
	bulb(Vector3(1.27,2.241,1.824),"ffdab9",3.39,.756)
	bulb(Vector3(-.586,1.217,.032),"f3ccad",1.72,.079,.56).light_specular=.019
	key_light=bulb(Cabinet+Vector3(-1.123,3.18,2.29),"ffdeb7",4.6,1.79)
	key_light.light_specular=.075
	key_light.shadow_opacity=.62
	bulb(Cabinet+Vector3(1.59,2.62,1.326),"a4dbed",3.89,.84).light_specular=.051
	machine=load("res://world/industrial/water_meter.gd").new()
	add_child(machine)
	machine.position=Cabinet
	machine.prepare(town)
	actors=load("res://world/people/admission_cast.gd").new()
	add_child(actors)
	actors.prepare(town.people,town.cam)
	uniforms=ShaderMaterial.new()
	uniforms.shader=Fabric
	uniforms.set_shader_parameter("grit",town.grit)
	uniforms.set_shader_parameter("frosting",0.)
	# Other local residents compare their coupons. They never stand in
	# the transfer slot, nor are they counted as passengers from the valley.
	for row in [
		["teacher",Vector3(-2.43,0.,1.89),-.51,.951,3,Vector3(.53,.81,.74)],
		["technician",Vector3(-2.80,0.,2.82),-.52,1.008,0,Vector3(.91,.71,.68)],
		["apprentice",Vector3(-3.62,0.,.125),-1.28,.963,0,Vector3(.72,.92,.91)]]:
		var i=visitors.size()
		var resident=Figure.new()
		add_child(resident)
		var dye=row[5]
		resident.equip(153+i,row[0],Skinning,uniforms,row[3],1.,Vector4(dye.x,dye.y,dye.z,.16+.32*i))
		resident.position=row[1]
		resident.rotation.y=row[2]
		resident.idle_kind=row[4]
		resident.set_detail(1,town.people._mesh(row[0],1))
		visitors.append(resident)

func activate(town):
	if opened:return
	opened=true
	old_far=town.cam.far
	old_sun=town.sun.visible
	old_height_fog=town.env.fog_height_density
	old_reflection=town.env.reflected_light_source
	town.env.fog_height_density=0.
	town.env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	town.cam.far=24.
	town.sun.hide()
	elapsed=0.
	actors.elapsed=1.25
	study=0
	show()
	indoor_light(town)

func deactivate(town):
	if not opened:return
	hide()
	opened=false
	town.cam.far=old_far
	town.sun.visible=old_sun
	town.env.fog_height_density=old_height_fog
	town.env.reflected_light_source=old_reflection
	town._light()

func indoor_light(town):
	town.env.fog_density=.0031
	town.env.fog_light_color=Color("a1bcc6")
	town.env.fog_light_energy=.39
	town.env.ambient_light_color=Color("b4c7d3")
	town.env.ambient_light_energy=.337
	town.env.glow_intensity=.319
	town.env.ssao_intensity=1.346
	town.env.ssao_radius=.228
	town.env.ssao_light_affect=.437
	town.env.ssao_detail=.739
	town.snow_pack.hide()

func sync(info:Dictionary):
	# The meter owns only the values needed for the mechanical readout.
	machine.set_reading(info.duplicate())

func advance(town,dt:float):
	if not visible or not opened:return
	indoor_light(town)
	elapsed+=dt
	var meter=town.cam.position.x>2.15 and town.cam.position.z<.84
	var shadows=town.quality!=0
	if clerk_light.shadow_enabled!=(shadows and not meter):clerk_light.shadow_enabled=shadows and not meter
	if key_light.shadow_enabled!=(shadows and meter):key_light.shadow_enabled=shadows and meter
	machine.advance(dt)
	actors.advance(dt,town.quality,true)
	for i in visitors.size():
		visitors[i].pose(.28+i*.17,0.,elapsed*(.954+.044*i),0.)
func lens(detail:bool,wide:bool,panel:bool) -> Array:
	var focus=STUDIES[study if not panel or detail else 1]
	var view=[focus[1],focus[2],focus[3]]
	if wide:view=[Vector3(.16,1.734,4.874),Vector3(0,2.016,-2.412),54.]
	if detail:view=[Cabinet+Vector3(.811,1.851,3.474),Cabinet+Vector3(.034,2.042,.401),39.5]
	if panel:
		var aim=view[1]-view[0]
		var aside=aim.normalized().cross(Vector3.UP).normalized()
		view[1]+=aside*aim.length()*(.227 if detail else .206)
	return view
