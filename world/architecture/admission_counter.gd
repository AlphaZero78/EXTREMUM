extends "res://world/architecture/admission_parts.gd"
## Raised-panel public desk. The centre 1.6 metres are kept clear for
## staged papers and actors. Each prop is referenced to the top at 1.02.
const HEIGHT=1.02
const BAKELITE=Color(.152,.158,.146,.86)
const HIDE=Color(.259,.318,.273,.85)
const THUMB=Color(.369,.373,.289,.85)
const EDGE=Color(.472,.323,.213,.77)
const OILED=Color(.394,.278,.193,.77)

func room():
	joinery()
	k.push(Vector3(.0,HEIGHT,.0))
	reading_lamp()
	k.push(Vector3(1.551,.0,-.035),-.357)
	telephone()
	k.pop()
	bell()
	stamps()
	desk_files()
	k.pop()

func joinery():
	# The lacquered edge and the writing surface share a single plane.
	# The oak shoulders, a recessed leather writing pad and the binding
	# finish flush at exactly 1020 mm. This also fixes the former bright
	# crease across the grain at the centre of the counter.
	slab(.0,.973,.0,4.,.082,.834,.079,OILED,6)
	for side in [-1.,1.]:
		slab(side*1.401,1.013,.0,1.196,.014,.832,.073,grain(EDGE,.974+.023*side),6)
		for j in [-1.,1.]:
			paving(1.399*side,1.02007,.191*j,1.183,.0016,grain(UMBER,.85))
		k.block(side*.816,1.015,.0,.009,.009,.773,grain(BRASS,.764))
	write_pad()
	for j in [-1.,1.]:
		k.block(.0,.997,.4156*j,3.824,.009,.007,grain(BRONZE,.69))
		k.block(.0,.965,.4149*j,3.836,.005,.009,grain(WALNUT,.883))
		for n in range(5):
			var x=(n-2)*.744
			k.block(x,.912,.404*j,.047,.044,.011,grain(BRONZE,.741))
			if j>0:screw(x,.912,.411,.005,RIM)
	slab(.0,.926,.0,3.978,.034,.824,.071,grain(UMBER,1.066),6)
	slab(.0,.902,.0,3.929,.033,.812,.063,BRONZE,5)
	k.block(.0,.457,.0,3.839,.897,.706,UMBER)
	slab(.0,.064,.0,3.919,.128,.791,.059,grain(BLACKWOOD,1.03))
	slab(.0,.149,.0,3.897,.041,.781,.041,FIR)
	slab(.0,.175,.0,3.889,.021,.779,.039,BRASS)
	for s in [-1.,1.]:
		k.push(Vector3(s*1.917,.0,.0),s*PI*.5)
		cassette(0.,.531,.0,.687,.664)
		k.pop()
		k.block(1.888*s,.536,.373,.099,.7,.068,WALNUT)
		k.block(1.886*s,.535,.412,.043,.646,.014,ANTIQUE)
		for h in [.234,.821]:screw(1.886*s,h,.419,.018,COPPER_EDGE)
		k.block(1.875*s,.954,.415,.131,.048,.009,BRASS)
		for dx in [-.046,.046]:screw(1.875*s+dx,.954,.419,.007,BRONZE)
	for i in range(-2,3):
		var x=i*.741
		cassette(x,.529,.355,.702,.651)
		if i==0:
			pipe_z(0.,.542,.382,.407,.261,BLACKWOOD,34)
			lining_badge(0.,.542,.409,.243,JADE_BLACK,BRASS)
			continue
		k.push(Vector3(x,.527,.393))
		for n in [-1,0,1]:
			var h=.369-.072*abs(n)
			k.block(n*.084,.0,.0,.021,h,.014,ANTIQUE)
			rosette(Vector3(n*.084,.5*h,.011),.019,.035,BRASS)
		k.pop()
	for j in range(-2,3):
		k.push(Vector3(-j*.733,.0,-.353),PI)
		for i in range(3):
			var y=.305+i*.228
			soft(.0,y,.01,.694,.204,.031,.019,grain(CHERRY,.839+.055*(i%2)),2)
			outline(.0,y,.026,.631,.146,.012,.009,UMBER)
			handle(.0,y,.025)
			for x in [-.059,.059]:screw(x,y+.017,.035,.0057,RIM)
			if i==2:disc(.241,y,.035,.011,ANTIQUE,9)
		k.pop()
	# Adding the lip below the tabletop leaves the actor's writing plane flush.
	k.tube(Vector3(-1.77,.769,.398),Vector3(1.77,.769,.398),.017,BRASS,10)
	for i in range(-2,3):
		var x=.869*i
		pipe_z(x,.769,.369,.401,.021,ANTIQUE,9)

