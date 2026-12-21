extends "res://camp/chart_cards.gd"
## Civilian panels share the town's press targets and use the same estimates
## that the simulation uses on acceptance.
const FLOOR=preload("res://data/chamber.gd")
const SESSION_TABS=[["routes","目标","flag"],["study","科研","science"],["mentors","带教","people"],["vote","议会","law"],["plans","工程","gear"],["power","调度","power"],["records","回顾","book"]]
const ROLE_NAMES={"heat":"地表城市","treaty":"共同安置","rule":"地区管辖"}
const THOUGHT=["heat","treaty","rule"]
var book_bounds=Rect2()
var bx=0.
var by=0.
var bw=0.
var bh=0.
var foot=0.
var last_page_name=""
var book_room={}
var measuring={}

func desk_board():
	exclusive()
	var page=a.desk
	leaf("desk_dark","office",2,"veil")
	fill(.0,.0,w,h,Color("060b13a9"))
	var sh=minf(770.,h-130.)
	var sw=minf(1454.,w-84.)
	book_bounds=Rect2(roundf((w-sw)*.5),roundf((h-sh)*.5+32.),sw,sh)
	var r=book_bounds
	leaf("office","register",5,"menu",r.get_center())
	brass_panel(r,true)
	pipe_bar(r.position.x+14.,r.position.y+2.,r.size.x-28.,6.,false)
	pipe_bar(r.position.x+14.,r.end.y-7.,r.size.x-28.,4.,false)
	bx=r.position.x+32.
	by=r.position.y+108.
	bw=r.size.x-64.
	bh=r.size.y-138.
	foot=by+bh
	var top=r.position.y+26.
	text(bx,top+33.,"回 风 镇",26,IVORY,156.,0,serif_bold)
	var start=bx+189.
	for j in SESSION_TABS.size():
		var data=SESSION_TABS[j]
		var selected=(page=="handover" and j==0) or page==data[0] or page==["","hiring","","debate","","warmth","results"][j]
		var cmd="desk:"+data[0]
		var x=start+132.*j
		var available=not s.ended or data[0] in ["records","routes","power","study","mentors","plans","vote"]
		var color=HONEY if selected or hover==cmd else PAPER
		if selected:
			fill(x-2.,top+2.,115.,44.,Color("a271463d"))
			line(x,top+46.,x+114.,top+46.,GOLD,1.96)
		icon(data[2],x+25.,top+23.,21.,color)
		text(x+47.,top+31.,data[1],20,color,69.,0,sans_bold)
		hit(Rect2(x,top,115.,48.),cmd,"",not available)
		if j<SESSION_TABS.size()-1:line(x+123.,top+10.,x+123.,top+37.,SEAM)
	if s.ended:button(r.end.x-222.,top+3.,123.,39.,"回到尾声","desk:results",4,"flag","",false,15)
	else:button(r.end.x-222.,top+3.,123.,39.,"地区图","trips",4,"world","派队、约定货线或联络邻镇",false,16)
	button(r.end.x-77.,top+1.,43.,42.,"","leave_desk",4,"close","收起   Esc")
	linework(bx,by-21.,bw)
	leaf("binder",page,7,"page",r.get_center(),page<last_page_name)
	last_page_name=page

func desk_heading(x:float,y:float,width:float,title:String,extra:="",tone:=GOLD):
	text(x,y+25.,title,22,IVORY,width,0,serif_bold)
	if extra!="":right(x+width,y+24.,width*.60,extra,16,tone,sans_bold)
	line(x,y+44.,x+width,y+44.,SEAM,1.2)

func desk_line(x:float,y:float,wide:float,title:String,number:String,tone:=IVORY):
	text(x,y,title,16,ASH,wide*.62)
	right(x+wide,y,wide*.65,number,17,tone,sans_bold)

func desk_action(x:float,y:float,width:float,label:String,next:String,glyph:="go",style:=2):
	if s.ended and next.get_slice(":",0) not in ["desk","layer","goods","region","trips","city","return_title","load_menu","select","population","staff","overview","folio_ending","watch_at"]:
		next="desk:records"
		label="回看经过"
	button(x,y,width,40.,label,next,style,glyph,"",false,16)

func paper_photo(r:Rect2,art1:String,shaded:=true):
	scene_art(r,art1)
	frame(r.position.x,r.position.y,r.size.x,r.size.y,BRASS)
	if shaded:brush.draw_texture_rect(bottom_shade,r,false,Color(1.,1.,1.,.964))

func route_summary(k:String,score:Dictionary)->String:
	var c=g.c
	match k:
		"heat":return "毕业专业  %d / 3     ·     通过试车  %s"%[score.graduates,"是" if c.flags.get("tested",false) else "否"]
		"treaty":return "地表委托  %d / 2     ·     协议落户  %d / %d"%[score.allies if s.ended else score.mandates,score.deep,score.quota]
		"rule":
			if s.ended:return "连续交接    地下城 %d    ·    地表 %d"%[score.below,score.ground]
			var deep=0
			var base=0
			for id in c.towns:
				if not c.towns[id].rule:continue
				if id in A.CITIES:deep+=1
				else:base+=1
			return "管辖地下城  %d     ·     地表聚落  %d"%[deep,base]
	return ""

func campaign_routes():
	var c=g.c
	var choice=a.policy_key
	var wide=392.
	var score=c.report if s.ended and c.report else g.scorecard()
	desk_heading(bx,by,wide,"结局核对" if s.ended else "当前目标","按交班记录" if s.ended else "可同时推进")
	for j in THOUGHT.size():
		var key=THOUGHT[j]
		var cmd="target:"+key
		var y=by+63.+j*151.
		var active=key==choice
		var glow=kinetics.approach("route/"+key,1. if active else .0)
		var r=Rect2(bx+roundf(4.*glow),y,wide-5.,136.)
		paper_photo(r,["field","under","handover"][j])
		fill(r.position.x,y,r.size.x,r.size.y,Color("100d116a") if not active else Color("29170633"))
		frame(r.position.x,y,r.size.x,r.size.y,HONEY if active or hover==cmd else EDGE,2.17 if active else 1.)
		if active:fill(r.position.x-1.,y,4.,136.,HONEY)
		icon(["science","people","shield"][j],bx+38.,y+76.,25.,GOLD)
		text(bx+62.,y+85.,["科技","外交","征服"][j]+"    "+ROLE_NAMES[key],23,IVORY,wide-94.,0,serif_bold)
		text(bx+24.,y+115.,route_summary(key,score),16,APRICOT if active else ASH,wide-33.)
		hit(r,cmd,"回看这条路线的达成条件和记录。" if s.ended else "点开查看这一条路线。已经拨出的经费和其他研究不会改变。")
	prose(bx+1.,by+538.,wide-8.,"选择一条路线，查看当年完成了哪些事，哪些条件还没达到。" if s.ended else "三条路共用人手、工厂和车次。随时可以改换目标，已经开工的项目会继续。",16,MUTE,24,2)
	desk_action(bx,foot-42.,wide,"交接条件与各地收支","desk:handover","people",4)
	var x=bx+wide+46.
	var rw=bw-wide-46.
	var list=g.route_tasks(choice)
	var still=0
	for row in list:still+=int(row[0])
	var roll="已完成 %d / %d"%[still,list.size()]
	if s.ended:
		var path=THOUGHT.find(choice)
		roll="已达成" if score.common and score.flags[path] else "单项达标，交接未通过" if score.flags[path] else "未达成"
	if still==list.size() and not s.ended:roll="准备就绪，春末交接后结算" if c.shift>=D.REOPEN else "当前达标，第 20 年春末结算"
	desk_heading(x,by,rw,ROLE_NAMES[choice],roll+"    ·    "+R.year_short(s.time))
	leaf("binder_detail","goal/"+choice,8,"page",Vector2(x,by))
	var step=mini(90,int((bh-157.)/list.size()))
	var live=true
	for j in list.size():
		var row=list[j]
		var yy=by+54.+step*j
		var next=live and not s.ended and not row[0]
		if next:live=false
		var shade=HONEY if next else STEELY if row[0] else MUTE
		if next:
			fill(x-7.,yy,rw+12.,step-2.,Color("ca945419"))
			fill(x-7.,yy,3.,step-2.,GOLD)
		var print1="✓" if row[0] else "%02d"%(j+1)
		if row[0]:icon("check",x+24.,yy+25.,22.,shade)
		else:mid(x+3.,yy+31.,42.,print1,18,shade,numbers)
		text(x+55.,yy+28.,row[1],18,IVORY,rw-412.,0,sans_bold)
		right(x+rw-192.,yy+27.,282.,row[2],16,shade)
		prose(x+55.,yy+54.,rw-244.,row[3],15,ASH,21,2)
		desk_action(x+rw-166.,yy+floorf((step-40.)*.5),166.,row[4],row[5],"go",1 if next else 4)
		line(x+1.,yy+step-2.,x+rw,yy+step-2.,SEAM)
	var signed="交班名册" if s.ended else "停收后" if c.closed else "普通迁居仍开放"
	var intake="至少保障 %d 人    ·    岗位接班 %d / 4"%[score.limit,score.spare]
	var y0=foot-79.
	text(x,y0+18.,signed,17,GOLD,rw*.41,0,serif_bold)
	right(x+rw,y0+18.,rw*.73,intake,17,IVORY,sans_bold)
	var note="镇里有 %d 人，受托共 %d 人。春末交接的最后三十天，要一直保住住处、暖气、粮和水。"%[s.population,score.u]
	if g.seal():note="封山期间没有跨山支援。进入春季后，还有最后 30 天的交接。"
	if choice=="treaty" and not g.seal():note="受托 %d 人，至少要有两成获新协议安置，当前需 %d 席。盟镇必须收到全部份额。人口增加会提高门槛。"%[score.u,score.quota]
	if c.shift>=D.REOPEN and not s.ended:note="开山后仍要守到春末。"+("还有 %d 班要交接。"%maxi(0,D.END-c.shift) if c.shift>=D.REVIEW else "春季第 63 天起连续检查 30 天。")+"四岗都要有人接班，至少四分之三的受托居民要住得暖、有水喝、有饭吃。"
	if c.lost_since>=0:note="议会将在 "+R.date(c.lost_since+14*1440)+" 复审。立即处理短缺。"
	if s.ended:note=g.review_population() if c.shift>=D.END and score.u==g.responsibility() else s.reason
	prose(x,y0+55.,rw,note,16,PAPER,22,2)

