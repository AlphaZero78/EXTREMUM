extends "res://camp/chart_ink.gd"
## Actions attached to an actual point on the survey. A quote is calculated
## on opening and again by the order handler at the instant of acceptance.
var ox=.0
var oy=.0
var end_y=.0
var iw=0.
var region_commands={}

func column_value(y:float,title:String,value:String,col:=IVORY,pt:=17):
	text(ox,y,title,16,ASH,iw*.435)
	right(ox+iw,y,iw*.705,value,pt,col,sans_bold)

func map_option(y:float,text1:String,cmd:String,tip:String,disabled:=false):
	button(ox,y,iw,42.,text1,cmd,1,"go",tip,disabled,17)

func step_heads(y:float,quote:Dictionary):
	column_value(y+24.,"调几人离岗","这班可派 %d 人"%quote.free,ASH,15)
	button(ox+129.,y-4.,34.,38.,"−","headcount:-1",4,"","少派一人",quote.count<=quote.base,18)
	ticking("party",ox+165.,y+22.,str(quote.count)+" 人",18,HONEY,69.,1,sans_bold)
	button(ox+234.,y-4.,34.,38.,"+","headcount:1",4,"","多派一个人可少避风六小时。修路也能早些收工。",quote.count>=quote.base+2,18)

func header_plate(id:String):
	var chart=a.chart
	var spec=A.SITES[id]
	var title=A.name_of(id)
	var panel=Rect2(w-471.,86.,451.,h-106.)
	brass_panel(panel,true)
	ox=panel.position.x+22.
	iw=panel.size.x-44.
	oy=panel.position.y+211.
	end_y=panel.end.y-22.
	var pic=Rect2(panel.position.x+8.,panel.position.y+7.,435.,129.)
	var image=spec[9]
	if id in A.CITIES and id in s.explored and chart.page in ["command","government","repair"]:image=g.P.DISPATCH[id][3]
	scene_art(pic,image)
	brush.draw_texture_rect(bottom_shade,Rect2(pic.position.x,pic.position.y,pic.size.x,pic.size.y),false,Color(1.,1.,1.,.98))
	fill(pic.position.x,pic.end.y-58.,pic.size.x,58.,Color("0c111b46"))
	frame(pic.position.x,pic.position.y,pic.size.x,pic.size.y,BRASS)
	var term=HQ.WEATHER[R.season(s.time).q]
	var state="已探明" if id in s.explored else "待考察"
	if id not in s.explored and id in A.POST and (g.c.towns[id].deliveries>0 or g.c.board.any(func(car):return car.to==id)):state="已通车，尚未实地考察"
	if g.team_at(id).size():state="队伍在外"
	if id in g.c.front:state="地区冲突"
	if id in A.POST and g.c.towns[id].rule:state="已接管"
	text(ox+6.,pic.end.y-53.,A.BASINS[id]+"   /   "+state,15,Color("f7e4cb"),284.,0,sans_bold)
	text(ox+4.,pic.end.y-14.,title,27.,IVORY,295.,0,serif_bold)
	right(ox+iw-6.,pic.end.y-16.,130.,"%d 公里"%spec[4],18,APRICOT)
	if id in A.CITIES and id in s.explored:
		var inspecting=chart.aim>5.
		button(pic.position.x+11.,pic.position.y+9.,127.,35.,"回到地图" if inspecting else "拉近入口","gate_closeup",4,"eye","在原地拉近或退回。也可用滚轮。",false,15)
	button(pic.end.x-44.,pic.position.y+8.,37.,36.,"","region_dismiss",2,"close","收起    Esc")
	pipe_bar(ox-16.,pic.end.y+1.,iw+32.,3.7,false)
	var tabs=[["trip","考察"],["link","货线"]]
	if id in A.POST:tabs.append_array([["relations","联络"],["command","管辖"]])
	if id not in s.explored:
		var status=spec[2]
		var via=chart.selected
		var rating=g.wear(id)
		text(ox+2.,pic.end.y+41.,"从"+A.GATES[spec[3]]+"出发",17,ASH,220.)
		right(ox+iw-3.,pic.end.y+41.,175.,term+"季   ·   "+A.PERIL[rating],17,DANGER if rating>=2 else GOLD,sans_bold)
		line(ox,pic.end.y+60.,ox+iw,pic.end.y+60.,SEAM)
	else:
		if g.c.towns.get(id,{}).get("rule",false):tabs.append(["government","公所"])
		for j in tabs.size():
			var step=iw/tabs.size()
			pill(ox+step*j,pic.end.y+18.,step-4.,40.,"sheet_at:"+tabs[j][0],tabs[j][1],chart.page==tabs[j][0] or chart.page=="allocate" and tabs[j][0]=="relations" or chart.page=="upgrade" and tabs[j][0]=="link")

