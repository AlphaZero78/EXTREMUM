extends "res://camp/outskirts.gd"
## Re-usable winter finishes. The deformed radial section has a high lee edge
## and a long scoured tail. Normals are shared along each ring of crust.
const SLAG=Color(.235,.241,.249,.97)
const OXIDE=Color(.403,.183,.107,.807)
const SLATE=Color(.223,.289,.346,.863)
const RIME=Color(.673,.768,.811,.12)
const PELT=Color(.715,.663,.517,.81)
const SCARLET=Color(.694,.211,.103,.81)
const TAR=Color(.131,.119,.119,.835)
const HIDE=Color(.362,.214,.137,.77)
const ICE_EDGE=Color(.45,.629,.705,.3)

func drift(center:Vector3,rx:float,rz:float,high:float,turn:=.0,sections:=12,rings:=4):
	push(center,turn)
	var start=v.size()
	var phase=rng.randf_range(-PI,PI)
	var fall=minf(.228,.631*high)
	var skew=rng.randf_range(-.371,.062)
	for j in rings+1:
		var frac=float(j)/rings
		var radius=pow(sin(frac*1.571),1.19)
		var band=pow(maxf(.0,cos(frac*1.571)),2.423)
		var tail=skew*(1.-radius)
		var H=high*band-fall*pow(frac,7.)
		for i in sections:
			var a=i*TAU/sections
			var bend=.177*sin(3.*a+phase)+.121*cos(5.*a+phase*.31)+.093*cos(2.*a-phase)
			var shape=radius*(1.+bend)
			var xx=shape*cos(a)+tail+.147*radius*sin(4.6*a+phase)
			var zz=shape*sin(a)
			var y=H+(H+fall)*(.116*sin(a*2.+phase)+.079*bend)*radius
			var slope=3.178*high*(1.-smoothstep(.723,1.,radius))+.227*high
			var normal=Vector3(cos(a)*shape*slope/rx,.953,sin(a)*shape*slope/rz).normalized()
			var vertex=frame*Vector3(xx*rx,y,zz*rz)
			if j==0 and i>0:continue
			v.append(vertex)
			n.append((frame.basis*normal).normalized())
			c.append(RIME if j==rings else SNOW)
			if j==0:continue
			var here=start+1+(j-1)*sections+i
			var to=here+1 if i+1<sections else here+1-sections
			if j==1:
				idx.append_array(PackedInt32Array([start,here,to]))
			else:
				idx.append_array(PackedInt32Array([here-sections,here,to,to,to-sections,here-sections]))
	pop()

func frozen_eaves(a:Vector3,b:Vector3,pins:int,limit:float):
	var slope=rng.randf_range(.041,.153)
	for i in pins:
		var f=(i+rng.randf_range(.18,.76))/pins
		if rng.randf()<.21:continue
		var start=a.lerp(b,f)
		var size=limit*(.354+.53*pow(.5+.5*sin(f*26.57),2.))*rng.randf_range(.319,1.15)
		var tilt=Vector3(-slope*size,-size,rng.randf_range(-.06,.076)*size)
		tube(start,start+tilt,.03+.039*size,ICE_EDGE,5,.002,false)
		if i%4==0:tube(start,start+tilt*.63,.041+.032*size,RIME,5,.001,false)

func woven_end(anchor:Vector3,length:float,h:float,tone:Color,drop:=.19):
	# A torn strip of canvas hanging from a pole. UV2 carries distance from
	# the stitching and the vertex shader keeps the sewn edge fixed.
	var seg=14
	for j in seg:
		var x=float(j)/seg
		var y=float(j+1)/seg
		var u=anchor+Vector3(-x*length,-x*(drop+.074*sin(5.*x)),.104*sin(x*9.28))
		var b=anchor+Vector3(-y*length,-y*(drop+.074*sin(5.*y)),.104*sin(y*9.28))
		var u1=u-Vector3.UP*h*(1.-.39*x*x)
		var b1=b-Vector3.UP*h*(1.-.39*y*y)
		if j==seg-1:b1.x+=length*.203
		var first=v.size()
		quad(frame*u,frame*b,frame*b1,frame*u1,tone)
		revolving.append([first,first+1,Vector2(x,-1001.)])
		revolving.append([first+1,first+3,Vector2(y,-1001.)])
		revolving.append([first+3,first+4,Vector2(x,-1001.)])

