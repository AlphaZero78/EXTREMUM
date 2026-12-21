extends RefCounted
## One plan for walking, placement, rights of way and steam connections.
## Links occupy the actual marked cells. A worker cannot cross a building
## or the river by following a painted line.
const R=preload("res://camp/rules.gd")
const D=R.D
const A=R.A
const H=preload("res://data/heartland.gd")
var warehouses=0
var seams={}
var c:Dictionary={}
const V=preload("res://world/valley.gd")
const DIRS=[Vector2i.DOWN,Vector2i.RIGHT,Vector2i.UP,Vector2i.LEFT]
var s:Dictionary={}
var walk=AStarGrid2D.new()
var layout=AStarGrid2D.new()
var owners={}
var doors={}
var jobs_on_line={}
var passable={}
var blocked={}
var unseen={}
var shore={}
var revision=0
var heat_links={}
var changes=[]
var nav_stamp=0
var air=preload("res://camp/microclimate.gd").new()

func init_maps()->void:
	if not passable.is_empty():return
	for map in [walk,layout]:
		map.region=R.BOUNDS
		map.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER if map==layout else AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		map.default_compute_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN if map==layout else AStarGrid2D.HEURISTIC_OCTILE
		map.default_estimate_heuristic=map.default_compute_heuristic
		map.update()
	for y in range(R.BOUNDS.position.y,R.BOUNDS.end.y):
		var bed=V.stream(y*2.)
		var width=V.width(y*2.)
		for x in range(R.BOUNDS.position.x,R.BOUNDS.end.x):
			var c=Vector2i(x,y)
			var water=absf(x*2.-bed)-width
			if water<4.4:
				shore[c]=true
				if abs(y*2)>2 and abs(y*2-39)>2:
					blocked[c]=true
					continue
			if water>=4.4 and water<=13.:shore[c]=true
			passable[c]=true
			if x<6 and y> -19:
				# Curved coal beds exposed by the western ridge. The player sees
				# the same fixed survey in the lens and at the construction site.
				var a=Vector2((x+32.+sin(y*.21)*3.+.27*y)/10.,(y-9.)/24.)
				var b=Vector2((x+15.+cos(y*.32)*2.+.11*y)/6.8,(y-26.)/16.)
				var d=minf(a.length(),b.length())
				var grade=clampi(roundi((1.16-d)*90.+sin(.48*x+.32*y)*6.+cos(.74*y-x*.05)*4.),0,100)
				if grade>0:seams[c]=grade

static func size_for(kind:String,rot:int)->Vector2i:
	var dims:Vector2i=R.SPECS[kind][2]
	return Vector2i(dims.y,dims.x) if rot%2 else dims

static func address(kind:String,pt:Vector2i,rot:int)->Vector2i:
	if kind=="station":return R.GATE
	var half=int(R.SPECS[kind][2].y/2)
	return pt+DIRS[rot%4]*(half+1)

static func cells(center:Vector2i,dims:Vector2i)->Array:
	var list=[]
	var corner=center-Vector2i(int(dims.x/2),int(dims.y/2))
	for x in dims.x:
		for y in dims.y:list.append(corner+Vector2i(x,y))
	return list

func structure(id:String,kind:String,point:Vector2i,rot:=0)->Dictionary:
	return {"id":id,"kind":kind,"pos":point,"rot":rot,"door":address(kind,point,rot),
		"priority":2,"lock":0,"enabled":true,"warm":false,"connected":false,"active":false,
		"progress":0,"made":0,"heat":0.,"vouchers":-1,"heat_need":0,"heat_sent":0,"available":0,"seam":pit_grade(point,rot) if kind=="pit" else 0,"built_at":s.time,"evacuating":false}

func location(stock_id:String)->Vector2i:
	return R.STOCKS[stock_id][3]

