extends "res://camp/letters.gd"
const A=preload("res://data/atlas.gd")
const HQ=preload("res://data/heartland.gd")
const REGISTRY=preload("res://data/docket.gd")
const STEAM=Color("ffba72")
const STEELY=Color("b7d4e9")
const ROUTE_INK=Color("121a22")
const JUNCTION=Color("c86a4f")
const CLAIM=Color("ff9061")
const DISTANT=Color("192d40")
const STATION=Color("ffab5c")
const REVEAL=Color("f2d9b6")
const WHITEOUT=Color("c7ddf1")
const TOPS={"home":"北站","lodge":"东岸","ridge":"西山","high":"上游","seventh":"第七城","south":"南坡","springs":"温泉井","delta":"潮汐","basalt":"玄岩","boreal":"北穹","north":"北山","grey":"灰岭","white":"白河","siding":"编组站","campus":"旧大学","village":"北溪村","seed":"种子库","radio":"转播台","deep":"观测廊","arc":"储热场","wind":"气象台"}
var region_rects=[]
var atlas_shadows={}
var pin_index=0
var selection_note=""
var activity=0.
var ribbon=0.

func _print_ink(at:Vector2,words:String,pt:int,tone:Color,face:Font=null):
	var font=face if face!=null else sans_bold
	var y=Vector2(roundf(at.x-font.get_string_size(words,0,-1,pt).x*.5),roundf(at.y))
	brush.draw_string_outline(font,y,words,0,-1.,pt,5,Color("11141cd6"))
	brush.draw_string(font,y,words,0,-1.,pt,tone)

func steam_aura(pos:Vector2,rr:float,tone:Color,opacity:float):
	var label="red" if tone==CLAIM else "ice" if tone==STEELY else "gold"
	if not atlas_shadows.has(label):
		var haze=gradient(Vector2(.5,.5),Vector2(1.,1.),[.0,.172,.425,.711,1.],[fade(tone,.91),fade(tone,.64),fade(tone,.24),fade(tone,.083),fade(tone,.0)])
		haze.fill=GradientTexture2D.FILL_RADIAL
		atlas_shadows[label]=haze
	brush.draw_texture_rect(atlas_shadows[label],Rect2(pos-Vector2.ONE*rr,Vector2.ONE*rr*2.),false,Color(1.,1.,1.,opacity))

func atlas_position(id:String)->Vector2:
	return a.chart.project(A.point(id),.36)

func position_on_track(path:PackedVector2Array,value:float)->Vector2:
	var next=clampf(value,.0,.99999)*(path.size()-1)
	var index=int(next)
	var at=path[index].lerp(path[index+1],next-index)
	return a.chart.project(at,1.58)

func surface_line(path:PackedVector2Array,ink:Color,strong:bool,dots:bool,train:bool,level:=.0):
	if path.size()<2:return
	var spine=PackedVector2Array()
	var count=path.size()-1
	var span=.0
	for i in path.size():
		var p=a.chart.project(path[i],.793)
		if i>0:span+=p.distance_to(spine[-1])
		spine.append(p)
	var thick=2.53 if strong else 1.46
	if train:thick=3.25
	if dots:
		var last=.0
		for i in range(1,spine.size()):
			var from=spine[i-1]
			var to=spine[i]
			var dist=from.distance_to(to)
			var jump=7. if strong else 5.2
			var step=jump*1.74
			if dist<.12:continue
			var start=-fposmod(last,step)
			while start<dist:
				var p1=from.lerp(to,clampf(start/dist,.0,1.))
				var p2=from.lerp(to,clampf((start+jump)/dist,.0,1.))
				if p1.distance_squared_to(p2)>.3:
					brush.draw_line(p1,p2,fade(ROUTE_INK,.49 if strong else .29),thick+1.97,true)
					brush.draw_line(p1,p2,ink,thick,true)
				start+=step
			last+=dist
	else:
		brush.draw_polyline(spine,fade(BLACK,.91),thick+2.36,true)
		brush.draw_polyline(spine,ink,thick,true)
		if train:
			brush.draw_polyline(spine,ROUTE_INK,1.01,true)
			for idx in range(1,count):
				var base=spine[idx]
				var side=(spine[idx+1]-spine[idx-1]).normalized().orthogonal()*4.1
				brush.draw_line(base-side,base+side,ink,1.52,true)
	if level>.001:
		var highlight=spine.slice(0,int(level*count)+1)
		highlight.append(position_on_track(path,level))
		brush.draw_polyline(highlight,fade(BLACK,.666),4.61,true)
		brush.draw_polyline(highlight,ink,2.84,true)

