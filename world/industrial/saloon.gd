extends "res://world/industrial/rail.gd"
## Northern line, car 216. The shell is open at the windows. The town owns
## the separate glass, overhead lights and seated passengers.
const PITCH=1.201
const DECK=1.817
const SILL=2.710
const LINTEL=3.830
const AXIS=1.487
const SEAT=.984
const CANVAS=Color(.626,.542,.39,.81)
const PLANK=Color(.421,.223,.139,.77)
const WALNUT=Color(.316,.169,.109,.77)
const HONEY=Color(.556,.363,.228,.77)
const EBONY=Color(.171,.113,.092,.77)
# Alpha .81 is matte cloth. The metal preset starts just above that.
const VELVET=Color(.183,.314,.302,.81)
const CORD=Color(.281,.422,.381,.81)
const FILLET=Color(.634,.513,.328,.81)
const RUG=Color(.296,.196,.151,.81)
const WINE=Color(.456,.159,.108,.81)
const CLOTH=Color(.745,.694,.572,.81)
const PLASTER=Color(.757,.674,.526,.85)
const MILK=Color(.591,.496,.379,.60)
const SHADED=Color(.468,.391,.283,.60)
const PATINATED=Color(.497,.398,.258,.56)
const EDGE=Color(.591,.521,.368,.81)
const HIDE=Color(.233,.156,.103,.81)
const SAWN=Color(.341,.211,.139,.77)
const LINING=Color(.348,.183,.126,.81)
const DUSK=Color(.232,.314,.346,.30)
const LIBRARY=[Color(.52,.241,.172,.77),Color(.23,.396,.367,.81),Color(.605,.441,.231,.81),Color(.22,.236,.304,.81)]
const CASES=[Color(.411,.252,.132,.77),Color(.253,.196,.144,.81),Color(.497,.254,.155,.81),Color(.261,.304,.235,.81),Color(.441,.367,.278,.81)]

func build(fine:bool) -> void:
	chassis(false,fine)
	shell(fine)
	var start=k.v.size()
	decking(fine)
	ceiling(fine)
	for side in SIDES:
		partition(side,fine)
		luggage_rail(side,fine)
		for j in 8:
			var x=(j-3.5)*PITCH
			upholstery(x,side,j,fine)
			if not fine:curtains(x,side,j)
		for j in 4:
			table((j*2-3)*PITCH,side,j,fine)
	# Reserved material marker. Cabin furniture is sheltered from snow.
	k.revolving.append([start,k.v.size(),Vector2(216.,0.)])

func shell(fine:bool):
	for side in SIDES:vestibule(side,fine)
	if not fine:
		# The lower sill and upper belt are uncapped lofts. A capped extrusion
		# would insert a false floor through the carriage at elbow height.
		loft([
			[1.486,-6.185,6.185,1.392,.176,.176,PETROL],
			[1.708,-6.185,6.185,1.524,.197,.197,TEAL],
			[2.398,-6.185,6.185,1.544,.212,.212,CREAM],
			[2.536,-6.185,6.185,1.546,.212,.212,TEAL],
			[2.671,-6.185,6.185,1.546,.212,.212,ENAMEL],
			[SILL,-6.185,6.185,1.546,.212,.212,ENAMEL]
		],3,false)
		loft([
			[LINTEL,-6.185,6.185,1.546,.212,.212,ENAMEL],
			[3.882,-6.185,6.185,1.546,.212,.212,TEAL],
			[4.096,-6.18,6.18,1.496,.218,.218,IRON],
			[4.191,-6.196,6.196,1.554,.231,.231,PETROL],
			[4.322,-6.189,6.189,1.514,.229,.229,CASTING],
			[4.496,-6.145,6.145,1.336,.229,.229,TIN],
			[4.661,-6.088,6.088,.981,.219,.219,TIN],
			[4.75,-6.049,6.049,.493,.182,.182,TIN]
		],3,false)
		var cap=casing(4.75,-6.049,6.049,.493,.182,.182,3)
		for j in cap.size():triangle(Y*4.75,cap[j],cap[(j+1)%cap.size()],TIN,Y)
		block(0,1.654,0,12.236,.304,2.992,BASALT)
		for x in [-4.35,-1.427,1.427,4.35]:
			block(x,4.792,0,.921,.156,.797,IRON)
			block(x,4.901,0,1.025,.081,.912,TEAL)
		for s in SIDES:
			block(6.101*s,3.22,0,.166,1.532,2.969,PETROL)
			for z in SIDES:
				disc(Vector3(6.026*s,3.27,z*1.391),Y,.161,1.137,PETROL)
	else:
		for i in range(-6,7):
			var x=i*.933
			var section=[Vector3(x,4.223,-1.542),Vector3(x,4.346,-1.523),Vector3(x,4.527,-1.349),Vector3(x,4.689,-.994),Vector3(x,4.775,-.493)]
			for j in range(4,-1,-1):section.append(Vector3(x,section[j].y,-section[j].z))
			stroke(section,.039,STEEL)
		for x in [-4.35,-1.427,1.427,4.35]:
			for i in 6:block(x+(i-2.5)*.148,4.954,0,.085,.044,.706,IRON)
	for s in SIDES:
		if not fine:
			for i in range(-4,5):
				block(i*PITCH,3.27,AXIS*s,.17,1.12,.118,ENAMEL)
			for e in SIDES:
				block(e*5.43,3.27,AXIS*s,1.097,1.12,.118,PETROL)
		for i in 8:aperture((i-3.5)*PITCH,s,i,fine)
		coach_siding(s,fine)

