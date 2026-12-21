extends "res://camp/territory.gd"
const MS=preload("res://data/milestones.gd")

func year_options(yr:int)->Array:
	var card=MS.YEARS[yr]
	var rows=[card[3].duplicate(true),card[4].duplicate(true)]
	if yr==1:
		var n=c.people.filter(func(p):return p.where=="town" and p.home not in ["station","platform"]).size()
		rows[0][3]="给已经住进新屋的 %d 人发长期居住证。旧街改造时，他们有权回迁。"%n
	if yr==2 and c.towns.seventh.proof:
		rows[0][0]="请水厂核对这张票"
		rows[0][3]="换好电台线圈，请报务员对照已有水账查票。地下声望提高 5 点。"
		rows[0][4]="报务员把票号念了一遍。老钟在旧账上点了点。“找着了。水是按人发的，票却按户收。”"
	if yr==4:
		var spare=maxi(0,beds-s.population)
		rows[0][3]="给师生备饭，四人到邻镇借住。授课抵得上单站约 68 天的研究。"
		rows[1][0]="先安置四人"
		rows[1][3]="接来 4 人，其中 2 人能上工。课先停，省下给师生的口粮。"
		if spare<4:rows[1][3]+="还需增建 %d 个床位。"%(4-spare)
		else:
			rows[1][4]="老师把讲义放回箱子，带着新住户去认门。"
			rows.append(["用空床安置，照常开课",{"food":48},{},"接来 4 人，2 人能上工。每天多备 8 桶水、4 份粮。授课抵得上单站约 68 天的研究。","两串钥匙各有了去处。下午，刚搬来的两口子坐到了教室最后一排。"])
	if yr==5 and c.towns.seventh.proof:
		rows[0][3]="请第七城公开答复水账上的疑问，地下声望提高 10 点。"
		rows[0][4]="代表把你带来的旧账放在桌子中央，逐项念出每个数字是怎么算的。"
	if yr==5 and c.towns.seventh.rule and c.towns.seventh.handover:
		rows[0][0]="请水厂和公所一起签字"
		rows[0][3]="把水厂和回风镇签过字的账本贴到两地车站。地下声望提高 10 点，领水标准不变。"
		rows[0][4]="水厂的老会计先签了名。你在旁边签好，叫人把复写纸揭下来，一份留在第七城，另一份带回北站。"
	if yr==6:
		var key=needed_mentor()
		var when=D.date(c.shift+story_shifts("campus"))
		rows[0][3]="材料到校后，"+("由"+H.STUDY[key]+"导师用电台带教。" if key else "实验记录可抵约 59 天的单站研究。")+"预计"+when+"送达。"
		rows[1][3]="预计"+D.date(c.shift+story_shifts("campus",true))+"到站。接回 4 人，2 人能上工。每天多备 8 桶水、4 份粮。"
	if yr==7:
		rows[0][3]="面粉上车，预计 "+R.span(north_freight_shifts()*720)+" 后送达。北山签收后，信任提高 10 点。"
		rows[1][2]={}
		rows[1][3]="泵房的 10 箱零件预计"+D.date(c.shift+2)+"班到站。北山这次收不到面粉。"
	if yr==10:
		rows[0][3]="给灰岭补一车废钢。交货后，灰岭和南坡的信任各提高 10 点。"
		rows[1][3]="灰岭的信任先降 8 点。"+D.date(c.shift+182)+"再领 45 块废钢发车。到站后恢复 6 点，缺货再降 7 点。"
	if yr==11:
		if "rail" in c.hand:
			rows[0][0]="请他带一班见习车"
			rows[0][3]="接班人已经能独立值守。师傅再带一班人，北站下季能多开 1 趟专列。"
			rows[0][4]="师傅把量规借给见习司机。“拿去吧。下回要量，我来找你借。”"
			rows[1][3]="接班人照常上岗，铁路班表不变。"
			rows[1][4]="徒弟把量规放回原处，接过了夜班钥匙。下班的铃响了，这次师傅不用等他。"
		else:
			rows[0][3]="铁路培训往前赶一季。要独立值班，学徒得学满两季。"
			rows[1][3]="已经学过的课时保留。"+("其余课时由北站值班员接着教。" if "start" in c.skills else "还得在「工程」里安排接班培训。")
			rows[1][4]="徒弟理好了交班簿，追出去把落在钉子上的旧围巾递给了师傅。"
	if yr==12:
		if "water" in c.hand:
			rows[0][0]="给泵工开检修课"
			rows[0][3]="泵房已有接班人。用备件教大家修阀门，今后每个汲水岗位每小时多送 1 桶水。"
			rows[0][4]="泵工们学会了自己换阀门。值班员在泵房外的水桶上，往上添了一道新刻度。"
		if statute("L09")==1:rows[1][3]="接下来两季各需 14 份口粮，末季拨足且泵房能运转时完成交接。"
		else:rows[1][3]="保留原来的供水量和班次，不动库存里的备件。" if "water" in c.hand else "轮岗两季，跟班学习照常进行。要独立值班，仍要在「工程」安排接班培训。"
	if yr==13:
		rows[0][3]="预计"+D.date(c.shift+story_shifts("seventh"))+"交货，地下声望提高 10 点。"+("水厂已扩建，原配额不变。" if c.towns.seventh.expanded else "这批备件只够检修，不能扩容。")
		rows[1][3]=D.date(c.shift+365)+"公开复核水账，届时"+("请水厂补交最新记录。" if c.towns.seventh.proof else "取得第七城的原始水账。")
	if yr==14:
		rows[0][3]="预计"+D.date(c.shift+story_shifts("white"))+"送到学校。白河签收后，信任提高 12 点。"
	if yr==15:
		rows[0][0]="照常下班"
		rows[0][3]="工厂按原有班表交班。地下声望提高 6 点。"
		rows[0][4]="厂长拿回申请，在门口喊了一嗓子。“收工吧。剩下的，等下一班来拆。”"
		rows[1][2]={}
		rows[1][3]="加一班，"+D.date(c.shift+1)+"班交回 42 块废钢，随后照常换班。"+("照现在的库位，有 %d 块要在站台等卸。"%maxi(0,42-room_for("iron")) if room_for("iron")<42 else "")
	if yr==16 and not count_kind("exchanger") and not milestone("tanks"):
		rows[1][0]="为储热库预制大罐"
		rows[1][3]="每座储热库能多存一半热量。镇上还没有储热库，建成后就能用上这批大罐。"
		rows[1][4]="师傅把加大的罐体尺寸抄上图纸。等储热库动工，新罐子就能装进去。"
	if yr==16 and milestone("tanks"):
		rows[1][0]="保留原有储热舱"
		rows[1][3]="储热舱已经扩建。热容量不变，留下备用车的检修件。"
		rows[1][4]="仓管员指给老钟看，罐底还留着上回换下来的封条。"
	if yr==17:
		if not c.objections:
			rows[0]=["给照护家属的人送饭",{"food":72},{},"把饭送到行动不便的老人家里。接下来一年，救护所的照护效率提高一半。","食堂的师傅把饭盒多裹了一层毛巾。“这份送到老人床头，另一份，嘱咐她儿子趁热吃。”"]
			rows[0][3]="送饭到家。到"+D.date(c.shift+730)+"班前，救护所的照护效率提高一半。"
			if not count_kind("ward"):rows[0][3]+="镇上还没建救护所，建好才有效。"
		elif c.objections==1:rows[0][3]="只余最后一件申诉。拨出照护补贴，就能把这件事办结。"
		else:rows[0][3]="给照护家属的人发补贴。现有 %d 件安置申诉，能办结 %d 件，余下 %d 件另行安置。"%[c.objections,ceili(c.objections*.5),int(c.objections/2)]
		if c.signed.is_empty() or not c.objections:
			rows[1][0]="暂留镇里照护家人"
			rows[1][4]="他把行李从候车室提回家。调度员划掉那趟车的原安排，腾出一趟专列。"
	if yr==18:
		var n=c.people.filter(func(p):return p.where=="town" and p.cert>0).size()
		var missing_roles=H.LOCKS.filter(func(k):return not k in c.hand).size()
		rows[0][3]="原住户都能回来，暖券跟着旧住址发。" if not missing_roles else "原住户都能回来。尚缺接班人的 %d 个工种各有一季时间跟班学习。"%missing_roles
		rows[1][3]="%d 名持证人保留原址。其余 %d 人重新分房，暖券按新住处发放。"%[n,s.population-n]
	if yr==19:
		rows[1][2]={"food":s.population*3}
		rows[1][3]="按现在的人口够吃 3 天。单独封存，封山时启用。平时断粮会提前开仓。明夏不加车。" 
	if yr==20:
		rows[0][2]={}
		rows[0][3]="占用 1 趟专列。明早 26 箱零件到站，两位师傅留在接待站。"
		rows[1][3]="占用 1 趟专列。明早接回 2 名工程师，须备两张床和两张暖券。"
	return rows

