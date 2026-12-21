extends "res://world/industrial/utility_shells.gd"
## Permanent landmarks of Huifeng. The detailed pass contains the small
## fittings; the profile, heat sources and load-bearing pieces stay at all
## distances. The surrounding yards in plants.gd own the town's live anchors.

func heating(fine:bool) -> void:
	# Two fire halls run south from the two flues. The vaults are closed at
	# the ends with fanlights, each directly under its own pair of vents.
	if not fine:
		block(0,.322,0,17.49,.833,12.374,CONCRETE)
		block(0,4.764,0,17.,8.6,12.,BRICK)
		block(0,1.151,0,17.17,.753,12.17,BURNT)
		block(0,1.558,0,17.43,.166,12.319,WASH)
		block(0,8.93,0,17.592,.368,12.479,BURNT)
		block(0,9.13,0,17.705,.158,12.49,COPING)
		block(0,9.442,6.246,17.748,.217,.368,BRONZE)
		block(0,9.523,6.411,17.768,.091,.177,IRON)
		for i in 8:
			block((i-3.5)*2.297,9.291,6.232,.13,.346,.281,IRON)
		for x in [-8.51,0.,8.51]:
			block(x,4.563,6.059,.697,9.129,.484,CLAY)
			block(x,8.693,6.144,.887,.499,.67,OXBLOOD)
			block(x,8.936,6.144,1.032,.107,.839,COPING)
		# The drain between the two crowns slopes to the rear gutter.
		block(0,9.324,0,.361,.194,12.582,BLACK)
	for side in SIDES:
		vault(4.25*side,fine)
		k.push(Vector3(0,0,0),side*PI*.5)
		for i in range(5):
			var x=-5.99+2.995*i
			if not fine:
				block(x,4.404,8.516,.433,8.771,.411,CLAY)
				block(x,.924,8.667,.691,1.857,.677,CONCRETE)
				block(x,1.95,8.667,.694,.142,.676,COPING)
				block(x,8.318,8.666,.688,.786,.611,BURNT)
				block(x,7.899,8.704,.781,.122,.758,WASH)
			elif absf(x)>5.9:
				vertical_drain(x-side*.34,8.819,8.96)
		for i in 4:
			var x=-4.5+i*3.
			if side>0. and i in [1,2,3]:continue
			warehouse_arc(Vector3(x,2.053,8.51),2.244,4.134,1.291,fine,i%2==0)
		k.pop()
	# The grate gallery and its inspection stairs remain accessible.
	loading_door(6.8,6.,2.543,4.272,fine)
	warehouse_arc(Vector3(2.742,3.791,6.01),3.489,2.572,1.528,fine,true)
	warehouse_arc(Vector3(6.8,5.193,6.01),2.732,1.334,1.193,fine,false)
	for x in [-5.9,-3.5,-1.1]:
		warehouse_arc(Vector3(x,4.418,6.008),2.118,2.112,1.063,fine,true)
	if fine:
		for x in [-8.1,.412,8.083]:
			vertical_drain(x,6.321,9.184)
		for i in 4:
			var x=1.199+i*2.237
			line(Vector3(x,8.928,6.267),Vector3(x,8.471,6.789),.071,IRON)
			disc(Vector3(x,8.411,6.79),Y,.216,.134,TIN,8)
			disc(Vector3(x,8.312,6.79),Y,.171,.073,WARM,8)

func vault(x:float,fine:bool) -> void:
	var c=Vector3(x,9.064,0.)
	var width=4.21
	var high=3.184
	var n=14
	for j in n:
		var a=PI*j/n
		var b=PI*(j+1)/n
		var p=c+X*(cos(a)*width)+Y*(sin(a)*high)
		var q=c+X*(cos(b)*width)+Y*(sin(b)*high)
		var up=(X*cos((a+b)*.5)+Y*sin((a+b)*.5)).normalized()
		if not fine:
			var start=k.v.size()
			# Oxidised copper outer skin over hot boiler vaults. The eaves
			# accumulate snow, with glazed skylight bands set into the crown.
			var glazing=j in [3,4,9,10]
			var tone=Color(.656,.303,.126,.20) if glazing else (OXBLOOD if j%3!=0 else RED)
			var z=Z*6.129
			face(p+z,p-z,q-z,q+z,tone,up)
			if glazing or j in [6,7]:roof_clear(start)
			for side in SIDES:
				var end=Z*6.081*side
				triangle(c+end,p+end,q+end,BURNT,side*Z)
				var mark=end+Z*side*.062
				var u=c.lerp(p,.769)+mark
				var v=c.lerp(q,.769)+mark
				triangle(c+mark,u,v,WARM if x<0 else GLASS,Z*side)
				if j%2==0:line(c+mark,u,.126,IRON)
				line(u,v,.148,BRONZE)
				line(p+end,q+end,.185,TRIM)
			if j in [3,5,9,11]:line(p-z,p+z,.157,STEEL)
			if j in [4,10]:line(p-z,p+z,.116,IRON)
			if glazing:
				for bay in [-4.49,-1.48,1.48,4.49]:
					line(p+Z*bay,q+Z*bay,.106,BASALT)
			for distance in [-5.984,-3.012,0.,3.012,5.984]:
				var plane=Z*distance
				line(p+plane,q+plane,.188,IRON)
		else:
			for distance in [-4.485,-1.572,1.572,4.485]:
				var plane=Z*distance
				line(p+plane,q+plane,.074,TIN)
			line(p-Z*6.128,p+Z*6.128,.053,BRONZE)
			for end in [-6.213,6.213]:
				var t=(p+q)*.5+Z*end
				disc(t,Z,.059,.198,BRASS,6)
				line(c.lerp(p,.435)+Z*end,c.lerp(q,.435)+Z*end,.08,BLACK)
	for z in [-2.203,2.203]:
		var anchor=Vector3(x,12.634,z)
		if not fine:
			disc(anchor-Y*.341,Y,1.148,1.128,IRON,16)
			disc(anchor+Y*.171,Y,1.214,.218,BRONZE,16)
			disc(anchor+Y*.329,Y,1.092,.173,BASALT,16)
		else:
			for i in 10:
				var arm=X*cos(i*PI*.2)+Z*sin(i*PI*.2)
				line(anchor+arm*1.117-Y*.411,anchor+arm*1.117+Y*.061,.117,STEEL)
		var start=k.v.size()
		fan(anchor+Y*.445,X,-Z,1.042,fine)
		roof_clear(start)
	if not fine:
		# Paired insulated returns are carried above the glass on saddles.
		for edge in SIDES:
			var start=k.v.size()
			var y=11.408
			var pipe_x=x+edge*3.243
			tube(Vector3(pipe_x,y,-5.33),Vector3(pipe_x,y,5.003),.214,COPPER,10,-1.,false)
			for side in SIDES:
				var z0=-5.7 if side<0 else 5.373
				var j=Vector3(pipe_x,y-.37,z0)
				tube(Vector3(pipe_x,9.349,z0),j,.214,COPPER,10,-1.,false)
				return_elbow(j-Z*side*.37,.37,Y,Z*side,.214,COPPER)
			for z in [-5.12,-3.,.0,3.,5.12]:
				disc(Vector3(pipe_x,y,z),Z,.288,.146,BASALT,10)
				block(pipe_x,11.047,z,.144,.846,.172,IRON)
			roof_clear(start)

