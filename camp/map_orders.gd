extends "res://camp/flow.gd"
## Input is local to this game viewport. Never position or capture the system pointer.

var row_start=R.NONE
var include_pipes=true
var whole_street=false

func close_field():
	row_start=R.NONE
	include_pipes=true
	whole_street=false
	if chart.active:chart.hide_chart()
	if desk=="debate" and voice_name.begins_with("seat_"):silence(true)
	desk=""
	sheet=""
	tool=""
	candidates=[]
	focus=""
	kind=""
	angle=0
	line_start=R.NONE
	end_cell=R.NONE
	ready=false
	plan={}
	last_proposal=[]
	world.preview({})
	hud.page_row=0
	hud.day_view=0
	toast_time=0.
	if lens=="auto_heat":lens=""
	cancel_pointer()

func sheet_to(name:String):
	close_field()
	hidden=false
	sheet=name
	if name=="goals":
		hud.expanded=-1
		var goals=game.pledge()
		for i in goals.size():
			if not goals[i][0]:hud.expanded=i;break

func has_place(id:String)->bool:
	return id in s.stockpiles or id in s.buildings or id in s.projects or "@" in id

func select_site(id:String,nearby:=false):
	if id in R.A.SITES and game.known_trail(id):open_region(id);return
	if not has_place(id):return
	sheet_to("site")
	focus=id
	hud.order_signal(id)
	if "@" not in id:
		var z=41. if id in s.stockpiles else 64.
		if not nearby:
			world.focus(id,z)
		else:
			var point=world.project(world.stage_mark(id))
			if point.x>hud.w-450. or point.y<hud.h*.19 or point.y>hud.h*.75:world.focus(id,clampf(host.town.zoom,35.,88.))
	if id in s.stockpiles and lens!="tag":lens=""
	if id=="ruin":lens=""

func mill():
	var id=game.live_id("mill")
	if id=="":id=game.live_id("repair")
	if id=="":id="ruin"
	select_site(id)

func place(kind1:String):
	var why=game.grade(kind1)
	if why!="":
		if kind1 in R.REQUIRE:dispatch("desk:study:"+R.REQUIRE[kind1])
		elif kind1=="pit":open_region("ridge")
		show_note(why,true)
		return
	close_field()
	kind=kind1
	tool="placing"
	lens=""
	if kind1=="pit":
		world.centre(Vector3(-48.,.2,21.),116.)
		host.town.goal_pitch=1.096
	elif kind1=="pump":
		var z=clampf(host.town.goal_target.z,-21.,62.)
		var bank=game.V.stream(z)
		world.centre(Vector3(bank+(-13. if host.town.goal_target.x<bank else 13.),.0,z),78.)
	elif host.town.goal_target.z< -34. or host.town.goal_target.z>72.:
		var aim=host.town.goal_target
		aim.z=clampf(aim.z,-23.,61.)
		aim.y=.2
		world.centre(aim,88.)
	elif host.town.goal_zoom<46. or host.town.goal_pitch<.55:
		host.town.goal_zoom=62.;host.town.goal_pitch=.886
	post_camera()

func activate_zone(site:=""):
	close_field()
	tool="zone"
	lens=""
	if site in s.stockpiles:
		if s.stockpiles[site].amount<=0:
			var alt=game.find_pile(s.stockpiles[site].item)
			if alt!="":site=alt
		var pt=world.stage_mark(site)
		if site in ["wagon","well"]:pt=(world.stage_mark("wagon")+world.stage_mark("well"))*.5
		if site in ["wood","coal","metal"]:pt=world.stage_mark("wood")+Vector3(0,0,-3.)
		world.centre(pt,72.)
		host.town.goal_yaw=.045

func create_zone(members:Array):
	if members.is_empty():
		show_note("这里没圈到物资。把彩色的方框或上方的牌子圈进去。",true)
		return
	settle_elapsed()
	if s.messages.size() or s.ended:return
	var id=game.zone(members,rank)
	if id=="":show_note("已经搬完了，去别处找找。",true);return
	var region=s.zones[id]
	hud.order_signal(id,"assign")
	var n=game.people_for(id)
	var msg=region.name+"    已派 %d 人"%n if n else region.name+"    已排入班表，等人手空出来。"
	if n and not speed:msg+="。按 "+key("toggle")+"，让他们动身。"
	if region.piles.size()>1:msg="同一工作区    "+msg
	host.sound.effect("order")
	close_field()
	show_note(msg,false,3.2)

func extend_from(token:String)->Vector2i:
	var item=token.get_slice("@",1)
	return Vector2i(int(item.get_slice(",",0)),int(item.get_slice(",",1)))

