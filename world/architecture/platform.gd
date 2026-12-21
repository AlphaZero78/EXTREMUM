extends "res://world/architecture/facade.gd"
## The column grid, lamp hangers and step positions match the simulation.
## Y=1.005 is the walking level. Keep the two lanes at Z=-.04 and +1.22 clear.
const CENTER=.52
const SPAN=4.87

func platform() ->void:
	pavement()
	canopy()
	for side in [-1.,1.]:
		var z=CENTER+2.86*side
		for j in 10:
			var x=(j-4.5)*SPAN
			column(x,z)
			if j<9:arch(x+SPAN*.5,z)
			if j%2==0:hanger(x+1.75,z)
		for x in [-15.34,12.65]:
			if side<0:bench(x,z+.545,0.)
			else:bench(x,z+.797,PI)
	for j in 10:cross_frame((j-4.5)*SPAN)
	for s in [-1.,1.]:
		wayboard(s*7.305,1 if s>0 else 2)
		k.push(Vector3(s*24.1,1.005,.593),s*PI*.5)
		cart()
		k.pop()
	k.push(Vector3(-5.29,1.005,-1.926),-.296)
	suitcase(0,0,0,.79,.54,.345,grain(CEDAR,.781))
	suitcase(.118,.548,.003,.589,.388,.292,GREEN)
	k.pop()
	k.push(Vector3(-4.03,1.005,-1.683),.329)
	suitcase(0.,0.,0.,1.06,.71,.557,WINE)
	k.pop()
	k.push(Vector3(9.584,1.005,3.164),.295)
	suitcase(0.,0.,0.,.949,.621,.442,OAK)
	suitcase(.207,.632,0.,.581,.349,.312,grain(GREEN,.88))
	k.pop()
	k.push(Vector3(10.38,1.005,2.85),-.18)
	suitcase(0.,0.,0.,.36,.695,.631,grain(WALNUT,.69))
	k.pop()
	notice_board(-8.857,3.868,PI)
	notice_board(4.822,4.931,0.)
	for j in [-2,1]:
		var x=(j+.32)*SPAN
		if not fine:
			k.drum(x,1.387,-2.316,.273,.783,PITCH,10)
			k.drum(x,1.783,-2.316,.33,.103,TIN,10)
			k.drum(x,1.832,-2.316,.245,.016,SHADE,10)
		else:
			for i in range(10):
				var a=TAU*i/10.
				k.block(x+.266*cos(a),1.424,-2.316-.266*sin(a),.034,.634,.037,BRONZE)

func pavement()->void:
	if not fine:
		k.block(0,.381,.9,57.09,.798,9.546,BLUEGRAY)
		k.block(0,.869,.9,57.148,.238,9.73,F.CONCRETE)
		var links=28
		var front=5.759
		var span=57.128/links
		for i in links:
			var x=(i-(links-1.)*.5)*span
			var style=(i*17+variant)%7
			for j in range(7):
				var z=front-1.389*(j+.5)
				paving(x,1.004+(.0002 if j%2 else 0.),z,span-.022,1.374,grain(F.CONCRETE,.71+((j+8)*style%9)*.023))
			k.block(x,.942,-3.847,span-.006,.165,.261,grain(SHELL,.81+.017*(i%8)))
			k.block(x,.95,5.652,span-.014,.113,.261,grain(SHELL,.76+.029*(i%7)))
			if i%2==0:
				k.block(x,.493,-3.934,.24,.892,.162,F.IRON)
				k.block(x,.46,5.731,.304,.886,.126,F.IRON)
			paving(x,1.012,-3.407,span-.03,.136,PALE)
		for side in [-1.,1.]:
			k.block(0,.844,.906+side*4.84,57.327,.175,.135,F.IRON)
			k.block(0,.206,.934+side*4.831,57.236,.273,.166,BASALT)
			k.block(0,.926,.921+side*4.876,57.317,.065,.086,RIM)
		for j in range(-18,19):
			var x=j*1.471
			paving(x,1.017,-3.118,1.19,.074,AMBER)
	for x in [-20.,0.,20.]:
		k.push(Vector3(x,0.,0.))
		steps(4.48,5.724,.983,1.717,5)
		k.pop()
	if fine:
		# Expansion joints and kerb drainage rings across the platform edge.
		for e in [-1.,1.]:
			var dz=2.24*e+.41
			for i in range(-11,12):
				var x=2.36*i
				paving(x,1.012,dz,.752,.176,F.INK)
				for j in range(8):
					paving(x+(j-3.5)*.093,1.019,dz,.041,.176,TIN)
			for j in range(28):
				var x=(j-13.5)*2.04
				paving(x,1.012,.536+e*2.285,2.026,.013,grain(BASALT,.75))
			for j in range(14):
				var x=(j-6.49)*4.068
				k.block(x,.698,.92+e*4.865,.203,.179,.062,RIM)
				if e==1:bolts(x-.057,.714,5.828,.111,0,2,.019,F.IRON)
	# Keep the end posts in the main cut. The fine pass only adds the
	# narrow uprights and copper rail fitted to these same supports.
	for s in [-1.,1.]:
		railing(Vector3(s*28.27,.991,-.924),Vector3(s*28.27,.991,5.384),.971,.189)
		if fine:
			for index in 5:
				var z=-.924+index*1.577
				k.block(s*28.27,1.032,z,.159,.062,.17,RIM)
				k.drum(s*28.27,1.109,z,.065,.126,BRONZE,7)

