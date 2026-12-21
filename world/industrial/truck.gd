extends "res://world/industrial/metalwork.gd"
## Valley works lorry with twin rear axles, rope-secured canvas bed and
## winter visor. Both moving and parked lorries share this mesh.
const KHAKI=Color(.401,.395,.318,.81)
const ROPE=Color(.569,.486,.365,.81)
const RUBBER_WALL=Color(.151,.159,.155,.85)
const RUBBER_GROOVE=Color(.082,.094,.101,.85)
const DUSTY=Color(.424,.384,.312,.90)
const DULL=Color(.342,.373,.373,.95)
const HEADLAMP=Color(.789,.722,.576,.60)
const SIDE_LIGHT=Color(.689,.354,.124,.60)
const TAIL_LIGHT=Color(.612,.153,.085,.60)
const HUB_Y=.468
const ROLL_RADIUS=.472

func build(fine:bool):
	if not fine:
		# Two longitudinal members leave the rear dual tyres clear. The bed
		# bridges them without a solid casting through the wheel wells.
		for side in SIDES:
			block(-.03,.69,.389*side,5.269,.421,.141,BASALT)
			block(-.961,.911,.388*side,3.474,.062,.173,CAST_HUB)
		for x in [-2.556,-1.354,.661,2.56]:
			block(x,.681,0.,.17,.244,.932,IRON)
		block(-.992,1.063,0,3.35,.135,2.188,IRON)
		block(-2.642,.876,0,.138,.171,2.238,STEEL)
		block(-1.011,1.343,0,3.255,.49,2.074,WOOD)
		block(.129,.711,0,.584,.35,1.933,IRON)
		for at in [-2.531,-1.337,-.11]:
			block(at,.965,0.,.158,.093,1.954,CAST_HUB)
		disc(Vector3(-.038,.51,0.),X,.066,4.071,CAST_HUB,8)
		cabin()
		canvas()
	for s in SIDES:
		for x in [-1.959,-.726,1.682]:road_wheel(x,s,fine)
		if not fine:
			glazing(s)
			retainers(s)
		else:
			fittings(s)
			canvas_trim(s)

const CAST_HUB=Color(.387,.401,.386,.95)

func road_wheel(x:float,s:float,fine:bool):
	var pos=Vector3(x,HUB_Y,s*.917)
	var n=Z*s
	var u=X*s
	var first=k.v.size()
	if not fine:
		# Both tyres of the rear pair share the physical rolling radius.
		# The offset in UV2 is also used by the contact suspension.
		if s>0.:disc(Vector3(x,HUB_Y,0),Z,.093,1.92,IRON,10)
		if x<0.:disc(pos-n*.304,n,ROLL_RADIUS,.226,RUBBER,28)
		tube(pos-n*.159,pos-n*.123,.416,RUBBER_WALL,32,ROLL_RADIUS,false)
		tube(pos-n*.123,pos+n*.126,ROLL_RADIUS,RUBBER_GROOVE,32,-1.,false)
		tube(pos+n*.126,pos+n*.161,ROLL_RADIUS,RUBBER_WALL,32,.443,false)
		tube(pos+n*.161,pos+n*.184,.443,RUBBER,32,.376,false)
		disc(pos+n*.005,n,.411,.331,BLACK,24)
		annulus(pos+n*.184,u,Y,.376,.287,RUBBER_WALL,28)
		disc(pos+n*.19,n,.295,.045,CAST_HUB,24)
		disc(pos+n*.219,n,.254,.027,IRON,20)
		tube(pos+n*.232,pos+n*.252,.212,CAST_HUB,16,.178,false)
		disc(pos+n*.266,n,.178,.034,DUSTY,16)
		disc(pos+n*.289,n,.103,.057,DULL,12)
	else:
		annulus(pos+n*.187,u,Y,.359,.348,RUBBER_GROOVE,32)
		annulus(pos+n*.188,u,Y,.328,.319,RUBBER_GROOVE,28)
		annulus(pos+n*.214,u,Y,.292,.268,DULL,24)
		bolts(pos+n*.287,u,Y,.14,.019,NICKEL,8)
		disc(pos+n*.321,n,.072,.014,IRON,12)
		for j in 8:
			var a=TAU*j/8.
			disc(pos+n*.235+(u*cos(a)+Y*sin(a))*.228,n,.019,.009,BLACK,7)
		for j in 28:
			var a=TAU*j/28.
			var dir=u*cos(a)+Y*sin(a)
			var tangent=Y*cos(a)-u*sin(a)
			# Chevron blocks wrap the shoulders, never protruding through
			# the contact circle or causing a tyre to pop at the LOD switch.
			var out=pos+dir*.425+n*.177
			var lip=pos+dir*.465+n*.143+tangent*.021
			face(out-tangent*.018,out+tangent*.018,lip+tangent*.016,lip-tangent*.016,
				RUBBER_GROOVE,(dir+n).normalized())
	k.axle(first,x,-ROLL_RADIUS)

