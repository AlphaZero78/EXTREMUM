extends "res://world/fittings.gd"
## Small structures actually present before a city exists.
const R=preload("res://camp/rules.gd")
const OAK=Color(.61,.405,.236,.77)
const ASHWOOD=Color(.46,.335,.27,.77)
const CANVAS=Color(.61,.493,.334,.8)
const FROZEN=Color(.55,.71,.76,.3)

func box_crate(p:Vector3,dim:Vector3,sacks:=false):
	var w=dim.x
	var h=dim.y
	var d=dim.z
	push(p)
	if sacks:
		drum(0,h*.41,0,w*.49,h*.77,CANVAS,8,w*.43)
		drum(0,h*.86,0,w*.43,h*.22,CREAM,8,w*.065)
		drum(0,h,0,.055,.103,WOOD)
		ring(Vector3.ZERO,w*.45,h*.64,.035,WOOD,8)
	else:
		box(Vector3(0,h*.5,0),dim,tint(ASHWOOD))
		for side in [-1.,1.]:
			for t in [-1.,1.]:
				block(side*(w*.5-.049),h*.5,t*d*.5,.104,h,.054,OAK)
				block(side*(w*.5-.111),h+.014,.0,.098,.049,d,OAK)
			beam(Vector3(-w*.5+.075,.062,side*d*.5),Vector3(w*.5-.075,h-.062,side*d*.5),.088,OAK,.052)
			for y in [.034,h-.034]:block(.0,y,side*d*.5,w,.064,.057,WOOD)
	pop()

func lantern_pole(p:Vector3,h:=3.1,direction:=1.):
	push(p)
	drum(0,h*.5,0,.065,h,INK,9)
	drum(0,.34,0,.123,.7,CAST)
	ring(Vector3.ZERO,.132,.67,.033,BRASS)
	beam(Vector3(0,h-.06,0),Vector3(.72*direction,h-.06,0),.064,IRON)
	beam(Vector3(0,h-.65,0),Vector3(.5*direction,h-.09,0),.048,BRASS)
	drum(.65*direction,h-.22,0,.052,.27,IRON)
	drum(.65*direction,h-.38,0,.131,.24,LAMP,8)
	drum(.65*direction,h-.24,0,.245,.16,BLUE,10,.061)
	drum(.65*direction,h-.516,0,.158,.067,IRON,10)
	pop()

func coal_bin(layers:int):
	for side in [-1,1]:
		for i in 5:
			block(side*2.65,.15+i*.274,.0,.22,.239,4.74,tint(WOOD))
			block(i*1.26-2.52,.78,-2.18,.231,1.66,.27,tint(IRON))
		for m in 3:block(side*2.78,.798,m*2.2-2.2,.21,1.68,.19,CAST)
	for y in 4:block(0,.26+y*.28,-2.34,5.25,.255,.18,ASHWOOD)
	drum(-1.93,2.,-1.06,.09,4.,IRON)
	for i in 5:
		var y=.88+i*.63
		beam(Vector3(-2.1,y,-1.24),Vector3(-1.72,y,-1.24),.083,BRASS)
	for j in layers*67:
		var x=rng.randf_range(-2.47,2.47)
		var z=rng.randf_range(-2.05,2.31)
		var r=rng.randf_range(.18,.53)
		var fall=1.-Vector2(x,z+.4).length()*.232
		var y=maxf(.1,.19+layers*.655*fall+rng.randf_range(-.14,.14))
		box(Vector3(x,y,z),Vector3(r,r*.94,r*1.3),tint(COAL,.53,1.49),Vector3(r,.9*x,.7*z))
	if layers>0:
		for i in 4:block(0,.16+i*.38,-.112,4.8-i*.75,.49,4.23-i*.64,tint(COAL),Vector3(.04,0,0))
	for side in [-1,1]:
		beam(Vector3(side*2.87,.35,-1.9),Vector3(side*2.23,3.43,-1.33),.147,CAST)
	beam(Vector3(-2.29,3.36,-1.37),Vector3(2.29,3.36,-1.37),.193,STEEL)
	lantern_pole(Vector3(2.47,0,2.),3.6,-1.)