func north_freight_shifts()->int:
	return maxi(1,ceili(leg_time("north",false)/720.))

func local_news(yr:int):
	var data=MS.YEARS[yr]
	var name=data[0]
	var words=data[2]
	if yr==2 and c.towns.seventh.proof:
		words="水票夹在一封家信里。老钟把它压在带回来的账簿上。“这户有三口人，票上却只盖了一道戳。这个戳管一个人，还是管全家？”\n电台坏了两只线圈。修好了能直接问水厂，也可以把原信寄给南坡。"
	if yr==4:
		var room=beds-s.population
		if room>=4:
			words="两位老师刚把讲义摊开，站务员领来四个提着行李的人。他们昨晚住的房子塌了。老钟翻了翻登记簿，又把教室的钥匙推还给老师。“镇上还空着 %d 张床。只要食堂能给师生留饭，这堂课就用不着停。”"%room
		else:
			words="两位老师刚把讲义摊开，站务员就来借教室。昨晚山外塌了一间房，四个人在站台坐了一夜。“先让他们在这儿暖暖身子，还是把他们送去邻镇？再晚一会儿，学生该来了。”"
	if yr==5 and c.towns.seventh.expanded:
		name="水厂交来第一本新账"
		words="“阀门开到第五格了。”第七城的代表把两本账并在一起，指着两行数字。“原来的五百二十人，现在是 %d 人。外头还在传，说城里的人得少领一份水，才能让新来的人住下。”\n南坡和灰岭都带了抄件。他们等你定个办法，怎么把这笔账讲给站外的人听。"%headroom("seventh").total
	elif yr==5 and c.towns.seventh.volunteer:
		name="少领的那一份"
		words="第七城带来一叠按了手印的水票。最上面一张折成了四折。“我们一百二十人每人少领一份水。现在有几户搬进来了？”南坡和灰岭也带了账。"
	if yr==5 and c.towns.seventh.rule and c.towns.seventh.handover:
		name="签在水厂旁边的名字"
		var city=c.towns.seventh
		var supply="每天两千六百份水，一人五份，刚好发完。"
		if city.expanded:supply="水厂扩建后，一天三千零五十份，没人再少领。"
		elif city.volunteer:supply="一百二十个人自愿少领一份，省下的水够二十四人用。"
		words="第七城的会计把账本摊开。“城里现住 %d 人。%s”他把钢笔推到你手边。“从前这里只签我的名字。现在归回风镇管，明早贴出去，这一栏谁签？”\n南坡和灰岭的代表还在等。他们想先拿三地的账对一遍。"%[headroom("seventh").total,supply]
	if yr==12 and not researched("C4"):
		words="泵房门口的班表换了好几张，签名的还是原来那几个人。一个老工人把铅笔递给徒弟。“你来填吧。等将来装上电泵，总得有人会修。”"
	if yr==13:
		if c.towns.seventh.expanded:
			name="水厂的第五格"
			var restored=c.towns.seventh.get("had_reduction",c.orders.any(func(o):return o.size()>3 and o[2]=="share" and o[3]=="seventh"))
			var note="这些年少领过水的人，早就能按原额领了。" if restored else "水票上还是每人五份。"
			words="水厂在信里夹了张旧票，最末一格的印泥已经褪成浅红。“"+note+"这回坏的是二号泵的轴承。大修之前，能匀一批备件吗？”账簿上写着，城里每天能供水 3,050 份，现住 %d 人。"%headroom("seventh").total
		elif not c.towns.seventh.volunteer:
			name="水厂的检修单"
			words="第七城的水厂捎来一张检修单。最下方有两行铅笔字。“明早要停一台泵。照现在的配额，另一台得连轴转。你们能先给我们一批备件吗？”"
	if yr==15:
		name="机修厂要再留一班"
		words="早班铃响了，机修厂里还有人拿着扳手。厂长抖掉袖口的铁屑。“还有最后一批旧车架。让夜班的师傅搭把手，天黑前就能拆完。”\n食堂送来一张领料单。给留下的人备两顿热饭，要从粮仓里拨四十八份口粮。"
	if yr==16:
		words="气象台把封山的日子圈在了第 20 年冬 1 日。老钟在前面又圈了一格，秋 91 日。“这天夜里，最后一趟车得进站。还在山那头的车，开春才回得来。”\n机修厂的人问，先检修备用车，还是去看储热舱？"
		if not count_kind("exchanger") and not milestone("tanks"):words=words.replace("去看储热舱","替将来的储热库把大罐子做好")
	if yr==17 and c.signed.is_empty():
		name="等车的人"
		words="邻镇捎来一份招工名单。柜台前的人接过来看了一会儿，又递了回去。“母亲已经走不了路，家里总得留个人。”站务员把铅笔搁在名单上，等你决定这班车怎么安排。"
	if yr==17 and c.signed.size() and not c.objections:
		name="谁去给母亲送饭"
		words="一位工人拿着调班单来找老钟。“我去外镇上工，每个月都能坐这趟车回来。就是我不在的日子里，谁替我娘去食堂领饭？”老钟把饭票翻过来，问食堂能不能把这份饭送到家。"
	if yr==18 and c.memory.get("year1",1)==1:
		name="写在旧梁上的地址"
		words="修缮班拆下第一根屋梁，才看见背面用铅笔写着当年的住址。那年木料紧张，木匠没能做成门牌。如今街坊带着这些年办下来的证件来问，等旧街换了屋顶，谁还能住回来？"
	if yr==20 and c.trains<1:
		entry_note("最后的货位已经用完","调度员关上了站门。最后几张运单已经交给列车长，没有空车能再进山了。","station","departure")
		c.memory.year20=-1
		return
	var details=[]
	for row in year_options(yr):details.append(choice_note(row[0],row[1],row[2],row[3],"运抵北站"))
	write_decision("year"+str(yr),name,words,"",data[1],details,"回风镇    /    "+R.year_short(s.time))

