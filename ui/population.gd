extends RefCounted
const D=preload("res://data/catalog.gd")
const W=preload("res://data/wording.gd")
var brief={}
var pivot=""
var order={}
var case_size=5
var sample=0

func reset():
	pivot=""
	case_size=5
	sample=0
	order={}
	brief={}

func sync(v):
	var s=v.s
	var key="%d-%d-%d-%s-%d"%[s.serial,s.turn,s.live.minute,v.choice,sample]
	if key==pivot:return
	pivot=key
	brief=v.game.district_brief()
	var count=mini(240,s.right)
	if v.choice=="pilot":count=clampi(mini(s.services.pilot_ready-s.services.pilot_used,v.game.quota_data().free),0,24)
	elif sample==1:count=mini(80,s.right)
	order=v.game.passenger_preview(count)
	order["limit"]=count

func overview(v):
	var s=v.s
	if v.lesson:
		practice(v)
		return
	sync(v)
	var location="回风镇   /   镇上还有 "+W.digits(s.resident_total)+" 人" if s.in_transit+s.underground else "回风镇   /   三条街共住着 "+W.digits(s.resident_total)+" 人"
	if s.in_transit:location+="，"+W.digits(s.in_transit)+" 人在路上"
	if s.underground:location+="，"+W.digits(s.underground)+" 人已在地下落户"
	var b=v.folio("全镇人口",location,"people",1240.,770.)
	v.tabs(b.position.x,b.position.y,b.size.x,["三条街","人手与医疗","人口变迁","申诉与补助","北站安置"])
	var y=b.position.y+67.
	match v.tab:
		1:labor(v,b,y)
		2:growth(v,b,y)
		3:complaints(v,b,y)
		4:station(v,b,y)
		_:town(v,b,y)

func practice(v):
	var b=v.folio("西口街居民","冬季演练    /    这三天只管西口街","people",967.,604.)
	var x=b.position.x
	var y=b.position.y
	var q=v.estimate
	var image=Rect2(x,y,387,391)
	v.art(image,"home")
	v.frame(x,y,387,391,v.BRASS)
	x+=415
	v.text(x,y+32,"西口街有 720 人",23,v.IVORY,-1,0,v.serif_bold)
	v.prose(x,y+80.,465.,"旧管子太细，热水流过来还要散掉一些热量。给锅炉加煤也有送不到的地方。",18,v.PAPER,28,3)
	v.row(x,y+191.,465.,"每半天需要","%d 份热"%q.hot.demand)
	v.row(x,y+238.,465.,"能送到的暖气","%d 份热"%q.hot.received)
	v.row(x,y+285.,465.,"每半天要用的净水","2 份")
	v.prose(x,y+331.,465.,"能修旁路，就让暖气从两条管子过去。也可以借用校舍，把怕冷的居民转移到暖和的地方。",17,v.GOLD,25,3)
	v.button(b.end.x-238.,b.end.y-54.,238,47.,"回到演练","back",2,"back")

