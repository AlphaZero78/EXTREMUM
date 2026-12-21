extends "res://ui/metalworks.gd"
## The HUD is re-laid out in canvas coordinates. Command geometry is built by
## the same calls as the visible controls, including cropped and disabled ones.

var missions=preload("res://ui/goals.gd").new()
var research=preload("res://ui/research.gd").new()
var accounts=preload("res://ui/accounts.gd").new()
var survey=preload("res://ui/survey.gd").new()
var host: Node
var game
var world: Node3D
var s:Dictionary={}
var estimate:Dictionary={}
var state="title"
var page=""
var selected=""
var tab=0
var index=0
var subindex=0
var choice=""
var detail_key=""
var layer=""
var place_kind=""
var menu_hint=""
var active_lot=-1
var keypad=""
var overlay=""
var confirm_text=""
var confirm_action=""
var status_msg=""
var status_error=false
var status_left=0.0
var pause_state=true
var fast=false
var speed=1
var nav=""
var lesson=false
var last_recalc=-1
var site_at=-1
var audio_title=""
var album_bar=Rect2()
var title_fade=0.0
var narrator=0.0
var hud_visible=true
var selected_house=-1
var current_stamp=0
var picked_resident=-1
var wheel_region=""
var popup_open=false
var page_arr=[]
var scroll_index=0
var reduce=false
var nav_index=-1
var stamp=-1
var toast_at=0
var ui_scale=1.0
var side_rect=Rect2()
var key_cursor=false
var front_x=0.0
var front_y=0.0
var front_w=0.0
var front_h=0.0
var paint_time=0.
var voice_left=0.
var answer_line=[]
func show_reply(v:Array):
	answer_line=v
	voice_left=8.5
	narrator=0.
	status_left=0.
	queue_redraw()

func response_from_town():
	if voice_left<=0. or answer_line.size()!=3 or page!="" or layer!="" or place_kind!="" or narrator>0.:return
	var y=h-249.+(0. if reduce else 7.*(1.-smoothstep(.0,.28,8.5-voice_left)))
	var artist=answer_line[0]
	var active=hover=="leave_reply"
	var width=676.
	var xx=w*.5-width*.5
	var r=Rect2(xx,y,width,104.)
	emboss(r,false,false,9.,Color(.83,.84,.87))
	if artist>=0:
		headshot(artist,Rect2(xx+12,y+10,77,84))
	else:
		etching("book",Vector2(xx+48.,y+51.),28.,true)
	line(xx+100.,y+13,xx+100.,y+90,BRASS)
	text(xx+118.,y+30.,answer_line[1],17,GOLD,-1,0,serif_bold)
	var phrase="“"+answer_line[2]+"”"
	prose(xx+118.,y+59.,width-167.,phrase,18,IVORY,26,2,SERIF)
	icon("close",r.end.x-24,y+22,16,IVORY if active else MUTE)
	bar(xx+14.,r.end.y-5.,width-28.,voice_left/8.5,BRASS,2.)
	hit(r,"leave_reply","收起这句话，按 "+host.keyname("page:history")+" 在镇志里重读。")


func refresh() -> void:
	if game==null: return
	s=game.s
	lesson=s.mode=="lesson"
	estimate=game.output_quote()
	levels=estimate.get("cap",{})
	if not lesson and s.has("live") and not s.ended:missions.update(game,estimate)
	last_recalc=s.turn
	queue_redraw()

func message(msg:String,bad:=false) -> void:
	if msg=="" or (not bad and status_error and status_left>1.9): return
	status_msg=msg
	status_left=4.3 if bad else 3.43
	status_error=bad

func page_to(name_id:String,target:String="",p:=0) -> void:
	page=name_id
	keypad=""
	tab=p
	index=0
	choice=target
	detail_key=""
	subindex=0
	scroll_index=0
	nav_index=-1
	key_cursor=false
	hover=""
	held=""
	tips=""
	mouse=Vector2(-250,-250)
	overlay=""
	hit_boxes.clear()
	queue_redraw()

func update_hud(delta:float) -> void:
	time+=delta
	status_left=maxf(0.0,status_left-delta)
	if page=="" and not host.street.active and not host.film.playing():voice_left=maxf(0.,voice_left-delta)
	narrator=maxf(0.,narrator-delta)
	if state=="title": title_fade+=delta
	if game!=null and state!="title" and last_recalc!=game.s.turn: refresh()
	# CanvasItem retains the last drawing commands. Don't reshape every label
	# and rebuild hit regions on every GPU frame if only the 3D town is moving.
	# Input, game updates, maps and cinematic fades still paint immediately.
	paint_time+=delta
	var visiting=host.street.active
	var continuous=host.street.mask>0. or host.street.auto if visiting else (state=="play" and page=="" or title_fade<1.4)
	if kinetics.animating or continuous or host.film.playing() or status_left>0. or page=="credits" or paint_time>=1./24.:
		paint_time=0.
		queue_redraw()