func award_study(quarters:float):
	c.flags.credit=c.flags.get("credit",0)+int(TICK*quarters)

func admit_helpers(n:int,work:int):
	population_change(n,work,"neighbor")

func adjust_trust(id:String,n:int):
	var state=c.towns[id]
	state.trust=clampi(state.trust+n,0,100)

func local_decision(yr:int,pick:int):
	var card=MS.YEARS[yr]
	var vote=pick
	var selected=year_options(yr)[vote]
	var yes=vote==0
	var moved={}
	for k in selected[1]:
		var extra=stock_after(k,selected[1][k])-maxi(0,s.store[k]-selected[1][k])
		if extra:moved[k]=extra
	var purpose=selected[0]
	if yr==17 and yes:purpose="给照护者发补贴" if c.objections else "食堂送饭到家"
	if yr==15 and not yes:purpose="机修厂加班餐"
	if yr==12 and yes:purpose="泵房检修课" if "water" in c.hand else "泵房接班培训"
	pay(selected[1],purpose)
	var receipt="" if yr==19 and not yes else receive(selected[2],purpose)
	c.memory["year"+str(yr)]=vote
	var ending=selected[4]
	match yr:
		1:
			if yes:
				for who in c.people:
					if who.home not in ["platform","station"] and who.where=="town":who.cert=s.time
		2:
			if yes:c.towns.seventh.proof=true;c.trust=mini(100,c.trust+5)
			else:adjust_trust("south",7)
		4:
			if vote in [0,2]:award_study(.75)
			if vote in [1,2]:admit_helpers(4,2)
		5:
			if yes:c.towns.seventh.proof=true;c.trust=mini(100,c.trust+10)
			else:adjust_trust("south",10);adjust_trust("grey",10)
		6:
			if yes:
				var topic=needed_mentor()
				ending="给旧校区的材料已经上车。"+schedule_car("campus","lesson",selected[1])
				c.board.back()["study"]=topic
			else:ending="四位师生收好实验记录，正往北站赶。"+schedule_car("campus","teachers",{},true)
		7:
			# The two trains are already booked. Release only the chosen one.
			var duration=north_freight_shifts() if yes else 2
			c.board.append({"kind":"flour" if yes else "spares","to":"north","depart":c.shift,"due":c.shift+duration,"goods":selected[1].duplicate() if yes else card[4][2].duplicate(),"inbound":not yes})
			ending="面粉装妥了，北山那边会在卸货后回电。" if yes else "值班员把道岔扳向北站。明晚检修班来卸零件。"
			changes.append(["freight","north",0])
		8:
			if yes:c.flags.harvest=true
			else:c.flags.sidetrack=true
		9:
			if yes:adjust_trust("white",10);adjust_trust("north",10)
		10:
			if yes:ending="调度员把两张运单分开盖章。"+schedule_car("grey","split_steel",selected[1])
			else:adjust_trust("grey",-8);c.flags.debt_end=c.shift+182
		11:
			if yes:
				if "rail" in c.hand:c.flags.relief_train=true
				else:
					c.skills.rail=mini(2*TICK,c.skills.get("rail",0)+TICK)
					if c.skills.rail>=TICK*2 and working_kind("station"):c.hand.rail=s.time
		12:
			if yes:
				if "water" in c.hand:c.flags.pump_lesson=true
				else:
					c.skills.water=2*TICK
					if working_kind("pump") or (researched("C4") and "pump" in running_power):c.hand.water=s.time
			else:c.flags.rotations=2
		13:
			if yes:ending="水厂的备件已经装车。"+schedule_car("seventh","filters",selected[1])
			else:c.flags.papers=c.shift+365
		14:
			if yes:ending="送煤车正往白河学校去。"+schedule_car("white","school_coal",selected[1])
		15:
			if yes:c.trust=mini(100,c.trust+6)
			else:
				ending="食堂把两顿饭都备下了。拆下的废钢在"+D.date(c.shift+1)+"班交给北站。"
				c.flags.extra_shift=c.shift+1
		16:
			if yes:c.flags.spares=true
			else:c.tags.tanks=s.time
		17:
			if not yes:c.trains+=1
			elif c.objections:
				c.objections=int(c.objections/2)
				if not c.objections:c.flags.settled=true
			else:c.flags.care_until=c.shift+730
		18:
			if yes:
				for field in H.LOCKS:
					if field not in c.hand:c.skills[field]=mini(2*TICK,c.skills.get(field,0)+TICK)
			else:
				var rights=c.people.filter(func(p):return p.where=="town" and p.cert>0).size()
				for w in s.workers+s.neighbors:
					if c.people[w.pid].cert<=0:w.remap=true
				shelter()
				identify_citizens("town")
				heat_supply()
				ending+="共有 %d 人持长期居住证。"%rights
		19:
			if yes:c.flags.cars=true
			else:
				var quantity=selected[2].food
				seal_for_the_pass(quantity)
				var count=winter_stock("food")
				ending="北站已单独封存 %d 份应急粮。"%count if count else "粮仓已满。"
				if count<quantity:ending+="另有 %d 份在站台等卸。"%(quantity-count)
				ending+="可在口粮账查看。"
		20:
			c.trains=maxi(0,c.trains-1)
			ending=("检修备件装进了车尾。" if yes else "两位师傅递上工证，上了最后一节车厢。")+schedule_car("seventh","parts_car" if yes else "last_crew",{"parts":26} if yes else {},true,2)
	if selected[1].size():ending+="北站已拨出 "+R.bill(selected[1])+"。"
	if moved:ending+="站台的待卸货物补进 "+R.bill(moved)+"。"
	ending+=receipt
	entry_note(c.telegrams["year"+str(yr)].title,"「"+selected[0]+"」"+ending,"station",card[1],false)
	headline(ending,"station",true)

