extends "res://sim/registry.gd"
## The three-day lesson uses the same heater and household registry. Inventory
## outside West Street is reserved. Commands remain editable up to the bell.
const ORDERS={"none":"暂不派工","generator":"检修发电机","bypass":"铺并联旁路","move":"迁入校舍"}
const CIRCUITS={"P":"净水泵","M":"机床","L":"北站灯"}

func start(seed_id:=2741,_difficulty:=1) -> void:
	foundation(seed_id,1)
	registry()
	s.mode="lesson"
	s.stock={"coal":22,"food":0,"water":4,"steel":0,"parts":0,"heat":0}
	s.known["A1"]=0
	s.events=["home"]
	s.set_power=[]
	s.notes={"order":"generator","last_gap":[0,0],"accepted":false,"outcome":[]}
	s.last={"hot":{}}

func event_card(_id:="") -> Array:
	return ["一把钥匙，两家人","home","冬季演练　户籍员杜平","“先安顿好这一家，再去看发电机。”\n入冬了。接下来三天，西口街 720 人的供暖和用水由你负责。老镇长留下的屋子还暖和。葛进一家睡在锅炉房，交班时得起来让床。林梅和女儿林岚挤在西口临时宿舍，夜里要把两床被子缝到一起。\n“代表里有五个人肯听您的。证上写谁？”",[
		["安排葛进一家住下","暖房留给当班司炉工。葛进离岗时再议。",{}],
		["把钥匙给林梅母女","从今天起给林梅和林岚算住龄。",{}],
		["先借给母女俩住一季","只签临时证，春天再议。",{}]]]

func condition(_event:String,_n:int)->String: return ""

func check_order(id:String) -> String:
	if id not in ORDERS: return "没有这项工单"
	if id=="generator" and fixed("generator"): return "机组已试车"
	if id=="bypass":
		if fixed("bypass"): return "已铺好旁路"
		if s.stock.parts<2: return "机床还要凑齐两个零件。"
	if id=="move" and s.school_use: return "住户已迁入校舍"
	return ""

func action(code:String,key:="",n:=0) -> String:
	if s.ended: return "这次教学结束了。"
	if code=="choose" and not s.events.is_empty():
		s.events.clear()
		if n<2: s.laws["L01"]=n
		allocate_house(n)
		s.choices.home=n
		return ""
	if not s.events.is_empty(): return "请先决定暖房分配"
	match code:
		"order":
			var why=check_order(key)
			if why!="": return why
			s.notes.order=key
		"circuit":
			if not fixed("generator"): return "先修好发电机，再来送电。"
			if key not in CIRCUITS: return "没有这条支线"
			if key in s.set_power: s.set_power.erase(key)
			elif s.set_power.size()>=2: return "两路已满，先断开一路"
			else: s.set_power.append(key)
		"clear":
			s.set_power.clear()
			s.notes.order="none"
		_: return "教学中只能派工和分配两路电力"
	hold=true
	pulse("order")
	return ""

func circuit_limit()->int: return 2 if fixed("generator") else 0

func output_quote(_shift:=-1) -> Dictionary:
	var power=s.set_power.duplicate() if fixed("generator") and s.stock.coal>0 else []
	var paid=int(not power.is_empty())
	var pump=int("P" in power)*3
	var parts=int("M" in power)
	var train=s.turn==1 and "L" in power and not s.notes.accepted
	var empty=s.stock.water+pump
	var op=s.notes.order
	var migrated=(s.school_use or op=="move")
	var cap=14 if op=="bypass" or fixed("bypass") else 10
	var need=8 if (s.turn<3 or migrated) else 12
	var hot=pipe_plan(need,2,cap,s.stock.coal-paid)
	hot["demand"]=need
	hot["max"]=cap
	hot["gap"]=hot.unmet
	var next=s.stock.duplicate()
	next.coal=s.stock.coal-paid-hot.burn+4*int(train)
	next.water=maxi(0,empty-2)
	next.parts=s.stock.parts+parts-(2 if op=="bypass" else 0)
	var changes={}
	for field in next: changes[field]=next[field]-s.stock[field]
	return {"hot":hot,"water_gap":maxi(0,2-empty),"food_gap":0,"electric":power,"gen":paid,"train":train,"prev":s.stock.duplicate(),"next":next,"delta":changes,"order":op,"water_prod":pump,"parts":parts,"calendar":{"year":1,"day":s.turn/2+1,"night":s.turn%2==1,"q":2},"weather":{"temp":-12 if s.turn<3 else -21,"wind":7 if s.turn>=3 else 0,"storm":0.66 if s.turn>=3 else 0.18}}

