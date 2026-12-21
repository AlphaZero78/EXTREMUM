extends "res://camp/timekeeper.gd"
## Read the same work orders, reserves and shift roster that the clock uses.
## Links only select a place or a tool. They never assign, spend or sign.
const STOPS=["东井和粮车","煤与旧木料","让人住进屋","给屋子通暖气","第一夜","机修厂复工","第一箱零件"]
func live_id(kind:String)->String:
	for id in s.buildings:
		if s.buildings[id].kind==kind:return id
	for id in s.projects:
		if s.projects[id].kind==kind:return id
	return ""

func zone_of(id:String)->String:
	if id in s.stockpiles:return s.stockpiles[id].zone
	return id if id in s.zones else ""

func has_source(item:String)->bool:
	for p in s.stockpiles.values():
		if p.item==item and p.amount>0 and p.zone in s.zones and s.zones[p.zone].enabled:return true
	if item=="water" and s.buildings.values().any(func(b):return b.kind=="pump" and b.enabled):return true
	if item=="food" and s.buildings.values().any(func(b):return b.kind=="glass" and b.active):return true
	return false

func find_pile(item:String)->String:
	for p in s.stockpiles.values():
		if p.item==item and p.amount>0 and assigned.get(p.id,0)>0:return p.id
	for p in s.stockpiles.values():
		if p.item==item and p.amount>0:return p.id
	return ""

func need_item(item:String)->Array:
	var possible={"water":"pump","food":"glass","parts":"mill","coal":"pit","timber":"reuse","iron":"reuse"}.get(item,"")
	if possible!="":
		var building=live_id(possible)
		if building in s.buildings and (s.store[item]<stock_goal(item) or not s.buildings[building].enabled):
			return ["查看"+title(building),"select:"+building]
	var id=find_pile(item)
	if id!="":
		var site=title(id)
		if has_source(item):return ["查看"+site,"select:"+id]
		return ["去"+site,"pick:"+id]
	if s.complete and item=="coal":return ["建采煤场","place:pit"] if "ridge" in s.explored else ["看西山旧道","region:ridge"]
	if s.complete and item in ["iron","timber"]:return ["建拆料工场","place:reuse"]
	if item=="water":return ["在河岸取水","place:pump"]
	if item=="food" and s.store.parts>0:return ["建余热温室","place:glass"]
	return ["查看谷外","trips"]

