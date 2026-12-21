extends "res://ui/metalworks.gd"
const R=preload("res://camp/rules.gd")
const WEATHER=Color("b2d6f8")
const HONEY=Color("f2ba76")
const APRICOT=Color("f9dab2")
const BOARD=Color("141820f4")
const GREY=Color("919da9")
const NIGHT=Color("0b0f16ed")
const SEAL=Color("d9854f")
var a
var s
var g
var view
var panels=[]
var caption_zones=[]
var pins={}

func connect_session(session):
	a=session
	view=a.world
	g=a.game
	s=g.s

func type_mark(id:String,center:Vector2,radius:float,col:Color):
	if id=="timber":
		var s1=radius/15.
		for i in 3:
			var x=center.x+((i-1)*8)*s1
			var y=center.y+abs(i-1)*3.*s1
			var p=Vector2(x,y)+Vector2(1.7,4.)*s1
			var ends=p+Vector2(-5,-13)*s1
			brush.draw_line(ends-Vector2(2.,0)*s1,p-Vector2(2.,0)*s1,col,3.6*s1,true)
			brush.draw_line(ends+Vector2(1.,0)*s1,p+Vector2(1.,0)*s1,col.darkened(.25),2.1*s1,true)
			brush.draw_circle(p,3.1*s1,Color("382c29"),true,-1.,true)
			brush.draw_circle(p,2.55*s1,col,false,1.36*s1,true)
	elif id=="pipe":
		var k=radius/13.
		var pts=PackedVector2Array([Vector2(-11,-5),Vector2(-3,-5),Vector2(-3,5),Vector2(11,5)])
		for j in pts.size():pts[j]=center+pts[j]*k
		brush.draw_polyline(pts,col,5.*k,true)
		for x in [-9.,7.]:
			var y=-5 if x<0 else 5
			brush.draw_line(center+Vector2(x,y-5)*k,center+Vector2(x,y+5)*k,col,1.84*k,true)
	elif id=="road":
		var st=radius/14.
		for j in 6:
			var yy=center.y+(-10.+4.*j)*st
			line(center.x-(5.+j)*st,yy,center.x+(5.+j)*st,yy,col,st*2.)
		for i in [-1.,1.]:
			line(center.x+i*4.*st,center.y-12.*st,center.x+i*8.*st,center.y+12.*st,col,1.31*st)
	elif id=="zone":
		var d=radius*.77
		var l=radius*.49
		for sign_x in [-1.,1.]:
			for sign_y in [-1.,1.]:
				var p=center+Vector2(d*sign_x,d*sign_y)
				brush.draw_line(p,p-Vector2(sign_x*l,0),col,2.,true)
				brush.draw_line(p,p-Vector2(0,sign_y*l),col,2.,true)
		icon("work",center.x,center.y,radius*1.12,col)
	elif id=="house":
		for dx in [-1.,1.]:
			brush.draw_line(center-Vector2(0,radius*.75),center+Vector2(dx*.86,-.04)*radius,col,2.25,true)
			brush.draw_line(center+Vector2(dx*.61,-.18)*radius,center+Vector2(dx*.61,.68)*radius,col,2.1,true)
		brush.draw_line(center+Vector2(-.61,.68)*radius,center+Vector2(.61,.68)*radius,col,2.,true)
		brush.draw_rect(Rect2(center.x-.13*radius,center.y+.03*radius,.26*radius,.68*radius),col)
	else:icon(id,center.x,center.y,1.45*radius,col,1.72)

func medallion(kind:String,c:Vector2,size:float,lit:=false):
	if kind in STORE_MARKS:etching(kind,c,size,false,lit)
	else:
		brush.draw_circle(c,size+2.,Color("080a0c"),true,-1.,true)
		brush.draw_circle(c,size,Color("31323b"),true,-1.,true)
		brush.draw_circle(c,size,BRASS,false,1.6,true)
		brush.draw_circle(c,size-2.,EDGE,false,.8,true)
		type_mark(kind,c,size*.76,IVORY if lit else Color("d9bc92"))

