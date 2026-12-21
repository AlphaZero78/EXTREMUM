extends RefCounted
## Centre lines shared by the elevated pipe meshes and the street map.
const PATHS=[
	[[-32,10],[-23,10],[-23,4],[-4,4],[-4,-4],[27,-4],[27,-10],[34,-10]],
	[[-23,6],[-23,-30],[-36,-30]],
	[[-4,4],[-4,23],[19,23]],
	[[27,-4],[32,-4],[32,-7],[59.3,-7],[59.3,17.9],[84.,17.9]],
	[[-41,12],[-48,12],[-48,4],[-71.4,4],[-71.4,18],[-79,18]],
	[[-71.4,4],[-71.4,-20],[-78,-20]]
]
const BYPASS=[[-41,11],[-43,11],[-43,1],[-69.3,1],[-69.3,16.65],[-78.6,16.65]]
const RACK_WIDTH=2.42

static func supports(with_bypass:bool)->PackedVector2Array:
	var result=PackedVector2Array()
	var pipes=PATHS.duplicate()
	if with_bypass:pipes.append(BYPASS)
	for path in pipes:
		for i in range(1,path.size()):
			var a=Vector2(path[i-1][0],path[i-1][1])
			var b=Vector2(path[i][0],path[i][1])
			var count=ceili(a.distance_to(b)/6.)
			var across=a.direction_to(b).orthogonal()*RACK_WIDTH*.5
			for k in count:
				var p=a.lerp(b,float(k)/count)
				result.append(p+across)
				result.append(p-across)
	# Telegraph poles and lamp feet along the same walks.
	for x in [-90,-74,-55,-21,-1,17,31,72,92]:
		for z in [2.6,41.66]:result.append(Vector2(x,z))
	for z in [-33,-21,-9,13,31,48,62]:result.append(Vector2(2.78,z))
	result.append(Vector2(30.58,-2.89))
	return result

