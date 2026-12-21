extends "res://camp/institute.gd"
## Shortages are computed against a city's physical limits. A document,
## an available room and a passenger who has actually arrived are distinct.
func headroom(key:String,offer:=-1,built:=-1)->Dictionary:
	var town=c.towns[key]
	var info=H.LIMITS[key]
	var new_build=town.expanded if built<0 else built>0
	var agree=town.volunteer if offer<0 else offer>0
	var cap=[info[1],info[2],int(info[3]/5),info[4],info[5]]
	var axis={"seventh":2,"boreal":3,"basalt":1,"delta":4}[key]
	if new_build:cap[axis]+=90 if key=="seventh" else 152
	elif agree:cap[axis]+=24 if key=="seventh" else 32
	var total=town.total+town.sheltered
	var free=int(cap.min())-total
	return {"capacity":cap,"total":total,"extra":maxi(0,free),"gap":maxi(0,-free),"water":cap[2]*5,
		"granted":town.approval,"reserved":town.claim,"use":town.sheltered,"axis":axis,"note":info[5]}

func local_responsibility()->int:
	return c.people.size()-c.dead-c.people.filter(func(p):return p.status=="season_end").size()

func responsibility()->int:
	var n=local_responsibility()
	for k in A.POST:
		var t=c.towns[k]
		if t.rule or t.arrived>=0:n+=t.base+t.get("guest_count",0)
	return n

func state_seats()->int:
	var n=0
	for id in A.CITIES:
		if id in c.signed:n+=c.towns[id].approval
	return n

func partners()->Array:
	var ids=[]
	for key in A.SURFACE:
		var record=c.towns[key]
		if not record.rule and record.agreement and record.trust>=60 and not key in c.front:ids.append(key)
	return ids

func waiting_space()->int:
	return ceili(responsibility()*.2)

# The order of entries resolves equal fractional remainders. Apply hard
# minimums first only when a proportional split cannot honour a mandate.
static func apportion(seats:int,weights:Dictionary,bounds:Dictionary={},minimum:Dictionary={})->Dictionary:
	var places={}
	var pending=[]
	var free=maxi(0,seats)
	for k in weights:
		var lower=clampi(minimum.get(k,0),0,mini(free,bounds.get(k,free)))
		places[k]=lower
		free-=lower
		if lower<bounds.get(k,seats) and weights[k]>0:pending.append(k)
	while free>0 and not pending.is_empty():
		var total=0
		for k in pending:total+=weights[k]
		if not total:break
		var share=free
		var order=[]
		for i in pending.size():
			var k=pending[i]
			var product=share*int(weights[k])
			var credit=mini(int(product/total),bounds.get(k,seats)-places[k])
			places[k]+=credit
			free-=credit
			if places[k]<bounds.get(k,seats):order.append([product%total,i,k])
		order.sort_custom(func(a,b):return a[0]>b[0] if a[0]!=b[0] else a[1]<b[1])
		pending=[]
		for row in order:
			if not free:break
			places[row[2]]+=1
			free-=1
			if places[row[2]]<bounds.get(row[2],seats):pending.append(row[2])
	return places

func home_after_promises()->int:
	var residents=int(s.population)
	for pact in c.signed.values():
		residents-=pact.waiting.get("home",0)
	return residents

func departure_balance(additional:int)->String:
	var left=home_after_promises()-additional
	if left<12:return "按这份名单会剩 %d 人，至少要留 12 人值班。"%left
	return "所有已列名的乘客和这批人都走后，镇里还剩 %d 人。"%left if home_after_promises()<s.population else "这批人都走后，镇里还剩 %d 人。"%left

func pact_proposal(key:String,method:String)->Dictionary:
	var labels=partners()
	var offer=maxi(0,headroom(key).extra-c.towns[key].claim)
	var info={"pool":offer,"places":{"home":0},"total":0,"partners":labels,"minimum":0,"full":true,"local":0}
	var lower={}
	var weights={}
	var caps={}
	var available=maxi(0,home_after_promises()-12)
	for id in labels:
		lower[id]=H.GROUND[id][1]
		info.minimum+=lower[id]
		weights[id]=c.towns[id].total if method=="size" else maxi(1,c.towns[id].contribution)
		caps[id]=maxi(0,c.towns[id].total-12)
		for k in c.signed:caps[id]=maxi(0,caps[id]-c.signed[k].waiting.get(id,0))
	if labels.is_empty():return info
	var home=ceili(offer*.68)
	if method=="size":
		var together={"home":s.population}
		together.merge(weights)
		var proportional=apportion(offer,together)
		home=proportional.home
	elif method=="work":home=ceili(offer*.54)
	elif method=="first":home=offer
	if statute("L12")==2:home+=4
	if method!="first":home=mini(home,offer-info.minimum)
	home=clampi(home,0,mini(available,offer))
	var provisional=apportion(offer-home,weights,caps)
	if method!="first" and labels.any(func(k):return provisional[k]<lower[k]):
		provisional=apportion(offer-home,weights,caps,lower)
	info.local=home
	info.places.home=home
	info.total=home
	for id in labels:
		var qty=provisional[id] if method!="first" else 0
		if qty<lower[id]:info.full=false
		info.places[id]=qty
		info.total+=qty
	return info

