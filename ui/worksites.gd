extends "res://ui/folio.gd"
## Management stays on the city view, so a train or a team is visible
## while the player changes staffing, power, work orders and supplies.
const JOB_ICON={"mine":"coal","water":"water","food":"food","shop":"gear","care":"health",
	"build":"work","study":"science","rail":"rail","heat":"heat"}

func job_summary(job:String)->String:
	var q=estimate
	match job:
		"mine":return "半天采 %d 份煤"%q.coal_prod
		"water":return "半天取 %d 份水"%q.water_prod
		"food":return "半天收 %d 份粮"%q.food_prod if q.food_prod>0 else "首夏 15 日开收" if s.turn<28 else "还没收到粮"
		"shop":return "机床通电" if "M" in s.grid else "手工修配"
		"heat":return "供热上限 %d 份"%q.hot.limit
		"rail":return "还剩 %d 个车次"%s.rail
		"care":return "现有 %d 名病人"%s.sick
		"study":return "研究中    "+s.studies[0]+"  "+game.study_label(s.studies[0]) if not s.studies.is_empty() else "等待试制" if game.ready_trials().size()>0 else "还没排课题"
		"build":return "工地 %d 处"%s.construction.size()
	return ""

func roster_page():
	if tab in [1,2]:
		workplaces()
		return
	var b=drawer("劳动力","回风镇    /    每组 10 人","people",562.)
	var x=b.position.x
	var y=b.position.y
	var span=b.size.x
	var free=maxi(0,game.max_teams()-game.team_total())
	var n=0
	for t in s.live.teams:
		if t.post!="" and not t.trip.is_empty():n+=1
	text(x,y+20,"在岗 %d 人    途中 %d 人"%[(game.team_total()-n)*10,n*10],18,IVORY)
	right(x+span,y+20,165,"待命 %d 人"%(free*10),18,BRIGHT,sans_bold)
	line(x,y+37,x+span,y+37,SEAM)
	var i=0
	var gap=minf(58.,(b.size.y-121.)/9.)
	for job in s.jobs:
		var data=D.JOBS[job]
		var top=y+45.+gap*i
		var base=game.BASES[job]
		var area=Rect2(x,top,span-184.,gap-1.)
		var cmd="crew_site:"+base
		if hover==cmd:fill(x,top,span-184.,gap-1.,Color("423e37"))
		var cy=top+(gap-1.)*.5
		var col=GOLD if s.jobs[job]>0 else DANGER
		icon(JOB_ICON[job],x+17.,cy,22.,col)
		text(x+39.,cy+6.,data[0],17,IVORY,68.,0,serif_bold)
		text(x+110.,cy+6.,job_summary(job),16,ASH,209.)
		hit(area,cmd,data[1]+"\n点这里前往"+P.title(base))
		var sx=x+span-177.
		var arrive=game.at_work(job)
		button(sx,cy-18.,40.,36.,"","do:work:"+job+":-1",4,"minus","调出 10 人",s.jobs[job]==0)
		mid(sx+41.,cy+6.,95.,str(s.jobs[job]*10)+" 人",17,BRIGHT if arrive<s.jobs[job] else IVORY,sans_bold)
		button(sx+137.,cy-18.,40.,36.,"","do:work:"+job+":1",2,"plus","待命的人都已派出。点左侧岗位可以从别处调人。" if free==0 else "派去 10 人",s.jobs[job]>=data[2] or free==0)
		line(x,top+gap-1.,x+span,top+gap-1.,SEAM)
		i+=1
	button(x,b.end.y-51.,span*.5-6,46.,"在地图上看工人","formation:map",2,"mark")
	button(x+span*.5+6,b.end.y-51.,span*.5-6,46.,"逐栋派人","tab:1",4,"people","查看哪座建筑还没人值班，或直接调人。")

