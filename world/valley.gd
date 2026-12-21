extends RefCounted

const F=preload("res://world/forge.gd")
const Works=preload("res://world/works.gd")
const TRACK=-54.0
const SITES=[
	[-85,-72],[-67,-71],[-50,-72],[-33,-72],
	[-99,-36],[-54,-36],[-12,-32],[7,-32],[28,-32],
	[68,-34],[88,-34],[106,-17],[106,3],[104,23],
	[-98,-14],[-98,5],[-98,25],[-98,44],
	[-68,47],[-48,47],[-33,47],[-16,50],
	[-83,67],[-65,67],[-47,67],[-29,67],[-11,67],
	[7,67],[24,67],[61,65],[82,65],[100,65]
]
# Stable plot numbers are shared with planning, camera and saves.
static func site(index: int) -> Vector3:
	return Vector3(SITES[index][0],0,SITES[index][1])

static func stream(z: float) -> float:
	var meander=smoothstep(93.,278.,absf(z))*(58.*sin(z*.019)-34.*cos(z*.023))
	return 49.2-0.115*z+2.37*sin(z*0.043)+meander
static func width(z: float) -> float:
	return 7.46+1.4*sin(0.121*z+1.2)+1.12*sin(z*0.055+0.79)
static func surface(x: float,z: float) -> float:
	var dx=abs(x-stream(z))
	var edge=width(z)
	if dx<edge+4.1:
		return -2.77+2.77*smoothstep(edge-1.3,edge+4.1,dx)
	var margin=min(119.0-abs(x),98.0-abs(z))
	if margin>0:
		return 0.029*sin(x*0.42)*sin(z*0.35)+0.042*sin(0.23*x+0.18*z)
	return 0.0

# Crest lines are recorded as (east, north, elevation) in local metres.
# A line's width is the reach of its flanks, not the height of a peak.
# Several shorter spurs taper into the town; the high saddle beyond the
# northern tracks is deliberately lower than the ridges on either side.
const CRESTS=[
	[58.,[[-143,132,10],[-176,67,25],[-189,31,19],[-154,-17,9]]],
	[54.,[[-152,-67,8],[-184,-93,24],[-208,-141,29],[-255,-158,17]]],
	[52.,[[-127,-168,11],[-81,-148,21],[-33,-164,29],[24,-151,16],[57,-124,5]]],
	[48.,[[91,-143,9],[147,-178,29],[195,-118,22],[167,-72,12]]],
	[69.,[[198,-85,16],[221,-32,26],[175,43,35],[156,98,13]]],
	[57.,[[154,119,10],[111,161,27],[66,153,18],[22,164,24],[-39,143,18],[-108,132,9]]],
	[94.,[[-331,126,23],[-268,71,42],[-237,18,54],[-275,-18,36],[-248,-67,41],[-263,-103,23]]],
	[68.,[[-281,17,35],[-188,14,20],[-156,48,10]]],
	[85.,[[-362,-159,26],[-297,-223,38],[-252,-251,47],[-200,-231,33],[-133,-256,29]]],
	[78.,[[-241,-239,38],[-175,-204,28],[-156,-158,21],[-114,-140,14]]],
	[87.,[[-146,-311,26],[-79,-284,49],[-11,-315,54],[34,-296,44],[81,-241,32]]],
	[62.,[[-32,-288,41],[-62,-198,25],[-41,-156,16]]],
	[86.,[[97,-269,29],[169,-247,51],[216,-243,43],[237,-197,38],[283,-174,21]]],
	[111.,[[229,-152,29],[329,-85,53],[282,20,44],[338,72,55],[316,172,47],[235,243,36]]],
	[95.,[[291,217,28],[173,189,44],[127,273,49],[41,258,37],[-36,253,49],[-137,212,31]]],
	[95.,[[-241,122,33],[-274,165,37],[-228,258,48],[-152,213,34],[-115,197,22]]],
	[118.,[[-506,83,35],[-438,42,50],[-401,-83,64],[-434,-129,44],[-413,-190,32]]],
	[106.,[[-489,-241,28],[-433,-313,36],[-369,-334,42],[-296,-406,33],[-229,-390,40]]],
	[116.,[[-324,-491,29],[-198,-419,40],[-128,-433,58],[-65,-387,49],[41,-474,64],[117,-436,33]]],
	[143.,[[92,-435,31],[201,-384,54],[272,-412,41],[381,-347,61],[396,-259,48],[475,-198,27]]],
	[136.,[[445,-203,30],[414,-86,48],[486,-22,52],[444,92,37],[436,258,64],[381,359,47]]],
	[148.,[[393,364,48],[271,455,54],[192,387,61],[101,419,41],[-73,346,52],[-168,456,39]]],
	[119.,[[-69,373,31],[-226,420,58],[-349,296,47],[-399,295,56],[-477,168,36]]]
]
const BUCKET=96.
var _crests:Dictionary={}
var heave=FastNoiseLite.new()
var ravine=FastNoiseLite.new()
var formation=FastNoiseLite.new()

