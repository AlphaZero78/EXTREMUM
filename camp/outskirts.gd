extends "res://camp/structures.gd"
## Surviving early industrial landmarks and the traces of the cleared town.
func bridge_hut(found:bool):
	var teal=Color(.194,.336,.369,.77)
	var green=Color(.242,.31,.296,.77)
	block(.0,.144,0,5.79,.29,4.88,STONE)
	for j in 13:
		var y=.456+.224*j
		for side in [-1.,1.]:
			block(0,y,side*1.983,5.286,.215,.114,tint(teal))
			block(side*2.537,y,0,.141,.217,4.265,tint(green))
			if j%3==0:block(side*2.566,y,2.12,.24,.236,.39,tint(ASHWOOD))
	for a in [-1.,1.]:
		for b in [-1.,1.]:block(a*2.57,1.73,b*1.97,.203,2.93,.187,WOOD)
		push(Vector3(a*2.55,0,0),a*PI*.5)
		pane(.12,1.99,.038,1.086,1.23,not found and a<0)
		pop()
	pane(.94,1.962,2.058,1.7,1.146)
	if not found:
		for j in 3:block(.94,1.56+.359*j,2.213,1.981,.19,.074,tint(ASHWOOD),Vector3(.0,.0,.084))
	block(-1.344,1.346,2.084,1.197,2.13,.131,INK)
	for i in 6:block(-1.82+.191*i,1.36,2.161,.18,2.076,.065,tint(ASHWOOD))
	block(-.992,1.39,2.221,.163,.055,.061,BRASS)
	for i in 3:block(-1.38,.073+.091*i,2.75-.231*i,1.77,.149,.394,tint(WOOD))
	for edge in [-1.,1.]:
		for n in 6:
			var y=3.351+n*.135
			block(0,y,edge*2.01,5.1-n*.818,.131,.126,tint(teal))
		for i in 14:
			var z=-2.36+i*.365
			block(edge*1.459,3.714,z,3.131,.153,.383,tint(RED),Vector3(0,0,-edge*.293))
			block(edge*1.459,3.791,z,3.16,.054,.369,tint(SNOW,.731,1.09),Vector3(0,0,-edge*.293))
			block(edge*1.48,3.769,z,3.221,.135,.037,RUST,Vector3(0,0,-edge*.293))
		block(edge*2.939,3.24,0,.148,.197,5.091,INK)
	block(0,4.22,0,.199,.17,5.091,RUST)
	flue(Vector3(-1.46,3.34,-1.067),1.72,.167)
	for i in [-1.,1.]:
		beam(Vector3(-1.349+i*.811,2.291,2.14),Vector3(-1.349+i*.811,2.699,2.91),.065,WOOD)
	block(-1.349,2.782,2.575,2.041,.122,.98,OAK,Vector3(.157,0,0))
	drum(-1.349,2.523,2.488,.107,.289,LAMP,8)
	# The signal moves as the watchmen reopen the hut.
	drum(-2.48,2.757,2.423,.116,5.514,STEEL,10)
	drum(-2.48,.74,2.423,.228,1.48,CAST)
	for j in 7:block(-2.478,3.66+j*.262,2.577,.365,.052,.078,IRON)
	block(-2.974,5.18,2.451,1.384,.257,.119,RED,Vector3(0,0,.15 if found else -.53))
	block(-2.48,5.32,2.632,.479,.618,.269,INK)
	for j in 2:drum(-2.48,5.168+.297*j,2.771,.108,.151,LAMP if j==int(found) else BRICK,8)
	if found:
		for j in 2:box_crate(Vector3(.921+1.093*j,.0,2.502),Vector3(.786,.779,.894),true)

