extends "res://world/depths/chamber.gd"
## The camera descends in the inspection bay. The occupied cage on the
## neighbouring wire crosses our line of sight on its way back to the surface.

const DROP=177.
const GAP=9.45
const OFFSET=Vector3(-5.76,.0,-3.49)
const RAIL=Vector3(8.97,.0,-.97)
var lift=Node3D.new()

func construct(grit:Texture2D):
	setup(grit,false)
	bore()
	inspection_decks()
	pipes()
	guides()
	carriage()
	condenser()
	air()

func bore():
	var k=Kit.new(667)
	var stone=FastNoiseLite.new()
	stone.seed=2247
	stone.noise_type=FastNoiseLite.TYPE_SIMPLEX
	stone.frequency=.233
	stone.fractal_octaves=6
	var last:PackedVector3Array=[]
	var segments=183
	for j in 172:
		var h=5.7-1.137*j
		var row:PackedVector3Array=[]
		for i in segments:
			var a=i*TAU/segments
			var d=Vector3(-sin(a),0.,-cos(a))
			var n=stone.get_noise_3d(d.x*21.,h*1.82,d.z*21.)
			var bed=stone.get_noise_3d(d.x*7.,h*.47,d.z*7.)
			var q=22.4+1.96*n+1.01*bed+.34*sin(a*6.+h)
			var p=d*maxf(20.48,q)+Vector3.UP*(h+n*.3)
			row.append(p)
		if j:
			for i in segments:
				var n=(i+1)%segments
				var c=k.tint(k.ROCK,.906,1.059)
				k.tri(last[i],last[n],row[n],c)
				k.tri(last[i],row[n],row[i],c)
		last=row
	mesh(k,"Cut basalt")