func cabin():
	loft([
		[.986,.443,1.931,.971,.267,.163,OXIDE],
		[1.461,.443,1.934,1.039,.244,.157,RED],
		[1.634,.443,1.934,1.039,.234,.157,ENAMEL],
		[1.721,.443,1.934,1.039,.234,.157,RED],
		[1.859,.443,1.89,1.041,.203,.157,RED],
		[2.54,.47,1.722,1.001,.166,.161,RED],
		[2.61,.464,1.762,1.009,.148,.196,IRON],
		[2.653,.418,1.858,1.081,.244,.208,RED],
		[2.728,.483,1.788,1.027,.248,.244,OXIDE],
		[2.771,.578,1.719,.86,.221,.201,RED]
	])
	loft([
		[.816,1.621,2.581,.826,.189,.079,RED],
		[1.414,1.621,2.595,.827,.196,.079,SCARLET],
		[1.596,1.621,2.524,.803,.205,.081,OXIDE],
		[1.667,1.627,2.497,.766,.198,.084,RED],
		[1.732,1.631,2.398,.569,.166,.076,RED]
	])
	block(2.583,1.196,0,.108,.727,1.214,TIN)
	block(2.655,1.204,0,.061,.619,1.096,RUBBER)
	block(2.68,.717,0,.221,.229,2.249,BASALT)
	block(2.744,.79,0,.152,.069,2.183,TIN)
	block(1.841,2.586,0,.368,.048,1.991,IRON,Vector3(0,0,-.105))
	block(.426,1.834,0,.125,.698,1.682,RUBBER)

func glazing(s:float):
	var v=Vector3(-.168,.681,0).normalized()
	var n=Vector3(v.y,-v.x,0.)
	var eu=Vector3(0,.681,-s*.04).normalized()
	var side_out=Vector3(0,.04,s*.681).normalized()
	panel(Vector3(1.824,2.207,s*.429),-Z,v,.796,.652,.076,.049,.017,BLACK,GLASS)
	panel(Vector3(1.059,2.207,1.034*s),X*s,eu,.896,.614,.063,.051,.021,BASALT,GLASS)
	var p=Vector3(1.059,2.207,1.034*s)+side_out*.034
	line(p+X*.218-eu*.292,p+X*.218+eu*.288,.034,TIN)
	var c=Vector3(1.824,2.207,s*.429)+n*.047
	line(c-v*.303-Z*.135,c+v*.136+Z*.042,.027,IRON)
	line(c+v*.177-Z*.118,c+v*.074+Z*.202,.025,BLACK)
	block(1.08,1.456,1.048*s,.88,.731,.028,RED)
	block(1.08,1.681,s*1.064,.879,.081,.038,ENAMEL)
	block(.791,1.462,s*1.078,.166,.043,.059,TIN)
	var p1=Vector3(2.416,1.113,s*.883)
	disc(p1,X,.197,.311,OXIDE)
	disc(p1+X*.158,X,.159,.073,NICKEL)
	disc(p1+X*.211,X,.132,.057,HEADLAMP,20)
	disc(Vector3(2.438,1.39,s*.84),X,.077,.13,SIDE_LIGHT)
	block(.789,.697,s*.962,.65,.092,.386,TIN)
	var axle=Vector3(1.682,HUB_Y,s*.918)
	var prior=Vector3.ZERO
	for j in 15:
		var a=lerpf(.408,2.757,j/14.)
		var dir=Vector3(cos(a),sin(a),0.)
		if j>0:
			var rim=axle+Z*s*.24
			var inside=axle-Z*s*.223
			face(rim+prior*.614,rim+dir*.614,inside+dir*.614,inside+prior*.614,MARINE,(dir+prior).normalized())
			face(rim+prior*.614,rim+dir*.614,rim+dir*.554,rim+prior*.554,MARINE,Z*s)
			face(rim+prior*.554,rim+dir*.554,inside+dir*.554,inside+prior*.554,BASALT,-(dir+prior).normalized())
			line(rim+prior*.607,rim+dir*.607,.017,DULL)
		prior=dir
	block(1.142,.663,s*.924,.054,.244,.369,RUBBER,Vector3(0,0,-.129))
	block(.899,.973,s*1.059,.512,.07,.212,IRON)
	block(2.568,.777,s*.962,.239,.048,.134,ENAMEL)
	# Tall exhaust, mirrors, radiator and door emblem define the silhouette
	# at street distance, independent of the bolt-and-stitch detail layer.
	line(Vector3(1.584,1.813,s*1.038),Vector3(1.678,1.989,s*1.24),.039,IRON)
	line(Vector3(1.44,2.294,s*1.021),Vector3(1.678,2.156,s*1.24),.032,TIN)
	block(1.678,2.111,s*1.24,.066,.301,.164,BASALT,Vector3(0,s*.31,0))
	block(1.64,2.123,s*1.258,.031,.243,.133,NICKEL,Vector3(0,s*.31,0))
	crest(Vector3(1.249,1.427,s*1.08),X*s,Y,.157)
	if s>0:
		for i in range(7):
			block(2.698,1.204,(-.454+i*.1514),.038,.567,.031,DULL)
		disc(Vector3(.39,2.051,-1.133),Y,.073,2.344,BASALT,8)
		disc(Vector3(.39,3.262,-1.133),Y,.089,.109,IRON,8)
		disc(Vector3(.39,2.671,-1.133),Y,.087,.711,STEEL,10)
		disc(Vector3(.39,3.34,-1.133),Y,.084,.041,BLACK,10)
		block(2.819,.701,0,.051,.16,.55,TEAL)
		numbers(Vector3(2.851,.695,0),-Z,Y,"148",.128,LINEN)
		numbers(Vector3(-2.674,1.77,0),Z,Y,"148",.259,LINEN)

