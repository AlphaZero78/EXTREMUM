extends RefCounted
const D=preload("res://data/catalog.gd")
const PLACE=preload("res://data/places.gd")
const TABLE_VERSION=5
const Book=preload("res://sim/receipts.gd")
const Words=preload("res://data/wording.gd")
var s: Dictionary={}
var effects:Array=[]
var hold=false
var previewing=false

func foundation(seed_id:int,difficulty:int) -> void:
	s={
		"schema":TABLE_VERSION,"seed":seed_id,"mode":"campaign","turn":0,"difficulty":difficulty,"serial":0,
		"ledger":[],"decisions":[],"mail":[],"headlines":[],"read":0,"last_terms":[],
		"stock":{"coal":322,"food":33600,"water":4800,"parts":21,"steel":61,"heat":0},
		"jobs":{"mine":4,"water":3,"food":4,"shop":2,"care":1,"build":1,"study":1,"rail":1},
		"teams_base":17,"grid":[],"set_power":["P","M"],"repairs":{},"plants":{},"construction":[],"wear":0,
		"emergency":"","decree_until":0,"school_use":false,"public_heat":0,"public_water":0,
		"known":{},"theory":{},"studies":[],"study_auto":[],"grads":{},"training":{},"mentors":{},
		"laws":{},"vote_season":-1,"hearings":[],"certificates":[],"budget":{},"politics":{},
		"corn":true,"trust":64,"failures":0,"standing":40,"priority":"families","ration":"full",
		"relations":{"south":42,"grey":40,"white":40,"north":40,"seventh":40},
		"mandates":{},"deals":{},"voyages":[],"exploring":{},"visited":{},"away":0,"supplied":{},
		"rail":3,"rail_limit":3,"holdbacks":0,"travel":[],"right":0,"award":0,"offered":0,"allies":0,
		"waitlist":0,"voluntary":false,"seventh_built":false,"seventh_moved":0,"quota_policy":"equal",
		"rounds":0,"pledges":{},"rallies":[],"objections":0,"granted":{},"delivered":{},"hear":0,
		"security":0,"callup":0,"territory":{},"conflict":{},"truce":{},"opponents":[],"resettlement":{},
		"clinic":0,"sick":0,"hunger":0,"thirst":0,"cold":[0,0,0],"warmth":[3,3,3],"care_debt":0,
		"failed":false,"ended":false,"reason":"","wins":[],"history":[],"quarter":[],"winter":[],"winter_low":100,
		"events":[],"notes":{},"choices":{},"promises":[],"next_review":0,"past_polls":0,
		"startled":{},"next_trip":-1,"closure":false,"roll":0,"tokens":{},"region_ok":true,
		"last":{},"worker_loss":0,"recent":{},"counters":{},"goal":"water",
		"fund":{},"fuel_priority":"people","storm_prep":false,"last_warn":-100,
		"review_power":true,"witnesses":[],"gov_debt":0,"underground":0,"arrival_no":0
	}
	if difficulty==0:
		s.teams_base=19
		s.stock.steel+=30
		s.stock.parts+=12
		s.stock.coal+=310
		s.trust+=9
	elif difficulty==2:
		s.teams_base=16
		s.jobs.mine-=1
		s.stock.coal=206
		s.stock.steel=44
		s.trust-=8
	hold=false
	effects.clear()

func pulse(kind:String,extra:Variant="") -> void:
	if not previewing: effects.append([kind,extra])

func news(head:String,place:String="",important:=false) -> void:
	if previewing: return
	s.serial+=1
	s.ledger.append([s.turn,head,place,s.serial])
	if s.ledger.size()>230: s.ledger.pop_front()
	if important:
		hold=true
		s.headlines.push_front([s.turn,head,place])
		if s.headlines.size()>5: s.headlines.pop_back()
	pulse("news",[head,place,important])

func remember(what:String,desc:String,art:="decree") -> void:
	if previewing: return
	s.decisions.append([s.turn,what,desc,art])

