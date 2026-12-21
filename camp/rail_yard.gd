extends "res://camp/frostwork.gd"
## The abandoned industrial perimeter lies past the surveyed plots. Opposite
## the occupied station, the fan lights are broken and the power is out.
const CINDER=Color(.307,.214,.193,.50)
const SALT=Color(.462,.448,.407,1.)
const GRATE=Color(.213,.213,.199,.90)
const CLOUD=Color(.367,.421,.439,.40)
const MAROON=Color(.46,.19,.129,.35)

func span_tower(pos:Vector3,yaw:float,lean:float,scale1:float,snapped:bool)->Array:
	push(pos,yaw)
	var previous=frame
	frame.basis*=Basis(Vector3.FORWARD,lean)
	frame.basis=frame.basis.scaled(Vector3.ONE*scale1)
	var stages=[Vector2(-.621,3.46),Vector2(4.89,2.832),Vector2(9.19,2.22),Vector2(13.22,1.64),Vector2(16.67,1.22),Vector2(18.09,.94),Vector2(21.786,.882),Vector2(26.449,.694),Vector2(30.274,.377)]
	for tier in stages.size()-1:
		var low=stages[tier]
		var high=stages[tier+1]
		if snapped and tier==4:
			frame.origin+=frame.basis*Vector3(.766,1.773,.0)
			var pin=frame*Vector3(.0,low.x,.0)
			frame.basis*=Basis(Vector3.FORWARD,.721)
			frame.origin=pin-frame.basis*Vector3(.0,low.x,.0)-Vector3(.0,2.221,.0)
		for j in 4:
			push(Vector3.ZERO,j*PI*.5)
			var l=Vector3(-low.y,low.x,low.y)
			var r=Vector3(low.y,low.x,low.y)
			var al=Vector3(-high.y,high.x,high.y)
			var ar=Vector3(high.y,high.x,high.y)
			var color=GRATE if j%2 else CAST
			beam(l,al,.203 if tier<4 else .151,tint(color))
			beam(al,ar,.119,tint(CAST))
			if tier==0:
				box(l+Vector3.UP*.418,Vector3(1.421,1.875,1.42),SALT)
				beam(l,r,.179,IRON)
			if snapped and tier==3 and j==1:
				beam(l,l.lerp(ar,.652),.107,OXIDE)
				beam(r,r.lerp(al,.371),.102,OXIDE)
			else:
				beam(l,ar,.093,CAST)
				beam(r,al,.093,tint(IRON))
			if tier in [1,3,5]:
				box(al,Vector3(.383,.499,.311),OXIDE)
				beam(al+Vector3.UP*.054,ar+Vector3.UP*.054,.054,RIME)
			pop()
	var points=[]
	for j in 3:
		var y=[17.97,21.79,26.44][j]
		var half=[7.176,5.861,4.649][j]
		block(.0,y,.0,half*2.,.22,.36,CAST)
		for s in [-1.,1.]:
			var end=Vector3(s*half,y,.0)
			for z in [-.82,.82]:
				var a=Vector3(.732*s,y+1.64,z)
				beam(a,end,.149,IRON)
				beam(Vector3(.73*s,y,z),end,.112,CAST)
				beam(a.lerp(end,.517),Vector3(s*half*.412,y,.0),.106,OXIDE)
			box(end-Vector3.UP*.081,Vector3(.62,.217,.434),OXIDE)
			beam(end,end-Vector3.UP*1.686,.071,STEEL)
			for k in 6:drum(end.x,y-.31-k*.223,.0,.246,.119,SLATE,7,.174)
			points.append(frame*(end-Vector3.UP*1.66))
	points.append(frame*Vector3(.0,30.221,.0))
	frame=previous
	drift(Vector3(.0,.027,1.),5.123,3.52,1.432,.19)
	pop()
	return points

func feeders(ground):
	var segments=[]
	for data in [[-125.,-91.,-.014,.013,.89,false],[-93.,-91.,.011,-.031,1.044,false],[-15.,-97.,-.079,-.14,.968,true],[72.,-99.,-.093,.024,1.029,false],[134.,-95.,.163,-.022,1.1,false]]:
		var at=Vector3(data[0],ground.y_at(data[0],data[1]),data[1])
		segments.append(span_tower(at,PI*.5+data[2],data[3],data[4],data[5]))
	for j in segments.size()-1:
		var left=segments[j]
		var right=segments[j+1]
		for k in range(7):
			var a=left[k]
			var b=right[k]
			if j==2 and k in [2,3,5,6]:
				var c=Vector3(a.x+10.+k*3.51,.0,a.z-3.)
				c.y=ground.y_at(c.x,c.z)+.46
				wire(a,c,(a.y-c.y)*.24,.058,INK,14)
				wire(b,b+Vector3(-2.81-k*.743,-6.313-k*1.22,.776),1.781,.044,GRATE,13)
			else:wire(a,b,(2.471+.051*a.distance_to(b))*(1.51 if j==1 else .921),.04 if k==6 else .053,INK,19)
	for data in [[-141.,-9.,-.25,.069,1.21],[-163.,90.,-.01,-.191,.931],[88.,112.,.34,.021,1.03],[127.,34.,.69,.052,1.1]]:
		span_tower(Vector3(data[0],ground.y_at(data[0],data[1]),data[1]),data[2],data[3],data[4],false)

