extends "res://sim/core.gd"
## The registry has one immutable ID per person, including those who have left.
## Ages are relative to the same date in year one. A family, not a portrait, owns an address.

const SURNAMES="林宋齐白郝范徐陈葛田于曹赵钱孙李周吴郑王刘杨何朱秦尤许吕张孔阮蒋沈韩鲁罗常岳姜冉施邵梁冯林胡杜赵符郑洪任余彭魏邹孟江夏郭古冉杜莫方尹谭余黄程薛唐金戴楚钟徐石汪"
const GIVEN="岚清瑞云明昕晚兰鸿枝木雨新远青宁瑶福安森穗文林青白闻简南东晓成平阳元深晨子灯春海立西亭乐朗玉知光柳花风青衡生风河宁之青妍柏秋芳华义萍悦禾流琪友泓松苇秋"
const TASKS=["司炉工","机床工","护理员","电工","教师","泵工","检修员","给水员","列车员","农艺员","矿工","街道员"]
const ANCHOR={0:"林梅",1:"林岚",2:"葛进",3:"卢英",4:"葛小川",5:"葛山",6:"孟少琴",7:"费宁",8:"钟远航",9:"钟岑",10:"唐义",11:"唐萍",12:"郝青松",16:"王朗",20:"蒋立新",24:"黄兰",28:"胡安",32:"罗明青"}
const AGES={0:32,1:8,2:41,3:39,4:12,5:68,6:52,7:45,8:56,9:19,10:27,11:69,106:39}
const ROLE={0:"机修记录员",1:"小学生",2:"司炉工",3:"护士",4:"学生",5:"退休工人",6:"教师",7:"医生",8:"站务长",9:"列车员",10:"测绘员",11:"退休教师",12:"泵工",16:"泵工",20:"泵工",24:"学徒",28:"电工",32:"司机",106:"机修厂长"}

func registry() -> void:
	s["register"]=[]
	s["homes"]=[]
	s["resident_total"]=0
	s["wards"]=[0,0,0]
	s["births"]=0
	s["natural"]=0
	s["lost"]=0
	s["added"]=0
	s["conflict_lost"]=0
	s["shipments"]=[]
	s["at_school"]=[]
	s["left_ids"]=[]
	s["received_ids"]={}
	s["casebook"]={}
	s["in_transit"]=0
	s["outlying"]=0
	s["winterbad"]=[0,0,0]
	s["auditbad"]=[0,0,0]
	s["audit_break"]=false
	s["pump_workers"]=[12,16,20]
	s["apprentices"]=[]
	s["trained"]=0
	s["handover"]={"heat":false,"water":false,"food":false,"rail":false}
	s["selected_home"]=0
	s["roster_offset"]=0
	s["confirm_late"]=0
	for i in range(600):
		var area=0 if i<180 else (1 if i<420 else 2)
		var count=2 if i==0 else (6 if i==2 else 4)
		new_home(area,count,"local",0)
	s.homes[0].address="西口临时宿舍"
	s.homes[1].address="锅炉房值班室"
	for i in range(3,21):
		s.homes[i].address="泵站宿舍 %02d"%[i-2]
	s["peak"]=s.resident_total

func new_home(area:int,count:int,status:String,now:int) -> int:
	var index=s.homes.size()
	var family={"id":index,"members":[],"zone":area,"status":status,"address":D.DISTRICT_NAMES[area]+" %d 号"%[index+1],"cert":"","since":-1,"until":-1,"joined":now,"at":""}
	s.homes.append(family)
	for k in count:
		var id=s.register.size()
		var a=AGES.get(id,-1)
		if a<0:
			var x=posmod(hash([s.seed,id,7]),120)
			a=[27+x%27,24+x%29,5+x%19,54+x%26][k%4]
		var born_year=int(now/730)+1-a
		var job=ROLE.get(id,TASKS[posmod(hash([id,3]),TASKS.size())] if a>=18 and a<=62 else ("学生" if a<18 else "退休居民"))
		s.register.append([index,born_year,job,"",-1])
		family.members.append(id)
	if status=="local":
		s.resident_total+=count
		s.wards[area]+=count
	return index

