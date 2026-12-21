extends "res://world/forge.gd"
## Shared urban landscaping and infrastructure, in real metres. Close-up
## street kits use the same tangent, winding and material codes as the city.
const Valley=preload("res://world/valley.gd")
const NS=[-89.,-71.,-53.,-19.,0.,28.,76.,96.]
const EW=[-41.,-23.,0.,21.,39.,57.,77.]
const CURB=Color(.347,.353,.361,1.)
const SLATE=Color(.262,.285,.314,1.)
const PAINT=Color(.413,.173,.12,.35)
const ADZE=Color(.323,.23,.165,.77)
const BRONZE=Color(.63,.438,.237,.56)
const PANEL=Color(.113,.185,.212,.35)
const GRAVEL=Color(.285,.282,.257,.833)
const WHITE_METAL=Color(.647,.636,.562,.95)
const SIGNS=[
	[-22.04,2.79,0.,"机修总厂","西口街"],
	[3.18,18.,PI/2.,"公议厅","北站"],
	[-15.61,-38.41,0.,"回风北站","候车室"],
	[30.58,-2.89,0.,"河东泵房","老城街"],
	[25.63,41.86,0.,"山谷学校","河滩街"],
	[-49.35,2.58,0.,"一号锅炉房","西山口"],
	[72.83,-2.51,PI/2.,"白河桥","河滩街"],
]
const HATCHES=[[-17.,8.,0.],[-56.,13.,0.],[-14.,18.,0.],[37.,-4.23,0.],[7.,20.,0.],[23.33,57.6,0.],[-32.,-22.,0.],[-44.,22.72,0.],[7.,-40.8,0.],[58.,1.,0.],[78.9,40.,0.],[24.56,3.2,0.]]
const BENCHES=[[-16.,24.8,PI],[-4.4,17.3,0.],[6.36,23.79,PI],[17.95,23.88,PI],[29.95,23.,-1.57],[23.25,43.91,PI],[5.87,54.48,0.],[29.,-39.,0.],[-31.1,-14.4,0.],[-52.,31.,PI/2.],[82.,16.,0.]]
const BRUSH=[[-16.4,26.2],[-5.78,17.2],[4.25,24.72],[22.98,25.1],[4.91,53.01],[21.9,45.95],[39.5,-3.2],[-47.64,17.1],[-72.2,17.3],[-68.,-2.86],[70.6,17.85],[89.,18.2],[-39.2,-13.2]]
func ground(what:String) -> ArrayMesh:
	match what:
		"kerbs":kerbs()
		"bank":bank()
		"ironwork":ironwork()
		"drifts":drifts()
		"streetlife":streets()
		"brush":brush()
		"civil":civil()
		"railkit":railkit()
	return finish()

func mound(p:Vector3,size:Vector3,base:Color,powder:=false) -> void:
	var high=11 if powder else 7
	var layers=4 if powder else 3
	var old=[]
	var rot=rng.randf()*TAU
	var aspect=rng.randf_range(-.18,.18)
	var lean=rng.randf_range(-.21,.21)
	var shift=0.09 if powder else 0.19
	for j in layers:
		var ring_now=[]
		var ratio=float(j)/layers
		var width=cos(ratio*PI*.5)
		var hh=sin(ratio*PI*.5)
		for i in high:
			var a=i*TAU/high+rot+(0.11 if j%2 else 0.)
			var dz=width*sin(a)
			var dx=width*cos(a)
			var u=rng.randf_range(1.-shift,1.+shift)
			var yy=hh+(-0.073 if j==0 else rng.randf_range(-shift,shift)*0.42)
			var pt=p+size*Vector3(dx*u+lean*yy,yy,dz*u+aspect*yy)
			ring_now.append(pt)
		if j>0:
			for i in high:
				var a=(i+1)%high
				var day=tint(base,0.87 if powder else 0.72,1.09)
				quad(old[i],ring_now[i],ring_now[a],old[a],day)
				if powder:
					for z in range(n.size()-4,n.size()):
						var norm=((v[z]-p)/size/size).normalized()
						n[z]=(norm+Vector3.UP*0.2).normalized()
		old=ring_now
	for i in high:
		tri(old[i],p+size*Vector3(lean,1.04,aspect),old[(i+1)%high],base)
		if powder:
			for k in range(n.size()-3,n.size()):n[k]=(((v[k]-p)/size/size).normalized()+Vector3.UP*.35).normalized()