func workplaces():
	var b=drawer("逐栋派人","回风镇    /    每组 10 人","people",562.)
	var x=b.position.x
	var y=b.position.y
	var span=b.size.x
	var posts=game.BASES.values()
	for key in s.budget:
		var post="site_"+str(key)
		if game.work_type(post)!="":posts.append(post)
	var pending=[]
	var free=maxi(0,game.max_teams()-game.team_total())
	for post in posts:
		if game.crew_at(post).is_empty():pending.append(post)
	var empty_only=tab==2
	if empty_only:posts=pending
	var summary="待命 %d 人"%(free*10) if free>0 else "人手已派完"
	if pending.size():summary+="    还有 %d 处没派人"%pending.size()
	elif not free:summary+="，点加号可从别处调人"
	text(x,y+22.,summary,17,IVORY,span-195.)
	button(b.end.x-170.,y-3.,170.,36.,"显示所有岗位" if empty_only else "只看没派人的地方","tab:1" if empty_only else "tab:2",2 if empty_only else 4,"","只列出要派人值班的设施。点建筑名可以去现场。",false,15)
	line(x,y+41.,b.end.x,y+41.,SEAM)
	var first=pager(x+span*.53,b.end.y-44.,span*.47,posts.size(),7)
	var gap=minf(78.,(b.size.y-109.)/7.)
	if posts.is_empty():
		mid(x,y+126.,span,"需要值班的建筑都有人去了。",19,ICE)
		mid(x,y+160.,span,"工人到了岗位才开工。",16,ASH)
	for i in mini(7,posts.size()-first):
		var place=posts[i+first]
		var job=game.work_type(place)
		var groups=game.crew_at(place)
		var count=groups.size()
		var here=game.workers_here(place)
		var moving=maxi(0,count-here)
		var arrive=-1
		for crew in groups:
			if not crew.trip.is_empty() and (arrive<0 or crew.eta<arrive):arrive=crew.eta
		var detail="还没派人，点右边的加号调 10 人" if not count else "%d 人在岗"%(here*10)
		if moving:
			detail+="，%d 人在路上"%(moving*10)
			if arrive>=0:detail+="，还要 "+game.duration_text(maxi(0,arrive-game.time_now()))
		elif here>0:
			if place=="farm":detail+=("，夏 15 日开始收粮" if estimate.agri.first else "，每半天收 "+game.Words.amount("food",estimate.agri.field))
			elif place in estimate.agri.sites:detail+="，每半天收 "+game.Words.amount("food",estimate.agri.sites[place])
			elif place=="grid":detail+="，还能派出 %d 组工程队"%game.free_crew()
			elif place=="lab":detail+="，"+job_summary("study")
			elif place=="pump":detail+="，电泵正在抽水" if estimate.pump else "，靠人手打水"
			elif place=="mill":detail+="，"+job_summary("shop")
			elif place=="clinic":detail+=("，全镇有 %d 名病人"%s.sick if s.sick else "，暂无病人")
			elif place=="north":detail+="，本季还能开 %d 趟车"%s.rail
			elif place=="boiler":detail+="，每半天烧 %d 份煤"%estimate.hot.burn
			elif place=="coal":detail+="，全镇每半天产 %d 份煤"%estimate.coal_prod
			else:detail+="，负责"+D.JOBS[job][0]
		var top=y+46.+i*gap
		var cy=top+gap*.5
		var left=span-164.
		var jump="crew_site:"+place
		if hover==jump:fill(x,top,left,gap-1.,Color("423e37"))
		var tint=DANGER if count==0 else ICE if moving else GOLD
		icon(JOB_ICON[job],x+17.,cy,22.,tint)
		text(x+41.,cy-4.,game.place_title(place),18,IVORY,left-44.,0,serif_bold)
		text(x+41.,cy+20.,detail,15,tint if not here or moving else ASH,left-43.)
		hit(Rect2(x,top,left,gap-1.),jump,detail+"。点这里去"+game.place_title(place)+"。")
		var full=count>=game.office_limit(place)
		var direct=free>0 and s.jobs[job]<D.JOBS[job][2]
		var up="do:assign:"+place+":1" if direct else "workforce:"+place
		var info="这座建筑已经满员。" if full else "派 10 名待命工人去"+game.place_title(place)+"。" if direct else "选一处还有富余人手的建筑，调来 10 人。"
		button(b.end.x-156.,cy-18.,39.,36.,"","do:assign:"+place+":-1",4,"minus","调回最近派出的 10 人。这里将没人值班。" if count==1 else "调回最近派出的 10 人。",not count)
		mid(b.end.x-117.,cy+6.,78.,str(10*count)+" 人",16,tint,sans_bold)
		button(b.end.x-39.,cy-18.,39.,36.,"",up,2,"plus",info,full)
		line(x,top+gap-1.,b.end.x,top+gap-1.,SEAM)
	button(x,b.end.y-51.,span*.49,46.,"按工种查看","tab:0",4,"back")

