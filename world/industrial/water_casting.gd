extends "res://world/architecture/room_tools.gd"
## Series 07 waterworks. All cast parts and the lettering share one mesh.
## Origin on the floor, front at +Z. The vertical wings are a cartridge on
## the left and a differential sight glass on the right.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const TWO=[-1.,1.]
const MOSS=Color(.163,.336,.316,.35)
const JADE=Color(.243,.437,.404,.35)
const DEEP=Color(.103,.212,.223,.35)
const SHADOW=Color(.108,.152,.158,.85)
const AZURE=Color(.123,.281,.364,.35)
const VERMILION=Color(.754,.206,.124,.35)
const GASKET=Color(.123,.133,.136,.85)
const PLATE=Color(.746,.694,.531,.56)
const NICKEL=Color(.769,.773,.705,.95)
const COPAL=Color(.667,.376,.178,.56)
const INK=Color(.074,.101,.104,.81)
const IVORY_INK=Color(.949,.849,.644,.81)
const PAINT=Color(.871,.794,.621,.35)
const PORCELAIN=Color(.855,.838,.781,.85)
const WHITE_GLASS=Color(.767,.633,.455,.60)
const INDIGO=Color(.082,.172,.229,.81)
const PIPE_X=-1.045
const GLASS_X=1.041
const GLASS_Z=.337
const LEVEL_MIN=.906
const LEVEL_SPAN=1.383
const DIAL_X=.419
const DIAL_Y=2.278
const DRUM_Y=1.693
const DRUM_Z=.312
const DRUM_PITCH=.114
const LIMIT=3500.
const PERCENT=120.

func band(x:float,y:float,z:float,w:float,h:float,r:float,t:float,col:Color,n:=5)->void:
	var a=corner_path(w,h,r,n)
	var b=corner_path(w-2.*t,h-2.*t,r-t,n)
	var p=Vector3(x,y,z)
	for i in a.size():
		var j=(i+1)%a.size()
		quad(p+Vector3(a[i].x,a[i].y,0),p+Vector3(a[j].x,a[j].y,0),p+Vector3(b[j].x,b[j].y,0),p+Vector3(b[i].x,b[i].y,0),col)

func head(x:float,y:float,z:float,r:float,col:Color=PLATE,hexagonal:=false)->void:
	if hexagonal:
		disc(x,y,z+.0007,r*1.33,BRONZE,12)
		k.tube(Vector3(x,y,z),Vector3(x,y,z+r*.593),r,col,6,r*.988)
		k.tube(Vector3(x,y,z+r*.593),Vector3(x,y,z+r*.75),r,col,6,.809*r)
	else:
		disc(x,y,z+.0007,r*1.174,GASKET,12)
		k.tube(Vector3(x,y,z),Vector3(x,y,z+.44*r),r,col,10,.829*r)
		flash(x,y,z+.51*r,r*1.271,r*.217,SHADE,sin(x*4.+y)*2.7)

func trim(x:float,y:float,z:float,w:float,h:float,r:float=.011,c:Color=PLATE)->void:
	for s in TWO:
		for t in TWO:head(x+s*w*.5,y+t*h*.5,z,r,c)

func sleeve(a:Vector3,v:Vector3,r:float,col:Color=COPPER)->void:
	k.tube(a-v*r*.58,a+v*r*.58,r*1.16,col,16)
	k.tube(a-v*r*.378,a+v*r*.378,r*1.244,BRONZE,8)
	for s in TWO:
		k.tube(a+v*r*.514*s,a+v*r*.679*s,r*1.19,PLATE,16)

# A quarter-round at each right angle replaces intersecting pipe ends.
func conduit(points:Array,rad:float,bend:float,col:Color=COPPER,sides:=14)->void:
	var path=[points[0]]
	for j in range(1,points.size()-1):
		var a=points[j]
		var u=(points[j-1]-a).normalized()
		var v=(points[j+1]-a).normalized()
		var rr=minf(bend,.479*minf(a.distance_to(points[j-1]),a.distance_to(points[j+1])))
		var c=a+(v+u)*rr
		for i in 8:
			var t=PI*.5*float(i)/7.
			path.append(c-rr*(v*cos(t)+u*sin(t)))
	path.append(points[-1])
	tubing(path,rad,col,sides)

