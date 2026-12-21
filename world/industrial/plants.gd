extends "res://world/industrial/structures.gd"
## Distinct industrial silhouettes, assembled at the original site, exhaust
## and power anchors. The open stairs, control galleries and roofs are fixed
## parts of the buildings, including when viewed from the far bank.
const MAJOR=["boiler","pump","grid","mill","coal","lab","lifter","hoist"]
const YARD=["store","plot_grain","plot_water","plot_pit","plot_mill","plot_foundry","plot_plant","plot_exchanger","plot_geo","plot_yard"]
const EXTRA=["farm","plot_farm","plot_lab"]

func model(key:String,tiny:bool):
	match key:
		"boiler":furnace_hall(tiny)
		"pump":river_works(tiny)
		"grid":transmission(tiny)
		"mill":machine_shop(tiny)
		"coal":coal_stage(tiny)
		"lab":observatory(tiny)
		"lifter":dock_hoist(tiny)
		"hoist":suspended_load(tiny)
		"store","plot_grain":granary(tiny)
		"plot_water":cisterns(tiny)
		"plot_mill","plot_pit","plot_foundry","plot_plant":outbuilding(key,tiny)
		"plot_exchanger":module_bank(tiny)
		"plot_geo":deep_well(tiny)
		"plot_yard":sorting_yard(tiny)
		"plot_lab":field_house(tiny)
		"farm","plot_farm":
			var sites=[-13.,0.,13.] if key=="farm" else [0.]
			for x in sites:
				k.push(Vector3(x,0,0))
				glasshouse(tiny)
				k.pop()

const Landmarks=preload("res://world/industrial/utility_works.gd")

func furnace_hall(fine:bool):
	Landmarks.new(k).heating(fine)
	for s in SIDES:
		var x=4.3*s
		chimney(x,-8.8,29.+s*1.5,1.93,BURNT if s<0 else PETROL,fine)
		if not fine:
			tube(Vector3(x,5.178,-8.38),Vector3(x,5.37,-5.79),1.147,IRON,14)
			for i in range(3):
				var at=Vector3(x,4.261+i*2.9,-8.8)
				var r=1.969-i*.098
				disc(at,Y,r,.181,TIN,16)
			line(Vector3(x,13.241,-8.86),Vector3(x,14.114,-4.943),.284,RED)
			line(Vector3(x,13.25,-4.922),Vector3(x,9.379,-4.993),.243,STEEL)
		for t in SIDES:
			var p=Vector3(x+1.174*t,10.134,-6.206)
			line(p,p+Y*2.421,.163 if not fine else .061,STEEL if fine else IRON)
	deck(Vector3(0,12.574,-6.021),12.776,1.666,["back","front","right","left"],fine)
	# Distinct dark gallery braces connect the two stacks above the ridge.
	if not fine:
		for z in [-6.564,-5.55]:
			for j in range(8):
				var x=-6.32+j*1.58
				line(Vector3(x,12.413,z),Vector3(x+.79,11.589,z),.131,IRON)
				line(Vector3(x+.79,11.589,z),Vector3(x+1.58,12.413,z),.131,IRON)
			block(0,11.613,z,12.746,.148,.15,IRON)
		for x in [-6.15,-2.98,.2,3.38,6.15]:
			line(Vector3(x,9.371,-5.818),Vector3(x,11.685,-6.159),.215,IRON)
	else:
		ladder(Vector3(-6.201,.218,-6.989),-X,13.408,.62,OCHRE)
	# Firebox doors sit at the actual glow and light positions in the town.
	if not fine:
		block(-3.5,.257,7.228,8.019,.546,3.131,CONCRETE)
		block(-3.5,1.965,7.124,7.812,3.564,3.08,BURNT)
		block(-3.5,3.473,7.261,8.032,.289,3.269,IRON)
		block(-3.5,3.13,8.689,7.968,.163,.262,TIN)
		for i in 4:
			var x=(i-1.5)*2.416-3.5
			block(x,1.702,8.723,.223,3.172,.212,IRON)
			block(x,.48,8.762,.417,.947,.31,STEEL)
		for j in range(3):
			var x=-5.9+j*2.4
			panel(Vector3(x,1.675,8.684),X,Y,2.19,2.638,.617,.192,.143,IRON,BLACK,4)
			panel(Vector3(x,1.67,8.834),X,Y,1.697,2.249,.433,.111,.039,STEEL,HEAT,3)
			for bar in range(5):
				block(x+(bar-2)*.302,1.658,8.917,.081,2.127,.115,IRON)
			for y in [1.021,2.363]:
				block(x,y,8.943,1.775,.099,.117,BASALT)
			block(x,.537,9.011,1.79,.106,.358,TIN)
			# Twin supply trunks emerge above the unloading gallery.
			var p=Vector3(x,3.744,7.023)
			pipe([p,p+Y*2.227,p+Y*2.68-Z*.461,p+Y*2.68-Z*1.413],.246,IRON,12)
			disc(p+Y*.884,Y,.303,.163,COPPER,12)
			disc(p+Y*2.184,Y,.299,.124,STEEL,12)
	else:
		for j in range(3):
			var x=-5.9+j*2.4
			for y in [1.018,2.36]:
				for side in SIDES:
					disc(Vector3(x+side*.785,y,9.02),Z,.047,.098,BRASS,7)
					block(x+side*.956,y,8.924,.196,.388,.143,IRON)
			for offset in [-.623,0.,.623]:
				block(x+offset,1.675,8.973,.048,1.487,.053,BASALT)
			disc(Vector3(x,1.688,9.036),Z,.178,.229,IRON,12)
			wheel(Vector3(x,1.687,9.241),X,Y,.344,OCHRE)
			block(x,3.222,8.862,1.24,.348,.098,BLACK)
			numbers(Vector3(x,3.213,8.931),X,Y,"0"+str(j+1),.239,ENAMEL)
			dial(Vector3(x+.44,4.639,7.539),X,.227,1.-j*.79)
			tube(Vector3(x+.439,3.786,7.447),Vector3(x+.439,4.625,7.447),.046,COPPER,7)
	deck(Vector3(-3.493,3.813,7.924),8.415,2.209,["front","left"],fine)
	flight(Vector3(5.402,.138,8.04),Vector3(.695,3.815,8.04),1.331,fine)
	if not fine:
		block(-3.537,8.241,6.314,8.67,.622,.171,MARINE)
		for j in 9:
			block(-6.902+j*.841,8.24,6.456,.454,.185,.126,SOFT)
		for x in [-6.827,1.366,4.845]:
			var p=Vector3(x,1.02,6.461)
			pipe([p,p+Y*5.969,p+Y*6.418+X*.445,p+Y*6.418+X*2.022],.105,TIN,8)
		block(-3.52,5.76,7.357,7.279,.285,.312,OXIDE)
	for i in 2:
		# The turning vanes themselves are driven by Town; retain swept clearance.
		var center=Vector3(8.966,4.27+1.43*i,-4.6+i*4.6)
		if not fine:
			disc(center-X*.277,X,2.193,.218,IRON,20)
			annulus(center+X*.558,-Z,Y,2.276,2.106,TIN,24)
			for j in 8:
				var spoke=Y*cos(j*PI*.25)*2.15+Z*sin(j*PI*.25)*2.15
				line(center+spoke-X*.283,center+spoke+X*.612,.094,IRON)
			arc(center+X*.55,-Z,Y,2.269,.112,IRON,24)
		else:
			for j in 5:
				var v=Vector3(0,sin(j*PI/5),cos(j*PI/5))*2.163
				line(center-v+X*.619,center+v+X*.619,.039,TIN)
			for r in [.675,1.329,1.976]:
				arc(center+X*.602,-Z,Y,r,.036,IRON,20)
	reservoir(Vector3(12.53,0,-5.331),1.886,6.823,TEAL,fine)
	reservoir(Vector3(12.404,0,1.76),1.984,5.928,CAST_DULL,fine)
	if not fine:
		pipe([Vector3(12.5,6.,-5.331),Vector3(12.5,8.78,-5.331),Vector3(12.5,9.21,-4.86),Vector3(12.5,9.24,1.38),Vector3(12.5,8.837,1.791),Vector3(12.5,5.65,1.791)],.312,COPPER,12)
		for z in [-4.083,-.695,1.242]:disc(Vector3(12.5,9.225,z),Z,.396,.153,IRON,10)
	# Secondary return manifold on the west wall.
	for j in 3:
		var x=-8.847-j*.416
		var z=-4.979+j*1.011
		if not fine:pipe([Vector3(x,.315,z),Vector3(x,6.73-j*.374,z),Vector3(x,7.15-j*.374,z+.47),Vector3(x,7.15-j*.374,3.451),Vector3(-8.148,7.15-j*.374,3.451)],.166,TIN if j!=1 else RED)
		for y in [1.18,4.17]:pipe_flange(Vector3(x,y,z),Y,.166,BRASS,fine)

