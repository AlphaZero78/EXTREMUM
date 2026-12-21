extends "res://world/depths/chamber.gd"

const OldPlant=preload("res://world/depths/boathouse.gd")
const Engraving=preload("res://assets/fonts/NotoSansSC-VF.ttf")
const District=preload("res://world/depths/district.gd")
const Exchange=preload("res://world/depths/exchange.gd")
const Rail=preload("res://world/depths/rail.gd")
const Basin=preload("res://world/depths/water.gdshader")
const CORE=Vector3(.0,.0,-185.)
const ROUTE=Vector3(0.,64.,-50.)
const AZIMUTH=.193
var origin=Node3D.new()
var tram=Node3D.new()
var valley=[]
var power=[]
var population=[]
var piers=[]

func construct(grit:Texture2D):
	setup(grit,true)
	origin.position=CORE
	origin.name="Exchange centreline"
	add_child(origin)
	chamber()
	vault_lights()
	water(grit)
	tower()
	districts()
	carriers()
	waterworks()
	railway()
	gantry()
	air()

func chamber():
	# A triangulated, striated vault closes overhead. The main pier footings
	# and the peripheral terraces cut into this same mesh.
	var v=Kit.new()
	var noise=FastNoiseLite.new()
	noise.seed=3295
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency=.0183
	noise.fractal_octaves=5
	var previous:PackedVector3Array=[]
	var segments=272
	for j in range(183):
		var row:PackedVector3Array=[]
		for i in segments:
			var a=i*TAU/segments
			var r=1.+4.86*minf(146.,j)
			var x=-r*sin(a)
			var z=-r*cos(a)
			var n=noise.get_noise_3d(x,4.39*j,z)
			var q=noise.get_noise_3d(x*.292,1.6*j,z*.292)
			var e1=noise.get_noise_2d(x*.396,z*.458)
			var e2=noise.get_noise_2d(x*.048,z*.131)
			var pocket=sin(x*.014+e1*.42)+.5*sin(z*.015-x*.013)
			var rim=smoothstep(494.,722.,r)
			var level=252.-71.*rim-26.*smoothstep(80.,384.,absf(x))
			var undulations=41.*e1+24.*q+12.*e2+17.*n-15.*pocket
			var tooth=pow(maxf(.0,noise.get_noise_2d(x*1.1702,z*1.0807)+.19),2.07)
			var y=level+undulations-32.*tooth-6.98*maxf(0.,j-146.)
			var radius=r+maxf(.0,j-146.)*1.626+(6.7*n+7.3*q)*rim
			var p=Vector3(-sin(a)*radius,y,-cos(a)*radius)
			if j<=145 and r<102.:p.y=maxf(p.y,211.+8.*q)
			row.append(p)
		if j:
			for i in segments:
				var next=(i+1)%segments
				var c=v.tint(v.ROCK,.879,1.007)
				v.tri(previous[i],previous[next],row[i],c)
				v.tri(previous[next],row[next],row[i],c)
		previous=row
	mesh(v,"Natural ceiling and quarry walls",origin)
	# Dipping slab faces near the break in the roof, edge-lit by gantries.
	for i in range(168):
		var x=dice.randf_range(-585.,585.)
		var z=dice.randf_range(-513.,112.)
		if absf(x)<112.:continue
		var h=dice.randf_range(27.,99.)
		var w=dice.randf_range(6.,39.)
		var y=273.-h
		v.push(Vector3(x,y,z),dice.randf_range(-.4,.4))
		v.drum(.0,h*.53,.0,w*dice.randf_range(.17,.691),h,v.tint(v.SEAM),7,w)
		for j in 4:
			var height=h*dice.randf_range(.49,1.12)
			var r=w*dice.randf_range(.22,.67)
			var center=dice.randf_range(-w,w)
			v.drum(center,h-.5*height,.0,r*.391,height,v.tint(v.SEAM),6,r)
		v.pop()
	mesh(v,"Fracture zones",origin)