func tech_lab():
	var c=g.c
	var wide=bw-428.
	var x=bx+wide+38.
	var right_w=390.
	if a.follow_research and not c.queue.is_empty():
		a.chosen_tech=c.queue.front()
		a.tech_class="ABCDEF".find(a.chosen_tech.left(1))
	var selected=a.chosen_tech
	var chosen=D.TECH[selected]
	var prior=g.research_list(selected)
	var first=by+85.
	var step=72.
	var span=(wide-79.)/6.
	var present=g.lab_seats()
	desk_heading(bx,by,wide,"科研计划","开工 %d / %d 站    ·    研究速度 %.1f%%    ·    已完成 %d / 36"%[present,g.count_kind("lab"),g.research_rate(present)*100.,c.tech.size()])
	for j in 6:
		mid(bx+80.+span*j,by+71.,span-8.,D.AGES[j],15,MUTE,sans_bold)
	for field in 6:
		var y=first+step*field
		text(bx+1.,y+36.,D.SCIENCE_TOPICS[field],17,GOLD,74.,0,serif_bold)
		for col in 6:
			var id="ABCDEF"[field]+str(col+1)
			var cmd="study_pick:"+id
			var lit=id==selected
			var done=g.researched(id)
			var active=not c.queue.is_empty() and id==c.queue.front()
			var in_line=id in c.queue
			var ink=GOLD if lit else STEELY if done else HONEY if active else PAPER if in_line or id in prior else MUTE
			var r=Rect2(bx+80.+span*col,y,span-8.,61.)
			var fill1=Color("423529") if lit else Color("263644") if done else Color("39322c") if active else Color("1e242c") if id in prior or hover==cmd else NIGHT
			if col!=0:line(r.position.x-8.,y+29.,r.position.x,y+29.,BRASS if id in prior else EDGE,1.)
			metal(r,fill1,HONEY if lit or hover==cmd else Color("658199") if done else BRASS if id in prior else SEAM,4.)
			var size=15 if D.TECH[id][0].length()<8 else 14
			mid(r.position.x,y+25.,r.size.x,D.TECH[id][0],size,ink,sans_bold)
			var duration="%d 季"%D.TECH[id][1]
			var position=c.queue.find(id)
			if done:duration="已试制"
			elif active and g.institute_issue(id):duration=g.research_pause(id)
			elif active:duration="研究 %.1f%%"%(100.*c.theory.get(id,0)/(D.TECH[id][1]*g.TICK)) if c.theory.get(id,0)<D.TECH[id][1]*g.TICK else "试制中"
			elif in_line:duration="顺序 %d"%(position+1)
			mid(r.position.x,y+48.,r.size.x,duration,14,ink if in_line or done else GREY)
			if not done and c.theory.get(id,0)>0:
				bar(r.position.x+3.,y+56.,r.size.x-6.,float(c.theory[id])/(D.TECH[id][1]*g.TICK),STEAM,2.8)
			hit(r,cmd,"" if lit else REGISTRY.SCIENCE[id])
	var text1="每次只研究一个课题。先建科研站、招募研究员，图纸画好以后交机修厂试制。"
	if c.queue.size():
		var ns=[]
		for id in c.queue.slice(0,5):ns.append(D.TECH[id][0])
		text1="顺序    "+"  →  ".join(ns)+("  …" if c.queue.size()>5 else "")
	prose(bx,by+551.,wide,text1,16,ASH,23,2)
	desk_action(bx,foot-43.,201.,"建科研站","place:lab","science",4)
	desk_action(bx+212.,foot-43.,222.,"招募与培养","desk:hiring","people",1)
	if c.queue.size():
		desk_action(bx+445.,foot-43.,207.,"看当前课题","study_pick:"+c.queue[0],"mark",4)
	desk_action(bx+wide-208.,foot-43.,208.,"去看机修厂","mill","gear",4)
	leaf("binder_detail","research/"+selected,8,"page",Vector2(x,by))
	paper_photo(Rect2(x,by+5.,right_w,121.),["stoker","works","home","harvest","departure","switchboard"][a.tech_class])
	text(x+18.,by+107.,chosen[0],23,IVORY,right_w-36.,0,serif_bold)
	prose(x,by+161.,right_w,REGISTRY.SCIENCE[selected],17,PAPER,24,4)
	var value=clampf(float(c.theory.get(selected,0))/(chosen[1]*g.TICK),0.,1.)
	var ready=g.researched(selected)
	var trial=minf(1.,float(c.tests.get(selected,0))/(int(selected.right(1))*2))
	desk_line(x,by+267.,right_w,"理论    %d 季"%chosen[1],"%.1f%%"%(100.*value),HONEY)
	bar(x,by+286.,right_w,value,GOLD,6.,chosen[1])
	desk_line(x,by+329.,right_w,"试制    %d 天"%int(selected.right(1)),"通过" if ready else "%.1f%%"%(100.*trial),FROST)
	bar(x,by+349.,right_w,trial,FROST,5.)
	text(x,by+391.,("试制已拨出 " if ready or c.tests.get(selected,0)>0 else "试制将领用 ")+R.bill(g.pilot_cost(selected)),16,ASH,right_w)
	var reason=g.institute_issue(selected)
	var ahead=0
	for id in prior:ahead+=D.TECH[id][1]
	if not reason:
		reason="试制已经通过，技术可以投入使用。" if ready else g.research_time(selected)+"。"
		if not ready and value<1.:reason+="再有一座科研站投入工作，研究速度可达 %.1f%%。"%(100.*g.research_rate(present+1))
	var is_prerequisite=not ready and selected in c.queue and selected not in c.plans
	if is_prerequisite:
		var parent=""
		for key in c.plans:
			if selected in g.research_list(key):
				parent=D.TECH[key][0]
				break
		if parent:reason="「"+parent+"」需要先完成这一项。"+reason
	prose(x,by+432.,right_w,reason,16,HONEY,23,4)
	if not s.ended and not ready:
		desk_action(x,foot-96.,right_w,"排到最前面","queue:"+selected,"go",4)
		desk_action(x,foot-43.,right_w,"撤下这个研究目标" if selected in c.plans else "单独保留这个前置课题" if is_prerequisite else "排入研究，包含前置","study:"+selected,"book",1)
	else:desk_action(x,foot-45.,right_w,"查看调度","desk:power","power")

func professions():
	var c=g.c
	var left=bw*.61
	var x=bx+left+48.
	var right_w=bw-left-48.
	desk_heading(bx,by,left,"专业带教","目前能带教 %d 个专业"%g.teach_seats())
	for j in 3:
		var key=HQ.STUDY.keys()[j]
		var area=Rect2(bx,by+65.+j*166.,left,151.)
		var y=area.position.y
		var teacher=key in c.teachers
		var ready=key in c.graduates
		var term=HQ.EXPERTS[key]
		var site=g.next_place(term[1])
		var studied=key in c.archives
		var why=g.train_reason(key)
		metal(area,Color("151c23e8"),BRASS if ready else SEAM,6.)
		headshot(6+j,Rect2(bx+14.,y+14.,105.,122.))
		text(bx+142.,y+39.,HQ.STUDY[key],22,IVORY,198.,0,serif_bold)
		text(bx+142.,y+73.,term[0]+("   ·   已带教" if ready else "   ·   能授课" if teacher else "   ·   待联系"),16,GOLD,262.)
		var note="已从"+A.name_of(c.archives[key])+"带回档案。" if studied else "档案在"+A.name_of(term[1])+"一带。"
		if g.c.flags.get("leave",0)>c.shift and key in c.academy:note="老师探亲中。保留学时，回来再继续。"
		elif key in c.academy and g.teach_seats()==0:note="科研站还没开课。请先聘任当班研究员。"
		elif not ready and key not in c.academy and teacher:note+=why
		text(bx+142.,y+112.,clip_str(note,left-362.,16),16,PAPER,left-358.)
		right(area.end.x-20.,y+38.,228.,g.honors(key),17,STEELY,sans_bold)
		var button_name="实地考察"
		var action="region:"+site
		if studied and not teacher:button_name="聘请导师";action="desk:plans:teach"
		if teacher and not g.count_kind("lab"):button_name="建科研站";action="place:lab"
		elif teacher and g.lab_seats() and not ready and not key in c.academy:button_name="登记带教";action="train:"+key
		elif key in c.academy or (teacher and not ready and not g.lab_seats()):button_name="招募研究员";action="desk:hiring"
		elif ready:button_name="查看试车";action="desk:plans:trial"
		desk_action(area.end.x-180.,y+82.,155.,button_name,action,"go",1 if not ready and teacher else 4)
		var progress=1. if ready else float(c.academy.get(key,0))/g.training_goal()
		bar(bx+141.,y+135.,left-346.,minf(progress,1.),GOLD,3.5)
	prose(bx,foot-29.,left,"每个专业登记带教要用 18 块废钢、8 箱零件和 78 份口粮。缺老师时保留进度。",16,ASH,23,2)
	desk_heading(x,by,right_w,"关键岗位","%d / 4"%c.hand.size())
	prose(x,by+84.,right_w,"每条路线都要有人接班。留人在岗，学徒跟满两季，才有资格独立上工。",17,PAPER,26,3)
	for i in HQ.LOCKS.size():
		var role=HQ.LOCKS[i]
		var y=by+171.+i*72.
		var complete=role in c.hand
		var value=clampf(float(c.skills.get(role,0))/(2*g.TICK),0.,1.)
		var state="已有人接班" if complete else "未开始" if not "start" in c.skills else "%d%%"%floori(value*100.)
		desk_line(x,y,right_w,HQ.QUALIFICATIONS[role],state,FROST if complete else HONEY)
		bar(x,y+17.,right_w,value,HONEY,5.3,2)
	desk_line(x,by+471.,right_w,"受托居民","%d 人"%g.responsibility())
	desk_line(x,by+508.,right_w,"最低保障","%d 人"%ceili(g.responsibility()*.75),HONEY)
	desk_action(x,foot-95.,right_w,"查看当班人手","staff","people",4)
	if not "start" in c.skills:desk_action(x,foot-43.,right_w,"安排接班培训","desk:plans:apprentice","go",1)
	else:desk_action(x,foot-43.,right_w,"查看各项供给","desk:power","go")

