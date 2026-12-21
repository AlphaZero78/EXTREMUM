extends "res://world/architecture/landmarks.gd"
## Municipal buildings use the local brick and sheet-metal vernacular, but
## can be identified from the street or from above by different roof lines.

func pennant(x:float,z:float,y:float,height:float,length:float,cloth:Color) ->void:
	if not fine:
		k.drum(x,y+height*.5,z,.054,height,TIN,8,.036)
		k.drum(x,y+height+.027,z,.079,.12,GOLD,8,.037)
		var a=Vector3(x,y+height-.223,z)
		var d=Vector3(x,y+height-1.318,z)
		var low=d.lerp(a,.11)
		var fabric=k.v.size()
		for i in range(1,27):
			var u=i/26.
			var dx=u*length
			var dz=.24*sin(7.11*u)+.09*u*sin(14.58*u)
			var dy=-.16*u+.071*sin(8.81*u)
			var b=Vector3(x+dx,y+height-.223+dy,z+dz)
			var c=Vector3(x+dx,y+height-1.318+dy+u*.07,z+dz-.038*u)
			var p=c.lerp(b,.11)
			quad(low,p,b,a,cloth)
			quad(d,c,p,low,OAK)
			a=b
			d=c
			low=p
		k.moving_range(fabric,(k.frame*Vector3(x,0.,z)).x,length)
	else:
		k.wire(Vector3(x,y+height-.173,z),Vector3(x+.13,y+.17,z),.112,.019,SHELL,5)
		for pos in [height-.218,height-1.32]:k.drum(x,y+pos,z,.076,.061,COPPER,8)

func hall_building()->void:
	var w=11.78
	var d=9.342
	var z=d*.5
	var y=9.563
	rooms(0.,w,d,3,.641,2.934,F.STONE,BLUEGRAY,5,11)
	roof(w,d,y,1.818,3.115,LEAD,F.STONE,.335,.607)
	k.push(Vector3(0,0,z))
	steps(5.982,0,.641,1.97,4)
	for i in [-1.,1.]:
		var x=i*2.489
		if not fine:
			k.block(x,.711,.954,.871,.941,.83,BLUEGRAY)
			k.block(x,1.233,.954,.912,.185,.881,SHELL)
			lathe(x,1.33,.954,[[0.,.366],[.148,.349],[.231,.279],[3.01,.241],[3.102,.3],[3.238,.334]],PALE,10)
			k.block(x,4.585,.954,.804,.159,.788,PALE)
			k.block(x,4.711,.954,.859,.11,.831,BLUEGRAY)
			k.block(x,4.573,.492,.432,.245,1.11,F.STONE)
			k.block(x,2.478,.313,.142,.12,.618,F.CAST)
		else:
			for p in range(8):
				var a=p*PI/4.
				k.beam(Vector3(x+.278*cos(a),1.62,.954+.278*sin(a)),Vector3(x+.241*cos(a),4.297,.954+.241*sin(a)),.039,F.STONE)
			for h in [1.426,4.395]:k.drum(x,h,.954,.364,.087,BRONZE,10)
			k.block(x,.886,1.39,.387,.251,.071,F.IRON)
			box_rim(x,.886,1.429,.349,.216,.02,GOLD)
		if not fine:k.block(1.474*i,2.856,.117,.053,.051,.266,COPPER)
		sconce(1.474*i,2.55,.289,.155)
	if not fine:
		k.block(0.,4.853,.853,6.387,.213,2.113,F.STONE)
		k.block(0.,5.25,.49,6.112,.805,1.537,BLUEGRAY)
		k.block(0.,5.222,1.273,4.355,.786,.079,LAPIS)
		k.block(0.,5.756,.527,6.45,.267,1.828,PALE)
		k.block(0.,5.904,.566,6.722,.171,1.919,F.IRON)
		tri(Vector3(-3.353,5.942,1.372),Vector3(3.353,5.942,1.372),Vector3(0,7.244,1.372),SHELL)
		for s in [-1.,1.]:
			k.beam(Vector3(s*3.464,5.965,.611),Vector3(0,7.321,.611),.209,VERDIGRIS,1.947)
			k.beam(Vector3(s*3.315,5.863,1.527),Vector3(0,7.174,1.527),.092,BRONZE)
		k.block(0.,5.967,1.489,6.778,.088,.088,COPPER)
	else:
		# Rising sun set in the fronton, a relief of the valley emblem.
		disc(0.,6.261,1.423,.334,BRONZE,14)
		disc(0.,6.261,1.429,.262,COPPER,14)
		for i in range(11):
			var a=PI*i/10.
			var r=.588+.193*absf(cos(a))
			flash(cos(a)*r,6.213+sin(a)*r*.77,1.451,.052,.226+.226*absf(cos(a)),BRONZE,a-PI*.5)
		box_rim(0.,5.222,1.319,4.296,.757,.033,COPPER)
		for j in range(-11,12):
			k.block(j*.268,5.602,1.336,.094,.145,.156,PALE)
		for s in [-1.,1.]:
			for j in 3:
				k.block(s*(2.316+j*.234),5.261,1.272,.104,.671,.132,COPPER)
	k.pop()
	assembly_dome()
	pennant(.0,-.189,16.51,3.231,3.343,SIGNAL_RED)
	for s in [-1.,1.]:
		council_standard(3.538*s,z)
		chimney(s*3.686,-1.52,10.112,1.544,true,1)
		if not fine:
			k.block(s*(w*.5-.558),4.857,z+.097,.358,8.872,.317,PALE)
			k.block(s*(w*.5-.558),.884,z+.147,.564,1.651,.449,BLUEGRAY)