func luggage(p:Vector3,yaw:float,dims:Vector3,color:Color,leave_open:=false):
	push(p,yaw)
	var w=dims.x
	var h=dims.y
	var d=dims.z
	var clasp=Color(.619,.479,.285,.90)
	var welt=Color(.241,.162,.133,.77)
	block(0,h*.318,0,w,h*.636,d,color)
	for side in [-1.,1.]:
		block(side*w*.49,h*.36,.0,.034,h*.724,d+.016,welt)
		block(0,h*.59,side*d*.49,w+.029,.026,.035,welt)
	if leave_open:
		block(0,h*.653,.0,w-.033,.042,d-.064,INK)
		for i in 4:
			var a=rng.randf_range(-.12,.08)
			block(.018,h*.697+i*.047,.036,w*.8-i*.037,.056,d*.719,tint([BLUE,ASHWOOD,PELT,BRICK2][i]),Vector3(.017,a,.032))
		push(Vector3(0,h*.632,-d*.57))
		frame.basis*=Basis(Vector3.RIGHT,-1.861)
	else:push(Vector3(0,h*.637,-d*.5))
	block(0,h*.161,d*.5,w,h*.352,d,color)
	for mult in [-1.,1.]:
		var x=w*.287*mult
		block(x,h*.351,d*.5,.062,.029,d+.028,welt)
		block(x,h*.171,d,.061,h*.356,.021,welt)
		block(x,.021,d+.012,.077,.05,.027,clasp)
		block(.485*mult*w,h*.339,d*.5,.026,.027,d,welt)
	pop()
	for side in [-1.,1.]:
		block(w*.287*side,h*.323,d*.509,.057,h*.647,.024,welt)
		block(side*.093,h*.514,d*.556,.026,.027,.085,clasp)
	block(0,h*.509,d*.5+.071,.211,.031,.033,welt)
	# A paper ticket under the strap, its red cancellation line still there.
	var f=Vector3(.006,.0,.094)
	block(-w*.251,h*.413,d*.5+.021,.149,.106,.007,CREAM,f)
	block(-w*.253,h*.416,d*.5+.028,.127,.019,.006,SCARLET,f)
	pop()

