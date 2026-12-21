extends SceneTree
## Use the same game viewport and action rectangles as the player, with no
## OS mouse events or interaction with real saves.
const App=preload("res://main.gd")
const R=preload("res://camp/rules.gd")
var app
var desk
var ui
var g
var world
var out="res://.work/field15/hands/"
var test_mode=""
var ok=0
var failures=[]
var pointer=Vector2(1501.,551.)
var tally={}
var front=false
var last_mark=0.

func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("run")
func step(n:=1):
	for i in n:await RenderingServer.frame_post_draw

func sample(name:String,zoom:=false):
	if zoom and desk!=null:world.cycle(.016,0.,true)
	await step(13 if desk==null or desk.speed==0 else 4)
	var img=root.get_texture().get_image()
	img.save_png(out+name+".png")
	print("PHOTO ",name," ",img.get_size()," ",R.date(g.s.time) if g else "Menu")
func verify(result:bool,what:String):
	if result:ok+=1
	else:
		print("FAILED ",what)
		failures.append(what)
func mark():
	return app.ui if not app.expedition or app.ui.visible else app.expedition.hud

func hit_point(command:String,needed:=true)->Vector2:
	var skin=mark()
	for hit in skin.hit_boxes:
		if hit[1]==command and not hit[3]:return hit[0].get_center()
	if needed:
		verify(false,"Cannot see "+command+" | "+str(skin.hit_boxes.map(func(z):return ("!" if z[3] else "")+z[1])))
	return Vector2(-10.,-10.)

func move(p:Vector2):
	var event=InputEventMouseMotion.new()
	event.position=p;event.relative=p-pointer
	pointer=p
	root.push_input(event,true)
func push(p:Vector2,down:bool,button=MOUSE_BUTTON_LEFT):
	var event=InputEventMouseButton.new()
	event.position=p
	event.pressed=down
	event.button_index=button
	root.push_input(event,true)
func tap(p:Vector2,button=MOUSE_BUTTON_LEFT):
	move(p)
	await step()
	push(p,true,button)
	push(p,false,button)
	await step(2)
func click(command:String):
	var p=hit_point(command)
	if p.x>=0:await tap(p)
func shortcut(code):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	root.push_input(event,true)
	event=event.duplicate()
	event.pressed=false
	root.push_input(event,true)
	await step(2)
func frame(p:Vector2,q:Vector2,button=MOUSE_BUTTON_LEFT):
	move(p);push(p,true,button)
	for i in range(1,5):
		move(p.lerp(q,float(i)/4))
		await step()
	push(q,false,button)
	await step(3)
func enter():
	desk=app.expedition
	ui=desk.hud
	g=desk.game
	world=desk.world
func start():
	await click("settle:new")
	if app.ui.confirm_text!="":await shortcut(KEY_ENTER)
	await step(4)
	if not app.expedition:return false
	enter()
	return true
func first_look():
	await sample("01-train")
	await click("next")
	await step(7)
	await sample("02-keeper",true)
	await shortcut(KEY_SPACE)
	await click("next")
	await step(24)
	await sample("03-well",true)
	await click("tour:5")
	await step(27)
	await sample("04-works",true)
	await click("next")
	await step(28)
	await sample("05-begin",true)
	await click("next")
	await step(10)
	await sample("06-map",true)
	verify(g.s.tour==7 and g.s.time==360,"station tour pauses")
	await click("hint:pick:well")
	await sample("07-collect",true)
	var left=world.project(R.point(g.s.stockpiles.well.pos))
	var right=world.project(R.point(g.s.stockpiles.wagon.pos))
	await frame(left+Vector2(-42,35),right+Vector2(37,-34))
	print("ZONES ",g.s.zones)
	verify(g.s.zones.size()==1 and g.s.zones.values()[0].piles.size()==2,"two supplies with one rectangle")
	await sample("08-zone")
	await click("staff")
	await sample("09-staff")
	await click("select:station")
	await sample("10-station",true)
	await click("goods:water")
	await sample("11-water")
	await click("goals")
	await sample("12-objectives")
	await click("build")
	await sample("13-build")
	await click("place:house")
	world.cycle(.016,0.,true)
	await step(3)
	var center=world.project(R.point(Vector2i(3,-15)))
	await tap(center)
	verify(desk.ready and desk.plan.get("pos",R.NONE)==Vector2i(3,-15),"placement is visible and precise")
	await sample("14-plot")
	await shortcut(KEY_ESCAPE)
	await shortcut(KEY_ESCAPE)
	await click("trips")
	await sample("15-explore")
	await step(19)
	await click("region:lodge")
	await step(15)
	await sample("16-east",true)
	await click("menu")
	await sample("17-menu")
	await click("settings")
	await sample("18-options")
	await shortcut(KEY_ESCAPE)
	print("RESUME ",app.ui.page," ",app.ui.visible," ",desk.menu)
	await click("menu_back")
	await click("city")
	await shortcut(KEY_HOME)
	await sample("19-overview",true)
	await click("speed:8")
	await step(119)
	await shortcut(KEY_SPACE)
	await sample("20-speech")
	await click("goods:water")
	await sample("21-ledger")

