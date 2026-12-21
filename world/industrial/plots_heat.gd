extends "res://world/industrial/plots_kit.gd"
## Thermal and water works. The vapour outlets coincide with the four
## corresponding anchors in Town._year_markers. All roofs are modelled
## from both the distant valley view and the street-side loading doors.
const AZURE=Color(.197,.452,.602,.35)
const FROST_BLUE=Color(.551,.717,.726,.35)
const GREEN_GREY=Color(.297,.419,.432,.35)
const RED_LEAD=Color(.707,.214,.105,.35)

func water_head(fine:bool):
	hardstand(fine)
	k.push(Vector3(0.,.0,-.571))
	# Eight splayed steel legs and a ring girder hold the pressure tank.
	for j in 8:
		var a=TAU*(j+.5)/8.
		var b=TAU*(j+1.5)/8.
		var n=X*cos(a)+Z*sin(a)
		var m=X*cos(b)+Z*sin(b)
		var low=n*3.368+Y*.316
		var high=n*2.39+Y*7.657
		var peer=m*3.368+Y*.316
		var beyond=m*2.39+Y*7.657
		if not fine:
			block(low.x,.71,low.z,.804,.816,.802,CONCRETE)
			line(low,high,.321,PETROL)
			line(low+n*.159,high+n*.159,.092,AZURE)
			line(low.lerp(high,.523),peer.lerp(beyond,.523),.184,IRON)
			for t in 2:
				if t==0 and j in [1,5]:continue
				var a0=low.lerp(high,.077+t*.441)
				var b0=peer.lerp(beyond,.077+t*.441)
				var a1=low.lerp(high,.522+t*.441)
				var b1=peer.lerp(beyond,.522+t*.441)
				line(a0,b1,.126,GREEN_GREY)
				line(a1,b0,.126,GREEN_GREY)
			line(high,high+n*1.272+Y*.983,.197,IRON)
		else:
			for t in [.108,.521,.97]:
				var cap=low.lerp(high,t)
				block(cap.x,cap.y,cap.z,.462,.241,.466,IRON,Vector3(.0,-a,.0))
				disc(cap+n*.231,n,.068,.048,BRASS,6)
			line(high+n*.194-Y*.766,high+n*1.737+Y*.604,.092,TIN)
	if not fine:
		disc(Y*.751,Y,1.277,1.187,CONCRETE,16)
		disc(Y*4.157,Y,.439,7.268,LAPIS,12)
		for level in [1.63,2.92,4.206,5.54,6.823]:disc(Y*level,Y,.539,.176,IRON,12)
		tube(Y*5.94,Y*8.838,.832,BLUE_GREY,28,3.742)
		disc(Y*7.594,Y,2.883,.261,IRON,24)
		disc(Y*8.846,Y,4.197,.216,TIN,28)
		disc(Y*10.568,Y,3.678,3.557,AZURE,28)
		band_y(Y*9.279,3.726,.386,CREAM,28)
		band_y(Y*11.726,3.727,.413,CREAM,28)
		for level in [8.952,10.04,11.006,12.227]:band_y(Y*level,3.753,.113,PETROL,28)
		ring_guard(Y*8.954,4.059,.977,OCHRE,24)
		disc(Y*12.367,Y,3.933,.223,LAPIS,28)
		for tier in 5:
			var t0=tier*.201
			var t1=(tier+1)*.201
			tube(Y*(12.449+1.573*sin(t0*PI*.5)),Y*(12.449+1.573*sin(t1*PI*.5)),3.914*cos(t0*PI*.443),SILVER,28,3.914*cos(t1*PI*.443),false)
		disc(Y*14.107,Y,.821,.289,IRON,20)
		disc(Y*14.428,Y,.571,.481,AZURE,16)
		disc(Y*14.671,Y,.731,.146,TIN,16)
		for i in 4:
			k.push(Vector3.ZERO,PI*.5*i)
			# Blue enamel plate and a cast relief of a water drop.
			disc(Vector3(.0,10.477,3.683),Z,1.213,.134,MARINE,20)
			annulus(Vector3(.0,10.477,3.76),X,Y,1.135,1.043,LIGHT_FIBRE,24)
			prism(Vector3(.0,10.446,3.802),X,Y,[[.0,-.711],[.322,-.59],[.482,-.305],[.49,-.146],[.0,.91],[-.49,-.146],[-.482,-.305],[-.322,-.59]],.061,FROST_BLUE)
			arc(Vector3(0.,10.331,3.853),X,Y,.349,.091,CREAM,5,3.19,4.397)
			k.pop()
	else:
		for j in 18:
			var a=TAU*j/18.
			var n=X*cos(a)+Z*sin(a)
			var prev=n*3.917+Y*12.462
			for tier in 5:
				var t=(tier+1)*.201
				var edge=n*3.936*cos(t*PI*.443)+Y*(12.47+1.582*sin(t*PI*.5))
				line(prev,edge,.062,TIN)
				prev=edge
			line(n*3.667+Y*9.054,n*3.667+Y*12.275,.041,BLUE_GREY)
		for j in 20:
			var p=(X*cos(TAU*j/20)+Z*sin(TAU*j/20))*3.281+Y*8.741
			line(p,p*.895+Y*.688,.113,STEEL)
		for level in [9.537,11.468]:band_y(Y*level,3.705,.061,TIN,28)
	# Independent inlet, return and pedestal manifold. Downpipes stand
	# behind the front valve housing rather than running through the stair.
	for side in SIDES:
		var x=.983*side
		var p=Vector3(x,1.883,0.)
		if not fine:
			pipe([p+Y*4.65,p+Y*.487,p+Z*.411,p+Z*3.88,p+Z*4.391-Y*.497,p+Z*4.391-Y*1.64],.236,TEAL if side>0 else CREAM,12)
			for z in [.719,1.971,3.619]:disc(p+Z*z,Z,.305,.141,IRON,12)
			block(x,.953,3.144,.664,1.32,.761,CONCRETE)
			block(x,1.506,3.155,.517,.411,.736,TIN)
			disc(p+Z*4.398-Y*.684,Z,.321,.554,STEEL,12)
			wheel(p+Z*4.719-Y*.684,X,Y,.401,RED)
		else:
			dial(p+Z*4.116+Y*.254,X,.283,side*.718)
			for y in [3.411,4.768,6.133]:pipe_flange(Vector3(x,y,0.),Y,.237,IRON,true)
	# A compact spiral service stair rises outside one pair of knees.
	if not fine:
		disc(Vector3(-3.358,4.56,-1.847),Y,.117,8.508,IRON,9)
		var old=Vector3.ZERO
		for i in range(38):
			var a=i*.226
			var n=X*cos(a)+Z*sin(a)
			var axle=Vector3(-3.358,.477+i*.222,-1.847)
			var far=axle+n*1.275
			line(axle,far,.111,STEEL,.289)
			if i%3==0 or i==37:
				line(far,far+Y*.902,.054,OCHRE)
				if i:line(old,far+Y*.902,.071,OCHRE)
				old=far+Y*.902
		block(-3.331,8.771,-1.861,1.567,.181,1.48,TIN)
	else:
		for i in range(37):
			var n=X*cos(i*.226)+Z*sin(i*.226)
			var p=Vector3(-3.358,.477+i*.222,-1.847)
			line(p+n*.994+Y*.068,p+n*1.244+Y*.068,.078,OCHRE)
		ladder(Vector3(3.759,9.067,.638),-Z,3.542,.577,OCHRE)
	k.pop()

