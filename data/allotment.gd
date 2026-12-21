extends RefCounted
## Admission in the Seventh City. A berth, room to supply it and permission
## to board are three different things. The model below issues no permits.
const CURRENT=520
const PER_PERSON=5
const SHARED=120
const RETURNING=15
const BEDS=600
const KITCHEN=600
const VENTILATION=620
const HEAT=650

static func read(moved:int,shared:bool,expanded:bool,released:=0,filter_running:=false)->Dictionary:
	# The small filter only bridges the time to expansion. Never count its
	# flow twice or keep subtracting the surrendered units after that date.
	var daily=3050 if expanded else 2600+(RETURNING if filter_running else 0)
	var surrendered=SHARED-clampi(released,0,SHARED) if shared and not expanded else 0
	var normal=int((daily+surrendered)/PER_PERSON)
	var count=CURRENT+moved
	var cap=mini(BEDS,mini(HEAT,mini(normal,mini(VENTILATION,KITCHEN))))
	return {"water":normal,"daily":daily,"volunteers":surrendered,"cap":cap,"now":count,
		"free":maxi(0,cap-count),"gap":maxi(0,count-cap),"used":count*PER_PERSON-surrendered}