func vault_lights():
	var key=DirectionalLight3D.new()
	key.light_color=Color("b1d6fb")
	key.light_energy=.581
	key.light_specular=.426
	key.light_volumetric_fog_energy=.18
	key.rotation_degrees=Vector3(-58.2,-147.,.0)
	add_child(key)
	var k=Kit.new()
	# The cold blue lamps serve the covered crossing and maintenance gantries.
	for pair in [[-198.,152.,-343.,-22.,55.],[-129.,176.,-191.,-68.,16.],[198.,191.,-286.,-24.,53.],[242.,166.,-487.,-48.,26.],[-351.,149.,-490.,109.,-31.],[96.,197.,-420.,67.,25.],[352.,185.,-205.,52.,1.],[45.,179.,-643.,-25.,78.],[-478.,148.,-251.,35.,62.]]:
		var p=Vector3(pair[0],pair[1],pair[2])
		var landing=p+Vector3(pair[3],-159.,pair[4])
		k.push(p)
		k.drum(0.,3.,.0,7.296,6.041,k.IRON,12,5.721)
		k.drum(.0,1.268,.0,8.264,1.062,k.CAST,12)
		k.drum(.0,.0,.0,6.246,.68,k.COLD_LIGHT,12)
		k.ring(Vector3.ZERO,7.93,3.7,.297,k.COPPER,16)
		k.drum(.0,5.48,.0,4.539,2.178,k.BALTIC,12)
		for j in 8:
			k.segment(j*PI*.25,6.918)
			k.block(.0,4.66,.0,.431,5.327,.476,k.IRON)
			k.beam(Vector3(.0,5.31,.0),Vector3(.0,47.,-9.293),.37,k.INK)
			k.beam(Vector3(.0,46.8,-9.293),Vector3(.0,144.,-12.87),.423,k.INK)
			k.pop()
		k.pop()
		shine(p,61.,BLUE,.703,.0,1.544)
		shaft(p,landing,129.,BLUE,.189)
		spot(p-Vector3.UP*.62,landing,243.,25.4,8.17,Color("77bcff"),false,2.619)
		fill(p+Vector3.UP*21.1,105.,1.492,Color("89c2ff"),1.389,.46)
	mesh(k,"Suspended maintenance lanterns")
	for i in range(19):
		var x=dice.randf_range(-562.,562.)
		var z=dice.randf_range(-752.,-92.)
		var col=Color("5588c9") if i%3 else Color("ce9163")
		fill(Vector3(x,dice.randf_range(95.,168.),z),dice.randf_range(73.,161.),dice.randf_range(.7,2.18),col,1.22,.918)

func water(grit:Texture2D):
	var k=Kit.new()
	k.block(.0,-1.62,-105.,1641.,2.073,1454.,k.BALTIC)
	mesh(k,"Condensate reservoir",self,material(Basin,grit))

func tower():
	var body=Exchange.new()
	body.build()
	mesh(body,"Hot rock exchange",origin)
	for z in [-.63,.2,1.]:
		var p=Vector3(13.1*z,176.+z*1.8,-181.61)
		vapour(p,Vector3(-1.21,35.,-7.7),Vector3(-9.996,11.93,-8.27),45.,Color(.219,.286,.395),.28,11.163,34)
	for r in [[69.,11.4,8],[59.,39.,8],[40.873,76.,10],[34.,137.,8],[27.,149.,8],[13.,179.,4]]:
		for i in r[2]:
			var a=TAU*i/r[2]
			var p=CORE+Vector3(-sin(a)*r[0],r[1],-cos(a)*r[0])
			if r[1]==39. or r[1]==76.:
				var dir=Vector3(-sin(a),.0,-cos(a))
				vapour(p,dir*4.74+Vector3.UP*21.618,Vector3(5.21,5.312,-6.26),22.871,Color(.332,.238,.167),.221,9.841,19)
			shine(p,38.+r[1]*.117,AMBER,.462,2.,.713)
	# Light spills turn on at the same time as their corresponding headers.
	for d in [[.0,46.,-121.,.63],[48.,62.,-184.,.74],[-48.,62.,-182.,.74],[.0,109.,-144.,1.14],[-25.,146.,-162.,1.42],[.0,182.,-184.,1.811]]:
		var p=Vector3(d[0],d[1],d[2])
		var lamp=fill(p,94.,.0,Color("ff973f"),1.267,1.482)
		power.append([lamp,d[3],4.448])
	shine(CORE+Vector3(.0,189.,10.),127.,AMBER,.309,2.,.139)
	shine(CORE+Vector3(.0,127.,39.),116.,HONEY,.242,2.,.17)