func cart():
	var dye=Color(.576,.19,.123,.8)
	for x in [-1.75,1.75]:
		for side in [-1,1]:
			tube(Vector3(x,.55,side*1.08),Vector3(x,.55,side*1.3),.49,INK,16)
			tube(Vector3(x,.55,side*1.3),Vector3(x,.55,side*1.34),.19,STEEL,12)
	for z in [-1.14,1.14]:
		block(0,.057,z,7.1,.119,.088,CAST)
		block(0,.97,z,5.9,.24,.22,INK)
	for x in 10:block(-3.17+x*.7,.012,0,.285,.144,3.3,WOOD)
	block(0,1.0,0,5.83,.23,2.83,IRON)
	for i in 18:
		var x=-2.83+i*.333
		block(x,2.14,-1.34,.31,2.08,.14,tint(dye))
		if absf(x)>.85:block(x,2.14,1.34,.31,2.08,.14,tint(dye))
	for side in [-1,1]:
		block(2.88*side,2.14,0,.132,2.14,2.76,dye)
		for z in [-1.42,1.42]:
			for i in 5:
				var x=(i+1)*.577*side
				block(x,2.12,z,.07,2.32,.07,CAST)
			beam(Vector3(.93*side,1.17,z),Vector3(2.84*side,3.14,z),.097,CREAM)
		for x in [-2.82,2.82]:
			block(x,2.12,1.*side,.09,2.3,.09,STEEL)
		for j in 8:block(-2.59+j*.73,.83,side*1.28,.1,.3,.078,BRASS)
		block(0,3.21,side*1.4,6.,.15,.12,IRON)
	for i in 9:
		var u=(i-4.)*.13
		block(0,3.48-(1.-cos(u))*2.69,sin(u)*2.69,6.13,.121,.387,tint(ROOF),Vector3(u,0,0))
	for i in 5:
		var x=-2.87+1.427*i
		for j in 8:
			var u=(j-3.5)*.15
			block(x,3.57-(1.-cos(u))*2.69,sin(u)*2.69,.07,.051,.427,IRON,Vector3(u,0,0))
	block(-1.76,2.4,1.47,.92,.56,.04,CREAM)
	for z in [-1,1]:block(0,1.34,z*1.46,5.9,.061,.043,BRASS)
	for i in 5:block(-.19,.24+i*.186,2.68-i*.249,1.76,.08,.36,WOOD)

func piled_food(layers:int,car:bool):
	if car:cart()
	else:
		for i in 7:block(-2.17+i*.718,.104,0,.627,.232,4.4,tint(WOOD))
		for x in [-2.22,2.22]:
			block(x,1.29,-1.71,.19,2.58,.19,CAST)
			beam(Vector3(x,1.84,-1.7),Vector3(x*.65,2.54,-1.7),.096,IRON)
		block(0,2.65,-1.43,5.2,.12,2.1,ROOF,Vector3(-.089,0,0))
	for i in layers:
		for j in 6:
			var x=-1.94+j*.786
			if car:
				if i<=1:box_crate(Vector3(x,1.16+i*.573,.61),Vector3(.703,.584,.641),true)
				if absf(x)>.9:box_crate(Vector3(x,.038+i*.555,2.16),Vector3(.685,.557,.757),true)
			else:
				box_crate(Vector3(x,.28+i*.614,-.62),Vector3(.717,.627,.917),true)
				if j%2==1:box_crate(Vector3(x,.25+i*.523,.84),Vector3(.78,.51,.74))

