extends "res://sim/valley_life.gd"

const Replies=preload("res://data/replies.gd")
const EVENTS=preload("res://data/dispatches.gd")
const CALENDAR={
	0:"arrival",12:"home",184:"autumn",864:"invite",1182:"freeze",
	2006:"closure",2012:"witness",2020:"assembly",2204:"teacher",
	3656:"academy",4580:"cargo",5111:"harvest",5920:"table",6774:"contracts",7500:"retire",
	9500:"aid",10410:"armistice",11102:"timetable",12477:"original",13696:"prepare",
	14210:"last",14236:"pole",14402:"seven",14416:"spring"
}
const DYNAMIC_YEARS={8100:"aging",8860:"review",11700:"drawing"}

func event_card(event_id:String="") -> Array:
	if event_id=="":
		if s.events.is_empty(): return []
		event_id=s.events[0]
	var tag=event_id.get_slice(":",0)
	var item=event_id.get_slice(":",1)
	if EVENTS.CARDS.has(tag):
		var base=EVENTS.CARDS[tag].duplicate(true)
		match tag:
			"arrival":
				# The third night is an appointment, not an immediate switch.
				if s.turn>6:base[2]="旧站务日志　钟远航"
			"original":
				if not s.certificates.is_empty():
					var c=s.certificates[0]
					var entry=s.homes[c[1]]
					var old=household(c[1])
					base[3]+="\n证上写着"+old+"的名字。"
					if entry.status=="resident":base[3]+="他们已经搬去"+entry.at+"，钥匙却还挂在旧地方。"
					elif entry.status=="local":base[3]+="杜平说，今天得让他们知道，下个月该往哪儿寄信。"
			"invite":
				var words=base[4]
				if event_id!="invite" or not present(0) or not present(1) or 0 in s.services.declined or 1 in s.services.declined:
					base[3]="售票窗升起来的时候，队伍里有人踮起脚，往玻璃后面数。\n“还是四张？”\n“就四张。大人孩子都得有票，咱们一家一家往下叫。已经说好留在镇上的，今天就不念了。”"
				elif s.choices.get("home",-1)==1:
					base[3]="林梅领了两张申请，迟迟没往前走。林岚拉着她的袖子。\n“妈，咱们要是走了，钥匙给谁？”\n车还没到站，四个座已经有人在等。葛进的家人也来了，手里提着给他送的晚饭。"
				for i in 3:
					var group=candidates(4,i if i<2 else -1)
					var sums=[]
					for h in group:sums.append(household(h))
					if group.size()>0:
						words[i][1]="、".join(sums)+"，共 %d 人。"%home_size(group)+("司炉班得找人接手。" if 1 in group else "一家人同行。")
					if i in [0,1] and not i in group:
						words[i][1]="这家人已经离开。" if not present(i) else ("他们自己选了留镇。" if i in s.services.declined else "全家坐不下这四个座。")
			"letter":
				var who=work_queue("letter")
				if not who.is_empty():
					base[2]="第七城来信　"+household(who.front())
					if 0 in who and s.register[1][3]=="":
						base[2]="第七城来信　林梅与林岚"
						base[3]="“杜叔叔，我们到了。铺位在水池边，半夜一响，妈妈还以为是站里挂车，起来找鞋。我笑了她一早上。”\n“我已经会用水票了。一天五格，喝一份就划掉一格。”\n信纸末尾，林岚又挤了一行小字。“窗台上的葱还活着吗？”"
					elif 1 in who and s.register[2][3]=="":
						base[2]="第七城来信　葛进"
						base[3]="“每到换班的点，我还是会醒。前天摸黑起来添煤，在床底下找了半天铁锹。卢英笑话我，说地下城哪来的锅炉。”\n“这儿每天发五份水。你们要是回信，告诉我一声，西口街那条旧管后来修了没有？”"
			"drawing":
				var list=ballot_households(false)
				var workers=drawing_workers(list)
				var quote="这回轮不到泵房的人。有人松了口气，也有人把收拾好的箱子拎了回去。" if workers.is_empty() else ("“"+"、".join(workers)+"。”\n泵房门口的人先鼓起了掌。等大伙儿散了，才有人想起来问，今晚谁去值班？")
				var backup=tech("C4") or s.handover.water
				base[3]="团聚专列批了二十四个座。站务员把纸折成窄窄一条，按户念名字。\n"+quote
				base[4][0][1]="这 24 人可以登车团聚。泵房的夜班有人接。" if backup or workers.is_empty() else "这 24 人可以登车团聚。夜班若凑不齐两名泵工，就得留煤融雪。"
			"closure":
				base[3]+="\n北站退回了 %d 户、%d 人的申请。"%[s.docket.frozen.size(),home_size(s.docket.frozen)]
			"witness":
				if flag("list_public"):base[3]+="名单贴出去三天了。"
				elif flag("temporary"):base[3]+="临时添的二十八张床已经排进了候车厅。"
				else:base[3]+="“名单还没贴出来，等车的人可都在这儿。”"
				base[3]+="\n还有 %d 户、%d 个人等着你给个能收信的住址。"%[s.waitlist,home_size(s.docket.waiting)]
				base[4][2][1]="三十天内要备好 %d 个床位，目前有 %d 个。"%[home_size(s.docket.waiting),new_beds()]
			"last":
				base[3]+="\n还有 %d 人拿到了批文，没坐上车。"%s.right if s.right>0 else "\n北站已经没有等着发车的批文了。"
			"mentor":
				base[2]="技术分院　"+s.mentors[item].name
				base[4][2][1]="老师留在镇上，不再带班。没带完的学徒，还得另请老师。"
			"pumps":
				base[4][2][1]="镇里还没表决过，自动化以后大家怎么转岗。" if law("L09")==-1 else "按《"+D.LAWS.L09[1+2*law("L09")]+"》办理。"
			"water_turn":
				base[4][1][1]="有人退出就要补水，否则要少发几张票。"
			"review":
				if s.services.get("volunteer_due",-1)==s.turn:
					base[0]="正好两年"
					base[3]="许秋把两张水票并在一起。“您看，旧的这张边都磨圆了。”\n两年前在这张桌子上签名的人又来了。小男孩自己把凳子挪到妈妈身边，抬手够到了桌上的杯子。\n“我都不用人抱了，怎么妈妈还只领四份？”"
			"steady":
				if not "water_turn" in s.choices and s.choices.get("gate_notice",-1)!=1:
					base[0]="多出来的那排杯子"
					base[3]="许秋在水池边添了第二排搪瓷杯。有位老人照旧站在第一排后面，等了老半天。\n“这边也能接了？”他拧开龙头，看着水淌进杯子里，忽然想起什么，回过头冲门外喊：“老伴，快来！”"
					base[4][0][0]="把修水厂的工班记进名册"
			"joint":
				var left=quota_data().free
				if not "water_turn" in s.choices and s.choices.get("gate_notice",-1)!=1:
					base[0]="多摆一张桌子"
					base[3]="新水管通了。食堂的师傅来得比抄表的人还早，手里攥着一叠领碗筷的单子。\n“那八十张空床，往后就能住人了？”\n许秋把今日的账给他看。“还空着 %d 个位置。先听听各镇怎么说吧。”"%left
				elif s.seventh_moved>0:
					base[3]="进水管并网了。食堂师傅来领碗筷，翻到簿子里夹着一张旧专列的票根。\n“先把这班车上的人算进去。”许秋拨了拨算盘，“还有 %d 个位置。咱们得再坐下来谈一谈。”"%left
			"last_bell":
				if not s.certificates.is_empty():
					base[3]+="\n第一张证开给了"+household(s.certificates[0][1])+"。"
		# When a representative has already left, the office speaks through
		# the person on shift. Do not put new words in a dead resident's mouth.
		for identity in [[2,"葛进","当班司炉工"],[6,"孟少琴","代课老师"],[7,"费宁","值班医生"],[8,"钟远航","站务长"],[12,"郝青松","当班泵工"],[106,"田端","机修厂长"],[168,"蒋芷","西口街代表"],[1808,"马卫东","河滩街代表"]]:
			if (base[2].contains(identity[1]) or base[3].contains(identity[1])) and tag not in ["letter","original","last_bell","invite"] and not employed(identity[0]):
				base[2]=base[2].replace(identity[1],identity[2])
				base[3]=base[3].replace(identity[1],identity[2])
				if identity[0]==106:base[3]=base[3].replace("老田","厂长")
				if identity[0]==6:base[3]=base[3].replace("孟老师","老师")
		return base
	match tag:
		"explore":
			var e=D.FINDS[item]
			var line="现场登记，接专家和资料回镇。"
			var explain=e[5]+"有了档案和导师，本地就能开班带徒弟。"
			if item=="village":
				line="接纳医生和家属"
				explain="接收四人，额外开放 16 张病床。"
			elif item=="siding":
				line="恢复装卸"
				explain="第一次修通，就能加开常设车次，还能带回建材和煤。"
			elif item=="radio":
				line="重新接上电报"
				explain="地表四镇和第七城对我们的信任各上升 5 点。"
			if item in ["college","springs","seeds"]:
				var key=["college","springs","seeds"].find(item)
				var teacher=D.MENTORS[key]
				var reason=teacher+"愿意共用"+e[5]+"的教学资料。"
				var invite="聘任导师与家属"
				if item in s.mentors:
					reason="上次的协议仍存档，可在新学期前调整带教方式。"
					invite="恢复本地带教"
				return [e[0],e[3],"考察队 · "+e[5],e[1]+reason,[
					[invite,"技术分院开课了。两季毕业，新来的家属还得安排住处。",{}],
					["抢运物资，改日再访","带回 27 份建材、10 个零件和 81 份煤。",{}],
					["和南坡合办分院","三季毕业，南坡信任不足 35 时停课。",{"steel":-10,"south":7}],
					["派本地学员进修","借用原实验室。三季毕业，报名另需车次和食物。",{"parts":-2}]]]
			return [e[0],e[3],"考察队 · 现场电报",e[1],[
				[line,explain,{}],
				["抢运紧缺物资","带回 27 份建材、10 个零件和 81 份煤。",{}],
				["交给南坡共同保管","收到 15,600 份粮食，南坡答应一起保管。",{}]]]
		"withdraw":
			var water=quota_data()
			var actual=maxi(0,water.used-water.daily)
			var claim="还能新接 %d 人。超出部分的批文留着，等水够了再用。"%water.free
			var price={}
			if actual>0:
				claim="每天少 %d 份，%d 人领不齐。人照常接收，缺的水可以过后开备用机补上。"%[actual,water.gap]
				price={"trust":-3}
			var question="车上的人照接，水从哪儿补？" if s.seventh_moved>0 else "下趟车，得少接三个人。"
			return ["票背面的章","water","第七城接待处　许秋","“我妈出院了，在家得多洗几回床单。您说的随时可退，还算数吗？”\n许秋把水票翻过来。一个月前盖的章，红印还蹭在折痕上。\n“我把第五格还给她了。今天一共来了十五个人。"+question+"”",[
				["把水厂那台备用机修好","每天多供十五份，直到扩建通水。",{"steel":-12,"parts":-4}],
				["给愿意接替的十五人备过冬粮","另有十五人签字，原来的住户领足五份。",{"food":-3600}],
				["按现在的水量安排下一班车",claim,price]]]
		"petition":
			return ["我的名字呢","petitioners","北站公示栏　候车人","“您帮我看看，换过工号的，算哪一年？”\n她把工牌举到眼前。旁边的小伙子在名单上一行一行找，终于找到了。两个人的工龄都抄错了。\n还有 %d 个座位等着安排。%d 户人家要求重查。"%[s.right,s.objections],[
				["逐户公开复核","改正两份记录。安排正式住处和补偿。",{"steel":-11,"food":-4800,"trust":4}],
				["承诺三十天内处理","可以在联席会议上，给落选的家庭安排补偿。",{}],
				["维持分配结果","候补家庭的申诉继续保留。",{"trust":-6}]]]
		"appeal":
			return ["第三十天","petitioners","北站复核窗口　上午","窗外那双手还举着旧工牌。\n“您说三十天。我怕算错，把那天也算上了，昨天就来过一趟。”\n还有 %d 户人家没收到答复。"%s.objections,[
				["划拨过冬补偿","给所有候补家庭安排住处，将来的申请权也留着。",{"steel":-24,"food":-6600,"trust":5}],
				["继续分批处理","留下复审记录，居民要求追责。",{"trust":-8}]]]
		"rule":
			var r=D.TOWNS[item]
			var req=s.conflict.mode=="requisition"
			var verdict="这一带已经遭了损失，能拿到的只有还没用掉的库存。" if req else ("公共机构完成移交，登记原有居民 %d 人。"%r[3] if s.conflict.effort>=(78 if item=="seventh" else 49) else "没能接管公共机构。就这么接受，损失还会扩大。")
			return ["从"+r[0]+"送回来的名单","embers","联络站　待签收","客运停了。站务员拿来一张失联名单，铅笔还夹在中间。\n“这几行先别誊清。昨晚有个人自己走回来了。”\n"+verdict,[
				["接受结果，登记损失","会有伤亡和失散，原有居民不能从名册上划掉。",{}],
				["立即停战并撤回","放弃索取和接管。此前损失的物资不会退回。",{}]]]
		"signed":
			var deep=item=="seventh"
			var data=s.territory[item]
			return ["轮到你签字" if deep else "仓库门前","under" if deep else "embers","交接委员会　第一天",("管水的人解下腰间的钥匙，推给你。\n“这把开水厂，那把开食堂。明早五点，门口就有人排队。您记得来。”" if deep else "仓库换了锁。门外的人端着碗，问今天凭旧票还领不领得到饭。")+"\n当地原有 %d 人，拿到足额供给的有 %d 人。"%[data.total,data.served],[
				["交付补给，恢复民用生产","本次为辖区原有居民补齐供给。",{"steel":-27,"food":-11200,"coal":-132,"trust":4}],
				["与居民代表共同管理","交给地方工班，能供养的人会更多。",{"steel":-12,"food":-5100}],
				["维持现状","先留着物资，但辖区里的供应还得补齐。",{"trust":-5}]]]
		"obligation":
			return ["您那天签过字的","petitioners","公议厅　来访登记","来人把当年的字据摊在桌上，拿茶缸压平卷起的纸角。\n“您看看落款。今天还得等吗？”\n约定的期限已过。欠下的这件事还没办成。\n"+item+"。",[
				["立即补偿","按户登记过冬物资。",{"food":-3600,"steel":-8}],
				["公开说明缺口","保留违约记录。",{"trust":-7}]]]
	return ["山谷来信","field","站务室","列车报平安。",[["收下电报","归档。",{}]]]