func ring_arc(c:Vector2,r:float,a:float,b:float,color:Color,thick:=1.0) -> void:
	brush.draw_arc(c,r,a,b,maxi(10,ceili(r*absf(b-a)/3.5)),color,thick,true)

func notch(c:Vector2,r:float,angle:float,len:float,color:Color,width:=1.) -> void:
	var n=Vector2.from_angle(angle)
	brush.draw_line(c+n*r,c+n*(r+len),color,width,true)

func sunseal(c:Vector2,r:float) -> void:
	# The line out of the valley meets the partially obscured solar disc.
	# All angles are drawn at native UI scale, including the fine increments.
	ring_arc(c,r,.16,PI-.16,RAIL,1.25)
	ring_arc(c,r,PI+.16,TAU-.16,CHALK,1.47)
	for i in 48:
		var main=i%6==0
		notch(c,r*.855,TAU*i/48.,r*(.198 if main else .082),SUN if i==36 else CHALK if main else RAIL,1.65 if main else .85)
	ring_arc(c,r*.694,PI+.04,TAU-.04,Color("b9bfc8"),1.62)
	ring_arc(c,r*.468,PI+.05,TAU-.05,Color("f59e58"),3.72)
	line(c.x-r*1.23,c.y,c.x+r*1.23,c.y,CHALK,1.27)
	line(c.x,c.y-r*1.3,c.x,c.y-r*.87,VERMILION,2.25)
	for sign_x in [-1.,1.]:
		line(c.x,c.y-1.,c.x+sign_x*r*.426,c.y+r*.612,IVORY,2.)
		for t in [.18,.293,.44,.612]:
			line(c.x-r*t*.796,c.y+r*t,c.x+r*t*.796,c.y+r*t,CHALK,1.45)
		var at=c.x+sign_x*r*1.118
		fill(at-2.,c.y-2.,4.,4.,BRIGHT)

func front_items() -> Array:
	if not host.classic:
		var options=[["开始游戏","settle:new"],["战役选段","settle:episodes"],["重看序章" if host.prefs.prologue_seen else "剧情序章","pv:watch"],["设置","page:settings"],["原声与故事","page:credits"],["退出游戏","quit"]]
		if host.settlement_book.recent!="":
			options[0][0]="重新开始"
			options.push_front(["继续游戏","settle:continue"])
			options.insert(2,["读取存档","settle:load"])
		return options
	var actions=[["新战役","new"],["新手教学","tutorial"],["剧情序章","pv:watch"],["战役选段","page:chapters"],["读取存档","page:load"],["设置","page:settings"],["原声与故事","page:credits"],["退出游戏","quit"]]
	if host.continue_slot!="":actions.push_front(["继续战役","continue"])
	else:actions[0][0]="开始战役"
	return actions

func move_front(step:int)->void:
	var keys=front_items().map(func(item):return item[1])
	var index=keys.find(hover)
	if index<0:index=-1 if step>0 else 0
	hover=keys[posmod(index+step,keys.size())]
	host.sound.effect("hover")
	queue_redraw()