func column(x:float,z:float)->void:
	if not fine:
		k.block(x,1.181,z,.593,.352,.593,BASALT)
		k.block(x,1.406,z,.546,.13,.546,F.STONE)
		k.block(x,1.692,z,.45,.557,.45,grain(LAPIS,.76))
		lathe(x,1.936,z,[[0.,.263],[.103,.274,BRONZE],[.169,.216],[.218,.195],[.302,.163],[2.248,.128],[2.294,.177],[2.356,.174,COPPER],[2.407,.173],[2.487,.152],[2.761,.159],[2.917,.236],[2.993,.271]],LAPIS,8)
		k.block(x,5.003,z,.523,.176,.493,BRONZE)
		k.block(x,5.536,z,.294,.998,.242,F.IRON)
		k.block(x,5.922,z,.519,.259,.557,grain(F.CAST,.72))
	else:
		for s in [-1.,1.]:
			for t in [-1.,1.]:
				k.beam(Vector3(x+.114*s,2.195,z+.114*t),Vector3(x+.091*s,4.161,z+.091*t),.036,F.CAST)
				k.block(x+.218*s,1.711,z+.211*t,.046,.468,.052,COPPER)
			k.push(Vector3(x,0,z),s*PI*.5)
			box_rim(0,1.729,.228,.31,.397,.043,F.CAST)
			panel(0,1.729,.23,.196,.061,BRONZE)
			bolts(-.183,1.399,.278,.367,0,2,.031,F.IRON)
			bolts(-.164,5.021,.267,.332,0,2,.036,F.IRON)
			k.pop()
		k.drum(x,2.351,z,.18,.051,BRONZE,8)
		k.drum(x,4.044,z,.162,.064,BRONZE,8)
		k.drum(x,4.873,z,.261,.06,GOLD,8)

func arch(x:float,z:float)->void:
	# Continuous arch with pierced triangular spandrels. Shorter frame
	# members at the crown keep the view open from the platform axis.
	if not fine:
		strap(x,4.153,z-.068,2.394,1.63,.141,.146,LAPIS,14)
		k.block(x,5.912,z,4.878,.186,.238,F.IRON)
		k.block(x,5.788,z,4.87,.079,.266,F.CAST)
		for i in [-1.,1.]:
			k.beam(Vector3(x+i*2.279,4.572,z),Vector3(x+i*.864,5.839,z),.089,F.IRON)
			k.beam(Vector3(x+i*2.317,5.441,z),Vector3(x+i*1.617,5.846,z),.09,F.CAST)
			k.block(x+i*2.19,5.18,z,.285,.443,.214,RIM)
	else:
		for s in [-1.,1.]:
			var px=x+s*1.971
			strap(px,5.508,z-.051,.211,.211,.045,.105,BRONZE,9,0.,TAU)
			for j in range(4):
				var center=x+s*(.878+j*.342)
				var zy=4.15+sqrt(maxf(.001,1.-pow((center-x)/2.399,2.)))*1.63
				k.block(center,(5.914+zy)*.5,z,.044,5.914-zy,.084,F.CAST)
		for side in [-1.,1.]:
			var face=z+side*.081
			strap(x,4.153,face-.017,2.277,1.517,.036,.034,BRONZE,14)
			k.push(Vector3(x,0,z),0. if side>0 else PI)
			for offset in [-2.18,2.18]:bolts(offset,5.035,.114,0,.091,4,.027,BRONZE)
			k.pop()

