extends "res://camp/simulation.gd"
const FloorBook=preload("res://data/chamber.gd")
const Debate=preload("res://data/voices.gd")
const ROUNDS=3
const MOBILISATION=preload("res://data/docket.gd").PILOTS["mobilise"]

func mobilisation_issue()->String:
	if c.budgets.get("mobilise",false):return "动员经费已拨付。要派人出镇，仍须在地区图上单独下令。"
	if not c.closed:return "停收公告发布后，议会才受理动员预算。"
	if not count_kind("foundry"):return "先试制耐寒合金，再建一座军工厂。"
	if seal():return "山口已封，专列停开。"
	if c.vote==R.season(s.time).season:return "本季已经表决过了。下季可再提案。"
	if c.trains<MOBILISATION[3]:return "本季还要留出一趟专列。"
	return ""

func motion_cost(id:String,additional:Dictionary)->Dictionary:
	var cost=additional.duplicate()
	if id=="mobilise":
		for k in MOBILISATION[2]:cost[k]=cost.get(k,0)+MOBILISATION[2][k]
	return cost

func latest_ballot(id:String,way:=-1,enacted_only:=false)->Array:
	for i in range(c.votes.size()-1,-1,-1):
		var row=c.votes[i]
		if row[1]==id and row.size()>=7 and (way<0 or row[2]==way) and (not enacted_only or row[5]):return row
	return []

func motion_proof(id:String,way:int,subject:int)->Array:
	if id!="mobilise":return check_seat(subject)
	var fee=motion_cost(id,review_fee(id,way))
	match subject:
		11:
			var food=stock_after("food",fee.get("food",0))
			var goal=3*need_per_day("food")
			return [food>=goal,"拨款后还剩 %d 份口粮，镇上三天要吃 %d 份。"%[food,goal]]
		12:
			var cars=c.trains-MOBILISATION[3]
			return [cars>0,"拨给军工厂一趟后，本季还能调 %d 趟专列。"%maxi(0,cars)]
		3:
			var coal=stock_after("coal",fee.get("coal",0))
			var daily=maxi(24,24*burn)
			return [sources.size()>0 and coal>=daily,"拨款后还有 %d 筐煤，按当前火力一天要烧 %d 筐。"%[coal,daily]]
		4:
			var parts=stock_after("parts",fee.get("parts",0))
			return [working_kind("mill")>0 and parts>=6,"机修厂有 %d 人值班，拨款后还剩 %d 箱零件。"%[working_kind("mill"),parts]]
	return check_seat(subject)

func discussion_key(id:String,way:int)->String:
	return "%s/%d"%[id,way]

func law_name(id:String,way:int)->String:
	if id=="mobilise":return "军工厂动员预算"
	if way==0:return "废止《"+D.LAWS[id][1 if statute(id)==1 else 3]+"》"
	return D.LAWS[id][1 if way==1 else 3]

func unresolved(party:int)->bool:
	return c.pledges.any(func(p):return p.seat==party and p.result=="pending")

func doubtful(party:int)->bool:
	return c.flags.get("doubt_"+str(party),-1)>=R.season(s.time).season

func issue_topic(id:String,seat:int)->int:
	if id=="mobilise":return FloorBook.MOBILISATION[seat][0]
	return FloorBook.SUBJECTS[id][seat] if id in FloorBook.SUBJECTS else seat

func topic_for_record(row:Dictionary)->int:
	# A pledge retains exactly the condition that was agreed on, including
	# older pledges that were keyed only to a councillor, not to the bill.
	return int(row.get("topic",row.seat))