func draw_front() -> void:
	var split=w*.566
	brush.draw_texture_rect(shadow_l,Rect2(0,0,split,h),false,Color(.92,.94,1.,.93))
	brush.draw_texture_rect(bottom_shade,Rect2(0,h-161,w,161),false,Color(1.,1.,1.,.81))
	brush.draw_texture_rect(top_shade,Rect2(0,0,w,128),false,Color(1.,1.,1.,.54))
	brush.draw_texture_rect(grain,Rect2(0,0,w,h),true,Color(1.,1.,1.,.017))
	var cx=clampf(w*.183,284.,403.)
	var first=roundf(clampf((h-724.)*.5,50.,195.))
	var start=cx-186.
	var finish=cx+186.
	for mark in [42.,h-47.]:
		line(43.,mark,w-43.,mark,fade(CHALK,.275))
		line(43.,mark,118.,mark,fade(CHALK,.64),1.45)
		for z in [43.,w-43.]:
			line(z,mark-5.,z,mark+5.,RAIL)
			fill(z-1.,mark-1.,2.,2.,IVORY)
	sunseal(Vector2(cx,first+40),43.)
	# Enamel sign, with a small offset shadow and the railway spacing.
	mid(cx-241,first+189,482,"极   点",107,Color("010205c4"),serif_bold)
	mid(cx-242,first+186,482,"极   点",107,CHALK,serif_bold)
	var caption="E  X  T  R  E  M  U  M"
	mid(cx-198,first+233,396,caption,23,Color("dfdfe0"),numbers)
	for side in [-1.,1.]:
		line(cx+side*130,first+224,cx+side*176,first+224,fade(CHALK,.51))
		fill(cx+side*179-2,first+222,4.,4.,VERMILION)
	var yy=first+273.
	var options=front_items()
	var row_h=minf(53.,(h-96.-yy)/float(options.size()))
	for i in options.size():
		var item=options[i]
		var rect=Rect2(start,yy,finish-start,row_h-1.)
		var lit=page.is_empty() and confirm_text.is_empty() and hover==item[1]
		var y=rect.get_center().y
		var progress=kinetics.shine(item[1]) if kinetics.live and page=="" and confirm_text=="" else (1. if lit else .0)
		var lift=.0 if not kinetics.live or reduce else roundf(2.63*kinetics.pressure(item[1]))
		var advance=.0 if reduce else (1.-progress)*15.
		y+=lift
		if lit or progress>.0:
			var plate=rect.grow(-1.)
			plate.position+=Vector2(-advance,lift)
			slab(plate,brass_face,3.,fade(Color.WHITE,progress))
			brushed(plate.grow(-3.),.071*progress,false)
			line(start+3.-advance,yy+1.+lift,finish-3.-advance,yy+1.+lift,fade(Color("fff8e7"),progress),1.7)
			fill(start+1.-advance,yy+3.+lift,5.,row_h-7.,fade(VERMILION,progress))
			poly([Vector2(start+38-advance,y-5),Vector2(start+45-advance,y),Vector2(start+38-advance,y+5)],fade(INK,progress))
			if progress>.68:washer(finish-20.-advance,y,3.85,false)
		else:
			line(start+9.,rect.end.y,finish-9.,rect.end.y,fade(CHALK,.136))
			line(start,rect.end.y,start+8.,rect.end.y,fade(CHALK,.35))
			line(finish-8.,rect.end.y,finish,rect.end.y,fade(CHALK,.35))
		mid(cx-160,y+8,320,item[0],22,Color("e1e4ea").lerp(INK,smoothstep(.137,.631,progress)),serif_bold)
		hit(rect,item[1])
		yy+=row_h
	text(51,h-65,"回风镇    /    北站",15,ASH,-1,0,SANS)
	if hover=="settle:episodes" and page=="":right(w-49,h-65,756,"从东岸的灯火、山口的调令或封山前夕接手一座镇。",16,fade(IVORY,kinetics.shine(hover)))
	if hover=="settle:new" and page=="":right(w-49,h-65,756,"末班车已经开走。老站长在等你。",16,fade(IVORY,kinetics.shine(hover)))
	if hover=="pv:watch" and page=="":right(w-49,h-65,830,"听钟远航讲讲，太阳变暗以后，回风镇的人去了哪里。    01:52",16,IVORY)
	if hover=="tutorial" and page=="":right(w-49,h-65,655,"从接任镇长开始，学会调人、修路和供电。",16,IVORY)
	if not audio_title.is_empty():
		right(w-48,72,460,"正在播放    《"+audio_title+"》",16,fade(PAPER,.814))
	if title_fade<1.2 and not reduce:fill(0,0,w,h,fade(BLACK,1.-title_fade/1.2))

var levels:Dictionary={}
func header_metric(x:float,y:float,width:float,kind:String,label:String,value:String,secondary:String,cmd:String,hint:String,warn:=false) -> void:
	var lit=hover==cmd
	var r=Rect2(x,y+2,width-1,68)
	if lit:slab(r.grow(-1.5),iron_face,5.,Color(1.42,1.34,1.09))
	var at=x+width-1
	line(at,10,at,63,Color("050709"),2.8)
	line(at+1.6,12,at+1.6,61,Color("75788577"),.85)
	var bad=warn or (kind in ["coal","water","food"] and value=="0")
	var sign_col=DANGER if bad else GOLD if lit else PAPER
	var gauge=-1.
	var slot="parts" if kind=="gear" else kind
	if slot in levels:
		gauge=clampf(float(s.stock[slot])/maxi(1,levels[slot]),0.,1.)
		if not lesson:hint+="仓库最多能存 "+game.Words.amount(slot,levels[slot],false)+"。"
	elif slot=="power":
		gauge=float(s.set_power.size())/maxi(1,game.circuit_limit()) if game.circuit_limit()>0 else 0.
	elif slot=="people":gauge=s.trust*.01
	elif slot=="heat" and lesson:gauge=float(estimate.hot.received)/maxi(estimate.hot.demand,1)
	var ix=x+26.4
	etching(kind,Vector2(ix,32.),18.6,false,lit,Color(1.,.74,.61) if bad else Color(1.,.99,.95))
	var available=width-58.
	var value_font=numbers if value.replace(",","").is_valid_int() else sans_bold
	var fs=25 if value.is_valid_int() else 22
	while fs>16 and value_font.get_string_size(value,-1,-1,fs).x>available:fs-=1
	text(x+52,34,value,fs,sign_col,available+2,0,value_font)
	if secondary!="":
		var tint=FROST if secondary.begins_with("+") else Color("f2a477") if secondary.begins_with("−") else MUTE
		var size_pt=18
		while size_pt>13 and numbers.get_string_size(secondary,-1,-1,size_pt).x>available:size_pt-=1
		text(x+52,54,secondary,size_pt,tint,available+2.,0,numbers)
	else:text(x+52,54,label,14,IVORY if lit else ASH,available+3,0,SANS)
	if gauge>=0.:
		var start=x+10.
		var length=width-20.
		fill(start,61,length,3.8,Color("080a0c"))
		var tint=DANGER if bad else Color("9abfee") if slot=="water" else Color("d6c7ac")
		fill(start,61,length*gauge,2.4,tint)
		line(start,65,start+length,65,Color("73788188"),.75)
		for n in range(1,8):fill(start+length*n/8.,61,1.5,3,Color("0c0e10"))
	if bad:pilot_light(Vector2(x+41,16),3.,DANGER)
	hit(r,cmd,hint)

