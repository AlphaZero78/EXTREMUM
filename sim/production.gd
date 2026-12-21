extends "res://sim/crisis.gd"
## All rules are rates for twelve hours of work. The minutes actually
## worked are integrated in realtime.gd and posted to receipts.gd.
const FIELD_BASE=[725,814,225,548]
const FIELD_ACTIVITY=["夏粮采收","秋粮入仓","窖内采菇","春菜采收"]
const MEALS={"lean":85,"full":100,"rich":112}
const CONTROLS={"mine_target":[25,100,5],"snow_reserve":[0,300,10],"parts_share":[0,100,10],"meal_percent":[85,112,1],"melt_scope":[0,2,1],"water_order":[0,2,1]}

func meal_percent()->int:
	return int(s.services.get("meal_percent",MEALS.get(s.ration,100)))

func production_policy(id:String,n:int)->String:
	if not id in CONTROLS:return "这里不能调整这项生产安排。"
	var bounds=CONTROLS[id]
	if n<bounds[0] or n>bounds[1] or (n-bounds[0])%bounds[2]!=0:return "请在刻度范围内调整。"
	s.services[id]=n
	if id=="meal_percent":
		s.ration="lean" if n<100 else "rich" if n>=112 else "full"
	pulse("order")
	return ""

func workers_here(post:String)->int:
	return int(s.live.sites.get(post,0)) if has_clock() else int(s.jobs.get(work_type(post),0))

func farms(at:int,cl:Dictionary,temp:int,hot:Dictionary,circuits:Array,dry:bool,irrigation:float)->Dictionary:
	var crews=workers_here("farm")
	var per=field_rate(cl)
	var running=at>=28 and crews>0
	var surface=per*crews if running else 0
	if not s.corn:surface=int(surface*.76)
	var extra=480 if running and cl.year==8 and cl.q<2 else 0
	surface+=extra
	if running and has_clock():surface+=legacy_gain("farm")
	if temp<=-38:surface=int(surface*.38)
	var base=610+320*int(tech("D3"))+460*int(tech("D4") and "G" in circuits)+110*int("G" in circuits)
	var count=mini(operating("farm"),at_work("food"))
	var capacity=base*count
	var greenhouse=capacity
	if not hot.greenhouse or dry:greenhouse=int(greenhouse*.36)
	if irrigation<1.:greenhouse=floori(greenhouse*(.5+.5*irrigation))
	var components={}
	if surface>0:components["向阳农站 · "+FIELD_ACTIVITY[cl.q]]=surface
	var breakdown={}
	if has_clock():
		var rank=0
		for key in s.budget:
			var post="site_"+str(key)
			if s.budget[key]!="farm" or workers_here(post)==0:continue
			var bonus_crop=160 if land(int(key))=="sun" else 0
			var portion=int(greenhouse*(rank+1)/maxi(1,count))-int(greenhouse*rank/maxi(1,count))
			# Land benefits apply to production too. An empty or disabled
			# greenhouse cannot create a separate harvest.
			bonus_crop=int(bonus_crop*float(portion)/maxi(1,base))
			breakdown[post]=portion+bonus_crop
			components[place_title(post)]=portion+bonus_crop
			rank+=1
	else:components["余热温室"]=greenhouse+site_yield("farm",160)
	if tech("D5"):components["营养回收工厂"]=420
	if tech("D6") and "G" in circuits and not dry:components["闭环农业舱"]=1220
	var total=0
	for amount in components.values():total+=amount
	return {"sources":components,"field":surface,"field_teams":crews,"unit":per,"activity":FIELD_ACTIVITY[cl.q],"bonus":extra,
		"first":at<28,"sites":breakdown,"greenhouse":greenhouse,"greenhouse_rate":base,"active":count,
		"dry":dry,"limited":irrigation<1.,"irrigation":irrigation,"cold":not hot.greenhouse,"food":total}

func field_rate(cl:Dictionary)->int:
	var loss=clampi((10-D.SUMMER[cl.year-1])*22,0,333)
	return maxi(48,FIELD_BASE[cl.q]-loss)

func field_stage()->String:
	if workers_here("farm")==0:return "stubble"
	var cal=D.clock(s.turn)
	if cal.q==2:return "stubble"
	if s.turn<28 or cal.q==3:return "sprout"
	return "ripe"

func food_train(after:int=-1)->int:
	var when=s.turn if after<0 else after
	if when<10:return 10
	if when<24 and s.docket.second_train:return 24
	return -1

func donate_warning()->String:
	var duration=maxi(0,28*720-time_now())
	var demand=ceili(s.resident_total*meal_percent()/100.)+s.in_transit
	var balance=s.stock.food+(25200 if s.turn<10 else 0)-ceili(demand*duration/720.)
	if balance<0:return "按现有配给，到开收还得另筹 "+Words.amount("food",-balance)+"。"
	return "按现有配给，开收时预计还能剩 "+Words.amount("food",balance)+"。"