func brass_panel(r:Rect2,dense:=false,selected:=false):
	occupy(r)
	panels.append(r)
	metal(r,Color("151920fb") if dense else BOARD,HONEY if selected else Color("7c756a"),6.,true)
	brushed(r.grow(-2.),.116)
	line(r.position.x+11.,r.position.y+2.,r.end.x-10.,r.position.y+2.,Color("ddd3c32e"),.92)
	for x in [r.position.x+7,r.end.x-7]:
		for y in [r.position.y+7,r.end.y-7]:washer(x,y,2.06,false)

func pill(x:float,y:float,width:float,height:float,cmd:String,caption:String,selected:bool,note:="",disabled:=false,pt:=16):
	if not kinetics.reduced and not disabled:y+=roundf(2.*kinetics.pressure(cmd))
	var r=Rect2(x,y,width,height)
	var hot=hover==cmd and not disabled
	var value=kinetics.approach("tab/"+cmd,1. if selected else .0,21.)
	var shine=kinetics.shine(cmd) if not disabled else .0
	var cu=Color("191c22ec").lerp(Color("3d4149"),shine)
	metal(r,cu.lerp(Color("c9945d"),value),SEAM.lerp(HONEY,maxf(shine,value)),4.)
	if value>.026:
		var span=(width-13.)*.5*value
		line(x+width*.5-span,y+3.,x+width*.5+span,y+3.,fade(IVORY,.57*value),1.18)
	var face=sans_bold if selected else SANS
	while pt>11 and face.get_string_size(caption,-1,-1,pt).x>width-10:pt-=1
	mid(x+2,y+height*.5+pt*.36,width-4.,caption,pt,(MUTE if disabled else IVORY).lerp(INK,smoothstep(.14,.821,value)),face)
	hit(r,cmd,note,disabled)

func top_metric(x:float,width:float,key:String):
	var command="goods:"+key
	var label=s.store[key]
	var change=label-s.start[key]
	var shortage=false
	if key in ["food","water","coal"]:
		shortage=label<maxi(1,ceili(g.need_per_hour(key)*2.))
	var lit=hover==command
	var action=kinetics.shine(command)
	var state=kinetics.flip("stock/"+key,label,.388)
	var spark=pow(1.-state.t,1.917)
	var flash=FROST if label>=state.old else DANGER
	if action>.01:fill(x+2.,4.,width-4.,53.,fade(Color("6b5e52"),.277*action))
	if spark>.01:
		var pos=x+width*.5
		var half=(width-11.)*.5*(1.-spark)
		line(pos-half,56.,pos+half,56.,fade(flash,spark),1.27)
		fill(x+4.,6.,width-9.,49.,fade(flash,.072*spark))
	var cx=x+width*.5
	var area=Rect2(x,1.,width,59.)
	var mark=R.ICONS[key]
	var delta=R.format_change(change)
	var figure=preload("res://data/wording.gd").digits(label)
	var size=25
	var maxw=width-54.
	while size>16 and numbers.get_string_size(figure,-1,-1,size).x>maxw:size-=1
	var offset=clampf((width-98.)*.33,0.,22.)
	var lift=0. if kinetics.reduced else -spark*1.686+1.87*kinetics.pressure(command)-1.06*action
	medallion(mark,Vector2(x+25.+offset,31.+lift),18.1,lit)
	var col=FROST if change>0 else DANGER if change<0 else GREY
	ticking(key,x+50.+offset,30.,figure,size,DANGER if shortage else IVORY,maxw,0,numbers,1. if label>=state.old else -1.,flash)
	ticking("delta:"+key,x+51.+offset,50.,delta,17,col,maxw,0,numbers,1. if label>=state.old else -1.,flash)
	if shortage:pilot_light(Vector2(x+40+offset,13),3.,DANGER)
	elif not g.room_for(key):pilot_light(Vector2(x+40+offset,13),3.,HONEY)
	line(x+width-1,8.,x+width-1,54.,Color("06070a"),2.)
	line(x+width,8.,x+width,54.,Color("a8b3c62f"),1.)
	var note=""
	if lit:
		var flow=0
		for n in s.book[key].values():flow+=maxi(0,n)
		var reserved=0
		if key=="food":
			for line_name in ["封山留粮","拨入封山储备"]:reserved+=maxi(0,-s.book[key].get(line_name,0))
		note=R.amount(key,label)+"。从早晨 6 点起，收到 %d %s，领用 %d %s。"%[flow,R.UNITS[key],flow-change-reserved,R.UNITS[key]]
		if reserved:note+="另有 %d 份封存备用。"%reserved
		if g.cargo_on_road(key):note+="还有 "+R.amount(key,g.cargo_on_road(key))+" 在路上。"
		note+="最多能存 "+R.amount(key,g.capacity(key))+"。"
		if g.pending_for(key)>0:note+="北站还有 "+R.amount(key,g.pending_for(key))+" 等着卸货。"
		note+="点开看收支和库位。"
	hit(area,command,note)

