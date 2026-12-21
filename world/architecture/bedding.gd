extends "res://world/architecture/room_tools.gd"
## Tubular iron bed. Weaving follows the arc length of a draped surface
## so that the two worn bands turn down over the edge of the mattress.
const TARTAN=Color(.193,.345,.304,.85)
const STRIPE=Color(.537,.236,.149,.85)
const QUILT=Color(.547,.527,.425,.85)
const ENAMEL=Color(.283,.364,.344,.35)
const BED=Vector3(3.07,FLOOR,-.586)

func room():
	k.push(BED)
	frame()
	linen()
	coverlet()
	trunk()
	k.pop()
	side_table()
	chair()
	stool()

func frame():
	for s in [-1.,1.]:
		k.block(.527*s,.376,0.,.061,.082,2.006,F.IRON)
		k.block(.527*s,.399,0.,.047,.016,2.01,BRONZE)
	for n in 12:
		k.block(0.,.374,(n-5.5)*.169,1.069,.038,.126,grain(ASH,.643+.044*(n%4)))
	for front in [false,true]:
		var z=.996 if front else -.996
		var high=.793 if front else 1.091
		for s in [-1.,1.]:
			var x=.538*s
			k.drum(x,.004,.996 if front else -.996,.042,.008,F.IRON,12)
			lathe(x,0.,z,[[.002,.04],[.041,.043,BRONZE],[.062,.032],[high-.116,.032],[high-.101,.044,BRONZE],[high-.079,.043],[high-.046,.032],[high,.028],[high+.016,.047,BRONZE],[high+.029,.042]],ENAMEL,12)
			oval(x,high+.062,z,.09,.087,.09,BRONZE,14,8)
			k.drum(x,.366,z,.045,.095,F.IRON,12)
		k.tube(Vector3(-.521,.404,z),Vector3(.521,.404,z),.022,ENAMEL,10)
		var row=[]
		for i in 27:
			var x=-.52+i*.04
			row.append(Vector3(x,high-.039-.522*x*x,z))
		tubing(row,.024,ENAMEL,12)
		for j in range(-3,4):
			var x=j*.127
			var h=high-.042-.522*x*x
			var r=.012 if j%2 else .017
			k.drum(x,(h+.409)*.5,z,r,h-.393,ENAMEL,9)
			k.drum(x,h-.049,z,.023,.034,BRONZE,9,.018)
			if not front:
				k.drum(x,h-.215,z,.024,.025,BRONZE,9,.018)
				if j<3:strap(x+.0635,h-.138,z-.007,.064,.069,.011,.014,ENAMEL,14,.0,TAU)
		if not front:
			soft(0.,.662,z+.028,.221,.076,.032,.02,BRONZE)
			lettering("北站   07",0.,.662,z+.046,.034,LETTER)

func linen():
	oval(0.,.476,0.,1.113,.187,1.935,grain(LINEN,.91),36,18,.227)
	slab(0.,.516,.0,1.115,.083,1.937,.075,LINEN,5)
	for s in [-1.,1.]:
		k.tube(Vector3(.551*s,.469,-.937),Vector3(.551*s,.469,.937),.006,FLAX,6)
		for j in 9:
			k.tube(Vector3(.557*s,.419,-.79+j*.189),Vector3(.557*s,.441,-.789+j*.189),.0029,HEMP,5)
	# Linen pillow, with a welt and a shallow seam at either end.
	k.push(Vector3(.013,.645,-.721),-.062)
	turn(Vector3.RIGHT,.12)
	oval(0.,0.,0.,.87,.205,.433,IVORY,32,17,.537)
	var welt=[]
	for j in 53:
		var a=j*TAU/52.
		var vx=signf(cos(a))*pow(absf(cos(a)),.487)
		var vz=signf(sin(a))*pow(absf(sin(a)),.487)
		welt.append(Vector3(.437*vx,.009*cos(3.*a),.223*vz))
	tubing(welt,.006,FLAX,7)
	for s in [-1.,1.]:
		tubing([Vector3(.402*s,0.,.165),Vector3(.407*s,.042,.126),Vector3(.404*s,.074,0.),Vector3(.407*s,.042,-.126),Vector3(.402*s,0.,-.165)],.005,HEMP,6)
	k.pop()

func fold(u:float,v:float)->Vector3:
	# U is the signed distance from the middle in metres. Both ends hang
	# free. A deeper crease on the near side breaks the bilateral symmetry.
	var a=absf(u)
	var side=signf(u)
	var x=u
	var y=.633
	var t=smoothstep(.49,.85,a)
	if a>.48:
		var curl=minf(PI*.5,(a-.48)*10.)
		x=side*(.48+.104*sin(curl)+maxf(.0,a-.639)*.156)
		y-=.103*(1.-cos(curl))+maxf(.0,a-.639)
	var w=sin(20.41*v+u*.94)+.728*sin(35.72*v-3.14*u)+.33*sin(47.*v+2.1)
	x+=.017*t*w
	y+=.014*(1.-t)*w+.01*sin(18.*u-2.*v)+.008*cos(29.*u+9.1*v)
	y+=.017*exp(-pow((u+.293)*16.-v*3.,2.))+.025*exp(-pow((v-.122)*24.,2.))
	var z=lerpf(-.511,.92,v)+.021*sin(4.*u+v*5.)+.016*t*cos(16.7*v)
	return Vector3(x,y,z)

