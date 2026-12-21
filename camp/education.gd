extends "res://camp/citizens.gd"
## A contract reserves an actual engineer on a particular shift. Neither a
## vacant building nor a travelling appointee contributes a minute of work.
const COURSES={
	"trade":["进厂当学徒","worker",30,{"food":12,"iron":2}],
	"college":["培养工程师","engineer",90,{"food":36,"parts":3}],
	"leave":["工人脱产进修","engineer",60,{"food":24,"parts":2}]
}

func roll_summary()->Dictionary:
	var roll={"worker":0,"student":0,"engineer":0,"child":0,"hired":0,"day":0,"night":0,"senior":0}
	for p in s.workers:
		roll[p.role]+=1
		if p.contract:roll.hired+=1
		if p.field=="" and p.time_off<=s.time and not p.training and not p.retire and not p.get("ticket",false):roll["day" if p.day else "night"]+=1
	for p in s.neighbors:
		roll[p.role]+=1
		if p.role=="student" and s.time-c.people[p.pid].born>=16*525600:roll.senior+=1
	return roll

func lab_contract(id:String,daytime:bool)->Dictionary:
	# A blank site means any station this shift. A sick or suspended
	# appointee must not hide a colleague walking to another lab.
	var fallback={}
	var rank=-1
	for w in s.workers:
		if w.day!=daytime or not w.contract:continue
		if id:
			if w.contract==id:return w
			continue
		if w.contract not in s.buildings:continue
		var score=0
		if s.buildings[w.contract].enabled:
			score=1 if w.time_off>s.time else 2 if w.field else 4 if w.order==w.contract else 3
		if score>rank:
			fallback=w
			rank=score
	return fallback

func work_commitment(w:Dictionary)->String:
	if w.contract:return "受聘"
	if w.retire:return "退休"
	if w.field:return "外出"
	if w.training:return "进修"
	if w.time_off>s.time:return "休养"
	if w.cargo:return "送货"
	if w.get("ticket",false):return "候车"
	if w.order in s.buildings and s.buildings[w.order].lock>0 and people_for(w.order)<=s.buildings[w.order].lock:return "留岗"
	return ""

func available_engineers(daytime:bool)->String:
	var reasons={}
	var total=0
	for w in s.workers:
		if w.role!="engineer" or w.day!=daytime:continue
		var reason=work_commitment(w)
		if not reason:return "可从普通工班调一名工程师来研究。"
		reasons[reason]=reasons.get(reason,0)+1
		total+=1
	var shift="白班" if daytime else "夜班"
	if total==0:return shift+"还没有工程师。可在右侧招收学生，培养工程师。"
	var items=[]
	for kind in reasons:items.append("%d 人%s"%[reasons[kind],kind])
	var tip="可等人返岗，或在右侧培养工程师。"
	if "留岗" in reasons:tip="其他建筑锁定了人手。先给那些岗位找好替班。"
	elif total==reasons.get("受聘",0):tip="可调回其他站的研究员，或培养新人。"
	return shift+"工程师中，"+"、".join(items)+"。"+tip

func eligible_hire(daytime:bool,worker:=false)->Dictionary:
	var best={}
	var score=999
	for w in s.workers:
		if w.role!=("worker" if worker else "engineer") or (not worker and w.day!=daytime):continue
		if work_commitment(w):continue
		var cost=record(w.order).get("priority",0)*10+int(w.stage=="labor")
		if cost<score:score=cost;best=w
	return best

func appoint(id:String,daytime:bool)->String:
	if not id in s.buildings or s.buildings[id].kind!="lab":return "先选一座已经竣工的科研站。"
	var when="白班" if daytime else "夜班"
	var current=lab_contract(id,daytime)
	if not current.is_empty():
		current.contract=""
		stamp("release",id,{"pid":current.pid})
		headline(when+"研究员已回到工程队，接下来会按各处的缺口补班。",id)
	else:
		var w=eligible_hire(daytime)
		if w.is_empty():return available_engineers(daytime)
		w.contract=id
		var b=s.buildings[id]
		b.enabled=true
		b.priority=maxi(b.priority,1)
		stamp("appoint",id,{"pid":w.pid})
		headline(when+"聘了一名工程师。"+("等人走到科研站，研究才会开始。" if w.day==is_day() else "下一班到岗。"),id)
	assign_needed=true
	roster()
	return ""