func canvas():
	# Canvas continues over the bow rails. Each span sags between two bows,
	# with narrow doubled seams and a rolled rain flap at the back.
	var profile=[[-1.056,1.61],[-1.065,1.84],[-.944,2.287],[-.696,2.517],[-.42,2.591],[0.,2.62],[.42,2.591],[.696,2.517],[.944,2.287],[1.065,1.84],[1.056,1.61]]
	var ring=[]
	for j in range(9):
		var x=-2.582+j*.378
		var points=[]
		for m in profile.size():
			var q=profile[m]
			var bow=j%2==0
			var z=q[0]*(1. if bow else .969+.013*sin(j*1.07+m*.635))
			var sag=.064+.017*sin(j*1.377)
			var y=q[1]-(0. if bow else sag*(1.-absf(q[0])*.737))
			var p=Vector3(x,y,z)
			points.append(p)
			if m==0:continue
			if bow:line(points[m-1],p,.029,ROPE)
			if j>0:
				var tone=.966+.026*sin(.61*j+1.12*m)+.037*cos(j*.87)
				face(ring[m-1],points[m-1],p,ring[m],Color(KHAKI.r*tone,KHAKI.g*tone,KHAKI.b*tone,.81),
					(p+points[m-1]-Vector3(2.*x,2.89,0.)).normalized())
			if j in [0,8]:
				var normal=X*(-1 if j==0 else 1)
				triangle(Vector3(x,1.62,0),points[m-1],p,KHAKI,normal)
		ring=points
	disc(Vector3(-2.605,2.092,0),Z,.077,1.75,KHAKI,12)
	block(-2.616,1.796,0,.091,.438,1.818,SEAM)

const SEAM=Color(.277,.282,.227,.81)
func canvas_trim(s:float):
	# Webbing at the hoops, alternating tie-offs and folded seams below
	# the canvas valance. The cord passes through actual sideboard cleats.
	for j in range(5):
		var x=-2.582+j*.756
		var eye=Vector3(x,1.692,s*1.158)
		block(eye.x,eye.y,eye.z,.077,.091,.027,DUSTY)
		annulus(eye+Z*(s*.017),X*s,Y,.034,.017,BRASS,9)
		for y in [1.211,1.479]:
			disc(Vector3(x,y,s*1.172),Z,.018,.017,DULL,6)
		if j==4:continue
		var anchor=Vector3(x+.378,1.177,1.119*s)
		line(anchor-X*.07,anchor+X*.07,.037,IRON)
		for t in SIDES:
			line(anchor+X*(t*.065),anchor+X*(t*.065)-Z*(s*.054),.031,IRON)
		var top=Vector3(x,1.828,s*1.072)
		var dip=top+Vector3(.367,-.026-.011*sin(j*1.71),-.029*s)
		line(top,dip,.024,SEAM)
		line(dip,top+X*.756,.024,SEAM)
		for t in SIDES:
			var hem=Vector3(x+.376,1.67,s*1.036)+X*t*.202
			line(hem,Vector3(x+.376+.365*t,1.814,s*1.069),.014,SEAM)
	for z in [.283,.673]:
		disc(Vector3(-2.605,2.092,z*s),Z,.083,.054,ROPE,12)
		block(-2.669,1.891,z*s,.026,.258,.041,ROPE)
		block(-2.695,1.793,z*s,.028,.042,.061,FOUNDRY_PLATE)
	for y in [1.218,1.392,1.568]:
		block(-2.656,y,.431*s,.042,.144,.853,WOOD)
		block(-2.686,y,.731*s,.027,.155,.069,IRON)
		disc(Vector3(-2.707,y,.731*s),X,.017,.018,TIN,6)
	block(-2.703,1.071,.62*s,.073,.115,.263,IRON)
	disc(Vector3(-2.748,1.079,.62*s),Z,.031,.216,DUSTY,8)
	block(-2.693,1.445,.879*s,.086,.16,.127,BASALT)
	line(Vector3(-2.741,1.442,.902*s),Vector3(-2.738,1.593,.938*s),.029,DULL)
	for x in [-.048,.297]:
		block(x,.713,.979*s,.04,.332,.034,DULL)
		disc(Vector3(x,.717,.998*s),Z,.022,.014,DUSTY,6)
	for j in 4:
		block(.558+.117*j,.749,.96*s,.035,.015,.338,IRON)
	for x in [-1.344,1.686]:
		for j in 3:
			var center=Vector3(x,.524-.038*j,.471*s)
			for sign_x in SIDES:
				line(center,center+X*((.799-.122*j)*sign_x)+Y*.112,.033,DULL,.061)
		block(x,.506,.478*s,.157,.19,.106,IRON)

