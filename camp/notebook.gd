extends "res://camp/panels.gd"
## Live book of supplies, the duty board, weather and the station log.

func goods():
	var k=item_view
	if day_view and book_day>=0 and not s.history.is_empty():
		day_view=s.history.size()-s.history.find_custom(func(entry):return entry.day==book_day)
		if day_view>s.history.size():day_view=0;book_day=-1;page_row=0
	day_view=clampi(day_view,0,s.history.size())
	var data={"before":s.start,"after":s.store,"book":s.book} if day_view==0 else s.history[s.history.size()-day_view]
	var row=data.book[k]
	var incoming=0
	var outgoing=0
	var sources=[]
	var expenses=[]
	for name in row:
		if row[name]>0:
			incoming+=row[name]
			sources.append([name,row[name]])
		elif row[name]<0:
			outgoing-=row[name]
			expenses.append([name,row[name]])
	var entries=sources+expenses
	cabinet(R.NAMES[k],"北站   /   收支明细",R.ICONS[k])
	button(px,py-4.,39,35,"","prevday",4,"back","前一天",day_view>=s.history.size())
	button(px+pw-39.,py-4.,39,35,"","nextday",4,"go","后一天",day_view<=0)
	var since=data.day if day_view else 1+int((s.time-R.OPEN)/R.DAILY)
	var when="%s  06:00 至%s"%[R.year_short((since-1)*R.DAILY+R.OPEN),"现在" if not day_view else "次日 06:00"]
	mid(px+40.,py+20.,pw-80.,when,16,IVORY,sans_bold)
	var unit=R.UNITS[k]
	var columns=[["晨间",str(data.before[k]),PAPER],["入库",R.format_change(incoming),FROST],["拨出" if k=="food" else "领走",R.format_change(-outgoing),HONEY],["现存" if day_view==0 else "剩余",str(data.after[k]),IVORY]]
	for i in 4:
		var x=px+i*pw*.25
		mid(x,py+69.,pw*.25,columns[i][0],15,ASH)
		ticking("column:"+k+str(i),x,py+105.,columns[i][1],25,columns[i][2],pw*.25,1,numbers)
		if i:line(x,py+52.,x,py+112.,SEAM)
	var size=4 if entries.size()>5 else 5
	part("来源和去处",py+128.,"单位   "+unit,ASH)
	var first=0
	if entries.size()>5:first=paging(py+303.,entries.size(),size)
	for i in mini(size,entries.size()-first):
		var line_data=entries[i+first]
		var val=line_data[1]
		var top=py+171.+i*33.
		text(px+3.,top+19.,line_data[0],16,PAPER,pw-93.)
		ticking("ledger:"+k+str(line_data[0]),px+pw-94.,top+20.,R.format_change(val),19,FROST if val>0 else HONEY,90.,2,numbers)
		line(px,top+29.,px+pw,top+29.,Color("39414b90"))
	if entries.is_empty():prose(px,py+212.,pw,"这段时间还没人来领用，也没有新货送到。",16,MUTE,24,3)
	var goal=g.stock_goal(k)
	var yr=py+351.
	if s.ended and not day_view:
		text(px,yr+25.,"交班时的备货目标",16,ASH,pw*.61)
		right(px+pw,yr+25.,pw*.38,R.amount(k,goal),17,HONEY,sans_bold)
	elif day_view:
		text(px,yr+25.,"这是以前的收支。" if s.ended else "这天已经结账。回到今天可调备货量。",15,ASH,pw-113.)
		button(px+pw-105.,yr,105.,36.,"回到今天","today",2,"", "查看当前库存并调整目标。",false,15)
	else:
		var can_scale=k in ["food","water","coal"]
		var limit=g.capacity(k)-g.winter_stock(k)
		var daily=g.stock_day(k)
		var info="少于这个数，工人就会补货。优先采集的工区和煤场会继续干到满仓。"
		if k in ["food","water"]:
			info+=("你定下的是固定数量。点「默认」后跟着人口调整。" if s.limits.has(k) else "现在随人口增减。")
		var default_tip="随人口调整" if k in ["food","water"] else "恢复默认储量"
		var baseline=mini(limit,g.default_goal(k))
		var step=g.LOTS[k]
		var smaller=maxi(0,goal-maxi(step,goal-step))
		var bigger=mini(step,maxi(0,limit-goal))
		var remainder=pw-65.
		var day_width=53. if can_scale else 0.
		var small_width=48. if can_scale else 62.
		var mid_width=remainder-2.*(day_width+small_width)-12.
		var pos=px
		if can_scale:
			var sub=mini(daily,maxi(0,goal-step))
			button(pos,yr,day_width,37.,"−1天","stockday:"+k+":-1",4,"","按现在的用量少备 "+R.amount(k,sub)+"。",sub<=0,14)
			pos+=day_width+3.
		button(pos,yr,small_width,37.,"−"+str(smaller if smaller else step),"reserve:"+k+":-1",4,"","少备 "+R.amount(k,smaller)+"。",smaller<=0,15)
		pos+=small_width+3.
		ticking("goal:"+k,pos,yr+25.,str(goal)+unit,16,GOLD,mid_width,1,sans_bold,1.,IVORY)
		hit(Rect2(pos,yr,mid_width,37.),"reserve_note",info)
		pos+=mid_width+3.
		button(pos,yr,small_width,37.,"+"+str(bigger if bigger else step),"reserve:"+k+":1",2,"","多备 "+R.amount(k,bigger)+"。",bigger<=0,15)
		if can_scale:
			var extra=mini(daily,maxi(0,limit-goal))
			button(pos+small_width+3.,yr,day_width,37.,"+1天","stockday:"+k+":1",4,"","按现在的用量多备 "+R.amount(k,extra)+"。",extra<=0,14)
		button(px+pw-58.,yr,58.,37.,"默认","reserve:"+k+":0",4,"",default_tip+"，现在是 "+R.amount(k,baseline)+"。",not s.limits.has(k),15)
	var transit=g.cargo_on_road(k)
	var need=""
	if k in ["coal","food","water"] and g.need_per_hour(k)>0.:
		var minutes=floori(60.*s.store[k]/g.need_per_hour(k))
		var days=int(minutes/1440)
		var hours=int(minutes%1440/60)
		need=("够%d天"%days+("%d小时"%hours if hours else "")) if days else "够%d小时"%hours if hours else "够%d分钟"%minutes if minutes else "已用完"
	elif k=="parts":need="已做出 %d 箱"%s.made
	else:need="仓里有 %d %s"%[s.store[k],unit]
	var cap=g.capacity(k)
	var waiting=g.pending_for(k)
	var yy=py+417.
	text(px,yy,"库位",16,IVORY,56.,0,sans_bold)
	var status="%d/%d%s  ·  %s"%[g.occupied_storage(k),cap,unit,need]
	right(px+pw,yy,pw-59.,status,16 if SANS.get_string_size(status,-1,-1,16).x<pw-60. else 14,HONEY if not g.room_for(k) else FROST)
	bar(px,yy+12.,pw,float(g.occupied_storage(k))/cap,GOLD if not g.room_for(k) else FROST,4.)
	var reason=("在途 %d %s。"%[transit,unit] if transit else "")+g.status_for(k)
	if waiting:
		var earliest=s.waiting.filter(func(row):return row.item==k).front()
		reason="有 "+R.amount(k,waiting)+" 在北站等卸货，最早一批来自"+earliest.label+"。扩建或腾出库位后自动入库。"
	elif not g.room_for(k):reason="库位已满。每加盖一座仓库，还能多存 "+R.amount(k,R.EXTRA_CAP[k])+"。"
	if k=="food" and g.winter_stock(k):
		reason="可领 %d 份，另封存 %d 份，已占库位。封山时自动开仓，日常断粮会提前启用。"%[s.store[k],g.winter_stock(k)]+("还有 %d 份在等库位。"%waiting if waiting else "")
	if k=="iron" and g.c.flags.get("debt_end",0)>g.c.shift:
		var due=R.year_short(R.OPEN+g.c.flags.debt_end*720)
		var free=s.store.iron-45
		reason="答应灰岭的 45 块废钢将在 "+due+" 早班扣除。"+("留足这笔后，还有 %d 块可用。"%free if free>=0 else "还差 %d 块。"%(-free))
	prose(px,yy+43.,pw,reason,16,ASH,22,3)
	if s.ended:
		button(px,tail-44.,pw,44.,"查看交班账目","desk:records:supply",2,"book","",false,16)
		return
	var target=["查看机修厂","mill"] if k=="parts" else g.need_item(k)
	button(px,tail-44.,pw*.55,44.,target[0],target[1],2,"mark","",false,16)
	button(px+pw*.58,tail-44.,pw*.42,44.,"建仓库","place:warehouse",1 if not g.room_for(k) else 4,"build","需要 "+R.bill(g.price_of("warehouse"))+"。新仓库能多存 "+R.amount(k,R.EXTRA_CAP[k])+"。",false,16)