func aperture(x:float,s:float,index:int,fine:bool):
	var c=Vector3(x,3.27,AXIS*s)
	var z=Z*s
	var u=X*s
	if not fine:
		# Inward bevel, punched metal reveal and two rubber gaskets. The liner
		# extends to both sides of the exterior face, with a clear centre.
		var sections=[
			[1.148,1.193,.139,.061,TIN],
			[1.096,1.156,.129,.105,BASALT],
			[1.031,1.117,.112,.112,BLACK],
			[.956,1.046,.081,.041,RUBBER],
			[.956,1.046,.081,-.031,TIN],
			[1.034,1.131,.112,-.087,WALNUT],
			[1.112,1.178,.129,-.097,HONEY],
			[1.148,1.203,.132,-.059,HONEY]
		]
		var last=[]
		var surface=IRON
		for ring in sections:
			var loop=corners(c+z*ring[3],u,Y,ring[0],ring[1],ring[2],3)
			if not last.is_empty():
				for i in loop.size():
					var j=(i+1)%loop.size()
					face(last[i],last[j],loop[j],loop[i],surface)
			last=loop
			surface=ring[4]
		block(x,3.511,1.489*s,.968,.045,.149,BASALT)
		block(x,2.672,1.555*s,1.127,.056,.157,BRIGHT)
	else:
		block(x,3.512,1.404*s,.971,.028,.037,BRASS)
		block(x,3.514,1.571*s,.971,.02,.028,STEEL)
		for t in SIDES:
			block(x+t*.494,3.168,1.439*s,.019,.624,.046,BRIGHT)
			for h in [2.824,3.696]:
				disc(Vector3(x+t*.521,h,s*1.389),Z,.013,.013,BRASS,6)
		block(x,2.762,s*1.41,.136,.032,.061,COPPER)
		block(x,2.789,s*1.39,.081,.021,.039,NICKEL)
		block(x+.278,2.683,s*1.389,.183,.055,.014,MARINE)
		numbers(Vector3(x+.278,2.682,s*1.379),-u,Y,"%02d"%(1+index+8*int(s>0)),.039,LINEN)
		# Catch below the ventilator, inboard of the actual glass. A strip of
		# rubber and an inset channel separate the moving sash from the frame.
		block(x,3.484,1.407*s,.966,.012,.032,SEAL)
		block(x,3.532,1.411*s,.958,.009,.021,TIN)
		block(x,3.508,1.378*s,.139,.044,.024,FOUNDRY)
		disc(Vector3(x,3.507,1.361*s),Z,.019,.023,PATINATED,10)
		line(Vector3(x,3.507,1.345*s),Vector3(x+.072*s,3.531,1.345*s),.014,BRASS)
		for sign_x in SIDES:
			var edge=x+sign_x*.463
			block(edge,3.616,1.42*s,.022,.151,.036,GUNMETAL)
			disc(Vector3(edge,3.644,1.396*s),Z,.018,.022,TURNED,7)
			disc(Vector3(x+sign_x*.052,3.51,1.361*s),Z,.007,.008,NICKEL,6)
		block(x,2.705,1.421*s,.949,.015,.078,HONEY)
		block(x,2.695,1.373*s,.939,.011,.027,SAWN)

func decking(fine:bool):
	if not fine:
		block(0,1.76,0,12.18,.096,2.986,WALNUT)
		for s in SIDES:
			for i in range(5):
				block(0,1.803,(.618+i*.191)*s,12.08,.027,.188,k.tint(HONEY,.73,.988))
			block(0.,1.815,.505*s,12.058,.012,.025,BRASS)
			block(0.,1.816,.464*s,11.948,.013,.046,FILLET)
			block(0.,1.817,.412*s,11.948,.014,.023,WINE)
			block(0.,2.227,s*1.467,12.104,.819,.105,WALNUT)
			block(0.,2.05,s*1.397,9.459,.341,.118,PETROL)
			block(0.,2.212,s*1.37,9.557,.041,.187,BRASS)
			block(0.,2.645,s*1.443,12.051,.131,.116,HONEY)
			block(0.,2.678,s*1.409,9.618,.042,.152,WALNUT)
			for i in range(-4,5):
				block(i*PITCH,3.202,1.423*s,.143,1.434,.051,PLANK)
				block(i*PITCH,2.417,1.414*s,.141,.37,.071,HONEY)
		block(0,1.801,0,12.108,.032,1.041,RUG)
		block(0,1.814,0,11.969,.011,.783,Color(.183,.238,.218,.81))
	else:
		for s in SIDES:
			for j in range(-4,5):
				var x=j*PITCH
				block(x,3.251,1.396*s,.039,1.104,.036,HONEY)
				for i in range(4):
					block(x,1.82,(.638+i*.209)*s,.014,.006,.023,EBONY)
			for j in range(-3,4):
				var x=j*PITCH
				for i in range(-5,6):
					block(x+i*.064,2.049,s*1.332,.033,.187,.019,CASTING)
			for y in [2.275,2.548]:block(0,y,s*1.414,9.484,.024,.039,COPPER)
			for j in 17:
				var x=(j-8)*.653
				for m in [-.163,.163]:
					line(Vector3(x,1.824,.373*s),Vector3(x+m,1.824,.307*s),.008,FILLET)
			for x in [-5.39,5.39]:
				block(x,1.822,.921*s,.883,.021,.737,IRON)
				for j in range(7):
					block(x-.39+j*.13,1.836,.921*s,.021,.009,.697,TIN)
		for x in [-5.919,-4.819,4.819,5.919]:
			block(x,1.827,0,.038,.017,1.101,BRASS)
			for z in [-.43,0.,.43]:disc(Vector3(x,1.838,z),Y,.009,.007,NICKEL,6)
		for n in [-1.,1.]:
			var x=n*2.396
			# A maintenance hatch with a flush brass pull.
			for edge in SIDES:
				block(x+edge*.294,1.822,0.,.015,.007,.572,FILLET)
				block(x,1.822,edge*.288,.604,.007,.016,FILLET)
			block(x,1.823,0.,.142,.008,.077,COPPER)
			block(x,1.828,0.,.117,.004,.029,EBONY)

