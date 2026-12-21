extends "res://world/forge.gd"
## Miniature landmarks in the chart's own scale. The working town retains
## its full sized models, camera and input state behind the regional chart.
func roof(x:float,z:float,width:float,depth:float,h:float,color:Color,angle:float):
	push(Vector3(x,0.,z),angle)
	block(0.,h*.5-.28,0.,width,h+.7,depth,color)
	block(0.,h+.26,0.,width+.49,.51,depth+.53,ROOF)
	for a in [-1.,1.]:
		block(0.,h+.72,a*depth*.25,width+.66,.42,depth*.59,SNOW,Vector3(.28*a,0.,0.))
		if width>3.5:
			for o in range(1,ceili(width/1.63)):
				block(-width*.5+o*1.43,1.6,a*(depth*.5+.064),.65,.93,.18,WINDOW if rng.randf()<.73 else GLASS)
	if width>5.:
		block(width*.26,h+.87,0.,.74,2.55,.77,BRICK2)
		block(width*.26,h+2.17,0.,.95,.19,.94,INK)
	pop()

func mast(x:float,z:float,h:float):
	for a in [-1.,1.]:
		for b in [-1.,1.]:
			beam(Vector3(a*2.,0.,z+b*2.)+Vector3.RIGHT*x,Vector3(x+a*.31,h,z+b*.31),.41,IRON)
	for i in 5:
		var y=h*.2*i
		var span=1.93-.3*i
		block(x,y,z,span*2.+.4,.36,span*2.+.3,CAST)
		for side in [-1.,1.]:
			beam(Vector3(x-span,y,z+span*side),Vector3(x+span-.3,y+h*.2,z+(span-.3)*side),.24,BRASS)
	drum(x,h+.26,z,.62,2.1,RUST,8)
	drum(x,h+1.67,z,.75,.66,FIRE,8)
	for a in [-1.,1.]:
		wire(Vector3(x,h*.81,z),Vector3(x+7.*a,0.,z-4.),.42,.09,CAST)

func throat(place:String):
	var deep=place in ["seventh","delta"]
	var rim=RUST if deep else BRASS
	drum(0.,1.,0.,13.,3.1,STONE,12,10.75)
	drum(0.,2.68,0.,10.76,.34,INK,12)
	for i in 12:
		push(Vector3.ZERO,i*PI/6.)
		block(0.,3.,-9.67,4.87,.97,1.46,CAST)
		block(0.,3.65,-10.21,3.53,.36,1.08,SNOW)
		block(0.,3.6,-8.17,2.99,.55,.52,WINDOW)
		block(-2.23,4.,-8.67,.52,3.44,2.42,rim)
		pop()
	for i in 2:
		var x=-5.5 if i==0 else 5.5
		block(x,7.,-3.,.99,12.,2.35,rim)
		beam(Vector3(x,2.,-8.),Vector3(x,12.,-3.),.57,INK)
		beam(Vector3(x,2.,3.),Vector3(x,12.,-3.),.76,CAST)
		wire(Vector3(x,12.,-3.),Vector3(x,1.,13.),1.75,.22,IRON)
	block(0.,13.,-3.,13.4,1.48,2.95,IRON)
	block(0.,13.84,-3.,13.49,.34,2.96,SNOW)
	for signum in [-1.,1.]:
		block(signum*1.78,.47,13.,.45,.75,14.,INK)
		roof(signum*13.3,6.,6.15,5.3,4.5,BRICK2,-signum*.18)
	if place=="boreal":mast(-10.,-9.,21.)
	if place=="seventh":
		for i in 3:drum(-12.+3.7*i,5.5,-10.,1.54,11.,IRON,10)
	if place=="basalt":roof(-11.,-11.,9.,5.,6.,BRICK,-.5)
	if place=="delta":
		for i in 2:drum(12.+4.*i,-.5,0.,1.8,7.,CAST,9)
		
func station():
	push(Vector3(0.,0.,-3.),-.23)
	for j in [-2.8,0.,2.8]:
		for side in [-.7,.7]:block(0.,.26,j+side,52.,.44,.28,INK)
	for k in 27:block(-26.+k*2.,.21,.0,.54,.43,8.13,WOOD)
	roof(.0,6.,33.,5.,4.2,BRICK2,.0)
	roof(.0,6.,6.,6.,9.9,IRON,.0)
	drum(0.,11.32,6.,1.6,1.1,BRASS,12,.5)
	block(0.,7.5,9.27,2.76,2.76,.41,LAMP)
	for k in 12:
		beam(Vector3(-15.+2.72*k,0.,-3.),Vector3(-15.+2.72*k,2.8,-3.),.31,BRASS)
	block(.0,3.,-3.,34.,.53,3.63,ROOF)
	block(.0,3.36,-3.,34.,.22,3.6,SNOW)
	for side in [-1.,1.]:
		for j in [0,1]:roof(side*(6.+10*j),12.,6.,3.5,2.9,BRICK,-.11)
		drum(18.*side,6.,6.,1.11,14.,RUST,10,.9)
		drum(18.*side,13.,6.,1.16,1.3,INK)
	pop()

func settlement(key:String,level:int)->ArrayMesh:
	if key=="home":
		station()
		if level:
			for i in mini(14,level):
				var ang=.27+i*.41
				var radius=24.+(i%2)*3.
				roof(cos(ang)*radius,sin(ang)*radius,rng.randf_range(4.63,7.6),3.5,rng.randf_range(2.6,5.),BRICK if i%2 else CAST,-ang)
	elif key in ["seventh","boreal","basalt","delta"]:throat(key)
	elif key=="radio" or key=="wind":
		mast(4.,-1.,23.25)
		roof(-4.,1.,9.,5.6,4.,IRON,.28)
	elif key in ["ridge","grey","springs","deep"]:
		roof(2.,3.,10.,6.,6.,BRICK2,.21)
		mast(-6.,-3.,15.)
		for i in 2:
			drum(8.+i*3.,4.,.0,1.42,10.+5.*i,IRON,8)
			drum(8.+i*3.,8.8+i*2.55,.0,1.6,1.1,BRASS,8)
		beam(Vector3(-6.,12.,-3.),Vector3(-14.,.3,4.),1.12,CAST)
	elif key in ["seed","south"]:
		for i in 4:roof(-9.+i*6.,.0,4.96,16.,3.1,BRASS,.0)
		for i in 2:drum(2.+i*4.97,4.,-8.,2.3,9.,STEEL)
	elif key in ["siding","arc"]:
		roof(-2.,-4.,21.,6.,5.4,IRON,.0)
		for track in 2:
			for i in 6:roof(-13.+5.*i,2.+4.*track,4.7,2.7,1.97,BRICK if i%3==0 else CAST,.0)
	else:
		for j in (8 if key in ["white","village","north","campus"] else 3):
			roof(-8.+(j%3)*7.6,-6.+int(j/3)*6.4,rng.randf_range(4.5,7.),4.2,4.2 if j==1 else 3.2,BRICK if j%3==1 else IRON,rng.randf_range(-.17,.17))
		mast(-2.,2.,9.6)
	return finish()
