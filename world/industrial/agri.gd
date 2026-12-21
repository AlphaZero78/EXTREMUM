extends "res://world/industrial/agri_farm.gd"
## Grain moves through four different places. The long low warehouse next
## to the tracks is the municipal store, not the cylindrical expansion silo.
const KEYS=["farm","farm_wheel","farm_sprout","farm_ripe","farm_stubble",
	"store","store_low","store_mid","store_high","plot_grain","plot_farm"]

func model(key:String,fine:bool):
	match key:
		"farm":station(fine)
		"farm_wheel":wheel_mesh(fine)
		"farm_sprout","farm_ripe","farm_stubble":seasonal_crop(key,fine)
		"store":warehouse(fine)
		"store_low","store_mid","store_high":stocks(key,fine)
		"plot_grain":elevator(fine)
		"plot_farm":winter_garden(fine)

func warehouse(fine:bool):
	if not fine:
		block(.0,.389,-1.082,19.494,1.034,6.637,CONCRETE)
		block(.0,3.13,-1.082,19.011,4.774,6.156,BRICK)
		# Raised granite dock and standing canopy over three loading bays.
		block(.0,.428,3.029,19.658,.853,2.862,BASALT)
		block(.0,.894,3.123,19.811,.206,2.756,COPING)
		block(.0,4.958,3.172,19.718,.172,2.614,ZINC,Vector3(.162,0.,0.))
		block(.0,4.761,4.412,19.782,.207,.204,IRON)
		block(.0,4.689,4.517,19.8,.119,.057,SAFFRON)
		for i in 4:
			var x=(i-1.5)*6.302
			block(x,2.854,4.077,.173,3.893,.181,PETROL)
			block(x,1.467,4.077,.272,.958,.261,IRON)
			block(x,4.722,3.17,.209,.176,2.611,PETROL)
			line(Vector3(x,3.87,4.089),Vector3(x,4.81,3.112),.143,PETROL)
			for s in SIDES:line(Vector3(x,4.016,4.069),Vector3(x+.661*s,4.704,4.069),.094,PETROL)
			block(x,2.743,2.071,.443,5.376,.502,TRIM)
			block(x,1.348,2.114,.615,1.514,.623,CONCRETE)
			block(x,3.273,-4.147,.353,5.181,.384,BURNT)
		for i in 16:block((i-7.5)*1.213,.663,4.559,.82,.361,.113,RUBBER)
	# Narrow stair kept on the side of the (-2,+6) entry in the footpath grid.
	stair(Vector3(-2.001,.034,4.501),.961,1.974,.925,CONCRETE,fine)
	for j in 3:
		var x=(j-1)*6.306
		roll_shutter(x,.997,2.018,4.558,3.541,TEAL if j==1 else PETROL,fine)
		if not fine:
			for s in SIDES:
				block(x+s*2.496,2.634,2.214,.147,3.569,.153,OCHRE)
				block(x+s*2.569,4.371,2.257,.471,.536,.221,COPING)
				block(x+s*1.531,4.583,3.616,.578,.122,.158,SOFT)
			block(x,4.19,4.157,1.402,.747,.109,IRON)
			numbers(Vector3(x,4.179,4.218),X,Y,"0"+str(j+1),.485,LINEN)
			for s in SIDES:
				var dx=x+1.417*s
				block(dx,3.52,-4.189,2.242,2.662,.139,IRON)
				block(dx,3.554,-4.292,2.069,2.5,.073,COOL_GLASS if j else WARM)
				block(dx,3.544,-4.367,.089,2.497,.081,IRON)
				for y in [2.99,4.087]:block(dx,y,-4.369,2.112,.071,.084,IRON)
		else:
			for s in SIDES:
				var px=x+2.754*s
				line(Vector3(px,3.242,2.38),Vector3(px,4.721,4.221),.087,IRON)
				disc(Vector3(x+s*.481,4.591,4.166),Y,.03,.425,IRON,6)
				block(px,1.183,2.691,.252,1.467,.221,IRON)
				for i in 4:block(px,1.311+i*.201,2.695,.268,.085,.243,OCHRE)
			for t in 9:
				block(x+(t-4)*.664,5.097,3.169,.037,.057,2.583,STEEL,Vector3(.162,0.,0.))
	for s in SIDES:
		k.push(Vector3(9.507*s,0.,-1.082),PI*.5*s)
		if not fine:
			prism(Vector3(.0,5.46,.0),X,Y,[[-3.103,0.],[3.103,0.],[0.,1.851]],.287,BRICK)
			block(0,5.314,.148,6.679,.234,.261,COPING)
			block(0,6.046,.173,1.768,1.004,.124,IRON)
			for j in range(5):block(0,5.731+j*.157,.257,1.716,.051,.122,TIN,Vector3(.206,0,0))
			for t in SIDES:block(t*2.909,2.924,.073,.439,5.022,.316,TRIM)
		for i in 3:factory_light((i-1)*1.739,3.196,.0,1.134,2.564,i!=1,fine)
		k.pop()
		if not fine:
			block(.0,6.412,-1.082+1.677*s,19.938,.195,4.104,RED,Vector3(.536*s,0.,0.))
			block(.0,5.414,-1.082+3.399*s,20.039,.207,.143,BASALT)
			for dx in SIDES:
				line(Vector3(dx*9.971,5.473,-1.082+3.417*s),Vector3(dx*9.971,7.488,-1.082),.194,COPING)
		else:
			for i in 26:
				block((i-12.5)*.773,6.515,-1.082+1.714*s,.043,.058,4.101,TRIM,Vector3(.536*s,0.,0.))
			for i in 5:
				block((i-2)*4.637,5.344,-1.082+3.427*s,.133,.177,.291,TIN)
	for sign_x in SIDES:
		if not fine:
			var px=sign_x*6.203
			block(px,7.256,-1.082,5.618,1.693,1.738,BASALT)
			for d in SIDES:
				block(px,7.573,-1.082+.879*d,5.471,.699,.118,COOL_GLASS)
				for n in 5:block(px+(n-2)*1.277,7.604,-1.082+.932*d,.103,.859,.117,IRON)
			block(px,8.148,-1.082,6.127,.239,2.361,ZINC)
		else:
			ladder(Vector3(9.782*sign_x,.131,-1.093),-Z*sign_x,5.202,.52,IRON)
	# A square weighing tower with louvres and a gilded grain seal, off
	# the passenger platform. Its roofline survives even the heaviest snow.
	k.push(Vector3(0,5.212,-1.073))
	if not fine:
		block(0,1.796,0,4.325,3.832,3.712,BURNT)
		block(0,3.709,0,4.57,.199,3.987,COPING)
		block(0,3.981,0,4.44,.471,3.87,IRON)
		block(0,4.307,0,5.049,.216,4.51,ZINC)
		block(0,4.509,0,4.563,.24,4.122,ZINC)
		for s in SIDES:
			block(.0,2.867,1.857*s,3.222,1.478,.136,DUSK)
			block(2.18*s,2.942,0.,.097,1.227,2.972,DUSK)
			for j in 4:
				block(2.237*s,2.852,.786*(j-1.5),.124,1.321,.106,TIN)
				block(.817*(j-1.5),2.794,1.963*s,.097,1.47,.115,IRON)
			var p=Vector3(.0,2.597,2.001*s)
			disc(p,Z,.984,.167,BRASS,18)
			disc(p+Z*s*.112,Z,.873,.097,PETROL,18)
			sheaf(p+Z*s*.24,X*s,Y,1.57)
			block(1.916*s,1.832,0.,.268,3.716,3.978,CONCRETE)
	else:
		for i in 5:
			for s in SIDES:block(.0,1.529+i*.221,1.884*s,3.677,.104,.101,TIN)
		for s in SIDES:
			annulus(Vector3(0,2.597,s*2.171),X*s,Y,.807,.778,ENAMEL,28)
			bolts(Vector3(.0,2.597,2.178*s),X*s,Y,.92,.042,NICKEL,8)
	k.pop()

