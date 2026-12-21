extends "res://world/industrial/metalwork.gd"
## North-line long hood engine, three types of wagon and their running gear.
## Wheel centres are fixed relative to the railhead, 72.5 mm above the root.
const RAILHEAD=.0725
const RIM_STEPS=36
const TURNED=Color(.478,.482,.465,.95)
const GUNMETAL=Color(.205,.223,.227,.95)
const BAKELITE=Color(.124,.104,.09,.85)
const SEAL=Color(.17,.184,.178,.85)
const VINTAGE=Color(.703,.64,.483,.35)
const FOUNDRY=Color(.391,.345,.267,.90)
const DIPPED=Color(.777,.701,.539,.60)
const LOW_BEAM=Color(.821,.755,.635,.60)
const INDICATOR=Color(.715,.358,.109,.60)
const STOP=Color(.582,.173,.071,.60)
const COACH_LAMP=Color(.607,.505,.354,.70)
const RAIL_OIL=Color(.124,.146,.159,.95)

func stock(key:String,detail:bool) -> void:
	chassis(key=="engine",detail)
	match key:
		"engine":
			if detail:engine_small()
			else:engine_base()
		"heat":thermal(detail)
		"cargo":coal_car(detail)
		"passenger":coach(detail)

func traction_wheel(p:Vector3,n:Vector3,r:float,s:float,fine:bool):
	# The tyre, flange and dished wheel centre share one axis. The flange
	# starts inboard of the rail shoulders, leaving a visible running gap.
	var first=k.v.size()
	if not fine:
		var inside=p-n*.117
		var outer=p+n*.084
		tube(inside,p-n*.098,r+.031,GUNMETAL,RIM_STEPS,-1.,false)
		annulus(inside,-X*s,Y,r+.031,r*.68,IRON,RIM_STEPS)
		tube(p-n*.098,p-n*.086,r+.031,TURNED,RIM_STEPS,r,false)
		tube(p-n*.086,p+n*.071,r,TURNED,RIM_STEPS,-1.,false)
		tube(p+n*.071,outer,r,STEEL,RIM_STEPS,r-.012,false)
		annulus(outer,X*s,Y,r-.012,r*.806,TIN,RIM_STEPS)
		# Hollow annulus. Outward normals face the recessed centre.
		var dir=X*s
		for j in range(1,RIM_STEPS+1):
			var theta=TAU*j/RIM_STEPS
			var step=X*s*cos(theta)+Y*sin(theta)
			face(outer+dir*r*.806,outer+step*r*.806,p+n*.048+step*r*.685,
				p+n*.048+dir*r*.685,IRON,(n-(dir+step)*.27).normalized())
			dir=step
		disc(p-n*.034,n,r*.691,.166,BASALT,18)
		tube(p+n*.047,p+n*.128,r*.469,IRON,16,r*.358,false)
		disc(p+n*.149,n,r*.357,.061,CASTING,16)
	else:
		for j in 6:
			var angle=j*TAU/6.
			var dir=X*cos(angle)+Y*sin(angle)
			var hub=p+n*.052+dir*(r*.588)
			disc(hub,n,.039,.009,SEAL,8)
			disc(hub+n*.007,n,.024,.012,VINTAGE if j==0 else TIN,6)
		# The balance witness turns with the rim. The bearing cap below does not.
		line(p+n*.087+Y*r*.838,p+n*.087+Y*r*.95,.014,OCHRE)
		annulus(p+n*.086,X*s,Y,r*.894,r*.868,GUNMETAL,RIM_STEPS)
	k.axle(first,p.x,r)

func drawgear(end:float,s:float,motor:bool,fine:bool):
	# The leading locomotive pitch is 14.45 m against 13.20 m between cars.
	# Make the rear shank 50 mm longer. Opposing heads meet at the same plane.
	if motor and s>0.:return
	var reach=.43 if motor else .38
	var root=Vector3(end*s,1.051,0.)
	var forward=X*s
	var nose=root+forward*reach
	if not fine:
		block(root.x,1.077,0.,.197,.336,.491,IRON)
		block(root.x+reach*s*.41,1.041,0.,reach*.79,.162,.229,CASTING)
		var throat=nose-forward*.097
		prism(throat,forward,Z*s,[[-.11,-.12],[.038,-.151],[.097,-.071],[.097,.075],[.063,.153],[-.11,.12]],.218,GUNMETAL)
		for z in SIDES:
			var stem=root+Z*(z*.95)+Y*.049
			disc(stem+forward*.13,forward,.144,.196,BLACK)
			disc(stem+forward*(reach*.647),forward,.101,reach*.595,TURNED)
			disc(stem+forward*(reach-.034),forward,.207,.068,CASTING,16)
	else:
		disc(nose-forward*.083+Y*.101,Y,.049,.043,FOUNDRY,8)
		for z in SIDES:
			var stem=root+Z*(z*.95)+Y*.049
			disc(stem+forward*.189,forward,.168,.036,TIN)
			annulus(stem+forward*(reach-.073),-Z*s,Y,.192,.157,RAIL_OIL)
			var palm=nose+Z*(.494*z)-Y*.247
			var valve=root+Z*(.494*z)+Y*.076
			disc(valve+forward*.069,forward,.057,.147,COPPER,8)
			pipe([valve+forward*.099,valve+forward*.164-Y*.116,palm-forward*.152-Y*.096,
				palm-forward*.078-Y*.085,palm-forward*.044],.033,RUBBER,7)
			disc(palm-forward*.034,forward,.054,.068,BRASS,8)
			block(palm.x-s*.029,.805,palm.z,.046,.139,.034,CASTING)

