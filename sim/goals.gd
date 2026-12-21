extends RefCounted
## Read-only town objectives. A step points at an existing control. Navigation
## never dispatches a crew, spends a resource or accepts an event for the player.
const D=preload("res://data/catalog.gd")
const W=preload("res://data/wording.gd")
const FOLDERS=[["town","开局与经营","firstlight"],["science","科技胜利","works"],["compact","外交胜利","under"],["district","征服胜利","embers"],["final","过冬与交班","stoker"]]
const TABS=["当前要紧的事","科技 · 地表城市","外交 · 共同安置","征服 · 地区管辖","过冬与交班"]
const JOB_NAMES={"water":"供水","food":"农务","rail":"运输","heat":"司炉"}
var groups={}
var lists=[[],[],[],[],[]]
var g
var s
var q
var measure={}
var current=""
var urgent=""
var urgent_link={}
var hint=""
var lead=""
var focus_step={}
var section=0
var subject=""

func step(title:String,done:bool,progress:String,how:String,label:String,action:String,mark:="",waiting:=false,absent:=false)->Dictionary:
	return {"title":title,"done":done,"status":progress,"why":how,"label":label,"go":action,"mark":mark,"wait":waiting,"closed":absent}

func put(folder:int,key:String,title:String,summary:String,date:String,steps:Array):
	var count=0
	var skipped=0
	var first=-1
	var waiting=-1
	for i in steps.size():
		var row=steps[i]
		if row.done:count+=1
		elif row.closed:skipped+=1
		elif row.wait:
			if waiting<0:waiting=i
		elif first<0:first=i
	var won=count==steps.size()
	var done=count+skipped==steps.size()
	if first<0:first=maxi(0,waiting)
	groups[key]={"folder":folder,"key":key,"title":title,"summary":summary,"date":date,"steps":steps,"count":count,"complete":won,"settled":done,"missed":skipped,"next":first}
	lists[folder].append(key)

func update(game,estimate:Dictionary):
	g=game
	s=g.s
	q=estimate
	groups={}
	lists=[[],[],[],[],[]]
	measure=g.qualify()
	opening()
	village()
	science()
	compact()
	district()
	last_days()
	urgent=""
	urgent_link={}
	var alarm=g.urgent_problem()
	if not alarm.is_empty() or s.next_review>0:
		var item=g.objective()
		urgent=item[0]
		urgent_link=step(item[0],false,"现在",item[2],item[3],"page:"+item[4])
	elif q.hot.gap>0:
		var why=g.shortage_reason(q.hot,-1,q.next.coal)
		urgent=why[0]
		urgent_link=step(urgent,false,"现在",why[1],why[2],why[3],why[4])
	elif q.agri.limited and q.food_prod<q.food_use:
		urgent="温室缺水，粮食在减产"
		urgent_link=step(urgent,false,"现在","每半天灌溉还缺 %d 份水。先查融雪和配水，也可以给泵房增派人手。"%(q.distribution.farm_need-q.distribution.farm),"查看水量分配","page:supply:8")
	elif g.filter_available() and g.quota_data().gap>0:
		urgent="第七城缺水"
		urgent_link=step(urgent,false,"现在","启动备用净水机或扩建水厂。先让已经入住的居民领足水。","去看水账","page:summit","do:agenda:filter")
	var pinned=s.services.get("pin","")
	current=pinned if pinned in groups else ""
	if current=="":
		if s.tracking>=0:current=next_group(s.tracking+1)
		elif s.turn>=D.SEAL:current="weather" if s.turn<D.REOPEN else "review"
		else:current=next_home()
	var active=groups[current]
	lead=active.title
	focus_step=active.steps[active.next]
	hint=focus_step.why
	if active.settled:
		if current==pinned:
			focus_step=step(active.title,true,"已办","打开目标，可以换一件事跟进。","选择下一项","page:goals")
		else:
			focus_step=step("为封山留出余量",false,"长期","检查管网、煤和存粮。预演一次封山，看看哪条街会先冷下来。","预演封山","page:supply:4")
		hint=focus_step.why
	if urgent!="":lead=urgent;focus_step=urgent_link;hint=focus_step.why

func next_group(folder:int)->String:
	var list=lists[folder]
	for key in list:
		var group=groups[key]
		if not group.settled and not group.steps[group.next].wait:return key
	for key in list:
		if not groups[key].settled:return key
	if folder in [1,2,3]:return next_group(4)
	return list[-1]

func next_home()->String:
	if s.resident_total==0:return "review"
	if s.turn<6:
		for key in ["water","electric"]:
			if not groups[key].settled:return key
	if q.water_gap>0 or q.water_prod<q.water_use and s.stock.water<q.water_use*3:return "water"
	if q.food_gap>0 or (s.stock.food<q.food_use*4 and q.food_prod<q.food_use and not g.stocked_until_train(q)):return "food"
	if s.strata.stock<4700 and s.strata.survey<0 and s.strata.explored<4 and not g.sealed():return "mines"
	if q.hot.gap>0 and not groups["winter"].settled:return "winter"
	if s.closure and s.waitlist>0 and not s.school_use:return "station"
	if s.closure and not g.flag("account"):return "waterworks"
	if not groups["electric"].settled:return "electric"
	if s.study_auto.is_empty() and not g.tech("D2"):return "food"
	if not g.fixed("bypass") and g.planned("bypass")==0:return "winter"
	if not g.built("grain") and g.planned("grain")==0:return "food"
	if not g.built("farm") and g.tech("D2") and g.planned("farm")==0:return "food"
	if s.turn>=D.SEAL-730:return "weather"
	if measure.spare<4 and (s.turn>=730 or (g.planned("grain") or g.built("grain"))):return "succession"
	if s.turn>=D.CEASE:return "review" if measure.common and measure.wins.size() else "paths"
	if not g.tech("E1") and not "E1" in g.study_plan():return "valley"
	if g.tech("E1") and s.visited.is_empty():return "valley"
	if g.stocked_until_train(q) and s.turn<28:return "food"
	return "station" if s.turn<1510 else "paths"