func ceiling(fine:bool):
	var arch=[Vector2(-1.443,3.796),Vector2(-1.436,4.048),Vector2(-1.321,4.162),Vector2(-1.089,4.291),Vector2(-.887,4.363),Vector2(-.532,4.436),Vector2(0.,4.461)]
	for i in range(5,-1,-1):arch.append(Vector2(-arch[i].x,arch[i].y))
	if not fine:
		for i in range(arch.size()-1):
			var u=Vector3(0.,arch[i].y,arch[i].x)
			var v=Vector3(0.,arch[i+1].y,arch[i+1].x)
			var mat=PLASTER if absf(u.z)<1.106 else HONEY
			face(u-X*6.057,u+X*6.057,v+X*6.057,v-X*6.057,mat,Vector3(0.,-1.,-u.z*.537).normalized())
		for j in range(-4,5):
			var x=j*PITCH
			var chain=[]
			for p in arch:
				chain.append(Vector3(x,p.y-.021,p.x*.994))
			stroke(chain,.071,PLANK)
		for s in SIDES:
			block(0,3.907,1.408*s,12.11,.163,.068,PLANK)
			block(0,3.855,1.379*s,12.133,.033,.057,BRASS)
			block(0,4.312,s*.851,11.963,.086,.087,PLANK)
			block(0,4.381,s*.39,12.114,.094,.074,PLANK)
			block(0,4.392,s*.273,12.144,.028,.036,COPPER)
	else:
		for s in SIDES:
			block(0,4.317,s*.74,11.931,.03,.022,COPPER)
			block(0,4.315,s*.789,11.933,.043,.032,BRASS)
			for j in range(-4,5):
				block(j*PITCH,4.283,.765*s,.045,.041,.112,COPPER)
				disc(Vector3(j*PITCH,4.265,.765*s),Y,.016,.011,NICKEL,8)
		for x in [-3.603,-1.201,1.201,3.603]:
			block(x,4.388,0,.446,.094,.384,BRASS)
			block(x,4.334,0,.393,.028,.335,BASALT)
			for j in range(-4,5):
				block(x+.039*j,4.315,0,.016,.025,.309,TIN)
	for x in [-4.804,-2.402,0.,2.402,4.804]:
		k.push(Vector3(x,0,0))
		if not fine:
			loft([
				[4.218,-.355,.355,.135,.132,.132,MILK],
				[4.25,-.384,.384,.172,.16,.16,MILK],
				[4.324,-.411,.411,.201,.186,.186,BRASS],
				[4.361,-.432,.432,.226,.198,.198,WALNUT],
				[4.396,-.448,.448,.229,.205,.205,WALNUT],
				[4.42,-.448,.448,.229,.205,.205,BRASS]
			],4)
		else:
			for j in [-.261,0.,.261]:
				stroke([Vector3(j,4.326,-.201),Vector3(j,4.201,-.128),Vector3(j,4.201,.128),Vector3(j,4.326,.201)],.016,COPPER)
			for s in SIDES:
				disc(Vector3(.41*s,4.347,0),X,.035,.12,BRASS,10)
				disc(Vector3(.442*s,4.364,0.),Y,.031,.07,BRASS,8)
		k.pop()

func dyed(col:Color,factor:float)->Color:
	return Color(col.r*factor,col.g*factor,col.b*factor,col.a)

func textile(surface:Array,shades:Array):
	# One indexed sheet with shared normals. The flutes and folds retain
	# their shape in glancing light without hundreds of separate trim boxes.
	var rows=surface.size()
	var cols=surface[0].size()
	var start=k.v.size()
	var basis:Basis=k.frame.basis
	for j in rows:
		for i in cols:
			var across=surface[j][mini(cols-1,i+1)]-surface[j][maxi(0,i-1)]
			var along=surface[mini(rows-1,j+1)][i]-surface[maxi(j-1,0)][i]
			k.v.append(k.frame*surface[j][i])
			k.n.append(basis*across.cross(along).normalized())
			k.c.append(shades[j][i])
			if i==0 or j==0:continue
			var q=start+j*cols+i
			k.idx.append_array(PackedInt32Array([q-cols-1,q-1,q-cols,q-cols,q-1,q]))

func quilt(back:Vector3,n:Vector3,v:Vector3,tone:Color,seat:int,side:float):
	var rows=[]
	var shades=[]
	var seam=[-.342,-.323,-.307,-.289,-.252,-.235,-.189,-.142,-.125,-.108,-.063,-.016,0.,.016,.063,.108,.125,.142,.189,.235,.252,.269,.301,.323,.342]
	var phase=seat*1.016+side*.673
	for t in [-.39,-.365,-.313,-.224,-.117,.022,.124,.245,.346,.389]:
		var row=[]
		var values=[]
		for z in seam:
			var groove=pow(absf(cos(z*PI/.125)),4.)
			var fullness=(1.-pow(absf(t/.402),5.))*(1.-pow(absf(z/.353),6.))
			var near_edge=smoothstep(.329,.342,absf(z))
			var crease=groove*(1.-smoothstep(.09,.166,t))*smoothstep(-.375,-.322,t)
			var slack=sin(t*23.+phase)*cos(z*32.+phase)*.00086
			var loft_height=.0017+(.0114-.0077*crease+slack)*fullness
			row.append(back+v*t-Z*z+n*loft_height)
			var wear=.053*cos(phase+z*6.)*cos(t*4.-phase)
			values.append(dyed(tone,1.+fullness*(.049+wear-.147*crease)-.083*near_edge))
		rows.append(row)
		shades.append(values)
	textile(rows,shades)
	var base=Vector3(-.007,2.277,0.)
	rows=[]
	shades=[]
	for x in [-.212,-.173,-.087,0.,.081,.162,.212]:
		var row=[]
		var values=[]
		for z in [-.331,-.294,-.222,-.119,0.,.119,.222,.294,.331]:
			var height=sin((x+.212)*PI/.424)*sin((z+.331)*PI/.662)
			var fold=.0021*sin(z*37.+phase)*cos(x*12.)
			row.append(base+Z*z+X*x+Y*(.0017+(.0071+fold)*height))
			values.append(dyed(tone,1.+.083*height+fold*11.))
		rows.append(row)
		shades.append(values)
	textile(rows,shades)

