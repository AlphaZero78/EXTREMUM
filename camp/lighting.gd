extends RefCounted
## The clock is the only source of the light angle. Long jumps (loading, a night
## skipped by the player) resample immediately, ordinary clock ticks interpolate.
var original={}
var w
var t
var blue_hour=.0
var afterglow=.0
var rim=.0
var pencil=Vector3.ZERO
var last_optics=-1
var last_quality=-1
var ties={}

func install(owner):
	w=owner
	t=w.t
	for p in ["ssao_power","ssao_horizon","fog_height","fog_height_density","fog_sky_affect","fog_aerial_perspective","volumetric_fog_anisotropy","volumetric_fog_ambient_inject","volumetric_fog_detail_spread","glow_hdr_threshold","glow_hdr_scale","glow_strength","glow_bloom","glow_hdr_luminance_cap","tonemap_exposure","tonemap_white","adjustment_contrast","adjustment_saturation"]:
		original[p]=t.env.get(p)
	t.env.ssao_power=1.62
	t.env.ssao_horizon=.023
	t.env.fog_height=1.4
	t.env.fog_height_density=.033
	t.env.fog_sky_affect=.116
	t.env.fog_aerial_perspective=.274
	t.env.volumetric_fog_anisotropy=.296
	t.env.volumetric_fog_ambient_inject=.69
	t.env.volumetric_fog_detail_spread=.92
	t.env.glow_hdr_threshold=1.025
	t.env.glow_hdr_scale=1.84
	t.env.glow_hdr_luminance_cap=8.3
	t.env.glow_strength=1.097
	t.env.glow_bloom=.017
	t.env.tonemap_white=5.12
	t.env.adjustment_contrast=1.026
	t.env.adjustment_saturation=.937
	t.sun.light_volumetric_fog_energy=.477
	t.sun.light_specular=.936
	t.sky_mat.set_shader_parameter("lower_sun",true)
	t.sky_mat.set_shader_parameter("front_view",false)
	t.bank_mist.set_shader_parameter("inversion",true)
	for m in [t.mat.north,t.mat.city,t.water_mat]+w.materials.values():
		m.set_shader_parameter("old_town",true)
	for m in [t.mat.north,t.mat.city]:
		ties[m]=m.get_shader_parameter("patina")
		m.set_shader_parameter("patina",.47 if m==t.mat.north else .65)

func release():
	if t==null:return
	for p in original:t.env.set(p,original[p])
	for m in ties:m.set_shader_parameter("patina",ties[m] if ties[m]!=null else .06)
	t.sun.light_volumetric_fog_energy=.84
	t.sun.light_specular=.729
	t.sky_mat.set_shader_parameter("lower_sun",false)
	t.bank_mist.set_shader_parameter("inversion",false)
	t.bank_mist.set_shader_parameter("heading",Vector2(1.,-.22))
	for m in [t.mat.north,t.mat.city,t.water_mat]:m.set_shader_parameter("old_town",false)
	t.sun.directional_shadow_split_3=.68
	t.sun.shadow_bias=.027
	t.adjust_shadow_range()
	w=null
	t=null

func lens():
	var q=t.quality+t.load_step*10+(100 if t.economical_shadows else 0)
	var r=0 if t.zoom<7. else (1 if t.zoom<29. else (2 if t.zoom<68. else (3 if t.zoom<153. else 4)))
	if last_optics==r and last_quality==q:return
	last_optics=r
	last_quality=q
	var blur=1. if t.quality==2 and t.load_step==0 and not t.economical_shadows else .65
	t.env.volumetric_fog_length=[67.,116.,173.,278.,335.][r]
	t.env.volumetric_fog_temporal_reprojection_amount=[.45,.584,.622,.684,.714][r]
	t.env.ssao_radius=[.51,1.21,1.82,2.53,2.93][r]
	t.env.ssao_intensity=[1.23,1.66,1.86,1.94,1.77][r]
	t.env.ssao_detail=[.51,.711,.74,.708,.648][r]
	t.env.ssao_light_affect=[.21,.38,.42,.41,.39][r]
	var two=t.quality<2 or t.load_step>0 or t.economical_shadows
	t.sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if two else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	t.sun.directional_shadow_max_distance=[43.,87.,158.,263.,337.][r]*(.93 if two else 1.)
	t.sun.directional_shadow_split_1=[.115,.24,.31,.358,.431][r] if two else [.088,.145,.214,.24,.28][r]
	t.sun.directional_shadow_split_2=[.241,.37,.436,.47,.54][r]
	t.sun.directional_shadow_split_3=.736
	t.sun.shadow_normal_bias=[.684,.712,.831,.909,.963][r]
	t.sun.shadow_bias=.02 if blur>.78 else .029

