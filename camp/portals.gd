extends "res://camp/cartography.gd"
## Four regional landmarks. All dimensions are local relief-map units.
## Runtime lighting, worn paint, air fans, hoist and steam are in chart_scene.
const ICE_STEEL=Color("50677a")
const OXIDE=Color("965135")
const OCHRE=Color("ca8f4f")
const FROST=Color("bfccd4")
const STRIPE=Color("ece2bf")
const GRILL=Color("1d282e")
const SLATE=Color("464853")
const TILE=Color("9ba9ae")
const PORTHOLE=Color("ff9b45")
const BOARD=Color("6c5142")
const STRUT=Color("5c4940")
const STONE_DARK=Color("383b43")
const FAN_PLACES=[Vector3(-6.1,6.2,-6.8),Vector3(4.6,6.2,-8.2),Vector3(8.8,6.2,1.8)]
const EXHAUST={
	"seventh":[Vector3(11.5,11.7,-5.8)],
	"boreal":[Vector3(-13.4,6.1,1.5)],
	"basalt":[Vector3(-6.5,17.,-7.2),Vector3(4.6,14.,-9.6),Vector3(13.4,16.6,-1.6)],
	"delta":[Vector3(-10.,10.,-7.2)]
}

var built_gate=false

func throat(place:String):
	built_gate=true
	# Plinths are intentionally submerged at the edges of the paper relief.
	drum(.0,-1.,.0,16.8,2.7,STONE_DARK,26,15.78)
	drum(.0,.28,.0,15.62,.38,TILE,25)
	for k in 45:
		var az=rng.randf_range(.0,TAU)
		var r=rng.randf_range(14.6,17.85)
		var x=cos(az)*r
		var z=sin(az)*r
		var top=rng.randf_range(.26,1.32)
		block(x,-.36,z,rng.randf_range(1.,3.),top+1.,rng.randf_range(1.9,3.6),STONE,Vector3(.0,-az,.0))
		if k%3:block(x,top*.5+.05,z,1.36,.19,1.87,FROST,Vector3(.06,-az,.13))
	match place:
		"seventh":water_main()
		"boreal":ducts()
		"basalt":heat_well()
		"delta":tide_lock()
	yard_landscape(place)
	for k in range(7):
		var a=(k*.146-.411)
		var v=push_point(a)
		drum(v.x,1.8,v.z,.126,2.82,INK,6)
		drum(v.x,3.17,v.z,.252,.51,LAMP if k%2 else RED,6)

func push_point(a:float)->Vector3:
	return Vector3(sin(a)*14.95,1.,cos(a)*14.95)

func duct(a:Vector3,b:Vector3,r:float,shade:Color,studs:=4):
	var vec=(b-a).normalized()*r*.18
	tube(a,b,r,shade,10)
	for i in studs:
		var to=a.lerp(b,(i+.48)/float(studs))
		tube(to-vec,to+vec,r*1.21,STEEL,8)

func flank(x:float,z:float,height:float,shell:Color):
	var y=height*.5
	drum(x,y,z,1.,height,shell,12,.77)
	for f in [.23,.5,.8,1.]:drum(x,height*f,z,1.-f*.25,.36,RED if f==.8 else CAST,12)
	drum(x,height+.1,z,.82,.36,FROST,12)
	drum(x,height+.29,z,.67,.16,COAL,12)
	for side in [-.25,.25]:beam(Vector3(x+side,1.,z+.9),Vector3(x+side,height,z+.9),.095,STRUT)
	for i in int(height/.91):block(x,.83+i*.91,z+.9,.69,.101,.18,STRIPE)

func rail_bed(x:float,z:float,n:int,w:float):
	for j in n:
		var k=z+j*.83
		block(x,.32,k,w*2.+.97,.33,.35,BOARD)
		if not j%5:block(x+w+.31,.58,k,.55,.095,.36,SNOW)
	for s in [-1.,1.]:block(x+w*s,.646,z+(n-1)*.415,.17,.21,n*.83,INK)

