extends SceneTree
## Offline master plates. The presentation timeline is frame counted so a
## ride through a complex city never costs a frame of the finished film.
const Optic=preload("res://tools/film/optic.gd")
const TRACKS={
	"summer":[0.,9.,"res://tools/film/summer.gd"],
	"orbit":[9.,24.,"res://tools/film/worlds.gd"],
	"depths":[24.,43.5,"res://world/depths/descent.gd"],
	"ticket":[43.5,51.,"res://tools/film/desk.gd"],
	"rail":[51.,76.,"res://tools/film/rail.gd"],
	"ledger":[76.,98.,"res://tools/film/desk.gd"],
	"pump":[98.,104.,"res://tools/film/rail.gd"],
	"title":[104.,112.,"res://tools/film/title.gd"]
}
var grade:ShaderMaterial
var shot=""
var scene
var take
var jobs=[]
var failed:=false
var sample_only:=true
var start:int
var stop:int
var logpath:String
var tiny:=false

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func progress(t:float):
	var f=t+take[0]
	var focus=.0
	var tint=.0
	var exposure=0.
	var grain=.018
	var a=1.
	match shot:
		"summer":
			focus=.32
			a=smoothstep(.11,2.14,f)
		"orbit":
			focus=.17
			a=1.-.95*smoothstep(23.45,24.,f)
			if f<17.:
				tint=.33
				a=1.-.92*smoothstep(16.39,17.,f)
			else:a*=.05+.95*smoothstep(17.,17.78,f)
		"depths":
			focus=.48
			a=.06+.94*smoothstep(24.,24.79,f)
		"ticket":
			focus=.46
			tint=.2
		"rail":
			focus=.51
			tint=.36-.58*smoothstep(57.,65.,f)
			a=(1.-.9*smoothstep(66.73,67.51,f))+.9*smoothstep(67.55,68.53,f)
			a*=1.-.94*smoothstep(75.17,76.,f)
		"ledger":
			focus=.34
			tint=.29
			a=smoothstep(76.,76.86,f)
		"pump":
			focus=.58
			tint=-.16
		"title":
			focus=.34
			a=1.-smoothstep(110.04,111.86,f)
	grade.set_shader_parameter("density",focus)
	grade.set_shader_parameter("grain",grain)
	grade.set_shader_parameter("warmth",tint)
	grade.set_shader_parameter("aperture",exposure)
	grade.set_shader_parameter("visibility",a)
	grade.set_shader_parameter("seconds",f)
	scene.frame(t)

func await_queue():
	var task=jobs.pop_front()
	if WorkerThreadPool.wait_for_task_completion(task)!=OK:failed=true

func write_frame(img:Image,path:String):
	if img.save_png(path)!=OK:
		failed=true
		push_error("Could not store "+path)

func run():
	var opt=OS.get_cmdline_user_args()
	shot=opt[0]
	take=TRACKS[shot]
	sample_only=opt.size()<2 or opt[1]!="film"
	start=roundi(take[0]*30)
	stop=roundi(take[1]*30)
	root.content_scale_size=root.size
	root.msaa_3d=Viewport.MSAA_4X
	root.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	root.scaling_3d_scale=1.
	root.use_taa=false
	root.use_debanding=true
	print("PV SET ",shot," view=",root.size," start=",start," stop=",stop)
	var build_plates=load(take[2])
	scene=build_plates.new()
	scene.set_meta("shot",shot)
	root.add_child(scene)
	scene.prepare()
	var finish=CanvasLayer.new()
	finish.layer=90
	root.add_child(finish)
	var veil=ColorRect.new()
	finish.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grade=Optic.shader("finish",{"sample_bars":sample_only})
	veil.material=grade
	progress(.0)
	for k in 8:await RenderingServer.frame_post_draw
	if sample_only:
		for val in opt.slice(1):
			var f=val.to_float()
			progress(f-take[0])
			for k in 4:await RenderingServer.frame_post_draw
			var name="res://.work/pv11/storyboard/%s_%05d.png"%[shot,roundi(f*100.)]
			var img=root.get_texture().get_image()
			if img.save_png(name)!=OK:failed=true
			print("PLATE ",name," ",img.get_size())
	else:
		var root_dir="pv17" if OS.get_environment("EXTREMUM_FILM")=="17" else "pv11"
		logpath="res://.work/"+root_dir+"/camera/"+shot+"/"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(logpath))
		for f in range(start,stop):
			if failed:break
			if jobs.size()>7:await_queue()
			progress((f-start)/30.)
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			if img.get_size()!=Vector2i(2560,1440):
				print("unexpected size ",img.get_size())
				failed=true
				break
			var plate=img.get_region(Rect2i(0,176,2560,1088))
			var path=logpath+"%05d.png"%f
			jobs.append(WorkerThreadPool.add_task(write_frame.bind(plate,path)))
			if f%150==0:print("PV ",shot," ",f," / ",stop)
		while not jobs.is_empty():await_queue()
	if scene.has_method("release"):scene.release()
	veil.material=null
	grade=null
	scene.queue_free()
	finish.queue_free()
	await process_frame
	for i in 5:await RenderingServer.frame_post_draw
	print("PLATES FINISHED ",shot," ",stop-start," ",not failed)
	quit(1 if failed else 0)
