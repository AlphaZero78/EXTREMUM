extends "res://world/industrial/water_casting.gd"
## Static clockwork, moving counters, hands and glass are separate parts.
## Round scales run clockwise over 270 degrees from the lower left corner.
const STEPS=10
const STEP=TAU/STEPS
const PLUM=Color(.481,.136,.102,.81)
const WASH=Color(.38,.539,.545,.81)
const DIAL_LIGHT=Color(.93,.857,.709,.81)
const DIAL_DARK=Color(.097,.186,.193,.81)
const ARM_RED=Color(.803,.153,.112,.81)
const ARM_WARM=Color(.991,.662,.301,.81)
const POINTER_START=PI*1.25
const SWEEP=PI*1.5
const LENS_R=.319

func fresh()->void:
	bind(F.new(714),"seventh",true)

func assemble()->ArrayMesh:
	fresh()
	body()
	plumbing()
	glass_frame()
	fountain()
	for s in TWO:
		k.push(Vector3(s*DIAL_X,DIAL_Y,0.))
		dial(s>0.)
		k.pop()
		k.push(Vector3(s*DIAL_X,DRUM_Y,0.))
		register_frame(s>0.)
		k.pop()
	# Alignment mark stamped on the central casting.
	soft(0.,2.007,.356,.126,.177,.065,.037,BRONZE,5)
	soft(0.,2.007,.391,.101,.152,.013,.028,DEEP,5)
	lettering("07",0.,2.012,.4,.059,IVORY_INK,false,.075)
	for t in TWO:head(0.,2.006+.057*t,.399,.006)
	return k.finish()

func dial(demand:bool)->void:
	var plate=DIAL_DARK if demand else DIAL_LIGHT
	var lettering_color=IVORY_INK if demand else INDIGO
	var ruling=PLATE if demand else NICKEL
	var bevel_color=COPPER if demand else BRONZE
	# Independent cases. The demand meter has a faceted, pinned surround.
	if demand:
		soft(0.,0.,.347,.761,.761,.084,.144,DEEP,7)
		band(0.,0.,.392,.736,.736,.129,.012,COPAL,7)
		trim(0.,0.,.393,.625,.625,.018,NICKEL)
	else:
		k.tube(Z*.309,Z*.39,.397,DEEP,64,.388)
		ring_z(0.,0.,.388,.388,.388,.396,.375,.375,PLATE,72)
		for i in 16:
			var a=TAU*(i+.5)/16.
			head(.38*cos(a),.38*sin(a),.396,.009,NICKEL)
	k.tube(Z*.375,Z*.433,.372,bevel_color,72,.365)
	k.tube(Z*.413,Z*.451,.357,GASKET,72,.352)
	# Stepped lathed brass edges and a dark rebate behind the lens.
	ring_z(0.,0.,.423,.371,.371,.446,.379,.379,bevel_color,80)
	ring_z(0.,0.,.446,.379,.379,.471,.378,.378,ruling,80)
	ring_z(0.,0.,.471,.378,.378,.493,.365,.365,bevel_color,80)
	ring_z(0.,0.,.493,.365,.365,.497,.342,.342,ruling,80)
	ring_z(0.,0.,.497,.342,.342,.489,.334,.334,bevel_color,80)
	ring_z(0.,0.,.489,.334,.334,.477,.323,.323,GASKET,80)
	ring_z(0.,0.,.477,.323,.323,.453,.321,.321,BRONZE,80)
	ring_z(0.,0.,.453,.321,.321,.452,.311,.311,NICKEL,80)
	for j in range(10 if demand else 8):
		var a=TAU*(j+.5)/(10. if demand else 8.)
		head(.354*cos(a),.354*sin(a),.497,.0095,BRONZE if demand else TIN)
	disc(0.,0.,.453,.312,plate,80)
	var ink_z=.454
	ring_z(0.,0.,ink_z,.3,.3,ink_z,.297,.297,lettering_color,80)
	ring_z(0.,0.,ink_z,.25,.25,ink_z,.248,.248,lettering_color,70,-PI*.25,PI*1.25)
	# Index graduations every 50 units. The printed labels are full values.
	for j in 71:
		var t=POINTER_START-SWEEP*j/70.
		var u=Vector2(cos(t),sin(t))
		var len=.043 if j%10==0 else (.033 if j%5==0 else .017)
		var p=u*(.294-len*.5)
		flash(p.x,p.y,ink_z,.009 if j%10==0 else .0055,len,lettering_color,t+PI*.5)
		if j%10==0:
			var q=u*.211
			lettering(str(j*50),q.x,q.y,.455,.041,lettering_color,false,.103)
		elif j%5==0:
			disc(.24*u.x,.24*u.y,.455,.0037,lettering_color,8)
	# An inner fine scale and two jewelled pivot screws.
	ring_z(0.,0.,.454,.154,.154,.454,.151,.151,WASH if demand else BRONZE,64,-PI*.067,PI*1.067)
	for j in range(36):
		var a=PI*j/35.
		flash(.143*cos(a),.143*sin(a),.454,.009 if j%5 else .017,.002,lettering_color,a)
	for s in TWO:
		head(s*.103,-.079,.455,.0095,ruling)
	# Lettering in the unused lower quadrant cannot be obscured by the tip.
	lettering("取 用" if demand else "日 供",0.,-.126,.455,.069,lettering_color,true,.143)
	panel(0.,-.176,.455,.128,.003,lettering_color)
	lettering("份 / 日",0.,-.211,.455,.034,lettering_color,false,.114)
	for s in TWO:
		panel(s*.092,-.212,.455,.035,.0025,lettering_color)
		disc(s*.117,-.212,.455,.005,lettering_color,10)
	if demand:
		for j in range(3):
			panel(0.,-.247-j*.008,.455,.062-j*.018,.003,PLATE)
	else:
		disc(0.,-.255,.455,.009,ARM_RED,12)
	# A fixed spindle through the hub, with the rotating hand beneath its cap.
	k.tube(Z*.454,Z*.477,.033,bevel_color,24)
	k.tube(Z*.478,Z*.485,.025,ruling,24,.023)
	k.tube(Z*.483,Z*.489,.012,GASKET,20)
	head(0.,0.,.489,.0085,ruling)
	for side in TWO:
		k.tube(Vector3(.218*side,-.193,.454),Vector3(.218*side,-.193,.472),.009,BRONZE,12)