func hanger(x:float,z:float)->void:
	if not fine:
		k.drum(x,5.258,z,.037,1.484,F.INK,7)
		k.drum(x,5.72,z,.135,.119,BRONZE,8)
		lathe(x,4.013,z,[[0.,.049],[.076,.134],[.139,.214],[.312,.209],[.344,.253,F.IRON],[.347,.395],[.425,.395],[.605,.125,BRONZE],[.667,.114]],F.LAMP,10)
		k.drum(x,4.719,z,.117,.154,F.IRON,8)
	else:
		for i in 5:
			var a=i*TAU/5.
			k.beam(Vector3(x+.181*cos(a),4.389,z+.181*sin(a)),Vector3(x+.068*cos(a),4.051,z+.068*sin(a)),.025,F.CAST)
		k.drum(x,4.343,z,.408,.056,COPPER,10)
		k.drum(x,4.049,z,.129,.05,F.IRON,8)
		k.drum(x,4.84,z,.084,.087,RIM,8)
		k.drum(x,4.998,z,.066,.119,BRONZE,8)

func cross_frame(x:float)->void:
	if not fine:
		k.block(x,6.018,CENTER,.211,.228,11.953,F.IRON)
		k.block(x,5.87,CENTER,.269,.079,11.917,F.CAST)
		for s in [-1.,1.]:
			var start=CENTER+2.86*s
			k.beam(Vector3(x,4.414,start),Vector3(x,5.923,CENTER+4.678*s),.167,F.IRON)
			k.beam(Vector3(x,4.645,start),Vector3(x,5.925,CENTER+1.275*s),.142,F.IRON)
			k.beam(Vector3(x,5.948,CENTER+s*5.854),Vector3(x,7.475,CENTER+s*.967),.152,grain(F.CAST,.83))
			k.beam(Vector3(x,6.113,CENTER+s*1.452),Vector3(x,7.165,CENTER+s*1.452),.135,RIM)
			k.beam(Vector3(x,6.113,CENTER+s*2.299),Vector3(x,7.086,CENTER+s*1.473),.079,TIN)
			k.beam(Vector3(x,6.113,CENTER+s*1.402),Vector3(x,6.989,CENTER+s*2.872),.093,F.IRON)
	else:
		for s in [-1.,1.]:
			var start=CENTER+s*2.86
			for j in [1.918,3.83,4.124]:
				k.block(x,5.937,CENTER+j*s,.312,.311,.194,RIM)
			k.push(Vector3(x,0,start),PI*.5)
			for side in [-1.,1.]:
				plaque(0.,4.717,.158,.241,.331,.069,LAPIS,.016)
				bolts(-.066,4.617,.237,.136,0,2,.027,COPPER)
				bolts(-.066,4.791,.237,.136,0,2,.027,COPPER)
				if side<0:k.frame=k.frame.rotated_local(Vector3.UP,PI)
			k.pop()
		k.wire(Vector3(x-.144,5.81,CENTER-2.733),Vector3(x-.144,5.87,CENTER+2.713),.238,.022,F.INK,6)

func vault_point(i:int)->Vector3:
	var a=(i-5.)*PI/10.
	return Vector3(.0,6.977+2.051*cos(a),CENTER+2.936*sin(a))

