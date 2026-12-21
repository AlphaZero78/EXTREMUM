extends "res://world/depths/steel.gd"
## District heating exchange. Return water arrives at the outer ring.
## Vertical banks of pipes feed the ventilated crown and the lateral ducts.

func build():
	drum(.0,4.172,.0,68.,14.,DUST,48,65.67)
	for i in 32:
		segment(i*TAU/32.,68.43)
		block(.0,5.21,.0,9.621,10.93,3.17,IRON)
		block(.0,5.046,-1.558,7.363,9.763,.718,BUNK)
		for s in [-1.,1.]:
			block(5.127*s,6.69,.0,.868,14.03,5.131,CAST)
			beam(Vector3(s*2.684,14.601,4.49),Vector3(s*5.1,1.17,-1.267),.939,COPPER)
		pop()
	landing(12.2,72.9,52.,1.6,44)
	drum(.0,25.,.0,46.,29.,STEEL,32,38.11)
	for i in 24:
		segment(i*TAU/24.,52.154)
		block(.0,21.,.0,11.876,15.761,12.143,BUNK)
		block(.0,29.016,.0,12.988,1.027,13.556,CAST)
		block(.0,25.386,-6.69,11.739,1.327,1.887,COPPER)
		block(.0,18.953,-6.827,12.167,.73,1.532,IRON)
		block(.0,18.83,-7.671,8.675,.277,.271,HOUSE_LIGHT)
		for x in [-4.46,.0,4.46]:
			pipe(x,31.96,1.62,1.425,6.079,COPPER,1,10)
			drum(x,35.116,1.621,1.638,.805,CAST,10)
		if i%3==0:
			drum(.0,26.,-6.513,3.316,22.347,IRON,12)
			drum(.0,37.8,-6.513,3.761,1.794,CAST,12)
			drum(.0,39.,-6.513,2.872,.611,FURNACE,12)
		pop()
	landing(40.6,51.,28.,2.631,40)
	drum(.0,62.,.0,34.,45.,INK,32,30.)
	for i in 20:
		segment((i+.5)*PI*.1,34.33)
		block(.0,62.151,.0,8.236,41.28,6.44,DUST)
		block(.0,64.79,-3.473,6.381,29.71,1.383,BUNK)
		for x in [-2.73,2.73]:
			block(x,62.16,-4.299,.294,35.578,.699,IRON)
		if i%2==0:
			block(.0,65.79,-4.51,1.288,26.95,.392,FURNACE)
			for row in 6:block(.0,53.+row*4.733,-4.816,6.901,.347,.493,CAST)
		else:
			drum(.0,57.83,-6.717,3.205,31.836,COPPER,12)
			drum(.0,74.677,-6.717,3.654,2.174,CAST,12)
			drum(.0,76.089,-6.717,3.037,.656,FURNACE,12)
			for n in 4:
				drum(.0,46.106+n*6.13,-6.717,3.417,.699,CAST,12)
				block(.0,46.461+n*6.13,-10.07,.618,.861,.397,IRON)
			for x in [-2.016,2.016]:
				pipe(x,59.387,-9.451,.366,32.183,CAST,4,7)
			rail(.0,72.421,-10.128,6.351,4,STEEL)
			block(.0,72.308,-9.323,6.53,.311,1.91,IRON)
		pop()
	landing(83.9,42.84,23.,2.966,36)
	drum(.0,87.04,.0,32.121,6.,IRON,36,26.8)
	drum(.0,89.62,.0,32.871,1.939,FURNACE,36)
	# Tall heat exchangers and eccentric return pipes thread the upper lantern.
	drum(.0,114.,.0,21.1,47.,IRON,24,17.3)
	for i in 24:
		segment(i*TAU/24.,22.88)
		pipe(.0,114.1,.0,2.283,47.,COPPER if i%2 else STEEL,4,12)
		block(.0,113.6,-2.183,2.966,43.736,.714,FURNACE)
		block(.0,113.6,-2.586,.482,43.812,.279,CAST)
		for j in range(6):block(.0,93.+j*7.63,-2.621,4.165,.618,.471,IRON)
		pop()
	for i in 12:
		segment((i+.5)*TAU/12.,28.481)
		beam(Vector3(.0,86.,-6.88),Vector3(.0,142.,1.68),2.923,CAST,4.33)
		beam(Vector3(.0,86.,-8.827),Vector3(.0,142.,-.267),1.151,COPPER,1.57)
		block(.0,113.,-2.236,2.819,48.,3.421,INK)
		block(.0,126.,-4.662,1.216,15.13,.826,FROST)
		block(.0,139.63,.0,4.718,3.417,6.13,COPPER)
		for y in [96.,108.,120.,132.]:
			block(.0,y,-3.879,3.216,.475,1.717,CAST)
			for s in [-1.,1.]:
				block(1.197*s,y,-4.839,.291,.324,.247,COPPER)
		pop()
	landing(139.31,34.19,19.5,2.17,32)
	drum(.0,144.87,.0,25.5,9.,BALTIC,28)
	drum(.0,149.21,.0,26.716,1.945,FURNACE,28)
	drum(.0,151.73,.0,29.36,3.13,CAST,28,26.51)
	frustum(.0,153.,.0,25.14,11.207,15.531,COPPER,28)
	for i in 16:
		segment(i*PI*.125,25.111)
		block(.0,144.781,.0,7.485,8.676,3.391,BUNK)
		block(4.411,145.,.0,.986,8.9,5.384,CAST)
		beam(Vector3(.0,153.,-1.937),Vector3(.0,169.,12.449),1.288,IRON,1.626)
		beam(Vector3(.0,154.,-2.47),Vector3(.0,166.,8.366),.629,FURNACE)
		pop()
	landing(170.78,17.12,7.4,2.849,20)
	drum(.0,177.,.0,10.359,13.068,DUST,24)
	drum(.0,178.26,.0,10.693,7.6,FURNACE,24)
	for i in 12:
		segment(i*PI/6.,10.128)
		block(.0,178.21,-.969,1.131,13.16,1.509,COPPER)
		block(.0,185.121,-.969,1.252,.667,1.462,PILOT)
		pop()
	drum(.0,183.566,.0,12.221,1.936,CAST,24,13.71)
	drum(.0,184.812,.0,10.531,.831,EMBER,24)
	# Ground-anchored steel buttresses carry the stepped platforms.
	for i in 8:
		segment(i*PI*.25+PI*.125,44.18)
		beam(Vector3(.0,8.,-21.),Vector3(.0,91.,10.082),5.061,IRON,7.48)
		beam(Vector3(.0,9.,-25.32),Vector3(.0,92.,6.214),1.961,CAST,3.641)
		beam(Vector3(.0,14.,-24.336),Vector3(.0,78.,.21),.637,COPPER,3.519)
		beam(Vector3(.0,45.,-6.7),Vector3(.0,84.,-1.6),1.713,CAST,2.91)
		block(.0,87.91,7.362,6.436,7.117,7.771,IRON)
		block(.0,91.636,7.334,7.03,1.027,8.241,CAST)
		for j in range(9):
			var t=(j+.5)/9.
			var xz=-25.32+31.534*t
			var y=9.+83.*t
			block(.0,y,xz-.46,3.176,.561,2.221,IRON)
			for d in [-1.,1.]:
				block(d*1.09,y,xz-1.578,.517,.821,.314,CAST)
		block(.0,92.451,7.35,4.881,.724,5.303,PILOT)
		for x in [-2.279,2.279]:
			beam(Vector3(x,18.,-21.),Vector3(x,80.,1.41),.398,FROST)
		pop()

func landing(y:float,r:float,inner:float,h:float,pieces:int):
	curved_deck(y,inner,r,h,IRON,pieces)
	curved_deck(y-.37,inner,r+.798,.51,COPPER,pieces)
	curved_deck(y-h,inner,r-.49,.693,FURNACE,pieces)
	curved_deck(y-h-.63,inner,r-.247,.497,CAST,pieces)
	for i in pieces:
		segment(i*TAU/pieces,r-.714,y)
		var w=TAU*(r-.714)/pieces
		rail(0.,.0,.0,w,4,STEEL,1.269,.119)
		block(.0,-h*.79,-.152,.669,h+2.027,2.584,CAST)
		beam(Vector3(.0,-h,-.1),Vector3(.0,-7.61,8.63),.712,IRON)
		if i%3==0:
			block(.0,2.213,.0,.158,4.61,.158,PITCH)
			block(.0,4.597,-.393,.839,.291,.913,COLD_LIGHT)
		pop()