func flange(p:Vector3,r:float,col:Color=BRONZE)->void:
	for s in TWO:
		k.tube(p+Y*r*.054*s,p+Y*r*.221*s,r,col,24)
	k.tube(p-Y*r*.051,p+Y*r*.051,r*.97,GASKET,24)
	for j in 8:
		var a=(j+.5)*TAU/8.
		var q=p+(X*cos(a)+Z*sin(a))*(.83*r)
		k.tube(q-Y*r*.321,q+Y*r*.336,r*.081,NICKEL,6)

func tap_wheel(x:float,y:float,z:float,r:float,paint:Color):
	k.push(Vector3(x,y,z))
	k.tube(-Z*r*.93,Z*r*.106,r*.159,BRONZE,14)
	k.tube(-Z*r*.143,Z*r*.107,r*.249,paint,14)
	var rim=[]
	for j in range(41):
		var a=j*TAU/40.
		rim.append((X*cos(a)+Y*sin(a))*r*(1.-.029*cos(5.*a)))
	tubing(rim,.092*r,paint,8)
	for j in 5:
		var a=TAU*j/5.+.133
		var p=(X*cos(a)+Y*sin(a))
		var q=Y*cos(a)-X*sin(a)
		tubing([p*r*.154-Z*r*.063,p*r*.377+q*r*.081-Z*r*.073,p*r*.625+q*r*.094,p*r*.953],.067*r,paint,8)
	head(0.,0.,r*.107,r*.145,NICKEL,true)
	k.pop()

func body()->void:
	# Broad feet and a thin brass rebate under the lower cabinet.
	for s in TWO:
		for t in TWO:
			var x=1.031*s
			var z=-.039+t*.389
			k.drum(x,.026,z,.114,.052,GASKET,20)
			k.drum(x,.073,z,.128,.059,TIN,18,.094)
	slab(0.,.135,-.018,2.552,.113,1.135,.136,DEEP,6)
	slab(0.,.195,-.018,2.511,.021,1.087,.126,PLATE,6)
	slab(0.,.235,-.018,2.461,.063,1.068,.123,MOSS,6)
	# High rear manifold; it remains visible between the copper risers.
	soft(0.,1.515,-.322,1.736,2.607,.519,.171,DEEP,7)
	slab(0.,1.298,-.187,1.534,2.168,.68,.117,MOSS,7)
	for s in TWO:
		soft(.747*s,1.484,-.056,.123,2.345,.531,.048,DEEP,5)
		soft(.736*s,1.052,.226,.142,1.524,.062,.048,TIN,5)
		soft(.736*s,1.062,.262,.053,1.49,.017,.025,PLATE,5)
		for j in 6:head(.736*s,.385+j*.219,.271,.014,BRONZE,true)
		# Stamped side panels behind the pipework.
		k.push(Vector3(s*.877,1.593,-.328),s*PI*.5)
		soft(0.,0.,0.,.38,2.145,.049,.077,MOSS,5)
		band(0.,0.,.026,.344,2.104,.069,.009,PAINT)
		for j in range(-4,5):
			soft(0.,.597+j*.066,.031,.26,.030,.023,.014,DEEP,2)
			k.block(0.,.603+j*.066,.046,.245,.011,.023,RIM,Vector3(-.2,0.,0.))
		trim(0.,0.,.027,.278,2.035,.016)
		k.pop()
	# Two service doors in the plinth. Distinct hinge knuckles and latch.
	soft(0.,.473,.167,1.435,.452,.157,.049,GASKET)
	for s in TWO:
		var x=.348*s
		soft(x,.473,.248,.682,.426,.071,.037,JADE,5)
		band(x,.473,.285,.632,.384,.023,.005,PLATE)
		for j in 8:
			var q=x+.118*s+(j-3.5)*.041
			soft(q,.471,.287,.024,.237,.012,.012,SHADOW,3)
			k.block(q-.007,.471,.296,.007,.215,.013,TIN,Vector3(0.,.357,0.))
		trim(x,.473,.285,.577,.327,.011)
		for j in [-1.,1.]:
			k.drum(s*.676,.478+j*.109,.299,.021,.109,TIN,12)
			k.drum(s*.676,.478+j*.109,.299,.022,.047,BRONZE,12)
		k.tube(Vector3(s*.125,.475,.285),Vector3(s*.125,.475,.324),.042,PLATE,16,.034)
		head(s*.125,.475,.325,.024,TIN)
		soft(s*.188,.476,.291,.047,.104,.015,.012,DEEP)
	# Cream apron with a recessed ribbed splashback.
	soft(0.,1.11,.126,1.404,.839,.157,.086,DEEP,6)
	soft(0.,1.11,.214,1.332,.781,.059,.082,PAINT,6)
	band(0.,1.111,.246,1.283,.734,.065,.009,BRONZE)
	soft(0.,1.116,.25,.755,.699,.034,.097,TIN,6)
	soft(0.,1.116,.27,.718,.666,.021,.084,AZURE,6)
	for j in range(-8,9):
		soft(j*.039,1.114,.282,.017,.508,.015,.008,DEEP,2)
	for s in TWO:
		for t in TWO:
			head(s*.591,1.107+t*.322,.249,.017,BRONZE)
		soft(s*.492,1.077,.246,.186,.499,.022,.057,MOSS,6)
		band(s*.492,1.077,.259,.165,.477,.05,.004,PLATE)
		trim(s*.492,1.078,.259,.084,.422,.008)
		var copy=["按","需"] if s<0. else ["取","水"]
		for j in 2:lettering(copy[j],s*.492,1.146-j*.137,.26,.116,IVORY_INK,true,.128)
	# The head is slightly wider than the cabinet below.
	soft(0.,2.176,-.01,1.737,1.359,.619,.152,DEEP,8)
	soft(0.,2.178,.279,1.701,1.331,.105,.152,JADE,8)
	band(0.,2.178,.334,1.648,1.276,.126,.009,PAINT,7)
	band(0.,2.178,.335,1.612,1.24,.111,.004,PLATE,7)
	for j in range(-4,5):
		head(j*.163,2.762,.336,.013)
		head(j*.163,1.586,.336,.011)
	for s in TWO:
		for j in range(6):head(.763*s,1.669+j*.207,.336,.012)
	soft(0.,2.843,-.034,1.511,.388,.528,.106,MOSS,6)
	soft(0.,2.896,.198,1.373,.325,.185,.104,DEEP,6)
	# Three stepped ridges against the top of the case.
	for j in 3:
		slab(0.,3.048+j*.026,.024,1.237-j*.154,.029,.548-.044*j,.064,BRONZE if j==1 else MOSS,5)
	soft(0.,2.916,.303,1.309,.273,.071,.073,PLATE,6)
	soft(0.,2.916,.337,1.263,.233,.025,.058,INDIGO,6)
	band(0.,2.916,.352,1.222,.201,.046,.0045,GOLD,6)
	trim(0.,2.916,.353,1.14,.132,.011,NICKEL)
	lettering("第 七 地 壳 城",0.,2.92,.354,.136,IVORY_INK,true,.882)
	for s in TWO:
		for j in [-1.,0.,1.]:
			panel(.501*s,2.915+j*.018,.354,.063-.016*absf(j),.006,PLATE)
	# Oval incandescent telltale in a projecting metal hood.
	soft(0.,2.733,.352,.385,.062,.045,.026,BRONZE,5)
	soft(0.,2.733,.379,.329,.039,.014,.018,WHITE_GLASS,5)