func on_the_way(id:String,t:Dictionary):
	var title={"find":"第一次考察","link":"铺设货线","visit":"回访"}.get(t.get("purpose",""),"考察")
	var left=g.party_time(t)
	column_value(oy+23.,title,g.party_part(t),GOLD,19)
	var remaining=t.get("total",maxi(left,1))
	var progress=clampf(1.-float(left)/maxi(1,remaining),0.,1.)
	bar(ox,oy+46.,iw,progress,STEAM,6.2,12)
	column_value(oy+94.,"北站出发",R.date(t.at))
	column_value(oy+134.,"出门人数","%d 人"%t.team.size())
	column_value(oy+174.,"预计回站",R.date(s.time+left),HONEY)
	column_value(oy+214.,"还要走",R.span(left),FROST)
	var price="这一趟带走 "+R.bill(t.supply)+"。回站时间随行程更新。"
	var statement="路上带的粮水已经从北站扣除。让时间继续，其他工作可以照常安排。"
	if t.get("cargo",{}).size():
		statement="返程带着"+R.bill(t.cargo)+"。抵达北站才能用。"
		if t.people:statement+="还有 %d 人同行，得给他们找住处。"%t.people
	elif t.stage=="wait":statement="风太大，队伍躲进了山坳。避风的时间已经算进回站时间。"
	elif t.get("recalled",false):statement="队伍已经折返。到站以后，工人自己回到班表上。"
	prose(ox,oy+271.,iw,price,16,ASH,25,3)
	prose(ox,oy+335.,iw,statement,17,PAPER,25,4)
	if t.stage not in ["home","trade","crossing"]:button(ox,end_y-95.,iw,40.,"召回这支队伍","recall:"+id,4,"back","队伍会从已经走到的地方折返。")
	button(ox,end_y-43.,iw,43.,"回镇安排工作","city",2,"back","保留进度并回到镇上。")

func departure_page(id:String,task:String):
	var chart=a.chart
	var current=g.team_at(id)
	if current.size():on_the_way(id,current);return
	var chosen=chart.selected_workers
	var quote=g.remote_quote(id,task,chart.selected_kit,chart.selected_track,chosen)
	if not quote.has("total"):
		prose(ox,oy+25.,iw,quote.why,18,HONEY,27,4)
		return
	var spec=A.SITES[id]
	var cycling=task=="visit"
	var line=task=="link"
	var height=oy+13.
	if line:
		var grade=quote.level
		var desc="沿"+A.name_of(quote.via)+"的路标往前修。"+("雪橇道接通后可长驻送货。" if grade==1 else "改铺铁轨能加快往返，增加运量。")
		prose(ox,oy+17.,iw,desc,16,PAPER,23,2)
		pill(ox,oy+59.,iw*.49,39.,"path_mode:valley","沿河谷走",chart.selected_track=="valley","用料少。未通电气铁路前，冬天只运平时的三分之二。")
		pill(ox+iw*.51,oy+59.,iw*.49,39.,"path_mode:pass","绕到背风坡",chart.selected_track=="pass","多施工半天，冬季仍能运九成以上。")
		height=oy+118.
	else:
		var words=spec[10]
		if cycling:
			var last=g.c.visits[id]
			words="上次回站是"+R.year_short(last[0])+"。"+("再去一趟，可以运货，也可以接愿意来镇上住的人。" if g.waiting_travellers(id)>0 and not g.c.towns.get(id,{}).get("rule",false) else "这趟可以运货，或带回记录和修配工具。")
		prose(ox,oy+20.,iw,words,17,PAPER,24.,3)
		if not cycling:
			var guesses=A.CALLS[id]
			var item=guesses[2][1].keys().front()
			var q=maxi(guesses[2][1][item],guesses[3][1].get(item,0))
			var what="地下城入口" if id in A.CITIES else "最多 "+R.amount(item,q)
			column_value(oy+108.,"沿线线索" if id in A.CITIES else "可能带回",what,APRICOT)
		else:column_value(oy+109.,"当地有",spec[11],HONEY)
		height=oy+120.
	step_heads(height+11.,quote)
	pill(ox,height+60.,iw*.49,37.,"fieldkit:0","普通雪橇",not chart.selected_kit,"按原速行走，普通物资就够。")
	pill(ox+iw*.51,height+60.,iw*.49,37.,"fieldkit:1","加固雪橇",chart.selected_kit,"需要零件。路上少花约四分之一的时间，也更不怕风。")
	column_value(height+132.,"往返含"+("施工" if line else "搜寻"),"约 "+R.span(quote.total),HONEY,18)
	var notes=("工期 " if line else "搜寻 ")+R.span(quote.stop)+"，途中"+("避风 "+R.span(quote.extra) if quote.extra else "不必停留")+"。"
	prose(ox,height+163.,iw,notes,15,ASH,21.,2)
	column_value(height+206.,"预计回站",R.date(quote.eta),IVORY)
	var charge=R.bill(quote.supply)
	var provision="留 "+R.hours(quote.reserve)+" 余量，粮水按 %d 天备齐。"%quote.days
	prose(ox,height+239.,iw,provision+"带走 "+charge+"。",16,PAPER,22.,3)
	var unavailable=quote.why!=""
	var rule="队员离镇后不再顶班。到了地方，他们会发电报回来。" if not line else "工人和材料都从回风镇出发。修好以后，还要派两人驻守。"
	var risk=g.reserve_warning(quote.total,quote.supply,quote.count)
	if risk!="":rule=risk
	if unavailable:rule=quote.why
	prose(ox,end_y-110.,iw,rule,16,DANGER if unavailable else APRICOT if risk!="" else ASH,22.,3)
	var label="派队修"+A.LINE[quote.level] if line else "再去一趟" if cycling else "派出考察队"
	map_option(end_y-42.,label,"launch:"+id+":"+task,rule,unavailable)