func convoy(path:PackedVector2Array,value:float,tone:Color,kind:String,cmd:String,words:String,flipped:=false):
	var base=position_on_track(path,value)
	if not Rect2(-60.,40.,w+120.,h).has_point(base):return
	var other=position_on_track(path,clampf(value+.012,.0,.99999))
	if base.distance_to(other)<.01:other=base+(base-position_on_track(path,value-.014))
	var dir=(other-base).normalized()*(-1 if flipped else 1)
	var size=13. if cmd=="" else 17.
	steam_aura(base,size*2.2,tone,.77)
	brush.draw_circle(base,size+2.27,BLACK,true,-1.,true)
	brush.draw_circle(base,size,tone,true,-1.,true)
	icon(kind,base.x,base.y,size*1.38,INK,2.07)
	var head=base+dir*(size+11.)
	var wing=dir.orthogonal()*5.
	poly([head,head-dir*9.+wing,head-dir*9.-wing],tone)
	if cmd!="":
		var area=Rect2(base-Vector2(21.,21.),Vector2(42.,42.))
		if words!="":
			_print_ink(base+Vector2(.0,-26.),words,15,IVORY)
			area=area.merge(Rect2(base-Vector2(62.,48.),Vector2(124.,25.)))
		hit(area,cmd,words)

func atlas_roads():
	var chart=a.chart
	var c=g.c
	var main=chart.selected
	var hints=chart.visible_ids
	for id in hints:
		if id=="home":continue
		var rank=g.road_rank(id)
		var color=STEELY
		var active=not g.team_at(id).is_empty() or id in c.front
		var highlight=id==main or id==chart.hovering or main!="" and id in g.trail_nodes(main)
		if active:color=CLAIM if id in c.front else HONEY
		elif rank:color=GOLD if c.routes[id].operating else GREY
		elif id in s.explored:color=PAPER
		elif not highlight:color=fade(Color("f6f4e5"),.69)
		if highlight:color=CLAIM if id in c.front else Color("ffce8c")
		var seen=chart.legend=="terrain" or active or highlight or rank>0 and chart.legend!="control"
		if seen:
			if id==main and chart.zoom>4.5 and id in A.CITIES:continue
			var suggested=(id==main and chart.page=="link" and rank!=2)
			surface_line(chart.along_route(id,suggested),color,highlight or active,rank==0,rank==2)
	if chart.legend=="control":
		for town in A.POST:
			if town in s.explored and town not in c.front and (c.towns[town].rule or c.towns[town].agreement or town in c.signed):
				surface_line(chart.path_to(town),CLAIM if c.towns[town].rule else STEELY,false,true,false)
	for departure in g.parties():
		var key=departure.id
		var path=chart.path_to(key,departure.get("purpose","")=="link")
		var ratio=g.party_pos(departure)
		surface_line(path,STATION,true,false,false,ratio)
	for id in c.front:
		surface_line(chart.path_to(id),CLAIM,true,true,false)

