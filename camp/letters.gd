extends "res://camp/notebook.gd"
## Stationmaster at the platform. The camera stays in the live settlement.
const WAYPOINTS=[[],[],["station"],["well","wagon"],["wood","coal","metal"],["ruin"],["well","wagon"]]

# Legacy log entries carry both portrait/symbol-atlas tags and actual scene
# tags. A letter uses a single narrative painting. The portrait atlas is
# sampled only by speaker_plate(), never stretched across the page.
const SCENES={"railfolk":"departure","forecourt":"embers","provisions":"harvest","coalbench":"field",
	"switchboard":"stoker","representatives":"meeting","specialists":"archive","witnesses":"petitioners",
	"crafts":"works","callers":"handover","frostwheel":"field","thermometer":"storm","blackboard":"archive"}
func scene_art(area:Rect2,code:String):
	art(area,SCENES.get(code,code))

func guide_mark(id:String):
	var point=view.stage_mark(id)
	if id=="station":point=R.point(R.GATE)
	var p=view.project(point+Vector3.UP*(6.92 if id=="ruin" else 3.25 if id!="station" else 1.7))
	if p.x<65 or p.y<100. or p.x>w-65 or p.y>h-222.:return
	var text1=g.title(id) if id!="station" else "候车室"
	var wide=maxf(96.,serif_bold.get_string_size(text1,-1,-1,17).x+51.)
	var r=Rect2(p.x-wide*.5,p.y-68.,wide,37.)
	for ch in caption_zones:
		if r.intersects(ch.grow(6.)):r.position.y=ch.position.y-48.
	var color=Color("ffe8bc")
	brush.draw_line(Vector2(r.get_center().x,r.end.y),p,fade(BLACK,.84),3.,true)
	brush.draw_line(Vector2(r.get_center().x,r.end.y),p,color,1.22,true)
	brush.draw_circle(p,4.,color,true,-1.,true)
	brush.draw_circle(p,9. if kinetics.reduced else 9.+cos(time*4.)*1.25,fade(color,.73),false,1.55,true)
	metal(r,Color("15171de6"),HONEY,5.)
	mid(r.position.x,r.position.y+25.,r.size.x,text1,17,IVORY,serif_bold)
	caption_zones.append(r)

func tour():
	exclusive()
	var index=s.tour
	var shot=R.TOUR[index]
	var translated=a.transcript(shot[0],true)
	brush.draw_texture_rect(top_shade,Rect2(0,0,w,178),false,Color(1.,1.,1.,.7))
	brush.draw_texture_rect(bottom_shade,Rect2(0,h-337,w,337),false,Color.WHITE)
	if a.voice_clock>.59:
		leaf("places",str(index),12,"flat")
		for k in WAYPOINTS[index]:guide_mark(k)
		brush=kinetics.on["tour"]
	var title=shot[1]
	text(47.,56.,"回风镇   /   夏 1 日   清晨",16,Color("f2d9b2"),465.,0,sans_bold)
	text(46.,104.,title,32,IVORY,650.,0,serif_bold)
	var tag="结束回看" if a.return_tour else "跳过认路"
	button(w-198.,35.,159.,44.,tag,"end_tour",4,"go","回到地图    Esc",false,16)
	leaf("narration",shot[0],13,"caption",size*.5)
	var wide=clampf(w*.704,1010.,1230.)
	var x=roundf((w-wide)*.5)
	var y=h-220.
	var r=Rect2(x,y,wide,191.)
	metal(r,Color("12171ef6"),BRASS,8.,true)
	brushed(r.grow(-2.),.127)
	pipe_bar(x+6.,y+1.,wide-12.,5.1)
	for i in [x+10.,x+wide-10.]:
		for k in [y+11.,r.end.y-10.]:washer(i,k,2.35)
	var frame_r=Rect2(x+28.,y+30.,111.,131.)
	if index!=1:
		headshot(5,frame_r,BRASS)
	else:
		sun_badge(frame_r)
	var left=x+167.
	text(left,y+42.,"钟远航",21,HONEY,148.,0,serif_bold)
	text(left+87.,y+41.,"老站长",16,ASH,101.)
	var tone=20 if a.captions()!=2 else 19
	if a.captions()!=2 and translated.length()>35 and "。" in translated:translated=translated.replace("。","。\n").strip_edges() if translated.count("。")<=2 else translated.insert(translated.find("。")+1,"\n")
	prose(left,y+81.,wide-220.,translated,tone,IVORY,31,2)
	button(left,y+131.,42.,38.,"","rewind",4,"sound","再听一次",false,16)
	var x1=left+79.
	for i in R.TOUR.size():
		var c=Vector2(x1+23.*i,y+150.)
		if i:line(c.x-18.,c.y,c.x-4.,c.y,BRASS)
		var stop=kinetics.approach("slide:"+str(i),1. if index==i else .0,18.)
		diamond(c.x,c.y,4.+stop*2.26,HONEY if i<=index else EDGE.lerp(HONEY,stop))
		hit(Rect2(c.x-10.,c.y-16.,21.,32.),"tour:"+str(i),R.TOUR[i][1])
	text(x1+180.,y+156.,"%02d  /  %02d"%[index+1,R.TOUR.size()],16,ASH,97.,0,numbers)
	var tx=x+wide-410.
	pill(tx,y+131.,91.,38.,"autoplay","自动继续",a.auto_tour,"说完以后自动看下一处。",false,15)
	button(tx+104.,y+131.,95.,38.,"上一步","prior",4,"back","",index==0,15)
	var next=("回到地图" if a.return_tour else "接过钥匙") if index==R.TOUR.size()-1 else "继续"
	button(tx+212.,y+129.,170.,42.,next+"    "+a.key("toggle"),"next",1,"go","",false,16)

