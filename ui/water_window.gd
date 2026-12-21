extends "res://ui/reckoning.gd"
## The visitor can borrow the clerk's pencil. The ordinary summit interface
## remains the only place that spends stores or issues orders.
func water_nav(r) -> void:
	var desk=r.visit
	var going_back=desk.source_tab>=0
	var to_letter=not r.preview and not s.events.is_empty()
	button(w-193,25,157,43,"返回标题" if r.preview else ("回到信件" if to_letter else "回到会议" if going_back else "回到城镇"),"streetcam:exit",0,"back","",false,17)
	button(w-343,25,141,43,"停止巡游" if r.auto else "自动巡游","streetcam:auto",2,"pause" if r.auto else "play","空格",false,16)
	button(w-496,25,144,43,"隐藏界面","streetcam:blank",4,"eye","Tab",false,16)
	button(w-664,25,159,43,"近看柜台  F" if r.architecture and not r.detail else "看全厅  F","streetcam:alternative",4,"mark","",false,16)
	button(w-843,25,170,43,"回到柜台  C" if r.detail else "试算水票  C","streetcam:detail",2 if r.detail else 1,"water","",false,17)
	button(w-1018,25,166,43,"先不问了" if desk.asked>=0 else "问问值班员","streetcam:silence" if desk.asked>=0 else "streetcam:ask",1 if desk.asked<0 and not r.detail else 2,"letter","",false,17)
	if desk.asked>=0:desk_conversation(desk)
	elif r.detail:water_model(desk)
	elif not r.auto:
		var room=world.rooms.below
		var sx=48.
		for i in room.STUDIES.size():
			var ww=118. if i==0 else 101.
			button(sx,h-271.,ww-6.,42.,room.STUDIES[i][0],"streetcam:study_"+str(i),1 if i==room.study and not r.architecture else 4,"","",false,16)
			sx+=ww
		var x=w-429.
		var y=h-277.
		metal(Rect2(x,y,380.,53.),Color("141519ee"),BRASS,5.)
		icon("water",x+28,y+26,24,ICE)
		text(x+53,y+34,"今日供水",16,PAPER)
		right(x+358,y+35,209,"%d / %d 份"%[desk.real.used,desk.real.daily],20,IVORY,sans_bold)
		if desk.can_file:button(x+175,y-58.,205,47,"回会议室看水账","streetcam:filewater",2,"book","",false,16)
		elif desk.pretend:button(x+113,y-58.,267,47,"试玩「最后一只瓷杯」","streetcam:take_desk",2,"clock","选段进度与正式战役分开",false,16)

func desk_conversation(desk) -> void:
	var ww=476.
	var hh=497.
	var x=w-ww-51.
	var y=(h-hh)*.5-46.
	var r=Rect2(x,y,ww,hh)
	emboss(r,false,false,11.)
	metal(r.grow(-6.),Color("101115f7"),Color("838082"),8.)
	etching("letter",Vector2(x+46,y+46),22,true)
	text(x+87,y+53,"接待厅值班员",24,IVORY,-1,0,serif_bold)
	button(x+ww-62,y+23,37,37,"","streetcam:silence",4,"close","收起问话")
	pipe_bar(x+13,y+83,ww-26,4.8)
	var selected=desk.asked
	var speaker=desk.details[selected]
	if host.speech.deck=="close" and host.prefs.captions!=0:
		text(x+31,y+123,desk.SUBJECTS[selected],21,GOLD,ww-62,0,serif_bold)
		line(x+31,y+146,x+ww-31,y+146,SEAM)
		var note=desk.line()
		if desk.family_name!="" and selected==2:note=desk.family_name+"    /    "+note
		prose(x+31,y+177,ww-62,note,17,PAPER,25,3,SERIF)
	else:
		prose(x+31,y+124,ww-62,"“"+speaker+"”",20,IVORY,31,5,SERIF)
	var py=y+270.
	for i in 3:
		var cmd="streetcam:question"+str(i)
		var rr=Rect2(x+23.,py+i*51.,ww-46.,45.)
		slab(rr,iron_face,5.,Color(1.43,1.19,.96) if i==selected else Color(1.06,1.09,1.16) if hover==cmd else Color(.82,.83,.86))
		fill(rr.position.x+3,rr.position.y+3,3.,rr.size.y-6.,GOLD if i==selected else SEAM)
		text(x+44,rr.position.y+29,str(i+1),19,GOLD,-1,0,numbers)
		text(x+81,rr.position.y+29,desk.SUBJECTS[i],18,IVORY if i==selected else ASH)
		icon("go",rr.end.x-24,rr.position.y+22,17,GOLD)
		hit(rr,cmd)
	if selected==2 and desk.family_id>=0 and desk.can_file:
		button(x+23,y+431.,ww-46,46,"查看"+desk.family_name+"的档案","streetcam:household",1,"book")
	else:
		button(x+23,y+431.,ww-46,46,"去水表前算一算","streetcam:detail",1,"water")

