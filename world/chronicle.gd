extends RefCounted
## Live camera shots, all coordinates refer to the current town. This class
## cannot modify residents, awards, resources or the event queue.
const D=preload("res://data/catalog.gd")
var reel=[]
var index=-1
var at=0.0
var old_view=[]
var finish_event=""
var ledger_house=-1
var camera
var app
var previous={}
var freeze=false
var current_shot=-1

func lens(eye:Vector3,look:Vector3,fov:float) -> Array:
	return [eye,look,fov]

func shot(name_tag:String,line:String,start:Array,stop:Array,len:float=6.9,place:="") -> void:
	reel.append([name_tag,line,start,stop,len,place])

func entry_book(title:String,line:String,seconds:=5.8):
	shot(title,line,lens(Vector3(-1.335,2.051,-.36),Vector3(-1.30,1.31,-.64),41.),lens(Vector3(-1.31,1.971,-.394),Vector3(-1.31,1.314,-.628),39.),seconds,"interior")

func station(title:String,line:String,seconds:=6.9):
	shot(title,line,lens(Vector3(20.25,3.54,-47.49),Vector3(-6.62,3.48,-48.16),43),lens(Vector3(16.4,3.3,-47.47),Vector3(-12.6,3.31,-50.96),42),seconds)

func tower(title:String,line:String,seconds:=6.9):
	shot(title,line,lens(Vector3(-45,18,-96),Vector3(0,8,-62),38),lens(Vector3(-39,17,-93),Vector3(2,8,-62),37),seconds)

func open_valley(title:String,line:String,seconds:=7.3):
	shot(title,line,lens(Vector3(99,69,127),Vector3(-14,6,-22),39),lens(Vector3(87,67,128),Vector3(-9,8,-22),38),seconds)

func power(title:String,line:String,seconds:=6.7):
	shot(title,line,lens(Vector3(-8,26,49),Vector3(-36,11,11),39),lens(Vector3(-6,23,43),Vector3(-35,10,12),37),seconds)

func old_house(title:String,line:String,seconds:=6.5):
	shot(title,line,lens(Vector3(-20,5.61,26.03),Vector3(-9.76,2.6,13),37),lens(Vector3(-17.86,5.1,26.4),Vector3(-10,2.59,12.86),36),seconds)

func train_view(title:String,line:String,seconds:=7.7):
	shot(title,line,lens(Vector3(17.22,10.27,-60.4),Vector3(-26.4,4.89,-53.92),35),lens(Vector3(10.15,11.09,-60.5),Vector3(-7.56,3.82,-51.67),42),seconds)