func coverlet():
	# Batting and the light turnback are sewn to the upper cover. Close the
	# exposed foot and head of the quilt, including both hanging corners.
	oval(.0,.563,.195,1.082,.11,1.416,grain(QUILT,.798),32,12,.373)
	var cloth=[]
	var u0=-.93
	var n=58
	var m=51
	var seam_a=[]
	var seam_b=[]
	var edge=[]
	for j in m+1:
		var v=float(j)/m
		var row=[]
		for i in n+1:
			var u=u0+1.786*i/n
			var here=fold(u,v)
			row.append(here)
			if i==0:seam_a.append(here)
			if i==n:seam_b.append(here)
			if j==m:edge.append(here)
			if i==0 or j==0:continue
			var c=TARTAN
			if j in [1,42,44,45,46,48,51]:c=STRIPE
			elif j in [2,43,47,49] or i in [1,4,55,58]:c=QUILT
			elif i in [2,3,56,57]:c=STRIPE
			elif j%8==0 or i%8==0:c=grain(TARTAN,1.23)
			elif (int(i/8)+int(j/8))%2:c=grain(TARTAN,.902)
			var factor=.966+.038*sin(v*9.46+u*14.41)
			quad(cloth[i-1],row[i-1],here,cloth[i],grain(c,factor))
		cloth=row
	tubing(seam_a,.007,HEMP,6)
	tubing(seam_b,.007,HEMP,6)
	tubing(edge,.008,HEMP,7)
	for v in [.0,1.]:
		var cap=[]
		for i in range(n+1):
			var u=u0+1.786*i/n
			var pt=fold(u,v)
			var tuck=clampf((.668-absf(u))/.161,.0,1.)
			var under=Vector3(pt.x*.971,lerpf(pt.y-.014,.543,tuck),pt.z+.037*(1.-2.*v))
			cap.append([pt,under])
			if i:quad(cap[i-1][0],cap[i][0],under,cap[i-1][1],grain(QUILT,.881+.046*sin(i*3.81)))
		if v==0.:
			var seam=[]
			for item in cap:seam.append(item[0])
			tubing(seam,.0061,HEMP,6)
	# Turned-over light lining, pinned down at one corner.
	var last=[]
	for j in 8:
		var v=.012+j*.019
		var row=[]
		for i in 51:
			var u=-.767+i*.03
			var p=fold(u,v+.014*cos(u*8.13))
			var normal=(fold(u,v+.01)-fold(u,v-.01)).cross(fold(u+.01,v)-fold(u-.01,v)).normalized()
			row.append(p+normal*(.032+.014*sin(PI*j/7.)))
			if j and i:quad(last[i-1],row[i-1],row[i],last[i],grain(FLAX if j==6 else LINEN,.983+.031*sin(9.03*u)))
		if j==7 or j==0:
			tubing(row,.009,FLAX,8)
			for i in range(1,row.size()):
				var a=-.767+(i-1)*.03
				var b=a+.03
				quad(row[i-1],row[i],fold(b,v+.014*cos(8.13*b)),fold(a,v+.014*cos(8.13*a)),grain(LINEN,.898))
		last=row
	# Visible needle repair on the near side.
	var first=fold(-.733,.586)+Vector3(-.018,0.,0.)
	k.push(first,-PI*.5)
	turn(Vector3.BACK,-.081)
	soft(0.,0.,0.,.157,.132,.009,.008,HEMP,2)
	for s in [-1.,1.]:
		for i in 7:
			flash(s*.071,(i-3)*.017,.006,.017,.0031,LINEN,s*.12)
			flash((i-3)*.02,s*.059,.006,.0031,.016,LINEN,.101)
	k.pop()

func trunk():
	# A canvas suitcase with two brass catches, stowed under the springs.
	k.push(Vector3(-.212,.0,-.126),-1.63)
	for x in [-.284,.284]:
		for z in [-.16,.16]:k.drum(x,.004,z,.019,.008,F.CAST,8)
	soft(.0,.119,0.,.714,.228,.427,.022,grain(ROSEWOOD,.944))
	slab(0.,.224,0.,.724,.052,.434,.033,ROSEWOOD)
	for x in [-.235,.235]:
		k.block(x,.114,.218,.042,.207,.009,HEMP)
		k.block(x,.236,.0,.044,.033,.453,HEMP)
		k.block(x,.189,.227,.062,.049,.018,BRONZE)
	tubing([Vector3(-.078,.136,.224),Vector3(-.078,.136,.261),Vector3(-.061,.136,.279),Vector3(.066,.136,.279),Vector3(.081,.136,.261),Vector3(.081,.136,.224)],.012,WALNUT)
	k.pop()

