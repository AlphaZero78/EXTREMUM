extends RefCounted
## All positions in the settlement are work cells on a two-metre survey grid.
## Times below are game minutes, materials are always measured at the warehouse.
const D=preload("res://data/catalog.gd")
const A=preload("res://data/atlas.gd")
const STEP=2.0
const GATE=Vector2i(0,-19)
const NONE=Vector2i(9999,9999)
const BOUNDS=Rect2i(-53,-21,107,62)
const OPEN=360
const DUSK=1080
const DAWN=1800
const DAILY=1440
const ASSETS=["coal","timber","iron","parts","water","food"]
const NAMES={"timber":"木料","iron":"废钢","coal":"煤","parts":"零件","food":"口粮","water":"净水"}
const UNITS={"timber":"捆","iron":"块","coal":"筐","parts":"箱","food":"份","water":"桶"}
const ICONS={"timber":"timber","iron":"steel","coal":"coal","parts":"gear","food":"food","water":"water"}
const COLORS={"timber":"eec090","iron":"ccdae4","coal":"e8c888","parts":"e8af75","food":"f3cb82","water":"a0d9fa"}
const KINDS=["worker","child","student","engineer"]
const ROLES={"worker":"工人","child":"儿童","student":"学生","engineer":"工程师"}
const BASE_CAP={"coal":800,"timber":240,"iron":220,"parts":72,"water":680,"food":880}
const EXTRA_CAP={"coal":800,"timber":240,"iron":220,"parts":72,"water":680,"food":880}
const PRIORITY=["停工","低","普通","优先"]
const SLOTS={"timber":5,"iron":4,"coal":5,"water":5,"food":4,"parts":3}
const LOAD={"timber":2,"iron":2,"coal":3,"water":4,"food":3,"parts":1}
const LABOR={"timber":20,"iron":24,"coal":19,"water":12,"food":20,"parts":28}
const TASKS={"timber":"捆扎木料","iron":"拆下钢板","coal":"往筐里装煤","water":"打水","food":"搬运口粮","parts":"清点零件"}
# label, icon, footprint, construction budget, person minutes, maximum staffed, explanation
const SPECS={
	"station":["回风北站","rail",Vector2i(25,7),{},0,4,"候车室能住 36 人。每位司炉工通常能供 36 张暖券，最多能排 4 人。每班每人需要 1 张暖券。"],
	"house":["木板房","house",Vector2i(5,3),{"timber":8,"iron":2},270,0,"能安顿 12 人。把供热口和屋门前的接头连起来，入夜就能用上暖气。"],
	"heater":["小锅炉房","heat",Vector2i(5,5),{"timber":6,"iron":5},380,2,"给远离北站的新街区供暖。至少 1 人值班，接好管道后每小时烧 1 筐煤。"],
	"mill":["机修厂","gear",Vector2i(9,7),{"timber":16,"iron":12},1080,5,"搬出旧车床，在这里重建机修厂。每箱零件要 2 块废钢和 1 筐煤，工程师在车床上干活快五成。"],
	"repair":["修复机修厂","gear",Vector2i(9,7),{"timber":12,"iron":8},720,5,"留下旧厂房，补好屋顶和皮带。车床复工后，能把废钢做成零件。"],
	"ruin":["旧机修厂","gear",Vector2i(9,7),{},0,0,"皮带断了，屋顶也塌了一角。车床还在。可以就地修复，或把车床搬到你选的新厂址。"],
	"pump":["汲水站","water",Vector2i(3,3),{"timber":6,"iron":4},360,3,"要建在河边。每人每小时取 5 桶净水，河谷里的水能一直用。"],
	"glass":["余热温室","food",Vector2i(5,3),{"timber":9,"iron":5,"parts":1},420,4,"通暖气后，浇 2 桶水，收 6 份口粮。一个人要干两小时，两个人只要一小时。"],
	"ward":["救护所","health",Vector2i(5,3),{"timber":8,"iron":3},300,3,"接通暖气后，医护可以照顾病人。有人照料，病人能早些回去上工。"],
	"pit":["采煤场","coal",Vector2i(7,5),{"timber":10,"iron":8,"parts":2},1120,4,"在煤层上开井。看井场下方的煤层厚度，每人每小时能采 1 至 4 筐煤。严寒时会减产。"],
	"reuse":["拆料工场","timber",Vector2i(7,5),{"timber":10,"iron":7,"parts":1},930,3,"整理镇外不断运来的旧枕木和车架。每人干满 12 小时交 5 捆木料和 4 块废钢。"],
	"dorm":["砖砌公寓","people",Vector2i(7,5),{"timber":24,"iron":15,"parts":6},4680,0,"接通暖管后，能让 36 人搬入暖屋。需要住宅气密改造。"],
	"warehouse":["仓库","timber",Vector2i(7,5),{"timber":18,"iron":10},1080,0,"把粮袋、煤筐和备件分库保管。每座仓库都能增加相当于一座北站的库容，建好就能用。"],
	"lab":["科研站","science",Vector2i(7,5),{"timber":18,"iron":16,"parts":5},2940,1,"建好后，从工程师里招募白班和夜班研究员。全镇合力攻关一个课题。第二座能提速一半，第三座再提速四分之一。"],
	"plant":["热电站","power",Vector2i(7,7),{"timber":14,"iron":36,"parts":10},7640,3,"连入暖管后能供热。安排两人看守机组，还能给泵站和机床送电。"],
	"yard":["货运站场","rail",Vector2i(9,5),{"timber":19,"iron":22,"parts":6},4320,2,"有人值班就能开更多货车。能给已经修好的雪橇道铺设铁轨。"],
	"office":["联络处","letter",Vector2i(5,5),{"timber":19,"iron":13,"parts":5},3560,2,"办上电报就能谈判，登记跨镇配额。至少留一人值班。"],
	"foundry":["军工厂","shield",Vector2i(9,7),{"timber":24,"iron":38,"parts":14},9360,4,"先在「工程」提出动员预算，九席议会过半赞成才能开工。用煤、废钢和零件储备产能，存满 240 点就停工。"],
	"geo":["热岩井群","power",Vector2i(9,7),{"timber":35,"iron":88,"parts":42},23940,3,"接通暖管和电力。每名值班员能维持 96 人用热，不消耗煤。需要深层热岩井群技术。"],
	"exchanger":["换热储库","heat",Vector2i(7,5),{"timber":26,"iron":63,"parts":28},16940,2,"接好暖管，安排人值班。夏秋两季气温高于零度时储热，降到零下 7 度开始放热。运夏线通车后还可用货运站场补充储热。"],
	"road":["木板路","road",Vector2i.ONE,{},0,0,"每 8 米用 1 捆木料。工人会走省时的路，铺好后往返更快。"],
	"pipe":["暖管","heat",Vector2i.ONE,{},0,0,"每 10 米用 1 块废钢。从北站或锅炉房接到屋门口，也能从已有的暖管分支。"]
}
const PLANS=["house","heater","mill","pump","ward","glass","warehouse"]
const INDUSTRY=["pit","reuse","dorm","lab","plant","yard"]
const REGION=["office","foundry","exchanger","geo"]
const REQUIRE={"dorm":"C1","plant":"A2","yard":"E1","foundry":"B3","geo":"A6","exchanger":"A5"}
const CAPACITY={"house":12,"dorm":36,"station":36}
const BOILERS=["station","heater","plant","geo","exchanger"]
const LABELS={"station":"北站炉房","mill":"机修厂","pump":"汲水站","glass":"余热温室","ward":"救护所","heater":"小锅炉房","reuse":"拆料工场","pit":"采煤场","lab":"科研站","warehouse":"仓库","plant":"热电站","yard":"货运站场","office":"联络处","foundry":"军工厂","geo":"热岩井群","exchanger":"换热储库","dorm":"砖砌公寓"}
# display name, supplies, available loads, location, local account, discovery group
const STOCKS={
	"well":["东井","water",600,Vector2i(10,-10),"井口下的水还没冻。这里的水用完以后，可以在河边建汲水站。",""],
	"wagon":["红棚车","food",240,Vector2i(14,-17),"老站长把面粉放在这节车厢里。搬回北站就能给全镇分饭。",""],
	"coal":["卸煤台","coal",160,Vector2i(-13,-17),"运煤的车已经走了。卸煤台下撒了不少煤，收回来就够炉子烧一阵。",""],
	"wood":["旧街木料","timber",176,Vector2i(-7,-10),"屋架已经拆下来了。挑干燥的木梁，能盖房子，也能铺路。",""],
	"metal":["拆车场","iron",124,Vector2i(-2,-7),"这批旧车皮还能拆出不少钢板。留一些给暖管和车床。",""],
	"beams":["倒塌的货棚","timber",126,Vector2i(5,-5),"棚架倒了，下面的枕木还能用。",""],
	"coal2":["锅炉旧址","coal",170,Vector2i(-23,4),"旧煤窖里还有一批干煤，来回路远，最好先铺条路。",""],
	"iron2":["桥边废车","iron",120,Vector2i(16,6),"桥头停着一辆抛锚的货车。里面的钢材还没卸。",""],
	"pantry":["老粮窖","food",100,Vector2i(-9,10),"旧窖里有一批密封粮袋。",""],
	"depot":["桥下的货栈","food",294,Vector2i(35,-6),"考察队在冻住的门后找到了一整墙的粮袋。","lodge"],
	"rail":["调车场枕木","timber",340,Vector2i(39,6),"东岸可以拆下成捆的枕木。","lodge"],
	"pit":["西坡露头","coal",830,Vector2i(-40,20),"碎石下面是浅煤层。多修一段路，矿工就能多跑几趟。","ridge"],
	"scrap":["回收车间","iron",238,Vector2i(-37,12),"车间已经停工，拆下来的钢件还能运走。","ridge"],
	"spring":["山谷泉眼","water",600,Vector2i(13,28),"敲开薄冰，下面还能打水。送到北站后，给饮水补一份储备。","high"],
	"spares":["河堤工具柜","parts",5,Vector2i(32,31),"柜门让冰封住了，里面有些仪表零件，能给温室用。","high"]
}
const EXITS={"lodge":Vector2i(39,0),"ridge":Vector2i(-45,17),"high":Vector2i(12,36),"south":Vector2i(-50,-16)}
const TOUR=[
	["station","末班车开走了",Vector2(2,-46),57.0,.33,.38],
	["key","老站长的钥匙",Vector2(0,-41),34.0,-.16,.39],
	["platform","候车室和站台",Vector2(-1,-38),41.0,.32,.55],
	["well","东井和红棚车",Vector2(23,-26),56.0,.1,.85],
	["timber","旧街和卸煤台",Vector2(-20,-26),56.0,.24,.88],
	["mill","停工的机修厂",Vector2(-36,-13),48.0,.63,.62],
	["begin","先把水送回来",Vector2(0,-20),99.0,.12,.88]
]
const DAY_WORDS=["晨雾","薄晴","阵雪","落雪","阴天"]
# Shared by the register in the opening film and the opening shift.
static func opening_resident(pid:int)->Array:
	if pid>=84:return [(pid-84)%12,"child"]
	if pid>=66:return [12+int((pid-66)/3),"student"]
	return [20+posmod(7*pid+1,30),"engineer" if (pid>=34 and pid<42) or pid>=62 else "worker"]