func stairs(x:float,z:float,n:int,w:float,base:float):
	for i in n:
		var q=z-.52*i
		var top=base+i*.284
		block(x,top,q,w,.45,.54,CAST)
		block(x,top+.24,q,w-.25,.089,.2,FROST)
		if i%3==0:
			for s in [-1.,1.]:block(x+s*(w*.5-.095),top+.81,q,.14,1.78,.14,RUST)
	for s in [-1.,1.]:
		var sx=x+s*(w*.5-.095)
		beam(Vector3(sx,base+1.56,z),Vector3(sx,base+1.56+(n-1)*.284,z-(n-1)*.52),.164,OCHRE)

func tower(x:float,z:float,r:float,h:float):
	drum(x,1.1,z,r+1.,2.38,CONCRETE,20)
	drum(x,2.49,z,r+.86,.36,SNOW,20)
	drum(x,2.6+h*.5,z,r,h,BLUE,20)
	for n in 6:
		var y=2.48+h*n*.2
		drum(x,y,z,r+.19,.335,OCHRE if n in [2,3] else IRON,20)
		if n==3:drum(x,y+.22,z,r+.2,.126,STRIPE,20)
	drum(x,h+2.61,z,r+.34,.58,CAST,20)
	drum(x,h+3.,z,r+.39,.633,SNOW,20,1.19)
	drum(x,h+3.68,z,.86,.68,IRON,10)
	ring(Vector3(x,.0,z),r+.18,h+3.85,.106,RUST,24)
	for j in 16:
		var a=j*TAU/16.
		var start=Vector3(x+cos(a)*(r+.15),2.6,z+sin(a)*(r+.15))
		beam(start,start+Vector3.UP*(h+1.27),.121,INK)
	duct(Vector3(x,r,z+r+.58),Vector3(x,h+2.52,z+r+.58),.366,OXIDE)

func water_main():
	# The blue water towers straddle a cut-and-cover railway tunnel.
	tower(-7.8,-4.3,4.42,10.7)
	tower(.24,-9.2,3.95,7.7)
	rail_bed(.2,2.,20,1.42)
	block(.23,2.62,.87,10.1,5.5,5.83,STONE)
	block(.23,5.6,.87,10.6,.49,5.92,CAST)
	block(.23,5.96,.87,10.38,.31,5.85,SNOW)
	block(.23,2.68,3.86,5.4,4.71,.25,COAL)
	for i in 12:
		var span=5.27*sin((i+.4)*PI/12.)
		block(.23,4.75+.164*i,3.91,span,.23,.16,INK)
	for k in [-1.,1.]:
		block(.23+3.34*k,2.76,3.85,.92,5.43,1.9,CONCRETE)
		block(.23+3.34*k,4.87,4.83,.49,.73,.27,WINDOW)
		duct(Vector3(k*5.52,1.35,-5.),Vector3(k*5.52,1.35,14.),.62,RUST,7)
		block(k*5.52,1.95,6.5,.442,.21,14.,SNOW)
		stairs(k*5.56,11.6,9,2.1,.41)
	flank(11.5,-5.8,11.7,BRICK)
	roof(9.2,.43,6.27,7.,4.56,BRICK2,.03)
	roof(-9.5,5.2,5.9,7.,3.48,ICE_STEEL,.0)
	duct(Vector3(9.,4.,-7.),Vector3(-5.,4.,-7.),.45,BRASS,6)
	# A trussed walkway carries the metering line across the platform.
	for side in [-1.,1.]:
		var x=side*6.
		beam(Vector3(x,1.,7.),Vector3(x,7.17,7.),.395,INK)
		block(x,5.7,7.,3.4,1.82,2.2,BLUE)
		block(x,6.86,7.,3.71,.42,2.36,SNOW)
	for k in 10:
		var start=-6.+k*1.2
		beam(Vector3(start,6.27,7.3),Vector3(start+1.2,7.85,7.3),.18,RUST)
		beam(Vector3(start,7.85,7.3),Vector3(start+1.2,6.27,7.3),.18,BRASS)
	block(.0,6.17,7.2,12.8,.3,1.82,IRON)
	block(.0,8.,7.2,12.8,.36,1.91,SNOW)