func chassis(motor:bool,detail:bool):
	var end=7.42 if motor else 6.22
	var pivot=end-(2.27 if motor else 2.01)
	var extent=1.98 if motor else 1.68
	var axles=[-1.265,0.,1.265] if motor else [-1.023,1.023]
	var radius=.529 if motor else .478
	var height=radius+RAILHEAD
	for side in SIDES:drawgear(end,side,motor,detail)
	if not detail:
		block(0,1.239,0,end*2,.32,2.64,BASALT)
		block(0,1.421,0,end*2+.04,.148,3.144,IRON)
		block(0,.963,0,2.26 if motor else 3.16,.22,1.89,IRON)
		block(0,.708,0,2.23 if motor else 3.1,.59,1.84,OXIDE if motor else BASALT)
		for side in SIDES:
			block(0,1.235,1.425*side,end*2,.282,.147,IRON)
			block(0,1.124,1.471*side,end*2,.057,.117,STEEL)
			block(0,.716,1.015*side,2.05 if motor else 2.88,.536,.219,IRON)
			for i in [-1,1]:block(i*.763,.754,side*1.133,.107,.668,.101,TIN)
			block(side*end,1.156,0,.127,.451,3.06,OXIDE if motor else IRON)
	else:
		for side in SIDES:
			line(Vector3(-end,1.26,1.514*side),Vector3(end,1.26,1.514*side),.029,STEEL)
			for i in range(-8,9):
				var x=(end-.25)*i/8.
				block(x,1.19,side*1.514,.033,.033,.033,BRIGHT)
			for i in 3:
				var x=-.85+i*.85
				block(x,.734,side*1.141,.46,.24,.027,BLACK)
				block(x,.728,side*1.163,.42,.204,.028,STEEL)
				block(x,.759,side*1.187,.134,.044,.029,BRASS)
			for end_sign in SIDES:
				var outlet=Vector3(1.21*end_sign,.665,1.124*side)
				pipe([outlet,outlet+Z*side*.074+Y*.217,outlet+Z*side*.074+Y*.375,
					outlet+X*end_sign*.73+Y*.375],.034,COPPER,7)
				disc(outlet+Z*side*.024,Z,.078,.076,FOUNDRY,8)
		for x in [-1.606,1.606]:
			var tank=Vector3(x,.801,0)
			disc(tank,Z,.179,1.88,RAIL_OIL)
			for s in SIDES:
				disc(tank+Z*s*.874,Z,.192,.071,TIN)
				disc(tank+Z*s*.946,Z,.121,.035,FOUNDRY)
				block(x,1.005,.596*s,.095,.216,.117,CASTING)
	for i in SIDES:
		var mid=pivot*i
		if not detail:
			block(mid,.83,0,extent*1.69,.244,1.563,IRON)
			for z in SIDES:
				block(mid,.907,1.241*z,extent*2,.177,.198,CASTING)
				block(mid,.946,1.367*z,extent*2,.061,.104,STEEL)
				block(mid,.645,1.265*z,extent*1.65,.138,.174,IRON)
				for end_x in SIDES:
					line(Vector3(mid+extent*.69*end_x,.65,1.28*z),Vector3(mid+extent*end_x,.94,1.28*z),.14,TIN)
		for bias in axles:
			var x=mid+bias
			if not detail:disc(Vector3(x,height,0),Z,.133,2.54,IRON,8)
			for side in SIDES:
				var p=Vector3(x,height,1.025*side)
				var n=Z*side
				traction_wheel(p,n,radius,side,detail)
				if not detail:
					block(x,height+.051,1.358*side,.41,.348,.262,CASTING)
					disc(p+n*.478,n,.141,.078,TIN,10)
				else:
					disc(p+n*.526,n,.114,.035,IRON,10)
					disc(p+n*.551,n,.068,.039,BRIGHT,8)
					bolts(p+n*.554,X*side,Y,.099,.014,BRIGHT,6)
					for t in SIDES:
						block(x+t*.239,height+.11,side*1.39,.055,.397,.073,STEEL)
						line(Vector3(x+t*.321,.921,side*1.491),Vector3(x+t*.492,.544,side*1.491),.063,OXIDE)
					block(x,.38,side*1.386,.502,.068,.081,IRON)
		if detail:
			for side in SIDES:
				var at=pivot*i
				for off in SIDES:
					var x=at+off*(.631 if motor else .453)
					var pos=Vector3(x,.573,side*1.403)
					disc(pos+Y*.157,Y,.115,.35,BLACK,8)
					# Moving-stock springs are nested behind the equaliser.
					if motor:
						# The lead bogie is visible from the platform below.
						# Wind the steel coil around a dark, stationary plunger.
						for h in [0.,.284]:disc(pos+Y*h,Y,.161,.032,STEEL,16)
						var last=pos+X*.134
						for j in range(1,49):
							var angle=j*TAU/12.
							var here=pos+(X*cos(angle)+Z*sin(angle))*.134+Y*(.284*j/48.)
							tube(last,here,.022,TIN,6,-1.,false)
							last=here
					else:
						for j in 5:
							disc(pos+Y*(j*.071),Y,.151,.037,STEEL if j in [0,4] else TIN,8)
				var z=side*1.487
				block(mid,.487,z,2.17,.059,.072,RUBBER)
				block(mid,.439,z,2.296,.051,.069,TIN)
				block(mid,.952,z,.313,.307,.075,IRON)
				block(mid,.983,z+side*.057,.147,.097,.034,BRASS)
				pipe([Vector3(mid-1.56,.932,z),Vector3(mid-1.307,1.13,z),Vector3(mid+1.31,1.13,z),Vector3(mid+1.56,.934,z)],.025,COPPER,5)

const CASTING=Color(.31,.328,.321,.90)

func engine_base():
	# The short snout and battery hood are intersecting steel shells. A bevel
	# under the cab continues around the front and carries two swept stripes.
	loft([
		[1.47,-7.38,7.45,1.491,.23,.17,OXIDE],
		[1.575,-7.42,7.47,1.557,.28,.21,SCARLET],
		[1.726,-7.43,7.44,1.569,.328,.23,ENAMEL],
		[1.816,-7.41,7.417,1.574,.349,.23,OXIDE],
		[1.911,-7.37,7.382,1.561,.362,.258,IRON],
		[1.969,-7.38,7.391,1.579,.368,.258,TIN]
	],3)
	loft([
		[1.95,-6.841,3.331,1.278,.11,.274,PETROL],
		[2.28,-6.841,3.331,1.278,.11,.274,MARINE],
		[2.36,-6.841,3.331,1.278,.11,.274,PETROL],
		[3.89,-6.841,3.331,1.278,.11,.274,PETROL],
		[4.26,-6.788,3.331,1.21,.11,.265,IRON],
		[4.353,-6.767,3.331,1.16,.11,.257,STEEL],
		[4.456,-6.722,3.331,1.034,.11,.241,TIN]
	],3)
	loft([
		[1.94,2.32,6.83,1.48,.4,.24,RED],
		[2.59,2.32,6.83,1.49,.4,.24,RED],
		[2.83,2.32,6.83,1.49,.4,.24,CREAM],
		[3.14,2.32,6.83,1.49,.4,.24,SCARLET],
		[3.29,2.32,6.826,1.49,.4,.24,OXIDE],
		[3.39,2.32,6.796,1.476,.397,.24,RED],
		[4.529,2.356,6.398,1.431,.354,.219,RED],
		[4.643,2.372,6.363,1.413,.34,.214,IRON]
	],4)
	# Sun shade, rolled rain gutter and low crowned roof.
	loft([
		[4.603,2.132,6.573,1.453,.427,.272,BASALT],
		[4.674,2.038,6.736,1.557,.395,.252,ENAMEL],
		[4.731,2.029,6.744,1.56,.409,.252,RED],
		[4.879,2.118,6.563,1.518,.417,.282,RED],
		[4.978,2.149,6.488,1.343,.445,.306,OXIDE],
		[5.044,2.212,6.421,1.096,.434,.315,OXIDE],
		[5.103,2.291,6.362,.713,.418,.34,OXIDE]
	],4)
	loft([
		[1.937,6.173,7.448,1.471,.316,.112,RED],
		[2.377,6.173,7.538,1.462,.35,.112,RED],
		[2.835,6.173,7.481,1.444,.349,.112,RED],
		[3.098,6.173,7.329,1.411,.316,.112,SCARLET],
		[3.194,6.173,7.224,1.359,.297,.112,BASALT],
		[3.24,6.173,7.193,1.326,.267,.112,RED],
		[3.33,6.173,7.072,1.279,.237,.112,RED]
	],4)
	for side in SIDES:
		cab_glazing(side,false)
		engine_radiator(side,false)
		nose_trim(side,false)
		engine_steps(side,false)
	pilot(false)
	roof_gear(false)

func engine_small():
	for side in SIDES:
		cab_glazing(side,true)
		engine_radiator(side,true)
		nose_trim(side,true)
		engine_steps(side,true)
	pilot(true)
	roof_gear(true)

