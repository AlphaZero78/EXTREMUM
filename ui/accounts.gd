extends RefCounted
## The dispatch ledger and its controls share the same book as the simulation.
const W=preload("res://data/wording.gd")
const Book=preload("res://sim/receipts.gd")
const D=preload("res://data/catalog.gd")
const ITEMS=["coal","water","food","steel","parts","heat"]
const ROUTES={"coal":["去煤场排班","crew_site:coal"],"water":["去泵房排班","crew_site:pump"],"food":["看农站收成","crew_site:farm"],"steel":["去机修厂排班","crew_site:mill"],"parts":["去机修厂排班","crew_site:mill"],"heat":["调整供暖","page:supply:2"]}
var outlook={}
var current={}
var days=[]
var shifts=[]
var depth=0
var stored={}
var offset=0
var period=0
var item="food"

func prepare(g,new_book:=false,material:=""):
	if new_book:
		offset=0
		period=0
		item=material if material in ITEMS else "food"
	current=Book.now(g.s)
	outlook=g.projected_receipt()
	shifts=g.s.live.get("history",[])
	days=[Book.total(shifts.slice(maxi(0,shifts.size()-2))),Book.total(shifts)]
	depth=g.s.turn-g.first_receipt()
	recall(g,offset)

func recall(g,at:int):
	offset=clampi(at,0,maxi(0,depth-1))
	stored=g.detailed_at(g.s.turn-1-offset)

func handle(v,action:String,key:String):
	v.index=0
	match action:
		"item":item=key
		"period":
			period=int(key)
			recall(v.game,0)
		"move":
			period=2
			recall(v.game,offset+int(key))

func chosen():
	if period==0:return outlook
	if period==1:return current
	if period==2:return stored
	return days[period-3]

func range_label(g,book:Dictionary)->String:
	if book.is_empty():
		return "先处理眼前的事，再看收支预报。" if period==0 else "还没有交过班。换班后，这里会留下账目。"
	if period==0:
		return "有事需要你决定，先算到 "+g.display_moment(book.until) if book.stopped else "按现有安排，预计到 "+g.display_moment(book.until)
	if period==1 and g.s.live.minute==0:return "刚交班    ·    "+g.display_moment(g.time_now())
	var until=g.time_now() if period==1 else ((book.at+1)*720 if period==2 else (shifts[-1].at+1)*720)
	return g.display_moment(book.at*720)+"   至   "+g.display_moment(until)

func thaw_reading(g,q)->String:
	var s=g.s
	if q.melt>0:return "每半天烧 "+W.amount("coal",q.melt)+"，能化出 "+W.amount("water",q.melt*400)+"。"
	if s.docket.thaw=="off":return "自动融雪已停用。到「生产调节」可重新开启。"
	if s.docket.thaw=="automatic" and s.turn<28:return "首夏 15 日早上 6 点起，缺水时才会自动融雪。"
	var scope=s.services.get("melt_scope",2)
	var target=q.water_use+(q.distribution.farm_need if scope==1 else q.industry_need if scope==2 else 0)
	if q.water_prod>=target:return "取来的水够用，这半天不用烧煤融雪。" if q.water_prod>=q.water_use+q.industry_need else "供水够你指定的地方用。要多补水，请改融雪范围。"
	if s.stock.water>=q.water_use*2:return "存水还够居民用一天，先用水池里的水。"
	var floor=s.services.get("snow_reserve",0)
	if floor>0:return "煤要留给锅炉，融雪池分不到。可调低留煤量。"
	return "没有余煤可以融雪。去煤场补人手或调煤救急。"

func pump_guide(g,q)->String:
	if q.pump:return "电泵开着，每半天能多抽 1,980 份水。"
	if not g.fixed("generator"):return "先到旧变电房检修发电机，再给净水泵送电。"
	if not g.tech("C4") and not g.workers_here("pump"):return "泵房没人值班。至少派 10 人去，电泵才开得起来。"
	if not g.staff_water():return "今晚凑不齐两名泵工。先留煤融雪，再去学校安排接班。"
	if "P" in g.s.set_power:
		if not q.electric.size():return "这班没有电。先查发电机和煤仓，泵房只能靠人打水。"
		return "净水泵还没分到电。到旧变电房，暂时断开一路次要设备。"
	return "给净水泵接通电，每半天还能多抽 1,980 份水。"