func step_shift(_warn:=false,_test:=false) -> bool:
	if s.ended or not s.events.is_empty(): return false
	var result=output_quote()
	var turn=s.turn+1
	if result.train:
		s.notes.accepted=true
		news("煤车靠站。4 份煤送进了仓库。","north",true)
		pulse("train","cargo")
	elif turn==2:
		news("煤车没有停站。","north",true)
		pulse("train","through")
	if result.order=="generator":
		s.repairs.generator=turn
		pulse("power")
		news("发电机修好了。现在可以给两处送电。","grid",true)
	if result.order=="bypass":
		s.repairs.bypass=turn
		news("新旁路开始送热。","pipe")
		pulse("done")
	if result.order=="move":
		s.school_use=true
		for i in range(21,66):
			s.at_school.append(i)
			record_certificate(i,"临时安置",90,"山谷学校")
		news("45 户共 180 人迁入校舍，复课延期。","school")
		pulse("law")
	s.last=result
	s.stock=result.next.duplicate()
	s.grid=result.electric.duplicate()
	s.turn+=1
	s.notes.order="none"
	s.history.append([turn,result.order,result.electric.duplicate(),s.stock.duplicate(),result.hot.received,result.hot.unmet,result.water_gap])
	for k in 2:
		var gap=result.hot.unmet if k==0 else result.water_gap
		s.notes.last_gap[k]=s.notes.last_gap[k]+1 if gap>0 else 0
		if gap>0:
			pulse("alert")
			news("西口街 720 人"+("缺热 " if k==0 else "缺水 ")+str(gap),"pipe" if k==0 else "pump",true)
		if s.notes.last_gap[k]>=2:
			end("西口街已经一整天"+("失温。煤还有 %d 份，支管每班最多送到 %d 份热。"%[s.stock.coal,result.hot.max-2] if k==0 else "缺水。接通水泵，趁还有时间先补足 2 份。"))
			return true
	if turn==6:
		if not fixed("generator") or result.hot.unmet>0 or result.water_gap>0:
			end("天亮了。还有人家缺水或挨冻，或者发电机还没修好。")
		else:
			s.wins=["西口街有暖气了"]
			end("校舍暂住着 45 户家庭，春季需要另找教室。" if s.school_use else "暖气通到了西口街。校舍仍然空着，孩子们能按原计划复课。",false)
	hold=true
	return true

func vision() -> Dictionary:
	return {"snow":0.95,"bearing":7 if s.turn>=3 else 0,"wind":0.98 if s.turn>=3 else 0.47,"night":0.23 if s.turn%2==0 and not s.ended else 0.95,"storm":0.17 if s.turn<3 else 0.62,"grid":fixed("generator"),"station":"L" in s.set_power,"pump":"P" in s.set_power,"mill":"M" in s.set_power,"heat":1.0 if s.stock.coal>0 else 0.18,"westheat":0.23 if s.notes.last_gap[0]>0 else 1.0,"bypass":fixed("bypass"),"migrate":s.school_use,"people":1.0,"coal":float(s.stock.coal)/22.,"plots":{}}

func fuel_floor(remaining:int,water:int,at_school:bool)->int:
	# The west branch loses two units. In the cold snap the boiler must
	# therefore send 14 units (four coal) or 10 (three after relocation).
	# The pump yields three water per run and shares the generator.
	var heat=ceili(((8. if at_school else 12.)+2.)/4.)*remaining
	return heat+ceili(maxi(0,remaining*2-water)/3.)