func base_page(id:String):
	var t=g.team_at(id)
	if not t.is_empty():on_the_way(id,t);return
	var chart=a.chart
	var rec=g.c.routes.get(id,{})
	var current=g.road_rank(id)
	if not current:departure_page(id,"link");return
	var load_plan=g.line_load(id)
	var production=g.route_yield(id)
	column_value(oy+22.,A.LINE[current],"背风坡" if rec.get("pass",false) else "河谷",GOLD)
	line(ox,oy+39.,ox+iw,oy+39.,SEAM)
	column_value(oy+77.,"驻点","2 人在岗" if rec.operating else "待派人")
	var first_possible=maxi(s.time,rec.next)
	var next_load=R.date(ceili(first_possible/60.)*60) if rec.operating else "等派驻点工人"
	if rec.operating and g.route_loss(id):next_load="暂缓装车"
	column_value(oy+114.,"最早再装车" if rec.operating else "发车间隔",next_load if rec.operating else "7 天")
	column_value(oy+151.,"已到站","%d 趟"%rec.run,HONEY)
	var inbound=""
	for pkg in g.c.deliveries:
		if pkg.key==id:
			inbound=R.date(pkg.eta) if not g.seal() else "等到开山"
			break
	if inbound=="":inbound="尚无在途车辆"
	column_value(oy+188.,"下一批到站",inbound)
	var details="每七天装一车，按现在的库存，"
	if not rec.operating:details="驻点每七天装一车，最多运 "+R.bill(production)+"。"
	elif load_plan.cargo:details+="能装 "+R.bill(load_plan.cargo)+"。"
	else:details+="这趟暂不装车。"
	if rec.operating and load_plan.held:details+="、".join(load_plan.held)+"。"
	prose(ox,oy+232.,iw,details,16,PAPER,23,3)
	var track="累计送到北站 "+R.bill(rec.intake)+"。" if rec.intake.size() else "第一批还没到。"
	if rec.get("last_load",{}).size():track+="上次装了"+R.bill(rec.last_load)+"。"
	prose(ox,oy+320.,iw,track,16,ASH,23,3)
	var status="库存和在途货够目标的两倍，就暂停该项。整车停运时，次日再核。" if rec.operating else "把两人派到驻点，他们不再参加镇里的轮班。"
	if g.route_loss(id)!="":status=g.route_loss(id)+"。"
	prose(ox,end_y-155.,iw,status,16,APRICOT,23,2)
	if current==1:button(ox,end_y-95.,iw,40.,"改铺货运支线","sheet_at:upgrade",4,"rail","查看施工用料和时间")
	button(ox,end_y-43.,iw,43.,"让驻点歇工" if rec.operating else "派两人驻守","post_at:"+id,1,"people","装上车的货到站才会计入库存。")