func stock_tip(g,q,key:String)->String:
	var s=g.s
	match key:
		"coal":
			if g.workers_here("coal")==0 and q.coal_prod==0:return "煤场停工了。调一组人去采煤，或从旧料里拆出燃料。"
			if q.uncut>0:return "煤场按限额放慢了开采。想多存煤，可以上调储煤目标。"
			if s.turn<6 and g.flag("want_coal"):
				if "L" in s.grid:return "北站灯已经亮了。留这路电到夏 4 日早上 6 点，司机就能卸下 220 份煤。"
				return "第三夜前修好发电机，给北站送电。煤车停靠就能卸下 220 份煤。"
			return "锅炉、发电机和融雪池都要烧煤。可以限制融雪用煤，给锅炉留足燃料。"
		"water":
			if g.flag("frozen") and not g.tech("C4"):return "取水口结冰，每半天少送 1,210 份水。先烧煤融雪应急，再派工程队去除冰。"
			return pump_guide(g,q)+("居民先取水，其余的由工厂和温室分。" if q.pump else "手压取水时，10 人每半天能打 600 份水。")
		"food":
			var train=g.food_train()
			var wagon="下一批 25,200 份合同粮在 "+g.display_moment(train*720)+" 到站。" if train>=0 else ""
			if s.turn<28:return "首夏 15 日早上 6 点开始收粮。"+(wagon if train>=0 else "没有后续粮车，开收前只能靠存粮或换粮。")
			if q.agri.field_teams==0:return "农站已经没人。"+("现有的粮来自温室和其他粮源。" if q.food_prod>0 else "指派一组农工，等他们到岗后再看收成。")
			return "农站正忙着%s，每 12 小时收 %s。温室和其他粮源另算。"%[q.agri.activity,W.amount("food",q.agri.field,false)]
		"parts","steel":
			var next=g.work_next(key,q)
			if next<0:return "机修厂目前没在做这项活。先给车间派工，再分配工时。"
			return "按现在的工时，下一%s%s预计在 %s 入库。"%[W.UNIT[key],W.NAMES[key],g.display_moment(g.time_now()+next)]
		"heat":
			if not g.tech("A5"):return "研究储热模块，建好换热站，才能把暖季的余热存到冬天。"
			if q.cap.heat==0:return "先建换热站和配套储库。直接送进住宅的热量可以在供热页查看。"
			return "这里只记储库收放的热量。要看三条街各分到多少暖气，请打开供热与支管。"
	return ""