func thermometer(cx:float) -> void:
	var c=Vector2(cx,18.)
	var chart:Dictionary=host.lens.sample(self)
	var temp=chart.weather.temp
	var warning=temp<=-32 or chart.weather.storm>=.72
	var tone=Color("872913") if warning else Color("233857") if temp<0 else Color("68391e")
	for side in [-1.,1.]:
		var edge=cx+side*106.
		var outer=edge+side*15.
		var p=[Vector2(edge-side*28.,.0),Vector2(outer,.0),Vector2(outer,53.),Vector2(edge,80.),Vector2(edge-side*37.,86.)]
		poly(p,Color("1a1b20"))
		line_path(p+[p[0]],RAIL,1.36)
		washer(outer-side*8.,15.,4.1,false)
		washer(outer-side*8.,47.,4.1,false)
		for n in 3:
			var l=edge-side*1.+side*(2.8-n*3.)
			line(l,56.+n*5.,l-side*9.,56.+n*5.,Color("08090c"),2.35)
	mounted_dial(c,105.)
	for step in 49:
		var theta=.051+float(step)*(PI-.102)/48.
		var col=Color("994023") if step<10 else (SCALE_INK if step<32 else Color("1d4068"))
		notch(c,59. if step%4==0 else 63.,theta,8.65 if step%4==0 else 4.4,col,1.61 if step%4==0 else .84)
	ring_arc(c,57.,.223,PI-.223,Color("857866"),1.)
	var t=clampf((19.-temp)/78.,0.,1.)*(PI-.172)+.086
	var n=Vector2.from_angle(t)
	poly([c+n*52.,c+n*67.+n.orthogonal()*4.1,c+n*67.-n.orthogonal()*4.1],Color("be3e13"))
	var label=("+" if temp>0 else "")+str(temp)+"°"
	mid(cx-61,36,122,label,41,Color("191a1e"),numbers)
	var desc="暴风雪" if estimate.weather.storm>=.69 and temp<=0 else ("风雪" if temp<0 and estimate.weather.storm>.44 else "严寒" if temp< -20 else "霜冻" if temp<0 else "薄晴")
	if not host.lens.preview.is_empty():desc="预报"
	mid(cx-49,55,98,desc,15,tone,sans_bold)
	if warning:pilot_light(Vector2(cx,108.),4.1,DANGER)
	hit(Rect2(cx-100,0,200,121),"page:forecast","查看三天的天气和用热量" if lesson else "查看未来七天的天气和供给预报")