func check_seat(i:int)->Array:
	var loads=s.store
	match i:
		0:return [warm_count>=s.population,"全镇 %d 人，%d 人住进了有暖气的房间。"%[s.population,warm_count]]
		1:return [beds>=s.population,"全镇有 %d 张床，现住 %d 人。"%[beds,s.population]]
		2:return [loads.water>=need_per_day("water"),"现有 %d 桶净水，全镇一天喝掉 %d 桶。"%[loads.water,need_per_day("water")]]
		3:
			var target=maxi(24,24*burn)
			return [sources.size()>0 and loads.coal>=target,"供热的设备有 %d 处，库里有 %d 筐煤。按当前火力要备 %d 筐。"%[sources.size(),loads.coal,target]]
		4:return [working_kind("mill")>0 and loads.parts>=6,"机修厂有 %d 人在岗，货架上有 %d 箱零件。"%[working_kind("mill"),loads.parts]]
		5:return [loads.food>=need_per_day("food")*2 and s.waiting.is_empty(),"仓里有 %d 份口粮，两天要吃 %d 份。站台还有 %d 批货没卸完。"%[loads.food,need_per_day("food")*2,s.waiting.size()]]
		6:
			var labs=working_kind("lab")
			return [labs>0,"科研站有 %d 名研究员在岗，正在进修的有 %d 人。"%[labs,c.classroom.size()]]
		7:
			var warm=s.buildings.values().any(func(b):return b.kind=="ward" and b.warm)
			return [s.sick*10<s.population and (warm or not s.sick),"全镇有 %d 人生病。%s"%[s.sick,"救护所里有暖气。" if warm else "还没有能取暖的病房。"]]
		8:
			var pumps=working_kind("pump")
			var power=count_kind("pump") and researched("C4") and "pump" in running_power
			return [pumps>0 or power,"汲水站现在有 %d 人在岗。"%pumps if pumps else ("自动水泵已经接通。" if power else "泵房无人值班，自动水泵也没在运转。")]
		9:
			var shifts=roll_summary()
			return [shifts.day>=8 and shifts.night>=8,"扣除外出、休养和进修的人，白班有 %d 人，夜班有 %d 人。"%[shifts.day,shifts.night]]
		10:
			var spare=need_per_day("food")*2
			return [c.seed_food>0 or loads.food>=spare,"封存了 %d 份口粮，另有 %d 份可吃。全镇两天要 %d 份。"%[c.seed_food,loads.food,spare]]
		11:
			var rations=need_per_day("food")
			return [loads.food>=rations*3,"全镇每天吃 %d 份，三天要 %d 份。粮仓里能动用的有 %d 份。"%[rations,3*rations,loads.food]]
		12:return [c.trains>0,"这季北站还有 %d 趟专列没排任务。"%c.trains]
		13:return [loads.food>=2*need_per_day("food") and loads.water>=need_per_day("water"),"粮食 %d / %d 份，净水 %d / %d 桶。按两天的饭、一天的水核对。"%[loads.food,need_per_day("food")*2,loads.water,need_per_day("water")]]
		14:
			var teachers=roll_summary().hired
			return [teachers>0 and loads.food>=24,"科研站已聘 %d 人，库里有 %d 份口粮。开课要留 24 份。"%[teachers,loads.food]]
		15:return ["start" in c.skills or c.hand.size()==4,"四个岗位已有 %d 个能独立接班。"%c.hand.size()+("已经开课。" if "start" in c.skills else "还没有安排接班培训。")]
		16:return [beds>=s.population and working_kind("office")>0,"全镇 %d 人、%d 张床。联络处有 %d 人在岗。"%[s.population,beds,working_kind("office")]]
		17:
			var near=A.SURFACE.filter(func(k):return k in s.explored and k not in c.front)
			return [working_kind("office")>0 and near.size()>0,"联络处有 %d 人在岗。考察过、仍能来往的邻镇有 %d 座。"%[working_kind("office"),near.size()]]
		18:return [loads.timber>=16 and loads.iron>=4,"修缮要 16 捆木料、4 块废钢。库里有 %d 捆木料、%d 块废钢。"%[loads.timber,loads.iron]]
		19:return [instant_power>0,"当前能送 %d 路电，已接通 %d 路。"%[instant_power,running_power.size()]]
		20:
			var aboard=0
			for train in c.tickets+c.transit:
				if train.get("source","home")!="home":continue
				if train.ids.size() and not train.ids.any(func(pid):return s.time-c.people[pid].born>=18*525600):
					return [false,"有人还没等到同行的照护人。"]
				aboard+=train.ids.filter(func(pid):return s.time-c.people[pid].born<18*525600).size()
			return [aboard>0,"北站按同行组排座。"+("已领票或在途的 %d 个孩子都有人陪。"%aboard if aboard else "现在没有孩子候车或在途，拿不出车单作证。")]
	return [false,""]

func rounds_left()->int:
	if c.debate.get("season",-1)!=R.season(s.time).season:return ROUNDS
	return maxi(0,ROUNDS-c.debate.count)

