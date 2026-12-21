extends "res://world/architecture/admission_parts.gd"
## Waiting-room benches, a railway clock and the belongings of a small
## family. Seats along the east wall stop clear of the meter's sightline.

func room():
	for side in [-1.,1.]:
		k.push(Vector3(5.458*side,.0,2.073),-side*PI*.5)
		bench()
		k.pop()
		k.push(Vector3(6.2*side,.0,1.448),-side*PI*.5)
		timetable(side>0.)
		k.pop()
		k.push(Vector3(6.2*side,.0,3.996),-side*PI*.5)
		shelves(side>0.)
		k.pop()
	station_clock()
	k.push(Vector3(-4.648,.0,.781),1.218)
	cases()
	k.pop()
	k.push(Vector3(-5.425,.48,1.567),1.394)
	reading()
	k.pop()
	k.push(Vector3(5.448,.486,2.878),-1.437)
	lunch()
	k.pop()

func bench():
	# Laminated seat slats and cast brackets. The wooden back tilts slightly
	# and follows the curve of its rails.
	for x in [-1.545,.0,1.545]:
		for s in [-1.,1.]:
			var a=Vector3(x,.026,.218*s)
			var b=Vector3(x,.419,.174*s)
			k.tube(a,b,.036,F.IRON,9,.047)
			k.block(x,.024,.219*s,.114,.048,.149,MAINS)
		k.block(x,.401,.027,.094,.056,.586,MAINS)
		k.beam(Vector3(x,.37,.199),Vector3(x,.158,-.194),.03,BRONZE)
		k.beam(Vector3(x,.199,.219),Vector3(x,.361,-.167),.029,BRONZE)
		tubing([Vector3(x,.209,-.185),Vector3(x,.542,-.218),Vector3(x,.806,-.292),Vector3(x,.969,-.318)],.033,MAINS,9)
		tubing([Vector3(x,.416,.227),Vector3(x,.623,.227),Vector3(x,.683,.199),Vector3(x,.701,.135),Vector3(x,.696,-.263)],.021,BRASS,8)
		oval(x,.698,.001,.083,.048,.429,CHERRY,10,7,.681)
		for y in [.421,.609,.919]:pipe_z(x,y,-.254+(y-.481)*-.189,-.177+(y-.481)*-.189,.017,BRONZE,8)
	for j in 5:
		var z=.251-j*.098
		var y=.459-.008*sin(j*.795)
		slab(.0,y,z,3.288,.055,.093,.023,grain(CHERRY,1.01-.058*(j%3)),2)
		for x in [-1.545,.0,1.545]:k.drum(x,y+.027,z,.008,.004,BRONZE,7)
	k.push(Vector3(.0,.738,-.204))
	turn(Vector3.RIGHT,-.199)
	for i in range(-2,3):
		var y=.093*i
		soft(.0,y,.0,3.303,.088,.053,.014,grain(CEDAR,.781+.044*(i+2)),2)
		for x in [-1.545,.0,1.545]:screw(x,y,.027,.008,BRONZE)
	slab(0.,.249,-.029,3.348,.05,.126,.028,ROSEWOOD)
	k.pop()

func timetable(route:bool):
	k.push(Vector3(.0,1.961,.071))
	for x in [-.805,.805]:
		for y in [-.529,.529]:
			k.block(x,y,-.052,.078,.105,.068,MAINS)
	var w=1.821
	soft(.0,.0,.0,w,1.297,.087,.047,UMBER,3)
	outline(.0,.0,.045,w-.084,1.214,.039,.027,CEDAR)
	outline(.0,.0,.071,w-.168,1.121,.012,.007,BRONZE)
	panel(.0,.0,.047,w-.171,1.112,grain(JADE_BLACK,.717))
	if route:subway_diagram()
	else:notices()
	k.pop()

func notices():
	lettering("寻 亲 捎 信",.0,.431,.052,.121,LINEN,true)
	panel(.0,.328,.052,1.409,.007,HEMP)
	for j in 4:
		var p=Vector3(.357*(j-1.5),-.073,.052+.001*j)
		k.push(p)
		turn(Vector3.BACK,.039*sin(j*4.196))
		panel(.0,.0,.0,.314,.609,grain(LINEN,1.031-.043*j))
		box_rim(.0,.0,.0007,.287,.572,.0037,RULE)
		lettering(["启事","托信","寻人","转交"][j],.0,.21,.0015,.047,LETTER,true)
		for n in 10:
			var width=.182+.05*cos(n+j*3.)
			panel(-.111+width*.5,.131-.031*n,.0014,width,.0056,RULE)
		disc(.058,-.19,.0017,.042,GARNET,11)
		disc(.058,-.19,.0021,.033,grain(LINEN,.93),11)
		screw(.0,.272,.0026,.012,BRASS)
		k.pop()
	lettering("信件请交接待处",0.,-.454,.055,.06,LINEN,true)