func town(v,b:Rect2,y:float):
	var s=v.s
	var q=v.estimate
	var g=v.game
	var x=b.position.x
	var ww=b.size.x
	var closed=s.ended or not s.events.is_empty()
	var report=s.live.get("shortages",{})
	for z in 3:
		var id=D.ZONES[z]
		var profile=brief.districts[z]
		var span=(ww-32.)/3.
		var px=x+z*(span+16.)
		var image=Rect2(px,y,span,128.)
		v.art(image,["works","home","field"][z],Color(.95,.94,.89),.59)
		v.draw_texture_rect(v.bottom_shade,image,false)
		v.draw_texture_rect(v.bottom_shade,Rect2(px,y+38.,span,90.),false)
		v.frame(px,y,span,128.,v.BRASS)
		v.text(px+15.,y+100.,D.DISTRICT_NAMES[z],23,v.IVORY,164.,0,v.serif_bold)
		v.right(px+span-15.,y+100.,159.,W.digits(profile.population)+" 人",22,v.GOLD,v.sans_bold)
		var n=profile.population
		var cols=["未满 18 岁","18 至 59 岁","60 岁及以上"]
		var counts=[profile.children,profile.adults,profile.older]
		for i in 3:
			var p=px+span*i/3.
			v.mid(p,y+165.,span/3.,cols[i],15,v.MUTE)
			v.mid(p,y+199.,span/3.,str(counts[i])+" 人",18,v.IVORY,v.sans_bold)
		var read=q.hot.received[z]
		var need=q.hot.need[z]
		v.line(px,y+220.,px+span,y+220.,v.SEAM)
		v.row(px,y+253.,span,"已安排上工","%d 人"%profile.working,v.PAPER,17)
		if s.closure or profile.waiting:v.row(px,y+291.,span,"暂住北站","%d 人"%profile.waiting if profile.waiting else "无人滞留",v.GOLD if profile.waiting>0 else v.PAPER,17)
		else:v.row(px,y+291.,span,"每半天要送的净水",W.amount("water",n,false),v.PAPER,17)
		v.row(px,y+329.,span,"暖气送到 / 需要","%d / %d 份"%[read,need],v.DANGER if read<need else v.ICE,17)
		v.bar(px,y+342.,span,float(read)/maxi(1,need),v.DANGER if read<need else v.ICE,5.,12)
		var losses=report.wards[z] if not report.is_empty() else [0,0,0]
		var missed=[]
		if losses[0]>0:missed.append("少领了 "+W.amount("water",losses[0]))
		if losses[1]>0:missed.append("少领了 "+W.amount("food",losses[1]))
		if losses[2]>0:missed.append(W.digits(losses[2])+" 人住处的暖气不足")
		var portions=q.sources.rations.get(D.DISTRICT_NAMES[z]+"居民领粮",ceili(n*g.meal_percent()/100.))
		var text="这条街每 12 小时领 "+W.amount("food",portions)+"。"
		if not n:text="这条街已经没有常住居民。"
		elif not missed.is_empty():text=("上一班，" if report.at==s.turn-1 else D.date(report.at)+"，")+"，".join(missed)+"。"
		elif s.turn>0:text+="上一班的水、粮和暖气都送足了。"
		if read<need and n>0:text+="照现在的安排，每半天还差 %d 份热。"%(need-read)
		v.prose(px+4.,y+381.,span-12.,text,16,v.ASH,23,3)
		v.button(px,y+463.,span,45.,"去"+D.DISTRICT_NAMES[z],"inspect:"+id,4,"mark","先答复来信，再回到地图。" if not s.events.is_empty() else "",closed)
	if not s.events.is_empty():v.button(b.end.x-242.,b.end.y-46.,242.,43.,"回去答复","return_event",1,"letter")
	else:v.button(b.end.x-242.,b.end.y-46.,242.,43.,"查看缺口记录","shortages:all",2,"book","",report.is_empty(),16)
	var note=[]
	var standby=maxi(0,g.max_teams()-g.team_total())*10
	if s.sick>0:note.append(W.digits(s.sick)+" 人生病"+("，还有 %d 人等床位"%brief.overflow if brief.overflow>0 else "，诊所照顾得过来"))
	if brief.on_way>0:note.append("%d 人正赶往工作地点"%brief.on_way)
	if standby>0:note.append("还有 %d 人可以派工"%standby)
	var report_line="，".join(note)+"。" if note.size() else ("当班的 %d 人都到岗了。要给别处增派人手，得先从现有岗位调人。"%(g.team_total()*10) if g.team_total() else "镇里眼下没有能出勤的人。")
	v.text(x,y+558.,report_line,17,v.PAPER,ww-264.)