func top_strip():
	brush.draw_texture_rect(top_shade,Rect2(0,0,w,129),false,Color(1.,1.,1.,.6))
	fill(0,0,w,63.,Color("11151df9"))
	brushed(Rect2(0.,0.,w,63.),.369)
	pipe_bar(0,0,w,2.9,false)
	pipe_bar(0,59.,w,5.3,false)
	occupy(Rect2(0,0,w,65.))
	emboss(Rect2(13,11,41,40),false,hover=="menu")
	icon("menu",33.,31.,22.,GOLD)
	hit(Rect2(7,5.,55.,52.),"menu","暂停、存档和设置　Esc")
	var sunrise=g.is_day()
	var tide=kinetics.flip("shift",sunrise,.546)
	var wave=sin(tide.t*PI)
	var radius=22. if kinetics.reduced else 22.-wave*4.
	var clock_ink=BRIGHT if sunrise else FROST
	icon("sun" if sunrise else "night",78,29,radius,clock_ink)
	var day_fraction=posmod(s.time-360,720)/720.
	brush.draw_arc(Vector2(78.,29.),15.,-PI*.5,-PI*.5+TAU*maxf(.002,day_fraction),32,fade(clock_ink,.541),1.21,true)
	text(97.,25.,R.year_short(s.time),14,ASH,95.,0,serif_bold)
	text(96.,48.,R.clock(s.time),23,IVORY,100.,0,numbers)
	hit(Rect2(63,7,101,51),"weather","最后一班已在春末 06:00 交接，点击查看当时的天气。" if s.ended and g.c.shift>=R.D.END else "日期在午夜变更。每天早晚 6 点交班，凌晨仍属前一晚的夜班。点击看天气。")
	var x=173.
	if s.ended:
		button(x,11.,121.,40.,"交接总表","desk:handover",2,"people","查看四个岗位、各地人口和收支。",false,15)
		button(x+128.,11.,121.,40.,"逐班账目","desk:records:supply",4,"book","核对每班的水、口粮、供暖和库存。",false,15)
		x+=257.
	else:
		var braking=kinetics.flip("brake",a.speed==0,.247)
		var jolted=.0 if kinetics.reduced else 2.32*kinetics.pressure("toggle")+2.61*sin(braking.t*PI)
		var clockbtn=Rect2(x,11.+roundf(jolted),39,40)
		if a.speed==0:ignition(clockbtn,hover=="toggle")
		else:emboss(clockbtn,false,hover=="toggle")
		icon("play" if a.speed==0 else "pause",x+19.,31.+roundf(jolted),21.,INK if a.speed==0 else GOLD)
		hit(clockbtn.grow(3.),"toggle",("继续" if a.speed==0 else "暂停")+"　"+a.key("toggle"))
		x+=46.
		var notch=kinetics.approach("lever",.0 if a.speed<=1. else 1. if a.speed<=4. else 2. if a.speed<=8. else 3.,17.9)
		var running=kinetics.approach("pace",1. if a.speed>0 else .0,22.)
		if running>.007:
			var loc=x+notch*35.
			fill(loc,14,34,35,fade(Color("59412a"),running*.581))
			line(loc+1.,48.,loc+33.,48.,fade(HONEY,running),2.22)
		for rate in [1,4,8,16]:
			var cmd="speed:"+str(rate)
			var selected=rate==a.speed or (a.speed==.5 and rate==1) or (a.speed==48 and rate==16)
			var rate_label=("½" if a.speed==.5 and rate==1 else "48" if a.speed==48 and rate==16 else str(rate))+"×"
			var r=Rect2(x,14,34,35)
			var over=kinetics.shine(cmd)
			if over>.0:fill(x,14,34,35,fade(Color("615349"),over*.591))
			var lift=.0 if kinetics.reduced else roundf(2.*kinetics.pressure(cmd))
			mid(x,37.+lift,34,rate_label,17 if rate<10 else 15,HONEY if selected else PAPER,numbers)
			hit(r,cmd,("当前 48 倍，点击降到 16 倍。" if rate==16 and a.speed==48 else str(rate)+" 倍速    "+a.key(cmd))+"    在这里滚动滚轮换挡，最快 48 倍。")
			x+=35.
		if s.complete:
			var unit="按天" if g.c.long_mode else "按小时"
			var help="当前按天计时。1 倍速下一天用 24 秒。点击切换到按小时。" if g.c.long_mode else "当前按小时计时。1 倍速下一天用 8 分钟。点击改为按天，一天用 24 秒。"
			pill(x+4.,12.,63.,38.,"long",unit,g.c.long_mode,help,s.ended,15)
			x+=71.
	var cx=w*.5
	var gap=86.
	var left=(cx-gap-x-5.)/3.
	for i in 3:top_metric(x+5.+left*i,left,["coal","timber","iron"][i])
	var right=(cx-gap-8.)/5.
	for i in 3:top_metric(cx+gap+right*i,right,["parts","water","food"][i])
	for i in 2:
		var px=cx+gap+right*(3+i)
		var cmd=["staff","population"][i]
		if s.ended and i==0:cmd="desk:mentors"
		var c=Vector2(px+30,31)
		medallion("work" if i==0 else "people",c,19.,hover==cmd)
		var amount="%d/%d"%[maxi(0,g.on_duty-g.at_rest),g.on_duty] if i==0 else str(s.population)
		var aux=("%d"%s.sick) if i==1 else str(g.at_rest)
		ticking(cmd,px+55,30.,amount,23,IVORY,right-57,0,numbers)
		icon("health" if i==1 else "clock",px+62.,44.,13.,DANGER if i==1 and s.sick else MUTE)
		ticking(cmd+"/idle",px+75,51.,aux,16,DANGER if i==1 and s.sick else FROST,right-77,0,numbers)
		line(px+right-1,8.,px+right-1,54.,BLACK,1.88)
		var why="此刻派出 %d 人，当班 %d 人。还有 %d 人待命。点开安排优先级。"%[maxi(0,g.on_duty-g.at_rest),g.on_duty,g.at_rest] if i==0 else "回风镇有 %d 人，%d 人生病。%d 人能睡在暖和的屋里。"%[s.population,s.sick,g.warm_count]
		if i==0 and s.ended:why="交班时当班 %d 人，其中 %d 人待命。点开查接班人。"%[g.on_duty,g.at_rest]
		hit(Rect2(px,4,right,54),cmd,why)
	mounted_dial(Vector2(cx,11),82.)
	var temp=roundi(g.temperature)
	for i in 29:
		var u=Vector2.from_angle(.19+float(i)/28.*(PI-.38))
		var pos=Vector2(cx,11.)
		brush.draw_line(pos+u*45.,pos+u*(51. if i%4==0 else 48.),Color("a35229") if i<13 else Color("3b5771"),1.41,true)
	var axis=Vector2.from_angle(clampf((18.-kinetics.approach("temperature",g.temperature,8.69))/73.,.08,.94)*PI)
	var pos=Vector2(cx,11.)+axis*47.
	brush.draw_line(Vector2(cx,11.)+axis*40.,Vector2(cx,11.)+axis*53.,Color("934424"),2.43,true)
	brush.draw_circle(pos,3.23,Color("82371d"),true,-1.,true)
	mid(cx-44.,33.,88.,R.format_change(temp)+"°",32,INK,numbers)
	hit(Rect2(cx-79.,0.,158.,91.),"weather","现在 %d °C，点开看未来一天的天气。"%temp)
	occupy(Rect2(cx-80.,0.,160.,91.))

