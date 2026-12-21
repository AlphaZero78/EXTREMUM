extends "res://ui/instruments.gd"
## At a decision the painting owns a whole side of the screen. The author
## writes in the upper part of the letter. The lower brass keys are orders.
const CALLOUT=["closure","seven","pole","last","nighttrain","whiteout","shelter_appeal","gate_notice","rule","hearing"]
const FORMS=["assembly","audit","table","summit_debt","signed","ink","armistice","joint","obligation","returners","prepare","seam","storage","contracts","cargo","geotrial","explore","autumn_depot"]
const CIVIL_VISITS=["closure","witness","relay","invite","letter","home","original","pumps","aging","drawing","appeal","queue","mentor","petition"]
const PLATE_FOCUS={"home":.92,"decree":.87,"departure":.52,"water":.96,"under":.76,"field":.42,"storm":.75,"firstlight":.35,"works":.71,"meeting":.51,"archive":.66,"thaw":.99,"empty":.44,"tickets":.11,"petitioners":.04,"handover":.0,"stoker":.19,"blackboard":.14,"vigil":.13}
var letter_started=0.
var letter_id=""
var event_lines=0
var event_room=0
var letter_body_bounds=Rect2()

func sheet_caption(id:String,radio:bool,report:bool)->String:
	if id=="closure":return "全 境 广 播"
	if id=="seven":return "红 色 预 警"
	if id=="arrival":return "上 任 第 一 天"
	if id=="invite" or id=="drawing":return "迁 居 名 单"
	if id in ["letter","neighbor_letter","relay"]:return "山 外 来 信"
	if id=="last_bell":return "交 班 前 夕"
	if id=="home":return "暖 房 登 记"
	if id=="petition" or id=="queue" or id=="appeal":return "来 访 登 记"
	if id in ["assembly","table","signed","audit","hearing","armistice","summit_debt"]:return "公 议 厅"
	if id=="explore":return "考 察 来 电"
	if id=="spring":return "春 汛"
	return "加 急 电 报" if radio else ("镇 务 纪 要" if report else "谷 中 来 信")

func event_atmosphere(id:String,plate:String,lft:float,age:float,radio:bool) -> void:
	fill(0,0,w,h,Color("0f1114"))
	var edge=lft+133.
	art(Rect2(0.,0.,edge,h),plate,Color.WHITE,PLATE_FOCUS.get(plate,.41))
	draw_texture_rect(ash_fade,Rect2(lft-235.,0.,371.,h),false)
	draw_texture_rect(top_shade,Rect2(0,0,lft+104.,229),false,Color(1.,1.,1.,.91))
	draw_texture_rect(bottom_shade,Rect2(0.,h-452.,lft+115.,452.),false)
	draw_texture_rect(bottom_shade,Rect2(0.,h-323.,lft+115.,323.),false,Color(1.,1.,1.,.94))
	# The paint stays still. Sparse snow or ash drifts in front of it.
	if not reduce:
		var snowing=id in ["pole","seven","last","whiteout","closure","invite","nighttrain","rule","arrival","timetable","stay","witness","aid","petition","signed"]
		var count=81 if snowing else 22
		for i in count:
			var d=sin(i*3.812)*.39+.61
			var fall=(29.+d*32.) if snowing else (-5.-d*5.)
			var vx=(-35.-52.*d) if radio and snowing else (-9.*d)
			var p=Vector2(fposmod(i*813.42+vx*age+7.4*sin(i+age*.71),edge),fposmod(i*241.634+age*fall,h+16.)-7.)
			var a=(1.-smoothstep(lft-110.,lft+3.,p.x))*(1.-smoothstep(h-279.,h-42.,p.y))
			var tint=fade(PAPER,.35*d*a)
			if snowing and radio:draw_line(p,p+Vector2(-5.,2.4)*d,tint,d+.3,true)
			else:draw_circle(p,d*1.65,tint,true,-1.,true)
	draw_texture_rect(vignet,Rect2(0,0,w,h),false,Color(1.,1.,1.,.77))
	draw_texture_rect(grain,Rect2(0,0,w,h),true,Color(1.,1.,1.,.026))
	# Station chart margins and a tiny registration cross at each end.
	for y in [39.,h-38.]:
		line(43,y,lft-39,y,fade(PAPER,.36))
		for x in [45.,lft-40.]:
			line(x-2.,y,x+10.,y,fade(GOLD,.89),1.4)
			line(x,y-5.,x,y+5.,fade(GOLD,.89),1.4)

