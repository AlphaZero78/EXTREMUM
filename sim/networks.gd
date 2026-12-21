extends "res://sim/production.gd"
const Airflow=preload("res://sim/air.gd")
const Link=preload("res://data/connections.gd")

func circuit_limit() -> int:
	if not fixed("generator"): return 0
	return mini(5,2+int(fixed("rewire"))+int(tech("A4"))+operating("plant"))

func circuit_command(id:String) -> String:
	if not D.CIRCUITS.has(id): return "没有这条支线"
	if circuit_limit()==0: return "先派人检修发电机"
	if id in s.set_power: s.set_power.erase(id)
	elif s.set_power.size()>=circuit_limit(): return "线路已满载，先断开一条支线。"
	else: s.set_power.append(id)
	return ""

func capacity() -> Dictionary:
	return {"coal":1600+800*built("pit"),"water":14400+7200*built("water"),"food":42000+180000*built("grain")+40000*int(tech("D1")),"heat":built("exchanger")*(7200+8800*int(fixed("train"))+bonus("store_heat")),"steel":390+140*built("mill"),"parts":135+48*built("mill")}

var preview_at=-1
func temp_forecast(shift:int) -> Dictionary:
	var w=D.weather(shift,s.seed)
	if s.difficulty==0: w.temp+=2
	if s.difficulty==2: w.temp-=2
	if previewing and shift>preview_at and not tech("F1"):
		w.temp=roundi(w.temp/5.)*5
		w.storm=roundf(w.storm*4.)/4.
		w.wind=D.weather(preview_at,s.seed).wind
	return w

func staff_water() -> bool:
	if tech("C4") or s.handover.water: return true
	var available=0
	for worker in s.pump_workers:
		if employed(worker): available+=1
	return available>=2 or s.turn%2==0