func bottom_dock():
	var actions=[["zone","工作区","zone","page:crew","按住左键，框选要收集的物资。"],["build","建设","build","page:build","在谷地选择空地，盖房或修复工厂。"],
		["road","铺路","roads","roads","铺木板路，让工人更快把物资送回北站。"],["pipe","暖管","pipes","page:tech","从北站的铜接头接到屋门前。"],
		["people","人手","staff","register","查看工作区、工地与锁定岗位。"],["world","地区图","trips","page:region","打开地区图，派人探路、修货线，联系远方的聚落。"]]
	if s.ended:
		actions=[["book","历年冬季","desk:records:winters","","查看每个冬天的最低温和供给最吃紧的一班。"],
			["world","考察记录","desk:records:journeys","","核对去过的地方、行程和带回来的物资。"],
			["letter","落户回执","desk:records:trains","","核对各批乘客的出发地、人数和抵达时间。"],
			["heat","热网","desk:warmth","","查各栋建筑领到的暖券。"],
			["people","居民","population","page:council","查看交班时的人口和出勤。"],
			["flag","地区图","trips","page:region","查看各聚落、公所与地下城。"]]
	brush.draw_texture_rect(bottom_shade,Rect2(0,h-146,w,146),false,Color(1.,1.,1.,.65))
	var width=minf(120.,(w-621.)/6.)
	var left=roundf((w-6.*width)*.5)
	var top=h-77.
	emboss(Rect2(left-14,top,6.*width+28.,88.),false,false,8.)
	brushed(Rect2(left-5.,top,6.*width+10.,77.),.196)
	pipe_bar(left-8.,top+1.,6.*width+16.,5.9)
	occupy(Rect2(left-17.,top-14.,6.*width+34.,94.))
	for i in actions.size():
		var data=actions[i]
		var x=left+i*width
		var center=x+width*.5
		var action=data[2]
		var lit=a.tool==action or a.sheet==action or action=="build" and a.tool=="placing" or hover==action
		if i:line(x,top+13,x,h-7,SEAM)
		var level=kinetics.approach("dock/"+action,1. if lit else .0,22.)
		var depress=kinetics.pressure(action)
		if level>.01:
			brush.draw_texture_rect(glare,Rect2(x,top-13,width,88.),false,Color(1.,.52,.18,.54*level))
			var span=(width-8.)*.5*level
			line(center-span,h-3.,center+span,h-3.,fade(BRIGHT,level),2.)
		var delta=.0 if kinetics.reduced else 3.653*depress-4.731*level
		var c=Vector2(center,top+15.+delta)
		if data[0] in CIVIC_MARKS:etching(data[0],c,26.,true,lit)
		else:
			brush.draw_circle(c,27.,Color("0e1116"),true,-1.,true)
			brush.draw_circle(c,23.,Color("2d3038"),true,-1.,true)
			brush.draw_circle(c,25.,HONEY if lit else BRASS,false,1.65,true)
			brush.draw_circle(c,21.7,Color("928677"),false,1.1,true)
			type_mark(data[0],c,17.66,HONEY if lit else IVORY)
		mid(x,top+63,width,data[1],18,BRIGHT if lit else IVORY,serif_bold)
		hit(Rect2(x,top-11,width,86),action,data[4]+("　"+a.key(data[3]) if data[3]!="" else ""))
	var lenses=[["tag","物资","mark"],["heat","供暖","heat"],["wind","风场","wind"],["temp","气温","ice"]]
	var pos=Vector2(22.,h-77.)
	var step=66.
	emboss(Rect2(pos,Vector2(4*step+8,58)),false,false,6.)
	occupy(Rect2(pos,Vector2(4*step+8,58)))
	for i in 4:
		var cmd="layer:"+lenses[i][0]
		var px=pos.x+4.+step*i
		var hot=a.lens==lenses[i][0] or hover==cmd
		var fill1=kinetics.approach("optics/"+cmd,1. if hot else .0,21.)
		if fill1>.0:fill(px,pos.y+4,step,50.,fade(Color("493c30"),fill1))
		var shift=.0 if kinetics.reduced else 1.9*kinetics.pressure(cmd)-1.617*fill1
		icon(lenses[i][2],px+step*.5,pos.y+18.+shift,20.,ASH.lerp(BRIGHT,fill1))
		mid(px,pos.y+46,step,lenses[i][1],14,GOLD if hot else IVORY)
		hit(Rect2(px,pos.y+3.,step,51.),cmd,["标出地面物资与剩余数量","查看暖管和有暖气的住处","查看近地风向和风速","看地表气温和炉子附近的暖区"][i])
	var x=w-297.
	emboss(Rect2(x,h-77.,275.,58.),false,false,6.)
	occupy(Rect2(x,h-77.,275.,58.))
	for i in 3:
		var id=["goals","journal","guide"][i]
		var hot=hover==id or a.sheet==id
		var left_x=x+5.+i*89.
		var hot_value=kinetics.approach("notes/"+id,1. if hot else .0,23.)
		if hot_value>.0:fill(left_x,h-73,88,50,fade(Color("41372f"),hot_value))
		var shift=.0 if kinetics.reduced else 2.1*kinetics.pressure(id)-1.67*hot_value
		icon(["flag","book","info"][i],left_x+44.,h-59.+shift,20.,PAPER.lerp(GOLD,hot_value))
		mid(left_x,h-31,88,["目标","镇志","手册"][i],15,BRIGHT if hot else PAPER)
		hit(Rect2(left_x,h-76,88.,55.),id,["查看三条路线的判定依据" if s.ended else "看看下一步能做什么","查看消息、来信和每天的账","查看操作和入门说明"][i]+"　"+a.key(["page:goals","page:history","page:guide"][i]))
	
