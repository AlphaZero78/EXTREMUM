extends RefCounted
const D=preload("res://data/catalog.gd")
const W=preload("res://data/wording.gd")

func eta(g,id:String,full:=true)->String:
	if g.tech(id):return "已经试制成功"
	if g.study_complete(id):return "研究已完成，待试制"
	if id in g.s.studies:
		var remaining=g.study_due(id)
		if remaining<0:return "预计赶不上终冬"
		return "预计 "+g.display_moment(g.time_now()+remaining)+" 完成研究" if full else "还需 "+g.duration_text(remaining)
	if not g.study_slots():return "试验所缺人"
	if g.study_units(id)>0:return "研究暂停，进度保留"
	if id in g.study_plan():return "排队中"
	return "还没安排"

func pending(g)->String:
	var wait=g.ready_trials()
	if not wait.is_empty():return wait[0]
	if not g.s.studies.is_empty():return g.s.studies[0]
	var entries=g.study_plan()
	if not entries.is_empty():return entries[0]
	return ""

func todo(g,id:String)->String:
	if g.tech(id):return ""
	var plan=g.study_plan(id)
	for k in plan:
		if g.study_complete(k) and not g.tech(k):return k
	for k in plan:
		if k in g.s.studies:return k
	return plan[0] if plan.size() else id

func overall(g,id:String)->float:
	var chain=[]
	D.prerequisites(id,{},chain)
	var done=0
	var total=0
	for k in chain:
		total+=D.TECH[k][1]*g.UNIT
		done+=g.study_units(k)
	return float(done)/maxi(1,total)

func summary(g,id:String)->String:
	if id=="":return "试验所还没收到研究计划。"
	var stage=eta(g,id,false)
	if g.study_complete(id) and not g.tech(id):
		var why=g.trial_block(id)
		return D.TECH[id][0]+"等着试制。"+(why if why!="" else "材料已齐，可以开始试制。")
	if not g.study_slots():return "没人做研究。到工务试验所派 10 人，等他们到岗。"
	return D.TECH[id][0]+"已完成 "+g.study_label(id)+"，"+stage+"。"

func overview(g)->String:
	var first=pending(g)
	if first!="":return summary(g,first)
	return "打开科研页，选一项想用的技术。排进计划后，试验所会从还没学会的基础技术开始。"

func indicator(v,px:float,y:float,w:float,id:String,ready:bool):
	var g=v.game
	var cmd="research:"+id
	var ratio=g.study_percent(id)
	var label=D.TECH[id][0]
	var r=Rect2(px,y,w,66)
	var lit=cmd==v.hover
	var ink=v.GOLD if ready else v.FROST
	v.metal(r,Color("23262bf8") if lit else Color("111318ef"),ink if lit else v.SEAM,4.)
	v.icon("science",px+22,y+22,19,ink)
	v.text(px+42,y+26,label,17,v.IVORY,w-149.,0,v.serif_bold)
	v.right(px+w-13,y+26,100,"等试制" if ready else g.study_label(id),16,ink,v.sans_bold)
	v.bar(px+14,y+35,w-28.,ratio,ink,4.,12)
	var note=eta(g,id)
	if ready:
		var why=g.trial_block(id)
		note=why.split("。")[0] if why!="" else "材料齐了，点这里试制"
	v.text(px+14.,y+56.,v.clip_str(note,w-30.,14,v.SANS),14,v.ASH,w-24.)
	v.hit(r,cmd,summary(g,id)+"点开查看研究和试制安排。")
	v.occupy(r)

func sidebar(v,px:float,y:float,w:float):
	var g=v.game
	var s=g.s
	var ready=g.ready_trials()
	for k in ready+s.studies:
		indicator(v,px,y,w,k,k in ready)
		y+=70.
	if ready.is_empty() and s.studies.is_empty():
		if s.study_auto.is_empty() and not v.host.prefs.hints:return
		var cmd="page:tech" if g.study_slots()>0 else "crew_site:lab"
		var r=Rect2(px,y,w,50.)
		v.metal(r,Color("111318eb"),v.BRASS if cmd==v.hover else v.SEAM,4.)
		v.icon("science",px+21,y+24,18,v.ICE)
		v.text(px+41.,y+31.,"试验所缺人，派 10 人到岗" if not g.study_slots() else "试验所空着，选择研究课题",16,v.IVORY,w-56.)
		v.hit(r,cmd,overview(g))
		v.occupy(r)