func river_works(fine:bool):
	Landmarks.new(k).water(fine)
	if not fine:
		pipe([Vector3(-5.397,1.578,-1.971),Vector3(-7.226,1.578,-1.971),Vector3(-7.683,2.085,-1.971),Vector3(-7.683,6.224,-1.971),Vector3(-7.159,6.721,-1.971),Vector3(-5.421,6.721,-1.971)],.384,IRON,12)
		disc(Vector3(-7.683,6.829,-1.971),Y,.488,.42,TIN,12)
		disc(Vector3(-7.683,7.168,-1.971),Y,.327,.314,COPPER,12)
		disc(Vector3(-7.683,7.358,-1.971),Y,.465,.144,IRON,12)
		for x in [-8.904,-10.018]:
			block(x,.411,-1.362,1.035,.775,4.628,CONCRETE)
			for i in range(8):block(x,.921,-3.191+.503*i,1.013,.338,.271,TIN)
		# A grated intake shield at the waterline, three pumps above it.
		block(12.05,-.478,-.53,1.453,.493,11.511,IRON)
		for j in 26:block(12.657,-.236,-5.813+j*.426,.134,1.493,.146,STEEL)
	for j in 3:
		var z=-4.+j*3.47
		if not fine:
			block(8.07,.301,z,5.083,.742,2.324,CONCRETE)
			for x in [6.461,9.757]:
				block(x,1.37,z,.574,1.866,1.068,IRON)
				block(x,1.979,z,.694,.318,1.496,TIN)
			pipe([Vector3(5.314,2.677,z),Vector3(10.026,2.677,z),Vector3(10.813,2.313,z),Vector3(11.404,1.612,z),Vector3(12.15,-.661,z)],.61,TEAL if j==1 else CAST_DULL,14)
			disc(Vector3(8.011,2.677,z),X,.837,.962,IRON,16)
			disc(Vector3(8.01,3.555,z),Y,.367,1.714,PETROL,12)
			disc(Vector3(8.01,4.195,z),Y,.477,.179,STEEL,12)
			disc(Vector3(8.01,4.459,z),Y,.152,.417,BRASS,10)
			wheel(Vector3(8.011,4.665,z),X,-Z,.626,SCARLET)
			line(Vector3(8.,2.677,z+.411),Vector3(8.,3.781,z+.981),.069,BRASS)
		else:
			dial(Vector3(8.,3.792,z+.991),X,.272,-.78+j*.45,true)
			stroke([Vector3(9.534,2.671,z+.512),Vector3(9.534,3.582,z+.512),Vector3(8.022,3.582,z+.512)],.073,COPPER)
			for sign_z in SIDES:
				disc(Vector3(8.01,2.67,z+sign_z*.784),Z,.336,.156,TIN,10)
		for x in [6.403,7.525,8.512,9.841]:
			pipe_flange(Vector3(x,2.674,z),X,.612,BRASS if x==8.512 else IRON,fine)
	deck(Vector3(10.346,3.927,-.444),1.52,10.568,["right","back"],fine)
	flight(Vector3(5.998,.316,5.422),Vector3(10.346,3.927,5.422),1.138,fine)
	for z in [-5.38,-2.429,1.47,4.447]:
		if not fine:
			for s in SIDES:line(Vector3(10.351+s*.56,-.184,z),Vector3(10.351+s*.56,3.868,z),.142,IRON)
			line(Vector3(9.778,.135,z),Vector3(10.959,3.61,z),.112,STEEL)
	for x in [-3.755,3.755]:
		if not fine:block(x,2.117,6.386,2.416,2.411,.189,IRON)
		fan(Vector3(x,2.178,6.552),X,Y,1.046,fine)