func assembly():
	var c=g.c
	var key=a.law_view
	var page=D.LAWS[key]
	var current=g.statute(key)
	var width=333.
	var first=by+56.
	var step=47.55
	desk_heading(bx,by,width,"回风镇公约","%d 卷生效"%c.laws.size())
	for j in D.LAWS.size():
		var id=D.LAWS.keys()[j]
		var law=D.LAWS[id]
		var chosen=id==key
		var y=first+j*step
		var cmd="law:"+id
		var item=Rect2(bx,y,width,step-4.)
		if chosen or hover==cmd:metal(item,Color("3c3229") if chosen else Color("252b33"),BRASS,4.)
		else:line(bx,y+step-3.,bx+width,y+step-3.,SEAM)
		text(bx+13.,y+28.,"%02d"%(j+1),16,HONEY if chosen else MUTE,44.,0,numbers)
		text(bx+59.,y+28.,law[0],17,IVORY,width-151.,0,sans_bold)
		var state="已生效" if g.statute(id)>0 else "第 %d 年"%D.LAW_YEAR[j] if R.season(s.time).year<D.LAW_YEAR[j] else "待议"
		right(bx+width-13.,y+27.,86.,state,15,FROST if g.statute(id)>0 else GREY)
		hit(item,cmd,law[1]+"、"+law[3])
	var x=bx+width+51.
	var wide=bw-width-51.
	var top=by+60.
	leaf("binder_detail","law/"+key,8,"page",Vector2(x,by))
	var now=R.season(s.time)
	var voted=c.vote==now.season
	var state_text="本季可表决一次    ·    五票通过"
	if voted:
		state_text="本季已表决"
		if c.votes.size():
			var last=c.votes.back()
			if last[1] in D.LAWS or last[1]=="mobilise":
				var item="废止议案" if last[2]==0 else g.law_name(last[1],last[2])
				state_text="本季表决    %s    %d 票赞成，%s"%[item,last[3],"通过" if last[5] else "未通过"]
	desk_heading(x,by,wide,page[0],state_text)
	for which in [1,2]:
		var span=wide*.5-10.
		var column=x+(which-1)*(span+20.)
		var in_use=current==which
		var way=0 if in_use else which
		var proposal=g.roll_call(key,way)
		var ballot=g.latest_ballot(key,which,in_use)
		var show_vote=not ballot.is_empty() and (in_use or R.season(ballot[0]).season==now.season)
		var seat_rows=ballot[6] if show_vote else proposal.rows
		var force=ballot[3] if show_vote else proposal.votes
		var text1=page[1 if which==1 else 3]
		var area=Rect2(column,top,span,343.)
		metal(area,Color("2c2b2ce5") if in_use else NIGHT,BRASS if in_use else SEAM,6.)
		text(column+21.,top+43.,text1,21,HONEY if in_use else IVORY,span-72.,0,serif_bold)
		var ballot_text="通过时 %d 票"%force if in_use and show_vote else "执行中" if in_use else "实投 %d 票"%force if show_vote else "预计 %d 票"%force
		right(area.end.x-20.,top+41.,130.,ballot_text,16,GOLD)
		prose(column+21.,top+82.,span-42.,REGISTRY.BILLS[key][which-1],17,PAPER,25,3)
		for i in 9:
			var person=seat_rows[i]
			var cell_x=column+21.+(i%3)*(span-34.)/3.
			var cell_y=top+167.+int(i/3)*30.
			diamond(cell_x+5.,cell_y+1.,4.6,STEAM if person[2] else GREY)
			text(cell_x+18.,cell_y+7.,person[0],15,APRICOT if person[2] else MUTE,103.)
		var msg=proposal.why if proposal.why else "本季可用三次发言机会。点选代表，看看他们在担心什么。"
		var locked_vote=not proposal.why.is_empty()
		var call="本季已表决，下季再议" if voted else "讨论废止  ·  预计 %d 票"%proposal.votes if in_use else "进入议场"
		if in_use and show_vote:msg=R.date(ballot[0])+"，"+str(force)+" 票通过。亮色为当时的赞成票。 "+msg
		button(column+20.,top+278.,span-40.,44.,call,"floor:"+key+":"+str(way),4 if locked_vote or proposal.votes<5 else 2,"law",msg,s.ended or locked_vote,17)
	line(x,by+427.,x+wide,by+427.,SEAM)
	text(x,by+466.,"列席意见",19,HONEY,177.,0,serif_bold)
	var points=FLOOR.QUESTIONS[key]
	for i in 2:
		var xx=x+i*(wide*.5+8.)
		prose(xx,by+506.,wide*.5-36.,"“"+points[i]+"”",16,PAPER,24,3)
	var due=c.pledges.filter(func(p):return p.result=="pending")
	var reason=g.roll_call(key,2 if current==1 else 1).why
	var advice="亮色是赞成票。生效条款保留通过时的票数，草案显示预计票数。每季有 3 次发言机会。"
	if reason:advice=reason
	if due:
		var item=due.front()
		advice="待兑现 %d 项    ·    %s 前，%s要求%s。"%[due.size(),R.year_short(R.OPEN+item.due*720),D.SPEAKERS[item.seat],item.goal]
	prose(x,foot-29.,wide,advice,16,ASH,23,2)

