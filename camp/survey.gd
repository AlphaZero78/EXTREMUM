extends "res://camp/signals.gd"
## Draw the placement, work area and walking route directly on the valley.
func diagram(center:Vector2i,dims:Vector2i,fill_color:Color,edge:Color,level:=.218):
	var corners=PackedVector2Array()
	for v in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		var p=view.project(R.point(center)+Vector3(v.x*dims.x,level,v.y*dims.y))
		if p.x< -4000:return
		corners.append(p)
	brush.draw_colored_polygon(corners,fill_color)
	corners.append(corners[0])
	brush.draw_polyline(corners,edge,2.16,true)

func mark_path(path:Array,shade:Color,thick:float,dashed:=false):
	var last=Vector2(-9999,-9999)
	for c in path:
		var pt=position_mark(c,.56)
		if pt.x> -5000 and last.x> -5000:
			brush.draw_line(last,pt,Color("090b10ab"),thick+2.,true)
			if dashed:brush.draw_dashed_line(last,pt,shade,thick,5.,false,true)
			else:brush.draw_line(last,pt,shade,thick,true)
		last=pt

func box_for(id:String,width:float):
	var n=1
	var v=view.stage_mark(id)
	if id in s.buildings:
		n=7 if s.buildings[id].kind=="station" else 6 if s.buildings[id].kind in ["mill","ruin","heater"] else 4
	elif id in s.stockpiles:n=3
	elif id in s.projects:n=3
	var spot=view.project(v+Vector3(0,n*.96,0))
	var r=Rect2(spot.x-width*.5,spot.y-37.,width,32.)
	if r.position.x<7. or r.position.y<70. or r.end.x>w-7. or r.end.y>h-114.:return []
	if absf(spot.x-w*.5)<99. and r.position.y<94.:return []
	if a.sheet!="" and r.end.x>w-456.:return []
	if s.coach and a.tool=="" and r.position.x<366 and r.position.y<(144 if a.folded else 306):return []
	if a.lens in ["heat","temp","wind"] and r.end.x>w-448. and r.position.y<241.:return []
	if a.tool!="" and r.end.y>h-239. and absf(spot.x-w*.5)<511.:return []
	if a.cue!="" and r.end.y>h-225. and absf(spot.x-w*.5)<480.:return []
	for j in 4:
		if not caption_zones.any(func(item):return r.grow(5.).intersects(item)):return [r,spot]
		r.position.y-=39.
		if r.position.y<87.:return []
	return []

func placard(id:String,what:String,tag:String,color:Color,notes:String,ratio:=-1.,mark:=""):
	var cmd="select:"+id
	var hot=hover==cmd or a.pointed==id or a.focus==id
	var signal1=kinetics.approach("site:"+id,1. if hot else .0,26.)
	var press1=kinetics.pressure(cmd)
	var font_pt=15
	var text_w=sans_bold.get_string_size(what,-1,-1,font_pt).x
	var share=35 if tag!="" else 11
	var span=ceilf(text_w+share+13)
	var bounds=box_for(id,span)
	if bounds.is_empty():return
	var r:Rect2=bounds[0]
	if not kinetics.reduced:r.position.y+=roundf(2.*press1-3.3*signal1)
	var spot=bounds[1]
	var x=r.position.x
	var y=r.position.y
	var ink=color.lerp(HONEY,signal1)
	var active=mark=="mine" or a.focus==id
	caption_zones.append(r)
	pins[id]=r
	line(spot.x,r.end.y,spot.x,spot.y+6.,Color("17151bce"),3.8)
	line(spot.x,r.end.y,spot.x,spot.y+4.,ink,1.32)
	diamond(spot.x,spot.y+4.,3.46,ink)
	var glow=maxf(signal1,1. if active else .0)
	metal(r,Color("131822e9").lerp(Color("3a3028ee"),glow),ink.darkened(.36*(1.-glow)),4.)
	if tag!="":type_mark(tag,Vector2(x+17,y+16),13.35,ink)
	text(x+share,y+21.,what,font_pt,IVORY if hot else ink,span-share-6.,0,sans_bold)
	if ratio>=0:bar(x+4.,r.end.y-3.,span-8.,kinetics.approach("progress:"+id,ratio,15.),ink,2.8)
	if a.tool=="" and a.sheet not in ["trips","journal","goals","staff","guide","goods"]:hit(r,cmd,notes)