func quote_item(area:Rect2,kind:String,action:String,id:String,extra:="",primary:=false):
	var q=g.foreign_order(action,id,extra,int(extra)) if kind=="pact" else g.force_budget(id,action)
	var cmd=kind+":"+action+":"+id+":"+extra
	var brief=service_cost(q)
	var tip=q.body+"  "+brief if q.why=="" else q.why
	var label=q.label
	if not q.why.is_empty() and area.size.x>304.:
		var compact=label+"   ·   "+q.why.trim_suffix("。")
		if sans_bold.get_string_size(compact,0,-1,16).x<area.size.x-32.:label=compact
	button(area.position.x,area.position.y,area.size.x,area.size.y,label,cmd,(1 if primary else 2) if q.why=="" else 4,"",tip,not q.why.is_empty(),16)

func service_cost(q:Dictionary)->String:
	if q.get("local_food",0):
		return "从当地仓库领 %d 份口粮，余 %d 份。北站不用拨粮或派车。"%[q.local_food,maxi(0,q.local_stock-q.local_food)]
	if q.get("on_board",false):return "每人上车时领 2 份口粮、4 桶水。"
	var expense="从北站拨出 "+R.bill(q.fee)+"。" if q.fee.size() else ""
	var quota=[]
	if q.get("rank",0):quota.append("%d 点产能"%q.rank)
	if q.get("cars",0):quota.append("%d 趟专列"%q.cars)
	if quota.size():expense+="占用 "+"、".join(quota)+"。"
	return expense if expense else "无需另拨物资。"

func city_facts(id:String):
	var c=g.c
	var t=c.towns[id]
	var papers=g.headroom(id)
	var top=oy
	column_value(top+19.,"地下声望","%d / 100"%c.trust,HONEY)
	column_value(top+55.,"城内常住","%d 人"%papers.total,IVORY)
	column_value(top+91.,"未预留空位","%d 席"%maxi(0,papers.extra-papers.reserved),HONEY)
	column_value(top+127.,"已批 / 已入住","%d / %d 人"%[papers.granted,papers.use],STEELY)
	line(ox,top+146.,ox+iw,top+146.,SEAM)
	if t.proof:
		for i in 5:
			var step=iw*.2
			var low=papers.capacity[i]==papers.capacity.min()
			var label=["床位","供热","供水","通风","口粮"][i]
			var shade=GOLD if low else FROST
			mid(ox+step*i,top+178.,step,label,15,shade)
			mid(ox+step*i,top+210.,step,str(papers.capacity[i]),21,shade,numbers)
		var info="每项按能供养的人数计算，最少的一项决定总人数。"
		if id=="seventh":
			info="每天供水 2,600 份。原住户 520 人，每人领 5 份，正好用完。"
			if t.volunteer:info="120 位原住户每天各少领 1 份水。省下的水够 24 人用，全城能住 544 人。"
			if t.expanded:info="每天供水 3,050 份，够 610 人用。床位和口粮只能供 600 人，现住 %d 人。"%papers.total
		if t.get("expand_at",0)>0:info="正在扩建，预计 "+D.date(t.expand_at,true)+" 完工。机修厂停工将顺延。"
		prose(ox,top+245.,iw,info,16,ASH,23,3)
	else:
		prose(ox,top+188.,iw,"接待站说满员。要知道究竟缺什么，先核对他们的原始记录，或到联络处申请听证。",17,ASH,25,4)
	if id in c.signed:
		var p=c.signed[id]
		var h1=p.given.get("home",0)
		var plan=g.waiting_plan(p)
		var status="本批回执已收齐。"
		if t.claim:
			var travelling=maxi(0,t.claim-plan.waiting)
			status="还有 %d 人等车。"%plan.waiting if plan.waiting else ""
			if travelling:status+="已有 %d 人在路上。"%travelling
			if plan.waiting>0:
				if p.get("delay","")!="":status+=p.delay
				elif not p.active:status+="点下方「按名单发车」。"
				elif not c.trains:status+="本季车次用完，下季继续。"
				else:status+="还需至少 %d 趟车。"%plan.trips
		var landed="回风镇已有 %d 人落户。"%h1 if h1 else ""
		prose(ox,top+323.,iw,landed+status,16,APRICOT,23,3)
	else:
		var need="先去联络两个地表聚落，取得委托。"+("再谈判，地下声望要到 60。" if c.trust<60 else "")
		if not c.closed:need="普通车次仍有少量名额。联合政府还没有开放集中安置。"
		elif g.partners().size()>=2:need="已经有 %d 个地表聚落委托回风镇谈判。"%g.partners().size()
		if t.rule:need="公所按接管时的账目办事。交接后，可以兑现旧协议，给未预留的床位登记新住户。"
		prose(ox,top+317.,iw,need,16,APRICOT,23,3)
	quote_item(Rect2(ox,end_y-147.,iw*.49,42.),"pact","assist",id)
	if not t.proof:quote_item(Rect2(ox+iw*.51,end_y-147.,iw*.49,42.),"pact","audit",id,"",true)
	else:quote_item(Rect2(ox+iw*.51,end_y-147.,iw*.49,42.),"pact","share",id)
	quote_item(Rect2(ox,end_y-95.,iw,42.),"pact","expand",id)
	if id in c.signed and t.claim and g.waiting_plan(c.signed[id]).waiting==0:
		button(ox,end_y-43.,iw,42.,"乘客已出发，等接待站回执","",4,"rail","到站后再计算剩下的空位。",true)
	elif id in c.signed and t.claim:
		quote_item(Rect2(ox,end_y-43.,iw,42.),"pact","stop" if c.signed[id].active else "depart",id,"",true)
	elif t.rule:quote_item(Rect2(ox,end_y-43.,iw,42.),"pact","register",id,"",true)
	else:button(ox,end_y-43.,iw,42.,"试分名额","sheet_at:allocate",1,"people","先看方案，不占用名额。")