func ducts():
	# Three independent intake rotors, one of them on the low plain. Tall
	# safety collars keep the fans out of the drifting snow.
	for place in FAN_PLACES:
		var x=place.x
		var z=place.z
		drum(x,2.8,z,4.36,6.13,ICE_STEEL,24,4.24)
		for y in [1.45,4.39,5.78]:drum(x,y,z,4.51,.45,CAST,24)
		drum(x,5.98,z,4.46,.31,SNOW,24)
		drum(x,6.20,z,3.95,.25,GRILL,24)
		for j in 12:
			var angle=TAU*j/12.
			var rx=x+cos(angle)*4.26
			var rz=z+sin(angle)*4.26
			block(rx,3.41,rz,.37,6.27,.51,IRON if j%3 else OCHRE,Vector3(.0,-angle,.0))
		ring(Vector3(x,0,z),4.34,7.05,.17,CAST,24)
		for j in 6:
			var a=j*PI/3.
			block(x+cos(a)*4.31,6.55,z+sin(a)*4.31,.17,1.1,.19,STRIPE)
	duct(Vector3(-5.5,3.,1.),Vector3(-5.5,3.,-7.),1.41,STEEL)
	duct(Vector3(3.1,2.9,2.),Vector3(9.,2.9,2.),1.36,BLUE)
	flank(-13.4,1.5,6.1,CAST)
	mast(-9.7,6.6,23.8)
	for support in [Vector3(-13.,.1,-1.),Vector3(4.,1.,8.),Vector3(-4.,.4,14.)]:
		wire(Vector3(-9.7,20.,6.6),support,.7,.09,IRON)
	roof(-.86,4.48,7.,9.9,6.11,SLATE,0.)
	stairs(-.82,15.1,13,4.2,.41)
	block(-.82,3.01,9.47,4.5,5.5,1.03,CAST)
	block(-.82,4.83,10.,3.7,1.63,.21,INK)
	block(-.82,5.45,10.21,3.71,.21,.26,PORTHOLE)
	for j in 3:
		beam(Vector3(3.35+1.74*j,1.,8.),Vector3(3.35+1.74*j,4.5,8.),.31,INK)
		duct(Vector3(3.35+1.74*j,3.34,6.1),Vector3(3.35+1.74*j,3.34,12.4),.472,OXIDE)
	for j in 3:
		var z=1.5+j*1.74
		block(-5.4,2.8,z,3.4,1.41,.35,OCHRE)

func propeller()->ArrayMesh:
	for j in 8:
		push(Vector3.ZERO,j*TAU/8.)
		block(2.21,.45,.0,3.1,.31,1.37,TILE,Vector3(-.42,.135,.05))
		block(3.53,.47,.0,.45,.35,1.34,OCHRE,Vector3(-.42,.135,.05))
		pop()
	drum(0.,.61,.0,.97,1.05,INK,12,.56)
	drum(0.,1.11,.0,.61,.36,RUST,12)
	return finish()