static func amount(key:String,n:int)->String:
	return str(n)+" "+UNITS[key]+NAMES[key]

static func bill(cost:Dictionary)->String:
	var terms=[]
	for key in cost:
		if int(cost[key])>0:terms.append(amount(key,int(cost[key])))
	return "、".join(terms) if terms.size() else "无需物资"

static func point(p:Vector2i)->Vector3:
	return Vector3(p.x*STEP,0,p.y*STEP)

static func hours(m:int)->String:
	if m<60:return str(maxi(0,m))+" 分钟"
	if m%60==0:return "%d 小时"%int(m/60)
	return "%d 小时 %02d 分"%[int(m/60),m%60]

static func clock(m:int)->String:
	return "%02d:%02d"%[int(m/60)%24,m%60]

static func shift(m:int)->int:
	return maxi(0,int((m-OPEN)/720))

static func season(m:int)->Dictionary:
	return D.clock(shift(m))

static func year_short(m:int)->String:
	# The work ledger closes at 06:00. Player-facing dates change at
	# midnight, so an arrival at 04:00 belongs to that calendar morning.
	if m>=int(D.END/2)*DAILY:return "%d年春末"%D.clock(D.END).year
	var at=season(m+OPEN)
	return "%d年%s%d日"%[at.year,D.SEASONS[at.q],at.day]

static func date(m:int)->String:
	return year_short(m)+(" 凌晨 " if posmod(m,DAILY)<OPEN else "  ")+clock(m)

static func span(minutes:int)->String:
	if minutes<1440:return hours(minutes)
	var h=ceili(float(minutes%1440)/60.)
	return "%d 天"%(int(minutes/1440)+int(h>=24))+(" %d 小时"%h if h>0 and h<24 else "")

static func format_change(n:int)->String:
	return ("+" if n>0 else "−" if n<0 else "")+str(absi(n))
