extends SceneTree
const Town=preload("res://world/town.gd")
var town
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("take")

func take():
	town=Town.new()
	root.add_child(town)
	town.initialize()
	town.set_train("passenger",true,true)
	await sample("Station",45)
	town.title_view=false
	town.overview(true)
	town.weather({"snow":1.0,"night":0.21,"wind":0.53,"storm":0.19,"heat":1.0,"station":false,"grid":false},true)
	await sample("Winter",110)
	town.weather({"snow":0.02,"night":0.05,"wind":0.38,"storm":0.0,"heat":1.0,"station":false,"grid":false},true)
	await sample("ColdSun",72)
	town.weather({"snow":1.0,"night":0.89,"wind":1.93,"storm":1.0,"heat":1.0,"station":true,"grid":true},true)
	await sample("Tempest",92)
	town.apply_quality(0)
	await sample("Saving",72)
	quit()
func sample(key:String,count:int):
	var frame=[]
	var last=0
	for i in count+10:
		town.advance(0.023,0.023)
		await RenderingServer.frame_post_draw
		var end=Time.get_ticks_usec()
		if i>=10: frame.append((end-last)/1000.0)
		last=end
	var mean=frame.reduce(func(a,b):return a+b,0.0)/count
	frame.sort()
	root.get_texture().get_image().save_png("res://evidence/"+key+".png")
	print(key," ",root.size," fps %.2f  mean %.2f ms  p95 %.2f ms  tris %d  draws %d"%[1000.0/mean,mean,frame[int(frame.size()*0.95)],Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