func heat_well():
	# Geothermal pipes arc around the brick workshops. Snow melts on the
	# upper vents, leaving the iron rims exposed.
	for coord in EXHAUST.basalt:
		var x=coord.x
		var z=coord.z
		var h=coord.y
		var r=4.48 if x<10. else 2.9
		drum(x,h*.32,z,r,h*.65,BRICK2,24,r*.57)
		drum(x,h*.792,z,r*.57,h*.35,OXIDE,24,r*.72)
		drum(x,h*.63,z,r*.60,.76,CAST,24)
		drum(x,h*.976,z,r*.774,1.1,IRON,24)
		drum(x,h+.06,z,r*.66,.14,INK,24)
		drum(x,h+.142,z,r*.47,.06,BRICK,24)
		for j in 18:
			var a=j*TAU/18.
			beam(Vector3(x+cos(a)*r,.7,z+sin(a)*r),Vector3(x+cos(a)*r*.57,h*.615,z+sin(a)*r*.57),.15,CAST)
			if j%3==1:
				block(x+cos(a)*r*.913,3.,z+sin(a)*r*.913,.36,2.37,.55,WINDOW,Vector3(.0,-a,.0))
	for group in [-1.,1.]:
		for i in 3:
			var x=group*(7.3+i*1.5)
			duct(Vector3(x,1.6,-3.),Vector3(x,1.6,9.4),.51,OXIDE if i else BRASS)
			duct(Vector3(x,1.6,9.4),Vector3(x,4.16,9.4),.48,OXIDE,2)
			duct(Vector3(x,4.16,9.4),Vector3(group*3.5,4.16,9.4),.51,BRASS,3)
	roof(.12,2.96,10.6,12.,7.52,BRICK,-.042)
	block(.0,3.1,9.11,6.31,5.36,1.25,IRON)
	block(.0,2.91,9.77,4.42,4.9,.35,GRILL)
	stairs(.0,14.92,9,4.61,.48)
	for side in [-1.,1.]:
		block(2.53*side,3.46,9.92,.366,4.18,.35,RED)
		for k in 4:block(4.*side,4.97,8.97-k*1.06,1.01,2.35,.65,PORTHOLE)
	flank(-13.38,.04,13.4,CAST)
	block(.0,6.03,10.31,7.28,.49,3.5,IRON)
	block(.0,6.38,10.31,7.3,.23,3.5,SNOW)
	for j in range(5):block(-1.6+j*.81,5.4,10.18,.57,.57,.56,LAMP)

func tide_lock():
	# Two water gates and paired overhead rails. The outer end is a wharf
	# with a timber sorting floor and racks running along it.
	block(.0,1.22,.0,13.8,2.,29.7,STONE)
	for side in [-1.,1.]:
		var x=5.9*side
		block(x,2.45,.0,2.31,1.22,29.,CONCRETE)
		block(x,3.16,.0,2.48,.21,29.,SNOW)
		for i in 11:block(x,3.47,-12.+i*2.4,.45,.76,.45,INK)
		for i in 2:
			var z=-7.5+i*10.3
			block(x,7.,z,1.38,9.13,3.,OCHRE)
			block(x,11.56,z,2.81,1.61,3.54,CAST)
			block(x,12.5,z,2.93,.33,3.61,SNOW)
			wire(Vector3(x,11.78,z),Vector3(x*1.63,1.6,z+5.24),.526,.17,INK)
	for i in 2:
		var z=-7.5+i*10.3
		block(.0,11.73,z,14.6,1.22,1.8,OXIDE)
		block(.0,12.55,z,14.6,.44,1.8,SNOW)
		block(.0,4.56,z,11.8,5.5,.96,ICE_STEEL)
		for x in range(-5,6,2):
			block(x,4.56,z+.52,.29,5.6,.31,BRASS)
			if abs(x)==3:beam(Vector3(x,5.7,z),Vector3(x,11.7,z),.17,INK)
	for i in 24:
		var z=-12.1+i*1.06
		block(.0,2.59,z,9.62,.32,.96,BOARD if i%2 else WOOD)
		if i%3==1:block(1.,2.82,z,6.86,.19,.33,FROST)
	stairs(.0,16.25,8,7.,.54)
	roof(-10.,.0,6.58,11.,5.3,ICE_STEEL,-.19)
	roof(10.57,-1.91,6.1,12.29,4.46,OXIDE,.113)
	flank(-10.,-7.2,10.,IRON)
	for k in 5:
		var x=7.65+k*1.06
		beam(Vector3(x,.7,5.1),Vector3(x,3.9,9.3),.29,INK)
		block(x,2.53,7.12,.8,.33,5.35,FROST,Vector3(-.64,0.,0.))