func assign_people():
	var dest=choice
	var job=game.work_type(dest)
	if job=="":return
	var b=drawer("调往"+game.place_title(dest),"调一组工人    /    10 人","people",532.)
	var x=b.position.x
	var y=b.position.y
	var width=b.size.x
	var sites=[]
	for team in s.live.teams:
		if team.post!=dest and team.post not in sites:sites.append(team.post)
	var first=pager(x+51,b.end.y-39.,width-102.,sites.size(),7)
	text(x,y+18.,"从哪里调人？",19,IVORY,width*.6,0,serif_bold)
	right(x+width,y+18.,220.,"到岗后才开始工作",15,ASH)
	line(x,y+36.,b.end.x,y+36.,SEAM)
	var arrival=game.lanes.door(dest)
	for i in mini(7,sites.size()-first):
		var origin=sites[i+first]
		var people=game.crew_at(origin)
		var candidate=people.back()
		var point=game.lanes.near(Vector2i(game.position_of(candidate,game.time_now()).round()))
		var path=game.lanes.walk(point,arrival)
		var travel="路不通" if path.is_empty() else ("就在附近" if path.minutes==0 else game.duration_text(path.minutes))
		var top=y+43.+i*68.
		var prior=game.work_type(origin)
		var last=origin!="" and people.size()==1
		var text_color=DANGER if last else IVORY
		var detail="调走后这里就没人了" if last else ("有 %d 人待命" if origin=="" else "现有 %d 人")%(10*people.size())
		text(x+5.,top+23.,game.place_title(origin),18,text_color,181.,0,serif_bold)
		text(x+5.,top+50.,detail,15,text_color,189.)
		text(x+203.,top+24.,"路上要走",16,CHALK,116.)
		text(x+203.,top+50.,travel,15,GOLD,141.)
		var why=game.eligible_target(dest)
		if job!=prior and s.jobs[job]>=D.JOBS[job][2]:why="这个行业已满员，只能在同类岗位之间调动。"
		button(b.end.x-126.,top+11.,126.,42.,"调来 10 人","send:"+origin+":"+dest,2,"",why if why!="" else detail,why!="" or path.is_empty(),16)
		line(x,top+65.,b.end.x,top+65.,SEAM)

func staffing_band(b:Rect2,target:String):
	var x=b.position.x
	var y=b.position.y
	var width=b.size.x
	var job=game.work_type(target)
	var groups=game.crew_at(target)
	var n=groups.size()
	var present=int(s.live.sites.get(target,0))
	var left=maxi(0,game.max_teams()-game.team_total())
	var full=n>=game.office_limit(target)
	var local=n*10
	if job=="build":
		text(x,y+20.,"工程队",19,IVORY,-1,0,serif_bold)
		right(b.end.x,y+20.,240.,"空闲 %d 组    待命 %d 人"%[game.free_crew(),left*10],16,ASH)
	else:
		text(x,y+20.,"%s    %d 人在岗"%[D.JOBS[job][0],present*10],18,IVORY,245.,0,serif_bold)
		right(b.end.x,y+20.,167.,"待命 %d 人"%(left*10),16,BRIGHT)
	var limit=game.office_limit(target)
	var barwidth=width-105.
	for i in limit:
		var step=barwidth/limit
		var hue=GOLD if i<present else ICE if i<n else SEAM
		fill(x+53.+step*i,y+44.,step-4.,8.,hue)
	var more="do:assign:"+target+":1" if left>0 and s.jobs[job]<D.JOBS[job][2] else "workforce:"+target
	button(x,y+34.,41.,38.,"","do:assign:"+target+":-1",4,"minus","调出 10 人",n==0)
	button(b.end.x-41.,y+34.,41.,38.,"",more,2,"plus","已满员" if full else "调入 10 人" if left>0 else "选择从哪里调人",full)
	mid(x+48.,y+76.,width-96.,"已派 %d / %d 人"%[local,limit*10],15,PAPER)
	var inbound={}
	for t in groups:
		if not t.trip.is_empty() and (inbound.is_empty() or t.eta<inbound.eta):inbound=t
	if not inbound.is_empty():
		var eta=game.duration_text(maxi(0,inbound.eta-game.time_now()))
		text(x+2.,y+106.,"还有 "+eta+"，下一组 10 人到岗",16,ICE,width-104.)
		button(b.end.x-94.,y+83.,94.,31.,"跟随","follow:"+str(inbound.uid),4,"mark","看工人走到哪儿了",false,14)
	elif n>0:
		var front=groups.front()
		var details="已派的 %d 人都到了"%local if local==present*10 else "还有 %d 人没到岗"%maxi(0,local-present*10)
		text(x+2.,y+106.,details,16,ASH,width-110.)
		if not front.members.is_empty():button(b.end.x-94.,y+83.,94.,31.,"跟随","follow:"+str(front.uid),4,"mark","看看这组工人正在做什么",false,14)
	else:text(x+2.,y+106.,"还没有派人来。",16,DANGER)
	var water=target=="pump" and s.jobs.mine>=2 and not game.crew_at("coal").is_empty() and s.jobs.water<D.JOBS.water[2]
	if water:
		button(x,y+127.,width*.54-4.,40.,"从煤场调 10 人","do:transfer:coal,pump",2,"people","从煤场抽人，煤场每天的采煤量会减少。泵房到岗后，每小时多出 50 份水。",false,16)
	else:
		button(x,y+127.,width*.54-4.,40.,"全镇劳动力","page:crew",4,"people","",false,16)
	button(x+width*.54+5.,y+127.,width*.46-5.,40.,"从别处调人","workforce:"+target if more.begins_with("do:") else "workforce_list:"+target,4,"","请选择一处有工人的建筑。",full,16)
	line(x,y+182.,b.end.x,y+182.,SEAM)

