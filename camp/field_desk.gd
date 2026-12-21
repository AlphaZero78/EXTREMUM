extends "res://camp/map_orders.gd"
## The map and the town share a clock. Only a letter, explicit pause or
## a confirmation stops it. Dismissing a map leaves the player's camera alone.
var resume_tab=""
var chosen_tech="E1"
var follow_research=false
var tech_class=0
var topic_line="cold"
var law_view="L01"
var argument_id="L01"
var argument_way=1
var delegate=0
var course_page=0
var index_page=0
var cabinet_page=0
var chosen_budget="apprentice"
var policy_key="heat"
var last_subject=""
var quote_text=""
var archive_panel="records"
var record_filter="all"
var pinned_watch=-1
var pinned_receipt=""
var record_step=0
var previous_site=""
var panel_book=[]

func open_region(key:=""):
	if key!="" and not game.known_trail(key):key=""
	if key=="home":town_view();return
	if not chart.active:
		old_city=[focus,sheet,lens,hud.page_row,hud.day_view]
		if tool!="":old_city=[]
		host.optics.overlap(.316)
		close_field()
		hidden=false
		lens=""
		host.sound.effect("open")
		chart.start(host,game,hud.size,host.prefs.still,key)
		if key=="" and not chart.selected.is_empty():chart.selected=""
	else:chart.choose(key)
	pointed=""
	hud.hover=""
	hud.hit_boxes.clear()
	hud.queue_redraw()

func town_view(restore:=true):
	if chart.active:
		host.optics.overlap(.241)
		chart.hide_chart()
	close_field()
	if restore and old_city.size()==5 and (old_city[0]=="" or has_place(old_city[0])):
		focus=old_city[0];sheet=old_city[1];lens=old_city[2]
		hud.page_row=old_city[3];hud.day_view=old_city[4]
	old_city=[]
	hidden=false
	host.sound.effect("close")
	hud.hit_boxes.clear()

func speak_at_floor():
	var id="seat_"+argument_id.to_lower()+"_"+str(delegate)
	if voice_name.begins_with("seat_"):silence(true)
	if argument_id!="mobilise" and delegate not in game.argument_rows(argument_id,argument_way):civic_voice(id)

func open_desk(page:String,detail:=""):
	if chart.active:previous_site=chart.selected
	if desk=="" and chart.active:host.optics.overlap(.23)
	if desk=="" and not chart.active:old_city=[]
	close_field()
	desk=page
	hidden=false
	index_page=0
	archive_focus=detail
	if page=="hiring" and detail!="" and detail in s.buildings:
		var sites=s.buildings.values().filter(func(b):return b.kind=="lab")
		index_page=int(maxi(0,sites.find(s.buildings[detail]))/5)
	if page=="warmth" and detail!="" and detail in s.buildings:
		index_page=int(maxi(0,game.heat_clients().find(s.buildings[detail]))/8)
	if page=="routes":policy_key=detail if detail in ["heat","treaty","rule"] else game.c.act
	if page=="plans" and detail in game.Q.PILOTS:chosen_budget=detail
	if page=="vote" and detail in R.D.LAWS:law_view=detail
	if page=="study":follow_research=detail=="" or (game.c.queue.size()>0 and detail==game.c.queue.front())
	if page=="study" and (detail in R.D.TECH or game.c.queue.size()):
		chosen_tech=detail if detail in R.D.TECH else game.c.queue[0]
		tech_class="ABCDEF".find(chosen_tech.left(1))
	if page=="plans" and detail=="mobilise":chosen_budget=detail
	if page=="records":
		archive_panel="supply" if detail=="review" else detail if detail in ["supply","journeys","trains","winters"] else "records"
		record_filter=detail if detail in ["review","public","rail","vote","work"] else "all"
		pinned_watch=-1
		pinned_receipt=""
		record_step=0
	host.sound.effect("open")

func report_issue(issue:String,ok:String):
	if issue!="":show_note(issue,true,5.1)
	else:
		show_note(ok,false,4.8)
		host.sound.effect("done")
		read_changes()
		if not s.ended and s.complete and s.messages.is_empty():save_progress("auto")
	hud.hit_boxes.clear()

