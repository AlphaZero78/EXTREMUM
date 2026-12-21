extends "res://camp/survey.gd"
## A small field notebook leaves the valley visible during orders.
var page_row=0
var day_view=0
var book_day=-1
var item_view="coal"
var query=""
var expanded=-1
var last_state=""
var flyout=""
var inspect_area=Rect2()
var pair_y=0.
var px=0.
var pw=0.
var py=0.
var tail=0.

func cabinet(title:String,place:String,icon1:String):
	inspect_area=Rect2(w-439.,90.,416.,h-193.)
	var r=inspect_area
	brass_panel(r,true)
	px=r.position.x+21.
	pw=r.size.x-42.
	py=r.position.y+100.
	tail=r.end.y-20.
	medallion(icon1,Vector2(px+22.,r.position.y+43.),21.5,true)
	text(px+59.,r.position.y+30.,place,14,GOLD,pw-103.)
	text(px+58.,r.position.y+62.,title,22 if title.length()<11 else 19,IVORY,pw-104.,0,serif_bold)
	button(r.end.x-58.,r.position.y+22.,40.,40.,"","close",4,"close","返回地图    Esc")
	pipe_bar(px-5.,py-19.,pw+10.,4.4,false)

func part(caption:String,y:float,right_text:="",tint:=HONEY):
	text(px,y+22.,caption,17,IVORY,pw if not right_text else pw*.61,0,sans_bold)
	if right_text!="":right(px+pw,y+22.,pw*.54,right_text,16,tint,sans_bold)
	line(px,y+33.,px+pw,y+33.,SEAM)

func named(top:float,caption:String,number:String,tint:=PAPER):
	text(px+3.,top+20.,caption,16,ASH,pw*.55)
	right(px+pw-3.,top+20.,pw*.59,number,17,tint,sans_bold)

func stepper(id:String,top:float,show_lock:bool):
	var rec=g.record(id)
	if rec.is_empty():return
	part("优先级",top,"日夜换班都照此执行",ASH)
	var chosen=rec.priority
	for j in 4:
		var note=["停止派人。路上已搬的货会送回北站。","别处有空余人手再来。","按同时开工的需求分配。","先补这里的空缺，再去优先级更低的地方。"][j]
		pill(px+pw*.25*j,top+45.,pw*.25-4,37.,"priority:"+id+":"+str(j),R.PRIORITY[j],j==chosen,note)
	if show_lock:
		var maximum=R.SPECS[rec.kind][5]
		text(px,top+126.,"每班保留",17,IVORY,105.,0,sans_bold)
		button(px+126.,top+99.,42.,38.,"−","lock:"+id+":-1",4,"","少留 1 人，空出来的人可去其他岗位。",rec.lock==0,21)
		var label="%d 人"%rec.lock if rec.lock else "不锁定"
		ticking("lock:"+id,px+170.,top+125.,label,17,HONEY if rec.lock else GREY,158.,1,sans_bold,1.,IVORY)
		button(px+pw-45.,top+99.,42.,38.,"+","lock:"+id+":1",2,"","先留 1 人在这里，换班时也会找人接替。",rec.lock>=maximum,21)
		var note="先补锁定岗位的空缺，余下的工人再按优先级去别处。"
		if rec.lock>0 and rec.lock>g.people_for(id):note="这个岗位还差 %d 人。先看看别处能不能少留几人。"%(rec.lock-g.people_for(id))
		prose(px,top+164.,pw,note,15,ASH,22,2)