func show_piles():
	var list=[]
	for id in s.stockpiles:
		if s.stockpiles[id].amount>0:list.append(id)
	list.sort_custom(func(one,two):return view.stage_mark(one).distance_squared_to(view.t.target)<view.stage_mark(two).distance_squared_to(view.t.target))
	for id in list:
		var pile=s.stockpiles[id]
		var name=R.STOCKS[id][0]
		var group=pile.zone
		var item=pile.item
		var assigned=g.people_for(id)
		var active=a.pointed==id or hover=="select:"+id
		var showing=a.lens=="tag" or a.tool=="zone" or active or id==a.focus
		if a.lens in ["wind","temp","heat"] and not showing:continue
		if a.tool in ["placing","pipes","roads"] and not active:continue
		var lab=name if not assigned else name+"  "+str(assigned)+"人"
		if showing:lab=(name if a.tool=="zone" else R.NAMES[item])+"  "+str(pile.amount)
		var why=name+"还有 "+R.amount(item,pile.amount)+"。"+g.job_text(id)
		var color=Color(R.COLORS[item])
		if group!="" and not s.zones[group].enabled:color=GREY
		if group!="" and not assigned and showing:lab+="  待命" if not s.zones[group].enabled else ""
		if a.tool=="zone" or group!="" and (a.sheet=="staff" or a.focus==id or a.lens=="tag"):
			var k=kinetics.approach("candidate:"+id,1. if id in a.candidates else 0.,23.)
			var tint=(FROST if group!="" else color).lerp(HONEY,k)
			diagram(pile.pos,Vector2i(4,4),fade(tint,.131+.161*k),fade(tint,.87))
			if k>.05:mark_corners(pile.pos,Vector2i(4,4),fade(IVORY,k),.61*(1.-k),k,1.49,2.741)
		placard(id,lab,R.ICONS[item],color,why,float(pile.amount)/pile.start if showing else -1.,"mine" if id in a.candidates else "")

