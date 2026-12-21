extends RefCounted
## Meteorological angles name the place the air comes FROM. The horizontal
## velocity vector, smoke, snow and arrows all point downwind (+Z is south).
const NAMES=["北","东北","东","东南","南","西南","西","西北"]
const STEPS=[Vector2i(0,1),Vector2i(-1,1),Vector2i(-1,0),Vector2i(-1,-1),Vector2i(0,-1),Vector2i(1,-1),Vector2i(1,0),Vector2i(1,1)]

static func downwind(bearing:int)->Vector2:
	return Vector2(STEPS[posmod(bearing,8)]).normalized()

static func compass(v:Vector2)->String:
	return NAMES[posmod(roundi(atan2(v.x,-v.y)*4./PI),8)]

static func speed(storm:float)->float:
	return 3.15+15.35*storm+4.5*storm*storm

static func exposure(bearing:int,district:int,walls:int)->float:
	return 1.0+0.046*sin((bearing+district*2.8)*PI*0.25)-0.023*mini(3,walls)

static func delivered(hot:Dictionary,lesson:bool)->Vector3:
	if lesson:return Vector3(float(hot.received)/maxi(1,hot.demand),0.,0.)
	var values=Vector3.ZERO
	for i in 3:
		values[i]=float(hot.received[i])/hot.need[i] if hot.need[i]>0 else 0.
	return values

static func scale_for(mode:String,temp:float,speed_ms:float)->Vector2:
	match mode:
		"wind":return Vector2(0,maxf(4.,ceilf(1.42*speed_ms/4.)*4.))
		"temp":return Vector2(temp-6.,temp+6.)
		_:return Vector2(0.,1.)
