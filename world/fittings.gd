extends "res://world/yard.gd"

func walkway(a: Vector3,b: Vector3,width:=2.48) -> void:
	var v=(b-a).normalized()
	var l=a.distance_to(b)
	var right=v.cross(Vector3.UP)
	var steps=ceili(l/3.2)
	beam(a+Vector3.UP*2.79,b+Vector3.UP*2.79,0.25,IRON,width+0.37)
	beam(a+Vector3.UP*5.52,b+Vector3.UP*5.52,0.27,TEAL,width+0.75)
	for i in steps:
		var bottom=a.lerp(b,float(i)/steps)
		var next=a.lerp(b,(i+1.0)/steps)
		for s in [-1,1]:
			var side=right*(width*0.5)*s
			var lo=bottom+side
			var hi=next+side
			beam(lo+Vector3.UP*3.94,hi+Vector3.UP*3.94,2.29,tint(WINDOW if rng.randf()<0.27 else GLASS),0.082)
			beam(lo+Vector3.UP*3.31,hi+Vector3.UP*3.31,1.18,BLUE,0.197)
			beam(lo,lo+Vector3.UP*5.56,0.169,CAST)
			beam(lo+Vector3.UP*4.51,hi+Vector3.UP*4.51,0.081,IRON,0.26)
			beam(lo+Vector3.UP*5.16,hi+Vector3.UP*5.16,0.28,CREAM,0.23)
			beam(lo.lerp(hi,0.5)+Vector3.UP*3.6,lo.lerp(hi,0.5)+Vector3.UP*5.18,0.097,IRON,0.36)
			block(lo.x,0.63,lo.z,0.358,1.26,0.366,CONCRETE)

func promenade() -> void:
	# The galleries run outside the new facades. Cross at the gap between
	# the tenements, with clear space under the span and at the hall steps.
	walkway(Vector3(-28,0,37.11),Vector3(24,0,37.11),1.83)
	walkway(Vector3(-80,0,-5.86),Vector3(-46,0,-5.86),1.83)
	walkway(Vector3(66,0,1.91),Vector3(86,0,1.91),1.84)
	walkway(Vector3(.25,0,36.75),Vector3(.25,0,24.),1.72)
	walkway(Vector3(.25,0,24.),Vector3(10.8,0,24.),1.72)
	walkway(Vector3(10.8,0,24.),Vector3(10.8,0,17.94),1.72)