func winter_responsibilities()->String:
	var districts=0
	var residents=0
	var waiting=0
	for k in A.POST:
		var t=c.towns[k]
		if not t.rule:continue
		if t.handover:
			districts+=1
			residents+=P.people(t)
		else:waiting+=1
	var note=""
	if districts:note="%d 处公所照管 %d 人，记得查当地的供给账。"%[districts,residents]
	elif c.signed.size():
		note="停收后已有 %d 人落户。"%c.moved if c.moved else "还有人在等迁入回执。"
		if c.objections:note+="还有 %d 件申诉没办完。"%c.objections
	if waiting:note+="还有 %d 处没办交接。"%waiting
	return note

func review_population()->String:
	var total=responsibility()
	var local=int(s.population)
	var public_count=0
	for k in A.POST:
		if c.towns[k].rule and c.towns[k].handover:public_count+=P.people(c.towns[k])
	var others=total-local-public_count
	var parts=["回风镇 %d 人"%local]
	if public_count:parts.append("各公所 %d 人"%public_count)
	if others>0:
		var early=c.people.filter(func(p):return p.where=="early" and p.status not in ["natural","season_end"]).size()
		if early>0 and early<=others:
			parts.append("停收前落户 %d 人"%early)
			others-=early
		var settled=c.people.filter(func(p):return p.where in A.CITIES and not c.towns[p.where].rule and p.status=="settled").size()
		if settled>0 and settled<=others:
			parts.append("其他地下城落户 %d 人"%settled if public_count else "停收后落户 %d 人"%settled)
			others-=settled
		if others>0:parts.append("其他在册居民 %d 人"%others)
	var note="受托共 %d 人，至少保障 %d 人。"%[total,ceili(total*.75)]
	if others>=0:note+="、".join(parts)+"。"
	return note

