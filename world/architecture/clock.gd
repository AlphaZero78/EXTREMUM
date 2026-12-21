extends "res://world/architecture/civic.gd"
## The clock hands are animated by town.gd. Their pivot in this local frame
## is (0,9.22,6.43). Nothing on the dial projects beyond local z=6.36.

func station_house()->void:
	# Two office wings and two lower glazed baggage halls.
	for s in [-1.,1.]:
		var cx=s*7.119
		k.push(Vector3(cx,0,0))
		rooms(0,8.639,8.68,2,.436,3.019,CLAY,SOOT,3,21,false)
		roof(8.645,8.68,6.603,2.148,1.13,PITCH,CLAY,.29,.597)
		dormer(0.,7.101,2.697,2.639,1.503,2.153,LEAD,F.BRICK2,2,3)
		chimney(2.46*s,-1.026,7.492,2.332,false,2)
		if not fine:
			for i in [-1.,1.]:
				k.block(i*1.417,3.424,4.355,.238,6.189,.344,SOOT)
				k.block(i*1.417,.682,4.441,.448,1.34,.354,F.STONE)
				k.block(i*1.417,5.982,4.444,.412,.367,.355,SHELL)
			k.block(0,3.408,4.77,8.528,.16,1.254,VERDIGRIS,Vector3(.173,0,0))
			k.block(0,3.316,5.397,8.53,.12,.121,F.IRON)
		for j in [-1.,1.]:brace(j*3.584,3.384,4.339,1.048,TIN,.68)
		k.pop()
		k.push(Vector3(s*16.813,0.0,-.203))
		baggage(s)
		k.pop()
	clocktower()
	for side in [-1.,1.]:
		wheel_relief(side)

func wheel_relief(side:float)->void:
	# A cast sun and wheel on the two blind sides of the old dispatch
	# tower. The running face still has just one pair of moving hands.
	k.push(Vector3(side*2.786,9.172,3.463),PI*.5*side)
	if not fine:
		k.tube(Vector3(.0,.0,-.034),Vector3(.0,.0,.14),1.714,SOOT,20,1.558)
		disc(.0,.0,.152,1.511,LAPIS,24)
		for j in 8:
			var a=PI*j/4.
			flash(1.221*cos(a),1.221*sin(a),.174,.309,.083,BRONZE,a)
		strap(0.,.0,.168,1.511,1.511,.121,.082,SHELL,24,.0,TAU)
		strap(0.,.0,.166,1.138,1.138,.133,.09,COPPER,24,.0,TAU)
		for j in 7:
			var a=(j+1)*PI/8.
			flash(.794*cos(a),.794*sin(a),.183,.437,.117,GOLD,a)
		disc(.0,.0,.186,.513,GOLD,18)
		panel(.0,-.407,.194,1.774,.869,LAPIS)
		for j in 3:
			k.block(0.,-j*.218,.241,1.979-.205*j,.139,.098,PALE)
		k.block(0.,-1.802,.118,3.954,.199,.349,SHELL)
	else:
		for i in range(16):
			var a=TAU*i/16.
			disc(1.463*cos(a),1.463*sin(a),.255,.038,BRONZE,8)
		k.block(.0,-1.934,.21,3.591,.09,.216,BRONZE)
	k.pop()

func baggage(side:float)->void:
	var w=10.443
	var z=3.618
	var y=5.283
	if not fine:
		k.block(0,.28,0,w+.1,.62,2*z+.19,BASALT)
		k.block(0,y*.5,0,w-.521,y,2*z-.512,grain(SOOT,.39))
		k.block(0,y-.173,0,w+.138,.27,2*z+.176,SOOT)
	for face in 4:
		k.push(Vector3.ZERO,face*PI*.5)
		var main=face%2==0
		var width=w if main else z*2.
		var wall=z if main else w*.5
		k.push(Vector3(0,0,wall))
		var span=width/3.
		for i in [-1.,0.,1.]:
			var cx=i*span
			if main and i==0:
				if not fine:wall_cell(cx,2.916,span,4.736,cx,2.218,2.804,3.338,F.BRICK2)
				wood_door(cx,.554,2.804,3.338,LAPIS,true)
			else:
				if not fine:wall_cell(cx,2.916,span,4.736,cx,2.766,span*.732,2.981,F.BRICK2)
				windowed(cx,2.766,span*.732,2.981,span,F.BRICK2,82,F.IRON,3 if face==0 else 1,.475)
			if not fine:
				var ax=cx-span*.5
				k.block(ax,2.561,.032,.336,5.22,.32,SOOT)
				k.block(ax,.633,.026,.47,1.338,.461,F.STONE)
				k.block(ax,4.863,.081,.511,.285,.459,SHELL)
		if main:steps(3.24,0.,.554,.794,3,true)
		k.pop()
		k.pop()
	roof(w,z*2.,5.401,1.431,2.023,VERDIGRIS,SOOT,.207,.531)
	if not fine:
		k.block(0.,4.465,z+.496,10.39,.156,1.369,PITCH,Vector3(.143,0,0))
		k.block(0.,4.369,z+1.177,10.514,.16,.11,LAPIS)
	for i in [-1.,1.]:
		brace(1.721*i,4.39,z,1.132,F.IRON,.671)
		drain(i*4.866,5.448,z,.284)
		sconce(i*1.741,3.614,z+.319,.146)
	flue(side*3.722,-1.045,5.814,1.715,.17,TIN)