func site_marks():
	for id in s.projects:
		var j=s.projects[id]
		if j.kind in ["pipe","road"]:mark_path(j.path,HONEY if j.enabled else GREY,2.9,true)
		if a.tool!="":continue
		if j.kind in ["pipe","road"] and s.projects.size()>3 and id!=a.pointed and id!=a.focus and a.lens!="heat":continue
		var n=g.arrived(id)
		var label=g.title(id)+"  "+str(floori(100.*j.done/maxi(1,j.labor)))+"%" if j.enabled else "已停工"
		placard(id,label,"work",HONEY if n>0 else ASH if g.people_for(id)>0 or not j.enabled else APRICOT,g.job_text(id),float(j.done)/maxi(1,j.labor))
	for id in s.buildings:
		var b=s.buildings[id]
		if a.tool in ["pipes","placing"] or a.lens=="heat":
			if (b.kind in R.BOILERS or b.kind in g.CLIENTS) and a.kind!="pit":
				var pt=position_mark(b.door,.7)
				if pt.y>70 and pt.y<h-99.:
					var col=HONEY if b.door in g.safe_doors else ICE
					brush.draw_circle(pt,11.,Color("191c21d9"),true,-1.,true)
					brush.draw_circle(pt,9.4,col,false,2.3,true)
					brush.draw_circle(pt,4.2,col,true,-1.,true)
					if b.kind in R.BOILERS and a.lens!="heat":
						brush.draw_string_outline(sans_bold,pt+Vector2(21,6),"炉房",0,-1,16,4,BLACK)
						brush.draw_string(sans_bold,pt+Vector2(21,6),"炉房",0,-1,16,HONEY)
		if a.tool!="" and not (b.kind in ["station","ruin"] and a.tool=="zone"):continue
		var name=g.title(id)
		var badge=R.SPECS[b.kind][1]
		var color=IVORY
		if a.lens=="heat":
			if b.kind not in R.BOILERS and b.kind not in g.CLIENTS:continue
			if b.kind in g.CLIENTS:
				name=g.heat_title(id)+("   %d/%d 张"%[b.heat_sent,b.heat_need] if b.heat_need else "  "+g.heat_reason(b))
				color=DANGER if b.heat_sent<b.heat_need else HONEY
				if b.kind=="station":name="北站   发 %d  ·  用 %d/%d"%[b.available,b.heat_sent,b.heat_need]
			else:
				name+="  发 %d 张"%b.available
				color=HONEY if b.active else GREY
			placard(id,name,"heat",color,g.comfort(b))
			continue
		if b.kind=="ruin":
			if g.staged("repair")+g.staged("mill")>0 or a.lens!="":continue
			color=GOLD
		elif b.kind in ["house","dorm"]:
			color=HONEY if b.warm else ICE
			if not b.warm and b.heat_need>0:name="暖券 %d/%d"%[b.heat_sent,b.heat_need];badge="heat";color=DANGER
			elif a.lens not in ["heat","tag"] and id!=a.pointed and id!=a.focus:continue
			else:name="暖屋" if b.heat_need else "空房"
		elif b.kind in R.BOILERS:
			if b.kind=="station" and a.lens!="tag" and id!=a.pointed and id!=a.focus and b.active:continue
			if b.kind=="station":name="北站炉房"
			color=HONEY if b.active else DANGER
			if not b.active:
				if not b.enabled:name+="  已停用";color=GREY
				elif not g.arrived(id) and g.people_for(id):name+="  换班中";color=ASH
				elif not g.arrived(id):name+="  缺人"
				elif b.kind=="geo":name+="  缺电"
				elif b.kind=="exchanger":
					name+="  待降温" if g.c.heat_store else "  库存已空"
					if g.c.heat_store:color=ASH
				else:name+="  炉火熄了"
			elif a.lens=="heat":name+="  "+str(g.heater_capacity(b))+" 人"
		elif b.kind=="warehouse":
			if id!=a.pointed and id!=a.focus and a.lens!="tag":continue
			color=FROST
		elif b.kind=="lab":
			name+="  "+g.lab_status(id)
			color=FROST if g.arrived(id) else HONEY
		elif b.kind in ["mill","pump","ward","glass"]+R.INDUSTRY+R.REGION:
			if b.kind=="glass" and not b.warm and b.enabled:name="温室 · 暖券 %d/6"%b.heat_sent;color=DANGER
			if b.kind=="pump" and b.enabled and g.researched("C4") and "pump" in g.running_power:name+="  自动"
			elif not g.arrived(id) and g.people_for(id)>0:name+="  换班中"
			elif b.enabled and b.kind=="reuse" and not g.room_for("timber") and not g.room_for("iron"):name+="  满仓"
			elif not g.arrived(id) and b.enabled and not g.vacancy(b):name+="  待命"
			else:name+="  "+str(g.arrived(id))+" 人"
			if not b.active and color!=DANGER:color=GREY
		placard(id,name,badge,color,g.job_text(id),b.progress/300. if b.kind=="mill" else -1.)

func mineral_key():
	var r=Rect2(w-380.,91.,354.,256.)
	brass_panel(r,true)
	var x=r.position.x+21.
	var y=r.position.y
	text(x,y+40.,"西山煤层图",22,IVORY,209.,0,serif_bold)
	right(r.end.x-21.,y+37.,126.,"每人每小时",15,ASH)
	line(x,y+55.,r.end.x-21.,y+55.,SEAM)
	for i in 4:
		var mark=[20,43,65,86][i]
		var high=y+81.+i*31.
		fill(x,high-12.,28.,13.,[Color("4379ad"),Color("77b6e0"),Color("f7ac46"),Color("f06b36")][i])
		text(x+43.,high,g.vein_word(mark),16,PAPER,146.)
		right(r.end.x-22.,high,99.,"%d 筐煤"%g.pit_rate(mark),16,IVORY,sans_bold)
	prose(x,y+211.,r.size.x-44.,"井场越靠近橙红色的厚煤层，产量越高。转动厂房也会改变井场覆盖的范围。",15,ASH,21,2)
	occupy(r)

