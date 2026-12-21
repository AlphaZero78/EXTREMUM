extends RefCounted
## Append only physical moves. Operating rates are apportioned on completed
## intervals, using the same integer counts as the town clock.
const D=preload("res://data/catalog.gd")
const W=preload("res://data/wording.gd")
const KEEP=28
const ITEMS=["coal","water","food","steel","parts","heat"]
const COUNTERS={"coal":"coal","gen":"coal","burn":"coal","melt":"coal","water":"water","drinking":"water","industrial":"water","food":"food","rations":"food","steel":"steel","parts":"parts","charge":"heat","discharge":"heat"}
const OUT=["gen","burn","melt","drinking","industrial","rations","discharge"]
const STREAM_NAMES={"coal":"煤场开采","gen":"变电房发电","burn":"锅炉房供暖","melt":"烧煤融雪","water":"泵房取水","drinking":"居民饮用","industrial":"工厂用水","food":"向阳农站","rations":"居民领粮","steel":"机修车间拆料","parts":"机修车间制件","charge":"储库收热","discharge":"储库向热网送热"}
const REASONS={"law":"公议厅通过新法","edict":"紧急拨款","exchange":"应急调拨","repair":"检修","adopt":"安置","trial":"试制","road":"铺设木板路","reroute":"改接供暖支管","callup":"地区动员","guest":"临时聘请工程队","agenda":"联席会议","board":"安排迁居专列","permit":"申请第七城名额","pilot":"第七城安置专列","appeal":"复核迁居申请","petition":"居民安置","mine":"勘探煤层","control":"地区接管","relief":"接管地区的救济","relieve":"应急救济","requisition":"地区调拨","peace":"停战赔偿","reopen":"恢复校舍","mutual":"履行互保协议","talk":"履约听证","fund":"建设拨款"}
const RESCUE={"water":"应急融雪","food":"用煤换粮","heat":"旧料换煤","fuel":"旧料换煤","parts":"拆料制作零件"}

static func command(game,code:String,key:String,n:int)->String:
	var s=game.s
	if code=="choose":
		var card=game.event_card()
		return "决定 · "+str(card[0]) if not card.is_empty() else "处理来信"
	if code=="build" and key in D.PLANTS:return "建造"+D.PLANTS[key][0]
	if code=="repair" and key in D.REPAIRS:return D.REPAIRS[key][0]
	if code=="cancel" and n>=0 and n<s.construction.size():return "取消"+s.construction[n].title+"退料"
	if code=="trial" and key in D.TECH:return "试制"+D.TECH[key][0]
	if code=="train":return "培训"+game.DUTY.get(key,"学徒")
	if code=="explore" and key in D.FINDS:return "前往"+D.FINDS[key][0]+"考察"
	if code in ["relieve","exchange"]:return RESCUE.get(key,"应急调拨")
	if code in ["trade","aid","reparation","mutual"] and key in D.TOWNS:
		return {"trade":"与%s交易","aid":"支援%s","reparation":"向%s赔偿","mutual":"与%s互助"}[code]%D.TOWNS[key][0]
	if code=="law" and key in D.LAWS and n in [0,1]:return "施行"+D.LAWS[key][1+n*2]
	if code=="review_cases":return "复核工龄" if key=="correction" else "给候补居民发补助"
	if code=="agenda":
		return {"expand":"扩建第七城水厂","inspect":"核对第七城水账","callup":"工班动员支出","standdown":"复员安置","objection":"安置落选居民","petition":"组织听证","filter":"启动备用净水机","share":"协商用水配额"}.get(key,"联席会议拨款")
	return REASONS.get(code,"镇务支出")

static func start(stock:Dictionary,turn:int)->Dictionary:
	return {"at":turn,"before":stock.duplicate(),"lines":{},"transfers":{}}

static func open(s:Dictionary)->Dictionary:
	if not s.has("live"):return {}
	if not s.live.has("entries"):
		var origin=s.stock if s.live.opening.is_empty() else s.live.opening
		s.live["entries"]=start(origin,s.turn)
		if not s.live.opening.is_empty():s.live.entries["legacy"]=true
	return s.live.entries