func water(fine:bool) -> void:
	# Coated, rounded concrete shells stand on the wet apron. A high
	# pressurised tank towers over the intake and a pair of inspection
	# covers sit inside a continuous, brightly lined roof curb.
	if not fine:
		loft([
			[-.062,-5.748,5.748,6.3,1.18,1.18,CONCRETE],
			[.747,-5.748,5.748,6.3,1.18,1.18,PEACOCK],
			[1.08,-5.5,5.5,6.214,1.334,1.334,AZURE],
			[4.801,-5.5,5.5,6.214,1.334,1.334,WASH],
			[4.939,-5.738,5.738,6.413,1.386,1.386,VITREOUS],
			[5.256,-5.738,5.738,6.413,1.386,1.386,BASALT],
			[5.379,-5.426,5.426,6.168,1.38,1.38,COLD_GLASS],
			[6.347,-5.426,5.426,6.168,1.38,1.38,PEACOCK],
			[6.535,-5.851,5.851,6.459,1.49,1.49,AZURE],
			[6.832,-5.851,5.851,6.459,1.49,1.49,PEACOCK],
			[7.026,-5.676,5.676,6.258,1.38,1.38,PEACOCK]
		],5,true)
		for side in SIDES:
			for j in 8:
				block((j-3.5)*1.137,5.876,6.171*side,.09,1.269,.163,LINEN)
			for j in 9:
				block(5.431*side,5.841,(j-4)*1.175,.17,1.269,.092,LINEN)
			for j in [-1.,1.]:
				block(3.844*side,2.92,j*6.21,2.679,2.985,.215,COBALT)
			for i in range(3):
				var z=-4.+3.47*i
				k.push(Vector3(5.498*side,0,z),PI*.5*side)
				panel(Vector3(0,2.677,.063),X,Y,2.958,3.317,.995,.194,.035,LINEN,COBALT,4)
				k.pop()
		# An eyebrow supports the icicles baked into the seasonal ice batch.
		block(.0,6.172,6.371,11.076,.157,.576,PEACOCK)
		block(.0,6.217,6.642,11.121,.061,.117,VITREOUS)
		# The walkway fixtures use the same electrical channel as the
		# motor gauges. Blue glass is dark when only the hand pumps run.
		for z in [-4.,-.53,2.94]:
			block(5.85,6.991,z,.533,.219,2.348,IRON)
			block(6.101,6.945,z,.137,.134,1.637,Color(.595,.762,.811,.60))
		# The existing heat mains pass through the wall above the door.
		block(.0,3.972,6.276,2.043,1.067,.505,IRON)
		block(-4.975,5.191,6.249,2.438,1.073,.739,BASALT)
		for s in SIDES:
			disc(Vector3(-4.974+s*.541,5.19,6.723),Z,.537,.172,STEEL,12)
		# Aerial appearance remains asymmetric even head-on. Half-glazed
		# inspection covers and the lifting beam read above roof level.
		for side in SIDES:
			var z=side*2.935
			var disk=Vector3(.163,7.14,z)
			disc(disk,Y,2.477,.435,AZURE,24)
			collar(disk+Y*.262,X,-Z,2.458,2.222,.309,LINEN,24)
			var start=k.v.size()
			disc(disk+Y*.263,Y,2.204,.18,Color(.377,.702,.87,.70),24)
			for p in range(4):
				var direction=(X*cos(p*PI*.25)+Z*sin(p*PI*.25))*2.267
				line(disk+Y*.398-direction,disk+Y*.398+direction,.147,TEAL)
			disc(disk+Y*.477,Y,.394,.218,BRIGHT,12)
			roof_clear(start)
		for x in [-3.602,3.602]:
			block(x,7.231,.0,.32,.433,11.277,PEACOCK)
			for z in [-5.,0.,5.]:
				block(x,7.76,z,.628,1.45,.674,VITREOUS)
			block(x,8.379,0,.537,.242,11.029,AZURE)
		block(0,8.642,.0,8.336,.284,.624,MARIGOLD)
		block(0,8.836,.0,8.413,.119,.534,TEAL)
		block(1.239,8.941,.0,1.073,.303,1.037,COBALT)
		for x in [-3.58,3.58]:block(x,8.747,0.,.724,.538,.794,COBALT)
	else:
		for side in SIDES:
			var z=side*2.935
			var disk=Vector3(.163,7.575,z)
			bolts(disk,X,-Z,2.328,.047,TIN,18)
			collar(disk,X,-Z,1.153,1.103,.052,TIN,18)
			handrail(Vector3(-4.639,7.023,5.243*side),Vector3(4.639,7.023,5.243*side),.889,1.634,BRIGHT)
			handrail(Vector3(side*4.639,7.023,5.243),Vector3(side*4.639,7.023,-5.243),.889,1.634,BRIGHT)
			for j in range(3):
				var x=side*(1.864+j*.275)
				block(x,2.681,6.294,.111,3.791,.135,VITREOUS)
				block(x,2.681,-6.294,.111,3.791,.135,VITREOUS)
			for j in range(2):
				var near=Vector3(side*5.8,.63,.192+j*3.494)
				tube(near,near+Y*4.327,.084,STEEL)
				for i in 3:disc(near+Y*(.56+1.32*i),Y,.116,.177,TIN,8)
		ladder(Vector3(.211,.22,-6.698),-X,7.749,.614,OCHRE)
		for x in [-3.59,3.59]:
			for side in SIDES:
				var dx=x+side*.321
				for j in [-1,1]:disc(Vector3(dx,8.42,j*.317),X,.179,.097,TIN,10)
		for x in [-3.936,-2.491,-1.461,.0,1.461,2.491,3.936]:
			line(Vector3(x,6.356,6.418),Vector3(x,6.172,6.644),.09,BRIGHT)
	loading_door(.0,6.214,2.976,2.949,fine)
	k.push(Vector3(-3.6,0.,-8.201))
	surge_tank(fine)
	k.pop()