func index_layout()->void:
	warehouses=count_kind("warehouse")
	init_maps()
	revision+=1
	nav_stamp+=1
	owners.clear()
	unseen.clear()
	doors.clear()
	jobs_on_line.clear()
	for map in [walk,layout]:
		map.clear()
		map.region=R.BOUNDS
		map.update()
		for c in blocked:map.set_point_solid(c,true)
	for id in s.buildings:
		var b=s.buildings[id]
		register_footprint(id,b.kind,b.pos,b.rot,b.door)
	for id in s.stockpiles:
		var pile=s.stockpiles[id]
		if pile.amount<=0:continue
		for c in cells(location(id),Vector2i(3,3)):
			owners[c]=id
			if c in passable and c==location(id):
				walk.set_point_solid(c,true)
				layout.set_point_solid(c,true)
		doors[pile.door]=id
	# Keep a one-tile path out of the local map. No remote building or
	# plot is inserted in this grid.
	for gate in R.EXITS.values():doors[gate]="exit"
	# The concealed parcels have a physical footprint. Clearing the snow
	# cannot make a new pile appear inside an existing home or work order.
	for id in R.STOCKS:
		if id in s.stockpiles:continue
		var marker=R.STOCKS[id][3]
		var route=R.STOCKS[id][5]
		for c in cells(marker,Vector2i(3,3)):
			unseen[c]=route
			if c==marker and c in passable:
				walk.set_point_solid(c,true)
				layout.set_point_solid(c,true)
		unseen[marker+Vector2i.DOWN*2]=route
	for id in s.projects:
		var task=s.projects[id]
		if task.kind in ["pipe","road"]:
			for c in task.path:jobs_on_line[c]=task.kind
		elif task.kind!="repair":
			register_footprint(id,task.kind,task.pos,task.rot,task.door)
	for c in passable:walk.set_point_weight_scale(c,1. if c in s.roads or (c in shore and near_river(c)) else 2.1)
	refresh_links()
	air.update(s.time,s.buildings,nav_stamp)

func register_footprint(id:String,kind:String,pos:Vector2i,rot:int,door:Vector2i):
	for c in cells(pos,size_for(kind,rot)):
		if c not in passable:continue
		owners[c]=id
		walk.set_point_solid(c,true)
		layout.set_point_solid(c,true)
	doors[door]=id

func near_river(c:Vector2i)->bool:
	return absf(c.x*2.-V.stream(c.y*2.))<V.width(c.y*2.)+4.4

func ground(c:Vector2i)->bool:
	return c in passable and not walk.is_point_solid(c)

func tile_near(c:Vector2i,span:=5)->Vector2i:
	if ground(c):return c
	for r in range(1,span+1):
		for k in range(-r,r+1):
			for at in [c+Vector2i(k,r),c+Vector2i(k,-r),c+Vector2i(r,k),c+Vector2i(-r,k)]:
				if ground(at):return at
	return R.NONE

func walking_path(a:Vector2i,b:Vector2i)->Array:
	if not ground(b):return []
	var st=tile_near(a,12)
	if st==R.NONE:return []
	if st==b:return [b]
	return walk.get_id_path(st,b)

var path_cache={}
var route_stamp=-1
func route_from_station(target:Vector2i)->Array:
	if route_stamp!=revision:path_cache.clear();route_stamp=revision
	if not target in path_cache:path_cache[target]=walking_path(R.GATE,target)
	return path_cache[target]

func route_minutes(path:Array)->int:
	var total=.0
	for j in range(1,path.size()):
		var c:Vector2i=path[j]
		var along=(Vector2(c)-Vector2(path[j-1])).normalized()
		total+=c.distance_to(path[j-1])/((1.03 if c in s.roads else .54)*(.82 if s.rough else 1.)*air.delay(c,along))
	return ceili(total)

func as_point(pt:Vector3)->Vector2i:
	return Vector2i(roundi(pt.x/2.),roundi(pt.z/2.))

func missing(cost:Dictionary)->String:
	var lost={}
	for key in cost:
		if cost[key]>s.store[key]:lost[key]=int(cost[key]-s.store[key])
	return "还缺 "+R.bill(lost)+"。" if not lost.is_empty() else ""

