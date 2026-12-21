extends RefCounted
## Teaching observes the normal campaign. A prompt advances only after the
## town really changes. A tour does not issue orders on behalf of a player.
const COUNT=24
const PROJECT="grain"
const TOPICS=["看看回风镇","找到水泵","从煤场调人","等工人到岗","铺一条近路","看看工地","修好发电机","等机组试车","分配两路电","等煤车过桥","给粮食找个地方","看看风往哪儿吹","找一处背风的地方","从室外看到屋里","哪条街需要暖气","顺着管子找原因","给冬天留一组工程队","看看全镇每天吃多少","分清哪一批粮进了仓","四季各收多少粮","排好温室的研究","看试验所先做什么","拆开目标看看","把下一步留在地图上"]

func begin(game):
	game.s.live.guide={"at":0,"hidden":false,"finished":false,"coal_before":0}
	game.s["practice"]=true

func active(app)->bool:
	if not app.practice or not app.g or app.ui.lesson or not app.g.s.has("live") or not app.lens.preview.is_empty():return false
	var guide=app.g.s.live.guide
	return not guide.is_empty() and not guide.hidden and not guide.finished and not app.g.s.ended

func front(view):
	var app=view.host
	var b=view.folio("新手教学","回风镇    /    第一年夏天","book",1230.,767.)
	var x=b.position.x
	var y=b.position.y
	var width=b.size.x
	var p=Rect2(x,y,476.,b.size.y-22.)
	view.art(p,"handover",Color.WHITE,.43)
	view.draw_texture_rect(view.bottom_shade,Rect2(x,p.end.y-275.,p.size.x,275.),false)
	view.frame(x,y,p.size.x,p.size.y,view.RAIL,1.)
	view.text(x+27.,p.end.y-102.,"第一年    夏    06:00",17,view.GOLD)
	view.text(x+25.,p.end.y-48.,"先让镇子有水喝",31,view.IVORY,424.,0,view.serif_bold)
	var ox=x+519.
	var span=width-535.
	view.text(ox,y+43.,"天亮了，先去泵房看看。",27,view.IVORY,span,0,view.serif_bold)
	view.prose(ox,y+95.,span,"太阳暗下去，山外的人陆续搬进了地下城。昨晚，老镇长病逝了。他托你照顾回风镇的 2,400 位居民。",19,view.PAPER,32.,3)
	view.prose(ox,y+204.,span,"山外停了电，河东泵房只好靠人打水，每小时少 50 份。第三夜有趟煤车过桥，司机看见站灯才会停车。",19,view.PAPER,32.,3)
	view.line(ox,y+296.,ox+span,y+296.,view.SEAM)
	view.text(ox,y+336.,"你会亲手做这几件事",19,view.GOLD,span,0,view.serif_bold)
	for i in 3:
		var cy=y+376.+i*36.
		view.icon(["people","build","power"][i],ox+13.,cy-6.,19.,view.GOLD)
		view.text(ox+38.,cy,["移动地图，给泵房派人，让时间走起来。","修一条木板路，看工人沿路走到工地。","接电、建粮仓、查暖气，再学看账和安排研究。"][i],18,view.CHALK,span-36.)
	view.text(ox,y+492.,"做到供暖这一步后，可以接着学经营，也可以自己玩。教学进度单独保存。",16,view.ASH)
	var resume=app.practice_slot!=""
	if resume:
		view.button(ox,y+514.,span*.59-6.,57.,"继续上次教学","teach:resume",1,"play")
		view.button(ox+span*.59+6.,y+514.,span*.41-6.,57.,"重新学习","teach:begin",4,"cycle")
	else:view.button(ox,y+514.,span,57.,"开始新手教学","teach:begin",1,"play")
	view.button(ox,y+583.,span,40.,"只练冬季供暖   ·   守住西口街三天","teach:winter",4,"heat","在三天里保住西口街的水和暖气。",false,16)

