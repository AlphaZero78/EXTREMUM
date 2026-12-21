extends "res://world/works.gd"
const PipeLayout=preload("res://world/pipe_layout.gd")
const Valley=preload("res://world/valley.gd")

func bridges() -> void:
	for j in 3:
		var z=[-56.5,0,39][j]
		var span=[42.0,32.0,33.0][j]
		var h=[7.8,3.44,1.4][j]
		var d=[10.0,8.8,6.9][j]
		var col=RUST if j==0 else BLUE
		var x=Valley.stream(z)
		push(Vector3(x,0,z))
		block(0,-0.22,0,span,0.68,d,STONE)
		for i in [-1,1]:
			block(i*span*0.406,-2.7,0,4.18,5.46,d+1.0,CONCRETE)
			block(i*span*0.155,-2.4,0,1.9,4.64,d,BRICK2)
			block(i*span*0.155,-0.85,0,3.3,0.54,d+0.4,STONE)
			var zz=i*d*0.49
			block(0,-0.21,zz,span+0.82,0.75,0.44,col)
			block(0,h,zz,span-4.2,0.35,0.41,col)
			var count=[10,12,14][j]
			var len=(span-4.36)/count
			for u in range(count+1):
				var xx=u*len-(span-4.36)*0.5
				block(xx,h/2,zz,0.26,h,0.31,col)
				if i>0 and j==0 and u%2==0:
					block(xx,h,0,0.26,0.28,d,col)
				if u==count: break
				beam(Vector3(xx,(u%2)*h,zz),Vector3(xx+len,(1-u%2)*h,zz),0.26,col)
				if j==0:
					beam(Vector3(xx,h,zz),Vector3(xx+len,h,0),0.163,CAST)
		# Joint plates sit on the same node grid as the truss; concrete
		# bearings transfer the line of force into the masonry piers.
		for side in [-1.,1.]:
			var face=d*.49*side
			var n=[10,12,14][j]
			var pitch=(span-4.36)/n
			for u in n+1:
				var xp=pitch*(u-n*.5)
				var foot=.27 if j!=2 else .207
				var tone=col.lightened(.081)
				if j>0:
					block(xp,foot,face,.513,.439,.397,tone)
					block(xp,h-.156,face,.514,.467,.433,tone)
				if j<2:
					# Folded inner lip; the vertical truss is an I section.
					block(xp,h*.501,face-side*.177,.381,h-.246,.048,col)
					block(xp,h*.501,face+side*.177,.381,h-.246,.048,col)
				if j>0:
					for bolt in [-1.,1.]:
						block(xp+bolt*.161,h-.106,face+side*.231,.066,.061,.04,BRASS)
			for support in [-1.,1.]:
				for p in [.155,.406]:
					var xp=support*span*p
					block(xp,-.524,face,1.761,.217,.744,IRON)
					block(xp,-.729,face,1.594,.225,.638,CAST)
					for t in [-1.,1.]:block(xp+t*.571,-.625,face,.118,.413,.826,col)
			block(0,-.424,face,span,.127,.647,CAST)
			block(0,h+.153,face,span-4.06,.074,.501,col.lightened(.094))
		if j!=0:
			for m in range(-2,3):
				var px=m*span/5.
				block(px,.128,0.,.084,.026,d-.66,CAST)
				for s in [-1.,1.]:
					block(px,.133,s*d*.401,.318,.035,.161,IRON)
		pop()