func cab_glazing(side:float,fine:bool):
	var up=Vector3(-.398,1.139,0).normalized()
	var out=Vector3(up.y,-up.x,0)
	var side_up=Vector3(0,1.139,-side*.045).normalized()
	var side_out=Vector3(0,.045,side*1.139).normalized()
	var centre=Vector3(6.602,3.96,side*.656)
	var door=Vector3(3.093,3.954,side*1.46)
	var main=Vector3(4.82,3.953,side*1.46)
	if not fine:
		# The two windscreens sit on a raked cab bulkhead. Side lights and
		# triangular quarter panes are separate die-formed reveals.
		panel(centre+out*.012,-Z,up,1.173,1.073,.129,.059,.023,BRIGHT,BLACK,3)
		panel(centre+out*.041,-Z,up,1.04,.94,.085,.052,.007,BLACK,GLASS,3)
		panel(door+side_out*.015,X*side,side_up,.843,1.074,.118,.071,.024,TIN,RUBBER)
		panel(door+side_out*.041,X*side,side_up,.682,.94,.049,.034,.009,BLACK,WARM)
		panel(main+side_out*.016,X*side,side_up,2.312,1.079,.124,.068,.021,BRIGHT,BLACK)
		panel(main+side_out*.041,X*side,side_up,2.14,.936,.078,.049,.011,BLACK,GLASS)
		line(main+X*.298+side_out*.062-side_up*.51,main+X*.298+side_out*.062+side_up*.51,.075,TIN)
		line(main+X*.246+side_out*.069-side_up*.499,main+X*.246+side_out*.069+side_up*.499,.024,BLACK)
		face(Vector3(6.037,3.451,side*1.485),Vector3(6.339,3.451,side*1.485),Vector3(6.073,4.381,side*1.449),Vector3(6.037,4.381,side*1.449),GLASS,side_out)
		block(3.087,2.636,side*1.494,.943,1.351,.024,OXIDE)
		block(3.087,2.625,side*1.521,.858,1.283,.031,RED)
		block(3.087,2.985,side*1.543,.884,.315,.03,CREAM)
		block(4.81,3.282,side*1.515,2.502,.068,.045,ENAMEL)
		# Keep silhouette, emblem and service number when fine trim fades.
		var px=6.106
		line(Vector3(px,3.44,side*1.468),Vector3(px-.013,3.61,side*1.658),.045,IRON)
		line(Vector3(px-.01,4.275,side*1.459),Vector3(px-.013,3.94,side*1.658),.043,IRON)
		block(px,3.78,side*1.661,.092,.433,.235,BASALT,Vector3(0,side*.399,0))
		block(px-.054,3.781,side*1.674,.035,.381,.191,BRIGHT,Vector3(0,side*.399,0))
		panel(Vector3(4.518,2.47,side*1.498),X*side,Y,1.217,.467,.049,.045,.016,BRASS,MARINE)
		numbers(Vector3(4.518,2.462,side*1.522),X*side,Y,"0407",.29,CREAM)
		crest(Vector3(5.718,2.493,side*1.519),X*side,Y,.287)
	else:
		var p=centre+out*.089
		# Parked wipers under the upper window frames.
		var pivot=p+up*.505-Z*side*.16
		var arm=p-up*.082+Z*side*.128
		line(pivot,arm,.034,BASALT)
		line(arm-up*.319-Z*side*.033,arm+up*.343+Z*side*.036,.044,BLACK)
		disc(pivot,out,.044,.055,TIN,8)
		for y in [-.324,.355]:
			for z in [-.521,.524]:disc(centre+up*y+Z*z+out*.043,out,.016,.018,BRIGHT,6)
		# Pale reflected sky along the upper edge and cab attendance detail.
		var offset=side_out*.058
		line(main+offset-X*1.027+side_up*.153,main+offset+X*.264+side_up*.153,.026,STEEL)
		line(main+offset-X*1.027+side_up*.112,main+offset+X*.264+side_up*.112,.019,BLACK)
		for x in [2.62,3.584]:
			block(x,2.638,side*1.527,.04,1.397,.04,BLACK)
			for y0 in [2.118,2.935]:block(x,y0,side*1.551,.049,.144,.063,NICKEL)
		block(3.363,2.639,side*1.569,.195,.045,.052,NICKEL)
		for x in [2.766,3.435]:
			var z=side*1.592
			stroke([Vector3(x,2.128,z-side*.054),Vector3(x,2.163,z),Vector3(x,2.555,z),Vector3(x,2.595,z-side*.054)],.034,ENAMEL)
		for y in [2.089,2.769]:
			line(Vector3(3.641,y,side*1.5),Vector3(6.207,y,side*1.5),.023,OXIDE)
			for j in 11:block(3.698+.244*j,y,side*1.518,.025,.029,.021,BRASS)
func engine_radiator(s:float,fine:bool):
	var z=1.283*s
	if not fine:
		for j in 4:
			var x=-5.38+j*2.167
			block(x,2.39,z,2.06,.792,.038,PETROL if j%2==0 else MARINE)
			block(x,2.458,z+s*.036,1.977,.625,.037,PETROL)
			block(x,3.484,z,2.061,1.116,.071,IRON)
			block(x,3.476,z+s*.04,1.944,.987,.063,BLACK)
			block(x,3.48,z+s*.083,.075,1.01,.06,STEEL)
			for r in 5:
				block(x,3.108+r*.191,z+s*.093,1.95,.076,.075,TIN,Vector3(s*.34,0,0))
		block(-2.167,2.856,s*1.318,8.94,.109,.061,ENAMEL)
		block(-2.122,4.086,s*1.273,8.94,.078,.09,TIN)
		block(-2.193,4.261,s*1.24,8.942,.052,.086,OXIDE)
		if s>0:
			block(-6.855,3.426,0,.085,1.31,1.959,BASALT)
			for j in 6:block(-6.91,2.921+j*.198,0,.09,.057,1.89,TIN)
		for t in [.831,2.213]:
			line(Vector3(-6.855,t+1.3,s*.909),Vector3(-6.839,t+1.3,s*1.077),.048,IRON)
	else:
		for j in 4:
			var x=-5.38+j*2.167
			for a in [-.79,-.36,.36,.79]:
				block(x+a,2.715,z+s*.067,.115,.048,.044,BRASS)
			for offset in [-.995,.995]:
				block(x+offset,3.487,z+s*.091,.035,1.04,.037,BASALT)
				for height in [3.014,3.918]:block(x+offset,height,z+s*.118,.043,.044,.025,BRIGHT)
			for t in [-.923,-.075,.075,.923]:
				block(x+t,2.339,z+s*.066,.06,.374,.052,IRON)
			for i in range(1,14):
				block(x-1.+i*.143,3.488,s*1.357,.022,.971,.032,CASTING)
		for x in [-6.52,-4.332,-2.168,0,2.142]:
			block(x,2.464,s*1.328,.069,.865,.077,IRON)
			block(x,3.507,s*1.338,.065,1.143,.085,TIN)
		for j in 18:
			var px=-6.467+j*.5
			block(px,4.121,s*1.268,.064,.149,.095,IRON)
			block(px,4.133,s*1.315,.043,.048,.027,NICKEL)
		var lower=Vector3(-6.945,2.653,s*.753)
		disc(lower,-X,.143,.118,BLACK,10)
		disc(lower-X*.067,-X,.106,.036,SIGNAL,10)
		for off in [-1,1]:
			var dz=s*.674+off*.177
			stroke([Vector3(-6.856,3.02,dz),Vector3(-6.986,3.02,dz),Vector3(-6.986,3.84,dz),Vector3(-6.856,3.84,dz)],.028,ENAMEL)

