extends RefCounted
## Street-level observation, usable from the title, campaign or the final town.
## Camera time, lighting studies and inspection never advance the campaign.
const IDS=["north","train","saloon","signal","house","interior","hall","school","boiler","pump","mill","river","valley","seventh"]
const NAMES=["回风北站","谷地列车","二一六号客车","北站钟楼","老镇长的暖房","暖房里的人家","公议厅","山谷学校","一号锅炉房","河东泵房","机修总厂","山河铁桥","回风镇全景","第七城接待厅"]
const PLATES=["候车长椅","行车记录","靠窗的位置","授时室","户籍旧址","收音机旁","九席代表","实习工班","共用热源","净水供应","机械修配","峡谷东口","北纬四十八度","地下接收窗口"]
const BUILDINGS={
	"north":[Vector3(18.46,3.44,-47.48),Vector3(-6.61,3.43,-49.08),43.],
	"train":[Vector3(13.288,4.462,-61.181),Vector3(3.776,3.503,-54.003),35.],
	"signal":[Vector3(23.41,8.25,-54.46),Vector3(0,7.69,-68.14),45.],
	"house":[Vector3(-19.13,5.51,26.21),Vector3(-9.76,2.6,13.),37.],
	"school":[Vector3(27.1,7.65,70.94),Vector3(15.691,6.557,51.35),43.],
	"hall":[Vector3(3.502,8.656,22.185),Vector3(10.169,6.342,11.741),59.],
	"pump":[Vector3(51.672,7.624,-7.17),Vector3(37.563,3.864,-14.363),41.],
	"mill":[Vector3(-22.779,11.087,-2.914),Vector3(-34.71,6.134,-21.678),43.],
	"boiler":[Vector3(-13.902,20.411,39.129),Vector3(-34.077,12.316,11.259),48.],
	"river":[Vector3(66.45,20.71,-27.8),Vector3(49.89,3.66,-55.2),48.],
	"valley":[Vector3(-102.55,24.1,50.15),Vector3(-66.13,3.71,12.95),43.]
}
const SKY=["冬夜","夏日","风雪","拂晓"]
# A third set of cameras keeps small, hand-modelled objects legible. These
# share the active meshes, poses, clock and plant lighting with the map.
const DETAILS={
	"north":[Vector3(11.17,2.57,-47.40),Vector3(8.51,2.39,-47.47),27.3,"检票夹","站务员每念完一个名字，就用拇指在纸上压一道印。厚手套握不住铅笔。"],
	"interior":[Vector3(-1.315,1.971,-.394),Vector3(-1.31,1.314,-.628),39.,"那本名册","手腕总搁在同一个地方。纸还没翻破，桌沿的漆先磨掉了。"],
	"saloon":[Vector3(1.332,3.104,.229),Vector3(.698,2.932,.983),42.,"窗边","那封家书的折痕已经发白。念到好笑的地方，他抬头看了看，还想找个人说说。"],
	"train":[Vector3(18.434,1.223,-58.242),Vector3(22.347,1.285,-54.153),32.,"转向架","上一次解冻，轮缘上沾了南坡的泥。孩子们拿小铁盒盛了一点，带回学校种麦子。"],
	"signal":[Vector3(2.68,10.34,-56.76),Vector3(.02,9.28,-62.57),32.,"站钟","表匠把钟拨准了，又爬下楼来，在候车室里挨个替人校表。"],
	"house":[Vector3(-10.49,1.66,17.81),Vector3(-11.041,1.47,16.56),35.,"黄铜钥匙","老镇长嘱咐，钥匙用完要挂回门柱。夜班回来的人摸黑也找得到。"],
	"hall":[Vector3(14.35,13.38,17.55),Vector3(9.921,12.29,10.74),43.,"议事灯","公议厅散会很晚。远处的人看见塔灯熄了，才知道名单已经定下来了。"],
	"school":[Vector3(17.28,12.61,57.83),Vector3(16.,11.947,52.75),35.,"下课铃","最冷的时候，铃绳要先在掌心里捂一会儿，才能拉动。"],
	"boiler":[Vector3(-35.95,1.71,25.93),Vector3(-36.30,1.34,23.5),37.,"炉前换班","炉前的人不戴表。换班的同事进门时，镜片上会立刻蒙一层白雾。"],
	"pump":[Vector3(41.82,4.36,-10.91),Vector3(40.01,3.952,-12.77),38.,"压力表","师傅让学徒记下指针发抖的时刻。那通常是全镇第一批人起床烧水的时候。"],
	"mill":[Vector3(-32.59,1.42,-11.36),Vector3(-34.094,.79,-14.04),32.,"备用接管","一号到四号，按出厂先后摆好。领用的人得在后面写上自己的工号。"],
	"river":[Vector3(67.17,2.23,-56.392),Vector3(27.512,2.721,-56.56),48.,"双轨之间","铁桥的两端各有一个值班室。昨夜西头报了风雪，东头还能看清北站的灯。"],
	"valley":[Vector3(17.711,1.752,6.584),Vector3(22.39,1.512,2.423),37.,"运货卡车","出车前，司机总要先把门把手上的冰敲掉。副驾驶的位置给夜里搭车回家的人留着。"]
}
const TEXT=[
	"站务员把手里的票翻了个面。再等一会儿，广播里就会念出下一个名字。" ,
	"进山的轨道在这里分作两支。左边停客车，右边是装煤的料斗。",
	"有人把围巾留在座位上，替下车打水的同伴占着。站务员从这头数到那头，又数了一遍。",
	"表针重新走动以后，三条街的工班都听它换班。",
	"窗下这间屋子有一段独立的暖管。老镇长交回钥匙以后，谁能住进来？",
	"桌上那台收音机要预热半分钟。每天早晨，镇长就坐在这里等北站报名字。",
	"代表有九席。一次常规表决至少需要五票，留下的承诺由接班人继续履行。",
	"孩子们在这里学会读压力表。失温的晚上，也有人把课桌拼成床。",
	"热水从锅炉房送往三条街。炉火再旺，旧支管每班也有输送上限。",
	"手压取水点还在。只有恢复供电，泵站才能给全镇供水。",
	"这里能车出替换接头。要做出能在极夜工作的新设备，还要去山外找老师。",
	"钢梁从河谷两边合拢。山外寄回的第一封信和最后一列货车，都要经过这座桥。",
	"太阳已经暗了十八年。沿着河往上游看，北站那排灯还亮着。"
]
var visit=preload("res://world/water_visit.gd").new()
var nearby=preload("res://world/encounters.gd").new()
var question=-1
var reply_time=.0
var active=false
var preview=false
var clean=false
var manual=false
var auto=false
var index=0
var weather_id=0
var elapsed=0.
var t=0.
var turn=Vector2.ZERO
var architecture=false
var detail=false
var zoom=1.
var target_zoom=1.
var goal=Vector2.ZERO
var mask=0.
var last_title=false