func own_capacity(key:String)->int:
	var free=mini(24,headroom(key).extra-c.towns[key].claim)
	var eligible=home_after_promises()-12
	return maxi(0,mini(eligible,free))

func allocate_passage(id:String,distribution:Dictionary,policy:String):
	var d=c.towns[id]
	var pacts=c.signed.get(id,{"given":{},"pledged":{},"waiting":{},"signers":[],"active":false})
	for row in distribution:
		var q=distribution[row]
		pacts.pledged[row]=pacts.pledged.get(row,0)+q
		pacts.waiting[row]=q
		if not row in pacts.signers and row!="home":pacts.signers.append(row)
		d.approval+=q
		d.claim+=q
	pacts.policy=policy
	pacts.at=s.time
	pacts.active=false
	pacts.delay=""
	c.signed[id]=pacts
	c.objections=maxi(0,home_after_promises())
	c.flags.settled=c.objections==0
	c.flags.erase("last_housing")
	changes.append(["treaty",id])

func office_status()->String:
	var open=false
	var staffed=false
	for b in s.buildings.values():
		if b.kind!="office" or not b.enabled:continue
		open=true
		if arrived(b.id):return "有人值班"
		if people_for(b.id):staffed=true
	if staffed:return "正在交班"
	if open:return "无人值班"
	if count_kind("office"):return "已停工"
	if s.projects.values().any(func(p):return p.kind=="office"):return "在建"
	return "未建"

func office_issue()->String:
	match office_status():
		"有人值班":return ""
		"正在交班":return "联络处正在交班。开表等值班员到岗。"
		"无人值班":return "联络处缺人。为每班保留一人，等他到岗。"
		"已停工":return "联络处已停工。请先恢复值班。"
		"在建":return "联络处还没盖好。先让工人完成施工。"
	return "在「建设」的「地区工程」里建联络处。"