func ridge_hoist(found:bool):
	var old=Color(.356,.253,.197,.84)
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			block(x*2.246,.221,z*2.243,.92,.63,.91,tint(CONCRETE))
			beam(Vector3(x*2.27,0,z*2.227),Vector3(x*.967,7.93,z*.862),.27,tint(old))
			for i in 4:
				var y=.538+1.726*i
				var d=2.22-.163*y
				beam(Vector3(x*d,y,z*d),Vector3(-x*(d-.281),y+1.634,z*(d-.281)),.097,INK)
				beam(Vector3(x*d,y,z*d),Vector3(x*(d-.281),y+1.634,-z*(d-.281)),.062,IRON)
				block(0,y,z*d,2*d+.157,.162,.165,tint(RUST))
				block(x*d,y,0,.165,.161,2*d+.157,tint(old))
	for j in 12:block(0,7.64,-1.316+j*.237,2.916,.117,.235,tint(OAK))
	for side in [-1.,1.]:
		for k in 4:
			block(-1.35+.902*k,8.098,side*1.31,.067,.905,.067,CAST)
		for h in [8.12,8.557]:block(0,h,side*1.31,2.836,.056,.061,BRASS)
		var center=Vector3(.58*side,8.74,.0)
		for i in 16:
			var a=TAU*i/16.
			var b=TAU*(i+1)/16.
			var p=center+Vector3(0,.883*cos(a),.883*sin(a))
			beam(p,center+Vector3(0,.883*cos(b),.883*sin(b)),.118,RUST,.182)
			if i%2==0:beam(center,p,.065,IRON)
		tube(center-Vector3(.186,0,0),center+Vector3(.186,0,0),.174,BRASS)
		beam(center+Vector3(0,0,.88),Vector3(center.x,.1,.97),.045,BLACK)
	tube(Vector3(-1.67,8.74,0),Vector3(1.67,8.74,0),.133,CAST)
	for i in 11:block(.0,.068,-2.46+i*.47,3.21,.159,.211,tint(ASHWOOD))
	for side in [-1.,1.]:block(side*.844,.204,0,.09,.196,5.41,STEEL)
	push(Vector3(0,0,.84))
	for j in [-1.,1.]:
		for x in [-1.,1.]:tube(Vector3(.9*x,.54,j*.669),Vector3(1.2*x,.54,j*.669),.351,INK,12)
		block(.0,1.037,j*.972,2.369,.996,.1,tint(old))
		block(j*1.05,1.04,.0,.091,.99,1.922,tint(RUST))
		block(.0,1.599,j*.985,2.49,.149,.143,INK)
	block(0,.632,.0,2.15,.21,1.98,CAST)
	if found:
		for i in 34:
			var p=Vector3(rng.randf_range(-.917,.917),rng.randf_range(1.31,1.52),rng.randf_range(-.817,.817))
			box(p,Vector3(.381,.358,.39),tint(COAL),Vector3(rng.randf(),.518,.073))
	pop()
	lantern_pole(Vector3(-2.48,0,1.94),3.81)

func water_gauge(found:bool):
	block(.0,.216,.0,5.732,.487,4.692,CONCRETE)
	block(-1.05,1.781,-.21,3.07,3.04,3.785,PLASTER)
	block(-1.09,3.333,-.232,3.36,.24,4.155,BLUE)
	block(-1.09,3.475,-.235,3.235,.116,4.091,SNOW)
	pane(-.981,2.132,1.72,1.887,1.338,not found)
	for i in 5:block(-2.311+i*.66,.529,1.74,.49,.345,.107,BLUE)
	for h in [.68,2.85,3.177]:tube(Vector3(1.661,h,-.834),Vector3(-.9,h,-.834),.107,BRASS)
	drum(1.559,1.881,-.623,.993,3.034,tint(BLUE),16)
	for h in [.505,1.087,2.62,3.314]:ring(Vector3(1.559,0,-.623),1.019,h,.066,INK,18)
	drum(1.559,3.533,-.623,1.131,.494,STEEL,16,.34)
	flue(Vector3(1.559,3.553,-.623),.719,.151)
	for x in [2.226,1.46]:
		drum(x,1.511,.541,.074,2.729,BRASS)
		tube(Vector3(x,.582,.54),Vector3(x,.582,2.85),.112,CAST)
	for i in 10:
		block(1.809,.665+i*.267,.877,.644,.054,.088,STEEL)
		block(2.338,.297+i*.34,1.883,.161,.319,.227,RED if i%2 else WHITE)
	drum(-.835,5.891,-.462,.056,5.162,STEEL)
	for side in [-1.,1.]:
		wire(Vector3(-.835,7.206,-.462),Vector3(-.835+1.45*side,3.539,-.462+1.54*side),.18,.017,INK)
	beam(Vector3(-2.039,7.233,-.462),Vector3(.047,7.233,-.462),.054,IRON)
	for j in 6:block(-1.912+j*.322,7.253,-.462,.063,.041,1.46-j*.135,STEEL)
	for i in 3:
		var v=Vector3(cos(i*TAU/3.),0,sin(i*TAU/3.))
		var center=Vector3(-.835,8.42,-.462)
		beam(center,center+v*.78,.039,STEEL)
		tube(center+v*.67,center+v*.93,.162,RUST,10,.091)
	lantern_pole(Vector3(-2.61,0,2.06),3.77)