func pit_grade(point:Vector2i,rot:int)->int:
	var sum=0
	for p in cells(point,size_for("pit",rot)):sum+=seams.get(p,0)
	return roundi(sum/35.)

func coal_band(value:int)->int:
	if value<12:return 0
	if value<32:return 1
	if value<56:return 2
	if value<76:return 3
	return 4

func vein_word(value:int)->String:
	return ["不宜开采","薄煤层","普通煤层","厚煤层","富煤层"][coal_band(value)]

func plan_build(kind:String,pt:Vector2i,rot:=0)->Dictionary:
	var spec=R.SPECS[kind]
	var pos:Vector2i=s.buildings.ruin.pos if kind=="repair" and s.buildings.has("ruin") else pt
	var door=address(kind,pos,rot)
	var tiles=cells(pos,size_for(kind,rot))
	var why=""
	if kind in ["repair","mill"]:
		if "ruin" not in s.buildings:why="谷里只有这台旧车床。机修厂已经建成。"
		elif s.projects.values().any(func(a):return a.kind in ["mill","repair"]):why="车床已经交给工程队了。取消原工单后才能换厂址。"
	if kind!="repair" and why.is_empty():
		var riverside=false
		for c in tiles:
			if c not in passable or near_river(c) or (c.y< -16 and abs(c.x)<=8) or c.y< -19:
				why="不能建在河床、桥面或铁路上。往平地挪一挪。";break
			if c in unseen:
				why="雪下面还有东西。先在地区图派人去"+A.name_of(unseen[c])+"查清这片地的情况。";break
			if c in owners:
				why="这里有"+title(owners[c])+"。请留出它的位置。";break
			if c in doors:
				why="别堵住出入口。挪开一点给工人留条路。";break
			if c in s.roads or c in s.pipes or c in jobs_on_line:
				why="路或管道从这里经过。换个地方，或先拆掉这段。";break
			if c in shore:riverside=true
		if why=="" and (door in owners or door in doors or door in unseen or not ground(door) or door.y< -20):
			why="门口被挡住了。转个方向，或给工人留出通道。"
		if why=="" and kind=="pump" and not riverside:
			why="汲水站要靠近河岸，靠水的一边离岸不能超过 13 米。"
		if why=="" and not access_after(tiles,door):
			why="这样会封住别处的路。给行人留出一格通道。"
	var cost=price_of(kind)
	if why=="":why=grade(kind)
	var quality=pit_grade(pos,rot) if kind=="pit" else 0
	if why=="" and kind=="pit" and not coal_band(quality):why="井场下的煤层太薄。往西边移，让更多地块落在有颜色的煤层上。"
	var problem=why if why!="" else missing(cost)
	return {"kind":kind,"pos":pos,"door":door,"rot":rot,"path":[],"cost":cost,"labor":spec[4],
		"why":problem,"blocked":why!="","tiles":tiles,"seam":quality,"hot":door in heat_links}

func access_after(tiles:Array,door:Vector2i)->bool:
	# Flood only when a footprint is next to another obstruction.
	var border={}
	var near=false
	for c in tiles:
		for d in DIRS:
			var n=c+d
			if n in tiles:continue
			if not ground(n):near=true
			else:border[n]=true
	if not near:return true
	for c in tiles:layout.set_point_solid(c,true)
	var possible=not layout.get_id_path(R.GATE,door).is_empty()
	if possible:
		for n in border:
			if layout.get_id_path(R.GATE,n).is_empty():
				possible=false;break
	for c in tiles:layout.set_point_solid(c,false)
	return possible