func write_pad():
	# Pressure wear where wrists and bundles slide across the leather. Use
	# a shallow mesh with continuous colours instead of stacked flat decals.
	slab(.0,1.015,.0,1.629,.007,.821,.041,UMBER,5)
	var cols=34
	var rows=18
	var patches=[]
	for j in rows+1:
		var line=[]
		var z=.396-.792*j/rows
		for i in cols+1:
			var x=1.585*(float(i)/cols-.5)
			var pressure=exp(-pow((z+.298)*12.,2.))*exp(-pow((x+.23)*1.94,2.))
			pressure+=.58*exp(-pow((z-.287)*14.,2.)-pow((x-.24)*2.04,2.))
			var contrast=.06*sin(16.*x+z*26.)+.036*cos(43.*x-29.*z)
			line.append(grain(HIDE.lerp(THUMB,pressure*.63),1.+contrast))
			if i==0 or j==0:continue
			var first=k.v.size()
			paving(x-.7925/cols,1.0194,z+.396/rows,1.585/cols,.792/rows,HIDE)
			k.c[first]=patches[-1][i-1]
			k.c[first+1]=patches[-1][i]
			k.c[first+2]=line[i]
			k.c[first+3]=line[i-1]
		patches.append(line)
	top(Vector3(.0,1.01954,.0))
	box_rim(.0,.0,.0,1.591,.797,.015,grain(HIDE,.726))
	box_rim(.0,.0,.00014,1.584,.791,.00153,HEMP)
	for s in [-1.,1.]:
		for j in 169:
			panel((j-84)*.00912,.381*s,.00019,.0047,.00079,grain(FLAX,.816))
		for j in 83:
			panel(.782*s,(j-41)*.00905,.00019,.00079,.0047,grain(FLAX,.816))
		for t in [-1.,1.]:
			line2(Vector2(s*.731,t*.382),Vector2(s*.782,t*.333),.00023,.0021,HEMP)
			disc(s*.777,t*.378,.00031,.003,ANTIQUE,7)
	# Old cup impressions, worn out in the direction of the writing hand.
	for i in 3:
		var radius=.059+.00089*i
		ring_z(.427,.223,.00009,radius,radius,.00011,radius-.00062,radius-.00062,grain(HIDE,.797+.061*i),28,.12*i,3.62+.281*i)
	for j in range(43):
		var x=.71*sin(j*97.354)
		var y=.332*cos(j*137.863)
		line2(Vector2(x,y),Vector2(x+.016+.011*sin(j*5.73),y+.005*cos(j*4.6)),.00014,.00052,grain(THUMB,.816+.096*sin(9.*j)))
	k.pop()

func cassette(x:float,y:float,z:float,w:float,h:float):
	k.block(x,y,z,w,h,.043,grain(WALNUT,1.141))
	outline(x,y,z+.021,w-.041,h-.047,.026,.017,CEDAR)
	outline(x,y,z+.036,w-.082,h-.087,.008,.006,BRASS)
	k.block(x,y,z+.024,w-.094,h-.096,.016,grain(ROSEWOOD,1.123))

func handle(x:float,y:float,z:float):
	soft(x,y,z,.152,.083,.018,.011,BRONZE,1)
	panel(x,y+.013,z+.01,.111,.025,LINEN)
	tubing([Vector3(x-.062,y-.016,z+.009),Vector3(x-.062,y-.023,z+.027),Vector3(x-.047,y-.024,z+.031),Vector3(x+.047,y-.024,z+.031),Vector3(x+.062,y-.023,z+.027),Vector3(x+.062,y-.016,z+.009)],.007,BRASS,7)

