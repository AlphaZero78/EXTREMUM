extends RefCounted
const Air=preload("res://sim/air.gd")
const D=preload("res://data/catalog.gd")
const P=preload("res://data/places.gd")
const Pipes=preload("res://world/pipe_layout.gd")
const ICON={"temp":"ice","wind":"wind","heat":"heat"}
const TITLES={"temp":"室外气温","wind":"近地风场","heat":"住宅供暖"}
const UNITS={"temp":"°C","wind":"m/s","heat":"预计送达 / 所需"}
var labels:Array[Rect2]=[]

func reason(view)->Array:
	var g=view.game
	var s:Dictionary=view.s
	var q:Dictionary=view.host.lens.sample(view)
	var h:Dictionary=q.hot
	if not view.host.lens.preview.is_empty():
		if h.gap>0:
			var i:int=0 if view.lesson else h.short.find(h.short.max())
			var street_label:String=D.DISTRICT_NAMES[i]
			var gap:int=h.gap if view.lesson else h.short[i]
			var loading:int=h.max-2 if view.lesson else h.max[i]-h.loss[i]
			var needed:int=h.demand if view.lesson else h.need[i]
			var body="支管最多送到 %d 份，住户要用 %d 份。"%[loading,needed] if loading<needed else "管道送得下，锅炉供不上。先查煤仓和炉边的人手。"
			var action:String="page:lesson" if view.lesson else ("inspect:"+D.ZONES[i] if loading<needed else "inspect:boiler")
			return [street_label+"预计缺 %d 份热"%gap,body+"按现在的工人和库存估算。","回到现在    "+("调整派工" if view.lesson else "检查"+street_label if loading<needed else "查看锅炉"),action]
		return ["预计能送足暖气","试算沿用现在的人员、库存和管网。开工、调人或换线路后，结果也会变。","回到现在","chart:-1"]
	if view.lesson:
		var p=g.coach()
		if not view.pause_state:return ["正在送暖","时间正在走。到需要换线路或派工的时候，会自动停下。","查看供电与检修","page:lesson"]
		if p[2]=="toggle":return [p[0],p[1],"继续时间","winter_flow"]
		return [p[0],p[1],g.task_label(p[2]),"page:lesson"]
	if h.gap>0:return g.shortage_reason(h,-1,q.next.coal)
	if g.planned("bypass")>0:return ["暖气够用","西街的旁路正在施工。建成后，管道每半天能多送 6 份热。","查看工程进度","page:works"]
	if not g.fixed("bypass"):
		return ["现在没人挨冻","西口街的旧管最多送到 %d 份。天冷以后，记得在支管旁再铺一条管道。"%maxi(0,h.max[0]-h.loss[0]),"检查西口街","inspect:west"]
	return ["三条街的暖气都够用","西街的旁路已经接通。看一看各条支管，还有多少余量能接新工厂。","查看供热与支管","page:supply:2"]

func marker(v,id:String,caption:String,colour:Color,tip:String,command:="",lift:=0.)->void:
	var p:Vector3=v.world.locate(id)
	p.y=P.PLACES[id][5]-.38 if id in P.PLACES else 6.5
	var cam:Camera3D=v.world.cam
	if cam.is_position_behind(p):return
	var pos:=cam.unproject_position(p)
	var xmax:float=v.w-12. if v.page=="" else v.w-505.
	var area:=Rect2(8.,89.,xmax-8.,v.h-220.)
	if not area.has_point(pos):return
	var width:float=v.SANS.get_string_size(caption,-1,-1,16).x+27.
	var cmd:String="inspect:"+id if command=="" else command
	for off in [Vector2(0.,-40.-lift),Vector2(0.,13.+lift),Vector2(0.,-80.-lift),Vector2(width*.7,-37.),Vector2(-width*.7,-37.),Vector2(0.,54.),Vector2(width*.92,4.),Vector2(-width*.92,4.),Vector2(0.,-117.),Vector2(0.,94.)]:
		var box:=Rect2(clampf(pos.x+off.x-width*.5,10.,xmax-width-2.),pos.y+off.y,width,31.)
		if not area.encloses(box) or labels.any(func(b):return b.intersects(box.grow(5.))):continue
		var end:=Vector2(clampf(pos.x,box.position.x+8.,box.end.x-8.),clampf(pos.y,box.position.y,box.end.y))
		v.draw_line(pos,end,Color("07101dbf"),4.,true)
		v.draw_line(pos,end,colour,1.35,true)
		v.draw_circle(pos,4.,v.DARK)
		v.draw_circle(pos,2.64,colour)
		v.metal(box,Color("282935f8") if v.hover==cmd else Color("0a1020e9"),colour,5.)
		v.mid(box.position.x,box.position.y+21.,box.size.x,caption,16,v.IVORY if v.hover==cmd else colour)
		v.hit(box,cmd,tip)
		labels.append(box)
		break