func out_marker(id:String,found:bool):
	match id:
		"lodge":bridge_hut(found)
		"ridge":ridge_hoist(found)
		"high":water_gauge(found)
		"south":
			for x in [-1.,1.]:
				drum(x*1.1,1.88,0,.094,3.76,RUST)
				for i in 5:drum(x*1.1,.21+i*.401,.0,.107,.181,SNOW)
			block(0,2.87,0,3.405,1.367,.179,BLUE)
			block(0,3.547,0,3.56,.114,.409,SNOW)
			lantern_pole(Vector3(-1.7,0,-.3),4.46)

func sled():
	# Wooden freight sledge. A pair of traces meets the belt on each side.
	for sign_x in [-1.,1.]:
		var x=sign_x*.314
		block(x,.074,1.072,.091,.12,1.074,tint(OAK))
		block(x,.022,1.097,.092,.035,1.109,STEEL)
		beam(Vector3(x,.066,.543),Vector3(x,.239,.353),.078,OAK)
		beam(Vector3(x,.054,.544),Vector3(x,.218,.337),.036,IRON)
		for z in [.639,1.465]:block(x,.197,z,.085,.201,.093,CAST)
		tube(Vector3(.179*sign_x,.937,.116),Vector3(x,.219,.415),.014,ASHWOOD,5)
		tube(Vector3(x,.221,.415),Vector3(x,.279,.718),.016,CREAM,5)
		block(sign_x*.363,.354,1.046,.071,.165,1.021,WOOD)
	for j in 6:block(0,.272,.608+j*.185,.731,.082,.165,tint(OAK))
	block(0,.355,1.58,.771,.187,.046,INK)
func home_trace(preset:int):
	var w=rng.randf_range(2.29,3.581)
	var d=rng.randf_range(1.693,2.576)
	for a in [0.,PI*.5,PI,PI*1.5]:
		push(Vector3.ZERO,a)
		var run=w if a==0. or a==PI else d
		var z=d if a==0. or a==PI else w
		var n=ceili(2.*run/.753)
		for i in n:
			var x=lerpf(-run,run,(i+.5)/n)
			var y=rng.randf_range(-.172,.046)
			if rng.randf()<.26 or a==0. and absf(x)<.798:continue
			var rock=BRICK2 if rng.randf()<.33 else STONE
			var rust=Vector3(.023*rng.randfn(),rng.randf_range(-.07,.07),.072*rng.randfn())
			block(x,y,z,run*1.91/n,.265,.342,tint(rock,.723,1.0),rust)
			if rng.randf()<.78:block(x,y+.124,z-.023,.764,.047,.353,tint(SNOW,.765,.916),rust)
		pop()
	for j in 8:
		var angle=rng.randf()*TAU
		var p=Vector3(sin(angle)*w,.019,cos(angle)*d)
		block(p.x,-.005,p.z,.46,.151,.31,tint(STONE),Vector3(rng.randf()*.47,angle,.019))
	if preset%3==1:
		block(-.021,.063,d+.34,1.624,.113,.838,tint(CONCRETE))
		block(.0,.133,d+.18,1.467,.132,.486,tint(STONE))
	if preset%3==2:
		for i in range(-3,4):
			var p=Vector3(i*.533,.019,-d+.799)
			block(p.x,p.y,p.z,.478,.079,1.33,tint(ASHWOOD),Vector3(rng.randf_range(-.13,.12),.04,.0))