func enter(root,where:String="") -> void:
	if active:return
	if root.film.playing() or root.replay_target!="":return
	if root.ui.state=="play" and root.g!=null and not root.g.s.events.is_empty():
		if where!="seventh" or not allows_event(root):return
	root.speech.cancel()
	preview=root.ui.state=="title"
	last_title=root.looking_back
	visit.source_tab=root.ui.tab if root.ui.page=="summit" else -1
	if where=="seventh" and not can_visit(root):where="north"
	root.stop()
	root.clear_panels()
	root.ui.layer=""
	root.ui.hud_visible=true
	root.ui.narrator=0.
	root.ui.status_left=0.
	root.town.street_mode=true
	root.town.reset_sight()
	active=true
	clean=false
	auto=false
	architecture=false
	detail=false
	elapsed=0.
	weather_id=0
	if preview:sky(root,0)
	pick(root,where if where in IDS else "north")
	advance(root,0.)
func allows_event(root)->bool:
	if root.g==null or root.ui.lesson or not root.g.flag("account") or root.g.s.events.is_empty():return false
	return root.g.s.events[0].get_slice(":",0) in ["audit","water_turn","withdraw","joint","no_transfer","steady","gate_notice","review","trainn"]

func can_visit(root)->bool:
	return preview or (root.g!=null and not root.ui.lesson and root.g.flag("account"))

func underground()->bool:
	return active and IDS[index]=="seventh"