func nose_trim(s:float,fine:bool):
	# Twin side lights project from a continuous cast panel on the prow.
	var light=Vector3(7.545,2.576,.952*s)
	if not fine:
		disc(light,X,.289,.208,BASALT,16)
		disc(light+X*.115,X,.257,.081,ENAMEL,16)
		disc(light+X*.164,X,.205,.058,BLACK,16)
		disc(light+X*.197,X,.179,.047,LOW_BEAM,24)
		var small=light-Z*s*.487
		disc(small,X,.108,.159,IRON,12)
		disc(small+X*.09,X,.079,.047,INDICATOR,12)
		# Ribbon is folded over both shoulders, dropping below the headboard.
		var v=Z*s
		face(Vector3(7.542,2.787,0),Vector3(7.47,2.976,s*1.093),Vector3(7.359,3.131,s*1.093),Vector3(7.48,2.947,0),CREAM,Vector3(1.,.43,0.).normalized())
		face(Vector3(7.47,2.976,s*1.093),Vector3(7.121,2.851,s*1.458),Vector3(7.016,3.116,s*1.422),Vector3(7.359,3.131,s*1.093),ENAMEL,(X+v).normalized())
		face(Vector3(7.126,2.851,s*1.454),Vector3(6.643,2.851,s*1.504),Vector3(6.513,3.126,s*1.501),Vector3(7.019,3.116,s*1.422),ENAMEL,v)
		if s>0:
			crest(Vector3(7.555,2.801,0),-Z,Y,.254)
			disc(Vector3(6.395,4.93,0),X,.357,.649,RED,16)
			disc(Vector3(6.696,4.93,0),X,.303,.108,IRON,16)
			disc(Vector3(6.762,4.93,0),X,.256,.06,BRIGHT,16)
			disc(Vector3(6.804,4.93,0),X,.217,.042,LOW_BEAM,24)
			disc(Vector3(7.54,2.277,0),X,.111,.046,BRIGHT,10)
		disc(Vector3(6.49,4.822,s*1.147),X,.109,.293,RED,12)
		disc(Vector3(6.658,4.822,s*1.147),X,.071,.052,SOFT,12)
		for j in [-1,0,1]:
			block(7.787,2.574+j*.097,s*.952,.019,.017,.379,IRON)
	else:
		bolts(light+X*.164,-Z,Y,.224,.019,BASALT)
		annulus(light+X*.221,-Z,Y,.202,.178,GUNMETAL,24)
		for j in range(-3,4):
			var span=sqrt(.174*.174-j*j*.044*.044)
			line(light+X*.225+Z*(j*.044)-Y*span,light+X*.225+Z*(j*.044)+Y*span,.006,DIPPED)
		# Rolled metal visor and the ceramic fasteners at its feet.
		var last=light+Y*.091-Z*.228
		for j in range(1,13):
			var angle=lerpf(.379,PI-.379,j/12.)
			var pt=light+Y*(sin(angle)*.247)-Z*(cos(angle)*.247)
			face(last+X*.136,last+X*.219,pt+X*.219,pt+X*.136,TIN,(pt-light).normalized())
			last=pt
		for z0 in [-.192,.192]:
			line(light+X*.162+Z*z0,light+X*.257+Z*z0,.029,IRON)
			block(7.806,2.574,.952*s+z0,.037,.267,.028,TIN)
		if s>0:
			annulus(Vector3(6.833,4.93,0.),-Z,Y,.263,.214,GUNMETAL,28)
			bolts(Vector3(6.837,4.93,0.),-Z,Y,.239,.012,NICKEL,10)
			for i in [-1.,0.,1.]:
				var hh=.187 if i else .204
				block(6.835,4.93,i*.089,.008,hh*2.,.008,DIPPED)
		annulus(Vector3(7.805,2.576,s*.952),-Z,Y,.218,.201,TIN)
		for ii in [-1,1]:
			var near=Vector3(7.08,2.11,s*1.473)
			var far=Vector3(6.759,2.11,s*1.504)
			var up=Y*(.38 if ii==1 else 0.)
			stroke([near+up,near+up+Z*s*.075,far+up+Z*s*.075,far+up],.032,CREAM)
		for j in 4:
			var p=Vector3(7.553,2.105+.074*j,s*.573)
			block(p.x,p.y,p.z,.04,.039,.781,BASALT)
		for j in [0,1]:
			var z=s*(.637+j*.289)
			line(Vector3(6.874,3.371,z),Vector3(7.082,3.371,z),.035,BRASS)
		block(6.899,3.355,s*.789,.091,.055,.301,OXIDE)
		for j in range(0,3):
			var dz=s*(.727+j*.257)
			block(6.162,5.013,dz,.319,.073,.054,TIN)

func engine_steps(s:float,fine:bool):
	if not fine:
		# Walkable side ledge, contrasting stanchions and folding steps at each end.
		var z=s*1.541
		block(-2.326,2.005,1.408*s,9.55,.075,.306,STEEL)
		for off in [-6.954,-5.573,-4.071,-2.571,-1.071,.429,1.971]:
			block(off,2.447,z,.055,.932,.06,IRON)
			block(off,2.846,z,.056,.178,.064,ENAMEL)
		for y0 in [2.48,2.91]:
			block(-2.49,y0,z,9.02,.048,.057,ENAMEL if y0>2.5 else TIN)
		line(Vector3(1.97,2.91,z),Vector3(2.41,2.714,z),.058,ENAMEL)
		line(Vector3(-6.96,2.898,z),Vector3(-7.159,2.499,s*1.386),.066,ENAMEL)
		for x in [-7.006,3.088,6.931]:
			for j in range(3):
				var width=.71 if x>1 and x<5 else .669
				block(x,.543+j*.242,s*1.506,width,.068,.244,STEEL)
				block(x,.569+j*.242,s*1.61,width,.054,.036,OCHRE)
			for d in SIDES:block(x+d*.326,.831,s*1.48,.062,.643,.177,IRON)
	else:
		for x in [-6.954,-5.573,-4.071,-2.571,-1.071,.429,1.971]:
			block(x,2.057,s*1.547,.139,.153,.093,BASALT)
			block(x,2.063,s*1.605,.051,.052,.027,NICKEL)
		for j in range(23):
			block(-6.8+j*.399,2.051,s*1.407,.041,.029,.258,IRON)
		for x in [2.737,3.441]:
			stroke([Vector3(x,1.051,s*1.489),Vector3(x,1.218,s*1.61),Vector3(x,1.748,s*1.61),Vector3(x,1.973,s*1.533)],.043,NICKEL)
		for x in [-6.875,-3.398,2.129]:
			block(x,1.369,s*1.586,.139,.112,.041,AMBER)
			block(x+.22,1.369,s*1.586,.231,.112,.041,CREAM)

