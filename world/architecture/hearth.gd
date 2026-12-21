extends "res://world/architecture/room_tools.gd"
## Flue, cast iron stove, kettle, wood basket and district heat pipes.
## The flue ends directly under the cottage chimney at (0, -1).

func room():
	chimney_breast()
	water_supply()
	k.push(STOVE)
	stove()
	firebox()
	kettle()
	k.pop()
	firewood()
	radiator()

func chimney_breast():
	k.block(.103,1.89,-2.953,2.023,2.866,.248,SOOT)
	k.block(.103,.622,-2.896,2.176,.307,.374,BASALT)
	k.block(.103,2.679,-2.861,2.087,.201,.36,ROSEWOOD)
	k.block(.103,2.788,-2.733,2.219,.066,.706,grain(OAK,.896))
	for i in range(-1,2):
		k.block(.103+.816*i,2.532,-2.746,.089,.284,.198,WALNUT)
		k.beam(Vector3(.103+.816*i,2.405,-2.788),Vector3(.103+.816*i,2.738,-2.534),.068,CEDAR)
	# Mantel clock and the three ceramic jars sit forward of the pipes.
	k.push(Vector3(-.468,2.821,-2.503))
	k.drum(0,.105,0.,.121,.209,WOOL,13,.101)
	k.drum(0,.22,0.,.115,.031,BRONZE,13)
	k.drum(0,.248,0.,.035,.053,OAK,10)
	k.pop()
	for i in 2:
		var x=.583+.207*i
		var height=.233 if i else .199
		k.push(Vector3(x,2.821,-2.516))
		lathe(.0,.0,.0,[[.0,.061],[.007,.069],[.017,.074],[height-.035,.077],
			[height-.011,.075],[height-.004,.063],[height,.068]],BONE,23)
		k.drum(0.,height+.013,.0,.083,.034,GREEN,21,.063)
		k.drum(0.,height+.041,.0,.024,.026,BRONZE,13)
		k.drum(.0,.026,.0,.075,.004,TILE,24)
		k.drum(.0,height-.041,.0,.0778,.005,TILE,24)
		oval(.0,.097,.076,.073,.076,.009,grain(TILE,.826),16,9)
		lettering("盐" if i else "茶",0.,.097,.081,.04,IVORY,true)
		k.pop()
	k.push(Vector3(-.073,2.825,-2.49))
	slab(0,.023,0,.457,.051,.197,.025,CHERRY)
	k.block(0.,.138,0.,.328,.175,.139,ROSEWOOD)
	k.tube(Vector3(0,.218,-.081),Vector3(0,.218,.076),.177,CHERRY,24)
	disc(0,.218,.083,.159,FLAX,21)
	strap(0,.218,.078,.164,.164,.018,.018,BRONZE,27,0,TAU)
	for j in 12:flash(.127*sin(TAU*j/12),.218+.127*cos(TAU*j/12),.085,.009,.021,LETTER,-TAU*j/12.)
	line2(Vector2(0,.218),Vector2(.067,.288),.089,.011,LETTER)
	line2(Vector2(0,.218),Vector2(-.105,.172),.09,.007,LETTER)
	disc(0,.218,.094,.012,GOLD)
	ring_z(.0,.218,.084,.154,.154,.084,.15,.15,ROSEWOOD,48)
	for i in 60:
		if i%5==0:continue
		var a=TAU*i/60.
		flash(.138*sin(a),.218+.138*cos(a),.085,.0018,.009,RULE,-a)
	lettering("12",.0,.317,.086,.026,LETTER,true)
	lettering("3",.097,.218,.086,.025,LETTER,true)
	lettering("6",.0,.119,.086,.025,LETTER,true)
	lettering("9",-.097,.218,.086,.025,LETTER,true)
	for side in [-1.,1.]:
		k.drum(side*.177,.003,.0,.023,.016,BRONZE,12)
		screw(side*.146,.082,.072,.008,GOLD)
	k.pop()
	slab(.641,.488,-1.812,1.415,.054,1.667,.072,F.STONE)
	for j in range(5):
		for i in 4:
			var x=.641+(i-1.5)*.344
			var z=-1.812+(j-2)*.317
			slab(x,.514,z,.34,.009,.313,.012,grain(BLUEGRAY,.746+.051*((j+3*i)%4)),1)
	k.block(.646,.512,-.996,1.37,.028,.019,RIM)