func person_name(id:int) -> String:
	if s.has("signed_names") and s.signed_names.has(id):return s.signed_names[id]
	match id:
		168:return "蒋芷"
		748:return "楚新林"
		1808:return "马卫东"
		106:return "田端"
		12:return "郝青松"
	for mentor in s.mentors.values():
		if mentor.has("home") and s.homes[mentor.home].members[0]==id: return mentor.name
	if ANCHOR.has(id): return ANCHOR[id]
	if id<0 or id>=s.register.size(): return "未登记"
	var h=s.register[id][0]
	var first=SURNAMES[posmod(hash([s.seed,h,1]),SURNAMES.length())]
	var middle=GIVEN[posmod(hash([s.seed,h,2]),GIVEN.length())]
	return first+middle+GIVEN[posmod(hash([s.seed,id,3]),GIVEN.length())]

func age(id:int) -> int:
	return D.clock(s.turn).year-s.register[id][1]

func employed(id:int) -> bool:
	return id>=0 and id<s.register.size() and s.register[id][3]=="" and s.homes[s.register[id][0]].status=="local" and age(id)>=16 and age(id)<72

func family_count(index:int) -> int:
	var total=0
	for id in s.homes[index].members:
		if s.register[id][3]=="": total+=1
	return total

func household(index:int) -> String:
	return person_name(s.homes[index].members[0])+"一家"

func detail(index:int,event:String) -> void:
	var key=str(index)
	if not s.casebook.has(key): s.casebook[key]=[]
	s.casebook[key].append([s.turn,event])

func record_certificate(i:int,basis:String,period:int,address:String="老镇长旧屋") -> void:
	var item=s.homes[i]
	item.address=address
	item.cert=basis
	item.since=s.turn
	item.until=s.turn+period if period>0 else -1
	s.certificates.append([s.turn,i,basis,address,item.until])
	detail(i,"依据"+basis+"，迁入"+address)

func allocate_house(side:int) -> void:
	if s.homes[0].cert not in ["","临时暖房证","待复审"] or s.homes[1].cert=="岗位配房法": return
	if side==0 and s.homes[0].cert in ["待复审","临时暖房证"]:
		s.homes[0].address="西口临时宿舍"
		s.homes[0].cert=""
		detail(0,"临时证期满，按复审决定回到原住处。")
	var who=1 if side==0 else 0
	var rule=["岗位配房法","家庭居住权法","临时暖房证"][side]
	record_certificate(who,rule,182 if side==2 else 0)
	detail(1-who,"本轮留在"+s.homes[1-who].address)
	remember("老镇长的暖房",household(who)+"搬了进来。签发依据为"+rule+"。","home")
	pulse("law")

func annual_registry(y:int) -> void:
	if law("L05")==0 and s.added>0 and not flag("resident_team"):
		for hh in s.homes:
			if hh.joined>0 and hh.status=="local" and s.turn-hh.joined>=730:
				note("resident_team")
				boost("teams",1)
				detail(hh.id,"取得完整镇籍，参加本地工班。")
				news("新登记居民正式上岗，可用工班增加 1 组。","hall",true)
				break
	for i in [0,1]:
		var h=s.homes[i]
		if h.cert=="家庭居住权法" and s.turn-h.since>=2190:
			record_certificate(i,"长期居住证",0,h.address)
			news(household(i)+"住满三年，取得长期居住证","house")
	if s.resident_total<30: return
	# Cohort change is deterministic; accounting follows real member IDs.
	var nb=maxi(0,roundi(s.resident_total*(0.008 if s.trust>=38 else 0.004)))
	var died=0
	var wanted=roundi(s.resident_total*0.006)
	for j in range(s.homes.size()):
		var i=(s.seed+y*89+j*7)%s.homes.size()
		var h=s.homes[i]
		if h.status!="local": continue
		for id in h.members:
			var r=s.register[id]
			if r[3]!="": continue
			if age(id)>=81 and died<wanted:
				r[3]="自然离世"
				r[4]=s.turn
				s.natural+=1
				died+=1
				s.resident_total-=1
				s.wards[h.zone]-=1
				detail(i,person_name(id)+"自然离世")
			elif age(id)==18 and r[2] in ["学生","小学生","新生儿"]:
				r[2]="学徒" if not s.school_use else "待分配"
		if nb>0 and h.members.size()<=6 and family_count(i)>=2 and i>2:
			var id=s.register.size()
			s.register.append([i,y,"新生儿","",-1])
			h.members.append(id)
			s.wards[h.zone]+=1
			s.resident_total+=1
			s.births+=1
			nb-=1
			detail(i,person_name(id)+"出生")
	s.peak=maxi(s.peak,s.resident_total)
	if y>=7 and age(1)>=17 and employed(1) and not s.school_use:
		if s.register[1][2] in ["学生","学徒","小学生","待分配"] and (s.trained>0 or law("L04")>=0):
			s.register[1][2]="水泵学徒" if age(1)<19 else "泵站值班员"
			detail(0,"林岚进了泵站，开始独立值班。" if age(1)>=19 else "林岚开始跟班实习。")
		elif s.register[1][2]=="水泵学徒" and age(1)>=19:
			s.register[1][2]="泵站值班员"
			detail(0,"林岚通过试岗，能独立值班。")
	if y>=19 and employed(1) and s.handover.rail and s.register[1][2]=="泵站值班员":
		s.register[1][2]="北站调度员"
		detail(0,"林岚成为北站调度员。")