func kerbs() -> void:
	for z in EW:
		var width=2.49 if z==0. or z==39. else 2.09
		for sign_z in [-1,1]:
			for i in 116:
				var x=-109.6+1.91*i
				var yy=z+width*sign_z
				if absf(x-Valley.stream(yy))<Valley.width(yy)+2.8:continue
				if NS.any(func(q):return absf(q-x)<2.82):continue
				if rng.randf()<0.102:continue
				block(x,0.013,yy,1.881,rng.randf_range(.157,.221),.19,tint(CURB),Vector3(0,0,rng.randf_range(-.016,.016)))
			if z in [-41.,0.,21.,39.,57.]:
				for x in [-94.,-84.,-61.,-31.,-14.,9.,22.,69.,89.]:
					push(Vector3(x,0,z+sign_z*(width-.25)))
					grating()
					pop()
	for x in NS:
		for side in [-1,1]:
			for i in 65:
				var z=-47.+1.93*i
				if EW.any(func(zq):return absf(z-zq)<3.16): continue
				if rng.randf()>.82:continue
				block(x+2.11*side,0.006,z,0.162,rng.randf_range(0.14,0.23),1.89,tint(CURB),Vector3(rng.randf_range(-.016,.016),0.,0.))

func grating():
	block(0,.045,0,.74,.071,.356,BLACK)
	for sign_x in [-1,1]:
		block(sign_x*.361,.087,0,.035,.033,.37,IRON)
		block(0,.087,sign_x*.167,.73,.041,.035,IRON)
	for j in 10:
		block((j-4.5)*.067,.089,0,.032,.036,.29,tint(CAST))

func _slab(terrain:Valley,site:Vector2,axis:Vector2,half_len:float,
		half_width:float,high:float,color:Color)->void:
	# Split stone follows an inclined bedding plane. Three uneven outlines
	# give a buried foot, broken edge and a broad face instead of a point.
	var across=Vector2(-axis.y,axis.x)
	var count=rng.randi_range(6,8)
	var step=TAU/count
	var phase=rng.randf_range(-.61,.61)
	var tilt=rng.randf_range(-.166,.166)
	var slant=rng.randf_range(-.13,.19)
	var shift=axis*half_len*rng.randf_range(-.108,.117)
	var foot=PackedVector3Array()
	var seam=PackedVector3Array()
	var top=PackedVector3Array()
	var center=terrain.ground_height(site.x,site.y)
	var plane=Vector3(site.x,center+high,site.y)
	var drift=axis*half_len*.43
	var grade=(terrain.ground_height(site.x+drift.x,site.y+drift.y)
			-terrain.ground_height(site.x-drift.x,site.y-drift.y))*.85
	var fall=clampf(grade,-high,high)+high*tilt
	for i in count:
		var angle=phase+step*(i+rng.randf_range(-.136,.136))
		var a=cos(angle)
		var b=sin(angle)
		var u=signf(a)*pow(absf(a),.713)*rng.randf_range(.913,1.086)
		var v0=signf(b)*pow(absf(b),.795)*rng.randf_range(.872,1.116)
		var side=axis*(u*half_len)+across*(v0*half_width)
		var low=site+side*1.058
		var mid=site+side
		var cap=site+side*rng.randf_range(.676,.89)+shift
		var low_y=terrain.ground_height(low.x,low.y)
		var actual=terrain.ground_height(mid.x,mid.y)
		var natural=center+u*fall+v0*high*slant
		var y2=minf(natural+high*(1.+rng.randf_range(-.076,.081)),actual+high*1.36)
		var y1=minf(y2-high*.13,natural+high*rng.randf_range(.354,.731))
		foot.append(Vector3(low.x,minf(low_y-.193,y1-high*.446-.171),low.y))
		seam.append(Vector3(mid.x,y1,mid.y))
		top.append(Vector3(cap.x,y2,cap.y))
	# A wide ledge can bridge a narrow gully. Sample the middle of each
	# lower edge as well, and carry the stone below the actual terrain.
	for i in count:
		var j=(i+1)%count
		var p=foot[i].lerp(foot[j],.5)
		var depth=terrain.ground_height(p.x,p.z)-.169
		if p.y>depth:
			foot[i].y-=p.y-depth
			foot[j].y-=p.y-depth
	for i in count:
		var j=(i+1)%count
		var stain=tint(color,.793,1.083)
		quad(foot[i],seam[i],seam[j],foot[j],stain)
		var lower=tint(color,.879,1.109)
		var upper=tint(color,.963,1.149)
		tri(seam[i],top[i],top[j],upper)
		tri(seam[i],top[j],seam[j],lower)
	# A shared flat plane is inclined with the joint and chipped around
	# the edges. Its centre never projects above the neighbouring faces.
	var avg=.0
	for point in top:avg+=point.y/count
	plane.y=minf(plane.y,avg)
	for i in count:
		var j=(i+1)%count
		tri(plane,top[j],top[i],tint(color,.984,1.088))
		var normal=n[n.size()-1]
		if normal.y>.19:
			for k in 3:n[n.size()-1-k]=(normal+Vector3.UP*.795).normalized()