func side_table():
	k.push(Vector3(3.127,FLOOR,-2.142),-PI*.5)
	for sx in [-1.,1.]:
		for sz in [-1.,1.]:
			k.block(.274*sx,.308,.207*sz,.059,.616,.059,CEDAR)
	k.block(0.,.436,0.,.55,.319,.409,WALNUT)
	for i in 2:
		var y=.361+.147*i
		soft(0.,y,.202,.494,.136,.041,.011,CHERRY,2)
		outline(0.,y,.225,.453,.094,.009,.004,OAK)
		knob(0.,y,.232,.023)
	slab(0.,.627,0.,.652,.061,.526,.049,OAK)
	slab(0.,.165,0.,.576,.028,.432,.051,ROSEWOOD)
	thin_book(Vector3(-.113,.658,.027),.232,.042,.329,WINE)
	thin_book(Vector3(-.102,.7,.016),.194,.026,.263,grain(GREEN,.661))
	# A medicine bottle with a paper label and a small glass.
	lathe(.153,.658,-.094,[[.0,.049],[.014,.056],[.146,.056],[.178,.027],[.199,.026],[.211,.031]],grain(WINE,.74),16)
	k.drum(.153,.882,-.094,.028,.042,OAK,12)
	k.drum(.153,.748,-.094,.057,.078,IVORY,16)
	panel(.153,.759,-.036,.027,.009,INK_RED)
	panel(.153,.759,-.035,.009,.027,INK_RED)
	k.drum(.165,.712,.106,.04,.108,GLAZE,18,.046)
	k.pop()

func chair():
	k.push(Vector3(-1.708,FLOOR+.018,.144),.254)
	for sx in [-1.,1.]:
		for sz in [-1.,1.]:
			var a=Vector3(.232*sx,.004,.219*sz)
			var b=Vector3(.188*sx,.422,.179*sz)
			k.tube(a,b,.022,CHERRY,10,.029)
			k.tube(a,a.lerp(b,.116),.026,WALNUT,10)
			k.tube(a.lerp(b,.689),a.lerp(b,.745),.031,BRONZE,10)
		k.tube(Vector3(.215*sx,.167,-.2),Vector3(.215*sx,.167,.2),.016,WALNUT,8)
		tubing([Vector3(sx*.186,.361,.187),Vector3(sx*.196,.713,.231),Vector3(sx*.195,.942,.278)],.024,ROSEWOOD)
	k.tube(Vector3(-.219,.198,.189),Vector3(.219,.198,.189),.019,CHERRY,9)
	slab(0.,.434,0.,.507,.062,.474,.071,ROSEWOOD,5)
	oval(0.,.479,-.021,.442,.064,.407,grain(WOOL,.748),16,9,.458)
	for i in range(-2,3):
		k.tube(Vector3(i*.061,.45,.203),Vector3(i*.07,.833,.267),.012,CEDAR,8)
	k.push(Vector3(0.,.85,.261))
	turn(Vector3.RIGHT,.194)
	soft(0.,0.,0.,.477,.176,.049,.031,CHERRY)
	outline(0.,0.,.026,.409,.113,.007,.003,OAK)
	k.pop()
	# The previous occupant's knitted scarf, draped over the high back.
	var path=[]
	for i in range(13):
		path.append(Vector3(.061,.564+i*.031,.159+.058*i/12.))
	for i in range(11):
		var a=PI*i/10.
		path.append(Vector3(.061,.939+.056*sin(a),.274-.057*cos(a)))
	for i in range(18):
		path.append(Vector3(.061+.023*sin(PI*i/17.),.93-.032*i,.335+.013*sin(.404*i)))
	var last=[]
	for i in path.size():
		var row=[]
		for j in 9:
			var a=path[i]+Vector3(.023*(j-4),.0045*sin(1.376*j),.007*sin(j*2.1+i*.101))
			row.append(a)
			if i and j:quad(last[j-1],row[j-1],a,last[j],FLAX if i in [2,4,34,36,37] else grain(GARNET,.886+.125*sin(j*2.3)))
		last=row
	for j in 9:k.tube(last[j],last[j]+Vector3(.008*sin(j),-.059,.015*cos(j)),.004,HEMP,6)
	k.pop()

func stool():
	k.push(Vector3(-2.869,FLOOR,-.276),.179)
	for j in 3:
		var a=j*TAU/3.
		var lateral=Vector3(cos(a),0.,sin(a))
		k.tube(lateral*.226,lateral*.163+Vector3.UP*.378,.022,CEDAR,10,.033)
	k.drum(0.,.383,0.,.226,.069,grain(OAK,.739),23,.231)
	k.drum(0.,.424,0.,.232,.018,OAK,24,.22)
	k.pop()