const FOUNDRY_PLATE=Color(.54,.404,.236,.56)

func retainers(s:float):
	block(-1.03,1.039,s*1.083,2.722,.079,.216,MARINE)
	for j in 4:
		block(-1.059,1.19+j*.139,s*1.054,3.189,.132,.104,k.tint(WOOD))
	for j in 5:
		var x=-2.582+j*.756
		block(x,1.38,s*1.124,.091,.759,.086,IRON)
		block(x,1.396,s*1.158,.085,.057,.043,BRIGHT)
		if j<4:
			line(Vector3(x,1.71,s*1.101),Vector3(x+.378,1.19,s*1.123),.027,ROPE)
			line(Vector3(x+.378,1.19,s*1.123),Vector3(x+.756,1.71,s*1.101),.027,ROPE)
	block(-2.533,.661,s*.95,.076,.599,.38,RUBBER,Vector3(0,0,-.114))
	block(-2.669,.943,s*.89,.085,.145,.265,TAIL_LIGHT)
	block(-2.679,1.389,s*.88,.127,.641,.107,IRON)

func fittings(s:float):
	if s>0:
		for j in range(10):
			block(2.693,.963+j*.054,0.,.011,.013,1.042,CAST_HUB)
		for y in [.912,1.494]:
			block(2.713,y,0.,.04,.027,1.07,STEEL)
		disc(Vector3(2.724,1.21,0.),X,.094,.045,IRON,14)
		annulus(Vector3(2.752,1.21,0.),-Z,Y,.087,.074,DUSTY,14)
	var lamp=Vector3(2.659,1.113,s*.883)
	annulus(lamp,-Z,Y,.155,.129,DULL,20)
	for dy in [-.073,.0,.073]:
		line(lamp+Y*dy-Z*.13,lamp+Y*dy+Z*.13,.013,IRON)
	for sign_z in SIDES:
		line(lamp+Z*(sign_z*.106)-Y*.122,lamp+Z*(sign_z*.106)+Y*.122,.013,IRON)
	disc(Vector3(2.801,.726,.819*s),X,.036,.033,IRON,8)
	for x in [.584,1.564]:
		block(x,1.493,s*1.056,.018,.713,.019,BASALT)
		for y in [1.263,1.728]:
			disc(Vector3(x,y,1.063*s),Y,.023,.092,DULL,8)
	# Windshield rubber, ventilator pane and the two wiper anchors.
	var screen=Vector3(1.824,2.207,s*.429)
	var u=Vector3(-.168,.681,0.).normalized()
	var normal=Vector3(u.y,-u.x,0.)
	var pivot=screen-u*.294-Z*.135+normal*.05
	disc(pivot,normal,.035,.037,STEEL,8)
	line(screen+normal*.021-u*.307-Z*.324,screen+normal*.021-u*.307+Z*.324,.019,DULL)
	block(.821,1.861,1.048*s,.522,.026,.027,TIN)
	for j in 4:block(.731+j*.065,1.297,s*1.069,.042,.021,.019,OXIDE)
	block(2.261,1.64,s*.738,.453,.014,.019,TIN)
	for j in [1.983,2.327]:
		block(j,1.449,s*.843,.058,.161,.024,DULL)
		block(j,1.409,s*.865,.072,.04,.027,IRON)
	for j in range(6):
		block(1.988+j*.061,1.42,s*.847,.028,.222,.039,BASALT,Vector3(0,0,-.116))
	block(.453,1.178,s*.918,.125,.141,.295,IRON)
	for i in range(5):
		block(.462,1.263+i*.133,s*.99,.089,.048,.193,STEEL)
	if s>0:
		for h in [1.447,2.156,2.892]:
			disc(Vector3(.39,h,-1.133),Y,.094,.036,DULL,10)
			block(.393,h,-1.022,.083,.042,.173,IRON)