func event_caption(key:String,card:Array,where:float,radio:bool,report:bool,age:float) -> void:
	var id=key.get_slice(":",0)
	var x=65.
	var wide=where-124.
	var cl=estimate.calendar
	var meta=sheet_caption(id,radio,report)
	var stamp_col=Color("f9ba82") if radio else GOLD
	var yy=81.
	var left=x-3.
	var size=clampi(int((wide-36.)/maxf(1.,card[0].length())),35,66)
	var base=h-170.
	var place="第 %d 年　%s季 %d 日　%s"%[cl.year,D.SEASONS[cl.q],cl.day,host.dial()] if not lesson else "冬季供暖演练"
	pilot_light(Vector2(left+5,yy-6),5.,DANGER if radio else SUN)
	text(left+25,yy,meta,19,IVORY,-1,0,sans_bold)
	right(where-53,yy,wide*.55,place,18,PAPER,SERIF)
	if not lesson:
		dispatch_strip(x,h-121.,wide,key)
	else:
		line(x,h-119,x+wide,h-119,fade(ASH,.44))
		text(x,h-78,"西口街有七百二十人。让他们安稳地过完这三天。",18,IVORY)
	if not lesson and id in CIVIL_VISITS:
		var cmd="event_roster"
		var y=base-size-72.
		var r=Rect2(x,y,197.,45.)
		emboss(r,false,hover==cmd,5.)
		icon("book",x+26,y+22,23,GOLD,1.75)
		text(x+50,y+29,"看看镇里情况",18,PAPER,-1,0,sans_bold)
		hit(r,cmd,"先看看受影响的人数。回来时，信和选择都还在。")
	elif not lesson and host.street.allows_event(host):
		var y=base-size-72.
		button(x,y,242.,47.,"先去接待厅看看","street:seventh",2,"water","这封信留在桌上。看完水表，再回来答复。")
	# Avoid shrinking short titles to make room for interface metadata.
	text(x+2.4,base+3.,card[0],size,Color("090b0df1"),wide,0,serif_bold)
	text(x,base,card[0],size,Color("faf8f0"),wide,0,serif_bold)
	line(x,base+24.,x+86.,base+24.,stamp_col,3.)
	if radio:
		var heading="北站收录　%04d"%(s.decisions.size()+1)
		right(where-65,base+27.,210,heading,14,fade(PAPER,.81),condensed)
		for i in 33:
			var m=0. if reduce else sin(age*4.+i*5.881)
			var dy=1.9+absf(cos(i*.41))*(2.+4.*m)
			var pos=x+107.+i*4.
			line(pos,base+24.-dy,pos,base+24.+dy,fade(stamp_col,.66),1.35)

func clamp_top(x:float,y:float,size:float) -> void:
	emboss(Rect2(x-size*.5,y-6.,size,24.),false,false,4.)
	pipe_bar(x-size*.43,y-2.5,size*.86,8.,false)
	washer(x-size*.32,y+8.,3.9)
	washer(x+size*.32,y+8.,3.9)
	line(x-size*.14,y+10.9,x+size*.14,y+10.9,BLACK,1.5)