func line_snap(raw:Vector2i,kind:String)->Vector2i:
	if raw in owners and owners[raw] in s.buildings:return s.buildings[owners[raw]].door
	if raw in owners and owners[raw] in s.projects:return s.projects[owners[raw]].door
	if raw in owners and owners[raw] in s.stockpiles:return s.stockpiles[owners[raw]].door
	var best=raw
	var limit=2.25 if kind=="pipe" else 1.5
	for c in doors:
		if kind=="pipe" and not (doors[c] in s.buildings or doors[c] in s.projects):continue
		var distance=c.distance_squared_to(raw)
		if distance<limit:best=c;limit=distance
	return best

func line_plan(kind:String,a:Vector2i,b:Vector2i)->Dictionary:
	var store=s.pipes if kind=="pipe" else s.roads
	var why=""
	var line=[]
	if not ground(a) or not ground(b):why="两端都要落在可通行的地面上。"
	elif a==b:why="请选择另一端。"
	elif a.distance_to(b)>72.:why="这段太长，先修到半路再往下接。"
	else:
		line=layout.get_id_path(a,b)
		if line.is_empty():why="这里走不通。换一个落脚点。"
	var fresh=[]
	for c in line:
		if c in store:continue
		if c in unseen:why="雪下面还有东西。先在地区图派人去"+A.name_of(unseen[c])+"查清这片地的情况。"
		if c in jobs_on_line and jobs_on_line[c]==kind and c!=a and c!=b:why="这段已经在施工。先从工地的两端往外接。"
		fresh.append(c)
	if why=="" and fresh.is_empty():why="这段已经铺好了。"
	var cost={}
	# Charge by the length of new edges, not the number of endpoints.
	var n=0
	for j in range(1,line.size()):
		if not (line[j-1] in store and line[j] in store):n+=1
	if why=="" and n==1 and a in jobs_on_line and b in jobs_on_line:
		for job in s.projects.values():
			if job.kind==kind and a in job.path and b in job.path:
				why="这段已经安排施工了。";break
	if n:
		if kind=="pipe":cost.iron=maxi(1,ceili(n/5.))
		else:cost.timber=maxi(1,ceili(n/4.))
	var door:Vector2i=line[int(line.size()/2)] if line.size() else a
	return {"kind":kind,"pos":door,"door":door,"rot":0,"path":line,"new":fresh,"cost":cost,
		"labor":maxi(30,n*(8 if kind=="pipe" else 6)),"length":n*2,"whole":maxi(0,(line.size()-1)*2),
		"why":why if why!="" else missing(cost),"blocked":why!="","tiles":[],"hot":a in heat_links or b in heat_links}

func refresh_links():
	heat_links.clear()
	var queue=[]
	for id in s.buildings:
		var b=s.buildings[id]
		if b.kind not in R.BOILERS:continue
		heat_links[b.door]=id
		if b.door in s.pipes:queue.append(b.door)
	var head=0
	while head<queue.size():
		var c=queue[head]
		for d in DIRS:
			var n=c+d
			if n in s.pipes and n not in heat_links:
				heat_links[n]=heat_links[c]
				queue.append(n)
		head+=1
	for b in s.buildings.values():
		b.connected=b.door in s.pipes if b.kind in R.BOILERS and b.kind!="station" else b.door in heat_links

func count_kind(kind:String)->int:
	var total=0
	for b in s.buildings.values():
		if b.kind==kind:total+=1
	return total

func known_trail(id:String)->bool:
	if not id in A.SITES:return false
	if id in A.START or id in s.explored:return true
	if id=="south":return not s.explored.is_empty()
	if id=="seventh" and c.get("closed",false):return true
	return A.SITES[id][2] in s.explored or id in c.get("leads",[])

func researched(id:String)->bool:
	return id in c.get("tech",{})

func statute(id:String)->int:
	return c.get("laws",{}).get(id,0)

func milestone(id:String)->bool:
	return c.get("tags",{}).has(id)