func ledger(v,b:Rect2,y:float):
	var g=v.game
	var x=b.position.x
	var ww=b.size.x
	var q=v.estimate
	var book=chosen()
	var left=309.
	for i in ITEMS.size():
		var id=ITEMS[i]
		var top=y+3+i*82.
		var lit=id==item
		var cmd="account:item:"+id
		var selected=v.hover==cmd or lit
		v.metal(Rect2(x,top,left,76.),Color("37302b") if lit else (v.PANEL if selected else v.INSET),v.GOLD if lit else v.EDGE if selected else v.SEAM,4.)
		if lit:v.fill(x+1.,top+9.,3.,58.,v.GOLD)
		v.etching("gear" if id=="parts" else id,Vector2(x+30.,top+36.),19.,false,selected)
		var now=g.s.stock[id]
		var cap=q.cap[id]
		v.text(x+60.,top+30.,W.NAMES[id],17,v.GOLD if lit else v.IVORY,85.,0,v.serif_bold)
		v.right(x+left-14.,top+31.,left-103.,W.amount(id,now,false),19,v.IVORY,v.sans_bold)
		v.bar(x+60.,top+42.,left-74.,float(now)/maxi(1,cap),v.FROST if id=="water" else v.GOLD,4.,14)
		v.text(x+60.,top+66.,"最多能存 "+W.amount(id,cap,false) if cap>0 else "还没有储库",14,v.MUTE,left-74.)
		v.hit(Rect2(x,top,left,76.),cmd,"查看"+W.NAMES[id]+"的来源和去向")
	v.button(x,y+509.,left,45.,"调整产量与用量","tab:6",1,"gear")
	x+=left+24.
	ww-=left+24.
	var titles=["未来 12 小时","本班至今","上一班" if offset==0 else "往日班次","近两班","近 14 天"]
	for i in titles.size():
		var px=x+i*(ww/5.)
		v.button(px,y,ww/5.-4,40,titles[i],"account:period:"+str(i),1 if i==period else 4,"",["从现在往后推算，包括途中会到的货。","从交班时算到这一刻。","打开历年账本，按日期跳到过去任意一班。","最近两个已经结束的班次。","合计最近十四天的交班记录，最多二十八班。"][i],false,16)
	v.text(x,y+71,range_label(g,book),16,v.ASH,ww-125.)
	if period==2:
		v.button(x+ww-106.,y+47.,48.,32.,"","account:move:1",4,"back","前一班",offset+1>=depth)
		v.button(x+ww-52.,y+47.,48.,32.,"","account:move:-1",4,"go","后一班",offset==0)
	if book.is_empty():
		v.mid(x,y+261,ww,"这里还没有可查的账目。",23,v.ASH,v.serif_bold)
		v.button(x+ww*.5-104.,y+301.,208,46,"看本班的账","account:period:1",2,"book")
		return
	var io=Book.balance(book,item)
	var amount=book.end[item]-book.before[item]
	var name=W.NAMES[item]
	var suffix=W.UNIT.get(item,"份")
	var cols=["交班时有" if period==1 else "起初有","共收到","支出和损失","预计剩下" if period==0 else "最后剩下"]
	var totals=[book.before[item],io.x,io.y,book.end[item]]
	var tints=[v.PAPER,v.FROST,v.GOLD,v.IVORY]
	v.fill(x,y+87,ww,79.,v.INSET)
	for i in 4:
		var px=x+i*ww*.25
		v.text(px+14.,y+112,cols[i],15,v.ASH,ww*.25-14.)
		v.text(px+14.,y+151,W.amount(item,totals[i],false),22,tints[i],ww*.25-16.,0,v.sans_bold)
		if i>0:v.line(px,y+101,px,y+155,v.SEAM)
	var rows=[[],[]]
	for tag in book.lines.get(item,{}):
		var n=book.lines[item][tag]
		if n!=0:rows[int(n<0)].append([tag,absi(n)])
	var count=maxi(rows[0].size(),rows[1].size())
	var per=6
	var start=v.index*per
	if count>per:start=v.pager(x+ww-177.,y+405.,177,count,per)
	else:v.index=0
	var half=ww*.5-11
	for i in 2:
		var px=x+i*(half+22.)
		v.text(px+2.,y+198.,name+("从哪来" if i==0 else "用在哪"),19,tints[i+1],half,0,v.serif_bold)
		v.line(px,y+207,px+half,y+207,v.EDGE)
		if rows[i].is_empty():
			v.text(px+6.,y+243.,("这段时间没有存入"+name if i==0 else "这段时间没有动用"+name)+"。",16,v.MUTE,half-12.)
		for j in range(start,mini(rows[i].size(),start+per)):
			var line=rows[i][j]
			var top=y+214.+(j-start)*31.
			if j%2==0:v.fill(px,top,half,31,v.INSET)
			var unit=W.amount(item,line[1],false)
			var space=v.SANS.get_string_size(unit,-1,-1,16).x+25
			var span=half-space-12.
			var labelfont=16 if v.SANS.get_string_size(line[0],-1,-1,16).x<=span else 14
			v.text(px+8.,top+22.,line[0],labelfont,v.PAPER,span)
			v.right(px+half-8.,top+22.,space,unit,16,tints[i+1])
			v.hit(Rect2(px,top,half,31.),"receipt_hint",line[0]+("，存入" if i==0 else "，取出或损失")+W.amount(item,line[1])+"。")
	var diff="库存不变" if amount==0 else (("库存增加 " if amount>0 else "库存减少 ")+W.amount(item,amount,false))
	v.text(x+2.,y+430.,("预计" if period==0 else "")+diff,18,v.FROST if amount>=0 else v.GOLD,ww-205.,0,v.serif_bold)
	v.line(x,y+443.,x+ww,y+443.,v.SEAM)
	v.prose(x+1.,y+471.,ww,("眼下的情况　" if period>=2 else "")+stock_tip(g,q,item),17,v.PAPER,23,2)
	var route=ROUTES[item]
	v.button(x+ww-236.,y+509.,235.,45.,route[0],route[1],2,"go")
	v.button(x,y+509.,198.,45.,"查看历年账本","page:history:4",4,"book","按交班日期翻查以前的库存。")
	if item=="coal":v.button(x+208.,y+509.,179.,45.,"查看煤层","page:mine",4,"coal")
	elif item=="water":v.button(x+208.,y+509.,179.,45.,"分配净水","tab:8",4,"water")
	elif item in ["water","food","parts","steel"]:v.button(x+208.,y+509.,179.,45.,"应急调拨","tab:1",4,"cycle")