func task_study(id:String,label:String,why:String):
	var name=D.TECH[id][0]
	var ready=g.tech(id)
	var known=id in g.study_plan()
	var current_id=id
	var work=g.study_plan(id)
	for k in work:
		if g.study_complete(k):current_id=k;break
		if k in s.studies:current_id=k;break
	var state="已掌握" if ready else "还没安排"
	var target="research:"+id
	var mark="do:course:"+id
	var jump="研究"+name
	var blocked=false
	if ready:
		jump="查看技术"
		mark=""
	elif known:
		target="research:"+current_id
		jump="看研究进度"
		if g.study_complete(current_id):
			state="等试制"
			var bad=g.trial_block(current_id)
			why="先试制「"+D.TECH[current_id][0]+"」。"+(bad if bad!="" else "试制要用 "+W.price(g.tech_cost(current_id))+"。")
			mark="do:trial:"+current_id
			jump="看试制要求"
		elif not g.study_slots():
			state="缺人"
			why="工务试验所没人。点加号派 10 人。人手不够，可以从别处调人。"
			target="inspect:lab"
			mark="do:assign:lab:1"
			jump="去派人"
		else:
			blocked=true
			state=current_id+"   "+g.study_label(current_id) if current_id in s.studies else "已排入计划"
			why="先做「"+D.TECH[current_id][0]+"」。完成试制后，试验所会接着研究后面的课题。" if current_id!=id else "试验所在做「"+name+"」。等研究完成，留一支工程队和 "+W.price(g.tech_cost(id))+" 试制。"
			mark=""
	elif not ready:
		why+="选中课题，点「排入研究计划」，试验所会先做缺的基础课题。"
	return step(label,ready,state,why,jump,target,mark,blocked)

func build_step(id:String,title:String,why:String):
	var plot=id in D.PLANTS
	var def=D.PLANTS[id] if plot else D.REPAIRS[id]
	var place="building:"+id if plot else "inspect:"+def[6]
	var mark="place:"+id if plot else "do:repair:"+id
	var name=def[0]
	var button="选择地块" if plot else "去"+g.place_title(def[6])
	var ok=g.built(id)>0 if plot else g.fixed(id)
	if ok:return step(title,true,"已建成" if plot else "已完工",why,"查看工地" if plot else "查看设施","page:build" if plot else place)
	for task in s.construction:
		if task.id==id:
			var details="工程队已接手，"+g.expected_finish(task)+"。打开工单可查人手和剩余工期。"
			return step(title,false,"施工 %d%%"%floori(100*g.work_ratio(task)),details,"看施工进度","page:works","",true)
	var plan=g.works_order(id)
	var condition=def[4]
	if condition!="" and not g.tech(condition):
		return task_study(condition,title,"先学会「"+D.TECH[condition][0]+"」。")
	var tag="待开工"
	var cost=W.price(plan.cost)
	if plan.why!="":
		if g.free_crew()<1:
			tag="缺工程队"
			why="工程队正在忙。等他们完工，或在劳动力页给工程队再调 10 人。"
			return step(title,false,tag,why,"看人手和工地","page:works","",true)
		tag="缺材料"
		var missing="parts" if s.stock.parts<plan.cost.parts else "steel"
		return step(title,false,tag,plan.why.trim_suffix("。")+"。先在生产调节页多分些工时给"+W.NAMES[missing]+"。","查材料收支","stock:"+missing,"tab:6")
	var need="需要 "+cost+"，人到齐后要干 "+g.duration_text(plan.duration*720)+"。"
	return step(title,false,tag,why+need,button,place,mark)