func quotas(id:String):
	var chart=a.chart
	var c=g.c
	var plan=g.pact_proposal(id,chart.quota)
	var y=oy+14.
	column_value(y,"能签出的名额","%d 席"%plan.pool,HONEY)
	var methods=[["share","保底"],["size","人口"],["work","贡献"],["first","本镇"]]
	for i in 4:
		var item=methods[i]
		pill(ox+iw*.25*i,y+23.,iw*.25-4.,36.,"quota:"+item[0],item[1],chart.quota==item[0])
	var method={"share":"回风先按 68% 估算。","size":"先按各镇人口分。","work":"回风先按 54% 估算，余下按盟镇贡献分。","first":"只给回风镇留名额，盟镇不会签。"}[chart.quota]
	var line1=method
	if chart.quota!="first" and not plan.partners.is_empty():
		if g.statute("L12")==2:line1+="属地自治多争取 4 席。"
		line1+="先保盟镇 %d 席。"%plan.minimum
		line1+=("还差 %d 席。"%(plan.minimum-plan.pool)) if plan.pool<plan.minimum else ("本镇发车后至少留 12 人。")
	prose(ox,y+93.,iw,line1,16,ASH,23,3)
	column_value(y+169.,"回风镇","%d 席"%plan.local,HONEY,19)
	for j in plan.partners.size():
		var k=plan.partners[j]
		var required=HQ.GROUND[k][1]
		column_value(y+213.+j*36.,A.name_of(k),"%d 席     至少 %d 席"%[plan.places[k],required],DANGER if plan.places[k]<required else PAPER)
	if plan.partners.is_empty():
		prose(ox,y+223.,iw,"尚未取得委托。先向两座地表聚落送货，信任达到 60 后，再签代表委托。",17,APRICOT,26,4)
	var offer=g.foreign_order("sign",id,chart.quota)
	if not offer.why:offer.body="签约要拨出 "+R.bill(offer.fee)+"。"+g.departure_balance(plan.local)
	prose(ox,end_y-190.,iw,offer.why if offer.why else offer.body,16,DANGER if offer.why else ICE,24,3)
	quote_item(Rect2(ox,end_y-99.,iw,44.),"pact","sign",id,chart.quota,true)
	button(ox,end_y-45.,iw,42.,"返回接待站","sheet_at:relations",4,"back")