func foreign_order(action:String,id:String,kind:="",amount:=0)->Dictionary:
	var why=""
	var fee={}
	var car=0
	var title=""
	var notes=""
	var d=c.towns.get(id,{})
	if d.is_empty():return {"why":"此处由考察队自行联络。"}
	var city=id in A.CITIES
	var label=A.name_of(id)
	var supply=0
	match action:
		"assist":
			title="派车履约"
			if id in c.front:why="移动中的队伍还没有返回。"
			if c.board.any(func(x):return x.to==id and x.kind=="assist"):why="上趟货还没到。"
			if city:fee={"parts":6,"iron":22}
			else:
				var want=H.GROUND[id]
				fee[want[3]]=ceili(want[4]*(.75 if statute("L06")==1 else 1.))
			car=1
			notes="货到后，"+("地下声望提高 10 点。" if city else "当地信任提高 %d 点。"%(12 if statute("L06")==1 else 10))
			if statute("L08")==2 and (s.store.food-fee.get("food",0)<s.population*3 or s.store.water<s.population*6):why="本地储备法要求先留够三天饮水和口粮。"
		"authorize":
			title="邀请签署委托"
			if city:why="需由独立地表聚落委托。"
			elif d.agreement:why="已经取得委托。"
			elif d.trust<60:why="信任达到 60 才能委托，先给他们送一趟货。"
			if not city:notes="每轮签约至少留给"+label+" %d 个名额。"%H.GROUND[id][1]
		"audit":
			title="联席核账"
			fee={"food":88,"parts":2}
			notes="公开听证，确认收容上限和居民现在的用量。地下声望提高 5 点。"
			if not city or d.proof:why="原始记录已能核对。"
		"share":
			title="协商临时让渡"
			fee={"parts":7,"food":148}
			if not city:why="这里没有地下接待站。"
			elif not d.proof:why="先核对实际收容账。"
			elif d.volunteer or d.expanded:why="已经让渡，或已完成扩容。"
			elif c.trust<50 and not d.rule:why="地下声望还差 %d 点。"%(50-c.trust)
			elif d.rule and (not d.handover or d.unrest>2):why="先交接供给，修复当地设施，居民才愿意讨论配额。"
			elif city:notes="居民同意暂时少领一部分配额。能腾出 %d 席。扩建完恢复原额，已安置的人仍有住处。"%maxi(0,headroom(id,1,0).extra-headroom(id).extra)
		"expand":
			title="合建扩容工程"
			fee={"parts":21,"iron":72,"timber":36,"coal":92}
			car=1
			if not city or d.expanded or d.get("expand_at",0)>0:why="扩建已经安排。"
			elif not d.proof:why="先向当地索要账目。"
			elif c.trust<55 and not d.rule:why="还差 %d 点地下声望，先派车履约。"%(55-c.trust)
			elif not working_kind("mill"):why="机修厂正在交班，等人到岗就能签字。" if s.buildings.values().any(func(b):return b.kind=="mill" and b.enabled and people_for(b.id)>0) else "机修厂缺人。为每班保留一人，再等他到岗。"
			if city:
				var before=headroom(id)
				var after=headroom(id,0,1)
				var net=maxi(0,after.extra-before.extra)
				notes="工期 28 天。"+("原住户恢复配额后，" if d.volunteer else "按原配额，")
				notes+="比现在多容纳 %d 人。扣掉已入住和已预留的床位，还能新签 %d 席。"%[net,maxi(0,after.extra-after.reserved)]
				if d.volunteer:notes+="让出的名额已经算在里面。"
		"sign":
			title="签署安置协议"
			fee={"food":126,"parts":8}
			if not city:why="需要地下城的签字。"
			elif d.rule:why="这里由你直接管辖，不能取得独立协议。"
			elif c.trust<60:why="地下声望至少 60，先履约。"
			elif partners().size()<2:why="先取得两座独立地表聚落的委托。"
			else:
				var prop=pact_proposal(id,kind)
				notes="回风镇 %d 席，盟镇共 %d 席。"%[prop.local,prop.total-prop.local]+departure_balance(prop.local)+"收到回执才算落户。"
				if not d.proof:why="先核对接待站记录。"
				elif d.claim>0:why="先完成上一次名单的移交。"
				elif not prop.full:why="盟镇不同意这个数，要留足保底份额。"
				elif prop.local<=0:why="没有余量可以签给回风镇。先协商让渡或合建扩容。"
				elif seal():why="春天开山后再谈。"
		"register":
			title="登记一批迁入居民"
			fee={"food":76,"parts":4}
			if not city or not d.rule or not d.handover:why="在接管并完成交接的地下城办理。"
			elif d.claim>0:why="还有人在等回执。先办完原来承诺的名单。"
			elif d.unrest>2 or d.scarcity:why="先修复公共设施，补足当地供给。"
			elif own_capacity(id)<1:why="没有可用的空位。先与居民商量让渡，或扩建。"
			elif seal():why="山口已经封闭。"
			else:notes="公所核准 %d 人迁入。"%own_capacity(id)+departure_balance(own_capacity(id))+"车辆由北站安排。这批名额只计入本地安置。"
		"depart":
			title="按名单发车"
			if id in c.signed:
				var trip=waiting_plan(c.signed[id])
				notes="还要送 %d 人，至少 %d 趟。各地分开发车，每列最多 %d 人。"%[trip.waiting,trip.trips,c.train_seats]
				if trip.waiting==0:why="乘客都已上车，正在等回执。"
			if not id in c.signed or d.claim<=0:why="还没有待出发的签约名单。"
			elif d.rule and not d.handover:why="先在管辖页交接公共供给。"
			elif c.signed[id].active:why="已经排入时刻表。"
			elif not c.trains:why="本季没有空闲列车。"
			elif s.population<=12 and c.signed[id].waiting.get("home",0)>0:why="需要给镇里留下值班人员。"
			elif seal():why="等春天开山。"
		"stop":
			title="暂停发车"
			if not id in c.signed or not c.signed[id].active:why="当前没有发车安排。"
			notes="只暂停此后发车，已上车的人继续走完这趟路。"
		"transfer":
			title="送去应急口粮"
			supply=mini(maxi(1,amount),d.total*3)
			fee={"food":supply}
			car=1
			notes="送 %d 份口粮给当地，按到站时间入账。"%supply
		_:why="没有这样的联络安排。"
	if s.ended or c.shift>=D.END:why="交班已经结束，可以查阅各地来信和落户回执。"
	elif not has_room():why="先让机修厂交货。"
	elif not id in s.explored:why="先派考察队前往"+label+"。"
	elif id in c.front:why="两地往来暂时中断。"
	elif not c.closed and action in ["share","expand","authorize","sign","depart","register"]:why="现在只受理普通车票。集中安置尚未开放。"
	elif d.rule and action in ["assist","authorize","sign"]:why="这里已经由回风镇管辖。"
	elif not working_kind("office") and action not in ["assist","stop","transfer"] and not why:why=office_issue()
	elif car and seal():why="封山期间无法跨山发车。"
	elif c.trains<car:why="本季没有空闲车次，下一季再来。"
	elif not why:why=missing(fee)
	return {"why":why,"fee":fee,"cars":car,"label":title,"body":notes,"supply":supply,"on_board":action=="depart"}

func foreign(action:String,id:String,kind:="",amount:=0)->String:
	var plan=foreign_order(action,id,kind,amount)
	if plan.why:return plan.why
	pay(plan.fee,A.name_of(id)+" · "+plan.label)
	c.trains-=plan.cars
	var d=c.towns[id]
	stamp(action,id,{"policy":kind,"bill":plan.fee})
	match action:
		"assist","transfer":
			var t=ceili(leg_time(id,false)/720.)
			c.board.append({"to":id,"due":c.shift+maxi(1,t),"kind":action,"goods":plan.fee,"depart":c.shift})
		"authorize":
			d.agreement=true
			c.mandates[id]=H.GROUND[id][1]
		"audit":d.proof=true;c.trust=mini(100,c.trust+5)
		"share":d.volunteer=true;d.had_reduction=true;changes.append(["grant",id])
		"expand":d.expand_at=c.shift+56
		"sign":
			var quoted=pact_proposal(id,kind)
			allocate_passage(id,quoted.places,kind)
		"register":allocate_passage(id,{"home":own_capacity(id)},"local")
		"depart":c.signed[id].active=true;c.signed[id].next=c.shift+1
		"stop":c.signed[id].active=false
	entry_note(A.name_of(id)+" · "+plan.label,plan.body,id,"under" if id in A.CITIES else "meeting")
	return ""