func checkpoint(app,next:int):
	var guide=app.g.s.live.guide
	guide.at=next
	app.stop()
	app.rate=0 if next==3 else 1
	var menu=app.ui
	if next in [3,4,5,6,9,10,11,17]:
		app.clear_panels()
		menu.layer=""
		if next==3:
			app.town.overview()
			app.town.goal_zoom=225.
			app.town.goal_target=Vector3(-18,1,-16)
			app.town.goal_pitch=1.017
		if next==4:app.town.overview()
		if next==5:
			app.town.goal_target=Vector3(8.,.8,-7.)
			app.town.goal_zoom=105.
			app.town.goal_pitch=1.05
			menu.layer="lanes"
		if next==6:app.town.focus("grid",false,81.)
		if next==9:app.town.focus("north",false,83.)
		if next in [10,11,17]:app.town.overview()
		if next==11:
			app.town.goal_pitch=1.03
			app.town.goal_zoom=219.
	if next==14:
		app.town.goal_yaw=.0
		app.town.goal_target=Vector3(-33.,0.,2.)
		app.town.goal_pitch=1.06
		app.town.goal_zoom=201.
	if next in [1,4,6,8,10,11,14,16,17,20,22] and not app.g.s.ended:app.save("auto",true)
	app.sound.effect("tap")
	menu.queue_redraw()

func update(app,event:=""):
	if not active(app) or not app.g.s.events.is_empty() or app.film.playing() or app.street.active:return
	var g=app.g
	var s=g.s
	var phase=s.live.guide.at
	var v=app.ui
	match phase:
		0:
			if event=="pan" or event=="teach:know":checkpoint(app,1)
		1:
			if v.page=="inspect" and v.selected=="pump":checkpoint(app,2)
		2:
			if s.jobs.water>=4 or (s.grid.has("P") and g.at_work("water")>=1):checkpoint(app,3)
		3:
			if g.at_work("water")>=4 or g.output_quote().water_prod>=s.resident_total:checkpoint(app,4)
			elif s.jobs.water<4 and not s.grid.has("P"):checkpoint(app,2)
		4:
			if s.live.paved>0:checkpoint(app,6)
			elif g.planned("road")>0:checkpoint(app,5)
		5:
			if s.live.paved>0:checkpoint(app,6)
			elif g.planned("road")==0:checkpoint(app,4)
		6:
			if g.fixed("generator"):checkpoint(app,8)
			elif g.planned("generator")>0:checkpoint(app,7)
		7:
			if g.fixed("generator"):
				app.inspect("grid")
				checkpoint(app,8)
			elif g.planned("generator")==0:checkpoint(app,6)
		8:
			if s.turn>=6 or (g.flag("want_coal") and "L" in s.grid and "P" in s.grid) or (not g.flag("want_coal") and event=="teach:leave"):
				checkpoint(app,9)
		9:
			if s.turn>=6:checkpoint(app,10)
		10:
			if g.planned(PROJECT)>0 or g.built(PROJECT)>0:checkpoint(app,11)
		11:
			if v.layer=="wind":checkpoint(app,12)
		12:
			if v.layer=="temp":checkpoint(app,13)
		13:
			if v.layer=="heat":checkpoint(app,14)
		14:
			if v.page=="inspect" and v.selected=="west":checkpoint(app,15)
		15:
			if v.page=="inspect" and v.selected=="pipe":checkpoint(app,16)
		17:
			if v.page=="supply" and v.tab==0 and v.accounts.item=="food":checkpoint(app,18)
		18:
			if v.page=="supply" and v.tab==7:checkpoint(app,19)
		19:
			if v.page=="tech":checkpoint(app,20)
		20:
			if v.page=="tech" and ("D2" in g.study_plan() or g.tech("D2") or event=="teach:leave_studies"):checkpoint(app,21)
		21:
			if v.page=="tech" and (v.choice!="" and event.begins_with("study:") or event=="teach:saw_study"):checkpoint(app,22)
		22:
			if v.page=="goals" and v.missions.subject=="food":checkpoint(app,23)