func pilot(fine:bool):
	# Centre the bolted plough carrier on the front buffer beam.
	k.push(Vector3(-.131,0.,0.))
	if not fine:
		block(7.545,1.201,0,.326,.501,3.22,RED)
		block(7.681,1.431,0,.204,.098,3.236,STEEL)
		block(7.81,1.079,0,.253,.296,.458,BASALT)
		block(7.994,1.085,-.07,.21,.239,.341,CASTING)
		block(8.137,1.143,.076,.148,.189,.237,TIN)
		block(8.029,1.08,.194,.121,.302,.076,BLACK)
		for s in SIDES:
			disc(Vector3(7.844,1.136,s*.915),X,.184,.289,BLACK,16)
			disc(Vector3(8.014,1.131,s*.915),X,.221,.073,STEEL,16)
			# Two sloping snowplough halves, both ending above rail level.
			var a=Vector3(8.157,.234,0)
			var b=Vector3(7.716,.234,s*1.659)
			var c=Vector3(7.419,.971,s*1.619)
			var d=Vector3(7.847,.935,0)
			var n=Vector3(.91,.405,.25*s).normalized()
			face(a,b,c,d,IRON,n)
			var backing=-X*.071
			face(a+backing,d+backing,c+backing,b+backing,BASALT,-n)
			face(b,b+backing,c+backing,c,OXIDE,Z*s)
			face(a,a+backing,b+backing,b,IRON,-Y)
			for t in [.28,.72]:
				var low=a.lerp(b,t)+backing
				var top=d.lerp(c,t)+backing
				line(low,top,.091,IRON)
				line(low,Vector3(7.266,1.036,low.z),.11,BASALT)
			line(a,b,.119,TIN)
			line(c,d,.096,OXIDE)
			line(b,c,.076,RED)
			for j in range(4):
				var lo=(j+.22)*.207
				var hi=lo+.102
				var p=a.lerp(b,lo)
				var q=a.lerp(b,hi)
				var r=d.lerp(c,hi+.14)
				var t=d.lerp(c,lo+.14)
				face(p.lerp(t,.16)+n*.018,q.lerp(r,.16)+n*.018,r+n*.018,t+n*.018,
					Color(.686,.449,.172,.35),n)
			block(7.727,1.209,s*1.412,.095,.318,.199,BASALT)
			block(7.812,1.259,s*1.412,.085,.118,.142,SOFT)
	else:
		disc(Vector3(8.026,1.221,-.078),Y,.059,.076,FOUNDRY,10)
		disc(Vector3(8.026,1.261,-.078),Y,.032,.026,TIN,8)
		for s in SIDES:
			bolts(Vector3(8.063,1.131,s*.915),-Z,Y,.165,.022,NICKEL,6)
			annulus(Vector3(8.057,1.131,s*.915),-Z,Y,.152,.138,GUNMETAL,20)
			for z0 in [1.211,.349]:
				block(7.708,1.261,z0*s,.033,.33,.041,OXIDE)
				for y0 in [1.168,1.392]:disc(Vector3(7.742,y0,z0*s),X,.026,.049,BRIGHT,6)
			pipe([Vector3(7.778,1.331,s*.593),Vector3(7.996,1.285,s*.617),Vector3(8.082,.876,s*.588),Vector3(8.093,.752,s*.438),Vector3(8.024,.922,s*.381)],.045,RUBBER)
			disc(Vector3(7.833,1.312,s*.593),X,.074,.066,COPPER,8)
			for j in 6:
				var t=(j+.5)/6.
				disc(Vector3(8.191-.451*t,.279,s*1.654*t),X,.022,.059,BRIGHT,6)
	k.pop()

func roof_gear(fine:bool):
	for x in [-5.513,-1.914,.524]:
		if not fine:block(x,4.487,0,2.071,.111,2.063,IRON)
		fan(Vector3(x,4.578,0),X,-Z,.904,fine)
	for x in [-3.67,1.822]:
		var r=.348 if x<0 else .164
		if not fine:
			block(x,4.578,0,r*2.997,.241,1.717,BASALT)
			tube(Vector3(x,4.618,0),Vector3(x,5.091,0),r,IRON,12,r*.897)
			disc(Vector3(x,4.872,0),Y,r*1.056,.093,BRIGHT)
			disc(Vector3(x,5.131,0),Y,r*.998,.164,BASALT)
			disc(Vector3(x,5.218,0),Y,r*.794,.017,BLACK,14)
			annulus(Vector3(x,5.23,0),X,-Z,r*.969,r*.761,STEEL,14)
		else:
			for s in SIDES:
				disc(Vector3(x,4.732,s*.622),Y,.068,.083,BRASS,8)
				line(Vector3(x-r,4.802,s*.63),Vector3(x+r,4.802,s*.63),.041,TIN)
	if not fine:
		block(3.13,5.079,0,1.111,.141,1.487,IRON)
		block(3.13,5.163,0,.904,.121,1.339,RED)
		block(5.49,5.094,0,.691,.214,1.472,OXIDE)
		disc(Vector3(2.571,5.143,.987),Y,.091,.212,BLACK)
		tube(Vector3(2.572,5.189,.987),Vector3(2.319,6.066,.987),.034,STEEL,6,.015)
		for s in SIDES:
			var z=s*.568
			disc(Vector3(5.532,5.279,z),X,.091,.523,BRASS,10)
			tube(Vector3(5.768,5.279,z),Vector3(6.112,5.279,z),.08,COPPER,12,.175)
			disc(Vector3(6.126,5.279,z),X,.175,.06,BRASS,12)
			disc(Vector3(6.161,5.279,z),X,.147,.035,BLACK,12)
	else:
		for s in SIDES:
			for j in 11:
				var at=-6.35+j*.819
				line(Vector3(at,4.312,s*1.19),Vector3(at,4.453,s*1.054),.041,TIN)
				block(at,4.516,s*1.009,.067,.163,.093,BRIGHT)
			for x in [2.51,3.77,4.811]:
				block(x,5.033,s*.988,.067,.039,.674,IRON)
			block(3.15,5.239,s*.445,.446,.073,.067,TIN)
			for j in 6:block(4.071+j*.142,5.126,s*.294,.061,.072,.492,BLACK)

func vestibule(s:float,fine:bool):
	# Rounded rubber gangway with three continuous pleats. Its wear plate
	# ends at the 13.2 m spacing datum of the adjoining passenger car.
	var u=-Z*s
	var normal=X*s
	var origin=Vector3(6.169*s,2.763,0.)
	if not fine:
		var last=[]
		var colour=SEAL
		for spec in [[0.,.0],[.056,.093],[.112,.0],[.183,.099],[.239,.0],[.311,.084],[.356,.0],[.422,.057]]:
			var loop=corners(origin+normal*spec[0],u,Y,1.343+spec[1],2.487+spec[1],.113,2)
			for i in loop.size():
				var next=(i+1)%loop.size()
				if last.is_empty():continue
				face(last[i],last[next],loop[next],loop[i],colour)
			last=loop
			colour=RUBBER if spec[1]>.02 else SEAL
		for i in last.size():triangle(origin+normal*.422,last[i],last[(i+1)%last.size()],BASALT,normal)
		block(6.394*s,1.481,0.,.407,.067,1.427,TIN)
		for side in SIDES:
			disc(Vector3(6.213*s,2.124,1.077*side),X,.099,.117,BASALT)
			disc(Vector3(6.29*s,2.124,1.077*side),X,.071,.045,STOP)
	else:
		panel(origin+normal*.427,u,Y,.792,1.841,.064,.058,.002,IRON,PETROL)
		for side in SIDES:
			var at=Vector3(6.203*s,2.622,1.254*side)
			stroke([at,at+normal*.077+Y*.062,at+normal*.077+Y*.531,at+Y*.583],.025,STEEL)
			line(Vector3(6.198*s,3.78,1.067*side),Vector3(6.41*s,3.751,.709*side),.051,TIN)