func greenhouse_dome(solid:=true) -> void:
	# The old town is a row, not a circle: a spherical skirt intersected
	# both end houses. A barrel vault spans all three without crossing any
	# roof. Side trusses carry the arch feet above the street and gallery.
	var left=-26.13
	var right=24.67
	var base=6.328
	var radius=7.862
	var height=16.606
	var center_z=.767
	var steps=22
	var bays=12
	var root=Vector3(0,base,center_z)
	for section in steps:
		var a=PI*(float(section)/steps-.5)
		var b=PI*(float(section+1)/steps-.5)
		var start=root+Vector3(0,height*cos(a),radius*sin(a))
		var stop=root+Vector3(0,height*cos(b),radius*sin(b))
		var na=Vector3(.0,cos(a)/height,sin(a)/radius).normalized()
		var nb=Vector3(.0,cos(b)/height,sin(b)/radius).normalized()
		for j in bays+1:
			var x=lerpf(left,right,float(j)/bays)
			var p=start+Vector3.RIGHT*x
			var q=stop+Vector3.RIGHT*x
			if solid:
				var strong=j%3==0
				beam(p,q,.17 if strong else .088,CREAM if strong else STEEL)
				if strong:
					var inner=p-na*.421
					beam(inner,q-nb*.421,.099,IRON)
					beam(p,inner,.077,CAST)
					beam(inner,q,.061,CAST)
				if section%2==0 and j<bays:
					beam(p,p+Vector3.RIGHT*(right-left)/bays,.115,STEEL)
				if section in [0,steps-1] and j%2==0:
					drum(p.x,p.y,p.z,.134,.261,BRASS,7)
			else:
				if j<bays:
					var dx=Vector3.RIGHT*(right-left)/bays
					quad(p,q,q+dx,p+dx,GLASS,(na+nb).normalized())
					var prev=n.size()-4
					n[prev]=na
					n[prev+1]=nb
					n[prev+2]=nb
					n[prev+3]=na
				if j==0:tri(root+Vector3.RIGHT*x,q,p,GLASS,Vector3.LEFT)
				elif j==bays:tri(root+Vector3.RIGHT*x,p,q,GLASS,Vector3.RIGHT)
	if not solid:return
	for x in [left,right]:
		for section in range(1,steps,2):
			var angle=PI*(float(section)/steps-.5)
			beam(root+Vector3.RIGHT*x,root+Vector3(x,height*cos(angle),radius*sin(angle)),.085,STEEL)
		block(x,base,center_z,.387,.411,radius*2.+.356,IRON)
		block(x,base+.34,center_z,.251,.236,radius*2.+.012,STEEL)
	for s in [-1.,1.]:
		var z=center_z+s*radius
		var offset=.5*(left+right)
		for y in [base-.106,base+.681]:
			block(offset,y,z,right-left+.357,.217,.244,TEAL)
		for i in bays*2:
			var x=lerpf(left,right,float(i)/(bays*2))
			var end=x+(right-left)/(bays*2)
			beam(Vector3(x,base-.066,z),Vector3((x+end)*.5,base+.68,z),.099,STEEL)
			beam(Vector3((x+end)*.5,base+.68,z),Vector3(end,base-.066,z),.099,STEEL)
		# Posts stand in the alleys between façades. A short cantilever
		# keeps the south promenade below clear for the full length.
		for x in [left,-10.365,8.475,right]:
			var foot=z-s*(1.535 if s<0 else 3.192)
			drum(x,.338,foot,.478,.932,STONE,10,.381)
			drum(x,3.47,foot,.261,5.912,IRON,10,.199)
			drum(x,5.921,foot,.315,.194,BRASS,10)
			block(x,base-.125,(foot+z)*.5,.44,.322,absf(z-foot)+.29,CAST)
			beam(Vector3(x,3.876 if s<0 else 5.833,foot),Vector3(x,base-.133,z),.167,IRON)
			for d in [-1.,1.]:
				if x==left and d<0 or x==right and d>0:continue
				beam(Vector3(x,4.21 if s<0 else 5.842,foot),Vector3(x+d*1.97,base,z),.139,STEEL)
	# Inspection rail, vent motors and a narrow run of amber marker lights.
	for s in [-1.,1.]:block(-.71,22.961,center_z+s*.31,50.96,.139,.112,IRON)
	for x in [-17.34,-.73,15.87]:
		drum(x,22.931,center_z,1.799,.482,TEAL,16,1.368)
		drum(x,23.511,center_z,1.122,.87,STEEL,16)
		for i in 4:drum(x,23.241+i*.168,center_z,1.219,.056,IRON,16)
		drum(x,24.043,center_z,1.404,.224,BLUE,16,1.252)
		drum(x,24.213,center_z,.428,.162,LAMP,10)

func railside_crane() -> void:
	gantry(0,0,0,17.1,14.91,RUST)
	for x in [-8.51,8.51]:
		for z in [-1,1]:
			block(x,1.25,z*1.79,0.72,2.57,0.77,CAST)
		block(x,4.38,1.87,0.17,7.44,0.17,CREAM)
		for y in range(17): block(x,y*0.49,1.87,0.71,0.089,0.15,BRASS)
	block(0,13.98,0,12.41,0.17,2.11,IRON)
	for j in range(-7,8):
		block(j,14.44,1.11,0.075,1.06,0.08,BRASS)
	block(0,14.98,1.11,14.34,0.082,0.094,BRASS)
	for j in range(3):
		heat_pod(Vector3(-12.1,1.69,3.13*j+0.75),1.33,4.25)

func heat_pod(at:Vector3,r:float,len:float) -> void:
	push(at)
	tube(Vector3(0,0,-len/2),Vector3(0,0,len/2),r,CREAM,12)
	for sign_z in [-1,1]:
		var p=Vector3(0,0,sign_z*len/2)
		tube(p,p+Vector3(0,0,0.27*sign_z),r*1.043,RUST,12)
		tube(p+Vector3(0,0,0.28*sign_z),p+Vector3(0,0,0.36*sign_z),r*0.55,CAST,10)
		tube(p+Vector3(0,0,0.36*sign_z),p+Vector3(0,0,0.43*sign_z),r*0.35,FIRE,10)
		for j in [-1,1]:
			block(r*0.68*j,-r*0.88,p.z*0.77,r*0.45,r*0.86,0.33,BLUE)
	pop()