func condition(card:String,index:int) -> String:
	var data=event_card(card)
	if index<0 or index>=data[4].size(): return "没有这项选择"
	var cost={}
	var line=data[4][index]
	for key in line[2]:
		if line[2][key]<0 and (key in s.stock or key=="rail"): cost[key]=-line[2][key]
	var event_tag=card.get_slice(":",0)
	if event_tag=="invite" and index<3:
		var group=candidates(4,index if index<2 else -1)
		if index<2 and not index in group:return data[4][index][1]
		if group.is_empty():return "已无合适的整户家庭"
	if event_tag=="drawing" and index<2:
		if quota_data().free<24 or s.services.pilot_ready-s.services.pilot_used<24:return "能接收的名额不到二十四个。"
		if ballot_households(index==1).size()!=6:return "这一批没人能补上，先缓一缓吧。"
		if index==1 and drawing_workers(ballot_households(false)).is_empty():return "这一轮没有泵工离岗。"
	if event_tag=="mentor" and index==0:
		var member=s.mentors[card.get_slice(":",1)].get("home",-1)
		if member<0 or not present(member) or family_count(member)>quota_data().free or sealed() or member in s.services.declined:return "还没有能让全家团聚的位置，或者本人想留在镇上。"
	if card=="last":
		if index==0 and built("exchanger")==0: return "尚无换热储库"
		if index==2:
			if s.right<2: return "还没有能让整户人家迁入的名额。"
			if s.rail<=0 or "L" not in s.grid: return "需要一趟专列，还得点亮北站。"
	if card=="review" and index==0 and flag("water_works"): return "已在施工"
	return missing(cost)

