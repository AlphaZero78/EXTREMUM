extends "res://world/industrial/plots_mine.gd"
## Production lots use separate structures, not a generic workshop with
## interchangeable signs. The close LOD is additional hardware only.
const KEYS=["plot_water","plot_pit","plot_mill","plot_foundry","plot_plant",
	"plot_exchanger","plot_geo","plot_yard","plot_lab"]

func model(key:String,fine:bool):
	match key:
		"plot_water":water_head(fine)
		"plot_pit":coal_pit(fine)
		"plot_mill":repair_annex(fine)
		"plot_foundry":casting_hall(fine)
		"plot_plant":thermal_station(fine)
		"plot_exchanger":heat_bank(fine)
		"plot_geo":hot_rock(fine)
		"plot_yard":freight_depot(fine)
		"plot_lab":research_annex(fine)

func dish(fine:bool):
	var axis=Vector3(.391,.725,.583).normalized()
	var u=Y.cross(axis).normalized()
	var v=axis.cross(u).normalized()
	var base=Vector3(1.529,11.364,-.214)
	var radius=2.991
	var depth=1.156
	if not fine:
		disc(Vector3(base.x,10.1,base.z),Y,.562,1.429,PETROL,16)
		for d in SIDES:
			var jaw=base+u*(d*.883)-axis*.127
			line(Vector3(base.x,9.847,base.z),jaw,.226,LAPIS)
			disc(jaw,u,.377,.284,BASALT,16)
			disc(jaw+u*.162*d,u,.247,.109,BRASS)
		disc(base-axis*.114,u,.156,1.846,IRON,12)
		disc(base,axis,.411,.288,TIN,16)
		disc(base+axis*2.413,axis,.217,.508,OXIDE,12)
		disc(base+axis*2.655,axis,.236,.116,ENAMEL)
		annulus(base+axis*depth,u,v,radius+.032,radius-.084,BRIGHT,32)
	for seg in 24:
		var a=TAU*seg/24.
		var b=TAU*(seg+1)/24.
		var p=u*cos(a)+v*sin(a)
		var q=u*cos(b)+v*sin(b)
		for j in 5:
			var t=j*.2
			var k1=t+.2
			var v0=base+axis*(t*t*depth)
			var v1=base+axis*(k1*k1*depth)
			var v2=v0+p*t*radius
			var v3=v0+q*t*radius
			var v4=v1+q*k1*radius
			var v5=v1+p*k1*radius
			if not fine:
				var tone=[FROST_BLUE,LIGHT_FIBRE,CERAMIC,BRIGHT][(seg%3+int(j>3))%4]
				if j==0:triangle(v2,v5,v4,tone)
				else:face(v2,v5,v4,v3,tone)
				if seg%2==0:line(v2-axis*.045,v5-axis*.046,.097,LAPIS)
				if j==4:line(v5,v4,.15,AZURE)
			else:
				line(v2+axis*.019,v5+axis*.019,.027,SILVER)
				if j in [1,3]:line(v4+axis*.017,v5+axis*.017,.023,STEEL)
				if j==4:disc(v5+axis*.033,axis,.064,.087,BRASS,7)
		if seg%8==1 and not fine:
			line(base+axis*depth+p*radius,base+axis*2.29,.096,PETROL)
			line(base+axis*(depth-.388)+p*(radius*.819),base+axis*2.29,.043,STEEL)
	if fine:
		for j in 4:disc(base+axis*(2.237+.096*j),axis,.241,.036,BRASS)