func inhabitants():
	cabinet("全镇居民","回风镇   /   人口和出勤","people")
	var roll=g.roll_summary()
	part("常住人口",py,"%d 人"%s.population)
	var notes=["拾荒、建房、值守各处设施。","12 岁入学，不占工班名额。","满 16 岁能进修，18 岁可上工。","机修效率高五成，能当研究员。"]
	for j in R.KINDS.size():
		var k=R.KINDS[j]
		var y=py+58.+j*47.
		text(px,y,R.ROLES[k],16,PAPER,78.,0,sans_bold)
		right(px+107.,y,53.,str(roll[k]),19,HONEY,numbers)
		text(px+126.,y,notes[j],15,ASH,pw-126.)
		line(px,y+17.,px+pw,y+17.,SEAM)
	part("能出勤的人",py+239.,"白班 %d    夜班 %d"%[roll.day,roll.night])
	named(py+285.,"病人 / 进修中","%d 人 / %d 人"%[s.sick,g.c.classroom.size()])
	named(py+318.,"外派","考察 %d  ·  驻点 %d  ·  动员 %d"%[s.outbound,g.c.routes.values().filter(func(row):return row.operating).size()*2,g.c.forces])
	var enough=mini(g.beds,s.population)
	part("住宿和取暖",py+362.,"%d / %d 人住暖"%[g.warm_count,s.population])
	bar(px,py+417.,pw,kinetics.approach("beds",float(enough)/maxi(1,s.population),11.),GREY,7.,0)
	bar(px,py+417.,pw,kinetics.approach("warm_beds",float(g.warm_count)/maxi(1,s.population),11.),HONEY,7.,0)
	var why="还有 %d 个空床位。工程师中有 %d 人在科研站任职。"%[g.beds-enough,roll.hired]
	if s.population>enough:why="还有 %d 人没床位。再盖 %d 间木板房，把暖管接到门前。"%[s.population-enough,ceili((s.population-enough)/12.)]
	elif g.warm_count<s.population:why="有 %d 人有床位却没领到暖券。先查管网，再看该给哪栋房子补发。"%(enough-g.warm_count)
	elif s.sick:
		why="还有 %d 位病人。"%s.sick
		if s.flags.get("last_illness",{}).get("time",-1)>s.flags.get("last_recovery",-1):why+="起初有人"+s.flags.last_illness.reason
		why+="给救护所留人、接暖管，病人能好得快些。"
	elif s.flags.has("last_recovery") and s.time-s.flags.last_recovery<2*R.DAILY:
		why=R.date(s.flags.last_recovery)+"，病人都康复了。"
		if s.flags.has("last_illness"):why+="上次发病时有人"+s.flags.last_illness.reason
	prose(px,py+457.,pw,why,16,PAPER,24,3)
	button(px,tail-46.,pw*.51,46.,"再盖一间房" if s.population>enough else "分配暖券","place:house" if s.population>enough else "desk:warmth",1,"build" if s.population>enough else "heat","",false,16)
	button(px+pw*.54,tail-46.,pw*.46,46.,"招募与培养","desk:hiring",2,"people","查看两班研究员，选送学生或工人进修。",false,16)