func control(v,x:float,y:float,width:float,id:String,headline:String,value:int,reading:String,detail:String,button_text:String,target:String):
	var g=v.game
	var bounds=g.CONTROLS[id]
	var notch=bounds[2]
	var unit=" 份" if id=="snow_reserve" else "%"
	var live_color=v.FROST if id in ["snow_reserve","parts_share"] else v.GOLD
	v.metal(Rect2(x,y,width,218),v.INSET,v.SEAM,4.)
	v.text(x+16,y+35,headline,20,v.IVORY,width-194.,0,v.serif_bold)
	v.right(x+width-18,y+37,139,str(value)+unit,23,live_color,v.sans_bold)
	var start=x+77.
	var length=width-154.
	var count=int((bounds[1]-bounds[0])/notch)
	var step=length/count
	var left=value<=bounds[0]
	var right=value>=bounds[1]
	v.button(x+14.,y+53.,44.,39.,"−","do:dispatch:"+id+":"+str(value-notch),4,"","减少 "+str(notch)+unit,left,23)
	v.button(x+width-58.,y+53.,44.,39.,"+","do:dispatch:"+id+":"+str(value+notch),4,"","增加 "+str(notch)+unit,right,23)
	v.fill(start,y+71.,length,3.,v.EDGE)
	v.fill(start,y+71.,length*(value-bounds[0])/float(bounds[1]-bounds[0]),3.,live_color)
	for j in count+1:
		var pos=start+j*step
		var target_value=bounds[0]+j*notch
		var cmd="do:dispatch:"+id+":"+str(target_value)
		var lit=cmd==v.hover or target_value==value
		var tall=21 if lit else (14 if j%5==0 else 8)
		v.fill(pos-1.,y+72.-tall*.5,2.,tall,live_color if lit or target_value<value else v.ASH)
		if lit:v.draw_circle(Vector2(pos,y+72.),5.,v.IVORY)
		v.hit(Rect2(pos-step*.5,y+53.,step,39.),cmd,headline+"调到 "+str(target_value)+unit)
	v.text(x+16.,y+118.,reading,17,live_color,width-32.)
	v.prose(x+16.,y+146.,width-32.,detail,16,v.PAPER,21,2)
	v.button(x+width-176.,y+173.,162.,35.,button_text,target,4,"go","",false,15)
	v.text(x+17.,y+197.,"每格 "+str(notch)+unit,14,v.MUTE,width-207.)

