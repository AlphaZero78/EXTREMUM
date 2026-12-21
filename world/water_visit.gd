extends RefCounted
## A pencil calculation on a copy of the signed day's water ledger.
## Kept out of the command log and saves. Visiting cannot reserve a seat.
const Scale=preload("res://data/allotment.gd")
const Date=preload("res://data/catalog.gd")
const LABELS=["照旧配给","一百二十人各让一份","水厂扩建后"]
const SUBJECTS=["空床怎么还留着？","这张水票归谁？","北站的人到了吗？"]
var real={}
var reading={}
var mode=0
var actual=0
var extra=0
var moved=0
var released=0
var filter_running=false
var replaced=false
var approved=0
var pending=0
var recorded=0
var asked=-1
var pretend=true
var can_file=false
var source_tab=-1
var order_state=""
var permit_date=""
var family_id=-1
var family_name=""
var reply=""
var details=[]
var policy=""

func open(g) -> void:
	pretend=g==null
	asked=-1
	extra=0
	moved=0 if pretend else g.s.seventh_moved
	actual=0 if pretend else 2 if g.s.seventh_built else int(g.s.voluntary)
	released=0 if pretend else g.s.notes.get("restored_units",0)
	filter_running=not pretend and g.flag("filter_running")
	replaced=not pretend and g.s.choices.get("withdraw",-1)==1
	real=Scale.read(moved,actual==1,actual==2,released,filter_running)
	can_file=not pretend and not g.s.ended
	approved=0 if pretend else mini(real.free,maxi(0,g.s.services.pilot_ready-g.s.services.pilot_used))
	pending=0 if pretend else g.s.services.pending
	permit_date=Date.date(g.s.services.get("pilot_due",0),true) if pending>0 else ""
	order_state=""
	policy=""
	family_id=-1
	family_name=""
	reply=""
	recorded=0
	if not pretend:
		# A reserved seat is removed when the passenger boards, but the
		# receipt on the clerk's desk must wait for the train to arrive.
		for slip in g.s.shipments:
			if slip[1]=="pilot":recorded+=slip[2]
		if "seventh" in g.s.territory:order_state="本地签发"
		elif "seventh" in g.s.opponents:order_state="暂停联络"
		elif g.sealed():order_state="山口封闭"
		elif pending>0:order_state="等候复审"
		elif approved>0:order_state="候车"
		elif real.free>0:order_state="还需要申请"
		else:order_state="还没有空位"
		if g.flag("water_works") and not g.s.seventh_built:
			policy="水厂还在施工。约好"+Date.date(g.s.notes.works_due,true)+"通水。"
		if g.flag("gate_signed") and "seventh" in g.s.territory:
			policy="门口的新告示写着“"+str(g.s.services.water_orders)+"”。"
		if released>0 and actual==1:
			policy="十五位住户领回了完整的水票。还缺 %d 人的用水。请回会议室补上。"%real.gap if real.gap>0 else "今天的水账上，又有十五位住户能领足五份水。"
		find_family(g)
	details=[empty_beds(),ration_card(g),news_from_station()]
	restore()

func find_family(g) -> void:
	# Look up a real household instead of assigning the anonymous people in
	# this scene the identity or travel history of a particular resident.
	for trip in g.s.travel:
		if trip.kind!="pilot" or trip.families.is_empty():continue
		family_id=trip.families.min()
		family_name=g.household(family_id)
		reply=family_name+"这趟车还在路上。水票我先数出来了，等他们亲自到窗口签字，才给北站发回执。"
		return
	# The same family remains at the top of the desk once their train
	# arrives. Use its immutable receipt number from the household file.
	for j in range(g.s.shipments.size()-1,-1,-1):
		var slip=g.s.shipments[j]
		if slip[1]!="pilot":continue
		var seal="接收回执 %04d 号"%slip[0]
		for key in g.s.casebook:
			var idx=int(key)
			var entry=g.s.homes[idx]
			if entry.status!="resident" or entry.at!="第七地壳城":continue
			for event in g.s.casebook[key]:
				if event[0]!=slip[4] or not str(event[1]).begins_with(seal):continue
				if family_id<0 or idx<family_id:family_id=idx
		if family_id>=0:
			family_name=g.household(family_id)
			reply=family_name+"到了。第 %04d 号回执，我亲手盖的章。同车 %d 人，一个也没落下。"%[slip[0],slip[2]]
			return
		break
	for i in g.s.homes.size():
		var h=g.s.homes[i]
		if h.status!="resident" or h.at!="第七地壳城":continue
		family_id=i
		family_name=g.household(i)
		if i==0 and g.s.register[1][3]=="":
			reply="林梅一家到了。小岚怕妈妈夜里找不着水池，拿粉笔在门边画了个箭头。"
		elif i==1 and g.s.register[2][3]=="":
			reply="葛进一家到了。他听见水管响，习惯性地往袖口找扳手。家里人笑了他半天。"
		else:
			reply=family_name+"办好了。有人问拿水票要不要带原先的门牌。我说不用，留着吧，往后寄信还用得着。"
		return