func argument_rows(id:String,way:int)->Dictionary:
	if c.debate.get("season",-1)!=R.season(s.time).season:return {}
	return c.debate.motions.get(discussion_key(id,way),{})

func opinion(id:String,way:int,i:int)->int:
	var side=1 if way==1 or (way==0 and statute(id)==2) else -1
	var value=FloorBook.MOBILISATION[i][1] if id=="mobilise" else Debate.BASE[id][i]*side
	if i==7 and s.sick>2:value-=2
	if i==5 and c.trust>=60:value+=1
	if i==0 and warm_count<s.population:value-=2
	if doubtful(i):value-=1
	var rec=argument_rows(id,way).get(i,{})
	if not rec.is_empty():
		if rec.kind=="show":value+=3 if motion_proof(id,way,rec.get("topic",i))[0] else 0
		else:value=maxi(1,value)
	return value

func review_fee(id:String,way:int)->Dictionary:
	var fee={}
	for row in argument_rows(id,way).values():
		if row.kind!="grant":continue
		for k in row.fee:fee[k]=fee.get(k,0)+row.fee[k]
	return fee

# Estimate the amount left after the councillors' grants. Only the food
# shown in this quote may be set aside when the bill actually passes.
func bill_food(id:String,way:int,fee:Dictionary)->Dictionary:
	var left=s.store.food-fee.get("food",0)
	var amount=0
	var detail=""
	if id=="L03" and way>0:
		if c.seed_food:
			detail="已封存 %d 份口粮，这次不再领粮。"%c.seed_food
		elif left>=s.population*2:
			amount=s.population
			detail="封存 %d 份口粮，仓里还剩 %d 份可用。"%[amount,left-amount]
		else:
			detail="扣除拨款后不足 %d 份，这次不封粮。入冬时再清点。"%(s.population*2)
	elif id=="L04" and way==1:
		if left>=24:
			amount=24
			detail="本季发给学徒 24 份口粮，仓里还剩 %d 份。"%(left-amount)
		else:
			detail="扣除拨款后不够发 24 份，本季培训照原来的进度。"
	return {"amount":amount,"detail":detail}

func roll_call(id:String,way:int)->Dictionary:
	var yes=0
	var seats=[]
	var fee=review_fee(id,way)
	var unavailable=""
	if s.ended or c.shift>=D.END:unavailable="议会已经散会。表决结果可在「回顾」里查到。"
	elif not s.complete:unavailable="先安顿全镇居民，让机修厂交出第一箱零件。"
	elif id=="mobilise":
		unavailable=mobilisation_issue() if way==1 else "动员预算只有一个表决方案。"
		if not unavailable:unavailable=missing(motion_cost(id,fee))
	elif not id in D.LAWS or way<0 or way>2:unavailable="这份议案没有登记。"
	elif statute(id)==way:unavailable="已经按这一条执行。"
	elif c.vote==R.season(s.time).season:unavailable="本季已经开过一次会，下季可以再提案。"
	elif D.LAW_YEAR[int(id.right(2))-1]>R.season(s.time).year:unavailable="第 %d 年起受理这一卷。"%D.LAW_YEAR[int(id.right(2))-1]
	else:unavailable=missing(fee)
	if id in D.LAWS or id=="mobilise":
		for i in 9:
			var value=opinion(id,way,i)
			if value>0:yes+=1
			seats.append([D.SEATS[i],D.SPEAKERS[i],value>0,value])
	return {"votes":yes,"rows":seats,"fee":fee,"food":bill_food(id,way,fee),"why":unavailable}

