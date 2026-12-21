extends RefCounted
const F=preload("res://world/forge.gd")
const Works=preload("res://world/works.gd")
const Yard=preload("res://world/fittings.gd")
const Valley=preload("res://world/valley.gd")
const Architecture=preload("res://world/architecture.gd")
const Interior=preload("res://world/architecture/interior.gd")
const Entrance=preload("res://world/architecture/admission.gd")
const Industry=preload("res://world/industrial.gd")
const Forest=preload("res://world/forest.gd")
const Avenues=preload("res://world/avenues.gd")
const STREET_KEYS=["bank","kerbs","ironwork","streetlife","civil","railkit","drifts","brush"]
const CACHE="res://assets/mill/"
var arch=Architecture.new()
var plant=Industry.new()
var closeups={}
var cached_primary=0
var cached_near=0
const BASE_ONLY=["provisional","building","frame","ground","water","rails","pipes","river_works","rime","dome","shell","blade","cables","westfield","oldbelt","edges","anemometer","reserve"]
var meshes: Dictionary={}
var terrain=Valley.new()

func get_part(key: String) -> ArrayMesh:
	if not meshes.has(key):
		if not OS.has_feature("editor") and ResourceLoader.exists(CACHE+key+".res"):
			meshes[key]=load(CACHE+key+".res")
			cached_primary+=1
		else:
			meshes[key]=build(key)
	return meshes[key]

func get_close(key:String) -> ArrayMesh:
	if key in ["interior","admission"] or key in BASE_ONLY or key.begins_with("tree") or key in STREET_KEYS:return null
	if not closeups.has(key):
		var file=CACHE+"detail_"+key+".res"
		if not OS.has_feature("editor") and ResourceLoader.exists(file):
			closeups[key]=load(file)
			cached_near+=1
		else:
			var k=Yard.new(3547+key.hash()%1369)
			arch.close_detail(k,key)
			plant.close_detail(k,key)
			closeups[key]=k.finish() if not k.v.is_empty() else null
	return closeups[key]

func build(key: String) -> ArrayMesh:
	if key in STREET_KEYS:return Avenues.new(8843+key.hash()%179).ground(key)
	var k=Yard.new(8123+key.hash()%819)
	if key in ["interior","admission"]:
		var cottage=Interior.new() if key=="interior" else Entrance.new()
		cottage.bind(k,key,false)
		cottage.room()
		return k.finish()
	if arch.replaces(key):
		arch.dress(k,key)
		return k.finish()
	if plant.replace(k,key):
		plant.dress(k,key)
		return k.finish()
	if key.begins_with("residence"):
		var kind=key.trim_prefix("residence").to_int()
		k.home(12.01+0.61*(kind%3),8.43+(kind%2),[3,3,2,4,3,4][kind],[F.BRICK,F.PLASTER,F.BRICK2,F.STONE,F.BRICK,F.PLASTER][kind],kind%3)
		if kind!=2:
			k.roof_detail(12.01+0.61*(kind%3),8.43+(kind%2),0.79+[3,3,2,4,3,4][kind]*2.89,kind)
	elif key.begins_with("plot_"):
		k.new_plant(key.trim_prefix("plot_"))
	elif key.begins_with("tree"):
		var species=key.trim_prefix("tree").split("_")
		return Forest.crown(int(species[0]),int(species[1]) if species.size()>1 else 0)
	else:
		match key:
			"ground": return terrain.ground()
			"water": return terrain.water()
			"river_works": k.bridges()
			"rails": k.railway()
			"pipes": k.gridlines()
			"covered": k.promenade()
			"domes": k.greenhouse_dome()
			"shell": k.greenhouse_dome(false)
			"lifter": k.railside_crane()
			"hoist": k.gantry_load()
			"registry": k.stackhouses()
			"cables": k.wire_city()
			"westfield": k.westfield()
			"blade": k.blower()
			"anemometer": k.rotating_mast()
			"rime": k.ice_dress()
			"edges": k.surroundings()
			"reserve": k.coalbank()
			"north": k.station()
			"signal": k.station_house()
			"boiler": k.boiler()
			"pump": k.pump()
			"grid": k.turbine()
			"mill":
				k.hall(17,12,8.6,F.BRICK2,F.TEAL,true)
				k.stack_pipe(-10,-4,20,1.22)
				k.tank(Vector3(10,0,-1),2.0,6,F.RUST)
				k.gantry(0,0,5.6,19.45,11.78,F.RUST)
			"coal":
				k.gantry(-1,0,-1.7,20.2,12.2,F.BRASS)
				k.push(Vector3(-13,0,0),PI*0.5)
				k.hall(11,6.9,5,F.IRON,F.ROOF,true)
				k.pop()
				k.beam(Vector3(-12,2,0),Vector3(0,7.15,0),1.26,F.INK)
			"store": k.new_plant("grain")
			"house": k.home(8.43,6.52,1,F.BRICK2,1)
			"hall":
				k.home(12.22,9.6,3,F.STONE,0)
				for s in [-1,1]:
					k.drum(2.62*s,2.31,5.51,0.32,4.44,F.CREAM)
					k.block(2.62*s,0.38,5.51,1,0.73,1,F.STONE)
				k.block(0,4.64,5.63,7.51,0.46,2.44,F.CREAM)
				k.block(0,5.12,5.63,6.41,0.62,2.2,F.RUST)
				k.drum(-3,14.53,0,0.111,7.74,F.IRON)
				k.block(-1.75,17.62,0,2.54,1.51,0.07,F.RED)
			"school":
				k.home(18.63,9.23,3,F.PLASTER,2)
				k.block(0,8.21,4.72,7,1.42,0.18,F.BLUE)
			"clinic": k.new_plant("clinic")
			"lab":
				k.hall(13.9,9.81,6.6,F.PLASTER,F.BLUE)
				k.push(Vector3(-5,0,-3.6))
				k.mast(15.67,true)
				k.pop()
				k.tank(Vector3(8.01,0,1.83),1.39,6.32,F.STEEL)
			"farm":
				for x in [-13,0,13]:
					k.push(Vector3(x,0,0))
					k.new_plant("glass")
					k.pop()
			"bypass": k.heat_line(preload("res://world/pipe_layout.gd").BYPASS,3.36,F.CREAM,0.39)
			"engine": k.engine()
			"passenger","heat","cargo": k.carriage(key)
			"truck": k.road_truck()
			"building": k.new_plant("",0.2)
			"frame": k.new_plant("",0.75)
			"provisional": k.block(0,0.31,0,11.8,0.44,9.5,F.CAST)
			"oldbelt":
				k.detail=0
				for p in [[-92,-87],[-67,-87],[-47,-87],[75,-77],[99,-77],[105,-45],[-104,64],[-102,82],[-74,81],[-49,81],[-25,81],[5,82]]:
					k.push(Vector3(p[0],0,p[1]),PI if p[1]>0 else 0.0)
					k.hall(16.6,9.65,k.rng.randf_range(6.62,11),k.tint(F.BRICK),F.ROOF,true)
					if p[0]%2==0: k.stack_pipe(-8.65,-4, k.rng.randf_range(16,28),1.04)
					else: k.tank(Vector3(8.1,0,-4.2),2.61,8.36,F.BLUE)
					k.pop()
			_:
				push_error("Unknown shape "+key)
				k.box(Vector3.UP,Vector3.ONE,F.RED)
	arch.dress(k,key)
	plant.dress(k,key)
	return k.finish()