var ridges := FastNoiseLite.new()
var rock := FastNoiseLite.new()
var wrinkle := FastNoiseLite.new()
var rng := RandomNumberGenerator.new()

func _init():
	ridges.seed=932
	ridges.frequency=0.0067
	ridges.fractal_octaves=5
	ridges.fractal_lacunarity=2.08
	ridges.fractal_gain=0.49
	ridges.fractal_type=FastNoiseLite.FRACTAL_RIDGED
	rock.seed=454
	rock.frequency=0.014
	rock.fractal_octaves=4
	wrinkle.seed=453
	wrinkle.frequency=0.17
	wrinkle.fractal_octaves=2
	rng.seed=8585
	heave.seed=6942
	heave.frequency=.0049
	heave.fractal_octaves=3
	heave.fractal_gain=.405
	ravine.seed=4191
	ravine.frequency=.0213
	ravine.fractal_octaves=3
	ravine.fractal_gain=.426
	formation.seed=552
	formation.frequency=.056
	formation.fractal_octaves=2
	formation.fractal_gain=.372
	_index_ridges()

func _index_ridges()->void:
	# Only the nearby crest segments are needed for a sample. The same
	# index serves terrain authoring, camera clearance and tree planting.
	for line in CRESTS:
		var width_m:float=line[0]
		var points:Array=line[1]
		for i in range(1,points.size()):
			var p=points[i-1]
			var q=points[i]
			var a=Vector2(p[0],p[1])
			var b=Vector2(q[0],q[1])
			var v=b-a
			var record=[a,v,1./v.length_squared(),float(p[2]),float(q[2]-p[2]),1./(width_m*width_m)]
			for row in range(floori((minf(a.y,b.y)-width_m)/BUCKET),floori((maxf(a.y,b.y)+width_m)/BUCKET)+1):
				for col in range(floori((minf(a.x,b.x)-width_m)/BUCKET),floori((maxf(a.x,b.x)+width_m)/BUCKET)+1):
					var key=Vector2i(col,row)
					if not _crests.has(key):_crests[key]=[]
					_crests[key].append(record)

func _ridge_height(pos:Vector2)->float:
	var key=Vector2i(floori(pos.x/BUCKET),floori(pos.y/BUCKET))
	if not _crests.has(key):return .0
	var high=.0
	for ridge in _crests[key]:
		var gap:Vector2=pos-ridge[0]
		var t=clampf(gap.dot(ridge[1])*ridge[2],.0,1.)
		var distance:float=(gap-ridge[1]*t).length_squared()*ridge[5]
		if distance>=1.:continue
		var flank=1.-sqrt(distance+.004)+.06325
		flank=clampf(1.022*flank-.062,.0,1.)
		# A convex shoulder above a longer concave apron. Blend adjoining
		# spurs gradually instead of leaving seams at the survey points.
		var ridge_y:float=(ridge[3]+ridge[4]*t)*flank*(.763+.237*flank)
		var blend=maxf(.0,1.-absf(ridge_y-high)*.194)
		high=maxf(high,ridge_y)+minf(1.28,minf(ridge_y,high)*.291)*blend*blend
	return high