func lab_card(v,b:Rect2,y:float):
	var g=v.game
	var s=g.s
	var x=b.position.x
	var span=b.size.x
	v.text(x,y+20.,"全镇研究进度",19,v.IVORY,187.,0,v.serif_bold)
	v.right(b.end.x,y+20.,212.,"在研 %d 项，可同时做 %d 项"%[s.studies.size(),g.study_slots()],16,v.GOLD)
	var todo_ids=g.ready_trials()+s.studies
	if todo_ids.is_empty():
		v.prose(x,y+69.,span,overview(g),18,v.PAPER,28,4)
		v.text(x,y+172.,"第一所分院建成后，可以多开一个课题。",16,v.ASH,span)
	else:
		for i in mini(3,todo_ids.size()):
			var id=todo_ids[i]
			indicator(v,x,y+40.+i*74.,span,id,g.study_complete(id))
		var note="试制时需要一支空闲工程队。"
		if todo_ids.size()>3:note="还有 %d 项，打开科研页查看。"%(todo_ids.size()-3)
		v.text(x,y+289.,note,16,v.ASH,span)
	v.button(x,b.end.y-54.,span*.55-6.,46.,"安排科研","page:tech",2,"science","",false,17)
	v.button(x+span*.55+5.,b.end.y-54.,span*.45-5.,46.,"带教学徒","page:school",4,"people","",false,17)

func activity(g,id:String):
	var row=D.TECH[id]
	var current=todo(g,id)
	var tasked=id in g.s.study_auto
	var plan=g.study_plan(id)
	if g.tech(id):return ["试制成功","这项技术已经掌握，研究员可以着手下一项。",""]
	if g.study_complete(id):
		var block=g.trial_block(id)
		return ["研究完成，等待试制",block if block!="" else "材料和人手齐了。试制通过后，这项技术才能用。",""]
	if current!="" and current!=id:
		var need=D.TECH[current][0]
		var label="先做「"+need+"」"
		if g.study_complete(current):
			var reason=g.trial_block(current)
			return ["先试制「"+need+"」",reason if reason!="" else "这项研究已经做好。试制通过后，才能接着往下做。",current]
		if not g.study_slots():return ["试验所缺人","先派 10 人到试验所。工人到岗后，从「"+need+"」开始。",current]
		if current in g.s.studies:return ["在做「"+need+"」",eta(g,current)+"。试制通过后再接着往下做。",current]
		return [label,("前面还有别的课题，排到这项时会自动开工。" if tasked else "把目标排进计划，试验所会按图上的连线，依次完成还缺的 "+str(maxi(0,plan.size()-1))+" 项研究。"),current]
	if not g.study_slots():return ["试验所缺人","到工务试验所派 10 人。工人到了，研究才会往前走。",""]
	if id in g.s.studies:return ["研究中",eta(g,id)+"。试制另需工程队和材料。",""]
	if id in g.study_plan():return ["等待开工","试验所正在忙别的课题。可以调整先后顺序，或建分院让更多人一起研究。",""]
	return ["暂停中" if g.study_units(id)>0 else "可以开始研究","研究需要 %d 季。中途换课题，已经做过的部分仍然算数。"%row[1],""]

func after(g,id:String)->Array:
	var build={"B1":"mill","A2":"plant","A5":"exchanger","A6":"geo","C1":"dorm","D2":"farm","E1":"yard","B3":"foundry"}
	if id in build:
		var kind=build[id]
		return ["规划"+D.PLANTS[kind][0],"building:"+kind]
	if id in ["A1","A4","B2","C4","D4","D6"]:return ["看变电房的线路","inspect:grid"]
	if id=="E6":return ["去北站改造列车","inspect:north"]
	if id[0] in ["A","C"]:return ["看三条街的供暖","page:supply:2"]
	if id[0]=="D":return ["看农站和温室","page:supply:7"]
	if id[0]=="E":return ["安排运输","page:region"]
	if id=="F1":return ["查看七日预报","page:forecast"]
	return ["回到试验所","crew_site:lab"]