const INK_COLOR=Color("191b1e")
func draw_header() -> void:
	brush.draw_texture_rect(top_shade,Rect2(0,0,w,162),false,Color(1.,1.,1.,.84))
	var cx=w/2.0
	fill(0,0,w,81.,Color("101114"))
	brushed(Rect2(0,0,w,74.),.541)
	brush.draw_texture_rect(top_shade,Rect2(0,0,w,23.),false,Color(1.,1.,1.,.38))
	pipe_bar(0,0,w,3.1,false)
	pipe_bar(0,71.,w,6.6,false)
	line(0.,79.,w,79.,Color("080809"),3.15)
	for i in [-1.,1.]:
		for n in range(3):
			var z=cx+i*(126.+n*35.)
			fill(z,69,7,14,Color("131518"))
			pipe_bar(z+1,69,5.,13.,false)
	occupy(Rect2(0,0,w,83.))
	emboss(Rect2(12,15,42,43),false,hover=="pause")
	icon("menu",33,36,24,GOLD,1.8)
	hit(Rect2(10,8,47,56),"pause","暂停和存档　Esc")
	var calendar=estimate.calendar
	if not lesson:
		var midnight=s.turn%2==1 and s.live.minute>=360
		calendar=D.clock(mini(D.END-1,s.turn+int(midnight)))
	var cx1=66.
	var x=218.
	var header="第 %d 年 · %s季"%[calendar.year,D.SEASONS[calendar.q]]
	if lesson:header="冬季演练"
	text(cx1,28,header,17,IVORY,x-cx1-5.,0,serif_bold)
	var night=posmod(host.clock_minutes()+360,1440)>=1080 or posmod(host.clock_minutes()+360,1440)<360
	icon("night" if night else "sun",cx1+8,49,16,ICE if night else GOLD)
	text(cx1+25,55,"%02d 日"%calendar.day,15,ASH,58.)
	text(cx1+77,56,host.dial(),20,IVORY,66.,0,numbers)
	bar(cx1,62,138.,fposmod(float(host.clock_minutes()),1440.)/1440.,ICE if night else GOLD,2.2)
	line(x-9,11,x-9,63,BLACK,2.)
	if pause_state:ignition(Rect2(x,14,39,44),hover=="toggle")
	else:emboss(Rect2(x,14,39,44),false,hover=="toggle")
	icon("play" if pause_state else "pause",x+19.5,36.,22,INK if pause_state else GOLD,2.21)
	hit(Rect2(x,10,39,54),"toggle",("继续" if pause_state else "暂停")+"    "+host.keyname("toggle"))
	x+=46.
	fill(x-2.,14.,202.,44.,Color("0c0e10"))
	for k in [0,1,4,8,16,48]:
		var rect=Rect2(x,16,33,40)
		var id="speed:"+str(k)
		var active=speed==k and not pause_state and host.following<0
		if active or hover==id:
			slab(rect,iron_face,2.,Color(1.44,1.31,1.09))
			line(x+3,54,x+30,54,GOLD if active else EDGE,2.)
		mid(x,42,33,"慢" if k==0 else str(k)+"×",15 if k>=10 or k==0 else 16,GOLD if active else PAPER,SANS if k==0 else numbers)
		hit(rect,id,("慢速观察" if k==0 else "以 "+str(k)+" 倍速运行")+"    "+host.keyname(id))
		x+=34
	x+=7.
	var step_w=(cx-122.-x)/2.
	var v=s.stock
	stock_gauge(x,step_w,"coal",v.coal<10)
	var electric="%d / %d"%[s.set_power.size() if lesson else s.grid.size(),game.circuit_limit()]
	header_metric(x+step_w,2,step_w,"power","电路",electric,"","inspect:grid","去变电房选择送电线路",false)
	var right_x=cx+122.
	var step=(w-9.-right_x)/5.0
	stock_gauge(right_x,step,"water",estimate.water_gap>0)
	if not lesson:
		stock_gauge(right_x+step,step,"food",estimate.food_gap>0)
		stock_gauge(right_x+2*step,step,"steel")
	else:
		var hot=host.lens.sample(self).hot
		header_metric(right_x+step,2,step,"heat","供暖" if host.lens.preview.is_empty() else "预计供暖","%d / %d"%[hot.received,hot.demand],"","heat","西口街收到的暖气和需要的暖气",hot.gap>0)
		header_metric(right_x+2*step,2,step,"rail","煤车","停靠" if s.notes.accepted else ("驶过" if s.turn>=2 else "明早"),"","inspect:north","第一夜接通站灯，天亮时可卸下 4 份煤")
	stock_gauge(right_x+3*step,step,"parts")
	header_metric(right_x+4*step,2,step,"people","居民" if lesson else "公信 "+str(s.trust),"%d"%s.resident_total,"","register","镇内人数，不含在途和已经搬进地下城的人。下方显示公信。",s.trust<25)
	thermometer(cx)

static func signed_count(delta:int)->String:
	return ("+" if delta>0 else "")+preload("res://data/wording.gd").digits(delta)

func stock_gauge(x:float,width:float,id:String,warn:=false):
	var Wds=preload("res://data/wording.gd")
	var count=s.stock[id]
	var label="煤炭" if id=="coal" else Wds.NAMES[id]
	var value=str(count) if count<10000 else Wds.digits(count)
	var gauge="gear" if id=="parts" else id
	var hint="现有 "+Wds.amount(id,count)+"。"
	var secondary=""
	if not lesson:
		var delta=count-s.live.get("entries",{}).get("before",s.stock)[id]
		secondary=signed_count(delta)
		hint+=("本班库存没有变化。" if delta==0 else "比交班时"+("多 " if delta>0 else "少 ")+Wds.amount(id,delta,false)+"。")
		if hover=="stock:"+id:
			var io=game.Book.balance(game.Book.now(s),id)
			hint+="本班存入 "+Wds.amount(id,io.x,false)+"，支出和损失共 "+Wds.amount(id,io.y,false)+"。点开可看明细和预报。"
	else:
		secondary=signed_count(estimate.get("next",s.stock).get(id,count)-count)
		hint+="下方是交班时预计的增减，点开查看演练安排。"
	header_metric(x,2,width,gauge,label,value,secondary,"stock:"+id,hint,warn)

func gain(v:int) -> String:
	return preload("res://data/wording.gd").flow(v)