func baggage_lane():
	# The baggage office has closed. Queue rails stay on the station apron.
	for side in [-1.,1.]:
		for i in 5:
			var x=(16.97+i*1.876)*side
			var z=-42.675
			var broken=(side<0. and i>2)
			var h=1.16 if not broken else .529
			drum(x,h*.5,z,.052,h,INK)
			drum(x,.095,z,.24,.183,IRON)
			drum(x,h,z,.085,.099,BRASS)
			drum(x,h+.064,z,.068,.047,RIME)
			if i<4 and not broken:wire(Vector3(x,h-.14,z),Vector3(x+1.876*side,h-.14,z),.359,.05,OXIDE)
		drift(Vector3(side*21.,-.03,-42.47),4.41,.802,.413,.031)
		drift(Vector3(side*12.33,-.021,-41.72),2.73,1.219,.262,.21)
		drift(Vector3(side*9.32,-.036,-37.628),1.186,.56,.303,-.042)
	for spec in [[-18.71,-40.09,.09,.0,HIDE],[-19.655,-40.109,-.17,.0,SLATE],[-19.66,-40.061,.21,.431,HIDE],[-18.668,-40.041,.51,.43,OXIDE],[17.10,-40.01,.26,.0,SLATE],[18.18,-39.757,.44,.0,HIDE],[18.14,-39.712,-.08,.433,OXIDE]]:
		luggage(Vector3(spec[0],spec[3]+.043,spec[1]),spec[2],Vector3(.854,.432,.532),spec[4])
	luggage(Vector3(-17.837,.013,-39.383),-.42,Vector3(.79,.39,.53),Color(.296,.226,.162,.77),true)
	drift(Vector3(-19.31,-.031,-39.729),1.638,.612,.332,.073)
	drift(Vector3(18.173,.017,-39.2),1.31,.612,.292,-.313)
	for i in 5:
		box(Vector3(-18.811+i*.277,.077,-38.924+.41*sin(i)),Vector3(.184,.014,.227),tint(CREAM),Vector3(.017,rng.randf()*2.87,.039))
	for side in [-1.,1.]:
		var x=22.8*side
		drum(x,1.681,-41.163,.085,3.36,IRON,9)
		drum(x,.237,-41.163,.147,.491,CAST,11)
		block(x,2.341,-41.11,2.211,.68,.123,BLUE if side>0 else OXIDE)
		for y in [2.038,2.645]:
			block(x,y,-41.026,2.141,.031,.033,BRASS)
		for edge in [-1.,1.]:
			block(x+1.064*edge,2.341,-41.026,.034,.625,.033,BRASS)
		woven_end(Vector3(x,3.281,-41.133),1.82,.447,SCARLET if side<0 else PELT,.26)
		frozen_eaves(Vector3(x-1.104,1.997,-41.062),Vector3(x+1.104,1.997,-41.062),13,.284)
		drift(Vector3(x-.441,-.049,-40.92),1.027,.93,.553,-.21)
	for point in [Vector3(19.,0.,-41.),Vector3(-19.,0.,-41.),Vector3(-15.95,0.,-37.),Vector3(15.8,0.,-38.)]:
		for j in 5:
			var q=point+Vector3(rng.randf_range(-.89,.723),.074,rng.randf_range(-1.168,.77))
			if absf(q.x)<16.:continue
			box(q,Vector3(.4,.103,.127),tint(ASHWOOD),Vector3(.07,j*1.18,.079))
	for j in 4:
		var pos=Vector3((5.+6.2*floori(j/2))*(-1. if j%2==0 else 1.),0,-39.57)
		push(pos,signf(pos.x)*.042)
		frozen_eaves(Vector3(-2.63,1.922,1.891),Vector3(2.63,1.922,1.891),30,.428)
		for side in [-1.,1.]:
			beam(Vector3(side*.637,.0,1.735),Vector3(side*.637,1.93,1.735),.047,tint(OAK))
			for k in [0,1,2]:
				block(1.082+.182*k,1.73,1.77,.023,.365,.039,INK)
			var xx=side*(1.41+rng.randf()*.72)
			drift(Vector3(xx,.012,1.612),.657,.459,.182,-.23)
			block(side*1.68,.31,1.677,1.874,.044,.105,WOOD)
			for i in 4:
				var x=side*(.816+i*.484)
				beam(Vector3(x,1.91,1.707),Vector3(x+.06,.361,1.706),.022,ASHWOOD)
		var door=Vector3(-.48,1.691,1.752)
		block(-.494,.916,1.742,.159,1.806,.064,tint(CANVAS),Vector3(.0,-.297,-.046))
		block(.47,.932,1.752,.216,1.823,.075,tint(CANVAS),Vector3(.0,.241,.069))
		beam(door,door+Vector3(.886,.0,.0),.037,CREAM)
		push(Vector3(-.81,2.336,.69))
		frame.basis*=Basis(Vector3.RIGHT,.31)
		cornice(1.666,.697,.143)
		pop()
		pop()