func shift_status():
	if a.sheet=="":leaf("clock",("stop" if a.speed==0 else "run"),10,"slip")
	if s.ended and a.sheet=="":text(24.,h-98.,"战役结束  ·  自由查看",17,GOLD,349.,0,sans_bold)
	elif a.speed==0 and a.sheet=="":
		var note="已暂停    "+a.key("toggle")+" 继续"
		text(24.,h-98,note,17,GOLD,350.,0,sans_bold)
	elif a.sheet=="":text(24.,h-98.,("48×   " if a.speed==48 else "")+("白班" if g.is_day() else "夜班")+"    %d 人在岗    %d 人待命"%[g.present,g.at_rest],16,PAPER)
	if a.sheet=="":
		var inside=g.warm_count
		leaf("housing","housing",10,"flat")
		var missing=g.thermal_gap
		var panel=Rect2(w-349.,h-157.,326.,68.)
		var hue=DANGER if missing>0 else HONEY if inside<s.population else FROST
		var alert="缺 %d 张"%missing if missing else "余 %d 张"%(g.thermal_room-g.thermal_served)
		metal(panel,Color("171b24ed"),hue if missing or hover=="desk:warmth" else SEAM,5.,true)
		icon("heat",panel.position.x+25.,panel.position.y+23.,21.,hue)
		text(panel.position.x+44.,panel.position.y+30.,"已发暖券 %d / %d"%[g.thermal_served,g.thermal_load],16,IVORY,181.,0,sans_bold)
		right(panel.end.x-15.,panel.position.y+30.,116.,alert,16,hue,sans_bold)
		var rest="另有 %d 人缺床位"%(s.population-g.beds) if s.population>g.beds else "断管缺 %d 张"%g.unconnected if g.unconnected else "查管网和配额" if missing else "分配暖券"
		text(panel.position.x+15.,panel.end.y-13.,"暖屋  %d / %d 人"%[inside,s.population],15,PAPER,152.)
		right(panel.end.x-15.,panel.end.y-13.,160.,rest+"  ›",15,HONEY)
		hit(panel,"desk:warmth","每人每班用 1 张。只统计有床位的居民和用热设施。本班能发 %d 张。"%g.thermal_room,s.ended)
		occupy(panel)

func toast():
	if a.toast_time<=0 or a.toast_text=="":return
	var info=a.toast_text
	var width=clampf(SANS.get_string_size(info,-1,-1,17).x+82.,290.,747.)
	var h1=50. if lines_for(info,width-62.,17).size()<=1 else 72.
	var y=h-105.-h1
	var x=(w-width)*.5
	if a.desk!="":
		# The register always leaves a strip below the action buttons.
		h1=minf(h1,59.)
		y=h-h1-3.
	elif not a.tool.is_empty():y-=185.
	elif not a.cue.is_empty() and a.captions()!=0:y-=147.
	if a.chart.active and a.chart.selected!="":x=clampf((w-472.-width)*.5,12.,w-width-12.)
	elif a.sheet!="":x=clampf((w-443.-width)*.5,12.,w-width-12.)
	var r=Rect2(x,y,width,h1)
	metal(r,Color("11141af6"),DANGER if a.toast_bad else BRASS,6.)
	icon("alert" if a.toast_bad else "check",r.position.x+28.,y+h1*.5,19.,DANGER if a.toast_bad else FROST)
	prose(r.position.x+49.,y+(23. if h1==59. else 30.),width-59.,info,17,PAPER,23,2)
	occupy(r)