func plumbing()->void:
	# Twin vertical trunks sit behind the glass and the filter. End plates
	# carry the actual couplers, so no pipe floats in the gap behind a dial.
	for s in TWO:
		var x=1.217*s
		conduit([Vector3(x,.229,-.201),Vector3(x,2.747,-.201),Vector3(.571*s,2.747,-.201)],.069,.192,COPAL,18)
		for y in [.331,.901,2.197]:flange(Vector3(x,y,-.201),.118)
		for y in [.51,1.439,2.449]:
			sleeve(Vector3(x,y,-.201),Y,.073,BRONZE)
			k.block(1.082*s,y,-.268,.421,.069,.081,TIN)
		conduit([Vector3(1.043*s,.601,.172),Vector3(1.043*s,.601,-.371),Vector3(.683*s,.601,-.371)],.054,.133)
		k.tube(Vector3(x,.283,-.201),Vector3(x,.211,-.201),.129,TIN,22)
		# Narrow return above the machine, on wall lugs.
		conduit([Vector3(1.053*s,2.412,.121),Vector3(1.053*s,2.864,.121),Vector3(.605*s,2.864,.121)],.042,.139,COPPER,14)
		sleeve(Vector3(.791*s,2.864,.121),X,.043)
		sleeve(Vector3(1.053*s,2.608,.121),Y,.045)
		var color=VERMILION if s<0. else JADE
		for y in [.46,.748]:
			soft(1.032*s,y,.032,.318,.068,.424,.032,DEEP,3)
		k.drum(1.032*s,.483,.204,.077,.487,COPAL,18)
		flange(Vector3(1.032*s,.317,.204),.107,TIN)
		sleeve(Vector3(1.032*s,.724,.204),Y,.078)
		k.tube(Vector3(1.032*s,.537,.205),Vector3(1.032*s,.537,.357),.102,BRONZE,18,.074)
		k.tube(Vector3(1.032*s,.537,.325),Vector3(1.032*s,.537,.381),.069,COPPER,8)
		tap_wheel(1.032*s,.537,.458,.148,color)
	# Filter shell, porcelain bands and a replaceable carbon cartridge.
	k.push(Vector3(PIPE_X,0.,.121))
	lathe(0.,0.,0.,[
		[.694,.081],[.777,.106],[.838,.151],[.872,.158,BRONZE],
		[.914,.161],[.957,.167,JADE],[2.199,.167,COPPER],
		[2.246,.174,BRONZE],[2.311,.162],[2.353,.149],
		[2.393,.123],[2.43,.076],[2.522,.073]
	],COPAL,32)
	for y in [.911,2.289]:flange(Vector3(0.,y,0.),.197)
	for y in [1.092,1.197,1.982,2.122]:
		k.drum(0.,y,0.,.176,.036,PLATE,28)
		k.drum(0.,y+.026,0.,.172,.009,MOSS,28)
		k.drum(0.,y-.026,0.,.172,.009,MOSS,28)
	for s in TWO:
		k.drum(.142*s,1.591,.114,.013,1.275,NICKEL,10)
		for y in [1.09,1.998]:
			k.block(.134*s,y,.129,.045,.051,.039,BRONZE)
			head(.132*s,y,.153,.012,NICKEL,true)
	soft(0.,1.591,.157,.192,.575,.033,.039,BRONZE,6)
	soft(0.,1.591,.175,.171,.544,.014,.025,PAINT,5)
	for j in 3:lettering(["净","水","筒"][j],0.,1.769-j*.104,.184,.086,INDIGO,true)
	panel(0.,1.49,.184,.108,.006,COPAL)
	lettering("07",0.,1.422,.184,.112,AZURE,false,.11)
	trim(0.,1.591,.184,.124,.493,.009,TIN)
	# Thin copper pressure line bends around the outside edge of the vessel.
	conduit([Vector3(-.129,1.048,.04),Vector3(-.248,1.048,.04),Vector3(-.248,2.127,.04),Vector3(-.123,2.127,.04)],.021,.073,PLATE,12)
	for y in [1.178,1.983]:sleeve(Vector3(-.248,y,.04),Y,.022)
	k.pop()