func partner_info(id:String):
	if id in A.CITIES:city_facts(id);return
	var c=g.c
	var t=c.towns[id]
	var pledge=HQ.GROUND[id]
	column_value(oy+24.,"当地居民","%d 人"%t.total)
	column_value(oy+64.,"信任","%d  /  100"%t.trust,HONEY)
	bar(ox,oy+86.,iw,t.trust*.01,HONEY,5.,10)
	column_value(oy+126.,"居民委托","已签" if t.agreement else "尚未取得",APRICOT if t.agreement else MUTE)
	column_value(oy+166.,"每轮至少分给他们","%d 席"%pledge[1])
	column_value(oy+206.,"当地存粮","约 %d 天"%floori(float(t.food)/maxi(1,t.total)),FROST)
	line(ox,oy+223.,ox+iw,oy+223.,SEAM)
	prose(ox,oy+260.,iw,pledge[2]+"每次派车送 "+R.amount(pledge[3],g.foreign_order("assist",id).fee[pledge[3]])+"。收到货物以后再记履约。",17,PAPER,25,4)
	var why=g.foreign_order("authorize",id).why
	var need="他们愿意让回风镇代签协议。"
	if not c.closed:need="可以先派车送货。对方签收后，彼此的交情才算数。现在由各镇自行申请车票。"
	elif t.rule:need="这里由你直接管辖，不能代表独立的地表聚落。"
	elif not t.agreement:need=why if why else "信任已经达到 60。可以请他们签下委托。"
	prose(ox,oy+382.,iw,need,16,APRICOT,23,3)
	quote_item(Rect2(ox,end_y-95.,iw,41.),"pact","assist",id,"",true)
	quote_item(Rect2(ox,end_y-43.,iw,41.),"pact","authorize",id)

func chain_of_command(id:String):
	var c=g.c
	var town=c.towns[id]
	var here=c.front.get(id,{})
	var under=id in A.CITIES
	var phase="已接管" if town.rule else "独立"
	if here.size():phase={"out":"队伍在路上","back":"返程中","dispute":"冲突中"}[here.phase]
	column_value(oy+24.,"管辖",phase,CLAIM if here.size() else HONEY,19)
	column_value(oy+67.,"当地原居民","%d 人"%town.total)
	column_value(oy+110.,"军工产能","%d / 240"%c.industry,APRICOT)
	column_value(oy+151.,"可用专列","%d 趟"%c.trains)
	line(ox,oy+173.,ox+iw,oy+173.,SEAM)
	if here.size():
		var t=here
		column_value(oy+215.,"在外人手",("%d 人，%d 人受伤"%[t.team.size(),t.wounded] if t.wounded else "%d 人，暂无伤员"%t.team.size()),CLAIM if t.wounded else PAPER)
		column_value(oy+256.,"预计返站" if t.phase=="back" else "下次消息",D.date(t.eta)+"班")
		var ratio=clampf(float(c.shift-t.since)/maxi(1,t.eta-t.since),0.,1.)
		bar(ox,oy+286.,iw,ratio,JUNCTION,6.,7)
		var note="部队离岗期间不再参加镇里轮班。普通货运暂停，可提出停战或直接撤回人员。"
		if t.phase=="dispute":note="冲突进入第 %d 周。每周收到一次消息，还能停战或撤回。"%(t.progress+1)
		if t.phase=="back":note="队伍正在返程。"+("移交文件到北站后，在这里办理供给交接。" if town.rule else "当地管辖没有变化。")
		if t.phase=="back" and t.cargo.size():note="车上装着"+R.bill(t.cargo)+"。当地库存已经扣除，回到北站才入库。"
		prose(ox,oy+327.,iw,note,17,PAPER,26,4)
		if t.phase=="back" and town.rule:
			quote_item(Rect2(ox,end_y-47.,iw,46.),"war","relieve",id,"",true)
		elif t.phase!="back":
			quote_item(Rect2(ox,end_y-99.,iw,42.),"war","cease",id)
			quote_item(Rect2(ox,end_y-46.,iw,44.),"war","return",id)
	elif town.rule:
		var progress=g.public_delivery(id)
		column_value(oy+214.,"公共供给",g.service_state(id),HONEY if progress or (town.handover and not town.scarcity and not town.get("crisis",false)) else DANGER)
		column_value(oy+253.,"供养缺口","%d 人"%town.scarcity,IVORY if town.scarcity==0 else DANGER)
		column_value(oy+292.,"连续管理","%d 天"%town.days_held)
		var words="每连续 7 天无人联络，争议升一级。达到 8 级，公所就会收回管理权。"
		if progress:words=progress
		elif not town.handover:
			words=g.office_issue() if g.office_issue() else "交接簿已到。请派一趟专列运送首批补给。"
			words+=D.date(g.next_protest(id))+"前未发车，争议升一级。"
		elif town.get("crisis",false):words=g.P.DISPATCH[id][4]+"请把修缮用料送过去。"
		elif town.scarcity:words="还有 %d 人缺少供给。先从北站送去一车口粮。"%town.scarcity
		prose(ox,oy+323.,iw,words,16,ASH,21,2)
		var tag="公所收支    ·    争议 %d / 8"%town.unrest
		button(ox,end_y-193.,iw,38.,tag,"sheet_at:government",4,"book","核对当地人的生活和接管责任。",false,16)
		quote_item(Rect2(ox,end_y-147.,iw,43.),"war","repair" if town.handover else "relieve",id,"",true)
		quote_item(Rect2(ox,end_y-95.,iw,43.),"pact","transfer",id,str(maxi(96,town.total)))
		quote_item(Rect2(ox,end_y-43.,iw,43.),"war","local",id)
	else:
		var q=g.force_budget(id,"take")
		prose(ox,oy+205.,iw,q.body,16,PAPER,23,3)
		prose(ox,oy+280.,iw,service_cost(q),16,HONEY,23,3)
		var risk=g.reserve_warning((q.time+7*g.pressure_weeks(id))*1440,q.fee,q.troops)
		var hint=q.why if q.why!="" else risk if risk else "出发后镇里余 %d 桶水、%d 份粮。离镇的人不再参加轮班。"%[g.stock_after("water",q.fee.water),g.stock_after("food",q.fee.food)]
		prose(ox,oy+348.,iw,hint,16,APRICOT if risk and not q.why else ASH,22,3)
		quote_item(Rect2(ox,end_y-141.,iw*.49,40.),"war","withdraw" if town.get("guard",false) else "guard",id)
		quote_item(Rect2(ox+iw*.51,end_y-141.,iw*.49,40.),"war","levy",id)
		quote_item(Rect2(ox,end_y-93.,iw,42.),"war","take",id,"",true)
		button(ox,end_y-43.,iw,41.,"查看军工和动员","desk:plans:mobilise",4,"shield","调拨经费或查看地区行动条件。",false,16)

