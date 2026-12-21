extends "res://world/depths/steel.gd"
## These were the pump houses and machine halls used by the excavation
## crews. The lift control rooms remain above the new residential street.

func hall(tall:bool):
	var h=39. if tall else 29.
	# Older round-headed windows with mullions, fanlights and a stone surround.
	block(.0,h*.5-3.,-.83,24.,h+6.,16.7,DUST)
	for floor_ in [1.,h,8.7,h-5.187]:
		block(.0,floor_,-.68,25.06,.693,17.16,CAST)
		block(.0,floor_+.423,-.68,25.391,.288,17.691,COPPER)
	for side in [-1.,1.]:
		block(11.384*side,h*.483,7.603,1.617,h,.969,CAST)
		block(11.383*side,h*.501,8.153,.471,h-.16,.361,COPPER)
		drum(10.069*side,h*.564,8.618,.579,h*1.247,CAST,11)
		for i in 6:drum(10.069*side,h*(.087+i*.165),8.622,.701,.326,IRON,12)
		beam(Vector3(10.04*side,2.,9.7),Vector3(8.839*side,-3.,15.69),.987,CAST,1.013)
	for i in 4:
		var x=(i-1.5)*4.573
		block(x,3.926,7.656,3.529,6.713,.612,INK)
		for j in 8:
			block(x,1.391+j*.65,8.016,3.31,.214,.147,STEEL)
		block(x,7.074,8.277,4.173,.347,1.431,IRON)
		block(x,7.022,9.027,3.539,.216,.18,HOUSE_LIGHT)
		block(x,h*.5+1.011,7.651,3.71,h-18.329,.514,INK)
		block(x,h*.5+1.316,7.893,3.39,h-19.,.111,Color(.839,.479,.219,.238))
		for dx in [-1.478,-.571,.571,1.478]:
			block(x+dx,h*.5+1.37,8.067,.143,h-18.27,.239,IRON)
		for j in range(6 if tall else 3):
			block(x,11.828+j*3.258,8.101,3.879,.189,.179,CAST)
		tunnel(x,h-8.357,7.913,1.938,.459,.726,CAST,14)
		tube(Vector3(x,h-8.33,7.616),Vector3(x,h-8.33,7.976),1.513,Color(.89,.488,.234,.237),16)
		for j in 7:
			var theta=j*PI/7.
			beam(Vector3(x,h-8.29,8.097),Vector3(x+1.661*cos(theta),h-8.29+sin(theta)*1.62,8.096),.091,CAST)
	for height in [8.89,h-4.718]:
		rail(.0,height,9.883,24.116,12,STEEL)
		block(.0,height,8.975,24.514,.264,2.037,IRON)
		for j in 9:
			beam(Vector3(-10.41+2.61*j,height,9.857),Vector3(-10.41+2.61*j,height-1.218,7.851),.149,CAST)
	for side in [-1.,1.]:
		block(side*6.162,h+2.681,-.723,13.608,.51,18.681,COPPER,Vector3(.0,.0,-side*.341))
		for j in 5:
			block(side*6.162,h+3.013,-8.137+j*3.73,13.74,.221,.243,CAST,Vector3(.0,.0,-side*.341))
	for side in [-1.,1.]:
		var near=frame*Vector3(-12.641,h+.21,side*8.134-.506)
		var far=frame*Vector3(12.641,h+.21,side*8.134-.506)
		var peak=frame*Vector3(.0,h+4.91,side*8.134-.506)
		tri(near,far,peak,DUST,frame.basis*(side*Vector3.BACK))
		tube(Vector3(.0,h+2.378,side*8.03-.506),Vector3(.0,h+2.378,side*8.399-.506),1.513,IRON,16)
		tube(Vector3(.0,h+2.378,side*8.394-.506),Vector3(.0,h+2.378,side*8.543-.506),1.219,INK,16)
		for j in 7:
			var width=sqrt(1.46-pow((j-3.)*.331,2.))*2.
			block(.0,h+2.378+(j-3.)*.331,side*8.604-.506,width,.142,.093,CAST)
	block(.0,h+5.389,-.648,4.681,2.969,17.618,IRON)
	block(.0,h+6.823,-.637,5.336,.268,17.973,BALTIC)
	for x in [-2.347,2.347]:
		for j in 7:block(x,h+5.716,-7.791+j*2.311,.201,1.617,1.879,HOUSE_LIGHT)
	for n in range(2 if tall else 3):
		var x=-9.+n*6.31
		var cap=h+12.-2.431*n
		pipe(x,cap*.5,-9.2,1.652,cap,COPPER,n+4)
		drum(x,cap,-9.2,2.041,.739,CAST,12)
		drum(x,cap+.543,-9.2,1.653,.221,INK,11)
	# Number plate behind the lighted gantry, below the eaves.
	block(.0,h-2.522,8.31,8.811,4.679,.413,PITCH)
	for y in [-2.206,2.206]:block(.0,h-2.522+y,8.617,8.771,.118,.141,BRASS)
	for x in [-4.311,4.311]:block(x,h-2.522,8.617,.132,4.631,.133,BRASS)
	for x in [-3.731,3.731]:
		lamp(x,h-2.167,8.945,1.46,MESH_LIGHT)
		block(x,h-1.26,8.734,.088,.561,.52,IRON)

