extends "res://camp/overland.gd"
## Thermal districts are connected components of player-laid pipe. Electricity
## falls back to the repaired workshop's small dynamo when the main grid is dark.
var temperature=0.
var sources=[]
var safe_doors={}
var burn=0
var pulse=0
var last_hot=0
var network_id=-1
var districts={}
var instant_power=0
var special_heat=false
var operating_geo=false
var operating_rail=false
var power_demand=0
var thermal_room=0
var thermal_load=0
var thermal_served=0
var thermal_gap=0
var unconnected=0
const CLIENTS=["station","house","dorm","ward","glass"]
var coverage=0

func redraw_network():
	if nav_stamp==network_id:return
	network_id=nav_stamp
	districts.clear()
	for k in s.pipes:
		if districts.has(k):continue
		districts[k]=k
		var search=[k]
		var idx=0
		while idx<search.size():
			var spot=search[idx];idx+=1
			for direction in DIRS:
				var n=spot+direction
				if n in s.pipes and not districts.has(n):districts[n]=k;search.append(n)

func electrify():
	running_power=[]
	instant_power=0
	power_demand=0
	if not researched("A1"):return
	var backup=working_kind("mill")>0 and s.store.coal>0
	if backup:instant_power+=1
	for b in s.buildings.values():
		if b.kind!="plant" or not b.enabled or s.store.coal<=0:continue
		# Only a running generator can coast through a shift change.
		if arrived(b.id)>=2 or (people_for(b.id)>=2 and s.time-b.get("power_at",-200)<95):instant_power+=3
	if instant_power>0 and researched("A4"):instant_power+=2
	var choices=["pump","geo","glass","mill","lab"]
	if statute("L07")==2:choices=["geo","mill","glass","pump","lab"]
	if c.lines_on.size():choices=c.lines_on.duplicate()
	if researched("F6") and statute("L11")==2 and s.store.water<s.population:
		choices.erase("pump")
		choices.push_front("pump")
	for key in choices:
		if key=="glass" and not researched("D4"):continue
		if key=="mill" and not researched("B2"):continue
		if key=="lab" and not researched("F5"):continue
		if count_kind(key)>0 and key not in running_power:
			power_demand+=1
			if running_power.size()<instant_power:running_power.append(key)

# Keep the meaning of a voucher fixed. Deep cold increases the heat
# required to honour it. The forecast and the live network share a curve.
func supply_at(kind:String,workers:int,degrees:float)->int:
	if workers<=0:return 0
	var below=maxf(0.,-20.-degrees)
	var factor=1.+below*(.018+.00065*below)
	if kind=="geo":
		return floori(96.*workers/(1.+below*.012)) if "geo" in running_power else 0
	if kind=="exchanger":
		return floori(110.*workers/(1.+below*.012)) if c.heat_store>0 and degrees<=-7 else 0
	var base=63 if kind=="plant" else 36
	if researched("C1"):base+=6
	if researched("C2"):base+=4
	if researched("A3"):base+=7
	if researched("C5"):base+=9
	if researched("F4"):base+=3
	if researched("C6") and instant_power>0:base+=12
	return floori(float(base*workers)/factor)

func heater_capacity(b:Dictionary)->int:
	return supply_at(b.kind,arrived(b.id),temperature) if b.enabled else 0

func coal_at(kind:String,degrees:float)->int:
	if kind in ["exchanger","geo"]:return 0
	var cost=2 if kind=="plant" else 1
	if kind=="station" and degrees<.0:cost+=1
	if degrees< -12.:cost+=1
	if degrees< -27.:cost+=1
	if degrees< -39.:cost+=1
	if researched("A2") and (instant_power>0 or kind=="plant"):cost-=1
	if researched("B4") and cost>=2:cost-=1
	if researched("C5") and cost>=2:cost-=1
	if degrees< -44.:cost+=1
	return maxi(1,cost)

func hourly_coal(b:Dictionary)->int:
	return coal_at(b.kind,temperature)

func cold_forecast()->Dictionary:
	var low=temperature
	var at=s.time
	for reading in s.weather:
		if reading[0]>=s.time and reading[1]<low:
			low=reading[1]
			at=reading[0]
	var available={}
	var use=0
	var total=0
	for b in s.buildings.values():
		if not b.enabled or b.kind not in R.BOILERS:continue
		var crew=maxi(arrived(b.id),people_for(b.id))
		var cap=supply_at(b.kind,crew,low)
		var fuel=coal_at(b.kind,low)
		if cap==0 or fuel>0 and not s.store.coal:continue
		var net=districts.get(b.door,b.door)
		available[net]=available.get(net,0)+cap
		use+=fuel
		total+=cap
	var served=0
	for b in heat_clients():
		var net=districts.get(b.door,b.door)
		var demand=mini(b.vouchers,b.heat_need) if b.vouchers>=0 else b.heat_need
		var sent=mini(demand,available.get(net,0))
		served+=sent
		available[net]=available.get(net,0)-sent
	return {"low":low,"at":at,"burn":use,"capacity":total,"short":maxi(0,thermal_load-served)}

