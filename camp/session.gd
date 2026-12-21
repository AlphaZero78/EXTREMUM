extends "res://camp/field_desk.gd"
const SHORTCUTS={"toggle":"toggle","roads":"roads","page:build":"build","page:crew":"zone","page:tech":"pipes",
	"page:council":"population","page:region":"trips","register":"staff","heat":"layer:heat","page:history":"journal",
	"page:goals":"goals","street":"layer:tag","page:guide":"guide","overview":"overview","focus":"focus","hud":"hud"}

func close_request():
	if not live:return
	if host.ui.page=="settings":
		if host.display.end_time>0:host.close_preview(false)
		host.clear_panels()
	if s.ended:
		ask("退出《极点》？","上一次成功保存的进度仍可从主菜单读取。","退出","exit")
	else:ask("要离开回风镇吗？","会把现在的进度记在「最近进度」里。下次可以从这里接着玩。","保存并退出","save_quit","不保存，直接退出")

func clear_hover():
	if not live:return
	cancel_pointer()
	hud.hover=""
	hud.mouse=Vector2(-280.,-280.)
	hud.queue_redraw()

func handle(event:InputEvent):
	if not live:return
	if event is InputEventKey:
		if event.pressed and not event.echo:key_press(event)
	elif event is InputEventMouseMotion:
		if event.position!=hud.mouse:hud.delay_tip=0.
		hud.mouse=event.position
		pointer_motion(hud.mouse)
		post_camera()
	elif event is InputEventMouseButton:
		hud.mouse=event.position
		if event.pressed:pointer_press(event)
		else:pointer_release(event)
	if live:hud.queue_redraw()

func key_press(event:InputEventKey):
	var code=event.keycode
	if code==KEY_ESCAPE:back();return
	if code==host.shortcuts["flip:full"]:host.command("flip:full");return
	if code==host.shortcuts.photo:host.photo();return
	var enter=code in [KEY_ENTER,KEY_KP_ENTER]
	var space=code==host.shortcuts.toggle
	if not dialog.is_empty():
		if enter:dispatch("accept")
		return
	if menu!="":
		if space and menu=="pause":dispatch("menu_back")
		return
	if in_tour():
		if enter or space or code==KEY_RIGHT:walk_tour(s.tour+1)
		elif code==KEY_LEFT:walk_tour(s.tour-1)
		return
	if s.messages.size():
		if message_lock>0:return
		var actions=hud.letter_data(s.messages[0]).choices
		if enter and actions.size()==1:dispatch(actions[0][1])
		elif code>=KEY_1 and code<KEY_1+actions.size():dispatch(actions[code-KEY_1][1])
		return
	if (chart.active or desk!="") and code==host.shortcuts.overview:
		if chart.active:chart.home()
		else:town_view(false);world.overview()
		return
	if enter and tool in ["placing","roads","pipes"]:
		build_here()
		return
	var action=host.shortcuts.find_key(code)
	if action==null:return
	if action.begins_with("speed:"):
		dispatch(action)
	elif action in SHORTCUTS:dispatch(SHORTCUTS[action])

func back():
	cancel_pointer()
	if dialog.size():dialog={};hud.hit_boxes.clear();return
	if menu!="":dispatch("menu_back");return
	if in_tour():walk_tour(R.TOUR.size());return
	if s.messages.size():
		if s.messages[0]=="failure":menu="load"
		elif s.messages[0] in ["arrival_done","dawn"]:respond(0)
		else:menu="pause"
		return
	if chart.active:
		if hidden:hidden=false;return
		if chart.selected!="":
			if chart.aim>4.5:chart.whole()
			chart.selected=""
		else:town_view()
		return
	if desk!="":
		if desk=="debate":
			if argument_id=="mobilise":open_desk("plans","mobilise")
			else:open_desk("vote")
			return
		if desk=="hiring":open_desk("study");return
		if previous_site!="":
			var old=previous_site
			previous_site=""
			open_region(old)
		else:close_field()
		return
	if hidden:hidden=false;return
	if tool=="placing" and ready:
		row_start=R.NONE
		ready=false
		last_proposal=[]
		return
	if tool in ["pipes","roads"] and line_start!=R.NONE:
		reset_path()
		return
	if sheet!="" or tool!="":close_field();return
	if lens!="":lens="";return
	settle_elapsed()
	if s.messages.size() or s.ended:return
	menu="pause"
	hud.hit_boxes.clear()