func losses(number:int,cause:String,area:=-1) -> int:
	if number<=0: return 0
	var cnt=0
	var size=s.register.size()
	var j=posmod(s.seed*79+s.turn*7+number*619,size)
	for offset in size:
		var id=(j+offset)%size
		var r=s.register[id]
		var home=s.homes[r[0]]
		if r[3]!="" or home.status!="local" or (area>=0 and home.zone!=area): continue
		r[3]=cause
		r[4]=s.turn
		s.resident_total-=1
		s.wards[home.zone]-=1
		s.lost+=1
		detail(r[0],person_name(id)+"因"+cause+"离世。")
		cnt+=1
		if cnt>=number: break
	if cnt>0:
		if cause=="地区冲突": s.conflict_lost+=cnt
		if not s.recent.has("death") or s.turn-s.recent.death>9:
			s.recent.death=s.turn
			news("%s造成 %d 人离世，家庭名册已更新"%[cause,cnt],"clinic",true)
		change_trust(-mini(8,ceili(cnt/4.0)))
	return cnt

func candidates(limit:int,prefer:=-1) -> Array:
	var result=[]
	var room=limit
	if prefer>=0 and s.homes[prefer].status=="local" and prefer not in s.get("services",{}).get("declined",[]):
		var n=family_count(prefer)
		if n>0 and n<=room:
			result.append(prefer)
			room-=n
	var hold_list=s.get("services",{}).get("declined",[])
	for idx in s.get("docket",{}).get("priority_seats",[])+s.get("services",{}).get("priority",[]):
		if idx in result or idx in hold_list or s.homes[idx].status!="local":continue
		var n=family_count(idx)
		if n>0 and n<=room:
			result.append(idx)
			room-=n
	var first=3+posmod(s.seed+s.arrival_no*131,maxi(1,s.homes.size()-3))
	var span=s.homes.size()-3
	for i in span:
		if room<=0: break
		var idx=3+((i+first-3)%span)
		if law("L10")==1: idx=3+i
		var family=s.homes[idx]
		if family.status!="local" or idx in result or idx in hold_list: continue
		var n=family_count(idx)
		if n>0 and n<=room:
			result.append(idx)
			room-=n
	if room>=2 and 0 not in result and 0 not in hold_list and s.homes[0].status=="local" and family_count(0)>0 and family_count(0)<=room:
		result.append(0)
	return result

func board(group:Array,kind:String,delay:int) -> int:
	var moved=0
	var ids=[]
	for i in group:
		var family=s.homes[i]
		if family.status!="local": continue
		var size=family_count(i)
		if size<=0: continue
		if s.has("services"):
			s.services.priority.erase(i)
			if s.has("docket"):
				s.docket.priority_seats.erase(i)
				if i in s.docket.waiting:
					s.docket.waiting.erase(i)
					s.waitlist=s.docket.waiting.size()
			s.at_school.erase(i)
			if s.at_school.is_empty() and s.school_use:s.school_use=false
		for key in s.mentors:
			if s.mentors[key].get("home",-1)==i: s.mentors[key].here=false
		family.status="train"
		family.at="北站候车专列"
		s.wards[family.zone]-=size
		s.resident_total-=size
		s.in_transit+=size
		s.left_ids.append_array(family.members)
		detail(i,"从北站登车，目的地为地壳城。")
		moved+=size
		ids.append(i)
	if moved>0:
		s.arrival_no+=1
		s.travel.append({"id":s.arrival_no,"families":ids,"people":moved,"at":s.turn+delay,"kind":kind,"depart":s.turn})
		news("%d 户共 %d 人离开北站，等待接收回执。"%[ids.size(),moved],"north",true)
		pulse("train","passenger")
	return moved