func rock_mound(x:float,y:float,z:float,rx:float,rz:float,h:float):
	var center=Vector3(x,y,z)
	var angle=rng.randf_range(-PI,PI)
	var axis=Vector3(cos(angle),0,sin(angle))
	var lower=[]
	var shape=[]
	for j in 13:
		var a=(j+rng.randf_range(-.14,.14))*TAU/13.
		var delta=Vector3(rx*cos(a),.0,rz*sin(a))*rng.randf_range(.72,1.08)
		lower.append(center+delta-Vector3.UP*2.62)
		shape.append(delta)
	for layer in 5:
		var upper=[]
		var q=layer+1
		for j in 13:
			var fraction=q/5.
			var offset=Vector3(shape[j])*[.96,.91,.86,.57,.28][layer]*rng.randf_range(.82,1.08)
			var level=[-.32,.24,.58,.76,.91][layer]
			var slope=shape[j].normalized().dot(axis)
			var wind=clampf(1.-fraction*.37,.63,1.)
			var dist=(slope*.172+rng.randf_range(-.084,.08))*wind
			var step=axis*rx*.245*fraction
			upper.append(center+Vector3.UP*((level+dist)*h)+offset+step)
		for j in 13:
			var next=(j+1)%13
			var face=Vector3(upper[j]-lower[j]).cross(upper[next]-lower[j]).normalized()
			var col=tint(STONE_DARK,.79,1.33)
			if face.y>.43 and layer>1:col=tint(FROST,.77,.97)
			elif face.y>.19:col=tint(STEEL,.66,1.02)
			if layer==4:col=tint(SNOW,.88,1.015)
			tri(lower[j],upper[j],upper[next],col)
			tri(lower[j],upper[next],lower[next],tint(col,.92,1.02))
		lower=upper
	var crown=center+Vector3.UP*h+axis*rx*.29
	for j in 13:tri(lower[(j+1)%13],lower[j],crown,tint(SNOW))

func spruce(x:float,z:float,ground:float,height:float):
	var asc=Vector3(rng.randf_range(-.063,.036),1.,rng.randf_range(-.042,.045))*height
	var bottom=Vector3(x,ground,z)
	tube(bottom-Vector3.UP*1.67,bottom+asc,.212,STRUT,5,.038)
	var color=Color("2c393c").lerp(Color("465359"),rng.randf_range(.02,.68))
	var start=rng.randf_range(.21,.34)
	var az=rng.randf_range(-.5,.5)
	for j in 19:
		var h=lerpf(start,.97,j/19.)
		var stem=bottom+asc*h
		var len=(1.-h)*(.25+.08*rng.randf())*height+.154
		var d=Vector3(cos(az),0.,sin(az))
		az+=2.39+rng.randf_range(-.156,.156)
		var tip=stem+d*len-Vector3.UP*(len*.61+rng.randf()*.211)
		var side=Vector3(d.z,0,-d.x)*len*.56
		var mid=Vector3(stem.lerp(tip,.54))
		var high=stem+Vector3.UP*height*.141
		var snow=FROST if j%4 else SNOW
		tri(high,mid+side,tip,tint(color))
		tri(high,tip,mid-side,tint(color))
		tri(mid+side,stem,tip-Vector3.UP*.49,tint(color,.71,1.13))
		tri(mid-side,tip-Vector3.UP*.46,stem,color)
		var over=high+Vector3.UP*.105
		tri(over,mid+side*.72+Vector3.UP*.141,tip+Vector3.UP*.102,tint(snow,.71,1.))
		tri(over,tip+Vector3.UP*.102,mid-side*.79+Vector3.UP*.12,tint(snow,.75,.92))
	tube(bottom+asc*.871,bottom+asc*1.088,height*.055,FROST,6,.017)