func headrest_cloth(back:Vector3,n:Vector3,v:Vector3,seat:int,side:float):
	# A removable antimacassar hangs over the rolled timber crest. The
	# shortened back return is visible from the next pair of seats.
	var phase=seat*2.34+side*.891
	var rows=[]
	var shades=[]
	var sections=[[.163,.023],[.172,.025],[.182,.024],[.191,.023],[.279,.021],
		[.391,.017],[.444,.012],[.484,-.029],[.492,-.083],[.483,-.131],
		[.453,-.171],[.416,-.183],[.36,-.183],[.351,-.184]]
	var tone=dyed(CLOTH,.96+.038*cos(phase))
	for j in sections.size():
		var sec=sections[j]
		var row=[]
		var values=[]
		for z in [-1.,-.941,-.816,-.59,-.327,-.08,.176,.323,.589,.821,.944,1.]:
			var ripple=.0029*cos(phase+z*11.)+.0017*sin(phase*.51-z*21.)
			var hem=.007*sin(phase*z+phase)*maxf(0.,1.-sec[0]*2.)
			var relief=ripple*(.62+.38*cos(j*.94))
			var edge=absf(z)>.94
			var h=sec[0]+hem-.011*pow(absf(z),6.)*(1. if j==0 else .41 if j==1 else .0)
			var w=z*(.245+.003*cos(j*.65+phase))+.0051*sin(phase)
			row.append(back+v*h-Z*w+n*(sec[1]+relief))
			var fade=.92 if edge or j in [0,12,13] else .985
			var cloth=dyed(tone,fade+ripple*7.)
			if j==2:cloth=dyed(tone,.811)
			values.append(cloth)
		rows.append(row)
		shades.append(values)
	textile(rows,shades)

func seat_pad(p:Vector3,u:Vector3,v:Vector3,w:float,h:float,depth:float,paint:Color):
	# Rounded upholstery, closed behind so a neighbouring passenger sees the
	# wood shell rather than an open face. Outward normal is u x v.
	var n=u.cross(v).normalized()
	var last=corners(p-n*depth,u,v,w-.017,h-.014,.046,3)
	for i in last.size():triangle(p-n*depth,last[(i+1)%last.size()],last[i],paint,-n)
	for size in [[.00,.32,.065],[.043,0.,.074]]:
		var c=p-n*(depth*size[1])
		var rim=corners(c,u,v,w-size[0],h-size[0],size[2],3)
		for i in rim.size():
			var j=(i+1)%rim.size()
			face(last[i],last[j],rim[j],rim[i],dyed(paint,.923 if size[0]==0. else .981))
		last=rim
	for i in last.size():triangle(p,last[i],last[(i+1)%last.size()],paint,n)

func upholstery(x:float,s:float,j:int,fine:bool):
	var f=1. if j%2==0 else -1.
	var aisle=-s*f
	k.push(Vector3(x,0.,s*SEAT),0. if f>0. else PI)
	var v=Vector3(-.087,.9962,0.).normalized()
	var n=Vector3(.9962,.087,0.).normalized()
	var back=Vector3(-.285,2.717,0.)
	var tone=dyed(VELVET,.967+.047*cos(j*.91+s))
	if not fine:
		block(0.,1.866,0.,.424,.083,.704,EBONY)
		block(-.082,2.012,0.,.207,.253,.416,IRON)
		block(-.004,2.122,0.,.554,.086,.781,PLANK)
		block(.007,2.162,0.,.543,.03,.789,BRASS)
		seat_pad(Vector3(-.007,2.277,0.),X,-Z,.516,.767,.106,tone)
		seat_pad(back-n*.059,-Z,v,.794,.919,.112,PLANK)
		seat_pad(back,-Z,v,.757,.89,.089,tone)
		headrest_cloth(back,n,v,j,s)
		for t in SIDES:
			var z=.436*aisle if t==1. else -.402*aisle
			block(.142,2.123,z*.934,.059,.042,.124,TIN)
			block(-.23,2.123,z*.934,.082,.063,.114,TIN)
			line(Vector3(.142,2.103,z),Vector3(.132,2.417,z),.041,BRASS)
			line(Vector3(-.23,2.082,z),Vector3(-.269,2.482,z),.054,TIN)
			block(-.04,2.419,z,.504,.058,.068,COPPER)
			seat_pad(Vector3(-.046,2.475,z),X,-Z,.558,.088,.041,PLANK)
			# Arm caps, not seat cushions, form the edge of the aisle.
			disc(Vector3(.15,2.425,z),Z,.047,.08,BRASS,10)
			var side=signf(z)
			disc(Vector3(-.251,2.368,z),Z,.109,.071,WALNUT,12)
			block(-.314,2.729,side*.381,.071,.86,.055,HONEY,Vector3(0.,0.,.087))
		tube(Vector3(-.407,3.158,-.379),Vector3(-.407,3.158,.379),.035,HONEY,14)
	else:
		# Piping, vertical stitched channels, pocket and folded timetable.
		quilt(back,n,v,tone,j,s)
		for t in SIDES:
			tube(back+Z*t*.343-v*.369+n*.005,back+Z*t*.343+v*.364+n*.005,.0047,CORD,5)
			line(Vector3(-.177,2.275,.358*t),Vector3(.161,2.275,.358*t),.007,CORD)
			line(back+v*.385+Z*t*.286+n*.004,back+v*.39+Z*t*.333+n*.007,.007,CORD)
			var hinge=Vector3(-.251,2.368,t*.427)
			disc(hinge,Z,.073,.029,FOUNDRY,12)
			disc(hinge+Z*t*.017,Z,.049,.018,TURNED,10)
		for z in [-.278,.278]:
			for y0 in [-.212,.049]:disc(back+v*y0+n*.012+Z*z,n,.011,.009,CORD,7)
		var pack=back-n*.19-v*.133
		panel(pack,Z,v,.536,.324,.07,.036,.027,HONEY,WALNUT)
		for i in range(-3,4):
			line(pack-n*.03-v*.114+Z*i*.06,pack-n*.03+v*.091+Z*i*.06,.011,FILLET)
		line(pack+v*.118-Z*.243-n*.046,pack+v*.118+Z*.243-n*.046,.022,BRASS)
		if (j+int(s))%3!=0:
			var paper=pack+v*.166-n*.019
			k.box(paper,Vector3(.016,.193,.231),CLOTH,Vector3(-.076,0,.087))
			k.box(paper+v*.057-n*.014,Vector3(.012,.027,.196),OXIDE,Vector3(-.076,0,.087))
		var a=Vector3(-.359,3.1,aisle*.402)
		var grip=[a-Y*.121,a-Y*.113+Z*aisle*.036,a-Y*.104+Z*aisle*.047,
			a-Y*.091+Z*aisle*.051,a+Y*.103+Z*aisle*.051,a+Y*.121+Z*aisle*.046,
			a+Y*.135+Z*aisle*.031,a+Y*.14,a+Y*.14-Z*aisle*.094,
			a+Y*.134-Z*aisle*.116,a+Y*.116-Z*aisle*.126,a+Y*.074-Z*aisle*.126]
		pipe(grip,.011,PATINATED,6)
		disc(a-Y*.121,Z,.027,.033,PATINATED,8)
		disc(a+Y*.075-Z*aisle*.126,Y,.024,.035,TIN,8)
		disc(Vector3(-.251,2.367,.461*aisle),Z,.069,.024,BRASS,10)
		numbers(Vector3(-.251,2.367,.477*aisle),X*aisle,Y,"%02d"%(j+1+8*int(s>0.)),.053,EBONY)
		for x0 in [-.179,.157]:
			disc(Vector3(x0,2.416,.469*aisle),Z,.016,.017,NICKEL,6)
		# Worn runners under the seat leave the middle of the aisle clear.
		for z in [-.299,.299]:
			line(Vector3(-.226,1.828,z),Vector3(.218,1.828,z),.023,TIN)
	k.pop()