func handle(app,code:String):
	if not app.practice or not app.g or app.ui.lesson:return
	var guide=app.g.s.live.guide
	if guide.is_empty():return
	match code:
		"next_lesson":checkpoint(app,17)
		"ration_book":
			app.clear_panels()
			app.ui.layer=""
			app.open_page("supply","food")
		"crops":
			app.clear_panels()
			app.open_page("supply","",7)
		"studies":
			app.clear_panels()
			app.open_page("tech","D2")
		"plans":
			app.clear_panels()
			app.open_page("goals","food")
		"keep_food":
			app.do_it("tracking","food",-1)
			handle(app,"finish")
			return
		"finish":
			guide.finished=true
			app.clear_panels()
			app.ui.layer=""
			app.town.overview()
			app.save("auto",true)
			app.ui.message("教学进度已经保存。按 "+app.keyname("page:goals")+" 可以随时查看下一步。")
			app.set_running(1)
		"hide":
			guide.hidden=true
			app.ui.message("引导已收起。暂停菜单里可以重新打开。")
		"mute_guide":
			guide.hidden=true
			app.clear_panels()
		"resume_guide":
			app.clear_panels()
			guide.hidden=false
			app.stop()
			update(app)
		"look":
			app.town.overview()
			app.ui.layer=""
		"run":
			if guide.at==3:app.set_running(0)
			else:app.set_running(4)
		"workhelp":
			app.clear_panels()
			app.ui.layer=""
			app.stop()
			if app.g.free_crew()<1:app.open_page("crew")
			else:app.inspect("mill")
		"center":
			app.clear_panels()
			app.ui.layer=""
			app.town.overview()
		"pump":
			app.ui.layer=""
			app.inspect("pump")
		"grid":
			app.ui.layer=""
			app.inspect("grid")
		"west":app.inspect("west")
		"pipe":app.inspect("pipe")
		"return":
			app.clear_panels()
			app.ui.layer=""
			app.stop()
			match guide.at:
				1,2:app.inspect("pump")
				6,8:app.inspect("grid")
				11,12:app.command("mapview:wind")
				13:app.command("mapview:temp")
				14:app.command("mapview:heat")
				15:app.inspect("west")
				16:app.inspect("pipe")
				17:app.town.overview()
				18:app.open_page("supply","food")
				19:app.open_page("supply","",7)
				20,21,22:app.open_page("tech","D2")
				23:app.open_page("goals","food")
				_:app.town.overview()
		"plot":
			app.town.overview()
			app.town.goal_zoom=314.
			app.town.goal_yaw=.04
			app.town.goal_target=Vector3(-4.,2.,21.)
			app.town.goal_pitch=.77
		"select":
			var aim="grid" if app.routes.a==app.routes.NONE or app.routes.a==app.g.lanes.door("pump") else "pump"
			app.routes.handle(app,"pin_"+aim)
		"brief":app.open_page("guide","",4)
	update(app,"teach:"+code)

func clock_copy(app,reason:String,task:="")->Array:
	var button="继续时间" if app.g.s.live.guide.at==3 else "以 4 倍速继续"
	var target="toggle" if app.g.s.live.guide.at==3 else "speed:4"
	var tip="点左上角的播放键，或按"+app.keyname("toggle")+"继续。"
	if target!="toggle":tip="点左上角的 4× 加速。"
	var moving=app.is_moving()
	if app.following>=0 and moving:return [reason+"\n现在能跟着工人慢慢走。回到全景就会恢复原来的速度。","回到全景","unfollow",""]
	if not task.is_empty():
		for order in app.g.s.construction:
			if order.id!=task:continue
			if app.g.time_to_work(order)<0:return ["工地没人了。打开劳动力面板，给工程队调一组人。","查看劳动力","page:crew","page:crew"]
			reason+="\n还需 "+app.g.expected_finish(order)+"。"
			break
	if moving:return [reason+"\n到时候会自动暂停。","暂停","toggle",""]
	return [reason+"\n"+tip,button,"teach:run",target]