func surge_tank(fine:bool) -> void:
	# Keep the vent on the existing x/z centre and at 10.7 m.
	if not fine:
		disc(Y*.374,Y,1.94,.967,CONCRETE,16)
		disc(Y*3.099,Y,1.136,5.61,LIMESTONE,16)
		tube(Y*5.631,Y*7.174,1.34,PEACOCK,20,2.751)
		disc(Y*8.073,Y,2.751,1.966,AZURE,20)
		disc(Y*7.124,Y,2.894,.232,IRON,20)
		disc(Y*7.526,Y,2.781,.292,LINEN,20)
		disc(Y*8.926,Y,2.903,.292,PEACOCK,20)
		tube(Y*9.007,Y*10.283,2.971,AZURE,20,.714)
		disc(Y*10.361,Y,.716,.29,IRON,14)
		disc(Y*10.569,Y,.292,.309,TIN,12)
		for i in range(8):
			var n=Vector3(cos(i*PI*.25),0,sin(i*PI*.25))
			line(n*1.762+Y*.632,n*2.402+Y*6.871,.254,BASALT)
			line(n*1.177+Y*4.679,n*2.689+Y*6.983,.21,IRON)
			line(n*2.728+Y*7.29,n*2.728+Y*8.772,.081,COBALT)
	else:
		for i in range(16):
			var n=Vector3(cos(i*PI*.125),0,sin(i*PI*.125))
			line(n*2.943+Y*9.072,n*.679+Y*10.307,.052,BRIGHT)
			for y in [7.191,8.947]:disc(n*2.887+Y*y,n,.068,.082,BRASS,7)
		arc(Y*7.224,X,-Z,3.046,.078,BRIGHT,24)
		arc(Y*7.93,X,-Z,3.046,.051,STEEL,24)
		arc(Y*8.184,X,-Z,3.046,.052,OCHRE,24)
		for j in 12:
			var n=X*cos(j*PI/6.)+Z*sin(j*PI/6.)
			line(n*3.046+Y*7.211,n*3.046+Y*8.216,.049,TIN)
			line(n*2.622+Y*6.912,n*3.046+Y*7.211,.069,BASALT)
		ladder(Vector3(0,.451,-1.453),-X,5.41,.543,BRASS)
		ladder(Vector3(0,5.715,-3.076),-X,3.716,.543,BRASS)

func switching(fine:bool) -> void:
	# A stepped, raised switch room in the centre and two lower transformer
	# aisles leave a clear path to the existing suspended terminal leads.
	if not fine:
		block(.0,.265,.0,12.068,.744,9.474,CONCRETE)
		block(.0,2.698,.0,11.412,4.466,9.166,WASH)
		block(.0,.847,.0,11.743,.477,9.318,BASALT)
		block(.0,4.83,.0,11.857,.49,9.361,MARIGOLD)
		block(.0,5.173,.0,11.917,.232,9.506,IRON)
		# Rear porcelain cabinets share the east-west busbar gantry.
		block(.0,5.759,-.571,8.898,1.172,7.27,BASALT)
		block(.0,6.286,-.571,9.143,.248,7.54,STEEL)
		block(.0,6.591,3.817,4.654,3.662,2.079,WASH)
		for s in SIDES:
			block(s*2.101,4.621,4.682,.618,7.756,.491,BRONZE)
			block(s*2.091,5.887,4.806,.235,5.21,.426,MARIGOLD)
		block(.0,8.487,3.817,5.316,.269,2.557,BASALT)
		block(.0,8.736,3.606,4.472,.254,2.17,STEEL)
		# Vented switchgear cover. Its relief channels stay visible in snow.
		block(.0,8.991,3.566,3.953,.276,1.767,OCHRE)
		var start=k.v.size()
		block(.0,9.147,3.566,3.31,.085,1.379,BASALT)
		for j in range(6):
			block(0,9.256,3.064+j*.209,3.127,.053,.185,STEEL,Vector3(.749,0,0))
		for x in [-1.576,.0,1.576]:block(x,9.243,3.566,.076,.169,1.387,IRON)
		roof_clear(start)
		for side in SIDES:
			var post=Vector3(2.383*side,6.413,3.884)
			block(post.x,post.y,post.z,.21,3.763,.809,IRON)
			block(post.x,post.y,post.z,.231,3.612,.602,MARIGOLD)
			var duct=Vector3(side*3.538,5.903,4.14)
			tube(post+Y*.879,duct+Y*1.389,.183,IRON,10)
			tube(duct+Y*1.389,duct-Y*.649,.183,IRON,10)
			disc(duct+Y*.786,Y,.239,.267,STEEL,10)
			disc(duct-Y*.43,Y,.269,.171,BRONZE,10)
		for z in [-4.471,4.471]:
			for x in [-5.494,5.494]:
				block(x,2.833,z,.526,4.481,.547,BRONZE)
		# Full-size high contrast enamel fascia. Raised yellow horizontal
		# rails and black steel corner housings identify the switching deck.
		for x in [-4.371,4.371]:
			block(x,2.94,4.595,2.157,3.391,.21,IRON)
			for i in 5:block(x,1.587+i*.623,4.739,2.087,.181,.201,MARIGOLD,Vector3(.184,0,0))
		# A shallow clear roof admits light to the bus galleries.
		for x in [-1.618,1.618]:
			block(x,6.427,1.559,2.627,.171,1.764,GLASS)
			for z in [.637,2.485]:block(x,6.557,z,2.883,.213,.174,MARIGOLD)
		for side in SIDES:
			k.push(Vector3(5.715*side,0,.0),PI*.5*side)
			for j in range(4):
				var x=(j-1.5)*2.078
				block(x,3.277,.09,1.751,2.157,.175,PETROL)
				block(x,3.313,.183,1.382,1.262,.072,WARM if j%2==1 else DUSK)
			k.pop()
	else:
		for x in [-4.371,4.371]:
			for i in 18:block(x+(i-8.5)*.107,2.94,4.73,.034,3.002,.024,TIN)
			for s in SIDES:
				block(x+s*.91,2.94,4.816,.091,3.427,.114,BRASS)
				for j in 5:disc(Vector3(x+s*.91,1.617+j*.619,4.894),Z,.051,.044,BRIGHT,7)
		for side in SIDES:
			vertical_drain(5.206*side,-4.842,5.281)
			line(Vector3(side*2.11,6.431,.67),Vector3(side*2.11,6.431,2.429),.078,BRIGHT)
		for i in 3:
			var x=(i-1)*1.019
			panel(Vector3(x,5.96,4.896),X,Y,.869,.388,.056,.061,.052,IRON,AMBER)
			disc(Vector3(x,5.977,4.98),Z,.099,.108,HEADLIGHT,8)
	loading_door(0,4.698,3.22,3.982,fine)
	k.push(Vector3(0,0,-4.597),PI)
	for x in [-3.392,.0,3.392]:
		sash(Vector3(x,2.896,0.),2.615,2.676,4,fine,COBALT,WARM)
	k.pop()
	substation_frame(fine)