func run():
	var args=OS.get_cmdline_user_args()
	test_mode=args[0] if args.size() else "inspect"
	if test_mode!="inspect":out="res://.work/field15/"+test_mode+"/"
	if "diagnose_exit" in args:out="res://.work/field15/logout/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	app=App.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await step(6)
	app.ui.title_fade=5.
	await sample("00-title")
	var result=await start()
	verify(result,"new game through title")
	if result:
		if test_mode=="inspect":await first_look()
		if test_mode=="night":await play_night()
		if test_mode=="pictures":await visual_review()
		if test_mode=="ferry":
			app.begin_settlement("manual")
			enter()
			await step(15)
			await further_afield()
	print("OPENING ",ok," checks, ",failures.size()," problems")
	app.ready_to_play=false
	if app.expedition:
		app.expedition.release()
		app.expedition=null
	app.sound.shutdown()
	app.speech.exit_voices()
	desk=null
	g=null
	await create_timer(.32).timeout
	app.queue_free()
	await step(6)
	quit(1 if failures.size() else 0)
func enough(target:int)->bool:
	return g.s.time>=target or not g.s.messages.is_empty() or g.s.ended

func until(target:int,rate:=KEY_5):
	if target<=g.s.time:return
	await shortcut(rate)
	var stop=0
	while not enough(target) and stop<625:
		await step()
		stop+=1
	verify(stop<625,"time flows up to "+R.date(target))
	if desk.speed>0:await shortcut(KEY_SPACE)
	await step(3)
	print(R.date(g.s.time)," | inventory ",g.s.store," | population ",g.s.population," warm ",g.warm_count," | labor ",g.assigned," | sick ",g.s.sick," | parts ",g.s.made," | messages ",g.s.messages)

func see_goal():
	world.cycle(.016,.0,true)
	await step(4)

func project(c:Vector2i,y:=0.)->Vector2:
	return world.project(R.point(c)+Vector3.UP*y)

func draw_zone(keys:Array,hint:="zone"):
	await click(hint)
	await see_goal()
	var first=project(g.s.stockpiles[keys[0]].pos)
	var area=Rect2(first,Vector2.ZERO)
	for id in keys:area=area.expand(project(g.s.stockpiles[id].pos))
	area=area.grow(26.)
	await frame(area.position,area.end)
	var seen=g.zone_of(keys[0])
	print("WORK AREA ",keys," ",seen," ",g.record(seen))
	verify(seen!="" and keys.all(func(k):return g.zone_of(k)==seen),"work area "+str(keys))

func plan_plot(c:Vector2i,rot:=0,k:="house",label:=""):
	await click("build")
	await click("place:"+k)
	await see_goal()
	var p=project(c)
	await tap(p)
	for i in rot:await shortcut(KEY_F)
	verify(desk.ready and desk.plan.get("pos",R.NONE)==c and desk.angle==rot,"plot "+k+" at "+str(c))
	if label:await sample(label)
	var prior=g.s.projects.size()
	if not desk.plan.is_empty():print("ORDER ",k," ",c," at ",p," -> ",desk.plan.pos," ",desk.plan.why)
	await click("order")
	verify(g.s.projects.size()==prior+1,"started "+k)
	if desk.tool:await click("close")