func dispatch(v,b:Rect2,y:float):
	var g=v.game
	var s=g.s
	var x=b.position.x
	var q=v.estimate
	var ww=b.size.x
	var width=ww*.5-9.
	var target=s.services.get("mine_target",100)
	var share=s.services.get("parts_share",50)
	var reserve=s.services.get("snow_reserve",0)
	var meals=g.meal_percent()
	var pending=g.work_next("parts",q)
	var enough="每 12 小时要发 "+W.amount("food",q.food_use)+("，其中 "+W.amount("food",s.in_transit,false)+" 留给旅客。" if s.in_transit>0 else "。")
	control(v,x,y,width,"meal_percent","居民口粮标准",meals,enough,
		"全额是每人每天两份。长期减量会让更多人生病。加到 112% 能帮助病人康复。","查口粮收支","stock:food")
	control(v,x+width+18.,y,width,"parts_share","机修厂做零件的工时",share,
		("腾出 %d%% 的工时拆建材。"%(100-share) if share>0 and share<100 else "工时全用来做零件。" if share==100 else "工时全用来拆建材。")+("下一件零件预计 "+g.display_moment(g.time_now()+pending)+" 做好。" if pending>0 else "想做零件，请把刻度向右调。" if not share else "先给机修厂派人。"),
		"工时分给哪条生产线，那边就能更快交货。换了安排，已经做过的活仍然算数。","去机修厂","crew_site:mill")
	y+=231.
	control(v,x,y,width,"mine_target","煤场储煤目标",target,
		"计划存到 "+W.amount("coal",int(q.cap.coal*target/100.))+"。按现在的用量，每 12 小时采 "+W.amount("coal",q.coal_prod,false)+"。",
		"存煤达到目标后，煤场只补用掉的煤。降低目标不会扔掉存煤，也不会自动调走矿工。","查煤炭收支","stock:coal")
	control(v,x+width+18.,y,width,"snow_reserve","融雪时至少留下的煤",reserve,
		thaw_reading(g,q),
		"1 份煤能化出 400 份水。留给锅炉和发电机的煤，融雪池不能动。到「分配净水」选择给谁补水。","分配净水","tab:8")
	y+=240.
	v.text(x+5.,y+30.,"何时允许自动融雪",17,v.GOLD,194.,0,v.serif_bold)
	for j in 3:
		var mode=["automatic","always","off"][j]
		v.button(x+193.+j*188.,y,180.,42.,["首夏 15 日起","从现在起","停用"][j],"do:melt:"+mode,1 if mode==s.docket.thaw else 4,"","",false,16)
	v.button(x+ww-225.,y,224.,42.,"给各处派人","page:crew:1",2,"people")
	v.text(x+6.,y+79.,"点刻度可以直接调到那一档。新安排从现在开始生效，库存会随着生产和领用逐渐变化。",16,v.ASH,ww-12.)
func farm_reason(g,q)->String:
	var crop=q.agri
	if crop.field_teams==0:return "农站没人了。派 10 人来，等他们走到田里才能开工。" if not crop.first else "首夏 15 日开始收粮。农站还没人，记得提前派一组人来。"
	if crop.first:return "第一年夏季第 15 天早上 6 点开收。还要等 "+g.duration_text(28*720-g.time_now())+"。"
	if q.weather.temp<=-38:return "气温降到了零下 38 度以下，农站只能保住平常收成的 38%。温室另算。"
	if not g.s.corn:return "种粮已经动用，减产 24%。研究粮仓与留种可恢复收成。" if not g.tech("D1") else "镇里动用了种粮。眼下每 100 份收成只能保住 76 份。"
	if crop.bonus>0:return "暖年难得，每 12 小时还能多收 480 份粮。到入冬，这一茬就收完了。"
	if q.calendar.q==2:return "地里只剩麦茬，工人转去地窖采蘑菇。要多收些菜，给温室供足水和暖气。"
	if q.lost.food>0:return "粮仓装不下了。建种粮筒仓，或者把一些人调去做别的事。"
	return ["夏粮正熟，农站有人就会陆续送粮入仓。","赶在上冻前把粮食收进来。入冬以后，主要靠存粮、温室和地窖里的蘑菇。","","地化开了，春菜陆续收进粮仓。"][q.calendar.q]