func new_beds() -> int:
	return built("dorm")*96+bonus("beds")

func station_receipts() -> void:
	for i in range(s.travel.size()-1,-1,-1):
		var entry=s.travel[i]
		if entry.at>s.turn: continue
		var id=str(entry.id)
		if s.received_ids.has(id):
			s.travel.remove_at(i)
			continue
		var turned_back=entry.kind=="invited" and s.turn>=D.CEASE
		for who in entry.families:
			var h=s.homes[who]
			var n=family_count(who)
			h.status="local" if turned_back else "resident"
			h.at="" if turned_back else ("第七地壳城" if entry.kind!="treaty" else "联合安置区")
			if turned_back:
				if s.has("docket"):s.docket.returns[str(who)]=h.address
				h.address="北站临时接待处"
				s.resident_total+=n
				s.wards[h.zone]+=n
				detail(who,"公告冻结了入城申请，暂住北站。")
			else:
				detail(who,"接收回执 %04d 号已签，迁入%s。"%[entry.id,h.at])
		s.in_transit-=entry.people
		if turned_back:
			annotate("invite","山口接待站","车到半路，收到了停收广播。同行的 %d 人原车返回，北站给他们留了临时住处。"%entry.people,-1,entry.depart)
			change_trust(-4)
			news("%d 人在中途接待站退回，等待安排住处。"%entry.people,"north",true)
		else:
			s.received_ids[id]=s.turn
			s.shipments.append([entry.id,entry.kind,entry.people,entry.depart,s.turn])
			var copy="第 %04d 号回执。%s等 %d 户、%d 人已经到站。对面把每户的名字都念了一遍。"%[entry.id,household(entry.families[0]),entry.families.size(),entry.people]
			if entry.families.size()==1:copy="第 %04d 号回执。%s共 %d 人，已经到站。末尾有一行小字，‘行李也齐了。’"%[entry.id,household(entry.families[0]),entry.people]
			if entry.kind=="invited":annotate("invite","第七城来电",copy,-1,entry.depart)
			if entry.kind=="pilot":
				annotate("drawing","团聚专列",copy,-1,entry.depart)
				annotate("mentor","第七城接收窗口",copy,-1,entry.depart)
				annotate("audit","第七城接收窗口",copy)
			elif entry.kind=="treaty":
				annotate("petition","联合安置区",copy)
				annotate("last","末班车回电",copy,-1,entry.depart)
			s.underground+=entry.people
			if entry.kind=="invited":
				s.services.first_known+=entry.people
				note("letter_in",true)
			elif entry.kind=="treaty":
				s.award+=entry.people
			news("收到第 %04d 号回执，%d 人已在地下安顿。"%[entry.id,entry.people],"signal",true)
			pulse("telegraph")
		s.travel.remove_at(i)

func mandate_population() -> int:
	return s.register.size()-s.natural+s.outlying

func missed_count(period:String,on_surface:bool) -> int:
	var records=s.get("live",{}).get(period,{})
	var missing=0
	for pid in records:
		if pid<0 or pid>=s.register.size() or s.register[pid][3]!="":continue
		var home=s.homes[s.register[pid][0]]
		# Older files may already exclude an entire area. Never subtract a
		# second time for those homes, deaths, or people still in transit.
		if home.status=="local":
			if s.auditbad[home.zone]==0 and (not on_surface or s.winterbad[home.zone]==0):missing+=1
		elif home.status=="resident" and not on_surface and s.region_ok:
			missing+=1
	return missing

func served_population() -> int:
	var protected=0
	for j in 3:
		if s.auditbad[j]==0: protected+=s.wards[j]
	if s.region_ok:
		protected+=s.underground
		# The train reserves capacity on departure. Count water shortfalls
		# against confirmed arrivals only, never against a family still en route.
		if s.notes.get("restored_units",0)>0 and not s.seventh_built:
			var underway=0
			for car in s.travel:
				if car.kind=="pilot":underway+=car.people
			var delivered=maxi(0,s.seventh_moved-underway)
			var shortage=preload("res://data/allotment.gd").read(delivered,s.voluntary,false,s.notes.restored_units,flag("filter_running")).gap
			protected-=mini(delivered,shortage)
	for data in s.territory.values():
		if data.active and data.broken==false: protected+=data.served
	return maxi(0,protected-missed_count("review_misses",false))

func home_for_person(id:int) -> Dictionary:
	return s.homes[s.register[id][0]]