func water_supply():
	# A pipe run enters the west wall, crossing the top trim behind two
	# window heads. It branches at the meter with a smaller return line.
	for i in 2:
		var y=3.069+.126*i
		var z=-2.659-.05*i
		var steel=COPPER if not i else BRONZE
		var r=.041 if i==0 else .038
		horizontal_pipe(Vector3(-4.025,y,z),Vector3(4.025,y,z),r,steel)
		for s in [-1.,1.]:
			k.tube(Vector3(3.944*s,y,z),Vector3(4.024*s,y,z),r*1.79,F.CAST,14)
		for px in [-3.522,-2.238,-1.119,.47,1.153,2.251,3.291]:
			k.tube(Vector3(px-.021,y,z),Vector3(px+.022,y,z),r*1.46,CARBON,13)
			k.tube(Vector3(px-.006,y,z),Vector3(px+.006,y,z),r*1.47,GOLD,13)
			# Strap each hanger to a wall bracket. The lower supply rail
			# previously ended short of the ceiling and had no mounting foot.
			k.block(px,y+.071,z,.021,.152,.029,F.IRON)
			k.block(px,y+.129,z-.186+i*.025,.028,.032,.393-i*.05,TIN)
			k.block(px,y+.127,-3.026,.102,.096,.028,CARBON)
			for sx in [-.029,.029]:screw(px+sx,y+.127,-3.009,.008,BRONZE)
		var px=1.289+i*.154
		var az=z+.074
		tubing([Vector3(px-.12,y,z),Vector3(px-.042,y,z+.02),Vector3(px-.013,y-.025,az-.016),Vector3(px,y-.086,az),Vector3(px,.948,az),Vector3(px,.889,az-.016),Vector3(px,.843,az-.076),Vector3(px,.843,-2.945)],r,steel,12)
		for yy in [.949,1.684,2.496,2.974]:k.drum(px,yy,az,r*1.471,.079,CARBON,12)
		var left=-3.653+.148*i
		k.tube(Vector3(left,.783,z),Vector3(left,y,z),r,steel,12)
		for yy in [.894,1.564,2.491,2.964]:k.drum(left,yy,z,r*1.48,.094,TIN,12)
		k.tube(Vector3(left,.841,z),Vector3(left,.841,-2.108),r,steel,12)
	for p in [Vector3(1.288,.973,-2.519),Vector3(-3.653,1.286,-2.634)]:
		k.tube(p,p+Vector3.BACK*.179,.039,BRONZE,13)
		var center=p+Vector3.BACK*.199
		strap(center.x,center.y,center.z,.133,.133,.024,.026,WINE,21,0,TAU)
		for s in 5:
			var n=Vector3(sin(s*TAU/5),cos(s*TAU/5),0.)
			k.beam(center,center+n*.124,.018,WINE)
		k.tube(center-Vector3.BACK*.03,center+Vector3.BACK*.041,.033,COPPER,12)
	meter(Vector3(1.292,2.1,-2.489),.178)
	k.tube(Vector3(1.292,2.1,-2.688),Vector3(1.292,2.1,-2.549),.069,BRONZE,14)
	for y in [1.514,2.1]:
		k.drum(1.289,y,-2.585,.061,.131,CARBON,14)
		for dy in [-.058,.058]:k.drum(1.289,y+dy,-2.585,.067,.013,BRONZE,13)
	# The narrower meter line enters the stove at its right upper tapping.
	tubing([Vector3(1.292,1.513,-2.596),Vector3(1.292,1.513,-2.079),Vector3(1.278,1.513,-1.983),Vector3(1.221,1.514,-1.928),Vector3(1.13,1.515,-1.925),Vector3(.958,1.515,-1.925)],.034,COPPER,12)

