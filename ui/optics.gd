extends Node
## A grade below all UI. A short camera overlap is used only where travelling
## in 3D would cross a wall, or a whole scene has just been replaced.
const PRINT=preload("res://world/print.gdshader")
const CUT=preload("res://ui/cut.gdshader")
var app
var film=ColorRect.new()
var timer=.0
var final=.0
var overlay=CanvasLayer.new()
var old=TextureRect.new()
var prior:ImageTexture
var active=false
var seconds=0.
var fog_factor=1.
var strength=1.
var last_cut=-1.

func install(owner,canvas):
	app=owner
	name="CameraPrint"
	app.add_child(self)
	film.name="ValleyLight"
	film.mouse_filter=Control.MOUSE_FILTER_IGNORE
	film.material=ShaderMaterial.new()
	film.material.shader=PRINT
	canvas.add_child(film)
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	film.hide()
	overlay.layer=7
	overlay.name="SceneOverlap"
	add_child(overlay)
	overlay.add_child(old)
	old.mouse_filter=Control.MOUSE_FILTER_IGNORE
	old.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	old.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	old.material=ShaderMaterial.new()
	old.material.shader=CUT
	old.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	old.hide()
	set_process(false)

func overlap(duration:=.31):
	if not active or app.classic or not app.ready_to_play:return
	if Engine.get_frames_drawn()<3 or DisplayServer.get_name()=="headless":return
	if last_cut==Engine.get_frames_drawn():return
	# This is the content of the game viewport, which never includes other
	# windows. Reuse a single local texture for the entire session.
	var current=get_viewport().get_texture()
	if current==null:return
	var memory=current.get_image()
	if memory==null or memory.is_empty():return
	if memory.get_format()==Image.FORMAT_RGB8:memory.convert(Image.FORMAT_RGBA8)
	last_cut=Engine.get_frames_drawn()
	if prior==null or prior.get_size()!=Vector2(memory.get_size()) or prior.get_format()!=memory.get_format():
		prior=ImageTexture.create_from_image(memory)
	else:prior.update(memory)
	old.texture=prior
	old.material.set_shader_parameter("progress",.0)
	old.material.set_shader_parameter("still",1. if app.prefs.still else .0)
	final=.108 if app.prefs.still else duration
	timer=.0
	old.show()

func advance(delta:float):
	var dt=minf(.09,delta)
	seconds+=dt
	if old.visible:
		timer+=dt
		old.material.set_shader_parameter("progress",minf(1.,timer/final))
		if timer>=final:old.hide()
	var open=app.expedition
	active=not app.classic and not app.prologue.playing and (open!=null or app.ui.state=="title")
	var reading=app.ui.page!="" or app.display.end_time>0
	film.visible=active and not reading
	if not film.visible:return
	var t=app.town
	var w=app.get_viewport().get_visible_rect().size
	var survey=open!=null and open.lens in ["wind","temp"]
	var shot=t.title_view or (open!=null and open.in_tour())
	var intimacy=1. if shot else 1.-smoothstep(20.,87.,t.zoom)
	var p=Vector2(-2.,-2.)
	var solar=.0
	var disc=t.sky_mat.get_shader_parameter("disc")
	if disc!=null:
		var point=t.cam.global_position+disc*900.
		if not t.cam.is_position_behind(point):
			p=t.cam.unproject_position(point)/w
			solar=(1.-smoothstep(.21,.56,disc.y))*smoothstep(.04,.157,disc.y)*(1.-t.dusk)
	var control=film.material
	strength=lerpf(strength,0. if survey else 1.,1.-exp(-dt*24.))
	control.set_shader_parameter("sun_image",p)
	control.set_shader_parameter("solar",solar)
	control.set_shader_parameter("strength",strength)
	control.set_shader_parameter("twilight",fog_factor if open else .23)
	control.set_shader_parameter("evening",t.dusk)
	control.set_shader_parameter("intimacy",intimacy)
	control.set_shader_parameter("grain_frame",0 if app.prefs.still else floori(seconds*24.))
	control.set_shader_parameter("overcast",t.tempest)
	control.set_shader_parameter("quality",[.16,.61,1.][t.quality] if t.load_step<2 else .22)
	control.set_shader_parameter("gate",Vector2(w.x/w.y*.697,.988))