func course_seats()->int:
	return 2*count_kind("lab")+int(statute("L04")==2 and count_kind("lab")>0)*2

func course_time(course:String)->int:
	return COURSES[course][2]*R.DAILY

func candidate(course:String)->int:
	if course=="leave":return eligible_hire(true,true).get("pid",-1)
	var selected=-1
	for person in s.neighbors:
		var p=c.people[person.pid]
		if p.role!="student" or s.time-p.born<16*525600 or p.id in c.classroom or c.tickets.any(func(t):return p.id in t.ids):continue
		if selected<0 or c.people[selected].born>p.born:selected=p.id
	return selected

func course_issue(course:String)->String:
	if course not in COURSES:return "没有这门课。"
	if course=="leave" and statute("L04")!=2:return "请先在议会通过《集中技校法》。"
	if not count_kind("lab"):return "先建科研站，再从工程师里聘请研究员。"
	if not s.workers.any(func(w):return not w.contract.is_empty()):return "科研站还没人带课，请先招募研究员。"
	if c.classroom.size()>=course_seats():return "座位都满了。等学员结业，或增建科研站。"
	if candidate(course)<0:return "没有能离岗进修的工人。" if course=="leave" else "满 16 岁的学生都已入学，等下一届学生长大吧。"
	return missing(COURSES[course][3])

func enroll(course:String)->String:
	var why=course_issue(course)
	if why:return why
	var pid=candidate(course)
	var name=COURSES[course][0]
	pay(COURSES[course][3],name)
	c.classroom[pid]={"course":course,"done":0,"start":s.time}
	if course=="leave":
		for w in s.workers:
			if w.pid==pid:w.training=true;assign_needed=true;break
		roster()
	stamp("enroll",course,{"pid":pid})
	entry_note(name,"报名表已经交到科研站。本次拨出"+R.bill(COURSES[course][3])+"。研究员值班时才开课，停课时保留已经学完的课时。","station","blackboard",false)
	return ""

func graduate(pid:int,kind:String):
	var p=c.people[pid]
	p.role=kind
	p.last=s.time
	if not p.worker:
		for i in s.neighbors.size():
			if s.neighbors[i].pid!=pid:continue
			var old=s.neighbors.pop_at(i)
			recruit(1,1 if pid%5<3 else 0)
			var w=s.workers.back()
			w.pid=pid
			w.bed=old.bed
			w.pos=old.pos
			w.rest=old.rest
			break
		p.worker=true
	else:
		for w in s.workers:
			if w.pid==pid:w.training=false;w.role=kind;break
	var course=c.classroom[pid].course
	c.classroom.erase(pid)
	stamp("graduate",course,{"pid":pid})
	entry_note("一名"+R.ROLES[kind]+"来报到了","工班的点名册上多了一个名字。"+("可以到科研站招募新研究员了。" if kind=="engineer" else "下次排班时，工头会给新工人分活。"),"station","blackboard")

func classes_tick(staffed:int,minutes:int):
	if c.classroom.is_empty() or staffed<=0:return
	var slots=staffed*2+(2 if statute("L04")==2 else 0)
	var changed=false
	for pid in c.classroom.keys():
		if slots<=0:break
		var ticket=c.classroom[pid]
		slots-=1
		ticket.done+=minutes*(4 if statute("L04")==1 and c.stipend>0 else 3)
		if ticket.done>=course_time(ticket.course)*3:
			graduate(pid,COURSES[ticket.course][1])
			changed=true
	if changed:roster_ids()