func outlook():
	cabinet("谷地气温","气象记录    /    未来一天","ice")
	var records=s.weather
	var minimum=records[0]
	var max1=minimum
	for row in records:
		if row[1]<minimum[1]:minimum=row
		if row[1]>max1[1]:max1=row
	part("现在",py,R.format_change(roundi(g.temperature))+" °C")
	var pos=Vector2(px+18.,py+73.)
	var top=pos.y
	var gap=(pw-36.)/float(records.size()-1)
	var waterline=top+97.
	var center=(minimum[1]+max1[1])*.5
	var factor=minf(7.2,146./maxf(1.,float(max1[1]-minimum[1])))
	for k in 5:
		var dy=waterline+(k-2)*41.
		line(px,dy,px+pw,dy,HONEY if k==2 else SEAM,1.1)
	var points=PackedVector2Array()
	for i in records.size():
		var m=records[i][1]
		var at=Vector2(pos.x+i*gap,waterline-(m-center)*factor)
		var positive=m>0
		points.append(at)
		if i:
			var other=points[i-1]
			brush.draw_line(other,at,FROST if m<0 else HONEY,2.6,true)
		brush.draw_circle(at,4.4,HONEY if positive else FROST,true,-1.,true)
		mid(at.x-29.,at.y+(-12 if positive else 25),58.,R.format_change(m)+"°",16,IVORY,numbers)
		mid(at.x-20.,top+216.,40.,R.clock(records[i][0]).left(2),16,ASH,numbers)
	named(py+330.,"预计最冷的时候",R.clock(minimum[0])+"    "+str(minimum[1])+" °C",FROST)
	named(py+369.,"下一班","18:00    夜班" if g.is_day() else "06:00    白班")
	prose(px,py+427.,pw,g.heat_estimate(),16,PAPER,23,4)
	if s.complete:button(px,tail-94.,pw,38.,"查看七天预报和电力","desk:power",4,"power","",false,15)
	button(px,tail-44.,pw*.48,44.,"气温图","layer:temp",2,"ice")
	button(px+pw*.51,tail-44.,pw*.49,44.,"查看煤仓","goods:coal",1,"coal")