func opening():
	var crews=g.workers_here("pump")
	var enough=q.water_prod>=q.water_use+q.industry_need
	var moving=g.crew_at("pump").size()>crews
	var covered=crews>=4 or q.pump
	var how="点「从煤场调 10 人」。他们走到泵房后，每 12 小时能多打 600 份水。"
	if moving:how="工人正在赶往泵房。让时间继续走，等他们到了，再看每小时打出的水够不够用。"
	elif not g.crew_at("coal").size() or s.jobs.mine<2:how="点「从别处调人」，选一个有富余人手的地方，调 10 人来泵房。"
	elif covered:how="人手够了。电泵通电后，水池快满时可以调回一部分运水工。"
	var pump_title="给泵房补足人手" if not q.pump else "让电泵继续工作"
	put(0,"water","先让镇上有水喝","停电后，镇里一直靠人打水。开局三十人每半天只能打 1,800 份水，镇民需要 2,400 份。","尽量在存水见底前补齐",[
		step(pump_title,covered or enough,"电泵运转" if q.pump else ("赶路中" if moving else "%d / 40 人"%(crews*10)),how,"去河东泵房","inspect:pump","do:transfer:coal,pump" if not covered and not moving and s.jobs.mine>=2 else "",moving),
		step("让出水赶上用水",enough,"%s / %s 份"%[W.digits(q.water_prod),W.digits(q.water_use+q.industry_need)],"新调来的工人还没到。等他们开始打水，再看每半天的出水量能不能赶上用水量。" if moving else ("这是每半天的出水和用水。可以再派人打水，也可以修好发电机，给净水泵通电。" if not q.pump else "电泵已经在抽水。打开水账，看看工厂和温室还要分走多少。"),"查看水账","stock:water","account:item:water",moving),
		step("给居民留半天的水",s.stock.water>=q.water_use,"%s / %s 份"%[W.digits(s.stock.water),W.digits(q.water_use)],"让出水多于用水，多余的水会流进水池。快要断供时，可以在生产调节页允许烧煤融雪。","调整融雪","page:supply:6","do:melt:always",enough or moving)])
	var made=g.fixed("generator")
	var lamp="L" in s.grid
	var wanted=g.flag("want_coal")
	var passed=s.turn>=6
	var unload=g.flag("first_delivery")
	var steps=[build_step("generator","修复旧发电机","机组修好后，净水泵和旧机床会先通电。")]
	var full=s.set_power.size()>=g.circuit_limit()
	if not passed and wanted:
		steps.append(step("给北站腾一路电",made and (lamp or not full),"已有空位" if made and (lamp or not full) else ("等发电机" if not made else "没有空位"),"发电机修好后，点「断开  旧机床」。保留净水泵，车间可以暂时靠手工干活。","去变电房","inspect:grid","do:circuit:M" if full else "",not made))
		steps.append(step("点亮北站灯",lamp,"灯已亮" if lamp else "还没亮","在变电房点「接通  北站灯」。让灯一直亮到夏 4 日早上 6 点。","安排电路","inspect:grid","do:circuit:L" if not lamp else "",not made or full))
	if wanted and (not passed or unload):
		steps.append(step("接到第一车煤",unload,"已卸下 220 份" if unload else "夏 4 日 06:00","煤车会在第三夜过桥，天亮时把 220 份煤送进煤仓。到时能在收支里看到。","查看煤仓","stock:coal","",true))
	else:
		steps.append(step("向灰岭另筹煤炭",s.stock.coal>=330 or s.voyages.any(func(job):return job.id=="grey"),"现存 "+W.amount("coal",s.stock.coal,false),("煤车已经过站。" if passed else "这趟车不会停靠。")+"去区域地图找灰岭，签一份换煤的合同。","看灰岭的报价","visit:grey","do:trade:grey"))
	put(0,"electric","让北站亮灯" if wanted and not passed else "供电和煤车","司机只认站台上的灯。水泵、机床和北站都要电，旧机组起初只能同时带两路。" if wanted else "这回没有约司机停车。先修机组、保住水泵，再看看镇上存的煤够不够烧。","夏 4 日 06:00 前" if not passed and wanted else "先保住水泵和锅炉",steps)