func plan_line(kind:String,c1:Vector2i,c2:Vector2i,drag:=false,name:=""):
	await click(kind+"s")
	await see_goal()
	var p1=project(c1,.7)
	var p2=project(c2,.7)
	if drag:await frame(p1,p2)
	else:
		await tap(p1)
		await tap(p2)
	print("LINE ",c1," to ",c2," actual ",desk.line_start," to ",desk.end_cell," ",desk.plan.get("why","not set"))
	verify(desk.ready and not desk.plan.is_empty() and desk.plan.why=="","route "+kind+" from "+str(c1))
	if name:await sample(name)
	await click("order")
	if desk.tool:await click("close")

func play_night():
	await click("end_tour")
	await see_goal()
	var home=app.town.target
	await frame(Vector2(694.,335.),Vector2(562.,501.))
	verify(app.town.target.distance_to(home)>3 and desk.sheet=="","map left-drag")
	await shortcut(KEY_HOME)
	await see_goal()
	await draw_zone(["well","wagon"],"hint:pick:well")
	await click("hint:toggle")
	await step(46)
	verify(g.s.time>360 and g.s.gathered.water==0,"no goods before delivery")
	await until(468,KEY_4)
	await sample("01-water")
	if test_mode=="pictures":await residents_view()
	await draw_zone(["coal","wood","metal"],"hint:pick:coal")
	await click("staff")
	var key=g.zone_of("coal")
	await click("priority:"+key+":3")
	verify(g.s.zones[key].priority==3,"priority")
	await click("priority:"+key+":2")
	await click("close")
	await shortcut(KEY_HOME)
	await see_goal()
	await until(637)
	await sample("02-return")
	await plan_plot(Vector2i(3,-15),0,"house","03-house")
	await plan_plot(Vector2i(-3,-15))
	await plan_plot(Vector2i(3,-10),2)
	await until(692)
	await sample("04-frames",true)
	await until(820)
	verify(g.count_kind("house")==3,"three buildings")
	if g.count_kind("house")!=3:return
	await sample("05-dark")
	var coord=R.GATE
	var ix=0
	for b in g.s.buildings.values().duplicate():
		if b.kind!="house":continue
		await plan_line("pipe",coord,b.door,ix==1,"06-pipe" if ix==0 else "")
		coord=b.door
		ix+=1
		await until(g.s.time+63)
	await shortcut(KEY_H)
	await sample("07-heat",true)
	verify(g.warm_count==72,"network heat")
	await shortcut(KEY_H)
	await plan_line("road",R.GATE,g.s.stockpiles.well.door,true,"08-road")
	await until(1142)
	await sample("09-dusk",true)
	await click("layer:wind")
	move(Vector2(1040.,487.))
	await sample("10-wind")
	await click("layer:temp")
	move(Vector2(911.,357.))
	await sample("11-temperature")
	await click("layer:temp")
	await until(1480)
	await sample("12-night",true)
	await until(1800)
	await step(12)
	await sample("13-morning")
	verify("dawn" in g.s.messages and g.s.first.chill==0,"safe first night")
	await click("after_mill")
	await see_goal()
	await sample("14-ruin")
	await click("restore_mill")
	verify(g.staged("repair")==1,"old mill repair")
	await until(1890)
	await sample("15-repairs",true)
	await until(2200)
	print("NIGHT ",g.s.first," ",g.s.complete)
	verify(g.s.complete and g.s.made>0,"first part and playable completion")
	await step(12)
	await sample("16-restart")
	if not g.s.complete:return
	await click("reply:0")
	await shortcut(KEY_HOME)
	await see_goal()
	await click("goals")
	await sample("17-all")
	await click("leave_desk")
	await plan_plot(Vector2i(16,-10),0,"pump")
	world.centre(Vector3(-5.,0.,-26.),75.)
	await see_goal()
	await plan_plot(Vector2i(-8,-15),0,"glass")
	await plan_plot(Vector2i(-3,-10),2)
	await until(g.s.time+313)
	if g.live_id("glass") not in g.s.buildings:verify(false,"greenhouse open");return
	await plan_line("pipe",Vector2i(-3,-13),g.entry(g.live_id("glass")))
	await plan_line("pipe",Vector2i(-3,-13),Vector2i(-3,-12))
	await until(g.s.time+114)
	await click("staff")
	await click("select:station")
	await click("lock:station:1")
	await click("close")
	await shortcut(KEY_HOME)
	await see_goal()
	world.centre(R.point(g.s.stockpiles.coal2.pos),73.)
	await see_goal()
	await draw_zone(["coal2"])
	await shortcut(KEY_HOME)
	await see_goal()
	await click("long")
	await click("trips")
	await step(18)
	await click("region:lodge")
	await step(19)
	await sample("18-team")
	await click("launch:lodge:find")
	await step(10)
	await until(g.s.time+1440*3)
	await step(13)
	await sample("19-bridge")
	verify(g.s.messages.size()>0 and g.s.messages[0].begins_with("signal:lodge:"),"east bank call")
	if not g.s.messages.size():return
	await click("reply:0")
	verify(g.s.population==72,"no arrivals until station")
	await until(g.s.time+1440*3)
	await step(15)
	await sample("19b-platform")
	verify(g.s.messages.size()>0 and g.s.messages[0].begins_with("land:lodge:"),"expedition returned")
	await click("arrived")
	verify(g.s.population==80,"welcome new workers")
	await click("menu")
	await click("manual")
	if desk.dialog.size():await click("accept")
	var saved=g.s.time
	var signature=g.s.store.duplicate()
	await until(saved+43)
	await click("menu")
	await click("save_title")
	await step(3)
	await sample("20-resume")
	await click("settle:load")
	await sample("21-reload")
	await click("settle:manual")
	if not app.expedition:verify(false,"manual resume from menu");return
	enter()
	verify(g.s.time==saved and g.s.store==signature and g.s.population==80 and desk.speed==0.,"manual saved and restored")
	await sample("22-town",true)