func project_button(x:float,y:float,width:float,code:String):
	for work in s.construction:
		if work.id!=code:continue
		var status=game.expected_finish(work)
		var travel=game.time_to_work(work)
		if travel>0:status="赶路中    "+game.duration_text(travel)
		button(x,y,width,42.,work.title+"    "+status,"page:works",2,"work","查看施工进度",false,16)
		bar(x+4.,y+48.,width-8.,game.work_ratio(work),GOLD,4.)
		return
	var q=game.works_order(code)
	var cost=D.prices(0,q.cost.steel,q.cost.parts)
	button(x,y,width,42.,q.title,"do:repair:"+code,1,"work",q.why,q.why!="",17)
	text(x+2.,y+64.,q.why if q.why!="" else cost+"    /    "+game.duration_text(q.duration*720),15,DANGER if q.why!="" else ASH,width-3.)

func worksite(place:String):
	var role=game.work_type(place)
	var b=drawer(game.place_title(place),"回风镇    /    "+D.JOBS[role][0],JOB_ICON[role],471.)
	var x=b.position.x
	var y=b.position.y+202.
	var width=b.size.x
	var q=estimate
	staffing_band(b,place)
	if place.begins_with("site_"):
		plant_data(b,y,place)
		return
	if place=="farm":
		accounts.farm_card(self,b,y)
		return
	if place=="grid":
		if game.circuit_limit()==0:
			text(x,y+18.,"停电中",21,DANGER,-1,0,serif_bold)
			prose(x,y+58.,width,"检修需要一组工程队，耗时 24 小时。发电机修好后，水泵和机床会先通电。",18,PAPER,28,3)
			project_button(x,y+144.,width,"generator")
			prose(x,y+257.,width,"司机在天亮前过桥。要接第三夜那趟煤车，记得把机床的电先给站灯。",17,GOLD,26,3)
		else:
			text(x,y+15.,"分配电力",19,IVORY,-1,0,serif_bold)
			right(b.end.x,y+15.,200.,"通电 %d / %d 路"%[s.grid.size(),game.circuit_limit()],16,GOLD)
			for j in D.CIRCUITS.size():
				var key=D.CIRCUITS.keys()[j]
				var data=D.CIRCUITS[key]
				var on=key in s.set_power
				var paired=key in s.grid
				var toggle="接通" if not on else "断开"
				var status="有电" if paired else "缺煤" if on and s.stock.coal==0 else "电力不足" if on else "断电"
				var yy=y+31.+j*48.
				button(x,yy,width-87.,40.,toggle+"   "+data[0],"do:circuit:"+key,1 if on else 4,"power",data[1],false,17)
				right(b.end.x-3.,yy+26.,87.,status,16,GOLD if paired else ASH)
			if not game.fixed("rewire"):project_button(x,y+290.,width,"rewire")
			else:text(x,y+320.,"回路已改造。扩建热电分厂还能再增加容量。",17,GOLD)
		return
	var facts=[]
	var copy=""
	var actions=[]
	var service=""
	match place:
		"pump":
			var supply=q.water_prod
			var used=q.water_use+q.industry_need
			facts=[["全镇每 12 小时取水",game.Words.amount("water",supply,false)],["居民和工厂需要",game.Words.amount("water",used,false)],["河东电泵","运转中" if q.pump else "已经停机"]]
			copy="每 12 小时要动用 "+game.Words.amount("water",used-supply)+"库存。多 10 人打水，能多供 600 份。" if supply<used else ("刚好够用。电泵通电后，可以把借来的人调回煤场。" if supply==used else "每 12 小时富余 "+game.Words.amount("water",supply-used)+"。水池快满时，可把一部分人调走。")
			if game.flag("frozen") and not game.tech("C4"):
				copy="进水栅结冰了，每 12 小时少送 1,210 份净水。抢修时可以烧煤化雪。"
				service="manual"
			actions=[["变电房","inspect:grid"],["查净水收支","stock:water"]]
			if service=="":button(x,y+253,width,46.,"分配净水和融雪","page:supply:8",4,"water","",false,17)
		"coal":
			facts=[["全镇每 12 小时采煤",game.Words.amount("coal",q.coal_prod,false)],["每 12 小时用煤",game.Words.amount("coal",q.gen+q.melt+q.hot.burn,false)],["井下还能开采",game.Words.amount("coal",s.strata.stock,false)]]
			copy=accounts.stock_tip(game,q,"coal")
			if s.strata.stock==0:copy="井下已经采空。勘探新矿层、建联合煤场，或请灰岭送煤。"
			actions=[["勘探矿层","page:mine"],["查煤炭收支","stock:coal"]]
			button(x,y+253,width,44.,"调整储煤目标","page:supply:6",4,"gear","",false,17)
		"mill":
			facts=[["旧机床","已通电" if "M" in s.grid else "停机，靠手工修配"],["回收建材","占工时 %d%%"%(100-s.services.get("parts_share",50))],["制作零件","占工时 %d%%"%s.services.get("parts_share",50)]]
			copy="机床有电，零件做得快。研究量具与手工修配后，就能建机修分厂。"
			if game.at_work("shop")==0:copy="车间空着。派人来，才能把废料变成建材和零件。"
			elif not "M" in s.grid:copy="没有电，师傅们也能用手工修配。给机床送电，零件做得更快。"
			actions=[["分配工时","page:supply:6"],["建设分厂","building:mill"]]
		"north":
			facts=[["调度余票","%d / %d 车次"%[s.rail,s.rail_limit]],["站灯","已亮" if "L" in s.grid else "没亮"],["在途居民","%d 人"%s.in_transit]]
			copy="煤车会在第三夜过桥。站灯亮了，司机才知道能停车。" if s.turn<6 and game.flag("want_coal") else "站台需有人接车。修通铁路后可从区域地图派人出山。"
			actions=[["区域地图","page:region"],["候车室","waiting"]]
			if game.tech("E6"):service="train"
		"boiler":
			facts=[["锅炉每半天能供","最多 %d 份热"%q.hot.limit],["住宅每半天需要","%d 份热"%q.hot.gross],["机组磨损","%d%%"%ceili(s.wear*100./4200.)]]
			copy="炉火旺，屋里却还冷，先看供热图。西口街的旧管细，光添煤也送不进屋。"
			if q.hot.gap>0:copy=game.shortage_reason(q.hot,-1,q.next.coal)[1]
			if game.workers_here("boiler")==0:copy="炉边没人值守。先调一组司炉工来，才能重新供热。"
			actions=[["供热图","mapview:heat"],["应急补煤","relief:heat"]]
			service="maintenance"
		"clinic":
			facts=[["病人","%d 人"%s.sick],["可照护","%d 人"%((36*game.at_work("care")+56*game.operating("clinic")+game.bonus("clinic")) if game.at_work("care") else 0)],["事故与灾害离世","%d 人"%s.lost]]
			copy="伤病人数超过医护能照顾的人数时，要增派医护。缺水、挨饿、着凉都会让更多人病倒。"
			actions=[["全镇人口","register"],["建设诊所","building:clinic"]]
		"lab":
			research.lab_card(self,b,y)
			return
	for i in facts.size():row(x,y+23.+i*44.,width,facts[i][0],facts[i][1],IVORY,17)
	prose(x,y+172.,width,copy,17,ASH,26,3)
	if place=="mill":
		for j in 2:
			var raw=["steel","parts"][j]
			var amount=game.workshop_fill(raw)
			var next=game.work_next(raw,q)
			var when="暂时停工" if next<0 else "还要 "+game.duration_text(next)
			var pos=y+241.+j*42.
			text(x,pos,D.GOODS[raw]+"已做 %d%%"%floori(amount*100.),16,GOLD)
			right(x+width,pos,217.,when,16,ASH)
			bar(x,pos+10.,width,amount,ICE,6.)
			hit(Rect2(x,pos-18.,width,38.),"stock:"+raw,"查看"+D.GOODS[raw]+"的收支")
	if service!="":project_button(x,y+240.,width,service)
	for i in actions.size():button(x+i*(width+8.)*.5,b.end.y-53.,(width-8.)*.5,46.,actions[i][0],actions[i][1],2 if not i else 4,"go","",false,17)