func on_the_floor():
	var id=a.argument_id
	var budget=id=="mobilise"
	var way=a.argument_way
	var selected=a.delegate
	var vote=g.roll_call(id,way)
	var left=461.
	var x=bx+left+41.
	var width=bw-left-41.
	var order=g.argument_rows(id,way)
	var chosen=vote.rows[selected]
	var label=g.law_name(id,way)
	var now=g.rounds_left()
	desk_heading(bx,by,left,"九席议会","%d 票赞成    ·    5 票通过"%vote.votes)
	for j in 9:
		var item=vote.rows[j]
		var r=Rect2(bx,by+56.+j*55.,left,50.)
		var cmd="seat:"+str(j)
		var bright=j==selected or hover==cmd
		metal(r,Color("473a2e") if j==selected else Color("272b36") if bright else NIGHT,HONEY if bright else SEAM,4.)
		headshot(j,Rect2(bx+8.,r.position.y+4.,38.,42.),BRASS if bright else SEAM)
		var y=r.position.y+32.
		text(bx+61.,y,item[1],17,IVORY,115.,0,sans_bold)
		text(bx+170.,y,item[0],16,ASH,117.)
		var mood="赞成" if item[2] else "反对"
		if j in order:mood=order[j].label+" · "+mood
		elif g.doubtful(j):mood="曾失约 · "+mood
		right(r.end.x-14.,y,165.,mood,16,FROST if item[2] else DANGER)
		hit(r,cmd,"听听"+item[1]+"对「"+label+"」的看法。")
	desk_action(bx,foot-44.,left,"返回动员预算" if budget else "回去看两份草案","desk:plans:mobilise" if budget else "desk:vote","back",4)
	desk_heading(x,by,width,label,"本季还可发言 %d 次    ·    更换议案共用次数"%now)
	leaf("binder_detail","floor/"+id+"/"+str(way)+"/"+str(selected)+"/"+str(now),8,"page",Vector2(x,by))
	var r=Rect2(x,by+61.,width,157.)
	metal(r,Color("191f29f6"),BRASS,5.)
	headshot(selected,Rect2(x+12.,by+72.,111.,134.))
	var subject=order.get(selected,{}).get("topic",g.issue_topic(id,selected))
	var issue=FLOOR.TERMS[subject]
	var who=chosen[1]+"    "+chosen[0]
	text(x+148.,by+100.,who,20,HONEY,321.,0,serif_bold)
	right(x+width-19.,by+99.,width-475.,"关心"+issue[0],16,ASH)
	var voice="seat_"+id.to_lower()+"_"+str(selected)
	var clip=a.host.speech.bank.get(voice,{})
	var language=a.captions()
	var statement=clip.get("en","") if language==2 else clip.get("text","")
	var on_mic=a.cue==voice
	if budget:statement=FLOOR.MOBILISATION[selected][2]
	elif statement.is_empty():statement=FLOOR.QUESTIONS[id][(2-g.statute(id)) if not way else way-1]
	var condition="我想请你保证，"+issue[1]+"。"
	if selected in order:
		statement=order[selected].reply if chosen[2] else "你拿来的那份账，和今天的情形已经对不上了。我不能再投赞成票。"
		var term=order[selected]
		if term.kind=="promise":condition="约定 14 天后复核    "+term.get("goal",issue[1])+"。"
		elif term.kind=="grant":condition="议案通过后拨出 "+R.bill(term.fee)+"。"
		else:condition="已出示记录    "+term.detail
	elif chosen[2]:condition="我愿意投赞成票，也会留意"+issue[0]+"。"
	var subtitle="“"+statement+"”"
	var size=18
	while size>15 and lines_for(subtitle,width-192.,size,SERIF).size()>2:size-=1
	prose(x+148.,by+134.,width-172.,subtitle,size,IVORY,24.,2,SERIF)
	var smaller=16
	while smaller>13 and SANS.get_string_size(condition,-1,-1,smaller).x>width-173.:smaller-=1
	text(x+148.,by+196.,condition,smaller,GOLD,width-164.)
	if on_mic:bar(x+147.,r.end.y-9.,width-171.,a.voice_clock/maxf(.1,a.voice_length),BRASS,2.)
	hit(Rect2(x+12.,by+72.,111.,134.),"seat:"+str(selected),"再听一遍"+chosen[1]+"的发言。" if selected not in order else "该席位已回应。")
	var methods=["show","promise","grant"]
	for i in methods.size():
		var kind=methods[i]
		var topic=g.talking_point(id,way,selected,kind)
		var y=by+234.+i*89.
		var disable=topic.why!="" or s.ended
		button(x,y+5.,157.,46.,topic.label,"argue:"+kind,4 if disable else 2,["book","clock","food"][i],topic.why if disable else "耗用本季 1 次发言。",disable,16)
		var body=topic.detail
		if not chosen[2] and i==0 and topic.why and now and selected not in order:body+=topic.why
		prose(x+178.,y+22.,width-183.,body,16,ASH if disable else PAPER,22,3)
		line(x,y+74.,x+width,y+74.,SEAM)
	var terms="通过后另拨 "+R.bill(vote.fee)+"。" if vote.fee else ""
	if budget:terms="军工厂需"+R.bill(g.MOBILISATION[2])+"和一趟专列。"+terms
	if vote.food.detail:terms+=vote.food.detail
	if not terms:terms="目前没有附加拨款。"
	var due=order.values().filter(func(row):return row.kind=="promise").size()
	if due:terms+="  14 天后复核 %d 项承诺。"%due
	if vote.why:terms=vote.why
	prose(x,by+529.,width,terms,16,HONEY,23,2)
	var help="点一位反对的代表。拿记录作证，或提出能兑现的条件。" if now else "发言次数用完了。可以现在表决，或留到下季再议。"
	text(x,foot-16.,help,16,ASH,width-302.)
	button(x+width-286.,foot-48.,286.,46.,"提交表决    "+str(vote.votes)+" / 9","vote:"+id+":"+str(way),1 if vote.votes>=5 else 4,"law",vote.why if vote.why else "不论是否通过，本季只能表决一次。",s.ended or not vote.why.is_empty(),17)

func capital():
	var c=g.c
	var selected=a.chosen_budget
	var picks=REGISTRY.PILOTS.keys()
	var width=383.
	var x=bx+width+42.
	var wide=bw-width-42.
	desk_heading(bx,by,width,"长期安排","剩 %d 趟专列"%c.trains)
	for i in picks.size():
		var id=picks[i]
		var y=by+62.+i*61.3
		var chosen=id==selected
		var cmd="budget:"+id
		var quote=g.pilot_quote(id)
		var row=Rect2(bx,y,width,55.)
		metal(row,Color("493728") if chosen else Color("222a36") if hover==cmd else NIGHT,BRASS if chosen else SEAM,4.)
		var image=["people","shield","rail","heat","house","law","science","food","work"][i]
		type_mark(image,Vector2(bx+28.,y+27.),14.,GOLD if chosen else MUTE)
		text(bx+57.,y+34.,quote.label,17,IVORY,width-150.,0,sans_bold)
		var stamp="可办理" if not quote.why else "查看"
		if id=="counsel" and c.signed.size() and not c.objections:stamp="已安置"
		if id=="trial" and c.flags.get("tested",false) or id=="summer" and c.train or id=="mobilise" and c.budgets.get(id,false) or id=="apprentice" and "start" in c.skills:stamp="已安排"
		right(bx+width-16.,y+34.,94.,stamp,15,GOLD if quote.why=="" else MUTE)
		hit(row,cmd,quote.why)
	leaf("binder_detail","fund/"+selected,8,"page",Vector2(x,by))
	var item=g.pilot_quote(selected)
	paper_photo(Rect2(x,by+3.,wide,198.),["blackboard","works","railfolk","field","home","decree","specialists","harvest","archive"][picks.find(selected)])
	text(x+27.,by+166.,item.label,28,IVORY,wide-41.,0,serif_bold)
	var budget=selected=="mobilise"
	var funded=budget and c.budgets.get("mobilise",false)
	var ballot=g.latest_ballot("mobilise") if budget else []
	var settled=selected=="counsel" and c.signed.size() and not c.objections
	var record=c.flags.get("last_housing",{})
	var account="名单上的住户已经安顿好。" if settled else item.body
	var amount=service_cost(item)
	if funded:
		amount="已拨出"+R.bill(item.fee)+"，占用 %d 趟专列。军工产能 %d / 240。"%[item.cars,c.industry]
	if not ballot.is_empty():
		var extras=[]
		for i in ballot[6]:
			if i[2]:extras.append(i[1])
		amount+="\n%s，%d 票赞成。%s"%[R.date(ballot[0]),ballot[3],"、".join(extras) if extras else "无人赞成"]
	if settled:
		amount="这一批已经办结，无需再次拨款。"
		if not record.is_empty():
			account=R.date(record.at)+"，北站给没能上车的 %d 人发了口粮和铺盖。"%record.people
			amount="当时领走 "+R.bill(record.fee)+"。"
	prose(x,by+248.,wide,account,18,IVORY,28.,3)
	desk_heading(x,by+325.,wide,"发放记录" if settled or funded else "需要的物资和车次")
	prose(x,by+413.,wide,amount,18,GOLD,26.,2)
	var help=item.why if item.why else "确认后从仓库领料。已经安排的车次，本季不能再用。"
	if budget and not item.why:help="预算要交九席议会表决。可以出示记录、作出承诺或追加拨款。五票通过，未通过不扣物资。"
	prose(x,by+492.,wide,help,17,ASH,25.,3)
	var where={"apprentice":["看接班情况","desk:mentors"],"mobilise":["查看军工厂","page_plan:foundry"],"summer":["查看运夏线","desk:study:E6"],
		"trial":["检查供给","desk:power"],"counsel":["查看落户回执","desk:records:trains"],"hearing":["查看地壳城","trips"],
		"teach":["看专业带教","desk:mentors"],"relief":["联系邻镇","trips"],"season":["查看公约","desk:vote"]}[selected]
	if selected=="mobilise" and g.count_kind("foundry"):where=["地区管辖","desk:routes:rule"]
	desk_action(x,foot-51.,wide*.415,where[0],where[1],"go",4)
	var next_label="已安置" if settled else "预算已通过" if funded else "提交议会讨论" if budget else "核准这项安排"
	button(x+wide*.5,foot-51.,wide*.5,46.,next_label,"fund:"+selected,1,"law",help,item.why!="" or s.ended,18)