func portal(x: float,z: float,dir: float) -> void:
	push(Vector3(x,0,z),PI if dir<0 else 0.0)
	for s in [-1,1]:
		block(0,4.1,7.0*s,9.4,8.2,3.11,BRICK2)
		block(-4.45,4.17,7*s,1.1,8.38,3.23,STONE)
		block(-4.7,1.14,s*7,1.46,2.28,3.86,STONE)
	block(0,8.93,0,9.4,2.61,17.5,BRICK)
	block(-4.67,8.36,0,1.3,1.5,16.91,STONE)
	block(0,10.36,0,11.42,0.58,19.1,CAST)
	block(4.59,3.92,0,0.51,7.82,13.42,BLACK)
	block(-4.994,9.783,.0,.733,.237,17.694,STONE)
	block(-5.292,8.152,.0,.422,.178,16.943,CAST)
	for s in [-1,1]:
		for j in 6:
			block(-4.956,1.973+j*.929,s*6.956,.637,.164,2.966,CONCRETE)
		block(-4.998,7.862,s*7.,.68,.519,3.382,STONE)
		block(-5.127,5.271,s*6.432,.489,.776,.694,IRON)
		block(-5.389,5.237,s*6.432,.118,.481,.486,LAMP)
		for t in [-1.,1.]:block(-5.44,5.237,s*6.431+t*.145,.052,.501,.038,CAST)
		beam(Vector3(-4.72,4.93,s*5.99),Vector3(-4.72,8.28,s*3.26),0.86,CONCRETE)
	pop()

func railway() -> void:
	for z in [-54.0,-59.0]:
		for s in [-1,1]:
			block(0,0.288,z+s*1.025,266,0.181,0.143,STEEL)
			block(0,0.19,z+s*1.025,266,0.079,0.216,INK)
		for i in range(-141,142):
			var x=i*0.942
			block(x,0.109,z,0.308,0.18,3.17,tint(WOOD,0.51,0.89))
		# One continuous bed, without overlapping top faces across the platforms.
		block(0,-.044,z,260,.148,4.38,CAST)
	for i in range(-6,7):
		if i in [0,2,3]: continue
		var x=i*20.0
		for z in [-62.1,-50.7]:
			block(x,4.88,z,0.157,9.76,0.22,CAST)
			block(x,0.72,z,0.52,1.31,0.52,CONCRETE)
		block(x,9.47,-56.4,0.22,0.25,12.04,IRON)
		for z in [-54,-59]:
			block(x,8.52,z,0.084,1.81,0.085,CAST)
			if i<6:
				wire(Vector3(x,7.67,z),Vector3(x+(60.0 if i==1 else (40.0 if i==-1 else 20.0)),7.67,z),0.55,0.047,INK)
	portal(126,-56.5,1)
	portal(-126,-56.5,-1)
	for i in [-1,1]:
		var x=i*33.0
		drum(x,3.11,-50.5,0.122,6.22,CAST)
		block(x,5.27,-50.5,0.5,2.05,0.74,INK)
		tube(Vector3(x-0.3,5.78,-50.5),Vector3(x+0.3,5.78,-50.5),0.28,FIRE,8)

func racks(x: float,z: float,w: float,d: float,h: float) -> void:
	for s in [-1,1]:
		var u=x+s*w*0.5
		var v=z+s*d*0.5
		block(u,h*0.5,v,0.21,h,0.21,CAST)
		block(u,0.33,v,0.59,0.67,0.59,STONE)
		beam(Vector3(u,h*0.6,v),Vector3(x,h,z),0.122,IRON)
	block(x,h,z,w+0.39,0.26,d+0.39,IRON)

func heat_line(path: Array,h: float,col: Color,r:=0.38,stands:=true) -> void:
	for j in range(path.size()-1):
		var a=Vector3(path[j][0],h,path[j][1])
		var b=Vector3(path[j+1][0],h,path[j+1][1])
		var unit=(b-a).normalized()
		var normal=unit.cross(Vector3.UP)
		var count=ceili(a.distance_to(b)/6.0)
		for m in [-1,1]:
			var side=normal*(r+0.111)*m
			var start=a+side-unit*(r+0.201)
			var end=b+side+unit*(r+0.201)
			tube(start,end,r,col,10)
			for k in range(count+1):
				var p=a.lerp(b,float(k)/count)+side
				tube(p-unit*0.113,p+unit*0.113,r*1.16,IRON,10)
				if k%3==0: tube(p+unit*0.12,p+unit*0.41,r*1.023,BRASS,10)
		if stands:
			for k in range(count):
				var point=a.lerp(b,float(k)/count)
				racks(point.x,point.z,abs(normal.x)*PipeLayout.RACK_WIDTH,abs(normal.z)*PipeLayout.RACK_WIDTH,h-r)
		if j>0:
			block(a.x,h,a.z,r*4.5,r*2.6,r*4.5,IRON)
			var wheel=r*2.34
			drum(a.x,h+r*1.741,a.z,r*.37,r*1.551,STEEL)
			drum(a.x,h+wheel,a.z,.153,.167,BRASS,8)
			ring(a,.61,wheel,.086,RED,12)
			for n in 3:
				var u=Vector3(cos(n*PI/3.),0,sin(n*PI/3.))*.602
				var middle=a+Vector3.UP*wheel
				beam(middle-u,middle+u,.057,RED)