func draw_target() -> void:
	var x=24.
	var y=96.
	var width=352.
	if layer!="":return
	if not host.prefs.hints and not lesson and s.tracking<0 and s.services.get("pin","")=="" and game.urgent_problem().is_empty():
		research.sidebar(self,x,y,width)
		return
	var z=y
	if lesson:
		var winter_hint=survey.reason(self)
		var area=Rect2(x,y,width,209.)
		metal(area,Color("0d0e13ef"),Color("706f73"),5.)
		brushed(area.grow(-4.),.218)
		fill(x+1,y+9,3.5,38,VERMILION)
		line(x+14,y+47,x+width-15,y+47,fade(BRASS,0.68))
		icon("flag",x+24,y+25,19,BRIGHT)
		text(x+44,y+31,clip_str(winter_hint[0],width-110,20,serif_bold),20,IVORY,-1,0,serif_bold)
		prose(x+18,y+76,width-36,winter_hint[1],17,PAPER,25,4)
		button(x+15,area.end.y-51,width-30,37,winter_hint[2],winter_hint[3],2,"go")
		occupy(area)
		z=area.end.y+11
	else:z=missions.sidebar(self,x,y,width)
	if s.construction.size()>0:
		for item in s.construction.slice(0,2):
			if z+45.>h-151.:break
			var r=Rect2(x,z,width,43.)
			var cmd="page:works"
			metal(r,Color("15161beb"),SEAM,4.)
			text(x+14,z+26,item.title,16,PAPER,width-112)
			right(x+width-11,z+26,161,game.expected_finish(item),15,GOLD)
			bar(x+11,z+35,width-22,game.work_ratio(item),GOLD,3.)
			hit(r,cmd,"检查工单和空闲工程队")
			z+=47
	if not lesson:research.sidebar(self,x,z,width)

func draw_dock() -> void:
	brush.draw_texture_rect(bottom_shade,Rect2(0,h-161,w,161),false,Color(1,1,1,0.78))
	var row=[
		["build","建设","page:build","建设与修缮"],
		["people","劳动力","page:crew","调配各处人手"],
		["science","科研","page:tech","技术试点和分院"],
		["law","公议厅","page:council","讨论和表决法案"],
		["world","区域","page:region","考察、谈判与管辖"],
		["people","人口","register","街区、劳动力和北站安置"],
		["heat","供给","page:supply","收入、消耗和缺口"],
		["flag","目标","page:goals","查看三条胜利路线"]
	]
	if lesson:
		row=[["power","电路","inspect:grid","分配支线"],["work","派工","page:lesson","交代工程队做什么"],["heat","热网","heat","显示西口街热网"],["book","居民","register","暖房证"],["clock","回放","page:history","查看这三天的记录"]]
	var width=clampf((w-646.)/row.size(),94.,128.)
	var len=width*row.size()
	var x=(w-len)/2.
	emboss(Rect2(x-14,h-76,len+28,92),false,false,11.)
	brushed(Rect2(x-10.,h-69.,len+20.,66.),.548)
	pipe_bar(x-8,h-74,len+16,5.7,false)
	pipe_bar(x-11,h-66,len+22,3.7,false)
	occupy(Rect2(x-15,h-98,len+30,98))
	for i in row.size():
		var item=row[i]
		var px=x+i*width
		var active=hover==item[2] or page==item[2].get_slice(":",1) and page!="" or item[2]=="heat" and layer=="heat"
		var c=SUN if active else PAPER
		if active:
			brush.draw_texture_rect(glare,Rect2(px,h-85,width,92),false,Color(.95,.63,.28,.37))
			line(px+8,h-3,px+width-8,h-3,GOLD,3)
		if i>0:
			line(px,h-61,px,h-6,BLACK,2.)
			line(px+1,h-55,px+1,h-7,Color("7477846f"))
			washer(px,h-37,3.55,false)
		etching(item[0],Vector2(px+width*.5,h-63-(3. if active else 0.)),29. if active else 27.,true,active)
		mid(px,h-12,width,item[1],18,c,serif_bold)
		hit(Rect2(px,h-92,width,92),item[2],item[3]+"    "+host.keyname(item[2]))
	var lay=Rect2(20,h-83,x-55,61)
	emboss(lay,false,false,8.)
	var col=[["heat","热网","heat"],["wind","风场","wind"],["ice","气温","temp"],["mark","定位","tags"]]
	for i in col.size():
		var p=col[i]
		var rw=lay.size.x/col.size()
		var mx=lay.position.x+i*rw
		var cmd="layer:"+p[2]
		var lit=hover==cmd or layer==p[2]
		if lit: fill(mx+3,h-79,rw-6,52,Color("bd9b6633"))
		icon(p[0],mx+rw*0.5,h-63,22,GOLD if lit else ASH)
		mid(mx,h-31,rw,p[1],14,GOLD if lit else ASH)
		hit(Rect2(mx,h-81,rw,57),cmd,("看每条街能送到多少暖气    "+host.keyname("heat") if p[2]=="heat" else "查看气流方向和风速" if p[2]=="wind" else "查看室外气温" if p[2]=="temp" else "查看建筑名称"))
	var sx=x+len+32
	var count=w-sx-23
	var road_button="page:lesson" if lesson else "roads"
	var caption="供电与派工" if lesson else "修建道路"
	var icon_name="power" if lesson else "build"
	if not host.lens.preview.is_empty():
		road_button="mapview:heat" if layer!="heat" else "mapview:temp"
		caption="预估住宅供暖" if layer!="heat" else "看室外气温"
		icon_name="heat" if layer!="heat" else "ice"
	elif lesson and page=="lesson":
		road_button="mapview:heat"
		caption="查看住宅供暖" if layer!="heat" else "看完整热网"
		icon_name="heat"
	elif lesson and pause_state:
		var task=game.coach()[2]
		if task!="toggle":
			caption=game.task_label(task)
			icon_name="work" if task.begins_with("do:order:") else "power"
	if not lesson and host.lens.preview.is_empty():
		var need=game.urgent_problem()
		if not need.is_empty():
			road_button="relief:"+need.kind
			icon_name="alert"
			caption="组织救济"
	ignition(Rect2(sx,h-83,count,59),hover==road_button)
	icon(icon_name,sx+32,h-53.,26.,INK,2.4)
	mid(sx+29,h-46,count-38,caption,19,INK,serif_bold)
	for px in [sx+10,w-35]:washer(px,h-53.,3.3)
	var prompt="选择道路两端    "+host.keyname("roads") if road_button=="roads" else "查看撤离时间和救济办法"
	if lesson:prompt="在地图上看西口街的送热量" if road_button=="mapview:heat" else "安排工程队，给水泵、机床和站灯送电"
	if not host.lens.preview.is_empty():prompt="保持预报时间，切换查看的项目。"
	hit(Rect2(sx,h-83,count,59),road_button,prompt)
	if not lesson and page=="":
		text(23,h-100,"待命 %d 人    /    空闲工程队 %d 组    /    可用车次 %d 个"%[maxi(0,game.max_teams()-game.team_total())*10,game.free_crew(),s.rail],16,IVORY)
	if page=="":
		var pace="跟随" if host.following>=0 else "慢速" if speed==0 else str(speed)+"×"
		right(w-27,h-102,290,"已暂停    "+host.keyname("toggle") if pause_state else pace+"    "+host.keyname("toggle")+" 暂停",16,IVORY)