func copy_for(app)->Array:
	var g=app.g
	var view=app.ui
	var s=g.s
	var phase=s.live.guide.at
	var grid=view.page=="inspect" and view.selected=="grid"
	var road=app.routes
	if road.active and phase!=4:return ["现在是修路模式。先点「退出选路」，就能回到这一课。","退出选路","route:exit","route:exit"]
	if view.place_kind!="" and (phase!=10 or view.place_kind!=PROJECT):return ["你正在给另一座建筑选址。回到教学会收起预览，仓库里的材料不会减少。","回到教学","teach:return",""]
	if phase in [4,6,10]:
		if g.free_crew()<1:
			if s.jobs.build>0 and not s.construction.is_empty() and app.is_moving():return ["工程队还在施工。等工人空出来，就能继续了。也可以给工程队调一组人。","查看劳动力","page:crew","page:crew"]
			if s.jobs.build>0 and not s.construction.is_empty():return ["工程队正忙。点「继续时间」等他们完工，或打开劳动力，给工程队再调一组人。","继续时间","teach:run","toggle"]
			return ["没有人能开工。点劳动力，选「工程队」，从别处调一组人。","去调工程队","teach:workhelp","page:crew"]
		if phase in [6,10]:
			var order=g.works_order("generator" if phase==6 else PROJECT,view.active_lot if view.place_kind==PROJECT else -1)
			if order.why!="" and order.why.begins_with("还缺"):
				return [order.why.trim_suffix("。")+"。先去机修总厂查人手，有人值班就能做零件、拆建材。让时间走到够开工。","去机修总厂","teach:workhelp",""]
	match phase:
		0:
			var movement="".join([app.keyname("move_w"),app.keyname("move_a"),app.keyname("move_s"),app.keyname("move_d")])
			return ["时间已经暂停。\n按住鼠标左键拖动地面，或用 "+movement+" 移动地图。滚轮可以拉近。","我会移动了","teach:know",""]
		1:return ["镇上每小时要用 200 份水。发电机停了，现在只能靠人打水。\n点地图上的「河东泵房」。","带我去泵房","teach:pump","inspect:pump"]
		2:
			if app.following>=0:return ["眼下泵房有三组人，一小时能打 150 份水。还差 50 份，得从别处再调一组人来。","回泵房安排人手","teach:pump",""]
			if view.page!="inspect" or view.selected!="pump":return ["先回泵房看看有多少人干活。","打开泵房","teach:pump","inspect:pump"]
			if g.crew_at("coal").is_empty() or s.jobs.mine<2:return ["每组 10 人。给泵房再派一组人，每小时能多打 50 份水。","从别处调人","workforce:pump",""]
			return ["现在每小时还差 50 份。\n点右边的「从煤场调 10 人」。人手一走，煤场的产量也会下降。","查看泵房","teach:pump","do:transfer:coal,pump"]
		3:
			var line="等新工人到泵房，水量才会上升。"
			for t in g.crew_at("pump"):
				if not t.trip.is_empty():
					line="10 名工人正赶往泵房。还有 "+g.duration_text(maxi(0,t.eta-g.time_now()))+" 到。"
					break
			return clock_copy(app,line)
		4:
			if not road.active:return ["现在打的水够用了。\n接下来修条木板路，让工程队少走些泥地。点右下角「修建道路」。","开始选路","roads","roads"]
			if road.a==road.NONE:return ["先点「旧变电房」。工程队在那里等着。","选变电房作起点","teach:select","route:pin_grid"]
			if road.b==road.NONE and road.a==g.lanes.door("pump"):return ["起点选在了泵房。沿这条路往回修也行。\n现在点「旧变电房」。","选变电房作终点","teach:select","route:pin_grid"]
			if road.b==road.NONE:return ["再点「河东泵房」。金色的线会绕开沿途的房子。","选泵房作终点","teach:select","route:pin_pump"]
			if road.examined.get("why","")!="":return [road.examined.why,"重选终点","route:undo","route:undo"]
			return ["下方能看到要用多少建材、能少走多久。\n点「开工铺路」。","查看路线","teach:look","route:confirm"]
		5:return clock_copy(app,"工程队会沿线铺板、装灯。","road")
		6:
			if not grid:return ["路通了。工程队现在可以回去修发电机。\n点「旧变电房」。","打开变电房","teach:grid","inspect:grid"]
			return ["点右边的「检修发电机」。\n修理要用 5 份建材和 3 个零件。工程队到场后还要干一整天。","定位变电房","teach:grid","do:repair:generator"]
		7:return clock_copy(app,"等发电机试车。","generator")
		8:
			if not g.flag("want_coal"):return ["你婉拒了煤车。现在水泵和机床有电了，机床可以做零件。","保留这两路电","teach:leave",""]
			if not grid:return ["发电机修好了，去变电房选两条供电线路。","打开变电房","teach:grid","inspect:grid"]
			if "L" in s.set_power and "P" in s.set_power and "L" not in s.grid:return ["线路已经接好，发电机还缺煤。先到锅炉房拆旧料补煤，再回来看看。","应急补煤","relief:heat",""]
			if "M" in s.set_power:return ["先点「断开  旧机床」，把两路电留给水泵和北站灯。","查看电路","teach:grid","do:circuit:M"]
			if "P" not in s.set_power:return ["先接通净水泵，镇上的水才有保障。","查看电路","teach:grid","do:circuit:P"]
			return ["现在有一路空着。点「接通  北站灯」，司机就知道能停车了。","查看电路","teach:grid","do:circuit:L"]
		9:return clock_copy(app,"第三夜，煤车会从山口过来。站灯亮着，司机才会停车。" if g.flag("want_coal") else "等煤车过桥。今天先用手头的存煤。")
		10:
			if view.place_kind==PROJECT:
				if view.active_lot<0:return ["点一块亮起来的空地。临近铁路能省工时，靠近煤场能省建材。","看全部空地","teach:plot",""]
				var why=g.works_order(PROJECT,view.active_lot).why
				if why!="":return [why+"。换一块没有占用的地，看看费用。","看全部空地","teach:plot",""]
				return ["看下方的费用和工期。位置满意就点「确认开工」。","查看地块","teach:plot","confirmplot"]
			if view.page=="build" and view.tab==0:
				if view.choice!=PROJECT:return ["先点左边的「种粮筒仓」。","选种粮筒仓","building:grain","building:grain"]
				return ["筒仓能多存 18 万份口粮。\n点「在地图上选址」。","查看地块","place:grain","place:grain"]
			var news="北站卸下了 220 份煤。" if g.flag("first_delivery") else "煤车开走了。现有存煤还能用一阵。"
			return [news+"\n南坡很快要送粮来。点下方「建设」，准备一座筒仓。","打开建设","page:build","page:build"]
		11:return ["筒仓的事安排好了。趁着还没入冬，去西口街看看。\n先点左下角「风场」。","查看风场","mapview:wind","layer:wind"]
		12:
			if view.layer!="wind":return ["把风场打开，看看小箭头指向哪边。","打开风场","mapview:wind","layer:wind"]
			return ["箭头指向风吹去的方向。移到屋后看看，再去河面比一比。数字越大，风越急。\n接着点「气温」。","查看室外气温","mapview:temp","layer:temp"]
		13:
			if view.layer!="temp":return ["先点「气温」，看看河边和街上的温差。","打开气温图","mapview:temp","layer:temp"]
			return ["蓝色的地方冷，橙色的地方暖。把指针移到河面，读一下气温。\n屋里暖不暖，得点「热网」。","查看热网","mapview:heat","layer:heat"]
		14:
			if view.layer!="heat":return ["打开热网，先看西口街收到多少暖气。","打开热网","mapview:heat","layer:heat"]
			var h=view.estimate.hot
			var count="收到 %d 份，需要 %d 份。"%[h.received[0],h.need[0]] if h.need[0]>0 else "今天还不需要供暖。"
			return ["西口街"+count+"\n点「西口街」，看看旧管在天冷时最多能送多少热。","查看西口街","teach:west","inspect:west"]
		15:
			if view.page!="inspect" or view.selected!="west":return ["回到西口街，沿着暖管找支管。","查看西口街","teach:west","inspect:west"]
			var hot=view.estimate.hot
			return ["支管最多送出 %d 份，沿途要散掉 %d 份，到家里最多剩 %d 份。\n点右边的「查看西街旧支管」。"%[hot.max[0],hot.loss[0],maxi(0,hot.max[0]-hot.loss[0])],"查看西街旧支管","teach:pipe","inspect:pipe"]
		17:return ["点顶栏的「口粮」。数字是粮仓里现有的口粮，下面的小字说的是这一班存粮多了还是少了。","查看口粮收支","teach:ration_book","stock:food"]
		18:
			if view.page!="supply" or view.tab!=0 or view.accounts.item!="food":return ["打开供给页，选口粮。","查看口粮","teach:ration_book","stock:food"]
			return ["左边看存粮，右边看谁送来、哪条街领走。想知道农站什么时候收粮，点「四季收成」。","看四季收成","tab:7","tab:7"]
		19:
			if view.page!="supply" or view.tab!=7:return ["回到四季收成，看看首夏什么时候开始收粮。","查四季收成","teach:crops",""]
			return ["首夏 15 日早上开收。冬天地里收成少，得靠存粮和温室。现在试着把温室排进科研计划。","去安排科研","teach:studies",""]
		20:
			if view.page!="tech":return ["去科研页看「余热温室」。排进计划以后，试验所会先做基础课题。","打开科研","teach:studies","page:tech"]
			if view.choice!="D2":return ["在「食物」这一行找到 D2 余热温室。金色连线会标出先要学会哪些技术。","选择余热温室","study:D2","study:D2"]
			if s.study_auto.size()>=3 and not "D2" in g.study_plan():return ["三项目标都排满了。可以保留现在的安排，先学怎么看进度。","先看进度","teach:leave_studies",""]
			return ["点右侧「排入研究计划」。要造温室，试验所得先研究粮仓和供热。试制时才会花材料。","排入研究计划","do:course:D2","do:course:D2"]
		21:
			if view.page!="tech":return ["打开科研页，点进正在做的课题。","查看科研","teach:studies","page:tech"]
			var work=view.research.pending(g)
			if work=="":return ["课题做完以后，需要有空的工程队和材料试制。材料不够时，进度不会丢。","我知道了","teach:saw_study",""]
			var name=g.D.TECH[work][0]
			return ["现在要做的是「"+name+"」。下方列出整条计划的进度。点开当前课题，看还要多久。","查看"+name,"study:"+work,"study:"+work]
		22:
			return ["研究员到岗后，时间走起来，进度也会跟着变。最后再看一眼目标清单，查查接下来该做什么。","查看目标","teach:plans","page:goals"]
		23:
			if view.page!="goals":return ["从目标里点「让粮仓撑过冬天」，能看到一步步的做法。","回到目标","teach:plans","page:goals"]
			return ["点任意一行看做法。把任务放在地图上，做完一步，提示就会自动换到下一步。","固定任务，继续经营","teach:keep_food",""]
		_:
			if view.page!="inspect" or view.selected!="pipe":return ["再看一眼西街旧支管，确认修旁路的人手和材料。","查看旧支管","teach:pipe","inspect:pipe"]
			var done="旁路已经安排好了。之后按 "+app.keyname("heat")+" 查供热，按 "+app.keyname("page:guide")+" 翻手册。"
			if not g.fixed("bypass") and g.planned("bypass")==0:
				var plan=g.works_order("bypass")
				if plan.why=="":done="工人有空了。点「西街并联旁路」开工，每半天就能多送 6 份热。也可以先留着这组人。"
				elif g.free_crew()==0:done="工程队还在忙。等他们完工，按 "+app.keyname("heat")+" 找到旧支管，留出 15 份建材和 6 个零件铺旁路。"
				else:done=plan.why+"。凑齐 15 份建材和 6 个零件，再来铺旁路。"
			return [done,"接着学供给和科研","teach:next_lesson",""]