func stocked_until_train(q:Dictionary)->bool:
	var train=food_train()
	if train<0:return false
	var left=(train-s.turn)*720-(s.live.minute if has_clock() else 0)
	var use=maxi(0,q.food_use-q.food_prod)
	return int(s.stock.food)*720>=use*left and q.food_gap==0

func water_sources(at:int,circuits:Array,pumps:int,hand:int,freeze:int,melt:int)->Dictionary:
	var sources={}
	var automatic=1980 if pumps else 0
	var extra=legacy_gain("water") if has_clock() and (pumps or hand) else 0
	if extra>0:sources["泵房检修增供"]=extra
	elif extra<0:freeze-=extra
	var taken=mini(automatic,freeze)
	automatic-=taken
	freeze-=taken
	if automatic:sources["河东电泵"]=automatic
	var manual=maxi(0,hand*600-freeze)
	freeze=maxi(0,freeze-hand*600)
	if manual:sources["泵房手压取水"]=manual
	if tech("F3"):
		sources["传感器回收净水"]=maxi(0,360-freeze)
		freeze=maxi(0,freeze-360)
	if has_clock():
		for key in s.budget:
			var name="site_"+str(key)
			if s.budget[key]!="water" or workers_here(name)==0:continue
			var amount=480+(180 if land(int(key))=="river" else 0)
			sources[place_title(name)]=maxi(0,amount-freeze)
			freeze=maxi(0,freeze-amount)
	else:sources["高位水池"]=maxi(0,operating("water")*480+site_yield("water",180)-freeze)
	if melt>0:sources["锅炉房融雪"]=melt*400
	return sources

func worked_sources(tag:String,unit:int,factor:float)->Dictionary:
	if not has_clock():return {}
	var weights={}
	var base=BASES[tag]
	var n=workers_here(base)
	if n>0:weights[place_title(base)]=n*unit
	for key in s.budget:
		var post="site_"+str(key)
		if work_type(post)!=tag or workers_here(post)==0:continue
		weights[place_title(post)]=roundi(unit*factor)
	return weights

func water_plan(available:int,farms_need:int,shops_need:int,plants_need:int)->Dictionary:
	var asked=farms_need+shops_need+plants_need
	var total=clampi(available,0,asked)
	var mode=s.services.get("water_order",0)
	var irrigation=farms_need
	if total<asked:
		match mode:
			1:irrigation=mini(total,farms_need)
			2:irrigation=maxi(0,total-shops_need-plants_need)
			_:irrigation=roundi(farms_need*float(total)/maxi(1,asked))
	var other=total-irrigation
	var coolant=roundi(shops_need*float(other)/maxi(1,shops_need+plants_need))
	var f=1. if farms_need==0 else float(irrigation)/farms_need
	var m=1. if shops_need==0 else float(coolant)/shops_need
	return {"asked":asked,"given":total,"farm":irrigation,"farm_need":farms_need,"shop":coolant,"shop_need":shops_need,"foundry":other-coolant,"foundry_need":plants_need,"irrigation":f,"cooling":m}

func source_sheet(agri:Dictionary,water:Dictionary,when:Dictionary,hot:Dictionary,circuits:Array,meals:int,charge:Dictionary,delivery:Dictionary)->Dictionary:
	var need={}
	var drink={}
	var eaten={}
	var sum=0
	var people=maxi(1,s.resident_total)
	for j in 3:
		var residents=s.wards[j]
		drink[D.DISTRICT_NAMES[j]+"居民用水"]=residents
		eaten[D.DISTRICT_NAMES[j]+"居民领粮"]=int((sum+residents)*meals/people)-int(sum*meals/people)
		sum+=residents
	if s.in_transit>0:eaten["列车上和接待站的口粮"]=s.in_transit
	if delivery.farm>0:need["温室浇灌"]=delivery.farm
	if delivery.shop>0:need["机修分厂冷却"]=delivery.shop
	if delivery.foundry>0:need["转产工厂用水"]=delivery.foundry
	var power=[]
	for key in circuits:power.append(D.CIRCUITS[key][0])
	var gen={}
	if not power.is_empty():gen["发电供"+"、".join(power)]=1
	var mining=worked_sources("mine",100,1.+3./(2.+int(tech("B3"))))
	var steel=worked_sources("shop",100,1.87)
	var parts=worked_sources("shop",100,1.56)
	return {"water":water,"food":agri.sources,"drinking":drink,"rations":eaten,"industrial":need,
		"charge":charge,"gen":gen,"coal":mining,"steel":steel,"parts":parts}

func work_next(kind:String,q:Dictionary)->int:
	var rate=int(q.metal_rate if kind=="steel" else q.parts_rate)
	if rate<=0:return -1
	var target=720*100800
	var filled=s.live.quote.get("remainder",{}).get(kind,s.live.carry.get(kind,0)) if has_clock() else 0
	return ceili(float(target-filled)/rate)
