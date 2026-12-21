extends RefCounted
## Coordinates in town metres. The lens is outside steps, utility racks,
## boarding furniture and roof projections. Heading pairs are (X, Z).
const V=preload("res://world/valley.gd")
const P=preload("res://data/places.gd")
const VIEWS={
	"north":[Vector3(13.23,2.39,-47.45),Vector3(8.54,2.069,-47.43),31.7],
	"house":[Vector3(-6.10,1.51,20.69),Vector3(-10.11,1.11,17.19),32.5],
	"pump":[Vector3(31.48,1.52,-.88),Vector3(31.92,1.01,-5.10),34.5],
	"boiler":[Vector3(-35.10,1.55,27.74),Vector3(-36.54,1.04,23.68),36.6],
	"hall":[Vector3(4.73,1.52,22.83),Vector3(7.27,.99,18.46),33.6],
	"school":[Vector3(12.84,1.51,60.96),Vector3(15.25,.99,56.97),32.9],
	"mill":[Vector3(-30.27,1.42,-8.16),Vector3(-31.33,1.02,-12.36),34.5]
}
## A pair of walkers is offset on each path. Station staff use a protected
## lane on the platform. Site crews use the service lanes, never a straight
## line through apartment blocks or across the river bed.
const ROADS_X=[-89,-71,-53,-19,0,28,76,96]
const ROADS_Z=[-41,-23,0,21,39,57,77]
const PAIRS=[
	[[-1,-36],[-20,14]], [[-12,18],[29,-5]], [[-3,-29],[12,19]],
	[[-73,-21],[-25,-19]], [[-69,20],[-30,22]], [[-18,23],[-14,37]],
	[[8,18],[21,55]], [[25,19],[33,-3]], [[29,19],[72,3]],
	[[-22,19],[22,18]], [[-39,-15],[-68,-25]], [[-34,23],[-70,23]],
	[[13,55],[61,40]], [[73,2],[94,19]], [[21,18],[72,37]],
	[[-45,21],[-75,39]], [[-3,-36],[23,18]], [[20,55],[32,36]],
	[[21,18],[30,-5]], [[-29,21],[-18,3]], [[-10,18],[-1,-25]],
	[[-19,-23],[-13,18]], [[9,19],[-17,23]], [[31,-5],[66,1]]
]
const SITE_GATE={"grid":[-12,-8],"north":[-1,-36],"boiler":[-33,24],"house":[-10,18],"pump":[32,-4],"pipe":[-49,3],"school":[15,56],"west":[-69,20],"old":[-4,22],"east":[76,18],"mill":[-34,-10],"coal":[-67,-22],"hall":[10,18],"clinic":[22,18],"lab":[17,-5],"farm":[81,40],"gate":[-93,-41]}
const PLOTS_CLEARANCE=Vector2i(7,6)
var roads=AStarGrid2D.new()
var terrain
var grid_start=-159.
var grid_step=1.69
var heights={}

func _init(tile):
	terrain=tile
	if tile:
		var axes=terrain.field_coords()
		for j in range(1,axes.size()-1):
			if axes[j]>-139.:
				grid_start=axes[j]
				grid_step=axes[j+1]-axes[j]
				break
	roads.region=Rect2i(-106,-85,215,169)
	roads.cell_size=Vector2.ONE
	roads.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	roads.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	roads.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	roads.update()
	roads.fill_weight_scale_region(roads.region,2.2)
	# Keep a path on each bank and allow river crossings only on the deck.
	for z in range(-85,84):
		if absi(z)<=2 or absi(z-39)<=2:continue
		var x=roundi(V.stream(z))
		var half=ceili(V.width(z)+2.)
		roads.fill_solid_region(Rect2i(x-half,z,half*2+1,1),true)
	for x in ROADS_X:
		for s in [-1,1]:roads.fill_weight_scale_region(Rect2i(x+s*2,-80,1,160),1.0)
	for z in ROADS_Z:
		for s in [-1,1]:roads.fill_weight_scale_region(Rect2i(-106,z+s*2,215,1),1.0)
	# Higher cost for the motor lanes down the middle.
	for z in [-1,0,1,38,39,40,-41,-40,-39,-38]:roads.fill_weight_scale_region(Rect2i(-106,z,215,1),4.7)
	for key in P.PLACES:
		if key in ["west","old","east","pipe","gate"]:continue
		var a=P.PLACES[key]
		var size=Vector2i(floori(a[3]*.5),floori(a[4]*.5))
		block_region(a[1],a[2],size)
	for district in P.BLOCKS.values():
		for block in district:block_region(block[0],block[1],Vector2i(6,5))
	for site in V.SITES:block_region(site[0],site[1],PLOTS_CLEARANCE)
	# A journey, delivery or new road must never cross a parked lorry.
	for site in P.PARKING:
		for z in range(ceili(site[1]-1.86),floori(site[1]+1.86)+1):
			for x in range(ceili(site[0]-3.84),floori(site[0]+3.84)+1):
				block_region(x,z,Vector2i.ZERO)
	# Columns are narrower than a street but a visible exception when
	# workers cut a diagonal corner at the side of the heat main.
	for column in preload("res://world/pipe_layout.gd").supports(false):
		var p=Vector2i(column.round())
		if Vector2(p).distance_to(column)<.64:block_region(p.x,p.y,Vector2i.ZERO)
	# The bench in the yard and the pipe rack occupy the old shop gate.
	block_region(-31,-14,Vector2i(1,0))
	block_region(-34,-15,Vector2i(1,1))
	for p in [[-85,2],[-70,23],[-18,-3],[-27,-7],[13,5],[33,14],[-16,10],[26,41],[-49,-28],[85,23],[76,-23],[-61,19],[31,-28],[-38,2],[-19,36]]:
		block_region(p[0],p[1],Vector2i(2,2))
	for point in [[3,18],[31,-3],[26,42],[-49,3],[39,-3],[31,-5],[33,-5],[-37,24],[-36,24],[-32,-12],[-31,-12],[-10,18],[-11,17],[8,19],[6,18],[15,57],[16,57]]:
		block_region(point[0],point[1],Vector2i(1,1))
	for x in [-90,-74,-55,-21,-1,17,31,72,92]:
		for z in [3,42]:block_region(x,z,Vector2i(0,0))
	for z in [-33,-21,-9,13,31,48,62]:block_region(3,z,Vector2i.ZERO)
	# Station, freight lockers, four small shelters and the railway itself.
	block_region(0,-47,Vector2i(29,5))
	block_region(0,-39,Vector2i(11,2))
	for x in [-16,16]:block_region(x,-38,Vector2i(4,2))
	roads.fill_solid_region(Rect2i(-106,-62,215,12),true)
	# Service crossings at the far mine end and near the riverside.
	for x in [-60,38]:
		roads.fill_solid_region(Rect2i(x,-62,3,12),false)
		roads.fill_weight_scale_region(Rect2i(x,-62,3,12),3.7)