func sun_badge(r:Rect2):
	# An engraved railway key, seen while the stationmaster hands it over.
	emboss(r,false,false,6.)
	var c=r.get_center()
	for i in 4:brush.draw_arc(c,47.-i*2.5,.46,TAU-.46,70,fade(BRASS,.82 if i==0 else .35),1.2,true)
	var p=c+Vector2(-11,-20)
	for d in [Vector2(1.,2.),Vector2.ZERO]:
		var col=BLACK if d!=Vector2.ZERO else GOLD
		brush.draw_circle(p+d,13.,col,false,3.8,true)
		var along=Vector2(.48,.88)
		var end=p+d+along*55.
		brush.draw_line(p+d+along*13.,end,col,4.,true)
		for n in [3.,11.]:
			var q=end-along*n
			brush.draw_line(q,q+along.orthogonal()*11.,col,4.,true)

func speaker_plate(r:Rect2):
	if not a.cue in a.host.speech.bank:headshot(5,r);return
	var pointer=a.host.speech.bank[a.cue].face
	var atlas=pointer.get_slice("/",0)
	var pose=int(pointer.get_slice("/",1))
	var count=Vector2i(3,2) if atlas in ["representatives","specialists"] else Vector2i(7,3) if atlas=="witnesses" else Vector2i(4,4)
	if not texture_cache.has(atlas):
		var path="res://assets/art/"+atlas+".png"
		if not ResourceLoader.exists(path):icon("sound",r.get_center().x,r.get_center().y,37.,GOLD);return
		texture_cache[atlas]=load(path)
	var image=texture_cache[atlas]
	var cell=image.get_size()/Vector2(count)
	brush.draw_texture_rect_region(image,r,Rect2(Vector2(pose%count.x,int(pose/count.x))*cell,cell).grow(-2.))
	frame(r.position.x,r.position.y,r.size.x,r.size.y,BRASS,1.2)

func spoken():
	if a.cue=="" or a.captions()==0:return
	var body=a.transcript(a.cue)
	var above=a.tool!=""
	var wide=449. if above else 656. if a.chart.active else 706.
	var x=23. if above else roundf((w-wide-(433. if a.chart.active and a.chart.selected!="" else 317. if a.sheet!="" else 0.))*.5)
	var y=87. if above else h-227.
	var tone=16 if above else 18 if a.captions()!=2 else 17
	var count=lines_for(body,wide-152.,tone).size()
	var height=maxf(105.,80.+maxi(0,count-1)*24.)
	if not above:y-=height-105.
	var bounds=Rect2(x,y,wide,height)
	metal(bounds,Color("12171ff4"),BRASS,7.,true)
	brushed(bounds.grow(-2.),.11)
	occupy(bounds)
	speaker_plate(Rect2(x+13.,y+11.,72.,83.))
	text(x+101,y+31.,a.speaker_name(),16,GOLD,414.,0,sans_bold)
	prose(x+101.,y+60.,wide-152.,body,tone,IVORY,24,4)
	icon("close",bounds.end.x-24.,y+24.,16.,ASH)
	hit(Rect2(bounds.end.x-46.,y+2.,42.,43.),"silence","收起这句话")
	bar(x+101.,bounds.end.y-9.,wide-124.,a.voice_clock/maxf(.1,a.voice_length),BRASS,1.8)

