extends RefCounted
## The same blocked cells, river bridges, station platforms and doorways
## are used by the simulation, the road survey and the animated workers.
const Street=preload("res://world/people/street.gd")
const V=preload("res://world/valley.gd")
const P=preload("res://data/places.gd")
const DECK=2.0
# The grid carries travel weights. Twelve units make one game minute.
const UNITS_PER_MINUTE=12.0
const DOORS={"signal":[0,-76],"store":[-36,-34],"works":[-12,-8]}
var streets
var built={}
var cache={}
var surface_key=""
var revision=-1

func sync(town:Dictionary):
	var version=town.get("paved",0)
	var signature=town.get("network","")
	if streets!=null and version==revision and signature==surface_key:return
	# Restoring an earlier save must also restore the old travel weights.
	streets=Street.new(null)
	revision=version
	surface_key=signature
	built.clear()
	cache.clear()
	var grid=streets.roads
	var region=grid.region
	for z in range(region.position.y,region.end.y):
		for x in range(region.position.x,region.end.x):
			var p=Vector2i(x,z)
			var weight=grid.get_point_weight_scale(p)
			grid.set_point_weight_scale(p,4.0 if weight<1.1 else 5.4 if weight<3. else 7.)
	for road in town.links:
		for v in road.cells:
			var p=Vector2i(v)
			built[p]=true
			grid.set_point_weight_scale(p,DECK)

func near(p:Vector2i)->Vector2i:
	return streets.nearest(p)

func door(address:String)->Vector2i:
	if address.begins_with("site_"):
		var n=int(address.trim_prefix("site_"))
		if n>=0 and n<V.SITES.size():
			var site=V.SITES[n]
			return near(Vector2i(site[0],site[1]+(7 if site[1]<64 else -7)))
	var a=Street.SITE_GATE.get(address,DOORS.get(address,[]))
	if not a.is_empty():return near(Vector2i(a[0],a[1]))
	var location=P.loc(address)
	return near(Vector2i(roundi(location.x),roundi(location.z)+7))

func walk(a:Vector2i,b:Vector2i)->Dictionary:
	var k=Vector4i(a.x,a.y,b.x,b.y)
	if cache.has(k):return cache[k]
	if not streets.valid(a) or not streets.valid(b):return {}
	var points=streets.roads.get_point_path(a,b,false)
	if points.is_empty():return {}
	var times=PackedFloat64Array([0.])
	var distance=.0
	var minutes=.0
	var fresh=.0
	for j in range(1,points.size()):
		var p=Vector2i(points[j])
		var d=points[j].distance_to(points[j-1])
		distance+=d
		var cost=streets.roads.get_point_weight_scale(p)
		minutes+=d*cost
		if not built.has(p) or not built.has(Vector2i(points[j-1])):fresh+=d
		times.append(minutes/UNITS_PER_MINUTE)
	var result={"cells":points,"offsets":times,"minutes":ceili(times[-1]),"length":roundi(distance),"new_m":ceili(fresh),"direct":ceili(distance*DECK/UNITS_PER_MINUTE)}
	if cache.size()>=400:cache.clear()
	cache[k]=result
	return result

static func position(track:Dictionary,age:float)->Vector2:
	var p:PackedVector2Array=track.cells
	var times:PackedFloat64Array=track.offsets
	if age<=.0 or p.size()==1:return p[0]
	if age>=times[-1]:return p[-1]
	var n=clampi(times.bsearch(age),1,times.size()-1)
	return p[n-1].lerp(p[n],clampf((age-times[n-1])/maxf(.000001,times[n]-times[n-1]),0.,1.))

static func work_front(task:Dictionary)->Array:
	var cells=task.cells
	var index=clampf((1.-float(task.remain)/task.minutes)*(cells.size()-1),0.,cells.size()-1.)
	var step=mini(cells.size()-2,floori(index))
	var dir=cells[step].direction_to(cells[step+1])
	return [cells[step].lerp(cells[step+1],index-step),dir]

func overlaps(a:PackedVector2Array,b:PackedVector2Array)->bool:
	var steps={}
	for j in range(1,a.size()):
		if built.has(Vector2i(a[j])) and built.has(Vector2i(a[j-1])):continue
		steps[key(Vector2i(a[j-1]),Vector2i(a[j]))]=true
		steps[key(Vector2i(a[j]),Vector2i(a[j-1]))]=true
	for j in range(1,b.size()):
		if steps.has(key(Vector2i(b[j-1]),Vector2i(b[j]))):return true
	return false

static func key(a:Vector2i,b:Vector2i)->String:
	return "%d,%d,%d,%d"%[a.x,a.y,b.x,b.y]

func survey(code:String)->Dictionary:
	var coords=code.split(",")
	if coords.size()!=4:return {"why":"请先在地图上标出道路两端。"}
	for v in coords:
		if not v.is_valid_int():return {"why":"请重新标出起点和终点。"}
	var a=Vector2i(int(coords[0]),int(coords[1]))
	var b=Vector2i(int(coords[2]),int(coords[3]))
	if not streets.valid(a) or not streets.valid(b):return {"why":"此处有建筑或河道，请在空地上选点。"}
	var track=walk(a,b)
	if track.is_empty():return {"why":"两端没有能通行的桥或道口，请另选一处。"}
	if track.length<3:return {"why":"两端至少相隔 3 米。"}
	if track.new_m<1:return {"why":"这段路已铺好。"}
	var duration=60+track.new_m*3
	return {"why":"","id":"road","title":"铺设木板路","where":"road","site":-1,"plant":false,
		"zone":-1,"cells":track.cells,"length":track.length,"metres":track.new_m,"start":a,"finish":b,
		"minutes":duration,"remain":duration,"duration":ceili(duration/720.),"left":ceili(duration/720.),
		"was":track.minutes,"will":track.direct,"cost":{"steel":ceili(track.new_m/25.),"parts":0}}
