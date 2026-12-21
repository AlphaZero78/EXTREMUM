extends RefCounted
const V=preload("res://world/valley.gd")
const NAMES=["西口街","老城街","河滩街"]
const COLORS=[Color("f1b576"),Color("a8d8c8"),Color("87b8dd")]
const TAPS=[Vector2(-65,4),Vector2(-4,4),Vector2(68,-7)]
const HEAT={
	"dorm":8,"clinic":6,"lab":6,"embassy":5,"farm":0,"mill":3,
	"foundry":5,"water":2,"pit":1,"grain":1,"yard":1,"geo":0,"exchanger":0,"plant":0
}
const MAINS=[-89.,-71.,-53.,-19.,0.,28.,58.,76.,96.]

static func district(index:int) -> int:
	if index<0 or index>=V.SITES.size():return 1
	var x=V.SITES[index][0]
	return 0 if x< -31 else 2 if x>46 else 1

static func nearest_main(x:float) -> float:
	var best=0.
	for p in MAINS:
		if abs(p-x)<abs(best-x): best=p
	return best

static func route(index:int,zone:int) -> Array:
	var p=V.SITES[index]
	var spine=nearest_main(float(p[0]))
	var source=TAPS[zone]
	var mark=1 if spine>=p[0] else -1
	var a=Vector2(p[0]+5.9*mark,p[1])
	var b=Vector2(spine,p[1])
	var c=Vector2(spine,0.)
	var d=Vector2(source.x,0.)
	var total=a.distance_to(b)+b.distance_to(c)+c.distance_to(d)+d.distance_to(source)
	return [a,b,c,d,source,ceili(total)]

static func estimate(index:int,id:String,zone:int) -> Dictionary:
	var chosen=zone if zone in [0,1,2] else district(index)
	var path=route(index,chosen)
	var metres=path.back()
	var burden=HEAT.get(id,2)
	var loss=0 if burden==0 else ceili(metres/42.0)
	var extra=maxi(0,ceili((metres-72.)/26.))
	return {"zone":chosen,"m":metres,"load":burden+loss,"extra":extra,"length":metres,"entry":path[0],"turn":path[1],"via":path}