func grade(kind:String)->String:
	if kind=="pit" and not "ridge" in s.explored:return "先从西山旧道带回煤层图。"
	if kind!="warehouse" and kind in R.INDUSTRY+R.REGION and not s.complete:return "先安顿居民，让机修厂交出第一箱零件。"
	if kind in R.REQUIRE and not researched(R.REQUIRE[kind]):return "先在技术室试制通过「"+D.TECH[R.REQUIRE[kind]][0]+"」。"
	if kind=="office" and s.explored.is_empty():return "先派考察队走出回风镇。"
	return ""

func price_of(kind:String)->Dictionary:
	var cost=R.SPECS[kind][3].duplicate()
	if kind=="geo" and milestone("monitor"):cost.parts=int(cost.parts/2)
	return cost

func title(id:String)->String:
	if id in s.stockpiles:return R.STOCKS[id][0]
	if id in s.buildings:return R.SPECS[s.buildings[id].kind][0]
	if id in s.projects:return R.SPECS[s.projects[id].kind][0]
	if id in A.SITES:return A.name_of(id)
	if id in s.zones:return s.zones[id].name
	return "北站"

func entry(id:String)->Vector2i:
	if id in s.buildings:return s.buildings[id].door
	if id in s.projects:return s.projects[id].door
	if id in s.stockpiles:return s.stockpiles[id].door
	if id in A.SITES:return R.EXITS[A.station(id)]
	return R.GATE

func headline(text:String,place:="",focus:=false):
	s.journal.push_front([s.time,text,place])
	if s.journal.size()>90:s.journal.pop_back()
	changes.append(["news",text,place,focus])

func pay(cost:Dictionary,label:String):
	for k in cost:add(k,-int(cost[k]),label)

func capacity(key:String)->int:
	return R.BASE_CAP[key]+warehouses*R.EXTRA_CAP[key]

func winter_stock(key:String)->int:
	return c.get("flags",{}).get("winter_grain",0) if key=="food" else 0

func occupied_storage(key:String)->int:
	return s.store[key]+winter_stock(key)

func room_for(key:String)->int:
	return maxi(0,capacity(key)-occupied_storage(key))

func seal_for_the_pass(quantity:int):
	# Anything without shelf space stays on the platform under its seal.
	var received=mini(quantity,room_for("food"))
	if received:
		book_change("food",received,"应急粮到站")
		book_change("food",-received,"封山留粮")
		c.flags.winter_grain=received
	if quantity>received:
		s.waiting.append({"time":s.time,"item":"food","left":quantity-received,"label":"封山留粮","sealed":true})

func open_for_the_pass(early:=false)->int:
	var ready=winter_stock("food")
	var waiting=0
	for row in s.waiting:
		if row.get("sealed",false):
			waiting+=row.left
			row.sealed=false
			row.label="应急粮补卸"
	if ready+waiting==0:return 0
	c.flags.erase("winter_grain")
	if ready:book_change("food",ready,"应急粮开仓")
	unload("food")
	var reason="日常口粮见底了，提前开仓。" if early else "山口封了，北站剪开了封条。"
	headline(reason+"仓里的 %d 份应急粮已可领用。"%ready+("站台上还有 %d 份，库位一空就补进来。"%waiting if waiting else ""),"station",true)
	return ready+waiting

func stock_after(key:String,taken:int)->int:
	# Mirror add(-n) and unload(): a sealed consignment occupies warehouse
	# space but never replaces the supplies a resident may use today.
	var ready=maxi(0,s.store[key]-taken)
	if taken<=0:return ready
	var space=maxi(0,capacity(key)-winter_stock(key)-ready)
	for cargo in s.waiting:
		if cargo.item!=key:continue
		var n=mini(cargo.left,space)
		space-=n
		if not cargo.get("sealed",false):ready+=n
		if not space:break
	return ready

func pending_for(key:String)->int:
	var amount=0
	for cargo in s.waiting:
		if cargo.item==key:amount+=cargo.left
	return amount

func warehouse_issue()->String:
	var excess={}
	for item in R.ASSETS:
		var overflow=R.EXTRA_CAP[item]-room_for(item)
		if overflow>0:excess[item]=overflow
	if excess.size():return "拆完后将有 "+R.bill(excess)+" 没地方存。先用掉这批物资，或在别处建好新仓库。"
	return ""