func village():
	var food_steps=[]
	var train=g.food_train()
	var wagon=""
	if train>0:wagon="下一车 25,200 份粮会在 "+g.display_moment(train*720)+" 到站。"
	elif s.turn<28:wagon="两趟粮车都到过了。" if s.docket.second_train else "第二车粮已经留给南坡了。"
	if s.turn<28:
		var enough=(s.stock.food+(25200 if s.turn<10 else 0)+(25200 if s.docket.second_train and s.turn<24 else 0))>=ceili(q.food_use*(28*720-g.time_now())/720.)
		var need=train>0 and not g.stocked_until_train(q)
		var ok=enough and not need
		food_steps.append(step("撑到首夏 15 日开收",ok,"够到开收" if ok else "还得筹粮",wagon+("先留足全镇的口粮，别把仓里的粮都拿去换东西。" if ok else "到应急调拨页，用 140 份煤换 15,000 份口粮。"),"查粮账" if ok else "去换粮","stock:food" if ok else "page:supply:1","" if ok else "do:exchange:food"))
	var field=q.agri.field_teams
	food_steps.append(step("给农站留人收粮",field>0,"%d 人在岗"%(field*10),"农站第一年夏 15 日 06:00 开收。之后，只要有人就陆续收粮，冬天改去地窖采菇。","看四季收成" if field>0 else "去农站派人","page:supply:7" if field>0 else "inspect:farm"))
	food_steps.append(task_study("D2","研究余热温室","冬天收成少，温室能让镇上吃到新鲜菜。"))
	food_steps.append(build_step("grain","建种粮筒仓","原先的粮仓太小，建筒仓能多存 180,000 份粮。"))
	if g.tech("D2"):food_steps.append(build_step("farm","建第一座温室","尽量选向阳坡，同一组人能多收些菜。"))
	if g.built("farm"):
		var dest="page:crew"
		for k in s.budget:
			if s.budget[k]=="farm":dest="inspect:site_"+str(k);break
		food_steps.append(step("给温室派 10 人",q.agri.active>0,"%d 座在收粮"%q.agri.active,"温室完工时先派待命工人，再看农站能否调出一组。若还没人，点「从别处调人」。人齐后检查水和暖气。","去温室",dest))
	if s.turn>=28:
		food_steps.append(step("尽量让收成赶上消耗",q.food_prod>=q.food_use,"%s / %s 份"%[W.digits(q.food_prod),W.digits(q.food_use)],"每 12 小时先让农站和温室把粮送来，再核对居民领了多少。冬季允许吃存粮，有缺口也能向南坡买粮。","看收支","stock:food"))
	put(0,"food","让粮仓撑过冬天","先算清下一车粮什么时候来，能不能接到农站开收。接下来的冬天有九十天，秋收时就得留足余粮。","每年秋末前备好粮食",food_steps)
	var enough_coal=s.stock.coal>=q.hot.burn*6
	var f=q.hot.short[0]
	put(0,"winter","把暖气送到西口街","老支管太细，炉子再旺也送不过去。先看锅炉有没有余力，再看热在哪一段送不过去。","第一年冬季前尽早动工",[
		build_step("bypass","给西口街再铺一条管","在旧支管旁接上旁路，输送上限从 10 份提高到 16 份。"),
		step("留下司炉工",g.workers_here("boiler")>0,"%d 人在岗"%(g.workers_here("boiler")*10),"锅炉房至少留 10 人。供热不够时，每多一组人，锅炉每 12 小时就能多供 6 份热。","去锅炉房","inspect:boiler"),
		step("给锅炉留三天的煤",enough_coal,W.amount("coal",s.stock.coal,false),"按当前炉火算，三天要用 "+W.amount("coal",q.hot.burn*6)+"。发电和融雪还要另留。","看煤炭收支","stock:coal"),
		step("让西口街领够暖气",f==0,"%d / %d 份"%[q.hot.received[0],q.hot.need[0]],"点热网看西口街，再沿着管道查损耗。支管够宽却还缺热，去锅炉房增派人手或补煤。","查看热网","mapview:heat"),
		step("让其余两条街也暖起来",q.hot.short[1]+q.hot.short[2]==0,"还缺 %d 份热"%(q.hot.short[1]+q.hot.short[2]),"查看分区阀门，先把有余温的街区调低一档，给最冷的街区留些热量。","调整阀门","page:supply:5")])
	var mine=g.mine_quote()
	var stock=s.strata.stock
	var pending=s.strata.survey>=0
	var next="B5" if s.strata.explored==3 else "B3" if s.strata.explored>=1 else "B1"
	var steps=[]
	if s.strata.explored<4:
		steps.append(task_study(next,"准备下一层的勘探技术","查清矿层之前，要先学会「"+D.TECH[next][0]+"」。"))
		steps.append(step("派矿工勘探",pending,"取样中" if pending else "剩 "+W.amount("coal",stock,false),"报告预计在 "+D.date(s.strata.survey)+" 送到。" if pending else ("到煤场点勘探。要用 "+W.price(mine.needs)+"。" if mine.why=="" else mine.why),"查看矿层","page:mine","do:mine:survey"))
	steps.append(step("给煤仓找后备来源",s.strata.joint>0 or stock>4700,"%d 批待交付"%s.strata.joint,"向灰岭贸易或签联采合约。联采要求灰岭信任达到 50，还得先研究标准货运接头。","看灰岭的报价","visit:grey","do:trade:grey"))
	steps.append(step("让煤场跟上炉火",q.coal_prod>=q.hot.burn+q.melt+q.gen,"%d / %d 份"%[q.coal_prod,q.hot.burn+q.melt+q.gen],"比较未来半天的产量和用量。存煤充足时可以放慢开采，先把工人调去忙别的。","调整储煤目标","page:supply:6"))
	put(0,"mines","矿层还能采多久","煤仓里有煤，井下却可能快空了。新矿层要先勘探，等报告到了才知道能再采多少。","趁井下还有煤就开始勘探",steps)
	var waiting=int(s.waitlist)
	var left=s.in_transit
	if s.closure:
		put(0,"station","站台上留下的人","地下城停收了。已经落户的居民不会被退回，等在北站的人还需要住处。","先安顿暂住居民",[
			step("安顿候车的人",waiting==0,"%d 户等安置"%waiting,"先看看还有多少人没住处。可以建职工住宅，成批安顿候车居民。","查看安置","waiting"),
			step("处理申诉",s.objections==0,"%d 户待处理"%s.objections,"去人口页复核申请，或在联席会议里拨出补偿。解决了多少户，要看备好的物资和住房。","查看申诉","waiting:appeals"),
			step("核对下车回执",left==0,"%d 人在途"%left,"还在路上的人要吃镇里带去的粮。接收方送来回执，安置才算办完。","查看人口","register","",left>0)])
	else:
		put(0,"station","等山里来信","庇护所偶尔会给出几个空位。先备好车和顶班的人，有了邀请，再决定要不要送人走。","邀请到达时会停下来",[
			step("留人接车",g.at_work("rail")>0,"%d 人在岗"%(g.at_work("rail")*10),"北站至少留 10 人。想让下季多开一趟车，可以再加 10 人。","去北站","inspect:north"),
			step("给调度员找个接班人",s.handover.rail,"有人接班" if s.handover.rail else "余 %d 季"%s.training.rail[0] if "rail" in s.training else "尚未带徒","到学校，在「调度」一行点「跟班试岗」。有人上车离镇，车站也能照常运作。","去学校","page:school","do:train:rail","rail" in s.training),
			step("等地下城的消息",s.underground>0,"%d 人已到达"%s.underground,"名额没有固定班次。可以先安排生产、考察和带教。收到邀请时，镇里会等你答复。","看迁居进度","waiting","",true)])
	put(0,"paths","想想镇子的将来","可以一边在地表建城，一边同山里谈，或争取地区管辖。跟踪哪一条都不会关掉其他路。","所有路线都要过完极点",[
		step("培养三门外来专业",measure.mastery>=3,"%d / 3 门"%measure.mastery,"在图上找旧大学、热泉井场、山地种质库。让本地学生接过老师傅的工作。","看科技路线","page:goals:1"),
		step("赢得两个外镇的委托",g.partners().size()>=2,"%d / 2 个"%g.partners().size(),"先让两个地表聚落信任我们。停收后，代表才会正式委托回风镇去谈名额。","看外交路线","page:goals:2"),
		step("接管后保障原有居民",measure.ground>=2 or measure.activated>0,"%d 处已接管"%measure.places,"可以接管一座地下城，或两个地表聚落。接手后的食品、净水和医疗都要有人管。","看征服路线","page:goals:3")])