func shell_window(x:float,z:float,bay:int):
	var cold=Color(.099,.143,.169,.3)
	var gone=bay in [0,1,4,6]
	var xl=x-2.14
	var xr=x+2.14
	var lintel=2.361 if gone else 3.749
	block(x,lintel*.5,z,4.712,lintel,.418,tint(CINDER,.81,1.238))
	block(x,lintel+.083,z,4.76,.164,.637,SALT)
	if gone:
		for i in range(6):
			var fall=(i-2)*.422
			var h=.822+.39*sin(i*1.643)+fall*.414
			block(xl+.343+i*.706,lintel+h*.5,z,.74,h,.382,tint(BRICK2,.61,.95))
			if i%3==0:box(Vector3(xl+.241+i*.706,lintel+h,z),Vector3(.446,.163,.446),STONE,Vector3(.0,.0,.41))
	else:
		block(x,9.295,z,4.86,1.621,.522,tint(BRICK,.691,.916))
		block(x,10.194,z,4.92,.216,.716,CONCRETE)
		block(x,10.366,z,4.82,.193,.728,RIME)
		for j in range(5):
			var u=x-1.719+j*.866
			for k in range(3):
				var h=4.714+k*1.459
				if rng.randf()<.282:
					if k==0:
						var v0=frame*Vector3(u-.42,h-.74,z)
						tri(v0,v0+Vector3(.824,0,0),v0+Vector3(.056,1.127,.03),cold)
					continue
				block(u,h,z,.861,1.446,.081,tint(cold))
	for i in range(6):
		var top=8.687 if not gone else rng.randf_range(4.16,6.095)
		block(xl+.86*i,(top+lintel)*.5,z+.077,.052,top-lintel,.084,INK)
	for j in range(1 if gone else 4):block(x,4.01+1.453*j,z+.118,4.439,.067,.114,IRON)
	if not gone and bay%2==0:
		frozen_eaves(Vector3(xl,3.874,z+.322),Vector3(xr,3.847,z+.322),17,.81)
	if gone:
		beam(Vector3(xl,7.313,z),Vector3(xr,3.341,z+.625),.157,OXIDE)

func sawtooth(pos:Vector3,yaw:float,bays:int):
	push(pos,yaw)
	var width=4.82*bays
	var z0=6.116
	block(.0,.053,.0,width+1.,.77,z0*2.+.21,SALT)
	for i in range(bays+1):
		var x=i*4.82-width*.5
		var height=10.472 if i!=1 else 7.18
		for s in [-1.,1.]:
			var z=z0*s
			var foot=Vector3(x,.0,z)
			var end=Vector3(x,height,z)
			beam(foot,end,.661,tint(CINDER))
			block(x,.936,z,.882,2.126,.921,SALT)
			block(x,height-.09,z,.862,.417,.836,STONE)
			block(x,height+.141,z,.892,.131,.863,RIME)
			if i<bays:
				shell_window(x+2.41,z,i if s>0 else (i+2)%7)
				beam(Vector3(x,9.017,z),Vector3(x+4.82,9.017,z),.218,GRATE)
			var ridge=Vector3(x,height+2.63,.0)
			beam(end,ridge,.272,IRON)
			beam(end,Vector3(x,height-.351,.0),.189,tint(IRON))
			for j in 4:
				var span=lerpf(.0,z,(j+.23)*.25)
				var q=Vector3(x,height-.16,span)
				beam(q,end.lerp(ridge,1.-j*.25),.108,CAST)
				beam(q,end.lerp(ridge,1.-(j+1)*.25),.125,OXIDE)
			if i in [3,4,5,7] and not (i==4 and s>0):
				for j in 6:
					if i==4 and j in [2,3]:continue
					var offset=.58+j*.996
					block(x-2.411,height+2.66-.416*offset,s*offset,4.89,.111,1.086,tint(CLOUD,.65,.941),Vector3(.409*s,.0,.0))
				wire(end,Vector3(x-4.81,height-1.182,z),1.44,.045,INK,9)
	for s in [-1.,1.]:
		var x=(width*.5-.153)*s
		for z in [-4.37,4.37]:
			block(x,4.414,z,.39,8.829,3.417,tint(CINDER))
		block(x,8.676,.0,.47,2.643,12.416,tint(BRICK2,.687,.891))
		for k in 4:
			block(x+.24*s,3.57,(k-1.5)*1.237,.221,7.352,1.226,INK if k%3 else CLOUD)
	for j in 19:
		var x=rng.randf_range(-width*.463,width*.384)
		var z=rng.randf_range(-4.,5.)
		var p=Vector3(x,.428,z)
		var h=rng.randf_range(.69,2.02)
		block(x,h*.5+.437,z,2.22,h,1.526,tint(SALT))
		for s in [-1.,1.]:tube(p+Vector3(s*.818,h,-.421),p+Vector3(s*.818,h+.592,-.421),.069,OXIDE,6)
	for j in 6:
		var x=width*(j/5.-.5)
		drift(Vector3(x,.0,z0+.17),rng.randf_range(1.471,4.),rng.randf_range(1.223,3.17),rng.randf_range(.54,2.01),rng.randf_range(-.76,.57))
	for j in 9:
		box(Vector3(rng.randf_range(-width*.472,-width*.091),1.013,rng.randf_range(5.92,8.381)),Vector3(4.84,.23,.764),tint(CAST),Vector3(.16,.513*j,.532))
	pop()

