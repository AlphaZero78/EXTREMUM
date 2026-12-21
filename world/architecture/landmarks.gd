extends "res://world/architecture/dwellings.gd"
## Silhouettes on the town skyline. The upper, glazed parts are heated
## interiors; exposed cornices and the metal roofs still take snow.
const TILES=Color(.674,.274,.148,.40)
const SIGNAL_RED=Color(.733,.128,.071,.35)
const PINE=Color(.095,.36,.303,.35)
const COPPER_ROOF=Color(.215,.468,.416,.4)
const WARD_LIGHT=Color(.788,.907,.807,.70)
const CREAM_LIGHT=Color(.846,.729,.474,.70)

# Turned copper roof on a polygonal assembly room. A low foot clears
# the adjacent chimneys; ribs spread from a single crown over the drum.
func assembly_dome()->void:
	k.push(Vector3(0,9.683,-.189))
	var sides=12
	var levels=[
		Vector2(3.096,3.788), Vector2(3.051,4.161),
		Vector2(2.84,4.665), Vector2(2.437,5.146),
		Vector2(1.931,5.483), Vector2(1.354,5.733), Vector2(.77,5.879)
	]
	if not fine:
		lathe(0.,0.,0.,[
			[.0,3.147,BASALT],[1.698,3.147,PALE],[1.848,3.201,BRONZE],
			[1.961,3.129,F.IRON],[2.112,2.92,NAVY],[3.491,2.92,PALE],
			[3.567,3.07,BRONZE],[3.709,3.198,COPPER],[3.829,3.186]
		],PITCH,sides)
		for i in range(1,levels.size()):
			var a=levels[i-1]
			var b=levels[i]
			k.tube(Vector3(.0,a.y,0.),Vector3(.0,b.y,0.),a.x,COPPER_ROOF,sides,b.x,false)
		k.drum(.0,5.851,0.,.864,.182,COPPER,sides,.791)
		k.drum(.0,6.194,0.,.749,.531,WICK,sides)
		k.drum(.0,6.561,0.,.941,.227,BRONZE,sides,.867)
		k.drum(.0,6.921,0.,.882,.522,COPPER_ROOF,sides,.129)
	for i in sides:
		var a=TAU*i/sides
		k.push(Vector3.ZERO,a)
		if not fine:
			for j in range(1,levels.size()):
				var bottom=levels[j-1]
				var top=levels[j]
				k.beam(Vector3(.0,bottom.y+.074,bottom.x),Vector3(.0,top.y+.074,top.x),.116,COPPER)
			k.block(.0,2.759,2.908,.283,1.554,.292,SHELL)
			k.block(.0,3.351,2.967,.39,.234,.354,OYSTER)
			k.block(.0,6.211,.746,.114,.647,.134,LAPIS)
		else:
			k.drum(.0,3.918,3.021,.133,.362,BRONZE,8,.084)
			k.drum(.0,4.124,3.021,.081,.119,GOLD,8,.062)
			k.block(.0,2.739,3.047,.07,1.431,.072,COPPER)
		k.pop()
		k.push(Vector3.ZERO,a+PI/sides)
		if not fine:
			k.block(.0,2.764,2.86,1.30,1.20,.111,CREAM_LIGHT if i%3 else DIM)
			k.block(.0,2.779,2.933,.093,1.208,.051,NAVY)
			k.block(.0,3.098,2.934,1.311,.079,.054,F.IRON)
		else:
			outline(.0,2.766,2.917,1.358,1.196,.063,.048,BRONZE)
			for side in [-1.,1.]:
				k.block(side*.342,2.784,2.935,.03,1.132,.037,GREEN)
				k.block(side*.327,1.501,3.072,.121,.463,.072,F.CAST)
			for j in range(1,levels.size()):
				var bottom=levels[j-1]
				var top=levels[j]
				k.beam(Vector3(.0,bottom.y+.044,bottom.x*cos(PI/sides)),Vector3(.0,top.y+.044,top.x*cos(PI/sides)),.039,grain(VERDIGRIS,.68))
		k.pop()
	k.pop()

func council_standard(x:float,z:float)->void:
	# Dovetailed cloth over the two unglazed strips of masonry.
	k.push(Vector3(x,0.,z))
	if not fine:
		k.block(0,8.921,.297,.995,.119,.123,COPPER)
		k.block(0,8.903,.149,.113,.163,.333,F.IRON)
		for sign_x in [-1.,1.]:
			k.block(sign_x*.189,7.024,.243,.379,3.691,.093,SIGNAL_RED)
			tri(Vector3(.0,5.191,.292),Vector3(sign_x*.378,4.562,.292),Vector3(sign_x*.378,5.191,.292),SIGNAL_RED)
			k.block(sign_x*.343,7.034,.301,.044,3.666,.021,GOLD)
		disc(0.,7.846,.301,.217,PALE,14)
		for j in range(3):panel(.0,7.428-j*.13,.306,.451-.096*j,.047,GOLD)
	else:
		for sign_x in [-1.,1.]:
			k.tube(Vector3(.481*sign_x,8.921,.297),Vector3(.609*sign_x,8.921,.297),.103,BRONZE,8,.047)
			k.block(.268*sign_x,8.851,.291,.092,.195,.123,WALNUT)
	k.pop()