func labor(v,b:Rect2,y:float):
	var g=v.game
	var s=v.s
	var x=b.position.x
	var span=b.size.x
	var closed=s.ended or not s.events.is_empty()
	v.subtitle(x,y+22.,span,"各处的人手","每组 10 人，到岗后才算产量")
	var left=span*.58
	var px=x+left+31.
	var right=span-left-31.
	var i=0
	for job in s.jobs:
		var yy=y+47.+i*47.
		v.fill(x,yy,left,43.,v.INSET)
		var count=g.at_work(job)*10
		var full=s.jobs[job]*10
		v.text(x+13.,yy+28.,D.JOBS[job][0],17,v.IVORY,93.,0,v.serif_bold)
		v.text(x+115.,yy+28.,"%d 人到岗"%count,16,v.PAPER,130.)
		v.text(x+247.,yy+28.,("%d 人在路上"%(full-count)) if count<full else "已到齐" if count>0 else "未派人",16,v.GOLD if not count else v.ASH,135.)
		v.text(x+397.,yy+28.,v.job_summary(job),16,v.FROST,231.)
		v.icon("go",x+left-21.,yy+22.,16.,v.GOLD)
		v.hit(Rect2(x,yy,left,43.),"crew_site:"+g.BASES[job],D.JOBS[job][1],closed)
		i+=1
	v.text(px,y+78.,"诊所能照顾多少人",20,v.GOLD,right,0,v.serif_bold)
	v.row(px,y+130.,right,"现有病人","%d 人"%s.sick)
	v.row(px,y+176.,right,"最多能照顾","%d 人"%brief.patients)
	v.row(px,y+222.,right,"还缺人照顾","%d 人"%brief.overflow,v.DANGER if brief.overflow>0 else v.PAPER)
	var why="水、粮和暖气连续几班没送够，生病的人会多起来。优先解决断供，能减轻诊所的负担。"
	if brief.overflow>0:why="先调 10 人去诊所，可多照护 36 人。长期缺床位，可以加建街区诊所，建好后还要派人。"
	v.prose(px,y+279.,right,why,17,v.ASH,26,4)
	v.button(px,y+413.,right,48.,"去镇立诊所","inspect:clinic",2,"health","",closed)
	v.button(x,b.end.y-60.,left,49.,"调配全镇劳动力","page:crew",1,"people","",closed)
	v.button(px,b.end.y-60.,right,49.,"查看接班人","page:school",4,"book","",closed)
func growth(v,b:Rect2,y:float):
	var x=b.position.x
	var span=b.size.x
	var s=v.s
	var px=x+span*.51
	var half=span*.46
	var white=0
	for i in s.white.homes:
		if int(i)<s.homes.size() and s.homes[int(i)].status=="local":white+=v.game.family_count(int(i))
	for j in 2:
		var col=x if j==0 else px
		var image=Rect2(col,y,half,156.)
		v.art(image,"home" if j==0 else "departure")
		v.draw_texture_rect(v.bottom_shade,image,false)
		v.frame(col,y,half,156.,v.BRASS)
		v.text(col+17.,y+130.,["从接任那天算起","如今人在哪里"][j],24,v.IVORY,half-29.,0,v.serif_bold)
		var cards=[["接任当天",2400],["镇上出生",s.births],["后来接纳",s.added],["自然离世",s.natural],["灾害与冲突中离世",s.lost]]
		if j==1:cards=[["仍在镇上",s.resident_total],["等接收回执",s.in_transit],["已在地下城落户",s.underground],["接管地区原有居民",s.outlying],["从白河迁来，仍住在镇上",white]]
		for i in cards.size():
			var row=cards[i]
			v.row(col,y+203.+i*49.,half,row[0],W.digits(row[1])+" 人",v.IVORY,18)
	v.prose(x,y+477.,span,"接管地区的居民单独供养。白河迁来的居民已计入镇内人数，登车的人到站前仍要带着回风镇的口粮。",17,v.ASH,25,2)
	v.button(x,b.end.y-55.,272.,47.,"北站安置","tab:4",2,"rail")
	v.button(b.end.x-282.,b.end.y-55.,282.,47.,"查看历年记录","page:history",4,"book","",not s.events.is_empty())