func heat_and_grid():
	var c=g.c
	var width=bw*.53
	var x=bx+width+55.
	var half=bw-width-55.
	desk_heading(bx,by,width,"北站气象记录","七天预报" if g.researched("F1") else "试制气象站后查看七天")
	var days=7 if g.researched("F1") else 2
	var here=R.OPEN+mini(int(s.time/R.DAILY),int(D.END/2)-1)*R.DAILY
	var wide=width/7.
	for j in 7:
		var yy=by+64.
		var xx=bx+j*wide
		var temp=here+1440*j
		var display=j<days and temp<R.OPEN+D.END*720
		var event=R.season(temp)
		var rect=Rect2(xx+2.,yy,wide-6.,126.)
		metal(rect,Color("322b27") if j==0 else NIGHT if display else Color("171b2180"),BRASS if j==0 else SEAM,3.)
		mid(xx,yy+26.,wide-4.,("今天" if not j else D.SEASONS[event.q]+" "+str(event.day)+" 日" if display else "—"),15,PAPER if display else MUTE,sans_bold)
		if display:
			mid(xx,yy+66.,wide-4.,R.format_change(roundi(g.temp_at(temp+420)))+"°",21,HONEY,numbers)
			mid(xx,yy+102.,wide-4.,R.format_change(roundi(g.temp_at(temp+1110)))+"°",21,FROST,numbers)
		else:mid(xx,yy+81.,wide-4.,"?",23,EDGE,numbers)
	desk_heading(bx,by+223.,width,"管网和用煤","现有 %d 处热源"%g.sources.size())
	desk_line(bx,by+307.,width,"暖屋及总人口","%d / %d 人"%[g.warm_count,s.population],HONEY if g.warm_count==s.population else DANGER)
	desk_line(bx,by+348.,width,"暖券已发 / 需要","%d / %d 张"%[g.thermal_served,g.thermal_load])
	desk_line(bx,by+389.,width,"炉房每小时消耗","%d 筐煤"%g.burn)
	desk_line(bx,by+430.,width,"换热储库",g.storage_summary())
	var low=g.need_heat_beyond()
	var note=low[1] if low.size() else g.heat_estimate()
	prose(bx,by+488.,width,note,17,ASH,26.,3)
	desk_action(bx,foot-46.,width*.47,"分配暖券","desk:warmth","heat",1)
	desk_action(bx+width*.50,foot-46.,width*.5,"查看采煤和储备","goods:coal","coal",4)
	desk_heading(x,by,half,"送电顺序","占用 %d / %d 路"%[g.running_power.size(),g.instant_power])
	var rows=c.lines_on.duplicate()
	if not rows.size():rows=["pump","geo","glass","mill","lab"] if g.statute("L07")!=2 else ["geo","mill","glass","pump","lab"]
	for j in rows.size():
		var id=rows[j]
		var top=by+68.+j*78.
		var live=g.running_power.has(id)
		var how="送电中" if live else "未通电"
		var needs={"pump":"A1","geo":"A6","glass":"D4","mill":"B2","lab":"F5"}[id]
		if not g.count_kind(id):how="尚未建造"
		elif not g.researched(needs):how="等"+D.TECH[needs][0]
		text(x+4.,top+25.,"%02d"%(j+1),20,GOLD,49.,0,numbers)
		text(x+53.,top+26.,R.SPECS[id][0],18,IVORY,201.,0,sans_bold)
		text(x+53.,top+52.,how,15,FROST if live else MUTE,339.)
		button(x+half-144.,top+9.,141.,39.,"优先供电" if j else "排在第一","grid_first:"+id,4,"power","把这一条回路排到最前面。",not j or s.ended,15)
		line(x,top+66.,x+half,top+66.,SEAM)
	prose(x,by+499.,half,"机修厂的旧机组能带一路电。热电站至少需要两人和煤。断电后要给水泵补人手。",16,ASH,24.,3)
	desk_action(x,foot-46.,half*.48,"检查人手","staff","people",4)
	desk_action(x+half*.5,foot-46.,half*.50,"查看热电联供","desk:study:A2","science")

func report_title(index:String)->String:
	return {"records":"决定和回信","trains":"北站回执","winters":"历年冬天","journeys":"考察归来","supply":"交班账目"}[index]

# Rebuild the index only for a different save or a newly closed watch.
# The annual packed arrays stay in the save. Only page rows become UI text.
var indexed_country={}
var indexed_through=-1
var winter_notes={}
var bad_watches=[]
func index_watches():
	var c=g.c
	if is_same(indexed_country,c) and indexed_through==c.shift:return
	indexed_country=c
	indexed_through=c.shift
	winter_notes={}
	bad_watches=[]
	for i in c.get("counts",[]).size():
		var entries=c.counts[i]
		var lowest=-1
		var peak=0
		var at_risk=1
		var issues=0
		for j in mini(730,int(entries.size()/10)):
			var short_now=entries[j*10+6]
			if short_now<=0:continue
			var step=i*730+j
			if step>=c.shift:break
			bad_watches.append(step)
			if j<366 or j>=546:continue
			issues+=1
			var pop=maxi(1,entries[j*10+7])
			if short_now*at_risk>peak*pop:
				lowest=step
				peak=short_now
				at_risk=pop
		if issues:winter_notes[i+1]={"index":lowest,"total":issues,"miss":peak,"population":at_risk}
	bad_watches.reverse()

func watch_receipt(step:int)->Dictionary:
	var c=g.c
	if step<0 or step>=c.shift or int(step/730)>=c.get("counts",[]).size():return {}
	var report=c.counts[int(step/730)]
	var base=step%730*10
	if base+9>=report.size():return {}
	var stocks=[]
	for j in 6:
		var k=R.ASSETS[j]
		stocks.append(R.NAMES[k]+" %d "%report[base+j]+R.UNITS[k])
	var gap=int(report[base+6])
	var people=int(report[base+7])
	var title=("白班" if step%2==0 else "夜班")+("    %d 人缺过供给"%gap if gap else "    %d 人供给齐全"%people)
	var detail=g.watch_gap_text(step,gap)
	detail+="交班时，全镇 %d 人，%d 人住得暖，%d 人生病。\n班末库存有"%[people,report[base+8],report[base+9]]+"、".join(stocks)+"。"
	if step>=D.REVIEW:detail+="春末交接第 %d 班。"%(step-D.REVIEW+1)
	return {"date":R.OPEN+step*720,"title":title,"text":detail,"art":"works","place":"station","step":step,"gap":gap}

func winter_receipt(cold:Array)->Dictionary:
	index_watches()
	var end_shift=(cold[0]-1)*730+546
	var worst=winter_notes.get(cold[0],{})
	var note="冬末镇里有 %d 人。"%cold[3]
	if worst:
		note+="这一冬有 %d 班缺过供给。最难的是%s班，%d 人里有 %d 人全班都领齐了。"%[worst.total,D.date(worst.index),worst.population,worst.population-worst.miss]
		note+=g.watch_gap_text(worst.index,worst.miss)
	elif int(cold[1])==100:note+="整个冬天，水、口粮和暖屋一直够用。"
	else:note+="最难的一班保障了 %d%% 的居民。"%cold[1]
	note+=g.winter_roll(cold)
	var subject="第 %d 年    最低 %d °C    保障 %d%%"%[cold[0],cold[2],cold[1]]
	return {"date":R.OPEN+end_shift*720,"title":subject,"text":note,"art":"storm","place":"station","focus_watch":worst.get("index",end_shift-1),"missed":worst.get("total",0),"resettled":cold[4]+cold[5],"research":cold[6]}

func filter_notes(section:String)->Array:
	var c=g.c
	if section=="all":return c.log
	var matches=[]
	for row in c.log:
		var art=row.art
		if section=="vote" and art in ["decree","meeting","representatives","petitioners"]:matches.append(row)
		if section=="rail" and art in ["railfolk","departure","tickets","forecourt"]:matches.append(row)
		if section=="work" and art in ["specialists","blackboard","works","harvest","coalbench","stoker","field"]:matches.append(row)
		if section=="public" and (row.place in A.POST or art in ["handover","under","vigil"]):matches.append(row)
	return matches

func ledger_rows(section:String,subset:="all")->Array:
	var c=g.c
	var rows=[]
	match section:
		"records":return filter_notes(subset)
		"trains":
			for i in range(c.departed.size()-1,-1,-1):
				var car=c.departed[i]
				var name="十六号城" if car[2]=="early" else A.name_of(car[2])
				var note="停收前的普通名额，不计入新协议人数。" if car[2]=="early" else "联合协议名额。接待站已收到这一批的落户登记。"
				if car.size()>7 and car[7]:note="当地公所核准的名额，已办完登记。"
				if car.size()>6:
					note+=" "+D.date(car[6])+"班发车。"
					if car[3]=="home":note+=g.passengers_text(car[4],R.OPEN+int(car[6])*720)
				rows.append({"date":car[0],"title":A.name_of(car[3])+"  至  "+name,"text":"第 %d 号回执    共 %d 人。"%[car[1],car[5]]+note,"art":"tickets","place":"station"})
		"journeys":
			for i in range(c.returns.size()-1,-1,-1):
				var trip=c.returns[i]
				rows.append({"date":trip[0],"title":A.name_of(trip[1]),"text":"离镇时领走 "+R.bill(trip[6])+"。往返用时 "+R.span(trip[0]-trip[5])+"。返程带回 "+R.bill(trip[3])+"。"+("另接回 %d 人。"%trip[4] if trip[4]>0 else ""),"art":A.SITES[trip[1]][9],"place":trip[1]})
		"winters":
			for i in range(c.winters.size()-1,-1,-1):
				rows.append(winter_receipt(c.winters[i]))
	return rows

func receipt_key(row:Dictionary)->String:
	return str(row.no) if row.has("no") else str(row.date)+"-"+str(row.title).sha256_text().left(12)