func journal():
	cabinet("北站值班簿","回风镇   /   镇志","book")
	var rows=s.journal
	var first=paging(tail-40.,rows.size(),5)
	for i in mini(5,rows.size()-first):
		var item=rows[i+first]
		var y=py+103.*i
		var cmd="log:"+str(i+first)
		var key=item[2]
		var target=key in R.A.SITES or key in s.buildings or key in s.projects or key in s.stockpiles
		if hover==cmd:fill(px-4.,y-3.,pw+8,95.,Color("393339"))
		text(px,y+18.,R.date(item[0]),15,HONEY,pw*.57,0,sans_bold)
		prose(px,y+47.,pw,item[1],16,PAPER,22,3)
		if target:
			right(px+pw-22.,y+19.,pw*.47,g.title(key),15,ASH)
			icon("go",px+pw-8.,y+13.,14.,GOLD)
			hit(Rect2(px-3,y-3,pw+6.,96.),cmd,"到地图上看看。")
		line(px,y+96.,px+pw,y+96.,SEAM)

func goal_note(i:int)->String:
	match i:
		0:return "在东井和红棚车旁按下鼠标左键，把两处一起框进工作区。继续时间，等水和粮都送回北站。"
		1:return "去卸煤台、旧街和拆车场划工作区。工人会送回煤、木料和废钢。"
		2:return "候车室只能住 36 人。每间木板房能住 12 人，还需 %d 间。建筑前的铜环是暖管接头。"%maxi(0,g.room_goal()-g.count_kind("house"))
		3:return "点屋门的铜环，接到北站或已铺好的暖管。每人每班要 1 张暖券，108 人至少要 3 人看火。"
		4:return "继续时间。18 点交班，夜里要多烧煤。天亮后，老站长会来报信。"
		5:return "点旧机修厂。就地修要 12 捆木料、8 块废钢。迁建用料更多，能把厂址留给住宅。"
		6:return "机修厂每箱零件用 2 块废钢、1 筐煤。再检查一遍粮、水和暖气，照顾好留下的人。"
	return ""

func goals():
	cabinet("过夜，重新开工","回风镇   /   眼下的事","flag")
	var rows=g.pledge()
	var y=py
	for i in rows.size():
		var item=rows[i]
		var cmd="step:"+str(i)
		var open=expanded==i
		var fold=kinetics.approach("task:"+str(i),1. if open else 0.,21.)
		var light=maxf(fold,kinetics.shine(cmd))
		if light>.01:fill(px-3.,y,pw+6.,49.,fade(Color("393339"),light))
		var hue=FROST if item[0] else HONEY if open else PAPER
		var done=kinetics.flip("pledge:"+str(i),bool(item[0]),.32)
		if item[0]:
			var lift=.0 if kinetics.reduced else 6.7*sin(done.t*PI)
			icon("check",px+13.,y+24.,19.+lift,FROST)
		else:mid(px-2.,y+31.,32.,str(i+1),19,HONEY,numbers)
		text(px+41.,y+31.,g.STOPS[i],17,hue,pw*.47,0,sans_bold)
		right(px+pw-25.,y+31.,pw*.5,item[1],15,hue if item[0] else MUTE)
		var mid1=Vector2(px+pw-11.,y+24.)
		brush.draw_line(mid1-Vector2(6.,.0),mid1+Vector2(6.,.0),HONEY,2.03,true)
		var arm=Vector2.from_angle(fold*PI*.5)*6.
		arm=arm.orthogonal()
		if fold<.97:brush.draw_line(mid1-arm,mid1+arm,fade(HONEY,1.-fold),2.03,true)
		hit(Rect2(px,y,pw,49.),cmd)
		y+=49.
		var grow=roundf(140.*fold)
		if grow>=25.:
			var count=mini(3,1+floori((grow-25.)/23.))
			var words=lines_for(goal_note(i),pw-23.,16)
			for n in mini(words.size(),count):text(px+12.,y+23.+n*23.,words[n],16,fade(PAPER,smoothstep(21.+n*23.,45.+n*23.,grow)),pw-23.)
			var label=["找水和粮","去找材料","为新屋选址","分配暖券" if g.goal_route(3)=="desk:warmth" else "先盖房子" if g.goal_route(3)=="place:house" else "铺暖管","查看时间和气温","去机修厂","查看车间"][i]
			if item[0]:label=["看净水收支","看木料收支","看住处","看供暖图","看今天的天气","去机修厂","看零件收支"][i]
			if open and grow>111.:button(px+10.,y+grow-45.,pw-19.,36.,label,"goal_route:"+str(i),2,"mark","",false,16)
		y+=grow
		line(px,y,px+pw,y,SEAM)
	button(px,tail-44.,pw,44.,"收起地图上的引导" if s.coach else "在地图上显示下一步","coach",4,"flag","",false,16)