func clocktower() ->void:
	var front=5.841
	if not fine:
		k.block(0.,5.708,3.201,5.592,11.514,4.689,SOOT)
		k.block(0.,.243,3.333,5.808,.564,5.193,F.STONE)
		k.block(0.,6.493,3.333,5.751,.231,5.152,F.CREAM)
		k.block(0.,6.658,3.333,5.933,.149,5.283,BLUEGRAY)
		k.block(0.,11.617,3.333,6.063,.337,5.389,PALE)
		k.block(0.,11.841,3.333,6.198,.137,5.395,F.IRON)
		k.block(0.,12.764,3.217,5.513,1.774,4.796,LAPIS)
		k.block(0.,13.697,3.333,5.793,.214,5.135,TIN)
		k.block(0.,13.816,3.333,5.984,.13,5.23,BRONZE)
		k.block(0.,13.969,3.333,6.091,.208,5.384,PITCH)
		for s in [-1.,1.]:
			k.block(s*2.604,5.819,5.702,.458,11.376,.575,F.BRICK2)
			k.block(s*2.604,1.036,5.761,.569,2.032,.658,BLUEGRAY)
			k.block(s*2.604,11.196,5.789,.622,.512,.728,F.STONE)
			k.block(s*2.604,6.784,5.784,.602,.486,.696,PALE)
			k.block(s*2.604,12.719,5.797,.347,1.921,.329,RIM)
			k.block(s*2.604,12.761,5.966,.092,1.886,.045,BRONZE)
			k.block(s*2.726,12.702,3.047,.137,1.832,4.74,F.CAST)
		# Clock tower masonry is separate from the daylit watch cabin.
		k.block(0,9.086,5.57,5.247,4.906,.547,CLAY)
		k.block(0.,5.305,5.579,5.32,2.123,.524,CLAY)
	else:
		for s in [-1.,1.]:
			for j in range(12):
				var y=6.768+.382*j
				k.block(s*2.614,y,5.957,.471-.077*(j%2),.351,.176,grain(SOOT,1.18+.097*(j%2)))
			k.block(2.354*s,9.234,5.877,.046,4.29,.071,BRONZE)
			k.block(2.279*s,9.256,5.869,.026,4.201,.059,TIN)
			k.block(s*2.875,8.918,5.297,.111,4.676,.141,TIN)
			for j in 5:
				k.block(s*2.882,6.898+j*1.011,5.294,.143,.086,.181,BRONZE)
		for j in range(19):
			k.block((j-9)*.293,11.412,5.971,.114,.252,.234,SHELL)
			k.block((j-9)*.293,13.546,5.985,.099,.28,.294,F.IRON)
		for row in 3:k.block(0.,7.143-row*.127,5.88,3.292,.057,.045,grain(F.BRICK2,1.25))
	k.push(Vector3(0.,0,front))
	if not fine:
		wall_cell(0.,2.36,5.532,3.852,0.,2.199,3.219,3.523,CLAY)
		k.block(0.,4.091,.247,4.88,.22,1.083,LEAD,Vector3(.106,0,0))
		k.block(0.,4.024,.78,4.934,.129,.129,BRONZE)
		k.block(0.,5.452,-.032,3.67,1.406,.235,F.IRON)
		outline(0.,5.412,.069,3.551,1.263,.046,.051,BRONZE)
	wood_door(0,.438,3.219,3.523,GREEN,true)
	steps(4.582,0.,.438,.826,3,true)
	for s in [-1.,1.]:
		brace(s*2.023,4.052,0.,.736,F.IRON,.666)
		sconce(2.091*s,3.248,.204,.145)
	glasspane(0.,5.412,.092,3.449,1.184,12,2,F.IRON)
	k.pop()
	for i in range(-1,2):
		var x=i*1.467
		if not fine:k.block(x,12.783,5.591,1.412,1.463,.342,F.IRON)
		glasspane(x,12.782,5.778,1.23,1.143,i+3,3,F.IRON)
		for s in [-1,1]:
			k.push(Vector3(2.795*s,0.,3.189),s*PI*.5)
			if not fine:k.block(x,12.738,.041,1.337,1.364,.131,F.IRON)
			glasspane(x,12.738,.116,1.133,1.184,i+5,1 if i==0 else 2,LAPIS)
			k.pop()
	if not fine:
		k.block(0.,12.054,5.993,5.592,.102,.422,F.IRON)
	# Observation rail sits below the line of the cabin windows.
	railing(Vector3(-2.853,11.803,6.147),Vector3(2.853,11.803,6.147),.612,.245,LAPIS)
	for s in [-1.,1.]:
		railing(Vector3(2.851*s,11.805,6.151),Vector3(2.851*s,11.805,1.091),.612,.231,LAPIS)
		if not fine:
			k.block(2.798*s,11.88,3.732,.606,.155,5.163,F.CAST)
			k.block(2.97*s,11.964,3.769,.075,.078,5.172,COPPER)
	k.push(Vector3(0,0,3.356))
	roof(5.889,5.103,14.075,1.859,2.593,COPPER_ROOF,LAPIS,.209,.441)
	if not fine:
		k.drum(0,17.229,0.,.088,3.995,F.IRON,8,.039)
		k.drum(0.,15.847,0.,.463,.394,BRONZE,8,.174)
		for edge_x in [-1.,1.]:
			for edge_z in [-1.,1.]:
				var x=edge_x*2.818
				var z=edge_z*2.474
				k.block(x,14.081,z,.357,.314,.387,PITCH)
				k.drum(x,14.377,z,.143,.426,BRONZE,8,.084)
				k.drum(x,14.664,z,.151,.279,COPPER,8,.052)
				k.beam(Vector3(x,14.125,z),Vector3(edge_x*.426,15.981,.0),.094,BRONZE)
		for i in 3:
			var y=16.055+i*.782
			var w=4.016-i*.819
			k.block(0.,y,0.,w,.087,.116,F.IRON)
			for s in [-1.,1.]:k.drum((w-.173)*.5*s,y+.071,0.,.111,.213,F.CREAM,6)
		k.drum(0.,19.24,0.,.126,.268,F.LAMP,6)
	else:
		for s in [-1.,1.]:
			k.wire(Vector3(0,18.585,0),Vector3(s*2.688,14.568,.081),.245,.027,TIN,4)
			k.wire(Vector3(0,17.39,0),Vector3(0,14.511,2.48*s),.149,.025,TIN,4)
	k.pop()
	clockface()