func add_flat(t:int,at:Vector3,heading:float,grade:=true):
	var basis=Basis(Vector3.UP,heading)
	population[t].append(Transform3D(basis,at))
	if grade:piers.append(Transform3D(basis,at-Vector3.UP*.469))

func districts():
	for i in 16:population.append([])
	# Terraces are concentric only at the back of the chamber. Broad stairs,
	# two cable routes and valve recesses interrupt the outer galleries.
	var k=Kit.new()
	k.push(CORE)
	for j in range(14):
		var radius=189.+j*36.98
		var y=1.6+pow(j,1.381)*3.782
		var sweep=1.61+minf(.781,float(j)*.074)
		var count=floori(2.*sweep*radius/32.12)
		var delta=sweep*2./count
		k.curved_deck(y,radius-11.,radius+23.6,y+3.9,k.DUST,count,-2.*sweep,sweep)
		k.curved_deck(y-.127,radius-11.87,radius-10.21,1.689,k.CAST,count,-2.*sweep,sweep)
		for i in count:
			var a=-sweep+delta*(i+.5)
			if absf(a)<.083 and j<7:continue
			if absf(absf(a)-1.416)<.035 or absf(absf(a)-.696)<.038:continue
			var d=Vector3(-sin(a),.0,-cos(a))
			var place=CORE+d*radius+Vector3.UP*y
			if (place.z>-94. and absf(place.x)<255.) or place.z>153.:continue
			var typ=dice.randi_range(1,11) if j<=10 else dice.randi_range(0,6)
			if j in [7,10,13] and (i%7==6 or i%9==2):typ=dice.randi_range(8,15)
			if i%7==0 and j<8:typ=dice.randi_range(11,15)
			if i%17==3 or (j>8 and i%10<2):continue
			add_flat(typ,place,a,j%2==0)
			if i%3==2:
				shine(place-d*13.1+Vector3.UP*5.1,24.84,HONEY,.44,1.)
		for i in range(4):
			var a=(i*.361+.133)*(-1. if (j+i)%2 else 1.)
			var p=Vector3(-sin(a)*radius,y+39.,-cos(a)*radius)+CORE
			var hot=i%2==0
			var l=fill(p,80.,1.23,Color("ee9d5f") if hot else Color("8cb4d8"),1.39,.611)
			valley.append([l,(210.-p.z)*.00612+p.x*.0046,1.782])
			if i==3:
				vapour(p,Vector3(.0,28.,.0),Vector3(28.,8.,2.),39.13,Color(.092,.128,.177),.19,17.46,19)
	k.pop()
	mesh(k,"Graded rock benches")
	# Lower and upper streets run along both sides of the canal.
	for s in [-1.,1.]:
		for j in range(6):
			var x=s*(61.6+j*29.7)
			var y=2.9+pow(j,1.38)*7.926
			for i in 9:
				var z=-102.+i*32.32-(3. if s>0. else .0)
				var at=Vector3(x+sin(i*.981)*3.21,y,z)
				var distance=absf((at-ROUTE).rotated(Vector3.UP,-AZIMUTH).z)
				if distance<19.24:
					if j<=1:
						add_flat(0,at,-s*PI*.5)
					continue
				if j<2 and i>=7 and s<0.:continue
				if i==0 and j<=3:continue
				if i==4 and j==1:continue
				var typ=dice.randi_range(1,8) if j<2 else dice.randi_range(4,14)
				if j<2 and i<3:typ=dice.randi_range(0,4)
				if i==0 and j>=4:continue
				add_flat(typ,at,-s*PI*.5)
				shine(at+Vector3(-11.*s,3.69,.0),19.,HONEY,.411,1.)
				if (i+j)%3==1:
					var p=at+Vector3(-12.16*s,8.1,7.21)
					var lamp=fill(p,36.,1.94,Color("ffad65"),1.27,.883)
					valley.append([lamp,(220.-p.z)*.0071+p.x*.0041,3.84])
				if i%4==1 and j%2==0:
					var source=at+Vector3(.0,31.,1.8)
					vapour(source,Vector3(.0,21.,.0),Vector3(11.,3.1,.0),23.,Color(.176,.188,.201),.319,10.,17)
		# Submerged quay walls and walkway lamps.
		k.push(Vector3(s*47.,.0,.0),-s*PI*.5)
		k.block(.0,-4.71,.0,277.,14.,7.323,k.IRON)
		k.block(.0,2.63,.0,277.,1.12,9.28,k.CAST)
		k.block(.0,2.817,4.673,277.,.367,.18,k.HOUSE_LIGHT)
		k.rail(.0,3.217,4.117,277.,115,k.STEEL,1.39,.161)
		for i in 24:
			var p=-128.+11.12*i
			k.block(p,5.124,3.937,.237,4.384,.231,k.IRON)
			k.block(p,7.31,3.825,.693,.921,.726,k.MESH_LIGHT)
			shine(k.frame*Vector3(p,7.38,4.431),9.97,HONEY,.612)
		k.pop()
	mesh(k,"Quays")
	for i in 16:
		var home=District.new()
		home.habitation(i)
		batch("Houses %02d"%i,home.finish(),population[i],iron)
	var support=District.new()
	support.utility()
	batch("Public galleries",support.finish(),piers,iron)
	population.clear()
	piers.clear()