func guide():
	cabinet("老钟的交代","回风镇   /   手册","book")
	var chapters=[
		["先熟悉北站",[
			["人去哪儿了","大多数人坐车去了地下城。还留下 %d 人，候车室只有 36 个铺位。旧镇拆了，留下的木料正好能盖房。"%s.population],
			["地图怎么动","左键拖地图，或按 "+a.key("move_w")+a.key("move_a")+a.key("move_s")+a.key("move_d")+" 移动。滚轮拉近拉远，按住右键转动视角。"+a.key("overview")+" 回北站。"],
			["什么时候动工","按 "+a.key("toggle")+" 继续或暂停。暂停时照样能派人和选址。时间一走，工人才会出发。再按 "+a.key("speed:1")+" 或 "+a.key("speed:4")+" 改变速度。"]]],
		["找东西，分人手",[
			["找水和粮","东井里有水，红棚车里有面。按 "+a.key("page:crew")+"，按住左键把它们框在一起，松手就有人去搬。想分开管理，单独再圈一次就好。"],
			["谁先去哪里","点「人手」给工作区排先后。有些岗位不能空，点炉房或机修厂，再点「每班保留」旁的加号。"],
			["东西去哪儿了","货卸在北站才入库。顶栏小数字是从早上六点到现在的增减。点一下图标，账上有每笔收支。"]]],
		["入夜前把炉子烧起来",[
			["动手盖房","先收木料和废钢。按 "+a.key("page:build")+" 选木板房，在平地上点一下，按 "+a.key("focus")+" 转向，确认才开工。一间住 12 人。"],
			["把暖气送进屋","按 "+a.key("page:tech")+"，点北站门前的铜环，再点木板房的铜环。看好用料，再确认开工。新管子也能从旧管子上接。"],
			["别忘了夜班","北站每位司炉工通常能供 36 张暖券。给 108 人供暖，每班至少要 3 人。按 "+a.key("heat")+" 检查管子和屋里暖不暖。"]]],
		["明天的事",[
			["机修厂","旧厂在北站西南边。先用旧车床，就地修能省材料。也能把车床搬到别处。开工前先看看仓里还剩多少煤和废钢。"],
			["路和桥","木板路能让工人多跑几趟。按 "+a.key("roads")+"，选两头，再确认。别把路挡在房子下面，跨河要走桥。"],
			["往远处找","按 "+a.key("page:region")+"，点一处菱形标志。考察队带上饮水和粮食离开，在现场回电。等他们返程、到北站卸货，东西才算入库。"]]],
		["自己种菜，自己采煤",[
			["先供水和粮","沿河建汲水站，工人到岗就能取水。余热温室建好以后，还得接入暖管。点温室能看到停产原因，开工以后能看到还要多久收菜。"],
			["给新炉房接管","选中炉房，从它门前接到住处已有的管道。炉房看火的人每班都得有。管子不通、煤用完、热被上游用光都会停暖。"],
			["西山的煤线","从西山旧道带回煤层图，点「建设」里的「工业与科研」，选采煤场。橙红色煤层厚。移动或转动井场，看产量再开工。"]]],
		["暖券和库位",[
			["看谁还冷","点右下角的暖券。每人每班用 1 张，温室和救护所各要 6 张。屋里暖不暖，看真正送到的张数。没床位的人得先有地方住。"],
			["给谁多分一点","在「分配暖券」里按加减号。手动指定的建筑先领，其余按供热法案领。热送不过断管。点「恢复自动」把这栋房子交回统一分配。"],
			["货为什么不卸","点顶栏的物资图标，看已用库位。煤和粮各有上限，不能混放。库满时，返程物资会留在北站。等有空位，或在「建设」里加盖仓库。"]]],
		["学校和科研站",[
			["招研究员","机修厂交货、居民安顿好后，在「工业与科研」建科研站。点科研站招工程师，两班都有人，夜里才能继续画图。"],
			["下一代长大了","儿童 12 岁入学。学生满 16 岁可以学手艺或进修，没进修的学生 18 岁入厂。通过《集中技校法》，工人也能脱产成为工程师。"],
			["多建一站能快多少","全镇每次攻关一个课题。一座站开工是原速，两座是 1.5 倍，三座是 1.75 倍。图纸画好要由机修厂领料试制。"]]],
		["来到议场",[
			["看谁举了手","点「议会」，先挑一份草案。亮色是赞成票，五票能通过。两份草案只能选一份上会，表决未通过也要等下季才能再提。"],
			["回应质询","挑一位反对的代表，听他担心什么。你能用账本证明镇子已经做到了，也能答应两周内做到，或把拨款直接写进议案。每季共三次发言。"],
			["说过的话要算数","法案通过才拨款。限期承诺会在 14 天后查验，结果记进镇志。失约以后，接下来的两季都更难说服这位代表。"]]],
		["沿河谷走出去",[
			["东岸的灯","东桥下游 24 公里有间护路屋。去地区图找它。接人回镇就得给他们备房，留人守桥则能加快修路。"],
			["雪橇道和铁轨","点已经去过的据点，在「货线」派队修路。修好后派两人驻守。先接好靠近回风镇的一段，越远越要靠中继。"],
			["地面以下","沿东岸的旧铁路找编组站，可以打听出第七城的消息。顺着山脊转播台、大断层和海堤，还有三座城。探明后再看联络和管辖。"]]],
		["过完第一个夏天",[
			["让时间继续走","机修厂交货、安顿好居民以后，点上方的「按小时」切到「按天」。原速一天 24 秒，紧要关头按空格停下。"],
			["研究和接班","右上角点「科研」，排入目标时带上前置。试制会领料。打开「带教」先安排四个岗位的接班培训，再去山外找三个专业的老师。"],
			["三条出路","点「目标」或按 "+a.key("page:goals")+"。你可以修建能挺过极寒的城市、协商迁入地下，也能在冲突后接管地区。三条路线可以一起试。"]]],
		["停收公告以后",[
			["一起找位置","在地区图给地表聚落送货，信任到 60 后请他们签字。还需要地下声望到 60。核对容量、让渡或扩容，再试分名额。签字后记得安排发车。"],
			["接管以后","耐寒合金通过试制后才能建军工厂。在「工程」提交动员预算，至少五名代表赞成才能拨款。选中聚落的「管辖」可调动队伍。交接后长期开着联络处，保证当地供给。"],
			["最后一个冬天","封山 90 天，外面的粮和煤进不来。最后七夜，局地接近零下五十度。春末 30 天里，至少四分之三的受托居民都要有衣食住处。"]]]
	]
	var index=paging(tail-36.,chapters.size(),1)
	var chapter=chapters[index]
	part(chapter[0],py)
	for i in 3:
		var row=chapter[1][i]
		var y=py+49.+i*139.
		text(px+3.,y+22.,row[0],17,HONEY,pw,0,sans_bold)
		prose(px+3.,y+52.,pw-6.,row[1],16,PAPER,23,4)
	var link=[["再跟老钟走一趟","retour"],["在地图上划工作区","zone"],["查看建设","build"],["去机修厂","mill"],["查看建设","build"],["分配暖券","desk:warmth"],["查看招募和培训","desk:hiring"],["去议会","desk:vote"],["打开地区图","trips"],["查看目标","goals"],["打开地区图","trips"]][index]
	button(px,tail-104.,pw,44.,link[0],link[1],2,"go","",false,16)