func inspector(v,b:Rect2,id:String):
	var g=v.game
	var s=g.s
	var xx=b.position.x+949.
	var y=b.position.y
	var span=b.end.x-xx
	var row=D.TECH[id]
	var current=activity(g,id)
	var next_id=current[2]
	var part=next_id if next_id!="" else id
	var made=g.tech(id)
	var ready=g.study_complete(id) and not made
	var queued=id in s.study_auto
	var studying=id in s.studies
	var known=g.tech(id)
	var percentage=g.study_percent(part)
	var picture={"A":"firstlight","B":"works","C":"home","D":"harvest","E":"storm","F":"archive"}[id[0]]
	v.line(xx-18,y,xx-18,b.end.y-1,v.SEAM)
	var photo=Rect2(xx,y,span,128)
	v.art(photo,picture,Color.WHITE,v.PLATE_FOCUS.get(picture,.44))
	v.draw_texture_rect(v.bottom_shade,photo,false)
	v.draw_texture_rect(v.bottom_shade,Rect2(xx,y+36.,span,92.),false,Color(1.,1.,1.,.88))
	v.frame(xx,y,span,128.,v.BRASS)
	v.text(xx+16.,y+107.,id+"    "+row[0],22,v.IVORY,span-25.,0,v.serif_bold)
	v.prose(xx,y+157.,span,row[3],17,v.PAPER,24,3)
	v.fill(xx,y+224.,span,131.,v.INSET)
	v.text(xx+13.,y+253.,current[0],18,v.IVORY,span-131.,0,v.serif_bold)
	v.right(xx+span-12.,y+253.,115.,g.study_label(part),17,v.ICE,v.sans_bold)
	v.bar(xx+13.,y+266.,span-26.,percentage,v.FROST,6.,15)
	v.prose(xx+13.,y+296.,span-26.,current[1],16,v.ASH,23,3)
	if next_id!="":
		v.hit(Rect2(xx,y+224.,span,131.),"study:"+next_id,"查看「"+D.TECH[next_id][0]+"」的进度、工期和试制要求。")
	var goal_desc="无" if row[2].is_empty() else "、".join(row[2])
	v.text(xx,y+385.,"先学会",16,v.ASH)
	v.right(b.end.x,y+385.,span-102.,goal_desc,17,v.IVORY,v.sans_bold)
	v.text(xx,y+418.,part+" 试制用料",16,v.ASH)
	v.right(b.end.x,y+418.,span-114.,W.price(g.tech_cost(part)),17,v.GOLD)
	var note="试制时才领用材料，要留一支空闲工程队。" if not made else "试制已经用过这批材料，不会再扣一次。"
	if next_id!="":note="先为「"+D.TECH[part][0]+"」备料，试制时要有一支空闲工程队。"
	if part in g.SPECIALTIES and not made:
		var location=g.SPECIALTIES[part]
		note="还要有"+g.DUTY[location]+"导师或本地毕业生。"+("镇上有人会做。" if g.master_available(location) else "可去"+D.FINDS[location][0]+"找导师。")
	v.prose(xx,y+448.,span,note,16,v.PAPER,23,2)
	var py=y+494.
	if made:
		var jump=after(g,id)
		v.button(xx,py,span,44.,jump[0],jump[1],2,"go")
	elif ready:
		var block=g.trial_block(id)
		v.button(xx,py,span,44.,"现在试制，使用上列材料" if block=="" else "暂时不能试制","do:trial:"+id,1,"work",block,block!="",17)
	else:
		var label="取消这个目标" if queued else "排入研究计划"
		if not queued and id in g.study_plan():
			var parent=s.study_auto[0]
			for key in s.study_auto:
				if id in g.study_plan(key):parent=key;break
			v.button(xx,py,span,44.,"已排入「"+D.TECH[parent][0]+"」，查看计划","study:"+parent,2,"science","这项基础研究已经排进计划，不需要重复安排。",false,16)
		else:v.button(xx,py,span,44.,label,"do:course:"+id,4 if queued else 1,"science","取消后保留已经完成的部分。其他目标也要用的课题仍会继续。" if queued else "一并安排缺少的基础课题，试制时才会用掉材料。",false,17)
	py+=53.
	var pair=["到试验所派人","crew_site:lab"]
	if not g.study_slots():pair=["到试验所派人","crew_site:lab"]
	elif ready:
		if g.free_crew()<1:pair=["调派工程队","page:crew"]
		elif id in g.SPECIALTIES and not g.master_available(g.SPECIALTIES[id]):pair=["找导师","page:region"]
		else:pair=["查材料库存","stock:parts"]
	elif next_id!="":pair=["看「"+D.TECH[next_id][0]+"」","study:"+next_id]
	elif not queued and not made and id[0]=="A":pair=["去变电房","inspect:grid"]
	elif not queued and not made:pair=["去工务试验所","crew_site:lab"]
	else:pair=["带教与接班","page:school"]
	var second=["建技术分院","building:lab"]
	if queued and ready:second=["取消目标","do:course:"+id]
	elif queued and s.study_auto.find(id)>0:second=["优先研究","do:prioritize:"+id]
	elif queued:second=["已排在最前","do:prioritize:"+id]
	elif id in g.SPECIALTIES:second=["去学校","page:school"]
	v.button(xx,py,span*.61-4.,42.,pair[0],pair[1],2,"go","",false,15)
	v.button(xx+span*.61+4.,py,span*.39-4.,42.,second[0],second[1],4,"","先研究这项目标还缺的课题。其他课题已经做过的部分会保留。" if queued else "",second[0]=="已排在最前",15)
	var needs=s.services.get("manual_trials",false)
	v.line(xx,y+604.,b.end.x,y+604.,v.SEAM)
	v.text(xx,y+636.,"研究完成后",16,v.ASH,140.)
	for i in 2:
		var label="自动试制" if i==0 else "等我确认"
		var rectw=(span-126.)*.5
		v.button(xx+126.+rectw*i,y+611.,rectw-3.,38.,label,"do:test_policy::"+str(i),1 if int(needs)==i else 4,"","自动试制会在工程队空闲、材料齐备时用掉上列物资。" if i==0 else "研究完成后暂停这项技术，等你回来点「现在试制」。",false,15)

