extends SceneTree
## Isolated, off-screen visual inspection of the actual town assets. No game save
## is loaded or changed. Run with --audio-driver Dummy and --position 2800,200.
const Town=preload("res://world/town.gd")
const Industrial=preload("res://world/industrial.gd")
var city
var failed=[]
var filters=[]
var render_count=0
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")
func mesh_stats():
	var total=0
	var detail=0
	for id in Industrial.TRAIN+["truck","reserve"]+Industrial.Works.MAJOR+Industrial.Works.YARD+Industrial.Works.EXTRA:
		var m=city.lib.get_part(id)
		var near=city.lib.get_close(id)
		if not m or not m.get_surface_count():
			failed.append(id)
			continue
		if id!="reserve" and (not near or not near.get_surface_count()):
			failed.append(id+".close")
		var far_count=int(m.surface_get_array_index_len(0)/3.)
		var close_count=int(near.surface_get_array_index_len(0)/3.) if near else 0
		total+=far_count
		detail+=close_count
		var aabb=m.get_aabb()
		print("INDUSTRY  ",id," ",far_count," + ",close_count," tri. Extents ",aabb.size)
		if id=="engine" and (aabb.size.x>15.95 or aabb.size.z>3.58):failed.append("engine gauge")
		if id in ["passenger","heat","cargo"] and (aabb.size.z>3.39 or aabb.size.x>13.2):failed.append(id+" bounds")
	print("INDUSTRY unique models ",total," + ",detail," local triangles")
func shot(label:String,eye:Vector3,subject:Vector3,fov:float):
	if not filters.is_empty() and label not in filters:return
	city.cam.position=eye
	city.cam.look_at(subject,Vector3.UP)
	city.cam.fov=fov
	city.snow_pack.position=eye-city.cam.global_basis.z*23.
	city.people.tick(.311)
	for i in 7:
		city._update_fittings(.036,.036)
		city.people.tick(.036)
		await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	var file="res://evidence/industrial_"+label+".png"
	if image.save_png(file)!=OK:failed.append("save "+label)
	render_count+=1

func weather(snow:float,dusk:float,storm:float,late:=false):
	var model={"snow":snow,"night":dusk,"wind":.54,"storm":storm,"heat":1.,"station":true,"mill":true,"pump":true,"grid":true,"coal":.964,"lifter":late,"gauge":late,"clock":12410 if late else 608}
	city.weather(model,true)

func run():
	filters=Array(OS.get_cmdline_user_args())
	city=Town.new()
	root.add_child(city)
	city.initialize()
	city.title_view=false
	city.overview(true)
	mesh_stats()
	weather(.48,.18,.138)
	city.set_train("passenger",true,true)
	await shot("engine",Vector3(32.69,3.612,-60.033),Vector3(21.712,2.726,-54.394),39.)
	await shot("front",Vector3(30.616,1.818,-52.815),Vector3(24.319,2.623,-54.023),54.)
	await shot("bogie",Vector3(18.434,1.223,-58.242),Vector3(22.347,1.285,-54.153),32.)
	await shot("coach",Vector3(10.463,3.416,-61.672),Vector3(2.491,2.857,-54.224),35.)
	city.set_train("cargo",true,true)
	await shot("cargo",Vector3(10.199,6.892,-60.534),Vector3(-3.181,3.537,-54.),38.)
	weather(.84,.71,.503,true)
	city.set_train("heat",true,true)
	await shot("thermal",Vector3(10.921,10.237,-60.54),Vector3(-2.595,3.76,-54.342),39.)
	await shot("winter",Vector3(13.288,4.462,-61.181),Vector3(3.776,3.503,-54.003),35.)
	await shot("crane",Vector3(46.594,14.17,-73.074),Vector3(27.316,8.928,-56.422),43.)
	weather(.13,.29,.083)
	await shot("lorry",Vector3(17.711,1.752,6.584),Vector3(22.39,1.512,2.423),37.)
	await shot("pump",Vector3(51.672,7.624,-7.17),Vector3(37.563,3.864,-14.363),41.)
	await shot("power",Vector3(-3.638,10.912,.382),Vector3(-11.291,5.654,-15.073),43.)
	await shot("workshop",Vector3(-22.779,11.087,-2.914),Vector3(-34.71,6.134,-21.678),43.)
	await shot("laboratory",Vector3(28.02,11.619,-.054),Vector3(14.043,6.159,-12.118),47.)
	await shot("mine",Vector3(-57.973,14.04,-20.863),Vector3(-77.966,5.512,-34.04),41.)
	await shot("boiler",Vector3(-13.902,29.331,39.129),Vector3(-34.077,12.316,11.259),48.)
	await shot("gallery",Vector3(-18.26,13.275,24.279),Vector3(-34.414,6.138,13.682),43.)
	weather(.713,.837,.324)
	await shot("doors",Vector3(-31.308,2.976,26.193),Vector3(-37.172,2.122,21.774),37.)
	weather(.698,.298,.283,true)
	# A full visual sampling of the supported development plots.
	var plots={"0":"water","1":"mill","2":"grain","3":"grain","7":"pit","9":"pit","10":"water","14":"yard","15":"lab","16":"lab","17":"plant","18":"exchanger","19":"exchanger","20":"geo","25":"farm","26":"farm","27":"farm"}
	city.sync_plots(plots)
	await shot("silos",Vector3(-49.209,16.72,-55.841),Vector3(-54.455,6.219,-72.769),43.)
	await shot("exchange",Vector3(-53.777,10.567,57.27),Vector3(-48.726,4.647,46.887),51.)
	await shot("derrick",Vector3(-20.46,16.477,65.676),Vector3(-34.766,11.737,47.012),56.)
	print("INDUSTRY captured ",render_count,", faults ",failed)
	quit(0 if failed.is_empty() else 1)
