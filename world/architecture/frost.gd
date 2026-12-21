extends "res://world/architecture/kit.gd"
## Roof-edge snow is part of the existing weather-controlled rime batch.
## It never draws during the warm months. The dark zinc pipe remains visible
## between drifts, especially where occupants have broken off the longer ice.
const District=preload("res://world/architecture/dwellings.gd")
const P=preload("res://data/places.gd")
const RIME=Color(.692,.796,.867,.12)
const ICE=Color(.574,.707,.811,.26)

func lip(cx:float,y:float,z:float,width:float,depth:float,drops:int)->void:
	var n=maxi(4,ceili(width/.283))
	var last=[]
	for j in n+1:
		var u=float(j)/n
		var x=cx+width*(u-.5)
		var f=.15+.85*sin(PI*u)
		var wave=.845+.179*sin(10.*u+cx)+.071*cos(21.*u+width)
		var h=depth*f*wave*k.rng.randf_range(.914,1.092)
		var end=z+.079+.097*f+k.rng.randf_range(-.018,.026)
		var points=[
			Vector3(x,y-.081,z-.194),
			Vector3(x,y+.052+h,z-.071),
			Vector3(x,y+h*.623-.013,end-.034),
			Vector3(x,y-.103-h*.53,end),
			Vector3(x,y-.206,z+.034)
		]
		if j>0:
			for p in 4:quad(last[p],last[p+1],points[p+1],points[p],RIME if p<2 else F.SNOW)
		else:
			tri(points[0],points[1],points[2],RIME)
			tri(points[0],points[2],points[3],RIME)
			tri(points[0],points[3],points[4],RIME)
		if j==n:
			tri(points[2],points[1],points[0],RIME)
			tri(points[3],points[2],points[0],RIME)
			tri(points[4],points[3],points[0],RIME)
		last=points
	for j in drops:
		var a=Vector3(cx+width*k.rng.randf_range(-.406,.406),y-.08,z+.082)
		var length=k.rng.randf_range(.19,.56)*(.74 if j%3 else 1.11)
		var r=k.rng.randf_range(.028,.063)
		var tip=a+Vector3(k.rng.randf_range(-.04,.027),-length,k.rng.randf_range(-.013,.065))
		k.tube(a,tip,r,ICE if j%4==1 else RIME,5,0.,false)

func pair(w:float,y:float,z:float,rise:float,drops:int)->void:
	for s in [-1.,1.]:
		var n=k.rng.randf_range(.258,.347)
		lip(s*w*n,y,z,w*k.rng.randf_range(.139,.214),rise,drops)

func _step_snow(center:Vector3,width:float,run:float,level:float,count:int)->void:
	# The middle of the stair is kept swept. Wind packs the snow against
	# the outside edge and beneath the handrail instead.
	for sign_x in [-1.,1.]:
		for i in count:
			var y=level*(1.-float(i)/count)+.007
			var depth=run/count
			var z=center.z+depth*(i+.5)
			var x=center.x+sign_x*(width*.5-.113)
			var base=Vector3(x,y,z)
			var a=base+Vector3(-.161,0.,depth*.523)
			var b=base+Vector3(.161,0.,depth*.53)
			var c=base-Vector3(-.161,0.,depth*.518)
			var d=base-Vector3(.164,0.,depth*.516)
			var top=base+Vector3(sign_x*.017,.092+.044*cos(i*1.63+z),.008)
			tri(a,b,top,F.SNOW)
			tri(b,c,top,RIME)
			tri(c,d,top,F.SNOW)
			tri(d,a,top,RIME)

func roofs()->void:
	# Doors, light boxes and wall plaques are left clear below the drip line.
	_step_snow(P.loc("house")+Vector3(0,0,3.26),2.267,1.6,.462,3)
	_step_snow(P.loc("school")+Vector3(0,0,4.5755),4.628,1.543,.533,3)
	_step_snow(P.loc("clinic")+Vector3(0,0,4.257),3.742,1.437,.516,3)
	_step_snow(P.loc("hall")+Vector3(0,0,4.671),5.982,1.97,.641,4)
	k.push(P.loc("house"))
	pair(8.45,3.697,3.689,.173,7)
	for s in [-1.,1.]:
		lip(s*3.916,3.697,3.689,.53,.089,3)
		lip(s*1.038,3.107,4.789,.571,.108,2)
	k.pop()
	# Snow gathers on the timber shelf as well as the main roof.
	k.push(P.loc("school"))
	for s in [-1.,1.]:lip(6.106*s,9.542,4.958,4.331,.201,9)
	for s in [-1.,1.]:lip(s*1.859,3.641,6.334,.914,.091,3)
	k.pop()
	k.push(P.loc("clinic"))
	pair(10.717,7.237,4.531,.166,6)
	lip(-1.241,3.491,5.714,1.419,.111,3)
	k.pop()
	k.push(P.loc("north"))
	for s in [-1.,1.]:
		for section in 4:
			var x=s*(8.056+section*4.397)
			lip(x,6.082,6.547,2.116+.51*cos(x),.131+.037*sin(x),4)
	k.pop()
	k.push(P.loc("signal"))
	pair(5.889,14.075,6.121,.176,6)
	for s in [-1.,1.]:lip(16.813*s,5.401,3.622,3.162,.163,6)
	k.pop()
	for district in P.BLOCKS:
		for j in P.BLOCKS[district].size():
			var site=P.BLOCKS[district][j]
			var slot=District.residence_slot(district,j)
			var shape=District.HOUSES[slot]
			var y=.658+shape[2]*shape[3]
			k.push(Vector3(site[0],0,site[1]),0. if j%3!=1 else PI)
			for side in 2:
				var transverse=slot in [0,4]
				k.push(Vector3.ZERO,PI*side+(PI*.5 if transverse else .0))
				var span=shape[1] if transverse else shape[0]
				var edge=shape[0]*.5+.408 if transverse else shape[1]*.5+(.207 if slot==3 else .408)
				var height=y+.667 if slot==3 else y
				if slot==4:height+=2.895 if side==0 else 2.047
				var x=span*k.rng.randf_range(.224,.374)*(-1. if (side+slot)%2 else 1.)
				lip(x,height,edge,k.rng.randf_range(1.68,2.99),k.rng.randf_range(.102,.223),4)
				k.pop()
			k.pop()