func _clear_water(z:float,r:float)->bool:
	return absf(z)>4.97+r and absf(z+56.5)>5.96+r and absf(z-39.)>4.31+r

func _outcrop(terrain:Valley,center:Vector2,axis:Vector2,climb:Vector2,
		span:float,height:float,tone:Color,slope:float)->void:
	# The broken bedding is a strip of the slope, with its entire upper
	# and lower edges keyed into the terrain. At each station trace the
	# contour before exposing a small weathered lip. Both ends disappear
	# into the snow instead of leaving dark blocks against the skyline.
	var mean=terrain.ground_height(center.x,center.y)
	var count=clampi(ceili(span/.817),8,25)
	var last=[]
	var phase=rng.randf()*TAU
	for j in count+1:
		var u=2.*float(j)/count-1.
		var wear=.78+.19*cos(u*6.48+phase)+.14*sin(u*14.14)
		var coverage=smoothstep(.0,.66,1.-absf(u))*clampf(wear,.25,1.)
		var along=axis*(span*u)
		var place=center+along
		var actual=terrain.ground_height(place.x,place.y)
		var adjust=clampf((mean-actual)/slope,-span*.27,span*.27)
		place+=climb*(.684*adjust+.31*height*sin(4.*u+phase)+rng.randf_range(-.114,.114))
		var deep=place-climb*height*.61
		var edge=place-climb*height*.392
		var back=place+climb*height*.648
		var lo=terrain.ground_height(deep.x,deep.y)-.642
		var toe=terrain.ground_height(edge.x,edge.y)+coverage*height*.156-.199
		var exposed=terrain.ground_height(place.x,place.y)+height*coverage*.553-.167
		var hi=terrain.ground_height(back.x,back.y)-.509
		var line=[Vector3(deep.x,lo,deep.y),Vector3(edge.x,toe,edge.y),
			Vector3(place.x,exposed,place.y),Vector3(back.x,hi,back.y)]
		if j>0:
			for row in 3:
				var shade=tint(tone,.913,1.148)
				if row==0:shade=shade.lightened(.078)
				if row==2:shade=shade.lightened(.145)
				var a=last[row]
				var b=line[row]
				var c=line[row+1]
				var d=last[row+1]
				# With the first axis running along the contour, use the
				# upslope edge as the second tangent for upward normals.
				tri(a,b,c,shade)
				tri(a,c,d,tint(shade,.967,1.054))
				if row==2:
					for k in range(n.size()-6,n.size()):
						n[k]=(n[k]+Vector3.UP*.362).normalized()
		last=line