func run_command(raw:String):
	if not s.ended and raw.get_slice(":",0) in ["war","pact","convoy","vote","fund","release_lab","recall","remove","lift","zone_off","course","argument"]:
		game.flush_clock()
		if s.messages.size() or s.ended:read_changes();return
	if run_regional(raw):return
	var key=raw.get_slice(":",0)
	var id=raw.get_slice(":",1)
	match key:
		"zone_off":
			hud.order_signal(id,"release")
			game.unmark(id)
			close_field()
			show_note("工作区已撤销。手里的货送到北站后，工人会去别处补缺。")
		"remove":
			hud.order_signal(id,"release")
			var result=game.scrap(id)
			game.heat_supply()
			close_field()
			if result:show_note(result,true)
			elif s.journal.size():show_note(s.journal.front()[1])
		"lift":
			var cell=extend_from(id)
			var network=id.get_slice("@",0)
			var segment=world.craft.links_at(network,cell)
			var result=game.lift_line(network,cell)
			if result=="":
				world.craft.lift(network,segment)
				hud.signal_at(cell,Vector2i.ONE,hud.DANGER,"release",segment.keys())
			close_field()
			show_note(result if result else "这段已经拆掉了。",result!="")
		"load":host.begin_settlement(id,book)
		"save_quit":
			if save_progress("auto"):host.finish_session()
		"exit":host.finish_session()
		"manual":do_save()
		"recall":
			if not chart.active and s.survey.size():hud.order_signal(R.A.station(s.survey.id),"release")
			game.recall(id)
			show_note("已经发了信号，等考察队回来吧。")
		"new":host.begin_settlement("new")