func work_area(id:String):
	var p=s.stockpiles[id]
	var row=R.STOCKS[id]
	var item=p.item
	var area=s.zones.get(p.zone,{})
	cabinet(row[0],area.name+"  /  工作区" if area.size() else "谷地  /  可收集",R.ICONS[item])
	var q=p.amount
	var complete=q<=0
	var team=g.people_for(id)
	part("现场还有",py,R.amount(item,q),Color(R.COLORS[item]))
	bar(px,py+48.,pw,kinetics.approach("resource:"+id,q/float(maxi(1,p.start)),21.),Color(R.COLORS[item]),5.,12)
	named(py+66.,"已送到北站",R.amount(item,p.sent))
	named(py+101.,"这处的人手","已派 %d 人，%d 人在搬"%[team,g.arrived(id)])
	prose(px,py+162.,pw,g.job_text(id),17,HONEY,25,2)
	var trip=g.route_from_station(p.door)
	var length=g.route_minutes(trip)
	prose(px,py+222.,pw,row[4],17,PAPER,24,3)
	text(px,py+305.,"从北站走过去，约 "+R.hours(length)+"。",16,ASH,pw)
	if area.size() and not complete:
		stepper(id,py+328.,false)
		var count=area.piles.size()
		var txt="同一工作区有 %d 处物资，优先级一起调整。"%count if count>1 else "工人搬完会转去别处，无需逐人调动。"
		prose(px,py+444.,pw,txt,15,ASH,23,2)
		button(px,tail-44.,pw*.48,44.,"撤销这个工区","confirm_zone:"+p.zone,4,"","已搬出来的物资仍会送回北站。",false,16)
		button(px+pw*.5,tail-44.,pw*.5,44.,"查看收支","goods:"+item,2,"book")
	else:
		prose(px,py+361.,pw,"这批货已经搬完了。再去谷里找找，或派一队人往山外走。" if complete else "这里最多能容下 %d 人一起干活。划好工区后，镇民会自行补缺。到北站卸下货物，才算入库。"%R.SLOTS[item],17,ICE,26,4)
		button(px,tail-100.,pw,42.,"框选多处物资","pick:"+id,4,"mark","按住鼠标左键，拖出一块工作区。",complete,16)
		button(px,tail-46.,pw,46.,"出发考察" if complete else "在这里划工作区","trips" if complete else "zone_pick:"+id,1,"world" if complete else "work")

func project_info(id:String):
	var j=s.projects[id]
	cabinet(g.title(id),"工地   /   建设中","build")
	var portion=float(j.done)/j.labor
	part("施工进度",py,"%d%%"%floori(portion*100))
	bar(px,py+53.,pw,kinetics.approach("build:"+id,portion,19.),GOLD,7.,12)
	named(py+77.,"到场 / 已派" if g.people_for(id) else "排班","%d / %d 人"%[g.arrived(id),g.people_for(id)] if g.people_for(id) else "等人交班" if j.enabled else "已停工")
	named(py+115.,"开工",R.date(j.at))
	prose(px,py+178.,pw,g.job_text(id),17,HONEY,25,2)
	var paid="开工已领 "+R.bill(j.cost)+"。停工保留进度，撤单只退回没用掉的材料。"
	if j.has("pipe_lot"):paid="这段长 %d 米，同一张工单的暖管合并下料，每 10 米用 1 块废钢。撤单后，没用过的整块钢能退回。"%j.length
	prose(px,py+239.,pw,paid,16,PAPER,25,3)
	stepper(id,py+318.,false)
	var refund=g.unspent_materials(j)
	var terms=R.bill(refund)
	prose(px,py+454.,pw,"此时撤单，可以退回 "+terms+"。" if terms!="无需物资" else "现在撤单，没有可以退回的整份材料。",16,ASH,23,2)
	button(px,tail-44.,pw*.43,44.,"撤单","confirm_remove:"+id,4,"close")
	button(px+pw*.45,tail-44.,pw*.55,44.,"定位到工地","locate:"+id,2,"mark")