func thermal_station(fine:bool):
	hardstand(fine)
	# The building is a compact generator hall with an external cooling
	# tower. The single exhaust outlet is fixed to the plume anchor.
	chimney(-4.6,-4.45,20.39,.787,SILVER,fine)
	k.push(Vector3(-2.858,.313,.714))
	if not fine:
		block(.0,3.284,.0,5.788,6.569,7.103,BURNT)
		block(.0,6.628,.0,6.046,.279,7.419,IRON)
		block(.0,6.966,.0,5.743,.434,7.138,OCHRE)
		block(.0,7.234,.0,5.931,.198,7.386,TIN)
		for s in SIDES:
			block(.0,.452,3.59*s,6.027,.969,.267,CONCRETE)
			for j in range(4):
				block((j-1.5)*1.816,3.373,3.591*s,.143,6.081,.211,TRIM)
			for i in range(5):block(s*2.913,3.268,(i-2)*1.683,.217,6.511,.187,COPING)
		for x in [-2.077,.0,2.08]:
			block(x,3.471,3.682,1.602,5.324,.137,PETROL)
			block(x,4.115,3.807,1.177,3.51,.178,WARM)
			for t in 5:block(x,2.747+t*.647,3.967,1.198,.078,.11,IRON)
			block(x,4.057,3.931,.079,3.621,.216,IRON)
		for s in SIDES:
			for j in 4:
				var z=(j-1.5)*1.616
				block(s*2.932,3.521,z,.091,4.481,1.341,IRON)
				block(s*3.022,3.516,z,.075,4.236,1.18,WARM if j%3==0 else GLASS)
				for p in 4:block(s*3.072,2.127+p*.913,z,.097,.069,1.184,TIN)
		for i in range(2):
			disc(Vector3(.157,7.681,-1.521+i*3.271),Y,1.345,.747,PETROL,18)
		pipe([Vector3(-1.716,8.943,-5.202),Vector3(-1.716,8.943,-3.662),Vector3(-1.714,8.246,-2.938),Vector3(-1.714,6.919,-2.939)],.357,IRON,12)
		block(.0,1.231,3.783,2.172,2.492,.247,IRON)
		block(0.,1.261,3.92,1.962,2.417,.117,BLUE_GREY)
		block(0.,2.553,4.038,2.476,.188,.735,TIN)
		disc(Vector3(.0,2.356,4.17),Y,.13,.174,AMBER,8)
	else:
		ladder(Vector3(-1.563,.412,-3.653),-X,6.913,.529,OCHRE)
		for s in SIDES:
			block(s*.862,1.23,3.996,.072,2.283,.063,NICKEL)
			block(s*.09,.963,4.034,.071,.383,.079,BRASS)
		for j in 9:block(.0,-.023+j*.267,4.004,1.916,.021,.026,PETROL)
		for z in [-3.02,3.136]:
			handrail(Vector3(-2.627,7.348,z),Vector3(2.417,7.348,z),.873,1.476,SAFFRON)
	for z in [-1.521,1.75]:fan(Vector3(.157,8.08,z),X,-Z,1.25,fine)
	k.pop()
	# Open throat, stepped flare and stone ribs of the cooling tower.
	k.push(Vector3(3.169,.0,-2.013))
	var profile=[[.746,2.532],[2.753,2.658],[3.317,2.63],[4.298,2.233],[5.478,1.984],[6.948,1.756],[8.633,1.667],[10.091,1.845],[11.221,2.217],[11.498,2.288]]
	if not fine:
		disc(Y*.713,Y,2.748,.691,CONCRETE,24)
		disc(Y*1.055,Y,2.651,.166,BASALT,22)
		for i in 18:
			var a=TAU*i/18.
			var b=TAU*(i+1)/18.
			line(X*(cos(a)*2.463)+Z*(sin(a)*2.463)+Y*.916,X*(cos(b)*2.552)+Z*(sin(b)*2.552)+Y*2.937,.206,CONCRETE)
		for i in range(1,profile.size()-1):
			var ring=profile[i]
			var next=profile[i+1]
			tube(Y*ring[0],Y*next[0],ring[1],RED_LEAD if i in [1,7] else LIGHT_FIBRE,24,next[1],false)
		disc(Y*10.014,Y,1.797,.115,BLACK,24)
		tube(Y*10.074,Y*11.48,1.761,BASALT,24,2.05,false)
		annulus(Y*11.497,X,-Z,2.342,2.047,SILVER,24)
		band_y(Y*11.407,2.359,.141,IRON,24)
		band_y(Y*3.038,2.743,.143,TIN,24)
		for s in SIDES:
			var p=Vector3(-.394,2.166,s*.771)
			pipe([p,p-X*2.476,p-X*2.961+Y*.494,p-X*2.961+Y*2.074,p-X*3.481+Y*2.555,p-X*4.421+Y*2.555],.253,SCARLET if s>0 else CREAM,10)
	else:
		for i in 12:
			var n=X*cos(TAU*i/12.)+Z*sin(TAU*i/12.)
			for j in range(1,profile.size()-1):
				var a=profile[j]
				var b=profile[j+1]
				line(Y*a[0]+n*a[1],Y*b[0]+n*b[1],.058,COPING)
		ring_guard(Y*11.548,2.222,.565,OCHRE,16)
	k.pop()
	# Transformer isolators and copper bus bars face the service gate.
	k.push(Vector3(3.209,.0,3.081))
	if not fine:
		block(0,.779,0.,4.937,.968,3.142,CONCRETE)
		block(0,2.113,0.,4.253,1.756,2.378,BASALT)
		block(0,3.039,0.,4.502,.233,2.567,STEEL)
		for x in [-1.388,.0,1.388]:
			disc(Vector3(x,4.047,0.),Y,.189,1.868,CLARET,8)
			for j in range(4):
				tube(Vector3(x,3.54+j*.351,0.),Vector3(x,3.68+j*.351,0.),.364,CREAM,10,.174)
			disc(Vector3(x,5.072,0.),Y,.227,.212,COPPER,10)
		tube(Vector3(-1.67,5.125,0),Vector3(1.67,5.125,0),.087,COPPER,8)
		for s in SIDES:handrail(Vector3(-2.432,.352,1.774*s),Vector3(2.419,.352,1.774*s),1.109,1.513,OCHRE)
	else:
		for j in 23:block((j-11)*.179,2.127,.0,.061,1.521,2.713,TEAL)
		for x in [-1.388,.0,1.388]:
			k.wire(Vector3(x,5.107,.0),Vector3(-3.201,5.933,x*.116),.348,.03,BLACK,7)
	k.pop()