# Roof-mounted cross made from illuminated panes, set into the
# observation gallery. Use a green ground as on the enamel door medallion.
func hospital_light(x:float,y:float,z:float,r:float)->void:
	k.push(Vector3(x,y,z))
	if not fine:
		k.drum(0.,-.268,.0,r*.872,.493,GLAZE,16)
		k.drum(0.,-.018,.0,r*.996,.236,PINE,24)
		k.drum(0.,.098,.0,r*.961,.062,BRONZE,24)
		k.drum(0.,.136,.0,r*.894,.072,PINE,24)
		# Waste heat keeps ice off the inspection lights and their ground.
		var clear=k.v.size()
		k.drum(0.,.176,.0,r*.892,.045,grain(PINE,.86),24)
		k.block(.0,.234,.0,r*.47,.121,r*1.46,WARD_LIGHT)
		for s in [-1.,1.]:
			k.block(r*.49*s,.234,.0,r*.51,.121,r*.47,WARD_LIGHT)
		k.moving_range(clear,216.,0.)
	for i in 16:
		k.push(Vector3.ZERO,i*TAU/16.)
		if fine:
			k.drum(.0,.129,r*.936,.033,.052,RIM,6,.031)
			k.block(0.,-.222,r*.861,.046,.451,.096,PINE)
			k.block(0.,-.236,r*.876,r*.353,.062,.047,TIN)
		elif i%2==0:
			k.block(0.,-.236,r*.873,.14,.607,.187,PINE)
		k.pop()
	k.pop()

func ward_roof(w:float,d:float,y:float,annex:bool)->void:
	# The old infirmary has a cruciform glazed theatre. The smaller
	# neighbourhood annex has a single vaulted ward and a side lantern.
	if annex:
		var side=d*.5+.282
		var profile=[]
		for i in range(9):
			var p=i*.25-1.
			profile.append(Vector2(side*p,2.346*(1.-p*p)))
		k.push(Vector3.ZERO,PI*.5)
		folded_roof(profile,w,y,PINE,PALE,GREEN,8,.282)
		k.pop()
		hospital_light(-1.41,y+2.742,.081,2.131)
		for s in [-1.,1.]:
			k.push(Vector3(s*w*.5,y,.0),s*PI*.5)
			medical_seal(1.038,.899)
			k.pop()
			if not fine:
				k.block(0.,y-.144,s*(d*.5+.259),w+.517,.293,.256,PINE)
				k.block(0.,y-.342,s*(d*.5+.206),w+.49,.126,.198,OYSTER)
				for i in [-2,-1,1,2]:
					var x=w*.201*i
					k.block(x,y+.047,s*(d*.5+.225),.177,.28,.399,BRONZE)
		for j in range(-3,4):
			if abs(j+1)<=1:continue
			var x=(w+.564)*j/8.
			for i in range(1,profile.size()):
				var a:Vector2=profile[i-1]
				var b:Vector2=profile[i]
				var z=.124 if not fine else .199
				k.beam(Vector3(x,y+a.y+z,a.x),Vector3(x,y+b.y+z,b.x),.158 if not fine else .048,OYSTER if not fine else BRONZE)
		return
	if not fine:
		k.block(0.,y-.066,0.,w+.511,.263,d+.514,BLUEGRAY)
	for face in 4:
		k.push(Vector3.ZERO,face*PI*.5)
		var side=w*.5 if face%2 else d*.5
		var span=d if face%2 else w
		var reach=side-.213
		if not fine:
			k.block(.0,y+.165,side+.083,span+.369,.439,.219,PINE)
			k.block(.0,y+.411,side+.083,span+.481,.14,.379,OYSTER)
			k.block(.0,y-.473,side+.095,span+.322,.358,.239,PINE)
			k.block(.0,y+.561,(reach+1.092)*.5,2.729,1.071,reach-1.029,GREEN)
			k.block(.0,y+.738,reach+.052,2.481,.691,.071,GLAZE if face%2 else CREAM_LIGHT)
			k.block(.0,y+1.198,(reach+1.092)*.5,3.043,.213,reach-.831,PINE)
			for s in [-1.,1.]:
				k.block(.601*s,y+.76,reach+.113,.094,.846,.11,OYSTER)
				k.block(1.38*s,y+.743,(reach+1.231)*.5,.093,.736,reach-1.367,GLAZE)
				k.block(1.192*s,y+1.294,(reach+1.225)*.5,.125,.118,reach-1.194,RIM)
		else:
			k.block(.0,y+.764,reach+.113,2.507,.043,.066,TIN)
			var length=reach-1.137
			for s in [-1.,1.]:
				for j in range(1,5):
					k.block(1.438*s,y+.734,reach-j*length/5.,.071,.743,.088,PINE)
				k.block(s*(span*.5-.537),y+.149,side+.207,.431,.055,.064,PALE)
				for j in range(3):
					k.block(s*1.039,y+1.279,reach-j*.581,.153,.076,.122,BRONZE)
		k.pop()
	hospital_light(.0,y+1.754,.0,2.655)