func reading_desk(r:Rect2,print_bottom:float,radio:bool,report:bool) -> void:
	var x=r.position.x
	var y=r.position.y
	var ww=r.size.x
	var height=r.size.y
	var inked=not radio and not report
	for j in range(5,0,-1):
		var q=r.grow(3.*j)
		q.position+=Vector2(3.7,6.4)
		draw_colored_polygon(round_box(q,18.).slice(0,-1),Color("0507092a"))
	emboss(r.grow(4),false,false,14.)
	metal(r.grow(-2.),Color("131418"),Color("91929c"),7.)
	casting_plate(r)
	var box=Rect2(x+12,y+11,ww-24,print_bottom-y-12.)
	if inked:
		slab(box,parchment,7.)
		draw_texture_rect(linen,box.grow(-4.),true,Color(.7,.5,.28,.082))
		line(x+25,y+19,x+25,print_bottom-12,Color("72392165"))
		line(x+28,y+19,x+28,print_bottom-12,Color("9a513a3e"))
		line(x+39,y+89,r.end.x-43,y+89,Color("9474476f"),1.2)
		line(x+39,y+94,r.end.x-43,y+94,Color("9474474d"))
		for j in 32:
			var at=x+27.+j*(ww-54.)/31.
			draw_circle(Vector2(at,print_bottom-7.5),2.2,Color("31251c55"),true,-1.,true)
	else:
		fill(box.position.x,box.position.y,box.size.x,box.size.y,Color("141419"))
		brushed(box,.36)
		draw_polyline(round_box(box,4.),RAIL,1.15,true)
		line(x+41,y+91,r.end.x-43,y+91,fade(EDGE,.72))
		if radio:
			pipe_bar(x+35,y+14.,ww-70,4.9,false)
			for j in 9:
				var bx=r.end.x-179.+j*10.
				line(bx,y+37,bx,y+72,Color("030507"),5.)
				line(bx+2.4,y+38,bx+2.4,y+71,Color("656770"),1.1)
		else:
			for j in range(5,int(box.size.y)-7,13):
				var len=12.5 if (j-5)%65==0 else 5.6
				line(x+14,y+12+j,x+14+len,y+12+j,fade(GOLD,.35))
		pipe_bar(x+12.,print_bottom-3.,ww-24.,5.,not radio)
	for col in [x+11.,r.end.x-11.]:
		washer(col,y+10.,4.45)
		washer(col,r.end.y-11.,4.45)
	if inked:
		clamp_top(x+ww*.204,y,69.)
		clamp_top(x+ww*.796,y,69.)
	else:
		for side in [x+34.,r.end.x-90.]:
			pipe_bar(side,y-3.,56.,7.3,false)
	for j in range(1,6):
		var px=x+ww*.5-37.+j*12.
		fill(px,r.end.y-17.,8.,2.6,Color("4f535d"))
		fill(px,r.end.y-18.,8.,1.5,Color("050709"))

func postage(center:Vector2,town_stamp:bool) -> void:
	draw_set_transform(center,-.153)
	var dye=Color("8c3326c6")
	if town_stamp:
		frame(-31,-23,62,46,dye,2.3)
		frame(-27,-19,54,38,dye,1.2)
		mid(-29,7.,58,"急件",18,dye,serif_bold)
	else:
		ring_arc(Vector2.ZERO,25.,0.,TAU,dye,1.62)
		ring_arc(Vector2.ZERO,21.5,.19,TAU-.19,dye,.94)
		mid(-23.,5.8,46,"回风",15,dye,serif_bold)
		for n in range(3):line(-24.,10.+n*3.,-49.,10.+n*3.,dye,.91)
	draw_set_transform(Vector2.ZERO)

func order_key(r:Rect2,idx:int,option:Array,reason:String,radio:bool) -> void:
	var cmd="decide:"+str(idx)
	var off=reason!=""
	var hot=hover==cmd and not off
	var x=r.position.x
	var y=r.position.y
	var end=r.end.x
	var tall=r.size.y
	var wmax=r.size.x
	var brass=GOLD if not off else EDGE
	var title_col=IVORY if not off else MUTE
	var role=fade(Color("ad9369"),.48)
	if not off:
		emboss(r,hot,hot and held!=cmd,4.,Color(1.,1.,1.013))
		if hot:fill(x+2.,y+6.,4.,tall-12.,VERMILION)
		if hot:title_col=INK
		star_plate(Rect2(x+13,y+(tall-38.)*.5,35.,38.),str(idx+1),hot)
	else:
		metal(r,Color("18191d"),Color("3c3e44"),6)
		star_plate(Rect2(x+13,y+(tall-38.)*.5,35.,38.),str(idx+1),true)
	line(x+61,y+13,x+61,y+tall-13,INK if hot else role,1.)
	var statement=preload("res://data/wording.gd").spend_line(option[2])
	var complete=game.delta_text(option[2]) if not lesson else ""
	var left=x+78.
	var span=wmax-99.
	var row_title=option[0]
	var max_pt=20 if sans_bold.get_string_size(row_title,-1,-1,20).x<span-34. else 18
	var hint=option[1] if off else ""
	var msg=reason if off else option[1]
	var small=16 if SANS.get_string_size(msg,-1,-1,16).x<=span else 15
	var lines=lines_for(msg,span-14.,small)
	var first=y+(25. if statement!="" or lines.size()>1 else tall*.415)
	text(left,first,clip_str(row_title,span-24.,max_pt,sans_bold),max_pt,title_col,span-24.,0,sans_bold)
	if not off:icon("go",end-25,first-6.,18.,INK if hot else brass)
	var msg_y=y+(47. if statement!="" or lines.size()>1 else tall*.78)
	if statement=="" and lines.size()>1:prose(left,msg_y,span-6.,msg,small,Color("f09171") if off else INK if hot else ASH,20,2)
	else:text(left,msg_y,clip_str(msg,span,small),small,Color("f09171") if off else INK if hot else ASH,span)
	if statement!="":
		text(left,y+tall-7.,statement,15,INK if hot else brass if not off else MUTE,span)
	if lines.size()>1:hint=msg
	if complete!="":hint+=("\n" if hint!="" else "")+complete
	if off and reason not in hint:hint=reason+("\n"+hint if hint!="" else "")
	hit(r,cmd,hint,off)