func training(id:String):
	var name=g.DUTY[id]
	var subject_title="培养"+name+"接班人" if id in JOB_NAMES else "培养本地的"+name+"人才"
	var graduate=id in s.grads and g.employed(s.grads[id])
	var auto=id=="water" and g.tech("C4") and s.handover.get("water",false)
	if graduate or auto:
		return step(subject_title,true,"已自动化" if auto else "能独立值班","接班人已经能独立上岗。有人迁走或离岗时，再回来核对。","查看带教","page:school")
	if s.school_use and g.law("L04")!=0:
		return step(subject_title,false,"校舍有人住","先安置住在教室里的居民，再修复旧校舍。也可以在公议厅通过带薪学徒法，让学徒在岗位上学。","去看校舍","inspect:school")
	if id in s.training:
		return step(subject_title,false,"还要 %d 季"%s.training[id][0],"学徒已在跟班。每季末核对一次，别让老师和学徒断了联系。","查看带教","page:school","",true)
	if id in D.FINDS and not g.master_available(id):
		return step(subject_title,false,"缺导师","去"+D.FINDS[id][0]+"，谈好带教方式，等考察队带回档案和导师。","查看考察","visit:"+id,"do:explore:"+id,true)
	if id in D.FINDS and g.built("lab")==0:
		return step(subject_title,false,"需要分院","建技术分院安顿师生，到山谷学校为本地学徒开课。","规划分院","building:lab","place:lab",true)
	var limit=1+g.built("lab")+int(g.law("L04")==1)+g.bonus("lesson_slots")
	var full=s.training.size()>=limit
	var note="在山谷学校找到「"+name+"」，点「跟班试岗」。本地带教要两季，花 5 份建材和 3 个零件。"
	if id in D.FINDS:note="在山谷学校选「"+name+"」让学徒跟班。本地聘任要两季，两地合办或异地进修要三季。"
	if full:note="现在的班都满了。等学徒毕业，或增建技术分院，多开一个班。"
	return step(subject_title,false,"班已满" if full else "尚未开班",note,"查看学校","page:school","do:train:"+id,full)

func expedition(id:String):
	var site=D.FINDS[id]
	var present=g.master_available(id)
	var label="去"+site[0]+"找"+site[5]+"导师"
	if present:return step(label,true,"已取得资格","档案和带教安排已落实。下一步在山谷学校培养本地学徒。","去学校","page:school","do:train:"+id)
	if id in s.exploring:
		var route=s.exploring[id]
		var out=route.phase=="scout"
		return step(label,false,"考察队在路上","预计 "+D.date(route.at if out else route.back)+(" 到达。到现场后，选一种有人带教的安排。" if out else " 回镇。人和档案到达后才能开班。"),"看行程","visit:"+id,"",true)
	if not g.tech("E1"):return step(label,false,"先修雪道","先研究「雪道与修车棚」，完成后再到区域地图出发。","看雪道研究","research:E1","do:course:E1",true)
	var plan=g.expedition_plan(id)
	var note="单程约 %d 天。带上 "%plan.days+W.price(plan.cost)+"，选「派出考察队」。"
	if plan.why!="":note=plan.why+"。等条件齐备后，再派一组人出发。"
	return step(label,false,"还没出发" if plan.why=="" else "暂缓",note,"查看"+site[0],"visit:"+id,"do:explore:"+id,not plan.why.is_empty())