func door_fittings(x:float,s:float,edge:float):
	# Hinges, rubber draft seal, metal toe plate and perforated steps are
	# common to the working saloon and to the coaches farther down the train.
	for y in [1.811,2.525,3.498]:
		var hinge=Vector3(x-.448*edge,y,1.611*s)
		disc(hinge,Y,.024,.142,TIN,7)
		block(hinge.x+.028*edge,y,hinge.z,.084,.062,.033,IRON)
		for sign_y in SIDES:disc(hinge+Y*(.055*sign_y),Y,.027,.017,GUNMETAL,6)
	block(x+.401*edge,2.609,1.611*s,.023,2.101,.033,SEAL)
	block(x+.322*edge,2.504,1.623*s,.091,.171,.02,STEEL)
	disc(Vector3(x+.326*edge,2.46,1.643*s),Z,.019,.023,BLACK,8)
	for t in SIDES:
		block(x+.344*t,2.003,1.643*s,.021,.361,.018,BRIGHT)
		for h in [1.842,2.173]:
			disc(Vector3(x+.34*t,h,s*1.649),Z,.014,.012,FOUNDRY,6)
	for j in 3:
		for sign_z in SIDES:
			block(x,1.296-j*.215,(1.487+.063*sign_z)*s,.866,.009,.028,IRON)

func coach(detail:bool):
	for s in SIDES:vestibule(s,detail)
	if not detail:
		loft([
			[1.486,-6.185,6.185,1.392,.176,.176,PETROL],
			[1.708,-6.185,6.185,1.524,.197,.197,TEAL],
			[2.398,-6.185,6.185,1.544,.212,.212,CREAM],
			[2.536,-6.185,6.185,1.546,.212,.212,TEAL],
			[2.671,-6.185,6.185,1.546,.212,.212,ENAMEL],
			[3.882,-6.185,6.185,1.546,.212,.212,TEAL],
			[4.096,-6.18,6.18,1.496,.218,.218,IRON],
			[4.191,-6.196,6.196,1.554,.231,.231,PETROL],
			[4.322,-6.189,6.189,1.514,.229,.229,CASTING],
			[4.496,-6.145,6.145,1.336,.229,.229,TIN],
			[4.661,-6.088,6.088,.981,.219,.219,TIN],
			[4.75,-6.049,6.049,.493,.182,.182,TIN]
		],3)
		for offset in [-4.35,-1.427,1.427,4.35]:
			block(offset,4.792,0,.921,.156,.797,IRON)
			block(offset,4.901,0,1.025,.081,.912,TEAL)
	else:
		for i in range(-6,7):
			var x=i*.933
			var section=[Vector3(x,4.223,-1.542),Vector3(x,4.346,-1.523),Vector3(x,4.527,-1.349),Vector3(x,4.689,-.994),Vector3(x,4.775,-.493)]
			var count=section.size()
			for j in count: section.append(Vector3(x,section[count-j-1].y,-section[count-j-1].z))
			stroke(section,.039,STEEL)
		for x in [-4.35,-1.427,1.427,4.35]:
			for i in range(6):block(x+(i-2.5)*.148,4.954,0,.085,.044,.706,IRON)
	for s in SIDES:
		var u=X*s
		for j in range(8):
			var x=(j-3.5)*1.201
			var p=Vector3(x,3.272,1.551*s)
			var lit=j not in [2,5] if s>0 else j not in [1,4,6]
			if not detail:
				var glass=COACH_LAMP if lit else GLASS
				if lit and j%2==1:glass=Color(.539,.441,.332,.70)
				panel(p,u,Y,1.073,1.13,.133,.079,.043,BASALT,glass)
				block(x,3.496,s*1.614,.968,.042,.053,IRON)
				block(x,2.669,s*1.579,1.121,.053,.085,BRIGHT)
				var height=[.14,.26,.38,.06,.31,.17,.12,.21][posmod(j+int(s),8)]
				block(x,3.752-height*.5,s*1.601,.854,height,.022,OXIDE if j%3==0 else WOOD)
				block(x,3.755-height,s*1.619,.912,.027,.024,BRASS)
				if lit:
					coach_window(x,s,j)
			else:
				block(x-.493,3.194,1.598*s,.022,.915,.032,BRIGHT)
				block(x,3.765,1.605*s,.867,.021,.043,NICKEL)
		coach_siding(s,detail)

func coach_siding(s:float,detail:bool):
	# Keep the full stripe, grab rails and door lamps in the primary pass.
	# Only secondary hardware should change when the coach leaves the stop.
	var u=X*s
	for edge in SIDES:
		var x=edge*5.397
		if not detail:
			block(x,2.627,1.55*s,1.059,2.368,.073,BASALT)
			block(x,2.627,1.589*s,.931,2.272,.035,PETROL)
			panel(Vector3(x,3.213,1.608*s),u,Y,.668,.907,.093,.061,.021,TIN,COACH_LAMP)
			block(x,1.934,1.604*s,.657,.427,.052,TEAL)
			for j in 3:
				block(x,1.259-j*.215,s*1.501,.972,.068,.297,TIN)
				block(x,1.27-j*.215,s*1.642,.966,.048,.044,VINTAGE)
			for d in SIDES:
				var at=x+d*.56
				stroke([Vector3(at,1.416,s*1.452),Vector3(at,1.541,s*1.642),Vector3(at,2.529,s*1.642),Vector3(at,2.688,s*1.553)],.04,VINTAGE)
				block(at,1.076,s*1.487,.045,.586,.116,IRON)
			block(x,3.939,1.563*s,.823,.173,.095,IRON)
			block(x,3.939,1.613*s,.707,.085,.028,DIPPED)
		else:
			door_fittings(x,s,edge)
			block(x+.301*edge,2.511,1.646*s,.147,.045,.055,NICKEL)
	if not detail:
		crest(Vector3(.02,2.066,1.559*s),u,Y,.257)
		numbers(Vector3(-2.94*s,2.054,1.564*s),u,Y,"216",.285,CREAM)
		for y in [1.784,2.239]:
			block(0,y,s*1.552,9.554,.044,.049,VINTAGE)
	else:
		for j in range(17):
			block((j-8)*.55,1.609,s*1.506,.033,.067,.039,NICKEL)
		for edge in SIDES:
			for level in range(5):
				block(edge*4.258,1.867+.073*level,1.563*s,.779,.042,.061,CASTING)

func silhouette(center:Vector3,normal:Vector3,axis:Vector3,points:Array,paint:Color):
	var mid=Vector3.ZERO
	var rim=[]
	for xy in points:
		var p=center+axis*xy[0]+Y*xy[1]
		mid+=p
		rim.append(p)
	mid/=rim.size()
	for i in rim.size():triangle(mid,rim[i],rim[(i+1)%rim.size()],paint,normal)