func plant_data(b:Rect2,y:float,place:String):
	var x=b.position.x
	var width=b.size.x
	var which=place.trim_prefix("site_")
	var id=s.budget[which]
	var q=game.Link.estimate(int(which),id,s.demand_links.get(which,-1))
	var operating_now=s.live.sites.get(place,0)>0
	var reading="已开工" if operating_now else "等工人到岗"
	var color=GOLD if operating_now else DANGER
	var report=D.PLANTS[id][5]
	if operating_now:
		match id:
			"farm":
				reading="每 12 小时收 "+game.Words.amount("food",estimate.agri.sites.get(place,0))
				report=accounts.house_reason(game,estimate)
				if estimate.agri.limited or estimate.agri.cold or estimate.agri.dry:color=DANGER
			"water":
				reading="每 12 小时能收 "+game.Words.amount("water",480+(180 if game.land(int(which))=="river" else 0))
				report="收集的水先送去给居民用。水池满了就会溢出，这时候可以调一部分人去别处。"
			"geo":
				reading="每 12 小时供 32 份热" if "V" in estimate.electric else "深井泵没电"
				if not "V" in estimate.electric:color=DANGER
			"exchanger":
				reading="正在向热网放热" if estimate.hot.discharge else ("正在蓄热" if estimate.charge else "等待调度")
			"lab":
				reading="研究中" if s.studies.size() else "等待课题"
				report=research.overview(game)
			"clinic":reading="可以接诊"
			"yard":reading="可以装卸"
			"mill":reading="机床通电" if "M" in estimate.electric else "正在手工修配"
	else:report="到岗以后才开始工作。"+report
	text(x,y+20.,reading,19,color,width,0,serif_bold)
	prose(x,y+59.,width,report,17,PAPER,25,3)
	text(x,y+148.,game.plot_bonus(int(which)),16,GOLD,width)
	line(x,y+171.,b.end.x,y+171.,SEAM)
	text(x,y+204.,"暖管接入"+D.DISTRICT_NAMES[q.zone]+"，全长 %d 米。"%q.m,17,ASH)
	for j in 3:
		var pay=game.Link.estimate(int(which),id,j).extra+5
		button(x+j*width/3.,y+227.,width/3.-6.,44.,D.DISTRICT_NAMES[j],"do:reroute:"+which+":"+str(j),2 if j==q.zone else 4,"","改接需分区热网技术、%d 份建材和 2 个零件。"%pay,j==q.zone,16)
	var link={"lab":["查科研进度","page:tech"],"yard":["安排运输","page:region"],"farm":["查看收成和减产原因","page:supply:7"],"water":["查净水收支","stock:water"],"exchanger":["查储热收支","stock:heat"],"geo":["分配电力","inspect:grid"],"plant":["查看供热","page:supply:2"],"mill":["调整工时","page:supply:6"],"pit":["查煤炭收支","stock:coal"],"clinic":["看全镇病情","register"]}.get(id,["查看全镇供给","page:supply"])
	button(x,b.end.y-55.,width,47.,link[0],link[1],2,"go")