func transmission(fine:bool):
	Landmarks.new(k).switching(fine)
	if not fine:
		block(0,7.135,4.967,3.661,1.286,.186,MARINE)
		for y in [6.593,7.676]:block(0,y,5.073,3.554,.049,.038,ENAMEL)
		for d in SIDES:block(d*1.529,7.135,4.774,.162,.915,.37,IRON)
		block(0,5.623,4.862,3.741,.342,.476,BASALT)
		for i in range(10):block(-1.448+i*.323,5.621,5.14,.181,.153,.089,SOFT)
		block(0,10.273,-.364,7.721,.239,.673,IRON)
		for side in SIDES:
			block(3.15*side,8.833,-.377,.296,3.033,.338,STEEL)
			line(Vector3(3.15*side,9.012,-.378),Vector3(1.693*side,10.277,-.378),.136,IRON)
	for side in SIDES:
		var x=7.634*side
		if not fine:
			block(x,.29,0,3.34,.671,6.139,CONCRETE)
			block(x,1.931,0,2.461,2.632,4.898,CAST_DULL)
			for j in range(15):
				block(x,1.932,-2.213+j*.316,2.904,2.493,.094,PETROL if j%2 else TEAL)
			block(x,3.336,0,2.788,.243,5.102,TIN)
			for y in [.865,3.018]:
				block(x+1.46*side,y,0,.127,.128,4.957,STEEL)
			disc(Vector3(x,1.773,2.643),Z,.723,.456,IRON,16)
			block(x+1.487*side,1.94,-.012,.209,.112,4.163,IRON)
			block(x,1.076,-2.726,2.416,1.241,.693,IRON)
		else:
			dial(Vector3(x,1.814,2.916),X,.466,side*.711)
			ladder(Vector3(x+1.553*side,.544,1.987),-Z*side,3.674,.611,OCHRE)
			for j in 5:
				var zz=(j-2)*.818
				block(x+1.561*side,1.94,zz,.091,.853,.136,STEEL)
			line(Vector3(x,1.16,-2.625),Vector3(x,3.923,-2.596),.142,COPPER)
		for j in range(3):
			var z=(j-1)*1.686
			if not fine:
				disc(Vector3(x,4.438,z),Y,.157,2.021,IRON,10)
				for n in range(6):
					var a=Vector3(x,3.697+n*.294,z)
					tube(a,a+Y*.167,.372,LINEN,10,.231)
				disc(Vector3(x,5.486,z),Y,.233,.173,COPPER,10)
				var q=Vector3((2.204+j*.383)*side,10.541,-.364)
				disc(q,Y,.141,.583,COPPER,8)
				k.wire(Vector3(x,5.497,z),q+Y*.278,1.143,.071,BLACK,10)
				disc(Vector3(x+1.268*side,3.61,z),Y,.113,.627,TEAL,8)
			else:
				for n in range(6):disc(Vector3(x,3.847+n*.294,z),Y,.226,.041,IRON,10)
	# Glazed indicator cabinets under the three-phase service deck.
	deck(Vector3(0,4.679,5.164),4.269,.924,["left","front","right"],fine)
func machine_shop(fine:bool):
	Landmarks.new(k).mill(fine)
	chimney(-10.,-4.,20.,1.22,BRICK,fine)
	reservoir(Vector3(10.237,0,-2.166),1.788,6.322,RUST,fine)
	truss(4.389,.014,7.762,11.912,11.656,1.671,OCHRE,fine)
	gantry_hook(Vector3(2.918,11.657,7.762),5.132,fine)
	deck(Vector3(3.468,5.41,6.67),4.781,1.105,["front","left"],fine)
	if not fine:
		pipe([Vector3(8.104,7.172,2.49),Vector3(10.067,7.172,2.49),Vector3(10.224,7.172,2.331),Vector3(10.224,7.172,-.559),Vector3(10.224,6.046,-.559)],.236,TIN)
		pipe([Vector3(-9.91,8.196,-4.023),Vector3(-9.91,8.196,-1.553),Vector3(-8.183,8.196,-1.553)],.521,BASALT,12)
		for t in [-5.832,-4.818,-3.804]:
			var p=Vector3(t,.214,6.634)
			pipe([p,p+Y*5.325,p+Y*5.947-Z*.51,p+Y*5.947-Z*.965],.324,STEEL)
			disc(p+Y*1.176,Y,.427,.173,IRON,12)
			disc(p+Y*4.664,Y,.416,.153,BRASS,12)
		block(-4.836,2.697,6.967,3.038,.483,.223,OXIDE)
		block(-4.868,2.694,7.103,2.811,.251,.081,IRON)
		for j in 5:block(-5.861+j*.489,2.709,7.157,.192,.118,.023,AMBER)
		block(0,8.2,6.384,4.681,.653,.576,MARINE)
		numbers(Vector3(0,8.182,6.674),X,Y,"1912",.452,LINEN)
		for j in range(3):
			disc(Vector3((-6.1+3.2*j),10.632,-2.603),Y,.856,2.142,TIN,12)
	else:
		ladder(Vector3(6.068,.301,6.434),X,6.318,.64,OCHRE,6.318/18.)
		for t in [-5.832,-4.818,-3.804]:dial(Vector3(t,3.487,7.001),X,.249,t)
		stock_rack()
	for j in range(3):
		fan(Vector3((-6.1+3.2*j),11.724,-2.602),X,-Z,.833,fine)