func legacy_accounts():
	var c=g.c
	var x=bx
	var y=by
	var area=bw*.575
	var right_x=x+area+45.
	var scope=bw-area-45.
	var pick=a.archive_panel
	for i in 5:
		var k=["records","journeys","trains","winters","supply"][i]
		pill(x+i*(area/5.),y,area/5.-7.,42.,"folio:"+k,report_title(k),k==pick,"",false,16)
	var filters=[]
	if pick=="records":filters=[["all","全部"],["vote","议会与请愿"],["rail","车票与货运"],["work","工程与科研"],["public","外镇与公所"]]
	if pick=="supply":
		index_watches()
		filters=[["all","逐班"],["recent","近 30 天"],["winter","最近一冬"],["gap","缺供记录"],["review","最后 60 班"]]
	var sub=a.record_filter
	var number=7
	if filters:
		number=6
		var span=area/filters.size()
		for j in filters.size():
			var slot=filters[j]
			pill(x+j*span,y+54.,span-7.,35.,"record_filter:"+slot[0],slot[1],sub==slot[0],"",false,15)
		y+=53.
	var rows=ledger_rows(pick,sub)
	var total=rows.size()
	var last=c.shift-1
	if pick=="supply":
		total=c.shift
		if sub=="gap":total=bad_watches.size()
		elif sub=="review":total=maxi(0,c.shift-D.REVIEW)
		elif sub=="recent":total=mini(60,c.shift)
		elif sub=="winter":
			var yr=floori((last-366)/730.)
			last=mini(last,yr*730+545)
			total=maxi(0,last-(yr*730+366)+1) if yr>=0 else 0
	# Rows are newest first. Track a selected shift/receipt, never a distance
	# from the front that changes when another watch closes.
	var anchored=-1
	if pick=="supply" and a.pinned_watch>=0:
		anchored=bad_watches.find(a.pinned_watch) if sub=="gap" else last-a.pinned_watch
	elif pick!="supply" and a.pinned_receipt:
		anchored=rows.find_custom(func(row):return receipt_key(row)==a.pinned_receipt)
	if anchored>=0 and anchored<total:
		a.index_page=int(anchored/number)
		a.record_step=anchored%number
	var pages=maxi(1,ceili(float(total)/number))
	a.index_page=clampi(a.index_page,0,pages-1)
	var index=a.index_page*number
	a.record_step=clampi(a.record_step,0,maxi(0,mini(number,total-index)-1))
	if not total:
		var blank={"records":"这里还没有这一类来信或决定。","journeys":"考察队回到北站以后，才有来回的用时和货单。","trains":"列车抵达，接待站签过字，落户回执才会送到这里。","winters":"等第一场冬天过去，北站会把最难的一班标出来。","supply":"第一班还没结束。早晚 6 点交班，这里会留下这一班的供给和库存。"}[pick]
		if pick=="supply":
			if sub=="gap":blank="记过账的班次里，还没发生过缺水、缺粮或暖屋不足。"
			if sub=="winter":blank="第一次入冬以后，这里会逐班记下储备和供给。"
			if sub=="review":
				blank="战役在春末交接前就结束了。选择「逐班」可以查看离任前的账目。" if s.ended else "第 20 年春 63 日早班开始核对，共 60 班。"
				if not s.ended and c.shift>=D.REVIEW:blank="交接刚开始。今晚 6 点会记下第一班的供给和人员。"
		prose(x,y+151.,area,blank,18,MUTE,27,3)
	var record={}
	for i in mini(number,total-index):
		var row={}
		if pick=="supply":
			var step=bad_watches[index+i] if sub=="gap" else last-index-i
			row=watch_receipt(step)
			if row.is_empty():continue
		else:row=rows[index+i]
		var selected=i==a.record_step
		var cmd="bind_at:"+str(i)+":"+(str(row.step) if pick=="supply" else receipt_key(row))
		var rect=Rect2(x,y+61.+i*70.,area-4.,62.)
		metal(rect,Color("443426") if selected else Color("212833") if hover==cmd else NIGHT,BRASS if selected else SEAM,4.)
		text(x+19.,rect.position.y+37.,R.date(row.date),16,APRICOT,189.,0,sans_bold)
		text(x+217.,rect.position.y+37.,clip_str(row.title,area-289.,18,serif_bold),18,IVORY,area-266.,0,serif_bold)
		icon("go",rect.end.x-25.,rect.position.y+31.,19.,BRASS)
		hit(rect,cmd,row.title)
		if selected:record=row
	button(x,foot-47.,101.,40.,"较新","book_scroll:-1",4,"back","",a.index_page==0,15)
	button(x+area-103.,foot-47.,98.,40.,"较早","book_scroll:1",4,"go","",a.index_page>=pages-1,15)
	mid(x+109.,foot-20.,area-222.,"%d  /  %d"%[a.index_page+1,pages],16,ASH,numbers)
	if record.size():
		leaf("binder_detail","read/"+pick+"/"+sub+"/"+(str(record.step) if pick=="supply" else receipt_key(record)),8,"page",Vector2(right_x,by))
		paper_photo(Rect2(right_x,by,scope,192.),record.art)
		text(right_x+15.,by+168.,R.date(record.date),17,GOLD,scope-20.,0,sans_bold)
		text(right_x,by+246.,clip_str(record.title,scope,23,serif_bold),23,IVORY,scope,0,serif_bold)
		prose(right_x,by+284.,scope,record.text,17,PAPER,25,8)
	else:paper_photo(Rect2(right_x,by,scope,250.),"archive")
	if pick=="winters" and record:
		desk_line(right_x,foot-122.,scope,"截至当年冬末试制","%d 项技术"%record.research)
		desk_line(right_x,foot-84.,scope,"累计迁入地下城","%d 人"%record.resettled,HONEY)
		desk_action(right_x,foot-47.,scope,"查最难一班的账" if record.missed else "看冬末最后一班","watch_at:"+str(record.focus_watch),"book")
		return
	if pick=="supply":
		desk_line(right_x,foot-122.,scope,"历年缺过供给","%d / %d 班"%[bad_watches.size(),c.shift])
		desk_line(right_x,foot-84.,scope,"春末交接已核对","%d / 60 班"%c.review,HONEY)
	elif pick=="records" and sub=="public":
		var districts=g.district_roll()
		var residents=0
		for item in districts:residents+=item[1]
		desk_line(right_x,foot-122.,scope,"已完成管辖交接","%d 处"%districts.size())
		desk_line(right_x,foot-84.,scope,"当地在册居民","%d 人"%residents,HONEY)
	else:
		desk_line(right_x,foot-122.,scope,"普通车次落户","%d 人"%c.early)
		desk_line(right_x,foot-84.,scope,"停收后落户","%d 人"%c.moved,HONEY)
	if record.get("place","") in A.SITES and record.place!="station":desk_action(right_x,foot-47.,scope,"去"+A.name_of(record.place),"region:"+record.place,"mark")
	else:desk_action(right_x,foot-47.,scope,"查看"+("交接结果" if s.ended else "当前目标"),"desk:results" if s.ended else "desk:routes","flag")

func handover_book():
	var c=g.c
	var report=g.handover_report()
	var score=c.report if s.ended and c.report else g.scorecard()
	var groups=report.places
	var right_edge=bx+bw
	var timing="第 20 年春 63 日早班开始，连续交接 60 班"
	if c.shift>=D.REVIEW:timing="已核对 %d / 60 班"%c.review
	if c.get("audit_gap",false) and c.flags.has("watch_fault"):
		timing+="    "+D.date(c.flags.watch_fault[0])+"班出现缺岗"
	desk_heading(bx,by,bw,"全镇交接总表",timing,APRICOT if c.get("audit_gap",false) else HONEY)
	var lead="受托 %d 人，至少要让 %d 人一直住得暖、有饭吃、有水喝。"%[score.u,score.limit]
	if s.ended and c.review>0:lead="最后 %d 班，%d 人全程得到保障。受托 %d 人，最低要求 %d 人。"%[c.review,score.g,score.u,score.limit]
	elif s.ended:lead="离任时受托 %d 人。战役在春末核对前结束，没有最后 60 班的记录。"%score.u
	text(bx,by+79.,lead,18,PAPER,bw-404.,0,sans_bold)
	desk_action(right_edge-377.,by+54.,175.,"查接班人","desk:mentors","people",4)
	desk_action(right_edge-191.,by+54.,191.,"查最后 60 班","desk:records:review","book",2)
	var watch=g.duty_summary()
	for j in 4:
		var item=watch[j]
		var width=bw*.25
		var r=Rect2(bx+j*width,by+106.,width-5.,51.)
		metal(r,NIGHT,SEAM,4.)
		text(r.position.x+13.,r.position.y+33.,item[0],17,ASH,66.)
		right(r.end.x-13.,r.position.y+33.,width-88.,item[1],17,HONEY if item[2] else DANGER,sans_bold)
	var title="公所收支    ·    已交接 %d 处，共 %d 人"%[report.held,report.residents]
	text(bx,by+196.,title,19,IVORY,bw*.5,0,serif_bold)
	var winter="每年入冬由北站拨 "+R.bill(report.dues) if report.dues else "首批物资到站后，公所开始交接"
	right(right_edge,by+196.,bw*.53,winter,16,GOLD,sans_bold)
	var y=by+219.
	if groups.is_empty():
		paper_photo(Rect2(bx,y,bw*.33,220.),"handover")
		var start=bx+bw*.33+35.
		prose(start,y+38.,bw*.62,"回风镇还没有接管外地公所。这里照常核对北站、供水、口粮和供热四个岗位。无论选择哪条路，每班都得有人值守，通电的自动水泵可以替人。",19,PAPER,31,4)
		prose(start,y+175.,bw*.62,"接管一座地下城或两个地表聚落，送到首批物资，再守完最后 60 班。接管地区原有居民中，至少四分之三要得到连续保障。",17,ASH,27,4)
	else:
		var edges=[.0,.132,.210,.324,.422,.507,.654,.770,.910,1.]
		var headings=["公所","在册","昨产 / 配发","库存","缺供","运送与检修","越冬用料","当地应急粮","争议"]
		for j in headings.size():
			mid(bx+bw*edges[j],y+21.,(edges[j+1]-edges[j])*bw,headings[j],15,ASH,sans_bold)
		var per=5
		var pages=ceili(groups.size()/float(per))
		a.index_page=clampi(a.index_page,0,pages-1)
		var offset=per*a.index_page
		for j in mini(per,groups.size()-offset):
			var row=groups[offset+j]
			var rect=Rect2(bx,y+33.+j*52.,bw,47.)
			var tint=DANGER if row.warn else HONEY
			metal(rect,Color("323340") if hover==row.route else NIGHT,BRASS if hover==row.route else SEAM,4.)
			var cols=[row.place,"%d 人"%row.population,"%d / %d"%[row.yielded,row.served],"%d 份"%row.stock,"%d 人"%row.missing if row.missing else "齐全",row.state,row.paid,row.depot,"%d / 8"%row.unrest]
			for k in cols.size():
				var width=bw*(edges[k+1]-edges[k])
				var color=tint if k in [0,5] else DANGER if (k==4 and row.missing or k==8 and row.unrest>=3 or k==6 and row.paid=="欠付") else PAPER
				mid(bx+edges[k]*bw,rect.position.y+30.,width,cols[k],16,color,sans_bold if k==0 else SANS)
			var note=row.note.trim_suffix("。")+"。入冬用料为"+R.bill(row.due)+"。点开"+row.place+"查看详情。"
			hit(rect,row.route,note)
		var guide="点一行查看当地公所。产量、配发和库存按口粮份数计。"
		var moved=0
		for item in groups:
			var t=c.towns[item.key]
			if t.rule and t.handover:moved+=t.get("by_office",0)
		if moved:guide="在册 %d 人里，已有 %d 人凭公所名额从回风镇迁来。点一行查当地收支。"%[report.residents,moved]
		if report.problems:guide="有 %d 处需要留意。点公所查看供给、检修或移交进度。"%report.problems
		text(bx,foot-90.,guide,16,ASH,bw-263.)
		if pages>1:
			button(right_edge-192.,foot-116.,53.,37.,"","book_scroll:-1",4,"back","上页",a.index_page==0)
			mid(right_edge-136.,foot-90.,76.,"%d / %d"%[a.index_page+1,pages],16,ASH,numbers)
			button(right_edge-53.,foot-116.,53.,37.,"","book_scroll:1",4,"go","下页",a.index_page==pages-1)
	line(bx,foot-71.,right_edge,foot-71.,SEAM)
	desk_action(bx,foot-51.,170.,"回到目标","desk:routes","back",4)
	var end_note="原名册 %d 人，至少 %d 人要持续得到保障。"%[score.annex,ceili(.75*score.annex)] if score.annex else "北站、温室、供水和供热都需要接班人。"
	text(bx+198.,foot-24.,end_note,16,HONEY,bw-402.)
	desk_action(right_edge-195.,foot-51.,195.,"核对供热与用煤","desk:power","heat",2)