func empty_beds() -> String:
	if real.gap>0:
		return "新来的都算在内。把名字划掉也变不出水来。今天还少 "+str(real.used-real.daily)+" 份水，得想办法补齐。"
	if real.now>=Scale.BEDS:
		return "最后一张床也有人了。再多开一会儿水泵，走廊里的担架也变不成床。"
	if actual==2:
		if approved>0:return "现在能多住 "+str(real.free)+" 人，里头 "+str(approved)+" 个已经批了。那几床被子早就洗好了，谁来都能直接用。"
		return "通水那天，门卫把水票翻来覆去看了两遍。又能领五份了。现在还空着 "+str(real.free)+" 个位置。"
	if actual==1:
		if released>0:return "今天只剩一百零五人让水。"+("水厂把备用机修好了，能补上十五份。" if filter_running else "现在能多接二十一个人，没发车的批文我都留着。")
		return "原来有八十张空床，水只能养五百二十个人。现在有人匀了点水出来，能多接二十四个。再往后呢？"
	return "我天天领人去铺床，铺好就把门锁上。您看，水厂一天送来两千六百份水，五百二十个人，一人五份。还剩多少？"

func ration_card(g) -> String:
	if actual==2:
		if not pretend and not ("water_turn" in g.s.choices) and not g.s.voluntary:
			return "新水厂通了。我见过有人拿刀尖往龙头下刻记号，记住拧到哪儿能接满一杯。现在，总算不用那么小心了。"
		return "以前只拿四份水的那几家，今天都能领回第五份了。有位老人还以为我数错，把多出来的那格撕下来给我。"
	if actual==1:
		if released>0:return "这张票是今天换回来的。拿票的人说，母亲回家了，以后得勤洗床单。那枚退票章，用了一回就有点花。"
		if replaced:return "今天退了十五张，傍晚又来了十五个人签字。那两张单子得分开放，谁也不欠谁的。"
		if not pretend and g.s.choices.get("water_turn",-1)==1:
			return "背面盖的是“随时可退”。那天有个人问我，家里老人病了，能不能当天把水领回来。我把这面翻给他看。"
		return "这一百二十张票的主人点了头，才划掉最后一格。旁边留着空白。哪天能把水还上，得有人写。"
	return "一家人拿几张票，就在背后写几个名字。谁肯少领一份，得自己来说。上回有个人替邻居答应，我没让他签。"

func news_from_station() -> String:
	if pretend:return "你把收据拿近点看。发车的章盖在左边，到站的盖在右边。隔着一座山，有时候要差上四天。"
	if reply!="":return reply
	if pending>0:return "回风镇送来 "+str(pending)+" 人的申请，还没批。"+permit_date+"再来吧。我留张字条给下一班。"
	if approved>0:return "批文到了，有 "+str(approved)+" 个位置。还得等北站点灯、安排人上车。发车和到站的章，不能一起盖。"
	return "还没有回风镇寄来的到站单。要是有人来问，别说他们到了。没见着人，我不能先盖章。"

func restore()->void:
	mode=actual
	extra=0
	refresh()

func refresh()->void:
	reading=Scale.read(moved+extra,mode==1,mode==2,released,filter_running)

func change(action:String)->void:
	match action:
		"original":restore()
		"keep":mode=0
		"share":mode=1
		"build":mode=2
		"one":extra=mini(100,extra+1)
		"minus":extra=maxi(0,extra-1)
		"train":extra=mini(100,extra+24)
		"fill":
			var limit=Scale.read(moved,mode==1,mode==2,released,filter_running)
			extra=limit.free
	refresh()

func is_working()->bool:
	return mode!=actual or extra!=0

func margin_line()->String:
	var room=Scale.BEDS-reading.now
	var water=reading.daily-reading.used
	if room<0 and water<0:return "少 %d 张床，每天还缺 %d 份水。"%[-room,-water]
	if room<0:return "水够，每天还能余 %d 份。可上哪儿找这 %d 张床？"%[water,-room]
	if water<0:return "床够。水却差 %d 份，有 %d 个人领不齐。"%[-water,reading.gap]
	if room==0:return "床和饭都刚好够。门外要是再来一家，得先添住处。"
	if reading.free==0:return "还有 %d 张床，水已分完。再接一个人就要多出五份。"%room
	return "照这张单子，还能再接 %d 人。得另外去办准入手续。"%reading.free

func line() -> String:
	if is_working():return "试算用的纸我单放。这上头添多少人，都不往实账上抄。"
	if pretend:return "值班员用铅笔在水票上画了五格。领一份水，剪掉一格。"
	if policy!="":return policy
	if approved>0:return "专列批了 %d 个位置。座位先留着，回执要等车到了再签。"%approved
	if pending>0:return "第七城收到了 %d 人的申请，约在%s复审。"%[pending,permit_date]
	if recorded>0:return "回风镇的专列已经把 %d 人送到了。值班员把盖过章的收据拢成一叠，托司机带回去。"%recorded
	return "右边是水表，左边是收件窗口。能不能多接一家，问问值班员就知道了。"
