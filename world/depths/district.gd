extends "res://world/depths/steel.gd"
## Reusable city blocks. Split the dwellings at expansion joints, then
## instantiate them on the grades of the public galleries.

func habitation(type:int):
	rng.seed=4031+type*17
	var outside=[BUNK,Color(.427,.468,.476,.345),Color(.531,.394,.327,.345),Color(.448,.432,.371,.345)]
	var plaster=outside[(type*7+type/5)%4]
	var trim=[COPPER,CAST,BALTIC,IRON,ENAMEL][type%5]
	var width=27. if type%3<2 else 24.
	var depth=15. if type%4<2 else 18.
	var floors=[4,5,7,6,8,7,9,11,10,12,15,13,19,23,17,21][type]
	var top=3.3*floors
	var lifts=type%3
	block(.0,-1.04,.0,width+1.91,2.41,depth+2.7,IRON)
	block(.0,1.649,.0,width+.84,3.294,depth+.33,DUST)
	block(.0,3.337,.0,width+1.19,.321,depth+1.694,INK)
	block(.0,(top+3.3)*.5,.0,width,top-3.3,depth,plaster)
	for sign_ in [-1.,1.]:
		push(Vector3(sign_*(width*.5+.027),.0,.0),sign_*PI*.5)
		block(.0,top-1.817,.0,depth+.38,4.47,.59,trim)
		block(.0,top-.823,.37,depth+.61,.384,.281,IRON)
		block(.0,top-2.473,.366,depth*.74,.384,.26,HOUSE_LIGHT if type%2 else IRON)
		var run=depth*.254
		block(-run,top*.5,.417,1.761,top+.141,.851,IRON)
		block(-run,top*.481,.871,.511,top*.961,.309,COPPER)
		block(-run-1.228,top*.46,.742,.227,top*.914,.24,CAST)
		if type%4==0:
			block(1.536,top*.411,.86,4.317,top*.826,1.931,DUST)
			block(1.536,top*.426,1.857,2.514,top*.719,.283,BUNK)
		else:
			block(.04,top*.518,.211,2.142,top*.946,.651,trim)
			block(.04,top*.53,.589,.476,top*.882,.311,CAST)
		for j in range(1,floors,2):
			block(.0,j*3.3,1.312,depth+.191,.312,2.867,CAST)
			block(.0,j*3.3+.797,2.683,depth+.179,.092,.098,IRON)
			block(.0,j*3.3-.214,2.682,depth+.219,.267,.109,trim)
			if j%3==1:block(-run,j*3.3+.628,1.01,2.817,.349,.39,HOUSE_LIGHT)
		pop()
		for s in [-1.,1.]:
			block(sign_*(width*.5-.441),top*.5,s*depth*.5,.587,top,.383,trim)
		if type%2:
			block(sign_*width*.501,top*.48,3.13,1.998,top*.946,4.61,DUST)
			block(sign_*(width*.5+.82),top*.469,3.07,.418,top*.923,2.08,BUNK)
		if type%4==2:
			block(sign_*width*.53,top*.5,-5.64,.857,top,1.91,STEEL)
	for d in [-1.,1.]:
		push(Vector3(.0,.0,depth*.5*d),.0 if d>0. else PI)
		for column in 9:
			var x=(column-4.)*3.
			block(x,1.654,.218,2.329,2.731,.437,NIGHT)
			block(x,1.816,.467,1.638,2.035,.057,HOUSE_LIGHT if column%3==1 else GLASS)
			block(x,1.673,.516,.117,2.387,.099,IRON)
		for row in range(2,floors+1,3 if type%3 else 2):
			var y=row*3.3
			var large=type%5 in [1,3] and d>0.
			var floor_depth=1.81 if large else .894
			var extent=width*(.75 if row%2 and large else .966)
			block(.0,y,.174,extent,.227,floor_depth,CAST)
			block(.0,y-.183,floor_depth*.53,extent,.278,.22,trim)
			if large:
				rail(.0,y+.092,floor_depth*.55,extent,8,STEEL,.912,.089)
			else:
				block(.0,y+.427,floor_depth*.519,extent,.12,.083,trim)
		if lifts==0:
			block(.0,top*.5,.72,3.641,top+.137,1.752,DUST)
			block(.0,top*.511,1.692,2.629,top*.987,.32,BUNK)
			block(.0,top+1.01,.811,5.143,2.353,2.783,trim)
		if type%3==1:
			for sx in [-6.,6.]:
				block(sx,top*.481,1.318,3.441,top*.948,2.779,BUNK)
				block(sx,top*.941,1.262,3.792,.327,3.091,trim)
		if type%4==3:
			for i in range(2,floors,3):
				block(4.7,i*3.3+1.31,.774,6.36,2.497,1.879,BUNK)
				block(4.7,i*3.3+2.68,.74,6.49,.176,2.226,COPPER)
		pop()
	# A roofline of return pipes, insulated eaves and lift machinery.
	for h in [top-.15,top+.359]:
		block(.0,h,.0,width+1.484,.394,depth+1.72,trim if h>top else IRON)
	block(.0,top+.43,.0,width+.34,.368,depth+.573,INK)
	if type%5==0:
		for d in [-1.,1.]:
			block(.0,top+1.029,d*depth*.252,width+.113,.418,depth*.551,trim,Vector3(.218*d,.0,.0))
	elif type%3==0 or type>=12:
		var upper=6.6 if type>11 else 3.3
		block(.0,top+upper*.5,.0,width-5.3,upper,depth-4.89,plaster)
		block(.0,top+upper,.0,width-4.543,.423,depth-4.09,trim)
		top+=upper
	if type>=8:
		block(.0,top+2.651,.0,7.451,5.327,6.07,DUST)
		block(.0,top+5.64,.0,7.827,.728,6.529,IRON)
		for i in [-1.,1.]:block(.0,top+4.09,i*3.211,5.281,.78,.388,HOUSE_LIGHT)
		if type>=12:
			block(.0,top+10.23,.0,.237,11.08,.237,STEEL)
			block(.0,top+15.86,.0,.61,.717,.61,PILOT)
		for i in 3:
			block(8.946,top+1.217,(i-1)*2.823,2.128,2.432,1.995,IRON)
			block(8.946,top+2.524,(i-1)*2.823,2.471,.243,2.347,CAST)
	for i in range(1+type%4):
		var x=-width*.316+i*3.582
		var h=rng.randf_range(1.83,5.934)
		var mat=IRON if i%2==0 else COPPER
		drum(x,top+h*.5,-3.16,.547,h,mat,7)
		drum(x,top+h,-3.16,.693,.389,CAST,7)
	if type%4==1:
		for i in 2:
			var side=i*2-1
			block(side*width*.453,top-1.,.0,.796,10.399,.934,CAST)
			block(side*width*.453,top+4.17,.0,1.107,.397,1.139,PILOT)