func reminders():
	if a.tool!="" or not s.coach:return
	var guide_info=g.advice()
	var x=22.
	var y=87.
	var width=338.
	var tries=g.pledge().filter(func(row):return row[0]).size()
	var is_urgent=guide_info[4]
	var wait_for_workers=not s.complete and a.speed==0 and ((s.time==R.OPEN and s.flags.get("marked",false)) or (s.projects.size() and not g.first_cold_home() and guide_info[3]!="place:house") or (guide_info[3].begins_with("goods:") and not is_urgent))
	if wait_for_workers:
		var wait="大伙儿在等你发话。等他们走到货堆，装好车，再把东西送回北站。"
		if s.projects.size():wait="工地已经领到材料。等工人走过去，开工后就能看到进度。"
		guide_info=["让时间继续走",wait,"继续    "+a.key("toggle"),"toggle",false]
	leaf("goals",str(a.folded)+":"+guide_info[3]+":"+guide_info[0],14,"goal")
	var lines=lines_for(guide_info[1],width-40.,16).size()
	var high=52. if a.folded else 118.+mini(4,lines)*24.
	var r=Rect2(x,y,width,high)
	brass_panel(r,false,is_urgent)
	if is_urgent:icon("alert",x+27.,y+26.,18.,DANGER)
	else:icon("flag",x+27.,y+26.,19.,GOLD)
	text(x+48.,y+33.,guide_info[0],18,IVORY,width-107.,0,serif_bold)
	mid(x+width-54.,y+32.,48.,"+" if a.folded else "−",21,HONEY,sans_bold)
	hit(Rect2(x,y,width,50.),"fold","展开" if a.folded else "收起")
	if a.folded:return
	line(x+17.,y+48.,r.end.x-17.,y+48.,SEAM)
	prose(x+20.,y+75.,width-40.,guide_info[1],16,PAPER,24,4)
	var btn="hint:"+guide_info[3]
	button(x+17.,r.end.y-49.,width-133.,35.,guide_info[2],btn,2,"go","",false,15)
	button(r.end.x-106.,r.end.y-49.,89.,35.,"战役" if s.complete else "%d / 7"%tries,"goals",4,"flag","点击查看所有小目标。",false,15)