func place_layers():
	if a.tool=="placing" and a.kind=="pit":mineral_key()
	if a.tool=="pipes" and not a.ready:
		var target=a.nearest_heating_end()
		if target!=R.NONE:
			var p=position_mark(target,.717)
			if p.y>84. and p.y<h-117.:
				var shade=HONEY if target in g.safe_doors else ICE
				brush.draw_circle(p,16.,fade(BLACK,.63),false,3.7,true)
				brush.draw_circle(p,16.,shade,false,2.51,true)
				if not a.host.prefs.still:
					var u=fposmod(time*.84,1.)
					brush.draw_circle(p,17.+u*18.,fade(shade,(1.-u)*.81),false,2.2,true)
	if a.tool=="zone":
		if a.drag=="zone":
			var rect=Rect2(a.anchor,mouse-a.anchor).abs()
			brush.draw_rect(rect,Color("f3ba6a28"))
			brush.draw_rect(rect,Color("f7c483"),false,1.93,true)
			var label="圈入 %d 处物资"%a.candidates.size() if a.candidates.size() else "把要搬的东西框进来"
			var size=sans_bold.get_string_size(label,-1,-1,16).x+23
			var pos=Vector2(clampf(rect.end.x-size,13,w-size-13),clampf(rect.end.y+10,90,h-121))
			metal(Rect2(pos,Vector2(size,31)),NIGHT,HONEY)
			mid(pos.x,pos.y+21,size,label,16,HONEY,sans_bold)
		return
	if a.plan.is_empty():
		if a.tool in ["roads","pipes"] and a.line_start!=R.NONE:
			var pos=position_mark(a.line_start)
			brush.draw_circle(pos,10.,HONEY,false,2.,true)
		return
	var col=DANGER if a.plan.why!="" else ICE
	if a.plan.has("works"):
		var sequence=0
		for work in a.plan.works:
			if work.kind=="pipe":
				mark_path(work.path,HONEY if not a.plan.blocked else col,4.6)
				if not kinetics.reduced and a.plan.why=="":
					var u=fposmod(time*.65,1.)*1.243
					step_stroke(work.path,u,u-.214,IVORY,2.35,.6)
				var inlet=position_mark(work.path.back(),.72)
				brush.draw_circle(inlet,6.,HONEY,false,2.5,true)
			else:
				sequence+=1
				var ink=DANGER if work.blocked else ICE
				diagram(work.pos,g.size_for(work.kind,work.rot),fade(ink,.27),ink)
				var p=position_mark(work.door,.72)
				brush.draw_circle(p,10.,NIGHT,true,-1.,true)
				brush.draw_circle(p,9.,ink,false,2.,true)
				if a.plan.count>1:mid(p.x-11.,p.y+5.,22.,str(sequence),13,IVORY,sans_bold)
		return
	if a.tool=="placing":
		diagram(a.plan.pos,g.size_for(a.kind,a.angle),fade(col,.225),col)
		var anchor=position_mark(a.plan.door,.27)
		brush.draw_circle(anchor,9.,NIGHT,true,-1.,true)
		brush.draw_circle(anchor,7.,col,false,2.7,true)
	if a.tool in ["roads","pipes"]:
		mark_path(a.plan.path,col,5.5)
		if not kinetics.reduced and a.plan.why=="":
			var u=fposmod(time*.827,1.)*1.243
			step_stroke(a.plan.path,u,u-.214,IVORY,2.77,.56)
		for p in [a.line_start,a.end_cell]:
			if p==R.NONE:continue
			var pt=position_mark(p,.73)
			brush.draw_circle(pt,10.,NIGHT,true,-1.,true)
			brush.draw_circle(pt,8.,col,false,2.4,true)
			brush.draw_circle(pt,3.,col,true,-1.,true)