# Preserve the surveyed city, yard and rail portal heights exactly. This
# function is also used for the deterministic planting roster.
func _survey(x:float,z:float)->float:
	var relief=rock.get_noise_2d(x,z)
	var side=abs(x)-114.0
	var end=abs(z)-91.0
	var blend=max(0.0,max(side,end)+(smoothstep(-22,28,max(side,end))*relief*36.0))
	var val=surface(x,z)
	if blend>0.0:
		var mountain=max(0.0,blend-8.0)
		var crest=ridges.get_noise_2d(x,z)
		var peak=0.26+0.43*crest+0.27*relief
		var slope=0.38+smoothstep(48.,186.,blend)*.33
		val+=min(blend*0.19,66.0)+max(0.0,peak)*min(225.0,mountain*slope)
		var strata=sin(.237*val+.037*x+.021*z+relief*.83)
		val+=strata*smoothstep(7.,35.,val)*1.09
		val+=min(1.,blend/18.0)*(wrinkle.get_noise_2d(x,z)*min(4.8,1.8+blend*0.01))
		var saddle=0.98*smoothstep(22.,198.,blend)
		if x< -80.:
			var ridge_angle=abs(z-0.445*x+52.)
			var cut=1.-smoothstep(20.+absf(x)*0.14,22.+absf(x)*0.49,ridge_angle)
			val*=1.-cut*(0.63*saddle+0.22)
		var opening=abs(x-stream(z))
		var throat=lerpf(39.,88.,smoothstep(75.,257.,blend))
		var floor_level=surface(x,z)+smoothstep(272.,543.,absf(z))*71.
		val=lerpf(floor_level,val,smoothstep(10.,throat+blend*.062,opening))
		if x<0:
			val*=1.0-0.6*exp(-pow(abs(z+17)/29.,2.0))
		if abs(x)>109.0 and abs(z+56.5)<13.5:
			val*=smoothstep(111.0,142.0,abs(x))
	else:
		val+=wrinkle.get_noise_2d(x,z)*0.088
	return val

func y_at(x:float,z:float)->float:
	var sx=absf(x)
	var sz=absf(z)
	var margin=maxf(sx-129.,sz-99.)
	if margin<=0.:return _survey(x,z)
	# Keep the rail cut and the old levees as surveyed, including the
	# outer grid row sampled by objects immediately beyond the tunnel.
	var shoulder=smoothstep(.0,42.,margin)
	var route_distance=absf(z+56.5)
	if sx<181. and route_distance<29.:
		shoulder*=maxf(smoothstep(146.,181.,sx),smoothstep(16.,29.,route_distance))
	if shoulder<=.0001:return _survey(x,z)
	var span=maxf(sx,sz)
	var floodplain=absf(x-stream(z))-width(z)
	var low=surface(x,z)+smoothstep(268.,689.,sz)*26.
	if floodplain<5.2 and sz<196.:return _survey(x,z)
	# Warp along and across the strata, so a watershed branches into
	# gullies rather than producing equally spaced ridges along the valley.
	var wx=heave.get_noise_2d(x,z)
	var wz=heave.get_noise_2d(z+193.4,-x-76.8)
	var medium=1.-smoothstep(362.,528.,span)
	var fine=1.-smoothstep(203.,357.,span)
	var fold=rock.get_noise_2d(x+wx*16.,z+wz*19.)*medium
	var q=Vector2(x+wx*45.+fold*6.1,z+wz*36.-fold*4.6)
	var high=_ridge_height(q)
	var apron=smoothstep(0.,91.,margin)
	var rise=smoothstep(108.,408.,span)
	var floor_h=apron*(6.9+wx*4.7+wz*3.9+rise*(4.2+fold*3.7))
	var value=high+floor_h
	# Regional runoff channels are long and asymmetric, with smaller
	# incisions only where the authored grid can resolve them.
	var gorge=ravine.get_noise_2d(q.x*.66+q.y*.48,q.y*1.17-q.x*.62)
	var incision=1.-smoothstep(.015,.24,absf(gorge))
	var spur=ravine.get_noise_2d(q.x*1.364-q.y*.313+119.,q.y*.816+q.x*.264-277.)
	var cleft=1.-smoothstep(.017,.346,absf(spur+.138*gorge))
	var groove=incision*.73+cleft*.69
	value+=medium*(fold*7.1+gorge*4.3+spur*2.17-groove*minf(6.18,value*.126))
	if fine>.001:
		var fracture=formation.get_noise_2d(q.x*.67-q.y*.39,q.y+q.x*.24)
		var face=smoothstep(5.,27.,value)
		var bedding=value*.129+x*.021-z*.014+wx*.793+wz*.418+.067*fold
		var step=fposmod(bedding,1.)
		var ledge=smoothstep(.305,.511,step)-step
		var bedding_depth=face*(4.47+.96*fold+.74*spur)
		value+=fine*(fracture*(1.86+2.37*face)+ledge*bedding_depth)
	# Flats beside the river are unaltered in the inhabited area. Beyond
	# the last bridge the valley opens into a broad uphill cirque.
	var wet_width=43.+13.*wx+smoothstep(144.,521.,span)*49.
	value=lerpf(low,maxf(.0,value),smoothstep(4.2,wet_width,floodplain))
	if sz<236. and floodplain<21.:
		shoulder*=maxf(smoothstep(5.2,21.,floodplain),smoothstep(196.,236.,sz))
	if shoulder>=.9999:return value
	return lerpf(_survey(x,z),value,shoulder)