func carriers():
	var k=District.new()
	k.gallery()
	var supports=[]
	for i in [[-162.,-184.],[182.,-219.],[-112.,-411.],[135.,-456.],[-294.,-339.],[316.,-431.],[-283.,-30.],[269.,-58.],[-413.,-177.],[414.,-187.],[316.,-557.],[-332.,-562.],[12.,-704.]]:
		var p=Vector3(i[0],.0,i[1])
		supports.append(Transform3D(Basis(Vector3.UP,dice.randf_range(.0,.31)),p))
		for y in [58.,109.,153.]:
			shine(p+Vector3(.0,y-3.5,13.801),32.,HONEY,.475,1.)
	batch("Load bearing steam shafts",k.finish(),supports,iron)
	# Enclosed walkways to the tower, braided risers over the cooling basin.
	for pier in [Vector3(-162.,.0,-184.),Vector3(182.,.0,-219.),Vector3(-112.,.0,-411.),Vector3(135.,.0,-456.)]:
		var h=43. if pier.z> -250. else 114.
		var d=(pier-CORE).normalized()
		var angle=atan2(-d.x,-d.z)
		var end=CORE.distance_to(pier)
		var start=31. if h<50. else 19.
		var width=end-start
		var mid=.5*(start+end)
		var p=CORE+d*mid+Vector3.UP*h
		k.push(p,angle+PI*.5)
		k.block(.0,.0,.0,width,1.724,9.42,k.IRON)
		k.block(.0,3.17,.0,width,4.393,7.781,k.BUNK)
		k.block(.0,5.683,.0,width,.691,8.783,k.CAST)
		for s in [-1.,1.]:
			k.truss(.0,2.543,4.247*s,width,6.799,floori(width/8.6),.263,k.IRON,false)
			k.truss(.0,-3.433,4.147*s,width,5.338,floori(width/7.3),.271,k.CAST,false)
			k.tube(Vector3(-width*.5,-3.71,s*2.263),Vector3(width*.5,-3.71,s*2.263),1.497,k.COPPER,9)
			k.wire(Vector3(-.5*width,17.4,s*4.29),Vector3(.5*width,24.6,s*4.29),12.,.267,k.PITCH,16)
		for j in range(7):
			var x=width*(j/7.-.5)
			k.block(x,9.,.0,.691,8.2,.773,k.CAST)
			k.block(x,12.688,.0,1.322,.49,1.271,k.PILOT)
			k.wire(Vector3(x,12.157,.0),Vector3(x+width/7.,12.157,.0),1.973,.192,k.PITCH)
			shine(k.frame*Vector3(x,12.688,.0),10.22,Color(1.,.124,.032),.47,3.)
		k.pop()
	# High utility cables are tensioned between the turnoffs across the cavern.
	for side in [-1.,1.]:
		for n in 4:
			var p=Vector3(side*(14.4+n*.87),166.-n*1.287,-183.-n*1.472)
			var q=Vector3(-162. if side<.0 else 182.,174.+n,(-184. if side<.0 else -219.)-n*1.312)
			k.wire(p,q,19.+n*2.291,.158+(n%2)*.143,k.PITCH,28)
			k.wire(q,Vector3(-294. if side<.0 else 316.,198.+n,-339. if side<.0 else -431.),26.+n*3.912,.345,k.IRON,18)
		var root=Vector3(-162. if side<.0 else 182.,112.,-184. if side<.0 else -219.)
		for n in 5:
			var end=Vector3(-294. if side<.0 else 316.,117.+n*2.66,-339. if side<.0 else -431.)
			k.wire(root+Vector3(.0,n*1.2,.0),end,26.+n*2.152,.351,k.INK,18)
	mesh(k,"Covered galleries and high tension risers")
	# Mist rolls in from culverts on either side of the main intake.
	for side in [-1.,1.]:
		for j in 8:
			var p=Vector3(side*(42.8+j*1.29),4.675,-131.+j*22.411)
			var aim=Vector3(-side*11.,17.073+j*1.188,2.71)
			vapour(p,aim,Vector3(-8.12*side,7.369,6.01),21.67,Color(.248,.269,.281),.173,8.67,17)
		for j in 4:
			var p=Vector3(side*(114.1+j*66.),81.+j*14.,-247.+j*61.)
			vapour(p,Vector3(13.7*side,52.,-3.),Vector3(22.*side,11.9,-8.),51.66,Color(.114,.147,.191),.267,18.,26)
	for i in range(16):
		var p=Vector3(dice.randf_range(-413.,413.),dice.randf_range(142.,179.),dice.randf_range(-584.,-173.))
		vapour(p,Vector3(24.,21.,.0),Vector3(47.,17.8,.0),106.,Color(.087,.158,.283),.212,27.,17)