func inspection_decks():
	var k=Kit.new()
	k.curved_deck(0.,14.16,20.82,.638,k.IRON,48)
	k.curved_deck(.056,14.32,18.99,.078,k.GRATING,48)
	k.curved_deck(-.082,14.09,14.21,.169,k.LEMON,48)
	k.curved_deck(-.512,14.044,14.38,.213,k.CAST,48)
	k.curved_deck(-1.12,14.29,14.76,.13,k.ENAMEL,48)
	k.curved_deck(-1.41,14.33,14.72,.211,k.IRON,48)
	for i in 24:
		var a=i*TAU/24.
		k.segment(a,14.192)
		k.rail(.0,.022,.0,3.765,2,k.STEEL)
		k.block(.0,-.306,.0,.59,.59,.195,k.PITCH)
		k.block(.0,-.32,.123,.438,.41,.092,k.ENAMEL)
		k.beam(Vector3(.0,-.59,-.44),Vector3(.0,-3.11,-4.52),.213,k.CAST,.14)
		k.beam(Vector3(.0,-.59,-.49),Vector3(-1.747,-1.46,-.58),.113,k.IRON)
		k.beam(Vector3(.0,-.59,-.49),Vector3(1.747,-1.46,-.58),.113,k.IRON)
		k.block(.0,-.828,-2.951,.178,.541,5.404,k.IRON)
		if i%2==0:
			k.block(.0,1.819,-.43,.082,3.592,.082,k.IRON)
			k.block(.0,3.596,-.01,.064,.076,.919,k.CAST)
			k.lamp(.0,3.096,.408,1.91,k.COLD_LIGHT if i%6==0 else k.MESH_LIGHT)
			k.block(.0,2.35,-.46,1.36,.64,.107,k.CAUTION)
		if i%3==0:
			k.truss(0.,2.98,-6.223,5.165,5.861,1,.131,k.IRON)
			k.block(0.,1.876,-2.12,1.63,3.66,.693,k.BALTIC)
			k.block(0.,1.944,-1.72,1.31,3.137,.11,k.PITCH)
			k.rail(0.,1.628,-1.641,1.039,3,k.COPPER,1.3)
			k.wheel(.0,1.341,-1.462,.316)
		k.pop()
	var ring=k.finish()
	var levels=[]
	for j in 18:
		var h=-GAP*j
		var turn=(j%4)*TAU/24.
		levels.append(Transform3D(Basis(Vector3.UP,turn),Vector3(0.,h,.0)))
		for i in 12:
			var a=i*TAU/12.+turn
			var pos=Vector3(-sin(a)*13.784,h+3.096,-cos(a)*13.784)
			var clr=BLUE if i%3==0 else HONEY
			shine(pos,5.81,clr,.84)
			if i%4==0:
				var light_color=Color("9fd9ff") if i%3==0 else Color("ffb260")
				fill(pos-Vector3.UP*.53,10.27,9.16,light_color,1.268,1.39)
				shaft(pos,pos+Vector3.DOWN*5.51,4.017,clr,.227)
		if j%3==1:
			var light=Vector3(8.76,h+5.64,-8.13)
			spot(light,Vector3(.0,h-8.43,-.75),31.,34.,33.,Color("86c7ff"),false,2.144)
			shine(light,7.6,BLUE,.769)
			shaft(light,Vector3(-6.,h-14.,1.83),10.6,BLUE,.35)
	batch("Inspection balconies",ring,levels,iron)
	# Stairs, projecting access bridges and crews interrupt the repetition of the shaft.
	var c=Kit.new(5780)
	for j in range(1,17):
		var h=-GAP*j
		var phi=-.344+j*.633
		c.segment(phi,15.229,h)
		for i in 49:
			var zz=-2.71 if i>=25 else -.694
			var xx=-4.403+.355*(i if i<25 else 48-i)
			var yy=(i+1)*GAP/49.
			c.block(xx,yy,zz,.367,.093,1.762,c.GRATING)
			if i%4==0:c.block(xx,yy+.526,zz+.826,.042,1.057,.042,c.IRON)
		c.block(4.818,GAP*.5,-1.79,1.847,.222,3.69,c.CAST)
		for s in [-.736,.736]:
			c.beam(Vector3(-4.53,-.069,-.694+s),Vector3(4.426,GAP*.5,-.694+s),.168,c.IRON)
			c.beam(Vector3(-4.53,GAP,-2.71+s),Vector3(4.426,GAP*.5,-2.71+s),.168,c.IRON)
		for p in [.58,1.09]:
			c.beam(Vector3(-4.51,p,.132),Vector3(4.469,GAP*.5+p,.132),.046,c.LEMON)
			c.beam(Vector3(-4.51,GAP+p,-1.88),Vector3(4.469,GAP*.5+p,-1.88),.046,c.LEMON)
		c.pop()
		if j in [2,5,9,13]:
			c.push(Vector3(4.83,h,-13.74))
			c.block(.0,.0,2.753,6.077,.31,6.21,c.CAST)
			c.block(.0,.17,2.753,5.943,.077,6.21,c.GRATING)
			c.joist(.0,-.298,5.811,6.45,.677,.299,c.ENAMEL)
			c.block(.0,-.269,5.946,5.923,.316,.059,c.CAUTION)
			for d in [-1.,1.]:
				c.beam(Vector3(2.72*d,-.093,5.333),Vector3(2.72*d,-3.72,-.35),.227,c.IRON)
				c.truss(.0,-.954,1.683,5.23,1.481,3,.087,c.CAST)
				c.push(Vector3(2.937*d,.21,2.63),PI*.5)
				c.rail(.0,.0,.0,6.11,4,c.STEEL)
				c.pop()
			c.rail(.0,.21,5.793,5.91,4,c.LEMON)
			c.mechanic(Vector3(-1.303,.202,5.36),-.283,true)
			c.mechanic(Vector3(.441,.202,5.17),-.63,false)
			c.pop()
			fill(Vector3(4.936,h+2.91,-9.),9.,7.963,Color("ffbc87"))
	mesh(c,"Pump access and stair towers")