func stocks(key:String,fine:bool):
	# One, two or three bays occupied. Empty inventory never leaves bags
	# painted on a door. All pieces remain within the apron.
	var n=["store_low","store_mid","store_high"].find(key)
	var x=[-6.326,6.27,.387][n]
	for j in 2:
		k.push(Vector3(x+(j-.5)*2.149,.996,3.373),.017*(2*n-1))
		pallet(Vector3.ZERO,2.099,1.229,fine)
		for level in range([2,3,2][n] if j==0 else [3,2,4][n]):
			for sign_x in SIDES:
				for sign_z in SIDES:
					var v=Vector3(.51*sign_x,.213+level*.291,sign_z*.295)
					sack(v,BURLAP if (n+j+level)%2 else PINE,fine)
		if not fine:
			for s in SIDES:block(s*.523,.676,.606,.168,.889,.052,WALNUT)
			block(.0,.678,.659,.758,.341,.057,LIGHT_FIBRE)
			numbers(Vector3(.0,.686,.701),X,Y,str(21+2*n+j),.193,BASALT)
		k.pop()

func elevator(fine:bool):
	hardstand(fine)
	# Four fluted bins, independent rain hoods and filling tubes with square hoppers.
	for i in range(4):
		var sx=-1. if i%2==0 else 1.
		var sz=-1. if i<2 else 1.
		var x=.572+sx*2.48
		k.push(Vector3(x,.31,sz*2.257),PI if sz<0 else .0)
		if not fine:
			disc(Y*.393,Y,2.122,.794,CONCRETE,22)
			disc(Y*4.706,Y,1.991,8.164,LIGHT_FIBRE,24)
			for level in [.851,2.583,4.893,7.147,8.713]:
				band_y(Y*level,2.031,.108,IRON,24)
			band_y(Y*6.29,2.006,.828,RUSSET,24)
			band_y(Y*5.656,2.007,.139,SAFFRON,24)
			tube(Y*8.752,Y*10.283,2.143,SILVER,24,.37)
			disc(Y*10.389,Y,.459,.281,BASALT)
			disc(Y*10.557,Y,.512,.131,TRIM)
			block(.0,1.879,1.992,1.489,2.716,.148,IRON)
			block(.0,1.914,2.081,1.18,2.476,.102,OXIDE)
			block(.0,3.158,2.232,1.468,.13,.489,TIN,Vector3(.176,0,0))
			numbers(Vector3(0.,6.307,2.042),X,Y,str(i+1),.56,CREAM)
			for t in SIDES:
				var p=Vector3(t*1.418,0,1.421)
				line(p+Y*.765,p+Y*8.749,.076,STEEL)
			line(Y*10.482,Z*(-1.917)+Y*11.421,.327,IRON)
		else:
			for rib in 24:
				var a=TAU*(rib+.5)/24.
				var radial=X*sin(a)+Z*cos(a)
				line(radial*2.145+Y*8.804,radial*.418+Y*10.302,.037,STEEL)
				if absi(roundi(radial.x*10))>3:line(radial*2.01+Y*.797,radial*2.01+Y*8.692,.042,TIN)
			for level in [1.622,3.816,4.326,7.891]:
				band_y(Y*level,2.004,.047,STEEL,24)
			for j in 9:block(0,1.065+j*.188,2.158,1.239,.046,.076,TRIM)
			wheel(Vector3(.0,1.932,2.243),X,Y,.281,STEEL)
			for s in SIDES:block(.721*s,2.076,2.131,.07,2.21,.076,PETROL)
		k.pop()
	if not fine:
		block(-5.196,6.556,0.,1.311,12.546,1.521,OXIDE)
		block(-5.196,12.444,0.,1.851,2.103,2.269,RUSSET)
		block(-5.196,13.596,0.,2.135,.204,2.716,ZINC)
		block(.0,11.213,.0,10.79,.696,.734,CAST_DULL)
		block(.0,11.648,.0,10.801,.129,.891,PETROL)
		for s in SIDES:
			block(-5.213,12.491,s*1.15,1.314,.636,.074,WARM)
			line(Vector3(-5.193,12.097,s*1.213),Vector3(-5.193,12.912,s*1.213),.065,IRON)
			line(Vector3(-5.116,10.753,s*.592),Vector3(4.632,10.753,s*.592),.141,IRON)
			for i in 7:
				line(Vector3(i*1.499-5.117,10.747,s*.589),Vector3(i*1.499-4.25,11.417,s*.403),.116,OCHRE)
			for x in [-2.981,-.899,2.049,4.124]:
				line(Vector3(x,8.632,s*2.325),Vector3(x,10.718,s*.619),.176,IRON)
		for j in 6:
			var cy=1.231+j*1.734
			block(-5.183,cy,0.,1.482,.115,1.731,IRON)
	else:
		ladder(Vector3(-5.152,.359,1.001),X,10.837,.568,STEEL)
		for i in 16:
			var x=(i-7.5)*.643
			block(x,11.742,0.,.047,.069,.87,TIN)
	if not fine:
		block(.231,10.827,.561,9.46,.173,.604,TIN)
		handrail(Vector3(-4.286,10.912,.738),Vector3(4.884,10.912,.738),.9,1.306,OCHRE)