func reading_lamp():
	k.push(Vector3(-1.607,0.,-.107),.156)
	lathe(.0,.0,.0,[[.0,.116],[.007,.135],[.025,.131,BRASS],[.031,.134],[.056,.096],[.066,.084,BRASS],[.079,.041],[.093,.034],[.11,.022]],FIR,24)
	k.drum(.0,.204,.0,.018,.21,BRONZE,16)
	lathe(.0,.0,.0,[[.132,.027],[.177,.031],[.186,.024],[.213,.024],[.227,.019]],BRASS,13)
	k.tube(Vector3(.0,.265,.0),Vector3(.0,.291,.0),.033,BRASS,12)
	tubing([Vector3(.0,.301,.0),Vector3(.0,.483,.0),Vector3(.004,.536,.015),Vector3(.018,.572,.061),Vector3(.026,.581,.106),Vector3(.038,.571,.154),Vector3(.054,.551,.162)],.015,BRASS,11)
	k.block(.0,.064,.069,.031,.023,.035,BRONZE)
	k.drum(0.,.088,.073,.01,.039,BAKELITE,9,.014)
	k.pop()
	# Deep curved green shade, enamelled underside and a bead pull chain.
	k.push(Vector3(-1.524,.494,.049),.143)
	var count=19
	for i in count:
		var a=i*PI/count
		var b=(i+1)*PI/count
		var p=Vector3(-.182,.004+sin(a)*.112,.106*cos(a))
		var q=Vector3(-.182,.004+sin(b)*.112,.106*cos(b))
		var u=Vector3(.364,0.,0.)
		quad(p,q,q+u,p+u,grain(JADE,.987+.037*sin(3.*a)))
		tri(Vector3(-.182,.004,.0),q,p,FIR)
		tri(Vector3(.182,.004,.0),p+u,q+u,FIR)
	for s in [-1.,1.]:
		k.tube(Vector3(-.188,.006,s*.106),Vector3(.188,.006,s*.106),.007,BRASS,8)
		k.tube(Vector3(.182*s,.048,.0),Vector3(.195*s,.048,.0),.021,BRASS,12,.017)
		var binding=[]
		for i in range(21):
			var a=PI*i/20.
			binding.append(Vector3(.182*s,.004+sin(a)*.112,.106*cos(a)))
		tubing(binding,.0034,grain(BRONZE,.798),7)
		for z in [-.061,.061]:
			k.tube(Vector3(.181*s,.03,z),Vector3(.186*s,.03,z),.004,COPPER_EDGE,8)
	slab(.0,.006,.0,.353,.011,.193,.014,TYPE)
	oval(0.,-.006,.0,.241,.061,.081,WICK,16,9,.69)
	k.drum(.124,-.074,.026,.002,.169,BRASS,6)
	for i in 12:k.drum(.124,-.011-i*.012,.026,.0031,.007,BRONZE,6)
	oval(.124,-.165,.026,.017,.028,.017,BRASS,9,6)
	k.pop()
	tubing([Vector3(-1.629,.025,-.218),Vector3(-1.644,.01,-.267),Vector3(-1.719,.01,-.308),Vector3(-1.781,.015,-.319),Vector3(-1.807,.007,-.311)],.008,LETTER)
	k.drum(-1.807,.004,-.311,.028,.008,BRONZE,12)