func lay(id:String,start:=R.NONE):
	close_field()
	kind=id
	tool="pipes" if id=="pipe" else "roads"
	lens=""
	line_start=start
	if host.town.goal_pitch<.78:host.town.goal_pitch=.89
	if host.town.goal_zoom<52.:host.town.goal_zoom=62.
	if start!=R.NONE:
		var p=R.point(start)
		var near=R.point(R.GATE)
		if id=="pipe" and start!=R.GATE and start not in game.heat_links:
			for c in game.heat_links:
				if start.distance_squared_to(c)<start.distance_squared_to(game.as_point(near)):near=R.point(c)
			world.centre(p.lerp(near,.5),clampf(69.+p.distance_to(near)*2.47,69.,279.))
			host.town.goal_pitch=1.1
		else:world.centre(p,maxf(74.,host.town.goal_zoom))
	post_camera()

func nearest_heating_end()->Vector2i:
	if tool!="pipes":return R.NONE
	if line_start==R.NONE:return R.GATE
	var closest=R.NONE
	var dist=1.0e9
	if line_start in game.heat_links and (line_start in s.pipes or line_start==R.GATE):
		for b in s.buildings.values():
			if b.kind not in ["house","dorm","glass","ward","geo","heater","plant","exchanger"] or b.connected:continue
			var d=line_start.distance_squared_to(b.door)
			if d<dist:
				closest=b.door
				dist=d
	else:
		for q in game.heat_links:
			if q==line_start or q!=R.GATE and q not in s.pipes:continue
			var d=line_start.distance_squared_to(q)
			if d<dist:
				closest=q
				dist=d
	return closest

func suggest_branch():
	if tool!="pipes" or line_start==R.NONE:return
	var aim=nearest_heating_end()
	if aim==R.NONE:return
	end_cell=aim
	ready=true
	recompute(true)

func snap(p:Vector2)->Vector2i:
	var cell=world.cell(p)
	# Prefer the exact point on the visible connector to a roof behind it.
	var best=R.NONE
	var min_dist=18.*18.
	for c in game.doors:
		var id=game.doors[c]
		if kind=="pipe" and id not in s.buildings and id not in s.projects:continue
		var center=world.project(R.point(c)+Vector3.UP*.7)
		var dist=center.distance_squared_to(p)
		if dist<min_dist:
			min_dist=dist
			best=c
	if best!=R.NONE:return best
	if kind=="pipe" and cell in s.pipes:return cell
	if kind=="pipe" and cell in game.doors and game.doors[cell] in s.buildings:return cell
	if kind=="road" and cell in s.roads:return cell
	var label=world.identify(p)
	if label in s.buildings and s.buildings[label].kind not in ["ruin","mill"] and (label=="station" or cell in game.owners or cell not in game.doors):
		return game.entry(label)
	return game.line_snap(cell,kind)

func reset_path():
	whole_street=false
	world.preview({})
	line_start=R.NONE
	ready=false
	plan={}
	end_cell=R.NONE
	last_proposal=[]

func recompute(force:=false):
	if end_cell==R.NONE:return
	var state=[kind,angle,line_start,end_cell,game.revision,s.store.timber,s.store.iron,s.store.parts,row_start,include_pipes,whole_street,ready]
	if last_proposal==state and not force:return
	last_proposal=state
	if tool=="placing":
		if (ready or row_start!=R.NONE) and (kind in game.STREET_KINDS or row_start!=R.NONE):
			var points=game.street_points(kind,row_start,end_cell,angle)
			plan=game.street_plan(kind,points,angle,include_pipes)
		else:plan=game.plan_build(kind,end_cell,angle)
	elif tool=="pipes" and whole_street:plan=game.street_plan("pipe",[],0,true)
	elif tool in ["roads","pipes"] and line_start!=R.NONE:plan=game.line_plan(kind,line_start,end_cell)
	world.preview(plan)

func map_point(p:Vector2,finish:=false):
	if tool=="placing":
		if drag!="row" and not finish:row_start=R.NONE
		end_cell=world.cell(p)
		ready=finish
	elif tool in ["roads","pipes"]:
		if whole_street and finish:reset_path()
		if line_start==R.NONE:
			if not finish:return
			var c=snap(p)
			if not game.ground(c):
				show_note("这个地方不能走。选在门前的接头或空地上。",true)
				return
			line_start=c
			hud.signal_at(c,Vector2i.ONE,hud.HONEY,"pin")
			end_cell=c
			ready=false
			host.sound.effect("tap")
		else:
			end_cell=snap(p)
			ready=finish and end_cell!=line_start
	else:return
	if finish:toast_time=0.
	recompute(finish)
	if ready and finish and not plan.is_empty():
		var no=not plan.why.is_empty()
		var dims=game.size_for(kind,angle) if tool=="placing" else Vector2i.ONE
		hud.signal_at(end_cell,dims,hud.DANGER if no else hud.ICE,"bad" if no else "pin")