func winter_garden(fine:bool):
	# Heated greenhouse. Curved glazing and roll-up vent cowl over a boiler aisle.
	hardstand(fine)
	var c=Vector3(-1.361,2.327,.0)
	var radius=4.192
	var rise=3.716
	var segments=12
	var glass=[COOL_GLASS,SKY_GLASS,Color(.26,.47,.489,.26),Color(.31,.555,.462,.3),Color(.318,.513,.513,.3)]
	if not fine:
		block(c.x,.589,.0,8.857,.621,9.497,BURNT)
		block(c.x,.946,.0,8.917,.125,9.436,COPING)
		block(c.x,1.639,.0,8.371,1.416,8.954,GLASS)
		for s in SIDES:
			block(c.x+4.191*s,2.309,.0,.227,.206,9.258,IRON)
			block(c.x+4.259*s,1.427,.0,.121,.084,9.13,SILVER)
			block(c.x+4.211*s,2.081,.0,.062,.108,8.968,WARM)
			for j in range(9):
				block(c.x+4.226*s,1.701,(j-4)*1.118,.127,1.457,.132,CERAMIC)
			block(c.x,3.535,4.448*s,.111,4.92,.106,CERAMIC)
			block(c.x,2.307,4.449*s,8.365,.15,.158,TIN)
	for j in segments:
		var a=PI*j/segments
		var b=PI*(j+1)/segments
		var edge=c+X*cos(a)*radius+Y*sin(a)*rise
		var other=c+X*cos(b)*radius+Y*sin(b)*rise
		if not fine:
			for row in 8:
				var z=(row-4.)*1.119
				var z0=Z*z
				var z1=Z*(z+1.12)
				var tone=glass[(j*2+row*3)%glass.size()]
				if j in [1,2,9,10] and row%4 in [0,1]:tone=Color(.694,.813,.399,.7)
				face(edge+z0,other+z0,other+z1,edge+z1,tone)
				line(edge+z0,other+z0,.102 if row%2==0 else .076,CERAMIC)
			line(edge+Z*4.472,other+Z*4.472,.113,CERAMIC)
			line(edge-Z*4.586,edge+Z*4.586,.097,LAPIS)
			for d in SIDES:
				var off=Z*(4.467*d)
				triangle(c+off,edge+off,other+off,glass[(j+1)%glass.size()],Z*d)
				if j%2==0:line(c+off,edge+off,.091,TIN)
				var mark=edge.lerp(other,.5)+off
				line(edge+off,mark,.129,CERAMIC)
		else:
			var mid=edge.lerp(other,.5)
			var lift=(mid-c).normalized()*.024
			line(mid-Z*4.549+lift,mid+Z*4.549+lift,.027,SILVER)
			for row in 8:
				var frame=Z*((row-3.5)*1.117)+lift
				line(edge+frame,other+frame,.028,TIN)
			for d in SIDES:
				var off=Z*(4.491*d)
				line(c+off+(edge-c)*.61,c+off+(other-c)*.61,.043,TIN)
	for d in SIDES:
		k.push(Vector3(c.x,.31,.0),.0 if d>0 else PI)
		if not fine:
			for s in SIDES:
				block(1.048*s,1.437,4.521,.142,2.954,.331,PETROL)
				block(.514*s,1.412,4.659,.971,2.807,.102,TEAL)
				block(.515*s,1.863,4.721,.763,1.591,.049,WARM)
				block(.513*s,1.956,4.752,.783,.056,.06,STEEL)
				for j in range(3):
					var xx=(1.617+j*.946)*s
					var top=2.327+rise*sqrt(1.-xx*xx/(radius*radius))-.308
					block(xx,(top+.683)*.5,4.538,.071,top-.683,.084,STEEL)
				line(Vector3(1.117*s,1.424,4.479),Vector3(4.148*s,1.424,4.479),.062,CERAMIC)
			block(.0,2.941,4.583,2.369,.129,.706,CERAMIC)
			block(.0,3.321,4.534,3.161,.182,.98,TEAL,Vector3(.157,0,0))
			block(.0,3.251,4.904,1.543,.094,.078,AMBER)
			stair(Vector3(0,-.224,4.728),.251,2.144,.489,CONCRETE,false)
		else:
			for s in SIDES:
				for j in 4:block(.524*s,.314+j*.142,4.72,.743,.054,.057,TIN)
				block(.156*s,1.16,4.787,.054,.434,.096,BRASS)
				for j in 3:
					var xx=s*(1.131+j*1.027)
					block(xx,1.171,4.501,.033,.875,.029,IRON)
					block(xx,1.172,4.543,.082,.273,.059,HEAT)
		k.pop()
	if not fine:
		# The two insulated lines exchange heat with the lower glass bays.
		block(c.x,6.072,0.,.699,.184,9.27,PETROL)
		for i in 4:
			var z=(i-1.5)*2.046
			block(c.x,6.227,z,1.035,.302,1.323,TEAL)
			block(c.x,6.431,z+.078,1.167,.116,1.417,SILVER,Vector3(-.156,0,0))
		block(4.543,.622,-.079,2.813,.646,9.794,CONCRETE)
		block(4.761,1.43,-3.626,2.104,2.615,2.319,PETROL)
		block(4.763,2.862,-3.686,2.316,.239,2.511,ZINC)
		for s in SIDES:
			var x=4.424+s*.542
			var tone=SCARLET if s>0 else ENAMEL
			pipe([Vector3(x,1.06,-3.334),Vector3(x,2.049,-2.762),Vector3(x,2.059,3.622),Vector3(x,1.797,3.961),Vector3(x,.474,3.961)],.217,tone,12)
			for j in 4:
				var z=-1.688+j*1.491
				disc(Vector3(x,2.057,z),Z,.268,.099,TIN,10)
				block(x,1.421,z,.338,.819,.281,BASALT)
			tube(Vector3(2.697,1.321,.977*s),Vector3(4.349,1.321,.977*s),.163,ORANGE,10)
			tube(Vector3(4.349,1.32,.977*s),Vector3(4.349,2.05,.977*s),.163,ORANGE,10)
		for j in range(6):
			var x=3.901+j*.292
			block(x,1.981,-4.787,.177,1.182,.101,TIN)
	else:
		dial(Vector3(5.077,1.964,4.141),X,.216,-.293)
		disc(Vector3(3.882,1.476,4.173),Z,.106,.456,IRON,10)
		wheel(Vector3(3.882,1.476,4.327),X,Y,.367,IRON)
		ladder(Vector3(5.243,.353,-2.407),X,2.677,.497,OCHRE)
		for n in 16:block(4.46,1.024,n*.379-2.212,1.926,.057,.098,TIN)
		for i in 4:
			var z=(i-1.5)*2.046
			for j in 4:block(c.x-.399+j*.266,6.494,z,.046,.035,1.347,TIN,Vector3(-.156,0,0))
			for s in SIDES:block(c.x+s*.54,6.291,z,.06,.069,1.247,BASALT)
	fan(Vector3(4.646,3.062,-3.719),X,-Z,.817,fine)