func can_accompany(pid:int)->bool:
	return s.time-c.people[pid].born>=18*525600

# Children arriving from the valley and children born after the last train
# may have no adult in their original intake group. Pair those groups with
# an adult household for the journey, without changing family records.
func travel_groups()->Array:
	var families={}
	for row in c.people:
		if row.where!="town":continue
		if row.family not in families:families[row.family]=[]
		families[row.family].append(row.id)
	var households=[]
	var waiting=[]
	for group in families.values():
		if group.any(can_accompany):households.append(group)
		else:waiting.append(group)
	for children in waiting:
		var host=[]
		for group in households:
			if group.size()+children.size()>mini(6,c.train_seats):continue
			if host.is_empty() or group.size()<host.size():host=group
			if host.size()==1:break
		if not host.is_empty():host.append_array(children)
	return households

func choose_travellers(n:int,all_family:=false)->Array:
	var limit=mini(n,maxi(0,s.population-12))
	if limit<=0:return []
	var together=all_family or statute("L10")==1
	var by_shift=not together and statute("L10")==2
	var free={}
	for pid in uncommitted(c.flags.get("seasonal",[]),by_shift):
		if pid not in c.flags.get("heirs",[]):free[pid]=true
	var blocks=travel_groups()
	var ranking={}
	for block in blocks:
		var first=block.front()
		var rate=posmod(137*c.people[first].family+c.seed,997)
		if by_shift:
			rate=1000000
			for pid in block:
				var row=c.people[pid]
				if pid in free and row.worker and can_accompany(pid):
					rate=mini(rate,(10000 if row.day else 0)+pid)
		ranking[first]=rate
	blocks.sort_custom(func(a,b):return ranking[a.front()]<ranking[b.front()] if ranking[a.front()]!=ranking[b.front()] else a.front()<b.front())
	# Find the fullest safe manifest first. For equal seat counts prefer
	# fewer separations. A partial group must have adults on both sides.
	var manifests={0:[]}
	var splits={0:0}
	for block in blocks:
		var choices=[]
		if block.size()<=limit and block.all(func(k):return k in free):choices.append(block)
		if not together and block.size()>1:
			var adults=block.filter(func(k):return can_accompany(k))
			var able=adults.filter(func(k):return k in free)
			if adults.size()>1 and not able.is_empty():
				if by_shift:
					able.sort_custom(func(a,b):
						var x=int(c.people[a].worker)*2+int(not c.people[a].day)
						var y=int(c.people[b].worker)*2+int(not c.people[b].day)
						return x>y if x!=y else a<b)
				if adults.size()==able.size():able.pop_back()
				var children=block.filter(func(k):return k in free and not can_accompany(k))
				var part=[able.pop_front()]
				part.append_array(children)
				part.append_array(able)
				for length in range(1,mini(limit,part.size())+1):choices.append(part.slice(0,length))
		for used in range(limit-1,-1,-1):
			if used not in manifests:continue
			for bundle in choices:
				var total=used+bundle.size()
				if total>limit:continue
				var broken=splits[used]+int(bundle.size()<block.size())
				if total in splits and splits[total]<=broken:continue
				manifests[total]=manifests[used]+bundle
				splits[total]=broken
		if limit in splits and splits[limit]==0:break
	return manifests[manifests.keys().max()]

func passengers_text(ids:Array,departed_at:=-1)->String:
	var staff=0
	var night=0
	var children=0
	for pid in ids:
		var person=c.people[pid]
		if (s.time if departed_at<0 else departed_at)-person.born<18*525600:children+=1
		if person.worker:
			staff+=1
			if not person.day:night+=1
	var note=""
	if children:
		note="其中 %d 位未成年人有大人陪同。"%children if children<ids.size() else "车单上有 %d 名未成年人，没登记同行的大人。"%children
	if departed_at>=0:return note+("随车离岗的有白班 %d 人、夜班 %d 人。"%[staff-night,night] if staff else "这班车没有抽调工人。")
	return note+("白班需补 %d 人，夜班需补 %d 人。"%[staff-night,night] if staff else "不占用在岗人手。")

func waiting_plan(pact:Dictionary)->Dictionary:
	var from=[]
	var total=0
	var trips=0
	for sender in pact.signers+["home"]:
		var remaining=int(pact.waiting.get(sender,0))
		if remaining<=0:continue
		from.append("%s %d 人"%[A.name_of(sender),remaining])
		total+=remaining
		trips+=ceili(float(remaining)/c.train_seats)
	return {"towns":"、".join(from),"waiting":total,"trips":trips,"food":2*total,"water":4*total}