func talking_point(id:String,way:int,seat:int,kind:String)->Dictionary:
	var subject=issue_topic(id,seat)
	var proof=motion_proof(id,way,subject)
	var concern=FloorBook.TERMS[subject]
	var fund=FloorBook.AID[FloorBook.GRANT_BY_TOPIC[subject]]
	var cause=roll_call(id,way).why
	var prev=argument_rows(id,way)
	if not cause and seat in prev:cause="这位代表已经就此表过态了。"
	if not cause and opinion(id,way,seat)>0:cause="对方已经支持这项议案。"
	if not cause and not rounds_left():cause="这一季的发言时间用完了。"
	var data={"kind":kind,"topic":subject,"goal":concern[1],"label":"","detail":"","fee":{},"reply":"","why":cause}
	match kind:
		"show":
			data.label="出示记录"
			data.detail=proof[1]
			if not data.why and not proof[0]:data.why="还没做到「"+concern[1]+"」。"
			if not data.why and opinion(id,way,seat)<=-3:data.why="这位代表已不肯只看账本。请考虑拨款或限期承诺。"
			data.reply=concern[2]
		"promise":
			data.label="限期兑现"
			data.detail=("预算" if id=="mobilise" else "法案")+"通过 14 天后复核。"+concern[1]+"。失约后，这位代表会连续两季质疑你的新提案。"
			if not data.why and subject==20:data.why="要先核对实际乘车名单，不能拿口头保证代替。"
			if not data.why and unresolved(seat):data.why="先兑现上次的承诺。"
			if not data.why and doubtful(seat):data.why="上次的承诺没兑现，对方暂时不接受口头保证。"
			if not data.why and ceili((s.time-R.OPEN)/720.)+28>=D.END:data.why="春末结算前来不及履约。"
			data.reply="好。把这句话写进会议记录。两周以后，我亲自来查。"
		"grant":
			data.fee=fund[0]
			data.label="写入拨款"
			data.detail=fund[1]+"。通过后拨出 "+R.bill(data.fee)+"。"
			var fee=review_fee(id,way)
			for k in data.fee:fee[k]=fee.get(k,0)+data.fee[k]
			if not data.why:data.why=missing(motion_cost(id,fee))
			data.reply=fund[2]
		_:data.why="请先选择要回应的意见。"
	return data

func address_seat(id:String,way:int,seat:int,kind:String)->String:
	if (not id in D.LAWS and id!="mobilise") or way not in [0,1,2] or seat<0 or seat>=9:return "请先选择代表和议案。"
	var offer=talking_point(id,way,seat,kind)
	if offer.why:return offer.why
	var season=R.season(s.time).season
	if c.debate.get("season",-1)!=season:c.debate={"season":season,"count":0,"motions":{}}
	var topic=discussion_key(id,way)
	if topic not in c.debate.motions:c.debate.motions[topic]={}
	c.debate.motions[topic][seat]=offer
	c.debate.count+=1
	stamp("address",id,{"seat":seat,"way":way,"kind":kind,"statement":offer.detail})
	return ""

func ratify_terms(id:String,way:int,label:String)->String:
	var extras=[]
	var rows=argument_rows(id,way)
	for i in rows:
		var rep=D.SPEAKERS[i]
		if rows[i].kind=="promise":
			var due=ceili((s.time-R.OPEN)/720.)+28
			var subject=rows[i].get("topic",i)
			var goal=rows[i].get("goal",FloorBook.TERMS[subject][1])
			c.pledges.append({"seat":i,"topic":subject,"due":due,"law":label,"goal":goal,"result":"pending"})
			extras.append(rep+"将在 "+R.year_short(R.OPEN+due*720)+" 复核。"+goal+"。")
		elif rows[i].kind=="grant":
			pay(rows[i].fee,"议会拨款 · "+D.SEATS[i])
			extras.append(rep+"提出的拨款已通过，领走 "+R.bill(rows[i].fee)+"。")
	return "".join(extras)

func review_pledges():
	for loan in c.pledges:
		if loan.result!="pending" or c.shift<loan.due:continue
		var proof=check_seat(topic_for_record(loan))
		loan.result="kept" if proof[0] else "missed"
		loan.evidence=proof[1]
		var outcome="如约办到了" if proof[0] else "没能如约办到"
		if not proof[0]:c.flags["doubt_"+str(loan.seat)]=R.season(s.time).season+2
		var note="讨论「"+loan.law+"」时答应过，要"+loan.goal+"。"+proof[1]
		note+=("代表在议事簿上签了字。" if proof[0] else "往后两季，光靠口头保证说服不了这位代表。")
		entry_note(D.SPEAKERS[loan.seat]+"复核承诺，"+outcome,note,"station","meeting")
		if proof[0]:changes.append(["news",D.SPEAKERS[loan.seat]+"核过账，承诺已经兑现。"+proof[1],"station",true])
		else:changes.append(["alarm","pledge",D.SPEAKERS[loan.seat]+"复核未通过。"+note])