func house_reason(g,q)->String:
	if not g.built("farm"):
		if g.planned("farm"):return "工程队已经接手。等温室盖好，派 10 人来照料。"
		if g.tech("D2"):return "余热温室已经能建了。尽量选在向阳坡，留 10 人照料。"
		if "D2" in g.study_plan():return "试验所已经接下这项研究。等试制成功，就能选址建温室。"
		return "先到科研页，把「余热温室」排进计划。等试制通过，就能选址动工。"
	var crop=q.agri
	if crop.active==0:return "温室没人照料。把农站或其他地方的 10 人调到温室，等他们到了再看收成。"
	var issues=[]
	if crop.cold or crop.dry:issues.append(("供热和饮水都不足" if crop.dry and crop.cold else "供暖不足" if crop.cold else "居民都喝不上水")+"，收成只剩 36%")
	if crop.limited:issues.append("每半天灌溉缺 %d 份水，收成%s减约 %d%%"%[q.distribution.farm_need-q.distribution.farm,"再" if issues.size() else "",maxi(1,roundi((1.-crop.irrigation)*50))])
	if issues.size()>0:return "。".join(issues)+"。"
	if crop.active<g.built("farm"):return "还有 %d 座温室没人照料。打开劳动力，给每座温室各派 10 人。"%(g.built("farm")-crop.active)
	if "G" not in q.electric:return "水和暖气都够了。给温室灯接上电，每座每 12 小时至少还能多收 110 份粮。"
	return "水、暖气和补光都够。温室全年能收菜，向阳地块收得更多。"

func food_run(g,q)->String:
	var next=g.food_train()
	if next>=0:return "南坡的下一车粮在 "+g.display_moment(next*720)+" 到站，共 25,200 份。"
	if g.s.turn<28:return "第二车粮已经留给南坡。首夏 15 日前要靠存粮或换粮。" if not g.s.docket.second_train else "两车合同粮都送到了。接下来等首夏 15 日早上开收。"
	var balance=q.food_prod-q.food_use
	if balance<0:
		var mins=floori(float(g.s.stock.food)*720./-balance)
		return "照现在的收成和用量，不算外援，存粮还能撑 "+g.duration_text(mins)+"。" if mins>0 else "山口封了，粮车进不来。赶快调整配给，给农站和温室调人。" if g.sealed() else "存粮见底了。赶快从山外换粮，或调低配给。"
	if balance==0:return "现在的收成刚够全镇吃。想存下冬粮，得多派人或建温室。"
	return "扣掉全镇用粮，每 12 小时还余 "+W.amount("food",balance,false)+"。"+("粮仓装不下 "+W.amount("food",q.lost.food,false)+"。" if q.lost.food>0 else "趁入冬前存起来。")

func farm_card(v,b:Rect2,y:float):
	var q=v.estimate
	var g=v.game
	var x=b.position.x
	var width=b.size.x
	var crop=q.agri
	var active=crop.field_teams>0
	var title="等人到岗" if not active else ("播种中" if crop.first else crop.activity)
	v.text(x,y+18.,title,20,v.GOLD if active else v.DANGER,189.,0,v.serif_bold)
	v.right(b.end.x,y+18.,228.,"每 12 小时的收成和用量",16,v.MUTE)
	var extra=q.food_prod-crop.field
	var labels=["农站收粮","温室和其他粮源","全镇用粮"]
	var counts=[crop.field,extra,q.food_use]
	for i in 3:
		var top=y+33.+i*34.
		v.text(x,top+21.,labels[i],17,v.ASH,224.)
		v.right(b.end.x,top+21.,174.,W.amount("food",counts[i],false),18,v.IVORY if i!=2 else v.GOLD,v.sans_bold)
	v.line(x,y+138.,b.end.x,y+138.,v.SEAM)
	v.prose(x,y+165.,width,farm_reason(g,q),17,v.IVORY,24,3)
	v.prose(x,y+232.,width,food_run(g,q),16,v.ASH,23,3)
	v.button(x,b.end.y-109,width,43.,"看四季收成和温室","page:supply:7",2,"food")
	v.button(x,b.end.y-53.,width*.5-4.,46.,"查粮食收支","stock:food",2,"book","",false,17)
	v.button(x+width*.5+4.,b.end.y-53.,width*.5-4.,46.,"调口粮标准","page:supply:6",4,"gear","",false,17)