func orbit(hour:float):
	var direct=smoothstep(4.6,8.81,hour)*(1.-smoothstep(16.64,20.6,hour))
	var morning=smoothstep(5.,6.2,hour)*(1.-smoothstep(6.6,9.24,hour))
	solar(hour,maxf(.0,(1.-direct)*.957-morning*.333))

func climate(hour:float,night:float,wind:Vector2):
	var cloud=t.tempest
	blue_hour=smoothstep(4.,5.75,hour)*(1.-smoothstep(6.45,9.67,hour))
	afterglow=smoothstep(15.9,18.63,hour)*(1.-smoothstep(19.25,20.9,hour))
	var twilight=maxf(blue_hour,afterglow)
	rim=twilight*(1.-smoothstep(.28,.969,cloud)*.68)
	var lunar=smoothstep(.496,.927,night)
	solar(hour,night)
	var sun=pencil
	t.sun.light_color=Color("ffe9cc").lerp(Color("ffbf82"),rim).lerp(Color("b1cde8"),lunar).lerp(Color("d3dce0"),cloud*.31)
	var shaft=1.572+rim*.497
	t.sun.light_energy=(shaft*(1.-.707*cloud))*(1.-.90*lunar)*(1.-.72*sin(lunar*PI))
	t.sun.shadow_opacity=.951-.286*cloud
	t.sun.light_angular_distance=(.702+1.39*cloud) if t.quality==2 and t.load_step<2 and not t.economical_shadows else .0
	t.sun.shadow_blur=1.128+.453*cloud
	t.env.ambient_light_color=Color("aac4da").lerp(Color("8da8c6"),rim).lerp(Color("7995b7"),lunar)
	t.env.ambient_light_energy=(.529-.252*lunar)*(.99+cloud*.287)
	t.env.fog_light_color=Color("becedc").lerp(Color("e8c6ae"),rim*.752).lerp(Color("627f9d"),lunar)
	t.env.fog_light_energy=(.591-.354*lunar)*(1.+rim*.094)
	t.env.fog_density=.000511+.00146*cloud*cloud+.00019*rim
	t.env.fog_sun_scatter=.041+rim*.016
	t.env.glow_intensity=.48+night*.157+rim*.114
	t.env.tonemap_exposure=1.077+.113*night+.05*rim
	t.sky_mat.set_shader_parameter("disc",sun)
	t.sky_mat.set_shader_parameter("night",night)
	t.sky_mat.set_shader_parameter("dawn",rim)
	t.sky_mat.set_shader_parameter("stratus_drift",w.elapsed*.000716)
	t.sky_mat.set_shader_parameter("heading",wind)
	t.bank_mist.set_shader_parameter("heading",wind)
	t.bank_mist.set_shader_parameter("drift",.32+.83*cloud)
	t.bank_mist.set_shader_parameter("dawn",rim)
	t.ground_mat.set_shader_parameter("streaming",wind)
	t.ground_mat.set_shader_parameter("horizon",rim)
	t.ground_mat.set_shader_parameter("slant",sun)
	t.water_mat.set_shader_parameter("dawn",rim)
	t.water_mat.set_shader_parameter("slant",sun)
	t.water_mat.set_shader_parameter("flow",wind)
	for m in [t.mat.north,t.mat.city]+w.materials.values():
		m.set_shader_parameter("heading",wind)
		m.set_shader_parameter("wind",.421+cloud*.892)
		m.set_shader_parameter("surface_detail",.39 if t.quality==0 else 1.)
	if w.session!=null:w.session.host.optics.fog_factor=rim
	lens()
func solar(hour:float,night:float):
	var arc=clampf((hour-4.69)/15.79,.0,1.)*PI
	# Reflected light from cloud and snow remains cool even under the
	# briefly copper-coloured direct light at either end of the day.
	var height=.061+.616*sin(arc)
	var turn=-1.087+2.156*arc/PI
	var day=Vector3(sin(turn)*cos(height),sin(height),-cos(turn)*cos(height))
	var moon=Vector3(.635,.461,-.619).normalized()
	var lunar=smoothstep(.496,.927,night)
	var sun=day.lerp(moon,lunar).normalized()
	pencil=sun
	t.sun.look_at(-sun,Vector3.UP)