func coach_window(x:float,side:float,i:int):
	# Rounded seat backs, a shaded half-drawn curtain and varied silhouettes
	# cut out against each warm compartment, behind the outer glazing bead.
	var n=Z*side
	var mirror=1. if i in [0,1,4,7] else -1.
	var u=X*(side*mirror)
	var p=Vector3(x,2.819,1.605*side)
	var velvet=Color(.285,.165,.104,.77)
	var cloth=Color(.198,.218,.236,.85)
	var cheek=Color(.376,.247,.184,.8)
	var curtain=p+u*.351
	silhouette(curtain,n,u,[[.112,0.],[.105,.622],[-.078,.622],[.042,.249],[-.016,0.]],velvet)
	for j in 2:
		var c=curtain+u*(.077-j*.037)+n*.004
		line(c+Y*.218,c+Y*.625-u*(.035+j*.029),.014,WOOD)
	silhouette(p,n,u,[[-.412,0.],[-.426,.285],[-.348,.352],[-.217,.319],[-.171,0.]],velvet)
	if i in [2,6]:return
	var shorter=i in [3,7]
	var rise=-.052 if shorter else .025*float(i%3)
	var dx=[-.137,-.069,-.084,-.176,-.159,-.216,-.147,-.082][i]
	var shoulder=p+u*dx+n*.004
	var brim=shoulder+n*.004+Y*rise
	var head=brim+u*(.037 if shorter else .008)
	silhouette(shoulder,n,u,[[-.18,.0],[-.173,.193+rise],[-.111,.288+rise],[-.038,.328+rise],[.058,.326+rise],[.128,.24+rise],[.146,.0]],cloth)
	silhouette(head,n,u,[[-.062,.283],[-.107,.416],[-.074,.506],[.047,.514],[.089,.439],[.093,.394],[.115,.375],[.089,.371],[.077,.324],[.024,.326],[.018,.282]],cheek)
	silhouette(head+n*.003,n,u,[[-.063,.322],[-.121,.345],[-.124,.47],[-.084,.525],[-.015,.549],[.058,.522],[.093,.465],[.014,.442],[-.035,.399]],BASALT)
	if i%3==0:
		silhouette(head+n*.005,n,u,[[-.116,.444],[-.118,.5],[-.042,.576],[.083,.536],[.092,.477]],IRON)
		line(head-u*.12+Y*.447+n*.007,head+u*.144+Y*.474+n*.007,.03,BASALT)
	elif i%3==1:
		silhouette(head+n*.005,n,u,[[-.073,.369],[-.163,.321],[-.13,.474],[-.077,.483]],BASALT)
	silhouette(brim+n*.013,n,u,[[-.106,.292],[-.078,.344],[.084,.32],[.109,.254],[.017,.261]],OXIDE if i%2 else PETROL)
	if i in [0,3,5]:
		var a=shoulder+u*.034+Y*.183+n*.017
		var b=shoulder+u*.184+Y*.067+n*.017
		var c=b+u*.096+Y*.063
		line(a,b,.076,cloth)
		line(b,c,.058,cloth)
		line(c-u*.047,c+u*.068+Y*.103,.039,WOOD)

func thermal(detail:bool):
	for j in 3:
		var x=(j-1)*4.059
		var p=Vector3(x,3.066,0)
		if not detail:
			# Three removable thermal cassettes in split saddles. The shoulder
			# cones separate each vessel from its neighbour in the winter light.
			disc(p,X,1.307,3.15,LINEN,24)
			for s in SIDES:
				var dir=X*s
				tube(p+dir*1.537,p+dir*1.76,1.311,TIN,20,1.177)
				tube(p+dir*1.76,p+dir*1.89,1.177,OXIDE,20,.724)
				disc(p+dir*1.921,dir,.657,.112,BASALT,16)
				disc(p+dir*1.986,dir,.441,.052,STEEL,16)
				disc(p+dir*1.382,dir,1.358,.282,RED,24)
				disc(p+dir*1.163,dir,1.335,.077,IRON,24)
				disc(p+dir*1.542,dir,1.363,.087,BRASS,24)
				var site=p+dir*1.36
				block(site.x,1.791,0,.47,.59,2.462,BASALT)
				for d in SIDES:
					line(Vector3(site.x,1.667,d*.773),Vector3(site.x,2.493,d*1.294),.181,STEEL,.371)
					block(site.x,1.58,d*1.229,.61,.193,.421,RED)
			block(x,4.335,0,.93,.2,.984,IRON)
			disc(p+Y*1.451,Y,.429,.218,RED,16)
			disc(p+Y*1.591,Y,.495,.115,TIN,16)
			disc(p+Y*1.678,Y,.364,.093,BRASS,16)
			for s in SIDES:
				block(x,2.792,s*1.331,3.794,.506,.197,BASALT)
				block(x,2.795,s*1.443,3.591,.269,.057,Color(.804,.309,.092,.20))
				for m in [-1.,1.]:
					block(x,2.795+.193*m,s*1.442,3.733,.058,.086,COPPER)
				for m in [-1.,0.,1.]:
					block(x+1.181*m,2.798,s*1.491,.117,.471,.079,RED)
			for z in [-.703,.703]:
				disc(Vector3(x,4.229,z),X,.102,4.053,OXIDE,8)
				for offset in [-1.344,1.344]:
					line(Vector3(x+offset,3.769,z*1.47),Vector3(x+offset,4.257,z*1.574),.101,TIN)
		else:
			for s in SIDES:
				for m in range(-5,6):
					block(x+m*.318,2.794,s*1.489,.032,.33,.036,TIN)
				for t in SIDES:
					for m in range(4):
						var a=.294+m*.326
						var edge=p+X*(t*1.4)+Y*(1.377*sin(a))+Z*(1.377*s*cos(a))
						disc(edge,Vector3(0,sin(a),s*cos(a)),.043,.049,BRIGHT,6)
				var z=s*1.112
				var up=Vector3(0,.852,-s*.523)
				var normal=Vector3(0,.523,s*.852)
				var tag=Vector3(x,3.749,z)+normal*.017
				panel(tag,X*s,up,.95,.414,.044,.033,.016,BRASS,PETROL,1)
				numbers(tag+normal*.027,X*s,up,"0"+str(j+1),.244,ENAMEL)
				block(x,4.369,s*.766,.648,.064,.105,TIN)
				for tag_x in [-.644,.644]:block(x+tag_x,4.254,s*.669,.088,.306,.172,IRON)
				for h in [2.731,2.852]:block(x,h,s*1.482,3.612,.029,.023,GUNMETAL)
				var valve=Vector3(x-.761,2.181,s*1.36)
				disc(valve,Z,.158,.213,IRON,12)
				disc(valve+Z*s*.124,Z,.117,.039,FOUNDRY,12)
				disc(valve+Z*s*.156,Z,.079,.025,BRASS,8)
				pipe([valve,valve+Y*.167,valve+Y*.244+X*.071,valve+Y*.244+X*.329,
					valve+Y*.358+X*.382],.026,TURNED,7)
				for dx in [-1.314,1.314]:
					var clip=Vector3(x+dx,2.184,s*1.33)
					disc(clip,X,.145,.082,TIN,12)
					line(clip-Y*.134,clip-Y*.367-Z*(s*.074),.051,TIN)
			var stem=p+Y*1.694
			for t in SIDES:
				block(stem.x+t*.273,stem.y+.038,stem.z,.036,.104,.041,FOUNDRY)
				disc(stem+X*(t*.273)+Y*.091,Y,.031,.018,TIN,6)
			bolts(p+Y*1.683,X,-Z,.433,.034,NICKEL,12)
			disc(p+Y*1.798,Y,.081,.21,COPPER,8)
			wheel(p+Y*1.91,X,-Z,.247,RED)
			for a in [-.75,.75]:
				tube(p+X*a-Y*1.001,p+X*a-Y*1.472,.189,BRIGHT,8)
	for s in SIDES:
		if not detail:
			block(0,1.569,s*1.382,12.372,.143,.235,RED)
			disc(Vector3(0,2.184,s*1.33),X,.125,12.336,COPPER,10)
			for x in [-6.105,-2.033,2.033,6.105]:
				disc(Vector3(x,2.184,s*1.33),X,.185,.135,IRON,10)
			# Protective shoulder rails bracket the top access covers.
			block(0,4.279,s*.929,12.167,.114,.418,IRON)
			handrail(Vector3(-6.015,4.32,s*1.088),Vector3(6.015,4.32,s*1.088),.63,1.61,ENAMEL,.039)
		else:
			for x in [-5.918,-2.013,2.013,5.918]:
				block(x,3.004,s*1.138,.082,2.716,.094,TIN)
				block(x,3.64,s*1.157,.28,.141,.143,OCHRE)
			for i in range(27):block(-5.998+.463*i,4.342,s*.91,.071,.024,.397,STEEL)
			var x=6.177*s
			stroke([Vector3(x,1.601,s*1.34),Vector3(x,3.99,s*1.34),Vector3(x,4.34,s*1.071)],.057,OCHRE)
			stroke([Vector3(x-.4*s,1.601,s*1.34),Vector3(x-.4*s,3.99,s*1.34),Vector3(x-.4*s,4.34,s*1.071)],.057,OCHRE)
			for m in 8:block(x-.2*s,1.788+m*.309,s*1.361,.436,.044,.047,BRIGHT)
			# End manifolds. Convex housings with a mechanical handwheel.
			disc(Vector3(6.166*s,3.07,0),X,.341,.193,IRON,14)
			disc(Vector3(6.291*s,3.07,0),X,.061,.246,BRASS,8)
			wheel(Vector3(6.429*s,3.07,0),-Z*s,Y,.31,RED)

