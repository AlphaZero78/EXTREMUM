extends RefCounted
## Shared dispatch for industrial structures and rolling stock.
const Railway=preload("res://world/industrial/rail.gd")
const Lorry=preload("res://world/industrial/truck.gd")
const Works=preload("res://world/industrial/plants.gd")
const Farms=preload("res://world/industrial/agri.gd")
const Lots=preload("res://world/industrial/plots.gd")
const Belt=preload("res://world/industrial/plots_belt.gd")
const Saloon=preload("res://world/industrial/saloon.gd")
const TRAIN=["engine","passenger","heat","cargo","saloon"]

func replace(k,key:String) -> bool:
	if key=="oldbelt":
		Belt.new(k).landscape()
		return true
	if key=="saloon":
		Saloon.new(k).build(false)
		return true
	if key in TRAIN:
		Railway.new(k).stock(key,false)
		return true
	if key=="truck":
		Lorry.new(k).build(false)
		return true
	if key=="reserve":
		var bins=Railway.new(k)
		for z in [-1.964,1.964]:
			bins.coal_mound(Vector3(.141,.667,z),14.916,3.69,2.16,43,10)
			k.block(.141,.31,z,14.712,.601,3.717,bins.COAL)
		return true
	if key in Farms.KEYS:
		Farms.new(k).model(key,false)
		return true
	if key in Lots.KEYS:
		Lots.new(k).model(key,false)
		return true
	if key in Works.MAJOR or key in Works.YARD:
		Works.new(k).model(key,false)
		return true
	return false

func dress(k,key:String) -> void:
	if key in Works.EXTRA and key not in Farms.KEYS and key not in Lots.KEYS:Works.new(k).model(key,false)

func close_detail(k,key:String) -> void:
	if key=="saloon":Saloon.new(k).build(true)
	elif key in TRAIN:Railway.new(k).stock(key,true)
	elif key=="truck":Lorry.new(k).build(true)
	elif key in Farms.KEYS:Farms.new(k).model(key,true)
	elif key in Lots.KEYS:Lots.new(k).model(key,true)
	elif key in Works.MAJOR or key in Works.YARD or key in Works.EXTRA:Works.new(k).model(key,true)