func public_wires():
	var at=D.clock(c.shift)
	if at.year in MS.YEARS and not "year"+str(at.year) in c.memory:
		var offset=[22,118,0,44,55,90,45,32,118,62,107,128,116,70,134,22,94,64,600,330][at.year-1]
		if c.shift%730>=offset:local_news(at.year)
	if c.shift==D.CEASE+6:
		var amount=stranded_count()
		var story="八个人来北站问路。为等一张车票，他们把原来的房子退了。最年长的那位从袋底拿出三本工证。“要是镇里肯收留，我们仨今晚就能去上工。孩子能不能也在这儿上学？”"
		if amount:story="柜台上还放着一张没有盖章的单子。接待站打来电话，问那 %d 个已经上车的人，是回来，还是再等几天？"%amount
		var extra="接 %d 人回镇，每天多备 %d 桶水、%d 份口粮。"%[amount,2*amount,amount] if amount else "8 人在回风镇长期定居，3 人能上工。每天多备 16 桶水、8 份口粮。"
		var missing_beds=maxi(0,s.population+(amount if amount else 8)-beds)
		if missing_beds:extra+="还差 %d 张床。"%missing_beds
		var later="请邻镇先照料这些旅客。15 天以后，他们会回到北站。" if amount else "请邻镇收留这 8 人，他们这次不来回风镇。"
		write_decision("lobby","还在等车的人",story,"","forecourt",[choice_note("接回本镇乘客" if amount else "让他们在镇上安家",{},{},extra),choice_note("请邻镇接应",{},{},later)],"北站    /    停收三天后")
	elif c.shift==D.CEASE+14:
		write_decision("dispute","请愿书上的空白处","南坡送来一份联合请愿书。灰岭的名字已经签在下面，旁边特意给回风镇留了一行。来送信的人说，地下代表也在找你，想先听听那些交还了住处，却没等到车的人怎么说。","","representatives",[
			choice_note("和邻镇联名请愿",{},{},"南坡和灰岭的信任各提高 10 点。"),
			choice_note("先在本镇开听证会",{},{},"地下代表会把当事人的话带回去。地下声望提高 10 点。")],"山外来信    /    停收一周后")
	elif c.shift==D.CEASE+60:
		var record="联名请愿书送回来了。落款处，南坡、灰岭和回风镇的印章挨在一起。" if c.memory.get("dispute",-1)==0 else "听证记录的最后一页写着一句话。“我把房子交了，车没坐上。今晚我拿退回来的票，去哪儿换一张床？”"
		if c.memory.get("dispute",-1)!=0:
			if stranded_count():
				record="听证会散了，接待站的电话又响了。还有 %d 人在等回镇的车。老钟把那一页从会议记录里折了个角。"%stranded_count()
			elif beds>=s.population and warm_count>=s.population:
				record="公示栏上，听证那天的提问还在。“交了房，又没坐上车，今晚我住哪儿？”下面添了一行新字。“全镇 %d 人都有暖屋了。”有人用铅笔在旁边打了个勾。"%s.population
			elif beds<s.population:record="老钟把听证时的名单和昨晚的住宿簿对了一遍。“车上的人都安顿下来了，镇里还少 %d 张床。这一页先别收起来。”"%(s.population-beds)
			else:record="老钟把住宿簿上的空床数划掉。“床是够了。可暖气送不上门，叫人搬进去，我开不了这个口。”"
		write_wire("branches","散会以后",record+"\n老钟把桌子清出来。测井队放下一张地层图，联络员带来了安置协议的草稿。机修厂的代表也留下了一份地区防务提案。","先看一份。三件事都能做，用的是同一批人、物资和列车。","decree",["看地表工程","谈共同安置","看地区管辖"],"议会    /    公告后一个月")
	elif c.shift==D.SEAL:
		var reserve=open_for_the_pass()
		var message="考察、外运和安置列车暂停。检查热源、供电和存粮。最后七夜气温可能降到零下五十度。"
		if reserve>0:message="北站打开了 %d 份应急粮的封条。"%reserve+message
		message+=winter_responsibilities()
		write_wire("seal","山口封了","老钟摘下时刻表，卷起来放进抽屉。“这回要放足九十天。咱们等开春。”",message,"storm",["核对镇里储备"],"北站    /    终冬第一天")
	elif c.shift==D.SEAL+166:
		write_wire("peak","最后七夜","门被雪堵住了。夜班的人从窗户爬进来，一抬眼，前一班的人还坐在炉边。",("今晚起逐夜核对供热。试过车的热源还要一直运转到春末。" if c.flags.get("ready",false) else "今晚起连守七夜。留足锅炉用煤，千万别让电泵和温室停下来。")+winter_responsibilities(),"stoker",["守着炉火"],"回风镇    /    终冬第八十四天")
	elif c.shift==D.REOPEN:
		write_wire("thaw","屋檐下有水声了","候车室的暖管贴着檐口走。管子上那一小撮雪先化了，滴在站台的铁皮雨棚上。门口的人抬头看了一眼。第二滴落下来，有人笑了。","春 63 日早班开始交接，连续查 30 天。四个岗位已有 %d 人能接班，先核对住处和供给。"%c.hand.size()+winter_responsibilities(),"thaw",["看看还有哪些事"],"回风镇    /    山口重开")
	elif c.shift==D.REVIEW:
		write_wire("review","把名册再念一遍","站务员把第一本名册放在了新账簿旁。“打从今天，到春末。咱们一处一处核对。”",review_population()+"接下来 60 班，暖屋、饭和水都不能断。北站、温室、供水和热源要有人值守，电泵可自动运行。","archive",["核对进度"],"回风镇    /    春末交接")
	if c.shift==D.CEASE+1 and c.memory.get("closed",0)==1:entry_note("公告贴出来了","各工班已经知情，北站把原文贴在了退票口。","station","petitioners")
	if c.flags.get("extra_shift",-1)==c.shift:
		entry_note("交班前的最后一车","师傅们把最后一车废钢推到站台，才把饭盒摞回食堂。"+receive({"iron":42},"工场加班"),"station","works")
	if c.flags.get("visitors",0)==c.shift and c.stranded.size():
		for x in c.stranded:come_back(x.ids)
		c.stranded.clear()
		entry_note("接待站有了回信","借住的人已经等到返程的车了。","station","departure")
	if c.flags.get("debt_end",0)==c.shift:
		if s.store.iron>=45:
			add("iron",-45,"补发灰岭钢材")
			entry_note("灰岭的第二张运单","补发的 45 块废钢已经装车。"+schedule_car("grey","repay_steel",{"iron":45}),"grey","archive")
		else:adjust_trust("grey",-7);entry_note("未发出的钢材","北站没能按期补运，灰岭下回要先验货。","grey","archive")
	if c.flags.get("papers",0)==c.shift:
		c.hearing=true
		c.towns.seventh.proof=true
		entry_note("推迟的听证","人们核过账，盖上章，原件留在议会。","station","decree")
	if c.flags.get("harvest",false) and at.year==8 and at.q==1:
		c.flags.harvest=false
		var harvest=receive({"food":s.population*2},"暖年秋收")
		entry_note("黑土地上收了粮","早先开垦的那块地收了 %d 份粮，够全镇 %d 人吃两天。"%[s.population*2,s.population]+harvest,"station","harvest")
	if c.closed and c.academy.size() and not c.flags.get("letter",false) and c.shift>=D.CEASE+70:
		c.flags.letter=true
		write_decision("mentor","导师的车票","一张外镇的聘书搁在实验台上。老师问能不能离开两个星期。“家里来信，说母亲上楼已经要歇两次了。我想去把她接过来。你要信得过我，我在路上也能给学生讲课，只是两边的电台都得修一修。”","","blackboard",[
			choice_note("停课，让老师接人",{},{},"专业带教暂停 14 天。已经上完的课时保留。"),
			choice_note("修电台，两地授课",{"parts":4},{},"老师可以回去接家人，专业课程照常进行。")],"科研站    /    实验室")
	if c.signed.size() and c.objections>0 and not c.flags.get("fair",false):
		c.flags.fair=true
		var own=c.signed.values().all(func(pact):return pact.get("policy","")=="local")
		var public_note="公布本镇登记顺序，让街坊核对自己的工龄。地下声望提高 5 点，申诉留待处理。" if own else "让所有聚落核对份额。地下声望提高 5 点，已有申诉留待处理。"
		var housing="去「工程」给还在等答复的人发口粮和铺盖。" if warm_count>=s.population else "先让落选的人住暖，再到「工程」办安置。"
		write_decision("allocation","为什么没算我的夜班","柜台前的队伍散了，一个人还留在那里。他把工牌贴在玻璃上，指着背面的打孔记录问值班员。“我这几年一直上夜班，怎么到了分车票的时候，一个月都没算进去？”",housing,"petitioners",[
			choice_note("重新核对工龄",{},{},"核实误记，解决 %d 起申诉。已经落户的居民不受影响。"%mini(c.objections,2)),
			choice_note("公布本镇名单" if own else "公开名额分配表",{},{},public_note)],"北站    /    申诉窗口")

