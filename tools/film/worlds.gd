extends Node
const Optic=preload("res://tools/film/optic.gd")
var mat:ShaderMaterial
func prepare():
	var view=CanvasLayer.new()
	add_child(view)
	var canvas:=ColorRect.new()
	view.add_child(canvas)
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var args={"turbulence":Optic.grain(),"land":Optic.photo("world.200401.3x5400x2700.jpg"),"lights":Optic.photo("BlackMarble_2016_01deg_gray.jpg"),"aspect":16./9.}
	mat=Optic.shader("orbit",args)
	canvas.material=mat

func frame(t:float):
	mat.set_shader_parameter("seconds",9.+t)