static func hand_mesh(minute:bool)->ArrayMesh:
	# The two hands live on separate bearings. Their origin is the brass
	# spindle already set into the enamel dial of the station building.
	var tool=preload("res://world/forge.gd").new()
	var dial=preload("res://world/industrial/metalwork.gd").new(tool)
	var iron=Color(.113,.149,.166,.90)
	var brass=Color(.734,.473,.191,.56)
	var span=1.447 if minute else .983
	var w=.046 if minute else .074
	var back=.329 if minute else .267
	var x=Vector3.RIGHT
	var y=Vector3.UP
	var z=Vector3.BACK
	var collar=Vector3(0,span*.652,0)
	var r=.086 if minute else .12
	dial.prism(Vector3.ZERO,x,y,[[-w,-back],[w,-back],[w*.755,span*.627],[-w*.755,span*.627]],.04,iron)
	dial.prism(Vector3.ZERO,x,y,[[-w*.881,span*.682],[w*.881,span*.682],[w*1.49,span*.828],[0.,span],[-w*1.49,span*.828]],.038,iron)
	dial.disc(collar,z,r,.044,iron,18)
	dial.disc(collar+z*.022,z,r*.579,.011,brass,18)
	dial.disc(collar+z*.031,z,r*.316,.008,iron,12)
	dial.disc(-y*back,z,w*1.52,.044,iron,15)
	dial.disc(-y*back+z*.025,z,w*.71,.009,brass,12)
	dial.block(0.,span*.327,.022,w*.31,span*.482,.007,brass)
	dial.disc(Vector3.ZERO,z,.179,.043,iron,24)
	return tool.finish()

