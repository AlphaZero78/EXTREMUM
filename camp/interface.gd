extends "res://camp/office.gd"
const Records=preload("res://camp/records.gd")
var delay_tip=.0
var last_page=0
var retained={}
var last_view=[]
var fresh=.0
var ui_paints=0
var saved_paints=0

func update(dt:float):
	time+=dt
	var found=hit_at(mouse)
	var over="" if found.is_empty() or found[3] else found[1]
	if hover!=over:
		delay_tip=.0
		hover=over
	delay_tip+=dt
	fresh+=dt
	# Visible animation always paints at the actual frame rate. Stationary
	# controls keep their canvas commands. The world continues on its own.
	var eye=view.t.cam
	var changes=[s.time,g.revision,eye.global_transform,eye.fov,size,a.speed,a.lens,a.sheet,a.tool,a.hidden,s.tour,s.messages.size(),a.cue,a.toast_time>0,held,hover,delay_tip>.435,a.menu,a.dialog.size(),a.pointed]
	var moving=a.chart.active or a.desk!="" or kinetics.animating or feedback.size()>0 or a.drag!="" or a.tool=="pipes" or s.tour<R.TOUR.size() or a.cue!="" or not s.survey.is_empty() or a.focus!="" and a.speed>0.
	if changes!=last_view or moving or fresh>.174:
		last_view=changes
		fresh=.0
		queue_redraw()

func strip(slot:String,signature:Array,z:int,style:String,render:Callable):
	# Only settled layers can be reused. Cache their final hit rectangles
	# as well as the ink so the cursor and visible control always agree.
	var sheet=kinetics.on.get(slot)
	var memo=retained.get(slot)
	var still=a.host.prefs.still
	var key=[signature,hover,held,still,kinetics.strikes.hash(),kinetics.hot.hash(),size,a.host.shortcuts.hash()]
	if sheet!=null and memo!=null and sheet==memo[0] and memo[1]==key and sheet.resting:
		kinetics.used[slot]=true
		brush=sheet
		for box in memo[2]:
			hit_boxes.append(box)
			if box[0].has_point(mouse):
				tips=box[2]
				tooltip_pin=box[0].position
		borders.append_array(memo[3])
		saved_paints+=1
		return
	var prev=kinetics.animating
	kinetics.animating=false
	var targets=hit_boxes.size()
	var edges=borders.size()
	leaf(slot,slot,z,style)
	render.call()
	if brush.resting and not kinetics.animating and kinetics.strikes.is_empty():
		retained[slot]=[brush,key,hit_boxes.slice(targets),borders.slice(edges)]
	else:retained.erase(slot)
	kinetics.animating=kinetics.animating or prev

func pause_box():
	exclusive()
	fill(0,0,w,h,Color("05070dac"))
	leaf("pause","pause",33,"menu",size*.5)
	var items=[["回到镇上","menu_back"],["保存进度","manual"],["读取存档","load_menu"],["设置","settings"],["存档，回到主菜单","save_title"],["退出游戏","quit"]]
	if s.ended:items=[["回到镇上","menu_back"],["读取存档","load_menu"],["设置","settings"],["回到主菜单","save_title"],["退出游戏","quit"]]
	var r=Rect2((w-414.)*.5,(h-551.)*.5,414.,551.)
	brass_panel(r,true)
	var x=r.position.x+40.
	var y=r.position.y
	var width=r.size.x-80.
	mid(x,y+75.,width,"极  点",38,IVORY,serif_bold)
	mid(x,y+115.,width,(a.book.branch_label if a.book.branch!="" else "回风镇")+"    /    "+R.date(s.time),17,HONEY)
	linework(x,y+138.,width)
	for i in items.size():
		var row=items[i]
		button(x,y+164.+i*59.,width,47.,row[0],row[1],1 if i==0 else 2,"","",false,18)

func confirmation():
	exclusive()
	fill(0.,0.,w,h,Color("080d16a9"))
	leaf("question",a.dialog.cmd,39,"prompt",size*.5)
	var dialog=a.dialog
	var wide=dialog.cmd.begins_with("pact:depart:") or dialog.cmd.begins_with("war:") or dialog.cmd.begins_with("vote:mobilise:")
	var prompt_width=730. if wide else 610.
	var count=lines_for(dialog.body,prompt_width-76.,18).size()
	var depth=295.+maxi(0,count-4)*27.
	var r=Rect2((w-prompt_width)*.5,(h-depth)*.5,prompt_width,depth)
	brass_panel(r,true)
	var x=r.position.x+35.
	var y=r.position.y
	var width=r.size.x-70.
	text(x,y+64.,dialog.title,25,IVORY,width,0,serif_bold)
	prose(x,y+109.,width,dialog.body,18,PAPER,27,maxi(4,count))
	button(x,r.end.y-82.,width*.47,47.,"返回","decline",4,"back")
	button(x+width*.51,r.end.y-82.,width*.49,47.,dialog.yes,"accept",1)
	if dialog.get("extra","")!="":
		button(x+width*.25,r.end.y-33.,width*.5,28.,dialog.extra,"without_saving",4,"","",false,14)