func complaints(v,b:Rect2,y:float):
	var x=b.position.x
	var width=b.size.x
	var g=v.game
	var s=v.s
	var pending=s.docket.cases.size()
	var waiting=s.ended or not s.events.is_empty()
	v.subtitle(x,y+21.,width,"有 %d 户还在等答复"%s.objections if s.objections else "眼下没有待办的申诉","已答复 %d 份申诉"%s.docket.rulings.size() if s.docket.rulings.size() else "申诉按收到的先后办理")
	v.text(x,y+66.,"一次办理",17,v.ASH)
	for i in 5:
		var n=[1,5,10,25,10000][i]
		v.button(x+109+i*118.,y+39.,110.,39.,"全部" if i==4 else "%d 户"%n,"batch:"+str(n),1 if case_size==n else 4,"","按收到申诉的先后逐批办理。",false,16)
	v.right(b.end.x,y+66.,463.,"现有 "+W.amount("steel",s.stock.steel)+"、"+W.amount("food",s.stock.food),16,v.GOLD)
	var half=(width-24.)*.5
	for i in 2:
		var px=x+i*(half+24.)
		var kind="correction" if i==0 else "relief"
		var plan=g.review_plan(kind,case_size)
		var count=plan.targets.size()
		v.metal(Rect2(px,y+103.,half,314.),v.INSET,v.SEAM,4.)
		var title="更正工龄记录" if i==0 else "给落选居民发补助"
		v.text(px+17.,y+144.,title,20,v.IVORY,half-144.,0,v.serif_bold)
		v.right(px+half-18.,y+145.,132.,"%d 户待办"%plan.total,17,v.GOLD)
		var why="工龄登记和原件对不上。核对一户用 120 份口粮。更正后会先排进候补，已经落户的人不会被要求搬走。" if i==0 else "工龄没有记错，名额还是不够。给每户发 250 份口粮和 1 份建材。领过补助，仍可参加下一轮。"
		v.prose(px+18.,y+188.,half-36.,why,17,v.PAPER,26,4)
		v.text(px+18.,y+289.,("这批用 "+W.price(plan.cost)) if count else "眼下没有这类申诉。",17,v.GOLD if count else v.MUTE,half-31.)
		if count and plan.why!="":v.text(px+18.,y+323.,plan.why,15,v.DANGER,half-29.)
		v.button(px+17.,y+348.,half-34.,48.,("核对 %d 户"%count if i==0 else "补助 %d 户"%count) if count else "已办完" if s.docket.rulings.size()>0 else "暂无待办","do:review_cases:"+kind+":"+str(case_size),2 if i else 1,"book" if not i else "food",plan.why,count==0 or waiting or plan.why!="",17)
	var reasons=[]
	for tag in brief.cases:reasons.append(tag+" "+str(brief.cases[tag])+" 户")
	if pending>0:v.prose(x+6.,y+466.,width-8.,"大家在问什么    "+"、".join(reasons),16,v.ASH,23,2)
	else:v.prose(x+6.,y+466.,width-8.,"名额发下来后，落选者可以申请复核。镇里会把登记有误和需要补助的申诉分开送来。",17,v.ASH,23,2)
	v.button(x,b.end.y-57.,247.,44.,"看北站安置","tab:4",4,"rail")
	v.button(b.end.x-264.,b.end.y-57.,264.,44.,"联席安置方案","page:summit:2",2,"letter","",waiting)