func seasons(v,b:Rect2,y:float):
	var q=v.estimate
	var g=v.game
	var x=b.position.x
	var width=b.size.x
	var crop=q.agri
	var year=q.calendar.year
	v.text(x,y+23.,"向阳农站   /   第 %d 年"%year,20,v.IVORY,width*.5,0,v.serif_bold)
	v.right(b.end.x,y+23.,width*.7,"下表按 10 人工作 12 小时计算，已计入历年降温，未扣除临时减产。",16,v.ASH)
	for j in 4:
		var px=x+j*(width+12.)*.25
		var ww=(width-36.)*.25
		var lit=j==q.calendar.q
		var unit=g.field_rate({"year":year,"q":j})
		v.metal(Rect2(px,y+43.,ww,137.),Color("35312e") if lit else v.INSET,v.GOLD if lit else v.SEAM,5.)
		v.text(px+16.,y+75.,D.SEASONS[j]+"季",19,v.GOLD if lit else v.ASH,65.,0,v.serif_bold)
		v.right(px+ww-16.,y+74.,ww-84.,g.FIELD_ACTIVITY[j],16,v.ASH)
		v.text(px+15.,y+118.,W.amount("food",unit,false),25,v.IVORY,ww-35.,0,v.sans_bold)
		v.bar(px+15.,y+132.,ww-31.,unit/850.,v.FROST if j==2 else v.GOLD,7.,16)
		var desc=["首夏 15 日早上 6 点开收" if year==1 else "入夏就开始收粮","把多余的粮留到冬天","转去地窖采蘑菇","收第一茬春菜"][j]
		v.text(px+16.,y+164.,desc,15,v.ASH,ww-24.)
	var columns=(width-43.)*.5
	var greenhouse=0
	for amount in crop.sites.values():greenhouse+=amount
	var rest=q.food_prod-crop.field-greenhouse
	for j in 2:
		var px=x+j*(columns+43.)
		v.text(px,y+218.,"向阳农站" if j==0 else "余热温室",19,v.GOLD,columns-222.,0,v.serif_bold)
		var hands=("%d 人在岗"%(crop.field_teams*10) if crop.field_teams else "还没派人") if j==0 else ("%d 座有人照料，共 %d 座"%[crop.active,g.built("farm")] if g.built("farm") else "尚未建成")
		v.right(px+columns,y+218.,244.,hands,16,v.PAPER)
		v.line(px,y+230.,px+columns,y+230.,v.EDGE)
		var amount=crop.field if j==0 else greenhouse
		var state="头两周忙着播种" if j==0 and crop.first else "建好以后，冬天也能收菜" if j==1 and not g.built("farm") else "还没有收成"
		v.text(px,y+263.,"每 12 小时收 "+W.amount("food",amount) if amount>0 else state,20,v.IVORY,columns,0,v.sans_bold)
		v.prose(px,y+294.,columns,farm_reason(g,q) if j==0 else house_reason(g,q),17,v.PAPER,24,3)
		if j==0:
			v.prose(px,y+361.,columns,"调去温室的人不再下田。动用种粮后，农站减产 24%。气温降到零下 38 度，只能保住平常收成的 38%。",16,v.ASH,22,3)
		else:
			v.prose(px,y+361.,columns,"水和暖气够用时，一座温室每半天收 610 份粮。改用水培多收 320 份，开灯多收 110 份。掌握光谱补光后，开灯再多收 460 份。",16,v.ASH,22,3)
	v.fill(x,y+415.,width,77.,v.INSET)
	var harvest="农站和温室" if greenhouse and crop.field else "温室" if greenhouse else "农站"
	var collection=harvest+"能收 "+W.amount("food",crop.field+greenhouse) if crop.field+greenhouse>0 else "农站和温室都还没有收成" if g.built("farm") else "农站还没有收成"
	if rest>0:collection+="，其他地方再送来 "+W.amount("food",rest,false)
	v.text(x+16.,y+445.,"每 12 小时   ·   "+collection+"，全镇要领 "+W.amount("food",q.food_use)+"。",17,v.IVORY,width-35.)
	v.text(x+16.,y+475.,food_run(g,q),17,v.GOLD,width-35.)
	for j in 4:
		var cmds=["crew_site:farm","building:farm","building:grain","stock:food"]
		v.button(x+(width+12.)*.25*j,y+509.,(width-36.)*.25,45.,["去农站派人","建余热温室","建种粮筒仓","查粮食收支"][j],cmds[j],1 if j==3 else 4,"go","",false,17)