func lighthouse():
	# The old shift clock, rebuilt around the cage motors.
	drum(0.,28.7,.0,8.9,60.,DUST,10,7.51)
	drum(0.,60.,.0,9.8,4.,CAST,12)
	drum(0.,61.,.0,10.4,.716,COPPER,12)
	for i in 10:
		segment(i*TAU/10.,8.1)
		block(.0,32.,-.1,.891,56.,1.283,CAST)
		block(.0,39.,-.79,.238,31.,.421,COPPER)
		pop()
	drum(.0,68.,.0,8.,12.,IRON,16)
	for i in 12:
		segment(i*TAU/12.,7.937)
		block(.0,68.13,-.3,3.428,9.68,.521,Color(.782,.471,.246,.238))
		block(.0,67.31,-.619,.193,9.866,.231,CAST)
		for y in [65.399,68.124,70.171]:block(.0,y,-.62,3.756,.234,.221,CAST)
		pop()
	drum(.0,74.669,.0,9.618,1.261,CAST,16)
	frustum(.0,75.3,.0,9.611,2.227,9.751,COPPER,16)
	for i in 16:
		segment(i*TAU/16.,9.83)
		beam(Vector3(.0,75.,.0),Vector3(.0,85.,7.63),.437,STEEL)
		pop()
	drum(.0,85.,.0,3.317,.747,IRON,12)
	drum(.0,88.73,.0,.328,6.871,COPPER,8)
	drum(.0,92.124,.0,.565,.787,PILOT,9)
	for turn in [0.,-PI*.5,PI*.5]:
		push(Vector3.ZERO,turn)
		tube(Vector3(0.,51.,7.4),Vector3(0.,51.,8.733),5.227,IRON,32)
		tube(Vector3(0.,51.,8.67),Vector3(0.,51.,8.967),4.737,BRASS,32)
		tube(Vector3(0.,51.,8.966),Vector3(0.,51.,9.066),4.167,HOUSE_LIGHT,32)
		for i in 12:
			var a=i*TAU/12.
			var d=Vector3(cos(a),sin(a),.0)
			beam(Vector3(.0,51.,9.126)+d*3.346,Vector3(.0,51.,9.126)+d*3.828,.195,INK)
		beam(Vector3(.0,51.,9.267),Vector3(2.467,52.664,9.268),.291,IRON)
		beam(Vector3(.0,51.,9.267),Vector3(-2.121,53.723,9.268),.206,PITCH)
		pop()