func station(v,b:Rect2,y:float):
	var x=b.position.x
	var span=b.size.x
	var g=v.game
	var s=v.s
	var left=span*.465
	var px=x+left+40
	var right=b.end.x-px
	var closed=not s.events.is_empty() or s.ended
	var fixed=s.docket.frozen_at>=0
	var posted=s.docket.published>=0
	v.text(x,y+28.,"停收后的安置" if s.closure else "北站候车室",21,v.IVORY,left,0,v.serif_bold)
	var details=[["停收时退票" if fixed else "迁居申请","%d 户"%s.docket.frozen.size() if fixed else "仍接受登记"],["还在等住处","%d 人"%brief.shelter],["暂借校舍","%d 人"%brief.school],["新建住宅和补充床位","%d 张"%g.new_beds()],["待复核的申诉","%d 户"%s.objections]]
	for i in details.size():
		var line=details[i]
		v.row(x,y+80.+i*42.,left,line[0],line[1],v.GOLD if i==1 and brief.shelter else v.PAPER,17)
	if s.closure:
		var need=maxi(0,brief.shelter-g.new_beds())
		v.prose(x,y+303.,left,"还差 %d 张床。每栋职工住宅能安顿 96 人。备齐床位后，可一起发放钥匙。"%need if need>0 else ("住处够了，现在可以统一发放钥匙。" if brief.shelter else "北站已经没有等着分住处的居民。"),17,v.ASH,25,3)
		v.button(x,y+382.,left*.46-5.,44.,"已经公示" if posted else "公示退票名单","do:publish",4,"book","",closed or posted,16)
		var cmd="building:dorm" if need else "do:resettle"
		v.button(x+left*.46+6.,y+382.,left*.54-6.,44.,"建职工住宅" if need else ("统一发放钥匙" if brief.shelter else "已安顿"),cmd,2,"people","",closed or brief.shelter==0,16)
	else:
		v.prose(x,y+305.,left,"偶尔会有几个名额随来信送到。等拿到邀请，再决定是否送人离开。列车出发后，这些人就要从镇里的班表上撤下来。",17,v.PAPER,26,4)
		v.button(x,y+414.,left,43.,"查看岗位交接","page:school",4,"book","",closed,17)
	var solo=v.choice=="pilot"
	v.line(px-20.,y,px-20.,b.end.y,v.SEAM)
	v.text(px,y+28.,"下一趟迁居专列" if s.closure else "列车和回执",21,v.IVORY,right,0,v.serif_bold)
	for j in 3:
		var command="manifest:"+str(j)
		v.button(px+j*right/3.,y+53.,right/3.-6.,37.,["联合 240 席","联合 80 席","第七城 24 席"][j],command,1 if (2 if solo else sample)==j else 4,"","只预览本次能接走多少人。",false,15)
	v.row(px,y+133.,right,"本趟可用","%d 席"%order.limit)
	v.row(px,y+176.,right,"按当前规则可送","%d 户，共 %d 人"%[order.homes,order.people])
	v.row(px,y+219.,right,"列车途中","%d 人"%s.in_transit)
	v.row(px,y+262.,right,"已在地下落户","%d 人"%s.underground)
	var note="第七城要有空位和批文。联合安置要先和各聚落签好份额。两种名额不能混用。"
	if order.people>0:
		var will_leave=[]
		for job in order.work:
			if job in D.JOBS:will_leave.append(D.JOBS[job][0]+str(order.work[job])+" 人")
		note="预计从西口街接 %d 人，老城街 %d 人，河滩街 %d 人。"%order.streets
		if will_leave.size()>0:note+="其中需要补岗的有"+"、".join(will_leave)+"。"
		else:note+="这批居民没有占用工班的岗位。"
	elif s.in_transit>0 and s.travel.size():note="最近一车预计 "+D.date(s.travel[0].at)+" 收到回执。列车在路上，仍要留足口粮。"
	if not s.closure:note="早年的邀请由庇护所单独发来。联合安置和第七城单独审批的名额要等停收后另谈。"
	v.prose(px,y+312.,right,note,17,v.PAPER,25,5)
	v.button(px,y+442.,right,45.,"去办第七城专列" if solo else "商谈和安排联合专列","page:summit:3" if solo else "page:summit:2",2,"rail","停收后再议新的名额。" if not s.closure else "",closed or not s.closure)
	v.button(x,b.end.y-53.,left,45.,"查看申诉与补助","tab:3",4,"book")
	v.button(px,b.end.y-53.,right,45.,"回去答复" if not s.events.is_empty() else "返回","return_event" if not s.events.is_empty() else "back",1 if not s.events.is_empty() else 4,"back")