func departure_quote(id:String)->String:
	var pact=c.signed[id]
	var work=waiting_plan(pact)
	var remaining=pact.waiting.get("home",0)
	var remote=work.waiting-remaining
	var report=work.towns+"。"+("各地分开发车，" if remote and remaining else "")
	report+="至少要 %d 趟车，本季还可用 %d 趟。"%[work.trips,c.trains]
	if c.trains<work.trips:report+="本季跑不完，下季接着走。"
	report+="\n每次出发才领路粮和水。共需 %d 份口粮、%d 桶净水。"%[work.food,work.water]
	if remaining:
		var ids=choose_travellers(mini(c.train_seats,remaining))
		report+="\n"
		if ids.is_empty():report+="回风暂时凑不出能同行的家庭。列车会等他们交班。"
		else:report+="按现有班表，回风首班预计 %d 人。"%ids.size()+passengers_text(ids)
	if remote and remaining:report+="\n先送受托聚落，再接回风居民。"
	elif remaining:report+="\n乘客都从回风北站上车。"
	else:report+="\n这次没有回风镇的乘客。"
	if remaining:report+="每户一起走。" if statute("L10")==1 else "尽量让家人同车。"
	return report+"每班以发车时的名单为准。"

func early_passengers(seats:int,whole:bool)->Array:
	if whole or statute("L10")==1:return choose_travellers(seats,true)
	# A child can travel with a carer. Never send a group of children alone.
	var available=uncommitted(c.flags.get("seasonal",[]),statute("L10")==2)
	var reserved=c.flags.get("heirs",[])
	var limit=mini(seats,maxi(0,s.population-12))
	var selected=[]
	var families={}
	for row in c.people:
		if row.where!="town":continue
		if row.family not in families:families[row.family]=[]
		families[row.family].append(row.id)
	for pid in available:
		if selected.size()>=limit:break
		if pid in reserved or not c.people[pid].worker or not can_accompany(pid):continue
		var household=families[c.people[pid].family]
		var dependents=household.filter(func(k):return not can_accompany(k) and k not in selected)
		var room=limit-selected.size()-1
		var carers=household.filter(func(k):return can_accompany(k) and k!=pid and k not in selected)
		if carers.is_empty() and (dependents.size()>room or not dependents.all(func(k):return k in available and k not in reserved)):continue
		selected.append(pid)
		for child in dependents:
			if selected.size()>=limit:break
			if child in available and child not in reserved:selected.append(child)
	return selected

func early_manifest(group:Array)->String:
	if group.is_empty():return "本镇没人能赶上这班车。"
	var work=group.filter(func(pid):return c.people[pid].worker).size()
	var separated=0
	var families=[]
	for pid in group:
		var household=c.people[pid].family
		if household in families:continue
		families.append(household)
		if c.people.any(func(p):return p.where=="town" and p.family==household and p.id not in group):separated+=1
	var jobs="要替 %d 人接班。"%work if work else "不影响排班。"
	return "%d 人上车，"%group.size()+jobs+("%d 户暂时分开。"%separated if separated else "家人能一起走。")

func station_offer():
	if c.closed or not s.complete:return
	var round_index=[374,933,1530,2003].find(c.shift)
	if round_index<0:return
	var number=2 if c.shift in [374,2003] else 3
	var town=["south","grey","white","north"][round_index]
	var neighbour=A.name_of(town)
	var letter=[
		["十六号城的两张车票","老钟进门时没摘帽子。“镇长，十六号城刚回了电，肯接两个人。我跟那头核过三遍，连楼号都有了。打入秋起，就有人天天来问。咱们先叫谁收拾行李？”"],
		["留给下一班车的铺位","邮车捎来一张折过的时刻表。老钟把铅笔圈的那行指给你看。“十六号城腾出了三个铺位。这回有个当妈的来问，要是票不够一家人坐，能不能晚一趟再走？”"],
		["柜台前的行李","“十六号城又给了三个位置。”站务员说。候车室里摆着几只褪色的提包。有人把手放在提梁上，等了半天，又缩回了袖子里。"],
		["电报末尾的一行小字","老钟把刚译好的电报念了两遍。“十六号城还有两个位置。这回下面多了一行，到了还得重新核准。镇长，我没敢跟站台上的人打包票。”"]
	][round_index]
	c.flags.invited=number
	c.flags.invitation_at=c.shift
	c.flags.next_neighbour=town
	var rows=[]
	for option in [0,1,2]:
		if option==1:
			var other=choice_note("让给"+neighbour,{},{},"%d 人从当地出发。落户后，北站会收到回执。"%number)
			other.payment="保留本镇车次"
			if town in c.front or c.towns[town].total<number+8:
				other.label="退回这批车票"
				other.reason=neighbour+"这次无法接应。"
				c.flags.next_neighbour=""
			rows.append(other)
			continue
		var group=early_passengers(number,option==2)
		var row=choice_note("整户一起走" if option==2 else "按名单推荐",{},{},early_manifest(group))
		row.payment="占用 1 趟专列"
		if not c.trains:row.blocked="本季已没有空车。"
		elif group.is_empty():row.blocked="余票不够全家一起走。" if option==2 else "暂时无人能离开岗位。"
		rows.append(row)
	write_decision("offer:"+str(c.shift),letter[0],letter[1],
		"报名的乘客先交班，下个班次发车。一天后等落户回执，遇上停收先去接待站。","tickets",rows,"回风北站    /    地下城来电")