func _retaining_wall(x:float,z:float)->bool:
	if z< -70. or z>77.2:return false
	var station=-70.+6.4*floorf((z+70.)/6.4)
	if absf(station)<3.5 or absf(station+54.)<6. or absf(station-39.)<6. or absf(station+10.)<6.:
		return false
	var x1=Valley.stream(station)-Valley.width(station)-2.
	var x2=Valley.stream(station+6.4)-Valley.width(station+6.4)-2.
	var x_wall=lerpf(x1,x2,(z-station)/6.4)
	return absf(x-x_wall)<1.046

func bank() -> void:
	var terrain=Valley.new()
	# A broken shore of flat slabs. Smaller fragments share the direction
	# of a parent block but not its width, thickness or exposed height.
	for j in 157:
		var z=rng.randf_range(-127.,124.)
		var r=rng.randf_range(.412,1.669)
		if not _clear_water(z,r):continue
		var sign_x=1. if j%2 else -1.
		if sign_x<0. and absf(z+13.)<7.21:continue
		var a=rng.randf_range(-.39,.36)
		var dir=Vector2(sin(a),cos(a))
		var shift=rng.randf_range(.832,2.649)
		var p=Vector2(Valley.stream(z)+sign_x*(Valley.width(z)+shift),z)
		var color=tint(SLATE,.824,1.341)
		var thickness=r*rng.randf_range(.482,.846)
		var side_span=r*rng.randf_range(.527,.821)
		if _retaining_wall(p.x,p.y):
			p.x=Valley.stream(z)-Valley.width(z)-1.214
			side_span=minf(side_span,.537)
			thickness=clampf(thickness,.698,1.104)
		_slab(terrain,p,dir,r,side_span,thickness,color)
		for h in rng.randi_range(1,3):
			var u=rng.randf_range(.163,.472)
			var side=1. if h%2 else -1.
			var q=p+dir*side*r*rng.randf_range(.759,1.731)+Vector2(sign_x*.42*rng.randf(),.0)
			if _clear_water(q.y,r*u) and not _retaining_wall(q.x,q.y):
				_slab(terrain,q,dir.rotated(rng.randf_range(-.632,.614)),r*u,r*u*.721,
						thickness*u*1.097,tint(color,.844,1.188))
	# Fractures are longest along a contour, with successive beds stepped
	# uphill into the slope. Avoid both tunnel mouths and the survey grid.
	for j in 226:
		var x=rng.randf_range(-328.,328.)
		var z=rng.randf_range(-291.,294.)
		if (absf(x)<146. and absf(z)<112.) or absf(z+56.)<18. or absf(x-Valley.stream(z))<27.:continue
		var h=terrain.ground_height(x,z)
		if h<6.9 or h>38.:continue
		var slope=Vector2(terrain.ground_height(x+3.,z)-terrain.ground_height(x-3.,z),
				terrain.ground_height(x,z+3.)-terrain.ground_height(x,z-3.))/6.
		if slope.length()<.413:continue
		var climb=slope.normalized()
		var guide=Vector2(-climb.y,climb.x).rotated(rng.randf_range(-.192,.149))
		var span=rng.randf_range(5.447,13.176)
		var thickness=clampf(span*rng.randf_range(.084,.157),.679,1.68)
		var color=tint(Color(.388,.425,.446,1.),.956,1.122)
		var p=Vector2(x,z)
		for tier in rng.randi_range(1,3):
			var extent=span*rng.randf_range(.779,1.166)
			_outcrop(terrain,p,guide,climb,extent,thickness,tint(color,.941,1.074),slope.length())
			p+=climb*(thickness*1.7)+guide*(span*rng.randf_range(-.613,.816))