func substation_frame(fine:bool) -> void:
	# Lattice portal, suspended strings and three bent copper phase bars.
	# The local axes of all insulators follow their cross-arm pins.
	for side in SIDES:
		var bottom=Vector3(side*3.81,6.376,-2.772)
		var upper=Vector3(side*3.226,12.573,-2.772)
		if not fine:
			block(bottom.x,6.488,bottom.z,1.614,.403,1.632,OCHRE)
			for depth in SIDES:
				for across in SIDES:
					var foot=bottom+Z*depth*.64+X*across*.537
					var top=upper+Z*depth*.341+X*across*.341
					line(foot,top,.191,BASALT)
					for j in 3:
						var spot=foot.lerp(top,float(j)/3.)
						var next=foot.lerp(top,float(j+1)/3.)
						if across<0:
							line(spot,next+X*lerpf(1.074,.682,float(j+1)/3.),.106,BRASS)
							line(spot+X*lerpf(1.074,.682,float(j)/3.),next,.106,IRON)
						if depth<0:line(spot,next+Z*lerpf(1.28,.682,float(j+1)/3.),.121,OCHRE)
			block(upper.x,12.489,-2.794,.984,.318,.957,MARIGOLD)
			line(upper-Y*1.592,upper-X*1.419*side,.286,IRON)
			line(upper,Vector3(side*3.15,10.233,-.364),.213,BASALT)
		else:
			for j in range(4):
				var pos=bottom.lerp(upper,j/3.)
				block(pos.x,pos.y,pos.z,1.316-.131*j,.103,1.426-.151*j,STEEL)
			for t in SIDES:
				var foot=bottom+Z*.697+X*t*.543
				var head=upper+Z*.403+X*t*.34
				line(foot,head,.048,ENAMEL)
			ladder(bottom+Z*.859,X,6.006,.51,OCHRE)
	if not fine:
		block(0,12.644,-2.77,10.349,.389,.989,MARIGOLD)
		block(0,12.872,-2.773,10.393,.103,1.008,IRON)
		block(0,9.046,-2.771,7.634,.298,.674,BASALT)
		block(0,9.145,.011,6.671,.259,1.103,IRON)
		for x in [-4.854,4.854]:
			block(x,12.631,-2.771,.321,.573,1.123,BASALT)
	for x in [-4.854,4.854]:
		utility_beacon(Vector3(x,12.91,-2.773),SIGNAL,fine)
	for j in 3:
		var x=(j-1)*1.823
		var tip=Vector3(x,11.016,-2.77)
		var foot=Vector3(x,9.166,.414)
		if not fine:
			for anchor in [tip,foot]:
				var start=k.v.size()
				disc(anchor+Y*.717,Y,.156,1.521,IRON,8)
				for n in range(5):
					var p=anchor+Y*(n*.27+.157)
					tube(p,p+Y*.158,.431,VITREOUS,10,.258)
				disc(anchor+Y*.126,Y,.225,.223,COPPER,10)
				roof_clear(start)
			k.wire(tip+Y*.129,foot+Y*1.508,.457,.127,COPPER,10)
			var base=Vector3(x,6.381,-1.503)
			var crown=Vector3(x,8.864,-1.503)
			disc(base+Y*.951,Y,.541,1.85,COBALT,12)
			disc(base+Y*1.978,Y,.628,.195,IRON,12)
			pipe([base+Y*1.922,crown,crown+Z*1.548,crown+Z*1.548+Y*.397],.151,COPPER)
		else:
			for anchor in [tip,foot]:
				for n in 5:disc(anchor+Y*(.361+n*.268),Y,.228,.066,STEEL,10)
			for y in [6.827,7.641,8.139]:
				disc(Vector3(x,y,-1.502),Y,.581,.096,BRIGHT,12)