func pin(id:String,caption:String,color:Color,hint:="",command:="",dy:=0.,small:=false) -> void:
	var pt=world.locate(id)
	pt.y=6.3 if id.begins_with("site_") else P.PLACES[id][5]
	if world.cam.is_position_behind(pt):return
	var p=world.cam.unproject_position(pt)
	var box_w=maxf(43,SANS.get_string_size(caption,-1,-1,16).x+23.)
	if small: box_w=52.
	var r=Rect2(p.x-box_w*0.5,p.y-36+dy,box_w,30.)
	if r.position.x<9 or r.end.x>w-8 or r.position.y<81 or r.end.y>h-114: return
	if page=="crew" and r.end.x>w-591.:return
	var cmd=command if command!="" else "inspect:"+id
	var lit=cmd==hover
	line(p.x,p.y+dy-8,p.x,p.y+dy+6,color,1.6)
	diamond(p.x,p.y+dy+6,3.51,color)
	metal(r,fade(color.darkened(0.55) if lit else BLACK,0.90),color,5.)
	mid(r.position.x,r.position.y+21,box_w,caption,16,IVORY if lit else color)
	hit(r,cmd,hint)

func path_line(points:Array,col:Color,running:=true) -> void:
	var last=null
	for coords in points:
		var v=Vector3(coords[0],coords[1],coords[2])
		if world.cam.is_position_behind(v):
			last=null
			continue
		var pos=world.cam.unproject_position(v)
		if last!=null:
			brush.draw_line(last,pos,Color("000000b2"),7.,true)
			brush.draw_line(last,pos,col,3.1,true)
			var dist=pos.distance_to(last)
			if dist>10 and dist<3200. and running:
				for j in range(ceili(dist/58.)):
					var d=fposmod(j*58.+(12. if reduce else time*24.),dist)
					var at=last.lerp(pos,d/dist)
					brush.draw_circle(at,2.61,IVORY)
		last=pos