func exit(root,back_to_file:=true):
	if not active:return
	end_speech(root.town)
	root.speech.cancel()
	root.speech.close_subject=""
	active=false
	auto=false
	clean=false
	root.town.street_mode=false
	root.town.rooms.select(root.town,"")
	root.town.close_focus(false)
	root.drag=0
	root.ui.hover=""
	root.ui.held=""
	root.ui.hud_visible=true
	if preview:
		root.open_title()
	else:
		root.looking_back=last_title
		root.town.move_camera(0.,true)
		if back_to_file and visit.source_tab>=0 and not last_title and not root.g.s.ended:
			root.open_page("summit","",visit.source_tab)
		root.ui.queue_redraw()
	visit.source_tab=-1
func sky(root,number:int):
	if not preview:return
	weather_id=posmod(number,SKY.size())
	var d=[
		[0.78,0.98,0.34,0.52],
		[0.035,0.03,0.06,0.34],
		[0.24,1.,0.96,1.6],
		[0.48,0.63,0.15,0.4]
	][weather_id]
	var snapshot={"grid":true,"mill":true,"pump":true,"heat":1.0,"station":true,"people":1.0,"migrate":true,"waiting":14,"wind":d[3],"night":d[0],"snow":d[1],"storm":d[2],"showcase":true}
	root.town.weather(snapshot,elapsed<0.05)
func pick(root,id:String):
	if not id in IDS:return
	if id=="seventh" and not can_visit(root):
		root.ui.message("先到联席会议核对第七城的水账。",true)
		return
	end_speech(root.town)
	var before=index
	if id=="seventh" or IDS[before]=="seventh":
		architecture=false
		detail=false
		visit.asked=-1
	index=IDS.find(id)
	reset_angle()
	if id=="saloon" and preview and (not root.town.rooms.passenger_present(root.town) or root.town.train_status!="wait"):
		root.town.set_train("passenger",true,true)
	root.town.rooms.select(root.town,id)
	if id=="interior":root.town.rooms.fill_in(null if preview else root.g)
	if id=="seventh":
		visit.open(null if preview else root.g)
		if not preview and not root.g.s.events.is_empty():visit.can_file=false
		root.town.rooms.below.sync(visit.real)
	root.town.close_focus(id not in ["river","valley"])
	if index!=before or elapsed<0.1:
		t=0.
		mask=0. if root.prefs.still else 0.95
		root.sound.effect("open")
		if preview and detail and id=="school":ring_school(root)
func ring_school(root):
	if root.town.school_ring>1.:return
	root.town.school_ring=4.4
	root.sound.effect("bell")
func reset_angle():
	manual=false
	goal=Vector2.ZERO
	turn=Vector2.ZERO
	target_zoom=1.
	zoom=1.
func skip(root,delta:int):
	var target=posmod(index+delta,IDS.size())
	if IDS[target]=="seventh" and not can_visit(root):target=posmod(target+delta,IDS.size())
	pick(root,IDS[target])
func orbit(motion:Vector2):
	if clean or active:
		manual=true
		auto=false
		goal.x=clampf(goal.x-motion.x*0.0022,-1.09,1.09)
		goal.y=clampf(goal.y-motion.y*0.0022,-0.63,0.63)
func dolly(closer:bool):
	manual=true
	auto=false
	target_zoom=clampf(target_zoom*(0.89 if closer else 1.1236),0.55,1.48)
func end_speech(world):
	nearby.leave()
	if question>=0:
		world.rooms.below.actors.actors[0].end_line()
		question=-1
		reply_time=0.

func direct_reply(world,eye:Vector3,dt:float):
	if nearby.selected>=0:nearby.direct(eye,dt)
	if not underground():return
	var actor=world.rooms.below.actors.actors[0]
	if question!=visit.asked:
		question=visit.asked
		reply_time=.0
		if question<0:actor.end_line()
		else:actor.begin_line(visit.details[question],[.23,-.06,.115][question])
	if question>=0:
		reply_time+=dt
		actor.line_time=reply_time
		actor.listener=eye