func residents_view():
	var target=app.town.goal_target
	var angle=app.town.goal_yaw
	var pitch=app.town.goal_pitch
	var zoom=app.town.goal_zoom
	var point=Vector3(19.,.69,-17.)
	await shortcut(KEY_TAB)
	world.centre(point,20.)
	app.town.goal_yaw=-.54
	app.town.goal_pitch=.422
	await sample("01a-near",true)
	for w in g.s.workers:
		if w.cargo:
			world.centre(R.point(g.round_cell(w))+Vector3.UP,12.)
			app.town.goal_yaw=.713
			app.town.goal_pitch=.294
			await sample("01b-cart",true)
			break
	world.centre(target,zoom)
	app.town.goal_yaw=angle
	app.town.goal_pitch=pitch
	await see_goal()
	await shortcut(KEY_TAB)

func visual_review():
	await step(26)
	await click("next")
	await step(50)
	await sample("00a-keeper")
	await shortcut(KEY_SPACE)
	await step(18)
	await sample("00b-cots")
	await play_night()
	await further_afield()

func further_afield():
	if g.s.population!=80:verify(false,"after arrival");return
	await click("trips")
	await sample("23-south")
	for key in ["ridge","high","lodge"]:
		await click("map_all")
		await step(19)
		await click("region:"+key)
		await step(21)
		await sample("24-"+key)
	await click("map_all")
	await step(24)
	await click("region:ridge")
	await step(20)
	await click("launch:ridge:find")
	await until(g.s.time+1440*5)
	await step(13)
	verify(g.s.messages.size()>0 and g.s.messages[0].begins_with("signal:ridge:"),"coal support")
	if not g.s.messages.size():return
	await click("reply:0")
	await until(g.s.time+1440*5)
	await step(12)
	verify(g.s.messages.size()>0 and g.s.messages[0].begins_with("land:ridge:"),"first mountain cargo")
	if not g.s.messages.size():return
	await sample("24a-coal")
	await click("found_at:ridge")
	await step(20)
	await click("map_all")
	await step(23)
	await click("region:south")
	await step(23)
	await sample("25-west")
	await click("launch:south:find")
	await until(g.s.time+1440*6)
	await step(13)
	verify(g.s.messages.size()>0 and g.s.messages[0].begins_with("signal:south:"),"satellite response")
	await sample("26-telegram")
	if g.s.messages.size():
		await click("reply:1")
		await until(g.s.time+1440*6)
		await step(12)
		await sample("27-cargo")
		verify(g.s.messages.size()>0 and g.s.messages[0].begins_with("land:south:") and g.s.flags.get("south_seed",false),"seeds after delivery")