func drifts() -> void:
	for z in [-41.,-23.,0.,21.,39.,57.,77.]:
		for k in range(25):
			var x=rng.randf_range(-101,98)
			if absf(x-Valley.stream(z))<12.5 or NS.any(func(q):return absf(q-x)<3.9):continue
			var side=1 if k%2 else -1
			var d=2.95 if z==0. or z==39. else 2.63
			var size=rng.randf_range(.79,3.75)
			mound(Vector3(x,-.125,z+side*(d+rng.randf_range(-.12,.56))),Vector3(size,.2+size*.103,rng.randf_range(.42,.91)),SNOW,true)
	for x in [-71.,-53.,-19.,0.,28.,76.,96.]:
		for k in range(15):
			var z=rng.randf_range(-45,71)
			if EW.any(func(q):return absf(z-q)<3.):continue
			var s=1 if k%2 else -1
			var size=rng.randf_range(.59,2.61)
			mound(Vector3(x+2.62*s,-.1,z),Vector3(.57,.18+size*.132,size),SNOW,true)
	for k in range(112):
		var z=rng.randf_range(-133.,124.)
		if absf(z)<5. or absf(z-39)<5. or absf(z+56)<7.: continue
		var x=Valley.stream(z)+(1. if k%2 else -1.)*(Valley.width(z)+3.78)
		var size=rng.randf_range(.52,2.3)
		mound(Vector3(x,-.47,z),Vector3(size,rng.randf_range(.64,1.02),size*1.47),SNOW,true)

func ironwork():
	for h in HATCHES:
		push(Vector3(h[0],0,h[1]))
		drum(0,.021,0,.586,.18,CONCRETE,14)
		drum(0,.109,0,.484,.035,IRON,20)
		ring(Vector3.ZERO,.412,.13,.035,CAST,20)
		ring(Vector3.ZERO,.254,.13,.026,CAST,15)
		drum(0,.131,0,.071,.049,BRONZE,8)
		for j in range(11):
			var a=TAU*j/11.
			beam(Vector3(cos(a)*.133,.129,sin(a)*.133),Vector3(cos(a)*.375,.133,sin(a)*.375),.022,CAST)
		pop()
	for p in [[-22.,8.,PI*.5],[-4.4,10.9,.0],[39.,-10.,.5*PI],[27.,-19.,0.],[-29.,1.8,PI],[-16.,-20.,PI],[-48.,4.,PI*.5],[12.,53.,0.],[-68.,21.,0.]]:
		push(Vector3(p[0],0,p[1]),p[2])
		drum(0,.14,0,.43,.28,CONCRETE)
		drum(0,.47,0,.236,.71,CAST)
		tube(Vector3(0,.78,0),Vector3(.0,.78,.53),.126,IRON,10)
		drum(0,1.03,0,.17,.54,tint(PAINT),12)
		for h in [.26,.64,1.17]:
			drum(0,h,0,.279,.082,CAST,10)
		drum(0,1.32,0,.11,.21,BRONZE,10)
		ring(Vector3.ZERO,.32,1.45,.041,RED,16)
		for i in 5:
			var phi=TAU*i/5.
			beam(Vector3(0,1.45,0),Vector3(.31*cos(phi),1.45,.31*sin(phi)),.027,RED)
		tube(Vector3(0,.78,.5),Vector3(.0,.78,.59),.16,BRASS)
		pop()
	for p in [[-23.,-4.,1.57],[27.,-3.9,.0],[-4.,5.,.0],[-4.,18.,PI],[-49.2,5.,.0],[32.,-6.8,.0],[-71.4,8.,PI],[59.3,-6.7,.0],[20.,24.8,1.57]]:
		push(Vector3(p[0],0,p[1]),p[2])
		for i in 2:
			var x=i*.89
			drum(x,1.959,0,.118,4.12,CAST,9)
			drum(x,3.941,0,.161,.107,IRON,8)
			drum(x,.445,0,.247,.87,CONCRETE,7)
			for h in [1.34,2.88,3.76]:
				drum(x,h,0,.181,.083,BRONZE,9)
		block(.403,4.09,0,1.39,.214,.62,IRON)
		block(.44,1.9,.34,1.18,1.49,.58,PANEL)
		block(.44,1.85,.645,.98,1.26,.09,CAST)
		for i in 7:block(.44,1.54+i*.073,.72,.77,.042,.12,INK)
		block(0,2.32,.715,.15,.11,.05,BRONZE)
		block(.57,2.26,.71,.34,.127,.04,CREAM)
		block(.44,2.704,.34,1.38,.137,.86,IRON,Vector3(.107,0,0))
		pop()