func building_info(id:String):
	var b=s.buildings[id]
	var kind=b.kind
	var spec=R.SPECS[kind]
	var display_title=g.heat_title(id) if kind in ["glass","pump","lab","house","dorm","ward","heater","pit","reuse","plant","warehouse","geo","exchanger"] else g.title(id)
	cabinet(display_title,"北站  /  旧址" if kind in ["station","ruin"] else "回风镇   /   已建成",spec[1])
	if kind=="ruin":
		art(Rect2(px,py,pw,129.),"works")
		frame(px,py,pw,129.,BRASS)
		prose(px,py+163.,pw,spec[6],17,IVORY,26,3)
		if g.staged("repair")+g.staged("mill"):
			var project=g.live_id("repair") if g.staged("repair") else g.live_id("mill")
			prose(px,py+276.,pw,"车床已经交给工程队。"+g.job_text(project),17,HONEY,26,3)
			button(px,tail-49.,pw,49.,"查看工程","select:"+project,1,"build")
			return
		part("留下旧厂房",py+236.,"用料少")
		prose(px,py+300.,pw,R.bill(R.SPECS.repair[3])+"。最多 6 人一起修，约 2 小时。",16,PAPER,22,2)
		var trouble=g.missing(R.SPECS.repair[3])
		button(px,py+337.,pw,43.,"就地修复" if not trouble else trouble,"restore_mill",1,"work",trouble,not trouble.is_empty(),17)
		part("另选厂址",py+398.,"由你规划工业区")
		prose(px,py+460.,pw,R.bill(R.SPECS.mill[3])+"。把车床搬过去，老厂的位置就空出来了。",16,PAPER,22,3)
		button(px,tail-46.,pw,46.,"到地图上选址","place:mill",2,"mark")
		return
	if kind=="warehouse":
		part("北站和全镇仓库",py,"已扩建 %d 座"%g.warehouses)
		for j in R.ASSETS.size():
			var k=R.ASSETS[j]
			var line_y=py+54.+j*61.
			named(line_y,R.NAMES[k],"%d / %d %s"%[g.occupied_storage(k),g.capacity(k),R.UNITS[k]],IVORY if g.room_for(k) else HONEY)
			bar(px,line_y+32.,pw,float(g.occupied_storage(k))/g.capacity(k),FROST if g.room_for(k) else GOLD,4.)
			hit(Rect2(px,line_y-5.,pw,48.),"goods:"+k,"查看"+R.NAMES[k]+"的来源和去向。")
		var why=g.warehouse_issue()
		var note="每类物资分开存。点上面的物资可查收支和待卸货物。"
		if g.winter_stock("food"):note="口粮中有 %d 份单独封存，封山或日常断粮时启用。"%g.winter_stock("food")
		if not s.waiting.is_empty():note="站台上还有 %d 批货。腾出库位后按到站顺序卸货。"%s.waiting.size()
		prose(px,py+444.,pw,why if why else note,16,ASH,23,4)
		button(px,tail-46.,pw*.55,46.,"增建仓库","place:warehouse",2,"build")
		button(px+pw*.58,tail-46.,pw*.42,46.,"拆除","confirm_remove:"+id,4,"",why,why!="")
		return
	if kind in ["house","dorm"]:
		art(Rect2(px,py,pw,136),"home")
		part("入住",py+163.,"%d / %d 人"%[b.seats,R.CAPACITY[kind]])
		named(py+209.,"暖管","接通了" if b.connected else "没有接通")
		named(py+248.,"本班暖券","%d / %d 张"%[b.heat_sent,b.heat_need] if b.heat_need else "空房暂不领券",HONEY if b.warm else FROST)
		prose(px,py+312.,pw,g.comfort(b),18,PAPER,26,4)
		button(px,tail-161.,pw,45.,"分配暖券" if b.connected else "从屋门口接暖管","desk:warmth:"+id if b.connected else "pipe_home:"+id,1,"heat")
		button(px,tail-105.,pw,43.,"再建一间","place:"+kind,2,"build")
		button(px,tail-49.,pw,43.,"拆除住房","confirm_remove:"+id,4,"","住户需要重新安置。")
		return
	part("在岗",py,"%d 人"%g.arrived(id))
	if kind=="station":
		named(py+43.,"候车室床位","36 人")
		named(py+81.,"全镇暖屋","%d / %d 人"%[g.warm_count,s.population],FROST if g.warm_count==s.population else HONEY)
	elif kind in ["heater","plant","exchanger","geo"]:
		named(py+43.,"正在供暖" if b.active else "暂未供暖","无需烧煤" if kind in ["geo","exchanger"] else "每小时 %d 筐煤"%b.rate if b.active else "本班未用煤")
		named(py+81.,"本班能发暖券","%d 张"%b.available)
	elif kind=="mill":
		named(py+43.,"交过的货","%d 箱零件"%b.made)
		named(py+81.,"下一箱零件","%d%%"%floori(b.progress/3.))
		bar(px,py+113.,pw,kinetics.approach("factory:"+id,b.progress/300.,19.),GOLD,5.)
	elif kind=="ward":
		named(py+43.,"病人","%d 人"%s.sick)
		named(py+81.,"暖券","%d / %d 张"%[b.heat_sent,b.heat_need])
	elif kind in ["pump","glass","pit","reuse"]:
		var good={"pump":"water","glass":"food","pit":"coal","reuse":"iron"}[kind]
		named(py+43.,"累计交货",R.amount(good,b.made))
		if kind=="pit":named(py+81.,g.vein_word(b.seam),"每人每小时 %d 筐"%g.pit_rate(b.seam))
		elif kind=="glass":named(py+81.,"暖券","%d / %d 张"%[b.heat_sent,b.heat_need])
		else:named(py+81.,"派来的人手","%d 人"%g.people_for(id))
	elif kind=="lab":
		named(py+43.,"白班研究员","已聘任" if g.lab_contract(id,true) else "缺人")
		named(py+81.,"夜班研究员","已聘任" if g.lab_contract(id,false) else "缺人")
	elif kind=="foundry":
		named(py+43.,"全镇产能","%d / 240"%g.c.industry)
		named(py+81.,"动员经费","已经拨付" if g.c.budgets.get("mobilise",false) else "等待表决")
	elif kind=="yard":
		named(py+43.,"本季专列","还剩 %d 趟"%g.c.trains)
		named(py+81.,"下季预计","可开 %d 趟"%g.train_limit())
	else:
		named(py+43.,"委托聚落","%d 个"%g.partners().size())
		named(py+81.,"地下声望","%d / 100"%g.c.trust)
	prose(px,py+139.,pw,g.job_text(id),16,GOLD,21,4)
	if kind=="lab":
		button(px,py+217.,pw,46.,"查看研究班表" if g.lab_contract(id,true) and g.lab_contract(id,false) else "招募研究员","desk:hiring:"+id,1,"people")
		button(px,py+277.,pw,43.,"查看课题与进度","desk:study",2,"science")
		button(px,py+337.,pw,43.,"暂停值班" if b.enabled else "恢复值班","priority:"+id+(":0" if b.enabled else ":2"),4,"clock")
	else:stepper(id,py+208.,true)
	var desc="候车室有 36 张床。通常每名司炉工能发 36 张暖券。全镇 108 人住暖，至少要有 3 人值班。" if kind=="station" else spec[6]
	if kind=="glass":desc="先通暖气。每种一畦菜要干 2 个工时，用 %d 桶水。收成有 %d 份口粮。"%[1 if g.researched("D3") else 2,g.greenhouse_yield()]
	if kind=="plant":desc="两人到岗即可发电。全镇目前可供 %d 路电，已接通 %d 路。"%[g.instant_power,g.running_power.size()]
	if kind=="ward":
		var medical=g.milestone("medic")
		var relief=g.c.flags.get("care_until",0)>g.c.shift
		var rate=(2. if medical else 1.)*(1.5 if relief else 1.)
		desc=("白河医生已经来镇。 " if medical else "")+("有送饭补贴。 " if relief else "")+"单人照护效率为平时的 %d%%。每名病人约需 %d 分钟照护，休息也能康复。"%[roundi(rate*100.),ceili(120./rate)]
	if kind=="pump":desc="正常供水时，每人每小时送 %d 桶。库存达到 %d 桶后暂停。"%[g.pump_rate(),g.stock_goal("water")]
	if kind=="foundry":desc="议会通过预算后，每 36 个工时备好 6 点产能。最后一批只补到 240 点，领料按整份算。"
	if kind=="station" and s.complete:desc="每班留足人手，北站也能为附近的住宅和温室供热。检查管道是否相通。"
	prose(px,py+439.,pw,desc,16,ASH,22,3)
	var link=["查看收支","goods:"+("parts" if kind=="mill" else "food" if kind=="glass" else "water" if kind=="pump" else "coal")]
	if kind=="lab":link=["人才培养","desk:hiring"]
	if kind in ["glass","ward"]:link=["分配暖券","desk:warmth:"+id]
	if kind=="pit":link=["煤炭收支","goods:coal"]
	if kind in ["office","yard"]:link=["去地区图","trips"]
	if kind=="office" and g.c.towns.values().any(func(t):return t.rule):link=["查各地收支","desk:handover"]
	if kind=="foundry":link=["查看动员预算" if g.c.budgets.get("mobilise",false) else "提请议会拨款","desk:plans:mobilise"]
	if kind=="reuse":link=["查看收支","goods:iron"]
	if kind in R.BOILERS:link=["从这里接暖管","pipe_home:"+id]
	if kind=="plant" and b.connected:link=["安排供电","desk:power"]
	if kind=="plant" and not b.connected:button(px,py+355.,pw,39.,"安排供电","desk:power",4,"power")
	if kind in ["glass","ward"] and not b.connected:link=["给这里接暖管","pipe_home:"+id]
	button(px,tail-46,pw*.56,46.,link[0],link[1],2,"go","",false,16)
	button(px+pw*.59,tail-46,pw*.41,46.,"分配暖券" if kind=="station" else "拆除","desk:warmth" if kind=="station" else "confirm_remove:"+id,4,"","",false,16)

