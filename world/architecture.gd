extends RefCounted
## Huifeng housing and municipal landmarks. The two passes share dimensions,
## orientation, lookouts, lamp positions and stable local variation.
const District=preload("res://world/architecture/clock.gd")
const Platform=preload("res://world/architecture/platform.gd")
const Frost=preload("res://world/architecture/frost.gd")
const KEYS=["residence0","residence1","residence2","residence3","residence4","residence5","house","hall","school","north","signal","clinic","plot_dorm","plot_clinic","plot_embassy","registry"]

static func chimney_cap(slot:int)->Vector3:
	return District.stack_spec(slot).position

static func residence_slot(district:String,index:int)->int:
	return District.residence_slot(district,index)

func replaces(key:String) -> bool:
	return key in KEYS and key!="registry"

func dress(k,key:String) -> void:
	if key=="rime":
		var ice=Frost.new()
		ice.bind(k,key,false)
		ice.roofs()
	elif key in KEYS:build(k,key,false)

func close_detail(k,key:String) -> void:
	if key in KEYS:build(k,key,true)

func build(k,key:String,fine:bool) ->void:
	if key in ["north","registry"]:
		var station=Platform.new()
		station.bind(k,key,fine)
		if key=="north":station.platform()
		else:station.registry_details()
		return
	var houses=District.new()
	houses.bind(k,key,fine)
	if key.begins_with("residence"):houses.apartment(int(key.right(1)))
	match key:
		"house":houses.cottage()
		"hall":houses.hall_building()
		"school":houses.school_building()
		"clinic","plot_clinic":houses.clinic_building()
		"plot_dorm":houses.apartment(6)
		"plot_embassy":houses.consulate()
		"signal":houses.station_house()