func invitation(option:int):
	var n=c.flags.get("invited",0)
	c.flags.invited=0
	if c.closed:return
	if option==1:
		var town=c.flags.get("next_neighbour","")
		if town=="":
			entry_note("退回车票","列车长收回了这批票。回风镇的专列留在站上。","station","tickets")
			return
		c.tickets.append({"to":"early","source":town,"ids":[],"date":c.shift+1,"number":n})
		entry_note("车票转给了"+A.name_of(town),"对方已接到通知，会在下一班交接时送 %d 人去十六号城。"%n,"station","tickets")
		return
	var whole=option==2 or statute("L10")==1
	var list=early_passengers(n,whole)
	if not c.trains or list.is_empty():return
	c.trains-=1
	c.tickets.append({"to":"early","source":"home","ids":list,"whole":whole,"date":c.shift+1,"number":list.size()})
	for w in s.workers:
		if w.pid in list:w.ticket=true
	assign_needed=true
	roster()
	entry_note("名字写上了车票","北站为 %d 人留了座位。车开以后，空出来的岗位由留下的人补上。"%list.size(),"station","railfolk")

func depart_passengers(target:String,source:String,ids:Array,count:int,journey:int):
	if count<=0:return
	if source=="home":transfer(ids,"rail","aboard")
	else:c.towns[source].total-=count
	c.next+=1
	c.transit.append({"no":c.next,"civic":target in c.signed and c.signed[target].policy=="local","ids":ids,"target":target,"source":source,"number":count,"left":c.shift,"due":c.shift+journey})
	var label="十六号城" if target=="early" else A.name_of(target)
	var shared=target=="early" and source!="home"
	var detail=passengers_text(ids) if source=="home" else ""
	if target!="early":detail+="北站拨出 %d 份口粮、%d 桶净水。"%[2*count,4*count]
	entry_note("第 %d 号车单发车"%c.next,"%s的 %d 位乘客动身去%s。"%[A.name_of(source),count,label]+detail,"station","departure")
	if not shared:changes.append(["train",target,count])

func await_clearance(ride:Dictionary):
	if ride.source=="home":
		c.stranded.append(ride)
	else:
		c.flags.regional_return={"due":c.shift+6,"town":ride.source,"number":ride.number}
		entry_note("退回的车票","从%s上车的 %d 人被留在接待站。原站已安排三天后接他们回去。"%[A.name_of(ride.source),ride.number],"station","tickets",false)

func process_receipts():
	var trip=c.flags.get("regional_return",{})
	if not trip.is_empty() and c.shift>=trip.due:
		c.towns[trip.town].total+=trip.number
		entry_note("接待站的转车单",A.name_of(trip.town)+"已经接回了这 %d 名乘客。"%trip.number,"station","railfolk")
		c.flags.erase("regional_return")
	for i in range(c.transit.size()-1,-1,-1):
		var ride=c.transit[i]
		if ride.due>c.shift:continue
		if ride.target=="early" and c.shift>=D.CEASE:
			await_clearance(ride)
			c.transit.remove_at(i)
			continue
		if ride.target in c.front or seal():continue
		var name="十六号城"
		if ride.target=="early":
			if ride.source=="home":c.early+=ride.number
			else:c.flags.early_shared=c.flags.get("early_shared",0)+ride.number
		else:
			var d=c.towns[ride.target]
			if headroom(ride.target).extra<ride.number:continue
			d.sheltered+=ride.number
			d.claim-=ride.number
			if ride.source=="home":
				c.moved+=ride.number
				if ride.get("civic",false):d.by_office=d.get("by_office",0)+ride.number
			else:d.guest_count=d.get("guest_count",0)+ride.number
			var signed=c.signed[ride.target]
			signed.given[ride.source]=signed.given.get(ride.source,0)+ride.number
			name=A.name_of(ride.target)
			if not d.claim:signed.active=false
		for pid in ride.ids:
			var person=c.people[pid]
			person.where=ride.target
			person.status="settled"
			person.last=s.time
		c.transit.remove_at(i)
		c.departed.append([s.time,ride.no,ride.target,ride.source,ride.ids,ride.number,ride.left,ride.get("civic",false)])
		entry_note("收到落户回执","%s已接收来自%s的 %d 人。第 %d 号车单已经盖章。"%[name,A.name_of(ride.source),ride.number,ride.no],"station","tickets")
		if ride.target=="early" and ride.source=="home" and not c.flags.get("postcard",false):
			c.flags.postcard=true
			write_wire("card","暖气从地板底下过","“钟叔，火车一停，先有人把我们棉鞋收走了，说在屋里穿不住。今天我试了一下，真的，光脚也行。”","十六号城收到了第一批 %d 人的登记材料。北站已收到正式回执。他们的住处从今天起有了着落。"%ride.number,"home",["把信放在候车室"],"从十六号城寄回的信")
		elif ride.target!="early" and not d_claim(ride.target):
			headline(name+"的本批名额全部落户。去看留下的人能不能住暖。","station",true)

