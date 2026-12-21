extends "res://world/architecture/room_tools.gd"
## The windows use the positions of District.cottage. Clear panes are open
## to the live town. A few frosted quarter-lights and liners catch the blue sky.
const X=4.006
const Z=3.036
const CROWN=3.477
const CHALK=Color(.675,.583,.472,1.)
const PANEL=Color(.158,.247,.255,.77)
const TRIM=Color(.315,.381,.356,.77)

func room()->void:
	boards()
	ceiling()
	for j in 4:
		var outside=Vector3(0,0,-Z if j%2==0 else -X).rotated(Vector3.UP,PI*.5*j)
		k.push(outside,PI*.5*j)
		var w=X*2.+.03 if j%2==0 else Z*2.+.441
		if j%2==0:
			for n in range(-1,2):
				var x=n*8.45/3.
				var span=2.826666 if n==0 else 2.806667
				if j==2 and n==0:entrance()
				elif j==0 and n==0:
					# The unused central opening behind the stove is insulated.
					fill_wall(0.,span)
				else:window(x,span,1.427,j*3+n)
		else:
			window(0.,2.844,1.64,8+j)
			for s in [-1.,1.]:fill_wall(s*(w+2.844)*.25,(w-2.844)*.5)
		for s in [-1.,1.]:
			var pw=w*.5-.142
			k.block(s*pw,1.944,.053,.113,2.953,.136,grain(WALNUT,.809))
			k.block(s*pw,1.181,.118,.148,.084,.122,CEDAR)
		k.block(0,CROWN-.119,.083,w,.099,.132,ROSEWOOD)
		k.block(0,CROWN-.175,.065,w,.041,.084,CEDAR)
		k.pop()
	rug()
	pendant()

func boards():
	k.block(0,FLOOR-.092,0,8.431,.149,6.501,grain(WALNUT,.5))
	for j in range(32):
		var z=(j-15.5)*.19
		var a=-X-.015
		var spans=[1.88+.448*(j*3%7)*.38,2.86+.188*(j%4),6.]
		for i in spans.size():
			var b=minf(a+spans[i],X+.015)
			if b<=a+.022:break
			var c=grain(CEDAR,.73+posmod(i*5+j*17,13)*.022)
			k.block((a+b)*.5,FLOOR-.0153,z,b-a-.0048,.03,.186,c)
			for xx in [a+.051,b-.051]:
				if absf(xx)>3.79:continue
				for s in [-1.,1.]:k.drum(xx,FLOOR-.0011,z+s*.047,.0041,.0026,TIN,5)
			a=b
	for i in range(240):
		var x=k.rng.randf_range(-3.81,3.81)
		var z=k.rng.randf_range(-2.94,2.94)
		paving(x,FLOOR+.0006,z,k.rng.randf_range(.072,.381),.0022,grain(CEDAR,k.rng.randf_range(.53,1.289)))

func ceiling():
	k.block(0.,CROWN+.091,0.,8.416,.171,6.5,grain(CHALK,.736))
	for i in range(24):
		var x=(i-11.5)*.339
		k.block(x,CROWN-.018,0.,.336,.044,6.217,grain(ASH,.631+.023*(i%4)))
	for z in [-2.77,-1.604,.24,1.981,2.834]:
		k.block(0.,CROWN-.12,z,8.023,.183,.171,ROSEWOOD)
		for s in [-1.,1.]:
			k.beam(Vector3(s*3.465,CROWN-.174,z),Vector3(s*3.969,CROWN-.656,z),.118,grain(WALNUT,1.09))
			k.block(3.728*s,CROWN-.132,z,.096,.212,.192,F.IRON)
			k.block(3.831*s,CROWN-.214,z,.277,.041,.235,CEDAR)
	for x in [-2.102,.038,2.321]:
		k.block(x,3.295,0.,.093,.103,5.772,grain(WALNUT,.79))
	k.wire(Vector3(.014,3.24,.268),Vector3(-2.078,3.238,.267),.081,.014,CARBON,7)
	k.wire(Vector3(-2.078,3.238,.267),Vector3(-2.082,3.24,-2.862),.117,.011,CARBON,6)
	for p in [Vector3(.016,3.247,.263),Vector3(-2.093,3.236,.271),Vector3(-2.093,3.236,-2.856)]:
		k.drum(p.x,p.y,p.z,.047,.073,BONE,9,.059)