func train_shed()->void:
	# A working winter station needs daylight even when the grid is down.
	# Ten rows of glazing are laid between the same transverse trusses
	# that hold up the platform awnings. The lamps stay below the girders.
	var width=47.592
	var end=Vector3.RIGHT*width*.5
	var light=Color(.797,.531,.242,.70)
	for i in 10:
		var a=vault_point(i)
		var b=vault_point(i+1)
		if not fine:
			# Replaceable panes, split at the structural grid. Only the
			# diffusion strips down the flanks pick up light from below.
			for j in 10:
				var left=end*(j*.2-1.)
				var right=end*((j+1)*.2-1.)
				var finish=GLAZE if (i+j)%4 else F.GLASS
				if i in [1,8] and j not in [0,9]:finish=light
				quad(a+left,b+left,b+right,a+right,finish)
			k.beam(a-end,a+end,.107,LAPIS)
			for j in 11:
				var offset=end*(j*.2-1.)
				k.beam(a+offset,b+offset,.224 if j in [0,5,10] else .154,F.IRON)
		else:
			for j in range(-9,10,2):
				var across=end*(j*.1)
				k.beam(a+across,b+across,.074,TIN)
			for side in [-1.,1.]:
				var overhang=end*side+Vector3.RIGHT*side*.115
				k.beam(a+overhang,b+overhang,.069,COPPER)
			for j in 10:
				var x=SPAN*(float(j)-4.5)
				k.beam(Vector3(x,a.y-.095,a.z),Vector3(x,b.y-.095,b.z),.054,F.CAST)
	if not fine:
		k.block(.0,9.093,CENTER,width+.328,.247,.289,LAPIS)
		k.block(.0,9.219,CENTER,width+.419,.094,.244,COPPER)
		for side in [-1.,1.]:
			k.block(.0,6.968,CENTER+2.928*side,width+.163,.28,.259,LAPIS)
			k.block(.0,7.108,CENTER+3.021*side,width+.22,.086,.129,COPPER)
	# A fan of braces transmits the thrust to the transverse beams.
	for face in 2:
		k.push(Vector3((1 if face==0 else -1)*width*.5,.0,CENTER),PI*(.5+face))
		if not fine:
			k.block(.0,6.923,.0,6.169,.171,.224,F.CAST)
			k.block(.0,6.713,.0,6.892,.134,.123,BRONZE)
			strap(.0,6.961,.026,2.931,2.048,.173,.173,LAPIS,16)
			for j in 10:
				var a=PI*j/10.
				var b=PI*(j+1)/10.
				tri(Vector3(0.,6.966,.0),Vector3(2.895*cos(a),6.966+2.039*sin(a),.0),Vector3(2.895*cos(b),6.966+2.039*sin(b),.0),DIM)
			for j in range(1,10):
				var a=PI*j/10.
				k.beam(Vector3(.0,6.962,.095),Vector3(2.889*cos(a),6.962+2.024*sin(a),.095),.104,LAPIS)
			k.tube(Vector3(0.,6.991,.104),Vector3(0.,6.991,.244),.481,BRONZE,16,.383)
			disc(.0,6.991,.25,.283,PALE,16)
		else:
			strap(.0,6.961,.189,2.928,2.036,.057,.062,COPPER,24)
			strap(.0,6.961,.076,1.907,1.364,.053,.027,BRONZE,18)
			for i in range(-7,8):disc(i*.403,6.935,.121,.032,GOLD,7)
		k.pop()