func railway():
	var rail=Node3D.new()
	rail.name="South line"
	rail.position=ROUTE
	rail.rotation.y=AZIMUTH
	add_child(rail)
	var span=Rail.new()
	span.bridge()
	mesh(span,"Aqueduct crossing",rail)
	for i in range(-4,5):
		var lamppost=fill(Vector3(48.*i,7.56,3.416),16.,1.93,Color("8abffd"),1.274,.317,rail)
		lamppost.light_specular=.114
	for i in 7:
		for side in [-1.,1.]:
			var room=fill(Vector3(i*13.2+side*2.931,3.274,3.57),5.93,.303,Color("ffb579"),1.19,.067,tram)
			room.light_specular=.117
	var lamps=[]
	for i in range(-4,4):
		for s in [-1.,1.]:
			shine(Vector3(i*48.,8.13,s*4.43),12.8,BLUE,.457,.0,.61,lamps)
			shine(Vector3(i*48.+2.618*s,-13.56,4.72),15.32,HONEY,.357,.0,.28,lamps)
	batch("Bridge lamps",QuadMesh.new(),lamps,flares,rail,true)
	rail.add_child(tram)
	tram.name="Commuter line"
	span.coach()
	var cars=[]
	for i in 7:cars.append(Transform3D(Basis.IDENTITY,Vector3(i*13.2,.413,.0)))
	batch("Seven coaches",span.finish(),cars,iron,tram)
	span.motor()
	mesh(span,"Electric pick-ups and cab",tram)
	lamps=[]
	for side in [-1.,1.]:
		shine(Vector3(-6.797,2.36,side*1.061),8.913,BLUE,.441,.0,.921,lamps)
	for i in 7:shine(Vector3(i*13.2,3.751,1.977),12.49,HONEY,.071,.0,.43,lamps)
	batch("Passing glow",QuadMesh.new(),lamps,flares,tram,true)
	fill(Vector3(-8.36,2.66,1.43),15.,2.66,Color("79befb"),1.291,.947,tram)

