extends "res://world/architecture/room_tools.gd"
## Railman's overcoat and the shoes left beneath it. Without an occupant,
## these are the only traces of a figure in the room.
const SERGE=Color(.184,.258,.289,.85)
const FELT=Color(.247,.289,.304,.85)
const SHOE=Color(.216,.138,.103,.77)
const CUFF=Color(.544,.427,.292,.85)

func room():
	k.push(Vector3(3.877,FLOOR,1.961),-PI*.5)
	rack()
	overcoat()
	for s in [-1.,1.]:
		k.push(Vector3(-.206+s*.101,.015,.244+.048*s),s*.116)
		boot()
		k.pop()
	k.pop()
	cupboard()
	postboard()

func rack():
	soft(0.,1.842,-.026,1.452,.232,.074,.043,ROSEWOOD)
	outline(0.,1.842,.012,1.367,.145,.014,.006,CEDAR)
	for i in 5:
		var x=(i-2)*.29
		k.tube(Vector3(x,1.83,.019),Vector3(x,1.891,.181),.018,BRONZE,10,.015)
		oval(x,1.894,.184,.04,.051,.038,COPPER,10,6)
		disc(x,1.816,.023,.031,BRONZE,13)
		screw(x,1.813,.024,.013,TIN)
	for s in [-1.,1.]:
		k.block(.616*s,1.934,.0,.061,.337,.08,WALNUT)
		k.beam(Vector3(.615*s,1.943,.013),Vector3(.615*s,2.164,.237),.039,ROSEWOOD)
	slab(0.,2.157,.119,1.551,.047,.344,.032,CHERRY)
	# A knitted cap set upside down near the small tins on the shelf.
	k.push(Vector3(-.396,2.187,.158),.062)
	oval(0.,.087,0.,.316,.185,.249,GARNET,16,10,.701)
	oval(0.,.053,0.,.333,.084,.264,grain(GARNET,1.27),18,9,.58)
	oval(.086,.174,.0,.065,.059,.068,HEMP,9,5)
	k.pop()
	for j in 3:
		oval(.256+.037*sin(j*2.459),2.232+.097*j,.116,.452,.104,.291,[HEMP,LINEN,WOOL][j],16,10,.48)
	slab(-.221,.005,.272,.615,.018,.482,.033,grain(WALNUT,.697))
	# A dark oilcloth satchel and the long leather strap looped over a hook.
	k.tube(Vector3(.445,1.815,.014),Vector3(.445,1.876,.156),.015,BRONZE,9)
	k.tube(Vector3(.445,1.876,.156),Vector3(.445,1.913,.169),.015,BRONZE,10)
	oval(.445,1.913,.169,.042,.041,.039,COPPER,9,6)
	disc(.445,1.813,.022,.029,BRONZE,13)
	var arc=[]
	for n in 15:
		var a=PI*n/14.
		arc.append(Vector3(.445+.208*cos(a),1.284+.602*sin(a),.158-.028*sin(a)))
	tubing(arc,.015,SHOE,8)
	soft(.445,1.146,.16,.426,.308,.173,.045,grain(ROSEWOOD,.83))
	soft(.445,1.216,.224,.442,.191,.064,.057,CEDAR)
	for x in [.312,.578]:
		k.block(x,1.166,.26,.038,.213,.016,SHOE)
		outline(x,1.11,.271,.065,.055,.007,.006,COPPER)
		screw(x,1.185,.274,.008,GOLD)
	k.block(.445,1.21,.264,.082,.037,.012,BRONZE)
	for sign0 in [-1.,1.]:
		var x=.445+sign0*.131
		screw(x,1.265,.257,.0065,BRONZE)
		for i in 16:
			flash(.445+sign0*.199,1.154+i*.0084,.258,.0016,.0041,HEMP,.035*sign0)
	for n in range(27):panel(.445+(n-13)*.012,1.124,.257,.0073,.0011,HEMP)