func atlas_movement():
	var chart=a.chart
	var c=g.c
	for parcel in c.deliveries:
		if parcel.eta<=parcel.depart:continue
		var f=clampf(float(s.time-parcel.depart)/(parcel.eta-parcel.depart),0.,1.)
		var path=chart.path_to(parcel.key)
		var show=chart.legend=="supply" and f>.07 and f<.93
		convoy(path,1.-f,HONEY,"rail","region:"+parcel.key if show else "","回站   "+R.span(maxi(0,parcel.eta-s.time)) if show else "",true)
	for car in c.board:
		if not car.has("depart"):continue
		var f=clampf((float(s.time-R.OPEN)/720.-car.depart)/(car.due-car.depart),0.,1.)
		var returning=car.get("inbound",false)
		convoy(chart.path_to(car.to),1.-f if returning else f,STEELY,"rail","","",returning)
	for car in c.transit:
		if car.target=="early":continue
		var f=clampf((float(s.time-R.OPEN)/720.-car.left)/(car.due-car.left),0.,1.)
		convoy(chart.path_to(car.target),f,APRICOT,"people","","")
	for trip in g.parties():
		var key=trip.id
		var path=chart.path_to(key)
		var ratio=g.party_pos(trip)
		if ratio<.05 or ratio>.95:continue
		var caption=g.party_part(trip)+"   "+R.span(g.party_time(trip))
		convoy(path,ratio,HONEY,"people","region:"+key,caption,trip.stage=="crossing")
	for id in c.front:
		var f=c.front[id]
		var part=clampf((float(s.time-R.OPEN)/720.-f.since)/maxi(1,f.eta-f.since),0.,1.)
		if f.phase=="dispute":part=.89
		if f.phase=="back":part=(1.-part)*f.get("travelled",1.)
		var words={"out":"进军中","back":"正返回","dispute":"交涉中"}[f.phase]
		convoy(chart.path_to(id),part,CLAIM,"shield","region:"+id,words,f.phase=="back")

func district_inner(id:String)->Color:
	if id=="home":return HONEY
	if not g.team_at(id).is_empty():return STEAM
	if id in g.c.front or id in g.c.towns and g.c.towns[id].rule:return CLAIM
	if id in A.CITIES:return Color("ffd6a0")
	if g.road_rank(id)>0:return HONEY
	return STEELY if id in s.explored else Color("e3e7ed")

func terrain_names():
	var chart=a.chart
	if chart.zoom<.91 or chart.zoom>4.5 or chart.legend!="terrain":return
	for key in chart.names:
		var at=chart.project(A.point(key))+Vector2(0,60.*chart.zoom)
		if at.x<126. or at.y<140. or at.y>h-95 or at.x>chart.visible_screen().x-32:continue
		var visible=key in chart.visible_ids
		if not visible and chart.zoom<1.02:continue
		if at.x<320. and at.y<248.:continue
		var name="  ".join(A.BASINS[key].split())
		var weathered=Color(.094,.144,.192,.72 if visible else .51)
		var size=clampi(int(chart.zoom*12.),14,22)
		mid(at.x-142.,at.y,284.,name,size,fade(WHITEOUT,.33),serif_bold)
		mid(at.x-142.,at.y-1.,284.,name,size,weathered,serif_bold)

func dispatch_label(id:String)->Array:
	var c=g.c
	var legend=a.chart.legend
	if legend=="control" and id in A.POST:
		var town=c.towns[id]
		var label="独立" if id in A.SURFACE else HQ.LIMITS[id][6]+"已满" if town.proof else "未核账"
		var tint=STEELY if id in A.SURFACE else APRICOT
		if id in A.CITIES and town.proof and g.headroom(id).extra>0:label="空 %d 席"%maxi(0,g.headroom(id).extra-town.claim)
		if town.get("guard",false):label="互保"
		if town.agreement:label="已委托"
		if id in c.signed:label="已签约"
		if town.rule:
			label="已交接" if town.handover else "待交接"
			tint=HONEY if town.handover else CLAIM
			label=g.service_state(id)
			if g.public_delivery(id):tint=STEAM
			elif town.get("crisis",false) or town.unrest>=3 or town.scarcity or town.debt:tint=CLAIM
		if id in c.front:label={"out":"行军","back":"返程","dispute":"冲突"}[c.front[id].phase];tint=CLAIM
		return ["%d 人   ·   "%g.P.people(town)+label,tint]
	if legend=="supply" and id in c.routes:
		var r=c.routes[id]
		var eta=0
		for item in c.deliveries:
			if item.key==id:eta=item.eta;break
		var issue=g.route_loss(id)
		if issue!="":return [issue,CLAIM]
		if eta>0:return ["到站还需 "+R.span(maxi(0,eta-s.time)),STEELY]
		if not r.operating:return ["等人驻守",MUTE]
		if r.short!="":return [r.short,HONEY]
		return ["装车还需 "+R.span(maxi(0,r.next-s.time)),STEELY]
	return []