func pipes():
	var k=Kit.new(2792)
	for i in 24:
		var a=(i+.533)*TAU/24.
		k.segment(a,19.3,-DROP*.5)
		k.upright(0.,.0,.0,.87,DROP,1.04,k.IRON)
		k.block(.0,.0,.63,.198,DROP,.166,k.CAST)
		if i%2==0:
			k.pipe(1.85,.0,.46,.847,DROP,k.COPPER if i%4 else k.BALTIC,18,12)
			k.pipe(3.63,.0,.33,.381,DROP,k.CAST,12,9)
			k.pipe(4.61,.0,.33,.286,DROP,k.IRON,12,8)
		for j in 18:
			var h=DROP*.5-j*GAP
			k.beam(Vector3(.0,h,.0),Vector3(4.931,h-GAP,.0),.23,k.PITCH)
			k.block(.0,h,.612,1.31,.743,.149,k.ENAMEL)
			if i%3==0:
				k.block(.0,h+5.113,.799,.074,4.617,.087,k.COLD_LIGHT)
		k.pop()
	for i in 64:
		var a=(i+.283)*TAU/64.
		var radius=dice.randf_range(11.881,13.21)
		var w=dice.randf_range(.018,.079)
		k.segment(a,radius,-DROP*.5)
		k.block(.0,.0,.0,w,DROP,w,k.IRON if i%3==0 else k.PITCH)
		k.pop()
	mesh(k,"Steam lines and suspended power")
	for j in 12:
		var a=(j*7+4)*TAU/24.
		var center=Vector3(-sin(a)*13.7,-12.64-j*11.91,-cos(a)*13.7)
		var out=Vector3(sin(a)*4.11,5.72,cos(a)*4.51)
		var color=Color(.088,.135,.207) if j<7 else Color(.344,.196,.105)
		vapour(center,out,Vector3(1.62,3.57,.417),9.76,color,.364,5.1)

func guides():
	var k=Kit.new()
	for post in [OFFSET,RAIL]:
		k.push(post)
		for s in [-1.,1.]:
			for z in [-1.,1.]:
				k.upright(3.764*s,-DROP*.5,z*3.02,.468,DROP,.449,k.CAST)
				k.block(s*3.764,-DROP*.5,z*3.28,.092,DROP,.134,k.IRON)
		for j in range(18):
			var h=-j*GAP
			for side in [-1.,1.]:
				k.push(Vector3(3.764*side,h,0.),PI*.5)
				k.truss(.0,-GAP*.5,.0,6.09,GAP,1,.152,k.IRON)
				k.block(.0,.0,.0,6.31,.487,.371,k.CAST)
				k.block(.0,.0,.211,5.62,.311,.063,k.CAUTION)
				k.pop()
			k.joist(.0,h,-3.07,7.84,.652,.368,k.CAST)
			if post==OFFSET and j%2==0:
				k.block(.0,h,-8.817,5.367,.251,11.43,k.IRON)
				for step in [-1.,1.]:
					k.push(Vector3(2.687*step,h,-8.817),PI*.5)
					k.rail(.0,.154,.0,11.43,7,k.LEMON)
					k.truss(.0,-.847,.0,11.43,1.278,5,.133,k.CAST)
					k.pop()
			k.block(-3.735,h+.21,3.29,1.151,.441,.138,k.ENAMEL)
			k.block(-3.735,h+.21,3.373,.571,.072,.064,k.PILOT)
			shine(post+Vector3(-3.735,h+.21,3.43),3.68,Color(1.,.071,.021),.643,3.)
		k.pop()
	k.push(RAIL)
	for j in range(17):
		var h=-GAP*j
		k.truss(1.24,h-GAP*.5,2.881,5.097,GAP,2,.11,k.INK,false)
		k.block(.0,h,0.,7.409,.386,6.139,k.CAST)
		k.rail(.0,h+.228,2.938,7.189,4,k.COPPER)
		k.block(-3.01,h+.271,3.143,.372,.661,.183,k.BALTIC)
		k.lamp(-3.01,h+1.612,3.171,1.39,k.MESH_LIGHT)
		shine(RAIL+Vector3(-3.01,h+1.616,3.214),3.71,HONEY,.88)
		for sign_ in [-1.,1.]:k.block(-1.631+sign_*.491,h-GAP*.5,3.197,.072,GAP,.064,k.ENAMEL)
		for rung in 28:
			k.block(-1.631,h-rung*GAP/28.,3.197,.912,.044,.044,k.STEEL)
		for rung in 8:
			var previous=Vector3(-1.02,h-rung*1.18,3.197)
			for j2 in 8:
				var az=(j2+1)*PI/8.
				var end=Vector3(-1.631+.611*cos(az),previous.y,3.197+.71*sin(az))
				k.beam(previous,end,.04,k.INK)
				previous=end
	for pair in [[-1.53,.31,1.379],[1.82,-1.131,1.012],[1.631,1.465,.976],[-.31,-2.04,.482]]:
		k.pipe(pair[0],-DROP*.5,pair[1],pair[2],DROP,k.COPPER if pair[0]<0. else k.IRON,21,14)
	k.pop()
	mesh(k,"Lift guides and pump mast")