func job_text(id:String)->String:
	if id in s.projects:
		var task=s.projects[id]
		if not task.enabled:return "施工已暂停。"
		if arrived(id)==0:
			if people_for(id)>0:return "已经派出 %d 人，他们还在路上。"%people_for(id)
			if task.priority>=3:return "已优先排工。工人送完手头的货就来。急着开工时，可暂时调低别处的优先级。"
			return "暂时没人过来。提高施工优先级，或等其他工地完工。"
		var minutes=ceili((task.labor-task.done)/float(arrived(id)))
		return "按现在的人手，还要 "+R.hours(minutes)+"。"
	if id in s.stockpiles:
		var p=s.stockpiles[id]
		if p.amount<=0:return "已经搬空了。"
		if not room_for(p.item):return R.NAMES[p.item]+"已经存满。先建仓库，或等镇里取用一些再搬。"
		if not p.zone in s.zones:return "还没划入工作区。"
		if not s.zones[p.zone].enabled:return "这个工作区暂停了。"
		if s.zones[p.zone].priority<3 and s.store[p.item]>=stock_goal(p.item):return "库存已到 %d %s。工人送完这一趟就停，库存降下来再来。"%[stock_goal(p.item),R.UNITS[p.item]]
		var people=assigned.get(id,0)
		if not people:
			if targets.has(id):return "等上一趟货送回北站，工人就来。"
			return "工人正忙，或仓里已有储备。调到优先可以先搬这里。"
		var carrying=0
		for w in s.workers:
			if w.get("source","")==id and w.cargo>0:carrying+=w.cargo
		if carrying:return "有 "+R.amount(p.item,carrying)+" 正往北站送。"
		if arrived(id):return "有 %d 人正在%s。"%[arrived(id),R.TASKS[p.item]]
		return "有 %d 人正赶过来。"%people
	if not id in s.buildings:return ""
	var b=s.buildings[id]
	if b.kind in ["house","dorm","ruin"]:return comfort(b)
	if b.kind=="warehouse":return "新仓库已经接收北站的货物。点开库存可查每类物资能存多少，站台还有多少没卸。"
	if b.kind=="lab":
		if not b.enabled:return "科研站暂停。重新启用后，研究员会回来值班。"
		if lab_contract(id,is_day()).is_empty():return "这班还没聘研究员。点「招募研究员」，从工程师里选人。"
		match lab_status(id):
			"休养中":return "这班的研究员正在休养。等他复工，或在班表里调换人选。"
			"外出中":return "这班的研究员在镇外。回来后会继续原来的课题。"
			"交班中":return "研究员已出发，到站后就开始工作。"
			"待到岗":return "研究员已聘任，正在交接手头的工作。"
		return research_summary()
	var product={"mill":"parts","glass":"food","pit":"coal","pump":"water"}.get(b.kind,"")
	if product and not room_for(product):return R.NAMES[product]+"库位已满。请加盖仓库，或等库存降下来再开工。"
	if b.kind=="pump" and b.enabled and researched("C4") and "pump" in running_power:
		return "电泵自动补水。每小时最多抽 %d 桶，备够就停。"%(3*pump_rate())
	if not b.enabled:return "已停工。选一种优先级就能恢复。"
	if people_for(id)>0 and not arrived(id):return "工人正赶来，到岗后开工。"
	if b.kind in R.BOILERS:return comfort(b)
	if b.kind=="glass" and not b.warm:
		if not b.connected:return "温室没通暖管。把门口的铜接头连到有热源的暖管。"
		if b.door not in safe_doors:return "接好了管子，但上游没有炉火。检查煤和当班人手。"
		return "温室只领到 %d 张暖券，凑够 6 张才能种菜。点「分配暖券」调拨，或给炉房增派人手。"%b.heat_sent
	if b.kind=="ward" and not s.sick:
		if s.flags.has("last_recovery") and s.time-s.flags.last_recovery<2*R.DAILY:return R.date(s.flags.last_recovery)+"，病人都康复了。暂时不必留人。"
		return "目前没人需要照料。有病人时会自动安排人手。"
	if b.kind=="pump" and s.store.water>=stock_goal("water"):return "已存够 %d 桶水。低于这个数，水泵会重新启动。"%stock_goal("water")
	if b.kind=="glass" and s.store.food>=stock_goal("food"):return "已存够 %d 份口粮。低于这个数，温室再开工。"%stock_goal("food")
	if b.kind=="glass" and not glass_duty.has(b.id) and not glass_order.is_empty() and b.warm:
		var primary=glass_order[0]
		if primary!=b.id and primary in s.buildings:
			return "这次由"+heat_title(primary)+"补足口粮。"+("这里只留 %d 人值守。"%b.lock if b.lock else "工人可去别处补班。")+"缺口变大时会一起开工。"
		return "正在核对下一批用粮，缺粮时再播种。"
	if b.kind=="mill":
		if s.store.parts>=stock_goal("parts") and not b.progress:return "已存够 %d 箱零件，领用后再开工。"%stock_goal("parts")
		if b.progress==0:
			var why=missing({"iron":2,"coal":1})
			if why!="":return "下次开工"+why
	if b.kind=="reuse":
		if not room_for("timber") and not room_for("iron"):return "木料和废钢都已满仓。工人先去别处帮忙，库里腾出地方再回来。"
		if s.store.timber>=stock_goal("timber") and s.store.iron>=stock_goal("iron"):return "木料和废钢都备够了。低于 %d 捆木料或 %d 块废钢时会重新派工。"%[stock_goal("timber"),stock_goal("iron")]
	if b.kind=="pit" and s.store.coal>=stock_goal("coal") and b.priority!=3:return "已备足 %d 筐煤，低于这个数再开工。调到优先可继续采到满仓。"%stock_goal("coal")
	if b.kind=="foundry":
		if not c.budgets.get("mobilise",false):return "还没拨款。去「工程」选「动员经费」，提请议会表决，至少要有 5 票赞成。"
		if c.industry>=240:return "已经备足 240 点产能，领用后再开工。"
	if not arrived(id):return "还没人值班。可以锁定留守人数。"
	if b.kind in ["glass","ward"] and not b.warm:return comfort(b)
	if b.kind=="glass" and b.progress==0 and s.store.water<(1 if researched("D3") else 2):return "缺水，菜畦浇不上。"
	if b.kind=="mill":return "这箱零件还要 "+R.hours(ceili((300-b.progress)/float((arrived(id)+.5*skilled.get(id,0))*(1+int(researched("B1"))+int("mill" in running_power)))))+"。"
	if b.kind=="glass":return "下次收菜还需 "+R.hours(ceili((120-b.progress)/float(arrived(id))))+"，能收 %d 份口粮。"%greenhouse_yield()
	if b.kind=="pump":return "每小时取 %d 桶净水。"%(pump_rate()*arrived(id))
	if b.kind=="pit":return "每人每小时采 %d 筐煤，现有 %d 人。"%[pit_rate(b.seam),arrived(id)] if b.active else "备煤已到目标，取用后再补。"
	if b.kind=="reuse":
		var timber=mini(room_for("timber"),5+2*int(researched("B1")))
		var iron=mini(room_for("iron"),4+2*int(researched("B2")))
		if not timber:return "木料已满仓，下一批只能收 %d 块废钢。"%iron
		if not iron:return "废钢已满仓，下一批只能收 %d 捆木料。"%timber
		return "下一批最多能收 %d 捆木料和 %d 块废钢。"%[timber,iron]
	if b.kind=="foundry":
		var lot=foundry_lot()
		var lack=missing(lot.fee)
		if lack:return "下一批"+lack
		return "再做 %d 个工时，领用%s，可备好 %d 点产能。"%[ceili(maxi(0,lot.minutes-b.progress)/60.),R.bill(lot.fee),lot.amount]
	if b.kind=="office":
		var mandates=partners().size()
		var districts=A.POST.filter(func(k):return c.towns[k].rule).size()
		if districts:return "联络处负责接听 %d 处公所的来电。"%districts+("另有 %d 处委托谈判。"%mandates if mandates else "")
		return "有 %d 个聚落委托回风镇谈判。"%mandates if mandates else "联络处有人值班，可以联系邻镇、核账和派车。"
	if b.kind=="yard":return "本季还能开 %d 趟专列。"%c.trains
	if b.kind=="ward":return "全镇还有 %d 位病人。下一位病人已经完成了 %d%% 的休养和治疗。"%[s.sick,clampi(floori(s.recovery*100./120.),0,99)]
	return ""