func reply(option:int):
	if s.messages.is_empty():return
	var id=s.messages[0]
	if not id in c.telegrams or id.begins_with("signal:"):
		super.reply(option)
		return
	var t=c.telegrams[id]
	if option<0 or option>=t.choices.size():return
	if t.get("details",[]).size()>option and t.details[option].blocked:return
	if id.begins_with("year") and missing(year_options(int(id.trim_prefix("year")))[option][1]):return
	s.messages.pop_front()
	stamp("wire",id,{"reply":option})
	c.memory[id]=option
	var location=id.get_slice(":",1)
	match id.get_slice(":",0):
		"offer":invitation(option)
		"closed":
			if option==0:adjust_trust("south",5);adjust_trust("grey",5)
			else:c.trust=mini(100,c.trust+5)
		"lobby":
			if option==0:
				if c.stranded.size():
					for x in c.stranded:come_back(x.ids)
					c.stranded.clear()
				else:admit_helpers(8,3)
			elif c.stranded.size():c.flags.visitors=c.shift+30
			else:entry_note("邻镇回电","八位旅客已经等到接应，行李也一并带走了。","station","departure")
			c.waiting=0
		"dispute":
			if option==0:adjust_trust("south",10);adjust_trust("grey",10)
			else:c.trust=mini(100,c.trust+10)
		"branches":c.act=["heat","treaty","rule"][option]
		"mentor":
			if option==1 and s.store.parts>=4:add("parts",-4,"合作授课")
			else:c.flags.leave=c.shift+28
		"allocation":
			c.appeals.append([s.time,option,mini(c.objections,2)])
			if option==0:
				c.objections=maxi(0,c.objections-2)
				if not c.objections:c.flags.settled=true
			else:c.trust=mini(100,c.trust+5)
		"civic":
			if option==0 and t.choices.size()>1:
				var why=march("repair",location)
				if why:headline(why,location,true)
		"conflict":
			if option==1 and location in c.front:return_column(location)
		_:
			if id.begins_with("year"):local_decision(int(id.trim_prefix("year")),option)
	if not id.begins_with("year") and not id.begins_with("land") and not id.begins_with("vote"):
		var outcome=t.foot
		if t.get("details",[]).size()>option:
			var chosen=t.details[option]
			outcome=(chosen.payment+"。" if chosen.payment else "")+chosen.reason
		entry_note(t.title,"「"+t.choices[option][0]+"」"+outcome,location if location in A.SITES else "station",t.art,false)
	revision+=1