func science():
	var empty=step("给分院派研究员",g.study_slots()>=2,"%d 项可同时做"%g.study_slots(),"分院和工务试验所都要有人。打开「逐栋派人」，两处各留 10 人，就能同时研究两项技术。","逐栋派人","page:crew:1","",g.built("lab")==0)
	for key in s.budget:
		if s.budget[key]=="lab" and g.workers_here("site_"+key)<1:empty.go="inspect:site_"+key;empty.mark="do:assign:site_"+key+":1";break
	var travel=[task_study("E1","把雪道修通","雪道修好了，考察队才能走到远处的旧校区和井场。")]
	for id in ["college","springs","seeds"]:travel.append(expedition(id))
	put(1,"valley","把镇外的老师请来","本镇的工程师能让旧机器转起来。要扛过极点，还缺材料、深层能源和农业三门本事。","考察队要赶在封山前回来",travel)
	var classes=[build_step("lab","给师生建技术分院","分院能安顿外来的老师。")]
	for id in ["college","springs","seeds"]:classes.append(training(id))
	if g.built("lab")>0 and g.study_slots()<2 and measure.mastery<3:classes.append(empty)
	put(1,"learn","让本地人学会接手","带回档案还不够。老师会离开，三门课都要有人学成，才能在镇上把活接下去。","最迟在第 20 年入冬前学成",classes)
	var road=g.tech("E6") or ("E6" in s.study_auto and not "A6" in s.study_auto)
	if g.tech("A6") and g.built("geo"):road=false
	var still=s.turn<D.SEAL
	var built=measure.project
	var engines=[]
	if not built:
		var key="E6" if road else "A6"
		engines.append(task_study(key,"研究运夏线" if road else "研究深层热岩井群","两种方案可以一起研究，建成其中一套就够。"))
		if road or g.tech("E6"):
			engines.append(build_step("exchanger","修建换热储库","暖季得把热存起来。"))
			engines.append(build_step("train","改造蓄热列车","封山后储库只能靠谷内运转。"))
		else:engines.append(build_step("geo","建深层热岩井","投用前还要给深井泵留一路电。"))
		engines.append(step("也可以改走"+("热岩井" if road else "运夏线"),false,"备选","这两套工程任选其一。直接把另一个研究目标排进计划，原来做完的研究不会丢。","看另一方案","research:"+("A6" if road else "E6"),"",true,true))
	else:
		engines.append(step("建成一套供热工程",true,"已建成","封山不是终点。最后七夜要看有没有真正供上热。","查看供热","page:supply:2"))
		if g.g_source():
			engines.append(step("往储库里存热",s.stock.heat>0,W.amount("heat",s.stock.heat,false),"入冬前给机床和北站送电，换热站、机修和铁路都要有人值守。打开储热账，查看实际存入量。","看储热收支","stock:heat"))
		if g.built("geo"):
			engines.append(step("让深井真正出热",q.hot.geo>0,"每半天 %d 份热"%q.hot.geo,"给深井泵供电，还要给热岩井派一组人。分不到电时，可以先断开一条闲置线路。","分配电力","inspect:grid","do:circuit:V" if "V" not in s.grid else ""))
	engines.append(step("给最后七夜供热",measure.ran,"%d / 7 夜"%s.services.victory.get("nights",0),"最后七夜每天都要靠深井或运夏线向热网送热。平时可以先用封山演习找出最冷的那条街。","做封山演习","page:supply:4","",true))
	engines.append(step("让至少一半的人在地表过冬",measure.surface*2>=measure.u,"%s / %s 人"%[W.digits(measure.surface),W.digits(ceili(measure.u*.5))],"按受托人数计算。把中途迁走的人也考虑进去，留足地表的房屋、净水、热和粮。","看全镇人口","register"))
	if not still:
		engines.append(step("封山前做好准备",s.storm_prep,"已赶上" if s.storm_prep else "错过期限","封山时，热源和三门专业必须已经就绪。错过了还能核对其他路线。","看过冬条件","page:goals:4","",false,not s.storm_prep))
	put(1,"engines","让地表城市熬过极点","可以打热岩井，也可以让列车把夏天的热带回来。选中一条研究计划，就能在这里继续查看对应工程。","第 20 年冬季前建好热源",engines)

func contact(key:String):
	var score=s.relations[key]
	var name=D.TOWNS[key][0]
	var signed=key in g.partners()
	var pitch="和"+name+"签一笔贸易，按时交货能多 5 点信任，送到援助物资能多 10 点。"
	var mark="do:trade:"+key
	if score>=60:
		pitch="到区域地图点「争取地区委托」。签约时，至少给这个聚落留 80 个名额。" if s.closure else "对方信得过你。现在先保持往来，停收公告发出以后才能正式签委托。"
		mark="do:sponsor:"+key if s.closure else ""
	if key in s.mandates and not signed:
		pitch="委托暂时中止了。交货或援助能挽回信任，恢复到 45 点就能继续代表他们。"
		mark="do:trade:"+key
	if signed:
		pitch="已经签下委托。守住承诺，分配名额时要满足对方的最低份额。"
		mark=""
	if key in s.opponents or key in s.territory:
		pitch="这个聚落现在不能独立委托。可以先恢复关系，或者联系别的聚落。"
		mark=""
	return step("争取"+name+"的支持",signed,"已签委托" if signed else "信任 %d / %d 点"%[score,45 if key in s.mandates else 60],pitch,"去"+name,"visit:"+key,mark,(not s.closure and score>=60) or key in s.opponents or key in s.territory)