func roof(x:float,z:float,width:float,depth:float,h:float,color:Color,angle:float):
	super.roof(x,z,width,depth,h,color,angle)
	if width<5.71 or not built_gate:return
	push(Vector3(x,0.,z),angle)
	var half=width*.5
	var edge=depth*.5
	for a in [-1.,1.]:
		block(0,h+.59,a*(edge+.17),width+.85,.22,.22,CAST)
		for j in maxi(3,int(width/.871)):
			var px=-half+.38+j*.87
			block(px,h+.947,a*depth*.25,.056,.112,depth*.53,TILE,Vector3(.28*a,.0,.0))
			var spike=rng.randf_range(.36,1.49)
			beam(Vector3(px,h+.58,a*(edge+.194)),Vector3(px,h+.58-spike,a*(edge+.194)),.082,FROST)
		for n in 2:
			var x1=half*(1 if n else -1)
			block(x1,h*.5,a*(edge+.07),.27,h,.27,CAST)
		block(0.,h*.661,a*(edge+.05),width,.25,.23,STONE_DARK)
		if h>4.:
			for n in range(1,int(width/1.32)):
				var p=-half+1.32*n
				block(p,h*.79,a*(edge+.062),.96,h*.18,.14,INK)
				block(p,h*.79,a*(edge+.157),.79,h*.142,.08,LAMP if rng.randf()>.29 else BLUE)
				block(p,h*.79,a*(edge+.23),.091,h*.17,.09,INK)
				block(p,h*.7,a*(edge+.21),1.065,.097,.27,FROST)
	block(0.,h+1.03+depth*.078,0.,width+.76,.31,.46,STEEL)
	for j in 5:
		var px=rng.randf_range(-half,half)
		var pz=rng.randf_range(-edge,edge)
		block(px,h+1.18+(edge-absf(pz))*.119,pz,rng.randf_range(.47,1.26),.24,.86,FROST)
	pop()

func winch(point:Vector3,dir:float,rad:float):
	push(point,dir)
	drum(.0,1.23,.0,1.44,2.75,IRON,10)
	drum(.0,2.94,.0,1.82,.65,BRASS,12)
	block(0.,3.81,.0,2.64,1.77,1.86,OXIDE)
	block(-.2,4.8,0.,3.9,.235,2.94,SNOW)
	for k in [-1.,1.]:
		block(.63,4.26,k*.94,1.,.56,.21,LAMP)
		var p0=Vector3(.75,4.2,k*.78)
		var p1=Vector3(rad,8.42,k*.28)
		var p2=Vector3(-.41,9.05,.0)
		beam(p0,p1,.21,OCHRE)
		beam(Vector3(-.31,3.,k*.91),p2,.23,CAST)
		beam(Vector3(-1.62,4.2,k*.71),p2,.16,CAST)
		wire(p1,p2,.4,.089,INK)
		for i in 7:
			var p3=p0.lerp(p1,(i+.03)/7.)
			beam(p3,Vector3(p3.x+.86,p3.y+.52,-p3.z*.81),.11,IRON)
	beam(Vector3(rad,8.42,.0),Vector3(rad,2.,.0),.124,IRON)
	block(rad,2.02,.0,.66,1.1,.54,BRASS)
	pop()

func warehouse_boxes(x:float,z:float,n:int):
	for j in n:
		var place=Vector2(x+(j%3)*1.63,z+int((j%6)/3)*1.28)
		var h=.88+int(j/6)*1.23
		block(place.x,h,place.y,1.5,1.17,1.22,BOARD if j%2 else STRUT)
		for k in [-1.,1.]:block(place.x+k*.41,h,place.y,.079,1.19,1.24,INK)
		if j>n-5:block(place.x,h+.61,place.y,1.43,.13,1.07,FROST)