# A reserve-only estimate, not a promise of future production. Do not count
# material assigned to a caravan as usable by a boiler or a resident.
func reserve_warning(minutes:int,bill:Dictionary,leaving:int)->String:
	var remain=maxi(1,need_per_day("food")-leaving)
	var available={"coal":burn,"water":remain/12.,"food":remain/24.}
	var shortest=minutes
	var item=""
	for good in ["coal","water","food"]:
		if available[good]<=0.:continue
		var net=stock_after(good,bill.get(good,0))
		var cover=floori(net*60./available[good])
		if cover>=shortest:continue
		if good=="food" and working_kind("glass")>0 and net>=remain:continue
		if good=="water" and (working_kind("pump") or "pump" in running_power) and net>=remain*2:continue
		shortest=cover
		item=good
	if item.is_empty():return ""
	var remain_stock=stock_after(item,bill.get(item,0))
	var phrase=R.NAMES[item]+"剩 %d %s，只够 "%[remain_stock,R.UNITS[item]]+R.span(shortest) if shortest>0 else "出发后就没有"+R.NAMES[item]+"了"
	if item=="coal":
		var tip="查好采煤场和货线。" if "ridge" in s.explored else "可先去西山找煤。"
		return "只算炉房，"+phrase+"。"+("路上还得补煤。" if leaving==0 else tip)
	if item=="water":return "只算饮用，"+phrase+"。先在净水账里调高备水目标。"
	return "只算镇内用餐，"+phrase+"。出发前检查温室和粮窖。"

func first_cold_home()->String:
	for id in s.buildings:
		var b=s.buildings[id]
		if b.kind in ["house","dorm"] and not b.warm and b.get("seats",1)>0:return id
	return ""

func room_goal()->int:
	return maxi(0,ceili((s.population-36-count_kind("dorm")*36)/12.))