func site_info(id:String):
	if id in s.stockpiles:work_area(id)
	elif id in s.buildings:building_info(id)
	elif id in s.projects:project_info(id)
	elif "@" in id:
		var name=id.get_slice("@",0)
		cabinet(R.SPECS[name][0],"回风镇  /  已铺设","pipe" if name=="pipe" else "road")
		prose(px,py+33.,pw,R.SPECS[name][6],17,IVORY,26,4)
		prose(px,py+164.,pw,"拆除会移走同一张工单铺设的整段。"+("管道断开后，下游的房子会失去暖气。" if name=="pipe" else "行人会改走雪地或其余道路。"),17,GOLD,26,5)
		button(px,tail-106.,pw,46.,"继续铺设","extend:"+id,1,"build")
		button(px,tail-48.,pw,44.,"拆除这一段","confirm_lift:"+id,4)
	else:
		cabinet("已经完工","回风镇","build")
		prose(px,py+30.,pw,"工人已转去下一处。关掉这张工单就能回到地图。",17,PAPER,26,3)

func builder():
	cabinet("建设","回风镇  /  选择设施","build")
	var page=a.cabinet_page if s.complete else 0
	var items=[R.PLANS,R.INDUSTRY,R.REGION][page].duplicate()
	if s.complete and page==0:items.insert(1,"dorm")
	if page==1:items.erase("dorm")
	var top=py
	if s.complete:
		for j in 3:
			pill(px+pw*j/3.,py-4.,pw/3.-4.,37.,"chapter:"+str(j),["基本生活","工业与科研","地区工程"][j],page==j,"",false,16)
		top+=46.
	var gap=67. if not s.complete else 60. if not page else 72.
	for i in items.size():
		var k=items[i]
		var spec=R.SPECS[k]
		var pos=top+gap*i
		var cmd="place:"+k
		var moving=k=="mill" and (not s.buildings.has("ruin") or g.staged("mill") or g.staged("repair"))
		var cost=g.price_of(k)
		var shortage=g.missing(cost)
		var problem=g.grade(k)
		var title=("查看机修厂" if moving else "迁建机修厂") if k=="mill" else spec[0]
		if moving:cmd="mill"
		var help=spec[6]
		if problem!="":
			help=problem
			if k=="pit":cmd="region:ridge"
			elif k in R.REQUIRE:cmd="desk:study:"+R.REQUIRE[k]
			elif k=="office":cmd="trips"
		if shortage!="":help+=" "+shortage
		var box=Rect2(px,pos,pw,gap-8.)
		metal(box,Color("363334") if hover==cmd else NIGHT,HONEY if hover==cmd else SEAM,4.)
		medallion(spec[1],Vector2(px+31.,pos+box.size.y*.5),20.,hover==cmd)
		text(px+66.,pos+25.,title,18,IVORY,pw-100.,0,serif_bold)
		var line1="需 "+R.bill(cost) if not moving else "查看车床和工人的情况"
		if problem!="":line1=problem
		text(px+66.,pos+box.size.y-12.,clip_str(line1,pw-78.,15),15,ASH if shortage=="" and not problem else GOLD,pw-71.)
		icon("go",px+pw-20.,pos+23.,17.,HONEY)
		hit(box,cmd,help)
	if "ruin" in s.buildings and g.staged("mill")+g.staged("repair")==0 and not page:
		button(px,tail-86.,pw,44.,"去旧机修厂，看看就地修要什么","select:ruin",2,"work","",false,16)
		text(px+2.,tail-8.,"木板房能住 12 人。空地由你选，别堵住门。",15,MUTE,pw)
	elif s.complete and page==2:
		prose(px,top+331.,pw,"地区工程也建在回风镇。先试制对应技术，再选好厂址。远行的队伍从北站出发。",17,ASH,26,3)
		button(px,tail-47.,pw,46.,"查看经费与接班","desk:plans",2,"book","",false,16)
	else:
		prose(px,tail-60.,pw,"确认开工才领料。房子和炉房都要接进管网。选中上锁的建筑，可以去查解锁条件。",16,MUTE,23,3)
		