func timber_stack(layers:int):
	for z in [-1.86,-.32,1.09]:
		block(0,.113,z,5.9,.229,.29,INK)
	for x in [-2.62,2.62]:
		for z in [-2.,1.59]:block(x,1.19,z,.16,2.43,.152,WOOD)
		beam(Vector3(2.6,2.25,-1.8),Vector3(-2.6,2.39,-1.8),.144,WOOD)
	for i in layers*3:
		for j in 6:
			var z=j*.49-1.04
			var length=rng.randf_range(4.42,5.34)
			var h=.34+i*.222
			var color=tint(ASHWOOD,.75,1.32)
			block(rng.randf_range(-.14,.15),h,z,length,.203,.429,color,Vector3(0,.021*rng.randf_range(-1.,1.),.006))
			for side in [-1,1]:
				block(side*length*.499,h,z,.02,.178,.379,OAK)
	for x in [-1.94,1.94]:
		var h=layers*.666+.3
		block(x,h,.18,.1,.055,3.12,INK)
		block(x,h*.5,1.71,.1,h,.058,INK)
		block(x,h*.5,-1.33,.1,h,.058,INK)
	for j in 9:
		var t=j*.46-1.83
		block(t,.12,2.38,.19,.076,.68,tint(OAK),Vector3(0,rng.randf_range(.27,1.41),.061))

func steel_scrap(layers:int):
	for side in [-1,1]:
		block(side*2.45,1.14,-1.82,.25,2.3,.25,RUST,Vector3(.07,0,.12*side))
		beam(Vector3(side*2.42,.91,-1.9),Vector3(side*1.65,2.35,-1.8),.12,IRON)
	block(0,2.38,-1.87,5.81,.211,.311,IRON)
	for i in layers*4:
		var pos=Vector3(rng.randf_range(-.421,.421),.156+.149*i,rng.randf_range(-.93,1.16))
		var a=rng.randf_range(-.441,.441)
		push(pos,a)
		var l=rng.randf_range(2.89,4.799)
		block(0,0,0,l,.21,.061,tint(CAST))
		for side in [-1.,1.]:block(0,side*.087,0,l,.033,.237,STEEL if i%2==0 else RUST)
		pop()
	for j in layers+1:
		var p=Vector3(-2.21+j*.75,.61,1.94)
		tube(p,p+Vector3(0,0,.212),.542,INK,16)
		for i in 8:
			var b=i*TAU/8.
			beam(p+Vector3(0,0,.247),p+Vector3(.47*sin(b),.47*cos(b),.247),.067,IRON)
		tube(p,p+Vector3(0,0,.34),.173,RUST,11)

func water_well():
	for j in 4:
		for i in 20:
			var a=(i+.5*(j%2))*TAU/20.
			block(1.51*sin(a),.15+j*.282,1.51*cos(a),.459,.276,.369,tint(STONE,.87,1.16),Vector3(0,a,0))
	drum(0,.77,0,1.36,.037,FROZEN,22)
	for x in [-1.93,1.93]:
		block(x,1.95,0,.24,3.97,.27,WOOD)
		beam(Vector3(x,2.87,0),Vector3(x*.52,3.89,0),.154,OAK)
		for z in [-.88,.96]:beam(Vector3(x,2.91,0),Vector3(x,3.76,z),.12,tint(OAK))
		for h in [.38,2.59,3.42]:block(x,h,0,.295,.089,.3,IRON)
	block(0,3.86,0,4.33,.247,.281,OAK)
	for side in [-1,1]:
		for i in 16:block(-2.34+i*.314,3.86,.702*side,.302,.102,1.55,tint(BLUE),Vector3(.35*side,0,0))
		block(.0,3.62,1.414*side,5.1,.086,.116,BRASS)
	tube(Vector3(-2.18,2.49,0),Vector3(2.43,2.49,0),.183,CAST,11)
	for j in 17:
		var x=-.667+j*.079
		tube(Vector3(x,2.49,0),Vector3(x+.072,2.49,0),.218+.089*sin(j*PI/17),OAK,12)
	beam(Vector3(.0,2.51,.32),Vector3(0,.75,.32),.032,INK)
	tube(Vector3(2.41,2.49,0),Vector3(2.41,1.92,.21),.052,STEEL)
	tube(Vector3(2.41,1.92,.21),Vector3(2.88,1.92,.21),.082,OAK)
	for i in 4:
		var x=-1.6+i*.78
		drum(x,.33,2.05,.28,.6,BLUE,10,.344)
		ring(Vector3(x,0,2.05),.349,.635,.039,CREAM,10)
		drum(x,.63,2.05,.308,.03,FROZEN)
	lantern_pole(Vector3(-2.36,0,1.76),2.93)