func medical_seal(y:float,r:float)->void:
	if not fine:
		k.tube(Vector3(0.,y,-.033),Vector3(0.,y,.192),r,GREEN,20)
		for s in [-1.,1.]:k.block(.41175*r*s,y,.204,.4775*r,.346*r,.112,PALE)
		k.block(.0,y,.204,.346*r,1.301*r,.112,PALE)
	else:strap(.0,y,.19,.949*r,.949*r,.059,.047,BRONZE,24,.0,TAU)

func clinic_trim(w:float,d:float,y:float)->void:
	for i in [-1.,1.]:
		# A second enamel plate points to the entrance from either street.
		k.push(Vector3(i*w*.5,.0,0),i*PI*.5)
		if not fine:
			k.block(.0,3.614,.141,d+.145,.389,.207,PINE)
			var x=d*.407
			k.block(x,5.162,.169,.837,1.981,.137,PINE)
			k.block(x,5.472,.254,.237,.831,.067,WARD_LIGHT)
			k.block(x,5.472,.252,.688,.247,.067,WARD_LIGHT)
		else:
			for j in 4:panel(d*.407,4.945-j*.102,.244,.429-.047*j,.04,OYSTER)
			for fy in [3.377,3.844]:k.block(.0,fy,.244,d+.066,.057,.071,PALE)
		k.pop()
		if not fine:
			k.block(i*w*.479,y*.5,d*.5+.087,.335,y-.127,.182,PINE)
			k.block(i*w*.479,3.613,d*.5+.119,.46,.437,.289,SHELL)
			k.block(i*2.798,3.597,d*.5+.102,5.133,.328,.176,PINE)

func school_monitor(x:float,y:float,z:float)->void:
	# Daylighting above the former classrooms, with a raised metal lip.
	k.push(Vector3(x,y,z))
	var tilt=.371
	var r=Vector3(tilt,.0,.0)
	if not fine:
		k.block(.0,.0,.0,3.317,.189,2.937,NAVY,r)
		k.block(.0,.105,.041,3.052,.083,2.667,CREAM_LIGHT,r)
		for sign_x in [-1.,1.]:
			k.block(1.58*sign_x,.13,.051,.143,.228,2.863,COPPER,r)
			k.block(.0,.157+.487*sign_x,.069-1.26*sign_x,3.181,.17,.118,PALE,r)
		for j in range(-1,2):k.block(.744*j,.168,.063,.103,.093,2.738,F.IRON,r)
		k.block(.0,.193,.074,3.159,.093,.105,F.IRON,r)
	else:
		for j in range(-2,3):k.block(.0,.186+j*.144,.076-.374*j,3.141,.067,.044,BRONZE,r)
		for i in [-1.,1.]:
			for j in range(-2,3):k.drum(i*1.58,.263+j*.195,.101-j*.52,.039,.072,GOLD,6)
	k.pop()

func school_roof(width:float,depth:float,y:float)->void:
	var wing=(width-3.734)*.5
	for s in [-1.,1.]:
		k.push(Vector3(s*(width*.5-wing*.5),.0,.0))
		roof(wing,depth,y,1.916,.969,TILES,CLAY,.383,.688)
		for face in 2:
			k.push(Vector3.ZERO,face*PI)
			school_monitor((-.552 if face==0 else 1.249)*s,y+1.031,2.425)
			k.pop()
		k.pop()
	folded_roof([Vector2(-2.393,.0),Vector2(-2.186,1.001),Vector2(0.,2.146),Vector2(2.186,1.001),Vector2(2.393,.0)],depth,y+.348,PITCH,CINDER,PALE,9,.383)
	if not fine:
		k.block(.0,y+.117,.0,4.378,.577,depth+.077,CINDER)
		k.block(.0,y+1.031,3.859,3.139,2.189,1.823,CINDER)
		k.block(.0,y+.228,4.777,3.516,.312,.421,OYSTER)
		for s in [-1.,1.]:
			k.block(s*1.472,y+1.121,4.778,.309,1.941,.382,SOOT)
			k.block(s*1.467,y+1.813,4.815,.382,.21,.414,SHELL)
		# The cut brass open book above the school door is made of six
		# folded leaves. Its little spine is visible from the street.
		for s in [-1.,1.]:
			k.block(s*.451,y+1.216,4.874,.917,.699,.114,NAVY,Vector3(.0,.0,s*.144))
			k.block(s*.463,y+1.311,4.971,.813,.663,.063,GOLD,Vector3(.0,.0,s*.144))
			k.block(s*.457,y+1.344,5.013,.761,.579,.064,OYSTER,Vector3(.0,.0,s*.193))
		k.block(.0,y+1.189,5.071,.068,.791,.067,BRONZE)
	else:
		for s in [-1.,1.]:
			for j in range(4):flash(.434*s,y+1.49-j*.116,5.06,.516-.037*j,.036,WALNUT,s*.193)