func streets():
	var terrain=Valley.new()
	for item in SIGNS:
		push(Vector3(item[0],0,item[1]),item[2])
		var paint=PAINT if item[3] in ["一号锅炉房","河东泵房"] else PANEL
		block(0,.28,0,.61,.56,.64,CONCRETE)
		drum(0,2.08,0,.077,3.72,CAST,10,.059)
		for h in [.58,1.18,2.05,3.66]:drum(0,h,0,.121,.08,BRASS,10)
		for j in 2:
			var y=3.375-.557*j
			block(0,y,0,2.63,.551,.11,IRON)
			# Straps and rivets on the reverse remain visible when looking
			# back from a doorway. They fasten the sign to the round post.
			for s in [-1.,1.]:
				block(.0,y+s*.189,-.092,2.522,.048,.079,CAST)
				for end in [-1.,1.]:block(end*1.191,y+s*.189,-.145,.066,.066,.035,BRONZE)
			block(.0,y,-.125,.224,.502,.097,CAST)
			block(.0,y,-.179,.15,.239,.041,WHITE_METAL)
			block(0,y,.068,2.55,.51,.032,WHITE if j==1 else CREAM)
			block(0,y,.09,2.49,.459,.02,paint if j==0 else CAST)
			for a in [-1,1]:
				for b in [-1,1]:block(a*1.19,y+b*.185,.11,.042,.039,.021,BRONZE)
			var s=1 if j==0 else -1
			beam(Vector3(1.069*s,y,.103),Vector3(.944*s,y+.105,.103),.034,CREAM)
			beam(Vector3(1.069*s,y,.103),Vector3(.944*s,y-.105,.103),.034,CREAM)
		drum(0,3.86,0,.105,.133,BRONZE,10,.033)
		pop()
	for p in BENCHES:
		push(Vector3(p[0],terrain.ground_height(p[0],p[1])+.011,p[1]),p[2])
		for s in [-1,1]:
			for t in [-1,1]:
				beam(Vector3(.993*s,0,.285*t),Vector3(.942*s,.52,.201*t),.101,CAST)
				block(.99*s,-.018,.291*t,.19,.133,.18,IRON)
			beam(Vector3(.95*s,.49,-.15),Vector3(.95*s,1.103,-.33),.078,IRON)
			block(.95*s,.45,0,.14,.113,.63,CAST)
		for i in 5:
			block(0,.541,i*.125-.25,2.44,.078,.108,tint(ADZE),Vector3(-.041,0,0))
		for i in 3:
			block(0,.762+.148*i,-.244-.044*i,2.47,.128,.072,tint(WOOD),Vector3(-.231,0,0))
		for j in [-1,1]:
			for y in [.75,.9,1.038]:
				block(.95*j,y,-.21-.247*(y-.75),.046,.045,.058,BRONZE)
		pop()
	# Covered stand pipes with shoulder-high posts around the boiler road.
	for p in [[-42.85,25.36],[-28.,-12.2],[33.9,-4.21],[-7.,-22.],[-69.,15.93],[86.4,17.1],[8.44,5.11],[62.,35.1]]:
		push(Vector3(p[0],0,p[1]))
		var span=3.6
		for k in [0.,1.8,3.6]:
			block(k,.22,0,.297,.47,.287,CONCRETE)
			drum(k,.85,0,.049,1.11,IRON,6)
			drum(k,1.39,0,.077,.091,BRONZE,7)
		for k in 2:
			wire(Vector3(k*1.8,1.3,0),Vector3(k*1.8+1.8,1.3,0),.29,.025,CAST)
		pop()
	# Borough poster cases with wood backing, closure latch, ledge and canopy.
	for p in [[-5.3,9.6,1.57],[21.88,17.96,0.],[-29.07,-38.97,0.],[-40.2,17.24,1.57],[18.38,51.,PI],[36.88,-4.53,0.]]:
		push(Vector3(p[0],0,p[1]),p[2])
		for s in [-1,1]:
			block(s*1.4,1.505,0,.153,2.93,.163,ADZE)
			block(s*1.4,.246,0,.249,.503,.265,CONCRETE)
			block(s*1.4,2.01,.104,.076,1.51,.139,CAST)
		block(0,1.917,0,2.71,1.65,.159,WOOD)
		block(0,1.91,.12,2.55,1.45,.08,PANEL)
		for j in 4:
			var x=j*.58-.88
			block(x,1.96,.19,.49,.923,.025,tint(WHITE),Vector3(0,0,rng.randf_range(-.04,.04)))
			block(x,2.23,.215,.31,.073,.01,RED)
			for l in 6:block(x,2.074-.079*l,.215,.392-rng.randf()*.145,.019,.007,CAST)
			block(x,2.396,.219,.039,.038,.021,BRASS)
		block(0,2.858,0,3.18,.135,.78,TEAL,Vector3(.21,0,0))
		block(0,1.035,.115,3.15,.12,.35,ADZE)
		pop()