func clockface()->void:
	var cy=9.22
	k.push(Vector3(0.,cy,0.))
	if not fine:
		k.tube(Vector3(0,0,5.833),Vector3(0,0,6.122),2.079,BLUEGRAY,48,2.025)
		k.tube(Vector3(0,0,6.117),Vector3(0,0,6.221),2.002,F.INK,48,1.929)
		k.tube(Vector3(0,0,6.208),Vector3(0,0,6.257),1.906,BRONZE,48,1.874)
		disc(0.,0.,6.266,1.79,Color(.867,.774,.548,.70),56)
		ring_z(0.,0.,6.265,1.863,1.863,6.339,1.796,1.796,COPPER,56)
		ring_z(0.,0.,6.34,1.798,1.798,6.34,1.761,1.761,GOLD,56)
		ring_z(0.,0.,6.34,1.761,1.761,6.268,1.731,1.731,F.INK,56)
		ring_z(0.,0.,6.273,1.69,1.69,6.274,1.647,1.647,grain(WALNUT,.67),56)
		ring_z(0.,0.,6.277,1.061,1.061,6.277,1.012,1.012,F.INK,48)
		ring_z(0.,0.,6.278,.987,.987,6.278,.965,.965,BRONZE,48)
		for j in range(12):
			var a=j*PI/6.
			if j%3!=0:
				k.block(1.33*sin(a),1.33*cos(a),6.299,.136,.382,.039,F.INK,Vector3(0,0,-a))
			else:
				numeral(floori(j/3.),a)
		k.tube(Vector3(0.,0.,6.27),Vector3(0.,0.,6.498),.158,BRONZE,18)
		k.tube(Vector3(0.,0.,6.492),Vector3(0.,0.,6.519),.103,GOLD,16)
		disc(0.,0.,6.521,.051,WALNUT,10)
	else:
		for j in range(60):
			var a=j*TAU/60.
			var x=sin(a)
			var y=cos(a)
			var major=j%5==0
			var width=.068 if major else .033
			var v=1.576 if major else 1.597
			flash(x*v,y*v,6.287,width,.15 if major else .094,F.INK,-a)
			flash(x*.904,y*.904,6.281,width*.64,.122 if major else .057,BRONZE,-a)
		for j in range(24):
			var a=j*TAU/24.
			var p=Vector3(1.926*sin(a),1.926*cos(a),6.121)
			k.tube(p,p+Vector3.BACK*.131,.03,GOLD,6,.021)
			# Radial masonry and copper trim around the recessed clock case.
			ring_z(0,0,5.913,2.168,2.168,6.027,2.046,2.046,grain(SHELL,.819+(j%2)*.1),3,a+.009,a+TAU/24.-.009)
		for radius in [.282,.741,.847]:ring_z(0,0,6.284,radius,radius,6.284,radius-.013,radius-.013,BRONZE,36)
		for s in [-1.,1.]:
			for t in [-1.,1.]:
				var px=1.825*s
				var py=1.834*t
				flash(px,py,5.942,.256,.256,BASALT,.785398)
				flash(px,py,5.951,.158,.158,BRONZE,.785398)
				disc(px,py,5.966,.042,GOLD,8)
	k.pop()

func numeral(index:int,a:float)->void:
	var numerals=[["X","I","I"],["I","I","I"],["V","I"],["I","X"]]
	var parts=numerals[index]
	var lengths={"X":.254,"I":.085,"V":.273}
	var width=-.058
	for ch in parts:width+=lengths[ch]+.058
	var px=-width*.5
	var z=6.302
	for letter in parts:
		var w=lengths[letter]
		var mid=px+.5*w
		var position=Vector2(mid,1.312).rotated(-a)
		match letter:
			"I":
				flash(position.x,position.y,z,.08,.327,SHADE,-a)
			"X":
				for dir in [-1.,1.]:
					flash(position.x,position.y,z,.073,.386,SHADE,dir*.548-a)
			"V":
				for dir in [-1.,1.]:
					var center=Vector2(mid+.054*dir,1.312).rotated(-a)
					flash(center.x,center.y,z,.071,.357,SHADE,-dir*.34-a)
		for sy in [-1.,1.]:
			var at=Vector2(mid,1.312+sy*.17).rotated(-a)
			flash(at.x,at.y,z+.003,.141 if letter=="I" or (letter=="V" and sy<0) else .283,.031,SHADE,-a)
		px+=w+.058