func route(root,what:String):
	if what.begins_with("near_"):
		var k=int(what.trim_prefix("near_"))
		if k<0 or nearby.selected==k:nearby.leave()
		elif not nearby.start(root,IDS[index],k):return
		architecture=false
		detail=false
		auto=false
		t=.0
		reset_angle()
		mask=.52 if not root.prefs.still else 0.
		root.sound.effect("tap")
		return
	if what in ["alternative","detail","auto","dispatch"]:nearby.leave()
	if underground() and water_action(root,what):return
	match what:
		"exit":exit(root)
		"next":skip(root,1)
		"previous":skip(root,-1)
		"original":reset_angle()
		"alternative":
			architecture=true if detail else not architecture
			visit.asked=-1
			detail=false
			auto=false
			reset_angle()
			mask=.73 if not root.prefs.still else 0.
			root.sound.effect("tap")
		"detail":
			detail=not detail
			visit.asked=-1
			auto=false
			reset_angle()
			mask=.73 if not root.prefs.still else 0.
			if preview and detail and IDS[index]=="school":ring_school(root)
			else:root.sound.effect("tap")
		"auto":auto=not auto;t=0.;reset_angle()
		"blank":clean=not clean
		"refresh":sky(root,weather_id+1)
		"dispatch":
			if preview:
				mask=0. if root.prefs.still else 1.
				root.town.set_train(["passenger","cargo","heat"][posmod(["passenger","cargo","heat"].find(root.town.train_kind)+1,3)],true,false)
		_:pick(root,what)
func water_action(root,what:String)->bool:
	if what.begins_with("study_"):
		var chamber=root.town.rooms.below
		chamber.study=clampi(what.trim_prefix("study_").to_int(),0,chamber.STUDIES.size()-1)
		detail=false
		architecture=false
		visit.asked=-1
		auto=false
		reset_angle()
		mask=.67 if not root.prefs.still else 0.
		root.sound.effect("tap")
		return true
	if what in ["backwater","filewater","gotrain"]:
		if not visit.can_file:return true
		var next_page=3 if what=="gotrain" else 0
		exit(root,false)
		root.open_page("summit","",next_page)
		return true
	if what=="household":
		if visit.can_file and visit.family_id>=0:
			var id=visit.family_id
			exit(root,false)
			root.command("home_file:"+str(id))
		return true
	if what=="take_desk" and preview:
		exit(root)
		root.open_page("chapters","",1)
		root.begin_excerpt("aqueduct")
		return true
	if what in ["ask","question0","question1","question2","silence"]:
		auto=false
		if detail:
			visit.restore()
			root.town.rooms.below.sync(visit.real)
		architecture=false
		detail=false
		reset_angle()
		root.speech.close_subject=""
		visit.asked=-1 if what=="silence" else 0 if what=="ask" else int(what.right(1))
		root.sound.effect("paper")
		return true
	if what.begins_with("pencil_") and detail:
		auto=false
		var old=visit.reading
		visit.change(what.trim_prefix("pencil_"))
		root.town.rooms.below.sync(visit.reading)
		root.sound.effect("counter" if old.used!=visit.reading.used or old.daily!=visit.reading.daily else "tap")
		return true
	if detail and what in ["alternative","detail","auto"]:
		visit.restore()
		root.town.rooms.below.sync(visit.real)
	if what=="auto" and not auto:
		detail=false
		visit.asked=-1
	return false