func curtain_call():
	var c=g.c
	var final=c.report if c.report.size() else g.scorecard()
	var left=bw*.516
	var x=bx+left+53.
	var wide=bw-left-53.
	var many=c.winters.size()
	var win=final.wins
	var title="、".join(win) if win.size() else "回风镇的最后一页"
	paper_photo(Rect2(bx,by,left,186.),"thaw" if win.size() else "empty")
	text(bx+22.,by+151.,title,28,IVORY,left-49.,0,serif_bold)
	prose(bx,by+221.,left,g.closing_note(final) if win else s.get("reason","还没有走到春末。"),17,PAPER,25,5)
	desk_heading(bx,by+331.,left,"每个冬天","最难一班的保障率（%）    点年份查账")
	var step=left/maxi(1,many)
	for i in many:
		var rec=c.winters[i]
		var px0=bx+step*i
		var hh=92.*rec[1]/100.
		var severity=clampf((-rec[2]-10.)/40.,0.,1.)
		var tone=HONEY.lerp(FROST,severity)
		text(px0+1.,by+397.,str(rec[1]),13,tone,step-2.,1,numbers)
		fill(px0+3.,by+506.-hh,step-6.,maxf(1.,hh),tone)
		mid(px0,by+531.,step,str(i+1),14,ASH,numbers)
		hit(Rect2(px0,by+382.,step,151.),"winter_page:"+str(many-i-1),"第 %d 年，谷地最低 %d °C，最低保障 %d%%。"%[rec[0],rec[2],rec[1]])
	var column=(left-24.)/3.
	desk_action(bx,foot-48.,column,"交接总表","desk:handover","people",2)
	desk_action(bx+column+12.,foot-48.,column,"冬季记录","folio_ending:winters","book",4)
	desk_action(bx+2.*column+24.,foot-48.,column,"决定和来信","desk:records","letter",4)
	desk_heading(x,by,wide,"交接核对","保障 %d / %d 人"%[final.g,final.u])
	var account=g.result_notes(final)
	var lines=[["共同条件",final.common,account[0]],["地表城市",final.flags[0],account[1]],["共同安置",final.flags[1],account[2]],["管辖权",final.flags[2],account[3]]]
	for i in lines.size():
		var row=lines[i]
		var y=by+80.+i*103.
		text(x,y,row[0],18,IVORY,229.,0,serif_bold)
		right(x+wide,y,216.,("已通过" if final.common or i==0 else "单项达标") if row[1] else "未达到",16,HONEY if row[1] else GREY,sans_bold)
		prose(x,y+32.,wide,row[2],16,ASH,22,3)
		line(x,y+83.,x+wide,y+83.,SEAM)
	var closing="撤离列车开走时，回风镇留下 108 人。后来有 %d 人迁来，%d 人出生。"%[c.joined,c.births]
	if c.dead:closing+="有 %d 人自然离世。"%c.dead
	closing+="最后一班，镇里有 %d 人。"%g.last_town_count() if c.shift>=D.END else "离任时镇里有 %d 人。"%s.population
	prose(x,by+508.,wide,closing,16,ASH,24,3)
	desk_action(x,foot-48.,wide*.44,"回到原来的北站","city","back",1)
	desk_action(x+wide*.47,foot-48.,wide*.255,"读取存档","load_menu","save",4)
	desk_action(x+wide*.745,foot-48.,wide*.255,"主菜单","return_title","menu",4)

func operations():
	desk_board()
	match a.desk:
		"routes":campaign_routes()
		"handover":handover_book()
		"study":tech_lab()
		"hiring":faculty()
		"warmth":heating_book()
		"debate":on_the_floor()
		"mentors":professions()
		"vote":assembly()
		"plans":capital()
		"power":heat_and_grid()
		"records":legacy_accounts()
		"results":curtain_call()

