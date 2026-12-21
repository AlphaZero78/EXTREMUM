extends SceneTree
## Capture the actual seasonal assemblies and finished plots in the valley.
## Pass one or more labels to recheck selected frames after an art correction.
const Town=preload("res://world/town.gd")
const Industry=preload("res://world/industrial.gd")
const P=preload("res://data/places.gd")
const V=preload("res://world/valley.gd")
const TARGETS={
	"farm":[Vector3(9.,10.4,15.),Vector3(-.1,2.13,0.),42.],
	"grain":[Vector3(11.2,13.86,21.),Vector3(.0,6.146,.0),38.],
	"pit":[Vector3(10.13,13.15,23.71),Vector3(.0,7.468,.0),49.8],
	"water":[Vector3(-11.77,13.92,19.74),Vector3(.0,7.21,.0),42.],
	"mill":[Vector3(10.57,11.692,20.43),Vector3(-1.13,6.004,.0),39.],
	"plant":[Vector3(12.625,14.199,26.78),Vector3(-.61,8.804,.0),44.],
	"foundry":[Vector3(8.55,12.911,19.65),Vector3(.0,6.194,.0),41.],
	"geo":[Vector3(14.,14.782,27.999),Vector3(.0,10.458,.0),45.],
	"exchanger":[Vector3(14.71,10.26,12.007),Vector3(.0,3.857,.0),38.],
	"yard":[Vector3(9.637,11.965,18.927),Vector3(.0,4.788,.0),39.],
	"lab":[Vector3(-10.398,13.972,19.553),Vector3(.0,6.572,.0),42.]
}
var city
var failed=[]
var frames=0
var only=[]
var summary=[]
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func valid(what:String,condition:bool):
	if not condition:
		failed.append(what)
		print("FAILED ",what)

func stats():
	var belt=city.lib.get_part("oldbelt")
	var belt_count=int(belt.surface_get_array_index_len(0)/3.)
	valid("belt surface",belt.get_surface_count()==1 and city.lib.get_close("oldbelt")==null)
	valid("belt light",belt_count>0 and belt_count<=35364)
	print("PERIMETER ",belt_count," faces, 1 surface, ",belt.get_aabb())
	for tag in Industry.Farms.KEYS+Industry.Lots.KEYS:
		var base=city.lib.get_part(tag)
		var near=city.lib.get_close(tag)
		valid(tag+" base",base!=null and base.get_surface_count()==1)
		valid(tag+" close",near!=null and near.get_surface_count()==1)
		if not base or not near:continue
		var bounds=base.get_aabb().merge(near.get_aabb())
		var coarse=int(base.surface_get_array_index_len(0)/3.)
		var fine=int(near.surface_get_array_index_len(0)/3.)
		valid(tag+" bounds",bounds.position.is_finite() and bounds.size.is_finite())
		if tag.begins_with("plot_"):
			valid(tag+" site",minf(bounds.position.x,-bounds.end.x)>=-6.998 and minf(bounds.position.z,-bounds.end.z)>=-5.998)
		if tag in ["store","farm"]:
			var entrance=Vector3(-2.,.85,6. if tag=="store" else -9.)
			valid(tag+" door",not bounds.has_point(entrance))
		summary.append([tag,coarse,fine,bounds])
		print("STRUCTURE ",tag," ",coarse," + ",fine," faces  ",bounds)
	city.stock_scene("stubble",.0)
	valid("empty dock",not city.extras.store_low.visible and not city.extras.store_mid.visible and not city.extras.store_high.visible)
	for data in [["sprout",.18,1],["ripe",.526,2],["stubble",.771,3],["",.0,0]]:
		city.stock_scene(data[0],data[1])
		var h=city.extras
		valid("grain fill",int(h.store_low.visible)+int(h.store_mid.visible)+int(h.store_high.visible)==data[2])
		for state in ["sprout","ripe","stubble"]:
			valid("single crop stage",h["farm_"+state].visible==(state==data[0]))
	var old_angle=city.extras.farm_wheel.rotation.z
	city._update_fittings(.148,.148)
	valid("rotor",old_angle!=city.extras.farm_wheel.rotation.z)
	print("STATES 3 dock levels, empty dock, bare and 3 crop states, moving wind pump")