func partition(end:float,fine:bool):
	# Local +Z faces the aisle at this end; the sliding vestibule door is opaque.
	k.push(Vector3(5.942*end,0.,0.),-end*PI*.5)
	if not fine:
		block(0.,2.973,-.034,2.886,2.324,.112,WALNUT)
		prism(Vector3.ZERO,X,Y,[[-1.396,4.015],[1.396,4.015],[1.127,4.329],[.673,4.458],[-.673,4.458],[-1.127,4.329]],.113,HONEY)
		block(0.,2.817,.043,1.152,2.04,.073,EBONY)
		block(0.,2.819,.083,.999,1.977,.052,PETROL)
		panel(Vector3(0.,3.141,.118),X,Y,.781,.919,.103,.062,.022,BRASS,DUSK)
		block(0.,2.279,.128,.771,.581,.06,MARINE)
		block(0.,3.843,.061,1.447,.148,.129,PLANK)
		block(0.,3.786,.138,1.363,.036,.064,BRASS)
		block(0.,4.128,.037,.517,.586,.089,PLANK)
		for t in SIDES:
			block(.561*t,2.824,.083,.095,1.977,.135,HONEY)
			block(.641*t,2.849,.058,.034,2.073,.055,COPPER)
			block(.986*t,2.256,.061,.584,.671,.064,PLANK)
			block(.986*t,2.584,.093,.626,.037,.092,BRASS)
			block(1.324*t,2.914,.059,.088,2.153,.089,HONEY)
			block(t*.906,3.827,.119,.248,.101,.099,SHADED)
		disc(Vector3(0.,4.126,.11),Z,.244,.104,PATINATED,32)
		disc(Vector3(0.,4.126,.174),Z,.212,.067,BASALT,32)
		disc(Vector3(0.,4.126,.211),Z,.194,.025,CLOTH,32)
		panel(Vector3(-.99,3.147,.048),X,Y,.532,.861,.054,.041,.042,BRASS,CANVAS)
		panel(Vector3(.991,3.152,.046),X,Y,.536,.452,.043,.042,.053,COPPER,PETROL)
		numbers(Vector3(.991,3.151,.11),X,Y,"216",.144,ENAMEL)
		for t in SIDES:
			var p=Vector3(t*.698,2.044,.096)
			stroke([p,p+Y*.063+Z*.077,p+Y*1.282+Z*.077,p+Y*1.353],.036,BRASS)
		var door_pull=Vector3(.398,2.641,.154)
		stroke([door_pull-Y*.209,door_pull-Y*.176+Z*.055,door_pull+Y*.188+Z*.055,door_pull+Y*.213],.029,NICKEL)
	else:
		# Cast glazing bead, weather strip and screw heads around the cabin
		# end door. Its opaque pane keeps the existing vestibule occlusion.
		var surround=corners(Vector3(0.,3.141,.147),X,Y,.679,.816,.074,4)
		surround.append(surround[0])
		pipe(surround,.0094,SEAL,6)
		for side in SIDES:
			for y0 in [2.745,3.543]:
				disc(Vector3(.332*side,y0,.142),Z,.012,.014,PATINATED,7)
			var post=Vector3(.458*side,2.835,.121)
			line(post-Y*.929,post+Y*.904,.015,GUNMETAL)
			block(.496*side,2.812,.143,.027,1.919,.023,FOUNDRY)
		for y0 in [2.431,2.856]:
			disc(Vector3(.398,y0,.143),Z,.041,.042,FOUNDRY,12)
			disc(Vector3(.398,y0,.169),Z,.024,.033,TURNED,8)
		block(.398,2.62,.207,.038,.252,.042,BAKELITE)
		panel(Vector3(.368,1.945,.122),X,Y,.178,.069,.009,.009,.009,BRASS,OXIDE)
		block(0.,1.908,.128,.91,.126,.039,TURNED)
		for q in range(-3,4):
			disc(Vector3(q*.132,1.939,.153),Z,.009,.015,BRIGHT,6)
		var dial=Vector3(0.,4.126,.226)
		annulus(dial,X,Y,.207,.191,PATINATED,32)
		for j in 60:
			if j%5==0:continue
			var a=j*TAU/60.
			var v=X*sin(a)+Y*cos(a)
			line(dial+v*.166,dial+v*.176,.0045,SAWN)
		for j in range(12):
			var a=j*TAU/12.
			var v=X*sin(a)+Y*cos(a)
			var p=Vector3(0.,4.126,.23)
			line(p+v*(.138 if j%3==0 else .154),p+v*.177,.014 if j%3==0 else .009,BLACK)
		var p=Vector3(0.,4.126,.237)
		line(p,p-X*.037-Y*.103,.022,EBONY)
		line(p,p-X*.141-Y*.048,.013,BLACK)
		line(p+Z*.006+Y*.031,p+Z*.006+X*.075-Y*.123,.006,OXIDE)
		disc(p+Z*.019,Z,.017,.025,COPPER,8)
		for j in range(7):
			block(0.,2.087+.061*j,.17,.659,.028,.031,IRON,Vector3(.271,0,0))
			block(0.,2.078+.061*j,.192,.647,.008,.006,CASTING)
		for x in [-.231,.231]:block(x,3.141,.152,.011,.787,.019,TIN)
		block(0.,3.487,.165,.65,.042,.029,TIN)
		# The route diagram on the wall is made from enamel pins and a brass wire.
		var points=[Vector3(-1.124,2.901,.125),Vector3(-1.124,3.024,.125),Vector3(-.942,3.114,.125),Vector3(-.942,3.239,.125),Vector3(-1.044,3.381,.125)]
		stroke(points,.015,OXIDE)
		for i in points.size():
			var station=points[i]
			disc(station+Z*.004,Z,.032,.021,BASALT,10)
			disc(station+Z*.02,Z,.019,.012,ENAMEL if i!=2 else SCARLET,8)
			numbers(station+X*.073+Z*.006,X,Y,"%02d"%(i+1),.041,WALNUT)
			block(station.x+.083,station.y-.032,.111,.094,.008,.008,WALNUT)
		for y in [2.824,3.453]:block(-.99,y,.107,.381,.009,.01,IRON)
		for x in [-1.177,-.802]:
			for y in [2.784,3.502]:disc(Vector3(x,y,.107),Z,.011,.012,BRASS,6)
		for side in SIDES:
			block(.962*side,2.208,.109,.46,.503,.023,HONEY)
			block(.962*side,2.197,.124,.403,.453,.023,PLANK)
			block(.446*side,3.756,.148,.056,.049,.051,BRASS)
		crest(Vector3(1.001,3.56,.074),X,Y,.134)
		for x0 in [-.731,.74]:
			disc(Vector3(x0,3.661,.084),Z,.051,.08,COPPER,8)
	k.pop()
	for side in SIDES:
		var x=5.397*end
		if not fine:
			block(x,2.876,side*1.413,1.079,2.108,.055,PLANK)
			block(x,2.875,side*1.374,.943,2.051,.035,PETROL)
			panel(Vector3(x,3.212,side*1.344),-X*side,Y,.708,.852,.075,.039,.027,BRASS,GLASS)
			panel(Vector3(x,2.278,side*1.332),-X*side,Y,.711,.549,.054,.05,.012,TEAL,MARINE)
			block(x,3.79,1.364*side,.874,.118,.079,IRON)
			block(x,3.778,1.311*side,.486,.062,.065,SHADED)
			block(x+end*.482,2.874,side*1.332,.036,1.947,.03,COPPER)
		else:
			var upright=Vector3(x,3.212,side*1.307)
			var frame=corners(upright,-X*side,Y,.609,.769,.057,3)
			frame.append(frame[0])
			pipe(frame,.0097,SEAL,5)
			block(x,1.917,side*1.324,.863,.122,.023,TURNED)
			for t in SIDES:
				var post_x=x+t*.452
				for h in [2.03,3.456]:
					disc(Vector3(post_x,h,side*1.349),Y,.029,.133,FOUNDRY,8)
					for tilt in SIDES:
						disc(Vector3(post_x,h+tilt*.042,side*1.349),Y,.031,.011,BRASS,8)
			stroke([Vector3(x-end*.372,2.186,1.328*side),Vector3(x-end*.372,2.216,1.278*side),Vector3(x-end*.372,2.629,1.278*side),Vector3(x-end*.372,2.662,1.328*side)],.032,BRASS)
			block(x+end*.283,2.691,side*1.317,.164,.034,.051,NICKEL)
			for j in range(5):
				block(x,2.156+j*.049,side*1.305,.536,.017,.023,TIN)
			for x0 in [-.304,.304]:
				block(x+x0,3.227,side*1.311,.023,.647,.021,TIN)