func bell_gable(base:float,z:float)->void:
	k.push(Vector3(0.,base,z))
	if not fine:
		k.block(0.,.38,0,2.842,.964,1.652,SOOT)
		k.block(0.,.79,0,3.139,.178,1.883,PALE)
		for sign_x in [-1.,1.]:
			k.block(sign_x*1.085,1.61,0,.418,1.75,1.619,CLAY)
			k.block(sign_x*1.085,2.318,0,.531,.259,1.753,SHELL)
		k.block(0.,2.562,0,2.763,.244,1.688,F.CAST)
		k.beam(Vector3(-1.21,2.283,0),Vector3(1.21,2.283,0),.146,CEDAR)
		var body=k.v.size()
		lathe(0,1.159,0,[[0.,.55],[.03,.557],[.092,.548],[.124,.507],[.156,.48],[.266,.347],[.427,.312],[.657,.297],[.716,.268],[.774,.215],[.788,.118],[1.114,.079]],BRONZE,36)
		lathe(0,1.159,0,[[0.,.55],[.0,.495],[.177,.391],[.379,.285],[.718,.161],[.736,0.01]],WALNUT,32)
		for section in [[1.261,.538],[1.31,.489],[1.79,.311],[1.834,.308]]:
			k.drum(0,section[0],0.,section[1],.016,GOLD,36)
		k.moving_range(body,base+2.268,-2.)
		var tongue=k.v.size()
		k.drum(0,1.534,0,.028,1.019,F.IRON,10)
		lathe(0,1.027,0,[[0.,.037],[.025,.076],[.085,.098],[.132,.082],[.174,.031]],PITCH,16)
		k.moving_range(tongue,base+2.007,-3.)
	else:
		for z0 in [-.79,.79]:
			strap(0,1.868,z0,.961,.798,.131,.116,CEDAR,12)
		for s in [-1.,1.]:
			k.tube(Vector3(s*.408,2.283,.017),Vector3(s*.408,2.283,.411),.104,TIN,12)
			k.tube(Vector3(s*.408,2.283,.408),Vector3(s*.408,2.283,.443),.065,GOLD,8)
		k.wire(Vector3(.417,2.231,.284),Vector3(.587,.863,.299),.093,.033,OAK,7)
	k.push(Vector3.ZERO,PI*.5)
	roof(1.61,2.472,2.783,.947,0.,VERDIGRIS,CLAY,.234,.433)
	k.pop()
	k.pop()