func carriage():
	var k=Kit.new()
	add_child(lift)
	lift.name="Ascending cage"
	for c in [-1.,1.]:
		for x in [-.7,.7]:
			k.tube(Vector3(x,5.881,c*.49),Vector3(x,DROP,c*.49),.056,k.CAST,7,-1.,false)
			k.beam(Vector3(x,5.917,c*.49),Vector3(x*3.787,3.813,c*2.96),.16,k.IRON)
			k.beam(Vector3(x*3.76,3.831,c*2.41),Vector3(x*3.76,3.831,-c*2.41),.184,k.CAST)
	k.block(.0,5.631,.0,2.416,.568,1.473,k.IRON)
	k.block(.0,5.827,.0,2.528,.119,1.688,k.ENAMEL)
	k.ellipsoid(Vector3(.0,4.647,.0),Vector3(.774,.781,.549),k.BALTIC,8,14)
	for y in [.0,3.814]:
		k.block(.0,y,.0,6.841,.477,5.271,k.ENAMEL)
		k.block(.0,y+.242,.0,6.711,.148,5.133,k.GRATING)
		k.block(.0,y,2.667,6.144,.342,.14,k.CAUTION)
		for s in [-1.,1.]:
			k.block(3.166*s,y,.0,.837,.795,5.421,k.IRON)
			k.block(2.806*s,y,2.71,.223,.582,.061,k.MESH_LIGHT)
			k.block(.0,y+.183,-2.571,6.392,.146,.301,k.CAST)
		for x in 13:
			k.block((x-6)*.389,y+.174,2.771,.04,.052,.04,k.STEEL)
	k.block(0.,1.916,-2.432,6.421,3.518,.18,k.BALTIC)
	for i in 13:
		k.block((i-6)*.476,1.869,-2.278,.083,3.441,.16,k.IRON)
	for sign_ in [-1.,1.]:
		for c in [-1.,1.]:
			k.upright(sign_*3.103,1.903,c*2.414,.46,4.091,.509,k.CAST)
		k.push(Vector3(sign_*3.071,.0,.0),PI*.5)
		k.truss(.0,1.913,.0,4.634,3.569,2,.149,k.ENAMEL,false)
		k.rail(.0,.277,.0,4.64,3,k.LEMON)
		k.pop()
		k.block(sign_*2.173,3.414,.81,1.339,.12,.268,k.MESH_LIGHT)
		k.lamp(sign_*2.727,4.541,2.224,1.876,k.PILOT)
		k.block(sign_*2.727,4.159,2.221,.26,.476,.219,k.IRON)
		k.rail(sign_*1.57,4.091,2.269,2.718,3,k.LEMON)
		k.block(sign_*.123,1.926,2.314,.116,3.127,.166,k.IRON)
	k.rail(.0,.296,2.434,6.161,6,k.LEMON)
	k.block(.0,3.282,2.366,1.87,.278,.136,k.MESH_LIGHT)
	for i in 6:
		k.mechanic(Vector3(-2.117+float(i%3)*1.82,.319,1.964-1.428*floori(i/3.)),dice.randf_range(-.38,.766),i%2==0)
	for s in [-1.,1.]:
		k.block(2.116*s,1.572,-1.642,.712,2.41,.673,k.ENAMEL)
		k.wheel(2.116*s,1.763,-1.109,.219)
		k.block(2.116*s,2.29,-1.218,.534,.228,.097,k.COLD_LIGHT)
	mesh(k,"Cage and morning crew",lift)
	var lamps=[]
	for s in [-1.,1.]:
		shine(Vector3(2.803*s,3.847,2.758),4.9,HONEY,.812,.0,.66,lamps)
		shine(Vector3(2.727*s,4.543,2.283),3.7,Color(1.,.056,.023),.763,3.,.74,lamps)
	batch("Running lights",QuadMesh.new(),lamps,flares,lift,true)
	fill(Vector3(0.,3.26,.87),6.2,8.41,Color("ffc079"),1.38,.48,lift)
	fill(Vector3(0.,4.81,.866),8.92,6.13,Color("a4cfff"),1.361,1.33,lift)