func field_coords() -> PackedFloat32Array:
	var out=PackedFloat32Array()
	var x:float=-860.0
	while x<=860.0:
		out.append(x)
		x+=14.5 if abs(x)>452.0 else (4.75 if abs(x)>207 else (2.08 if abs(x)>146. else 1.48))
	return out

# Props stand on the actual two triangles of a tile. Sampling y_at again
# at the root overestimates steep ridges between coarse outer-grid nodes.
var _axis:PackedFloat32Array
var _corners:Dictionary={}

func _ground_corner(i:int,j:int)->float:
	var id=i+_axis.size()*j
	if not _corners.has(id):
		_corners[id]=y_at(_axis[i],_axis[j])
	return _corners[id]

func ground_height(x:float,z:float)->float:
	if _axis.is_empty():_axis=field_coords()
	var i=clampi(_axis.bsearch(x)-1,0,_axis.size()-2)
	var j=clampi(_axis.bsearch(z)-1,0,_axis.size()-2)
	var u=inverse_lerp(_axis[i],_axis[i+1],x)
	var v=inverse_lerp(_axis[j],_axis[j+1],z)
	var right=_ground_corner(i+1,j)
	var back=_ground_corner(i,j+1)
	if u+v<=1.:
		return (1.-u-v)*_ground_corner(i,j)+u*right+v*back
	return (u+v-1.)*_ground_corner(i+1,j+1)+(1.-v)*right+(1.-u)*back

func ground() -> ArrayMesh:
	var f=F.new()
	var coords=field_coords()
	var count=coords.size()
	f.v.resize(count*count)
	f.n.resize(count*count)
	f.c.resize(count*count)
	for iz in count:
		var z=coords[iz]
		for ix in count:
			var x=coords[ix]
			var k=iz*count+ix
			var r=0.0
			var wear=1.0
			if abs(x)<116 and abs(z)<91:
				var near=999.0
				for path_x in [-89.,-71.,-53.,-19.,0.,28.,58.,76.,96.]:
					near=min(near,abs(x-path_x))
				for path_z in [-41.,-23.,0.,21.,39.,57.,77.]:
					near=min(near,abs(z-path_z))
				near+=wrinkle.get_noise_2d(x,z)*0.55
				r=1.0-smoothstep(1.75,3.15,near)
				wear=clampf(0.80+r*0.2+relief_map(x,z),0.31,1.0)
			f.v[k]=Vector3(x,y_at(x,z),z)
			f.c[k]=Color(r,wear,0,1)
	for iz in count:
		for ix in count:
			var k=iz*count+ix
			var p=f.v[iz*count+mini(count-1,ix+1)]-f.v[iz*count+maxi(0,ix-1)]
			var q=f.v[mini(count-1,iz+1)*count+ix]-f.v[maxi(0,iz-1)*count+ix]
			f.n[k]=q.cross(p).normalized()
	# Keep a single continuous normal field. Only split after computing it so
	# the two sides of a boundary have identical height, lighting and wear.
	# The grid is denser in town, so split by row count, not by world metres.
	var sectors=[]
	var span=ceili(float(count-1)/6.)
	for z0 in range(0,count-1,span):
		for x0 in range(0,count-1,span):
			var tile=F.new()
			var w=mini(span+1,count-x0)
			var h=mini(span+1,count-z0)
			for row in h:
				var start=(z0+row)*count+x0
				tile.v.append_array(f.v.slice(start,start+w))
				tile.n.append_array(f.n.slice(start,start+w))
				tile.c.append_array(f.c.slice(start,start+w))
				if row+1==h:continue
				for col in range(w-1):
					var k=row*w+col
					tile.idx.append_array(PackedInt32Array([k,k+1,k+w,k+w,k+1,k+w+1]))
			sectors.append(tile.finish())
	# A single compressed .res owns all tiles. Every tile remains a separate
	# 3D instance, so Godot can reject the terrain behind the current camera.
	var head=sectors[0]
	head.set_meta("sectors",sectors.slice(1))
	head.set_meta("grid_triangles",2*(count-1)*(count-1))
	return head