func pendant():
	var pt=GLOBE
	k.push(pt)
	k.drum(0,.272,0,.012,.381,F.INK,10)
	k.drum(0,.389,0,.078,.045,BRONZE,12,.104)
	lathe(0,.021,0.,[[0.,.227,BRONZE],[.019,.243],[.038,.241],[.081,.14],[.139,.102],[.149,.067,BRONZE],[.206,.047],[.218,.037]],GREEN,26)
	k.drum(0,.031,0,.205,.016,PALE,22)
	k.drum(0,.046,0,.245,.013,COPPER,26)
	oval(0,-.03,0,.186,.202,.186,grain(LAMP_GLASS,1.06),22,13)
	for j in 6:
		var a=j*TAU/6.
		tubing([Vector3(.196*cos(a),.024,.196*sin(a)),Vector3(.156*cos(a),-.064,.156*sin(a)),Vector3(.081*cos(a),-.13,.081*sin(a)),Vector3(0.,-.154,0.)],.0039,BRONZE,6)
	k.drum(0.,-.154,0.,.031,.048,BRONZE,10,.048)
	k.pop()

func wainscot(x:float,w:float):
	k.block(x,.81,.017,w,.716,.042,grain(PANEL,.9))
	k.block(x,.558,.037,w,.153,.091,grain(WALNUT,.76))
	k.block(x,1.163,.043,w,.064,.076,ROSEWOOD)
	k.block(x,1.117,.074,w,.027,.074,CEDAR)
	k.block(x,.639,.089,w,.023,.046,TRIM)
	var n=maxi(2,roundi(w/.167))
	for j in n:
		var u=x+w*((j+.5)/n-.5)
		k.block(u,.881,.039,w/n-.004,.462,.014,grain(PANEL,.891+j%4*.07))
		k.block(u+.42*w/n,.881,.048,.011,.45,.004,grain(TRIM,.787))

func fill_wall(x:float,w:float):
	k.block(x,1.964,-.108,w,3.054,.211,CHALK)
	wainscot(x,w)