func yard_landscape(key:String):
	for j in 68:
		var a=rng.randf_range(-PI,PI)
		var r=rng.randf_range(15.32,31.28)
		var x=cos(a)*r
		var z=sin(a)*r
		if z>9. and (abs(x)<8.23 or key=="delta"):continue
		var base=rng.randf_range(.39,1.68)
		rock_mound(x,.43+.071*(r-16.),z,rng.randf_range(1.25,3.84)*base,rng.randf_range(1.67,3.56)*base,base*rng.randf_range(1.08,2.35))
	for j in 42:
		var angle=rng.randf_range(-3.41,.35)
		var r=rng.randf_range(26.,46.)
		var x=cos(angle)*r
		var z=sin(angle)*r
		rock_mound(x,.16+.076*(r-16.),z,rng.randf_range(4.2,9.86),rng.randf_range(4.6,8.74),rng.randf_range(2.83,7.24)+2.12)
	for j in (19 if key=="delta" else 66):
		var a=rng.randf_range(-3.41,1.) if j%4 else rng.randf_range(1.93,2.74)
		var r=rng.randf_range(18.7,36.4)
		var x=cos(a)*r
		var z=sin(a)*r
		if key=="delta" and z>6.:continue
		spruce(x,z,.69+.09*(r-14.),rng.randf_range(2.45,9.64))
	# Trestles, catenary and sleigh approach continue beyond the marker.
	if key=="seventh":
		rail_bed(.2,18.15,57,1.42)
		for k in 6:
			var z=16.22+9.02*k
			for b in [-1.,1.]:
				block(b*3.2,4.21,z,.21,8.36,.27,CAST)
				block(b*3.2,1.25,z,.81,2.46,.74,STONE)
			block(.0,8.25,z,7.25,.38,.54,IRON)
			block(.0,8.48,z,7.33,.17,.54,SNOW)
			if k<5:
				for i in [-1.,1.]:wire(Vector3(i*.81,8.05,z),Vector3(i*.81,8.05,z+9.02),.72,.125,CAST)
		warehouse_boxes(7.46,8.06,8)
		warehouse_boxes(-11.,10.1,5)
		winch(Vector3(-12.4,1.,10.2),-.53,5.3)
	elif key=="delta":
		winch(Vector3(10.2,.67,10.1),-.75,7.9)
		winch(Vector3(-11.7,.45,7.1),-2.47,6.8)
		for j in range(7):
			var z=13.+j*1.94
			block(.0,.79,z,6.7,.41,1.82,WOOD)
			for k in [-1.,1.]:
				drum(3.08*k,.94,z,.29,3.83,BOARD,6)
				drum(3.08*k,2.98,z,.32,.42,FROST,6)
		warehouse_boxes(1.67,15.4,7)
		for j in 4:
			push(Vector3(7.97+j*3.94,.0,14.2+j*2.14),.49)
			block(.0,1.,.0,3.14,1.81,10.,CAST)
			block(.0,1.84,.0,3.47,.62,11.,CONCRETE)
			block(.0,2.16,.0,3.5,.18,11.,SNOW)
			drum(0.,3.36,-.11,.58,2.16,OXIDE,8)
			pop()
	else:
		warehouse_boxes(-8.73,9.4,8)
		var first=Vector3.ZERO
		for j in 9:
			var p=Vector3(4.46+sin(.83*j)*1.74,5.63,13.1+5.78*j)
			block(p.x,p.y*.5,p.z,.29,p.y,.28,BOARD)
			block(p.x-.68,p.y-.24,p.z,1.68,.21,.32,CAST)
			block(p.x-1.37,p.y-.48,p.z,.73,.32,.63,WINDOW)
			if j>0:wire(first,p,.71,.12,IRON,9)
			first=p
		if key=="basalt":
			duct(Vector3(-6.41,2.32,8.),Vector3(-6.41,2.32,49.),.64,OXIDE,12)
			for j in 8:block(-6.41,1.18,13.7+j*4.38,1.74,1.87,.67,CONCRETE)
		else:
			winch(Vector3(-12.26,.77,-5.79),1.63,5.7)