func mill(fine:bool) -> void:
	# Long ferrous plates and a run of north-light machine bays. Only the
	# large door faces the gantry; the other aisles use ribbon glazing.
	if not fine:
		block(0,.303,0,17.346,.772,12.319,CONCRETE)
		block(0,4.471,0,17.,7.982,12.,BURNT)
		block(0,1.043,0,17.21,1.046,12.162,BRICK)
		block(0,1.586,0,17.345,.131,12.312,WASH)
		block(0,8.547,0,17.549,.371,12.421,OXBLOOD)
		block(0,8.636,6.297,17.285,.206,.358,IRON)
		block(0,8.734,6.492,17.314,.113,.116,BRONZE)
	# Full-height metal web posts on the long faces make the mill read as
	# a single span, not a residence with repeated window openings.
	for side in SIDES:
		k.push(Vector3(.0,0.,side*6.),.0 if side>0 else PI)
		for j in range(7):
			var x=(j-3)*2.791
			if not fine:
				block(x,4.302,.073,.223,8.426,.379,BASALT)
				block(x,4.384,.285,.361,8.312,.122,OXIDE)
				block(x,.727,.214,.587,1.43,.491,STEEL)
			else:
				for y in [1.619,4.322,7.65]:
					block(x,y,.354,.359,.468,.066,TIN)
					for dz in [-.129,.129]:disc(Vector3(x,y+dz,.402),Z,.035,.036,NICKEL,6)
		for i in range(6):
			var x=(i-2.5)*2.791
			if side>0 and i==4:
				loading_door(x,.0,2.51,4.057,fine)
				sash(Vector3(x,6.71,.0),2.297,1.427,3,fine,BASALT,WARM)
			elif side>0 and i in [0,1]:
				sash(Vector3(x,6.661,.0),2.321,1.621,3,fine,BASALT,DUSK)
			else:
				sash(Vector3(x,4.57,.0),2.428,5.106,3,fine,BASALT,WARM if i in [0,3,5] else GLASS)
		k.pop()
	for side in SIDES:
		k.push(Vector3(8.5*side,.0,.0),PI*.5*side)
		for j in range(4):
			var x=(j-1.5)*3.901
			if not fine:
				block(x,4.251,.061,.316,8.439,.25,IRON)
				block(x,4.366,.209,.156,8.153,.131,OXBLOOD)
			else:
				for y in [2.2,7.3]:block(x,y,.293,.32,.611,.084,BRIGHT)
		for j in range(3):
			sash(Vector3((j-1)*3.901,4.422,.0),3.463,4.72,4,fine,IRON,GLASS if j==2 else WARM)
		k.pop()
	for j in range(3):daylight_bay(j,fine)
	# Keep the lower edge of the suspended blank over two metres off the
	# ground, leaving headroom above the replacement pipe rack.
	var p=Vector3(2.918,3.806,7.762)
	var r=1.497
	rim_with_spokes(p,r,.452,9,OXIDE,fine)
	if not fine:
		for i in 22:
			var a=i*TAU/22.
			var pos=p+(X*cos(a)+Y*sin(a))*r
			block(pos.x,pos.y,pos.z,.303,.214,.432,STEEL,Vector3(0.,0.,a))
		for s in SIDES:
			for dz in SIDES:
				line(p+X*.887*s+Y*.967+Z*.294*dz,p+Y*2.126,.061,BRASS)
		k.wire(p-X*1.531,p-X*4.485+Y*.273+Z*1.197,.613,.026,BLACK,7)
	else:
		for s in SIDES:
			disc(p+X*.906*s+Y*.961+Z*.24,Z,.141,.212,NICKEL,10)
			for j in 7:
				var spot=p.lerp(p+Y*2.126,float(j)/7.)+(X*.887*s+Y*.967+Z*.294)*(1.-float(j)/7.)
				disc(spot,Z,.049,.113,TIN,6)

func daylight_bay(index:int,fine:bool) -> void:
	var z=6.-4.*index
	var rise=2.453
	var base=8.611
	var incline=-atan2(rise,4.)
	var span=sqrt(rise*rise+16.)
	if not fine:
		block(.0,base+rise*.5,z,17.02,rise,.143,BASALT)
		for i in 8:
			var x=(i-3.5)*2.098
			block(x,base+rise*.5,z+.081,1.942,rise-.309,.087,WARM if (i+index)%5!=1 else GLASS)
			block(x,base+rise*.5,z+.163,2.061,.068,.127,IRON)
		# Raking upstands cast deep shadows between direct-glazed ridges.
		block(.0,base+rise*.5,z-2.,17.634,.183,span+.324,ZINC,Vector3(incline,0,0))
		block(.0,base+rise+.071,z,17.851,.274,.366,OXIDE)
		block(.0,base+rise+.093,z+.189,17.913,.137,.103,MARIGOLD)
		if index<2:
			for s in SIDES:
				var pos=Vector3(s*4.993,base+rise*.5+.152,z-2.)
				k.box(pos,Vector3(4.311,.146,1.345),WARM,Vector3(incline,0,0))
				for j in 5:
					var post=pos+X*(j-2)*1.042+Y*.087
					k.box(post,Vector3(.104,.077,1.381),IRON,Vector3(incline,0,0))
				for j in SIDES:
					var trim=pos+Vector3(.0,.071,0.)+Vector3(.0,.0,.657*j).rotated(X,incline)
					k.box(trim,Vector3(4.36,.165,.119),IRON,Vector3(incline,0,0))
		block(.0,base+.119,z-4.,17.66,.248,.261,IRON)
		for edge in SIDES:
			var x=8.511*edge
			var a=Vector3(x,base,z-4.)
			var b=Vector3(x,base,z)
			var c=Vector3(x,base+rise,z)
			triangle(a,b,c,BRICK,X*edge)
			line(a,c,.212,OXIDE)
			line(c,b,.217,TIN)
			line(a,b,.168,BASALT)
		for x in [-7.951,-3.862,0.,3.862,7.951]:
			line(Vector3(x,base+.152,z-4.),Vector3(x,base+rise+.17,z),.122,IRON)
	else:
		for j in 20:
			var x=(j-9.5)*.856
			if index<2 and absf(x)>2.731 and absf(x)<7.326:
				for s in SIDES:
					var p=Vector3(x,base+rise*.5+.116,z-2.)+Vector3(0.,0.,1.593*s).rotated(X,incline)
					k.box(p,Vector3(.038,.063,1.795),STEEL,Vector3(incline,0,0))
			else:
				block(x,base+rise*.5+.116,z-2.,.038,.063,span+.319,STEEL,Vector3(incline,0,0))
		for i in 8:
			var x=(i-3.5)*2.098
			for s in SIDES:
				block(x+s*.351,base+rise*.5,z+.137,.039,rise-.197,.044,IRON)
			for yy in [-.611,.611]:
				block(x,base+rise*.5+yy,z+.142,2.111,.037,.049,TIN)