func register_frame(demand:bool)->void:
	# Each roller is a full ten-facet wheel. The lip of the painted slot
	# comes forward just enough to conceal the adjacent numerals.
	soft(0.,-.017,.369,.652,.446,.159,.059,DEEP,5)
	soft(0.,0.,.407,.69,.346,.118,.042,MOSS,5)
	for side in TWO:
		soft(0.,side*.151,.464,.584,.028,.023,.012,BRONZE,3)
		panel(0.,side*.151,.477,.511,.005,PLATE)
		head(side*.31,.138,.47,.012,PLATE)
		head(side*.31,-.138,.47,.012,PLATE)
	soft(0.,0.,.383,.704,.295,.172,.041,DEEP,5)
	soft(0.,0.,.467,.678,.278,.044,.035,BRONZE,4)
	soft(0.,0.,.482,.631,.226,.029,.027,JADE if demand else AZURE,4)
	band(0.,0.,.498,.604,.204,.019,.005,PLATE)
	# Flanged dividers separate the four visible faces.
	for side in TWO:
		soft(0.,side*.081,.512,.518,.046,.025,.008,GASKET,3)
		soft(.248*side,0.,.513,.041,.176,.028,.009,GASKET,3)
		soft(.271*side,0.,.506,.03,.164,.025,.008,BRONZE,3)
		head(.272*side,0.,.519,.009,PLATE)
		panel(0.,side*.084,.527,.467,.004,PLATE)
		for s in TWO:head(.324*side,.088*s,.49,.012,NICKEL,true)
	for j in range(-2,3):
		var x=j*DRUM_PITCH
		k.block(x,0.,.507,.009,.119,.017,GASKET)
		k.block(x,0.,.517,.0038,.119,.003,BRONZE)