func account():
	var first=s.first
	var s1="没有人睡在站台上。"
	if first.chill>0:
		s1="夜里，有人在站台上裹着毯子坐到了天亮。" if first.get("shelter",0)>0 else "屋子有了，可没暖气。有人半夜起来，去炉边烤手。"
		if first.get("warm_now",0)>=first.morning_people:s1="刚入夜，还是有人在挨冻。到天亮，大伙儿总算都暖和了。"
	elif first.get("outside",0)>0:s1="有几个人跟着考察队出了门。回来以后，还得给他们找地方住。"
	else:s1="开门的时候，老钟先低头看了一眼。门边那一排铺盖已经收走了。"
	var last="水桶没空过，饭也一顿没落下。"
	if first.water>0 or first.food>0:
		var shortage={}
		if first.water>0:shortage.water=first.water
		if first.food>0:shortage.food=first.food
		last="整天下来，镇里少领了 "+R.bill(shortage)+"。"
	return s1+last

func letter_data(id:String)->Dictionary:
	if id in g.c.telegrams:
		var message=g.c.telegrams[id].duplicate(true)
		if id=="final":
			message.choices=[["回顾战役","settled:results"],["回到北站","settled:city"],["读取存档","load_menu"]]
			if g.c.report and g.c.victory:message.text=g.closing_note(g.c.report)
		elif id.begins_with("land:"):
			message.choices[0][1]="arrived"
			if not a.chart.active and not a.desk:
				if a.tool=="placing":message.choices[0][0]="继续选址"
				elif a.tool=="pipes":message.choices[0][0]="继续接暖管"
				elif a.tool=="roads":message.choices[0][0]="继续铺路"
				elif a.sheet:message.choices[0][0]="回到刚才的页面"
			message.choices[1][1]="found_at:"+message.get("destination",id.get_slice(":",1))
		elif id=="branches":message.choices=[["看地表工程","roadmap:0"],["谈共同安置","roadmap:1"],["看地区管辖","roadmap:2"]]
		return message
	var first=s.first
	var msg={"place":"回风北站","art":"firstlight","title":"","text":"","foot":"","choices":[]}
	var more="回到镇上"
	if id=="dawn":
		msg.place="夏 2 日   /   早上六点"
		msg.title="站台上的早晨" if not first.chill else "熬过了第一夜"
		msg.art="departure" if not first.chill else "vigil"
		msg.text=account()
		msg.foot="天亮时，%d 人里有 %d 人住得暖和。"%[first.morning_people,first.warm_now]
		if first.ill>0:msg.foot+="有 %d 人生了病。"%first.ill
		elif first.warm_now==first.morning_people:msg.foot="天亮时，%d 人都住进了暖屋，没人病倒。"%first.morning_people
		if g.ready_to_finish():
			msg.foot+="机修厂的第一箱零件也已经交了货。"
			more="继续建设"
		elif s.made>0:msg.foot+="机修厂已经交货，再看看镇里还缺什么。"
		elif g.count_kind("mill"):msg.foot+="老钟在等机修厂的第一箱零件。"
		else:msg.foot+="老钟打算去旧厂看看，问你要不要一起走。"
		msg.choices=[[more,"reply:0"]]
		if g.ready_to_finish():msg.choices.append(["存档，回到主菜单","to_title"])
		elif not g.count_kind("mill"):msg.choices.append(["去机修厂","after_mill"])
	elif id=="arrival_done":
		msg.place=R.date(s.time)+"   /   回风镇"
		msg.title="车床又转了"
		msg.art="works"
		msg.text="过去修东西，得列好清单，托下一趟车捎零件。今天，老钟在那张清单上划掉了头一行。厂房有了自己的灯。"
		msg.foot="全镇 %d 人都有暖和的住处。仓里还有 %s。机修厂已经交了 %d 箱零件。"%[s.population,R.bill({"food":s.store.food,"water":s.store.water,"coal":s.store.coal}),s.made]
		msg.choices=[["继续建设","reply:0"],["看地区图","found_at:"],["存档，回主菜单","to_title"]]
	elif id=="failure":
		msg.place=R.date(s.time)+"   /   离开北站"
		msg.art="empty"
		msg.title="站里没人了"
		msg.text=s.get("reason","剩下的人都离开了北站。")
		msg.foot="出走前，镇里有 %d 人生病，%d 人没有暖气。仓里还剩 %d 桶水、%d 份口粮、%d 筐煤。"%[s.sick,s.population-g.warm_count,s.store.water,s.store.food,s.store.coal]
		msg.choices=[["再试一次","retry"],["读档","load_menu"],["回主菜单","abandon"]]
	return msg