func colliery(fine:bool) -> void:
	# West of the open bins, two winding wheels sit on a raked headframe.
	# The stockpile is a separate mesh and no fixed coal is drawn over it.
	# Leave room along the north edge for the legacy fan plant and
	# overhead lines in the existing westfield and gridline batches.
	k.push(Vector3(-12.811,.0,1.407),PI*.5)
	if not fine:
		block(0.,.241,.0,7.619,.568,6.345,CONCRETE)
		block(0.,2.658,.0,7.387,4.865,6.074,BEDROCK)
		block(0.,3.066,.0,7.439,3.513,6.183,BRICK)
		block(0.,5.111,.0,7.681,.327,6.411,IRON)
		block(0.,5.378,.0,7.511,.254,6.177,BASALT)
		for s in SIDES:
			for i in range(4):
				var x=[-3.53,-1.737,1.737,3.53][i]
				block(x,2.677,s*3.122,.201,4.692,.241,BRONZE)
				block(x,1.124,s*3.176,.467,1.694,.415,CONCRETE)
			for i in range(3):
				block(s*3.714,2.541,(i-1)*2.495,.239,5.08,.332,BASALT)
	loading_door(.0,3.132,3.088,3.822,fine)
	for s in SIDES:
		sash(Vector3(s*2.648,3.487,3.101),1.366,1.946,2,fine,IRON,GLASS)
		k.push(Vector3(0.,.0,-3.111),PI)
		sash(Vector3(s*2.648,3.487,.0),1.329,1.99,2,fine,IRON,GLASS)
		k.pop()
	k.push(Vector3(-3.726,0,0),-PI*.5)
	sash(Vector3(.0,3.441,.0),4.052,1.802,5,fine,BASALT,WARM)
	k.pop()
	k.pop()
	var axis=Vector3(-13.206,16.383,.136)
	for s in SIDES:
		var leg=Vector3(-12.932+s*2.544,5.27,1.469)
		var post=axis+X*s*2.136-Y*1.111
		for t in SIDES:
			var bottom=leg+Z*t*3.336
			var upper=post+Z*t*1.941
			if not fine:
				block(bottom.x,5.528,bottom.z,.947,.688,.869,TIN)
				line(bottom,upper,.402,OXIDE)
				line(bottom+X*s*.202,upper+X*s*.202,.121,OCHRE)
				for j in 4:
					var m=bottom.lerp(upper,j*.25)
					var next=bottom.lerp(upper,(j+1)*.25)
					var dx=lerpf(5.088,4.272,(j+1)*.25)
					var dz=lerpf(6.672,3.882,(j+1)*.25)
					if t<0:
						line(m,m+Z*lerpf(6.672,3.882,j*.25),.167,IRON)
						line(m,next+Z*dz,.183,OXIDE)
						line(m+Z*lerpf(6.672,3.882,j*.25),next,.141,STEEL)
					if s<0:
						line(m,m+X*lerpf(5.088,4.272,j*.25),.157,IRON)
						line(m,next+X*dx,.143,OXIDE)
						line(m+X*lerpf(5.088,4.272,j*.25),next,.124,OXIDE)
			else:
				for j in range(1,4):
					var tie=bottom.lerp(upper,j*.25)
					block(tie.x,tie.y,tie.z,.529,.684,.477,TIN)
					for up in SIDES:disc(tie+Y*up*.161+X*s*.288,X,.061,.115,BRASS,6)
			if not fine:
				# The bearing block is fixed to two girders. The wheels turn
				# clear of the outer rail and the shaftways below.
				block(axis.x+s*2.126,15.509,axis.z+t*2.098,.352,.968,.51,IRON)
				line(post+Z*t*2.088,axis+Z*t*2.081-Y*.07,.221,TIN)
		if not fine:
			block(axis.x+2.142*s,14.998,axis.z,.321,.352,4.612,IRON)
			block(axis.x,15.066,axis.z+s*2.105,4.901,.417,.414,MARIGOLD)
			block(axis.x,15.839,axis.z+s*2.099,.589,1.58,.533,BRONZE)
		for t in SIDES:
			utility_beacon(axis+X*s*2.122+Z*t*2.098-Y*.391,SIGNAL,fine)
		var hub=axis+Z*s*1.091
		var rim=1.746
		rim_with_spokes(hub,rim,.428,10,MARIGOLD,fine)
		if not fine:
			for offset in [-.094,.094]:
				line(hub-X*1.708+Z*offset,Vector3(axis.x-1.706,5.434,hub.z+offset),.084,BLACK)
				line(hub+X*1.704+Z*offset,Vector3(axis.x+1.704,5.469,hub.z+offset),.084,BLACK)
			# Open middle slot through the head deck; no beam crosses a rope.
			block(hub.x,5.526,hub.z,4.145,.253,1.225,BASALT)
			for edge in SIDES:block(hub.x+edge*1.944,5.716,hub.z,.257,.198,1.348,IRON)
			collar(hub,X,Y,1.786,1.704,.286,BLACK,24)
		else:
			for edge in SIDES:
				collar(hub+Z*.214*edge,X,Y,1.833,1.744,.096,OCHRE,24)
				bolts(hub+Z*.271*edge,X*edge,Y,1.776,.034,BRIGHT,18)
	if not fine:
		disc(axis,Z,.239,4.991,IRON,12)
		for s in SIDES:
			disc(axis+Z*2.227*s,Z,.386,.461,STEEL,12)
			disc(axis+Z*2.511*s,Z,.203,.179,MARIGOLD,10)
		# The central tippler protects the hoist shaft.
		for s in SIDES:
			var m=Vector3(axis.x,9.138,1.014+2.589*s)
			block(m.x,m.y,m.z,4.754,1.366,.283,COBALT)
			for i in 6:
				block(m.x+(i-2.5)*.69,m.y,m.z+.158*s,.511,.777,.108,GLASS if i in [0,5] else WARM)
		# Side panels flank the winding ropes; a projecting front porch
		# carries the inspection lamps clear of the drop chute.
		for side in SIDES:
			block(axis.x+side*2.293,9.147,1.01,.177,1.417,5.084,OXIDE)
			block(axis.x+side*2.327,9.964,1.01,.384,.209,5.741,IRON)
			block(axis.x,9.914,1.01+side*2.685,4.955,.314,.498,BASALT)
		block(axis.x,8.427,3.897,5.108,.153,.87,MARIGOLD)
		for j in range(3):
			block(axis.x+(j-1)*1.614,8.246,4.16,.577,.184,.266,WARM)
		block(-10.901,7.626,1.13,.468,2.392,1.104,IRON)
		block(-11.687,7.382,1.942,1.41,1.102,.714,OXIDE)
		block(axis.x,11.007,axis.z,1.003,10.479,1.172,IRON)
		for i in range(8):
			block(axis.x,6.632+i*1.013,axis.z,1.361,.163,1.424,STEEL)
	else:
		ladder(Vector3(-16.237,.183,2.781),Z,5.264,.641,BRASS)
		ladder(Vector3(-16.077,5.516,.817),Z,9.669,.617,OCHRE)
		for y in [6.314,8.061,9.902,11.728,13.47,14.916]:
			arc(Vector3(-16.077,y,.817),Z,-X,.433,.052,TIN,8,.0,PI)
			for side in SIDES:
				line(Vector3(-16.078,y,.817+side*.431),Vector3(-15.398,y,.817+side*.431),.084,IRON)
		for s in SIDES:disc(axis+Z*s*2.604,Z,.148,.096,BRASS,8)