func embassy_radio()->void:
	# The telegraph room links the valley. Above it a receiving dish,
	# service rails and the old lattice mast present distinct profiles.
	k.push(Vector3(-2.068,8.583,.321),-.36)
	if not fine:
		k.drum(.0,.0,.0,1.189,.874,BLUEGRAY,10)
		k.drum(.0,.481,.0,.91,.366,BRONZE,12)
		k.drum(.0,1.274,.0,.414,1.359,F.IRON,10,.301)
		k.tube(Vector3(-.702,2.019,.0),Vector3(.702,2.019,.0),.273,AMBER,12)
		for s in [-1.,1.]:k.beam(Vector3(.681*s,1.959,.0),Vector3(1.217*s,2.769,.291),.153,TIN)
	k.push(Vector3(.0,2.532,.196))
	k.frame=k.frame.rotated_local(Vector3.RIGHT,-.753)
	var radius=2.222
	if not fine:
		for j in range(4):
			var a=j/4.
			var b=(j+1)/4.
			var r0=maxf(.016,radius*a)
			var r1=radius*b
			ring_z(0.,.0,.683*b*b,r1,r1,.683*a*a,r0,r0,OYSTER,28)
			ring_z(0.,.0,.683*a*a-.101,r0,r0,.683*b*b-.101,r1,r1,BLUEGRAY,28)
		strap(0.,.0,.526,radius+.05,radius+.05,.104,.18,NAVY,28,.0,TAU)
		for j in 4:
			var a=TAU*(j+.5)/4.
			k.beam(Vector3(2.172*cos(a),2.172*sin(a),.646),Vector3(.0,.0,1.872),.081,NAVY)
		k.tube(Vector3(0.,.0,1.696),Vector3(0.,.0,2.069),.15,COPPER,12,.241)
	else:
		for j in 14:
			var a=TAU*j/14.
			var arm=Vector3(cos(a),sin(a),.0)
			for i in range(4):
				var start=i*.25
				var end=(i+1)*.25
				k.beam(arm*radius*start+Vector3.BACK*(.683*start*start-.128),arm*radius*end+Vector3.BACK*(.683*end*end-.128),.067,F.CAST)
			disc(radius*.987*cos(a),radius*.987*sin(a),.709,.046,COPPER,8)
	k.pop()
	k.pop()
	k.push(Vector3(2.881,7.456,.734))
	for j in 4:
		k.push(Vector3.ZERO,j*PI*.5)
		for i in 4:
			var r=.776-i*.135
			var a=Vector3(r,i*1.707,r)
			var b=Vector3(r-.135,(i+1)*1.707,r-.135)
			if not fine:
				k.beam(a,b,.157 if i<2 else .118,SIGNAL_RED if i%2 else OYSTER)
				k.beam(a,Vector3(-b.x,b.y,b.z),.074,IRON_RUST)
				k.beam(a,Vector3(-a.x,a.y,a.z),.1,TIN)
			else:
				k.beam(Vector3(-a.x,a.y,a.z),b,.044,TIN)
				k.block(a.x,a.y,a.z,.186,.097,.198,BRONZE)
		k.pop()
	if not fine:
		k.drum(.0,7.181,.0,.075,1.762,F.IRON,8)
		k.drum(.0,6.781,.0,.511,.195,OYSTER,8)
		k.drum(.0,7.814,.0,.176,.373,FIRE_RED,8)
		k.block(.0,5.186,.0,2.217,.123,.146,F.CAST)
		for j in [-1.,1.]:k.drum(j*.964,5.318,.0,.139,.489,OYSTER,7)
	else:
		k.wire(Vector3(.0,6.719,.0),Vector3(-5.31,.225,-3.47),.296,.023,F.IRON,12)
		k.wire(Vector3(.0,6.719,.0),Vector3(2.48,.218,2.778),.19,.024,F.IRON,10)
	k.pop()

const FIRE_RED=Color(.895,.248,.099,.60)