func lorry(remaining:int):
	# Narrow-gauge railway road service truck. Cabin is breached, right
	# front wheel gone, offcuts come off the open bed as they are collected.
	var paint=Color(.312,.405,.426,.35)
	push(Vector3(.0,-.05,-.21),-.128)
	for s in [-1.,1.]:
		block(0,.865,s*.589,6.047,.221,.182,INK)
		block(1.02,1.223,s*.939,3.856,.115,.102,IRON)
		block(-1.538,.756,s*1.076,1.178,.143,.251,RUST)
		for runner in [-1.974,-1.123]:block(runner,.876,s*.988,.103,.311,.312,CAST)
		block(-2.288,1.131,s*1.076,1.586,.122,.422,paint,Vector3(.0,.0,.12))
		block(-2.921,.947,s*1.052,.441,.092,.43,paint,Vector3(.0,.0,.691))
		for x in [1.609,2.681,-2.306]:
			if x<0 and s>0:continue
			tube(Vector3(x,.582,s*.808),Vector3(x,.582,s*1.154),.551,TAR,16)
			tube(Vector3(x,.582,s*1.156),Vector3(x,.582,s*1.195),.342,IRON,14)
			tube(Vector3(x,.582,s*1.17),Vector3(x,.582,s*1.231),.216,OXIDE,12)
			for bolt in 6:
				var a=bolt*TAU/6.
				block(x+.241*sin(a),.582+.241*cos(a),s*1.206,.047,.052,.055,STEEL)
	for x in [1.619,2.682,-2.306]:tube(Vector3(x,.582,-1.04),Vector3(x,.582,1.045),.129,IRON,10)
	for j in 6:block(1.354,1.238,-.947+.374*j,4.236,.144,.352,tint(ASHWOOD))
	for s in [-1.,1.]:
		var z=s*1.129
		for j in range(4 if s<0 else 2):
			block(1.371,1.412+.21*j,z,4.326,.188,.113,tint(OAK))
		for x in [-.699,.434,1.781,3.402]:
			block(x,1.724,z*1.034,.104,1.156,.095,OXIDE)
		for x in [-.719,3.403]:block(x,1.72,.0,.129,1.043,2.227,ASHWOOD)
	for j in remaining:
		for k in range(5-j):
			var z=(k-2.+.5*j)*.329
			tube(Vector3(-.59,1.511+.283*j,z),Vector3(3.064+rng.randf_range(-.211,.4),1.511+.283*j,z),.169,tint(STEEL),10,-1.,false)
			tube(Vector3(-.598,1.511+.283*j,z),Vector3(-.631,1.511+.283*j,z),.133,INK,10)
	block(-1.39,1.61,.0,1.32,1.19,2.013,paint)
	block(-1.186,2.192,.0,.459,.641,1.838,INK)
	block(-2.517,1.347,.0,1.245,.626,1.557,paint)
	block(-3.147,1.341,.0,.087,.612,1.331,BLACK)
	block(-3.19,.876,.0,.181,.196,2.391,STEEL,Vector3(.044,.0,.054))
	for j in range(-4,5):block(-3.227,1.344,j*.147,.061,.558,.044,CAST)
	block(-1.359,2.988,.0,1.601,.162,2.13,paint)
	for s in [-1.,1.]:
		var z=s*.988
		block(-1.425,2.434,z,.117,1.087,.144,paint)
		block(-.828,2.41,z,.158,1.115,.146,paint)
		beam(Vector3(-2.065,1.984,z),Vector3(-1.954,2.98,z),.115,paint)
		beam(Vector3(-2.061,2.12,z),Vector3(-1.996,2.89,.0),.081,GLASS)
		block(-1.82,2.508,z,.447,.774,.044,GLASS)
		tube(Vector3(-2.983,1.328,s*.875),Vector3(-3.186,1.328,s*.875),.21,INK,12)
		tube(Vector3(-3.186,1.328,s*.875),Vector3(-3.203,1.328,s*.875),.152,CREAM if s<0 else GLASS,12)
		block(-1.245,1.524,z*1.042,.556,.392,.037,CREAM)
		block(-1.245,1.524,z*1.069,.289,.086,.031,RED)
		block(-1.059,1.939,z*1.047,.197,.041,.052,BRASS)
		beam(Vector3(-1.761,2.17,z),Vector3(-1.944,2.47,s*1.33),.039,STEEL)
		block(-1.928,2.52,s*1.332,.062,.247,.146,CAST)
		if s<0:continue
		for j in 7:
			tube(Vector3(-.618+j*.169,2.212,1.114),Vector3(-.618+j*.169,2.235+rng.randf_range(.071,.147),1.114),.022,STEEL,5)
	block(-2.021,2.514,-.48,.057,.761,.861,GLASS,Vector3(.0,.0,-.113))
	block(-2.009,2.524,.0,.061,.903,.076,OXIDE,Vector3(.0,.0,-.11))
	block(-.783,2.423,.0,.101,1.,1.911,paint)
	block(-.719,2.459,.0,.061,.66,.773,GLASS)
	drift(Vector3(-1.31,3.023,.0),.861,1.131,.233)
	drift(Vector3(-2.577,1.631,.21),.711,.801,.192)
	drift(Vector3(-2.397,.029,1.116),1.477,1.114,.842,.161)
	drift(Vector3(2.076,.017,1.431),1.682,.97,.491,.159)
	frozen_eaves(Vector3(-2.181,2.973,1.055),Vector3(-.656,2.977,1.055),13,.49)
	frozen_eaves(Vector3(-.802,1.221,1.07),Vector3(3.31,1.225,1.07),26,.394)
	pop()
	tube(Vector3(-1.55,.121,1.944),Vector3(-1.55,.499,2.025),.526,TAR,16)
	tube(Vector3(-1.55,.461,2.023),Vector3(-1.55,.531,2.04),.321,OXIDE,12)
	wind_grass(Vector3(.13,0,2.17),12)