func gridlines() -> void:
	heat_line(PipeLayout.PATHS[0],5.19,CAST,0.43)
	heat_line(PipeLayout.PATHS[1],5.18,RUST,0.347)
	heat_line(PipeLayout.PATHS[2],4.69,CAST,0.377)
	heat_line(PipeLayout.PATHS[3],3.96,STEEL,0.32)
	heat_line(PipeLayout.PATHS[4],4.42,RUST,0.29)
	heat_line(PipeLayout.PATHS[5],4.41,CAST,0.32)
	# Vertical risers take the last short spans down to the street mains.
	for tip in [[-36.,-30.,5.18,.347,0.],[84.,17.9,3.96,.32,0.],[19.,23.,4.69,.377,0.],[-79.,18.,4.42,.29,0.],[-78.,-20.,4.41,.32,0.]]:
		var x=tip[0]
		var z=tip[1]
		var height=tip[2]
		var radius=tip[3]
		block(x,.237,z,1.405,.633,2.352,CONCRETE)
		for s in [-1.,1.]:
			var dz=z+(radius+.111)*s
			drum(x,height*.5,dz,radius,height,CAST,10)
			drum(x,.696,dz,radius*1.26,.314,IRON,10)
			drum(x,height-.47,dz,radius*1.12,.13,BRASS,10)
			drum(x,height,dz,radius*1.14,radius*1.92,IRON,10)
		block(x,1.147,z,.361,.311,1.874,IRON)
	for side in [-1,1]:
		for j in range(7):
			var x=-91.0+27.25*j
			var z=-38.0 if side<0 else 42.3
			if j in [5,6]: continue
			drum(x,4.65,z,0.164,9.31,WOOD,7,0.098)
			block(x,8.94,z,0.13,0.19,3.21,CAST)
			for d in [-1,1]:
				drum(x,9.19,z+d*1.46,0.123,0.36,CREAM,7)
				if j<4: wire(Vector3(x,9.19,z+d*1.46),Vector3(x+27.25,9.19,z+d*1.46),1.95,0.052,INK)
	for x in [-54.0,-21.0,14.0,42.0,80.0]:
		lamp(x,-43.0,6.23)
	for x in [-90,-74,-55,-21,-1,17,31,72,92]:
		for z in [2.6,41.66]:
			lamp(x,z,5.45,-1)
	for z in [-33,-21,-9,13,31,48,62]:
		lamp(2.78,z,5.83,-1)
	for j in 3:
		var x=-52.54
		var z=5+j*2.93
		block(x,1.15,z,0.37,2.3,2.37,STONE)
	push(Vector3(-30,0,-49))
	mast(13.6,true)
	pop()
func coalbank(fill:=1.0) -> void:
	for j in range(3):
		var z=-3.9+j*3.91
		block(0,0.29,z,14.81,0.61,0.37,STONE)
		for i in range(9): block(i*1.79-7.16,0.71,z,0.19,1.47,0.24,INK)
	for i in 78:
		var x=rng.randf_range(-6.71,6.71)
		var z=rng.randf_range(-3.31,3.31)
		var h=(2.21-0.087*abs(x)-0.25*abs(z))*fill
		block(x,h-0.18,z,2.36*fill+0.2,1.32*fill,1.84*fill,tint(COAL),Vector3(rng.randf(),rng.randf(),rng.randf()))

