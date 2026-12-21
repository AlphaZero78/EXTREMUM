extends "res://ui/worksites.gd"

func lesson_control() -> void:
	var b=drawer("守住西口街","冬季演练    /    第 %d 天"%(1+int(s.turn/2)),"rail",466.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	var q=estimate
	var tip=game.coach()
	var action:String=tip[2]
	if not pause_state:
		tip[0]="等到天亮" if s.turn%2 else "等到傍晚"
		tip[1]="时间正在走。需要调整安排时，点下方「暂停时间」。"
	text(x,y+22.,tip[0],20,GOLD,ww,0,serif_bold)
	prose(x,y+58.,ww,tip[1],17,PAPER,25.,3)
	subtitle(x,y+137.,ww,"派工程队","一次只能做一件事。")
	var jobs=["generator","bypass","move","none"]
	for i in 4:
		var id=jobs[i]
		var why=game.check_order(id)
		var tip1=["傍晚试机。之后可以接通两路电。","用两个零件把支管接宽。","把两排住户安置到学校，暂时停课。","让工程队待命。"][i]
		button(x+i%2*(ww/2+4),y+154.+int(i/2)*46,ww/2-4,40,game.ORDERS[id],"do:order:"+id,1 if s.notes.order==id else 4,"",why if why!="" else tip1,why!="",17)
	subtitle(x,y+277,ww,"给哪里送电","已接通 %d / 2 路"%s.set_power.size() if game.fixed("generator") else "等发电机修好。")
	for i in 3:
		var id=["P","M","L"][i]
		var active=id in s.set_power
		button(x+i*(ww+6)/3.,y+295,(ww-12)/3.,43,game.CIRCUITS[id],"do:circuit:"+id,1 if active else 4,["water","gear","rail"][i],["每半天打 3 份水。","每半天做 1 个零件。","第一夜亮灯，天亮时收 4 份煤。"][i],not game.fixed("generator"),17)
	subtitle(x,y+372,ww,"下一次清点","天亮  06:00" if s.turn%2 else "傍晚  18:00")
	for i in 3:
		var id=["coal","water","parts"][i]
		var step=ww/3.
		mid(x+i*step,y+405.,step,D.GOODS[id],16,ASH)
		mid(x+i*step,y+439.,step,"%d    →    %d"%[s.stock[id],q.next[id]],21,IVORY,sans_bold)
	var warn="暖气能送到 %d 份，需要 %d 份。西口街还要 2 份水。"%[q.hot.received,q.hot.demand]
	if q.water_gap>0:warn="水还差 %d 份，试试接通水泵。"%q.water_gap
	elif q.hot.gap>0:
		if q.hot.sent<q.hot.target:warn="锅炉缺煤，少送了 %d 份热。尽量少发电。"%q.hot.gap
		elif s.stock.parts<2:warn="旧管还差 %d 份热。零件不足，可以先向学校借。"%q.hot.gap
		else:warn="还差 %d 份热。铺旁路，或把住户迁到学校。"%q.hot.gap
	text(x,y+490.,warn,16,DANGER if q.hot.gap+q.water_gap>0 else GOLD,ww)
	button(x,b.end.y-54.,125.,48.,"重选","do:clear",4,"back")
	var clock_command="winter_flow"
	button(x+136.,b.end.y-54.,ww-136.,48.,"继续时间" if pause_state else "暂停时间",clock_command,1,"play" if pause_state else "pause")
	if pause_state:host.tutor.outline(self,clock_command if action=="toggle" else action)

func inspect_facility() -> void:
	if not lesson and game.has_clock() and game.work_type(selected)!="":
		worksite(selected)
		return
	if lesson and selected.begins_with("site_"):
		lesson_control()
		return
	if selected=="" or selected.begins_with("site_"):
		lot_details()
		return
	var key=selected
	var glyph={"north":"rail","signal":"rail","coal":"coal","mill":"gear","grid":"power","pump":"water","boiler":"heat","pipe":"heat","west":"people","old":"people","east":"people","house":"register","hall":"law","clinic":"health","school":"book","farm":"food","store":"food","lab":"science","gate":"world"}.get(key,"build")
	var b=drawer(P.title(key),"回风镇",glyph,446.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	var q=estimate
	if lesson:
		var lesson_notes={"grid":"检修后可在三路支线中选择两路。第一路和第二路合起来只消耗 1 份煤。","north":"入夜后接通站灯，煤车会在天亮时卸下 4 份煤。","pump":"水泵每半天能打 3 份水，住户要用 2 份。","mill":"机床每半天能做一个零件，铺旁路需要两个。","school":"迁入两排居民，需求就能降到 8 份热，代价是学校停课。","boiler":"每烧 1 份煤能供 4 份热。锅炉能供 16 份，旧支管最多送 10 份。"}
		prose(x,y+26,ww,lesson_notes.get(key,"西口街需要 %d 份热量，暖管能送到 %d 份。"%[q.hot.demand,q.hot.received]),19,PAPER,33)
		row(x,y+185,ww,"支管上限",str(q.hot.max))
		row(x,y+233,ww,"损耗","2 份热")
		row(x,y+281,ww,"机床零件",str(s.stock.parts))
		button(x,y+332,ww,52,game.task_label(game.coach()[2]) if pause_state else "查看供电与派工","page:lesson",1,"go")
		button(x,y+402,ww,47,"查看热网","mapview:heat",4,"heat")
		return
	if key=="grid":
		worksite(key)
		return
	var title=""
	var info=""
	var facts=[]
	var work=""
	var actions=[]
	match key:
		"boiler","pipe","west","old","east":
			title="热网追踪"
			info=survey.reason(self)[1]
			var z=maxi(0,D.ZONES.find(key))
			if key=="boiler":
				facts=[["总可用出力",str(q.hot.limit+q.hot.geo)],["住宅所需热量",str(q.hot.gross)],["锅炉用煤",str(q.hot.burn)],["机组磨损","%d / 4200"%s.wear]]
				work="maintenance"
			else:
				facts=[["支管每半天最多送","%d 份热"%q.hot.max[z]],["路上散失","%d 份热"%q.hot.loss[z]],["送到 / 需要","%d / %d 份热"%[q.hot.received[z],q.hot.need[z]]],["街区居民","%d 人"%s.wards[z]]]
				work="bypass" if z==0 and not game.fixed("bypass") else "jacket" if not game.fixed("jacket") else ""
			actions=[["在地图上查看供热","mapview:heat"],["查看供热与支管","page:supply:2"]]
			if key=="west":
				info="支管能送出 %d 份热，沿途散掉 %d 份，最多送到家里 %d 份。点下方的支管，看看能不能再铺一条。"%[q.hot.max[0],q.hot.loss[0],maxi(0,q.hot.max[0]-q.hot.loss[0])]
				actions[0]=["查看西街旧支管","inspect:pipe"]
			elif key=="pipe":
				title="西口街的暖气"
				info="送到家里的热量上限是 %d 份。"%maxi(0,q.hot.max[0]-q.hot.loss[0])
				if game.fixed("bypass"):info+="并联旁路已经接通了。再想扩容，就得更换管网。"
				elif game.planned("bypass")>0:info+="旁路已经开工，点下面的工单看进度。"
				else:info+="再铺一条旁路，每半天就能多送 6 份热。要留出一组工程队。"
			if key in D.ZONES:
				var advice=game.shortage_reason(q.hot,z,q.next.coal)
				if advice.size():
					info=advice[1]
					if advice[3]!="inspect:"+key:actions[0]=[advice[2],advice[3]]
				elif key!="west":info="这条街的暖气够用。支管沿途会散掉 %d 份热，最多能送到 %d 份热。"%[q.hot.loss[z],maxi(0,q.hot.max[z]-q.hot.loss[z])]
				if not s.live.get("shortages",{}).is_empty():actions[1]=["查看街区缺口","shortages:"+str(z)]
		"north","signal","gate":
			title="铁路与出山"
			info="每季更新可用车次。夜间列车需要站灯，或派两组运输工班协助接车。封山后只能在谷内调度。"
			facts=[["当前车次","%d / %d"%[s.rail,s.rail_limit]],["正在运输",str(s.voyages.size())],["在途居民","%d 人"%s.in_transit],["站灯","亮" if "L" in s.grid else "熄灭"]]
			actions=[["区域图与考察","page:region"],["联席会议","page:summit"]]
			if game.tech("E6"): work="train"
			if key!="gate":
				button(x,y+438,ww,42,"候车室  ·  退票与申诉","waiting",4,"book")
		"farm","store":
			title="总仓里的口粮"
			info=accounts.food_run(game,q)+" "+accounts.farm_reason(game,q)
			facts=[["仓内存粮",game.Words.amount("food",s.stock.food,false)],["仓库容量",game.Words.amount("food",q.cap.food,false)],["每 12 小时产粮",game.Words.amount("food",q.food_prod,false)],["每 12 小时用粮",game.Words.amount("food",q.food_use,false)]]
			actions=[["看收支与粮车","stock:food"],["看四季收成和温室","page:supply:7"]]
			button(x,y+363.,ww,47.,"扩建粮仓","building:grain",4,"build")
			button(x,y+424.,ww,42.,"应急换粮","page:supply:1",4,"cycle")
		"clinic":
			title="门诊日报"
			info="持续缺水、失温与饥饿会增加患病人数。病床不足会导致死亡，也会影响工班出勤。"
			facts=[["患者","%d 人"%s.sick],["可用床位",str(s.clinic)],["累计非自然死亡",str(s.lost)]]
			actions=[["安排医护","page:crew"],["查看全镇人口","register"]]
		_:
			title="本镇档案"
			info={"house":"老镇长交回了钥匙，旧证已经注销。户籍员保存了这次分房的依据和相关家庭记录。","school":"接替关键岗位需要两季跟班。临时安置居民会影响学校开课。","hall":"三街、工班和公共服务各有三席。五票赞成即通过，每季一次常规表决。","lab":"研究课题的理论完成后，要上机试制。前一项通过，才能继续下一项。"}[key]
			var act={"house":["查看街区住房","register"],"hall":["公议厅","page:council"],"school":["带教与试岗","page:school"],"lab":["安排研究","page:tech"]}[key]
			actions=[act,["查阅镇志","page:history"]]
			if key=="school" and s.school_use: work="lit"
	subtitle(x,y+18,ww,title)
	prose(x,y+66,ww,info,18,ASH,29,4)
	for i in facts.size(): row(x,y+175+i*42,ww,facts[i][0],facts[i][1],IVORY,17)
	if work!="": quick_build(x,y+347,ww,work)
	for i in actions.size():
		button(x,b.end.y-115+i*56,ww,46,actions[i][0],actions[i][1],2 if i==0 else 4,"go")

func quick_build(x:float,y:float,ww:float,key:String,short_desc:=true) -> void:
	var q=game.works_order(key)
	var disabled=q.why!=""
	var pay=D.prices(0,q.cost.steel,q.cost.parts)
	button(x,y,ww,44,q.title if game.planned(key)==0 else "施工中   ·   查看工单","do:repair:"+key if game.planned(key)==0 else "page:works",1,"work",D.REPAIRS[key][5],disabled and game.planned(key)==0)
	text(x,y+70,q.why if disabled else pay+"    /    "+game.duration_text(q.left*720),16,DANGER if disabled else GOLD)
	if short_desc: prose(x,y+96,ww,D.REPAIRS[key][5],16,ASH,23,2)

func lot_details() -> void:
	var which=selected.trim_prefix("site_")
	if not s.budget.has(which):
		var b=drawer("预留地块 "+str(int(which)+1),"新建工程","build")
		text(b.position.x,b.position.y+38,game.plot_bonus(int(which)),17,GOLD)
		button(b.position.x,b.position.y+92,b.size.x,52,"选择新建筑","page:build",1,"build")
		button(b.position.x,b.position.y+161,b.size.x,52,"检查工地","page:works",2,"work")
		return
	var id=s.budget[which]
	var item=D.PLANTS[id]
	var b=drawer(item[0],"建成  /  地块 "+str(int(which)+1),item[7])
	var x=b.position.x
	var y=b.position.y
	prose(x,y+35,b.size.x,item[5],19,PAPER)
	row(x,y+161,b.size.x,"镇内同类建筑",str(game.built(id))+" 座")
	text(x,y+221,game.plot_bonus(int(which)),18,GOLD)
	var cmd={"lab":"page:school","embassy":"page:summit","foundry":"page:control","yard":"page:region"}.get(id,"page:supply")
	button(x,y+278,b.size.x,48,"查看运行情况",cmd,1,"go")
	button(x,y+346,b.size.x,46,"查看全镇人手","page:crew:1",4,"people")
	var link=game.Link.estimate(int(which),id,s.demand_links.get(which,-1))
	text(x,y+444,"接入 "+D.DISTRICT_NAMES[link.zone]+"   ·   %d 米   /   负荷 %d 点"%[link.m,link.load],17,GOLD)
	for j in 3:
		var pay=game.Link.estimate(int(which),id,j).extra+5
		button(x+j*b.size.x/3,y+467,b.size.x/3.-5,44,D.DISTRICT_NAMES[j],"do:reroute:"+which+":"+str(j),2 if j==link.zone else 4,"","改接需要 A3、%d 份建材和 2 个零件。"%pay,j==link.zone,16)
	button(x,y+535,b.size.x,45,"打开分区阀门","page:supply:5",4,"heat")
func works_panel() -> void:
	var b=folio("建设工务处","施工与修缮    /    工程队空闲 %d 组"%game.free_crew(),"build",1214.,761.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	tabs(x,y,ww,["新建","修缮","在建工程","道路"])
	y+=58
	if tab==0:
		var items=D.PLANTS.keys()
		for i in items.size():
			var id=items[i]
			var item=D.PLANTS[id]
			var lit=choice==id or (choice=="" and i==0)
			var cmd="building:"+id
			var done=game.built(id)
			var rect=Rect2(x+i%2*345,y+int(i/2)*73,332,65)
			var f=rect.position
			var disabled=not item[4].is_empty() and not game.tech(item[4])
			metal(rect,Color("343842") if lit or cmd==hover else INSET,GOLD if lit else SEAM,6)
			icon(item[7],f.x+31,f.y+31,30,MUTE if disabled else GOLD)
			text(f.x+62,f.y+28,item[0],18,MUTE if disabled else IVORY)
			text(f.x+62,f.y+51,D.prices(0,item[1],item[2])+"   ·   "+game.duration_text(item[3]*720),15,ASH)
			right(rect.end.x-17,f.y+28,73,item[4] if disabled else "%d/%d"%[done,item[6]],16,DANGER if disabled else MUTE)
			hit(rect,cmd,item[5])
		var selected_id=(items[0] if choice not in items else choice)
		var cfg=D.PLANTS[selected_id]
		var offer=game.works_order(selected_id)
		var xx=x+707.
		var span=ww-707.
		var plate="works"
		if selected_id in ["water","embassy"]:plate="water"
		if selected_id in ["farm","grain"]:plate="harvest"
		if selected_id in ["dorm","clinic"]:plate="home"
		if selected_id=="lab":plate="archive"
		if selected_id=="foundry":plate="embers"
		art(Rect2(xx,y,span,168),plate)
		frame(xx,y,span,168,BRASS)
		text(xx,y+210,cfg[0],24,IVORY,span,0,serif_bold)
		prose(xx,y+246,span,cfg[5],18,ASH,28,3)
		row(xx,y+337,span,"用料",D.prices(0,cfg[1],cfg[2]))
		row(xx,y+383,span,"所需技术","无" if cfg[4]=="" else cfg[4]+"  "+D.TECH[cfg[4]][0])
		var need_study=cfg[4]!="" and not game.tech(cfg[4])
		var active=need_study and cfg[4] in game.study_plan()
		var why=offer.why if offer.why!="" else "选好地块，就能看到实际用料和工期。"
		if active:
			var part=research.todo(game,cfg[4])
			var topic=D.TECH[part][0]
			why="等「"+topic+"」试制。" if game.study_complete(part) else ("正在研究「"+topic+"」，完成了 "+game.study_label(part)+"。" if part in s.studies else "已排进计划，等着研究「"+topic+"」。")
			if not game.study_slots() and not game.study_complete(part):why="试验所没人上工。先派 10 人过去。"
		elif need_study:why="先研究「"+D.TECH[cfg[4]][0]+"」，试制成功后才能建。"
		text(xx,y+433,why,16,DANGER if offer.why!="" and not active else FROST,span)
		if need_study:
			button(xx,y+455,span,47,"查看研究与试制进度" if active else "研究"+D.TECH[cfg[4]][0],"research:"+cfg[4],2,"science","先完成试制，再回来选址。",false,17)
		elif game.free_crew()==0:button(xx,y+455,span,47,"查看工程队安排","page:works",2,"work")
		else:button(xx,y+455,span,47,"在地图上选址","place:"+selected_id,1,"mark",offer.why,offer.why!="")
		text(x,y+553,"仓库里还有 %d 份建材和 %d 个零件。确认开工时才会领料。"%[s.stock.steel,s.stock.parts],17,GOLD,682.)
		prose(xx,y+535,span,game.opening_notice(selected_id),16,ICE,23,2)
	elif tab==1:
		var keys=D.REPAIRS.keys()
		for i in keys.size():
			var id=keys[i]
			var details=D.REPAIRS[id]
			var q=game.works_order(id)
			var p=y+i*66
			fill(x,p,ww,59,INSET)
			text(x+18,p+36,details[0],18,PAPER)
			text(x+217,p+25,details[5],16,ASH,593)
			text(x+217,p+47,D.prices(0,q.cost.steel,q.cost.parts)+"   /   "+game.duration_text(q.left*720),14,GOLD)
			button(x+ww-309,p+8,157,42,P.title(details[6]),"inspect:"+details[6],4,"mark","定位",false,16)
			button(x+ww-141,p+8,124,42,"开工" if q.why=="" else ("已完工" if game.fixed(id) and game.planned(id)==0 else "查看条件"),"do:repair:"+id,1,"work",q.why,q.why!="",16)
	elif tab==2:
		text(x,y+34,"工程队到场后开始施工。调走工人会停工，已经做完的部分会保留。",18,ASH)
		if s.construction.is_empty():
			button(x,y+99,369,58,"没有在建工程，去选址。","tab:0",1,"build")
		for i in s.construction.size():
			var a=s.construction[i]
			var p=y+67+i*97
			var crew=game.crew_for(a)
			var where="新铺 %d 米"%a.metres if a.id=="road" else game.place_title(a.where)
			if a.id=="road":
				for name_id in game.BASES.values():
					if a.finish==game.lanes.door(name_id):
						where="往"+game.place_title(name_id)+"    %d 米"%a.metres
						break
			var detail="缺人，工程暂停" if crew.is_empty() else "工程队 10 人，"+("还有 "+game.duration_text(game.time_to_work(a))+" 到工地" if not crew.trip.is_empty() else "正在施工")
			text(x+9,p+28,a.title,20,IVORY,216.,0,serif_bold)
			text(x+9,p+58,where,16,GOLD,214.)
			bar(x+238,p+19,217,game.work_ratio(a),GOLD,10.,10)
			text(x+238,p+58,detail,16,ICE,422.)
			text(x+478,p+30,"等工程队" if crew.is_empty() else "还需 "+game.expected_finish(a),16,ASH,192.)
			button(x+ww-453,p+8,139,44,"定位","job_site:"+str(a.uid),2,"mark","在地图上看工地",false,17)
			button(x+ww-304,p+8,142,44,"跟随" if not crew.is_empty() else "调人","follow:"+str(a.worker) if not crew.is_empty() else "page:crew",4,"people","",false,17)
			button(x+ww-152,p+8,142,44,"撤单","canceljob:"+str(i),3,"close","退回还没用掉的材料",false,17)
			line(x+9.,p+74.,x+ww-10.,p+74.,SEAM)
		button(x,y+476,ww,48,"调配劳动力","page:crew",0,"people")
	elif tab==3:
		art(Rect2(x,y+14.,411.,456.),"works",Color.WHITE)
		var px=x+451.
		var span=ww-461.
		text(px,y+63.,"木板路",27,IVORY,-1,0,serif_bold)
		prose(px,y+130.,span,"泵房的人每天要提着水桶往返几趟。把泥地铺平，工人上工和送货都能快些。",19,PAPER,30,3)
		row(px,y+242.,span,"已铺道路",str(s.live.paved)+" 米")
		row(px,y+293.,span,"每 25 米","建材 1 份")
		text(px,y+349.,"点起点和终点，再看看工期和能省下的时间。",17,ASH)
		button(px,y+393.,span*.5-6.,51.,"勘察路线","roads_panel",1,"build")
		button(px+span*.5+6.,y+393.,span*.5-6.,51.,"看看现有道路","inspect_road",4,"mark")

func placement_ui() -> void:
	var item=D.PLANTS[place_kind]
	var q=game.works_order(place_kind,active_lot)
	var x=roundf((w-740.)/2.)
	var y=h-194.
	var rect=Rect2(x,y,740,157)
	metal(rect,Color("111316f6"),BRASS,9,true)
	occupy(rect)
	text(x+24,y+34,"建设  /  "+item[0],22,IVORY,-1,0,serif_bold)
	text(x+24,y+66,"点一处空地，再点右侧的「确认开工」。" if active_lot<0 else "地块 %02d   ·   "%[active_lot+1]+game.plot_bonus(active_lot),17,ICE)
	text(x+24,y+100,D.prices(0,q.cost.steel,q.cost.parts)+"    /    "+game.duration_text(q.duration*720)+"    "+(q.why if q.why!="" else "占用一组工程队"),16,SUN)
	if active_lot>=0:
		var plan=game.Link.estimate(active_lot,place_kind,s.services.next_link)
		text(x+24,y+131,"管线 %d 米   负荷 %d 点"%[plan.m,plan.load],15,ASH)
		for j in 3:
			button(x+207+j*101,y+108,95,31,D.DISTRICT_NAMES[j],"do:zone::"+str(j),1 if plan.zone==j else 4,"","重新选择供热干管，远距离会增加工期和材料。",false,15)
	else:
		text(x+24,y+132,clip_str(item[5],478,16),16,ASH)
	button(x+523,y+23,188,52,"确认开工","confirmplot",1,"build",q.why if q.why!="" else game.opening_notice(place_kind),active_lot<0 or q.why!="")
	button(x+523,y+88,188,43,"取消","back",4,"back")

func supply() -> void:
	var b=folio("全镇供给","回风镇总仓   /   查看收支，安排生产与配给","heat",1216.,778.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	var q=estimate
	tabs(x,y,ww,["物资收支","应急调拨","供热与支管","未来两天","封山演习","分区阀门","生产调节","四季收成","分配净水"])
	y+=65
	if tab==5:
		district_board(b,y)
		return
	if tab==4:
		trial_screen(b,y)
		return
	if tab==0:
		accounts.ledger(self,b,y)
	elif tab==8:
		accounts.water(self,b,y)
	elif tab==7:
		accounts.seasons(self,b,y)
	elif tab==6:
		accounts.dispatch(self,b,y)
	elif tab==1:
		subtitle(x,y+23,ww,"口粮标准   ·   当前发放 %d%%"%game.meal_percent(),"全镇每天需要 "+game.Words.amount("food",q.food_use*2))
		for i in 3:
			var key=["lean","full","rich"][i]
			var xx=x+i*(ww/3.)
			var hint=["长期缩减配给会增加病患，降低公信。","每人每天两份。","提高医疗恢复速度和居民公信。"][i]
			button(xx,y+52,ww/3.-13,48,["节省  85%","全额  100%","加餐  112%"][i],"do:food:"+key,1 if game.meal_percent()==game.MEALS[key] else 4,"food")
			text(xx+4,y+131,hint,16,ASH)
		button(x+ww-282.,y+148.,275.,37.,"按 1% 调整配给","tab:6",2,"gear","",false,16)
		subtitle(x,y+198,ww-315,"应急调拨","领取时扣除相应物资")
		for j in 3:
			var task=["fuel","food","parts"][j]
			var pos=y+224+j*67
			text(x+17,pos+35,["从 15 份旧建材里拆出 107 份煤。","用 140 份煤向山外换 15,000 份口粮。","拆用 18 份建材，赶制 5 个零件。"][j],19,PAPER)
			var closed=task=="food" and game.sealed()
			button(x+ww-254,pos+5,243,46,"山口已封" if closed else "调拨","do:exchange:"+task,2,"cycle","跨山粮运已经中止。" if closed else "",closed)
		if s.turn<24:
			text(x+16,y+463,"第二车粮会在夏 13 日早上 6 点到站，共 25,200 份。" if s.docket.second_train else "第二车的 25,200 份粮已留给南坡，夏 13 日不会到站。",18,GOLD)
			text(x+16,y+505,("留给南坡，他们对我们的信任会上升 10 点。" if s.docket.second_train else "南坡对我们的信任已上升 10 点。")+game.donate_warning(),16,ASH)
			button(b.end.x-255,y+457,246,49,"转赠南坡","donate",2,"food","",s.turn>=23 or not s.docket.second_train)
		else:prose(x+16,y+485,ww-30,"仓库快满时，先腾出地方放新来的物资。",17,GOLD)
	elif tab==2:
		subtitle(x,y+26,ww,"各街区每 12 小时收到的热量（份）","锅炉最多供 %d 份热    ·    地热 %d 份    ·    储库送出 %d 份"%[q.hot.limit,q.hot.geo,q.hot.discharge])
		var topics=["街区","所需","支管容量","送出","损耗","实收","短缺","余温"]
		for j in topics.size(): text(x+17+j*138,y+82,topics[j],16,ASH)
		for z in 3:
			var arr=[D.DISTRICT_NAMES[z],q.hot.need[z],q.hot.max[z],q.hot.sent[z],q.hot.loss[z],q.hot.received[z],q.hot.short[z],s.warmth[z]]
			var yy=y+104+z*63
			fill(x,yy,ww,53,INSET)
			for j in arr.size(): text(x+17+j*138,yy+34,str(arr[j]),18,DANGER if j==6 and arr[j]>0 else IVORY)
			hit(Rect2(x,yy,ww,55),"inspect:"+D.ZONES[z],"前往"+D.DISTRICT_NAMES[z])
		var tip=survey.reason(self)
		text(x+8,y+324,tip[0],17,GOLD,ww-353,0,serif_bold)
		prose(x+8,y+351,ww-351,tip[1],16,PAPER,22,2)
		button(x+ww-324,y+312.,324.,49.,tip[2] if tip[3]!="page:supply:2" else "调整分区阀门",tip[3] if tip[3]!="page:supply:2" else "page:supply:5",2,"go","",false,17)
		button(x,y+399,324,48,"住宅优先","do:priority:families",1 if s.fuel_priority!="works" else 4)
		button(x+344,y+399,324,48,"生产保温优先","do:priority:works",1 if s.fuel_priority=="works" else 4)
		button(x+ww-324,y+399,324,48,"在地图追查","mapview:heat",2,"mark")
		if game.built("exchanger")>0:
			text(x,y+498,"储热调度",17,GOLD)
			for j in 3:
				var id=["normal","reserve","seal"][j]
				button(x+114+j*305,y+467,295,43,["低温自动","缺口与末七夜","留到封山"][j],"do:heat_mode:"+id,1 if id==s.services.reserve else 4)
		elif game.law("L02")==1:text(x,y+489,"生产保温法生效中，法案优先于临时安排。",16,GOLD)
	else:
		var preview=host.previews
		text(x,y+26,"按现有排程推演，含到站货物与完工。气象站建成前，未来温度只能按 5 °C 的档位估算。",18,ASH)
		for i in preview.size():
			var val=preview[i]
			var pos=y+65+i*92
			fill(x,pos,ww,78,INSET)
			text(x+19,pos+31,D.date(s.turn+i),19,GOLD)
			text(x+22,pos+61,"剩余    煤 %d 份    水 %d 份    粮 %d 份    零件 %d 个"%[val.next.coal,val.next.water,val.next.food,val.next.parts],17,PAPER)
			right(x+ww-26,pos+45,319,"供给满足" if game.risk(val)=="" else game.risk(val),18,FROST if game.risk(val)=="" else DANGER)
		if preview.size()<4:text(x+7,y+462,"遇到待决定的事件，或已经到战役末尾，预估就到这里。",16,GOLD)
		button(x,y+485,276,48,"收支记录","page:history:4",2,"book")
		button(x+ww-316,y+485,313,48,"查看七日天气","page:forecast",1,"wind")

func forecast() -> void:
	var b=folio("气象观测","西口街    /    寒潮三天" if lesson else "河谷    /    七日趋势","wind",1080.,622. if lesson else 735.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	if lesson:
		for i in 6:
			var yy=y+i*68
			fill(x,yy,ww,60,INSET if i!=s.turn else Color("353641"))
			var desc=["机组尚未通电","北站煤车过站","旁路用料核对","寒潮到达","持续低温","清点水和煤"][i]
			var settled=(s.school_use or s.notes.order=="move") and i>=s.turn
			if i<s.history.size():settled=s.history[i][4]+s.history[i][5]==8
			text(x+22,yy+38,"第 %d 天     %s    /    %d °C    需热 %d 份"%[int(i/2)+1,"白天" if i%2==0 else "夜间",-12 if i<3 else -21,8 if i<3 or settled else 12],19,PAPER)
			right(b.end.x-194,yy+38,281,desc,18,GOLD)
			var target=layer if layer in host.lens.MODES else "heat"
			button(b.end.x-168.,yy+10.,156.,40.,"看地图" if i>s.turn else "回到现在" if i==s.turn else "已过","chart:"+str(i)+":"+target,2,"mark","按现在的管网试算这半天能送多少热。",i<s.turn,16)
		button(x,b.end.y-53,274.,47.,"查看风场","mapview:wind",2,"wind")
		button(x+293.,b.end.y-53,274.,47.,"查看气温","mapview:temp",2,"ice")
		button(b.end.x-266.,b.end.y-53,266.,47.,"查看热网","mapview:heat",1,"heat")
		return
	var fore=host.forecasts
	var pad=ww/maxi(1,fore.size())
	var reliable=game.tech("F1")
	var top:float=fore[0].high
	var bottom:float=fore[0].low
	for card in fore:
		top=maxf(top,card.high)
		bottom=minf(bottom,card.low)
	if top-bottom<6.:
		var midpoint=(top+bottom)*.5
		top=midpoint+3.
		bottom=midpoint-3.
	var caps=[]
	var lows=[]
	for i in fore.size():
		var ix=x+i*pad
		var item:Dictionary=fore[i]
		fill(ix+3,y,pad-7,339,Color("292b33") if i==0 else INSET)
		var px=ix+pad*.5
		caps.append(Vector2(px,y+128.+(top-item.high)*94./(top-bottom)))
		lows.append(Vector2(px,y+128.+(top-item.low)*94./(top-bottom)))
		if i>0:
			var band=[caps[i-1],caps[i],lows[i],lows[i-1]]
			poly(band,fade(ICE,.093))
			draw_line(caps[i-1],caps[i],GOLD,1.73,true)
			draw_line(lows[i-1],lows[i],ICE,1.73,true)
	if top>0 and bottom<0:
		var frost=y+128.+top*94./(top-bottom)
		draw_dashed_line(Vector2(x+9.,frost),Vector2(x+ww-10.,frost),fade(IVORY,.31),1.,5.)
	for i in fore.size():
		var ix=x+i*pad
		var item:Dictionary=fore[i]
		var px=ix+pad*.5
		mid(ix,y+33,pad,D.date(item.at,true),16,IVORY)
		var sky="wind" if item.storm>=.55 else "night" if item.at<s.turn else "ice" if item.temp<0 else "sun"
		icon(sky,px,y+71.,31.,ICE if item.temp<0 or sky=="wind" else GOLD)
		draw_circle(caps[i],4.,GOLD)
		draw_circle(lows[i],4.,ICE)
		mid(ix,caps[i].y-11.,pad,"%d°"%item.high,17,GOLD,sans_bold)
		mid(ix,lows[i].y+23.,pad,"%d°"%item.low,17,ICE,sans_bold)
		var night:Dictionary=item.shifts[1]
		var wind="风向待定" if night.seasonal else survey.Air.NAMES[night.weather.wind]+"风"
		mid(ix,y+277.,pad,wind+"    %.0f m/s"%survey.Air.speed(night.weather.storm),15,ASH if night.seasonal else PAPER)
		var stamp:int=maxi(s.turn,item.at+1)
		var mode=layer if layer in host.lens.MODES else "temp"
		button(ix+10.,y+291.,pad-21.,37.,"看夜间" if stamp>s.turn else "看现在","chart:"+str(stamp)+":"+mode,2,"mark","在地图上比较白天和夜里的气温、风速及供热。",false,15)
	prose(x+8,y+376,ww-18,"点「看夜间」，在地图上切换早晚、风场和热网。"+("气象站已启用，实际气温仍会有偏差。" if reliable else "第三天以后的风向还测不准，地图按今天的风向估算。建气象站能提高精度。"),17,ASH,24.,2)
	var first=host.heat_forecast
	fill(x,y+419.,ww,102.,INSET)
	if first.size():
		text(x+14.,y+450.,D.date(first[0])+"    ·    "+first[1],18,GOLD,ww-255.,0,serif_bold)
		prose(x+14.,y+480.,ww-274.,first[2],16,PAPER,22,2)
		button(b.end.x-218.,y+448.,206.,41.,first[3],first[4],2,"go","",false,16)
	else:
		text(x+14.,y+453.,"照现在的设备和人手，预计三条街都能领够暖气。",18,FROST,ww-210.,0,serif_bold)
		text(x+14.,y+492.,"这里只看天气变化。还要留意存煤和储库里的热能不能撑到下次补给。",16,ASH,ww-219.)
		button(b.end.x-205.,y+447.,192.,44.,"查看煤炭收支","stock:coal",4,"coal","",false,16)
	button(x,b.end.y-55,271,48,"查看气温","mapview:temp",2,"ice")
	button(x+288.,b.end.y-55,271,48,"查看热网","mapview:heat",2,"heat")
	button(b.end.x-278,b.end.y-55,271,48,"查看风场","mapview:wind",1,"wind")
func trial_screen(b:Rect2,y:float) -> void:
	var x=b.position.x
	var ww=b.size.x
	var r=host.trial_report
	if r.is_empty():return
	subtitle(x,y+20,ww,"封山 90 天 · 供热演习","夜温固定为三档   /   不动用真实仓储")
	prose(x,y+64,ww,"假定从当前煤仓、储热、管网和班表直接进入终冬，只模拟锅炉供热、发电和换热，暂不计算途中交易、融雪、施工和人员变动。",17,ASH,25,2)
	var columns=[["时段",0],["试验夜温",160],["煤仓变化",300],["储热变化",525],["峰值需求",803],["最大缺口",968]]
	for pair in columns: text(x+17+pair[1],y+129,pair[0],16,MUTE)
	for j in 3:
		var entry=r.stores[j]
		var pos=y+149+57*j
		fill(x,pos,ww,49,INSET)
		var values=[["第 1 至 30 天","第 31 至 83 天","最后七夜"][j],str([-32,-39,-50][j])+" °C","%d  ›  %d"%[entry[0],entry[1]],"%d  ›  %d"%[entry[2],entry[3]],str(entry[5]),str(entry[4])]
		for k in 6:text(x+17+columns[k][1],pos+32,values[k],17,(FROST if entry[4]==0 else DANGER) if k==5 else PAPER)
	var notice="演习期间没有住宅缺热。"
	if r.first>=0: notice="第 %d 天%s开始缺热，其中%s缺得最厉害。"%[int(r.first/2.)+1,"夜里" if r.first%2 else "早晨",D.DISTRICT_NAMES[r.critical]]
	text(x+5,y+351,notice,18,FROST if r.first<0 else DANGER)
	text(x+5,y+390,"末七夜开始时还剩 %d 份热，预计有 %d / 7 个夜晚要靠深井或运夏线。"%[r.at_peak,r.short],18,GOLD)
	var advice="能源工程必须在极点末七夜真正供热。"
	if game.built("exchanger")>0 and s.services.reserve=="normal" and r.at_peak<1200:advice="建议留出一部分储热。保持机床和北站双路供电，让余热和列车都能给储库补热。"
	if game.built("geo")>0 and "V" not in s.set_power:advice="深井未接电。打开变电房，接通深井泵。"
	text(x+5,y+425,advice,17,ASH)
	button(x,y+465,348,50,"更改放热策略","tab:2",2,"heat")
	button(x+369,y+465,348,50,"调整电路","inspect:grid",4,"power")
	button(b.end.x-360,y+465,360,50,"检查岗位交接","page:school",4,"people")
func pool_panel() -> void:
	var b=folio("西口煤场","勘测剖面    /    机运和储备","coal",1156.,724.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	var seam=s.strata
	var offer=game.mine_quote()
	var rect=Rect2(x,y,575.,326.)
	metal(rect,Color("131518"),SEAM,5.)
	var bands=[Color("42444a"),Color("4d4036"),Color("232529"),Color("3d3f45"),Color("423b32"),Color("26282c"),Color("33353a")]
	var layers=[]
	for i in bands.size()+1:
		var line1=[]
		for j in 90:
			var xx=x+12+j*6.19
			var wave=sin(0.068*j)*21+sin(0.259*j)*5.62+sin(0.33*j+i*0.21)*6.+sin(0.91*j+1.67)*2.4
			var yy=y+39+i*35.36+wave
			if i==0:yy=y+17+wave*0.42
			if i==bands.size():yy=y+309.
			line1.append(Vector2(xx,yy))
		layers.append(line1)
	for i in range(7):
		var line_a=layers[i]
		var line_b=layers[i+1].duplicate()
		line_b.reverse()
		poly(line_a+line_b,bands[i])
		line_path(line_a,Color("b9bbaf5c"),1.)
	for j in range(9):
		var u=x+25+j*65
		line(u,y+16,u,y+306,fade(EDGE,0.32))
	for k in range(7):
		line(x+11,y+28+43*k,x+560,y+28+43*k,fade(EDGE,0.27))
	for j in 4:
		var xx=x+89+j*117
		var co=GOLD if j<seam.explored else (ICE if j==seam.explored else MUTE)
		var lower=y+121+42*j
		line(xx,y+22,xx,lower,co,1.63)
		icon("mark",xx,lower,16,co)
		metal(Rect2(xx-32,lower+11,66,26),fade(BLACK,0.77),co,3.)
		mid(xx-32,lower+31,66,["浅 01","深 02","深 03","深 04"][j],14,co)
	text(x+23,y+303,"西口地勘队   /   纵向示意",13,PAPER)
	var xx=x+610
	var width=ww-612
	subtitle(xx,y+25,width,"煤炭总账","已勘探 %d / 4 层"%seam.explored)
	row(xx,y+77,width,"井下剩余",game.Words.amount("coal",seam.stock,false))
	row(xx,y+124,width,"煤仓库存 / 容量","%d / %d 份"%[s.stock.coal,estimate.cap.coal])
	row(xx,y+171,width,"累计开采",game.Words.amount("coal",seam.extracted,false))
	row(xx,y+218,width,"上一个半月的用量","%.1f 份煤 / 天"%(seam.yield/15.0) if s.turn>=30 else "尚未满 15 天")
	row(xx,y+265,width,"仓内和井下合计够用","%d 天"%game.remaining_days() if s.turn>0 else "还在统计用量",DANGER if seam.stock<2500 else FROST)
	text(xx,y+308,"满仓后减少采掘，未开采的煤继续留在矿层里。",16,ASH)
	var next=y+372
	subtitle(x,next,ww,"勘探和互助","本季还能开 %d 趟车"%s.rail)
	var named="预计能多采 "+game.Words.amount("coal",offer.new)+"。勘探要 "+game.duration_text(offer.delay*720)+"，备好 "+game.Words.price(offer.needs)+"。"
	if seam.survey>0:named="勘探中，预计 "+D.date(seam.survey)+" 收到报告。"
	if seam.explored>=4:named="四个井层都勘探完了。接下来可以用地热、蓄热，或者做贸易。"
	text(x+3,next+54,named,17,IVORY)
	if offer.why!="":text(x+4,next+84,offer.why,16,DANGER)
	button(b.end.x-246,next+32,233,49,"派出地勘队","do:mine:survey",1,"science",offer.why,offer.why!="")
	text(x+4,next+136,"灰岭联采每 90 天核对一次交付，最多 780 份煤，需要 14 份建材、7 个零件和 1 个车次。",17,PAPER)
	text(x+4,next+169,"合同剩余 %d 批，已送达 %d 份煤。需要灰岭信任 50，并完成 E2。"%[seam.joint,seam.from_south],16,ASH)
	button(b.end.x-246,next+111,233,51,"终止联采" if seam.joint>0 else "签约四批","do:mine:contract",2,"rail")
func district_board(b:Rect2,y:float) -> void:
	var x=b.position.x
	var ww=b.size.x
	var p=estimate.hot
	subtitle(x,y+21,ww,"分区阀门","调节本街室温和热惯性   /   供热不足时，按公约决定先给谁供。")
	for j in 3:
		var yy=y+52+125*j
		metal(Rect2(x,yy,ww,112),INSET,SEAM,6)
		text(x+19,yy+38,D.DISTRICT_NAMES[j],21,IVORY,-1,0,serif_bold)
		text(x+154,yy+36,"所需 %d 份    实收 %d 份    短缺 %d 份"%[p.need[j],p.received[j],p.short[j]],17,FROST if p.short[j]==0 else DANGER)
		text(x+19,yy+78,"支管容量 %d 份   /   挂接负荷 %d 份   /   余温 %d 份"%[p.max[j],s.services.demand[j],s.warmth[j]],16,ASH)
		for i in 3:
			var k=[-2,0,2][i]
			button(x+480+i*127,yy+34,116,45,["调低 2 °C","常温","调高 2 °C"][i],"do:setpoint:"+str(j)+":"+str(k),1 if s.services.setpoints[j]==k else 4,"","增暖会提高余温上限。长期节制会降低公信。",false,16)
		button(x+882,yy+34,ww-902,45,"优先供热" if j!=s.services.first else "优先中","do:serve::"+str(j),2 if j==s.services.first else 4,"mark","公约里要求先保住的基础供热量不受影响。",false,16)
	prose(x+11,y+465,ww-27,"调阀门前，看看哪条街的暖气还没送够。天冷时，每多接入 14 点负荷，锅炉就得多供约 1 份热。学会分区供热后，可以点开建筑改接支管。",17,ASH,27,3)