func subway_diagram():
	lettering("换 乘 示 意",.0,.418,.054,.114,TYPE,true)
	panel(.0,.313,.052,1.426,.008,HEMP)
	var path=[Vector2(-.666,.113),Vector2(-.386,.113),Vector2(-.096,-.154),Vector2(.346,-.154),Vector2(.584,.064),Vector2(.713,.064)]
	for j in range(1,path.size()):line2(path[j-1],path[j],.054,.022,BRASS)
	var branch=[Vector2(-.569,-.262),Vector2(-.439,-.262),Vector2(-.182,-.007),Vector2(.281,-.007),Vector2(.463,.187)]
	for j in range(1,branch.size()):line2(branch[j-1],branch[j],.056,.021,WOOL)
	for point in path+branch:
		disc(point.x,point.y,.058,.036,CHALK,12)
		disc(point.x,point.y,.06,.02,JADE_BLACK,12)
	for label in [[-.563,.219,"月台"],[-.126,-.276,"接待"],[.301,-.278,"居住区"],[.166,.143,"公用水房"]]:
		lettering(label[2],label[0],label[1],.062,.067,TYPE,true)
	lettering("第 七 城",.0,-.447,.057,.061,HEMP)

func shelves(right:bool):
	enamel_board(Vector3(-.149,2.378,.056),1.437,.38,"等 候 席" if right else "邮 件 代 收",.144)
	k.block(.0,1.942,.053,1.253,.176,.118,UMBER)
	for i in range(-2,3):
		var x=.251*i
		tubing([Vector3(x,1.934,.106),Vector3(x,1.873,.153),Vector3(x,1.892,.191),Vector3(x,1.957,.205)],.014,BRONZE,7)
		oval(x,1.965,.205,.041,.044,.039,BRASS,8,5)
	if right:
		var strap_loop=[]
		for i in range(17):
			var a=PI*i/16.
			strap_loop.append(Vector3(.186*cos(a),1.306+.619*sin(a),.173))
		tubing(strap_loop,.013,UMBER,7)
		soft(0.,1.148,.164,.442,.352,.134,.026,grain(HEMP,.944))
		soft(.0,1.239,.217,.447,.181,.058,.028,WOOL)
		for x in [-.111,.111]:k.block(x,1.181,.255,.037,.165,.024,UMBER)
	else:
		slab(.0,1.366,.187,1.156,.043,.368,.057,ROSEWOOD)
		for x in [-.453,.453]:
			k.beam(Vector3(x,1.073,.021),Vector3(x,1.357,.322),.04,BRONZE)
		for j in 3:
			k.block(-.358+.347*j,1.4705,.177,.306,.166,.289,grain(HEMP,.881+.034*j))
			k.block(-.352+.347*j,1.4715,.177,.03,.171,.297,GARNET if j==1 else LINEN)

func station_clock():
	k.push(Vector3(-5.235,2.409,-.612))
	k.block(-.924,.366,.0,.091,.532,.264,MAINS)
	k.block(-.784,.365,.0,.267,.432,.203,UMBER)
	for y in [.151,.562]:
		for s in [-1.,1.]:
			k.tube(Vector3(-.811,y,.091*s),Vector3(-.811,y,.131*s),.023,BRONZE,6)
	k.block(-.299,.593,.0,1.076,.08,.086,MAINS)
	k.block(-.271,.638,.0,1.196,.028,.107,BRONZE)
	k.beam(Vector3(-.831,.174,.0),Vector3(-.246,.588,.0),.056,MAINS)
	for x in [-.174,.17]:k.drum(x,.478,.0,.019,.193,BRONZE,8)
	pipe_z(.0,.0,-.103,.103,.429,FIR,40)
	for z in [-.109,.107]:
		pipe_z(.0,.0,z-.014,z+.014,.441,BRASS,40)
	for i in 2:
		k.push(Vector3.ZERO,PI*i)
		disc(0.,0.,.128,.419,MAINS,40)
		disc(.0,.0,.132,.385,grain(OPAL,.832),40)
		for m in 60:
			var a=TAU*m/60.
			var major=m%5==0
			flash(.347*sin(a),.347*cos(a),.133,.012 if major else .005,.04 if major else .021,LETTER,-a)
			if major:lettering(str(12 if m==0 else m/5),.281*sin(a),.281*cos(a),.134,.072,LETTER)
		lettering("第七城",0.,-.147,.134,.036,RULE,true)
		line2(Vector2(.027,-.033),Vector2(-.129,.161),.141,.022,DARK)
		line2(Vector2(-.04,.028),Vector2(.261,-.174),.145,.011,DARK)
		line2(Vector2(-.012,-.068),Vector2(.056,.333),.15,.0045,INK_RED)
		disc(0.,0.,.152,.024,BRONZE,11)
		k.pop()
	k.pop()