func screen_quote(raw:String):
	var type=raw.get_slice(":",0)
	var action=raw.get_slice(":",1)
	var key=raw.get_slice(":",2)
	var extra=raw.get_slice(":",3)
	var result={}
	if type=="pact":result=game.foreign_order(action,key,extra,int(extra))
	elif type=="war":result=game.force_budget(key,action)
	elif type=="fund":result=game.pilot_quote(action)
	if result.get("why","")!="":show_note(result.why,true);return
	var body=game.departure_quote(key) if result.get("on_board",false) else result.body+" "+hud.service_cost(result)
	if key in R.A.SITES and not result.label.contains(R.A.name_of(key)):body=R.A.name_of(key)+"。"+body
	if type=="war" and action in ["take","levy"]:
		body+="\n调走后，镇里还剩 %d 桶净水、%d 份口粮、%d 筐煤，本季还能用 %d 趟车。"%[game.stock_after("water",result.fee.water),game.stock_after("food",result.fee.food),game.stock_after("coal",result.fee.coal),game.c.trains-result.cars]
		var risk=game.reserve_warning((result.time+7*(1 if action=="levy" else game.pressure_weeks(key)))*1440,result.fee,result.troops)
		if risk:body+=" "+risk
		body+="\n"+game.war_consequences(key)
	elif type=="war" and action=="relieve":body+="\n发车后，镇上可领的口粮还剩 %d 份。"%game.stock_after("food",result.fee.food)
	ask(result.label+"？",body,"确认下令",raw)

func run_regional(raw:String)->bool:
	var what=raw.get_slice(":",0)
	var job=raw.get_slice(":",1)
	var key=raw.get_slice(":",2)
	var extra=raw.get_slice(":",3)
	match what:
		"pact":
			var problem=game.foreign(job,key,extra,int(extra))
			report_issue(problem,"安排已经记在"+R.A.name_of(key)+"的账上。")
			if not problem:chart.page="relations"
		"war":
			var bad=game.march(job,key)
			var response="已向"+R.A.name_of(key)+"发出指令。"
			if not bad and job in ["repair","relieve"]:response=R.A.name_of(key)+"的"+game.public_delivery(key)
			if not bad and job=="shelter":response=R.A.name_of(key)+"给 12 人开了仓。当地拨出 36 份粮，余 %d 份。"%game.c.towns[key].food
			report_issue(bad,response)
			if not bad:
				chart.page="government" if job in ["repair","shelter","relieve"] else "command"
				if job in ["take","levy","cease","return"]:chart.frame_journey(key)
		"fund":
			var issue=game.fund(job)
			var note="已安排"+game.Q.PILOTS[job][0]+"。"
			if not issue and job=="counsel":note="已给 %d 人发了口粮和铺盖。"%game.c.flags.last_housing.people
			report_issue(issue,note)
		"vote":
			if voice_name.begins_with("seat_"):silence(true)
			var issue=game.vote(job,int(key))
			if not issue:
				desk="plans" if job=="mobilise" else "vote"
				if job=="mobilise":chosen_budget=job
			report_issue(issue,"表决结果已经记入镇志。")
		"release_lab":
			if game.lab_contract(job,key=="day").is_empty():show_note("这个岗位已经空出来了。")
			else:report_issue(game.appoint(job,key=="day"),"研究员已回到普通工班。")
		"course":report_issue(game.enroll(job),"学员已经报到，研究员值班时上课。")
		"argument":
			if voice_name.begins_with("seat_"):silence(true)
			var issue=game.address_seat(job,int(key),int(extra),raw.get_slice(":",4))
			report_issue(issue,R.D.SPEAKERS[int(extra)]+"已经答复。")
		"convoy":report_issue(game.staff_route(job),"已更新"+R.A.name_of(job)+"的派驻安排。")
		_:return false
	return true

