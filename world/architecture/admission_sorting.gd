extends "res://world/architecture/admission_parts.gd"
## Letter slots at the west end. Their backs, upper shelves and dividers
## have real depth; a handful of tied letters remain in the sorting cart.
const OX_BLOOD=Color(.381,.183,.133,.85)
const CABINET=Vector3(-3.792,.0,-4.119)

func room():
	k.push(CABINET)
	pigeonholes()
	k.pop()
	k.push(Vector3(-4.601,.0,-2.744),.164)
	trolley()
	k.pop()
	k.push(Vector3(-3.117,.0,-2.317),-.093)
	parcels()
	k.pop()

func pigeonholes():
	var ncol=9
	var nrow=7
	var pitch=.318
	var h=.244
	var w=pitch*ncol
	k.block(.0,1.516,-.284,w+.197,2.932,.086,grain(UMBER,.65))
	k.block(.0,.389,.017,w+.088,.719,.61,UMBER)
	slab(.0,.077,.004,w+.193,.154,.742,.039,BLACKWOOD)
	for x in [-1.231,.0,1.231]:
		k.block(x,.123,.37,.298,.034,.004,grain(CEDAR,.821))
	slab(.0,.776,.036,w+.278,.087,.773,.037,CEDAR)
	k.block(.0,.711,.379,w+.17,.048,.033,BRONZE)
	for x in [-1.,1.]:
		k.block((w*.5+.051)*x,1.526,.017,.102,2.859,.641,UMBER)
		k.block((w*.5+.052)*x,1.488,.352,.087,2.657,.043,CHERRY)
		k.block((w*.5+.052)*x,1.601,.378,.033,2.357,.018,BRASS)
		for y in [.833,2.744]:
			k.block((w*.5+.057)*x,y,.344,.149,.067,.151,BRONZE)
	# Base drawers have a paper label holder with a small shell pull below.
	for i in 5:
		var cx=(i-2)*w/5.
		for j in 2:
			var y=.288+.279*j
			soft(cx,y,.328,w/5.-.018,.256,.059,.016,grain(CHERRY,.781+(i%2)*.137),1)
			outline(cx,y,.357,w/5.-.077,.188,.013,.011,UMBER)
			k.block(cx,y+.026,.376,.154,.058,.016,BRONZE)
			panel(cx,y+.026,.385,.127,.037,LINEN)
			var names=["回风","南坡","白河","北山","灰岭"]
			lettering(names[i]+("　收" if not j else "　寄"),cx,y+.026,.386,.025,LETTER,true,.107)
			for s in [-1.,1.]:screw(cx+s*.071,y+.024,.386,.0045,ANTIQUE)
			strap(cx,y-.071,.377,.084,.056,.013,.026,BRASS,10)
			for s in [-1.,1.]:pipe_z(cx+.077*s,y-.071,.357,.393,.013,BRONZE,8)
	for i in range(ncol+1):
		var cx=pitch*(i-ncol*.5)
		k.block(cx,1.679,.037,.024,1.737,.56,grain(CEDAR,.796))
		k.block(cx,1.679,.318,.036,1.741,.031,ROSEWOOD)
	for j in range(nrow+1):
		var y=.831+j*h
		k.block(.0,y,.044,w+.04,.022,.545,ROSEWOOD)
		k.block(.0,y,.338,w+.04,.042,.052,CHERRY)
		k.block(.0,y-.014,.368,w,.009,.01,BRONZE)
		if j==nrow:continue
		for i in ncol:
			var x=pitch*(i-4)
			var key=posmod(i*7+j*11+i*j*4,29)
			var yy=y+.011
			k.block(x,y,.368,.091,.033,.01,BRONZE)
			panel(x,y,.374,.069,.02,FLAX if (i+j)%4 else WINE)
			if key in [1,5,12,9,17,21,22,26]:continue
			if key in [3,6,8,11,20,27]:
				var count=2 if posmod(i+j,5)==1 else 3
				for n in count:
					var r=.0348+.003*sin(i*4.43+j*1.917+n*1.863)
					var p=Vector3(x+(n-(count-1)*.5)*.08,yy+r,.278+.025*sin(i*1.379+j*1.27+n))
					k.tube(p-Vector3.BACK*.316,p,r,grain(LINEN,.958+.067*n),13)
					disc(p.x,p.y,p.z+.001,r*.738,grain(HEMP,.773),14)
					ring_z(p.x,p.y,p.z+.0014,r*.628,r*.651,p.z+.0014,r*.523,r*.552,LINEN,12)
					disc(p.x,p.y,p.z+.002,r*.289,DARK,12)
					pipe_z(p.x,p.y,p.z-.118,p.z-.093,r+.00159,grain(GARNET,.764),12)
				continue
			if key==13 or key==14:
				for n in 5:
					var xx=x+(n-2)*.045
					var depth=.131+.014*sin(n*1.7+j*2.12)
					var height=.179+.017*sin(n*1.762+i*7.)
					k.block(xx,yy+.5*height,depth,.041,height,.343,[OX_BLOOD,NAVY,WOOL,FLAX][(n+i)%4])
					panel(xx,yy+.073,depth+.172,.032,.069,LINEN)
					panel(xx,yy+.083,depth+.173,.022,.003,HEMP)
					panel(xx,yy+.071,depth+.173,.016,.002,HEMP)
					panel(xx,yy+.018,depth+.172,.037,.006,BRASS)
				continue
			# Mixed-height bundles, uneven deckled page edges and a twine tie.
			var pages=2+key%4
			var thick=.028 if key%2 else .016
			var bound=key%3==0
			for n in pages:
				var zz=.158 if bound else .124+.043*sin(i*1.635+j*3.397+n*.963)
				var width=.211+.039*cos(j+n)
				var xx=x+.018*sin(n+i)
				k.block(xx,yy+thick*(n+.5),zz,width,thick,.282,grain(FLAX,1.064+.1*((n+j)%3)))
				panel(xx,yy+thick*(n+.476),zz+.142,width-.011,.002,HEMP)
				if n%2:panel(xx+.006,yy+thick*(n+.898),zz+.1417,width-.014,.00137,grain(PAPER,.861))
			var top_y=yy+pages*thick
			if bound:
				k.block(x-.044,yy+.5*(top_y-yy),.301,.014,top_y-yy,.004,GARNET)
				k.block(x-.044,top_y,.158,.014,.004,.288,GARNET)
				k.block(x-.044,yy+.5*(top_y-yy),.017,.014,top_y-yy,.004,GARNET)
			if key in [0,7,10,18,25]:
				var r=.094 if key!=10 else .081
				var tilt=-.302-.162*cos(.82*i+j*2.81)
				k.push(Vector3(x,top_y+.5*r*cos(tilt),.198+.026*cos(i*3.702+j)),.084*sin(1.17*i+j))
				turn(Vector3.RIGHT,tilt)
				envelope(.177+.012*sin(i+j),r,1+i+j)
				k.pop()
	# Lettering above the bays echoes the three postal routes.
	slab(0.,2.587,.038,w+.164,.076,.74,.03,ROSEWOOD)
	k.block(.0,2.717,.039,w+.156,.253,.589,grain(CHERRY,.826))
	for j in 3:
		var x=(j-1)*pitch*3.
		k.block(x,2.713,.352,.876,.195,.031,grain(UMBER,.714))
		outline(x,2.713,.367,.832,.159,.011,.013,BRONZE)
		lettering(["回 风","南 坡","灰 岭"][j],x,2.713,.383,.104,TYPE,true)
	slab(.0,2.884,.029,w+.232,.089,.708,.039,CEDAR)
	slab(.0,2.959,.011,w+.268,.067,.811,.051,UMBER)
	slab(.0,2.994,.018,w+.287,.018,.81,.063,BRONZE)
	# Packets left on the top before the sorting bell.
	for i in 3:
		var x=-.995+.423*i
		archive_box(Vector3(x,3.003,-.012),.393,.253,.397,grain(HEMP,.93+i*.079),i)
	for i in 3:
		var x=.617+.163*i
		k.block(x,3.1375,-.023,.129,.269,.378,[GARNET,FIR,ROSEWOOD][i])
		panel(x,3.103,.167,.081,.117,LINEN)
		panel(x,3.245,.168,.117,.013,BRASS)