func staged(kind:String)->int:
	var n=0
	for j in s.projects.values():
		if j.kind==kind:n+=1
	return n

func status_for(label:String)->String:
	if s.complete:
		match label:
			"water":return "每天从北站领 %d 桶。汲水站一人每小时能打 %d 桶，浇菜另算。"%[need_per_day("water"),pump_rate()]
			"food":return "每天从北站领 %d 份。每次收菜有 %d 份。缺水、停暖或没人看棚就停产。"%[need_per_day("food"),greenhouse_yield()]
			"coal":return "取暖每小时用 %d 筐，车间另算。西山的货线封山时停运，镇里要能自己产煤。"%burn
			"iron","timber":return "拾荒的东西总会搬完。拆料工场不断回收木料和废钢，山外也能定期送货。"
			"parts":return "机修厂每箱要领两块废钢、一筐煤。试制、修路和扩建都要先备零件。"
	match label:
		"food":return "全镇每小时要吃 %s 份口粮。红棚车的面搬完了，还能去老粮窖找。"%number_rate("food")
		"water":return "全镇每小时喝 %s 桶水。设好工作区，工人会把水送回北站。"%number_rate("water")
		"coal":return "眼下各处炉房每小时要烧 %d 筐煤。机修厂另外领煤，入夜也要留足储备。"%burn
		"iron":return "铺暖管和修车床都要用钢板。拆车场搬空了，还能拆桥边的废车。"
		"timber":return "一间木板房要用 8 捆木料。铺路每 8 米还要用 1 捆。"
		"parts":return "一箱零件要用 2 块废钢和 1 筐煤。要把过冬的温室盖起来，得先让车床转起来。"
	return ""

func number_rate(key:String)->String:
	var n=need_per_day(key)
	return str(int(n/24)) if n%24==0 else "约 %.1f"%(n/24.)

func pledge()->Array:
	return [
		[s.gathered.water>0 and s.gathered.food>0,"%d 桶水，%d 份粮"%[s.gathered.water,s.gathered.food],"pick:well"],
		[s.gathered.timber>0 and s.gathered.coal>0 and s.gathered.iron>0,"木料、煤、废钢","pick:wood"],
		[beds>=s.population,"%d / %d 人"%[mini(beds,s.population),s.population],"place:house"],
		[warm_count>=s.population,"%d / %d 人"%[warm_count,s.population],"pipes"],
		[s.time>=R.DAWN,"已天亮" if s.time>=R.DAWN else "夏 2 日 06:00","clock"],
		[count_kind("mill")>0,"已完工" if count_kind("mill") else "施工中" if staged("mill")+staged("repair")>0 else "修好旧厂或另选厂址","select:ruin" if not s.flags.get("factory_plan",false) else "mill"],
		[s.made>0 and (s.complete or s.store.food>=3 and s.store.water>=6 and s.store.coal>=2),"%d 箱已交货"%s.made if s.made else "需要钢板和煤","mill"]]

func hint(title:String,body:String,link:String,act:String,important:=false)->Array:
	return [title,body,link,act,important]

func missing_order(kind:String)->Array:
	var cost=R.SPECS[kind][3]
	for k in cost:
		if s.store[k]>=cost[k]:continue
		var target=need_item(k)
		if has_source(k) and assigned.get(find_pile(k),0)>0:
			return hint(R.SPECS[kind][0]+"还在等材料",missing(cost)+"让时间继续走，等工人把货送回来。","看收支","goods:"+k)
		return hint("先备"+R.NAMES[k],missing(cost)+"在地图上划出一片工作区，让工人去搬。",target[0],target[1])
	return []

func gap_stock(item:String)->float:
	var hours=2. if has_source(item) else 3.5
	if item=="coal":return maxf(2.,need_per_hour(item)*hours)
	return maxf(1.,need_per_hour(item)*hours)