func dispatch(raw:String):
	if not live or raw.is_empty():return
	var cmd=raw.get_slice(":",0)
	var arg=raw.get_slice(":",1)
	var n=int(raw.get_slice(":",2))
	if dialog.size() and cmd not in ["accept","decline","without_saving"]:return
	if menu!="" and cmd not in ["menu_back","manual","load_menu","settings","save_title","quit","load","accept","decline","without_saving"]:return
	if s.messages.size() and cmd in ["reply","after_mill","returning","to_title","abandon","retry","settled","found_at","arrived","roadmap"] and message_lock>0:return
	if not hud.kinetics.strikes.has(raw):hud.kinetics.down(raw,hud.time)
	var old_sheet=sheet
	var old_tool=tool
	hud.delay_tip=.0
	if s.ended and not s.messages.size() and cmd not in ["desk","leave_desk","folio_ending","winter_page","folio","record_filter","watch_at","book_scroll","bind_at","region","region_dismiss","sheet_at","target","trips","city","map_filter","map_all","map_zoom","map_center","gate_closeup","menu","menu_back","load_menu","settings","quit","load","accept","decline","return_title","hud","focus","overview","layer","clock","weather","close","site","select","journal","population","goods","goals","guide","older","newer","today","prevday","nextday","quota","study_pick","expert","budget","law","log"]:
		show_note("战役已结束。现在可以回看地图、收支和决定。")
		return
	# Quote from the same minute as the eventual command. Opening a modal
	# freezes the clock, so nothing can silently change on confirmation.
	if cmd in ["menu","warm","appoint","auto_heat","course","argue","floor","vote","pact","fund","war","launch","order","restore_mill","train","queue","study","priority","lock","reserve","stockday","zone_pick","grid_first","recall"] and not locked() and not s.ended:
		game.flush_clock()
		if s.messages.size() or s.ended:read_changes();return
	if region_command(raw):return
	match cmd:
		"menu":
			menu="pause"
			cancel_pointer()
		"menu_back":
			if menu=="load" and not s.ended:menu="pause"
			else:menu=""
		"load_menu":
			book.scan()
			menu="load"
		"settings":
			speech.stream_paused=true
			host.open_page("settings")
			host.ui.mouse=hud.mouse
			host.ui.key_cursor=false
			host.ui.hit_boxes.clear()
			host.ui.visible=true
			hud.hide()
			weather.hide()
			host.town.hide()
			active_settings=true
			host.ui.queue_redraw()
		"manual":
			if "manual" in book.headers:
				ask("更新手动存档？","现在是 "+R.date(s.time)+"。上一份手动存档记在 "+R.date(book.headers.manual.time)+"。","保存","manual")
			else:do_save()
		"save_title":
			if s.ended or save_progress("auto"):host.open_title()
		"quit":close_request()
		"load":
			if s.ended:host.begin_settlement(arg,book)
			else:ask("回到 "+R.date(book.headers[arg].time)+"？","这一刻之后还没保存的安排会丢失。","读取",raw)
		"decline":dialog={}
		"accept":
			var command=dialog.cmd
			dialog={}
			run_command(command)
		"without_saving":host.finish_session()
		"next":walk_tour(s.tour+1)
		"rewind":tell(R.TOUR[s.tour][0],true)
		"prior":walk_tour(s.tour-1)
		"tour":walk_tour(int(arg))
		"end_tour":walk_tour(R.TOUR.size())
		"retour":close_field();review_station()
		"autoplay":auto_tour=not auto_tour
		"silence":silence(true)
		"reply":respond(int(arg))
		"after_mill":respond(0);mill()
		"returning":respond(0);select_site(arg)
		"to_title":
			respond(0)
			if save_progress("auto"):host.open_title()
		"abandon":host.open_title()
		"retry":
			if book.branch!="":host.case_shelf.start(host,book.branch,"start","",true)
			else:host.begin_settlement("new")
		"toggle":toggle_clock()
		"speed":change_speed(float(arg))
		"fold":folded=not folded
		"coach":
			s.coach=not s.coach
			host.prefs.hints=s.coach
			if not host.testing:host.save_preferences()
			folded=false
			close_field()
		"overview":close_field();world.overview()
		"hud":
			if desk!="":town_view(false)
			hidden=not hidden
			if chart.active:
				chart.hovering=""
				host.optics.overlap(.21)
		"focus":
			if tool=="placing":rotate_site()
			elif has_place(focus):world.focus(focus,28.)
			elif has_place(pointed):world.focus(pointed,32.)
			else:world.focus("station",51.)
		"heat":close_field();lens="heat"
		"layer":
			close_field()
			lens="" if lens==arg else arg
		"site":select_site(arg)
		"select":select_site(arg,sheet=="" and tool=="")
		"locate":world.focus(arg,62.)
		"close":close_field()
		"older":hud.page_row=maxi(0,hud.page_row-1)
		"newer":hud.page_row+=1
		"prevday":
			pause_clock()
			hud.day_view=mini(hud.day_view+1,s.history.size());hud.page_row=0
			if hud.day_view:hud.book_day=s.history[s.history.size()-hud.day_view].day
		"nextday":
			hud.day_view=maxi(0,hud.day_view-1);hud.page_row=0
			if hud.day_view:hud.book_day=s.history[s.history.size()-hud.day_view].day
		"today":hud.day_view=0;hud.book_day=-1;hud.page_row=0
		"reserve","stockday":
			if hud.day_view:
				show_note("这是旧账。先回到今天，再调整库存目标。")
				return
			if cmd=="stockday":game.adjust_stock_day(arg,n)
			else:game.set_goal(arg,n)
			var goal=game.stock_goal(arg)
			var frozen=game.winter_stock(arg)
			var body="备够 "+R.amount(arg,goal)+" 后暂停补货。"
			if arg in ["food","water"]:
				body+="已固定数量。点「默认」可让目标随人口调整。" if s.limits.has(arg) else "目标会跟着人口调整。"
			if goal>=game.capacity(arg)-frozen:
				body="目标已到上限，最多能备 "+R.amount(arg,goal)+"。"+("另有 "+R.amount(arg,frozen)+" 封存过冬。" if frozen else "")+"加盖仓库可多存。"
			show_note(body,false,3.6)
		"reserve_note":show_note("库存达到这个数，工人送完手里的货就停。用掉一部分，再派人补货。")
		"goods":
			sheet_to(cmd)
			hud.item_view=arg
		"staff","population","journal","guide","weather","goals","build":
			if cmd=="goals" and s.complete:open_desk("routes",game.c.act)
			elif cmd=="build":
				if sheet==cmd:close_field()
				else:sheet_to(cmd)
			elif sheet==cmd:close_field()
			else:sheet_to(cmd)
		"clock":sheet_to("weather")
		"step":hud.expanded=-1 if hud.expanded==int(arg) else int(arg)
		"log":
			if int(arg)<s.journal.size():select_site(s.journal[int(arg)][2])
		"goal_route":dispatch(game.goal_route(int(arg)))
		"hint":dispatch(raw.trim_prefix("hint:"))
		"recall":
			ask("要让考察队回来吗？","半路折返，这一趟带的水和粮就白费了。过些时候可以再派人去。","发信号","recall:"+arg)
		"pick":activate_zone(arg)
		"zone":
			if tool=="zone":close_field()
			else:activate_zone()
		"zone_rank":rank=int(arg)
		"zone_pick":
			rank=2
			create_zone([arg])
		"confirm_zone":ask("撤销「"+game.title(arg)+"」工作区？","工人会把手里的东西送回北站，空下来后，按优先级去别处。","撤销","zone_off:"+arg)
		"priority":
			var bad=game.level(arg,n)
			game.heat_supply()
			hud.order_signal(arg,"bad" if bad else "release" if n==0 else "level")
			if bad:show_note(bad,true)
			elif n==0 and arg=="station":show_note("北站炉火熄了。候车室和沿线的暖气也停了。",true)
		"lock":
			var result=game.hold_posts(arg,game.record(arg).get("lock",0)+n)
			hud.order_signal(arg,"bad" if result else "level")
			if result:show_note(result,true)
		"mill":mill()
		"restore_mill":start_construction(game.plan_build("repair",R.GATE,s.buildings.ruin.rot))
		"place":place(arg)
		"confirm_remove":
			var title=game.title(arg)
			if arg in s.buildings and s.buildings[arg].kind=="warehouse" and game.warehouse_issue():
				show_note(game.warehouse_issue(),true,5.);return
			if arg in s.projects:ask("撤回工单？",title+"会立即停工，没用完的材料会送回北站。","撤回","remove:"+arg)
			else:ask("要拆掉"+title+"吗？","会收回一部分材料，工人和住户要重新安置。"+("旧车床会留在这里。" if arg in s.buildings and s.buildings[arg].kind=="mill" else ""),"拆除","remove:"+arg)
		"confirm_lift":
			var what=R.SPECS[arg.get_slice("@",0)][0]
			ask("要拆掉这段"+what+"吗？","整张工单铺好的这一段都会拆掉。"+("检查下游住户还有没有别的暖气来源。" if arg.begins_with("pipe") else "镇民会改道。"),"拆除","lift:"+arg)
		"extend":lay(arg.get_slice("@",0),extend_from(arg))
		"pipes","roads":
			if tool==cmd:close_field()
			else:lay("pipe" if cmd=="pipes" else "road")
		"pipe_home":lay("pipe",game.entry(arg))
		"restart_line":reset_path()
		"branch":suggest_branch()
		"connect_plots":
			include_pipes=not include_pipes
			recompute(true)
		"street_heat":
			whole_street=true
			line_start=R.GATE
			end_cell=R.GATE
			ready=true
			recompute(true)
		"order":build_here()
		"turn":rotate_site()
	if live:
		if not cmd in ["reply","goals","hint","goal_route","menu","menu_back","restore_mill","launch","order","close"]:
			if sheet!="" and sheet!=old_sheet:host.sound.effect("open")
			elif tool!="" and tool!=old_tool:host.sound.effect("open")
		if cmd=="close" and (old_sheet!="" or old_tool!=""):host.sound.effect("close")
		read_changes()
		hud.hover=""
		hud.hit_boxes.clear()
		hud.queue_redraw()
