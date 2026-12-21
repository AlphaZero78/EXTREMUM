extends RefCounted
## ID, name, X, Z, picking width, depth, height, map category.
# Parked freight vehicles are real obstructions in the street graph.
const PARKING=[[-82,-25.86,0.],[-58.24,-26.41,0.],[37.61,-28.5,0.],[68.34,34.96,PI],[20.87,4.04,PI],[-58,-4.58,PI],[-102.,16.,0.]]
const PLACES = {
	"north":["回风北站",0,-48,48,12,8,"rail"],
	"signal":["北站调度楼",0,-69,38,10,14,"rail"],
	"coal":["西口煤场",-77,-34,25,16,9,"coal"],
	"mill":["机修总厂",-36,-22,19,13,11,"industry"],
	"grid":["旧变电房",-11,-15,18,10,9,"power"],
	"pump":["河东泵房",32,-13,15,14,9,"water"],
	"boiler":["一号锅炉房",-34,13,22,18,17,"heat"],
	"pipe":["西街旧支管",-48,8,4,9,5,"heat"],
	"west":["西口街",-64,9,38,47,11,"houses"],
	"old":["老城街",4,30,54,13,11,"houses"],
	"east":["河滩街",77,12,38,52,14,"houses"],
	"house":["老镇长的暖房",-10,12,9,8,7,"houses"],
	"hall":["公议厅",10,11,12,11,12,"council"],
	"clinic":["镇立诊所",22,11,11,10,9,"health"],
	"school":["山谷学校",16,50,19,11,11,"school"],
	"farm":["向阳农站",83,49,33,11,7,"food"],
	"store":["粮食总仓",-34,-40,20,9,11,"food"],
	"lab":["工务试验所",14,-12,16,11,11,"research"],
	"gate":["西山口",-98,-56,24,10,11,"world"]
}
const BLOCKS={
	"west":[[-80,-12],[-63,-12],[-45,-11],[-80,10],[-60,12],[-80,30],[-62,30],[-44,30]],
	"old":[[-28,31],[-10,31],[9,31],[24,31],[-7,-82],[10,-82],[27,-82],[-27,-83]],
	"east":[[67,-13],[86,-13],[68,8],[86,8],[67,29],[86,29],[103,86],[82,86]]
}
static func loc(id: String) -> Vector3:
	if not PLACES.has(id): return Vector3.ZERO
	var f=PLACES[id]
	return Vector3(f[1],0,f[2])
static func title(id: String) -> String:
	return PLACES.get(id,[id])[0]
