extends SceneTree
## Non-interactive render inspection. Does not move the desktop pointer.
const Town=preload("res://world/town.gd")
var town
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("take")
func take():
	var begin=Time.get_ticks_msec()
	town=Town.new()
	root.add_child(town)
	town.initialize()
	town.set_train("passenger",true,true)
	print("Ready: ",Time.get_ticks_msec()-begin," ms")
	await photo("01_station")
	town.title_view=false
	town.overview(true)
	town.weather({"snow":1.0,"night":0.02,"wind":0.53,"storm":0.12,"heat":1.0,"station":false,"grid":false},true)
	await photo("02_winter")
	town.weather({"snow":0.02,"night":0.0,"wind":0.34,"storm":0.03,"heat":0.8,"station":false,"grid":false},true)
	await photo("03_summer")
	town.weather({"snow":1.0,"night":1.0,"wind":0.49,"storm":0.19,"heat":1.0,"station":true,"grid":true,"bypass":true},true)
	await photo("04_midnight")
	town.goal_yaw=PI*0.56
	town.goal_zoom=112.
	town.goal_pitch=0.47
	town.goal_target=Vector3(-21.,6.,0.)
	town.move_camera(0.,true)
	await photo("05_boiler")
	town.weather({"snow":0.91,"night":0.19,"wind":0.61,"storm":0.23,"heat":1.0,"station":true,"grid":true},true)
	town.goal_yaw=0.83
	town.goal_pitch=0.345
	town.goal_zoom=43
	town.goal_target=Vector3(31.,2.87,-14.)
	town.move_camera(0.,true)
	await photo("06_water")
	print("Captured")
	quit()
func photo(key:String):
	for i in 12:
		town.advance(0.03,0.03)
		await RenderingServer.frame_post_draw
	var shot=root.get_texture().get_image()
	shot.save_png("res://evidence/"+key+".png")
	print(key," ",shot.get_size()," fps:",Engine.get_frames_per_second()," draws:",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