func journal_event() -> void:
	exclusive()
	var key=s.events[0]
	var id=key.get_slice(":",0)
	var serial=key+"/"+str(s.turn)+"/"+str(s.decisions.size())+"/"+str(lesson)
	if letter_id!=serial:
		letter_id=serial
		letter_started=time
	var age=time-letter_started
	var item=game.event_card()
	var radio=id in CALLOUT
	var report=id in FORMS
	var personal=not radio and not report
	var width=clampf(w*.441,709.,815.)
	var x=roundf(w-width-clampf(w*.041,56.,110.))
	event_atmosphere(id,item[1],x,age,radio)
	event_caption(key,item,x,radio,report,age)
	var count=item[4].size()
	var press=85. if count<=3 else 81.
	var text_w=width-95.
	var pt=23
	var space=37.
	var lines=lines_for(item[3],text_w,pt,SERIF)
	while pt>17 and (lines.size()*space+count*press+220.>h-64.):
		pt-=1
		space=pt*1.56
		lines=lines_for(item[3],text_w,pt,SERIF)
	var total=clampf(211.+space*lines.size()+count*press,604.,h-56.)
	var y=roundf((h-total)*.5)
	var sheet=Rect2(x,y,width,total)
	var xx=sheet.end.x
	var bottom=sheet.end.y
	var first=bottom-47.-press*count
	var seam_y=first-22.
	reading_desk(sheet,seam_y,radio,report)
	var at=x+47.
	var color=INK if personal else IVORY
	var accent=NOTE_INK if personal else DANGER if radio else GOLD
	if personal:
		postage(Vector2(xx-79.,y+55.),id in ["freeze","river","aid","returners"])
		var who=item[2]
		text(at,y+65.,who,22,INK,width-168.,0,serif_bold)
	else:
		pilot_light(Vector2(at+6.,y+55.),6.,DANGER if radio else FROST)
		text(at+27.,y+63.,item[2],21,IVORY,width-(247. if radio else 115.),0,serif_bold)
		if radio:
			for j in 3:pilot_light(Vector2(xx-65.,y+38.+16.*j),3.92,DANGER,j==0 or j==1 and (reduce or sin(age*3.)>.3))
		else:
			right(xx-43,y+62,128,"卷 %03d"%(s.decisions.size()+1),16,GOLD)
	var extra=maxf(.0,seam_y-y-132.-lines.size()*space)
	var by=y+130.+minf(32.,extra*.31)
	letter_body_bounds=Rect2(at,by-pt,text_w,space*lines.size())
	event_lines=lines.size()
	event_room=floori((seam_y-12.-(by-pt))/space)
	for j in lines.size():
		if personal:
			line(at,by+9,xx-47.,by+9,Color("7f68412e"),.9)
		text(at,by,lines[j],pt,color,text_w+pt,0,SERIF)
		by+=space
	if by+19.<seam_y:
		var rule=seam_y-27.
		line(at,rule,at+44.,rule,fade(accent,.48))
		diamond(at+54.,rule,3.,accent)
		line(at+65.,rule,at+109.,rule,fade(accent,.48))
	for i in count:
		var row=Rect2(x+24.,first+i*press,width-48.,press-8.)
		order_key(row,i,item[4][i],game.condition(key,i),radio)
	text(x+32.,bottom-23.,"按数字键，或点选答复",15,MUTE)
	right(xx-27.,bottom-23.,217,"已暂停，等你决定",15,GOLD)
	# Paper settles under the two clips, and the field darkens briefly. Keep
	# hit boxes in their final positions, even during a fast keyboard reply.
	if not reduce and age<.38:
		var a=1.-smoothstep(0.,.38,age+.047)
		fill(0,0,w,h,fade(BLACK,.34*a))
		var cx=x+width*(1.-a)
		draw_texture_rect(glare,Rect2(cx-99.,y-25.,199.,49.),false,Color(1.,.78,.43,.52*a))

