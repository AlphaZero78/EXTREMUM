extends "res://world/architecture/kit.gd"
## Coordinates are local to the closed reception chamber, in metres.
## The room below the town uses a dedicated material with snow set to zero.
const DESK_LIGHT=Vector3(-1.524,1.514,.049)
const WELL_LIGHT=Vector3(.0,4.688,-2.743)
const PENDANT_LIGHT=Vector3(2.58,3.588,.198)
const ARCH_LIGHT=Vector3(3.553,3.549,-3.852)
const CEILING_LIGHT=Vector3(.0,5.376,2.705)
const Tunnel=preload("res://world/architecture/admission_vault.gd")
const Intake=preload("res://world/architecture/admission_portal.gd")
const Counter=preload("res://world/architecture/admission_counter.gd")
const Post=preload("res://world/architecture/admission_sorting.gd")
const Benches=preload("res://world/architecture/admission_waiting.gd")

func room()->void:
	for section in [Tunnel,Intake,Counter,Post,Benches]:
		var item=section.new()
		item.bind(k,tag,false)
		item.room()