func yard_marker():
	# The red feed and the blue return meet the exposed valve.
	for f in [-.31,.31]:
		var paint=RED if f>0 else BLUE
		drum(f,.611,0,.157,1.22,paint)
		tube(Vector3(f,1.16,0),Vector3(f,1.16,.51),.145,paint)
		for y in [.15,.89,1.089]:drum(f,y,0,.193,.077,BRASS)
		drum(f,1.37,.19,.062,.48,INK)
		ring(Vector3(f,0,.19),.245,1.63,.037,BRASS,13)
		for i in 5:
			var a=TAU*i/5.
			beam(Vector3(f,1.63,.19),Vector3(f+.225*sin(a),1.63,.19+.225*cos(a)),.032,BRASS)
	block(0,.08,0,1.49,.155,1.356,CAST)

func canvas_lean():
	for i in [-1.,1.]:
		for j in [-1.,1.]:
			block(i*2.51,1.05,j*1.57,.09,2.1,.13,WOOD)
			beam(Vector3(i*2.52,2.,j*1.57),Vector3(i*3.18,0,j*2.21),.032,WOOD)
		block(0,2.23,.96*i,5.46,.078,1.989,CANVAS if i<0 else ASHWOOD,Vector3(.31*i,0,0))
		block(i*2.47,.94,0,.08,1.86,3.42,CANVAS)
		block(0,1.02,i*1.63,4.8,1.92,.05,CANVAS if i<0 else WOOD)
		for u in 9:block(-2.18+u*.54,2.28,.94*i,.039,.122,1.946,WOOD,Vector3(.31*i,0,0))
	block(.0,.89,1.7,1.12,1.82,.113,INK)
	block(1.27,1.72,1.69,.56,.31,.132,WINDOW)

func arrivals():
	for i in [-1.,1.]:
		for j in 2:
			push(Vector3(i*(5.+6.2*j),0,-39.57),.042*i)
			canvas_lean()
			pop()
		for j in 3:
			var p=Vector3(i*(1.43+rng.randf_range(.0,.51)),.121,-40.83+j*.72)
			box_crate(p,Vector3(.75,.62,.65))
		lantern_pole(Vector3(i*2.58,0,-36.11),4.2,-i)
	for k in range(-8,9):
		block(k*.381,.077,-39.21,.357,.149,4.52,tint(ASHWOOD))
	for i in 6:
		var x=16.84+i*.88
		box_crate(Vector3(x,.0,-41.06),Vector3(.84,.81,.79))
		if i<4:box_crate(Vector3(x,.82,-41.06),Vector3(.85,.765,.79))
func bed_place(fabric:int):
	block(0,.17,0,2.2,.27,1.04,WOOD)
	for x in [-.964,.964]:
		for z in [-.45,.45]:block(x,.208,z,.115,.415,.103,OAK)
	block(0,.35,0,1.94,.22,.893,CANVAS)
	var base=[BLUE,BRICK,WOOD][fabric%3]
	block(.169,.494,0,1.527,.122,.98,tint(base))
	block(-.713,.529,.019,.428,.183,.831,tint(CREAM),Vector3(-.072,0,.07))
	for x in [.101,.26,.742]:
		block(x,.566,0,.073,.028,.989,ASHWOOD if fabric%2 else CREAM)