func canopy()->void:
	for s in [-1.,1.]:
		var z=CENTER+4.321*s
		var end=CENTER+5.897*s
		if not fine:
			k.block(0.,6.341,z,47.584,.263,3.406,PITCH,Vector3(s*.303,0,0))
			k.block(0.,5.94,end,47.827,.282,.282,F.IRON)
			k.block(0.,5.729,end+.033*s,47.919,.168,.212,LAPIS)
			k.block(0.,5.641,end+.044*s,47.95,.052,.222,BRONZE)
			k.block(0.,6.069,end+.129*s,47.924,.078,.126,RIM)
			for j in range(60):
				k.block((j-29.5)*.79,6.481,z,.051,.062,3.416,LEAD,Vector3(s*.303,0,0))
			# Tie the two upper chords into the glazed vault.
			for j in 5:
				k.block(0,7.426-j*.291,CENTER+s*(.965+j*.937),47.289,.114,.109,grain(F.IRON,.88))
			for j in 10:
				var x=(j-4.5)*SPAN
				k.beam(Vector3(x,7.435,CENTER+.965*s),Vector3(x,8.859,CENTER+.905*s),.112,F.CAST)
				k.beam(Vector3(x,7.185,CENTER+1.887*s),Vector3(x,8.819,CENTER+.949*s),.082,F.CAST)
			k.block(0,5.652,CENTER+s*2.86,47.318,.052,.052,F.INK)
		else:
			for j in range(19):
				var x=(j-9)*2.563
				k.block(x,5.846,end,.072,.375,.372,COPPER)
				k.block(x,6.475,z,.101,.055,3.42,grain(RIM,.72),Vector3(s*.303,0,0))
			for j in range(9):
				k.wire(Vector3(SPAN*(j-4.5),5.709,CENTER+s*2.86+.134),Vector3(SPAN*(j-3.5),5.709,CENTER+s*2.86+.134),.152,.024,F.INK,6)
	train_shed()
	for side in [-1.,1.]:
		var x=23.736*side
		if not fine:
			k.block(x,6.388,CENTER,.233,1.093,6.069,F.IRON)
			for s in [-1.,1.]:
				k.beam(Vector3(x,6.961,CENTER+2.87*s),Vector3(x,5.902,CENTER+5.931*s),.236,LAPIS)
				k.beam(Vector3(x,6.961,CENTER+2.87*s),Vector3(x,5.973,CENTER+1.267*s),.142,F.CAST)
				k.block(x,5.918,CENTER+s*3.04,.233,.182,5.96,F.IRON)
		else:
			for s in [-1.,1.]:
				k.beam(Vector3(x,6.822,CENTER+2.87*s),Vector3(x,5.791,CENTER+5.931*s),.079,BRONZE)
				for j in 7:
					k.block(x+side*.126,6.117,CENTER+(j+.5)*.386*s,.059,.165,.08,RIM)
	if not fine:
		# The station sign and its closure notice are supplied by town.gd.
		k.block(0,6.437,6.471,11.893,2.022,.284,LAPIS)
		k.block(0,7.561,6.479,12.083,.519,.234,F.IRON)
		for x in [-5.977,5.977]:k.block(x,6.588,6.496,.183,2.328,.314,BRONZE)
		for y in [5.463,7.777]:k.block(0,y,6.446,12.269,.126,.419,F.IRON)
		for y in [5.563,7.293]:k.block(0,y,6.642,11.731,.061,.083,GOLD)
	else:
		for z in [6.673,6.317]:
			for h in [5.64,7.232]:bolts(-5.726,h,z,.719,0.,17,.029,BRONZE)
		for x in [-5.617,5.617]:panel(x,6.461,6.652,.041,1.524,SHELL)

func bench(x:float,z:float,yaw:float)->void:
	k.push(Vector3(x,1.005,z),yaw)
	if not fine:
		for j in 4:
			k.block(0,.493,j*.138-.167,3.774,.069,.119,grain(CEDAR,.84+(j%3)*.097))
		for j in 3:
			k.block(0,.691+j*.146,-.293-j*.025,3.81,.118,.078,grain(OAK,.766+.06*(j%2)),Vector3(-.189,0,0))
		for s in [-1.,0.,1.]:
			var px=s*1.499
			k.beam(Vector3(px,.046,-.267),Vector3(px,.472,-.051),.089,F.IRON)
			k.beam(Vector3(px,.046,.283),Vector3(px,.481,.12),.094,F.IRON)
			k.beam(Vector3(px,.384,-.21),Vector3(px,1.095,-.407),.079,F.IRON)
			k.block(px,.422,.003,.128,.078,.544,grain(TIN,.8))
	else:
		for s in [-1.,1.]:
			var px=s*1.505
			k.beam(Vector3(px,.507,.201),Vector3(px,.775,.176),.068,F.IRON)
			k.block(px,.757,-.062,.103,.059,.47,WALNUT)
			k.block(px,.799,-.049,.101,.034,.437,BRONZE)
			k.block(px,.083,.015,.128,.067,.734,LAPIS)
			for j in 3:disc(px,.686+j*.145,-.242-j*.023,.034,BRONZE,7)
	k.pop()