func choose(index:int) -> String:
	if s.events.is_empty(): return "当前没有议题"
	var event_id=s.events[0]
	var tag=event_id.get_slice(":",0)
	var item=event_id.get_slice(":",1)
	var card=event_card(event_id)
	var why=condition(event_id,index)
	if not why.is_empty(): return why
	if tag=="last" and index==2:
		var msg=dispatch_seats(240)
		if msg!="": return msg
	s.events.pop_front()
	s.choices[event_id]=index
	reward(card[4][index][2])
	var reply_label=card[4][index][0]
	var gap="　" if reply_label.ends_with("”") else "。"
	remember(card[0],reply_label+gap+card[4][index][1],card[1])
	if not s.has("transcripts"):s["transcripts"]={}
	s.transcripts[str(s.decisions.size()-1)]={"speaker":card[2],"story":card[3],"result":card[4][index][2].duplicate(true),"key":event_id,"at_input":s.command_log.size() if s.replayable else -1}
	var record=str(s.decisions.size()-1)
	apply_story(tag,item,index)
	var line=Replies.answer(self,tag,index,item)
	if not line.is_empty():s.transcripts[record]["reply"]=line
	hold=true
	pulse("order")
	return ""

func apply_story(tag:String,item:String,i:int) -> void:
	river_actions(tag,i)
	match tag:
		"home":
			if i<2:
				s.laws["L01"]=i
				s.vote_season=D.clock(s.turn).season
				var voices=vote_info("L01",i)
				var yes=voices.filter(func(row):return row[2]).size()
				s.hearings.append([s.turn,"L01",i,voices,yes])
			allocate_house(i)
		"arrival": note("want_coal",i==0)
		"autumn":
			if i==0: s.promises.append([s.turn+60,"归还借料","loan"])
		"invite":
			if i==3: return
			var home=i if i<2 else -1
			var grp=candidates(4,home)
			if not grp.is_empty():
				board(grp,"invited",5)
				if 1 in grp: s.worker_loss=1
				rebalance()
				pulse("farewell")
		"letter":
			if i==1: note("letter_proof")
		"freeze": note("frozen",i==1)
		"closure":
			if i==0: publish_files()
			if i==1: note("temporary")
			if i==2: s.promises.append([s.turn+60,"公开候补名册","list"])
		"witness":
			if i==0:settle_waiting("school")
			elif i==1:settle_waiting("street")
			elif i==2:s.promises.append([s.turn+60,"候车人新址","beds"])
		"obligation":
			if i==0:
				if item=="候车人新址":settle_waiting("relief")
				if item=="公开候补名册":publish_files()
		"relay":
			if i==0 and not flag("list_public"):publish_files()
		"assembly": note("interests",i)
		"academy":
			if i==0: complete_expert("college")
		"retire":
			if i==0 and not s.handover.water and not s.training.has("water"):
				for candidate in range(52,s.register.size()):
					if employed(candidate) and age(candidate)<52 and candidate not in s.apprentices:
						s.training["water"]=[2,candidate]
						s.apprentices.append(candidate)
						detail(s.register[candidate][0],person_name(candidate)+"加入泵房接班班组。")
						break
		"pumps":
			var type=i if i!=2 else law("L09")
			var transit=0
			for who in range(3,21):
				var h=s.homes[who]
				if h.status!="local" or h.cert=="长期居住证": continue
				if who<17 and type!=1:
					if law("L01")==0:
						record_certificate(who,"转岗保障",365,"过渡宿舍")
						if type==0:s.docket.bridge.append(who)
					detail(who,"泵站岗位接替登记，工龄继续计算。")
					transit+=1
				elif type==1:detail(who,"工时可以共用，原岗位的宿舍保留。")
			if i==2 and type==1:boost("teams",-1)
			if type==0:
				s.notes["bridge_seasons"]=2
				s.worker_loss=1
				s.notes["transition"]=transit
			elif type<0:
				s.objections+=transit
				change_trust(-4)
			rebalance()
		"review":
			if i==0 and not s.seventh_built:
				note("water_works")
				s.notes["works_due"]=s.turn+94
		"armistice":
			if i==0 and s.callup>0: s.callup-=1
		"drawing":confirm_drawing(i)
		"original":
			if not s.certificates.is_empty():
				var which=s.certificates[0][1]
				var h=s.homes[which]
				if h.status=="local":
					if i==1: record_certificate(which,h.cert,0,"老城街换热新居")
					elif i==2: record_certificate(which,"临时证",90,"临时宿舍")
					else: detail(which,"热管绕过旧屋。")
				else: detail(which,"原持证人已在别处落户，保留旧址记录。")
		"prepare":
			if i==1: graduate()
		"last":
			if i in [0,1]: pulse("train","heat" if i==0 else "cargo")
		"seven": note("nights",i==0)
		"hearing": s.next_review=s.turn+28
		"million":
			if i==0: s.corn=false
		"mentor":
			if i!=1:
				s.mentors[item].here=false
				s.mentors[item].reason="停止驻校带教"
				var index=s.mentors[item].get("home",-1)
				if index>=0:
					detail(index,"交回带教证件，带教用的材料留在分院。")
					if i==0 and present(index) and family_count(index)<=quota_data().free and not sealed():
						s.seventh_moved+=board([index],"pilot",7)
						rebalance()
						pulse("farewell")
		"explore": return_exploration(item,i)
		"petition":
			if i==0: s.objections=maxi(0,s.objections-25-10*built("dorm"))
		"appeal":
			if i==0: s.objections=0
		"rule": resolve_war(item,i)
		"signed":
			var entry=s.territory[item]
			if i==0: entry.served=entry.total
			elif i==1: entry.served=ceili(0.87*entry.total)
			if i<2: entry.legitimacy=83
			if i==0: note("controlled_"+item)
			if item=="seventh": note("account")
	for key in capacity():
		s.stock[key]=mini(s.stock[key],capacity()[key])