func d_claim(id:String)->int:
	return c.towns[id].claim if id in c.towns else 0

func timetable():
	if seal():return
	for j in range(c.tickets.size()-1,-1,-1):
		var list=c.tickets[j]
		if list.date>c.shift:continue
		c.tickets.remove_at(j)
		for w in s.workers:
			if w.pid in list.ids:w.erase("ticket")
		assign_needed=true
		if c.closed:continue
		var source=list.get("source","home")
		if source!="home":
			if source in c.front or c.towns[source].total<list.number+8:
				entry_note("列车没能发车",A.name_of(source)+"交回了这趟的车票，没有乘客离开。","station","tickets")
			else:depart_passengers("early",source,[],list.number,2)
			continue
		var free=uncommitted(c.flags.get("seasonal",[]))
		var ids=list.ids
		if not ids.all(func(pid):return pid in free and pid not in c.flags.get("heirs",[])):
			# Leave the entire original booking intact or return it. Silently
			# offering a different person someone's place breaks the promise.
			c.trains+=1
			entry_note("北站退回车票","有人没能按时交班。这一批人约好了一起走，原来那趟专列已空出来。","station","tickets")
			continue
		depart_passengers("early","home",ids,ids.size(),2)
	if not c.trains:return
	for key in c.signed:
		var pact=c.signed[key]
		if not pact.active or pact.get("next",0)>c.shift or key in c.front or c.towns[key].rule and not c.towns[key].handover:continue
		if not working_kind("station") or not c.trains:break
		for sender in pact.signers+["home"]:
			var limit=mini(c.train_seats,pact.waiting.get(sender,0))
			if limit<=0:continue
			if sender!="home" and (sender in c.front or c.towns[sender].rule and not c.towns[sender].handover):
				pact.delay=A.name_of(sender)+"尚未恢复客运。"
				continue
			var ids=[]
			if sender=="home":
				ids=choose_travellers(limit)
				limit=ids.size()
				if limit==0:
					pact.delay="余票不够整户同行。等家人回来，或去议会复议迁居法。" if statute("L10")==1 else "还缺能同行的大人。等交班或接回外派人员。"
			else:limit=mini(limit,c.towns[sender].total-8)
			if limit<=0:continue
			var cargo={"food":2*limit,"water":4*limit}
			if missing(cargo)!="":pact.delay="仓里缺这批人的水或口粮。";break
			pay(cargo,"安置列车的补给")
			pact.delay=""
			c.trains-=1
			pact.next=c.shift+4
			pact.waiting[sender]-=limit
			depart_passengers(key,sender,ids,limit,3)
			break

func end_admissions():
	if c.closed:return
	c.closed=true
	var waiting=0
	for x in c.tickets:
		if x.get("source","home")=="home":waiting+=x.number
	c.tickets.clear()
	for w in s.workers:w.erase("ticket")
	assign_needed=true
	for i in range(c.transit.size()-1,-1,-1):
		if c.transit[i].target!="early":continue
		await_clearance(c.transit[i])
		c.transit.remove_at(i)
	var many=stranded_count()
	c.waiting=waiting+many
	var news="各地壳能源庇护所按现行生活保障标准核定的常住人口已达上限。即日起停止接收新的地表居民，尚未办结的迁入申请一律冻结。已安置居民的居住资格继续有效。"
	var aftermath="各地表行政机构请自行安排长期供给和安置。"
	if c.early>0:aftermath+="回风镇已有 %d 人落户，资格保留。"%c.early
	if waiting:aftermath+="北站冻结了 %d 人的申请。"%waiting
	if many:aftermath+="本镇 %d 人还在接待站等消息。"%many
	if not waiting and not many:aftermath+="北站核过车单，回风镇没有乘客滞留。"
	if c.flags.get("early_shared",0):aftermath+="邻镇有 %d 人凭转让的车票落户。"%c.flags.early_shared
	if "regional_return" in c.flags:aftermath+=A.name_of(c.flags.regional_return.town)+"有 %d 人暂住接待站。"%c.flags.regional_return.number
	write_decision("closed","停收公告",news,aftermath,"under",[
		choice_note("马上在站前张贴",{},{},"南坡和灰岭能及时通知乘客，对回风镇的信任各提高 5 点。"),
		choice_note("先通知各工班",{},{},"下个班次交接时再张贴。地下声望提高 5 点。")],"庇护所联合政府    /    全境广播")
	entry_note("北站不再受理普通申请",aftermath,"station","tickets")
	changes.append(["save","bulletin"])

func stranded_count()->int:
	var total=0
	for x in c.stranded:total+=x.number
	return total