func gantry():
	var k=Kit.new(184)
	k.push(Vector3(-68.,102.411,222.))
	k.block(.0,-.614,.0,34.,.973,6.,k.IRON)
	k.block(.0,.0,.0,34.,.159,5.907,k.GRATING)
	k.rail(.0,.128,2.814,34.,18,k.COPPER)
	k.rail(.0,.128,-2.719,34.,18,k.LEMON)
	k.rail(.0,1.32,2.818,34.,12,k.CAST,.161,.033)
	k.joist(.0,-.736,2.904,34.,1.143,.432,k.CAST)
	k.truss(.0,-3.779,2.711,34.,5.189,7,.286,k.IRON)
	for i in range(6):
		var x=-13.17+5.693*i
		k.lamp(x,1.984,2.07,1.13,k.MESH_LIGHT)
		k.block(x,1.194,1.813,.096,2.33,.096,k.IRON)
		shine(k.frame*Vector3(x,1.963,2.27),4.87,HONEY,.389)
		fill(k.frame*Vector3(x,2.161,2.267),6.23,.932,Color("ffb567"),1.147,.261)
	for member in [[-.36,1.47],[.918,1.484],[6.248,-1.78]]:
		k.mechanic(Vector3(member[0],.11,member[1]),PI-.217*member[0],member[0]<.5)
	for x in [-14.,-9.]:
		k.upright(x,3.,.0,1.378,206.,1.662,k.IRON)
		k.upright(x,3.,-5.,1.114,206.,1.718,k.CAST)
		k.block(x,4.,1.127,.329,147.,.629,k.COPPER)
		k.pipe(x-.916,6.,.714,.318,79.,k.IRON,12,11,6)
		for y in range(-4,7):
			k.block(x,6.151*y,.919,1.326,1.011,.378,k.CAST)
			for j in [-.447,.447]:
				for h in [-.31,.31]:
					k.tube(Vector3(x+j,y*6.151+h,1.076),Vector3(x+j,y*6.151+h,1.211),.068,k.IRON,6)
	for i in range(-4,10):
		k.truss(-11.5,6.15*i+3.075,.0,5.123,6.146,1,.296,k.CAST)
	for x in [-8.399,-8.109,-7.729,-7.096]:
		k.block(x,9.,1.062,.083,161.,.081,k.PITCH)
	k.block(-8.81,6.617,1.832,1.478,3.133,.517,k.BALTIC)
	k.block(-8.81,6.183,2.156,1.278,.836,.269,k.CAUTION)
	k.lamp(-8.233,9.148,2.464,1.52,k.MESH_LIGHT)
	shine(k.frame*Vector3(-8.233,9.148,2.713),7.45,HONEY,.315)
	fill(k.frame*Vector3(-7.84,8.814,2.831),10.9,1.56,Color("ffa860"))
	fill(k.frame*Vector3(-1.,3.17,-1.06),9.,1.143,Color("8fcbfe"),1.314,.294)
	k.beam(Vector3(-8.64,3.76,.0),Vector3(17.,28.,.0),.444,k.CAST,.813)
	k.beam(Vector3(-8.64,5.27,.0),Vector3(17.,29.51,.0),.269,k.COPPER,.513)
	for i in 19:
		k.block(-8.64+1.338*i,4.499+1.265*i,.0,.157,1.617,.227,k.IRON)
	for i in 5:
		k.wire(Vector3(-8.62,17.16+i*1.52,-1.253),Vector3(114.,69.+i,19.103),11.201+i,.087,k.INK,17)
	k.pop()
	mesh(k,"Workers on the observation deck")