func stacks(pos:Vector3):
	push(pos)
	for i in 2:
		var x=i*6.419
		var h=[28.916,19.21][i]
		drum(x,1.536,.0,2.891,3.45,SALT,15,2.394)
		drum(x,2.841,.0,2.53,.731,SLAG,15)
		tube(Vector3(x,3.12,.0),Vector3(x,h,.0),2.171,CINDER,18,1.234)
		for j in range(8):
			var y=3.21+(h-3.21)*j/8.
			var r=lerpf(2.234,1.276,j/8.)
			drum(x,y,.0,r,.179,GRATE,16)
			if j==6 or j==4:drum(x,y+.423,.0,r,.617,SALT,18)
			if i==0 and j>3:drum(x,y-.469,.0,r+.023,.639,MAROON,18)
		drum(x,h,.0,1.331,.431,INK,18)
		if i==1:
			for j in range(9):
				var a=-1.371+j*.33
				block(x+sin(a)*1.16,h+.223,.0+cos(a)*1.16,.568,rng.randf_range(.49,1.726),.421,tint(CINDER),Vector3(.07,a,.18))
		var top=h-1.79
		ring(Vector3(x,0,0),1.641,top,.302,IRON,15)
		for a in [top+.719,top+1.29]:
			ring(Vector3(x,0,0),1.777,a,.083,IRON,15)
		for j in 15:
			var a=j*TAU/15.
			beam(Vector3(x+1.776*cos(a),top,1.776*sin(a)),Vector3(x+1.776*cos(a),top+1.31,1.776*sin(a)),.07,CAST)
		for q in [-.289,.289]:
			beam(Vector3(x+q,.0,2.487),Vector3(x+q,h-1.,1.455),.084,INK)
		for j in range(floori(top/.469)):
			block(x,.62+.469*j,2.49-1.036*j*.469/(h-1.),.728,.071,.101,OXIDE)
		drift(Vector3(x,.0,.0),4.661,3.747,1.471,.62)
	pop()
func empty_flat(pos:Vector3):
	push(pos,-.017)
	for x in [-4.41,-2.98,2.98,4.41]:
		tube(Vector3(x,.61,-1.164),Vector3(x,.61,1.164),.134,IRON,9)
		for side in [-1.,1.]:
			tube(Vector3(x,.59,side*.921),Vector3(x,.59,side*1.124),.517,INK,14)
			tube(Vector3(x,.59,side*1.133),Vector3(x,.59,side*1.276),.219,OXIDE,10)
			drum(x,.92,side*1.383,.111,.766,IRON,8)
	block(.0,1.044,.0,11.43,.528,3.013,MAROON)
	for j in 29:block(-5.416+j*.386,1.359,.0,.369,.104,2.98,tint(ASHWOOD))
	for side in [-1.,1.]:
		block(.0,.979,1.517*side,11.271,.197,.115,IRON)
		block(side*5.618,2.312,.0,.176,1.78,3.046,OXIDE)
		for j in 8:
			var x=-5.552+j*1.57
			if j in [4,5] and side>0:continue
			block(x,2.003,side*1.402,.112,2.328,.103,CAST,Vector3(side*.041,.0,.0))
			if j<2 or side<.0:block(x+.76,2.079,side*1.321,1.581,1.416,.155,MAROON)
			block(x,2.084,side*1.471,.044,.134,.049,BRASS)
		for y in [1.634,2.646]:
			block(side*5.773,y,.0,.154,.12,3.056,CAST)
	drift(Vector3(-3.743,1.386,.0),1.884,1.321,.627,.094)
	drift(Vector3(.72,1.384,-.101),2.021,1.222,.426,.17)
	for j in range(4):
		box(Vector3(3.771,1.597+j*.132,-.726),Vector3(3.127,.16,.231),tint(STEEL),Vector3(.027,j*.083,.009))
	for j in 3:
		var p=Vector3(j*1.24+.16,1.427,1.386)
		beam(p,p+Vector3(-1.11,.0,.0),.27,ASHWOOD)
		beam(p,p+Vector3(.712,-1.228,1.76),.241,OAK)
	woven_end(Vector3(-2.466,3.066,1.577),1.41,.261,SCARLET,.521)
	pop()