func heat_bank(fine:bool):
	hardstand(fine)
	# Two rows of horizontal thermal cartridges in fixed cradles. A central
	# gallery carries the manifold under a service catwalk.
	if not fine:
		for x in [-4.925,-2.692,.0,2.692,4.925]:
			for sz in SIDES:
				block(x,3.643,4.196*sz,.203,6.627,.216,MARINE)
				block(x,1.116,4.196*sz,.421,1.336,.419,CONCRETE)
				line(Vector3(x,.411,sz*3.076),Vector3(x,2.073,sz*4.199),.167,STEEL)
			for y in [.608,3.769]:
				block(x,y,0,.369,.219,8.569,IRON)
		for sz in SIDES:
			for h in [1.093,3.614,6.882]:
				block(.0,h,4.224*sz,10.199,.219,.23,IRON)
				block(.0,h,4.351*sz,10.008,.112,.07,SAFFRON)
			pipe([Vector3(-4.214,1.169,.514*sz),Vector3(-4.214,7.291,.514*sz),Vector3(-4.016,7.573,.514*sz),Vector3(3.908,7.573,.514*sz),Vector3(4.159,7.309,.514*sz),Vector3(4.159,.476,.514*sz)],.26,SCARLET if sz>0 else LINEN,10)
		disc(Vector3(3.5,6.198,.0),Y,.324,.849,BASALT,12)
		disc(Vector3(3.5,6.63,.0),Y,.397,.171,TIN,12)
	else:
		for s in SIDES:
			for n in 4:
				var x0=-4.912+2.447*n
				var x1=x0+2.426
				line(Vector3(x0,1.157,s*4.332),Vector3(x1,3.551,s*4.332),.081,MARINE)
				line(Vector3(x1,3.821,s*4.332),Vector3(x0,6.792,s*4.332),.08,MARINE)
	for side in SIDES:
		for level in 2:
			k.push(Vector3(0.,2.212+level*3.076,side*2.549))
			if not fine:
				disc(Vector3.ZERO,X,1.406,8.766,CLARET,18)
				for n in range(9):
					var x=(n-4)*1.044
					var metal=RED_LEAD if n%2==0 else OXIDE
					tube(X*(x-.462),X*(x+.462),1.429,metal,20,-1.,false)
				for dir in SIDES:
					var u=-Z*dir
					var axis=X*dir
					tube(axis*4.311,axis*4.951,1.418,LINEN,20,.982)
					disc(axis*4.965,axis,1.063,.164,IRON,16)
					disc(axis*5.11,axis,.863,.189,TIN,18)
					disc(axis*5.231,axis,.761,.119,BASALT,18)
					disc(axis*5.303,axis,.553,.094,HEAT,16)
					disc(axis*5.378,axis,.298,.156,COPPER,12)
					annulus(axis*5.38,u,Y,.802,.682,BRASS,16)
					for x in [1.615,3.571]:
						disc(axis*x,axis,1.501,.159,ENAMEL,18)
			else:
				for dir in SIDES:
					var axis=X*dir
					var u=-Z*dir
					bolts(axis*5.069,u,Y,.984,.067,NICKEL,12)
					for j in 8:
						var n=u*cos(j*PI*.25)+Y*sin(j*PI*.25)
						line(axis*5.431+n*.222,axis*5.351+n*.754,.081,STEEL)
					wheel(axis*5.553,u,Y,.347,OCHRE)
				for j in 7:
					var x=(j-3.)*.991
					arc(X*x,Y,Z,1.443,.044,COPPER,16)
			k.pop()
	deck(Vector3(.0,7.102,3.824),10.627,1.264,["front","left","right"],fine)
	if fine:
		ladder(Vector3(3.919,.372,4.798),X,6.887,.594,IRON)
		for x in [-3.325,-.744,.744,3.325]:
			for s in SIDES:pipe_flange(Vector3(x,7.573,.514*s),X,.256,STEEL,true)
	else:
		for j in 6:
			var x=-3.759+j*1.098
			block(x,7.816,.0,.326,1.337,3.16,IRON)
			line(Vector3(x,7.136,-1.557),Vector3(x,7.136,1.548),.145,OCHRE)
			for z in SIDES:block(x,7.841,1.612*z,.221,.954,.095,HEAT)
		block(-.699,8.546,.0,6.848,.171,3.516,GREEN_GREY)
		for s in SIDES:
			block(4.686*s,5.946,.0,.99,2.19,2.664,PETROL)
			block(4.686*s,6.952,.0,1.215,.225,2.761,TIN)
		for i in range(2):disc(Vector3(-2.413+i*3.431,8.697,.0),Y,1.346,.27,BASALT,18)
	for i in 2:fan(Vector3(-2.413+i*3.431,8.91,.0),X,-Z,1.164,fine)