func compact():
	var partners=g.partners()
	var total=partners.size()
	var contacts=[build_step("embassy","建好联络公馆","有地方接待外镇代表，才能把大家请到一张桌子上。")]
	var ranked=partners.duplicate()
	var scores=[]
	for k in D.CONTACTS:
		var active=k in partners
		var blocked=k in s.opponents or k in s.territory
		var value="已委托" if active else "暂不能签" if blocked else str(s.relations[k])+" 点"
		scores.append(D.TOWNS[k][0]+" "+value)
		if not active and not blocked:ranked.append(k)
	ranked.sort_custom(func(a,b):
		if (a in partners)!=(b in partners):return a in partners
		if s.relations[a]!=s.relations[b]:return s.relations[a]>s.relations[b]
		return D.CONTACTS.find(a)<D.CONTACTS.find(b))
	for pos in 2:
		if pos<ranked.size():contacts.append(contact(ranked[pos]))
		else:contacts.append(step("再找一个能签委托的聚落",false,"联络中断","需要两座独立聚落的委托。先恢复往来，或者看看哪些聚落还能自己作决定。","看各镇近况","page:region","",true))
	var destination="seventh" if s.closure else ranked[0] if not ranked.is_empty() else "south"
	var earned=s.standing>=60
	var tip="跟地表聚落做生意，交货后能多 2 点地下声望。送去援助物资可多 3 点。北站还联系不上第七城。"
	if s.closure:tip="给第七城按约交货，地下声望能多 5 点。改送援助物资能多 10 点。车到才算。"
	if earned:tip="地下声望够了。接下来要让两座地表聚落签委托，还得查清第七城能腾出多少水。"
	contacts.append(step("让联合政府信任我们",earned,"%d / 60 点"%s.standing,tip,"查看第七城水账" if earned and s.closure else "看各镇的报价","page:summit" if earned and s.closure else "visit:"+destination,"" if earned else "do:trade:"+destination))
	put(2,"mandates","让各镇愿意托付","只要两座聚落签字。下面列出最有把握的两座，也可以在区域地图上另选。\n"+"　".join(scores),"已有 %d 个聚落委托，至少要 2 个"%total,contacts)
	var audit=g.flag("account")
	var developing=g.flag("water_works")
	var sign=g.meeting_failure()
	var expands=s.seventh_built
	var works=[step("拿到第七城的水账",audit,"水账已到" if audit else "等待公告" if not s.closure else "待核对","停收后，在联席会议的第七城水账页，拿 4 份建材和 1,500 份粮申请查账。","去看水账","page:summit","do:agenda:inspect",not s.closure),
		step("扩建第七城水厂",expands,"已通水" if expands else "施工中" if developing else "声望 %d / 50"%s.standing,"预计 "+D.date(s.notes.get("works_due",s.turn))+" 通水。" if developing else "查到账、地下声望达到 50 后，备 36 份建材、14 个零件和 1 趟车。动工后还要 47 天。","去水厂","page:summit","do:agenda:expand",not audit or developing),
		step("谈成第一批安置协议",s.rounds>0,"%d 批已签"%s.rounds,"先试分名额，检查各镇最少要多少席。签约要用 24 份建材、8 个零件和 1 趟车。" if sign=="" or s.rounds>0 else sign.trim_suffix("。")+"。各方同意后，在「一千个名额」页试分，再签字。","去谈名额","page:summit:1","",sign!="")]
	put(2,"waterworks","空着的床能不能住人","床位以外，还要核算水、粮、热和通风。让出配额可以救急，扩建水厂后才好谈更多城市的安置。","末班车前完成协议",works)
	var pending=s.services.partners_out.size()
	var floor=ceili(measure.u*.2)
	var list=[
		step("兑现两个聚落的份额",measure.signed>=2 and pending==0,"%d / 2 个已签收"%measure.signed,"先签下联合分配方案。外镇的名额要送达、签收，还要达到各自约定的最低份额。","查外镇回执","page:summit:4","",s.rounds==0 or pending>0),
		step("让两成受托居民落户",measure.deep>=floor,"%d / %d 人"%[measure.deep,floor],"每趟最多送 240 人。开站灯，派人接车，提前四天发车。对面发回回执才算落户。" if s.right>0 else "本镇还缺 %d 个名额。去联席会议谈下一批，或调整分配方案，别忘了外镇的份额。"%maxi(0,floor-measure.deep),"安排专列" if s.right>0 else "再谈名额","page:summit:2" if s.right>0 else "page:summit:1","",s.rounds==0),
		step("答复没能走的人",s.objections==0,"%d 户等答复"%s.objections,"公开复核候补名单，或到本镇安置页，拨 6,500 份粮和 11 份建材补偿。","去办安置","page:summit:2","do:agenda:objection"),
		step("守住各城的供养约定",s.region_ok,"供给正常" if s.region_ok else "出现断供","核对水账。居民收回原来的份额时，要用备用净水机或扩建水厂补齐。","看第七城水账","page:summit")]
	put(2,"trains","把纸上的名额变成住处","单城试点和联合安置分开计算。镇里发出多少张票、多少人上车、多少人真正住下，三个数常常不同。","末车要在封山前抵达",list)