func begin(main,kind:String,forced:=false) -> bool:
	if (main.prefs.still or (main.testing and not main.has_meta("enable_films"))) and not forced:return false
	if playing():finish()
	app=main
	camera=app.town.cam
	reel.clear()
	finish_event=kind
	ledger_house=-1
	var s=app.g.s
	match kind:
		"arrival":
			open_valley("回风镇　·　第一年夏天","太阳一年比一年暗。今天是盛夏，山口刚下过一场雪。",5.6)
			station("北站　·　清晨","夜里断了电。站钟停在四点十二分，天都亮了，还没走。",6.2)
		"home":
			shot("西口街　·　旧屋","钥匙还挂在门柱上。以前谁下夜班回来，都能进去暖暖手。",lens(Vector3(-10.14,1.92,18.18),Vector3(-11.041,1.49,16.56),41.),lens(Vector3(-10.49,1.66,17.81),Vector3(-11.041,1.47,16.56),36.),4.7,"front")
			entry_book("暖房登记簿","老镇长把两千四百个名字都写进了名册。这一格，留给你填。",4.7)
		"farewell":
			train_view("第一趟客车","人都到齐了。有人从车厢里敲了两下玻璃。",6.8)
			shot("二一六号客车","隔着一层雾，看不清嘴型。她挥了挥手。",lens(Vector3(-1.018,3.153,2.406),Vector3(-.60,3.028,.984),33.),lens(Vector3(-.937,3.137,2.047),Vector3(-.615,3.025,.962),29.),6.1,"saloon")
		"closure":
			station("第三年　·　春季第一天","站务员照常开了窗。第一家人的铺盖还没解开，广播响了。",5.3)
			shot("庇护所联合政府　·　全境广播","“按现行生活保障标准，各地下城常住人口已达上限。”",lens(Vector3(-.309,1.878,1.072),Vector3(-1.42,1.477,-1.073),44.),lens(Vector3(-.806,1.773,.49),Vector3(-1.537,1.48,-1.14),36.),6.4,"interior")
			open_valley("全境广播　·　第二遍","“即日起，停止接收新的地表居民。”",5.8)
		"audit":
			shot("第七城　·　接待处","这儿听不见山上的风。换班时，只有从拱顶传下来的水声。",lens(Vector3(.075,1.56,5.045),Vector3(0,2.376,-2.643),65.),lens(Vector3(.16,1.734,4.62),Vector3(0,2.016,-2.412),54.),5.5,"seventh")
			shot("每日水账","“一人一天五份。您自己算算看，今天能再接几口人？”",lens(Vector3(4.45,2.02,-.02),Vector3(3.54,2.10,-3.359),36.),lens(Vector3(4.09,2.068,-.538),Vector3(3.49,2.079,-3.35),35.5),5.8,"seventh")
		"water_turn":
			shot("居民会　·　听证前","窗口前有个人轻轻碰了一下搪瓷杯。“留四格就够。第五格，我签了。”",lens(Vector3(-1.25,1.57,.248),Vector3(.016,1.321,-.037),51.),lens(Vector3(-1.216,1.462,.001),Vector3(.021,1.348,-.098),47.5),6.2,"seventh")
		"joint","steady":
			shot("扩建后的第一班","接待厅把水票换成了新的。取水口的杯子还是原来那只。",lens(Vector3(2.18,1.84,.658),Vector3(3.59,1.58,-3.76),44.),lens(Vector3(2.61,1.78,.24),Vector3(3.59,1.67,-3.76),41.),4.9,"seventh")
		"gate_notice":
			shot("第七城　·　交接日","窗口照常开了。不同的是，今天，坐在这张桌子后面的是你。",lens(Vector3(3.937,1.977,3.238),Vector3(-1.277,1.556,-1.616),49.),lens(Vector3(3.43,1.92,2.85),Vector3(-.902,1.54,-1.42),43.),5.4,"seventh")
		"last":
			train_view("第二十年  /  秋末","最后一趟跨山列车就要进站。",7.4)
		"pole":
			open_valley("极点降温  /  第一日","大雪封山。接下来的九十天，没人能再穿过峡口。",6.5)
			shot("一号锅炉房","“把手搓热了再接班。今晚谁也别睡在风口。”",lens(Vector3(-35.477,1.62,26.57),Vector3(-36.30,1.34,23.5),39.),lens(Vector3(-35.95,1.71,25.93),Vector3(-36.30,1.34,23.5),37.),5.8,"front")
		"seven":
			var msg="末班车停在山谷的另一端。入夜后，气温会继续下降。"
			if app.g.g_source():
				msg="“咱们存下的夏天，还剩多少？”值班员低头看了眼表。还剩 %d 份。"%s.stock.heat
			elif app.g.built("geo")>0:msg="井下的水仍在流动。今夜，每一座泵都得有人值班。"
			train_view("最后七夜  /  第八十四日",msg,7.6)
		"spring":
			power("第二十年  /  春季","整整九十天以后，栏杆上的冰开始滴水。",6.5)
			station("回风北站","第一封回信到了。再过三个月，这本名册就要交给下一班。",6.)
		"withdrawal":
			var record=s.live.disaster
			var cause_id=s.notes.collapse
			var first={"water":"河东泵房","heat":"一号锅炉房","food":"粮食总仓"}[cause_id]
			var detail=record.get("cause","")
			if cause_id=="water":
				shot(first,detail,lens(Vector3(53,13,7),Vector3(32,3,-13),40.),lens(Vector3(45,10,9),Vector3(32,3,-13),39.),5.2)
			elif cause_id=="heat":power(first,detail,5.2)
			else:
				shot(first,detail,lens(Vector3(-17,13,-24),Vector3(-34,3,-40),39.),lens(Vector3(-22,10,-24),Vector3(-34,3,-40),38.),5.2)
			var houses=s.live.get("shortages",{}).get("homes",{})
			var order=app.g.ESSENTIAL.keys().find(cause_id)
			for i in houses:
				if houses[i][order]<=0 or app.g.family_count(i)<=0:continue
				var family=s.homes[i]
				ledger_house=i
				entry_book("最后一份领用簿",family.address+"，"+app.g.household(i)+"，"+app.g.delivery_info(houses[i])+"。",5.4)
				break
			station("回风北站","站务员把三条街的名册分成三份，递给各街领队。汽笛响了很久。",5.7)
			open_valley(D.date(s.turn,true)+"    回风镇","居民分头撤离。最后一个人走之前，把北站的钟停了下来。",6.3)
		"finish":
			if "科技胜利" in s.wins and app.g.g_source():
				app.town.set_train("heat",true,true)
			elif "外交胜利" in s.wins:app.town.set_train("passenger",true,true)
			var family=s.certificates[0] if not s.certificates.is_empty() else []
			var receipt="当年，我们决定暂缓签发暖房证。"
			if not family.is_empty(): receipt="第一年，"+app.g.household(family[1])+"领走了旧屋钥匙。"
			if family.is_empty():old_house("终章　·　一间暖房",receipt)
			else:entry_book("终章　·　那一格填上了谁",receipt,6.5)
			var job=s.register[1]
			var girl=s.homes[0]
			var phrase="当年八岁的林岚，今年 %d 岁了。她在名册的职业栏填了“%s”。"%[app.g.age(1),job[2]]
			if job[3]!="": phrase="林岚的名字留在了"+D.date(job[4])+"的名册上。"
			elif girl.status=="train":phrase="林岚一家已经上车了。到交班这天，北站还在等回信。"
			elif girl.status!="local":phrase="林岚一家到了"+girl.at+"。车票的存根，北站一直留着。"
			elif app.g.age(1)<18:phrase="林岚仍和母亲一起，在"+girl.address+"生活。"
			station("一户人的去向",phrase)
			if "科技胜利" in s.wins:
				if app.g.g_source():
					shot("运夏线","曾经运走一车车旅客的铁轨，如今把夏天送回山谷。",lens(Vector3(1.6,10.84,-60.5),Vector3(-21.7,3.7,-51.84),39),lens(Vector3(-4.45,11.15,-60.5),Vector3(-15.5,2.7,-49.2),40),7.7)
				else:power("岩层深处","新井接上了旧厂的热管。最冷的七夜，地表依旧有人居住。")
			if "外交胜利" in s.wins:
				train_view("共同安置","联合安置区寄回了 %d 人的接收回执。"%s.award)
			if "征服胜利" in s.wins:
				power("同一份公报","交接册上新增 %d 名居民。剩下的物资怎么分，以后由我们签字。"%s.outlying)
			var data=app.g.qualify()
			var left=data.u-data.g
			var remembered="那本名册上，一共有 %d 个名字。这个春天，每个人都有地方回家。"%data.u if left==0 else "交班这一天，%d 个人里，还有 %d 人没能过上安稳的日子。"%[data.u,left]
			open_valley("回风镇　·　"+D.date(s.turn,true),remembered if not s.failed else s.reason)
		_: return false
	if reel.is_empty(): return false
	old_view=[app.town.goal_target,app.town.goal_zoom,app.town.goal_pitch,app.town.goal_yaw]
	current_shot=-1
	app.town.street_mode=true
	app.town.reset_sight()
	index=0
	at=0.0
	app.stop()
	advance(0.)
	return true