func shed(remaining:int):
	# A failed loading canopy rather than another standing lumber stack.
	timber_stack(remaining)
	for x in [-2.68,2.681]:
		var from=Vector3(x,.03,-1.378)
		var to=Vector3(x,3.56+.283*x,-1.251)
		beam(from,to,.208,tint(OAK))
		block(x,.22,-1.378,.425,.618,.482,STONE)
		beam(to,to+Vector3(.0,-.839,2.18),.171,OAK)
		beam(to-Vector3.UP*1.302,to+Vector3(.0,-.641,1.31),.134,tint(OAK))
		beam(to+Vector3(0,.055,-.629),to+Vector3(.0,-.451,1.118),.09,OXIDE)
	beam(Vector3(-2.868,2.719,-1.24),Vector3(2.868,4.334,-1.24),.225,WOOD)
	for j in 5:
		var x=2.631-j*.463
		block(x,3.452+.287*x,-.911,.461,.081,1.637+rng.randf()*.79,tint(ROOF),Vector3(.282,.0,.272))
	block(-2.303,.351,1.141,1.419,.079,2.761,ROOF,Vector3(.172,.337,.127))
	drift(Vector3(1.77,-.022,-1.36),1.201,.86,.426,.23)
	woven_end(Vector3(2.581,4.296,-1.047),1.227,.311,SCARLET,.59)

func cryopit(remaining:int):
	# An old domestic coal chute made of stone, with the house itself gone.
	for m in [-1.,1.]:
		for j in 5:
			for i in 6:
				if j>2 and i>1 and m>.5:continue
				block(-2.239+i*.893,.167+j*.357,m*1.78,.884,.349,.456,tint(BRICK2,.676,1.021),Vector3(.0,.0,rng.randfn(.0,.029)))
			block(-2.553,.167+j*.36,.0,.347,.349,3.55,tint(BRICK))
	for j in remaining*9:
		var stem=Vector3(rng.randf_range(-2.056,1.11),rng.randf_range(.12,.14+remaining*.373),rng.randf_range(-1.27,1.27))
		box(stem,Vector3(.942,.736,.895),tint(COAL,.66,1.33),Vector3(rng.randf(),rng.randf(),rng.randf()))
	for x in [1.069,1.743]:
		tube(Vector3(x,.15,-1.571),Vector3(x,.18,1.77),.194,RUST,11)
		tube(Vector3(x,.15,1.563),Vector3(x,1.674,1.571),.19,IRON,11)
		drum(x,1.648,1.571,.245,.202,OXIDE)
	frozen_eaves(Vector3(-2.66,1.729,1.98),Vector3(-1.063,1.726,1.978),12,.479)
	drift(Vector3(-2.087,.01,1.932),1.171,.919,.503,.0)