func window(cx:float,bay:float,w:float,key:int):
	var cy=2.0765
	var h=1.786
	var z=-.141
	var bottom=cy-h*.5
	var high=cy+h*.5
	k.block(cx,.79,-.108,bay,bottom*.66,.212,CHALK)
	# Lintels and returns are thick; the inside edges have a second sash.
	k.block(cx,(high+CROWN)*.5,-.107,bay,CROWN-high,.211,CHALK)
	for s in [-1.,1.]:
		k.block(cx+s*(bay+w)*.25,cy,-.108,(bay-w)*.5,h,.211,CHALK)
	wainscot(cx,bay)
	k.block(cx,bottom-.034,.091,w+.404,.091,.368,OAK)
	k.block(cx,bottom-.095,.154,w+.263,.054,.234,WALNUT)
	k.block(cx,high+.114,.036,w+.311,.094,.123,CEDAR)
	outline(cx,cy,z,w+.008,h+.018,.073,.067,ROSEWOOD)
	outline(cx,cy,-.037,w+.15,h+.122,.084,.069,grain(OAK,.77))
	outline(cx,cy,.026,w+.238,h+.209,.051,.035,WALNUT)
	box_rim(cx,cy,.063,w+.185,h+.168,.018,grain(CEDAR,.775))
	var span=w/3.
	for s in [-1.,1.]:
		k.block(cx+s*w/6.,cy,-.088,.037,h-.024,.081,grain(OAK,.684))
		k.block(cx+s*w/6.,cy,-.041,.066,h-.042,.031,grain(CEDAR,.681))
		k.block(cx+s*w/6.,cy,-.019,.015,h-.042,.024,SHELL)
	for y in [cy-.323,cy+.278]:
		k.block(cx,y,z+.052,w,.038,.081,WALNUT)
		k.block(cx,y,z+.108,w,.059,.036,CEDAR)
		k.block(cx,y-.017,z+.13,w,.01,.011,SHELL)
	for j in [-1.,0.,1.]:
		var x=cx+j*span
		var shade=grain(GLAZE,.87+.046*(int(j)+1))
		panel(x,cy+.566,z-.008,span-.011,.59,shade)
		if posmod(key+int(j),3)==1:
			panel(x,cy-.62,z-.004,span-.021,.523,GLAZE)
		# Frosted borders suggest a pane without sealing the view outdoors.
		for side in [-1.,1.]:
			panel(x+side*(span*.5-.043),cy,z-.012,.052,h-.085,shade)
		# Mineral frost follows the putty at the bottom of the sash. A
		# continuous broken edge replaces repeated dark triangular cutouts.
		var base=bottom+.051
		var prior=Vector3.ZERO
		for n in 32:
			var u=n/31.
			var px=x+span*(u-.5)*.89
			var corner=pow(absf(u-.5)*2.,4.)
			var crystal=.006*sin(n*2.96+j)+.0045*sin(n*3.562+key)+.009*cos(n*1.094+j)
			var q=Vector3(px,base+.035+.053*corner+crystal,z+.00054)
			if n:
				var tint=Color(.493,.582,.609,.85)
				quad(Vector3(prior.x,base,q.z),Vector3(q.x,base,q.z),q,prior,grain(tint,.849+.058*sin(.94*n)))
				var offset=Vector3(.0,-.006,.00041)
				quad(prior+offset,q+offset,q,prior,grain(tint,1.213))
			prior=q
	# Small hasps, slotted escutcheons and exposed brass catches are set
	# into the two central stiles and the lower crossbar.
	for sign0 in [-1.,1.]:
		var cx0=cx+sign0*w/6.
		var mid=cy-.323
		soft(cx0,mid,.001,.049,.117,.013,.006,grain(BRONZE,.863),2)
		for dy in [-.041,.041]:screw(cx0,mid+dy,.008,.005,RIM)
		k.tube(Vector3(cx0,mid,.007),Vector3(cx0,mid,.044),.009,BRONZE,9)
		k.tube(Vector3(cx0,mid,.043),Vector3(cx0+sign0*.06,mid+.018,.043),.0094,OAK,8,.012)
		k.block(cx0+sign0*.055,mid,.017,.029,.043,.027,BRONZE)
	# A centre drape and lining have real asymmetric folds.
	k.tube(Vector3(cx-w*.5-.321,3.124,.194),Vector3(cx+w*.5+.321,3.124,.194),.022,BRONZE,10)
	for side in [-1.,1.]:
		var xx=cx+side*(w*.5+.279)
		oval(xx,3.124,.194,.096,.077,.077,COPPER,11,7)
		k.block(xx,3.124,.094,.051,.058,.218,F.IRON)
		curtain(cx,w,side,key)
	if key in [1,5,9]:plant(cx+.25*w,bottom+.011,.141)
	if key==-1:
		for n in 4:
			var x=cx-.43+.111*n
			k.block(x,bottom+.137,.094,.093,.254,.156,[GREEN,WINE,GARNET,LAPIS][n])
			k.block(x,bottom+.204,.174,.092,.017,.013,GOLD)
			k.block(x,bottom+.059,.174,.062,.019,.014,LINEN)
		plant(cx+.382,bottom+.011,.138)

func curtain(cx:float,w:float,side:float,key:int):
	var material=[GARNET,WOOL,HEMP,grain(LAPIS,1.15)][posmod(key*3+1,4)]
	var seed0=key*.82+.734*side
	var last=[]
	for j in 18:
		var t=j/17.
		var band=exp(-pow((t-.621)*5.,2.))
		var width=(.482+.049*sin(seed0))*(1.-.58*band)
		var left=(w*.5+.249-.037*t)*side
		var row=[]
		for i in 23:
			var u=i/22.
			var freq=u*PI*7.285+seed0*.27+.399*t
			var lift=sin(freq)
			var z=.183+.064*lift*(1.-.33*band)+.017*sin(freq*1.69)+.119*band
			var x=cx+left-side*(width*u+.014*sin(4.37*t+2.13*u))
			var y=3.077-2.018*t+t*t*t*(.041*sin(freq*.661)+.104*u)
			# The hem catches on the projecting wooden sill.
			var shoulder=smoothstep(1.353,1.184,y)
			if z<.281:
				z=lerpf(z,.289+.018*lift,shoulder)
			row.append(Vector3(x,y,z))
			if i==0 or j==0:continue
			var c=grain(material,.922+.12*lift)
			if j==16 or i==22:c=grain(OAK,.849)
			if j==11:c=BRONZE
			if side>0:quad(last[i-1],last[i],row[i],row[i-1],c)
			else:quad(last[i-1],row[i-1],row[i],last[i],c)
		last=row
	for i in 5:
		var x=cx+side*(w*.5+.238-i*.106)
		k.tube(Vector3(x-.009,3.113,.194),Vector3(x+.009,3.113,.194),.045,COPPER,9)
	var tx=cx+side*(w*.5+.094)
	k.wire(Vector3(tx,1.797,.319),Vector3(tx-.058*side,1.618,.326),.019,.007,grain(OAK,1.26),4)
	lathe(tx-.058*side,1.522,.326,[[0.,.03],[.056,.014],[.071,.022],[.095,.013]],OAK,9)