func mains(v)->void:
	var h:Dictionary=v.host.lens.sample(v).hot
	var lesson:bool=v.lesson
	var count:=1 if lesson else 3
	if not lesson:
		for site in v.s.budget:v.draw_branch(int(site),v.s.budget[site],v.s.demand_links.get(site,-1))
	var tint=[]
	var pending=[]
	for j in count:
		var miss:int=h.gap if lesson else h.short[j]
		var delivered:int=h.received if lesson else h.received[j]
		var need:int=h.demand if lesson else h.need[j]
		tint.append(Color("ffc078") if miss==0 else Color("83ddff") if delivered>0 else Color("95a7ff"))
		var label:String=D.DISTRICT_NAMES[j]+("    %d / %d"%[delivered,need] if need>0 else "    无需供暖")
		pending.append([D.ZONES[j],label,Color("ffead1") if miss==0 else Color("a6e5ff"),"点开看支管容量、散热和供热缺口。","",32. if j==0 else 6.])
	var possible:bool=v.game.fixed("bypass") or lesson and h.max>10
	var capacity:int=h.max if lesson else h.max[0]
	var text:String=("旁路已接通" if v.game.fixed("bypass") else "计划加旁路" if possible else "旧支管")+"    上限 "+str(capacity)
	for k in [0,2,3,4,5,6]:
		if k==6 and not possible:continue
		if lesson and k<4:continue
		var path:Array=Pipes.PATHS[k] if k!=6 else Pipes.BYPASS
		var points=[]
		for a in path:points.append([a[0],5.9,a[1]])
		var color:Color=tint[0] if k>=4 else tint[2] if k==3 else tint[1]
		if k==6:color=v.IVORY
		var district:=0 if k>=4 else 2 if k==3 else 1
		var running:bool=(h.sent if lesson else h.sent[district])>0
		v.path_line(points,color if running else v.MUTE,running)
	for row in pending:marker(v,row[0],row[1],row[2],row[3],row[4],row[5])
	marker(v,"pipe",text,tint[0],"点开看怎样增加输送量。")
	marker(v,"boiler","锅炉    烧煤 "+str(h.burn),v.IVORY,"查看锅炉出力。")

func local_probe(view,field,paint:=true)->Array:
	var p:Vector2=view.mouse
	var live:bool=Rect2(0.,95.,view.w,view.h-212.).has_point(p) and not view.in_panel(p) and (view.page=="" or p.x<view.w-506.)
	if not live:p=Vector2(view.w*.50,view.h*.52)
	var origin:Vector3=view.world.cam.project_ray_origin(p)
	var ray:Vector3=view.world.cam.project_ray_normal(p)
	var target:Vector3=view.world.ground_point(p)
	if ray.y<-.095:
		for i in 3:
			if absf(target.x)>222. or absf(target.z)>222.:break
			var elevation:float=view.world.lib.terrain.ground_height(target.x,target.z)
			target=origin+ray*((elevation-origin.y)/ray.y)
	var picked:String=view.world.pick(p)
	var label="指针处" if live else "画面中央"
	if picked!="" and P.PLACES.has(picked):
		label=P.title(picked)
		if picked in D.ZONES:
			var nt:=9999.
			for shape in view.world.shapes:
				if shape[0]!=picked:continue
				var contact=shape[1].intersects_ray(origin,ray)
				if contact!=null and origin.distance_to(contact)<nt:
					target=contact
					nt=origin.distance_to(contact)
		else:target=P.loc(picked)
	if absf(target.x)>195. or absf(target.z)>195.:return ["镇界以外","暂无测值",-.1]
	var r=field.reading(Vector2(target.x,target.z))
	var value:float=r.air if view.layer=="temp" else r.speed
	var output:String=("%+.1f °C"%r.air) if view.layer=="temp" else ("往"+Air.compass(r.flow)+"   %.1f m/s"%r.speed)
	if live and paint:
		view.draw_arc(p,10.,.15,TAU-.15,32,Color("101827cc"),4.,true)
		view.draw_arc(p,10.,.15,TAU-.15,32,Color("fff5dcf0"),1.41,true)
	return [label,output,clampf(inverse_lerp(field.scale.x,field.scale.y,value),0.,1.)]