func dispatch_strip(x:float,y:float,width:float,tag:String) -> void:
	if lesson:return
	var cards=[]
	match tag.get_slice(":",0):
		"arrival":
			cards=[["机组","待检修"],["修复后","2 路供电"],["存水",game.Words.amount("water",s.stock.water,false)],["存煤",game.Words.amount("coal",s.stock.coal,false)]]
		"home":
			cards=[["可分暖房","1 间"],["林梅一家",str(game.family_count(0))+" 人"],["葛进一家",str(game.family_count(1))+" 人"],["公信",str(s.trust)+" 点"]]
		"autumn","basin","freeze","aid","million":
			cards=[["存煤",game.Words.amount("coal",s.stock.coal,false)],["净水",game.Words.amount("water",s.stock.water,false)],["口粮",game.Words.amount("food",s.stock.food,false)],["建材",game.Words.amount("steel",s.stock.steel,false)]]
		"closure","witness","assembly","decree":
			cards=[["在镇",game.Words.digits(s.resident_total)+" 人"],["已接收",game.Words.digits(s.underground)+" 人"],["等安置",str(s.waitlist)+" 户"],["公信",str(s.trust)+" 点"]]
		"water_turn","withdraw","joint","audit","signed","gate_notice":
			var info=game.quota_data()
			cards=[["每天供水",game.Words.amount("water",info.daily,false)],["每天用水",game.Words.amount("water",info.used,false)],["空床",str(600-info.now)+" 张"],["领不够水",str(info.gap)+" 人"] if info.gap>0 else ["还能接收",str(info.free)+" 人"]]
		"seven","pole","last","storage","geotrial","whiteout","autumn_depot":
			cards=[["存煤",game.Words.amount("coal",s.stock.coal,false)],["蓄热",game.Words.amount("heat",s.stock.heat,false)],["目前需热",str(estimate.hot.gross)+" 份"],["还缺暖气",str(estimate.hot.gap)+" 份"]]
		"rule","armistice","ink","returners":
			cards=[["公信",str(s.trust)+" 点"],["动员",str(10*s.callup)+" 人"],["接管居民",game.Words.digits(s.outlying)+" 人"],["组织能力",str(s.security)+" 点"]]
		"pumps","mentor","retire","teacher_travel","original","teacher":
			cards=[["正在学习",str(s.training.size())+" 人"],["已毕业",str(s.grads.size())+" 人"],["离镇",game.Words.digits(s.underground)+" 人"],["学校","借住中" if s.school_use else "授课中"]]
		"invite":
			cards=[["今夜车票","4 张"],["已在地下",game.Words.digits(s.underground)+" 人"],["正在路上",str(s.in_transit)+" 人"],["公信",str(s.trust)+" 点"]]
		"letter","petition","appeal","drawing","queue","stay":
			cards=[["可用车次",str(s.rail)+" 趟"],["可用名额",str(s.right)+" 席"],["在途",str(s.in_transit)+" 人"],["已落户",game.Words.digits(s.underground)+" 人"]]
		_:
			cards=[["建材",game.Words.amount("steel",s.stock.steel,false)],["零件",game.Words.amount("parts",s.stock.parts,false)],["口粮",game.Words.amount("food",s.stock.food,false)],["公信",str(s.trust)+" 点"]]
	line(x,y,x+width,y,fade(EDGE,.66))
	for i in 4:
		var px=x+i*width/4.
		if i>0: line(px,y+9,px,y+46,SEAM)
		mid(px,y+22,width/4.,cards[i][0],16,ASH)
		var pt=22 if sans_bold.get_string_size(cards[i][1],-1,-1,22).x<width/4.-10. else 19
		mid(px,y+53,width/4.,cards[i][1],pt,IVORY,sans_bold)