func wayboard(x:float,num:int)->void:
	# Side-lit enamel bay numbers are built from strokes in object space.
	# They read from both directions without billboard text or a texture.
	k.push(Vector3(x,4.847,CENTER),PI*.5)
	if not fine:
		for ix in [-.554,.554]:
			k.block(ix,.778,0.,.043,.882,.051,F.IRON)
			k.block(ix,.357,0.,.119,.212,.128,BRONZE)
		k.block(0.,0.,0.,1.641,.761,.096,F.IRON)
		k.block(0.,.406,0.,1.721,.078,.179,RIM)
	for face in 2:
		k.push(Vector3.ZERO,PI*face)
		if not fine:
			plaque(0,0,.049,1.595,.733,.027,LAPIS,.022)
			box_rim(0.,0.,.079,1.479,.651,.021,SHELL)
			var ink=F.WINDOW
			# Use a narrow transport stencil with a rounded zero and 1 / 2.
			ring_z(-.142,0.,.082,.146,.235,.082,.082,.17,ink,15,0,TAU)
			if num==1:
				panel(.236,0,.083,.067,.461,ink)
				panel(.224,-.203,.084,.251,.058,ink)
				flash(.165,.169,.084,.163,.061,ink,.604)
			else:
				ring_z(.229,.081,.083,.147,.149,.083,.082,.087,ink,9,-.621,PI)
				flash(.201,-.084,.084,.318,.073,ink,.734)
				panel(.237,-.192,.085,.302,.068,ink)
			var dx=.523 if num==1 else -.523
			for sign_y in [-1,1]:flash(dx,.042*sign_y,.084,.136,.036,COPPER,-.75*sign_y*signf(dx))
		else:
			for sy in [-.267,.267]:bolts(-.679,sy,.087,1.358,0,2,.024,GOLD)
		k.pop()
	k.pop()

func suitcase(x:float,y:float,z:float,w:float,h:float,d:float,col:Color)->void:
	k.push(Vector3(x,y,z))
	if not fine:
		k.block(0,h*.47,0.,w,h*.924,d,col)
		k.block(0,h*.92,0.,w+.026,h*.188,d+.017,grain(col,1.251))
		k.block(0,h*.813,0.,w+.04,.04,d+.038,WALNUT)
		for sign_x in [-1,1]:
			var px=sign_x*.337*w
			k.block(px,h*.513,0.,.047,h+.019,d+.046,grain(WALNUT,.74))
			k.block(px,h*.835,d*.5+.026,.083,.09,.039,OAK)
			k.block(sign_x*w*.107,h+.055,.0,.033,.112,.05,BRONZE)
		k.block(0,h+.114,0,w*.236+.019,.048,.044,WALNUT)
	else:
		for sign_z in [-1.,1.]:
			for sign_x in [-1.,1.]:
				for level in [.094,.921]:
					k.block(sign_x*(w*.5-.044),h*level,sign_z*(d*.5-.034),.107,.078,.109,BRONZE)
		for side in [-1.,1.]:
			panel(0,h*.811,d*.527*side,.13,.099,COPPER)
		flash(.104*w,h*.612,d*.501+.005,.126,.117,SHELL,-.157)
		flash(.104*w,h*.612,d*.501+.008,.085,.021,F.IRON,-.157)
	k.pop()

func cart()->void:
	if not fine:
		k.block(-.251,.513,0.,1.421,.101,2.447,grain(TIN,.8))
		for i in 7:
			k.block(-.25,.602,(i-3)*.339,1.408,.094,.311,grain(CEDAR,.825+(i%3)*.126))
		for s in [-1.,1.]:
			for t in [-1.,1.]:
				var a=Vector3(-.245+.672*s,.256,.795*t)
				k.tube(a-Vector3.RIGHT*.061,a+Vector3.RIGHT*.061,.247,SHADE,12)
				k.tube(a-Vector3.RIGHT*.087,a+Vector3.RIGHT*.087,.181,TIN,12)
				k.tube(a-Vector3.RIGHT*.114,a+Vector3.RIGHT*.114,.069,BRONZE,8)
			k.beam(Vector3(-.244+.645*s,.467,-1.094),Vector3(-.244+.645*s,1.42,-1.422),.085,F.IRON)
		k.block(-.244,1.424,-1.422,1.404,.081,.084,CEDAR)
	suitcase(-.239,.663,.771,1.042,.741,.599,grain(WINE,.734))
	suitcase(-.241,.656,-.145,1.234,.604,.771,OAK)
	suitcase(-.321,1.29,-.163,.932,.41,.5,LAPIS)