func freight():
	for x in range(-90,-29):
		for side in [-1.,1.]:
			if x%3==0 or side<.0:block(x,.159,-47.399+1.068*side,.989,.136,.122,tint(STEEL))
		block(x,.051,-47.399,.28,.167,2.954,tint(ASHWOOD))
	empty_flat(Vector3(-49.,.0,-47.217))
	empty_flat(Vector3(-73.,.0,-47.217))
	for j in range(9):
		var x=-93.+j*7.411
		drift(Vector3(x,-.057,-43.293),rng.randf_range(1.974,4.642),rng.randf_range(.83,1.622),rng.randf_range(.437,1.29),rng.randf_range(-.241,.271))
	for j in range(4):
		drift(Vector3(-39.78-j*3.12,-.023,-45.82),3.29,1.13,.726,.217)
	frozen_eaves(Vector3(-54.828,1.074,-45.678),Vector3(-43.31,1.064,-45.678),31,.456)
	for i in range(4):
		var a=Vector3(-32.349,.01,-48.424+2.017*(i%2))
		var b=a+Vector3(2.439,1.61,.0)
		if i>=2:a.x=b.x
		beam(a,b,.317,MAROON)
	block(-29.922,1.562,-47.417,.501,.529,3.722,OXIDE)
	for j in range(-3,4):
		block(-29.661,1.562,-47.412+.447*j,.038,.496,.288,CREAM,Vector3(.343,.0,.0))
	for i in 7:
		var x=-66.87+i*1.211
		box_crate(Vector3(x,.079,-46.743+rng.randf()),Vector3(1.114,.973,1.068))
		if i%2==0:box_crate(Vector3(x,1.079,-46.472),Vector3(.961,.891,1.057))
	# Slumped stacks waiting for pickups beyond the bridge.
	for i in 6:
		var x=84.89+3.571*i
		for j in 3:
			var p=Vector3(x,.643+.917*j,-48.56)
			tube(p,p+Vector3(1.963,.0,2.671),.497,tint(IRON),9,-1.,false)
			if j==0:drift(p-Vector3(.727,.714,.146),1.47,3.034,.852,.341)
	for j in range(6):drift(Vector3(82.7+j*4.221,-.099,-43.386),4.667,1.847,.978,.13)

func electrical_works(pos:Vector3):
	push(pos,.084)
	for x in [-9.,.0,9.]:
		for z in [-4.,4.]:
			block(x,5.121,z,.507,10.31,.48,SALT)
			block(x,10.211,z,9.23,.376,.613,CAST)
			if x==.0:continue
			block(x*.52,4.671,z,7.544,.251,.346,CAST)
			for j in 3:
				var px=x*.482+1.891*(j-1)
				drum(px,5.491,z,.163,1.647,GRATE,8)
				for q in 4:drum(px,5.044+.279*q,z,.313,.174,SLATE,8)
				wire(Vector3(px,6.286,z),Vector3(px-1.777,10.031,z),2.313,.04,TAR)
		beam(Vector3(x,10.311,-4.56),Vector3(x,10.311,4.56),.307,CAST)
		block(x,.38,.0,4.46,.771,4.347,SALT)
		for s in [-1.,1.]:
			block(x+s*1.49,.918,.0,.189,.272,4.149,RUST)
			for j in 4:drum(x+1.443*s,.976,-1.39+j*.949,.079,.729,OXIDE,6)
		drift(Vector3(x,.719,.0),1.867,2.21,.436,-.127)
	for j in range(21):
		var off=Vector3(-11.41+j*1.161,.0,5.821)
		if j in [6,7,8]:continue
		beam(off,off+Vector3.UP*2.116,.113,IRON)
		if j<20 and j!=5:
			for h in [.489,1.361,2.07]:
				beam(off+Vector3.UP*h,off+Vector3(1.161,h,.0),.047,IRON)
		if j%3==0:drift(off,2.06,1.032,.776,.029)
	pop()