func luggage_rail(s:float,fine:bool):
	if not fine:
		for z in [.759,1.34]:
			tube(Vector3(-4.843,3.871,z*s),Vector3(4.843,3.871,z*s),.031,PATINATED,10)
		block(0.,3.854,1.06*s,9.694,.043,.547,WALNUT)
		for j in range(-4,5):
			var x=PITCH*j
			var a=Vector3(x,3.861,s*1.414)
			var b=Vector3(x,3.861,s*.74)
			line(a,b,.061,HONEY)
			line(b,Vector3(x,4.326,s*.79),.033,PATINATED)
			line(b,Vector3(x,4.136,s*1.308),.029,PATINATED)
		tube(Vector3(-4.84,3.992,.755*s),Vector3(4.84,3.992,.755*s),.016,PATINATED,8)
	else:
		for z in [.844,.97,1.098,1.221]:
			block(0,3.828,s*z,9.618,.023,.029,COPPER)
		for j in range(-4,5):
			var x=PITCH*j
			disc(Vector3(x,3.856,s*.747),Y,.058,.104,COPPER,8)
			disc(Vector3(x,4.309,s*.782),Y,.042,.046,NICKEL,8)
			disc(Vector3(x,3.992,.755*s),X,.028,.075,FOUNDRY,8)
			disc(Vector3(x,3.856,.689*s),Z,.021,.023,BRASS,7)
			if j%2==0:
				# Retaining eyes that keep the long rail from looking unsupported.
				line(Vector3(x,3.883,.755*s),Vector3(x,3.992,.755*s),.027,PATINATED)
			if j==4:continue
			for m in range(4):
				var d=j*PITCH+m*.182
				block(d,3.813,s*1.037,.017,.015,.139,BRASS)
	for j in range(8):
		var x=(j-3.5)*PITCH
		var id=(j+int(s>0)*4)%7
		if id==1:continue
		if id in [2,6]:
			# Rolled woollen bedding, tied at each end, on the overhead rack.
			var p=Vector3(x+.047*cos(j*3.11),4.034,s*1.084)
			if not fine:
				var wool=dyed(LIBRARY[(id+j)%4],.931)
				wool.a=.81
				disc(p,X,.156,.675,wool,16)
				for ds in SIDES:
					disc(p+X*ds*.207,X,.162,.047,HIDE,16)
					disc(p+X*ds*.341,X,.136,.026,CANVAS,14)
			else:
				for ds in SIDES:
					var wound=[]
					for step in 28:
						var a=step*TAU/11.
						var r=.014+step*.0042
						wound.append(p+X*ds*.357+(Y*cos(a)+Z*sin(a))*r)
					stroke(wound,.0071,LINING)
					var lock=p+X*.207*ds-Y*.019-Z*s*.164
					k.box(lock,Vector3(.068,.054,.011),PATINATED)
					k.box(lock-Z*s*.011,Vector3(.043,.033,.013),HIDE)
					line(lock-Z*s*.019,lock-Z*s*.019+Y*.018,.009,TIN)
				line(p-X*.341+Y*.118-Z*s*.105,p+X*.341+Y*.118-Z*s*.105,.012,EDGE)
		else:
			var width=.603+.13*sin(j*2.71+s)
			var height=.247+.063*cos(j*3.41+s)
			suitcase(Vector3(x+.103*sin(j*2.09),3.876,1.057*s),s,width,height,.37,id,fine)