func trace_route():
	if a.focus=="" or a.tool!="":return
	var first={}
	for worker in s.workers:
		if worker.order==a.focus or worker.field==a.focus:
			if not worker.route.size():continue
			first=worker
			if worker.cargo:break
	if first.is_empty():return
	var path=first.route.slice(maxi(0,first.step-1))
	if path.size()>=2:
		mark_path(path,Color("efc88bc9"),2.2,true)
		if not kinetics.reduced and a.speed>0:
			var u=fposmod(time*.727,1.)*1.231
			step_stroke(path,u,u-.227,HONEY,2.,.56)

func weather_key():
	var field=a.weather
	var wind=a.lens=="wind"
	var c=view.cell(mouse)
	var room=a.pointed in s.buildings and s.buildings[a.pointed].kind!="ruin"
	if room and not wind:c=s.buildings[a.pointed].pos
	var inside=(R.BOUNDS.has_point(c) or room) and mouse.y>87. and mouse.y<h-86.
	var label="风速" if wind else "室温估计" if c in field.heat else "未供暖" if room else "室外"
	var readout="指向地图查看"
	if inside:
		var n=field.reading(c)
		readout="%.1f 米/秒"%n if wind else "%.1f °C"%n
	var x=w-429.
	var y=87.
	var r=Rect2(x,y,406.,110.)
	brass_panel(r)
	occupy(r)
	icon("wind" if wind else "ice",x+29.,y+28.,21.,HONEY)
	text(x+51.,y+35.,label,18,IVORY,126.,0,sans_bold)
	right(x+383.,y+35.,205.,readout,17,HONEY,sans_bold)
	for n in 152:
		var u=n/151.
		fill(x+25.+n*2.34,y+54.,2.55,8.,field.palette(u))
	var labels=["0","5","10","15","20"] if wind else field.marks.map(func(v):return R.format_change(roundi(v))+"°")
	for i in 5:
		var px=x+25.+i*88.95
		line(px,y+62.,px,y+67.,ASH)
		mid(px-26.,y+90.,52.,labels[i],16,ASH,numbers)

func lens_key():
	if a.lens in ["temp","wind"] and a.sheet=="":weather_key()
	if (a.lens=="heat" or a.tool=="pipes") and a.sheet=="":
		var size=Rect2(w-440.,89.,415.,142. if a.tool!="pipes" else 61.)
		brass_panel(size)
		occupy(size)
		text(size.position.x+20.,125.,"橙色管道正在供暖，蓝色管道没有热源。",16,IVORY,380.)
		if a.tool!="pipes":
			text(size.position.x+20.,158.,"暖券    已发 %d / 需要 %d    还缺 %d 张"%[g.thermal_served,g.thermal_load,g.thermal_gap],16,HONEY if not g.thermal_gap else DANGER,380.,0,sans_bold)
			button(size.position.x+18.,177.,379.,39.,"分配暖券","desk:warmth",2,"heat","逐栋分配本班供热。",s.ended,16)
	if a.lens=="heat" or a.tool=="pipes":
		for c in s.pipes:
			var p=position_mark(c,.51)
			for d in [Vector2i.RIGHT,Vector2i.DOWN]:
				if s.pipes.has(d+c):
					var end=position_mark(c+d,.51)
					if p.x< -4500. or end.x< -4500.:continue
					brush.draw_line(p,end,Color("10141cbb"),6.4,true)
					brush.draw_line(p,end,HONEY if c in g.safe_doors else ICE,3.6,true)

func map_view():
	if a.lens!="" or a.tool=="pipes":
		leaf("lens",a.lens if a.tool!="pipes" else "pipes",3,"flat")
		lens_key()
	leaf("land",a.tool,4,"flat")
	if a.tool!="":place_layers()
	elif a.focus!="":
		trace_route()
	draw_feedback()
	leaf("labels",a.tool+":"+a.lens,5,"flat")
	site_marks()
	show_piles()
	for k in [a.focus,a.pointed]:
		if k=="" or a.tool!="":continue
		if k in s.stockpiles and s.stockpiles[k].amount>0:diagram(s.stockpiles[k].pos,Vector2i(3,3),Color("efba8616"),HONEY)
		if k in s.buildings:
			var node=s.buildings[k]
			diagram(node.pos,g.size_for(node.kind,node.rot),Color("efba861f"),HONEY)
