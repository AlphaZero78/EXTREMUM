extends RefCounted
## Each council asks the player to preserve one public service. The risk
## is to civilian supply. No battle inputs other than the municipal budget.
const DISPATCH={
	"seventh":["柜台后面那张表","第七城的水务员从柜台后打来电话。“明早到底谁来交班？我先把话说在前头。领水表上用铅笔圈出来的，是病房里要用的水。换哪一方来签字，都请把这张表留着。”","输水泵","water","水泵一停，连病房都得派人到井口排队。",{"iron":32,"parts":9}],
	"boreal":["最深一层的工牌","北穹的值班员把一串工牌托人送到北站。每一块背后都刻着房间号。“以前下井交班，四十六块一块都不能少。如今上头换了人，下面这四十六个人可还等着回家。”","送风机","works","通风井的旧电机转不动了，最下面两层已搬到站台。",{"coal":80,"parts":11}],
	"basalt":["有记号的毛毯","玄岩医院的护士长在等一批毛毯。“那几条缝红线的请先送去产房。今晚的司炉工没来接班，地下二层已经凉了。往后缺暖气，我该找谁？”","换热器","stoker","热水沿着井壁往下淌。下层的暖气得等新阀门。",{"iron":53,"parts":8}],
	"delta":["晾鱼架上那条绳","潮汐厨房的厨师借来一部电话。“退潮了，我听得见堤上有人说话。厨房里的面粉全湿了，这么多人还等着吃饭。北站肯不肯先借我们一车粮？”","公用厨房","provisions","海水漫进了地窖。公用厨房正往干燥的地方搬。",{"timber":38,"parts":7,"food":145}],
	"south":["一箱没有磨过的麦子","南坡的育种员把粮仓钥匙攥在手里。“外面的面袋都能下锅。靠墙那箱是明春要播的种子。你们今天接走了粮仓，来年还让我们种地吗？”","育种棚","harvest","冰雹砸穿育种棚，留下的粮种需要过冬。",{"timber":31,"parts":5}],
	"grey":["空着的淋浴间","灰岭矿上的班车停了，附近几个村的人挤在矿工浴室里过夜。管锅炉的老人托人捎话。“家里还等我回去吃饭。今晚要是没人接班，这屋子人该怎么办？”","绞车房","field","绞车坏了，工人只好沿旧小路往山上搬粮。",{"iron":42,"parts":6}],
	"white":["把小床也留下","白河的渡船冻在了河心。医生过不来，诊所里只剩一名护士。她在电话里一个一个报出需要转移的病人，末了又加上一句。“别忘了那张小床。今早有个孩子住进来了。”","诊所","forecourt","诊所的窗户吹掉了半边，病床都挪到了过道。",{"timber":28,"parts":6}],
	"north":["电工的最后一班车","北山来电的是末班缆车的司机。“那天车上还有三个工人的家属。车半路上停了一宿，等天亮了才有人来接。你们要接手营地，能不能先让通勤车恢复？”","缆车","railfolk","缆车房积了雪。山上的两个工班还在等口粮。",{"iron":28,"coal":54,"parts":6}]
}
# The first account answers the request made during the conflict.
# The signed receipt is sent later, only after the relief car arrives.
const HANDOFF={
	"south":["留给明春的麦子","育种员把钥匙放在桌上，身后两个人抬着那口木箱，谁也没往磨坊走。“公所的粮都在这本账上。箱里那点儿，我能另记一页吗？”\n你把交接簿翻到空白的一面，让他写上种子的名字。","harvest"],
	"grey":["澡堂的后半夜","老人还穿着那件湿了一半的棉袄。他把炉钩靠在门边，没松手。“接班的人呢？”\n矿上送来了新班表。第一行写着他徒弟的名字，第二行空着，等回风镇在供煤单上签字。","stoker"],
	"white":["走廊里那张小床","护士从诊所的床单上撕下一个窄条，把小病人的名字写了两遍。一条系在床头，一条夹进你手里的交接簿。“换了人值班，还得有人记得把药送到这儿。”","vigil"],
	"north":["山腰的三盏灯","缆车停在半山腰，三间值班室的灯还亮着。司机把工班的名字抄在车票背面。“这几位的家属还没下山。排第一趟车时，烦你把他们也算上。”","railfolk"],
	"seventh":["轮到你签字","水务员把病房那一栏圈了两遍。“前天领水的是护士长。今天她来，还是照这个数领吧？”他把钢笔帽拧开，搁到昨天的签名旁边。","handover"],
	"boreal":["第四十六块工牌","送风井里传来两声短铃。值班员伸出手，在木板最后一个空钩上挂好工牌。“四十六个人都上来了。”她又从抽屉里拿出一本名册。“这里还得有人替他们签明天的班。”","works"],
	"basalt":["红线缝在毯角","护士长沿走廊数了一遍暖气片，把一床毛毯放在最冷的那间病房门口。“当初怕送错，才缝了红线。以后你们签领料单，也照这个记号找。”","home"],
	"delta":["食堂的第二口锅","厨房把没沾水的面粉收在一口大锅里。厨师掀开盖子，让你看贴在锅沿的纸条。“这些够今晚的。明早开饭，我拿哪张单子去领粮？”","provisions"]
}
const RECEIPTS={
	"south":["麦种留在了南坡","公所的回执里夹了一张种子清单，最底下是育种员的字。“种子还在，明春我们照旧下地。西边空着半间仓房，要是邻村的人摸黑过桥，能让他们进来歇两晚吗？”","home"],
	"grey":["炉钩交到了徒弟手上","锅炉房的灯还亮着。老人把饭盒夹在胳膊底下，终于肯回家了。徒弟追出门来问：“师傅，今晚再有人来躲雪，我给他们开哪扇门？”","vigil"],
	"white":["小床搬回了窗下","护士在床头系上了一张新领药单。公所想把诊所旁边的库房也收拾出来。河上要是再封冻，来不及过河的人能在这里等天亮。","forecourt"],
	"north":["缆车开到了山脚","司机报完到站的人数，又补了一句：“山下还有人等着上去接亲人。今晚风大，能不能把库房的炉子点上，让他们住一夜？”","departure"]
}
const REPAIRED={
	"south":"育种员拆下门上最后一块挡雪板，给麦种翻了个面。棚顶已经补好，箱底还是干的。",
	"grey":"绞车又转了。第一筐粮运到山顶时，送粮的工人把绑在肩上的绳子解了下来。",
	"white":"窗框重新钉牢，护士把病床从走廊移了回来。那张小床又靠上暖气片了。",
	"north":"司机把缆车开过了最深的积雪。两边工班的口粮已经装在车里。",
	"seventh":"输水泵换好了。护士长来领水，水务员照交接簿上圈出的那一栏给她装满了桶。",
	"boreal":"送风机重新运转。站台上临住的两层人搬回去了，值班员又把工牌挂回井口。",
	"basalt":"新阀门关住了漏水的管道。换热器重新送热，产房先暖了起来。",
	"delta":"公用厨房点着了火，厨师从新架子上取下第一袋干面粉。"
}
const STRESS=["风雪尚远","请尽快交接","争议待处理","公所准备撤回授权"]

static func people(t:Dictionary)->int:
	return t.total+t.sheltered

# The day's signed obligations are taken from real stores. Voluntary
# removals are quoted separately so the shortfall stays visible.
static func provision(stock:int,residents:int,pledged:int,divert:int)->Dictionary:
	var promised=mini(maxi(0,stock),maxi(0,pledged))
	var rest=maxi(0,stock-promised)
	var free=maxi(0,rest-residents)
	var taken=mini(maxi(0,divert),rest)
	var serves=mini(maxi(0,residents),rest-taken)
	return {"reserved":promised,"free":free,"taken":taken,"delivered":serves,
		"gap":maxi(0,residents-serves),"balance":rest-taken-serves}

static func hardship(t:Dictionary)->int:
	if not t.rule:return 0
	if t.unrest>=6:return 3
	if t.unrest>=3 or t.scarcity or t.get("crisis",false):return 2
	return 0 if t.handover else 1