func stock_rack():
	# Four replacement sections for the buried heating main. The stock rests
	# on two sleepers with welded chocks. The front lip is open to the bore.
	for z in [6.81,7.82]:
		for x in [.737,3.065]:
			block(x,.061,z,.257,.135,.275,BASALT)
			block(x,.309,z,.121,.489,.117,TEAL)
			block(x,.517,z,.163,.129,.177,IRON)
			line(Vector3(x,.195,z),Vector3(x+(.31 if x<1. else -.31),.511,z),.064,IRON)
		block(1.901,.528,z,2.586,.135,.158,TEAL)
		block(1.901,.631,z,2.604,.083,.207,WOOD)
		for j in 5:
			var wedge=Vector3(.717+j*.592,.672,z)
			prism(wedge,X,Y,[[-.162,0.],[.162,0.],[.047,.137],[-.047,.137]],.143,IRON)
			disc(wedge+Y*.06+Z*.076,Z,.027,.013,BRIGHT,6)
	for i in 4:
		var x=1.013+i*.592
		var end=Vector3(x,.894,8.195-.046*(i%3))
		var back=Vector3(x,.894,6.564)
		tube(back,end-Z*.065,.222,IRON if i%2 else BASALT,18,-1.,false)
		tube(back,end,.16,BLACK,18,-1.,false)
		disc(back,Z,.20,.02,BASALT,18)
		disc(end-Z*.279,Z,.163,.034,BLACK,18)
		for d in [.067,.49,1.32]:
			tube(end-Z*(d+.032),end-Z*(d-.015),.231,BRIGHT if d<.1 else RUST,18,-1.,false)
		var edge=BRASS if i in [0,3] else BRIGHT
		tube(end-Z*.071,end,.273,STEEL,20,-1.,false)
		annulus(end-Z*.071,X,-Y,.273,.222,IRON,20)
		annulus(end,X,Y,.273,.16,edge,20)
		annulus(end+Z*.002,X,Y,.188,.171,IRON,20)
		for j in 8:
			var a=(j+.5)*TAU/8.
			var bolt=end+(X*cos(a)+Y*sin(a))*.229
			disc(bolt+Z*.004,Z,.026,.012,BASALT,8)
			disc(bolt+Z*.017,Z,.016,.021,BRIGHT,6)
		block(x,.534,7.92,.308,.117,.044,MARINE)
		numbers(Vector3(x,.534,7.945),X,Y,"0"+str(i+1),.081,LINEN)

func coal_stage(fine:bool):
	# Coal is an independently scaled mesh. Pile fences and gantry are fixed.
	truss(-.728,0.,-.122,19.619,11.681,2.482,STEEL,fine)
	gantry_hook(Vector3(2.822,11.721,-.156),5.228,fine)
	Landmarks.new(k).colliery(fine)
	if not fine:
		for z in [-3.992,0.,3.992]:
			block(.172,.498,z,14.848,.891,.332,CONCRETE)
			for j in range(9):
				var x=(j-4)*1.797+.159
				block(x,.782,z,.227,1.616,.279,TIN)
		for s in SIDES:
			block(s*7.614+.172,.416,0,.334,.898,8.189,CONCRETE)
			for z in [-3.827,-1.904,0.,1.837,3.71]:
				block(s*7.628+.172,.829,z,.233,1.706,.232,IRON)
			block(11.016+s*1.056,2.014,1.156,.173,4.286,.268,RUST)
		block(11.144,4.03,1.247,2.837,.339,2.616,TIN)
		block(11.071,4.979,1.186,2.45,1.59,2.274,PETROL)
		block(11.064,5.119,1.197,2.498,.647,2.297,GLASS)
		block(11.074,5.858,1.176,2.841,.215,2.585,IRON)
	# Sloping, suspended coal belt running from sorting tower to collection pit.
	var lo=Vector3(1.703,2.734,2.327)
	var hi=Vector3(-10.829,8.423,2.327)
	var up=(hi-lo).normalized().cross(Z)
	for s in SIDES:
		var dz=Z*.746*s
		if not fine:
			line(lo+dz,hi+dz,.217,IRON)
			handrail(lo+dz+up*.157,hi+dz+up*.157,.833,1.315,OCHRE,.054)
		for i in range(4):
			var midpoint=lo.lerp(hi,.388+i*.199)+dz
			if not fine:
				line(midpoint,Vector3(midpoint.x,.114,midpoint.z),.176,RUST)
				line(midpoint-up*1.874,midpoint+X*1.193-Y*.693,.141,STEEL)
	if not fine:
		var a=lo-up*.376
		var b=hi-up*.376
		face(lo-Z*.733,lo+Z*.733,hi+Z*.733,hi-Z*.733,BLACK,up)
		face(a-Z*.733,a+Z*.733,b+Z*.733,b-Z*.733,IRON,-up)
		for p in [lo,hi]:
			disc(p-up*.191,Z,.267,1.782,TIN,12)
			disc(p-up*.191,Z,.148,1.914,OCHRE,10)
		block(-10.943,7.757,2.292,2.081,2.357,2.638,MARINE)
		block(-10.948,9.078,2.319,2.361,.378,2.874,TIN)
	else:
		for i in range(24):
			var p=lo.lerp(hi,i/24.)+up*.028
			line(p-Z*.767,p+Z*.767,.051,STEEL)
			if i%3==1:disc(p-up*.289,Z,.184,1.691,IRON,8)
		ladder(Vector3(11.067,.238,2.724),X,4.669,.568,OCHRE)
		dial(Vector3(11.079,4.474,2.424),X,.211,-.632)