func legend(v,area:Rect2,field)->void:
	var x:=area.position.x
	var y:=area.position.y
	var width:=area.size.x
	var id:String=v.layer
	var heat:=id=="heat"
	var detail:=heat and area.size.y>210.
	v.occupy(area)
	v.metal(area,Color("10131df6"),Color("968671"),7.,true)
	v.brushed(area.grow(-4.),.18)
	v.icon(ICON[id],x+29.,y+27.,23.,v.GOLD)
	v.text(x+50.,y+34.,TITLES[id],21,v.IVORY,-1,0,v.serif_bold)
	if heat:
		v.button(x+147.,y+11.,37.,31.,"","page:forecast",4,"clock","选一天，在地图上看供暖预报。")
	else:
		var dynamic="局地色标" if v.host.lens.preview.is_empty() else "三天色标" if v.lesson else "七日色标"
		v.button(x+166.,y+11.,89.,31.,"固定色标" if field.fixed_range else dynamic,"scale",4,"","切换固定和局地色标。固定色标方便比较不同季节。",false,15)
	v.right(area.end.x-58.,y+33.,114.,UNITS[id],16,v.GOLD)
	v.button(area.end.x-43.,y+9.,33.,33.,"","layer:"+id,4,"close","关闭图层    Esc")
	v.line(x+16.,y+52.,area.end.x-17.,y+52.,v.SEAM)
	var loc=["","",""]
	if not heat:
		loc=local_probe(v,field)
		v.text(x+20.,y+84.,loc[0],17,v.PAPER,147.)
		v.right(area.end.x-20.,y+85.,205.,loc[1],22,v.IVORY,v.sans_bold)
	var bar:=Rect2(x+25.,y+(73. if heat else 106.),width-50.,16.)
	v.draw_texture_rect(v.host.lens.ramp["absolute" if id=="temp" and field.fixed_range else id],bar,false)
	v.frame(bar.position.x-1.,bar.position.y-1.,bar.size.x+2.,bar.size.y+2.,v.SEAM)
	for i in 5:
		var t:=i*.25
		var px:=bar.position.x+bar.size.x*t
		var val:float=lerpf(field.scale.x,field.scale.y,t)
		v.line(px,bar.end.y+2.,px,bar.end.y+7.,v.ASH)
		var cap:String=("%d%%"%roundi(100.*val)) if heat else ("%.1f"%val if not is_equal_approx(val,roundf(val)) else str(roundi(val)))
		v.mid(px-32.,bar.end.y+26.,64.,cap,15,v.PAPER)
	if not heat and loc[2]>=.0:
		var anchor:=Vector2(bar.position.x+clampf(loc[2],0.,1.)*bar.size.x,bar.position.y+4.)
		v.poly([anchor,anchor+Vector2(-6.,-11.),anchor+Vector2(6.,-11.)],v.IVORY)
	var help:="橙红表示送足。点街名查供暖。" if v.host.lens.preview.is_empty() else "按现有管网试算。橙红表示送足。"
	if id=="temp":help="移到地面看气温。查屋里供暖，点「热网」。"
	if id=="wind":help=Air.NAMES[field.bearing]+"箭头指向风吹去的方向。红色的地方风急，蓝色的地方风缓。"
	v.text(x+17.,bar.end.y+55.,help,16,v.PAPER,width-28.)
	if id=="wind" or id=="temp":
		var limit=6 if v.lesson else D.END
		var step=(width-48.)/3.
		var band_y=area.end.y-53.
		v.button(x+16.,band_y,step,39.,"三天预报" if v.lesson else "七日预报","page:forecast",4,"clock","",false,15)
		var future:Dictionary=v.host.lens.preview
		var offset:int=v.s.turn+1 if future.is_empty() else future.at+1
		var forecast="看傍晚" if offset%2==1 else "看清晨"
		var end:int=limit if future.is_empty() else v.host.forecasts.back().at+2
		v.button(x+24.+step,band_y,step,39.,forecast,"chart:"+str(offset) if future.is_empty() else "chart:"+str(offset)+":"+id,2,"sun" if offset%2==0 else "night","停下时间，看看往后半天的天气。",offset>=end,15)
		v.button(x+32.+2.*step,band_y,step,39.,"看供暖","mapview:heat",2,"heat","",false,15)
	elif detail:
		var advice=reason(v)
		v.line(x+17.,y+160.,area.end.x-17.,y+160.,v.SEAM)
		v.text(x+18.,y+191.,advice[0],19,v.GOLD,width-32.,0,v.serif_bold)
		v.prose(x+18.,y+221.,width-36.,advice[1],16,v.PAPER,24.,3)
		v.button(x+15.,area.end.y-56.,width-30.,41.,advice[2],advice[3],2,"go","",false,17)

func timeline_bounds(v)->Rect2:
	var width=minf(v.w-98.,932. if v.lesson else 1192.)
	return Rect2((v.w-width)*.5,v.h-234.,width,114.)

func broadcast_bounds(v)->Rect2:
	# Keep the radio clear of the thermometer, the guide on the left,
	# the work orders on the right, and the forecast along the bottom.
	var right:float=v.w-(24. if v.page=="" else 504.)
	var width=minf(780.,right-418.)
	return Rect2(right-width,136.,width,94.)