func plant(x:float,y:float,z:float):
	lathe(x,y,z,[[0.,.069],[.087,.094],[.109,.101],[.132,.097],[.133,.077]],grain(WINE,1.133),14)
	k.drum(x,y+.128,z,.087,.012,LETTER,12)
	for i in 13:
		var a=TAU*(i+.17)/13.
		var radius=.079+.045*sin(i*7.12)
		var h=.107+.049*cos(i*2.219)
		var dir=Vector3(cos(a),0.,sin(a))
		var lateral=dir.cross(Vector3.UP)
		var stem=Vector3(x,y+.13,z)
		var mid=stem+dir*radius*.591+Vector3.UP*h*.794
		var endpt=stem+dir*radius+Vector3.UP*h
		var side=lateral*.022
		var blade=grain(GREEN,.7+.32*(.5+.5*cos(i+2)))
		tri(stem,mid+side,endpt,blade)
		tri(stem,endpt,mid-side,grain(blade,1.38))

func entrance():
	var w=1.288
	var height=2.373
	var y=FLOOR+height*.5
	var wide=2.826666
	for s in [-1.,1.]:
		k.block(s*(wide+w)*.25,y,-.108,(wide-w)*.5,height,.212,CHALK)
		wainscot(s*(wide+w)*.25,(wide-w)*.5)
	k.block(0.,3.154,-.108,wide,.639,.212,CHALK)
	k.block(0.,y,-.139,w-.039,height-.017,.072,ROSEWOOD)
	outline(0,y,-.09,w+.113,height+.128,.118,.148,WALNUT)
	for i in range(8):
		k.block((i-3.5)*.145,y,-.084,.137,height-.061,.034,grain(CEDAR,.72+(i%3)*.066))
	k.block(0.,FLOOR+.061,.0,w+.084,.12,.289,OAK)
	k.block(0.,FLOOR+.061,.133,w+.097,.051,.031,COPPER)
	for h in [.75,1.519,2.594]:
		k.block(0.,h,-.052,1.116,.142,.067,WALNUT)
		plaque(-.452,h,-.031,.298,.071,.028,F.INK,.014)
		bolts(-.536,h,.002,.094,0,3,.013,GOLD)
	for i in [0,1]:
		for j in [0,1]:
			panel((i-.5)*.391,1.852+j*.336,-.052,.356,.307,GLAZE)
	outline(0,2.025,-.043,.836,.751,.034,.05,CEDAR)
	k.block(.474,1.437,-.023,.182,.331,.064,BRONZE)
	knob(.471,1.478,.021,.044)
	disc(.471,1.377,.011,.016,F.INK,9)
	panel(.471,1.364,.012,.016,.041,F.INK)
	soft(.905,1.605,.069,.157,.22,.114,.025,BONE)
	k.block(.905,1.605,.149,.078,.124,.044,LETTER,Vector3(.21,0,0))

func rug():
	# The two borders use a stepped mountain-and-river weave.
	top(Vector3(-.315,FLOOR+.005,.519),-.057)
	soft(0.,0.,.008,3.083,2.147,.012,.036,GARNET)
	var z=.0143
	for j in range(4):
		box_rim(0,0,z+j*.00017,3.013-.069*j,2.076-.069*j,.022 if j%2 else .011,[FLAX,WOOL,HEMP,NAVY][j])
	panel(0.,0.,z+.0008,2.633,1.68,grain(WOOL,.764))
	for i in range(-5,6):
		for j in range(-3,4):
			var x=i*.223
			var y=j*.218
			var a=GARNET if abs(i+j)%2 else HEMP
			flash(x,y,z+.0013,.104,.104,a,PI*.25)
			flash(x,y,z+.0017,.059,.059,grain(WOOL,.673),PI*.25)
			flash(x,y,z+.0021,.029,.029,a,PI*.25)
	for sy in [-1.,1.]:
		for i in range(-11,12):
			var x=i*.11
			flash(x,.948*sy,z+.001,.056,.056,OAK if i%2 else GARNET,PI*.25)
		for i in range(63):
			var x=(i-31)*.048
			line2(Vector2(x,1.074*sy),Vector2(x+.014*sin(i),1.132*sy),z+.001,.008,FLAX)
	k.pop()