func region_command(raw:String)->bool:
	var keys=raw.split(":")
	var cmd=keys[0]
	var arg=keys[1] if keys.size()>1 else ""
	var extra=keys[2] if keys.size()>2 else ""
	if cmd in ["launch","tour","vote","fund","train","post_at","pact","war","study","queue","approve"] and s.ended:return true
	match cmd:
		"trips":
			if chart.active:town_view()
			else:open_region()
		"city":town_view()
		"region":
			if arg=="":return true
			open_region(arg)
			if chart.active and arg in s.explored and not game.team_at(arg).size():
				if extra in ["command","government","relations"] and arg in R.A.POST:
					chart.page="command" if extra=="government" and not game.c.towns[arg].rule else extra
					chart.legend="control" if extra!="relations" else "terrain"
				elif extra=="link":chart.page="link";chart.legend="supply"
				elif chart.legend=="control" and arg in R.A.POST:chart.page="command"
				elif chart.legend=="supply" and arg not in game.c.front:chart.page="link"
		"gate_closeup":chart.inspect_entrance()
		"region_dismiss":
			if chart.selected!="":
				if chart.aim>4.5:chart.whole()
				chart.selected=""
			else:town_view()
		"map_zoom":
			chart.zoom_at(chart.visible_screen()*.5,1.25 if arg=="in" else .8)
		"map_all":chart.selected="";chart.whole()
		"map_center":
			if game.parties().size():chart.choose(game.parties()[0].id)
			elif game.c.front.size():chart.choose(game.c.front.keys()[0])
			else:chart.home()
		"sheet_at":chart.page=arg
		"map_filter":
			chart.legend=arg
			if arg!="terrain":chart.selected="";chart.whole()
			elif not chart.selected:
				if s.explored.size()>=4:chart.whole()
				else:chart.home()
		"quota":chart.quota=arg
		"path_mode":chart.selected_track=arg
		"fieldkit":chart.selected_kit=arg=="1"
		"headcount":
			var key=chart.selected
			if not key in R.A.SITES:return true
			var current=game.remote_quote(key,"link" if chart.page in ["link","upgrade"] else "visit" if key in s.explored else "find",chart.selected_kit,chart.selected_track,chart.selected_workers)
			if current.has("count"):chart.selected_workers=clampi(current.count+int(arg),current.base,current.base+2)
		"launch":
			var main=extra if extra!="" else "find"
			var stage=game.request_trip(arg,main,chart.selected_kit,chart.selected_track,chart.selected_workers)
			if stage!="":show_note(stage,true)
			else:
				host.sound.track("explore",true,5.)
				host.sound.effect("whistle")
				if not chart.active:open_region(arg)
				chart.frame_journey(arg)
				chart.clamp_focus()
				read_changes()
				if not speed:show_note("队伍已经领好补给。按 "+key("toggle")+" 让他们动身。")
				save_progress("auto")
		"post_at":
			if arg not in game.c.routes:return true
			var off=game.c.routes[arg].operating
			ask("让驻点歇工？" if off else "派两人常驻"+R.A.name_of(arg)+"？","驻点不再发出新车，在途的货会送到。" if off else "两人会退出日夜班。驻点每七天装一次货，回程另需 "+R.span(game.leg_time(arg,false,true))+"。库存达到备货目标的两倍，或现货和在途货物将占满仓库时，驻点就暂停装车。","确认","convoy:"+arg)
		"fund":
			if arg=="mobilise":return region_command("floor:mobilise:1")
			screen_quote(raw)
		"war","pact":screen_quote(raw)
		"desk":open_desk(arg,extra)
		"leave_desk":back()
		"winter_page":
			open_desk("records","winters")
			index_page=int(int(arg)/7)
			record_step=int(arg)%7
		"folio_ending":open_desk("records",arg)
		"long":
			if s.complete:
				game.c.long_mode=not game.c.long_mode
				show_note("按天计时。原速一天 24 秒。在倍速上滚动滚轮可调到 48 倍。来电时会暂停。" if game.c.long_mode else "按小时计时。原速一天约 8 分钟。")
		"folio":
			pinned_watch=-1;pinned_receipt=""
			archive_panel=arg
			record_filter="all"
			index_page=0;record_step=0
		"record_filter":
			pinned_watch=-1;pinned_receipt=""
			record_filter=arg
			index_page=0;record_step=0
		"watch_at":
			open_desk("records","supply")
			pinned_watch=int(arg)
			var offset=maxi(0,game.c.shift-1-int(arg))
			index_page=int(offset/6)
			record_step=offset%6
		"book_scroll":
			pinned_watch=-1;pinned_receipt=""
			index_page=maxi(0,index_page+int(arg))
			record_step=0
		"bind_at":
			record_step=int(arg)
			pinned_watch=int(extra) if archive_panel=="supply" and not extra.is_empty() else -1
			pinned_receipt=extra if archive_panel!="supply" else ""
		"page_plan":
			cabinet_page=1 if arg in R.INDUSTRY and arg!="dorm" else 2 if arg in R.REGION else 0
			sheet_to("build")
		"chapter":cabinet_page=clampi(int(arg),0,2)
		"target":
			policy_key=arg
			if not s.ended:game.c.act=arg
			index_page=0
		"study_pick":
			follow_research=not game.c.queue.is_empty() and arg==game.c.queue.front()
			chosen_tech=arg
			tech_class="ABCDEF".find(arg.left(1))
		"study":
			var prior=arg in game.c.queue and arg not in game.c.plans
			var removed=arg in game.c.plans
			var issue=game.study_plan(arg)
			var note="已排入研究。用到的前置课题会先做，已有进度保留。"
			if prior:note="已单独保留这个课题。即使撤掉后面的目标，这一项也会继续做。"
			if removed:note="其他课题还要用到这项技术，仍会按前置顺序完成。" if arg in game.c.queue else "已撤下这个目标。已有的研究和试制进度会保留。"
			report_issue(issue,note)
		"queue":report_issue(game.prioritize(arg),"先研究"+R.D.TECH[arg][0]+"及其前置课题。")
		"expert":topic_line=arg
		"train":report_issue(game.train(arg),"已在科研站登记带教，师生到齐就开课。")
		"budget":chosen_budget=arg
		"law":law_view=arg
		"floor":
			argument_id=arg
			if arg in R.D.LAWS:law_view=arg
			argument_way=int(extra)
			delegate=0
			var proposal=game.roll_call(argument_id,argument_way)
			for i in proposal.rows.size():
				if not proposal.rows[i][2]:delegate=i;break
			pause_clock()
			open_desk("debate")
			speak_at_floor()
		"seat":
			delegate=clampi(int(arg),0,8)
			speak_at_floor()
		"argue":
			var line=game.talking_point(argument_id,argument_way,delegate,arg)
			if line.why:show_note(line.why,true);return true
			ask("回应"+R.D.SPEAKERS[delegate]+"的质询？",line.detail+" 本季还能发言 %d 次，这次回应占用 1 次。"%game.rounds_left(),"当场回应","argument:"+argument_id+":"+str(argument_way)+":"+str(delegate)+":"+arg)
		"vote":
			var quote=game.roll_call(arg,int(extra))
			if quote.why:show_note(quote.why,true)
			else:
				var words="废止当前条款。已发的凭证按原期限生效。"
				if arg=="mobilise":
					words="通过后拨出"+R.bill(game.MOBILISATION[2])+"，占一趟专列。军工厂开始备料。派人出镇还需另行下令。"
				elif int(extra)>0:words=game.Q.BILLS[arg][int(extra)-1]
				var terms=game.argument_rows(arg,int(extra))
				var due=terms.values().filter(func(row):return row.kind=="promise").size()
				if quote.fee:words+=" 通过后另拨 "+R.bill(quote.fee)+"。"
				if quote.food.detail:words+=" "+quote.food.detail
				if due:words+=" 有 %d 项承诺要在 14 天内兑现。"%due
				ask("表决「"+game.law_name(arg,int(extra))+"」？",words+"  预计 %d 票赞成，5 票通过。本季只能表决一次。"%quote.votes,"表决",raw)
		"appoint":
			var occupied=not game.lab_contract(arg,extra=="day").is_empty()
			if occupied:
				ask("要调走这位研究员吗？","这位工程师将回到普通工班。"+("白班" if extra=="day" else "夜班")+"会空出一个研究岗位。已经完成的研究保留。","确认调回","release_lab:"+arg+":"+extra)
			else:report_issue(game.appoint(arg,extra=="day"),"已聘任一位工程师，到岗后开始研究。")
		"attendees":course_page=maxi(0,course_page+int(arg))
		"course":
			var reason=game.course_issue(arg)
			if reason:show_note(reason,true);return true
			var course=game.COURSES[arg]
			var who="一名工人要暂时离岗。" if arg=="leave" else "一名年满 16 岁的学生将到科研站报到。"
			ask("安排"+course[0]+"？",who+"本次从北站拨出 "+R.bill(course[3])+"。完成相当于 %d 天的课程后成为%s。只有研究员值班时才开课。"%[course[2],R.ROLES[course[1]]],"拨款入学",raw)
		"warm":
			var issue=game.issue_warmth(arg,int(extra))
			if issue:show_note(issue,true)
			else:host.sound.effect("tap")
		"auto_heat":
			game.reset_warmth()
			show_note("已经取消手动配额，全镇按当前供热顺序发券。")
		"grid_first":
			var original=game.c.lines_on if game.c.lines_on.size() else ["pump","geo","mill","glass","lab"]
			original.erase(arg)
			original.push_front(arg)
			game.c.lines_on=original
			game.heat_supply()
			show_note("供电先接通"+R.SPECS[arg][0]+"。")
		"arrived":
			respond(0)
			if s.messages.is_empty() and (chart.active or desk!=""):town_view(false)
		"found_at":
			respond(1 if arg!="" else 0)
			if s.messages.is_empty():
				open_region(arg)
				if arg not in s.explored:chart.legend="terrain"
		"roadmap":
			respond(int(arg))
			if s.messages.is_empty():open_desk("routes",game.c.act)
		"settled":
			if s.ended:
				final_look=true
				if s.messages.size() and s.messages.front()=="final":s.messages.pop_front()
				menu=""
				close_field()
				if arg=="results":open_desk("results")
				else:world.overview()
		"return_title":host.open_title()
		_:return false
	if live:
		read_changes()
		hud.hover=""
		hud.hit_boxes.clear()
		hud.queue_redraw()
	return true