func instrument_house(fine:bool) -> void:
	# A blue steel instrument tower stands proud of a low limestone wing.
	# Its real meridian opening is built from two off-centre spherical
	# shells. There are no coplanar plates drawn over a solid hemisphere.
	if not fine:
		block(.0,.302,.0,14.36,.743,10.171,CONCRETE)
		block(.0,2.953,.0,13.904,5.456,9.812,LIMESTONE)
		block(.0,.864,.0,14.108,.461,10.079,COBALT)
		block(.0,5.458,.0,14.376,.473,10.211,COBALT)
		block(.0,5.797,.0,14.531,.203,10.319,LIMESTONE)
		block(-3.762,6.292,-.818,6.333,1.196,8.077,BRICK)
		block(-3.759,7.876,-.816,6.213,2.179,8.031,WASH)
		block(-3.766,8.964,-.813,6.539,.412,8.24,COBALT)
		block(-3.761,9.258,-.812,6.686,.18,8.414,LIMESTONE)
		# A zinc-clad equipment plinth supports the north-west weather mast.
		block(-5.,9.519,-3.6,2.518,.619,2.338,IRON)
		# Bright coping and a real low parapet around the upper work deck.
		for side in SIDES:
			block(-3.763+side*3.231,9.434,-.819,.167,.255,8.34,COBALT)
			block(-3.763,9.434,-.819+side*4.053,6.576,.255,.176,COBALT)
			block(-3.763,9.616,-.819+side*4.053,6.644,.147,.266,LIMESTONE)
		block(-3.398,9.523,1.176,3.374,.444,2.429,BRONZE)
		block(-3.398,9.879,1.176,3.011,.373,2.06,WARM)
		for x in [-4.861,-3.873,-2.919,-1.938]:
			block(x,10.041,1.176,.121,.184,2.254,COBALT)
		for z in [.111,1.176,2.221]:
			block(-3.398,10.044,z,3.149,.184,.105,COBALT)
		block(0.,6.232,4.337,5.342,1.662,1.312,COBALT)
		block(0.,7.115,4.471,5.723,.239,1.824,LIMESTONE)
		for x in [-2.228,2.228]:
			block(x,3.211,4.924,.534,6.291,.597,COBALT)
			block(x,3.133,5.264,.331,6.11,.236,VITREOUS)
		for x in [-4.711,4.633]:
			block(x,4.341,4.973,3.212,1.885,.213,WARM if x<0 else GLASS)
			for j in range(4):block(x+(j-1.5)*.678,4.323,5.122,.121,2.103,.186,COBALT)
	else:
		ladder(Vector3(-6.121,.44,-5.399),-X,9.021,.572,BRONZE)
		for x in [-4.367,-3.398,-2.429]:
			block(x,10.053,1.176,.063,.084,2.017,TIN)
		for x in [-6.617,6.617]:
			vertical_drain(x,5.244,5.796)
			for y in [1.473,2.266,3.149,4.078,4.984]:block(x,y,5.096,.223,.087,.316,BRONZE)
		for j in 11:
			block(-5.956+j*1.199,.91,5.029,.807,.244,.147,STEEL)
		for side in SIDES:
			for j in 13:
				block(side*2.247,.634+j*.372,5.386,.252,.04,.065,BRIGHT)
		for x in [-2.252,2.252]:
			for j in 5:block(x,.667+j*1.033,5.391,.394,.112,.072,BRASS)
		for x in [-4.711,4.633]:
			block(x,4.32,5.177,3.196,.071,.086,TIN)
	for side in SIDES:
		k.push(Vector3(6.962*side,0.,-.021),side*PI*.5)
		for j in 3:
			var pos=Vector3((j-1)*2.874,3.208,0.)
			sash(pos,2.381,3.459,3,fine,COBALT,WARM if j%2==1 else COLD_GLASS)
		k.pop()
		k.push(Vector3(-3.733,7.826,-.823+4.022*side),.0 if side>0 else PI)
		sash(Vector3.ZERO,5.491,1.593,7,fine,COBALT,WARM)
		k.pop()
	k.push(Vector3(-6.872,7.831,-.821),-PI*.5)
	sash(Vector3.ZERO,7.221,1.577,11,fine,COBALT,GLASS)
	k.pop()
	k.push(Vector3(.0,.0,-4.92),PI)
	for x in [-4.491,.0,4.491]:sash(Vector3(x,3.27,.0),3.652,3.563,4,fine,COBALT,COLD_GLASS)
	k.pop()
	loading_door(.0,4.916,3.167,4.272,fine)
	weather_tower(fine)
	var dome=Vector3(3.143,9.479,-.121)
	if not fine:
		disc(dome-Y*2.079,Y,3.62,3.389,COBALT,32)
		disc(dome-Y*1.724,Y,3.865,1.397,IRON,32)
		for y in [-2.512,-.958]:
			disc(dome+Y*y,Y,3.996,.203,LIMESTONE,32)
		disc(dome-Y*.619,Y,3.829,.521,COBALT,32)
		disc(dome-Y*.329,Y,4.071,.251,BRONZE,32)
		disc(dome-Y*.092,Y,4.112,.242,STEEL,32)
		disc(dome+Y*.059,Y,3.924,.208,COBALT,32)
		disc(dome-Y*3.166,Y,3.928,.493,COBALT,32)
	else:
		for y in [-3.392,-2.937,-.483]:
			arc(dome+Y*y,X,Z,3.949,.067,BRASS,32)
		for j in 32:
			var ray=X*cos(j*TAU/32.)+Z*sin(j*TAU/32.)
			for h in [-2.534,-.973]:
				disc(dome+Y*h+ray*3.993,ray,.045,.083,BRASS,6)
	drum_glazing(dome-Y*1.727,3.913,1.402,28,fine)
	meridian(dome,3.784,fine)