func water(v,b:Rect2,y:float):
	var g=v.game
	var s=g.s
	var q=v.estimate
	var x=b.position.x
	var ww=b.size.x
	var d=q.distribution
	var needed=q.water_use+d.asked
	var tint=v.DANGER if q.water_gap>0 or d.given<d.asked else v.ICE
	v.text(x,y+26.,"先把饮用水送到三条街",21,v.IVORY,ww*.5,0,v.serif_bold)
	v.right(b.end.x,y+25.,ww*.6,"每 12 小时取水 "+W.amount("water",q.water_prod,false)+"，各处共需 "+W.amount("water",needed,false),17,tint)
	var names=["居民饮用","温室浇灌","机修分厂冷却","转产工厂"]
	var asked=[q.water_use,d.farm_need,d.shop_need,d.foundry_need]
	var real=[q.water_use-q.water_gap,d.farm,d.shop,d.foundry]
	for j in 4:
		var width=(ww-30.)*.25
		var px=x+(width+10.)*j
		var complete=real[j]>=asked[j]
		var show=asked[j]>0
		v.metal(Rect2(px,y+48.,width,132.),v.INSET,v.SEAM,5.)
		v.text(px+14.,y+79.,names[j],18,v.IVORY,width-29.,0,v.serif_bold)
		v.text(px+14.,y+118.,"%s / %s 份"%[W.digits(real[j]),W.digits(asked[j])] if show else "暂无用水",20,v.FROST if complete else v.DANGER,width-29.,0,v.sans_bold)
		v.bar(px+14.,y+129.,width-28.,float(real[j])/maxi(1,asked[j]),v.ICE if complete else v.DANGER,5.,10)
		var text="能领齐" if complete else "还少 "+W.amount("water",asked[j]-real[j],false)
		if j==1 and not complete:text+="，减产约 %d%%"%maxi(1,roundi((1.-d.irrigation)*50.))
		v.text(px+14.,y+164.,text if show else "没有需要用水的设施",15,v.ASH,width-27.)
	var scope=int(s.services.get("melt_scope",2))
	var priority=int(s.services.get("water_order",0))
	for j in 2:
		var top=y+203.+j*91.
		v.text(x,top+27.,["用煤化雪补给谁","剩下的水先给谁"][j],18,v.GOLD,207.,0,v.serif_bold)
		var key="melt_scope" if j==0 else "water_order"
		var options=["只补居民饮水","兼顾温室","补足各处用水"] if j==0 else ["按需分给各处","温室优先","工厂优先"]
		var notes=["选定的地方缺水，且存水不够全镇用一天时，锅炉才会自动烧煤化雪。每份煤可以补 400 份水。","先保证居民饮水。剩下的水不够时，少浇水会让温室减产，冷却水不足会拖慢机修分厂的进度。"]
		var width=(ww-221.)/3.
		for i in 3:
			v.button(x+221.+i*width,top,width-6.,41.,options[i],"do:dispatch:"+key+":"+str(i),1 if i==(scope if j==0 else priority) else 4,"","",false,16)
		v.text(x+1.,top+70.,notes[j],16,v.ASH,ww-8.)
	v.line(x,y+391.,b.end.x,y+391.,v.EDGE)
	var prompt="水池里还有 "+W.amount("water",s.stock.water)+"。"+thaw_reading(g,q)
	if d.farm<d.farm_need and q.agri.active:
		prompt+="先派人取水，或去「生产调节」允许融雪，检查要留多少煤。"
	elif not q.pump:prompt+=pump_guide(g,q)
	elif q.lost.water>0:prompt+="照现在的用量，约有 "+W.amount("water",q.lost.water)+" 会从水池溢出。"
	v.prose(x+2.,y+425.,ww-7.,prompt,17,v.PAPER,25,3)
	for j in 4:
		var width=(ww+12.)*.25
		v.button(x+width*j,y+509.,width-12.,45.,["去泵房调人","调整融雪用煤","看温室收成","查净水收支"][j],["crew_site:pump","tab:6","tab:7","stock:water"][j],1 if j==1 else 4,"go","",false,17)