func council_book(id:String):
	var t=g.c.towns[id]
	var city=id in A.CITIES
	if not t.rule:chain_of_command(id);return
	var original=t.total
	var duty=g.P.people(t)
	column_value(oy+23.,"公所负责","%d 人"%duty,HONEY,20)
	column_value(oy+61.,"原住民 / 新住户","%d / %d 人"%[original,t.sheltered])
	column_value(oy+99.,"当地库存","%d 份口粮"%t.food)
	column_value(oy+136.,"交接前产粮 / 配发" if t.handover and not t.days_held else "昨日产粮 / 配发","%d / %d 份"%[t.get("last_yield",0),t.get("last_supply",0)],STEELY)
	column_value(oy+172.,"短缺","%d 人"%t.scarcity if t.scarcity else "全数配齐",DANGER if t.scarcity else ICE)
	column_value(oy+209.,"连续失联","%d 天"%t.outage,DANGER if t.outage else PAPER)
	column_value(oy+245.,"当地争议","%d / 8"%t.unrest,DANGER if t.unrest>=3 else PAPER)
	bar(ox,oy+263.,iw,clampf(t.unrest/8.,0.,1.),CLAIM,5.,8)
	var words="每年入冬要付"+R.bill(g.upkeep(id))+"。"
	if g.public_delivery(id):words+=g.public_delivery(id)
	elif t.get("crisis",false):words+=g.P.DISPATCH[id][2]+"停工，每隔 14 天争议升一级。"
	elif not t.handover:words="先回「管辖」办理公共供给交接。否则公所将逐步收回管理权。"
	elif t.get("depot",false):words+=g.depot_note(id)+"累计接济 %d 人次。"%t.refuge
	elif city:words+=("当地还有 %d 个未预留的空位。"%(g.headroom(id).extra-t.claim) if g.headroom(id).extra>t.claim else "按现行标准，能住的床位都已分完。")
	else:words+="从当地仓库拿出 36 份粮，能让 12 位邻居住上三天。"
	prose(ox,oy+301.,iw,words,16,PAPER,23,4)
	if city:button(ox,end_y-145.,iw,42.,"查配额和迁入名单","sheet_at:relations",1,"people","按当地的容量重新计算。")
	else:quote_item(Rect2(ox,end_y-145.,iw,42.),"war","shelter",id,"",true)
	quote_item(Rect2(ox,end_y-95.,iw,41.),"war","repair" if t.handover else "relieve",id)
	button(ox,end_y-44.,iw*.49,43.,"返回管辖页","sheet_at:command",4,"back")
	button(ox+iw*.51,end_y-44.,iw*.49,43.,"各地收支","desk:handover",2,"book","查看全镇和各处公所的交接与库存。")