func staff_items()->Array:
	var rows=[]
	for id in s.buildings:
		var b=s.buildings[id]
		if b.kind not in ["house","dorm","ruin","warehouse"]:rows.append([id,g.title(id),R.SPECS[b.kind][1]])
	for id in s.projects:rows.append([id,g.title(id),"build"])
	for id in s.zones:
		var group=s.zones[id]
		if group.piles.any(func(k):return s.stockpiles[k].amount>0):rows.append([id,group.name,"zone"])
	return rows

func paging(y:float,count:int,per:int)->int:
	var pages=maxi(1,ceili(float(count)/per))
	page_row=clampi(page_row,0,pages-1)
	button(px,y,44.,37.,"","older",4,"back","上一页",page_row==0)
	button(px+pw-44.,y,44.,37.,"","newer",4,"go","下一页",page_row>=pages-1)
	mid(px+48.,y+24.,pw-96.,"%d   /   %d"%[page_row+1,pages],16,ASH,numbers)
	return page_row*per

func staff():
	cabinet("当班人手","白班    06:00 至 18:00" if g.is_day() else "夜班    18:00 至次日 06:00","people")
	part("当班 %d 人"%g.on_duty,py,"%d 人待命"%g.at_rest)
	var rows=staff_items()
	var first=paging(tail-39.,rows.size(),5)
	for i in mini(rows.size()-first,5):
		var item=rows[i+first]
		var id=item[0]
		var r=g.record(id)
		var top=py+43.+i*81.
		var dest=id
		if id in s.zones:
			for pid in s.zones[id].piles:
				if s.stockpiles[pid].amount>0:dest=pid;break
		type_mark("work" if item[2]=="zone" else item[2],Vector2(px+13.,top+16.),12.,GOLD)
		var lab=clip_str(item[1],175.,16,sans_bold)
		text(px+32.,top+22.,lab,16,IVORY,177.,0,sans_bold)
		var state="留 %d 人  ·  "%r.lock if r.lock>0 else ""
		ticking("duty:"+id,px+pw-179.,top+22.,state+"已派 %d 人"%g.people_for(id),15,HONEY if r.lock else FROST,153.,2)
		icon("go",px+pw-11.,top+16.,15.,GOLD)
		if r.get("kind","")=="lab" and id in s.buildings:
			hit(Rect2(px,top,pw,32.),"select:"+id,"前往科研站查看这班的情况。")
			for n in 2:
				var letter="白班" if not n else "夜班"
				letter+="已聘" if g.lab_contract(id,n==0) else "待聘"
				pill(px+pw*n*.31,top+35.,pw*.31-5.,33.,"desk:hiring:"+id,letter,false,"点此查看科研站两班人手。",false,15)
			pill(px+pw*.62,top+35.,pw*.38-4.,33.,"priority:"+id+(":0" if r.enabled else ":2"),"暂停值班" if r.enabled else "恢复值班",not r.enabled,"停用后研究员可暂时回到工班。",false,15)
			continue
		hit(Rect2(px,top,pw,32.),"select:"+dest,"点这里到现场。建筑可以锁定每班留守的人数。")
		for rank in 4:
			pill(px+rank*pw*.25,top+35.,pw*.25-4.,33.,"priority:"+id+":"+str(rank),R.PRIORITY[rank],r.priority==rank,"先保留锁定的人手，再按优先级补缺。",false,15)
	var stats=g.roll_summary()
	var text1="能出勤的有白班 %d 人、夜班 %d 人。点建筑名锁定留守人数。科研站单独聘人。"%[stats.day,stats.night]
	if g.gaps>0:text1="当班人手比锁定的岗位少 %d 人。请先减少别处的留守人数。"%g.gaps
	prose(px,tail-104.,pw,text1,15,GOLD if g.gaps else ASH,21,3)
