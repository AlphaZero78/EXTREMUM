extends SceneTree
const Game=preload("res://camp/guidance.gd")
const Town=preload("res://world/town.gd")
const World=preload("res://camp/valley.gd")
var g=Game.new()
var city=Town.new()
var view=World.new()
var work="res://.work/field13/models/"
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")

func capture(title:String):
	view.cycle(.016,.0,true)
	for j in 7:
		view.cycle(.016,.0)
		await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.save_png(work+title+".png")
	print(title," | actors ",view.residents.count," | nodes ",city.get_child_count()," | triangles ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(work))
	root.add_child(city)
	city.initialize()
	g.start()
	city.add_child(view)
	view.install(g,city)
	await capture("train")
	for idx in [1,3,4,5,6]:
		g.s.tour=idx
		view.tour_at(idx,true)
		await capture("tour"+str(idx))
	g.s.tour=7
	view.overview(true)
	g.zone(["well","wagon"])
	g.zone(["wood","metal","coal"])
	g.advance(26)
	await capture("works")
	g.advance(244)
	for pt in [Vector2i(-3,-15),Vector2i(3,-15),Vector2i(3,-10)]:
		var j=g.plan_build("house",pt,0 if pt.y!= -10 else 2)
		print("BUILD ",g.order_construction(j))
	view.centre(Vector3(.0,1.,-26.),68.)
	g.advance(47)
	await capture("frame")
	g.advance(143)
	var a=Game.R.GATE
	for b in g.s.buildings.values():
		if b.kind!="house":continue
		var j=g.line_plan("pipe",a,b.door)
		print("PIPE ",g.order_construction(j))
		a=b.door
		g.advance(65)
	print(g.order_construction(g.plan_build("repair",Game.R.GATE)))
	g.advance(272)
	await capture("night")
	view.focus("station",122.)
	city.goal_target.z=-22.
	await capture("neighbourhood")
	g.advance(500)
	view.focus(g.live_id("mill"),45.)
	await capture("mill")
	view.release()
	view.queue_free()
	city.queue_free()
	for i in 7:await process_frame
	quit(0)