func heat_report(w:Dictionary,circuits:Array,coal:int,stored:int) -> Dictionary:
	var temp=w.temp
	var demand=[]
	var delivered=[]
	var sent=[]
	var loss=[]
	var unmet=[]
	var raw_need=0
	var use=0
	var total_unmet=0
	var reserve_req=0
	var maxes=[10+int(fixed("bypass"))*6,16,13]
	var retrofit=(5*int(tech("A3"))+2*int(tech("C2"))+5*int(fixed("jacket")))
	var insulation=(0.88 if tech("C1") else 1.0)*(0.82 if tech("C5") else 1.0)*(0.80 if (tech("C6") and "V" in circuits) else 1.0)*(0.94 if tech("F4") else 1.0)
	var need_base=maxf(0.,(12-temp)*0.35)*insulation
	var pressure=1.0+0.12*w.storm
	var factory=0
	if operating("farm")>0 and temp<0: factory=mini(5,operating("farm")*2)
	for z in 3:
		var population=s.wards[z]
		if s.school_use:
			if z==0: population=maxi(0,population-180)
			elif z==1: population+=180
		var exposure=Airflow.exposure(w.wind,z,bonus("wall"+str(z)))
		var setpoint=s.services.get("setpoints",[0,0,0])[z]
		var district_load=s.services.get("demand",[0,0,0])[z]
		var support=(district_load/14.0)*(1.0 if temp<0 else 0.32)
		var total=ceili(maxf(0.0,(need_base+setpoint*0.35)*pressure*exposure*population/720.0+support))
		if z==0 and s.school_use: total=mini(total,8)
		demand.append(total)
		var cap=maxes[z]+retrofit
		maxes[z]=cap
		var leak=mini(cap,maxi(0,(3 if z==1 else 2)-int(tech("A3"))-int(tech("C2"))-bonus("heat_jacket"))) if total>0 else 0
		loss.append(leak)
		var out=mini(total+leak,cap)
		sent.append(out)
		raw_need+=total
		use+=out
	var priority_plant=(law("L02")==1 or s.fuel_priority=="works")
	var efficiency=4+int(tech("B4"))
	var source=38+14*operating("plant")+bonus("reserve_boiler")-maxi(0,int((s.wear-1400)/186))
	if has_clock():
		var boilers=s.live.sites.get("boiler",0)
		source=14*operating("plant") if boilers==0 else maxi(0,source+6*(boilers-1))
	var geo=operating("geo")*32 if "V" in circuits else 0
	var cogeneration=mini(8,2+2*circuits.size()) if tech("A2") and not circuits.is_empty() else 0
	var flow=use+factory
	var discharge=0
	var mode=s.services.get("reserve","normal")
	var ready=(mode=="normal" or (mode=="seal" and sealed()) or (mode=="reserve" and (flow>source+geo+cogeneration or stored>=capacity().heat and temp<=-32 or coal<140 or (s.turn>=D.REOPEN-14 and sealed()))))
	if temp<=-7 and stored>0 and tech("A5") and ready:
		var exchanger=24*operating("exchanger")+12*int(fixed("train"))+bonus("release_rate")
		discharge=mini(maxi(0,flow-geo-cogeneration),mini(stored,maxi(0,exchanger)))
	var need_burn=ceili(maxi(0,flow-geo-discharge-cogeneration)/float(efficiency))
	var burn=mini(coal,mini(need_burn,ceili(source/float(efficiency))))
	var supply=mini(source,burn*efficiency)+geo+discharge+cogeneration
	var available=maxi(0,supply-(factory if priority_plant else 0))
	var to_farm=mini(factory,supply) if priority_plant else mini(factory,maxi(0,supply-use))
	var assigned=[0,0,0]
	if law("L02")==0 and use>0:
		for z in 3:
			var share=mini(sent[z],floori(float(sent[z])/use*available))
			assigned[z]=share
	for val in assigned: available-=val
	var priority=s.services.get("first",0)
	var order=[priority,(priority+1)%3,(priority+2)%3]
	for z in ([1,0,2] if priority_plant else order):
		var x=mini(sent[z]-assigned[z],available)
		assigned[z]+=x
		available-=x
	var gap=0
	for z in 3:
		var recv=maxi(0,assigned[z]-loss[z])
		var cold=maxi(0,demand[z]-recv)
		delivered.append(recv)
		unmet.append(cold)
		total_unmet+=cold
		if cold>0: gap+=s.wards[z]
		if assigned[z]<sent[z]: reserve_req+=sent[z]-assigned[z]
	return {"need":demand,"max":maxes,"sent":assigned,"received":delivered,"loss":loss,"short":unmet,"gross":raw_need,"gap":total_unmet,"source_gap":reserve_req,"people":gap,"burn":burn,"geo":geo,"discharge":discharge,"limit":source,"greenhouse":to_farm>=factory,"waste":maxi(0,supply-flow),"used":supply}

const SHOP_SCALE=100800
func workshop_fill(item:String)->float:
	if not has_clock():return .0
	var sheet=s.live.quote
	var value=sheet.get("remainder",{}).get(item,s.live.carry.get(item,0))
	return float(value)/(720.*SHOP_SCALE)