func brush():
	var terrain=Valley.new()
	for p in BRUSH:
		push(Vector3(p[0],terrain.ground_height(p[0],p[1])-.124,p[1]),rng.randf()*TAU)
		for i in 6:
			var start=Vector3(rng.randf_range(-.52,.52),0.,rng.randf_range(-.39,.39))
			var axis=Vector3(cos(i*1.047),0,sin(i*1.047))
			var top=start+axis*rng.randf_range(.38,.86)+Vector3.UP*rng.randf_range(1.16,2.65)
			var k=start.lerp(top,.48)+Vector3(0.11,0,-.15)
			tube(start,k,.051,tint(ADZE),5,.034)
			tube(k,top,.038,tint(WOOD),5,.012)
			for j in 5:
				var t=k.lerp(top,j*.195)
				var a=axis.rotated(Vector3.UP,rng.randf_range(-2.3,2.3))
				var end=t+a*rng.randf_range(.23,.58)+Vector3.UP*rng.randf_range(.17,.72)
				beam(t,end,.025,tint(ADZE))
				beam(end.lerp(t,.35),end+a*.187+Vector3(0,.04,-.21),.014,tint(ADZE))
		pop()
	for j in 460:
		var z=rng.randf_range(-106.,119.)
		if minf(minf(absf(z),absf(z-39.)),absf(z+56.5))<5.:continue
		var x=Valley.stream(z)+(1. if j%2==0 else -1.)*(Valley.width(z)+rng.randf_range(.21,3.93))
		if _retaining_wall(x,z):continue
		var pos=Vector3(x,terrain.ground_height(x,z),z)
		for k in 10:
			var a=rng.randf()*TAU
			var dir=Vector3(cos(a),0,sin(a))
			var src=pos+dir*rng.randf_range(.014,.27)
			var rise=rng.randf_range(.28,1.09)
			tri(src+Vector3(.024,-.23,.0),src+Vector3.UP*rise+dir*rise*.29,src+Vector3(-.024,-.21,.032),tint(ADZE,.61,1.31),dir)