func observatory(fine:bool):
	Landmarks.new(k).instrument_house(fine)
	if not fine:
		block(0,6.098,5.109,5.32,1.156,.358,MARINE)
		block(0,6.61,5.301,5.379,.058,.047,BRASS)
		block(0,5.552,5.301,5.379,.058,.047,BRASS)
		for x in [-4.711,4.633]:
			block(x,1.742,5.34,2.93,2.737,.653,MARINE)
			block(x,1.701,5.701,2.519,1.855,.083,IRON)
	else:
		for x in [-4.711,4.633]:
			for j in range(3):dial(Vector3(x-.778+j*.778,2.116,5.794),X,.277,j*.913-.49)
			for j in range(7):
				block(x-1.044+j*.331,1.28,5.782,.183,.352,.097,TIN)
				block(x-1.044+j*.331,1.04,5.783,.131,.059,.054,SOFT if j%3==0 else SIGNAL)
	reservoir(Vector3(8.312,0,1.679),1.32,6.411,TIN,fine)
	deck(Vector3(-5.,11.613,-3.6),3.098,2.766,["front","back","left","right"],fine)

func dock_hoist(fine:bool):
	truss(0,0,0,17.1,14.91,2.196,OXIDE,fine)
	deck(Vector3(0.,14.131,-.772),17.08,1.362,["back","right","left"],fine)
	if not fine:
		for x in [-8.55,8.55]:
			block(x,.707,0,1.695,1.49,5.414,STEEL)
			for z in [-1.83,1.83]:
				block(x,1.176,z,1.12,2.283,1.036,IRON)
				for m in range(3):
					block(x,1.271+m*.23,z,1.161,.12,1.066,OCHRE)
		for i in 3:
			var p=Vector3(-12.134,1.699,i*3.235+1.613)
			k.heat_pod(p,1.228,3.917)
			for s in SIDES:block(p.x,.037,p.z+1.414*s,2.616,.247,.426,CONCRETE)
		block(.0,14.594,.932,15.876,.139,.154,IRON)
		for x in range(-7,8,2):
			block(x,14.364,.986,.481,.469,.391,TIN)
			line(Vector3(x,14.578,.932),Vector3(x,14.745,.684),.079,IRON)
			block(x,14.121,1.043,.311,.126,.247,SOFT)
	else:
		for x in [-8.55,8.55]:
			ladder(Vector3(x,.311,2.148),X,14.63,.638,OCHRE,.411)
			for j in range(7):
				var y=2.41+j*1.704
				arc(Vector3(x,y,2.148),X,Z,.433,.061,TIN,9,0.,PI)
			for z in [-1.8,1.8]:
				disc(Vector3(x,.46,z),X,.478,1.911,BASALT,16)
				disc(Vector3(x,.46,z),X,.291,2.038,BRIGHT,12)

func suspended_load(fine:bool):
	# In the warm season the original crane and trolley remain; no pressure
	# vessel reaches into the occupied envelope of either train track.
	if not fine:
		block(0,-.176,0,2.231,1.544,1.918,RED)
		block(0,.717,0,2.391,.224,1.998,TIN)
		for x in [-.813,.813]:
			for z in [-.52,.52]:
				line(Vector3(x,-.581,z),Vector3(x*.827,-3.89,z*2.137),.067,BLACK)
				disc(Vector3(x,-.707,z),X,.344,.431,STEEL,10)
		block(0,-3.817,0,1.837,.191,3.087,TIN)
		disc(Vector3(0,-5.042,0),Z,1.061,3.754,LINEN,20)
		for z in [-1.51,1.51]:
			disc(Vector3(0,-5.042,z),Z,1.098,.297,SCARLET,20)
			block(0,-3.891,z,1.47,.334,.223,IRON)
			tube(Vector3(0,-5.042,z*1.223),Vector3(0,-5.042,z*1.34),1.04,TIN,18,.49)
			disc(Vector3(0,-5.042,z*1.361),Z,.443,.174,IRON)
			disc(Vector3(0,-5.042,z*1.438),Z,.257,.094,HEAT)
		for side in SIDES:
			block(side*1.052,-5.109,0,.122,.243,3.426,HEAT)
	else:
		for side in SIDES:
			block(side*1.151,-.145,0,.084,.784,1.422,IRON)
			for j in range(6):block(side*1.223,-.423+j*.111,0,.064,.041,1.374,TIN)
			for i in range(7):block(side*1.144,-5.117,-1.335+i*.445,.048,.286,.033,IRON)
			disc(Vector3(0,-5.042,side*1.78),Z,1.084,.091,BRASS,20)