func wreck():
	super.wreck()
	# Rails still hanging from an unpowered hoist, roof fall, two empty
	# foundations, the old belts and the unbolted motor frame.
	for z in [-3.17,3.061]:
		beam(Vector3(-7.88,5.877,z),Vector3(7.91,6.264,z),.218,INK)
		beam(Vector3(-7.88,5.978,z),Vector3(7.91,6.363,z),.316,OXIDE,.087)
	for x in [-2.77,-2.479]:block(x,6.307,.0,.191,.248,6.67,OXIDE)
	block(-2.619,5.933,.732,.931,.648,.818,CAST)
	for z in [.514,.92]:
		wire(Vector3(-2.633,5.842,z),Vector3(-3.319,2.255,z+.203),.374,.037,INK,9)
	tube(Vector3(-3.363,2.323,.519),Vector3(-3.319,2.323,1.324),.289,RUST,12)
	for x in [-4.2,5.96]:
		var p=Vector3(x,.511,.06)
		box(p,Vector3(2.081,.372,2.38),tint(CONCRETE))
		for sx in [-.74,.74]:
			for sz in [-.89,.89]:
				tube(p+Vector3(sx,.081,sz),p+Vector3(sx,.416,sz),.059,OXIDE,8)
				tube(p+Vector3(sx,.167,sz),p+Vector3(sx,.286,sz),.116,CAST,6)
	drift(Vector3(-2.964,.573,3.223),2.936,1.848,1.04,-.076)
	drift(Vector3(5.69,.042,5.49),2.973,1.002,.697,-.016)
	drift(Vector3(-7.72,.0,4.954),1.631,2.113,.779,-.31)
	drift(Vector3(7.91,.0,-1.59),.974,4.661,.647,-.413)
	frozen_eaves(Vector3(.155,7.671,5.658),Vector3(7.977,7.669,5.658),36,.703)
	woven_end(Vector3(-.091,6.939,5.338),1.551,.484,OXIDE,.48)
	for i in 5:
		var p=Vector3(-5.58+1.54*i,.347,5.81+.127*sin(i))
		var radius=1.24+rng.randf_range(-.26,.44)
		box(p,Vector3(radius,.142,.274),tint(ASHWOOD),Vector3(.24,rng.randf_range(-.62,.592),-.11))

func siding(variant:int):
	super.siding(variant)
	# Partial ice, not a row of identical stalactites on every roof.
	for s in [-1.,1.]:
		var start=rng.randf_range(-4.42,.01)
		var stop=minf(4.46,start+rng.randf_range(1.76,5.578))
		frozen_eaves(Vector3(start,3.139,2.857*s),Vector3(stop,3.139,2.857*s),31,.495)
		drift(Vector3(4.07*s,-.041,-1.741),1.011,1.675,.416,.17*s)
		drift(Vector3(3.623*s,-.022,-2.26),1.634,.656,.372,.108*s)
	if variant%3!=0:
		var sign1=1. if variant%3==1 else -1.
		push(Vector3(1.171*sign1,3.857,1.423*sign1))
		frame.basis*=Basis(Vector3.RIGHT,sign1*.416)
		cornice(2.731,1.172,.136)
		pop()

func water_well():
	super.water_well()
	frozen_eaves(Vector3(-2.443,3.602,1.429),Vector3(2.467,3.602,1.429),29,.426)
	drift(Vector3(-.629,-.047,-1.371),1.873,1.053,.446,.412)
	drift(Vector3(-1.604,-.081,.079),.884,.984,.318)
	drift(Vector3(1.474,-.059,-.663),.937,1.143,.329)
	var buckets=Color(.397,.437,.411,.90)
	for i in 3:
		drum(2.069,1.07+i*.187,-.41,.123,.041,buckets,8)
	tube(Vector3(2.07,1.062,-.41),Vector3(2.07,1.52,-.41),.071,STEEL,8)
	block(2.07,1.557,-.41,.176,.2,.166,IRON)
	for p in [Vector3(-1.2,.0,1.397),Vector3(1.417,.0,1.)]:
		box(p+Vector3.UP*.036,Vector3(.31,.089,1.287),tint(ASHWOOD),Vector3(.061,.2,-.021))