func civil():
	# Walkways across the two road bridges. Parallel pipes stay clear of traffic.
	for i in range(3):
		var z=[-56.5,0.,39.][i]
		var span=[37.64,29.,29.][i]
		var wing=[5.08,4.61,3.79][i]
		var x=Valley.stream(z)
		var bays=10 if i==0 else 12
		push(Vector3(x,0,z))
		for side in [-1.,1.]:
			var e=side*wing
			block(0,-.096,e,span,.241,1.39,CAST if i==0 else STONE)
			var outer=e+side*.62
			for h in [.48,.96,1.37]:block(0,h,outer,span,.066,.064,BRONZE if h==1.37 else CAST)
			for j in range(bays+1):
				var xx=j*span/bays-span*.5
				block(xx,.66,outer,.117,1.46,.104,CAST)
				block(xx,.079,outer,.251,.183,.244,IRON)
				if i==0:
					var t=Vector3(xx,0,side*4.9)
					for h in [.65,7.45]:
						block(t.x,h,t.z,.91,.79,.496,RUST)
						for a in [-1.,1.]:
							for b in [-1.,1.]:
								block(t.x+a*.35,h+b*.27,t.z+side*.273,.082,.083,.089,BRASS)
				if j%3==0 and j>0 and j<bays:
					drum(xx,1.97,outer,.062,3.27,CAST,6,.039)
					drum(xx,3.48,outer,.196,.072,IRON,8)
					drum(xx,3.701,outer,.153,.403,WINDOW,8,.188)
					drum(xx,3.92,outer,.237,.219,TEAL,8,0.)
			for j in 2:
				var point=Vector3(-span*.5,-.623-j*.54,e)
				var end=Vector3(span*.5,-.623-j*.54,e)
				tube(point,end,.192,CAST if j==1 else RUST,10)
				for k in bays:
					var point2=point.lerp(end,float(k)/bays)
					tube(point2,point2+Vector3(.122,0,0),.266,IRON)
					block(point2.x,-.71,e,.167,1.43,.657,CAST)
		pop()

func railkit():
	for i in 2:
		var z=-54.-i*5.
		for x in range(-66,67):
			var u=x*.942
			for sign_z in [-1.,1.]:
				block(u,.189,z+sign_z*1.025,.354,.034,.443,CAST)
				for edge in [-.187,.187]:
					block(u,.235,z+sign_z*1.025+edge,.107,.078,.065,IRON)
			if x%9==0:
				for a in [-1.,1.]:
					block(u,.27,z+1.096*a,.64,.076,.064,IRON)
		for s in [-1.,1.]:
			# The structural rail in yard.gd carries the wheel at .3785 m.
			# Its two polished shoulders are flush with that unbroken line,
			# including outside the station's 129 m fastening zone.
			for edge in [-1.,1.]:
				block(.0,.3575,z+s*1.025+edge*.075,266.,.042,.012,WHITE_METAL)
			for x in [-100.,-80.,-60.,-40.,-20.,20.,80.,100.]:
				if s==1.:
					drum(x,8.61,z,.094,1.14,CAST,7)
					for m in range(6):drum(x,8.25+m*.112,z,.187,.051,CREAM,8)
				block(x,7.76,z+.223*s,.125,.113,.629,IRON)
	# Support every trackside signal on its own weathered sill.
	for x in [-32.,29.,93.,-109.]:
		for s in [-1,1]:
			var z=-56.+s*6.2
			if x==29. and s>0: continue
			block(x,.281,z,.554,.56,.55,CONCRETE)
			drum(x,1.1,z,.102,1.72,CAST,8)
			for i in 4:drum(x,1.08+i*.229,z,.108,.097,WHITE if i%2 else RED,8)
			block(x,2.07,z,.661,.513,.126,INK)
			block(x,2.07,z+.071,.58,.369,.025,CREAM)
			block(x,2.07,z+.104,.42,.096,.042,RED)