func stackhouses() -> void:
	# Banks of blue steel lockers, freight shelter and two passenger aisles.
	for i in [-1,1]:
		push(Vector3(16*i,0,-0.42))
		for j in 4:
			var x=(j-1.5)*0.92
			block(x,1.09,0.49,0.9,2.18,0.77,tint(BLUE))
			block(x,1.41,0.901,0.27,0.21,0.055,CREAM)
			block(x+0.24,1.08,0.898,0.09,0.189,0.041,INK)
		block(0,2.29,0.46,4.2,0.27,1.09,CAST)
		for n in range(-4,5):
			for s in [-1,1]:
				drum(n*1.33,0.52,s*1.9,0.069,1.,CAST,5)
				drum(n*1.33,1.08,s*1.9,0.111,0.17,BRASS,6)
				if n<4:
					wire(Vector3(n*1.33,0.93,1.9*s),Vector3((n+1)*1.33,0.93,1.9*s),0.32,0.084,RUST,5)
		pop()
	for i in range(4):
		push(Vector3(-9+6*i,0,-0.71))
		block(0,1.82,0,4.87,3.72,3.18,TEAL)
		block(0,3.76,0,5.14,0.22,3.52,BLACK)
		window(-0.54,2.12,1.61,2.21,1.38,true)
		entrance(1.5,1.58)
		pop()

func wire_city() -> void:
	for j in range(6):
		var x=-81.1+j*22.3
		drum(x,4.45,-2.27,0.103,9.12,WOOD,7,0.082)
		block(x,8.41,-2.27,.143,.142,2.51,IRON)
		for s in [-1.,1.]:beam(Vector3(x,7.658,-2.27),Vector3(x,8.413,-2.27+s*.897),.07,IRON)
		for s in [-1,0,1]:
			drum(x,8.55,-2.27+1.03*s,0.089,0.31,CREAM,6)
			if j<5:wire(Vector3(x,8.63,-2.27+1.03*s),Vector3(x+22.3,8.63,-2.27+1.03*s),1.571+.061*s,.042,INK,9)
	for p in [[-85,2],[-70,23],[-18,-3],[-27,-7],[13,5],[33,14],[-16,10],[26,41],[-49,-28],[85,23],[76,-23],[-61,19],[31,-28],[-38,2],[-19,36]]:
		push(Vector3(p[0],0,p[1]),PI/2.*rng.randi_range(0,3))
		var wd=rng.randf_range(2.5,5.1)
		for z in [-1,1]:
			for n in 4: block(wd*(n/3.0-0.5),0.49,z*0.78,0.12,1.,0.11,CAST)
			for yy in [0.33,0.77]:
				block(0,yy,z*0.78,wd+0.23,0.151,0.098,tint(WOOD))
		for k in 5:
			var r=rng.randf_range(0.24,0.58)
			var at=wd*(rng.randf()-0.5)
			block(at,r*0.48,0,r,r,r,tint(COAL),Vector3(0.2,rng.randf(),0.38))
		pop()
	for z in [-43.3,-20.88,1.8,22.9,40.81]:
		for j in range(22):
			var x=-91.5+j*8.94
			if rng.randf()>.41 or abs(x-Valley.stream(z))<13: continue
			block(x,0.24,z,0.43,0.52,0.41,STONE)
			block(x,0.6,z,0.21,0.19,0.23,CREAM)
	# Retaining walls and individual mooring steps on the river.
	for i in range(23):
		var z=-70+i*6.4
		var x=Valley.stream(z)-Valley.width(z)-2.
		var x2=Valley.stream(z+6.4)-Valley.width(z+6.4)-2.
		if abs(z)<3.5 or abs(z+54)<6 or abs(z-39)<6 or abs(z+10)<6:continue
		beam(Vector3(x,-0.79,z),Vector3(x2,-0.79,z+6.4),2.16,CONCRETE,0.98)
		beam(Vector3(x,0.38,z),Vector3(x2,0.38,z+6.4),0.23,STONE,1.2)
		for t in [0.0,0.5,1.0]:
			block(lerpf(x,x2,t),0.78,z+6.4*t,0.113,0.83,0.112,IRON)
		beam(Vector3(x,1.19,z),Vector3(x2,1.19,z+6.4),0.081,IRON)
func roof_detail(w:float,d:float,h:float,style:int) -> void:
	var ht=h+d*0.15
	var sign_x=-1 if style%2==0 else 1
	var pole=Vector3(sign_x*w*0.23,ht,0.79)
	tube(pole,pole+Vector3.UP*4.03,0.064,CAST,6)
	var head=pole+Vector3.UP*3.63
	beam(head-Vector3(1.5,0,0),head+Vector3(1.5,0,0),0.074,IRON)
	for j in 5:
		var n=head+Vector3((j-2)*0.54,0,0)
		beam(n+Vector3.FORWARD*0.77,n+Vector3.BACK*0.77,0.038,CAST)
	var x=(w*0.5+0.24)*sign_x
	for j in 2:
		tube(Vector3(x,0.54,-1.7+j*0.8),Vector3(x,h+0.44,-1.7+j*0.8),0.088,IRON,6)
	for i in floori(2.22*h):
		block(x,0.93+i*0.435,-1.31,0.1,0.059,0.91,IRON)
	for i in range(5):
		var px=(-0.44+i*0.22)*w
		block(px,0.44,-d/2-0.18,1.34,0.34,0.19,INK)