# Attach a subsequent observation to its original decision without adding
# a command or moving rewind indices. Never infer a missing old document.
func annotate(tag:String,source:String,line:String,when:int=-1,origin:int=-1) -> void:
	if previewing or not s.has("transcripts"):return
	var date=s.turn if when<0 else when
	for index in range(s.decisions.size()-1,-1,-1):
		var card=s.transcripts.get(str(index),{})
		if card.is_empty() or card.get("key","").get_slice(":",0)!=tag:continue
		if origin>=0 and s.decisions[index][0]!=origin:continue
		if not card.has("post"):card["post"]=[]
		var pages=card.post
		for note_row in pages:
			if note_row[1]==source and note_row[2]==line:return
		# Preserve the first two receipts and the most recent follow-up.
		var stamp=[date,source,line]
		if pages.size()<3:pages.append(stamp)
		else:pages[2]=stamp
		return

func flag(id:String) -> bool:
	return bool(s.notes.get(id,false))

func note(id:String,val:Variant=true) -> void:
	s.notes[id]=val

func boost(id:String,amount:int) -> void:
	s.counters[id]=s.counters.get(id,0)+amount
func bonus(id:String) -> int:
	return s.counters.get(id,0)
func tech(id:String) -> bool:
	return s.known.has(id)
func built(id:String) -> int:
	return s.plants.get(id,0)
func fixed(id:String) -> bool:
	return s.repairs.has(id)
func law(id:String) -> int:
	return s.laws.get(id,-1)

func free_crew() -> int:
	return maxi(0,s.jobs.build-s.construction.size())

func change_trust(value:int) -> void:
	s.trust=clampi(s.trust+value,0,100)
func improve(place:String,score:int) -> void:
	if place=="seventh":
		s.standing=clampi(s.standing+score,0,100)
	if s.relations.has(place):
		s.relations[place]=clampi(s.relations[place]+score,0,100)
func reward(benefit:Dictionary) -> void:
	for key in benefit:
		if key=="trust": change_trust(benefit[key])
		elif key=="standing": improve("seventh",benefit[key])
		elif key=="security" and s.has("live"):s.security=clampi(s.security+benefit[key],0,100)
		elif key=="rail": s.rail+=benefit[key]
		elif s.stock.has(key): s.stock[key]=maxi(0,s.stock[key]+benefit[key])
		elif s.relations.has(key): improve(key,benefit[key])
		else: boost(key,benefit[key])
func missing(cost:Dictionary) -> String:
	var need=[]
	for key in cost:
		var have=s.rail if key=="rail" else int(s.stock.get(key,0))
		if cost[key]>have:
			need.append(Words.amount(key,cost[key]-have))
	return "还缺 "+"、".join(need) if not need.is_empty() else ""

func spend(cost:Dictionary) -> void:
	for key in cost:
		if key=="rail": s.rail-=cost[key]
		else: s.stock[key]-=cost[key]

func delta_text(change:Dictionary) -> String:
	return Words.effect(change)

func sealed() -> bool:
	return s.turn>=D.SEAL and s.turn<D.REOPEN

func roll(salt:int,range_n:int) -> int:
	return posmod(int(hash([salt,s.seed,s.turn])),range_n)

func end(reason:String,failed:=true) -> void:
	s.ended=true
	s.failed=failed
	s.reason=reason
	hold=true
	pulse("end")

func issue(id:String) -> void:
	if s.choices.has(id) or s.events.has(id): return
	s.events.append(id)
	hold=true
	pulse("event",id)

static func pipe_plan(need:int,loss:int,capacity:int,coal_after_power:int) -> Dictionary:
	var target=mini(mini(need+loss,capacity),16)
	var burn=mini(coal_after_power,ceili(target/4.0))
	var sent=mini(target,burn*4)
	var received=maxi(0,sent-loss)
	return {"burn":burn,"target":target,"sent":sent,"received":received,"unmet":maxi(0,need-received)}