func coach()->Array:
	# Derive the next prompt from the order that is really on the desk.
	# Turning off another circuit, reopening a map or taking an alternate
	# route should never leave an instruction pointing at a disabled button.
	var q=output_quote()
	var p=s.set_power
	var work=s.notes.order
	var day="天亮" if s.turn%2 else "傍晚"
	var play="toggle"
	if not fixed("generator"):
		if work!="generator":return ["让机器先转起来","只有一组工人。先点「检修发电机」，等修好了再给水泵和机床送电。","do:order:generator"]
		return ["检修已排好","点下方「继续时间」。到"+day+"会自动停下，修好后再给两处送电。",play]
	if s.turn==1 and q.water_gap==0 and work!="move" and not s.school_use and "P" not in p:
		if "M" not in p:return ["先做一个零件","水池还够撑一夜。点「机床」做零件，明天还要做一个，才能加宽支管。","do:circuit:M"]
		if "L" not in p:return ["给司机留一盏灯","机床已经接好。再点「北站灯」，让煤车停靠。两路电合起来只烧一份煤。","do:circuit:L"]
		return ["灯亮了，等煤车","点「继续时间」。天亮会收到 4 份煤和 1 个零件。到时先关灯，再开水泵。",play]
	if s.turn==1 and "P" in p and "M" in p and not s.school_use and work!="move":
		return ["给煤车腾一路电","今晚的水够了。点「净水泵」断电，再接北站灯，明天多收 4 份煤。","do:circuit:P"]
	if s.turn>=3 and not s.school_use and work!="move":
		var reserve=fuel_floor(6-s.turn,s.stock.water,false)
		var reduced=fuel_floor(6-s.turn,s.stock.water,true)
		if s.stock.coal<reserve and (s.stock.parts>=2 or fixed("bypass")):
			if s.stock.coal>=reduced:
				return ["煤不够撑过寒潮","照常供暖和打水至少要 %d 份煤，只剩 %d 份。点「迁入校舍」，能把用煤降到 %d 份。"%[reserve,s.stock.coal,reduced],"do:order:move"]
			return ["先给住户找个暖和的地方","只剩 %d 份煤。点「迁入校舍」把每半天的用煤减到 3 份，随后还得查水泵。"%s.stock.coal,"do:order:move"]
		if not fixed("bypass") and work!="bypass":
			if s.stock.parts>=2:return ["先把旧管接宽","西口街要 12 份热，旧管最多送到 8 份。点「铺并联旁路」，用掉两个零件。","do:order:bypass"]
			return ["旧管送不够热","还差 %d 个零件。点「迁入校舍」，先把两排人家安顿在暖和的教室里。"%(2-s.stock.parts),"do:order:move"]
	var secured=s.school_use or fixed("bypass") or work in ["move","bypass"]
	var to_do_water=s.stock.water<(6-s.turn)*2
	var can_spare=not to_do_water or s.stock.water>=2 and s.turn<=1
	if s.turn>1 and "L" in p:return ["煤车已经过桥","把亮着的「北站灯」关掉。今天没有第二趟车，把这路电留给水泵。","do:circuit:L"]
	if to_do_water and "P" not in p and not can_spare:
		if p.size()>=2:return ["给水泵腾出一路","两路电都占着。先关机床，再开净水泵。","do:circuit:M"]
		return ["给水泵送电","点「净水泵」。西口街每半天喝掉 2 份水，水泵能打 3 份。","do:circuit:P"]
	if s.turn==2 and not secured and s.stock.parts==1 and "M" not in p:
		if q.next.coal>=fuel_floor(3,q.next.water,false):
			return ["再做一个零件","点「机床」。傍晚就能凑齐两个零件。给旧管加一条旁路，学校就不用腾给住户了。","do:circuit:M"]
	if s.turn>=3 and "M" in p:
		return ["零件不用再做了","点「机床」把它关了。"+("净水泵还得开着。" if to_do_water else "剩下的水够了，这会儿可以省煤。"),"do:circuit:M"]
	if not to_do_water and "P" in p:
		return ["水池撑得到最后","还需要 %d 份水，池里有 %d 份。点「净水泵」关电，把煤留给锅炉。"%[(6-s.turn)*2,s.stock.water],"do:circuit:P"]
	if q.hot.unmet>0:
		if not s.school_use and work!="move" and s.turn>=3:
			return ["锅炉缺煤","暖气还差 %d 份。点「迁入校舍」，让两排住户先去学校过夜。"%q.hot.unmet,"do:order:move"]
		return ["锅炉缺煤","暖气还差 %d 份。能省的煤已经省了。继续时间后如果演练中断，可以回到寒潮前重新安排。"%q.hot.unmet,play]
	if q.water_gap>0:return ["水池快见底了","还差 %d 份水。检查净水泵有没有通电，发电还要留 1 份煤。"%q.water_gap,play]
	if s.turn==1:
		if secured:return ["准备过夜","大家有地方住，今晚的水也够了。点「继续时间」，天亮时再看水池。",play]
		return ["今夜先蓄水","水泵开着，水够了。机床今晚没开，寒潮来时就得让住户借住学校。点「继续时间」。",play]
	if s.turn==2:
		var next="零件不够铺旁路，天冷后可以借用学校。"
		if secured:next="两排住户有了暖和的教室，旧管够用了。"
		elif q.next.coal<fuel_floor(3,q.next.water,false):next="煤车没停，存煤撑不过寒潮。傍晚得让两排人家先住进学校。"
		elif q.next.parts>=2:next="机床会做完第二个零件。傍晚就能铺旁路。"
		return ["等到寒潮来临",next+"点「继续时间」。",play]
	var note="旁路能送足 12 份热。" if work=="bypass" else "住户搬进学校后，只要 8 份热。" if work=="move" else "供暖和水都够用。"
	return ["等到"+day,note+"点「继续时间」。"+("天亮就能清点这三天的账。" if s.turn>=5 else "需要你做决定时会自动暂停。"),play]

func task_label(action:String)->String:
	var dest=action.get_slice(":",2)
	if dest in ORDERS:return "去派工    "+ORDERS[dest]
	if dest in CIRCUITS:return "去电路    "+("断开" if dest in s.set_power else "接通")+CIRCUITS[dest]
	return "查看供电与派工"

func objective() -> Array:
	var c=coach()
	var destination="pipe" if c[2].begins_with("do:order:") and s.turn>0 else "grid"
	return [c[0],destination,c[1],task_label(c[2]),"lesson"]