func _school_sled()->void:
	# The school has a low freight sledge for bringing in books. Runners,
	# battens and the loose rope all sit below the classroom windows.
	k.push(Vector3(-5.819,0.,.638),-.14)
	for s in [-1.,1.]:
		var z=.286*s
		k.block(.0,.043,z,1.748,.176,.088,WALNUT)
		k.block(.0,.006,z,1.753,.124,.101,TIN)
		k.beam(Vector3(-.862,.037,z),Vector3(-1.061,.261,z),.092,CEDAR)
		k.beam(Vector3(-1.062,.249,z),Vector3(-1.105,.412,z),.076,OAK)
		for x in [-.639,.119,.679]:
			k.block(x,.187,z,.068,.171,.072,BRONZE)
			k.block(x,.274,.0,.101,.067,.738,CEDAR)
	for j in 5:k.block(-.069,.338,(j-2)*.141,1.786,.072,.119,grain(OAK,.881+.039*(j%3)))
	k.tube(Vector3(-1.086,.364,-.342),Vector3(-1.086,.364,.342),.045,BRONZE,8)
	k.wire(Vector3(-1.067,.396,.231),Vector3(-.379,.391,.26),.036,.021,ASH,6)
	k.wire(Vector3(-.379,.391,.26),Vector3(-1.067,.396,-.248),.023,.019,ASH,7)
	k.push(Vector3(.178,.376,.012),.087)
	k.block(.0,.169,.0,.737,.341,.516,GREEN)
	for s in [-1.,1.]:
		k.block(s*.225,.176,.0,.042,.361,.542,BRONZE)
		k.block(.0,.314,s*.26,.764,.066,.036,grain(LAPIS,1.11))
	k.block(.0,.361,.0,.779,.056,.56,LAPIS)
	k.block(.0,.184,.268,.248,.126,.023,SHELL)
	for h in [.168,.207]:panel(.0,h,.283,.157,.011,SOOT)
	k.pop()
	k.pop()

func _waiting_seat(x:float)->void:
	k.push(Vector3(x,0.,.564))
	for s in [-1.,1.]:
		k.block(s*.769,.438,.0,.127,.098,.592,TIN)
		for t in [-1.,1.]:
			k.beam(Vector3(s*.823,-.104,t*.247),Vector3(s*.769,.466,t*.174),.077,F.IRON)
		k.beam(Vector3(s*.769,.371,-.172),Vector3(s*.769,.951,-.278),.068,F.IRON)
	for i in 4:k.block(.0,.513,.13*(i-1.5),1.993,.073,.111,grain(CEDAR,.874+.055*i))
	for i in 2:k.block(.0,.717+.143*i,-.206-.027*i,1.985,.121,.051,grain(OAK,.75+.061*i),Vector3(-.178,0.,.0))
	k.drum(.461,.771,.0,.123,.453,LAPIS,10)
	k.drum(.461,1.023,.0,.134,.066,TIN,10,.096)
	k.drum(.461,1.087,.0,.073,.089,PALE,9)
	k.drum(.182,.631,.0,.076,.165,SHELL,10)
	k.drum(.182,.718,.0,.081,.013,GREEN,10)
	k.pop()

func school_building()->void:
	var width=18.57
	var depth=9.151
	var z=depth*.5
	var y=9.542
	rooms(0,width,depth,3,.533,2.964,F.PLASTER,SOOT,7,12)
	school_roof(width,depth,y)
	for s in [-1.,1.]:
		chimney(s*6.691,-1.377,10.446,2.106,false,2)
		for t in [-1.,1.]:
			if not fine:
				k.block(s*3.967,4.832,t*(z+.086),.391,8.833,.351,F.BRICK2)
				k.block(s*3.967,.56,t*(z+.086),.666,1.262,.517,F.STONE)
				k.block(s*3.967,8.975,t*(z+.085),.634,.362,.513,SHELL)
			else:
				for j in 6:k.block(s*3.967,1.653+j*1.24,t*(z+.15),.44,.086,.318,BASALT)
	brace(-1.81,3.617,z,1.489,F.IRON,1.016)
	brace(1.81,3.617,z,1.489,F.IRON,1.016)
	k.push(Vector3(0,0,z))
	steps(4.628,0.,.533,1.543,3)
	if not fine:
		k.block(0.,8.259,.14,7.23,1.272,.26,LAPIS)
		k.block(0.,3.659,.869,4.859,.198,1.813,F.IRON,Vector3(.14,0,0))
		k.block(0.,3.549,1.752,4.91,.203,.134,BRONZE)
		k.block(0.,5.72,.056,2.166,2.893,.204,SOOT)
		k.block(0.,5.829,.157,1.858,2.772,.073,F.INK)
		for s in [-1,1]:
			k.block(s*2.021,1.845,1.049,.144,3.512,.155,F.CAST)
			k.block(s*2.021,.794,1.049,.283,.883,.296,F.STONE)
		for dx in [-1,0,1]:
			k.block(dx*1.66,3.614,.842,.056,.103,1.827,COPPER,Vector3(.14,0,0))
	else:
		_school_sled()
		box_rim(0.,8.259,.274,7.069,1.16,.046,GOLD)
		for s in [-1,1]:
			bolts(s*3.35,7.875,.279,0,.768,2,.043,RIM)
			plaque(s*1.48,1.85,0.,.691,1.358,.129,WALNUT)
			plaque(s*1.48,1.85,.133,.579,1.205,.026,SHELL)
			for j in 8:panel(s*1.48-.015,2.334-j*.117,.163,.278 if j%3 else .478,.03,BASALT)
	glasspane(0,5.808,.206,1.768,2.626,12,3,F.IRON)
	k.pop()
	bell_gable(11.596,3.923)