func granary(fine:bool):
	if not fine:
		block(0,.234,0,12.384,.444,10.483,CONCRETE)
		block(0,10.254,0,10.444,1.469,1.938,OXIDE)
		block(0,11.068,0,10.897,.213,2.112,TIN)
		for x in [-3.53,0.,3.53]:
			for s in SIDES:
				line(Vector3(x,9.364,s*2.28),Vector3(x,10.276,s*.52),.317,TIN)
		for i in range(8):
			block(-4.417+i*1.28,10.447,.999,.911,.538,.111,GLASS if i%2 else WARM)
		block(-5.344,6.026,.282,1.124,11.521,1.584,TEAL)
		block(-5.332,11.72,.355,1.671,.26,1.931,IRON)
	for x in [-3.53,0.,3.53]:
		for s in SIDES:
			var p=Vector3(x,0,2.135*s)
			reservoir(p,1.531,9.199,LINEN,fine,false)
			if not fine:
				block(x,1.563,s*3.641,1.396,2.014,.431,IRON)
				block(x,1.519,s*3.905,1.074,1.799,.183,BASALT)
				block(x,1.971,s*4.081,1.052,.17,.357,RED)
				block(x,4.647,s*3.616,1.118,.738,.112,OXIDE)
				numbers(Vector3(x,4.667,s*3.69),X*s,Y,str(2+roundi(x/3.53)),.422,CREAM)
			else:
				for i in range(7):
					block(x,1.066+i*.151,s*4.024,1.,.065,.085,STEEL)
				for j in [3.226,7.964]:
					arc(Vector3(x,j,2.135*s),X,-Z,1.56,.066,RED,20)
	if fine:ladder(Vector3(-5.389,.229,1.242),X,11.507,.619,STEEL)
	deck(Vector3(0,9.901,1.51),9.984,1.012,["front","left","right"],fine)

func cisterns(fine:bool):
	if not fine:block(0,.211,0,12.42,.38,10.501,CONCRETE)
	for s in SIDES:
		var x=3.001*s
		reservoir(Vector3(x,0,-1.),2.543,8.719,TEAL,fine)
		if not fine:
			tube(Vector3(x,3.,.98),Vector3(x,3.,4.563),.457,PETROL,14)
			disc(Vector3(x,3.002,4.562),Z,.601,.234,IRON,14)
			disc(Vector3(x,3.002,4.731),Z,.439,.127,BASALT,14)
			disc(Vector3(x,3.002,4.868),Z,.181,.169,BRASS,12)
			wheel(Vector3(x,3.,5.035),X,Y,.358,SCARLET)
			block(x,.945,3.912,2.014,1.038,1.941,CONCRETE)
			block(x,1.994,3.912,.587,1.174,.866,IRON)
		for z in [2.175,3.16,4.282]:pipe_flange(Vector3(x,3.,z),Z,.457,TIN,fine)
		for y0 in [4.181,8.787]:
			var p=Vector3(x,y0,-1.)
			if not fine:disc(p,Y,2.637,.188,ENAMEL,20)
	if not fine:
		pipe([Vector3(-3.,3.,2.081),Vector3(-2.41,2.531,2.082),Vector3(2.41,2.531,2.082),Vector3(3.,3.,2.081)],.319,TIN)
		block(0,1.682,3.171,2.608,2.614,2.228,IRON)
		block(0,3.041,3.171,2.893,.187,2.416,PATINA)
		block(0,1.677,4.364,2.09,2.124,.161,MARINE)
		for s in SIDES:disc(Vector3(s*.479,1.273,4.46),Z,.073,.232,BRASS,8)
	else:
		for s in SIDES:
			dial(Vector3(s*.483,2.175,4.485),X,.307,.53*s)
			wheel(Vector3(s*.479,1.273,4.56),X,Y,.257,RED)
	deck(Vector3(0.,8.072,-1.),2.397,1.813,["front","back"],fine)

func outbuilding(key:String,fine:bool):
	if not fine:block(0,.203,0,12.434,.386,10.474,CONCRETE)
	if key=="plot_plant":
		shed(8.973,7.432,6.357,3,3,BRICK,ZINC,1,fine,1)
		chimney(-4.6,-4.45,20.4,1.091,PETROL,fine)
		reservoir(Vector3(5.12,0,.665),1.219,7.786,OXIDE,fine)
		if not fine:
			pipe([Vector3(-4.586,6.787,-4.47),Vector3(-4.586,6.787,-2.552),Vector3(-3.112,6.787,-1.189)],.462,IRON)
			pipe([Vector3(5.082,7.088,.806),Vector3(5.082,8.267,.806),Vector3(4.612,8.747,.806),Vector3(3.514,8.747,.806)],.227,STEEL)
		for s in SIDES:fan(Vector3(3.028*s,2.797,4.118),X,Y,1.119,fine)
		return
	var face_paint=BRICK if key=="plot_mill" else (BURNT if key=="plot_pit" else CAST_DULL)
	shed(9.871,7.03,6.133,3,3,face_paint,ZINC if key!="plot_mill" else PATINA,2,fine,1)
	chimney(-4.,3.9,14.,.949,OXIDE if key=="plot_pit" else PETROL,fine)
	if key=="plot_pit":
		truss(.615,.16,3.925,10.159,9.53,1.639,OXIDE,fine)
		gantry_hook(Vector3(.716,9.721,3.95),2.364,fine)
		if not fine:
			for j in range(3):
				block(3.824,.681+j*.372,4.415,2.428,.241,1.411,IRON)
				block(3.911,.918+j*.369,4.422,2.213,.215,1.284,COAL)
		return
	if key=="plot_foundry":
		if not fine:
			for j in range(3):
				var x=2.169+j*.907
				block(x,2.008,3.869,.743,2.959,.387,IRON)
				block(x,2.264,4.09,.456,1.747,.127,HEAT)
				for i in range(4):
					block(x,1.543+i*.443,4.164,.581,.117,.09,TIN)
			pipe([Vector3(3.058,3.421,4.122),Vector3(3.058,9.341,4.122),Vector3(2.222,10.231,4.122),Vector3(-3.699,10.231,4.122)],.359,IRON)
		return
	if not fine:
		for x in [-2.,0.,2.]:disc(Vector3(x,7.73,-.28),Y,.737,1.077,IRON,12)
		disc(Vector3(3.492,2.287,4.429),Z,1.199,1.279,STEEL,14)
		block(3.49,.747,4.288,2.38,.67,1.483,IRON)
	fan(Vector3(3.493,2.283,5.147),X,Y,1.094,fine)
	for x in [-2.,0.,2.]:fan(Vector3(x,8.278,-.28),X,-Z,.687,fine)