func book_change(key:String,n:int,label:String):
	if not n:return
	s.store[key]+=n
	var book=s.book[key]
	book[label]=book.get(label,0)+n
	if n>0:s.gathered[key]+=n

func unload(key:=""):
	if s.waiting.is_empty():return
	var keep=[]
	for cargo in s.waiting:
		if not key or cargo.item==key:
			var amount=mini(cargo.left,room_for(cargo.item))
			book_change(cargo.item,amount,cargo.label)
			if cargo.get("sealed",false) and amount>0:
				book_change("food",-amount,"拨入封山储备")
				c.flags.winter_grain=winter_stock("food")+amount
			cargo.left-=amount
		if cargo.left>0:keep.append(cargo)
	s.waiting=keep

func add(key:String,n:int,label:String)->int:
	if not n:return 0
	var accepted=clampi(n,-int(s.store[key]),room_for(key))
	book_change(key,accepted,label)
	if n>accepted:
		var first=not pending_for(key)
		s.waiting.append({"time":s.time,"item":key,"left":n-accepted,"label":label})
		if first:headline(R.NAMES[key]+"的库位满了。还有 "+R.amount(key,n-accepted)+" 在北站等卸货。腾出位置或建仓库后，工人会把货搬进去。","station",true)
	elif accepted<0 and not s.waiting.is_empty():unload(key)
	return accepted

func receive(loads:Dictionary,label:String)->String:
	var accepted={}
	var waiting={}
	for k in loads:
		var quantity=add(k,loads[k],label)
		if quantity>0:accepted[k]=quantity
		if loads[k]>quantity:waiting[k]=loads[k]-quantity
	var note="北站收到 "+R.bill(accepted)+"，已入库。" if accepted else ""
	if waiting:note+="仓库已满，另有 "+R.bill(waiting)+" 在站台等卸货。"
	return note

func new_id(prefix:String)->String:
	s.serial+=1
	return prefix+str(s.serial)

# A street order is a preview. Only explicit confirmation can reserve materials.
const STREET_KINDS=["house","dorm","glass","ward","heater","plant","geo","exchanger"]
const ROW_KINDS=["house","dorm","glass","warehouse","lab","pump","reuse","pit"]
func street_points(kind:String,origin:Vector2i,to:Vector2i,rot:int)->Array:
	if origin==R.NONE or kind not in ROW_KINDS:return [to]
	var dims=size_for(kind,rot)
	var d=to-origin
	var along_x=absi(d.x)>=absi(d.y)
	var length=absi(d.x if along_x else d.y)
	var width=(dims.x if along_x else dims.y)+1
	var step=Vector2i(signi(d.x),0) if along_x else Vector2i(0,signi(d.y))
	var pts=[]
	for i in range(1+mini(11,roundi(float(length)/width))):pts.append(origin+step*width*i)
	return pts

func future_mains()->Dictionary:
	# A pipe in a work order does not supply heat until it is finished.
	# It can still be used as the common endpoint of a second branch.
	var mains=heat_links.duplicate()
	var pipe_cells=s.pipes.duplicate()
	for j in s.projects.values():
		if j.kind=="pipe" and j.enabled:
			for t in j.path:pipe_cells[t]=true
	var queue=mains.keys()
	var i=0
	while i<queue.size():
		var cur=queue[i]
		i+=1
		if cur not in pipe_cells:continue
		for d in DIRS:
			var t=cur+d
			if t in pipe_cells and t not in mains:
				mains[t]=true
				queue.append(t)
	return mains