func sky(snow:float,dusk:float,condition:float,data:={}):
	var snapshot={"snow":snow,"night":dusk,"wind":.59,"bearing":4,"storm":condition,"heat":1.,"station":true,"mill":true,"pump":true,"grid":true,"vpower":true,"coal":.743,"clock":318,"plots":data}
	city.weather(snapshot,true)
	city.sync_plots(data)

func requested(label:String)->bool:
	return only.is_empty() or label in only

func shot(label:String,eye:Vector3,target:Vector3,angle:float):
	if not requested(label):return
	city.cam.position=eye
	city.cam.look_at(target,Vector3.UP)
	city.cam.fov=angle
	city.snow_pack.position=eye+eye.direction_to(target)*22.
	for j in 9:
		city._update_fittings(.025,.025)
		city.people.tick(.025)
		await RenderingServer.frame_post_draw
	var capture=root.get_texture().get_image()
	var file="res://evidence/plots12/"+label+".png"
	valid("capture "+label,capture.save_png(file)==OK)
	frames+=1
	print("FRAME ",label)

func run():
	only=Array(OS.get_cmdline_user_args())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/plots12"))
	root.msaa_3d=Viewport.MSAA_4X
	root.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	root.scaling_3d_scale=1.
	city=Town.new()
	root.add_child(city)
	city.initialize()
	city.title_view=false
	city.overview(true)
	city.set_train("",false)
	stats()
	var farm=P.loc("farm")
	var storehouse=P.loc("store")
	sky(.076,.211,.077)
	for phase in ["sprout","ripe"]:
		city.stock_scene(phase,1.)
		await shot("station_"+phase,farm+Vector3(7.99,15.73,25.41),farm+Vector3(-.041,2.413,.0),39.7)
	await shot("acre",farm+Vector3(14.973,1.801,5.991),farm+Vector3(6.98,1.307,.743),39.1)
	await shot("harvest",farm+Vector3(12.47,2.419,8.357),farm+Vector3(-.836,2.317,.764),49.1)
	await shot("pump",farm+Vector3(-16.41,6.866,12.841),farm+Vector3(-10.46,4.741,.0),49.1)
	await shot("dock_full",storehouse+Vector3(12.613,8.07,11.087),storehouse+Vector3(.7,4.142,.0),51.7)
	await shot("dock_front",storehouse+Vector3(-1.611,12.08,14.26),storehouse+Vector3(.0,4.21,.0),48.6)
	await shot("dock_detail",storehouse+Vector3(-.411,3.307,9.413),storehouse+Vector3(.0,2.691,2.738),46.3)
	city.stock_scene("stubble",.0)
	await shot("dock_empty",storehouse+Vector3(12.613,8.07,11.087),storehouse+Vector3(.7,4.142,.0),51.7)
	sky(.889,.221,.288)
	await shot("station_snow",farm+Vector3(7.99,15.73,25.41),farm+Vector3(-.041,2.413,.0),39.7)
	city.stock_scene("stubble",.0)
	sky(.231,.221,.11)
	await shot("belt_south",Vector3(-34.,56.,34.),Vector3(-34.,5.,82.),43.)
	await shot("belt_north",Vector3(-68.,41.,-40.),Vector3(-69.,7.,-84.),43.)
	await shot("belt_east",Vector3(77.,41.,-24.),Vector3(96.,5.,-76.),47.)
	if requested("belt_active"):
		sky(.247,.216,.158,{"0":"yard","1":"water","2":"plant","3":"farm"})
		await shot("belt_active",Vector3(-78.,48.,-43.),Vector3(-71.,5.,-81.),41.)
	var center=V.site(19)
	for tag in TARGETS:
		if not requested(tag):continue
		var camera=TARGETS[tag]
		sky(.156,.269,.116,{"19":tag})
		await shot(tag,center+camera[0],center+camera[1],camera[2])
	var lots={"18":"lab","19":"yard","20":"foundry","21":"mill","22":"farm","23":"grain","24":"water","25":"pit","26":"plant","27":"exchanger","28":"geo"}
	for mode in ["summer","winter","evening"]:
		if not requested(mode):continue
		sky(.23 if mode=="summer" else .967,.285 if mode!="evening" else .864,.143,lots)
		await shot(mode,Vector3(-38.,89.,132.),Vector3(-37.,4.,57.),41.3)
	print("AGRI SCREEN ",root.size," frames=",frames," faults=",failed)
	city.queue_free()
	await process_frame
	await process_frame
	quit(0 if failed.is_empty() else 1)