func hot_rock(fine:bool):
	hardstand(fine)
	# Tapered lattice production derrick. The cage encloses the vertical
	# drill string and has access decks instead of a stack of ordinary sheds.
	k.push(Vector3(.094,.0,-.853))
	var bands=[[.334,2.494],[3.622,2.279],[7.246,1.917],[10.821,1.583],[14.387,1.206],[17.921,.883],[20.467,.853]]
	for j in 4:
		k.push(Vector3.ZERO,j*PI*.5)
		for i in range(1,bands.size()):
			var v0=bands[i-1]
			var v1=bands[i]
			var a=Vector3(v0[1],v0[0],v0[1])
			var b=Vector3(-v0[1],v0[0],v0[1])
			var c=Vector3(-v1[1],v1[0],v1[1])
			var d=Vector3(v1[1],v1[0],v1[1])
			var tone=RED_LEAD if i in [1,4,6] else ENAMEL
			if not fine:
				line(a,d,.274,colour_of_leg(i))
				line(b,d,.114,tone)
				line(a,c,.114,tone)
				line(c,d,.179,IRON)
				if i==1:block(a.x,a.y+.634,a.z,.68,1.25,.679,CONCRETE)
			else:
				line(a+X*.143,d+X*.142,.064,STEEL)
				block(d.x,d.y,d.z,.381,.244,.381,NICKEL)
				disc(d+Z*.172,Z,.126,.073,BRASS,8)
		k.pop()
	if not fine:
		disc(Y*.929,Y,2.108,1.298,BASALT,18)
		disc(Y*2.009,Y,1.711,1.224,CLARET,18)
		disc(Y*2.81,Y,1.149,.762,TEAL,16)
		for y in [1.638,2.56,3.18]:disc(Y*y,Y,2.521-y*.4,.187,STEEL,16)
		disc(Y*11.124,Y,.328,17.909,BLUE_GREY,14)
		for j in 6:
			disc(Y*(3.624+2.811*j),Y,.398,.321,SAFFRON,12)
		disc(Y*16.017,Y,.642,2.023,PETROL,14)
		block(0,19.884,0.,2.496,1.362,2.531,RED_LEAD)
		block(0,20.621,0.,2.642,.219,2.687,IRON)
		for s in SIDES:
			block(.0,19.87,1.27*s,1.957,.424,.141,ENAMEL)
			block(1.27*s,19.87,.0,.141,.424,1.957,ENAMEL)
			line(Vector3(.62*s,3.018,.0),Vector3(.62*s,19.883,.0),.064,IRON)
			disc(Vector3(.883*s,20.901,.901),Y,.134,.331,SIGNAL,9)
		line(Vector3(1.02,20.664,-.984),Vector3(1.02,22.855,-.984),.071,TIN)
	else:
		for level in [2.684,16.861]:
			for j in range(13):
				var a=TAU*j/13.
				var n=X*cos(a)+Z*sin(a)
				var r=1.176 if level<8. else .643
				line(n*r+Y*level,n*r+Y*(level-.576),.092,BRASS)
		ladder(Vector3(.876,7.381,1.031),X,10.31,.548,TEAL)
	for level in [7.241,14.37,17.872]:
		var wide=4.979 if level<9. else 3.704
		for d in SIDES:
			k.push(Vector3.ZERO,0. if d>0 else PI)
			deck(Vector3(.0,level,wide*.46),wide+.699,.876,["front","left","right"],fine)
			if not fine:
				line(Vector3(wide*.43,level,-wide*.461),Vector3(wide*.43,level,wide*.46),.267,BASALT)
			k.pop()
	k.pop()
	var steam=Vector3(-3.3,6.,-1.5)
	if not fine:
		# Steam header, moisture separator and hot-water return.
		disc(Vector3(-4.402,.774,-1.533),Y,1.474,.941,CONCRETE,16)
		disc(Vector3(-4.402,2.842,-1.533),Y,1.156,3.861,GREEN_GREY,16)
		for y in [1.246,2.72,4.639]:disc(Vector3(-4.402,y,-1.533),Y,1.212,.184,CREAM,16)
		tube(Vector3(-4.402,4.731,-1.533),Vector3(-4.402,5.537,-1.533),1.156,SILVER,16,.307)
		pipe([Vector3(-4.402,5.442,-1.533),Vector3(-4.402,5.728,-1.533),steam-Y*.272,steam],.228,IRON,10)
		disc(steam,Y,.297,.118,STEEL,12)
		for i in 3:
			var x=3.397+i*.935
			disc(Vector3(x,2.929,-1.291),Y,.4,4.878,TEAL,12)
			for h in [1.012,2.582,4.518,5.286]:disc(Vector3(x,h,-1.291),Y,.454,.153,TIN)
			pipe([Vector3(x,5.367,-1.291),Vector3(x,5.816,-.972),Vector3(x,5.816,.424),Vector3(x,5.411,.84),Vector3(x,1.873,.84)],.199,SAFFRON,10)
		for s in SIDES:
			var x=s*4.326
			pipe([Vector3(.0,2.119,.0),Vector3(x,2.119,.0),Vector3(x,2.119,2.978),Vector3(x,1.571,3.457),Vector3(x,.673,3.457)],.319,RED_LEAD if s>0 else CERAMIC,12)
			block(x,.716,3.188,1.721,.919,2.281,BASALT)
			block(x,1.306,4.063,1.444,.652,.496,BLUE_GREY)
		block(.121,1.586,3.671,5.544,2.528,1.946,PETROL)
		block(.121,2.899,3.641,5.781,.251,2.351,TIN)
		block(.121,2.062,4.691,4.991,.986,.151,WARM)
		for i in 5:block(.121+(i-2)*.936,2.05,4.784,.079,.999,.069,IRON)
	else:
		for s in SIDES:
			for z in [.741,2.383]:pipe_flange(Vector3(s*4.326,2.119,z),Z,.319,TIN,true)
			dial(Vector3(s*4.326,1.451,4.379),X,.304,.896*s)
		for i in 9:block(-2.22+i*.557,.825,4.671,.359,.428,.126,TIN)

func colour_of_leg(i:int)->Color:
	return RED_LEAD if i in [1,4,6] else GREEN_GREY