func module_bank(fine:bool):
	if not fine:block(0,.186,0,12.45,.367,10.479,CONCRETE)
	for j in 3:
		var x=(j-1)*3.556
		if not fine:
			for side in SIDES:
				block(x+side*1.61,3.779,0,.191,7.163,9.831,BASALT)
			for y0 in [.478,3.779,7.146]:
				block(x,y0,0,3.414,.258,9.796,IRON)
				block(x,y0,4.851,3.411,.132,.268,OCHRE)
		for t in 2:
			var y=2.138+t*3.318
			if not fine:
				disc(Vector3(x,y,0),Z,1.452,8.566,LINEN,20)
				for z in [-3.711,-1.306,1.324,3.698]:
					disc(Vector3(x,y,z),Z,1.502,.253,RED,20)
				for s in SIDES:
					tube(Vector3(x,y,s*4.242),Vector3(x,y,s*4.543),1.464,TIN,20,1.079)
					disc(Vector3(x,y,s*4.602),Z,1.111,.187,OXIDE,20)
					disc(Vector3(x,y,s*4.752),Z,.931,.167,BASALT,20)
					disc(Vector3(x,y,s*4.823),Z,.786,.152,HEAT,18)
					disc(Vector3(x,y,s*4.941),Z,.567,.131,IRON,16)
					disc(Vector3(x,y,s*5.001),Z,.28,.168,COPPER,14)
			else:
				for s in SIDES:
					var p=Vector3(x,y,s*4.956)
					bolts(p,X*s,Y,.849,.063,NICKEL,12)
					for i in 8:
						var a=i*PI*.25
						var n=X*cos(a)+Y*sin(a)
						line(p+n*.49,p+n*.819,.067,IRON)
					wheel(Vector3(x,y,s*5.164),X*s,Y,.393,OCHRE)
					for dx in SIDES:
						line(Vector3(x+dx*1.659,y-1.414,4.817*s),Vector3(x+dx*1.659,y+1.518,4.817*s),.101,BRIGHT)
	if not fine:
		for x in [-5.718,5.718]:
			tube(Vector3(x,1.857,-4.69),Vector3(x,1.857,4.721),.256,COPPER)
			tube(Vector3(x,5.167,-4.69),Vector3(x,5.167,4.721),.232,TIN)
	truss(0.,.273,0.,11.845,9.519,1.771,OCHRE,fine)
	gantry_hook(Vector3(0,9.924,0),1.712,fine)
	deck(Vector3(0.,7.47,4.106),11.159,1.263,["front","right","left"],fine)

func deep_well(fine:bool):
	if not fine:block(0,.216,0,12.418,.374,10.413,CONCRETE)
	for s in SIDES:
		var x=s*3.304
		k.push(Vector3(x,0,-1.466))
		if not fine:
			k.mast(22.936)
			disc(Y*1.024,Y,2.278,1.469,CONCRETE,16)
			disc(Y*2.073,Y,2.092,1.451,PETROL,20)
			disc(Y*3.519,Y,1.689,1.67,CAST_DULL,20)
			disc(Y*4.473,Y,1.391,1.14,TIN,20)
			for j in 6:
				var rad=2.288-j*.187
				disc(Y*(1.016+j*.765),Y,rad,.16,OXIDE if j%2 else ENAMEL,16)
			for f in SIDES:
				var p=Vector3(f*.588,4.522,0.)
				pipe([p,p+Y*.934,p+Y*1.311+Z*.446,p+Y*1.311+Z*2.282,p+Y*.83+Z*2.777,p-Y*1.392+Z*3.111],.209,STEEL)
			disc(Vector3(0.,12.661,0.),Y,.341,18.331,BASALT,12)
			for j in range(4):
				disc(Vector3(0.,8.813+j*3.24,0.),Y,.493,.381,RED,12)
			disc(Y*20.244,Z,.809,1.596,IRON,14)
			for side in SIDES:line(Vector3(.719,20.2,side*.414),Vector3(.933,5.023,side*.414),.061,STEEL)
		else:
			for j in range(13):
				var axis=X*cos(TAU*j/13.)+Z*sin(TAU*j/13.)
				line(axis*2.094+Y*1.56,axis*1.492+Y*4.876,.088,BRASS)
			for dir in SIDES:
				wheel(Vector3(0,20.245,.823*dir),X*dir,Y,.657,OCHRE)
		deck(Vector3(0.,13.205,0.),3.512,2.673,["front","back","left","right"],fine)
		k.pop()
	if not fine:
		disc(Vector3(0.,3.017,1.871),X,.522,8.701,LINEN,14)
		block(0.,1.163,3.918,8.819,1.693,1.388,INK_PLATE)
		for i in 6:
			block((i-2.5)*1.373,1.26,4.643,1.115,1.064,.146,TEAL)
			block((i-2.5)*1.373,1.551,4.741,.621,.181,.069,HEAT)
	else:
		for i in 6:dial(Vector3((i-2.5)*1.373,1.08,4.812),X,.249,sin(i*1.4))
	for j in [-3.9,-1.873,0.,1.873,3.9]:pipe_flange(Vector3(j,3.017,1.871),X,.522,IRON,fine)
	deck(Vector3(0.,7.26,0.),10.329,1.812,["front","back"],fine)