func research_annex(fine:bool):
	hardstand(fine)
	# Curving three-storey classrooms on the east, rectangular archive
	# tower to the west, and a steerable dish on the flat roof.
	k.push(Vector3(1.337,.0,.0))
	if not fine:
		disc(Y*.697,Y,4.073,.751,CONCRETE,24)
		disc(Y*4.931,Y,3.867,8.649,LIGHT_FIBRE,24)
		for floor_no in 3:
			var y=1.093+floor_no*2.742
			var lower=Y*(y+.399)
			var upper=Y*(y+2.139)
			disc(Y*y,Y,4.039,.268,NICKEL,24)
			disc(Y*(y+2.244),Y,4.086,.265,LIGHT_FIBRE,24)
			band_y(Y*(y+2.469),3.999,.187,LAPIS,24)
			for j in 24:
				var a=TAU*j/24.
				var b=TAU*(j+1)/24.
				var p=X*cos(a)+Z*sin(a)
				var q=X*cos(b)+Z*sin(b)
				var glass=SKY_GLASS if j%3 else COOL_GLASS
				if (j+floor_no*3)%9 in [1,2]:glass=Color(.974,.843,.551,.7)
				face(lower+p*3.918,upper+p*3.918,upper+q*3.918,lower+q*3.918,glass,p.lerp(q,.5).normalized())
				line(lower+p*3.947,upper+p*3.947,.093,LAPIS)
		disc(Y*9.21,Y,4.227,.325,CREAM,24)
		disc(Y*9.389,Y,4.082,.169,ZINC,24)
		disc(Y*9.543,Y,1.467,.261,LAPIS,16)
		for d in SIDES:
			block(.0,1.311,3.971*d,2.566,2.404,.341,AZURE)
			for f in SIDES:
				block(.526*f,1.532,4.168*d,.998,2.274,.109,BASALT)
				block(.527*f,1.671,4.223*d,.856,1.729,.073,WARM)
			block(.0,2.949,4.167*d,3.527,.267,1.947,LIGHT_FIBRE)
			block(.0,2.729,4.947*d,2.762,.116,.178,SOFT)
			block(.0,.319,4.592*d,3.001,.154,1.125,COPING)
		ring_guard(Y*9.403,3.996,.817,TIN,18,-2.177,2.197)
	else:
		for i in 3:
			var h=Y*(2.71+i*2.742)
			for j in range(24):
				var n=X*cos(j*TAU/24.)+Z*sin(j*TAU/24.)
				var q=X*cos((j+1)*TAU/24.)+Z*sin((j+1)*TAU/24.)
				line(h+n*3.972,h+q*3.972,.043,SILVER)
				line(h+(n+q)*1.975+Y*.518,h+(n+q)*1.975-Y*1.236,.027,IRON)
		for s in SIDES:
			for d in SIDES:
				block(d*.112,1.381,s*4.302,.06,.362,.097,BRASS)
				line(Vector3(d*1.221,2.809,s*4.914),Vector3(d*1.226,2.095,s*3.674),.081,TIN)
			block(.0,1.922,4.297*s,2.062,.067,.041,IRON)
	k.pop()
	k.push(Vector3(-3.694,.0,-.64))
	if not fine:
		block(.0,.727,.0,4.007,.917,7.66,CONCRETE)
		block(.0,5.638,.0,3.782,10.173,7.117,COPING)
		block(.0,10.754,.0,4.153,.262,7.54,CREAM)
		block(.0,10.903,.0,3.874,.164,7.316,IRON_GREY)
		for d in SIDES:
			block(.0,5.865,3.578*d,2.514,8.669,.193,MIDNIGHT)
			block(-1.571,5.496,3.629*d,.163,9.875,.176,LINEN)
			for t in 4:
				var y=2.821+t*2.061
				block(.0,y,3.708*d,2.104,1.382,.094,WARM if t%2 else SKY_GLASS)
				block(.0,y,3.797*d,.089,1.481,.107,TIN)
				block(.0,y+.777,3.744*d,2.556,.127,.226,LIGHT_FIBRE)
			block(.0,9.728,3.839*d,1.493,.231,.172,SAFFRON)
		for i in range(4):
			var z=(i-1.5)*1.72
			block(-1.941,5.812,z,.179,8.927,1.248,BLUE_GREY)
			for n in range(3):
				var y=2.682+n*2.761
				block(-2.073,y,z,.117,1.914,.981,GLASS)
				block(-2.147,y+.346,z,.093,.083,1.132,NICKEL)
		for i in 2:
			var z=(i-.5)*3.149
			block(.0,11.322,z,2.868,.689,2.408,MARINE)
			block(.0,11.716,z,2.973,.158,2.517,STEEL)
	else:
		ladder(Vector3(1.043,.382,3.746),X,10.615,.579,LAPIS)
		for d in SIDES:
			for j in 3:
				block(.0,11.169+j*.138,d*2.819,2.461,.064,.09,BLUE_GREY)
			for i in 5:
				disc(Vector3(-1.576,1.86+1.736*i,3.787*d),Z,.068,.059,BRASS,7)
	for s in SIDES:fan(Vector3(.0,11.829,1.547*s),X,-Z,1.015,fine)
	k.pop()
	dish(fine)