func meter(pos:Vector3,r:float):
	k.push(pos)
	k.tube(Vector3(0,0,-.076),Vector3(0,0,.094),r,CARBON,24,r*1.043)
	disc(0,0,.099,r*.959,PAPER,30)
	strap(0,0,.084,r*1.045,r*1.045,.021,.038,COPPER,31,0,TAU)
	for t in 29:
		var angle=-2.234+4.468*t/28.
		flash(sin(angle)*r*.747,cos(angle)*r*.747,.106,.006,.025 if t%4==0 else .014,LETTER if t<24 else INK_RED,-angle)
	line2(Vector2.ZERO,Vector2(-.416*r,.484*r),.113,.01,INK_RED)
	disc(0.,0.,.117,r*.104,BRONZE,14)
	ring_z(.0,.0,.102,r*.85,r*.85,.102,r*.839,r*.839,TIN,44)
	for j in 6:
		var a=(j+.5)*TAU/6.
		screw(r*.98*cos(a),r*.98*sin(a),.123,.0061,TIN)
	lettering("回风",0,-r*.382,.11,.031,LETTER)
	k.pop()

func stove():
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			k.beam(Vector3(x*.281,.063,z*.25),Vector3(x*.217,.348,z*.201),.083,F.IRON)
			k.drum(x*.279,.084,z*.249,.079,.047,F.CAST,8,.067)
	lathe(0.,0.,0.,[
		[.247,.257],[.264,.386],[.282,.413,BRONZE],[.31,.413],[.33,.382],
		[.366,.377],[.391,.416,COPPER],[.408,.412],[.431,.374],
		[.95,.378],[.994,.412],[1.015,.43,COPPER],[1.037,.429],
		[1.052,.395],[1.099,.392],[1.133,.474],[1.181,.473],[1.19,.427],[1.19,.0]
	],CARBON,32)
	for j in range(16):
		var t=.929+j*(TAU-1.86)/15.
		var p=Vector3(.378*sin(t),.686,.378*cos(t))
		k.block(p.x,p.y,p.z,.031,.456,.059,F.CAST,Vector3(0.,t,0.))
		k.block(p.x,.465,p.z,.064,.059,.067,BRONZE,Vector3(0.,t,0.))
		k.block(p.x,.904,p.z,.064,.056,.069,BRONZE,Vector3(0.,t,0.))
	k.drum(0,1.195,0,.412,.026,F.CAST,32)
	k.drum(0,1.201,0,.371,.022,F.IRON,32)
	k.drum(0,1.213,0,.338,.009,BASALT,32)
	tubing([Vector3(.114,1.202,-.149),Vector3(.114,1.604,-.149),Vector3(.082,1.724,-.113),Vector3(-.036,1.832,.011),Vector3(-.533,2.05,.651),Vector3(-.621,2.132,.722),Vector3(-.65,2.246,.75),Vector3(-.65,3.054,.75)],.124,F.IRON,18)
	for xy in [[1.237,.114,-.149],[1.482,.114,-.149],[2.348,-.65,.75],[2.895,-.65,.75]]:
		k.drum(xy[1],xy[0],xy[2],.146,.067,F.CAST,20)
		k.drum(xy[1],xy[0],xy[2],.15,.016,BRONZE,20)
	k.drum(-.65,2.985,.75,.264,.034,F.IRON,24)
	k.drum(-.65,2.95,.75,.173,.063,TIN,18)
	# A shallow shelf receives the still-hot ash pan.
	slab(0,.245,.391,.67,.049,.293,.044,F.IRON)
	k.block(0.,.273,.531,.561,.079,.028,F.CAST)
	knob(0.,.279,.545,.039)
	for j in range(4):
		k.block(-.205+j*.135,.252,.427,.091,.061,.109,F.COAL,Vector3(.17,.123*j,0.))