func complete_expert(key:String) -> void:
	var old=s.away
	complete_exploration(key,0)
	s.away=old

func due_events() -> void:
	var t=s.turn
	if t==5 and flag("want_coal") and "L" in s.grid:news("北站的灯亮着。保持供电到明早六点，煤车就能靠站。","north")
	if t==6:
		var ok=flag("want_coal") and "L" in s.grid
		if ok:
			note("first_delivery")
			reward({"coal":220,"trust":3})
			Book.post(s,"coal","第三夜北站卸煤",220)
			annotate("arrival","北站夜班","过桥的时候，司机看见了灯。车停了。卸下二百二十份煤，他在货单背面给咱们画了个小灯泡。",5)
			news("站灯亮了。首列煤车靠站，卸下 220 份煤。","north",true)
		else:
			if flag("want_coal"):
				change_trust(-2)
				annotate("arrival","北站夜班","桥头传来一长声汽笛。答应给司机看的灯没亮。等我们赶到站台，最后一节车厢也过去了。",5)
			else:annotate("arrival","北站夜班","照说好的，车没停。司机过桥时鸣了一声笛，值班的人隔着窗子朝他摆了摆手。",5)
			news("煤车过桥了。想补煤，试试去区域地图找灰岭谈。","north",true)
		pulse("train","cargo" if ok else "through")
	if t==910:
		if flag("letter_in"):issue("letter")
		else:issue("neighbor_letter")
	if t==1542+posmod(s.seed,130) and s.underground<8: issue("invite:second")
	if t==D.CEASE:
		s.closure=true
		stop_admissions()
		change_trust(-12)
		pulse("radio")
		for job in s.travel:
			if job.kind=="invited": job.at=t
	if t==2960 and not flag("account"):
		note("account")
		issue("audit")
	if CALENDAR.has(t): issue(CALENDAR[t])
	if DYNAMIC_YEARS.has(t):
		if t==8100 and not tech("C4"): issue("aging")
		if t==8860:
			if s.seventh_built:issue("steady")
			elif s.voluntary:issue("review")
			else:issue("no_transfer")
		if t==11700:
			issue("drawing" if drawing_offer() else "stay")
	if t==D.SEAL:
		s.storm_prep=(built("geo")>0 or fixed("train")) and tech_ready()
		pulse("storm")
	if flag("nights") and t>=14402 and t<14416 and t%2==1:
		news("极点第 %d 夜，当前预报 %d °C。"%[int((t-14403)/2)+1,temp_forecast(t).temp],"boiler",true)
	if t==D.REVIEW: news("开始最后三十天。供暖、净水、口粮和接班人，都要一项项核对了。","hall",true)
	if t==s.notes.get("works_due",-1):
		s.seventh_built=true
		s.voluntary=false
		note("water_works",false)
		var seats=quota_data().free
		annotate("audit","第七城水厂","新管子通水了。日供三千零五十份。把已经上车的人都算进去，还能安顿 %d 人。"%seats)
		annotate("water_turn","值班员的便条","今天发的水票又有了第五格。那位领了四份就走的老人，我追到楼梯口才叫住他。")
		annotate("withdraw","水厂通水","第五格还给了每一位住户。新管子每天供三千零五十份水，旧的备用机不再计入供水。")
		annotate("gate_notice","水务室","今天起按新水管的流量发票。值班员提着那只搪瓷杯，到最后一栋楼试过了。")
		issue("joint")
	if s.hunger>=1 and s.corn and law("L03")!=0 and "million" not in s.choices:
		if law("L03")==1:
			var ration_release=mini(capacity().food-s.stock.food,26000)
			s.stock.food+=ration_release
			Book.post(s,"food","按救济法动用留种",ration_release)
			s.corn=false
			news("按当季救济法，动用 26,000 份留种。","store",true)
		else: issue("million")
	if t>4800 and not flag("mentor_event") and s.seventh_built:
		for key in s.mentors:
			if key in s.training and s.mentors[key].get("method","本地聘任")=="本地聘任" and available_tutor(key):
				note("mentor_event")
				issue("mentor:"+key)
				break
	for i in range(s.promises.size()-1,-1,-1):
		var x=s.promises[i]
		if x[0]>t: continue
		var ok=false
		match x[2]:
			"loan":
				ok=s.stock.steel>=10
				if ok:
					s.stock.steel-=10
					Book.post(s,"steel","归还旧厂借料",-10)
			"beds":
				ok=s.waitlist==0 or new_beds()>=home_size(s.docket.waiting)
				if ok and s.waitlist>0:settle_waiting("dorm")
			"list": ok=flag("list_public")
		if x[2]=="loan":annotate("autumn","旧厂出库单","借走的十份建材如数送回。老厂的会计在借条上打了一个大大的勾。" if ok else "还料的日子到了，十份建材没凑齐。会计把老借条带回了公议厅。")
		if x[2]=="list":annotate("closure","站前公示栏","三十天的期限到了。那张名单已经贴出，站务员把被风吹卷的一角又钉了一回。" if ok else "第三十天，公示栏上还是空的。候车室派人拿着寄存票来找你。")
		if ok: news(x[1]+"已兑现。","hall")
		else: issue("obligation:"+x[1])
		s.promises.remove_at(i)
	# Disputes bring the council into the stores. A political opinion alone
	# never disbands a functioning city.
	if s.trust<18 and s.next_review==0 and t>=s.notes.get("review_after",0) and not flag("watchmen"):
		issue("hearing:"+str(t))
	if s.next_review>0 and t>=s.next_review:
		s.next_review=0
		note("review_after",t+180)
		var short=s.last.get("water_gap",0)>0 or s.last.get("food_gap",0)>0 or s.last.get("hot",{}).get("gap",0)>0
		if short:
			if not flag("watchmen"):
				note("watchmen")
				note("supplied_for",0)
				s.teams_base-=1
				rebalance()
			annotate("hearing","听证记录","代表们挨家核对领水和领粮的签字。先借一组工人帮忙，连续三天供给齐了就让他们回去。")
			news("各街还在等物资。议会调走一组工人核查，连续供给三天后归队。","hall",true)
		else:
			annotate("hearing","听证记录","最后一张水票也盖了章。代表们撤回提案，把核过的账交给了住户。")
			news("水、粮和暖气都送到了。三街代表撤回了罢免提议。","hall",true)
	if s.decree_until==t and s.emergency!="":
		if s.emergency=="night":
			s.teams_base-=2
			rebalance()
		s.emergency=""
		news("紧急令期满。已发出的证件仍有记录。","hall")
	if t>=182 and s.certificates.size()>0 and s.homes[0].cert=="临时暖房证" and t>=s.homes[0].until:
		s.homes[0].cert="待复审"
		s.objections+=1
		news("临时暖房证到期，林梅递交了复审申请。","house",true)

func tech_ready() -> bool:
	return s.grads.has("college") and s.grads.has("springs") and s.grads.has("seeds")