func block_region(x:int,z:int,radius:Vector2i):
	var box=Rect2i(Vector2i(x,z)-radius,2*radius+Vector2i.ONE)
	if roads.region.intersects(box):roads.fill_solid_region(box.intersection(roads.region),true)

func valid(p:Vector2i) -> bool:
	return roads.region.has_point(p) and not roads.is_point_solid(p)

func nearest(p:Vector2i) -> Vector2i:
	if valid(p):return p
	for radius in range(1,18):
		for offset in range(-radius,radius+1):
			for delta in [Vector2i(radius,offset),Vector2i(-radius,offset),Vector2i(offset,radius),Vector2i(offset,-radius)]:
				if valid(p+delta):return p+delta
	return Vector2i.ZERO

func _corner(cell:Vector2i) -> float:
	if not heights.has(cell):heights[cell]=terrain.y_at(grid_start+cell.x*grid_step,grid_start+cell.y*grid_step)
	return heights[cell]

func floor_at(x:float,z:float) -> float:
	if not terrain:return 0.
	var coord=(Vector2(x,z)-Vector2.ONE*grid_start)/grid_step
	var cell=Vector2i(coord.floor())
	var frac=coord-Vector2(cell)
	var a=_corner(cell+Vector2i.RIGHT)
	var b=_corner(cell+Vector2i.DOWN)
	var y=.0
	if frac.x+frac.y<=1.:
		y=_corner(cell)*(1.-frac.x-frac.y)+a*frac.x+b*frac.y
	else:
		y=_corner(cell+Vector2i.ONE)*(frac.x+frac.y-1.)+a*(1.-frac.y)+b*(1.-frac.x)
	if absf(x)<=28.4 and z>=-51.75 and z<=-42.26:y=1.006
	if (absf(z)<3.7 or absf(z-39)<3.2) and absf(x-V.stream(z))<=15.82:y=maxf(.12,y)
	if absf(z+56.5)<4.7:y=maxf(y,.36)
	return y+.002

func lane(points,offset:float=.0) -> Dictionary:
	var path=PackedVector2Array()
	var distances=PackedFloat32Array()
	var length=.0
	for i in points.size():
		var p=Vector2(points[i])
		var next=Vector2(points[mini(points.size()-1,i+1)])
		var prev=Vector2(points[maxi(0,i-1)])
		var n=(next-prev).normalized()
		p+=Vector2(n.y,-n.x)*offset
		if path.size()>0:
			var step=path[-1].distance_to(p)
			if step<.02:continue
			length+=step
			distances.append(length)
		path.append(p)
	return {"track":path,"distances":distances,"length":length}

func route(first:Vector2i,last:Vector2i,offset:float=.0) -> Dictionary:
	var a=nearest(first)
	var z=nearest(last)
	var raw=roads.get_point_path(a,z,true)
	if raw.size()<2:return lane([Vector2(a),Vector2(a)+Vector2.RIGHT*.11])
	var path=PackedVector2Array([raw[0]])
	for i in range(1,raw.size()-1):
		var dir=(raw[i]-raw[i-1]).normalized()
		var next=(raw[i+1]-raw[i]).normalized()
		if dir.distance_to(next)<.01:continue
		path.append(raw[i]-dir*.27)
		path.append(raw[i]+next*.27)
	path.append(raw[-1])
	return lane(path,offset)

func worksite(key:String,worker:int) -> Dictionary:
	var start=Vector2i(-26,-19)
	var finish=Vector2i(-26,-13)
	if key.begins_with("site_"):
		var mark=V.SITES[int(key.trim_prefix("site_"))]
		finish=Vector2i(mark[0],mark[1]+7)
	elif SITE_GATE.has(key):
		var end=SITE_GATE[key]
		finish=Vector2i(end[0],end[1])
	return route(start,finish,.35*float(worker-1))

func homeward(index:int) -> Dictionary:
	var pair=PAIRS[index%PAIRS.size()]
	var a=pair[0]
	var b=pair[1]
	return route(Vector2i(a[0],a[1]),Vector2i(b[0],b[1]),-.21 if index%2 else .21)

func at(track:Dictionary,distance:float) -> Vector2:
	var p:PackedVector2Array=track.track
	var segments:PackedFloat32Array=track.distances
	var offset=clampf(distance,0.,track.length)
	var which=mini(segments.bsearch(offset),segments.size()-1)
	var start=.0 if which==0 else segments[which-1]
	return p[which].lerp(p[which+1],clampf((offset-start)/maxf(.001,segments[which]-start),0.,1.))