func timeline(v)->void:
	var now:int=v.s.turn
	var forecast:Array=v.host.forecasts
	var current:Dictionary=v.host.lens.preview
	var p=current.calendar
	var a=timeline_bounds(v)
	var width=a.size.x
	v.metal(a,Color("11141dfb"),Color("9d8968"),6.,true)
	v.brushed(a.grow(-4.),.24)
	var x=a.position.x
	var y=a.position.y
	var mark="第 %d 天"%p.day if v.lesson else "第 %d 年 %s %d 日"%[p.year,D.SEASONS[p.q],p.day]
	var part="18:00" if p.night else "06:00"
	var t:int=current.weather.temp
	var air=Air.NAMES[current.weather.wind]+"风"
	var range_text="%+d °C"%t if current.error==0 else "%d 至 %d °C"%[t-current.error,t+current.error]
	var condition="沿用今天的风向" if current.seasonal else air+"    %.1f m/s"%Air.speed(current.weather.storm)
	v.icon("clock",x+25.,y+23.,18.,v.GOLD)
	v.text(x+45.,y+29.,"预报    "+mark+"    "+part,18,v.IVORY,326.,0,v.serif_bold)
	v.text(x+337.,y+29.,range_text+"    ·    "+condition,17,v.PAPER,width-501.)
	v.button(a.end.x-146.,y+7.,132.,32.,"回到现在","chart:-1",2,"back","Esc 回到现在。可用左右方向键切换时段。",false,16)
	v.line(x+13.,y+45.,a.end.x-13.,y+45.,v.SEAM)
	var group=(width-22.)/float(forecast.size())
	for i in forecast.size():
		var day:Dictionary=forecast[i]
		var d:Dictionary=day.shifts[0].calendar
		var dx=x+11.+group*i
		var date="第 %d 天"%d.day if v.lesson else "%s %d 日"%[D.SEASONS[d.q],d.day]
		v.mid(dx,y+64.,group,date,15,v.GOLD if day.at in [current.at,current.at-1] else v.ASH)
		if i>0:v.line(dx,y+50.,dx,y+105.,v.SEAM)
		for j in 2:
			var slot:Dictionary=day.shifts[j]
			var stamp:int=slot.at
			var label="已过" if stamp<now else ("此刻" if stamp==now else "0°" if slot.weather.temp==0 else "%+d°"%slot.weather.temp)
			var hint=("查看早上六点的预报" if j==0 else "查看傍晚六点的预报") if stamp>now else "回到现在" if stamp==now else "这段时间已经过去。"
			v.button(dx+5.+group*.5*j,y+69.,group*.5-10.,35.,label,"chart:"+str(stamp),1 if current.at==stamp else 4,"sun" if j==0 else "night",hint,stamp<now,15)

func draw(v)->void:
	if not v.host.lens.enabled(v.host):return
	var guided:bool=v.host.tutor.active(v.host)
	var compact:bool=guided and v.s.live.guide.at>=14 or v.lesson and v.page=="lesson"
	var height:float=(162. if compact else 348.) if v.layer=="heat" else 245.
	var panel:=Rect2(24.,v.h-height-142. if guided else 104.,368.,height)
	labels.clear()
	labels.append(panel)
	if guided:labels.append(Rect2(24.,99.,370.,270.))
	labels.append(Rect2(v.w*.5-113.,72.,226.,53.))
	var field=v.host.lens.field
	if field.current==null or field.mode!=v.layer:return
	var is_forecast:bool=not v.host.lens.preview.is_empty()
	if is_forecast:
		var strip=timeline_bounds(v)
		v.occupy(strip)
		labels.append(strip)
	if v.host.prefs.captions!=0 and not v.host.speech.active.is_empty() and not v.host.speech.paused():
		var voice=broadcast_bounds(v).grow(6.)
		v.occupy(voice)
		labels.append(voice)
	if v.layer=="heat":mains(v)
	else:
		for id in ["west","north","east","old","pump"]:
			var a:Vector3=P.loc(id)
			var reading=field.reading(Vector2(a.x,a.z))
			var value=("%+.1f°"%reading.air) if v.layer=="temp" else ("%.1f m/s"%reading.speed)
			marker(v,id,P.title(id)+"   "+value,Color("fff5df"),"查看"+P.title(id)+"。")
	if is_forecast:timeline(v)
	legend(v,panel,field)
	if v.page=="" and not guided and not is_forecast and (v.lesson and v.layer!="heat" or not v.lesson and v.host.prefs.hints):
		var obj=v.game.objective()
		var pick:String="page:lesson" if v.lesson else "aim"
		var r:=Rect2(panel.end.x-panel.size.x,panel.end.y+11.,panel.size.x,52.)
		v.button(r.position.x,r.position.y,r.size.x,r.size.y,("继续演练    " if v.lesson else "当前目标    ")+obj[0],pick,4,"flag",obj[2],false,16)
		v.occupy(r)