func rescue_desk():
	var risk=game.urgent_problem()
	var kind=choice if choice in game.ESSENTIAL else risk.get("kind","water")
	var b=drawer("紧急调度","回风镇    /    民生救济",{"water":"water","food":"food","heat":"heat"}[kind],493.)
	var x=b.position.x
	var y=b.position.y
	var w1=b.size.x
	for i in 3:
		var subject=game.ESSENTIAL.keys()[i]
		var alert=s.live.climate.get(subject,{}).get("span",0)>0
		button(x+i*(w1+8.)/3.,y,(w1-16.)/3.,40.,game.ESSENTIAL[subject][0]+("  !" if alert else ""),"rescue:"+subject,1 if subject==kind else 4)
	var crisis=s.live.climate.get(kind,{})
	var under=crisis.get("span",0)
	var cfg=game.ESSENTIAL[kind]
	var report=s.live.get("shortages",{})
	var info="先看看库存，再决定怎么调。"
	if under>0:
		info="照这样下去，"+game.live_deadline(crisis)+"后撤离" if crisis.get("local_mandate",true) else "留守居民需要救济"
		var incoming=int(estimate.water_gap if kind=="water" else estimate.food_gap if kind=="food" else estimate.hot.gap)
		if incoming==0:
			info="照现在的供应，预警有望解除"
		text(x,y+121.,"上次清点有 %d 人受影响。病人 %d 人，病床 %d 张。"%[crisis.affected,s.sick,s.clinic],16,PAPER,w1)
		bar(x,y+140.,w1,clampf((under+s.live.minute/720.)/cfg[1],0.,1.),DANGER if incoming>0 else ICE,7.,cfg[1])
		prose(x,y+182.,w1,game.breakdown_factor(kind,s.last) if incoming>0 else "等下一班的水、粮和暖气送到，再看这条街还缺不缺。",17,PAPER,25.,2)
	else:
		var note={"water":"过半居民连续 4 天领不到足量净水，大家就得撤离。","food":"过半居民连续 10 天吃不饱，大家就得撤离。","heat":"气温低于零度，过半居民连续 5 天只能得到一半或更少的暖气，大家就得撤离。"}[kind]
		prose(x,y+123.,w1,note,17,ASH,26.,3)
	text(x,y+82.,info,20,DANGER if under and "撤离" in info else IVORY,w1,0,serif_bold)
	prose(x,y+240.,w1,cfg[3],17,IVORY,26.,2)
	if not report.is_empty():
		button(x,y+290.,w1,40.,"查看三条街的缺口    ·    影响 %d 户"%report.homes.size(),"shortages:all",4,"book","查看三条街分别少收了多少净水、粮食和热。",false,16)
	else:
		row(x,y+312.,w1,"诊所","病人 %d 人    可收治 %d 人"%[s.sick,s.clinic],PAPER,16)
	var spend=game.relief_cost(kind)
	var why=game.missing(spend)
	var option={"water":"烧 6 份煤，融出 2,400 份净水","food":"用 140 份煤换 15,000 份口粮","heat":"用 15 份建材换 107 份煤"}[kind]
	if game.sealed() and kind=="food":why="山口封了。检查配给，把热留给温室。"
	var item={"water":"water","food":"food","heat":"coal"}[kind]
	if s.stock[item]+{"water":2400,"food":15000,"heat":107}[kind]>game.capacity()[item]:why="仓库装不下这批物资。"
	button(x,y+354.,w1,49.,option,"do:relieve:"+kind,1,"work",why,why!="",17)
	text(x,y+437.,why if why!="" else "现有煤炭 %d 份，建材 %d 份。"%[s.stock.coal,s.stock.steel],16,DANGER if why!="" else ASH,w1)
	var place=crisis.get("place",cfg[2])
	button(x,b.end.y-111.,w1,43.,"去"+P.title(place),"inspect:"+place,2,"mark")
	var action={"water":["调配人手","page:crew"],"food":["调整口粮","page:supply:1"],"heat":["检查供热","mapview:heat"]}[kind]
	button(x,b.end.y-57.,w1,43.,action[0],action[1],4,"go")