func lens(world) -> Array:
	var id=IDS[index]
	if nearby.selected>=0:
		var framing=nearby.lens(world)
		if not framing.is_empty():return framing
		nearby.leave()
	if id=="seventh":
		var base=world.rooms.below.global_position
		var shot=world.rooms.below.lens(detail,architecture,not clean and (detail or visit.asked>=0))
		return [base+shot[0],base+shot[1],shot[2]]
	if id=="saloon" or id=="interior":
		var cabin=id=="saloon"
		var frame=world.cars[0].global_position if cabin else world.buildings.house.global_position
		if cabin and not world.rooms.passenger_present(world):
			if detail:return [Vector3(14.061,2.691,-47.764),Vector3(9.809,2.124,-44.857),42.]
			return BUILDINGS.north if architecture else [Vector3(8.4,2.55,-51.4),Vector3(8.72,2.08,-48.02),36.6]
		var take=DETAILS[id]
		if not detail:
			if cabin:
				take=[Vector3(5.469,3.257,-.051),Vector3(-2.31,3.13,.082),59.] if architecture else [Vector3(-.937,3.137,2.047),Vector3(-.615,3.025,.962),30.]
			else:
				take=[Vector3(-2.96,2.17,2.52),Vector3(.11,1.65,-.8),59.] if architecture else [Vector3(-.47,1.89,1.08),Vector3(-1.42,1.477,-1.073),41.]
		return [frame+take[0],frame+take[1],take[2]]
	if detail:return DETAILS[id]
	if architecture and id in BUILDINGS:
		var shape=BUILDINGS[id]
		if id=="school" and not world.plotdata.is_empty():
			return [Vector3(24.03,7.65,60.32),Vector3(16.51,6.334,52.20),56.9]
		return shape
	if world.people.has_method("viewpoint"):
		var layout=world.people.viewpoint(id)
		if layout.size()>=3:return layout
	match id:
		"north":return [Vector3(13.1,2.52,-47.4),Vector3(8.65,2.21,-47.52),35.]
		"train":
			if not world.train.visible or world.train.position.x>24.:
				return [Vector3(16.2,8.93,-60.91),Vector3(-12.3,4.23,-52),43.]
			var pos=clampf(world.train.position.x,-26.,18.0)
			return [Vector3(32.69,3.612,-60.033),Vector3(pos+3.712,2.726,-54.394),39.]
		"signal":return [Vector3(7.5,11.6,-49.4),Vector3(0,10.63,-63.7),38.]
		"house":return [Vector3(-17.89,3.22,20.64),Vector3(-10.4,2.69,14.11),45.]
		"hall":return [Vector3(1.67,2.33,22.03),Vector3(9.8,4.05,16.24),47.]
		"school":return [Vector3(26.1,2.07,60.33),Vector3(16.89,4.8,53.39),47.]
		"boiler":return [Vector3(-42.6,3.42,25.88),Vector3(-35.11,4.11,19.4),48.]
		"pump":return [Vector3(41.2,2.6,-1.65),Vector3(32.1,3.72,-8.),39.]
		"mill":return [Vector3(-27.43,3.28,-10.19),Vector3(-35.11,3.28,-18.),44.]
		"river":return [Vector3(52.05,6.82,-16.14),Vector3(48.34,4.82,-53.93),42.]
	return [Vector3(103.2,62.17,115.6),Vector3(-9.,7.,-16.),39.]
func advance(root,dt:float):
	if not active:return
	var world=root.town
	t+=dt
	elapsed+=dt
	mask=maxf(mask-dt*2.73,0.)
	if auto and t>=8.5:skip(root,1)
	if auto and t>8.12 and not root.prefs.still:mask=clampf((t-8.12)*2.6,0.,1.)
	if nearby.selected>=0 and nearby.actor(world,IDS[index],nearby.selected)==null:nearby.leave()
	var l=lens(world)
	var ease=1. if root.prefs.still else 1.-exp(-10.6*dt)
	turn=turn.lerp(goal,ease)
	zoom=lerpf(zoom,target_zoom,ease)
	var motion=0.0 if manual or root.prefs.still else (.31 if detail else 1.)
	if (underground() and not architecture) or nearby.selected>=0:motion*=.22
	var ease_move=sin(t*.38)
	var eye=l[0]
	var aim=l[1]
	# At conversational distance, zoom towards the speaker's cheekbones
	# instead of the middle of the torso. Leave the standard shot, hands
	# and free right-button offsets untouched.
	if zoom<.93:
		var subject=nearby.speaker
		if underground() and not architecture and not detail and (world.rooms.below.study==1 or visit.asked>=0):
			subject=world.rooms.below.actors.actors[0]
		if is_instance_valid(subject):
			var landmark=subject.to_global(subject.get_bone_global_pose(3)*Vector3(.0,.039,-.104))
			var focus=world.to_local(landmark)
			var strength=1.-smoothstep(.55,.93,zoom)
			if not clean and underground() and visit.asked>=0:strength*=.416
			aim=aim.lerp(focus,.815*strength)
	var normal=(aim-eye).normalized()
	var right=normal.cross(Vector3.UP).normalized()
	eye+=right*motion*ease_move*(1.11 if IDS[index]=="valley" else 0.078)
	eye.y+=motion*cos(t*0.52)*0.026
	var direction=(aim-eye).normalized().rotated(right,turn.y).rotated(Vector3.UP,turn.x)
	world.cam.position=eye
	direct_reply(world,eye,dt)
	world.cam.look_at(eye+direction,Vector3.UP)
	world.cam.fov=clampf((l[2]+0.81*motion*cos(t*0.45))*zoom,18.,66.)
	world.snow_pack.position=eye+direction*24.
	world.street_lighting(IDS[index]+str(architecture)+str(detail)+str(nearby.selected),aim,eye.distance_to(aim),world.cam.fov)