func output_quote(shift:int=-1) -> Dictionary:
	var at=s.turn if shift<0 else shift
	var when=D.clock(at)
	var w=temp_forecast(at)
	var p=s.resident_total
	var stock=s.stock
	var j=s.live.present if has_clock() else s.jobs
	var temp=w.temp
	var rate=capacity()
	var mining=extraction_shift(w,at)
	var coal=stock.coal+mining
	var circuits=s.set_power.slice(0,circuit_limit())
	if tech("F6") and law("L11")==1 and "P" not in circuits and fixed("generator") and stock.water<p*2:
		if circuits.size()>=circuit_limit() and not circuits.is_empty():circuits.pop_back()
		circuits.push_front("P")
	if coal==1 and circuits.size()>2 and law("L07")>=0:
		circuits=["P","M"] if law("L07")==1 else ["P","L"]
	var gen=ceili(circuits.size()/2.0)
	if coal<gen or not fixed("generator"):
		circuits=[]
		gen=0
	coal-=gen
	var keepers=workers_here("pump")
	var water=keepers*600+operating("water")*480+int(tech("F3"))*360+site_yield("water",180)
	var pump_running=("P" in circuits and (keepers>0 or tech("C4")) and staff_water())
	if pump_running:
		water+=1980
	if has_clock() and (pump_running or keepers>0):water+=legacy_gain("water")
	var freeze=1210 if flag("frozen") and not tech("C4") else 0
	water=maxi(0,water-freeze)
	var melt=0
	var irrigation=85*operating("farm")
	var machine=42*operating("mill")
	var contracts=62*built("foundry")
	var industry_water=irrigation+machine+contracts
	var scope=s.services.get("melt_scope",2) if has_clock() else 0
	var target=p+(irrigation if scope==1 else industry_water if scope==2 else 0)
	var melt_ok=s.docket.thaw=="always" or (s.docket.thaw=="automatic" and at>=28)
	if melt_ok and water<target and stock.water<p*2 and coal>0:
		melt=mini(maxi(0,coal-int(s.services.get("snow_reserve",0))),ceili((target-water)/400.0))
		water+=melt*400
		coal-=melt
	var hot=heat_report(w,circuits,coal,stock.heat)
	coal-=hot.burn
	var uncut=mini(mining,maxi(0,coal-int(rate.coal*s.services.get("mine_target",100)/100.)))
	mining-=uncut
	coal-=uncut
	var need_food=ceili(p*meal_percent()/100.)+s.in_transit
	var water_short=maxi(0,p-water-stock.water)
	var delivery=water_plan(stock.water+water-p,irrigation,machine,contracts)
	var for_works=delivery.given
	var effective=delivery.irrigation if has_clock() else (.0 if for_works<industry_water else 1.)
	var agri=farms(at,when,temp,hot,circuits,stock.water+water<p,effective)
	var food=agri.food
	var hunger=maxi(0,need_food-food-stock.food)
	var mat_gain=0
	var part_gain=0
	var metal_rate=0
	var parts_rate=0
	var active=1+int("M" in circuits and tech("B2"))
	if j.shop>0:
		var cooling=delivery.cooling if has_clock() else 1.
		var metal_interval=maxi(4,ceili(27.0/(j.shop+0.87*operating("mill")*cooling)))
		var part_interval=maxi(7,ceili(56.0/(j.shop+0.56*operating("mill")*cooling+0.5*int(tech("B1")))))
		metal_rate=ceili(float((active+int(tech("B1")))*SHOP_SCALE)/metal_interval)
		parts_rate=ceili(float((active+int("M" in circuits))*SHOP_SCALE)/part_interval)
		if has_clock():
			var split=s.services.get("parts_share",50)
			metal_rate=roundi(metal_rate*(100.-split)/50.)
			parts_rate=roundi(parts_rate*split/50.)
			mat_gain=floori(workshop_fill("steel")+float(metal_rate)/SHOP_SCALE)
			part_gain=floori(workshop_fill("parts")+float(parts_rate)/SHOP_SCALE)
		else:
			if (at+1)%metal_interval==0:mat_gain=active+int(tech("B1"))
			if (at+1)%part_interval==0:part_gain=active+int("M" in circuits)
	var charge=0
	var heat_credit={}
	if rate.heat>0 and when.q!=2 and tech("A5") and hot.discharge==0:
		var recovered=(4+int(when.q==0)*6)*operating("exchanger") if "M" in circuits and j.shop>0 else 0
		var modules=11*operating("exchanger") if fixed("train") and "L" in circuits and j.rail>0 else 0
		charge=hot.waste+recovered+modules
		heat_credit={"锅炉余热":hot.waste,"机修车间回收余热":recovered,"运夏线送来储热模块":modules}
	var take={"coal":coal,"food":stock.food+food-need_food,"water":stock.water+water-p-for_works,"steel":stock.steel+mat_gain,"parts":stock.parts+part_gain,"heat":stock.heat+charge-hot.discharge}
	var delta_stock={}
	var discard={}
	for key in take:
		discard[key]=maxi(0,take[key]-rate[key])
		take[key]=clampi(take[key],0,rate[key])
		delta_stock[key]=take[key]-stock[key]
	var unmined=mini(mining,discard.coal)
	mining-=unmined
	discard.coal-=unmined
	var water_inputs=water_sources(at,circuits,int(pump_running),keepers,freeze,melt)
	var sources=source_sheet(agri,water_inputs,when,hot,circuits,need_food-s.in_transit,heat_credit,delivery)
	return {"agri":agri,"distribution":delivery,"industry_need":industry_water,"uncut":uncut,"sources":sources,"weather":w,"calendar":when,"cap":rate,"hot":hot,"electric":circuits,"water_use":p,"water_prod":water,"for_works":for_works,"pump":pump_running,"water_gap":water_short,"food_prod":food,"food_use":need_food,"food_gap":hunger,"coal_prod":mining,"potential_coal":mining+unmined,"gen":gen,"melt":melt,"next":take,"prev":stock.duplicate(),"delta":delta_stock,"lost":discard,"steel":mat_gain,"parts":part_gain,"charge":charge,"metal_rate":metal_rate,"parts_rate":parts_rate}