func place_card():
	var chart=a.chart
	var id=chart.selected
	if id=="":return
	var state=chart.page
	if chart.page=="upgrade" and g.road_rank(id)>=2:state="link"
	var key=id+"/"+state+"/"+g.team_at(id).get("stage","")
	leaf("brief",key,15,"drawer",Vector2(w,h*.5))
	header_plate(id)
	if id not in s.explored:departure_page(id,"find");return
	match state:
		"link":base_page(id)
		"upgrade":departure_page(id,"link")
		"relations":partner_info(id)
		"allocate":quotas(id)
		"command":chain_of_command(id)
		"government":council_book(id)
		_:departure_page(id,"visit")

func small_links():
	if not s.complete and not s.ended and not g.parties().size():return
	var x=w-287.
	var top=89.
	if s.ended:
		button(x,top,265.,43.,"查看战役回顾","desk:results",1,"flag","核对交接和居民保障。")
		button(x,top+53.,265.,43.,"回到主菜单","return_title",2,"back")
		return
	if a.lens!="":return
	if s.complete:
		var plaque=Rect2(x,top,265.,60.)
		metal(plaque,Color("171d25f3"),BRASS,5.,true)
		occupy(plaque)
		for i in 4:
			var k=["study","vote","plans","routes"][i]
			var cmd="desk:"+k
			var col=HONEY if hover==cmd else PAPER
			var xx=x+5.+i*64.
			icon(["science","law","gear","flag"][i],xx+31.,top+17.,20.,col)
			mid(xx,top+47.,62.,["科研","议会","工程","战役"][i],15,col)
			hit(Rect2(xx,top+3.,61.,52.),cmd,["排研究顺序、看进度和带教","向代表解释提案、协商条件并表决","培训、拨款和投运","查看当下任务和三种胜利"][i])
		top+=71.
		if g.c.queue.size():
			var id=g.c.queue.front()
			var prog=g.c.theory.get(id,0)/float(D.TECH[id][1]*g.TICK)
			var title=D.TECH[id][0]
			var reason=g.institute_issue(id)
			var words="%d%%"%floori(100.*prog) if prog<1. else "试制"
			if prog>=1.:
				prog=minf(1.,g.c.tests.get(id,.0)/(int(id.right(1))*2.))
				words="试 %d%%"%floori(prog*100)
			if reason!="":words=g.research_pause(id)
			var r=Rect2(x,top,265.,44.)
			metal(r,Color("141b21ed"),SEAM,4.)
			text(x+13.,top+24.,title,16,IVORY,165.,0,sans_bold)
			right(r.end.x-13.,top+24.,80.,words,15,GOLD,sans_bold)
			bar(x+7.,r.end.y-7.,251.,prog,HONEY,2.5)
			hit(r,"desk:study:"+id,reason+" 当前进度 %d%%。"%floori(prog*100.) if reason else g.research_summary()+"。"+g.research_time(id))
			top+=53.
		elif g.count_kind("lab"):
			var open=g.c.tech.size()<D.TECH.size()
			button(x,top,265.,40.,"安排新课题" if open else "全部课题已完成","desk:study",4,"science","查看已完成的技术和科研站值班情况。",false,16)
			top+=49.
	for t in g.parties():
		var r=Rect2(x,top,265.,49.)
		metal(r,Color("111923f4"),BRASS,4.,true)
		icon("world",x+22.,top+25.,24.,HONEY)
		text(x+43.,top+21.,A.name_of(t.id),15,IVORY,198.,0,sans_bold)
		text(x+43.,top+40.,g.party_part(t)+"    还需约 "+R.span(g.party_time(t)),14,FROST,218.)
		hit(r,"region:"+t.id,"在地区图上查看这支队伍。")
		top+=54.
	for k in g.c.front:
		var r=Rect2(x,top,265.,39.)
		metal(r,Color("271919f8"),JUNCTION,4.)
		icon("shield",x+21.,top+19.,22.,CLAIM)
		text(x+41.,top+26.,A.name_of(k)+"  ·  "+{"out":"行军","back":"返程","dispute":"地区冲突"}[g.c.front[k].phase],16,IVORY,216.)
		hit(r,"region:"+k,"查看当地情况")
		top+=44.