func water_model(desk) -> void:
	var ww=505.
	var hh=574.
	var x=w-ww-46.
	var y=(h-hh)*.5-50.
	var inset=x+26.
	var span=ww-52.
	var sheet=desk.reading
	var changes=desk.is_working()
	var r=Rect2(x,y,ww,hh)
	emboss(r,false,false,11.)
	metal(r.grow(-6.),Color("101115f9"),Color("806e52"),7.)
	draw_texture_rect(rolled,r.grow(-9.),true,Color(1.,1.,1.,.038))
	etching("water",Vector2(x+49,y+44),24,true)
	text(x+90,y+51,"取水试算单",25,IVORY,-1,0,serif_bold)
	var badge="试算中" if changes else "示例账" if desk.pretend else "实账"
	pilot_light(Vector2(x+ww-125.,y+42),4.,SUN if changes else FROST)
	right(r.end.x-43,y+49,82,badge,17,GOLD if changes else FROST)
	pipe_bar(x+12,y+79.,ww-24,4.9)
	for j in 3:
		var step=(span+7.)/3.
		var label=["照旧",str(120-desk.released)+" 人让水","扩建水厂"][j]
		var cmd="streetcam:pencil_"+["keep","share","build"][j]
		button(inset+j*step,y+99.,step-7.,43,label,cmd,1 if j==desk.mode else 4,"","按 "+str(j+1)+" 试算"+desk.LABELS[j],false,17)
	var n=sheet.now
	text(inset,y+180.,"原有 %d 人，试算接收"%desk.real.now,17,PAPER)
	button(inset+177,y+152,45,40,"−","streetcam:pencil_minus",4,"","少试一人",desk.extra<=0,19)
	mid(inset+224,y+180,74,str(desk.extra)+" 人",19,IVORY,sans_bold)
	button(inset+299,y+152,45,40,"+","streetcam:pencil_one",4,"","多试一人",desk.extra>=100,19)
	button(inset+352,y+152,101,40,"再加 24 人","streetcam:pencil_train",2,"","再添一趟专列的人数",desk.extra>76,16)
	var slip=Rect2(inset,y+211.,span,143.)
	metal(slip,Color("e7dabe"),Color("b79d72"),4.)
	draw_texture_rect(grain,slip.grow(-2.),true,Color(.39,.301,.181,.105))
	var ink=Color("322d29")
	var red=Color("8a3925")
	var warn=sheet.gap>0
	var qty=n*5
	for j in 5:
		var corner=Vector2(inset+19.+j*24.,y+231.)
		var cut=j==4 and sheet.volunteers>0
		draw_circle(corner+Vector2(7.,7.),8.,Color("965138") if cut else Color("415775"),true,-1,true)
		if cut:line(corner.x-2,corner.y+15.,corner.x+15.,corner.y-1.,INK_COLOR,1.85)
		else:icon("water",corner.x+7.,corner.y+7.,11.,IVORY,1.)
	right(inset+span-17,y+244,287,"每人每天五份　 · 　共 %d 人"%n,16,ink,sans_bold)
	line(inset+14,y+255,inset+span-14,y+255,Color("ae9c78"))
	text(inset+17,y+282,"应领 %d 份，合计让出 %d 份"%( [qty,sheet.volunteers] ),17,ink,-1,0,SERIF)
	text(inset+17,y+326,"取用 / 日供",18,ink,-1,0,serif_bold)
	right(inset+span-18,y+329,302,"%d  /  %d"%( [sheet.used,sheet.daily] ),31,red if sheet.used>sheet.daily else ink,numbers)
	prose(inset,y+384.,span,desk.margin_line(),18,DANGER if warn else IVORY,27,2,SERIF)
	button(inset,y+433.,span*.51-6.,42,"按上限试填","streetcam:pencil_fill",2,"people","",false,16)
	button(inset+span*.51+4.,y+433.,span*.49-4.,42,"还原水账","streetcam:pencil_original",4,"cycle","",not changes,16)
	if desk.pretend:
		button(inset,y+490.,span,46,"接手这一班　·　最后一只瓷杯","streetcam:take_desk",1,"clock","从水厂扩建之前开始，不会覆盖正式战役。",false,17)
	elif desk.can_file:
		button(inset,y+490.,span*.51-6.,46,"回会议室提案","streetcam:filewater",1,"law","",false,17)
		button(inset+span*.51+4.,y+490.,span*.49-4.,46,"核对专列批文","streetcam:gotrain",2,"rail","",false,17)
	else:button(inset,y+490.,span,46,"回到接待窗口","streetcam:detail",2,"back")
	var note="只供试算，进入选段后另行签字。" if desk.pretend else "实际余 %d 席　已批未走 %d 人　待批 %d 人"%[desk.real.free,desk.approved,desk.pending]
	mid(inset,y+557.,span,note,15,MUTE)