func overcoat():
	k.push(Vector3(-.234,.0,.137))
	# A series of changing elliptical sections defines the neck, shoulders,
	# waist, hem and long central opening of the coat.
	var profile=[
		[.443,.312,.122],[.475,.314,.124],[.625,.29,.112],
		[.852,.278,.115],[1.084,.232,.103],[1.171,.213,.112],
		[1.214,.207,.113],[1.289,.225,.118],[1.443,.239,.127],
		[1.609,.273,.124],[1.671,.269,.105],[1.732,.206,.096],
		[1.767,.119,.074],[1.816,.079,.068],[1.864,.083,.058]
	]
	var last=[]
	var seam=[]
	for j in profile.size():
		var row=[]
		var prof=profile[j]
		for i in 35:
			var a=-PI+TAU*i/34.
			var pleat=(sin(8.*a-.19*j)+.328*cos(16.49*a-j*.067))*.016*(1.-j*.039)
			var dx=sin(a)*(prof[1]+pleat)
			var centerline=.034*(1.-prof[0])-.009*cos(prof[0]*4.29)
			var dz=cos(a)*(prof[2]+pleat)+.051
			var dy=.015*sin(4.8*a+.6)*clampf(1.-j*.36,0.,1.)
			var p=Vector3(dx+centerline,prof[0]+dy,dz)
			row.append(p)
			if i==17:seam.append(p+Vector3(0.,0.,.007))
			if i==0 or j==0:continue
			var col=FELT if j==1 or j==13 else SERGE
			if j in [5,6]:col=SHOE
			quad(last[i-1],last[i],row[i],row[i-1],grain(col,.98+pleat*6.2))
		last=row
	tubing(seam,.007,grain(SERGE,.672),7)
	for i in range(3,11):
		var p=seam[i]+Vector3(-.031,.0,.0)
		k.tube(p,p+Vector3(0.,0.,.021),.014,BRONZE,10)
		screw(p.x,p.y,p.z+.021,.006,COPPER)
	# Separate tapered sleeves and wide cuffs, kept slightly bent.
	for s in [-1.,1.]:
		var pts=[Vector3(.203*s,1.635,.041),Vector3(.257*s,1.558,.041),Vector3(.271*s,1.391,.062),Vector3(.293*s,1.278,.078),Vector3(.294*s,1.156,.111),Vector3(.264*s,1.043,.153),Vector3(.255*s,.968,.167)]
		oval(.221*s,1.605,.041,.188,.217,.196,SERGE,13,9)
		for i in range(1,pts.size()):
			var a=pts[i-1]
			var b=pts[i]
			k.tube(a,b,.107-.005*i,grain(SERGE,1.-.032*(i%3)) if i<6 else FELT,12,.102-.005*i,false)
			oval(b.x,b.y,b.z,.207-.01*i,.115,.207-.01*i,grain(SERGE,.913),12,7)
		k.tube(pts[5],pts[5].lerp(pts[6],.23),.083,CUFF,13,.082)
		# Welt pockets and gilt collar pins.
		k.block(.139*s,.978,.147,.164,.034,.024,FELT,Vector3(.0,.228*s,.257*s))
		tri(Vector3(s*.04,1.776,.144),Vector3(s*.176,1.669,.125),Vector3(.0,1.412,.197),grain(CUFF,.813))
		tri(Vector3(.0,1.424,.202),Vector3(.103*s,1.657,.166),Vector3(.103*s,1.772,.134),FELT)
		screw(.096*s,1.677,.172,.009,BRONZE)
	soft(0.,1.163,.176,.086,.082,.019,.012,BRONZE)
	outline(0.,1.163,.187,.064,.059,.007,.004,GOLD)
	oval(0.,1.763,-.008,.211,.206,.133,NAVY,12,8,.71)
	k.pop()

func boot():
	slab(0.,.019,.034,.142,.041,.303,.061,LETTER)
	oval(0.,.066,.083,.153,.12,.211,SHOE,14,9,.61)
	oval(.0,.117,-.023,.148,.212,.188,grain(SHOE,.886),16,10,.681)
	lathe(0,0,-.046,[[.137,.076],[.158,.068],[.231,.087],[.291,.086,FELT],[.314,.093],[.317,.067]],SHOE,15)
	k.drum(0.,.304,-.046,.071,.006,LETTER,16)
	for n in range(5):
		var y=.136+.025*n
		for sx in [-1.,1.]:
			k.tube(Vector3(.038*sx,y,.026),Vector3(-.038*sx,y+.019,.036),.0032,HEMP,5)