func heat_estimate()->String:
	var preview=cold_forecast()
	var result="照现在的排班，%d °C 时每小时用 %d 筐煤，能发 %d 张暖券。"%[roundi(preview.low),preview.burn,preview.capacity]
	if preview.short:result+="按现有管路和配额，还缺 %d 张。"%preview.short
	return result

func heat_title(id:String)->String:
	if id=="station":return "北站候车室"
	var b=s.buildings[id]
	var serial=0
	for other in s.buildings.values():
		if other.kind==b.kind:serial+=1
		if other.id==id:break
	return "%s %02d"%[R.SPECS[b.kind][0],serial]

func heat_reason(b:Dictionary)->String:
	if b.heat_need==0:return "无人入住" if b.kind in R.CAPACITY else "停用"
	if b.heat_sent>=b.heat_need:return "供暖充足"
	if b.door not in heat_links:return "还没接管"
	if b.door not in safe_doors:return "热源停了"
	if b.vouchers>=0 and b.vouchers<b.heat_need and b.heat_sent>=b.vouchers:return "已到配额"
	return "本区缺热"

func heat_clients()->Array:
	return s.buildings.values().filter(func(b):return b.kind in CLIENTS)

func issue_warmth(id:String,delta:int)->String:
	if not id in s.buildings or s.buildings[id].kind not in CLIENTS:return "先选一处住宅、救护所或温室。"
	var b=s.buildings[id]
	var ceiling=R.CAPACITY.get(b.kind,6)
	if delta==0:b.vouchers=-1
	else:
		var start=b.vouchers if b.vouchers>=0 else (b.heat_sent if delta>0 else b.heat_need)
		b.vouchers=clampi(start+delta,0,ceiling)
	stamp("warmth",id,{"limit":b.vouchers})
	heat_supply()
	return ""

func reset_warmth():
	for b in heat_clients():b.vouchers=-1
	stamp("warmth","town",{"limit":-1})
	heat_supply()

func heat_supply():
	burn=0
	warm_count=0
	safe_doors={}
	sources=[]
	operating_geo=false
	operating_rail=false
	special_heat=false
	thermal_load=0
	thermal_served=0
	unconnected=0
	coverage=0
	thermal_room=0
	redraw_network()
	electrify()
	var remaining={}
	var rich={}
	var feeds={}
	var manual=[]
	var automatic={}
	for b in s.buildings.values():
		b.warm=false
		if b.kind in CLIENTS:
			b.heat_sent=0
			b.heat_need=b.get("seats",0) if b.kind in R.CAPACITY else 6*int(b.enabled)
			thermal_load+=b.heat_need
			if b.door not in heat_links:unconnected+=b.heat_need
			if b.vouchers>=0:manual.append(b)
			else:
				if b.kind not in automatic:automatic[b.kind]=[]
				automatic[b.kind].append(b)
		if b.kind not in R.BOILERS:continue
		var potential=heater_capacity(b)
		var cost=hourly_coal(b)
		# During the watch change, retain only heat the last crew actually made.
		if potential==0 and cost and b.enabled and s.time-b.get("on_fire",-400)<95:
			potential=b.get("warm_reserve",0)
		b.active=potential>0 and (cost==0 or s.store.coal>0)
		b.available=potential if b.active else 0
		b.rate=cost if b.active else 0
		if not b.active:continue
		burn+=b.rate
		sources.append(b.id)
		b.warm=true
		thermal_room+=potential
		safe_doors[b.door]=b.id
		var net=districts.get(b.door,b.door)
		feeds[net]=b.id
		remaining[net]=remaining.get(net,0)+potential
		if b.kind=="geo":rich[net]="geo"
		if b.kind=="exchanger" and c.train:rich[net]="train"
	for key in districts:
		if districts[key] in feeds:safe_doors[key]=feeds[districts[key]]
	var order=CLIENTS if statute("L02")!=2 else ["glass","ward","station","house","dorm"]
	for kind in order:manual.append_array(automatic.get(kind,[]))
	for b in manual:
		var net=districts.get(b.door,b.door)
		var goal=mini(b.heat_need,b.vouchers) if b.vouchers>=0 else b.heat_need
		var sent=mini(goal,remaining.get(net,0))
		b.heat_sent=sent
		remaining[net]=remaining.get(net,0)-sent
		thermal_served+=sent
		b.warm=b.heat_need>0 and sent==b.heat_need
		if b.kind in R.CAPACITY:
			warm_count+=sent
			if net in rich and sent>0:
				coverage+=sent
				if rich[net]=="geo":operating_geo=true
				else:operating_rail=true
	thermal_gap=thermal_load-thermal_served
	special_heat=operating_geo or operating_rail
	if warm_count>36 and s.time>R.OPEN:say("firstheat")
	last_hot=warm_count