func telephone():
	# Hand-cranked station telephone. The receiver and the two rests leave
	# real negative space above the fluted body, with the dial tipped forward.
	slab(.0,.023,.0,.437,.046,.321,.069,BLACKWOOD,6)
	slab(.0,.054,.0,.453,.031,.337,.065,BAKELITE,5)
	slab(.0,.071,.0,.442,.011,.331,.066,ANTIQUE,5)
	slab(.0,.107,-.01,.404,.081,.279,.058,BAKELITE,5)
	slab(.0,.069,.0,.448,.003,.332,.069,grain(ANTIQUE,1.173),6)
	for s in [-1.,1.]:
		pipe_z(s*.154,.108,.116,.134,.016,grain(BRONZE,.73),14)
		screw(s*.154,.108,.133,.0076,RIM)
		k.block(s*.193,.109,-.032,.023,.049,.06,grain(BLACKWOOD,.779))
	soft(.0,.18,-.082,.365,.149,.146,.035,BAKELITE)
	for i in range(-8,9):
		k.block(.018*i,.141,-.158,.006,.12,.005,ANTIQUE)
	for s in [-1.,1.]:
		pipe_z(s*.144,.107,.124,.148,.017,BRONZE,10)
		k.block(.13*s,.259,-.079,.061,.091,.092,ANTIQUE)
		for t in [-1.,1.]:
			k.block(.13*s,.297,-.067+.046*t,.043,.073,.019,BRASS,Vector3(.211*t,.0,.0))
	k.push(Vector3(.0,.166,.045))
	turn(Vector3.RIGHT,-.956)
	soft(.0,.0,-.006,.337,.246,.057,.031,BAKELITE)
	pipe_z(.0,.0,.023,.043,.106,BRONZE,30)
	disc(.0,.0,.045,.097,grain(TYPE,.936),48)
	strap(.0,.0,.046,.091,.091,.037,.004,ANTIQUE,48,.0,TAU)
	ring_z(.0,.0,.048,.102,.102,.046,.097,.097,grain(BRASS,.721),48)
	for i in range(10):
		var a=2.502+i*.475
		var x=.071*cos(a)
		var y=.071*sin(a)
		disc(x,y,.051,.015,LETTER,11)
		ring_z(x,y,.052,.015,.015,.052,.012,.012,BRASS,12)
		lettering(str((i+1)%10),x,y,.053,.012,TYPE)
	disc(.0,.0,.054,.048,grain(IVORY,.837),23)
	lettering("交换台",.0,.013,.055,.016,LETTER,true)
	lettering("07",.0,-.014,.055,.024,INK_RED)
	soft(.068,-.039,.064,.047,.013,.029,.006,BRASS,2)
	k.pop()
	# Two earpieces, a shaped handle and the crank on the right cheek.
	for s in [-1.,1.]:
		k.push(Vector3(.196*s,.238,-.071))
		turn(Vector3.BACK,-.141*s)
		lathe(0.,0.,0.,[[0.,.052],[.008,.071],[.031,.069,ANTIQUE],[.04,.067],[.06,.053],[.092,.048],[.109,.036],[.116,.0]],BAKELITE,17)
		k.drum(.0,.002,.0,.057,.009,grain(BLACKWOOD,.78),21)
		for j in 10:
			var a=TAU*j/10.
			k.drum(.037*cos(a),-.003,.037*sin(a),.004,.002,LETTER,7)
		for y in [.011,.031,.038]:k.drum(0.,y,.0,.071,.002,grain(RIM,.789),22)
		k.pop()
	tubing([Vector3(-.189,.327,-.069),Vector3(-.163,.342,-.069),Vector3(-.137,.359,-.069),Vector3(-.106,.365,-.069),Vector3(.106,.365,-.069),Vector3(.137,.359,-.069),Vector3(.163,.342,-.069),Vector3(.189,.327,-.069)],.026,BAKELITE,12)
	k.tube(Vector3(.171,.146,-.055),Vector3(.234,.146,-.055),.029,BRASS,11,.019)
	k.beam(Vector3(.234,.146,-.055),Vector3(.234,.106,.061),.015,BRONZE)
	k.tube(Vector3(.229,.106,.061),Vector3(.319,.106,.061),.013,UMBER,10,.022)
	var line=[Vector3(-.238,.307,-.091),Vector3(-.28,.267,-.088),Vector3(-.297,.215,-.064)]
	for j in range(81):
		var u=j/80.
		var t=TAU*11.*u
		line.append(Vector3(-.303+.011*cos(t),.209-.176*u,.01*sin(t)-.054+.111*u))
	line.append(Vector3(-.277,.013,.075))
	line.append(Vector3(-.207,.045,.078))
	tubing(line,.0049,BLACKWOOD,5)
	var rear=[Vector3(.04,.087,-.139),Vector3(.038,.071,-.196),Vector3(.0,.01,-.227),Vector3(-.072,.007,-.27),Vector3(-.169,.006,-.246)]
	tubing(rear,.0055,LETTER,8)
	k.drum(-.169,.005,-.246,.017,.011,ANTIQUE,13)