func glass_frame()->void:
	# Scale is % of the current daily supply, with 20% physical headroom.
	# The liquid column sits ahead of the grey backing. It never masks ticks.
	k.push(Vector3(GLASS_X,0.,GLASS_Z))
	soft(.041,1.603,-.205,.437,1.846,.198,.071,DEEP,6)
	soft(.13,1.599,-.079,.268,1.572,.112,.039,JADE,5)
	soft(.16,1.598,-.014,.188,1.512,.038,.024,IVORY_INK,5)
	band(.164,1.596,.006,.158,1.477,.017,.004,TIN)
	soft(-.012,1.599,-.104,.199,1.453,.019,.024,SHADOW,5)
	for j in range(61):
		var y=LEVEL_MIN+LEVEL_SPAN*float(j)/60.
		var w=.067 if j%10==0 else (.05 if j%5==0 else .025)
		var shade=INK_RED if j>=50 else INDIGO
		panel(.094+w*.5,y,.008,w,.009 if j%5==0 else .004,shade)
		if j%10==0:lettering(str(j*2),.196,y,.009,.048,shade,false,.069)
	var high=LEVEL_MIN+LEVEL_SPAN
	for y in [LEVEL_MIN-.045,high+.045]:
		# Paired collars hold the tube at both ends.
		k.tube(Vector3(0.,y,-.261),Vector3(0.,y,0.),.076,BRONZE,16)
		k.drum(0.,y,0.,.124,.077,BRONZE,24)
		k.drum(0.,y,0.,.126,.043,PLATE,24)
		var dir=1. if y<1. else -1.
		k.drum(0.,y+.03*dir,0.,.109,.028,GASKET,24)
		for t in TWO:
			k.block(.097*t,y,.043,.057,.045,.083,COPAL)
			head(.119*t,y,.087,.012,PLATE,true)
	for s in TWO:
		k.drum(.087*s,1.597,.099,.008,1.495,BRONZE,12)
		k.drum(.087*s,.852,.099,.016,.059,NICKEL,8)
		k.drum(.087*s,2.335,.099,.016,.059,NICKEL,8)
	# A red wire circles the 100% line and survives motion of the float.
	var full=LEVEL_MIN+LEVEL_SPAN*100./PERCENT
	for y in [full-.004,full+.004]:
		k.tube(Vector3(0.,y-.002,0.),Vector3(0.,y+.002,0.),.094,VERMILION,32,-1.,false)
	soft(.024,2.47,-.067,.391,.159,.154,.037,BRONZE,5)
	soft(.024,2.47,.013,.367,.136,.019,.028,INDIGO,5)
	trim(.024,2.47,.025,.311,.087,.008,NICKEL)
	lettering("取用率",.024,2.485,.025,.061,IVORY_INK,true,.245)
	lettering("%",.024,2.426,.025,.042,IVORY_INK,false)
	k.pop()