func families_in_need():
	var report=s.live.get("shortages",{})
	if report.is_empty():
		var area=folio("街道领用簿","回风镇","book",934.,621.)
		text(area.position.x,area.position.y+32.,"三条街都已领齐物资。",21,PAPER)
		return
	var date=D.date(report.at,true)+("   06:00 至 18:00" if report.at%2==0 else "   18:00 至次日 06:00")
	var b=folio("街道领用簿",date,"book",1126.,752.)
	var x=b.position.x
	var y=b.position.y
	var span=b.size.x
	var filter=int(choice) if choice!="all" else -1
	for zone in 3:
		var width=(span-20.)/3.
		var rect=Rect2(x+zone*(width+10.),y,width,112.)
		var xx=rect.position.x+15.
		var unmet=report.wards[zone]
		var on=filter==zone
		var cmd="shortages:"+("all" if on else str(zone))
		metal(rect,Color("363239") if on or hover==cmd else INSET,GOLD if on else SEAM,4.)
		text(xx,y+31.,D.DISTRICT_NAMES[zone],20,IVORY,-1,0,serif_bold)
		right(rect.end.x-15.,y+30.,168.,"看全部" if on else "只看这条街",15,GOLD)
		text(xx,y+65.,"少发净水 %d 份    口粮 %d 份"%[unmet[0],unmet[1]],16,DANGER if unmet[0]+unmet[1] else ASH,width-31.)
		text(xx,y+92.,"暖气送到 %d / %d 份    %d 人受影响"%[report.hot[zone],report.need[zone],unmet[2]],16,DANGER if unmet[2] else ASH,width-31.)
		hit(rect,cmd)
	var totals=[0,0,0]
	for z in 3:
		if filter>=0 and z!=filter:continue
		for j in 3:totals[j]+=report.wards[z][j]
	var labels=["净水还差","口粮还差","暖气不够的人"]
	var docs=["在河东泵房加派 10 人，或给净水泵送电。存水见底时可以烧煤融雪。","先看下一趟粮车什么时候到。短期可以用煤换粮，长期要给农站和温室留足人手。","先看哪条街的管子送不到。检查锅炉有没有人，煤够不够烧，支管有没有到上限。"]
	var commands=["stock:water","stock:food","mapview:heat"]
	subtitle(x,y+163.,span,"上次交班时的记录" if report.at+1>=s.turn else "上次发生短缺时的记录","只算所选街区" if filter>=0 else "三条街合计")
	for i in 3:
		var top=y+185.+i*104.
		fill(x,top,span,96.,INSET)
		text(x+16.,top+29.,labels[i],16,ASH)
		text(x+16.,top+68.,game.Words.digits(totals[i])+(" 人" if i==2 else " 份"),23,DANGER if totals[i]>0 else FROST,-1,0,serif_bold)
		prose(x+202.,top+38.,span-450.,docs[i] if totals[i]>0 else "这一项已经领齐了。",17,PAPER,26,2)
		if not s.ended:button(b.end.x-224.,top+24.,209.,47.,["查水账","查粮账","查看热网"][i],commands[i],2 if totals[i]>0 else 4,"go")
	text(x+4.,b.end.y-35.,"这是交班时的记录。新安排生效后，等下次交班再看缺口有没有缩小。",16,ASH,span-270.)
	if not s.ended:button(b.end.x-229.,b.end.y-64.,229.,46.,"去调物资","relief",2,"work","",false,16)