const INK_PLATE=Color(.136,.177,.194,.9)

func sorting_yard(fine:bool):
	if not fine:block(0.,.228,0.,12.478,.409,10.38,CONCRETE)
	truss(0.,0.,-2.,10.811,9.868,1.602,RED,fine)
	gantry_hook(Vector3(0,9.863,-2.),3.718,fine)
	for row in 3:
		var z=-3.09+row*3.174
		for col in 3:
			var x=(col-1)*3.678
			var paint=[OXIDE,PETROL,STEEL,TEAL][(row+col*3)%4]
			var tiers=2 if row in [0,1] and col==1 else 1
			for level in tiers:
				var y=1.381+level*1.921
				if not fine:
					block(x,y,z,3.293,1.841,2.166,paint)
					for side in SIDES:
						block(x,y+side*.877,z,3.411,.131,2.276,IRON)
						for t in SIDES:block(x+side*1.616,y,z+t*1.086,.143,1.921,.132,TIN)
				else:
					for j in range(9):
						block(x+(j-4)*.337,y,z+1.104,.135,1.696,.093,paint)
					block(x,y+.356,z+1.168,1.233,.419,.049,ENAMEL)
					numbers(Vector3(x,y+.361,z+1.201),X,Y,str(102+row*4+col),.238,BASALT)
					for side in SIDES:block(x+1.651*side,y,z,.067,1.644,.058,BLACK)

func glasshouse(fine:bool):
	for side in SIDES:
		var x=2.94*side
		if not fine:
			block(x,.691,4.93,5.31,.696,.256,BRICK)
			block(x,1.897,4.973,1.582,3.059,.217,TEAL)
			block(x,2.518,5.13,1.231,1.471,.074,WARM)
			block(x,2.513,5.209,.091,1.577,.081,TIN)
			block(x,3.514,4.928,2.046,.148,.874,IRON,Vector3(.119,0,0))
			block(x,3.413,.0,5.513,.18,10.019,PETROL)
			block(x,5.657,0.,.249,.164,9.947,TIN)
			for j in range(4):
				block(x,5.634,(j-1.5)*2.341,.851,.286,.547,STEEL)
				block(x,5.798,(j-1.5)*2.341,.919,.081,.593,IRON)
			for d in SIDES:
				var z=4.946*d
				block(x,4.476,z,.089,2.128,.129,STEEL)
				for s in SIDES:
					line(Vector3(x+s*2.864,3.462,z),Vector3(x,5.591,z),.123,CREAM)
					line(Vector3(x+s*1.464,3.433,z),Vector3(x,4.746,z),.082,TIN)
					block(x+s*.879,2.23,z,.11,2.456,.125,TIN)
			for s in SIDES:
				for h in [1.66,2.328,2.964]:block(x+1.808*s,h,4.964,1.714,.063,.079,TIN)
			block(x,.259,5.105,1.862,.224,.537,CONCRETE)
			block(x,.073,5.475,2.026,.314,.311,CONCRETE)
		else:
			for d in SIDES:
				var z=4.963*d
				for m in 4:
					var dx=(m-1.5)*1.216
					if d<0 or absf(dx)>.842:
						block(x+dx,2.265,z,.052,2.369,.058,STEEL)
					var top=5.426-.711*absf(dx)
					block(x+dx,(3.435+top)*.5,z,.057,top-3.435,.058,STEEL)
				if d<0:
					for t in 4:block(x,1.14+t*.684,z,5.173,.046,.043,TIN)
				for j in 6:
					var side_pos=Vector3(x+d*2.707,2.221,(j-2.5)*1.622)
					line(side_pos+Y*1.179,side_pos-Y*1.147,.048,TIN)
				for f in [.265,.516,.766]:
					block(x+d*(2.896*f),5.635-f*2.052,.0,.076,.06,10.018,TIN)
				block(x+d*.699,2.187,5.109,.083,2.586,.076,IRON)
				block(x+d*.694,1.125,5.116,.112,.177,.048,COPPER)
				line(Vector3(x+d*.862,2.917,4.991),Vector3(x+d*.855,3.433,5.328),.065,IRON)
			block(x,2.421,5.189,1.256,.061,.057,TIN)
			block(x,1.083,5.087,1.239,.911,.079,PETROL)
			for j in 5:block(x,.776+j*.135,5.143,1.092,.052,.058,TIN)
			block(x-.485,1.722,5.111,.072,.334,.084,BRASS)
			block(x-.391,1.772,5.175,.247,.048,.063,BRASS)

func field_house(fine:bool):
	if not fine:
		block(0.,6.265,4.198,5.728,.228,.85,IRON)
		block(0.,4.812,4.224,4.722,.232,.931,TEAL)
		block(0.,5.499,4.226,4.441,1.216,.598,GLASS)
		for j in range(5):block((j-2)*1.04,5.481,4.551,.079,1.276,.108,TIN)
		for x in [-3.802,-2.424]:
			disc(Vector3(x,10.946,-1.012),Y,.589,1.872,TEAL)
			disc(Vector3(x,11.863,-1.012),Y,.616,.251,STEEL)
			disc(Vector3(x,12.104,-1.012),Y,.368,.251,BASALT)
	else:
		ladder(Vector3(5.795,.478,2.668),-Z,10.527,.553,OCHRE)
		for i in range(5):block((i-2)*.712,2.421,4.237,.518,.328,.041,AMBER if i%2 else BASALT)
	deck(Vector3(2.935,15.631,-1.789),3.489,2.849,["front","left","right","back"],fine)
