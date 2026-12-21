extends RefCounted
const D=preload("res://data/catalog.gd")
const A=preload("res://data/atlas.gd")
const NAME=["科技胜利","外交胜利","征服胜利"]
const BRANCH=["地表城市","共同安置","管辖权"]
# Population and the capacity of beds, heat, water (daily units), air, food.
# Inhabitants in a transfer of jurisdiction keep the same local numbers.
const LIMITS={
 "seventh":[520,600,650,2600,620,600,"供水","一张领水单","proof"],
 "boreal":[356,454,436,2170,356,442,"通风","气井检修单","air_aid"],
 "basalt":[438,530,438,2685,573,539,"供热","热站记录","hot_aid"],
 "delta":[602,746,755,3665,741,602,"粮食","晒场的收成","fish_aid"]
}
const GROUND={
 "south":[184,11,"农站要给春播留一半种子。","parts",5],
 "grey":[156,9,"升降机的工人缺一批过冬粮。","food",132],
 "white":[124,7,"渡口要加固诊所的门窗。","timber",24],
 "north":[97,6,"山铺要修好缆车才接得回工人。","iron",19]
}
const LOCKS=["water","heat","food","rail"]
const QUALIFICATIONS={"water":"供水","heat":"供热","food":"粮食","rail":"运输"}
const STUDY={"cold":"低温材料","heat":"深层能源","grow":"受控农业"}
const EXPERTS={"cold":["邵璧","campus","deep"],"heat":["江海川","springs","grey"],"grow":["李珺","seed","south"]}
const DISTRICT={"tenants":"居民席","work":"工班席","services":"公共席"}
const WEATHER=["夏","秋","冬","春"]
const SEED=2741

static func district(key:String)->Dictionary:
	var town=key in GROUND
	var people=GROUND[key][0] if town else LIMITS[key][0]
	return {
		"total":people,"base":people,"trust":40,"trip":0,"deliveries":0,"agreement":false,
		"proof":false,"volunteer":false,"expanded":false,"approval":0,"sheltered":0,"claim":0,
		"people":0,"visitors":0,"owed":0,"bolts":0,"wire":0,"relief":0,"outage":0,
		"food":people*28,"reserve":people*2,"scarcity":0,"independent":true,
		"rule":false,"arrived":-1,"handover":false,"given":0,"unrest":0,"debt":0,
		"audit_min":people,"days_held":0,"record":[],"control_start":-1,"broken":false,
		"last_war":-100,"treaty":0,"service":0,"contribution":0,"contract":""
	}

static func ledger()->Dictionary:
	var districts={}
	for key in A.POST:districts[key]=district(key)
	return {
		"seed":SEED,"rules":16,"classroom":{},"debate":{},"pledges":[],"shifts_done":{},"next":0,"shift":0,"closed":false,"tags":{},"leads":[],
		"routes":{},"packets":{},"visits":{},"returns":[],"roads":{},"works":{},"deliveries":[],
		"telegrams":{},"log":[],"signed":{},"memory":{},"orders":[],"events":{},"flags":{},
		"people":[],"departed":[],"bunks":{},"births":0,"joined":0,"dead":0,"lost":0,"invalid":0,
		"years":[],"winters":[],"worst":100,"coldest":0,"cases":0,"days_stable":0,"meet":false,
		"towns":districts,"trust":40,"policy":"share","train_seats":12,"approval":0,"relief":0,
		"lines":0,"trains":3,"board":[],"tickets":[],"moved":0,"early":0,"transit":[],"waiting":0,
		"hearing":false,"mandates":{},"parties":[],"objections":0,"promise":{},"appeals":[],"trip_id":0,
		"laws":{},"law_start":{},"vote":-1,"votes":[],"bills":[],"schools":{},"stipend":0,"consent":0,
		"tech":{},"notes":{},"research":{},"queue":[],"theory":{},"tests":{},"plans":{},"teachers":{},
		"graduates":{},"academy":{},"archives":{},"hand":{},"skills":{},"samples":0,"industry":0,
		"power":0,"lines_on":[],"heat_store":0,"summer":false,"train":false,"shadows":0,
		"stored":0,"well":false,"press":{},"forecasts":{},"stock_rule":false,"need":{},"paid":{},
		"funds":{},"cost":{},"budgets":{},"forces":0,"front":{},"relays":{},"losses":0,"raids":0,
		"peace":0,"victory":[],"checked":{},"act":"heat","pin":"","projects":[],"focus":"",
		"peak":0,"peak_bad":-1,"damaged":0,"initial":0,"steam":0,"quota":0,"transfer":0,
		"done":0,"report":{},"census":[],"audit":{},"review":0,"draw":0,"local_ok":0,
		"energy":0,"interrupted":false,"stranded":[],"seed_food":0,"deaths":[],"long_mode":false,
		"slow":false,"repair":false,"grid":0,"promise_left":0,"packed":false,"forecast":{},
		"balance":{},"lost_since":-1,"peak_short":0,"score":{},"calibration":0,
		"rotor":0,"last_laws":-1,"changes":[],"quarter":[],"alerts":{},"years_run":0}