func cases():
	var y=.0065
	for j in 2:
		var w=.782-.125*j
		var d=.471-.068*j
		var h=.314-.073*j
		k.push(Vector3(.044*j,y,-.028*j),-.142*j)
		soft(.0,h*.5,.0,w,h,d,.037,grain(ROSEWOOD,.946) if j==0 else WOOL)
		slab(.0,h*.749,.0,w+.009,.017,d+.009,.039,UMBER)
		for s in [-1.,1.]:
			var x=s*w*.323
			k.block(x,.5*h,.0,.041,h+.013,d+.014,UMBER)
			k.block(x,.638*h,d*.5+.016,.067,.071,.024,BRONZE)
			outline(x,.638*h,d*.5+.03,.051,.052,.008,.004,BRASS)
			soft(s*(.5*w-.042),.043,d*.5,.081,.084,.022,.013,ANTIQUE)
			for q in [.024,.061]:
				screw(s*(.5*w-q),.043,d*.5+.011,.006,BRASS)
			soft(x,.724*h,d*.5+.034,.026,.081,.009,.006,BRONZE,2)
			screw(x,.662*h,d*.5+.04,.006,BRASS)
			pipe_z(.091*s,.136,d*.5-.001,d*.5+.019,.024,ANTIQUE,10)
			for i in range(7):
				var z=d*.5+.0076
				panel(x,h*.169+.014*i,z,.005,.003,grain(UMBER,.56))
		# Luggage label tied to one end of the grip.
		k.push(Vector3(-.088,.136,d*.5+.055))
		turn(Vector3.BACK,-.274+j*.375)
		turn(Vector3.RIGHT,.23)
		tubing([Vector3(.0,.007,-.015),Vector3(.0,.017,.003),Vector3(.0,-.041,.001)],.002,FLAX,6)
		soft(.0,-.073,.0,.063,.083,.004,.011,grain(HEMP,1.24),2)
		disc(.0,-.041,.0028,.005,BRONZE,7)
		lettering("托运",.0,-.069,.0033,.019,LETTER,true,.048)
		panel(.0,-.092,.003,.047,.002,RULE)
		k.pop()
		tubing([Vector3(-.091,.136,d*.5),Vector3(-.084,.136,d*.5+.054),Vector3(.084,.136,d*.5+.054),Vector3(.091,.136,d*.5)],.013,UMBER,7)
		k.pop()
		y+=h+.013
	# Wrapped blanket strapped on top. Two rings mark the fabric edges.
	k.tube(Vector3(-.299,y+.104,-.033),Vector3(.369,y+.104,-.033),.116,GARNET,16)
	for j in range(2):
		var x=-.163+.399*j
		k.tube(Vector3(x-.019,y+.104,-.033),Vector3(x+.019,y+.104,-.033),.121,HEMP,16)
	for x in [-.3,.37]:
		var spiral=[]
		for i in 72:
			var a=i*.318
			var r=.009+.00144*i
			spiral.append(Vector3(x,y+.104+r*sin(a),-.033+r*cos(a)))
		tubing(spiral,.0031,grain(GARNET,1.49),5)

func reading():
	# The previous reader folded one corner of an old newspaper.
	for j in 3:
		k.push(Vector3(.002*j,.00171*j,.024),.014*j)
		slab(.0,.0,.0,.398,.0022,.319,.004,grain(LINEN,.83+.07*j),1)
		k.pop()
	k.push(Vector3(0.,.009,.024))
	turn(Vector3.RIGHT,-PI*.5)
	soft(.0,.0,.0,.399,.318,.012,.007,LINEN,2)
	box_rim(.0,.0,.007,.376,.299,.0023,RULE)
	lettering("地 下 通 讯",.0,.104,.008,.037,LETTER,true)
	panel(.0,.062,.008,.342,.003,LETTER)
	for col in range(3):
		for row in range(12):
			var w=.084+.013*sin(2.638*row+col)
			panel(.113*(col-1),.038-.014*row,.008,w,.0028,RULE)
	tri(Vector3(.095,-.149,.01),Vector3(.184,-.068,.01),Vector3(.093,-.058,.019),HEMP)
	k.pop()

func lunch():
	# Stackable enamel tiffin, linen roll and a dented travel flask.
	slab(.087,-.003,.021,.477,.012,.229,.026,HEMP,2)
	for x in [-.131,-.125,.304]:
		k.block(x,.0032,.021,.0033,.001,.217,WOOL)
	for j in 3:
		var y=.043+j*.076
		slab(.0,y,.028,.235,.082,.168,.043,grain(BONE_TILE,.962-.04*j))
		slab(.0,y+.038,.028,.241,.017,.173,.044,JADE)
	for s in [-1.,1.]:
		k.block(.119*s,.133,.029,.014,.245,.031,ANTIQUE)
	tubing([Vector3(-.079,.246,.028),Vector3(-.079,.297,.028),Vector3(.079,.297,.028),Vector3(.079,.246,.028)],.01,BRONZE,7)
	lathe(.241,.0,.031,[[.0,.061],[.026,.067],[.224,.068],[.267,.049,BRONZE],[.282,.039]],WOOL,13)
	k.drum(.241,.304,.031,.047,.052,TIN,16,.049)
	for y in [.015,.03,.214,.223]:
		k.drum(.241,y,.031,.069,.007,BRONZE,16)
	for i in 5:
		k.drum(.241,.287+.008*i,.031,.05,.002,MAINS,16)
	for s in [-1.,1.]:
		pipe_z(s*.119,.201,.012,.051,.022,ANTIQUE,10)
		screw(s*.119,.201,.053,.009,BRONZE)
		k.block(.077*s,.243,.028,.046,.007,.042,BRONZE)