func letter():
	exclusive()
	var id=s.messages[0]
	var page=letter_data(id)
	var detailed=page.has("details")
	var width=1000. if detailed else 836.
	var length=page.choices.size()
	var margin=44.
	var gap=16.
	var usable=width-2.*margin
	var span=(usable-(length-1)*gap)/length
	var body_width=usable-3.
	var body_font=20
	var scene_rows=lines_for(page.text,body_width-body_font*.32,body_font,SERIF).size()
	var foot_rows=lines_for(page.foot,body_width-6.,17).size() if page.foot!="" else 0
	var needs=0
	if detailed:
		for row in page.details:
			var n=lines_for(row.reason,span-38.,17).size()*25
			for line1 in [row.payment,row.gain,row.blocked]:
				if line1:n+=lines_for(line1,span-38.,17,sans_bold).size()*24+7
			needs=maxi(needs,n)
	var options_height=needs+112. if detailed else 86.
	var copy_height=120.+scene_rows*31.+(foot_rows*25.+23. if foot_rows else 0.)
	var caption_space=124. if a.cue!="" and a.captions()!=0 else 22.
	var photo_height=clampf(h-28.-caption_space-copy_height-options_height,104.,253. if detailed else 243.)
	var height=photo_height+copy_height+options_height
	var x=roundf((w-width)*.5)
	var y=roundf(maxf(12.,minf((h-height)*.48,h-height-caption_space)))
	var r=Rect2(x,y,width,height)
	fill(0.,0.,w,h,Color("070b139d"))
	brush.draw_texture_rect(vignet,Rect2(0.,0.,w,h),false,Color(.76,.8,.89,.74))
	leaf("letter",id,27,"dispatch",r.get_center())
	brass_panel(r,true,true)
	var illustration=Rect2(x+12.,y+12.,width-24.,photo_height)
	scene_art(illustration,page.art)
	var pos=illustration.end.y
	brush.draw_texture_rect(bottom_shade,Rect2(x+12.,pos-128.,width-24.,128.),false,Color.WHITE)
	frame(x+12.,y+12.,width-24.,photo_height,BRASS)
	pipe_bar(x+9.,pos,width-18.,5.6)
	text(x+margin,pos-24.,page.place,17,IVORY,usable,0,sans_bold)
	text(x+margin,pos+57.,page.title,30,HONEY,usable,0,serif_bold)
	var next=prose(x+margin,pos+100.,body_width,page.text,body_font,IVORY,31,scene_rows,SERIF)
	if foot_rows:
		line(x+margin,next-7.,x+width-margin,next-7.,SEAM)
		prose(x+margin,next+24.,body_width,page.foot,17,ASH,25,foot_rows)
	var bottom=r.end.y-31.
	for i in length:
		var v=page.choices[i]
		var left=x+margin+(span+gap)*i
		var stop=""
		if detailed:
			var row=page.details[i]
			stop=row.blocked
			var area=Rect2(left,bottom-needs-86.,span,needs+86.)
			var lit=kinetics.shine(v[1]) if not stop else 0.
			metal(area,NIGHT.lerp(Color("342f2a"),lit),SEAM.lerp(BRASS,lit),5.)
			var at=area.position.y+31.
			var colors=[HONEY if row.payment!="无需另拨物资" else ASH,FROST,DANGER]
			for idx in 3:
				var item=[row.payment,row.gain,row.blocked][idx]
				if not item:continue
				at=prose(left+16.,at,span-32.,item,17,colors[idx],24,5,sans_bold)+7.
			prose(left+16.,at,span-32.,row.reason,17,PAPER if not stop else MUTE,25,6)
		button(left,bottom-49.,span,49.,v[0],v[1],2 if detailed or i else 1,"",stop,stop!="",18)