func heating_book():
	var room=391.
	var x=bx+room+41.
	var span=bw-room-41.
	var rows=g.heat_clients()
	var shortage=g.thermal_gap
	var spare=g.thermal_room-g.thermal_served
	var per=8
	var pages=maxi(1,ceili(float(rows.size())/per))
	a.index_page=clampi(a.index_page,0,pages-1)
	var offset=a.index_page*per
	desk_heading(bx,by,room,"本班供热","白班" if g.is_day() else "夜班")
	var area=Rect2(bx,by+59.,room,142.)
	paper_photo(area,"stoker")
	text(bx+19.,by+112.,"热源可发  %d 张"%g.thermal_room,18,IVORY,room-41.,0,sans_bold)
	text(bx+19.,by+160.,"已送达  %d / %d 张"%[g.thermal_served,g.thermal_load],24,HONEY,room-41.,0,serif_bold)
	bar(bx+17.,by+180.,room-34.,g.thermal_served/float(maxi(1,g.thermal_load)),HONEY,5.)
	desk_line(bx,by+239.,room,"还缺暖券","%d 张"%shortage,DANGER if shortage else FROST)
	desk_line(bx,by+275.,room,"未分配的余热","%d 张"%spare)
	desk_line(bx,by+311.,room,"因管路不通而缺的暖券","%d 张"%g.unconnected)
	desk_line(bx,by+347.,room,"另有居民没有床位","%d 人"%maxi(s.population-g.beds,0))
	var who="温室、救护所、住宅" if g.statute("L02")==2 else "住宅、救护所、温室"
	var explanation="只算已安顿的人和用热设施。每人每班 1 张，温室和救护所各 6 张。低于零下 20 度，每处热源能发的暖券会减少。"
	prose(bx,by+397.,room,explanation,17,PAPER,25,3)
	prose(bx,by+481.,room,"手动指定的地方先领，超出本区余量就按表中顺序发。其余按"+who+"的顺序自动分配。换班后保留设置。",16,ASH,23,4)
	desk_action(bx,foot-45.,184.,"看暖管走向","layer:heat","heat",1)
	desk_action(bx+194.,foot-45.,room-194.,"查供电和用煤","desk:power","power",4)
	desk_heading(x,by,span,"分配暖券","同一段管网内才能调拨    ·    选择建筑可在地图定位")
	var titles=["领用地点","实收 / 需要","供热情况","每班配额"]
	for i in 4:text(x+[11.,188.,343.,517.][i],by+78.,titles[i],15,ASH,160.,0,sans_bold)
	leaf("binder_detail","warm/"+str(offset),8,"page",Vector2(x,by))
	for j in mini(per,rows.size()-offset):
		var b=rows[j+offset]
		var y=by+96.+j*56.
		var id=b.id
		var focus=id==a.archive_focus
		var okay=b.heat_sent==b.heat_need
		var tone=STEAM if okay else DANGER
		var cap=R.CAPACITY.get(b.kind,6)
		if j%2==0 or focus:fill(x,y,span,51.,Color("493a2fea") if focus else Color("1a2029eb"))
		var label=g.heat_title(id)
		type_mark(R.SPECS[b.kind][1],Vector2(x+22.,y+25.),11.2,tone)
		text(x+42.,y+32.,label,16,IVORY,138.,0,sans_bold)
		hit(Rect2(x,y,172.,51.),"select:"+id,"查看"+label+"，检查接头和在岗人手。")
		text(x+189.,y+24.,"%d / %d"%[b.heat_sent,b.heat_need] if b.heat_need else "—",17,tone,115.,0,numbers)
		bar(x+189.,y+35.,115.,b.heat_sent/float(maxi(1,b.heat_need)),tone,3.)
		text(x+344.,y+32.,g.heat_reason(b),16,tone,143.)
		var minus=b.vouchers==0 or (b.vouchers<0 and not b.heat_need)
		var plus=b.vouchers==cap or (b.vouchers<0 and b.heat_sent==cap)
		var cmd="warm:"+id+":"
		var p=x+485.
		for n in [-6,-1,1,6]:
			var tag=("+" if n>0 else "−")+str(abs(n))
			button(p,y+6.,52.,38.,tag,cmd+str(n),4,"","调整每班预留的张数。手动指定后优先发放。",s.ended or (minus if n<0 else plus),16)
			p+=57.
			if n==-1:
				mid(p-4.,y+32.,88.,"自动" if b.vouchers<0 else "%d 张"%b.vouchers,16,ASH if b.vouchers<0 else HONEY,sans_bold)
				p+=83.
		var reserve=b.vouchers<0
		button(x+span-129.,y+6.,119.,38.,"优先领足" if reserve else "恢复自动",cmd+(str(cap) if reserve else "0"),4,"","优先领满这里所需的暖券。用热仍受本区热源和管道限制。" if reserve else "交还手动配额，按全镇的顺序领用。",s.ended or (reserve and not b.heat_need),15)
	var low=foot-45.
	button(x,low,44.,40.,"","book_scroll:-1",4,"back","上一页",offset<=0)
	mid(x+55.,low+26.,88.,"%d / %d"%[a.index_page+1,pages],16,GOLD,numbers)
	button(x+153.,low,44.,40.,"","book_scroll:1",4,"go","下一页",a.index_page>=pages-1)
	var tip="管道断开，热量就送不到。先把蓝色接头连上。"
	if not g.unconnected:tip="检查手动配额，并确认余热和缺热的房子在同一管网。" if shortage and spare else "给炉房增派人手，或在缺热的街区建小锅炉房。" if shortage else "本班供热充足。降温时，炉房能发的暖券会减少。"
	text(x+220.,low+26.,tip,16,ASH,span-432.)
	button(x+span-196.,low,196.,40.,"全镇自动分配","auto_heat",2,"heat","撤销全部手动配额。",s.ended or rows.all(func(b):return b.vouchers<0),16)

func faculty():
	var roll=g.roll_summary()
	var sites=s.buildings.values().filter(func(b):return b.kind=="lab")
	var page_size=5
	var pages=maxi(1,ceili(float(sites.size())/page_size))
	a.index_page=clampi(a.index_page,0,pages-1)
	var start=a.index_page*page_size
	var wide=742.
	var x=bx+wide+42.
	var remain=bw-wide-42.
	desk_heading(bx,by,wide,"科研站招募","工程师 %d 人    ·    受聘 %d 人    ·    当前到岗 %d 人"%[roll.engineer,roll.hired,g.working_kind("lab")])
	text(bx,by+80.,g.research_summary(),18,HONEY,wide,0,sans_bold)
	prose(bx,by+115.,wide,"每座站白班、夜班各聘一名工程师。受聘后不再补普通岗位。只雇白班，入夜就停研。多座站合力研究同一项，前四座的总速度依次为 100%、150%、175%、187.5%。",16,ASH,23,3)
	var slot_y=by+174.
	if sites.is_empty():
		var spot=Rect2(bx,slot_y,wide,271.)
		paper_photo(spot,"blackboard")
		text(bx+24.,spot.end.y-63.,"科研站还没建起来",23,IVORY,wide-44.,0,serif_bold)
		text(bx+24.,spot.end.y-27.,"需要 "+R.bill(g.price_of("lab"))+"。"+g.grade("lab"),16,IVORY,wide-44.)
	else:
		for j in mini(page_size,sites.size()-start):
			var b=sites[j+start]
			var y=slot_y+65.*j
			var area=Rect2(bx,y,wide,58.)
			metal(area,Color("352e27e8") if b.id==a.archive_focus else NIGHT,BRASS if b.id==a.archive_focus else SEAM,4.)
			text(bx+13.,y+35.,"科研站 %02d"%(j+start+1),18,IVORY,128.,0,sans_bold)
			text(bx+151.,y+35.,g.lab_status(b.id),16,FROST if g.arrived(b.id) else HONEY,92.)
			for n in 2:
				var hired=g.lab_contract(b.id,n==0)
				var free=not g.eligible_hire(n==0).is_empty()
				var duty="白班" if not n else "夜班"
				var message=duty+"已聘任。点击可调回普通工班，课题进度会保留。" if hired else g.available_engineers(n==0)
				button(bx+249.+n*179.,y+9.,168.,39.,duty+("已聘 · 调回" if hired else "  招募" if free else "  暂缺"),"appoint:"+b.id+(":day" if not n else ":night"),4 if hired else 2,"",message,s.ended or (not hired and not free),16)
			button(bx+612.,y+9.,115.,39.,"定位","select:"+b.id,4,"mark","查看这座科研站。",false,15)
		if pages>1:
			button(bx,foot-105.,45.,38.,"","book_scroll:-1",4,"back","上一页",a.index_page==0)
			mid(bx+47.,foot-80.,100.,"%d / %d"%[a.index_page+1,pages],16,GOLD,numbers)
			button(bx+148.,foot-105.,45.,38.,"","book_scroll:1",4,"go","下一页",a.index_page+1==pages)
	button(bx,foot-46.,216.,43.,"建科研站","place:lab",2,"science",g.grade("lab"),g.grade("lab")!="" or s.ended,16)
	desk_action(bx+231.,foot-46.,239.,"安排研究顺序","desk:study","book",1)
	desk_action(bx+485.,foot-46.,wide-485.,"专业导师与接班","desk:mentors","people",4)
	desk_heading(x,by,remain,"培养人才","在读 %d / %d    ·    满 16 岁的学生 %d 人"%[g.c.classroom.size(),g.course_seats(),roll.senior])
	var accelerated=g.statute("L04")==1 and g.c.stipend>0
	for j in 3:
		var id=g.COURSES.keys()[j]
		var spec=g.COURSES[id]
		var y=by+69.+j*123.
		var why=g.course_issue(id)
		var what="工人暂离岗位" if id=="leave" else "满 16 岁的学生"
		text(x,y+19.,spec[0],19,IVORY,remain-177.,0,serif_bold)
		var days=spec[2]*(.75 if accelerated else 1.)
		text(x,y+49.,what+"，学满 %s 天成为%s。"%[str(int(days)) if is_equal_approx(days,roundf(days)) else str(days),R.ROLES[spec[1]]],16,PAPER,remain-162.)
		text(x,y+82.,why if why else "需拨出 "+R.bill(spec[3])+"。",15,ASH if why else HONEY,remain-10.)
		button(x+remain-141.,y+2.,141.,43.,"查看法案" if id=="leave" and g.statute("L04")!=2 else "报 1 人","desk:vote:L04" if id=="leave" and g.statute("L04")!=2 else "course:"+id,2 if not why else 4,"",why if why else "每次招收 1 人，按报名先后开课。",s.ended or (not why.is_empty() and (id!="leave" or g.statute("L04")==2)),16)
		line(x,y+104.,x+remain,y+104.,SEAM)
	var tickets=g.c.classroom.values()
	var pos=by+445.
	var last=maxi(0,ceili(tickets.size()/3.)-1)
	a.course_page=mini(last,a.course_page)
	text(x,pos+20.,"学员进度",19,HONEY,220.,0,serif_bold)
	if last:
		button(x+remain-115.,pos-8.,46.,36.,"","attendees:-1",4,"back","前一页",not a.course_page)
		button(x+remain-55.,pos-8.,46.,36.,"","attendees:1",4,"go","后一页",a.course_page>=last)
	if tickets.is_empty():prose(x,pos+64.,remain,"研究员每人可带两名学员。课程按值班时长折算，日夜两班都有人才算满一天。12 岁起入学，未进修的学生满 18 岁后入厂。",16,ASH,24,4)
	for j in mini(3,tickets.size()-a.course_page*3):
		var row=tickets[j+a.course_page*3]
		var rate=float(row.done)/(3*g.course_time(row.course))
		var y=pos+66.+j*43.
		text(x,y,g.COURSES[row.course][0],16,PAPER,205.)
		bar(x+204.,y-10.,remain-315.,rate,GOLD,5.)
		right(x+remain,y,101.,"%.1f%%"%(100.*rate),16,HONEY,numbers)