func suitcase(p:Vector3,s:float,w:float,h:float,d:float,id:int,fine:bool):
	k.push(p,(0. if s<0 else PI)+.044*sin(id*4.679+s))
	var col=CASES[id%CASES.size()]
	if not fine:
		var taper=.476 if id in [3,5] else .499
		loft([
			[0.,-w*.484,w*.484,d*.467,.051,.051,HIDE],
			[.021,-w*.5,w*.5,d*.499,.045,.045,col],
			[h*.589,-w*.5,w*.5,d*.5,.047,.047,HIDE],
			[h*.617,-w*.504,w*.504,d*.512,.051,.051,EBONY],
			[h*.643,-w*.504,w*.504,d*.512,.051,.051,HIDE],
			[h*.679,-w*.5,w*.5,d*.5,.048,.048,col],
			[h-.024,-w*taper,w*taper,d*.497,.055,.055,col],
			[h,-w*.456,w*.456,d*.445,.053,.053,dyed(col,1.073)]
		],3)
		for t in SIDES:
			block(w*.331*t,h*.5,d*.505,.043,h,.019,HIDE)
			block(w*.331*t,h,d*.007,.043,.017,d*.964,HIDE)
	else:
		for t in SIDES:
			var x=w*.331*t
			block(x,h*.617,d*.535,.063,.059,.024,PATINATED)
			block(x,h*.617,d*.576,.042,.037,.011,EBONY)
			block(x,h*.644,d*.593,.011,.033,.009,BRASS)
			for f in [.22,.338,.827]:
				disc(Vector3(x,h*f,d*.535),Z,.005,.006,BAKELITE,6)
			for y in [.031,h-.031]:
				block(w*.416*t,y,d*.505,.059,.042,.021,FOUNDRY)
				block(w*.484*t,y,d*.321,.023,.043,.094,FOUNDRY)
				disc(Vector3(w*.412*t,y,d*.538),Z,.008,.008,BRASS,6)
			disc(Vector3(.079*t,h+.008,0.),Y,.018,.021,FOUNDRY,8)
		var grip=[Vector3(-.079,h+.013,0.),Vector3(-.068,h+.038,0.),
			Vector3(-.046,h+.045,0.),Vector3(.046,h+.045,0.),
			Vector3(.068,h+.038,0.),Vector3(.079,h+.013,0.)]
		pipe(grip,.01,HIDE,6)
		if id%3==0 or id==4:
			var lean=.143*sin(id+s)
			k.push(Vector3(.038,h*.366,d*.512))
			var tag_colour=Color(.715,.627,.451,.81)
			block(0.,0.,0.,.127,.067,.007,tag_colour,Vector3(0,0,lean))
			block(-.004,.019,.005,.109,.011,.006,LINING,Vector3(0,0,lean))
			numbers(Vector3(-.009,-.006,.006),X,Y,"0"+str(id+1),.023,SAWN)
			disc(Vector3(.051,0.,.008),Z,.006,.008,TIN,7)
			k.pop()
	k.pop()