func risk(q:Dictionary) -> String:
	if q.water_gap>0: return "净水快用完了"
	if q.food_gap>0: return "口粮快吃完了"
	if q.hot.gap>0:
		var i=q.hot.short.find(q.hot.short.max())
		return D.DISTRICT_NAMES[i]+"暖气不够用了"
	if has_clock() and q.get("agri",{}).get("limited",false) and q.food_prod<q.food_use:return "温室缺水，粮食正在减产"
	if q.delta.water<0 and q.next.water<absi(q.delta.water)*2: return "净水只够再用一天左右"
	if q.delta.food<0 and q.next.food<absi(q.delta.food)*2 and not stocked_until_train(q):
		if s.turn<28 and s.stock.food>=(28-s.turn)*absi(q.delta.food) and workers_here("farm")>=4:return ""
		return "存粮快见底了，先看下一批粮什么时候到"
	if q.delta.coal<0 and q.next.coal<absi(q.delta.coal)*2: return "存煤只够再用一天左右"
	return ""

func new_risk(q:Dictionary) -> bool:
	var label=risk(q)
	if label=="": return false
	return s.turn-s.startled.get(label,-500)>46

func warn_if_needed(q:Dictionary) -> bool:
	if not new_risk(q): return false
	var msg=risk(q)
	s.startled[msg]=s.turn
	s.last_warn=s.turn
	var spot="boiler"
	if "水" in msg: spot="pump"
	elif "粮" in msg: spot="farm"
	elif "煤" in msg: spot="coal"
	elif "西口" in msg: spot="pipe"
	news(msg+"。时间已暂停，请检查供给。",spot,true)
	pulse("alert")
	return true