func advice()->Array:
	if s.ended:return hint("战役回顾",s.reason,"查看记录","desk:results",true)
	if s.complete:return beyond_advice()
	for key in ["water","food","coal"]:
		var low=s.store[key]<=(ceili(gap_stock(key)))
		var empty=s.store[key]<=0
		if low:
			var get_it=need_item(key)
			var what=R.NAMES[key]
			var spot=find_pile(key)
			var urgent="先让工人把"+what+"送回来。"
			if not empty and s.store[key]+incoming.get(key,0)>gap_stock(key):continue
			if get_it[1].get_slice(":",1) in s.buildings:urgent=job_text(get_it[1].get_slice(":",1))
			elif spot!="" and zone_of(spot)!="":urgent="提高工作区的优先级。"+job_text(spot)
			elif spot!="":urgent="去"+title(spot)+"划出工作区，工人会把"+what+"送回来。"
			elif key=="food":urgent="先去东岸找粮，或者给温室派人。"
			elif key=="coal":urgent="西山旧道可能还有煤。"
			return hint(what+("用完了" if empty else "快用完了"),urgent,get_it[0],get_it[1],true)
	if not s.flags.get("marked",false):
		return hint("先找水和粮","点下方「工作区」，拖框圈住东井和红棚车。也可以点物资图标，单独派人去搬。","划工作区","pick:well")
	for key in ["water","food","coal","timber","iron"]:
		if has_source(key) or s.gathered[key]>0:continue
		var target=need_item(key)
		var desc={"water":"去东井打水。井口在北站东南边，离红棚车很近。","food":"红棚车里有面粉。划进工作区，叫人把粮袋送回北站。","coal":"晚上炉子每小时烧 2 筐煤。去西边的卸煤台，顺便把木料也圈进来。","timber":"站台上还有 %d 人没床位。去旧街搬木料，给他们搭房子。"%maxi(0,s.population-beds),"iron":"每间木板房要用 2 块废钢，铺暖管也要用。去拆车场找钢板。"}
		return hint("还要找"+R.NAMES[key],desc[key],target[0],target[1])
	var need=room_goal()-count_kind("house")-staged("house")
	if need>0:
		var bad=missing_order("house")
		if bad.size()>0:return bad
		return hint("还要盖 %d 间木板房"%need,"每间能住 12 人。点平地先盖一间，或按住左键拖一排。勾选「一起铺暖管」就能看到总用料。","选一块空地","place:house")
	var cold_home=first_cold_home()
	if cold_home!="" and s.projects.values().all(func(row):return row.kind!="pipe"):
		var home=s.buildings[cold_home]
		if not home.connected:
			return hint("把暖气送到屋里","点「接暖管」，选「预览全镇缺的暖管」。看清要用几块废钢，再确认开工。也能单接这一间。","接暖管","pipe_home:"+cold_home)
		return hint("屋里的暖券不够",comfort(home),"分配暖券","desk:warmth:"+cold_home,true)
	if s.projects.size():
		var task=s.projects.values().front()
		return hint("工地 · "+title(task.id),job_text(task.id)+"到工地可以调整先后。","看工地","select:"+task.id)
	if count_kind("mill")==0:
		var needed=missing_order("repair")
		if needed.size():return needed
		return hint("让旧车床转起来","旧厂就地修省料。想重新安排工业区，可以选一块空地，把车床搬过去。","去旧机修厂","select:ruin")
	if not s.made:
		var id=live_id("mill")
		return hint("做出第一箱零件",job_text(id)+"车间要用 2 块废钢和 1 筐煤。","去机修厂","select:"+id)
	if s.time<R.DAWN:return hint("守到明早六点","18 点交班，夜里可用的人少。点北站，把「每班保留」调到 3 人，够给 108 名居民发暖券。","看值班安排","staff")
	if not s.complete:return hint("让镇子稳下来","先让大家都有暖气。再备好 6 桶水、3 份口粮、2 筐煤。","检查供暖","heat")
	return beyond_advice()

func beyond_advice()->Array:
	return hint("出门考察","点地区图派队，从东岸寻人、从西山找煤。","查看地区图","trips")

func goal_route(i:int)->String:
	var pair=pledge()[i]
	if pair[0]:return ["goods:water","goods:timber","population","layer:heat","weather","mill","goods:parts"][i]
	if i==0 and not has_source("food") and has_source("water"):return "pick:wagon"
	if i==1:
		for k in ["coal","timber","iron"]:
			if not has_source(k) and s.gathered[k]==0:return need_item(k)[1]
	if i==3:
		var target=first_cold_home()
		if target!="" and not s.buildings[target].connected:return "pipe_home:"+target
		if beds<s.population:return "place:house"
		return "desk:warmth"
	return pair[2]
