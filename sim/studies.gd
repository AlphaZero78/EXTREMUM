extends "res://sim/networks.gd"
## A unit is the LCM of the three season lengths, measured in minutes.
## Integer ticks make pausing, saving and changing speed lossless.
const UNIT:int=376740*1440
const SEASON_DAYS=[92,91,90,92]
func study_slots() -> int:
	return mini(at_work("study"),1+operating("lab"))

func study_plan(target:="")->Array:
	var list=[]
	if target!="":
		if target in D.TECH:D.prerequisites(target,s.known,list)
	else:
		for id in s.study_auto:D.prerequisites(id,s.known,list)
	return list

func plan_course(id:String) -> String:
	if not D.TECH.has(id):return "请先选一项技术。"
	if tech(id):return "这项技术已经能用了。"
	if id in s.study_auto:
		s.study_auto.erase(id)
		update_studies()
		news("暂停研究「"+D.TECH[id][0]+"」。已经做完的部分会保留。","lab")
		return ""
	if s.study_auto.size()>=3:return "已经排了三项目标。先暂停一项，进度会保留。"
	s.study_auto.append(id)
	update_studies()
	var todo=study_plan(id)
	news("已安排「"+D.TECH[id][0]+"」。"+("先研究「"+D.TECH[todo[0]][0]+"」。" if todo.size()>1 else ""),"lab")
	return ""

func study_units(id:String)->int:
	if tech(id):return D.TECH[id][1]*UNIT
	return int(s.theory.get(id,0))*UNIT+int(s.services.get("study_ticks",{}).get(id,0))

func study_percent(id:String)->float:
	return clampf(float(study_units(id))/(UNIT*D.TECH[id][1]),0.,1.)

func study_label(id:String)->String:
	var value=study_percent(id)*100.
	if value>=100.:return "100%"
	if value>0. and value<.1:return "不到 0.1%"
	if value<.1:return "0%"
	return "%.1f%%"%(floorf(value*10.)*.1)

func study_complete(id:String)->bool:
	return int(s.theory.get(id,0))>=D.TECH[id][1]

func ready_trials()->Array:
	var ready=[]
	for id in study_plan():
		if study_complete(id) and not tech(id):ready.append(id)
	return ready

func update_studies() -> void:
	for id in s.study_auto.duplicate():
		if tech(id):s.study_auto.erase(id)
	s.studies.clear()
	var rooms=study_slots()
	for key in study_plan():
		if s.studies.size()>=rooms:break
		if has_clock() and study_complete(key):continue
		if D.TECH[key][2].all(func(p):return tech(p)):s.studies.append(key)

func prioritize_study(id:String)->String:
	if not id in s.study_auto:return "先把这项技术排入研究计划。"
	s.study_auto.erase(id)
	s.study_auto.push_front(id)
	update_studies()
	return ""

func study_speed(index:int)->int:
	return 2 if index==0 and tech("F5") and not (s.school_use and law("L04")==1) else 1

func per_minute(q:int,pos:int)->int:
	return int(UNIT/(1440*SEASON_DAYS[q]))*study_speed(pos)

func study_left(id:String)->int:
	return maxi(0,int(D.TECH[id][1])*UNIT-study_units(id))

func time_for(study_load:int,slot:=0)->int:
	if study_load<=0:return 0
	var from=time_now()
	var at=from
	var left=study_load
	# Future full seasons can have a different number of days.
	while left>0 and at<D.END*720:
		var c=D.clock(int(at/720))
		var rate=per_minute(c.q,slot)
		var span=mini(c.end*720-at,ceili(float(left)/rate))
		at+=span
		left-=rate*span
	if left>0:return -1
	return at-from

func study_due(id:String)->int:
	if id not in s.studies:return -1
	return time_for(study_left(id),s.studies.find(id))

func display_moment(value:int)->String:
	if value<0:return "时间未定"
	if value>=D.END*720:return "战役结束时"
	var shift=int(value/720)
	var day=D.clock(shift+int(shift%2==1 and value%720>=360))
	var when=("第 %d 年 "%day.year if D.clock(s.turn).year!=day.year else "")+D.SEASONS[day.q]+" "+str(day.day)+" 日"
	return when+" "+time_label(value)

func study_change()->int:
	if s.studies.is_empty():return 720
	var season=D.clock(s.turn).q
	var remaining=720
	for j in s.studies.size():
		var left=study_left(s.studies[j])
		if left>0:remaining=mini(remaining,ceili(float(left)/per_minute(season,j)))
	return remaining

func study_minutes(amount:int)->bool:
	if s.studies.is_empty() or amount<=0:return false
	if not s.services.has("study_ticks"):s.services["study_ticks"]={}
	var season=D.clock(s.turn).q
	var done=false
	for i in s.studies.size():
		var id=s.studies[i]
		var total=int(D.TECH[id][1])*UNIT
		var new_work=mini(total,study_units(id)+amount*per_minute(season,i))
		s.theory[id]=int(new_work/UNIT)
		s.services.study_ticks[id]=new_work%UNIT
		if new_work==total:done=true
	return done

func tech_cost(id:String) -> Dictionary:
	var tier=int(id.right(1))
	return {"steel":tier*2,"parts":maxi(1,tier-1)}