func envelope(w:float,h:float,seed0:int):
	k.block(.0,.0,.0,w,h,.011,grain(PAPER,.91+.036*(seed0%4)))
	line2(Vector2(-w*.466,h*.43),Vector2(.0,-h*.057),.006,.0013,HEMP)
	line2(Vector2(w*.466,h*.43),Vector2(.0,-h*.057),.006,.0013,HEMP)
	disc(.0,-h*.066,.007,h*.092,GARNET if seed0%3 else LAPIS,10)
	ring_z(.0,-h*.066,.0077,h*.081,h*.081,.0077,h*.066,h*.066,grain(HEMP,.953),11)
	for s in [-1.,1.]:
		line2(Vector2(s*w*.472,-h*.454),Vector2(s*w*.137,h*.085),.0061,.00094,grain(FLAX,1.045))
	if seed0%2:
		panel(-.353*w,.274*h,.0064,.031,.026,grain(JADE,1.374))
		box_rim(-.353*w,.274*h,.0069,.026,.021,.0011,grain(PAPER,.853))

func archive_box(pos:Vector3,w:float,h:float,d:float,shade:Color,n:int):
	k.push(pos)
	k.block(.0,.49*h,.0,w,h*.98,d,shade)
	k.block(.0,.92*h,.0,w+.013,.152*h,d+.017,grain(shade,.86))
	k.block(.0,.5*h,.0,.027,h+.006,d+.028,GARNET if n%3 else FLAX)
	panel(w*.198,h*.506,.5*d+.001,w*.272,.306*h,CHALK)
	for i in 3:
		panel(w*.194,h*(.442+.069*i),.5*d+.002,w*(.177+.019*sin(i+n)),.005,RULE)
	for s in [-1.,1.]:
		k.block(w*s*.476,h*.824,.0,.042,.023,d+.005,grain(shade,.934))
		panel(s*w*.481,h*.104,d*.5+.002,w*.034,h*.16,grain(UMBER,1.146))
	k.block(.0,.996*h,.0,w+.017,.002,.032,grain(UMBER,1.198))
	k.block(-.214*w,.997*h,.0,.047,.004,d*.52,grain(PAPER,.883))
	k.pop()