func plate(world)->String:
	if nearby.selected>=0:return nearby.LINES[IDS[index]][nearby.selected][0]
	if underground():
		if visit.asked>=0:return "接待厅问话"
		return "每日取水处" if detail else "配给大厅" if architecture else world.rooms.below.STUDIES[world.rooms.below.study][0]
	if IDS[index]=="saloon" and not world.rooms.passenger_present(world):return "站台行李处"
	if not detail:return PLATES[index]
	if IDS[index]=="train" and not world.train.visible:return "空轨"
	return DETAILS[IDS[index]][3]

func line_for(root) -> String:
	if nearby.selected>=0:return "“"+nearby.quote+"”"
	if underground():
		if visit.asked<0 and not detail and not architecture:
			match root.town.rooms.below.study:
				1:return "袖口别着一只小夹子。每到交班，值班员就把没等到人的那几张收据夹在一起。"
				2:return "孩子把搪瓷杯抱在胸前。大人把水票转了个方向，好让她看清上头的格子。"
				3:return "水票递过去的时候，两个人都捏着纸角。等对面拿稳了，这边的手才松开。"
				4:return "杯口磕掉了一小块蓝釉。每天清早，都有人把这只杯子洗干净，放回原处。"
				5:return "每趟车回来，给回风镇的信放一格，给南坡的放一格。等寄出去，木格子又渐渐满了。"
		return visit.line()
	if IDS[index]=="saloon" and not root.town.rooms.passenger_present(root.town):
		return "今天站台上没有客车。行李上的名牌还在，主人已经回镇里找住处了。" if root.g and not root.ui.lesson and root.g.s.closure else "这会儿没有客车。人先去打水了，临走托人照看行李。"
	if detail and preview:
		if IDS[index]=="train" and not root.town.train.visible:return "轨边只剩下枕木。点“下一列进站”，就能在这里看见车轮从面前经过。"
		return DETAILS[IDS[index]][4]
	if preview or not root.g or root.ui.lesson:return TEXT[index]
	var g=root.g
	var s=g.s
	match IDS[index]:
		"north":
			if s.closure:return "普通客运已停。已有 %d 人收到了入城回执，另有 %d 户在等新住处。"%[s.underground,s.waitlist]
			return "北站灯"+("已经亮起" if "L" in s.grid else "还没亮")+"。车站仍在接受入城申请。"
		"signal":
			return "跨山铁路封闭，时刻表只剩下谷内的调度。" if g.sealed() else "本季还可调动 %d 趟列车。车票和接收回执都由塔下的电报房核对。"%s.rail
		"train":
			if not root.town.train.visible:return "站台上没有列车。下一列车抵达时，能在这里看见它进站。"
			return "眼前是"+{"passenger":"客运列车","heat":"装着热模块的谷内列车","cargo":"进山的货车"}.get(root.town.train_kind,"山谷列车")+"。本镇目前有 %d 人在途中。"%s.in_transit
		"interior":
			if s.certificates.size()>0:
				var who=s.certificates[0][1]
				return "屋里还留着初夏那本旧名册。当年那把钥匙交给了"+g.household(who)+"。"
			return TEXT[index]
		"house":
			if s.certificates.size()>0:
				var person=s.certificates[0][1]
				var house=s.homes[person]
				return "当年的第一张证交给"+g.household(person)+"。如今他们登记在"+(house.address if house.status=="local" else house.at)+"。"
		"hall":return "上一次表决有 %d 票赞成。住户还交来 %d 份申诉，等着处理。"%[s.hearings.back()[4],s.objections] if not s.hearings.is_empty() else TEXT[index]
		"school":return "学校现在暂住着 %d 户人家。"%s.at_school.size() if s.school_use else "这里已经带出 %d 名毕业生，现在还有 %d 个班跟着学。"%[s.trained,s.training.size()]
		"boiler":return "本班锅炉预计消耗 %d 份煤。三条街合计缺热 %d 份。"%[root.ui.estimate.hot.burn,root.ui.estimate.hot.gap]
		"pump":return "净水泵"+("已经接通" if root.ui.estimate.pump else "尚未运转")+"。这一班预计取得 %d 份净水。"%root.ui.estimate.water_prod
		"mill":return "%d 组工班正在机修厂值班。仓库里还存着 %d 件零件。"%[s.jobs.shop,s.stock.parts]
		"valley":return "山谷上空，%d °C。在这里过冬的还有 %d 人。"%[root.ui.estimate.weather.temp,s.resident_total]
	return TEXT[index]