func cupboard():
	k.push(Vector3(-3.61,FLOOR,1.957),PI*.5)
	for sx in [-1.,1.]:
		for sz in [-1.,1.]:
			k.block(.598*sx,.16,.213*sz,.082,.317,.084,WALNUT)
		k.block(.631*sx,1.143,0.,.076,2.061,.564,grain(ROSEWOOD,.89))
	k.block(0.,1.143,0.,1.224,2.061,.503,WALNUT)
	for y in [.174,.782,2.159]:
		slab(0.,y,.007,1.382,.081,.613,.026,CHERRY)
		k.block(0.,y+.046,.311,1.362,.017,.021,OAK)
	for j in 3:
		var y=.312+.178*j
		soft(.0,y,.259,1.207,.159,.077,.018,CHERRY)
		outline(0.,y,.296,1.138,.117,.009,.007,ROSEWOOD)
		for s in [-1.,1.]:knob(s*.371,y,.309,.026)
	for s in [-1.,1.]:
		var x=.296*s
		soft(x,1.47,.257,.579,1.277,.071,.028,ROSEWOOD)
		outline(x,1.47,.29,.489,1.18,.021,.016,CEDAR)
		outline(x,1.47,.305,.473,1.159,.007,.006,OAK)
		k.block(x,1.478,.291,.395,1.048,.016,CHERRY)
		knob(.051*s,1.355,.312,.029)
		for d in [-.477,.477]:
			k.block(.581*s,1.438+d,.306,.067,.095,.014,BRONZE)
			k.drum(.584*s,1.438+d,.324,.013,.121,BRONZE,9)
	k.block(0.,2.245,.01,1.311,.113,.52,WALNUT)
	slab(0.,2.323,0.,1.436,.07,.657,.034,ROSEWOOD)
	# Tied archive boxes and household linens.
	for i in 2:
		var x=(i-.5)*.504
		soft(x,2.467,.0,.436,.218,.386,.019,grain(OAK,.8+i*.16))
		slab(x,2.575,.0,.449,.041,.398,.02,HEMP)
		k.block(x,2.476,.003,.036,.243,.422,grain(GARNET,.705))
		panel(x-.091,2.475,.196,.122,.071,LINEN)
		lettering(["车票","家书"][i],x-.091,2.475,.197,.033,LETTER,true)
	k.pop()

func postboard():
	# A small local timetable on the wall near the door. There are no
	# promised departures, only an old route and a loop for a chalk pencil.
	k.push(Vector3(1.411,1.989,2.968),PI)
	soft(0.,0.,0.,.732,.87,.066,.042,WALNUT)
	outline(0.,0.,.036,.708,.849,.039,.021,CHERRY)
	panel(0.,.019,.038,.59,.711,grain(GREEN,.619))
	lettering("北 站 值 班 表",0.,.294,.04,.057,LINEN,true,.489)
	for y in [.219,.139,.059,-.021,-.101,-.181]:
		panel(0.,y,.041,.521,.004,HEMP)
	for x in [-.084,.11]:
		panel(x,.021,.041,.004,.396,HEMP)
	for i in 5:
		lettering(["一班","二班","三班","四班","五班"][i],-.172,.179-.08*i,.042,.039,FLAX)
	k.tube(Vector3(-.239,-.316,.067),Vector3(-.102,-.316,.067),.016,LINEN,8)
	slab(0.,-.352,.096,.668,.04,.132,.017,OAK)
	for x in [-.272,.272]:
		k.beam(Vector3(x,-.438,.021),Vector3(x,-.366,.135),.017,F.CAST)
		screw(x,.383,.062,.009,BRONZE)
	for j in 9:
		var x=-.263+.044*j
		flash(x,-.266+.006*sin(j*3.145),.0414,.016+.008*sin(j*1.637),.0017,grain(LINEN,.77),.09*sin(5.*j))
	k.pop()