func sack(pos:Vector3,r:float,h:float,shade:Color):
	k.push(pos)
	var profile=[[.0,.642],[.038,.829],[.123,.958],[.287,1.029],[.451,.987],[.61,.949],[.73,.767],[.789,.461],[.844,.217],[.872,.23],[.932,.367],[1.,.521]]
	var last=[]
	for j in profile.size():
		var t=profile[j][0]
		var base=profile[j][1]*r
		var row=[]
		for i in 42:
			var a=TAU*i/41.
			var crease=(sin(8.*a+1.17*t)+.39*cos(11.*a+t*1.84))*(.018+.073*t*t)
			var rr=base+r*crease
			var y=h*(t+.021*sin(3.*a+1.416*t)*t)
			var x=rr*sin(a)+.117*t*t*r
			var z=rr*cos(a)*.836+.082*t*r
			row.append(Vector3(x,y,z))
			if j and i:
				var c=grain(shade,.955+.076*sin(3.*a)+crease)
				if j==6 or j==2:c=grain(GARNET,.727)
				if j==9:c=UMBER
				quad(last[i-1],last[i],row[i],row[i-1],c)
		last=row
	var centre=Vector3(r*.101,h*.926,r*.067)
	for j in range(1,last.size()):
		var a=last[j-1]
		var b=last[j]
		var da=a.lerp(centre,.138)
		var db=b.lerp(centre,.138)
		quad(a,b,db,da,grain(shade,.723))
		tri(centre,da,db,grain(UMBER,.658))
	# The gathered neck is tied with an irregular loop, loose ends and a tag.
	var p=Vector3(r*.112,h*.862,r*.087)
	k.tube(p-Vector3.UP*.024,p+Vector3.UP*.018,r*.286,UMBER,10)
	for j in range(2):
		var loop=[]
		for n in 23:
			var a=n*TAU/22.
			loop.append(p+Vector3(cos(a)*r*.305,.007*j+.004*sin(a*3.),sin(a)*r*.269))
		tubing(loop,.0042,grain(FLAX,1.07),5)
	tubing([p+Vector3(.0,.0,.079),p+Vector3(.058,-.034,.094),p+Vector3(.061,-.073,.129)],.0047,FLAX,6)
	soft(p.x+.063,p.y-.105,p.z+.132,.049,.075,.004,.005,LINEN,2)
	k.push(Vector3(r*.136,h*.468,r*.893),-.073)
	turn(Vector3.BACK,.107)
	soft(.0,.0,.0,r*1.072,h*.245,.024,.018,grain(FLAX,.948),2)
	box_rim(.0,.0,.0129,r*.957,h*.205,.007,RULE)
	lettering("邮  件",.0,.0,.014,r*.226,grain(GARNET,.74),true)
	k.pop()
	k.pop()