func map_layer() -> void:
	if place_kind!="":
		if active_lot>=0:draw_branch(active_lot,place_kind,s.services.next_link,true)
		for i in V.SITES.size():
			if s.budget.has(str(i)) or s.construction.any(func(a):return a.site==i): continue
			var pos=V.site(i)
			if world.cam.is_position_behind(pos): continue
			var points=[]
			for off in [Vector3(-6,0.38,-5),Vector3(6,0.38,-5),Vector3(6,0.38,5),Vector3(-6,0.38,5)]:
				var corner=pos+off
				var depth=(corner-world.cam.global_position).dot(-world.cam.global_basis.z)
				if depth<maxf(0.5,world.cam.near):break
				var px=world.cam.unproject_position(corner)
				if not px.is_finite():break
				points.append(px)
			# During an orbit, a plot may straddle the projection plane.
			# Its four corners form a drawable footprint only on one side of it.
			if points.size()!=4:continue
			var twice_area=absf((points[2]-points[0]).cross(points[3]-points[1]))
			if twice_area<2.0:continue
			var bounds=Rect2(points[0],Vector2.ZERO)
			for px in points:bounds=bounds.expand(px)
			if not bounds.intersects(Rect2(Vector2.ZERO,size)):continue
			var lit=i==site_at or i==active_lot
			poly(points,fade(GOLD if lit else ICE,0.24 if lit else 0.1))
			points.append(points[0])
			line_path(points,GOLD if lit else ICE,1.47)
			pin("site_"+str(i),"%02d"%(i+1),GOLD if lit else ICE,game.plot_bonus(i),"lot:"+str(i),31.,true)
		return
	var hot=estimate.hot
	if layer in host.lens.MODES:
		survey.draw(self)
		return
	elif layer=="tags":
		survey.labels.clear()
		survey.labels.append(Rect2(21.,96.,353.,76.))
		survey.labels.append(Rect2(w*.5-104.,0.,208.,129.))
		if host.prefs.captions!=0 and not host.speech.active.is_empty():survey.labels.append(Rect2(w-620.,85.,620.,108.))
		for id in ["north","boiler","west","old","east","grid","pump","farm","school","hall","mill","coal","lab","clinic","gate","store","pipe","signal","house"]:
			survey.marker(self,id,P.title(id),GOLD,"查看"+P.title(id))
		for key in s.budget:
			var title=game.place_title("site_"+key)
			survey.marker(self,"site_"+key,title,ICE,"查看"+title)
	else:
		if selected!="" and (P.PLACES.has(selected) or selected.begins_with("site_")):
			var title=P.title(selected)
			if selected.begins_with("site_"):
				var ix=selected.trim_prefix("site_")
				title=D.PLANTS[s.budget[ix]][0] if ix in s.budget else "地块  "+str(int(ix)+1)
			pin(selected,title,GOLD)
		if not lesson and layer not in ["people","lanes"]:
			if hot.gap>0:
				var j=hot.short.find(hot.short.max())
				pin(D.ZONES[j],"缺热 "+str(hot.short[j]),DANGER)
			if estimate.food_gap>0: pin("farm","口粮短缺",DANGER)
			if estimate.water_gap>0: pin("pump","净水短缺",DANGER)
			if page=="" and s.turn<35 and host.prefs.hints and not host.tutor.active(host) and host.following<0:
				for id in ["grid","pump","north","boiler"]:
					if id!=selected: pin(id,P.title(id),GOLD if id==game.objective()[1] else ASH)
		elif lesson and page=="":
			for id in ["north","pipe","grid","boiler","pump","mill"]:pin(id,P.title(id),GOLD)
	if layer=="tags":
		var legend=Rect2(24,99,345,69)
		metal(legend,fade(DARK,0.95),BRASS,5.)
		text(39,128,"地标索引    点名称查看建筑",17,GOLD)
		text(39,151,"再点「定位」或按 Esc 收起",15,ASH)
		hit(legend,"layer:tags")

func notice_card() -> void:
	if s.headlines.size()==0 or page!="" or layer!="" or (not lesson and missions.urgent!=""): return
	var recent=s.headlines[0]
	if s.turn-recent[0]>92 or recent[0]<stamp or (status_left>0 and recent[1]==status_msg):return
	var span=352.
	var count=mini(4,lines_for(recent[1],span-38.,16).size())
	var r=Rect2(w-span-24.,96.,span,53.+count*22.)
	metal(r,Color("121318e9"),BRASS,6)
	icon("mail",w-341,120,21,GOLD)
	text(w-319,125,"刚收到的电报",16,GOLD)
	prose(r.position.x+15.,151,span-34.,recent[1],16,PAPER,22,4)
	hit(r,"notice","定位到这份电报提到的地点")
	button(w-59,102,28,27,"","dismiss",4,"close","归档")

func toast() -> void:
	if status_left<=0.01 or status_msg=="": return
	if not status_error and page in ["build","works","mine"] and host.prefs.captions!=0 and not host.speech.active.is_empty():return
	var pt=18
	var width=clampf(SANS.get_string_size(status_msg,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x+68,232.,795.)
	var x=(w-width)*0.5
	var y=h-173.
	if not host.lens.preview.is_empty():y=h-298.
	if host.routes.active or place_kind!="":y=h-247.
	if page!="" and blocked: y=h-57.
	var col=DANGER if status_error else GOLD
	metal(Rect2(x,y,width,43),Color("111316f9"),col,8.)
	icon("alert" if status_error else "check",x+22,y+21,19,col)
	mid(x+27,y+28,width-32,clip_str(status_msg,width-53,pt),pt,IVORY)
func draw_branch(site:int,id:String,zone:int,pending:=false) -> void:
	if site<0 or site>=V.SITES.size(): return
	var link=game.Link.estimate(site,id,zone)
	var last:Variant=null
	for i in 5:
		var world_pt=Vector3(link.via[i].x,0.82,link.via[i].y)
		if world.cam.is_position_behind(world_pt):continue
		var p=world.cam.unproject_position(world_pt)
		var color=game.Link.COLORS[link.zone]
		if last!=null and p.distance_to(last)>0.2:
			brush.draw_line(last,p,fade(BLACK,0.49),5.2 if pending else 3.1,true)
			brush.draw_dashed_line(last,p,fade(color,1.0 if pending else 0.72),3.5 if pending else 1.75,7.,true)
		if i==0:diamond(p.x,p.y,5.43,color)
		last=p