func relief_map(x: float,z: float) -> float:
	return wrinkle.get_noise_2d(143+x,117+z)*0.33

func water() -> ArrayMesh:
	var f=F.new()
	var span=11
	for j in 601:
		var z=(j-300)*2.4
		for i in span:
			var t=(float(i)/5.0)-1.0
			var x=stream(z)+t*(width(z)+2.2)
			f.v.append(Vector3(x,-1.07,z))
			f.n.append(Vector3.UP)
			f.c.append(Color(abs(t),0,0))
			if i<span-1 and j<600:
				var k=j*span+i
				f.idx.append_array(PackedInt32Array([k,k+1,k+span,k+span,k+1,k+span+1]))
	return f.finish()

func spruce(kind: int) -> ArrayMesh:
	var f=F.new(755+kind)
	var h=6.7+1.31*kind
	f.drum(0,h*0.36,0,0.205,h*0.74,F.WOOD,5,0.102)
	for layer in 6:
		var radius=h*(0.203-0.024*layer)
		var top=h*(0.46+0.113*layer)
		var base=h*(0.17+0.128*layer)
		var hand=layer*0.51
		var steps=7
		for j in steps:
			var a=TAU*j/steps+hand
			var b=TAU*(j+1)/steps+hand
			var x=cos(a)*radius*rng.randf_range(0.62,1.32)
			var z=sin(a)*radius*rng.randf_range(0.87,1.11)
			var col=f.tint(Color(0.127,0.19,0.18,0.045),0.52,1.74)
			var left=Vector3(x,base-rng.randf_range(0,0.41),z)
			var right=Vector3(cos(b)*radius,base,sin(b)*radius)
			f.tri(left,Vector3(0,top,0),right,col)
			if layer<3:
				f.tri(left,Vector3(0,base+0.24,0),right,F.INK,Vector3.DOWN)
	return f.finish()

func trees() -> Array:
	var sets=[[],[],[]]
	for j in 8620:
		var x=rng.randf_range(-245,245)
		var z=rng.randf_range(-224,224)
		if abs(x)<115 and abs(z)<89: continue
		if abs(z+56)<12 or abs(stream(z)-x)<width(z)+4: continue
		if rock.get_noise_2d(x,z)<-0.096: continue
		var y=_survey(x,z)
		if y>86: continue
		var scalev=rng.randf_range(0.4,1.45)
		if absf(_survey(x+1.1,z)-y)>1.92:continue
		var ground_y=ground_height(x,z)
		var crest=smoothstep(31.,58.,ground_y)
		scalev*=1.-.408*crest
		var tx=Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*scalev),Vector3(x,ground_y-.31*scalev,z))
		sets[rng.randi()%3].append(tx)
	for j in 120:
		var z=rng.randf_range(-44,82)
		var x=stream(z)+(1 if j%2 else -1)*(width(z)+rng.randf_range(2.9,5.7))
		if abs(z)<5 or abs(z-39)<5 or abs(z+9)<8: continue
		var direction=Basis(Vector3.UP,rng.randf()*TAU)
		var size=rng.randf_range(.26,.89)
		var tx=Transform3D(direction.scaled(Vector3.ONE*size),Vector3(x,ground_height(x,z)-.31*size,z))
		sets[rng.randi()%3].append(tx)
	return sets