func ask(title:String,body:String,verb:String,cmd:String,extra:=""):
	dialog={"title":title,"body":body,"yes":verb,"cmd":cmd,"extra":extra}
	cancel_pointer()
	hud.hit_boxes.clear()
	hud.queue_redraw()

func respond(index:int):
	if s.messages.is_empty() or s.ended:return
	var tag=s.messages[0]
	var active_map=chart.active
	var current_desk=desk
	game.reply(index)
	pause_clock()
	if active_map:
		if tag.begins_with("signal:") or tag.begins_with("conflict:") or tag.begins_with("control:") or tag.begins_with("civic:"):chart.choose(tag.get_slice(":",1))
	elif current_desk=="":
		# The letter has its own input layer. Don't discard a chosen plot,
		# a drawn line, a selected building or the account underneath it.
		if sheet=="site" and not has_place(focus):close_field()
		elif tool in ["placing","roads","pipes"] and end_cell!=R.NONE:recompute(true)
		hud.hover=""
		hud.delay_tip=0.
	read_changes()
	hud.hit_boxes.clear()
	if tag in ["arrival_done","dawn"] and s.complete:
		host.sound.cue("light")
		show_note("机修厂已复工，大家也都有了暖和的住处。",false,4.5)
	if not s.ended and tag in game.c.telegrams:
		var subject=tag.get_slice(":",0)
		var place=tag.get_slice(":",1)
		match subject:
			"seal":open_desk("power")
			"peak":open_desk("power")
			"thaw":open_desk("routes",game.c.act)
			"review":open_desk("records","review")
			"control":
				if index==0:region_command("region:"+place+":command")
				else:
					var office=game.live_id("office")
					town_view(false)
					dispatch("select:"+office if office else "page_plan:office")
			"files":
				if index==0:region_command("region:"+place+":command")
			"signed_over":
				if index==0:region_command("region:"+place+(":relations" if place in R.A.CITIES else ":government"))
			"civic":
				if game.public_delivery(place):show_note(R.A.name_of(place)+"的"+game.public_delivery(place),false,5.)
			"vote":
				if game.c.votes.size() and game.c.votes.back()[1]=="mobilise":open_desk("plans","mobilise")
				else:open_desk("vote")
		save_progress("auto")