func storage_limit()->int:
	return count_kind("exchanger")*(12960 if milestone("tanks") else 8640)

func fuel_tick(dt:=1):
	for id in sources:
		var b=s.buildings[id]
		if b.kind=="exchanger":
			var drawn=dt*arrived(id)+b.get("draw_minutes",0)
			c.heat_store=maxi(0,c.heat_store-int(drawn/60))
			b.draw_minutes=drawn%60 if c.heat_store>0 else 0
			continue
		if arrived(id)>0 and b.kind in ["station","heater","plant"]:
			b.on_fire=s.time+dt
			if b.kind=="plant" and arrived(id)>=2:b.power_at=s.time+dt
			b.warm_reserve=heater_capacity(b)
		var total=b.heat+float(b.rate*dt)
		var many=int(total/60.)
		b.heat=fposmod(total,60.)
		if many:
			var used=mini(s.store.coal,many)
			if used:add("coal",-used,"北站炉房" if b.kind=="station" else R.SPECS[b.kind][0])
			if many>used:
				b.heat=0.
				c.interrupted=true
	if researched("A5") and count_kind("exchanger") and not seal() and R.season(s.time).q in [0,1]:
		var rate=working_kind("exchanger")*(2 if c.train else 1)
		if rate>0 and (temperature>0. or c.train and working_kind("yard")):
			c.stored+=rate*dt
			c.heat_store=mini(storage_limit(),c.heat_store+int(c.stored/60))
			c.stored%=60
	if s.store.coal==0 and not s.spoken.has("stalled"):
		say("stalled")
		headline("煤仓见底了。先给煤场派人。","coal",true)

func greenhouse_yield()->int:
	var rate=8 if s.flags.get("south_seed",false) else 6
	if researched("D2"):rate+=2
	if researched("D3"):rate+=2
	if researched("D4") and "glass" in running_power:rate+=3
	if researched("D5"):rate+=2
	if researched("D6") and "glass" in running_power:rate+=5
	if temperature< -24. and not researched("D3"):rate-=1
	if temperature< -40. and not researched("D4"):rate-=1
	return rate

func pump_rate()->int:
	return (6 if milestone("spring") else 5)+2*int("pump" in running_power)+2*int(researched("F3"))+int(c.flags.get("pump_lesson",false))

func pit_rate(grade:int)->int:
	var base=coal_band(grade)
	if base==0:return 0
	return maxi(1,base+int(researched("B3"))+int(researched("B5"))-int(temperature< -22. and not researched("B5")))

func output_one(b:Dictionary,item:String,quantity:int,label:String):
	b.made+=quantity
	add(item,quantity,label)

# Reserve only as many hothouses as the next three hours can use. When
# stores run low, extra buildings can take over without a manual restart.
func plan_greenhouses():
	glass_order.clear()
	glass_duty.clear()
	for b in s.buildings.values():
		if b.kind=="glass" and b.enabled:glass_order.append(b.id)
	if glass_order.is_empty():return
	var start=posmod(int((s.time-R.OPEN)/R.DAILY),glass_order.size())
	var order={}
	for i in glass_order.size():order[glass_order[i]]=posmod(i-start,glass_order.size())
	glass_order.sort_custom(func(left,right):
		var a=s.buildings[left]
		var b=s.buildings[right]
		if a.warm!=b.warm:return a.warm
		if a.priority!=b.priority:return a.priority>b.priority
		if (a.progress>0)!=(b.progress>0):return a.progress>0
		return order[left]<order[right])
	var gap=stock_goal("food")-s.store.food
	if gap<=0:
		# Keep a real inspector on the final watch, even at the stock target.
		if c.shift>=D.REVIEW and s.buildings[glass_order[0]].warm:glass_duty[glass_order[0]]=1
		return
	var planned=gap+ceili(s.population/8.)
	for id in glass_order:
		var b=s.buildings[id]
		if not b.warm and glass_order.size()>1:continue
		if planned<=0 and b.progress==0:continue
		glass_duty[id]=4
		planned-=6*greenhouse_yield()