func bell():
	k.push(Vector3(1.015,.0,.189))
	lathe(.0,.0,.0,[[.0,.084],[.01,.091],[.023,.089],[.031,.077,BRONZE],[.038,.056]],BLACKWOOD,22)
	lathe(.0,.022,.0,[[.013,.076],[.028,.077],[.049,.072],[.066,.063],[.084,.043],[.091,.015]],COPPER_EDGE,22)
	k.drum(.0,.128,.0,.009,.046,RIM,11)
	k.drum(.0,.153,.0,.024,.012,BRASS,16,.02)
	for y in [.044,.052]:k.drum(.0,y,.0,.078,.0027,grain(BRONZE,.694),32)
	k.drum(.0,.111,.0,.019,.009,grain(ANTIQUE,.926),18)
	k.drum(.0,.155,.0,.018,.01,grain(COPPER_EDGE,.938),22,.016)
	k.pop()

func stamps():
	k.push(Vector3(-1.051,.0,.179),.076)
	slab(.0,.018,.0,.313,.036,.173,.014,BLACKWOOD)
	slab(.072,.041,.0,.133,.019,.144,.009,BRONZE)
	slab(.072,.054,.0,.112,.016,.126,.006,GARNET)
	for j in 12:
		paving(.072+.041*sin(j*1.79),.06221,.047*cos(j*2.1),.011+.006*cos(j),.005,grain(GARNET,.763+.12*sin(3.7*j)))
	k.push(Vector3(-.061,.036,.0),-.163)
	slab(.0,.013,.0,.106,.026,.071,.008,CHERRY)
	slab(.0,.029,.0,.087,.007,.057,.005,CEDAR)
	lathe(0.,.03,.0,[[.0,.022],[.016,.025],[.043,.014],[.056,.016],[.073,.024],[.094,.03],[.106,.026],[.119,.013],[.12,0.]],WINE,16)
	k.pop()
	k.pop()
	k.push(Vector3(1.033,.0,-.134))
	lathe(0.,0.,0.,[[0.,.061],[.018,.063],[.031,.059],[.111,.053],[.121,.061],[.129,.059],[.13,.048]],ANTIQUE,13)
	k.drum(.0,.117,.0,.049,.004,DARK,12)
	for j in 7:
		var a=TAU*j/7.
		var d=Vector3(cos(a),0.,sin(a))
		var b=.058*d+Vector3.UP*(.22+.036*sin(2.*a))
		var base=.018*d+Vector3.UP*.017
		var point=(b-base).normalized()
		k.tube(base,b,.0056,[LAPIS,AMBER,WINE,OAK][j%4],6)
		k.tube(b,b+point*.017,.0056,HEMP,7,.0016)
		k.tube(b+point*.017,b+point*.02,.0016,CARBON,6,.0005)
	k.pop()

func desk_files():
	k.push(Vector3(-1.097,.0,-.18),.083)
	thin_book(Vector3(.0,.0,.0),.361,.049,.287,grain(GARNET,.692))
	thin_book(Vector3(-.021,.05,.008),.326,.037,.263,NAVY)
	top(Vector3(-.021,.088,.008),-.048)
	panel(.0,.0,.0003,.271,.172,grain(FLAX,1.073))
	box_rim(.0,.0,.0008,.26,.158,.002,BRONZE)
	lettering("接 待 处",.0,.034,.0012,.024,INK_RED,true)
	lettering("往 来 信 件",.0,-.021,.0012,.028,LETTER,true)
	panel(.0,.007,.0012,.199,.0016,RULE)
	k.pop()
	k.pop()