func freight_depot(fine:bool):
	hardstand(fine)
	# Offset crane straddles the crate lanes. Tall doors and corrugations
	# face the valley road. One sling is attached to the loaded cradle.
	truss(.0,.327,-1.681,10.401,8.461,1.638,OCHRE,fine)
	for sx in SIDES:
		if not fine:
			block(sx*5.277,.411,.0,.264,.169,9.959,TIN)
			for z in [-2.987,-.313]:
				disc(Vector3(sx*5.258,.668,z),X,.349,.679,BASALT,12)
				disc(Vector3(sx*5.632,.668,z),X,.183,.091,STEEL,10)
			block(5.254*sx,.998,-1.677,.427,.163,3.616,IRON)
			block(5.253*sx,.633,4.974,.604,.449,.26,RED)
		else:
			for j in 13:block(5.276*sx,.411,(j-6)*.761,.446,.087,.123,IRON)
			block(sx*5.277,1.831,2.227,.117,2.876,.126,BASALT)
			block(sx*5.277,3.246,2.227,.381,.446,.384,AMBER)
			block(sx*5.277,3.519,2.227,.484,.133,.517,TIN)
	# Suspended crate directly under the trolley.
	if not fine:
		block(-1.012,8.471,-1.681,2.033,.711,1.446,OXIDE)
		for s in SIDES:
			for z in SIDES:
				var tip=Vector3(-1.012+1.372*s,5.796,-1.681+.848*z)
				line(Vector3(-1.012+s*.613,8.217,-1.681+.511*z),tip,.047,BLACK)
				disc(tip,Y,.076,.235,TIN,8)
			block(-1.012,5.74,-1.681+.858*s,3.034,.133,.129,SAFFRON)
			block(-1.012+1.374*s,5.739,-1.681,.141,.139,1.79,IRON)
	else:
		for j in 6:block(-1.809+j*.328,8.29,-.946,.137,.289,.057,SAFFRON)
		ladder(Vector3(-4.816,.513,-.08),X,8.426,.572,IRON)
	crate(Vector3(-1.012,3.835,-1.681),3.024,2.011,1.846,SCARLET,13,fine)
	crate(Vector3(-2.68,.361,2.237),3.382,2.613,2.051,LAPIS,4,fine)
	crate(Vector3(-2.68,2.452,2.237),3.382,2.613,2.051,OXIDE,5,fine)
	crate(Vector3(1.483,.361,2.827),3.43,2.561,1.986,CREAM,9,fine)
	crate(Vector3(2.561,.361,-2.681),3.327,2.326,2.185,OLIVE,18,fine)
	crate(Vector3(-3.147,.361,-2.439),2.281,2.531,1.691,BLUE_GREY,16,fine)
	for i in 2:
		var c=Vector3(-.723+i*1.673,.347,-2.353)
		pallet(c,1.608,1.864,fine)
		if not fine:
			for n in 3:
				block(c.x,.828+n*.593,c.z,1.486,.576,1.797,WOOD)
				for s in SIDES:block(c.x+s*.419,.83+n*.593,c.z,.091,.596,1.851,IRON)
		else:
			for j in 7:block(c.x,2.337,c.z+(j-3)*.228,1.434,.045,.027,WALNUT)

func crate(base:Vector3,w:float,d:float,h:float,paint:Color,no:int,fine:bool):
	k.push(base)
	var span=w*.5
	var depth=d*.5
	if not fine:
		block(.0,h*.504,.0,w-.151,h-.075,d-.144,paint)
		block(.0,h*.037,.0,w,.138,d,IRON)
		block(.0,h-.066,.0,w,.136,d,IRON)
		for s in SIDES:
			for f in SIDES:block(s*(span-.065),h*.502,f*(depth-.067),.174,h,.169,TIN)
			block(.0,h*.555,s*(depth-.031),w*.454,.519,.099,CREAM if no!=9 else AZURE)
			numbers(Vector3(.0,h*.564,s*(depth+.027)),X*s,Y,str(301+no),.281,MIDNIGHT if no!=9 else ENAMEL)
			block(span*s,h*.514,.0,.111,h*.875,.071,IRON)
			for side in SIDES:block((span-.021)*s,h*.514,side*d*.286,.082,h*.871,.089,SILVER)
	else:
		var m=ceili(w/.237)
		for i in m:
			var x=w*((i+.5)/m-.5)
			block(x,h-.031,.0,.089,.092,d-.267,paint.darkened(.091))
			for s in SIDES:
				block(x,.292,s*(depth-.068),.096,.432,.064,paint.darkened(.139))
				block(x,h-.39,s*(depth-.069),.092,.407,.064,paint.darkened(.139))
		for s in SIDES:
			for t in SIDES:
				for j in range(3):block((span+.031)*s,.353+j*(h-.723)*.5,(depth-.224)*t,.067,.082,.227,IRON)
				block((span+.033)*s,h*.386,t*d*.173,.093,.082,d*.208,BRASS)
	k.pop()
