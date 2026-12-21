extends "res://world/architecture/kit.gd"
## All coordinates are relative to the cottage, with the door on +Z.
## These modules emit a single static indexed mesh. Rooms drives the lamps
## and the power/heat material uniforms independently of the baked geometry.
const Shell=preload("res://world/architecture/room_shell.gd")
const Desk=preload("res://world/architecture/stationery.gd")
const Hearth=preload("res://world/architecture/hearth.gd")
const Bedding=preload("res://world/architecture/bedding.gd")
const Garments=preload("res://world/architecture/garments.gd")

func room()->void:
	for part in [Shell,Desk,Hearth,Bedding,Garments]:
		var maker=part.new()
		maker.bind(k,tag,false)
		maker.room()