func coal_car(detail:bool):
	if not detail:
		prism(Vector3.ZERO,X,Y,[[-5.511,1.571],[5.511,1.571],[6.096,3.718],[-6.096,3.718]],2.867,OXIDE)
		block(0.,1.539,0.,11.084,.144,2.773,IRON)
		for s in SIDES:
			block(0,3.71,1.472*s,12.338,.177,.212,TIN)
			block(0,1.694,1.46*s,11.418,.233,.226,BASALT)
			block(0,2.719,1.472*s,11.759,.102,.097,RUST)
			for j in 9:
				var x=(j-4)*1.358
				block(x,2.729,1.526*s,.136,2.017,.172,IRON)
				block(x,3.539,1.565*s,.23,.227,.153,TIN)
				block(x,1.604,1.488*s,.286,.239,.184,TIN)
			for j in [-1,1]:
				line(Vector3(5.548*j,1.742,s*1.487),Vector3(6.08*j,3.717,s*1.487),.157,TIN)
			block(s*6.025,3.676,0,.175,.196,3.037,IRON)
		coal_mound(Vector3(0,3.75,0),11.846,2.726,.495,23,8,true)
	else:
		for s in SIDES:
			for j in 8:
				var x=(j-3.5)*1.358
				line(Vector3(x-.6,1.921,s*1.517),Vector3(x+.6,2.584,s*1.517),.064,STEEL)
				line(Vector3(x+.6,2.793,s*1.517),Vector3(x-.6,3.524,s*1.517),.064,STEEL)
				for t in SIDES:
					block(x+t*.424,1.817,s*1.531,.158,.273,.138,CASTING)
					block(x+t*.424,1.796,s*1.637,.177,.054,.107,BRASS)
			for j in 9:
				var x=(j-4)*1.358
				for y0 in [2.224,2.708,3.411]:
					block(x,y0,s*1.619,.047,.047,.032,BRIGHT)
				block(x,3.769,1.492*s,.193,.089,.24,IRON)
				disc(Vector3(x,3.823,s*1.491),Y,.031,.026,FOUNDRY,6)
			for j in [1,5]:
				var x=s*(j-3.5)*1.358
				panel(Vector3(x,2.771,s*1.568),X*s,Y,1.203,.497,.044,.039,.021,TIN,BASALT)
				numbers(Vector3(x,2.778,s*1.607),X*s,Y,"702" if j==1 else "36",.296,LINEN)
			for j in 7:
				var x=(5.728+j*.077)*s
				block(x,1.741+j*.297,.713,.072,.058,.577,BRIGHT)
			for z in [.458,.968]:
				line(Vector3(5.688*s,1.658,z),Vector3(6.276*s,3.654,z),.053,TIN)
				for y in [1.744,3.519]:
					var x=(5.721+(y-1.744)*.286)*s
					line(Vector3(x,y,z),Vector3(x-.183*s,y,z),.052,CASTING)
			wheel(Vector3(6.263*s,2.681,-.713),-Z*s,Y,.246,RED)
			disc(Vector3(6.06*s,2.681,-.713),X,.06,.472,COPPER)

func coal_mound(center:Vector3,length:float,width:float,h:float,n:int,m:int,graded:bool=false):
	var row=[]
	for j in range(m+1):
		var next=[]
		for i in range(n+1):
			var p=2.*i/n-1.
			var q=2.*j/m-1.
			var edge=absf(p)>=.999 or absf(q)>=.999
			var dx=0. if edge else k.rng.randf_range(-.29,.29)
			var dz=0. if edge else k.rng.randf_range(-.29,.29)
			var slope=(1.-pow(absf(p),4.))*(1.-q*q)
			var top=0. if edge else slope*(.859+.106*cos(p*8.3+q)*cos(q*4.71)+k.rng.randf_range(-.113,.114))
			var a=center+Vector3((p*.5+dx/n)*length,(top-.115)*h,(q*.5+dz/m)*width)
			next.append(a)
			if i==0 or j==0:continue
			triangle(next[i-1],a,row[i-1],k.tint(COAL,.81,1.363))
			triangle(row[i-1],a,row[i],k.tint(COAL,.827,1.312))
			if not edge and k.rng.randf()>.22:
				var seed=k.rng.randf_range(.077,.203)
				if graded:
					# Shattered faces, not a repeated field of upright spikes.
					var dir=X.rotated(Y,k.rng.randf_range(-PI,PI))
					var tangent=dir.cross(Y)
					var axis=dir*seed
					var across=tangent*seed*k.rng.randf_range(.46,.96)
					var h0=seed*k.rng.randf_range(.28,.71)
					var lower=[a+axis*1.18,a-across*1.19,a-axis*.959,a+across]
					var crown=[a+axis*.64+Y*h0*.79,a-across*.417+Y*h0,
						a-axis*.511+Y*h0*.701,a+across*.473+Y*h0*.821]
					for side in 4:
						var other=(side+1)%4
						face(lower[side]-Y*.056,lower[other]-Y*.056,crown[other],crown[side],k.tint(COAL,.77,1.31))
					face(crown[0],crown[1],crown[2],crown[3],k.tint(COAL,.89,1.42),Y)
					continue
				var tip=a+Vector3(.018,seed*.913,-seed*.166)
				var rubble=[a+X*seed*1.19-Y*.038,a-Z*seed*.852+Y*.011,a-X*seed*.926-Y*.027,a+Z*seed*1.13-Y*.034]
				for l in 4:triangle(rubble[l],rubble[(l+1)%4],tip,k.tint(COAL,.91,1.731))
		row=next