func _freight_box(y:float,size:Vector3,tone:Color,id:int)->void:
	var w=size.x
	var h=size.y
	var d=size.z
	block(0,y+h*.5,0,w,h-.039,d,tone)
	for s in [-1.,1.]:
		for t in [-1.,1.]:
			block((w*.5-.061)*s,y+h*.5,d*.5*t,.125,h,.054,WOOD)
		for v in [.044,h-.044]:
			block(0,y+v,d*.5*s,w,.071,.061,WOOD)
		if id%3==1:
			beam(Vector3(-w*.4,y+.054,d*.51*s),Vector3(w*.4,y+h-.054,d*.51*s),.059,WOOD)
		else:
			block(w*.291*s,y+h*.5,0,.041,h+.012,d+.027,IRON)
	block(.127,y+h*.59,d*.5+.011,.249,.136,.011,CREAM)
	block(.114,y+h*.609,d*.5+.019,.154,.022,.009,INK)

func surroundings() -> void:
	# Stacks share a pallet, with all the corners of a box carried by the
	# level below it. Keep the old freight clear of doors, bridge and river.
	var terrain=Valley.new()
	var yards=[[-76.1,23.94,-.101],[-58.67,24.07,.13],[-45.1,24.03,-.16],[-22.2,24.46,.031],
		[-5.87,24.39,.083],[31.47,33.76,-.15],[65.7,23.87,.191]]
	for j in yards.size():
		var site=yards[j]
		var h=terrain.ground_height(site[0],site[1])
		push(Vector3(site[0],h,site[1]),site[2])
		for side in [-1.,1.]:block(.48*side,.034,0,.122,.221,1.117,WOOD)
		for k in 5:block(0,.154,(k-2)*.213,1.327,.066,.189,WOOD)
		var y=.188
		for row in range(2+j%2):
			var size=Vector3(1.23-row*.083,.491+.076*((row+j)%2),.963-row*.081)
			_freight_box(y,size,tint(WOOD,.81,1.21),j+row)
			y+=size.y
		pop()
	for j in range(22):
		var x=-86+j*8.48
		if abs(x-Valley.stream(-83))<15: continue
		block(x,0.73,-88,8.53,1.46,0.16,STONE)
		block(x-4.16,1.19,-88,0.21,2.41,0.38,IRON)
	for j in range(6):
		push(Vector3(-111,0,-74+30*j))
		if j<2:
			stack_pipe(0,0,34-j*3.7,2.23,true)
		else:
			tank(Vector3.ZERO,4.58,11,CAST)
		pop()
	for j in 8:
		var x=123.0
		var z=j*18-72.0
		if j==1:continue # Keep both tracks through the east portal clear.
		block(x,1.52,z,3.87,3.23,18.23,tint(STONE))
		block(x,3.21,z,4.41,0.32,18.12,CAST)
	for i in range(18):
		var px=9.5+sin(i*0.6)*0.5
		var pz=-16+i*0.83
		block(px,0.37,pz,0.19,0.73,0.15,INK)
	block(9.54,0.64,-8.73,0.12,0.12,15.31,CAST)
	for q in [[-84.75,-24.81],[-58.,19.],[28.73,-66.16],[71.13,35.14],[-31.65,24.07],[31.12,51.4]]:
		push(Vector3(q[0],0,q[1]),PI*rng.randi_range(0,3)/2.0)
		for j in range(4):
			block(-2.1+j*1.09,0.531,0,0.97,1.09,1.5,tint(WOOD))
			if j%2==0: block(-2.1+j*1.09,1.53,0,0.97,1.04,1.47,tint(BLUE))
		pop()
	# Road vehicles are separate instances to share their detailed mesh.
	# Telegraph lines and lights continue into the distant factory belt.
	# The line follows the yards behind the workshops. Bridge the river in
	# one uninterrupted span instead of running a wire to an absent tower.
	var pylons=[]
	for x in [-99.,-62.,-30.,9.,73.]:
		var z=92.839
		var origin=Vector3(x,terrain.ground_height(x,z)-.12,z)
		push(origin,PI*.5)
		block(.0,.041,.0,3.664,.519,3.631,STONE)
		mast(19.2)
		pop()
		if not pylons.is_empty():
			var last:Vector3=pylons[-1]
			for t in [-2.76,2.76]:
				var span=Vector3(0.,19.319,t)
				wire(last+span,origin+span,1.381+.034*(origin.x-last.x),.069,IRON,13)
		pylons.append(origin)