func firebox():
	soft(0.,.688,.318,.602,.564,.187,.086,F.IRON,5)
	soft(0.,.682,.42,.561,.513,.068,.057,BRONZE,5)
	soft(0.,.682,.456,.529,.484,.023,.044,F.CAST,4)
	soft(0.,.658,.476,.452,.371,.033,.027,PITCH_BLACK)
	for s in [-1.,1.]:
		k.block(s*.216,.645,.502,.036,.341,.051,CARBON)
	for dy in [.523,.856]:
		k.block(-.289,dy,.432,.103,.061,.089,TIN)
		k.drum(-.337,dy,.452,.028,.099,BRONZE,9)
	# Enamelled iron bars against a tessellated bed of incandescent coals.
	panel(0.,.652,.495,.389,.298,grain(HOT,.62))
	for j in range(5):
		for i in range(7):
			var x=(i-3)*.056
			var y=.532+j*.044+k.rng.randf_range(-.013,.011)
			oval(x,y,.501,.047+k.rng.randf_range(.0,.029),.058,.033,grain(HOT,k.rng.randf_range(.43,1.1)) if (j*9+i)%4 else F.COAL,7,5,.55)
	for j in range(-3,4):
		var x=j*.054
		var y=.738+.04*cos(j*4.511)
		tri(Vector3(x-.025,y-.097,.517),Vector3(x+.027,y-.069,.517),Vector3(x+.016,y+.011,.517),grain(HOT,.919))
		k.block(x,.659,.532,.017,.302,.023,CARBON)
	for h in [.491,.822]:
		k.block(0.,h,.524,.479,.038,.032,F.INK)
		for x in [-.193,.193]:screw(x,h,.543,.012,TIN)
	k.drum(.253,.674,.482,.027,.071,BRONZE)
	k.tube(Vector3(.236,.673,.479),Vector3(.353,.673,.564),.019,COPPER,9)
	k.tube(Vector3(.339,.669,.56),Vector3(.441,.672,.581),.033,WALNUT,11,.041)
	for j in range(5):k.block((j-2)*.071,.906,.47,.046,.019,.014,PITCH_BLACK)
	for s in [-1.,1.]:screw(s*.201,.906,.475,.011,GOLD)

func kettle():
	k.push(Vector3(-.094,1.2175,.081),-.483)
	lathe(0,0,0,[[0.,.141],[.036,.17],[.166,.181],[.194,.171],[.253,.105,TIN],[.262,.109],[.268,.079],[.288,.042],[.29,0]],F.CAST,22)
	k.drum(0,.018,0,.169,.022,BRONZE,22)
	k.drum(0,.232,0,.133,.009,COPPER,24)
	k.drum(0,.302,0,.039,.038,WALNUT,13,.048)
	for h in [.054,.063,.169,.174]:
		var r=.17+.011*smoothstep(.036,.166,h)
		k.drum(.0,h,.0,r+.0019,.0031,grain(BRONZE,.628),27)
	k.tube(Vector3(.13,.084,0.),Vector3(.23,.16,.0),.061,TIN,13,.048)
	k.tube(Vector3(.225,.157,0.),Vector3(.296,.261,0.),.049,TIN,14,.036)
	k.tube(Vector3(.293,.255,0.),Vector3(.344,.271,0.),.036,TIN,19,.039,false)
	var lip=Vector3(.344,.271,.0)
	var axis=Vector3(.051,.016,.0).normalized()
	k.tube(lip-.008*axis,lip+.004*axis,.041,BRONZE,21,.04,false)
	k.tube(lip-.015*axis,lip+.001*axis,.034,LETTER,20)
	for s in [-1.,1.]:
		k.tube(Vector3(0.,.144,s*.142),Vector3(0.,.144,s*.19),.044,BRONZE,12)
	var arch=[]
	for i in 21:
		var a=PI*i/20.
		arch.append(Vector3(0.,.145+sin(a)*.302,.186*cos(a)))
	tubing(arch,.014,F.IRON,10)
	tubing(arch.slice(7,14),.025,WALNUT,11)
	k.pop()

func firewood():
	k.push(Vector3(1.758,FLOOR,-1.712))
	slab(0.,.045,0.,.612,.088,.577,.015,WALNUT)
	for sign_x in [-1.,1.]:
		for j in 2:
			k.block(sign_x*.304,.22,j*.397-.198,.036,.377,.041,CARBON)
		k.block(sign_x*.304,.416,0.,.046,.043,.474,BRONZE)
		# The two top outside logs can roll sideways. A lip on the iron
		# cradle takes their weight from below and keeps them in the stack.
		k.block(sign_x*.28,.413,.0,.09,.035,.471,CARBON)
		k.block(sign_x*.266,.45,.0,.026,.056,.458,BRONZE)
		for dz in [-.198,.198]:
			k.tube(Vector3(sign_x*.272,.418,dz),Vector3(sign_x*.333,.418,dz),.014,TIN,8)
	for row in range(3):
		for i in range(3-row%2):
			var x=.181*(i-1.+.5*(row%2))
			var y=.175+.15*row
			var z=.208+.056*sin(i*4.19+row)
			wood_round(x,y,z,i+row*3)
	k.pop()