func counter(demand:bool)->ArrayMesh:
	fresh()
	k.tube(-X*.056,X*.056,.191,GASKET,40)
	var lettering_color=DIAL_LIGHT if demand else INDIGO
	var face_color=INK if demand else DIAL_LIGHT
	var apothem=.194
	for i in STEPS:
		k.push(Vector3.ZERO)
		turn(X,-STEP*i)
		panel(0.,0.,apothem,.109,2.*apothem*tan(STEP*.5),face_color)
		lettering(str(i),0.,0.,apothem+.0012,.122,lettering_color,false,.082)
		for s in TWO:panel(s*.05,0.,apothem+.0006,.002,2.*apothem*tan(STEP*.5),WASH if demand else BRONZE)
		k.pop()
	return k.finish()

func hand(demand:bool)->ArrayMesh:
	fresh()
	var hue=ARM_WARM if demand else ARM_RED
	var spine=PLATE if demand else PLUM
	# Local +X is the indicating end. Counterweight on the other side.
	k.tube(-Z*.004,Z*.004,.042,spine,24)
	k.tube(Vector3(-.078,0.,-.003),Vector3(-.078,0.,.004),.024,spine,20)
	disc(-.078,0.,.005,.013,GASKET if demand else IVORY_INK,18)
	panel(-.042,0.,.002,.063,.018,spine)
	var shape=[[.009,.015],[.042,.015],[.224,.006],[.262,.003],[.291,0.],[.262,-.003],[.224,-.006],[.042,-.015],[.009,-.015]]
	if demand:shape=[[.008,.009],[.128,.009],[.227,.015],[.267,.005],[.292,0.],[.267,-.005],[.227,-.015],[.128,-.009],[.008,-.009]]
	var c=Vector3(.148,0.,.004)
	for j in shape.size():
		var p=Vector3(shape[j][0],shape[j][1],.004)
		var q=Vector3(shape[j-1][0],shape[j-1][1],.004)
		tri(c,p,q,hue)
		quad(q,p,p-Z*.007,q-Z*.007,spine)
	panel(.122,0.,.0045,.148,.003,IVORY_INK if not demand else GASKET)
	return k.finish()

func glazing()->ArrayMesh:
	fresh()
	# Two shallow domes reflect a strip of ceiling light. The scale, pointer,
	# stop pins and spindle all sit physically behind the front pane.
	for s in TWO:
		var p=Vector3(s*DIAL_X,DIAL_Y,.481)
		for j in 9:
			var r=LENS_R*j/9.
			var r2=LENS_R*(j+1)/9.
			var z=.038*(1.-pow(r/LENS_R,2.))
			var z2=.038*(1.-pow(r2/LENS_R,2.))
			for i in 64:
				var a=i*TAU/64.
				var b=(i+1)*TAU/64.
				var u=X*cos(a)+Y*sin(a)
				var v=X*cos(b)+Y*sin(b)
				var first=k.v.size()
				if j==0:k.tri(p+Z*z,p+u*r2+Z*z2,p+v*r2+Z*z2,DIAL_LIGHT)
				else:k.quad(p+u*r+Z*z,p+u*r2+Z*z2,p+v*r2+Z*z2,p+v*r+Z*z,DIAL_LIGHT)
				for q in range(first,k.v.size()):
					var d=k.v[q]-p
					k.n[q]=Vector3(d.x*.747,d.y*.747,1.).normalized()
	var x0=Vector3(GLASS_X,LEVEL_MIN-.024,GLASS_Z)
	k.tube(x0,x0+Y*(LEVEL_SPAN+.048),.091,GLAZE,48,-1.,false)
	return k.finish()

func liquid()->ArrayMesh:
	fresh()
	# The opaque liquid sits inside its own transparent glass envelope.
	# Move the surface separately so that the meniscus never stretches.
	var p=Vector3(.0,-.008,0.)
	k.tube(p,Y,.085,Color(.094,.596,.699,.85),44)
	return k.finish()

func float_cap()->ArrayMesh:
	fresh()
	k.drum(0.,0.,0.,.086,.009,Color(.447,.858,.85,.85),36)
	k.drum(0.,.005,0.,.084,.008,WHITE_GLASS,36)
	k.drum(0.,.013,0.,.078,.012,BRONZE,36,.073)
	k.drum(0.,.022,0.,.069,.011,PAINT,36)
	k.drum(0.,.029,0.,.056,.009,BRONZE,36,.037)
	return k.finish()