func heating_branch(start:Vector2i,mains:Dictionary,occupied:Dictionary)->Dictionary:
	if start in mains:return {}
	# Find the nearest reachable connection, going around every proposed foundation.
	var queue=[start]
	var via={start:R.NONE}
	var head=0
	var found=R.NONE
	while head<queue.size():
		var at=queue[head]
		head+=1
		if at in mains:
			found=at
			break
		for d in DIRS:
			var to=at+d
			if to in via or to in occupied or to in unseen or not ground(to):continue
			if to.distance_squared_to(start)>5184:continue
			if jobs_on_line.get(to,"")=="pipe" and to not in mains:continue
			via[to]=at
			queue.append(to)
	if found==R.NONE:return {"why":"这段无法直接接通。先往这里铺一段主管，或改为只建房。"}
	var path=[]
	var fresh=[]
	var n=0
	while found!=R.NONE:
		var prev=via[found]
		if prev!=R.NONE and (found not in s.pipes or prev not in s.pipes):n+=1
		path.append(found)
		if found not in s.pipes and found not in mains:fresh.append(found)
		mains[found]=true
		found=prev
	if not n:return {}
	var door=path[int(path.size()/2)]
	return {"kind":"pipe","pos":door,"door":door,"rot":0,"path":path,"new":fresh,
		"cost":{"iron":ceili(n/5.)},"labor":maxi(30,n*8),"length":n*2,"whole":(path.size()-1)*2,
		"why":"","blocked":false,"tiles":[],"hot":true}

func street_plan(kind:String,points:Array,rot:int,connect:bool)->Dictionary:
	var works=[]
	var cells_taken={}
	var frontage={}
	var endpoints=[]
	var problem=""
	var first={}
	if kind=="pipe":
		# Preview all the existing doors. The player may still pick a single branch.
		for b in s.buildings.values()+s.projects.values():
			if b.kind in ["house","dorm","glass","ward"] and b.enabled:endpoints.append(b.door)
		first={"kind":"pipe","door":R.GATE,"pos":R.GATE,"path":[],"hot":true,"rot":0}
	else:
		for p in points:
			var b=plan_build(kind,p,rot)
			if first.is_empty():first=b.duplicate()
			works.append(b)
			if b.blocked and not problem:
				problem=("第 %d 处："%works.size() if points.size()>1 else "")+b.why
			for t in b.tiles:
				if t in frontage or t in cells_taken:problem="有两处靠得太近，给房门留一格空地。"
				cells_taken[t]=true
			if b.door in cells_taken or b.door in frontage:problem="房门被挡住了。把这一排转个方向。"
			frontage[b.door]=true
			if connect and kind in STREET_KINDS:endpoints.append(b.door)
		if works.size()>1 and not problem and not access_after(cells_taken.keys(),first.door):
			problem="整排建在这里会堵住通道。少盖一间，或换一块地。"
	var meters=0
	var branches=0
	if endpoints.size() and not problem:
		var mains=future_mains()
		# Connect the closest door first. Later doors share its trunk.
		while not endpoints.is_empty():
			var best=0
			var distance=INF
			for i in endpoints.size():
				for source in mains:
					var ds=endpoints[i].distance_squared_to(source)
					if ds<distance:
						best=i
						distance=ds
			var branch=heating_branch(endpoints.pop_at(best),mains,cells_taken)
			if branch.is_empty():continue
			if branch.why:
				problem=branch.why
				break
			# Cut the complete order from ten-metre steel lengths. Charge each
			# job only the new lengths it uses, so cancelled work refunds
			# no more than the steel originally set aside.
			var extra=ceili((meters+branch.length)/10.)-ceili(meters/10.)
			branch.cost={"iron":extra} if extra>0 else {}
			works.append(branch)
			meters+=branch.length
			branches+=1
	if kind=="pipe" and not problem and not branches:problem="所有用热的门口都已接管或排好了工单。"
	var total={}
	for b in works:
		for key in b.cost:total[key]=total.get(key,0)+b.cost[key]
	first.cost=total
	first.works=works
	first.branches=branches
	first.length=meters
	first.count=points.size()
	first.blocked=problem!=""
	first.why=problem if problem else missing(total)
	return first