func fountain()->void:
	# Stainless drip tray with a trapped waste line and pierced grid.
	soft(0.,.778,.259,.691,.113,.107,.024,BRONZE,4)
	for s in TWO:
		tubing([Vector3(s*.266,.652,.259),Vector3(s*.266,.669,.301),Vector3(s*.266,.762,.516),Vector3(s*.266,.785,.566)],.018,BRONZE,10)
		head(s*.266,.658,.293,.018,PLATE,true)
	conduit([Vector3(0.,.79,.479),Vector3(0.,.672,.479),Vector3(0.,.672,.251)],.024,.059,TIN,12)
	slab(0.,.789,.447,.649,.059,.367,.064,BRONZE,6)
	slab(0.,.813,.447,.655,.047,.373,.063,NICKEL,6)
	slab(0.,.837,.447,.608,.013,.33,.049,SHADOW,6)
	for j in range(-9,10):
		var zlen=.253 if abs(j)>7 else .295
		slab(j*.03,.845,.446,.02,.009,zlen,.009,RIM,3)
	for q in [.364,.552]:
		k.block(0.,.841,q,.54,.013,.014,PLATE)
	for s in TWO:
		k.drum(.24*s,.8501,.496,.009,.0033,BRONZE,8)
		k.block(.24*s,.852,.496,.013,.00065,.0018,GASKET,Vector3(.0,s*.7,.0))
		# Rolled lip and drain sockets for the removable grille.
		k.block(.301*s,.838,.447,.014,.011,.244,PLATE)
		k.block(.0,.838,.447+s*.16,.506,.011,.016,PLATE)
		head(.314*s,.778,.31,.012,PLATE,true)
		for side_z in TWO:
			var turn_path=[]
			for j in 6:
				var a=PI*.1*j
				turn_path.append(Vector3(s*(.25+.05*cos(a)),.838,.447+side_z*(.122+.039*sin(a))))
			tubing(turn_path,.0063,PLATE,6)
	for j in 18:
		var x=([3,-4,5,-6,2,-3][j%6])*.03+.004*sin(j*4.5)
		var z=.459+.095*sin(1.647*j)
		var s=.004+.0025*cos(j*3.31)
		oval(x,.84958,z,s,.0013,s*1.52,grain(PLATE,.919),7,4)
		if j%3==0:
			oval(x,.84968,z,s*.91,.0034,s*1.25,Color(.447,.603,.632,.26),8,5)
	k.drum(0.,.729,.479,.036,.022,BRONZE,8)
	k.drum(0.,.745,.479,.039,.013,NICKEL,16)
	# A four-lobed hand tap and bent nickel spout over the cup.
	k.push(Vector3(0.,1.273,.283))
	k.tube(-Z*.035,Z*.026,.099,BRONZE,32,.092)
	k.tube(Z*.023,Z*.056,.061,PLATE,24,.039)
	k.tube(Z*.047,Z*.134,.034,COPPER,18)
	sleeve(Z*.076,Z,.033)
	k.drum(0.,.005,.135,.052,.094,BRONZE,16)
	k.drum(0.,.056,.135,.042,.025,PLATE,8)
	k.drum(0.,.084,.135,.013,.034,NICKEL,12)
	k.drum(0.,.105,.135,.031,.023,AZURE,16)
	for j in 4:
		var a=j*PI*.5+.29
		var p=(X*cos(a)+Z*sin(a))
		var root=Vector3(0.,.105,.135)
		k.tube(root+p*.026,root+p*.091,.012,NICKEL,12,.014)
		var tip=root+p*.092
		oval(tip.x,tip.y,tip.z,.037,.036,.042,PORCELAIN,12,8)
	conduit([Vector3(0.,0.,.148),Vector3(0.,0.,.243),Vector3(0.,-.117,.243)],.025,.057,NICKEL,18)
	k.drum(0.,-.116,.243,.033,.039,PLATE,18)
	k.drum(0.,-.139,.243,.027,.013,TIN,20)
	# Recessed aerator, knurled brass sleeve and retaining lip.
	k.drum(0.,-.144,.243,.019,.003,INK,18)
	lathe(0.,-.151,.243,[[.004,.017],[.0,.017],[.0,.026],[.004,.028],[.011,.027]],NICKEL,24)
	k.drum(0.,-.097,.243,.034,.004,BRONZE,24)
	for j in 24:
		var a=TAU*j/24.
		var base=Vector3(.03286*cos(a),-.116,.243+.03286*sin(a))
		k.tube(base-Y*.012,base+Y*.012,.00135,grain(BRONZE,1.03),5,-1.,false)
	for j in 4:
		var a=.785+PI*.5*j
		head(.077*cos(a),.077*sin(a),.026,.008,BRONZE)
	k.pop()
	k.push(Vector3(0.,.8495,.526),-.108)
	cup()
	k.pop()