func atlas_pin(key:String):
	var chart=a.chart
	var at=atlas_position(key)
	var main=key=="home"
	if chart.zoom>4.5 and key==chart.selected and key in A.CITIES:
		# The site name is already on the card. Keep the tower roof unobscured.
		return
	var here=chart.selected==key or chart.hovering==key
	var leg=key in g.c.front or not g.team_at(key).is_empty()
	var ordered=key in s.explored
	var small=chart.zoom<1. and not here and not main and not leg
	var city=key in A.CITIES
	var known=main or ordered
	if at.x< -60. or at.y<45. or at.x>w+58. or at.y>h+40.:return
	var tone=district_inner(key)
	var swell=kinetics.approach("angle/"+key,1. if here else 0.,16.)
	var pulse=.0 if chart.still else .5+.5*sin((chart.age+chart.names.find(key)*.12)*3.46)
	var pin=at-Vector2(0.,(50. if main else 37. if known else 16.)+6.*swell)
	var outer=31. if main else 19. if known or city else 16.
	if leg:outer+=2.
	if small:outer-=3.
	if known:pin.y-=minf(17.,maxf(0.,chart.zoom-1.47)*9.)
	var hot=chart.legend=="control"
	if main:
		steam_aura(at,69.*minf(1.5,chart.zoom),HONEY,.46)
		for i in 9:
			var angle=PI*2*i/9.
			var q=at+Vector2(cos(angle)*31.,sin(angle)*18.)*minf(1.5,chart.zoom)
			steam_aura(q,14.,HONEY,.63)
	else:
		if known:steam_aura(at,28.,HONEY if not city else STEAM,.44)
	if leg or here:
		var radius=outer+5.+pulse*3.
		brush.draw_circle(pin,radius,fade(BLACK,.51),false,2.,true)
		brush.draw_circle(pin,radius+.72,fade(tone,.91),false,1.3,true)
	var code="region:"+key if key!="home" else "city"
	var tag="回风镇" if main else A.name_of(key)
	if small and not hot:tag=TOPS.get(key,tag.left(5))
	var icon_key="rail" if main else "shield" if hot and key in A.POST and ordered else "power" if city else A.SITES[key][8]
	if icon_key=="wind":icon_key="ice"
	if key in g.c.front:icon_key="shield"
	if key in g.c.towns and g.c.towns[key].rule:icon_key="flag"
	if leg and key not in g.c.front:icon_key="people"
	var extend=28. if not small else 21.
	var pivot=pin-Vector2(0,outer+extend*.5+4.)
	if main:pivot=at-Vector2(.0,maxf(60.,chart.zoom*31.))
	var fontsize=21 if main else 17 if hot else 16 if not small else 14
	var font=serif_bold if main or city else sans_bold
	var caption=tag+(" · %d"%s.population if main else "")
	var box_w=font.get_string_size(caption,0,-1,fontsize).x+(50. if main else 23.)
	var tab=Rect2(roundf(pivot.x-box_w*.5),roundf(pivot.y-extend*.5),ceilf(box_w),extend)
	if main:tab=tab.grow_individual(14.,6.,14.,6.)
	var detail=dispatch_label(key) if ordered and not main else []
	if detail.size():
		var label_w=maxf(box_w+6.,sans_bold.get_string_size(detail[0],0,-1,15).x+33.)
		tab=Rect2(roundf(pin.x-label_w*.5),roundf(pin.y-outer-66.),ceilf(label_w),56.)
		if tab.position.y<108. or tab.position.x<314. and tab.position.y<211.:tab.position.y=at.y+13.
		if tab.end.y>h-69.:tab.position.y=roundf(pin.y-outer-66.)
		pivot=tab.get_center()
	var visible=true
	if tab.position.y<72. or tab.end.x>w-2. or tab.position.x<2.:visible=false
	for occupied in region_rects:
		if occupied.intersects(tab.grow(1.)):visible=false;break
	if main or here or leg:visible=true
	if tab.end.x>chart.visible_screen().x-8. or tab.position.y<68. or tab.position.x<4.:visible=false
	if main:
		brush.draw_circle(at,4.,Color("e3b36a"),true,-1.,true)
		for f in [1.,1.185]:
			var ring=PackedVector2Array()
			for j in range(49):
				var circle=Vector2.from_angle(j*TAU/48.)
				ring.append(at+circle*Vector2(43.,27.)*f*clampf(chart.zoom,.83,1.67))
			brush.draw_polyline(ring,fade(DISTANT,.45),2.2,true)
			brush.draw_polyline(ring,fade(APRICOT,.89),1.16,true)
		line(pivot.x,pivot.y,at.x,at.y-11.,Color("232730"),2.)
		diamond(at.x,at.y-11.,4.,HONEY)
		hit(Rect2(at-Vector2(52.,34.),Vector2(104.,68.)),code,"回到镇上")
	else:
		line(pin.x,pin.y,at.x,at.y+4.,fade(BLACK,.85),2.4)
		if known:diamond(at.x,at.y,3.5,tone)
		var n=outer+1.*swell
		var inner=Color("16202afd").lerp(Color("50372b"),swell)
		if city:
			var sides=PackedVector2Array()
			for i in 7:sides.append(pin+Vector2.from_angle(TAU*i/6.)*(n+3.7))
			brush.draw_colored_polygon(sides.slice(0,6),inner)
			brush.draw_polyline(sides,INK,5.,true)
			brush.draw_polyline(sides,tone,1.71,true)
		elif known:
			brush.draw_circle(pin,n+2.45,INK,true,-1.,true)
			brush.draw_circle(pin,n,inner,true,-1.,true)
			brush.draw_circle(pin,n,tone,false,1.66,true)
			if g.road_rank(key)>0:brush.draw_arc(pin,n+4.28,.05,.05+PI*.91,24,HONEY,2.,true)
		else:
			var extent=n*1.32
			diamond(pin.x,pin.y,extent+2.6,INK)
			diamond(pin.x,pin.y,extent,STEAM if here else WHITEOUT)
			diamond(pin.x,pin.y,extent-2.11,inner)
		type_mark(icon_key,pin,n*.701,tone)
		var radius=n+8.1
		hit(Rect2(pin-Vector2.ONE*radius,Vector2.ONE*radius*2.),code,A.name_of(key))
	if visible:
		region_rects.append(tab)
		if main:
			metal(tab,Color("19212a"),HONEY,5.,true)
			line(tab.position.x+7.,tab.position.y+3.,tab.end.x-7.,tab.position.y+3.,BRASS,.93)
			for sx in [tab.position.x+15.,tab.end.x-15.]:diamond(sx,pivot.y,3.,HONEY)
			mid(tab.position.x,pivot.y+7.,tab.size.x,caption,fontsize,IVORY,font)
		elif detail.size():
			metal(tab,Color("171e28f4"),detail[1] if here or leg else BRASS,4.,true)
			line(tab.position.x+7.,tab.position.y+2.,tab.end.x-7.,tab.position.y+2.,fade(detail[1],.67),1.1)
			mid(tab.position.x,pivot.y-5.,tab.size.x,caption,fontsize,IVORY,font)
			mid(tab.position.x,pivot.y+16.,tab.size.x,detail[0],15,detail[1],sans_bold)
		elif not known and not leg and not here:
			_print_ink(pivot+Vector2(.0,5.),caption,fontsize,IVORY,font)
		else:
			metal(tab,Color("1a1c24f5"),tone if here or leg else Color("827c74"),3.)
			mid(tab.position.x,pivot.y+5.,tab.size.x,caption,fontsize,tone if here or hot else IVORY,font)
		hit(tab,code,"回到北站" if main else A.SITES[key][10])