func district():
	var owed=measure.activated>0 or measure.ground>=2
	var occupation=s.territory.size()>0
	put(3,"council","先算清要付的代价","动员占用工人，转产要动用民用物资。停战或改变计划随时都可以，但已经接手的地方仍然要供养。","停收前可以先恢复工业",[
		task_study("B3","掌握耐寒合金","城镇需要能在严寒中工作的工厂。"),
		build_step("foundry","安排工业转产","先核对机修厂和仓库的余量。"),
		step("核对动员开支",s.callup>0 or occupation,"%d 组已离岗"%s.callup,"停收后到地区管辖页查看。动员一组会让 10 人离开民用岗位，还要支出 80 份煤、19 份建材和 6 个零件。","核对开支","page:control","",not s.closure)])
	put(3,"steward","接手之后谁来供养","地区权属改变后，原有居民不会消失。得把当地人的供给算在前头，每个季节都要兑现承诺。","交接最晚要在春末核验前办妥",[
		step("接管一座地下城或两座地表聚落",occupation and (s.territory.has("seventh") or s.territory.size()>=2),"%d 处已接管"%measure.places,"在地区管辖页看各地现状。一次物资调拨不会带来管辖权，冲突也可能造成伤亡和停运。","看地区局势","page:control","",not s.closure),
		step("让当地至少四分之三的人领到物资",owed,"地下 %d 座，地表 %d 处"%[measure.activated,measure.ground],"交接时先核对原居民和欠下的物资。按期补给、安排救济，避免已经接手的地区断供。","检查当地账目","page:control","",not occupation),
		step("维持管辖直到春末",owed and s.turn>=D.END,"核验中" if s.turn>=D.REVIEW else "尚未到终春","春末最后 30 天不能中断供养。镇里的物资和工人也要留够，确保两边都能过冬。","看交班条件","page:goals:4","",true)])
	# Before the announcement the player can work towards either industry
	# or an agreement. No message or action implies a route commitment.

func last_days():
	var handoff=[]
	for id in ["heat","water","food","rail"]:handoff.append(training(id))
	put(4,"succession","有人接得了下一班","司炉、泵站、农务和调度都要有人能独立值班。学徒需要时间，老师傅还在的时候就得开始教。","尽量在封山前办好",handoff)
	var days=ceili(maxi(0,D.SEAL*720-g.time_now())/1440.)
	var seal=g.sealed()
	var transition="距封山还有 %d 天"%days if days>0 else "跨山列车停运" if seal else "山口已重新开放"
	var days_left=clampi(ceili((D.REOPEN*720-g.time_now())/1440.),0,90)
	var gap=maxi(0,(q.food_use-q.food_prod)*2*days_left-s.stock.food)
	var sets=[
		step("清点封山前的车次",s.turn>=D.SEAL or s.voyages.is_empty() and s.exploring.is_empty(),"%d 趟车可调度"%s.rail,"第 20 年冬季，所有常规跨山运输停运 90 天。让在路上的人和物资赶在封山前到站。","查运输日历","page:history:2"),
		step("把冬粮缺口算清",gap==0,"按现状够用" if gap==0 else "差 "+W.amount("food",gap,false),"这里只按当前产量和用量估算，还要考虑入冬后的减产。打开四季收成，按冬季的数额备粮。","看四季收成","page:supply:7"),
		step("查哪条街最先冷下来",q.hot.gap==0,"眼下够暖" if q.hot.gap==0 else "还缺 %d 份热"%q.hot.gap,"用现有的煤、设备和班表试过一个冬天。演习会指出最先缺热的街区，不动用真的存煤。","做封山演习","page:supply:4"),
		step("熬过极点最后七夜",s.turn>=D.REOPEN,"已度过" if s.turn>=D.REOPEN else "%d / 7 夜"%clampi(int((s.turn-(D.REOPEN-14))/2),0,7),"留好备用热源。每晚检查三条街的实收热量，优先照顾已经冷下来的街区。","看供暖","page:supply:2","",true)]
	put(4,"weather","封山后的九十天","能囤的只是粮和煤。井泵、锅炉、道路和人手，得在每场暴风雪里都能派上用场。",transition,sets)
	var min_people=ceili(measure.u*.75)
	var work=g.at_work("food")>0 and g.at_work("rail")>0 and (g.at_work("water")>0 or g.tech("C4"))
	var goal=measure.flags.has(true)
	var count=ceili(maxi(0,D.END-maxi(D.REVIEW,s.turn))*.5)
	put(4,"review","春末交班","每条出路都要过这一关。最后 30 天持续核对全镇的供给、安置和交班。满足的胜利路线会一起写进尾声。","第 20 年春季最后三十天",[
		step("给四个关键岗位安排接班人",measure.spare==4,"%d / 4 个岗位"%measure.spare,"复核已经毕业的人是否还在岗。自动泵站也要完成交接。","安排带教","page:school"),
		step("保证农务、运输和供水有人管",work,"有人值守" if work else "尚有空岗","给农站、北站和泵房都留一组人。泵站自动化以后，供水可以无人值守。","调派人手","page:crew"),
		step("保障至少四分之三的受托居民",measure.g>=min_people,"%d / %d 人"%[measure.g,min_people],"安置在地下的人也算在内。住处、水、粮、供暖都要持续有保障，不能靠最后一天补齐。","看全镇人口","register"),
		step("走通至少一条出路",goal,"已满足 %d 条"%measure.flags.count(true),"三条路线可以一起推进。科技看实际供热，外交看落户，征服看接管后的供养。","查看路线","plan:tab:0:paths","",true),
		step("把供给维持到交班",s.turn>=D.END and not s.audit_break,"曾有中断" if s.audit_break else "还要核对 %d 天"%count,"春末连续 30 天不能中断保障。封山后的欠账也要记清楚。","核对历年收支","page:history:4","",true)])

func reset():
	g=null
	s={}
	q={}
	groups={}
	current=""
	lead=""
	focus_step={}