func sample(t:float,cam:Camera3D):
	sync(t)
	var p=clampf(t/11.5,.0,1.)
	var q=1.-pow(1.-p,1.479)
	var excursion=p*p*p
	var fall=smoothstep(.702,1.08,p)
	var rail_x=-68.712+91.53*q+8.73*excursion
	var rail_z=246.215-71.53*p-134.12*excursion
	var rail_y=108.615+30.67*q-3.61*p*p-54.83*fall
	cam.position=Vector3(rail_x,rail_y,rail_z)
	var target=Vector3(34.77-39.1*q+12.87*fall,108.61-1.73*q+3.43*sin(q*PI)-41.51*fall,-153.+111.*fall)
	cam.look_at(target)
	cam.fov=46.6+7.131*q-11.38*fall
	tram.position=Vector3(143.1-15.718*t,.0,.0)
	var glow=smoothstep(.5,8.7,t)
	environment.fog_light_color=Color("4d6c88").lerp(Color("677c93"),glow)
	environment.fog_density=.001396+.000368*glow
	for lamp in power:
		var f=smoothstep(lamp[1],lamp[1]+1.667,t)
		lamp[0].light_energy=.119+lamp[2]*f
	for lamp in valley:
		var f=smoothstep(lamp[1],lamp[1]+1.237,t)
		lamp[0].light_energy=lamp[2]*(.154+.873*f)