func compass(origin:Vector2):
	var k=origin
	brush.draw_circle(k,36.,Color("18222bdb"),true,-1.,true)
	brush.draw_circle(k,34.,BRASS,false,1.07,true)
	brush.draw_circle(k,24.,Color("707887"),false,.91,true)
	for j in 36:
		var dir=Vector2.from_angle(TAU*j/36.)
		brush.draw_line(k+dir*31.,k+dir*(22. if j%9==0 else 27. if j%3==0 else 29.),PAPER,1.23 if j%3==0 else .79,true)
	poly([k+Vector2(0,-23),k+Vector2(7,3),k,k+Vector2(-7,3)],HONEY)
	poly([k+Vector2(0,22),k+Vector2(6,5),k,k+Vector2(-6,5)],ASH)
	_print_ink(k+Vector2(0,-42),"北",14,IVORY,serif_bold)

func field_legend():
	var chart=a.chart
	var c=g.c
	var filter=chart.legend
	var side=chart.visible_screen().x
	var center=side*.5
	var head=86.
	var heading="回风谷    /    山外"
	_print_ink(Vector2(115.,104.),heading,19,REVEAL,serif_bold)
	var scale_h=1.-smoothstep(.0,.31,chart.age)
	var x=22.-20.*scale_h
	var line1="探明 %d/%d    ·    考察队 %d/%d"%[s.explored.size(),A.SITES.size(),g.parties().size(),g.trip_capacity()]
	var data=Rect2(x,119.,287.,41.)
	metal(data,Color("0f1721e9"),Color("877663"),5.)
	icon("world",x+21.,139.,21.,HONEY)
	text(x+42.,146.,line1,16,PAPER,242.,0,sans_bold)
	occupy(data)
	var y=171.
	for trip in g.parties():
		var cmd="region:"+trip.id
		var col=HONEY if hover==cmd else IVORY
		var r=Rect2(x,y,287.,75.)
		metal(r,Color("121a22f4"),BRASS if hover!=cmd else GOLD,5.)
		icon("people",x+23.,y+23.,21.,STEAM)
		text(x+45.,y+29.,A.name_of(trip.id),18,col,160.,0,serif_bold)
		right(r.end.x-16.,y+27.,110.,g.party_part(trip),15,HONEY)
		text(x+45.,y+56.,"回站还需约 "+R.span(g.party_time(trip)),15,ASH,234.)
		var fraction=1.-float(g.party_time(trip))/maxi(1,trip.get("total",400))
		bar(x+4.,y+69.,279.,clampf(fraction,.0,1.),HONEY,2.63)
		hit(r,cmd,"跟着这支队伍")
		y+=82.
	for id in c.front:
		var f=c.front[id]
		var row=Rect2(x,y,287.,68.)
		metal(row,Color("261f23f8"),JUNCTION,4.)
		icon("shield",x+22.,y+24.,22.,CLAIM)
		text(x+45.,y+28.,A.name_of(id),18,IVORY,169.,0,serif_bold)
		right(row.end.x-14.,y+27.,124.,{"out":"行军","back":"返程","dispute":"地区冲突"}[f.phase],15,CLAIM)
		var roster="%d 人"%f.team.size()+("，伤 %d 人"%f.wounded if f.wounded else "")
		var remaining=maxi(0,R.OPEN+f.eta*720-s.time)
		var next_report=("返站" if f.phase=="back" else "抵达" if f.phase=="out" else "来电")
		var wait_time=R.span(remaining) if remaining<1440 else "%d 天"%ceili(remaining/1440.)
		text(x+45.,y+53.,roster+"  ·  约 "+wait_time+"后"+next_report,15,ASH,235.)
		hit(row,"region:"+id,"查看这支队伍的状态")
		y+=74.
	if chart.selected=="" and filter=="control":
		var found=s.explored.keys().filter(func(k):return k in A.CITIES).size()
		var held=A.POST.filter(func(k):return c.towns[k].rule and c.towns[k].handover).size()
		var panel=Rect2(x,y,287.,77.)
		metal(panel,Color("151c26ed"),BRASS,4.)
		occupy(panel)
		icon("shield",x+24.,y+23.,24.,HONEY)
		text(x+46.,y+29.,"已找到地下城 %d / 4"%found,18,IVORY,226.,0,serif_bold)
		text(x+20.,y+57.,"已交接 %d 处   ·   出征 %d 队"%[held,c.front.size()],16,ASH,252.)
		icon("go",panel.end.x-21.,y+25.,18.,HONEY)
		hit(panel,"desk:handover","打开交接总表。历次冲突共 %d 人次受伤。"%c.losses)
		y+=84.
	elif chart.selected=="" and filter=="supply":
		var routes=c.routes.values().filter(func(r):return r.operating).size()
		var panel=Rect2(x,y,287.,77.)
		metal(panel,Color("151c26ed"),BRASS,4.)
		occupy(panel)
		icon("rail",x+24.,y+23.,24.,STEELY)
		text(x+46.,y+29.,"驻点 %d 处    ·    在外 %d 人"%[routes,routes*2],17,IVORY,229.,0,serif_bold)
		text(x+20.,y+57.,"在途 %d 趟    接通 %d 段货线"%[c.deliveries.size()+c.board.size(),c.routes.size()],16,ASH,252.)
		y+=84.
	if a.chart.selected=="" and g.parties().is_empty() and s.explored.is_empty() and filter=="terrain":
		var note="点菱形看路线。东岸有灯，西山有煤。"
		_print_ink(Vector2(173.,y+22.),note,15,IVORY)
		y+=38.
	if chart.selected=="":
		compass(Vector2(side-67.,159.))
		button(side-90.,211.,45.,40.,"＋","map_zoom:in",4,"","拉近",false,22)
		button(side-90.,254.,45.,40.,"−","map_zoom:out",4,"","拉远",false,23)
	var x1=side-334.
	var by=h-68.
	button(23.,by,174.,48.,"回到镇上","city",2,"back","返回回风镇  "+a.key("page:region"))
	button(208.,by,99.,48.,"全图","map_all",4,"eye","查看整个地区")
	if side>=1030.:
		var opts=[["考察","terrain"],["货运","supply"],["管辖","control"]]
		for i in opts.size():
			var cmd="map_filter:"+opts[i][1]
			pill(center-159.+106.*i,by+3.,101.,41.,cmd,opts[i][0],filter==opts[i][1])
	else:x1=side-344.
	var what=R.season(s.time)
	var more="专列剩 %d 趟    ·    地下声望 %d"%[c.trains,c.trust] if s.complete else "左键拖动地图   ·   滚轮缩放"
	_print_ink(Vector2(side-157.,h-39.),more,16,IVORY)
	if g.seal():_print_ink(Vector2(w*.5,130.),"山 口 封 闭    /    春 季 重 开",20,CLAIM)
	if s.complete and chart.selected=="":
		button(23.,y+7.,143.,38.,"查看战役","desk:routes",4,"flag","查看三条路线的进度",false,16)
	if not chart.selected.is_empty() and side>=1040.:
		button(23.,y+54.,122.,38.,"定位队伍" if g.parties().size() or c.front.size() else "回到北站","map_center",4,"mark","在图上定位",false,15)