func curtains(x:float,s:float,j:int):
	# The gathered hems fold towards the room and are tied low. Some seats
	# have the roller blind lowered, leaving the fixed metal top sash exposed.
	var fabric=Color(.413,.185,.141,.81)
	var rod=Vector3(x,3.771,s*1.363)
	disc(rod,X,.018,1.132,COPPER,8)
	for t in SIDES:
		var edge=x+t*.499
		var phase=2.401*j+1.303*s+.968*t
		var width=.123+.031*cos(phase)
		var cloth=dyed(fabric,.933+.084*sin(phase))
		var rows=[]
		var shades=[]
		var sections=[[2.667,1.10],[2.682,1.13],[2.743,1.119],[2.902,.613],[2.947,.419],
			[3.012,.465],[3.131,.71],[3.374,.929],[3.706,1.384],[3.752,1.347]]
		for pair in sections:
			var row=[]
			var values=[]
			var y=pair[0]
			for i in 11:
				var f=i*.1
				var wave=16.784*f+phase*.6+sin((y-2.57)*6.+phase)*.384
				var depth=.018*pair[1]*cos(wave)+.003*cos(wave*2.6+phase)
				var trim=cos(f*9.3+phase)*.0078*(1.-smoothstep(2.67,2.92,y))
				var at=Vector3(edge-t*width*pair[1]*f,y+trim,s*(1.346+depth-.006*pair[1]))
				row.append(at)
				var hem=.819 if i in [0,10] or y<2.68 or y>3.72 else 1.
				values.append(dyed(cloth,hem*(1.-.119*cos(wave))))
			if t!=s:
				row.reverse()
				values.reverse()
			rows.append(row)
			shades.append(values)
		textile(rows,shades)
		block(edge-.029*t,2.974,1.322*s,.112,.056,.026,EDGE,Vector3(0,0,.12*t))
		disc(Vector3(edge-.041*t,2.964,1.296*s),Z,.023,.021,BRASS,8)
		for m in 3:
			var pos=Vector3(edge-t*width*m*.603,3.766,s*1.363)
			disc(pos,X,.024,.016,PATINATED,8)
			line(pos-Y*.013,pos-Y*.039-Z*(s*.024),.016,LINING)
	if (j+int(s>0))%3==0:
		var h=.147 if j%2 else .104
		block(x,3.764-h*.5,1.396*s,.882,h,.023,CANVAS)
		block(x,3.766-h,1.386*s,.876,.02,.031,WALNUT)
		var pull=Vector3(x+.257*s,3.693-h,1.371*s)
		line(Vector3(x+.257*s,3.765-h,1.375*s),pull,.009,COPPER)
		disc(pull,Y,.012,.02,HONEY,8)

func table(x:float,s:float,j:int,fine:bool):
	k.push(Vector3(x,2.59,1.312*s),0. if s<0 else PI)
	var id=(j+int(s>0)*3)%7
	if not fine:
		loft([
			[-.061,-.226,.226,.118,.032,.032,WALNUT],
			[-.033,-.231,.231,.127,.036,.036,BRASS],
			[-.021,-.231,.231,.127,.036,.036,HONEY],
			[0.,-.226,.226,.123,.035,.035,HONEY]
		],2)
		for t in SIDES:
			var p=Vector3(.143*t,-.061,.093)
			line(p,p-Y*.143-Z*.192,.021,COPPER)
		# Wall-mounted lamp on the mullion between facing passengers.
		block(0.,.68,-.075,.112,.238,.064,WALNUT)
		pipe([Vector3(0,.742,-.079),Vector3(0,.742,.024),Vector3(0,.703,.044),Vector3(0,.657,.044)],.016,BRASS,6)
		tube(Vector3(0,.557,.044),Vector3(0,.654,.044),.083,BRASS,12,.035)
		disc(Vector3(0,.546,.044),Y,.059,.037,MILK,12)
		disc(Vector3(0,.53,.044),Y,.038,.022,SHADED,12)
	else:
		for t in SIDES:
			block(.211*t,.004,0.,.012,.016,.215,WALNUT)
			disc(Vector3(.209*t,.011,-.087),Y,.006,.006,BRASS,6)
			block(.156*t,-.107,-.086,.051,.157,.015,FOUNDRY)
			disc(Vector3(.156*t,-.144,-.074),Z,.011,.013,PATINATED,6)
			disc(Vector3(.039*t,.771,-.04),Z,.009,.008,PATINATED,6)
		annulus(Vector3(0,.555,.044),X,Z,.086,.069,FOUNDRY,16)
		disc(Vector3(0,.612,.044),Y,.06,.009,PATINATED,14)
		disc(Vector3(0,.676,.044),Y,.043,.024,COPPER,10)
		if id in [0,2,3,5]:enamel_mug(Vector3(.117,0,.02),id)
		if id in [0,1,4,5]:
			# A stack of travel papers with embossed brass date stamps.
			k.push(Vector3(-.083,.004,-.017),-.091*j)
			block(0,.009,0,.188,.017,.119,LIBRARY[id%4])
			block(.001,.019,0,.179,.015,.116,CLOTH)
			block(.0,.029,0,.185,.006,.12,LIBRARY[id%4])
			block(-.076,.031,0,.019,.006,.118,EBONY)
			block(.019,.034,.014,.096,.005,.049,ENAMEL)
			block(.019,.037,.019,.072,.002,.007,WALNUT)
			if id in [1,4]:block(.112,.011,.018,.116,.009,.071,CLOTH,Vector3(0.,-.25,0.))
			k.pop()
		if id in [2,3,6]:
			k.push(Vector3(-.087,0,-.017))
			disc(Y*.105,Y,.051,.201,PETROL,12)
			disc(Y*.209,Y,.052,.023,BRASS,12)
			disc(Y*.242,Y,.041,.057,TIN,12)
			disc(Y*.079,Y,.053,.024,LINEN,12)
			stroke([Vector3(-.044,.194,0),Vector3(-.081,.184,0),Vector3(-.081,.13,0),Vector3(-.046,.13,0)],.011,EBONY)
			k.pop()
	k.pop()

func enamel_mug(p:Vector3,id:int):
	k.push(p,0. if id%2 else .349)
	var colour=ENAMEL if id%2 else TEAL
	disc(Y*.004,Y,.04,.008,BASALT,16)
	tube(Y*.007,Y*.092,.041,colour,18,.047,false)
	tube(Y*.087,Y*.096,.048,MARINE,20,.048,false)
	annulus(Y*.096,X,-Z,.048,.042,MARINE,20)
	tube(Y*.073,Y*.095,.041,LINEN,20,.042,false)
	disc(Y*(.077+.002*id),Y,.042,.003,Color(.214,.116,.063,.85),20)
	tube(Y*.013,Y*.018,.042,MARINE,18,-1.,false)
	var handle=[]
	for i in 12:
		var angle=lerpf(-PI*.61,PI*.61,i/11.)
		handle.append(Vector3(.05,.051,0.)+X*.025*cos(angle)+Y*.031*sin(angle))
	pipe(handle,.0046,colour,6)
	k.pop()