func wind_grass(center:Vector3,n:int):
	for i in n:
		var p=center+Vector3(rng.randfn(0.,.56),0.,rng.randfn(.0,.36))
		var h=rng.randf_range(.149,.522)
		var bend=Vector3(-.456*h,h,rng.randf_range(-.13,.18))
		var color=tint(ASHWOOD,.53,1.081)
		var width=Vector3(.017,0,.014)
		tri(p+width,p-width,p+bend,color)
		tri(p+Vector3(0,0,.018),p-Vector3(0,0,.018),p+bend+Vector3(-.14,-.033,.075),color)
		if i%3==0:beam(p+bend*.78,p+bend*1.132,.024,CREAM)

func windbreak(preset:int):
	match preset%5:
		0:
			for i in 7:
				var p=Vector3(rng.randf_range(-1.85,1.17),-.076,rng.randf_range(-.576,.76))
				var s=rng.randf_range(.43,1.12)
				var tilt=Vector3(.236,rng.randf_range(0.,PI),rng.randf_range(-.34,.25))
				box(p,Vector3(1.06*s,.526*s,.92*s),tint(STONE),tilt)
				box(p+Vector3(0,.264*s,0),Vector3(1.08*s,.089*s,.93*s),tint(SNOW),tilt)
		1:
			for j in 3:
				var x=(j-1)*1.621
				var size=rng.randf_range(.324,.776)*(1. if j!=2 else .477)
				block(x,size*.501,.0,.142,size,.184,tint(WOOD),Vector3(.15,.041,.157))
			var p1=Vector3(-1.62,.473,.08)
			var p2=Vector3(.06,.37,.08)
			wire(p1,p2,.284,.024,RUST,6)
			beam(p2,Vector3(1.056,.016,.01),.046,IRON)
		2:
			drum(.0,.002,.0,.573,.217,INK,12)
			drum(.0,.127,.0,.464,.114,CAST,12)
			ring(Vector3.ZERO,.448,.168,.088,RUST,12)
			for i in 6:
				var a=i*TAU/6.
				drum(.391*cos(a),.22,.392*sin(a),.034,.058,IRON,6)
		3:
			for i in 3:
				var x=i*1.636-1.77
				var angle=rng.randf_range(-.127,.138)
				block(x,.0,.0,1.586,.188,.513,tint(CONCRETE),Vector3(.07,.08,angle))
				block(x,.102,.0,1.552,.059,.533,tint(SNOW),Vector3(.07,.08,angle))
	for i in rng.randi_range(2,6):wind_grass(Vector3(rng.randf_range(-2.,2.),.0,rng.randf_range(-.796,.837)),rng.randi_range(5,13))

func piled_snow():
	for i in 5:
		var p=Vector3(rng.randf_range(-.793,.895),0,rng.randf_range(-.93,.76))
		var size=rng.randf_range(.752,1.523)
		drum(p.x,-.054,p.z,size*1.25,.91*size,tint(SNOW,.78,1.02),9,size*.45)
	for i in 4:
		var x=rng.randf_range(-1.51,1.446)
		block(x,.203,-.75,.117,.711,.186,WOOD,Vector3(.0,.0,x*.191))
	wind_grass(Vector3(1.626,.0,1.187),14)