func active_tool():
	if a.tool=="":return
	var is_zone=a.tool=="zone"
	var is_plot=a.tool=="placing"
	var ready=a.ready
	var id=a.kind
	var proposed=not a.plan.is_empty()
	var cost=("需 "+R.bill(a.plan.cost) if a.plan.cost else "无需材料") if proposed else ""
	var title="划工作区" if is_zone else R.SPECS[id][0]
	var label=""
	var note=""
	var problem=""
	if is_zone:
		var choice=a.candidates
		label="松开左键，派人去搬" if a.drag=="zone" and choice.size() else "按住左键，框住地上的物资"
		note="每处派几个人，由镇民按优先级安排。单击也能选一处。"
		if choice.size():note="、".join(choice.map(func(k):return R.STOCKS[k][0]))
	elif is_plot:
		label="确认开工，或再点别处改位置" if ready else "点一块平地，看看能不能建在这里"
		note=R.SPECS[id][6]
		if proposed:problem=a.plan.why
		if id in g.ROW_KINDS:
			label="单击建一座，按住左键拖一排。中键拖动地图。"
		if proposed and a.plan.has("works"):
			var n=a.plan.count
			label="选了 %d 处"%n
			if id in R.CAPACITY:label+="，能住 %d 人"%(n*R.CAPACITY[id])
			if id in g.STREET_KINDS:
				if a.plan.get("blocked",false):label+="，先挪开受阻的位置，再核算暖管" if a.include_pipes else "，暖管另铺"
				else:label+=("，加铺 %d 米暖管"%a.plan.length if a.plan.length else "，门前已有管道") if a.include_pipes else "，暖管另铺"
			note="拖出新的一排可改选址。每处分别施工。" if n>1 else "再点别处可改位置。两边门口都要留出通道。"
		if id=="warehouse":
			var qty=maxi(1,a.plan.get("count",1))
			var extra=R.EXTRA_CAP
			label="%d 座合计多存 %d 筐煤、%d 桶水、%d 份粮。"%[qty,extra.coal*qty,extra.water*qty,extra.food*qty]
			note="还能多存 %d 捆木、%d 块废钢、%d 箱零件。"%[extra.timber*qty,extra.iron*qty,extra.parts*qty]
		if id=="pit":
			label="把井场移到彩色煤层上。选址会影响每小时的产量。"
			if proposed:
				var grade=a.plan.seam
				var each=g.pit_rate(grade)
				label="%s   ·   每人每小时 %d 筐，4 人当班共 %d 筐"%[g.vein_word(grade),each,each*4]
				note="产量按整座井场下的煤层计算，已计入当前气温和技术。"
				if a.plan.get("count",1)>1:
					label="共 %d 座井场，每座派 4 人，每小时共 %d 筐。"%[a.plan.count,a.plan.works.reduce(func(total,b):return total+4*g.pit_rate(b.seam),0)]
	else:
		var pipe=id=="pipe"
		if a.line_start==R.NONE:label="先选起点";note="点北站炉房的铜环，也能从已有管道分支。" if pipe else "点一块空地，或从北站门口开始铺路。"
		elif not ready:
			label="再选另一端"
			note=("点蓝圈，把暖气送到屋门口。" if a.line_start in g.heat_links else "点炉房的铜环或亮着的管道。双圈标出了最近的接头。") if pipe else "点另一块空地。工人铺好木板后，来回要快得多。"
		else:
			label="看好走向再开工"
			note="管子连到了热源。" if pipe and a.plan.get("hot",false) else "还要把这段管子接到热源。" if pipe else "铺好后，工人会自己选省时的路走。"
		if proposed:
			problem=a.plan.why if ready or a.plan.get("length",0)>0 else ""
			if a.plan.length>0:cost=str(a.plan.length)+" 米    "+cost
		if a.whole_street and proposed:
			title="补接暖管"
			label="补铺 %d 段，连到住宅、温室和救护所的门口。"%a.plan.branches
			note="铜色是新管线。原有管道和在建管段不再领料。"
			problem=a.plan.why
	var width=870. if not is_zone else 774.
	var x=(w-width)*.5
	var y=h-231.
	var link_option=is_plot and id in g.STREET_KINDS
	var street_option=id=="pipe" and not ready and not a.whole_street
	if link_option or street_option:
		var bar=Rect2(x+width-265.,y-46.,239.,43.)
		metal(bar,NIGHT,SEAM)
		if link_option:
			pill(bar.position.x+2.,bar.position.y+2.,235.,39.,"connect_plots","✓  一起铺暖管" if a.include_pipes else "暖管另铺",a.include_pipes,"开工前按所画的管线一起算料。点击切换为手动接管。",false,16)
		else:
			button(bar.position.x+2.,bar.position.y+2.,235.,39.,"预览全镇缺的暖管","street_heat",2,"pipe","为住宅、温室和救护所补接暖管。确认后才会领料。",false,15)
		occupy(bar)
	brass_panel(Rect2(x,y,width,114.),true,true)
	medallion("zone" if is_zone else "pipe" if id=="pipe" else R.SPECS[id][1],Vector2(x+46.,y+55.),27.,true)
	text(x+91.,y+34.,title,19,IVORY,192.,0,serif_bold)
	if is_zone:
		text(x+203.,y+35.,label,17,HONEY,396.,0,sans_bold)
		text(x+91.,y+78.,note,16,PAPER,width-253.)
		for j in 3:
			pill(x+width-291.+j*65.,y+16.,62.,33.,"zone_rank:"+str(j+1),R.PRIORITY[j+1],j+1==a.rank,"按这个优先级派人。",false,15)
	else:
		ticking("price:"+id,x+227.,y+34.,cost,16,GOLD,374.,0,sans_bold,1.,IVORY)
		var left_w=width-376.
		ticking("order_phase:"+id,x+91.,y+63.,label,16,ASH,left_w)
		ticking("order_tip:"+id,x+91.,y+90.,clip_str(problem if problem else note,left_w,16),16,DANGER if problem else PAPER,left_w,0,null,1.,DANGER if problem else ICE)
		var bx=x+width-265.
		if is_plot:button(bx,y+17.,109.,36.,"转向   "+a.key("focus"),"turn",4,"","",false,15)
		elif a.line_start!=R.NONE:button(bx,y+17.,109.,36.,"重选起点","restart_line",4,"","",false,15)
		if id=="pipe" and not ready and a.line_start!=R.NONE and a.nearest_heating_end()!=R.NONE:
			button(bx,y+61.,239.,37.,"预览最近的接法","branch",2,"mark","只预览，不领材料。仍可在地图上改终点。",false,16)
		else:button(bx,y+61.,239.,37.,"确认开工     ↵","order",1,"build",problem if problem else ("按图领料，安排工人施工。" if ready else "先点地图选址，再确认开工。"),not ready or not proposed or a.plan.why!="",17)
	button(x+width-(89. if is_zone else 145.),y+17.,72. if is_zone else 119.,36.,"取消" if is_zone else "取消   Esc","close",4,"","返回地图",false,15)