func notice_board(x:float,z:float,yaw:float)->void:
	k.push(Vector3(x,1.022,z),yaw)
	if not fine:
		for s in [-1.,1.]:
			k.block(s*1.152,1.17,0,.084,2.336,.089,F.IRON)
			k.block(s*1.152,.177,0,.177,.394,.187,BASALT)
			k.block(s*1.152,2.342,.0,.147,.089,.139,BRONZE)
		k.block(0.,1.526,0.,2.537,1.541,.152,grain(LAPIS,.83))
		k.block(0,2.398,.036,2.803,.14,.483,F.IRON,Vector3(.169,0,0))
		k.block(0,.772,0.,2.743,.145,.362,CEDAR)
		plaque(0,1.471,.079,2.235,1.113,.031,grain(SHELL,.83))
		for j in 9:panel(0.,1.072+.107*j,.116,1.966,.017,F.IRON)
		for j in [-1,0,1]:panel(.551*j,1.492,.117,.019,.991,F.CAST)
	else:
		box_rim(0,1.53,.087,2.386,1.43,.042,COPPER)
		for i in 7:
			for j in 4:panel((j-1.5)*.533,1.121+.107*i,.119,.239+posmod(i+j*5,4)*.035,.028,grain(F.IRON,.73))
		for i in 7:panel((i-3)*.281,2.136,.084,.169,.052,SHELL)
	k.pop()

func registry_details()->void:
	for i in [-1.,1.]:
		k.push(Vector3(16*i,0,-.42))
		for j in 4:
			var x=(j-1.5)*.92
			if not fine:
				box_rim(x,1.123,.879,.831,2.01,.062,grain(RIM,.78))
				panel(x,1.426,.934,.179,.047,BLUEGRAY)
			else:
				for m in 3:panel(x,.39+m*.094,.886,.455,.046,SHADE)
				k.block(x-.373,.838,.913,.074,.156,.089,BRONZE)
				k.block(x-.373,1.741,.913,.074,.156,.089,BRONZE)
		k.pop()
	for i in range(4):
		k.push(Vector3(-9.+6*i,0,-.71))
		var shade=shell_color(i)
		if not fine:
			for side in [-1.,1.]:
				k.block(side*1.242,4.389,.0,2.789,.148,3.851,LAPIS,Vector3(.0,.0,-side*.339))
				tri(Vector3(-2.498,3.844,1.837*side),Vector3(2.498,3.844,1.837*side),Vector3(.0,4.827,1.837*side),shade)
				k.beam(Vector3(.0,4.855,1.932),Vector3(side*2.641,3.917,1.932),.128,shade)
				k.block(.0,3.866,1.855*side,5.271,.178,.193,PALE)
			k.block(.0,4.875,.0,.206,.168,4.044,BRONZE)
			for side in [-1.,1.]:
				k.block(side*2.389,1.929,1.619,.156,3.704,.153,F.CAST)
				k.block(side*2.398,1.921,-1.594,.156,3.681,.153,F.CAST)
			k.block(-.527,1.347,1.873,2.784,.086,.645,WALNUT)
			k.block(0.,.13,1.605,4.833,.244,.244,RIM)
			k.block(0.,3.382,1.615,4.827,.131,.132,shell_color(i))
			k.block(0.,3.688,0.,5.218,.094,3.702,F.IRON)
		else:
			for j in range(8):
				var x=-2.094+j*.358
				k.block(x,.767,1.619,.058,1.014,.109,grain(LAPIS,.87))
			for j in range(6):
				k.block(-2.046+j*.805,3.914,0.,.047,.067,3.532,RIM)
			for side in [-1.,1.]:
				k.block(-.554+side*.797,1.973,1.711,.054,1.21,.063,BRONZE)
				k.beam(Vector3(-.554+side*.93,.911,1.626),Vector3(-.554+side*.93,1.32,2.106),.049,RIM)
		k.pop()

func shell_color(index:int)->Color:
	return [COPPER,SHELL,WINE,GREEN][index]