func outline(view,target:String):
	if target=="":return
	for item in view.hit_boxes:
		if item[1]!=target or item[3]:continue
		if view.page=="inspect" and target=="inspect:pipe" and item[0].position.x<view.w-480.:continue
		var rect=item[0].grow(4.)
		var tint=view.BRIGHT
		if not view.reduce:tint.a=.755+.229*cos(view.time*4.1)
		view.draw_polyline(view.round_box(rect,6.),Color("101116df"),5.,true)
		view.draw_polyline(view.round_box(rect,6.),tint,2.35,true)
		var p=Vector2(rect.get_center().x,rect.end.y+5.)
		if p.y>view.h-29.:p.y=rect.position.y-6.
		var scale=1. if p.y>rect.end.y else -1.
		view.poly([p,p+Vector2(6.,10.*scale),p+Vector2(-6.,10.*scale)],tint)
		return

func render(view):
	var app=view.host
	if not active(app) or view.confirm_text!="" or not view.s.events.is_empty():return
	if view.page in ["pause","settings","save","load","guide"]:return
	var g=app.g
	var phase=g.s.live.guide.at
	var c=copy_for(app)
	if view.blocked:
		if phase>=17 and view.front_w>760.:
			teach_panel(view,phase,c)
			outline(view,c[3])
			return
		if view.page=="build" and phase==10 and view.tab==0 and c[2] in ["building:grain","place:grain"]:
			var x1=view.front_x+view.front_w-710.
			var y1=view.front_y+13.
			var msg="选择「种粮筒仓」，给南坡送来的粮食腾地方。" if view.choice!=PROJECT else "选好筒仓了。点「在地图上选址」。"
			view.metal(Rect2(x1,y1,640.,53.),Color("121319fb"),view.GOLD,4.)
			view.text(x1+18.,y1+34.,msg,18,view.IVORY)
			outline(view,c[3])
		elif view.front_w>450. and view.page not in ["crew","transfer"]:
			var left=view.front_x+view.front_w-432.
			var top=view.front_y+19.
			view.metal(Rect2(left-11.,top-6.,372.,56.),Color("141622fa"),view.BRASS,5.)
			if view.page=="build" and c[2] in ["teach:workhelp","teach:run","page:crew"]:
				view.button(left,top,350.,44.,"等工人回队    继续时间" if c[2]=="teach:run" else c[1],c[2],2,"go",c[0],false,17)
			else:view.button(left,top,350.,44.,"返回教学    "+TOPICS[phase],"teach:return",2,"back","回到当前这一步，不撤销已经做过的安排。",false,17)
		return
	if view.page=="" and not app.routes.active and view.place_kind=="" and view.layer not in app.lens.MODES:
		for id in (["pump"] if phase in [1,2] else ["grid"] if phase in [6,8] else []):
			view.pin(id,app.g.place_title(id),view.GOLD,"点这里查看建筑")
	outline(view,c[3])
	var x=24.
	var y=102. if view.layer not in ["lanes","people","tags"] else 187.
	var width=370.
	var h=262.
	var box=Rect2(x,y,width,h)
	view.metal(box,Color("13151af7"),Color("8d8377"),6.,true)
	view.brushed(box.grow(-5.),.18)
	view.occupy(box)
	view.fill(x+1.,y+9.,4.,35.,view.VERMILION)
	view.text(x+17.,y+31.,"新手教学    %02d / %d"%[phase+1,COUNT],15,view.GOLD)
	view.button(x+width-42.,y+7.,34.,32.,"","teach:hide",4,"close","收起教学，可从暂停菜单继续。")
	view.bar(x+17.,y+47.,width-34.,float(phase+1)/COUNT,view.GOLD,3.,COUNT)
	view.text(x+17.,y+84.,TOPICS[phase],23,view.IVORY,width-34.,0,view.serif_bold)
	view.prose(x+17.,y+118.,width-34.,c[0],17,view.PAPER,25.,4)
	if phase==16 and c[2]=="teach:next_lesson":
		view.button(x+16.,y+206.,199.,41.,c[1],c[2],2,"","",false,16)
		view.button(x+224.,y+206.,width-240.,41.,"自己经营","teach:finish",4,"","",false,16)
	else:view.button(x+16.,y+206.,width-32.,41.,c[1],c[2],2,"","",false,17)
func teach_panel(v,phase:int,c:Array):
	var width=v.front_w-303.
	var x=v.front_x+228.
	var y=v.front_y+9.
	var r=Rect2(x,y,width,66.)
	v.metal(r,Color("111317fd"),v.BRASS,5.)
	v.text(x+12.,y+26.,"%02d/%02d"%[phase+1,COUNT],14,v.GOLD,63.,0,v.sans_bold)
	var span=width-311.
	v.prose(x+77.,y+26.,span,c[0],15,v.IVORY,21,2)
	var button=Rect2(r.end.x-217.,y+11.,204.,44.)
	if c[3]=="" or (c[3].begins_with("stock:") and v.page!="") or not v.hit_boxes.any(func(cell):return cell[1]==c[3] and not cell[3]):
		v.button(button.position.x,button.position.y,button.size.x,44.,c[1],c[2],2,"go","",false,16)
	else:
		v.mid(button.position.x,y+39.,button.size.x,"点画面中描金边的按钮",15,v.GOLD)