static func add(book:Dictionary,item:String,name:String,count:int,external:=false)->void:
	if count==0:return
	if not book.lines.has(item):book.lines[item]={}
	var list=book.lines[item]
	list[name]=int(list.get(name,0))+count
	if external:book.transfers[item]=int(book.transfers.get(item,0))+count

static func post(s:Dictionary,item:String,name:String,count:int)->void:
	if count!=0 and s.has("live"):add(open(s),item,name,count,true)

static func record(s:Dictionary,prior:Dictionary,name:String)->void:
	if not s.has("live"):return
	if prior==s.stock:return
	if not s.live.has("entries") and s.live.opening.is_empty():s.live["entries"]=start(prior,s.turn)
	for key in ITEMS:
		if s.stock[key]!=prior[key]:post(s,key,name,s.stock[key]-prior[key])

static func allocate(book:Dictionary,item:String,name:String,value:int,sources:Dictionary):
	if value==0:return
	var denom=0
	for w in sources.values():denom+=maxi(0,int(w))
	if denom==0:
		add(book,item,name,value)
		return
	var taken=0
	var accum=0
	if not book.has("_shares"):book["_shares"]={}
	var old=book._shares.get(name,[])
	var previous=old[1] if old.size()>0 and old[0]==sources else 0
	book._shares[name]=[sources,previous+value]
	for label in sources:
		accum+=maxi(0,int(sources[label]))
		var line=roundi(float(accum)*(previous+value)/denom)-roundi(float(accum)*previous/denom)
		add(book,item,label,line-taken)
		taken=line

static func credit(book:Dictionary,slice:Dictionary)->void:
	if slice.is_empty() or slice.observed.is_empty():return
	var q=slice.q
	var sources=q.get("sources",{})
	for stream in COUNTERS:
		var n=int(slice.observed[stream])
		if stream=="drinking":n-=slice.get("thirst",0)
		if stream=="rations":n-=slice.get("hunger",0)
		if n<=0:continue
		allocate(book,COUNTERS[stream],STREAM_NAMES[stream],-n if stream in OUT else n,sources.get(stream,{}))
	for id in slice.loss:
		if slice.loss[id]:add(book,id,"水池装满后溢出" if id=="water" else "储库已满，未能储存" if id=="heat" else "仓库已满，未能入库",-slice.loss[id])

static func balance(book:Dictionary,id:String)->Vector2i:
	var result=Vector2i.ZERO
	for amount in book.lines.get(id,{}).values():
		if amount>0:result.x+=amount
		else:result.y-=amount
	return result

static func finish(s:Dictionary)->void:
	if not s.has("live"):return
	var book=open(s)
	book["end"]=s.stock.duplicate()
	for id in ITEMS:
		var net=balance(book,id)
		var diff=s.stock[id]-book.before[id]-net.x+net.y
		if diff:
			if not book.get("legacy",false):
				book["unexplained"]=true
				push_warning("Missing receipt: %s / %s / %s"%[book.at,id,diff])
			add(book,id,"旧版存档未分项的收支" if book.get("legacy",false) else "交班时盘点的差额",diff,true)
	book.erase("legacy")
	book.erase("_shares")
	if not s.live.has("history"):s.live["history"]=[]
	s.live.history.append(book)
	if s.live.history.size()>KEEP:s.live.history.pop_front()
	s.live.erase("entries")

static func now(s:Dictionary)->Dictionary:
	var copy=s.live.get("entries",start(s.stock,s.turn)).duplicate(true)
	credit(copy,s.live.quote)
	copy["end"]=s.stock.duplicate()
	return copy

static func join(first:Dictionary,tail:Dictionary)->void:
	for item in tail.lines:
		for why in tail.lines[item]:
			add(first,item,why,tail.lines[item][why])
	first.end=tail.end.duplicate()

static func total(rows:Array)->Dictionary:
	if rows.is_empty():return {}
	var result=start(rows[0].before,rows[0].at)
	for row in rows:join(result,row)
	return result