func pause_layers():
	if a.menu!="":
		leaf("dark","dark",32,"veil",size*.5)
		if a.menu=="pause":pause_box()
		elif a.menu=="load":Records.draw(self,a.book)
	if a.dialog.size():
		leaf("dialog","dim",38,"veil",size*.5)
		confirmation()

func _draw():
	if not is_instance_valid(a) or g==null:return
	w=size.x
	h=size.y
	ui_paints+=1
	hit_boxes.clear()
	borders.clear()
	panels.clear()
	caption_zones.clear()
	pins.clear()
	tips=""
	blocked=false
	begin_ink(a.host.prefs.still)
	var middle=size*.5
	if a.hidden and not a.locked():
		if a.chart.active:
			leaf("relief","atlas",1,"flat",size*.5)
			brush.draw_texture_rect(a.chart.vp.get_texture(),Rect2(0.,0.,w,h),false)
			brush.draw_texture_rect(vignet,Rect2(0.,0.,w,h),false,Color(1.,1.,1.,.71))
		end_ink()
		return
	brush.draw_texture_rect(vignet,Rect2(0,0,w,h),false,Color(1.,1.,1.,.32))
	if s.tour<R.TOUR.size():
		leaf("tour",str(s.tour),12,"preface",middle)
		tour()
	elif s.messages.size():
		if a.chart.active:
			leaf("relief","atlas",1,"flat",size*.5)
			brush.draw_texture_rect(a.chart.vp.get_texture(),Rect2(0.,0.,w,h),false)
			brush.draw_texture_rect(vignet,Rect2(0.,0.,w,h),false)
			leaf("chart","chart",3,"lens")
			atlas_roads()
			atlas_movement()
			hit_boxes.clear()
		leaf("dimmer","letter",26,"veil",middle)
		letter()
		if a.cue!="" and a.captions()!=0:
			leaf("speech",a.cue,29,"caption")
			spoken_message()
	elif a.desk!="":
		operations()
		strip("top",[s.time,g.revision,a.speed,s.population,s.sick,s.store.hash(),g.on_duty,g.at_rest,g.temperature,g.incoming.hash(),g.c.long_mode],12,"top",top_strip)
	elif a.chart.active:
		regional_map()
		strip("top",[s.time,g.revision,a.speed,s.population,s.sick,s.store.hash(),g.on_duty,g.at_rest,g.temperature,g.incoming.hash(),g.c.long_mode],8,"top",top_strip)
		place_card()
	else:
		map_view()
		strip("top",[s.time,g.revision,a.speed,s.population,s.sick,s.store.hash(),g.on_duty,g.at_rest,g.temperature,g.incoming.hash(),g.c.long_mode],8,"top",top_strip)
		strip("dock",[a.lens,a.sheet,a.tool],9,"dock",bottom_dock)
		shift_status()
		if a.sheet=="" and a.tool=="":
			leaf("tempos","urban_tempo",11,"slip")
			small_links()
		if a.sheet!="":
			var token=a.sheet+"/"+a.focus
			if a.sheet=="goods":token+="/"+item_view+"/"+str(day_view)
			elif a.sheet=="build":token+=str(a.cabinet_page)
			elif a.sheet=="site":token+="/"+("work" if a.focus in s.projects else "ready")
			token+="/"+str(page_row)
			leaf("drawer",token,15,"drawer",middle,page_row<last_page)
			last_page=page_row
			match a.sheet:
				"site":site_info(a.focus)
				"build":builder()
				"staff":staff()
				"goods":goods()
				"population":inhabitants()
				"weather":outlook()
				"journal":journal()
				"goals":goals()
				"guide":guide()
		if s.coach and a.tool=="" and not s.ended and a.sheet not in ["goals","guide"]:
			reminders()
		if a.tool!="":
			leaf("tool",a.tool+"/"+a.kind,15,"tool")
			active_tool()
		if a.cue!="" and a.captions()!=0:
			leaf("speech",a.cue+"/"+("side" if a.tool!="" else "move" if a.sheet!="" else "bottom"),17,"caption")
			spoken()
	if a.chart.active and s.messages.is_empty() and a.cue!="" and a.captions()!=0:
		leaf("speech",a.cue+"map",23,"caption")
		spoken()
	pause_layers()
	if not a.quiet_notes() and a.toast_time>0 and a.toast_text!="":
		leaf("news",a.toast_text,41,"slip")
		toast()
	if delay_tip>.435 and a.drag=="" and tips!="" and hover!="tour:"+str(s.tour) and not a.in_tour() and s.messages.is_empty():
		leaf("tooltip",tips,45,"tooltip")
		footer_tip()
	end_ink()

func spoken_message():
	if a.cue=="" or a.captions()==0:return
	var sentence=a.transcript(a.cue)
	var width=784.
	var x=(w-width)*.5
	var y=h-112.
	var r=Rect2(x,y,width,94.)
	metal(r,Color("11161eef"),BRASS,6.)
	speaker_plate(Rect2(x+11.,y+8.,66.,77.))
	text(x+94.,y+26.,a.speaker_name(),15,HONEY,490.,0,sans_bold)
	prose(x+94.,y+53.,width-133.,sentence,17,IVORY,23,2)
	icon("close",r.end.x-21.,y+21.,15.,ASH)
	hit(Rect2(r.end.x-40.,y,40.,40.),"silence","收起这句话")