func playing() -> bool:
	return index>=0 and index<reel.size()

func advance(dt:float) -> void:
	if not playing(): return
	at+=dt
	var v=reel[index]
	if at>=v[4]:
		next()
		if not playing():return
		v=reel[index]
	var f=clampf(at/v[4],0.,1.)
	f=lerpf(f,f*f*(3.-2.*f),0.63)
	var world=app.town
	var location=v[5]
	var indoors=location in ["interior","saloon","seventh"]
	if index!=current_shot:
		current_shot=index
		app.speech.say_shot(finish_event,index,v)
		world.rooms.select(world,location)
		if location=="interior":world.rooms.fill_in(app.g,ledger_house)
		if location=="seventh":
			world.rooms.below.sync(app.g.quota_data())
		if location=="saloon" and world.train_status=="approach" and world.train_time<7.85:
			world.train_time=7.85
			world._move_train(0.)
		world.close_focus(indoors or location=="front")
		if finish_event=="closure" and index==1:app.sound.effect("radio")
		if finish_event=="withdrawal":
			world.weather(world.evacuated(world.current_weather,index<reel.size()-1),true)
			if index==reel.size()-2:app.sound.effect("bell")
	var frame=world.rooms.below.global_position if location=="seventh" else world.cars[0].global_position if location=="saloon" else world.buildings.house.position if location=="interior" else Vector3.ZERO
	var eye=frame+v[2][0].lerp(v[3][0],f)
	# These two paths are in the platform aisle and above the open rail bed.
	# The general orbit camera treats the station as one solid volume.
	var platform=eye.z>-49. and eye.z< -46. and absf(eye.x)<22. and eye.y<4.2
	var rail=eye.z>=-60.65 and eye.z<=-48.0 and eye.y>6.8
	camera.position=eye if platform or rail or location!="" else app.town.exterior(eye,1.42)
	var aim=frame+v[2][1].lerp(v[3][1],f)
	camera.look_at(aim,Vector3.UP)
	camera.fov=lerpf(v[2][2],v[3][2],f)
	if location=="seventh":world.street_lighting("seventhFilm"+str(index),aim,eye.distance_to(aim),camera.fov)
	if location=="front":world.street_lighting("film"+str(index),aim,eye.distance_to(aim),camera.fov)
	if indoors:world.snow_pack.hide()
	world.snow_pack.position=camera.position-camera.global_basis.z*28.

func next() -> void:
	if not playing():return
	if index+1>=reel.size():finish()
	else:index+=1;at=0.

func finish() -> void:
	index=-1
	app.speech.end_shot()
	var town=app.town
	town.rooms.select(town,"")
	if finish_event=="withdrawal":town.weather(town.evacuated(town.current_weather,false),true)
	town.close_focus(false)
	town.street_mode=false
	town.goal_target=old_view[0]
	town.goal_zoom=old_view[1]
	town.goal_pitch=old_view[2]
	town.goal_yaw=old_view[3]
	town.move_camera(0,true)
	app.ui.hover=""
	app=null
	camera=null
	reel.clear()