func deliver_story_car(order:Dictionary)->bool:
	var dest=order.to
	var town=c.towns.get(dest,{})
	match order.kind:
		"teachers":
			population_change(4,2,"campus")
			entry_note("旧校区的师生到了","四人下了车。两个学生把仪器抱在怀里，等站务员给他们指认宿舍。新增两人可参加轮班。","station","archive")
		"lesson":
			var field=order.get("study","")
			var outcome="实验记录送到了科研站，可以抵去约 59 天的单站研究。"
			if field and not field in c.teachers:
				c.teachers[field]="借调"
				outcome=H.STUDY[field]+"的老师已经打开电台，可以安排带教。"
			else:c.flags.credit=c.flags.get("credit",0)+int(TICK*.65)
			entry_note("最后一堂实验课","器材如数送达。"+outcome,"campus","archive")
		"split_steel","repay_steel":
			var first=order.kind=="split_steel"
			town.bolts+=int(order.goods.iron/3)
			town.deliveries+=1
			town.trust=mini(100,town.trust+(10 if first else 6))
			if first:c.towns.south.trust=mini(100,c.towns.south.trust+10)
			entry_note("灰岭签回了运单","四十五块废钢已经卸在绞车房门口。"+("南坡也确认了收货。" if first else "延期的那一笔已经还清。"),dest,"works")
		"filters":
			town.bolts+=order.goods.parts
			town.deliveries+=1
			c.trust=mini(100,c.trust+10)
			entry_note("水厂来电","“十六箱备件都到了。二号泵可以停下来检修了。” 地下声望现在是 %d。"%c.trust,dest,"under")
		"school_coal":
			town.trust=mini(100,town.trust+12)
			town.deliveries+=1
			entry_note("白河寄来第二张作业纸","一百六十四筐煤已经送到。校长在纸上写道，“今天能摘手套了。”底下是孩子们自己写的名字。",dest,"vigil")
		"last_crew":
			population_change(2,2,"last_train",2)
			entry_note("末班车进站","两位工程师拿着行李下了车，先问炉房往哪儿走。记得给他们留两张床。","station","departure")
		"parts_car":
			entry_note("末班车进站","两位师傅把工具箱递上了车。"+receive(order.goods,"末班车的备件"),"station","departure")
		_:return false
	return true

func exchange_tick():
	for i in range(c.board.size()-1,-1,-1):
		var order=c.board[i]
		if order.due>c.shift or seal():continue
		# The final wagon is already on our side of the reception platform.
		if order.to in c.front and order.kind not in ["last_crew","parts_car"]:continue
		if deliver_story_car(order):
			c.board.remove_at(i)
			changes.append(["freight",order.to,i])
			continue
		var t=c.towns[order.to]
		if order.kind=="spares":
			var landed=receive(order.goods,"北站泵房的零件")
			entry_note("泵房来卸货了","检修班在站台点过数，十箱零件一箱不少。"+landed,"station","works")
		elif order.kind=="relief":
			for good in order.goods:add(good,order.goods[good],"山谷互助")
		else:
			if order.kind=="flour":
				var before=t.trust
				t.trust=mini(100,t.trust+10)
				entry_note("北山来电","“面粉收到了，食堂在揉面。等第一锅馒头出笼，让司机捎几个回去。”北山签收了 96 份口粮，信任从 %d 变为 %d。"%[before,t.trust],"north","harvest")
			elif order.kind=="assist":
				if order.to in A.CITIES:c.trust=mini(100,c.trust+10)
				else:t.trust=mini(100,t.trust+(12 if statute("L06")==1 else 10))
				t.contribution+=1
			t.food+=order.goods.get("food",0)
			t.bolts+=order.goods.get("parts",0)+int(order.goods.get("iron",0)/3)
			t.deliveries+=1
			t.unrest=maxi(0,t.unrest-1)
		c.board.remove_at(i)
		if order.kind not in ["flour","spares"]:entry_note(A.name_of(order.to)+"的送货单",R.bill(order.goods)+" 已签收。",order.to,"field")
		changes.append(["freight",order.to,i])
	for id in A.POST:
		var town=c.towns[id]
		if town.get("expand_at",0)>0 and town.expand_at<=c.shift:
			if not working_kind("mill") or id in c.front or seal():town.expand_at+=1;continue
			var restored=town.volunteer
			if restored:town.had_reduction=true
			var gained=headroom(id,0,1).extra-headroom(id).extra
			town.expanded=true
			town.volunteer=false
			town.expand_at=0
			var rooms=headroom(id)
			var report="原住户恢复了配额。" if restored else "原住户的配额不变。"
			report+="全城比动工前多容纳 %d 人。现住 %d 人，另有 %d 席已预留。剩下 %d 席要另签协议。"%[gained,rooms.total,rooms.reserved,maxi(0,rooms.extra-rooms.reserved)]
			if town.rule:report=report.replace("要另签协议","可在公所登记")
			entry_note(A.name_of(id)+"扩建完成",report,id,"works")
			headline(A.name_of(id)+"完工，可以重新核对空位。",id,true)