func attend(q:Dictionary) -> void:
	var risk_people=0
	var local_people=s.resident_total
	s.thirst=s.thirst+1 if q.water_gap>0 else 0
	s.hunger=s.hunger+1 if q.food_gap>0 else 0
	var shared_gap=maxi(q.water_gap,q.food_gap)
	var affected=0
	var most=0
	var zone=-1
	for j in 3:
		if q.hot.short[j]>0:
			var gap=q.hot.short[j]
			s.warmth[j]=maxi(0,s.warmth[j]-mini(gap,2))
			if s.warmth[j]==0:
				s.cold[j]+=1
				if s.cold[j]==2 and s.turn-s.recent.get("relocation",-120)>50:
					s.recent.relocation=s.turn
					news(D.DISTRICT_NAMES[j]+"提交临时迁居申请。校舍可以先开放。",D.ZONES[j],true)
			if gap>most: most=gap;zone=j
		else:
			s.warmth[j]=mini(3+int(s.services.setpoints[j]/2.0),s.warmth[j]+1)
			s.cold[j]=0
		if s.cold[j]>0:
			affected+=s.wards[j]
			if s.cold[j]>=2: risk_people+=s.wards[j]
		if not has_clock() and s.turn>=D.REVIEW and (s.cold[j]>0 or shared_gap>0):
			s.auditbad[j]=s.wards[j]
		if not has_clock() and s.turn>=D.REOPEN-14 and s.turn<D.REOPEN and (s.cold[j]>0 or shared_gap>0):
			s.winterbad[j]=s.wards[j]
	if has_clock() and s.turn>=D.REOPEN-14:review_deliveries(q)
	s.clinic=(36*at_work("care")+56*operating("clinic")+bonus("clinic")) if at_work("care")>0 else 0
	var unwell=0
	if s.hunger>=2 or s.thirst>=2: unwell+=maxi(1,ceili(shared_gap*0.019))
	if risk_people>0: unwell+=maxi(1,int(risk_people*0.0036))
	if s.ration=="lean" and s.turn%12==0: unwell+=2
	if s.turn%11==0 and local_people>0: unwell+=1
	s.sick=mini(local_people,s.sick+unwell)
	var healing=floori(s.clinic/26.0)
	if s.ration=="rich": healing+=2
	if s.sick>0: s.sick=maxi(0,s.sick-healing)
	if s.sick>s.clinic:
		s.care_debt+=s.sick-s.clinic
		if s.care_debt>=196:
			var count=mini(23,int(s.care_debt/196))
			s.care_debt%=196
			s.sick=maxi(0,s.sick-losses(count,"失温" if risk_people>0 else "缺水" if s.thirst else "饥饿",zone))
	elif s.care_debt>0: s.care_debt=maxi(0,s.care_debt-2)
	if s.turn%6==0 and (maxi(s.thirst,s.hunger)>=2 or risk_people>0): change_trust(-1)
	if s.turn%42==0 and s.ration=="lean": change_trust(-1)
	if s.turn%120==0 and s.services.setpoints.min()<0 and q.weather.temp<0: change_trust(-1)
	if s.turn%36==0 and s.ration=="rich" and shared_gap==0: change_trust(1)
	if s.turn%84==0 and shared_gap==0 and affected==0 and s.trust<65: change_trust(1)
	if q.calendar.q==2:
		var ok=mandate_population()-s.lost-maxi(shared_gap,affected)-s.in_transit
		s.winter_low=mini(s.winter_low,clampi(floori(ok*100./maxi(1,mandate_population())),0,100))
	if s.resident_total<=0 and s.underground<=0 and s.in_transit==0 and s.outlying<=0:
		end("回风镇和接待站已无可确认的生还者。")

func relief_cost(kind:String)->Dictionary:
	match kind:
		"water":return {"coal":6}
		"food":return {"coal":140}
		"heat":return {"steel":15}
	return {}

func relief(kind:String)->String:
	if not has_clock() or not kind in ESSENTIAL:return "请选择一项紧急调度。"
	var need=relief_cost(kind)
	if kind=="food" and sealed():return "山口已封，粮车进不来。检查储粮和配给，优先给温室送热。"
	var why=missing(need)
	if why!="":return why
	var store={"water":"water","food":"food","heat":"coal"}[kind]
	var amount={"water":2400,"food":15000,"heat":107}[kind]
	if s.stock[store]+amount>capacity()[store]:return "仓库放不下这批物资，先把现有库存用掉一些。"
	spend(need)
	s.stock[store]+=amount
	news({"water":"应急锅炉融出了 2,400 份净水。","food":"镇里用煤换回了 15,000 份口粮。","heat":"旧料场用 15 份建材换回了 107 份煤。"}[kind],ESSENTIAL[kind][2],true)
	return ""