func following_card(crew:Dictionary):
	var b=Rect2(w-372.,104.,347.,176.)
	var x=b.position.x+16.
	var y=b.position.y
	occupy(b)
	metal(b,Color("14161cf7"),BRASS,5.,true)
	brushed(b.grow(-5.),.18)
	var walking=not crew.trip.is_empty()
	var spot=game.place_title(crew.dest)
	var status=""
	if walking:
		status="前往"+spot+"    还要 "+game.duration_text(maxi(0,crew.eta-game.time_now()))
	elif crew.post=="":
		status="正等着派活。"
	elif crew.task>=0:
		status=spot+"    施工中"
		for work in s.construction:
			if work.uid==crew.task:status=work.title+"    还需 "+game.expected_finish(work)
	else:
		status=spot+"    "+job_summary(crew.job)
	text(x,y+30.,"跟随工人",15,GOLD)
	right(b.end.x-16.,y+30.,202.,"时间暂停    "+host.keyname("toggle")+" 继续" if pause_state else "时间已放慢",15,ASH)
	line(x,y+42.,b.end.x-16.,y+42.,SEAM)
	text(x,y+72.,D.JOBS[crew.job][0]+"工班    %d 人"%crew.members.size(),21,IVORY,315.,0,serif_bold)
	text(x,y+103.,status,16,ICE if walking else PAPER,315.)
	button(x,y+121.,141.,39.,"查看排班","page:crew",4,"book","查看全镇各处的人手",false,15)
	button(x+150.,y+121.,166.,39.,"回到全景","unfollow",2,"back","结束跟随，恢复原来的时间速度",false,16)

func person_overlay():
	var duty=world.people.duty
	if not duty.enabled:return
	if host.following>=0:
		if page=="" and duty.leaders.has(host.following):
			following_card(duty.people[duty.leaders[host.following]].crew)
		return
	var all=layer=="people" or page=="crew"
	var road=layer=="lanes" or all or page=="works"
	if road and world.zoom>34.:host.routes.network(self)
	var seats={}
	for t in s.live.teams:
		if t.post=="":continue
		seats[t.post]=seats.get(t.post,0)+1
		var focus=t.uid==host.workforce_focus or t.post==selected
		if not all and not focus and not (t.task>=0 and page==""):continue
		if not duty.leaders.has(t.uid):continue
		var row=duty.people[duty.leaders[t.uid]]
		var trip=t.trip
		var active=not trip.is_empty()
		if active and focus:
			host.routes.trace(self,trip.cells,ICE,2.25)
			var used=clampf(float(game.time_now()-t.leave)/maxf(1.,t.eta-t.leave),0.,1.)
			host.routes.trace(self,trip.cells,BRIGHT,3.,used)
		if not active and not all and t.task<0:continue
		var p=duty.evaluate(row)[0]
		var worldpos=Vector3(p.x,world.people.routes.floor_at(p.x,p.y)+2.2,p.y)
		if world.cam.is_position_behind(worldpos):continue
		var at=world.cam.unproject_position(worldpos)
		if at.x<20. or at.x>w-20. or at.y<104. or at.y>h-128.:continue
		var shade=BRIGHT if active else GOLD if t.task>=0 else ICE
		draw_circle(at,5.,BLACK,true,-1.,true)
		draw_circle(at,3.1,shade,true,-1.,true)
		if active and focus:
			var text1=D.JOBS[t.job][0]+" 10 人    "+game.duration_text(maxi(0,t.eta-game.time_now()))
			var r=Rect2(clampf(at.x-94.,8.,w-196.),maxf(85.,at.y-36.),188.,27.)
			metal(r,Color("15171ee8"),BRASS,4.)
			mid(r.position.x+3.,r.position.y+19.,182.,text1,15,IVORY)
			hit(r,"follow:"+str(t.uid),"去"+game.place_title(t.dest)+"的路上")
	if all:
		var nodes=game.BASES.values()
		for p in s.budget:
			if game.work_type("site_"+str(p))!="":nodes.append("site_"+str(p))
		for id in nodes:
			var at=s.live.sites.get(id,0)
			var label=game.place_title(id)+"  "+str(at*10)+"人"
			pin(id,label,ICE if at>0 else DANGER,"点开安排人手")
	if layer in ["lanes","people"]:
		var r=Rect2(25.,101.,315.,72.)
		metal(r,Color("14151aef"),SEAM,6.)
		text(43.,131.,"工人和去向" if all else "木板路",19,IVORY,-1,0,serif_bold)
		var line1="已通车 %d 米    施工中 %d 段"%[s.live.paved,game.planned("road")] if game.planned("road") else "已铺 %d 米，按 Esc 返回。"%s.live.paved
		text(43.,155.,"点建筑派人，点移动的工班跟随。" if all else line1,16,GOLD)
		hit(r,"layer:"+layer)