func wood_round(x:float,y:float,z:float,id:int):
	# Bark ridges and a non-concentric end-grain pattern vary per billet.
	var radius=.089+.0019*cos(id*7.72)
	var heart=Vector3(x+.014*cos(.61*id),y+.013*sin(id*.863),z+.00014)
	var prev=[]
	for i in 25:
		var t=TAU*i/24.
		var d=Vector3(cos(t),sin(t),.0)
		var split=.0022*cos(5.*t+id)+.0023*sin(7.*t+1.174*id)
		var front=Vector3(x,y,z)+d*(radius+split)
		var rear=Vector3(x+.003,y,-.263)+d*(radius+.004*sin(4.*t+id))
		var ray=.721+.032*sin(id*3.17)+.023*cos(t*6.+id)
		var inner=.388+.051*cos(id*5.39)+.014*cos(t*3.+id)
		var next=[rear,front,front-d*.006,heart.lerp(front,ray),heart.lerp(front,ray-.019),heart.lerp(front,inner),heart.lerp(front,inner-.019)]
		if i:
			for j in 6:
				var shade=grain(WALNUT,.774+.315*cos(4.38*i+id)) if j==0 else grain(OAK,1.028+.07*sin(3.7*i+id))
				if j==1:shade=grain(WALNUT,.887)
				elif j in [3,5]:shade=grain(CEDAR,1.121)
				quad(prev[j],next[j],next[j+1],prev[j+1],shade)
			tri(heart,prev[-1],next[-1],grain(OAK,1.018))
			tri(Vector3(x+.003,y,-.263),next[0],prev[0],grain(OAK,.817))
		prev=next
	for j in range(1+id%3):
		var a=id*1.021+j*1.982
		var d=Vector2(cos(a),sin(a))
		var base=Vector2(heart.x,heart.y)
		line2(base+d*.013,base+d*(.068-.006*j),z+.00059,.00141,grain(WALNUT,.814))
		line2(base+d*.031,base+d*.047+d.orthogonal()*.012,z+.00061,.00098,grain(WALNUT,.915))

func radiator():
	k.push(Vector3(-3.727,.606,-.012),PI*.5)
	for j in range(12):
		var x=(j-5.5)*.114
		soft(x,.219,0.,.079,.462,.209,.039,grain(TIN,.91+.034*(j%3)),2)
		k.block(x,.219,.104,.029,.337,.012,RIM)
	for y in [.03,.419]:horizontal_pipe(Vector3(-.864,y,0.),Vector3(.864,y,0.),.041,BRONZE)
	for x in [-.521,.521]:k.block(x,-.031,0.,.059,.238,.149,F.CAST)
	horizontal_pipe(Vector3(.859,.421,0.),Vector3(1.793,.421,0.),.033,COPPER)
	horizontal_pipe(Vector3(.859,.03,0.),Vector3(1.769,.03,0.),.033,BRONZE)
	for y in [.03,.419]:
		k.tube(Vector3(-.872,y,.0),Vector3(-.913,y,.0),.036,COPPER,8,.028)
		k.tube(Vector3(-.905,y,.0),Vector3(-.921,y,.0),.022,F.IRON,6)
	k.pop()
	# Both elbows reach the staggered supply and return taps on the riser.
	tubing([Vector3(-3.727,1.027,-1.805),Vector3(-3.727,1.027,-1.892),Vector3(-3.715,1.006,-1.936),Vector3(-3.664,.875,-2.026),Vector3(-3.653,.846,-2.074),Vector3(-3.653,.841,-2.143)],.033,COPPER,12)
	tubing([Vector3(-3.727,.636,-1.781),Vector3(-3.727,.636,-1.85),Vector3(-3.706,.656,-1.896),Vector3(-3.54,.809,-2.036),Vector3(-3.506,.84,-2.089),Vector3(-3.505,.841,-2.143)],.033,BRONZE,12)
	for x in [-3.653,-3.505]:
		k.tube(Vector3(x,.841,-2.089),Vector3(x,.841,-2.168),.052,F.CAST,14)