func blower() -> void:
	tube(Vector3(-0.42,0,0),Vector3(0.42,0,0),0.46,INK,12)
	for i in 6:
		var ang=i*PI/3.
		var ang2=ang+0.33
		var a=Vector3(0,cos(ang),sin(ang))
		var b=Vector3(0,cos(ang2),sin(ang2))
		beam(a*0.44,b*2.06,0.21,CAST,0.45)
	for i in 20:
		var a=i*TAU/20.
		var b=(i+1)*TAU/20.
		beam(Vector3(0,cos(a),sin(a))*2.06,Vector3(0,cos(b),sin(b))*2.06,0.29,BRASS,0.32)
	tube(Vector3(-0.51,0,0),Vector3(0.52,0,0),0.239,RED,8)

func westfield() -> void:
	# Backdrop of the mine. The old fan buildings are still ventilated by steam.
	push(Vector3(-77,0,-34))
	for px in [-12,-7,7]:
		block(px,3.63,-4.13,4.91,7.34,3.54,BRICK2)
		block(px,7.32,-4.13,5.03,0.15,3.79,CAST)
		for s in [-1,1]:
			window(px+s,4.21,-2.31,1.47,3.82,false,true)
	for j in range(10):
		block(-12+j*1.95,1.73,-2.01,0.62,3.4,0.81,CAST)
	pop()
	for p in [[-90,-85,0.1],[-70,-83,0.3],[72,-81,0.1],[99,-89,0.16],[-104,73,0.0]]:
		push(Vector3(p[0],0,p[1]),p[2])
		for t in [-1,1]:
			tank(Vector3(t*4.6,0,-0.09),3.78,9.+(2.3 if t==1 else 0.),CAST)
			drum(t*4.6,11.68,-0.11,0.31,5.7,INK)
			for dz in [-1.391,-.609]:
				tube(Vector3(t*4.6,13.85,-.11),Vector3(t*4.16,13.85,dz),.264,RUST,9)
			drum(t*4.6,14.496,-.11,.412,.176,STEEL,9)
		heat_line([[-4,-1],[4,-1]],13.85,RUST,0.28,false)
		pop()

func gantry_load() -> void:
	block(0,0,0,2.13,1.51,1.87,RUST)
	block(0,0.72,0,2.19,0.16,1.96,CAST)
	for x in [-0.64,0.64]:
		block(x,-2.62,-0.23,0.052,5.26,0.062,INK)
	block(0,-5.14,-0.23,2.18,0.18,0.45,CAST)
	heat_pod(Vector3(0,-6.42,0),1.08,3.97)

func rotating_mast() -> void:
	drum(0,0.52,0,0.137,1.24,CAST,8)
	for i in range(3):
		var angle=i*TAU/3
		var tip=Vector3(cos(angle)*1.14,1.12,sin(angle)*1.14)
		beam(Vector3(0,1.12,0),tip,0.085,STEEL)
		tube(tip,tip+Vector3(cos(angle+PI/2),0,sin(angle+PI/2))*0.32,0.21,BRASS,7,0.06)

func frost_detail(x:float,y:float,z:float,len:float) -> void:
	for j in range(int(len*1.72)):
		var px=x+rng.randf_range(-len*0.5,len*0.5)
		var l=rng.randf_range(.103,.435)*(.812+.363*cos(px*1.401+z))
		if rng.randf()>0.91: l*=1.67
		tube(Vector3(px,y,z),Vector3(px-.044*l,y-l,z+.047*l),rng.randf_range(.019,.063),Color(.62,.751,.82,.26),5,0.,false)

func ice_dress() -> void:
	# Match the underside of each actual gutter or truss. The canopy
	# projects unevenly around the station's name panel.
	for x in [-15.32,15.32]:
		frost_detail(x,5.658,-41.48,16.1)
	frost_detail(0,5.661,-53.466,46.)
	frost_detail(-34,9.37,19.328,17.)
	frost_detail(32,6.102,-6.445,11.)
	frost_detail(10,9.326,16.04,11.)
	frost_detail(-36,8.561,-15.675,16.7)
	frost_detail(0,6.461,-64.337,23.)
	frost_detail(-77.1,11.552,-32.777,10.)