func operate(q:Dictionary) -> void:
	s.last=q
	s.stock=q.next.duplicate()
	var was_reserve=s.strata.joint
	var was_fuel=s.stock.coal
	seams_tick(q)
	if s.strata.joint<was_reserve:
		Book.post(s,"coal","灰岭联采列车到站",s.stock.coal-was_fuel)
		Book.post(s,"steel","交给灰岭的联采材料",-14)
		Book.post(s,"parts","交给灰岭的联采零件",-7)
	var had_light="L" in s.grid
	s.grid=q.electric
	if ("L" in s.grid)!=had_light:
		pulse("power" if not had_light else "blackout")
	if fixed("generator") and not s.grid.is_empty() and not flag("first_light"):
		note("first_light")
		remember("电表又转起来了","机组试运行合格，回风镇恢复了局部供电。","firstlight")
		pulse("power")
	if s.turn==9 or (s.turn==23 and s.docket.second_train):
		var room=maxi(0,q.cap.food-s.stock.food)
		var grant=mini(room,25200)
		s.stock.food+=grant
		Book.post(s,"food","南坡首批合同粮" if s.turn==9 else "南坡第二批合同粮",25200)
		Book.post(s,"food","粮仓已满，原车退回",grant-25200)
		var returned="粮仓装不下，退回了 %s 份。"%Words.digits(25200-grant) if grant<25200 else ""
		news("南坡送来的粮到了，入库 %s 份。"%Words.digits(grant)+returned,"store",true)
	if s.turn>=D.SEAL and s.turn<D.REOPEN and q.hot.gap>0: boost("cold_shifts",1)
	if s.turn>=D.REVIEW:
		var uncovered=(at_work("water")<=0 and not tech("C4")) or at_work("food")<=0 or at_work("rail")<=0
		var disruption=q.water_gap>0 or q.food_gap>0 or uncovered
		if has_clock():
			# Earlier interruptions are kept on the affected names. The
			# handover itself asks which posts remain vacant today.
			s.audit_break=uncovered
		elif disruption:s.audit_break=true
		if disruption and not s.docket.has("first_interruption"):s.docket.first_interruption=s.turn
	if s.turn%2==0 or not tech("B5"): s.wear=mini(4200,s.wear+1)
	record_deliveries(q)
	attend(q)
	survival_tick(q)
# Seam accounting. Only coal that reaches a boiler or a bunker leaves the ground.
func initialize_seams() -> void:
	if s.has("strata"):return
	s["strata"]={"stock":20500+12300*built("pit")+(5800 if s.difficulty==0 else 0),"extracted":0,"explored":0,"survey":-1,"critical":false,"low":false,"empty":false,"joint":0,"cost":0,"yield":0,"shifts":0,"consumed":0,"reserve_log":[],"from_south":0}
	s["housing"]={"poor":0,"last":0,"state":[0,0,0],"receipts":[]}
	s["demand_links"]={}
	s["auto_trade"]=false
	s["autodeposit"]=true

func extraction_shift(w:Dictionary,at:int) -> int:
	var crews=at_work("mine")
	var full=crews*(2+int(tech("B3")))+3*mini(operating("pit"),crews)+bonus("mine")
	if w.storm>=0.78 and not tech("B5"): full=maxi(0,full-2)
	if s.difficulty==0:full+=2
	if at>=D.SEAL+60 and at<D.REOPEN:
		full=maxi(0,floori(full*(0.52 if at<D.REOPEN-14 else 0.10))+bonus("winter_coal"))
	if crews==0: full=0
	if s.strata.stock<2400 and s.strata.explored<3 and not tech("B5"): full=ceili(full*0.78)
	return mini(full,s.strata.stock)