func trolley():
	for sx in [-1.,1.]:
		for sz in [-1.,1.]:
			k.push(Vector3(.542*sx,.145,.304*sz),PI*.5)
			pipe_z(0.,0.,-.037,.037,.145,BLACKWOOD,20)
			for q in [-1.,1.]:
				disc(0.,0.,q*.038,.109,grain(TIN,.644),15)
				disc(0.,0.,q*.04,.064,CARBON,12)
				k.block(.0,.129,q*.05,.067,.277,.016,MAINS)
				pipe_z(0.,0.,q*.057,q*.069,.029,BRASS,8)
			k.pop()
		k.tube(Vector3(.554*sx,.273,-.335),Vector3(.554*sx,.273,.335),.039,MAINS,10)
	k.block(.0,.345,.0,1.407,.072,.834,UMBER)
	for sign_z in [-1.,1.]:
		k.block(.0,.353,.423*sign_z,1.423,.112,.034,grain(FIR,.963))
		tubing([Vector3(-.654,.358,.401*sign_z),Vector3(-.654,.592,.401*sign_z),Vector3(-.594,.633,.401*sign_z),Vector3(.619,.633,.401*sign_z),Vector3(.668,.588,.401*sign_z),Vector3(.668,.351,.401*sign_z)],.023,MAINS,9)
		k.block(.0,.452,.404*sign_z,1.305,.099,.031,CHERRY)
		for x in [-.621,-.273,.213,.62]:
			k.block(x,.486,.416*sign_z,.036,.279,.024,ANTIQUE)
	tubing([Vector3(-.631,.354,-.357),Vector3(-.822,.963,-.357),Vector3(-.796,1.012,-.311),Vector3(-.794,1.012,.311),Vector3(-.824,.954,.357),Vector3(-.636,.362,.357)],.025,BRONZE,8)
	pipe_z(-.794,1.012,-.231,.23,.031,WALNUT)
	sack(Vector3(-.335,.381,.084),.299,.797,HEMP)
	sack(Vector3(.28,.381,.089),.273,.746,FLAX)
	archive_box(Vector3(.027,.382,-.261),.412,.529,.242,grain(HEMP,.824),3)

func parcels():
	# A low pallet next to the cart. The parcels carry no fictitious names
	# or approvals; their paper bands match the waiting-room stationery.
	for s in [-1.,1.]:
		k.block(.341*s,.051,.0,.083,.102,.79,WALNUT)
	for j in range(5):
		k.block(.0,.118,(j-2)*.151,1.046,.048,.14,grain(CEDAR,.81+.067*(j%4)))
	archive_box(Vector3(.0,.142,-.207),.904,.28,.291,OAK,0)
	archive_box(Vector3(-.216,.142,.16),.528,.414,.391,HEMP,1)
	archive_box(Vector3(.266,.142,.158),.376,.238,.334,FLAX,2)
	k.push(Vector3(-.211,.559,.13),.092)
	archive_box(Vector3(.0,.0,.0),.459,.206,.353,grain(HEMP,.892),2)
	top(Vector3(.0,.213,.0),-.16)
	envelope(.193,.136,4)
	k.pop()
	k.pop()