func regional_map():
	var chart=a.chart
	leaf("relief","atlas",1,"flat",size*.5)
	brush.draw_texture_rect(chart.vp.get_texture(),Rect2(0.,0.,w,h),false)
	brush.draw_texture_rect(vignet,Rect2(0.,0.,w,h),false,Color(1.,1.,1.,.85))
	brush.draw_texture_rect(top_shade,Rect2(0.,0.,w,260),false,Color(1.,1.,1.,.59))
	brush.draw_texture_rect(bottom_shade,Rect2(0.,h-195,w,195),false,Color(1.,1.,1.,.98))
	leaf("chart","chart",3,"lens")
	region_rects=[]
	terrain_names()
	atlas_roads()
	var items=chart.visible_ids.duplicate()
	items.sort_custom(func(x,y):return pin_weight(x)>pin_weight(y))
	for id in items:
		if chart.legend=="control" and id!="home" and id not in A.POST and id!=chart.selected and g.team_at(id).is_empty():continue
		if chart.legend=="supply" and id!="home" and id not in s.explored and id!=chart.selected and g.team_at(id).is_empty():continue
		atlas_pin(id)
	atlas_movement()
	leaf("survey","field",6,"preface")
	field_legend()

func pin_weight(id:String)->int:
	if id=="home":return 10
	if id==a.chart.selected or id==a.chart.hovering:return 9
	if id in g.c.front or g.team_at(id).size():return 8
	if id in A.CITIES:return 5
	if id in A.SURFACE:return 4
	if id in s.explored:return 2
	return 1