func seams_tick(report:Dictionary) -> void:
	var layer=s.strata
	layer.stock-=report.coal_prod
	layer.extracted+=report.coal_prod
	layer.consumed+=report.gen+report.melt+report.hot.burn
	layer.shifts+=1
	if s.turn%30==29:
		layer.yield=layer.consumed
		layer.shifts=0
		layer.consumed=0
	if layer.survey>0 and s.turn+1>=layer.survey:
		var n=layer.cost
		layer.stock+=n
		layer.explored+=1
		layer.survey=-1
		layer.low=false
		layer.critical=false
		layer.empty=false
		layer.reserve_log.append([s.turn+1,"勘探"+str(layer.explored)+"号井层",n])
		news("勘探报告到了。新矿层还有 "+Words.amount("coal",n)+" 可以开采。","coal",true)
		remember("新矿层",str(n)+" 份煤记入可采储量。","works")
		pulse("done")
		if layer.explored==1:issue("undercity")
	if layer.stock<4700 and not layer.low:
		layer.low=true
		news("矿层里还剩不到 4,700 份煤。去煤场勘探下一层，或向灰岭订煤。","coal",true)
		issue("seam")
	if layer.stock<1450 and not layer.critical:
		layer.critical=true
		news("矿层快采完了。地上煤仓和井下存量要分开计算。","coal",true)
	if layer.stock==0 and not layer.empty:
		layer.empty=true
		news("井下已无煤可采，煤仓还剩 %d 份，可以改用地热和贸易。"%s.stock.coal,"coal",true)
	if s.turn>0 and s.turn%180==0 and layer.joint>0 and not sealed():
		if ("grey" in s.opponents) or s.stock.parts<7 or s.stock.steel<14 or s.rail<=0:
			news("与灰岭的合同还在等。这次路况不允许通行，下一批再安排。","coal",true)
		else:
			var load=mini(capacity().coal-s.stock.coal,780)
			if load>0:
				spend({"rail":1,"parts":7,"steel":14})
				s.stock.coal+=load
				layer.from_south+=load
				layer.joint-=1
				news("联采列车到站，灰岭交付了 %d 份煤。"%load,"north")
				pulse("train","cargo")

func mine_quote() -> Dictionary:
	var seam=s.strata
	var stage=seam.explored
	var cost={"steel":22+stage*14,"parts":7+stage*6,"coal":23+stage*20}
	var gap=missing(cost)
	if stage>=4:gap="四处已知矿层都已勘明。"
	elif seam.survey>0:gap="矿工正在取样。"
	elif s.jobs.mine<1:gap="需要一组采煤工班。"
	elif not tech("B1"):gap="需要先完成 B1 量具与手工修配。"
	elif stage>=1 and not tech("B3"):gap="下一层需要先完成 B3 耐寒合金。"
	elif stage==3 and not tech("B5"):gap="最深一层需要先完成 B5 低温作业机群。"
	return {"needs":cost,"delay":20+stage*14,"new":18700+stage*1640+int("springs" in s.visited)*2600+bonus("strata_knowledge"),"why":gap}

func mine_order(key:String) -> String:
	match key:
		"survey":
			var offer=mine_quote()
			if offer.why!="": return offer.why
			spend(offer.needs)
			s.strata.survey=offer.delay+s.turn
			s.strata.cost=offer.new
			remember("煤层勘探","预计 "+D.date(s.strata.survey)+" 做出储量报告。","field")
		"contract":
			if s.strata.joint>0:
				s.strata.joint=0
				return ""
			if s.relations.grey<50 or not tech("E2"):return "需要灰岭信任 50，并完成标准货运接头 E2。"
			if "grey" in s.opponents or sealed():return "目前无法签约。"
			s.strata.joint=4
		_:return "矿场里不能这样操作。"
	pulse("order")
	return ""

func remaining_days() -> int:
	var rate=s.strata.yield/30.0
	if rate<=0.0:rate=s.strata.consumed/maxi(1,s.strata.shifts)
	return int((s.strata.stock+s.stock.coal)/maxf(0.2,rate)/2)
func rebuild_links() -> void:
	var sums=[0,0,0]
	if not s.has("demand_links"): s.demand_links={}
	for key in s.budget:
		var zone=s.demand_links.get(key,Link.district(int(key)))
		if zone<0:zone=Link.district(int(key))
		s.demand_links[key]=zone
		var item=Link.estimate(int(key),s.budget[key],zone)
		sums[zone]+=item.load
	s.services.demand=sums