func rotate_site():
	if tool!="placing":return
	var count_before=plan.get("count",0)
	angle=posmod(angle+1,4)
	host.sound.effect("tap")
	recompute(true)
	if ready and count_before!=plan.get("count",0) and count_before>0:
		show_note("转向后能排下 %d 座，原先是 %d 座。请核对用料再开工。"%[plan.get("count",0),count_before])
	if not plan.is_empty():hud.signal_at(plan.pos,game.size_for(kind,angle),hud.HONEY,"orient")

func build_here():
	if not ready or plan.is_empty():
		show_note("先点地图选好位置。",true);return
	var shown=plan
	recompute(true)
	if plan.has("works"):
		if shown.get("works",[])!=plan.works or shown.cost!=plan.cost:
			show_note("工地有变化。请核对最新用料，再确认一次。",true)
			return
		var problem=game.order_street(plan)
		if problem:
			show_note(problem,true)
			return
		var note=("%s %d 座，"%[R.SPECS[kind][0],plan.count] if plan.count else "")
		if plan.length:note+="暖管 %d 米，"%plan.length
		note+="已领 "+R.bill(plan.cost)+"。"
		close_field()
		read_changes()
		show_note(note,false,4.2)
		return
	start_construction(plan)

func start_construction(order:Dictionary):
	var result=game.order_construction(order)
	if result!="":
		hud.signal_at(order.pos,game.size_for(order.kind,order.rot),hud.DANGER,"bad")
		show_note(result,true)
		return
	var id=s.projects.keys().back()
	var name=R.SPECS[order.kind][0]
	var crew=game.people_for(id)
	var text=name+"已经领料。"+("派了 %d 人去施工。"%crew if crew else "眼下没人手，先调一下优先级。")
	if not speed and crew:text=name+"已经领料。按 "+key("toggle")+" 让工人出发。"
	if not crew and game.targets.get(id,0)>0:text=name+"已经领料。工人送完手头的货就来。"
	close_field()
	read_changes()
	show_note(text)
	if order.kind=="repair":select_site(id,true)

func sector(p:Vector2)->Array:
	var area=Rect2(anchor,p-anchor).abs()
	var clicked=area.size.length()<8.
	var selected=[]
	if clicked:
		for id in hud.pins:
			if id in s.stockpiles and hud.pins[id].has_point(p):return [id]
		var result=world.identify(p)
		if result in s.stockpiles and s.stockpiles[result].amount>0:return [result]
		for id in s.stockpiles:
			if s.stockpiles[id].amount<=0:continue
			if world.cell(p).distance_to(s.stockpiles[id].pos)<2.6:return [id]
		return []
	for id in s.stockpiles:
		var pile=s.stockpiles[id]
		if pile.amount<=0:continue
		var point=world.project(R.point(pile.pos)+Vector3.UP)
		var tag=hud.pins.get(id,Rect2())
		if area.grow(5.).has_point(point) or tag.has_area() and area.grow(2.).has_point(tag.get_center()):selected.append(id)
	return selected

func post_camera():
	if locked() or desk!="":pointed="";return
	if chart.active:
		pointed=""
		if hidden:chart.hovering="";return
		var over=hud.hit_at(hud.mouse)
		if over.size() and over[1].begins_with("region:"):chart.hovering=over[1].get_slice(":",1)
		elif hud.mouse.x<0 or hud.in_panel(hud.mouse):chart.hovering=""
		else:chart.hovering=chart.identify(hud.mouse)
		return
	var p=hud.mouse
	if drag=="zone":
		candidates=sector(p);return
	if drag in ["line","row"]:
		map_point(p);return
	if tool!="" and ready:recompute()
	if hud.in_panel(p) or hidden or p.x<0 or p.y<0 or drag!="":
		pointed=""
		return
	if tool=="" or tool=="zone":pointed=world.identify(p)
	else:
		pointed=""
		if not ready:map_point(p)