func utility():
	# Open support piers below the upper living galleries.
	block(.0,-52.51,.0,31.882,104.2,13.137,DUST)
	block(.0,.0,.0,32.23,1.535,23.384,CAST)
	joist(.0,-1.423,11.618,32.19,1.763,1.12,IRON)
	rail(.0,.721,11.48,32.043,11,STEEL,1.197,.115)
	for s in [-1.,1.]:
		block(s*15.328,-19.3,8.136,1.488,39.61,4.931,IRON)
		block(s*15.328,-19.3,10.693,2.173,39.61,.872,CAST)
		block(s*15.328,-8.349,11.17,.673,11.736,.653,COPPER)
		for z in [-1.,1.]:
			beam(Vector3(s*14.7,-6.8,z*5.94),Vector3(s*14.7,-.418,z*11.02),.871,IRON)
	for i in 4:
		var x=-11.01+i*7.343
		block(x,-9.974,6.67,6.18,15.764,.525,INK)
		tunnel(x,-5.413,7.084,3.214,.549,.924,CAST,9)
		for s in [-1.,1.]:
			block(x+3.224*s,-14.851,7.213,.572,18.83,.693,IRON)
		block(x,-9.69,7.006,5.12,11.678,.309,BUNK)
		block(x,-5.163,7.751,5.61,.291,.538,HOUSE_LIGHT)
	truss(.0,-18.61,8.08,29.729,3.677,7,.271,IRON)

func gallery():
	# A tall service shaft supporting a light gantry under the ceiling.
	drum(.0,98.,.0,9.6,201.,IRON,16,7.2)
	frustum(.0,.0,.0,23.5,10.2,52.,DUST,16)
	for i in 10:
		segment(i*PI*.2,10.26)
		block(.0,109.,.0,1.786,196.,2.158,CAST)
		block(.0,91.,-1.273,.539,112.,.529,COPPER)
		block(.0,136.,-.737,.472,23.56,1.292,FROST)
		beam(Vector3(.0,181.,.0),Vector3(.0,267.,-53.),3.221,IRON,5.383)
		beam(Vector3(.0,148.,.0),Vector3(.0,238.,-36.),1.179,IRON)
		pop()
	for h in [36.,58.,109.,153.,183.]:
		drum(.0,h,.0,14.8,4.43,CAST,18,14.8)
		drum(.0,h-2.59,.0,14.68,1.137,IRON,18)
		drum(.0,h-3.416,.0,13.724,.739,HOUSE_LIGHT,18)
		ring(Vector3.ZERO,14.6,h+3.295,.18,BALTIC,18)
		for i in 8:
			segment(i*PI*.25,13.68)
			block(.0,h+2.941,.0,5.91,1.477,2.941,DUST)
			block(.0,h+2.996,-1.599,5.154,.687,.337,BUNK)
			pop()
	drum(.0,226.,.0,11.,68.,IRON,14,34.)
	for i in 8:
		segment(i*PI*.25,16.3)
		block(.0,79.,.0,4.681,45.13,7.47,BUNK)
		block(.0,95.13,-3.75,4.151,.986,1.071,COLD_LIGHT)
		pop()
