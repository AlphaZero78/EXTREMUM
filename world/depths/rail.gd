extends "res://world/depths/steel.gd"
## Electric passenger line spanning the lower tier.

const Stock=preload("res://world/industrial/rail.gd")

func bridge():
	for i in range(-5,6):
		push(Vector3(i*48.+24.,.0,.0))
		block(.0,-.31,.0,48.,1.233,8.754,CAST)
		block(.0,-1.17,.0,48.,.733,9.638,IRON)
		for s in [-1.,1.]:
			block(.0,.36,s*.865,48.,.243,.201,STEEL)
			block(.0,.314,s*4.226,48.,.263,.573,INK)
			truss(.0,-4.367,s*3.992,48.,5.039,9,.369,CAST,false)
			rail(.0,.424,s*4.27,48.,23,STEEL,1.19,.079)
			block(.0,-1.09,s*4.878,43.,.265,.292,COPPER)
			for x in [-12.,.0,12.]:
				block(x,-1.351,s*4.976,3.362,.318,.356,HOUSE_LIGHT)
		for j in 24:
			block((j-11.5)*2.,.317,.0,.421,.19,4.648,WOOD)
		for s in [-1.,1.]:
			upright(-24.,4.497,s*3.671,.361,8.717,.342,IRON)
			block(-24.,8.038,s*3.912,.946,.319,1.014,COLD_LIGHT)
			wire(Vector3(-24.,8.539,s*3.709),Vector3(24.,8.539,s*3.709),1.28,.056,PITCH)
			wire(Vector3(-24.,7.416,s*1.134),Vector3(24.,7.416,s*1.134),.167,.059,PITCH)
			var p=Vector3(-24.,-5.276,3.14*s)
			beam(p,p+Vector3(11.818,-.05,.0),.763,IRON)
			beam(p+Vector3(-.0,-12.512,.0),p+Vector3(14.83,.0,.0),.936,IRON)
			beam(p+Vector3(.0,-12.512,.0),p+Vector3(-14.83,.0,.0),.936,IRON)
		block(-24.,8.464,.0,.428,.652,8.761,CAST)
		block(-24.,7.384,.0,.244,.286,6.119,IRON)
		push(Vector3(-24.,.0,.0))
		block(.0,-12.163,.0,8.629,11.861,8.295,DUST)
		block(.0,-8.729,.0,10.461,2.364,10.31,CAST)
		block(.0,-17.38,.0,9.426,1.961,9.763,IRON)
		for sx in [-1.,1.]:
			block(.0,-11.827,sx*4.312,3.68,3.856,.49,IRON)
			block(.0,-11.736,sx*4.602,3.146,2.983,.211,CAUTION)
			for t in [-3.72,-1.903,1.903,3.72]:
				block(t,-13.432,sx*4.27,.284,7.46,.409,CAST)
			block(.0,-8.927,sx*5.223,8.772,.1,.058,STEEL)
			for j in 7:block((j-3)*1.427,-7.631,sx*5.289,.167,.477,.174,COPPER)
		for pair in [-1.,1.]:
			drum(pair*2.742,-42.36,.0,2.632,51.53,CAST,8,1.793)
			block(pair*2.75,-37.12,1.927,.343,36.83,.683,COPPER)
			block(pair*2.75,-15.601,4.328,.214,5.349,.235,MESH_LIGHT)
		truss(.0,-40.46,.0,5.471,11.21,2,.443,INK)
		pop()
		pop()


func coach():
	# Same carriages and occupied compartments seen at North Station. The
	# rebuilt underground line uses a double-ended electric motor coach.
	var builder=Stock.new(self)
	builder.stock("passenger",false)
	for j in c.size():
		var paint=c[j]
		if absf(paint.a-.7)<.019:
			paint=Color(paint.r*1.244,paint.g*1.153,paint.b*1.016,.062)
		elif absf(paint.a-.6)<.019:
			paint.a=.065
		elif paint.a<.31:
			paint.a=.159
		elif paint.a<.7:
			paint.a=.81
		c[j]=paint

func motor():
	for pair in [[-1.,.0],[1.,79.2]]:
		var s:float=pair[0]
		var x:float=pair[1]
		push(Vector3(x,.413,.0),.0 if s>0. else PI)
		block(6.219,2.759,.0,.363,2.712,2.876,BALTIC)
		block(6.422,2.241,.0,.113,.157,2.951,CREAM)
		block(6.48,3.113,.0,.112,1.318,2.834,INK)
		block(6.486,3.782,.0,.391,.098,2.973,STEEL)
		for d in [-1.,1.]:
			block(6.568,3.112,d*.69,.081,1.126,1.279,MESH_LIGHT if s<0. else NIGHT)
			block(6.629,3.246,d*.724,.067,.053,1.278,CAST)
			block(6.48,1.95,d*1.027,.273,.379,.619,INK)
			block(6.656,1.95,d*1.027,.076,.268,.431,COLD_LIGHT if s<0. else PILOT)
			beam(Vector3(3.154,4.765,d*.56),Vector3(-.267,5.843,d*.393),.096,CAST)
			beam(Vector3(-.267,5.843,d*.393),Vector3(2.324,6.977,d*.573),.067,COPPER)
			beam(Vector3(2.306,4.884,d*.56),Vector3(.34,5.813,d*.393),.062,CAST)
			block(2.36,4.832,d*.411,3.415,.251,.171,IRON)
		block(2.319,6.986,.0,.178,.086,2.998,STEEL)
		block(2.318,7.052,.0,.069,.067,2.849,INK)
		pop()