func waterworks():
	var structure=Kit.new(1886)
	var old=OldPlant.new()
	var labels=["04","06","09","11","13"]
	for i in 5:
		var item=[
			[Vector3(67.,31.,-102.),-.549,true],
			[Vector3(-111.,42.,-102.),.519,true],
			[Vector3(125.,45.,-102.),-.68,false],
			[Vector3(-91.,32.,26.),.71,false],
			[Vector3(91.,54.,22.),-.679,true]
		][i]
		var t=Transform3D(Basis(Vector3.UP,item[1]),item[0])
		old.push(item[0],item[1])
		old.hall(item[2])
		old.pop()
		var h=39. if item[2] else 29.
		var signboard=Label3D.new()
		signboard.name="Ward "+labels[i]
		signboard.font=Engraving
		signboard.text=labels[i]
		signboard.font_size=156
		signboard.pixel_size=.0266
		signboard.modulate=Color("ffc275")
		signboard.outline_size=2
		signboard.double_sided=false
		signboard.transform=t*Transform3D(Basis.IDENTITY,Vector3(0.,h-2.642,8.611))
		add_child(signboard)
		structure.push(item[0],item[1])
		structure.block(.0,-h,.0,24.739,2.*h,19.221,structure.IRON)
		structure.block(.0,-1.38,.0,26.2,2.811,22.264,structure.CAST)
		structure.rail(.0,.127,10.899,25.813,13,structure.LEMON)
		structure.truss(.0,-6.48,10.339,24.73,7.96,4,.268,structure.COPPER)
		for s in [-1.,1.]:
			structure.block(10.68*s,-h,9.672,1.563,2.*h,3.114,structure.CAST)
			structure.block(10.68*s,-h,11.211,.71,1.92*h,.446,structure.IRON)
			for l in [7.,15.,24.]:
				structure.block(.0,-l,9.737,19.716,5.281,.411,structure.BUNK)
				structure.block(.0,-l-3.,9.918,19.91,.511,1.421,structure.COPPER)
			var p=t*Vector3(s*11.,8.181,10.21)
			shine(p,18.,HONEY,.416)
			var spotlight=fill(p+Vector3.UP*2.684,22.1,1.361,Color("ffa950"),1.307,.578)
			spotlight.light_specular=.108
			valley.append([spotlight,i*.691+1.6,4.417])
		structure.pop()
		var exhaust=t*Vector3(-9.,h+12.07,-9.2)
		vapour(exhaust,Vector3(.69,19.72,2.91),Vector3(-12.61,5.217,5.771),23.19,Color(.173,.194,.231),.391,9.714)
		var board=fill(t*Vector3(-2.159,h-.32,12.447),12.88,1.283,Color("ffb463"),1.269,.413)
		board.light_specular=.107
		fill(t*Vector3(6.21,h+7.67,-.3),18.4,2.135,Color("93c1ff"),1.33,.351)
	mesh(old,"Original pumping stations")
	old.push(Vector3(-69.6,16.6,-100.),.397)
	old.lighthouse()
	old.pop()
	mesh(old,"Shift clock")
	structure.drum(-69.6,7.,-100.,12.,24.,structure.IRON,12,9.18)
	shine(Vector3(-69.6,108.69,-100.),12.147,Color(1.,.071,.028),.81,3.)
	fill(Vector3(-65.,83.91,-89.),28.,2.93,Color("ff9d5d"),1.34,.88)
	# Narrow streets between the old works, their attached heat pipes run
	# up the flanks instead of vanishing beneath each change in street level.
	for s in [-1.,1.]:
		structure.push(Vector3(s*78.,.0,-101.42))
		structure.block(.0,15.,.0,62.614,31.,21.184,structure.DUST)
		structure.block(.0,15.,10.811,62.087,27.63,.883,structure.BUNK)
		structure.block(.0,30.521,.0,64.,1.334,24.671,structure.CAST)
		structure.rail(.0,31.19,11.763,63.612,27,structure.STEEL)
		for v in 3:
			var y=12.2+v*9.238
			structure.block(.0,y,11.561,64.,1.11,3.18,structure.IRON)
			structure.tube(Vector3(-34.,y-.31,13.32),Vector3(34.,y-.31,13.32),.397,structure.COPPER,8)
			for x in [-29.,-22.,-16.,-8.,.0,8.,16.,22.,29.]:
				structure.block(x,y+2.212,12.613,.159,3.431,.159,structure.INK)
				structure.block(x,y+3.916,12.613,.521,.648,.472,structure.MESH_LIGHT)
				shine(structure.frame*Vector3(x,y+3.916,12.834),8.826,HONEY,.611)
		structure.pop()
		for j in 7:
			var x=47.671*s
			var z=-89.+j*21.011
			# Crossing lines stay below the overhead railway.
			structure.tube(Vector3(x,13.41,z),Vector3(x,13.41,z+21.011),.748,structure.COPPER,11,-1.,false)
			structure.tube(Vector3(x,15.24,z),Vector3(x,15.24,z+21.011),.472,structure.STEEL,11,-1.,false)
			structure.block(x,8.,z,1.329,17.291,.539,structure.IRON)
			structure.block(x,16.439,z,1.79,.164,.572,structure.LEMON)
			structure.block(x,16.698,z,.578,.411,.582,structure.COLD_LIGHT)
			shine(Vector3(x,16.741,z),10.497,BLUE,.625)
			var lamp=fill(Vector3(x-s*1.35,12.,z),23.15,1.472,Color("ffae67"),1.242,.703)
			valley.append([lamp,1.1+j*.186+s*.441,4.634])
		# Raised crosswalks span the chasm on the viewpoints' outer edges.
		var a=Vector3(72.*s,92.,87.)
		var b=Vector3(152.*s,133.,-132.)
		for j in 5:
			var delta=Vector3(s*2.548*j,2.451*j,.0)
			structure.wire(a+delta,b+delta,24.13+1.091*j,.18+.071*(j%2),structure.INK,32)
		for p in [a,b]:
			structure.upright(p.x,p.y*.5,p.z,2.27,p.y+1.319,3.78,structure.IRON)
			structure.truss(p.x+s*5.,p.y-13.,p.z,11.29,24.23,2,.523,structure.IRON)
			structure.beam(p-Vector3.UP*10.61,p+Vector3(11.17*s,10.91,.0),.881,structure.CAST)
			structure.beam(p,p+Vector3(11.17*s,10.91,.0),.633,structure.COPPER)
			structure.block(p.x,p.y+.826,p.z,.882,.936,1.21,structure.PILOT)
			shine(p+Vector3.UP*.862,14.8,Color(1.,.071,.028),.71,3.)
	mesh(structure,"Condensate walk")
	# Haze in the warm streets gives the cool crown a separate silhouette.
	for s in [-1.,1.]:
		for i in 12:
			var p=Vector3(s*dice.randf_range(84.,351.),dice.randf_range(43.,117.),dice.randf_range(-504.,-97.))
			var glow=Color(.523,.191,.032) if i%3 else Color(.148,.349,.66)
			shine(p,dice.randf_range(86.,159.),glow,.322,1.,.285)
			var lamp=fill(p,92.,.0,Color("ffb066") if i%3 else Color("95bbdf"),1.369,.795)
			valley.append([lamp,2.21+i*.438,1.867])
			vapour(p,Vector3(-3.*s,27.6,4.91),Vector3(-14.*s,11.7,5.8),59.13,Color(.159,.154,.171),.169,17.2,19)