func meridian(o:Vector3,r:float,fine:bool) -> void:
	var half=.656
	var end=acos(half/r)
	var segments=18
	for side in SIDES:
		var u=X*side
		var edge_dir=Vector3(.0,.0,1.)
		for j in segments:
			var phi=(j+1)*PI/segments
			var next_dir=Vector3(0,sin(phi),cos(phi))
			var nodes=9
			var basis0=o+u*r
			var basis1=o+u*r
			for row in range(1,nodes+1):
				var theta=row*end/nodes
				var n=u*cos(theta)
				var a=o+(n+edge_dir*sin(theta))*r
				var b=o+(n+next_dir*sin(theta))*r
				var normal=(n+(edge_dir+next_dir).normalized()*sin(theta)).normalized()
				if not fine:
					if row==1:triangle(basis0,a,b,LIMESTONE,normal)
					else:face(basis0,a,b,basis1,VITREOUS if row!=6 else LIMESTONE,normal)
					if row in [5,8]:line(a,b,.073,STEEL)
					if row==nodes:
						face(a,b,o+(b-o)*.916,o+(a-o)*.916,COBALT,-u)
						line(a,b,.17,COBALT)
						line(a+u*.314,b+u*.314,.216,BRONZE)
				elif j%2==0:
					line(basis0,a,.047,STEEL)
					if row%2==0:disc(a,normal,.041,.085,TIN,6)
				basis0=a
				basis1=b
			edge_dir=next_dir
	var start=k.v.size()
	var direction=(Z*.677+Y*.736).normalized()
	var tip=o+direction*5.169
	var v=direction.cross(X).normalized()
	if not fine:
		disc(o+Y*.159,Y,3.614,.231,BASALT,28)
		# Keep the aperture deep, turned toward the sky. The telescope
		# pivots between two real fork bearings below the sliding panels.
		for side in SIDES:
			block(o.x+.582*side,o.y+.569,o.z+.841,.157,.928,.467,COBALT)
		disc(o+Y*.912+Z*.841,X,.292,1.329,BRASS,12)
		tube(o+direction*.263,o+direction*4.06,.494,COBALT,18,.47)
		tube(o+direction*3.849,tip,.484,BRASS,18,.388)
		for i in [2.964,3.951,4.316,4.962]:
			disc(o+direction*i,direction,.514,.147,IRON,16)
		collar(tip,X,v,.483,.367,.478,COBALT,20)
		disc(tip+direction*.092,direction,.371,.042,GLASS,20)
		annulus(tip+direction*.253,X,v,.482,.372,BRASS,20)
	else:
		annulus(tip+direction*.127,X,v,.364,.302,BASALT,24)
		annulus(tip+direction*.262,X,v,.473,.448,BRIGHT,24)
		bolts(tip+direction*.266,X,v,.408,.023,IRON,10)
		disc(tip+direction*.136,direction,.293,.027,Color(.221,.357,.507,.26),24)
		for depth in [.302,.441,.713]:
			collar(tip-direction*depth,X,v,.481,.437,.048,BRONZE,18)
		for s in SIDES:
			var p=o+X*s*.463
			line(p+direction*2.116,p+direction*3.411,.064,STEEL)
			line(p+direction*3.322,p+direction*3.322+X*s*.147,.112,BRASS)
		for side in SIDES:
			for j in 12:
				var phi=(j+.5)*PI/12.
				var loc=(Y*sin(phi)+Z*cos(phi))*(r-.061)
				disc(o+X*half*side+loc,loc.normalized(),.056,.241,BRASS,6)
	roof_clear(start)

func weather_tower(fine:bool) -> void:
	# The movable cup rotor is a town child. Its spindle enters the
	# stationary bearing at (9, 17.39, -15.6) in world coordinates.
	k.push(Vector3(-5.,9.824,-3.6))
	if not fine:
		for side in SIDES:
			for other in SIDES:
				var foot=Vector3(side*.878,.0,other*.881)
				var crown=Vector3(side*.256,5.693,other*.256)
				line(foot,crown,.186,COBALT)
				for i in 4:
					var a=foot.lerp(crown,i*.25)
					var b=foot.lerp(crown,(i+1)*.25)
					line(a,Vector3(-b.x,b.y,b.z),.083,BRONZE)
					line(a,Vector3(b.x,b.y,-b.z),.081,STEEL)
		block(.0,5.738,.0,.873,.317,.864,BASALT)
		block(.0,5.958,.0,.814,.132,.832,BRASS)
		disc(Y*6.773,Y,.112,1.696,TIN,10)
		disc(Y*7.413,Y,.192,.186,BRONZE,12)
		disc(Y*7.539,Y,.181,.097,BRIGHT,12)
		# Louvred instrument screen and two projection brackets.
		block(.0,4.033,.0,4.114,.179,.258,COBALT)
		for s in SIDES:
			line(Vector3(s*.429,3.095,.0),Vector3(s*1.729,3.966,.0),.111,STEEL)
			block(s*1.864,4.744,.0,.658,1.217,.652,VITREOUS)
			for i in 5:block(s*1.864,4.295+i*.179,.0,.752,.098,.734,COBALT)
			block(s*1.864,5.418,.0,.773,.194,.818,BRIGHT)
		line(Vector3(-1.753,-.495,-.739),Vector3(-.577,2.787,-.577),.074,BRASS)
		line(Vector3(-.577,2.787,-.577),Vector3(2.897,-.495,.008),.057,STEEL)
	else:
		for j in 4:
			var height=1.426*(j+1)
			var w=1.832-.308*(j+1)
			for side in SIDES:
				block(.0,height,w*.5*side,w+.08,.084,.091,BRIGHT)
				block(w*.5*side,height,.0,.091,.084,w+.084,BRIGHT)
		for i in 12:
			var r=Vector3(.178*cos(i*PI/6.),7.419,.178*sin(i*PI/6.))
			line(r,r+Y*.091,.036,STEEL)
		ladder(Vector3(.084,.032,1.066),X,2.341,.499,OCHRE)
	k.pop()