func wheel(event:InputEventMouseButton):
	if locked():return
	var dir=1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1
	if not hidden and not s.ended and Rect2(217.,9.,143.,45.).has_point(event.position):
		var hit=hud.hit_at(event.position)
		if not hit.is_empty() and hit[1].begins_with("speed:"):
			var rates=[.5,1.,4.,8.,16.,48.]
			var current=speed if speed>0. else last_speed
			var next=clampi(rates.find(current)-dir,0,rates.size()-1)
			change_speed(rates[next])
			host.sound.effect("tap")
			hud.queue_redraw()
			return
	if chart.active:
		if not hud.in_panel(event.position) or hud.hover.begins_with("region:"):
			chart.zoom_at(event.position,pow(.82,dir*maxf(.25,event.factor)))
		return
	if desk!="":
		dispatch("book_scroll:"+str(dir));return
	if sheet!="" and hud.inspect_area.has_point(event.position):
		if sheet in ["staff","journal","guide","goods"]:
			hud.page_row=maxi(0,hud.page_row+dir)
			hud.queue_redraw()
		return
	if not hud.in_panel(event.position):
		if dir>0 and host.town.goal_zoom>=292. and sheet=="" and tool=="" and not hidden:open_region()
		else:world.zoom(event.position,pow(1.176,dir*maxf(.25,event.factor)))

func pointer_press(event:InputEventMouseButton):
	if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:wheel(event);return
	if event.button_index not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:return
	cancel_pointer()
	var p=event.position
	anchor=p
	moving_from=p
	button_down=event.button_index
	if button_down==MOUSE_BUTTON_RIGHT:
		drag="context"
		return
	var item=hud.hit_at(p)
	if chart.active and not Rect2(Vector2.ZERO,hud.size).has_point(p):return
	if chart.active and not locked() and (item.is_empty() and not hud.in_panel(p) or item.size() and item[1].begins_with("region:")):
		drag="atlas"
		press=item[1] if item.size() else "region:"+chart.identify(p)
		return
	var map_item=not item.is_empty() and item[1].begins_with("select:") and hud.pins.has(item[1].trim_prefix("select:")) and hud.pins[item[1].trim_prefix("select:")].has_point(p)
	if item.size() and not map_item:
		if button_down==MOUSE_BUTTON_LEFT and not item[3]:
			press=item[1]
			hud.held=press
			drag="button"
		return
	if locked() or desk!="" or chart.active or (not map_item and hud.in_panel(p)):return
	if button_down==MOUSE_BUTTON_MIDDLE or hidden:
		drag="pan";return
	if tool=="zone":
		candidates=sector(p)
		drag="zone"
	elif tool in ["pipes","roads"]:
		if line_start==R.NONE:
			map_point(p,true)
			if line_start!=R.NONE:drag="line"
		else:drag="end"
	elif tool=="placing":drag="plan"
	else:
		drag="map"
		if map_item:press=item[1]

func pointer_motion(p:Vector2):
	if drag=="" or p==moving_from:return
	if not dragged and anchor.distance_to(p)>5.1:dragged=true
	if dragged:
		match drag:
			"atlas":chart.by(p-moving_from)
			"context":
				if not locked() and not chart.active and desk=="":world.orbit_camera(p-moving_from)
			"plan","row":
				if kind in game.ROW_KINDS:
					drag="row"
					row_start=world.cell(anchor)
					map_point(p)
				else:
					drag="pan"
					host.town.grab_map(moving_from,p)
			"map","pan":
				drag="pan"
				host.town.grab_map(moving_from,p)
			"zone":candidates=sector(p)
			"line","end":map_point(p)
	if dragged:moving_from=p

func pointer_release(event:InputEventMouseButton):
	if button_down!=event.button_index:return
	var pos=event.position
	pointer_motion(pos)
	var mode=drag
	var intent=press
	var moved=dragged
	cancel_pointer()
	match mode:
		"button":
			var box=hud.finish_press(pos,anchor,intent)
			if box.size() and box[1]==intent and not box[3]:
				host.sound.effect("tap")
				dispatch(intent)
		"atlas":
			if not moved and event.button_index==MOUSE_BUTTON_LEFT and chart.active and not hidden:
				if intent=="region:home":dispatch("city")
				elif intent=="region:":dispatch("region_dismiss")
				else:dispatch(intent)
		"context":
			if not moved and (locked() or chart.active or desk!="" or sheet!="" or tool!="" or lens!=""):back()
		"map":
			if not moved and not locked():
				var id=intent.trim_prefix("select:") if intent else world.identify(pos)
				if has_place(id):select_site(id,true)
				elif sheet!="":close_field()
		"plan","row","end":
			if mode=="plan":row_start=R.NONE
			if not hud.in_panel(pos):map_point(pos,true)
			elif mode=="row":
				row_start=R.NONE
				ready=false
				plan={}
				world.preview({})
		"line":
			if moved and not hud.in_panel(pos):map_point(pos,true)
		"zone":
			var picks=sector(pos)
			candidates=[]
			create_zone(picks)

func open_region(_key:=""):pass
func back():pass
func dispatch(raw:String):pass