func staging(dim:Vector2i,fix:bool):
	var x=dim.x-.242
	var z=dim.y-.201
	var y=7.76 if fix or dim.x>6 else 4.14
	var count=ceili(x*.615)
	for side in [-1.,1.]:
		for j in range(count+1):
			var xp=lerpf(-x,x,float(j)/count)
			var p=Vector3(xp,.071,z*side)
			block(xp,.171,z*side,.274,.358,.281,WOOD)
			beam(p,p+Vector3.UP*y,.098,tint(CAST))
			if j>0:
				var left=p-Vector3.RIGHT*(x*2./count)
				for level in ceili(y/2.1):
					var low=Vector3.UP*(level*2.1+.246)
					var high=Vector3.UP*minf(y-.06,level*2.1+2.112)
					beam(left+high,p+high,.09,IRON)
					if level==0:beam(left+low,p+low,.102,CAST)
					if (j+level)%2==0:beam(left+high,p+low,.074,tint(OAK))
					else:beam(p+high,left+low,.074,tint(ASHWOOD))
					if j!=floori((count+1)*.5):box((left+p)*.5+high,Vector3(x*2./count+.158,.084,.412),tint(ASHWOOD))
			if j%2==0:
				block(xp,y+.352,side*z,.084,.863,.106,IRON)
				block(xp,y+.764,side*z,.149,.104,.136,SCARLET)
		for xx in [-x,x]:
			beam(Vector3(xx,.0,.0),Vector3(xx,y*.87,.0),.105,CAST)
			beam(Vector3(xx,.312,.0),Vector3(xx,y*.854,z*side),.103,OXIDE)
			beam(Vector3(xx,.312,.0),Vector3(xx,.312,z*side),.094,STEEL)
			beam(Vector3(xx,y*.862,.0),Vector3(xx,y*.87,z*side),.092,IRON)
		for i in range(5):block(side*(x-1.04),.314+i*.108,z-.749,1.609,.102,.691,tint(OAK))
		woven_end(Vector3(side*x,1.171,z+.063),1.171,.198,SCARLET,.238)
		for stake in range(count):
			var ax=lerpf(-x,x,float(stake)/count)
			block(ax,.135,side*z,.341,.263,.427,STONE)
	lantern_pole(Vector3(-x+.32,.0,z+.156),2.9)
func cornice(span:float,depth:float,lip:float):
	# Irregular sheets tucked between the standing seams, feathers and
	# bare patches along the windward edge. Both ends meet the roof plane.
	var seed1=rng.randf_range(.0,6.28)
	var resolution=31
	var rows=7
	var start=v.size()
	for i in resolution+1:
		var u=i/float(resolution)
		var x=(u*2.-1.)*span
		var t=seed1+u*23.81
		var edge=sin(u*PI)
		var f=.51+.106*sin(t)+.092*cos(t*1.76)+.08*sin(t*.473)+.16*sin(t*.84)
		var amount=(.39+.363*edge+.083*cos(t*1.28))*(.723+.151*sin(t*.76))
		var back=-depth*(.422+.28*sin(t*.56)+.173*cos(t*2.05))
		for j in rows+1:
			var p=j/float(rows)
			var fall=sin(PI*p)
			var z=lerpf(back,depth*(.628+.37*f),p)
			var h=lip*(1.071*amount*fall+f*.732)*minf(1.,edge*2.4)*minf(1.,fall*3.1)-lip*.216
			v.append(frame*Vector3(x,h,z))
			n.append((frame.basis*Vector3(-.04*cos(t),.991,.16*(p-.43))).normalized())
			c.append(SNOW)
			if i<resolution and j<rows:
				var k=start+i*(rows+1)+j
				idx.append_array(PackedInt32Array([k,k+rows+1,k+1,k+1,k+rows+1,k+rows+2]))