func condenser():
	var k=Kit.new()
	k.drum(0.,-163.6,.0,23.,1.,k.IRON,48)
	for i in 4:
		var y=-141.8-i*5.04
		k.curved_deck(y,8.95-i*1.82,18.,.692,k.CAST,48)
		k.curved_deck(y-.06,8.69-i*1.82,9.061-i*1.82,.533,k.EMBER,48)
		k.curved_deck(y-.13,9.01-i*1.82,9.321-i*1.82,1.87,k.COPPER,48)
		for j in 20:
			k.segment(j*TAU/20.,9.41-i*1.82,y)
			k.block(.0,.413,.0,.319,.972,.621,k.IRON)
			k.block(.0,.891,.0,.196,.206,.431,k.MESH_LIGHT)
			k.pop()
	for i in 16:
		var a=TAU*i/16.
		k.segment(a,11.516,-142.)
		k.pipe(.0,1.761,0.,.891,4.126,k.IRON,2,12)
		k.drum(.0,3.981,.0,1.097,.337,k.STEEL,12)
		k.drum(.0,4.193,.0,.869,.26,k.EMBER,12)
		k.pop()
		var f=Vector3(-sin(a)*11.516,-137.731,-cos(a)*11.516)
		shine(f,10.,AMBER,.66)
		if i%3==0:
			vapour(f,Vector3(1.82,12.174,.917),Vector3(.89,8.126,1.326),15.1,Color(.548,.278,.123),.264,5.46)
	vapour(Vector3(-.3,-153.,.0),Vector3(.2,22.7,-3.63),Vector3(1.92,8.71,-.19),18.3,Color(.988,.521,.174),.391,7.915,34)
	k.drum(.0,-159.,.0,6.341,1.348,k.EMBER,36)
	k.curved_deck(-158.318,1.98,5.19,.491,k.COPPER)
	for i in 18:
		k.segment(i*TAU/18.,4.171,-155.23)
		k.beam(Vector3(.0,-.131,-3.1),Vector3(.0,-3.027,2.23),.419,k.IRON)
		k.block(.0,-.612,-2.759,.731,1.518,.664,k.CAST)
		k.pop()
	mesh(k,"First return stage")
	for i in 5:
		var a=TAU*i/5.
		var p=Vector3(-sin(a)*9.61,-136.1,-cos(a)*9.61)
		fill(p,23.81,16.03,Color("ff8633"),1.41,1.111)
	shine(Vector3(.0,-140.42,.0),39.71,AMBER,.872)
	fill(Vector3(.0,-131.51,.0),53.,8.41,Color("ff8034"),1.031,1.61)

func sample(t:float,cam:Camera3D):
	sync(t)
	var p=clampf(t*.125,.0,1.)
	var q=p*p*(3.-2.*p)
	var y=-5.43-103.46*(p*.713+q*.287)
	lift.position=OFFSET+Vector3.UP*(-87.36+t*8.314)
	var look=sin(PI*p)
	var settle=smoothstep(.536,.997,p)
	var anchor=Vector3(4.28-5.13*q+.461*look+1.97*settle,y,9.751-1.36*q)
	var aim=Vector3(1.028-2.218*look-.737*settle,y-44.+14.27*q+12.326*look-8.76*settle,-1.836-8.213*look+2.021*settle)
	cam.fov=62.14-7.64*look
	cam.position=anchor
	cam.look_at(aim)
	cam.rotate_object_local(Vector3.BACK,.064*sin(p*4.84-.68))
	var fire=smoothstep(.34,.97,p)
	environment.fog_light_color=Color("4f697d").lerp(Color("b8693d"),fire*.676)
	environment.fog_light_energy=.405+fire*.13