func tend_greenhouses(dt:int):
	for id in glass_order:
		if not id in s.buildings:continue
		var b=s.buildings[id]
		var labor=arrived(id)*dt
		b.active=false
		if not b.enabled or not b.warm or not glass_duty.has(id):continue
		while labor>0 and s.store.food<stock_goal("food"):
			if b.progress==0:
				var water=1 if researched("D3") else 2
				if s.store.water<water:break
				pay({"water":water},"温室浇灌")
			b.active=true
			var spent=mini(120-b.progress,labor)
			b.progress+=spent
			labor-=spent
			if b.progress>=120:
				b.progress=0
				output_one(b,"food",greenhouse_yield(),"余热温室")

func foundry_lot()->Dictionary:
	return foundry_order(c.industry)

static func foundry_order(ready:int)->Dictionary:
	# Only commission the missing units. Round material packages up once.
	var amount=clampi(240-ready,0,6)
	return {"amount":amount,"minutes":360*amount,"fee":{"coal":ceili(amount/2.),"iron":ceili(2.*amount/3.),"parts":int(amount>0)}}

func refresh_production(dt:=1):
	for b in s.buildings.values():
		if b.kind in R.BOILERS:continue
		var many=arrived(b.id)
		if b.kind=="pump" and b.enabled and researched("C4") and "pump" in running_power:many=maxi(3,many)
		b.active=many>0 and b.enabled
		if not b.active:continue
		var labor=many*dt
		match b.kind:
			"mill":
				# Engineer time adds 50% at the lathe, including single minute steps.
				var bonus=skilled.get(b.id,0)*dt+b.get("half",0)
				b.half=bonus%2
				labor+=int(bonus/2)
				labor*=1+int(researched("B1"))+int("mill" in running_power)
				while labor>0:
					if b.progress==0:
						if s.store.iron<2 or s.store.coal<1 or s.store.parts>=stock_goal("parts"):b.active=false;break
						pay({"iron":2,"coal":1},"机修厂领料")
					if not room_for("parts"):b.active=false;break
					var spent=mini(300-b.progress,labor)
					b.progress+=spent
					labor-=spent
					if b.progress>=300:
						b.progress=0
						s.made+=1
						output_one(b,"parts",1,"机修厂交货")
						if s.made==1:
							say("parts")
							headline("第一箱零件已经送到北站。",b.id,true)
							changes.append(["first_box"])
			"pump","pit":
				var pump=b.kind=="pump"
				var item="water" if pump else "coal"
				if not room_for(item) or (s.store[item]>=stock_goal(item) and (pump or b.priority!=3)):b.active=false;continue
				var qty=mini(room_for(item),labour_units(b,(pump_rate() if pump else pit_rate(b.seam))*labor,60))
				if qty:output_one(b,item,qty,"河岸汲水站" if pump else "采煤场")
			"reuse":
				if s.store.timber>=stock_goal("timber") and s.store.iron>=stock_goal("iron"):b.active=false;continue
				var qty=labour_units(b,labor,720)
				if qty:
					var wood=mini(room_for("timber"),qty*(5+int(researched("B1"))*2))
					var metal=mini(room_for("iron"),qty*(4+int(researched("B2"))*2))
					b.made+=metal
					add("timber",wood,"工场拆料")
					add("iron",metal,"工场拆料")
			"glass":b.active=false
			"ward":
				b.active=b.warm and s.sick>0
				if b.active:
					var care=labor*(2 if milestone("medic") else 1)
					if c.flags.get("care_until",0)>c.shift:
						var extra=care+b.get("care_half",0)
						care+=int(extra/2)
						b.care_half=extra%2
					s.recovery+=care
			"foundry":
				if not c.budgets.get("mobilise",false) or c.industry>=240:b.active=false;continue
				b.progress+=labor
				while c.industry<240:
					var lot=foundry_lot()
					if b.progress<lot.minutes:break
					if missing(lot.fee)!="":b.progress=lot.minutes;b.active=false;break
					pay(lot.fee,"军工厂领料")
					b.progress-=lot.minutes
					b.made+=lot.amount
					c.industry+=lot.amount
					if c.industry==240:
						b.progress=0
						b.active=false
						assign_needed=true
	tend_greenhouses(dt)

func labour_units(b:Dictionary,work:int,period:int)->int:
	var amount=b.progress+work
	b.progress=amount%period
	return int(amount/period)