func cup()->void:
	# Hollow white enamel cup. Distinct inner and outer lips, cobalt band
	# and a tiny transfer-print emblem on its front.
	lathe(0.,0.,0.,[
		[.0019,0.],[.0019,.043],[.000,.044,AZURE],[.000,.048],[.004,.054],[.013,.06],[.024,.06],
		[.116,.063],[.122,.064,AZURE],[.126,.067,AZURE],
		[.131,.067,AZURE],[.133,.065,AZURE],[.133,.061,AZURE],
		[.13,.059],[.021,.056],[.012,.049],[.012,0.]
	],PORCELAIN,36)
	var water=Color(.224,.399,.406,.26)
	k.tube(Vector3(0.,.037,0.),Vector3(0.,.039,0.),.056,water,32)
	lathe(.0,.0,.0,[[.039,.0544],[.0395,.0558],[.041,.05662]],grain(water,1.308),32)
	for y in [.02,.111]:k.tube(Y*y,Y*(y+.002),.0609 if y<.1 else .0632,AZURE,36,-1.,false)
	var handle=[Vector3(.058,.102,0.),Vector3(.072,.106,0.)]
	for i in range(13):
		var a=PI*.5-PI*i/12.
		handle.append(Vector3(.083+.03*cos(a),.067+.04*sin(a),0.))
	handle.append(Vector3(.072,.029,0.))
	handle.append(Vector3(.057,.034,0.))
	tubing(handle,.007,PORCELAIN,10)
	for y in [.032,.103]:
		oval(.061,y,.0,.016,.026,.023,grain(PORCELAIN,.956),12,7)
	# A few breaks in the enamel follow the rim. The slightly wider
	# oxidised edge and the steel core are separate curved sections.
	for j in 7:
		var a=j*1.728-.79
		var b=.032+.023*sin(j*3.978)
		for layer in 2:
			var w=b*(1.28-.38*layer)
			var h=.0029-.0012*layer
			var r=.0671+.00019*layer
			var col=BRONZE if layer==0 else GASKET
			var mid=Vector3(sin(a)*r,.1287,cos(a)*r)
			var right=Vector3(sin(a+w)*r,.1297,cos(a+w)*r)
			var left=Vector3(sin(a-w)*r,.1281,cos(a-w)*r)
			quad(left,mid-Y*h,right,mid+Y*h*.731,col)
	# Circular seal conforms to the wall instead of floating on a plane.
	var start=k.v.size()
	disc(0.,.068,0.,.023,AZURE,32)
	ring_z(0.,.068,.0003,.019,.019,.0003,.0179,.0179,PORCELAIN,28)
	lettering("七",0.,.068,.00061,.023,PORCELAIN,true,.024)
	var inv=k.frame.affine_inverse()
	for j in range(start,k.v.size()):
		var p=inv*k.v[j]
		var r=.06+(p.y-.024)*.003/.092
		var phi=p.x/r
		k.v[j]=k.frame*Vector3((r+p.z+.00038)*sin(phi),p.y,(r+p.z+.00038)*cos(phi))
		k.n[j]=k.frame.basis*Vector3(sin(phi),0.,cos(phi))