func clinic_building()->void:
	var w=10.717
	var d=8.514
	var z=d*.5
	var annex=tag=="plot_clinic"
	var y=4.201 if annex else 6.753
	rooms(0,w,d,1 if annex else 2,.516,3.54 if annex else 3.046,PALE,GREEN,5,13)
	ward_roof(w,d,y,annex)
	if not annex:clinic_trim(w,d,y)
	k.push(Vector3(0,0,z))
	if annex:
		k.push(Vector3(0.,.0,1.404))
		medical_seal(3.707,.476)
		k.pop()
	else:medical_seal(5.164,.994)
	steps(3.742,0,.516,1.437,3)
	if not fine:
		k.block(0.,3.423,.657,4.041,.201,1.615,GREEN)
		k.block(0.,3.336,1.472,4.07,.112,.071,F.CREAM)
		for s in [-1.,1.]:
			k.block(s*1.534,1.721,1.146,.118,3.436,.128,GREEN)
			k.block(s*1.534,.64,1.146,.229,.8,.215,BASALT)
			k.block(s*1.534,2.842,1.146,.177,.109,.217,COPPER)
	else:
		_waiting_seat(3.289)
		for i in 6:k.block((i-2.5)*.659,3.524,.62,.047,.06,1.441,F.IRON)
		for s in [-1.,1.]:
			var x=s*1.219
			k.block(x,3.307,1.001,.75,.08,.246,F.LAMP)
	k.pop()
	# Oxygen bottle rack at the rear.
	if not fine:
		k.block(1.06,.225,-z-.511,2.043,.481,.854,F.IRON)
		for i in 4:
			var x=.343+i*.486
			k.drum(x,.976,-z-.501,.203,1.413,LAPIS,9)
			k.drum(x,1.728,-z-.501,.203,.139,PALE,9,.114)
			k.drum(x,1.852,-z-.501,.069,.154,BRONZE,7)
		k.block(1.06,1.027,-z-.746,2.041,.093,.073,TIN)
	if annex:flue(w*.323,-1.267,5.967,1.371,.202,TIN)
	else:flue(w*.323,-1.267,6.784,2.331,.226,TIN)

func consulate()->void:
	var width=11.76
	var depth=8.45
	var z=depth*.5
	var y=6.899
	rooms(0,width,depth,2,.611,3.064,SHELL,BLUEGRAY,5,14)
	roof(width,depth,y,1.928,3.337,PITCH,F.STONE,.337,.527)
	embassy_radio()
	k.push(Vector3(0,0,z))
	steps(3.418,0,.611,1.296,3)
	if not fine:
		for s in [-1.,1.]:
			k.block(s*1.234,1.817,.792,.268,3.333,.316,PALE)
			k.block(s*1.234,.932,.792,.475,.983,.498,BLUEGRAY)
			k.block(s*1.234,3.437,.792,.424,.266,.413,SHELL)
		k.block(0.,3.619,.554,3.716,.168,1.539,BLUEGRAY)
		k.block(0.,3.784,.544,3.881,.176,1.673,BRONZE)
		k.block(0.,3.976,.49,3.573,.274,1.252,GREEN)
	else:
		for j in range(9):k.block((j-4)*.368,3.758,1.391,.147,.241,.054,COPPER)
		k.block(0.,3.979,1.134,2.771,.084,.047,PALE)
	k.pop()
	for s in [-1.,1.]:
		pennant(s*3.685,z+.624,0,10.56,2.42,SIGNAL_RED if s<0 else ENAMEL)
		if not fine:k.drum(s*3.685,.539,z+.624,.234,1.054,F.STONE,9,.177)
		chimney(s*3.647,-1.037,7.519,1.376,true,1)