func strip(v,b:Rect2):
	var g=v.game
	var s=g.s
	var x=b.position.x
	var y=b.position.y
	var span=918.
	var waiting=g.ready_trials()
	v.text(x,y+539.,"研究计划",19,v.IVORY,117.,0,v.serif_bold)
	var info="在研 %d 项，最多同时做 %d 项"%[s.studies.size(),g.study_slots()]
	if waiting.size():info+="    ·    %d 项等试制"%waiting.size()
	v.text(x+119.,y+539.,info,16,v.ASH,447.)
	v.right(x+span,y+539.,315.,"按顺序安排，最多选三个目标",15,v.MUTE)
	if s.study_auto.is_empty():
		v.line(x,y+552.,x+span,y+552.,v.SEAM)
		v.prose(x+6.,y+585.,span-9.,"先在图上选想造的东西，再点右侧的「排入研究计划」。试验所会沿着金线，从最先要学的那一项做起。",17,v.PAPER,28,2)
		v.text(x+6.,y+645.,"冬天缺粮，可以先研究余热温室。西口街送不进暖气，可以先研究保温干管。",16,v.GOLD,span-8.)
		return
	for i in 3:
		var px=x+i*309.
		var r=Rect2(px,y+554.,299.,96.)
		if i>=s.study_auto.size():
			v.metal(r,Color("121417a8"),v.SEAM,3.)
			v.mid(px,y+604.,299.,"还可安排一个目标",15,v.MUTE)
			continue
		var goal=s.study_auto[i]
		var part=todo(g,goal)
		var cmd="study:"+goal
		var busy=part in s.studies
		var blocked=g.study_complete(part)
		var ratio=overall(g,goal)
		var caption="等试制" if blocked else "在研" if busy else "等人到岗" if not g.study_slots() else "排队中"
		v.metal(r,Color("2b2827") if v.hover==cmd or goal==v.choice else v.INSET,v.GOLD if v.hover==cmd or goal==v.choice else v.SEAM,4.)
		v.text(px+13.,y+581.,str(i+1)+"   "+D.TECH[goal][0],17,v.IVORY,189.,0,v.serif_bold)
		v.right(r.end.x-11.,y+581.,92.,"全程 "+("不到 1%" if ratio>0 and ratio<.01 else str(floori(ratio*100.))+"%"),14,v.GOLD)
		v.bar(px+13.,y+592.,272.,ratio,v.GOLD,4.,12)
		v.text(px+13.,y+617.,caption+"    "+part+" "+D.TECH[part][0],15,v.FROST if busy else v.ASH,270.)
		var step=eta(g,part,false)
		v.text(px+13.,y+639.,g.study_label(part)+"   "+step,14,v.ASH,273.)
		v.hit(r,cmd,"包括基础研究的总进度。点开可调整这个目标的顺序。")
