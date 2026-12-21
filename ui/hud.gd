extends "res://ui/street_panel.gd"

func register_page() -> void:
	if tab==5 and not lesson:
		var b=folio("镇上的人","镇志    /    回风镇旧事","book",1266.,774.)
		personal_record(b,b.position.y+33.)
	else:population.overview(self)

func history_screen() -> void:
	var b=folio("回风镇志","市政档案   /   按收到时间倒序","book",1200.,778.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	tabs(x,y,ww,["重要决定","往来电报","运输日历","季末账本","收支记录"] if not lesson else ["三天的记录","暖房与电报"])
	y+=68
	if not lesson and tab==4:
		show_balance_book(b,y)
		return
	var items=[]
	if lesson and tab==0:
		for l in s.history:
			items.append(["%d 日%s"%[ceili(l[0]/2.),"白天" if l[0]%2 else "夜里"],game.ORDERS[l[1]],"电路 "+str(l[2])+"    /    煤 %d 份  水 %d 份  零件 %d 个    /    供热 %d 份  缺热 %d 份  缺水 %d 份"%[l[3].coal,l[3].water,l[3].parts,l[4],l[5],l[6]],""])
	elif tab==0 or lesson:
		for n in s.decisions: items.append([D.date(n[0]),n[1],n[2],n[3]])
	elif tab==1:
		for n in s.ledger: items.append([D.date(n[0]),P.title(n[2]),n[1],"",n[2]])
	elif tab==2:
		for k in s.voyages:
			items.append([D.date(k.at),D.TOWNS[k.id][0],"预计完工与到站。需维持站灯或两组运输工班。",""])
		for k in s.travel:
			items.append([D.date(k.at),"安置专列","在途 %d 人。等待接收回执。"%k.people,""])
		for id in s.exploring:
			var party=s.exploring[id]
			var back=party.phase=="return"
			items.append([D.date(party.back if back else party.at),D.FINDS[id][0],"返程" if back else "预计现场抵达",""])
		for k in s.services.allied_history:
			items.append([D.date(k[4]),D.TOWNS[k[0]][0],"第 %d 批，共 %d 人。从 %s 出发，接收回执已核准。"%[k[1],k[2],D.date(k[3])],"departure"])
		for p in s.promises:items.append([D.date(p[0]),"承诺到期",p[1],""])
	else:
		for q in s.quarter:
			items.append([D.date(q[0]-1),"在镇 %d 人，地下 %d 人"%[q[2],q[6]],"煤 %d 份　净水 %d 份　口粮 %d 份　公信 %d　累计伤亡 %d 人　已完成科研 %d 项"%[q[1].coal,q[1].water,q[1].food,q[3],q[4],q[5]],""])
	if items.is_empty(): text(x,y+55,"这一页还没有记录。",19,ASH)
	var first=pager(x+329,b.end.y-53,ww-658,items.size(),6)
	for j in mini(6,items.size()-first):
		var item=items[-1-j-first]
		var yy=y+j*83
		fill(x,yy,ww,76,INSET)
		var xx=x+20.
		if item[3]!="":
			art(Rect2(x,yy,129.,76),item[3])
			xx+=131
		text(xx,yy+29,item[0],16,GOLD)
		text(xx+219,yy+29,item[1],18,IVORY,ww-686,0,sans_bold)
		text(xx,yy+59,clip_str(item[2],ww-(xx-x)-45,16),16,ASH)
		if tab==0 and not lesson or (lesson and tab==1):
			var record_ix=items.size()-first-j-1
			var posts=[] if lesson else s.get("transcripts",{}).get(str(record_ix),{}).get("post",[])
			if not posts.is_empty():
				button(b.end.x-291,yy+4,141,32,"后来  "+str(posts.size())+" 封","post:"+str(record_ix),2,"letter","听听那天以后寄回来的消息。",false,15)
			button(b.end.x-141,yy+4,126,32,"查原件","document:"+str(record_ix),4,"letter","查看当年的信件和选择",false,15)
		if item.size()>4 and item[4] in P.PLACES:
			button(b.end.x-131,yy+6,115,32,"定位","inspect:"+item[4],4,"mark","",false,15)

func target_screen() -> void:
	missions.display(self)

func _draw():
	if host==null or not world: return
	w=size.x
	h=size.y
	hit_boxes.clear()
	borders.clear()
	tips=""
	blocked=false
	wheel_region=""
	if host.prologue.playing:
		blocked=true
		host.prologue.draw(self)
		return
	if host.street.active:
		street_overlay()
		return
	if not hud_visible and state=="play" and not s.ended and s.events.is_empty(): return
	brush.draw_texture_rect(vignet,Rect2(0,0,w,h),false)
	if host.film.playing():
		film_frame()
		return
	if host.looking_back:
		frozen_review()
		return
	if state=="play" and game!=null and not s.ended and not s.events.is_empty() and page=="":
		journal_event()
		words_on_air()
		if status_error:toast()
		footer_tip()
		return
	var entrance=state in ["settlement","title"] and not host.classic
	if entrance:
		begin_ink(reduce)
	elif kinetics.live:
		kinetics.wipe()
		brush=self
	if state=="title":
		if entrance:leaf("main","home",2,"front")
		draw_front()
	elif game!=null:
		if not host.routes.active:map_layer()
		if not lesson and not host.routes.active and place_kind=="" and not s.ended and layer not in host.lens.MODES:person_overlay()
		draw_header()
		if host.following<0 and page=="" and place_kind=="" and not host.routes.active and not host.tutor.active(host):
			draw_target()
			notice_card()
		if host.routes.active:host.routes.draw(self)
		elif place_kind=="":draw_dock()
		else:placement_ui()
		if s.ended and page=="": ending_page()
	if page!="":
		if entrance:
			var route=page if page=="settings" else page+"/"+str(tab)+"/"+str(subindex)
			leaf("screen",route,6,"veil",size*.5)
		match page:
			"valley_files":preload("res://camp/records.gd").draw(self,host.settlement_book,true)
			"valley_episodes":host.case_shelf.paint(self)
			"pause": pause_screen()
			"load","save": file_screen(page=="save")
			"guide": guide_page()
			"credits": credit_page()
			"voices":voice_room()
			"chapters":chapters_page()
			"settings": settings_page()
			"lesson": lesson_control()
			"inspect": inspect_facility()
			"crew":roster_page()
			"transfer":assign_people()
			"relief":rescue_desk()
			"shortages":families_in_need()
			"intro":host.tutor.front(self)
			"works","build": works_panel()
			"forecast": forecast()
			"mine":pool_panel()
			"supply": supply()
			"tech": research_screen()
			"school": school_page()
			"council": council_page()
			"forum":forum_page()
			"region": region_page()
			"white":white_river()
			"handoff":handoff_screen()
			"summit": summit()
			"control": control_page()
			"register": register_page()
			"history": history_screen()
			"document":posted_decision()
			"goals": target_screen()
	if state=="play" and hud_visible and not s.ended and status_left<=.01:response_from_town()
	if host.tutor.active(host):host.tutor.render(self)
	elif state=="play" and game!=null and not lesson:missions.highlight(self)
	if narrator>0.0:
		var glow=clampf(minf(narrator*1.9,(4.0-narrator)*2.4),0.,1.)
		var area=Rect2((w-775.)/2.,h-235,775,88)
		metal(area,fade(BLACK,glow*0.93),fade(BRASS,glow),6)
		mid(area.position.x,h-199,775,"山谷历    ·    第 "+str(estimate.calendar.year)+" 年",17,fade(GOLD,glow))
		mid(area.position.x,h-163,775,menu_hint,22,fade(IVORY,glow),serif_bold)
	words_on_air()
	if confirm_text!="":
		if entrance:leaf("question",confirm_text,12,"veil",size*.5)
		question()
	elif key_cursor and page=="settings":
		if entrance:leaf("cursor","cursor",11,"flat")
		for item in hit_boxes:
			if not item[3] and item[1]==hover and not (item[1]=="screen:picker" and host.display.picker):
				var target:Rect2=item[0].grow(2.5)
				if entrance:
					target=Rect2(kinetics.approach("kx",target.position.x,22.),kinetics.approach("ky",target.position.y,22.),kinetics.approach("kw",target.size.x,24.),kinetics.approach("kh",target.size.y,24.))
				brush.draw_polyline(round_box(target,4.),IVORY,1.99,true)
	if entrance:
		if status_left>0.:leaf("status",status_msg,14,"slip")
		toast()
		if tips!="":leaf("tooltip",tips,15,"tooltip")
		footer_tip()
		end_ink()
	else:
		toast()
		footer_tip()