func bench():
	# External receiving bay. Two hand wheels, a short bed, moving stock
	# and a belt transfer sit below the workshop's clean windows.
	push(Vector3(-3.66,.011,6.03))
	for x in [-1.55,-.66,.75,1.55]:
		for z in [-.287,.28]:
			block(x,.481,z,.131,.963,.132,tint(IRON))
			block(x,.061,z,.164,.126,.192,STEEL)
	for z in [-.283,.283]:
		block(.0,.296,z,3.46,.14,.09,WOOD)
		block(.0,.87,z,3.682,.213,.148,CAST)
	block(0,.987,0,3.728,.094,.839,tint(OAK))
	for z in [-.143,.11]:
		block(.0,1.098,z,3.562,.112,.109,STEEL)
	for i in 2:
		var x=-.96 if i==0 else 1.221
		block(x,1.136,0,.562,.197,.526,BLUE)
		block(x,1.369,-.051,.414,.364,.324,tint(TEAL))
		tube(Vector3(x-.29,1.553,0),Vector3(x+.269,1.553,0),.21,CAST,14)
		for j in 3:drum(x-.19+.19*j,1.24,.198,.032,.093,BRASS,6)
	tube(Vector3(.79,1.553,0),Vector3(1.406,1.553,0),.098,BRASS,12)
	block(.146,1.184,.019,.484,.106,.532,IRON)
	block(.146,1.29,.158,.263,.118,.38,BRASS)
	tube(Vector3(.146,1.16,.28),Vector3(.146,1.16,.52),.03,STEEL)
	for j in 18:
		var a=TAU*j/18.
		var b=TAU*(j+1)/18.
		var c=Vector3(.146,1.16,.51)
		var p=c+Vector3(.157*cos(a),.157*sin(a),0)
		var q=c+Vector3(.157*cos(b),.157*sin(b),0)
		beam(p,q,.026,RED)
		if j%6==0:beam(c,p,.021,STEEL)
	block(-1.345,1.218,-.26,.653,.394,.311,RED)
	for j in 6:
		block(-1.599+j*.091,1.217,-.08,.031,.26,.043,INK)
	drum(1.49,1.375,-.286,.032,.691,IRON)
	beam(Vector3(1.49,1.715,-.286),Vector3(1.14,1.969,-.164),.031,CAST)
	drum(1.14,1.937,-.164,.127,.086,LAMP)
	drum(1.14,1.992,-.164,.191,.11,BLUE,10,.051)
	for j in 6:block(-.718,.113+j*.09,.0,1.88,.073,.321,tint(ASHWOOD))
	pop()
	# The incoming stock has its own landing to the right of the drive.
	push(Vector3(4.62,.0,5.928))
	for j in [-1,1]:
		block(j*.86,.478,.0,.164,.935,.651,IRON)
		block(j*.86,.499,.0,.247,.148,1.13,OAK)
	for i in 3:
		var x=-1.09+i*.47
		tube(Vector3(x,.637,-.34),Vector3(x+1.67,.637,-.34),.126,CAST)
		tube(Vector3(x,.637,.065),Vector3(x+1.67,.637,.065),.126,STEEL)
	for i in 7:block(0,.872+i*.049,0,2.08,.048,.76,tint(STEEL))
	box_crate(Vector3(1.464,.0,0),Vector3(.689,.572,.92))
	pop()

func spindle():
	tube(Vector3(-1.757,0,0),Vector3(.985,0,0),.061,STEEL,14)
	tube(Vector3(-.686,0,0),Vector3(-.42,0,0),.187,STEEL,16)
	for i in 3:
		var a=TAU*i/3.
		var n=Vector3(0.,cos(a),sin(a))
		box(n*.124-Vector3(.395,0,0),Vector3(.17,.14,.076),tint(CAST),Vector3(a,0.,0.))
	tube(Vector3(-.465,0.,0.),Vector3(.799,0.,0.),.092,BRASS,14)
	box(Vector3(.24,.067,0),Vector3(1.042,.071,.07),STEEL)
	var center=Vector3(-1.386,0.,0.)
	for j in 26:
		var a=TAU*j/26.
		var b=TAU*(j+1)/26.
		var p=center+Vector3(0.,.344*cos(a),.344*sin(a))
		beam(p,center+Vector3(0.,.344*cos(b),.344*sin(b)),.068,RED if j%6 else BRASS,.119)
		if j%4==0:beam(center,p,.04,STEEL)
