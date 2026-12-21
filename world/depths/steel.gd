extends "res://world/forge.gd"
## Units in metres. The material code is in vertex alpha. All the motion in
## this set is evaluated from the film time, including the lights in each flat.

const ROCK = Color(.425,.405,.389,1.)
const SEAM = Color(.312,.317,.342,.995)
const SLAG = Color(.225,.235,.25,.99)
const ENAMEL = Color(.584,.255,.092,.81)
const COPPER = Color(.579,.363,.239,.893)
const PITCH = Color(.111,.138,.153,.805)
const LEMON = Color(.945,.688,.277,.805)
const CHAR = Color(.202,.194,.185,.801)
const BALTIC = Color(.16,.365,.433,.89)
const DUST = Color(.491,.47,.427,.526)
const BUNK = Color(.596,.532,.435,.345)
const NIGHT = Color(.207,.251,.279,.16)
const EMBER = Color(1.,.556,.182,.066)
const MESH_LIGHT = Color(1.,.823,.554,.068)
const COLD_LIGHT = Color(.466,.777,.979,.072)
const HOUSE_LIGHT = Color(1.,.612,.289,.225)
const PILOT = Color(1.,.187,.044,.121)
const FURNACE = Color(1.,.508,.136,.282)
const FROST = Color(.437,.736,.839,.279)
const GRATING = Color(.448,.414,.371,.653)
const CAUTION = Color(.741,.518,.217,.42)

func upright(x:float,y:float,z:float,w:float,h:float,d:float,color:Color,edge:=.12):
	# Rolled I section with three independent, continuous faces.
	block(x,y,z,w*edge,h,d*.86,color)
	for s in [-1.,1.]:
		block(x,y,z+s*d*.437,w,h,d*.134,color)

func joist(x:float,y:float,z:float,w:float,h:float,d:float,color:Color):
	block(x,y,z,w,h*.86,d*.188,color)
	for s in [-1.,1.]:
		block(x,y+s*h*.436,z,w,h*.128,d,color)

func rail(x:float,y:float,z:float,width:float,bays:int,col:Color=CAST,h:=1.086,thick:=.044):
	for i in (bays+1):
		block(x-width*.5+width*i/bays,y+.502*h,z,thick,h,thick,col)
	block(x,y+.051*h,z,width,.102*h,thick*.79,col)
	block(x,y+.47*h,z,width,thick*.76,thick*.76,col)
	block(x,y+h,z,width+thick,thick,thick,col)

func truss(x:float,y:float,z:float,width:float,rise:float,bays:int,gauge:float,col:Color=CAST,crossed:=true):
	# Riveted Warren truss, attached to the adjacent walkway at the lower chord.
	for d in [-1.,1.]:
		block(x,y+rise*.5*d,z,width,gauge*1.71,gauge*1.39,col)
	var step=width/bays
	var p=x-width*.5
	for i in bays:
		var s=1. if i%2 else -1.
		beam(Vector3(p,y+s*rise*.5,z),Vector3(p+step,y-s*rise*.5,z),gauge,col)
		if crossed:
			beam(Vector3(p,y-s*rise*.5,z),Vector3(p+step,y+s*rise*.5,z),gauge*.764,col)
		block(p,y,z,gauge,rise,gauge,col)
		p+=step
	block(p,y,z,gauge,rise,gauge,col)

func lamp(x:float,y:float,z:float,scale_:float,col:Color=MESH_LIGHT):
	drum(x,y,z,.106*scale_,.296*scale_,col,9)
	for sign_ in [-1.,1.]:
		drum(x,y+.149*scale_*sign_,z,.133*scale_,.041*scale_,PITCH,9)
	drum(x,y+.192*scale_,z,.191*scale_,.063*scale_,CAST,9,.081*scale_)
	drum(x,y+.264*scale_,z,.022*scale_,.101*scale_,PITCH,6)
	block(x,y+.303*scale_,z-.163*scale_,.045*scale_,.038*scale_,.367*scale_,IRON)

func pipe(x:float,y:float,z:float,r:float,h:float,col:Color,bands:int,subdivisions:=12,bolts:=0):
	tube(Vector3(x,y-h*.5,z),Vector3(x,y+h*.5,z),r,col,subdivisions,-1.,false)
	for k in bands:
		var cy=y-h*.5+(k+.5)*h/bands
		drum(x,cy,z,r*1.129,.237*r,IRON,subdivisions)
		for s in [-1.,1.]:
			drum(x,cy+s*.146*r,z,1.221*r,.091*r,STEEL,subdivisions)
		for i in bolts:
			var a=TAU*i/bolts
			drum(x+cos(a)*1.117*r,cy,z+sin(a)*1.117*r,.049*r,.48*r,INK,5)

func wheel(x:float,y:float,z:float,r:float,col:=RED):
	var prev=Vector3(x+r,y,z)
	var pivot=Vector3(x,y,z)
	tube(pivot-Vector3.BACK*.49,pivot+Vector3.BACK*.053,r*.149,STEEL,9)
	for i in 16:
		var a=TAU*(i+1)/16.
		var p=pivot+Vector3(r*cos(a),r*sin(a),.0)
		tube(prev,p,r*.069,col,5,-1.,false)
		if i%4==0:beam(pivot,p,.066*r,col)
		prev=p

func tunnel(x:float,y:float,z:float,r:float,width:float,depth:float,col:Color,segments:=20):
	var a=Vector3(x+r,y,z)
	for i in segments:
		var angle=(i+1)*PI/float(segments)
		var b=Vector3(x+r*cos(angle),y+r*sin(angle),z)
		beam(a,b,width,col,depth)
		a=b

func frustum(x:float,y:float,z:float,r:float,top:float,h:float,col:Color,segments:=36):
	tube(Vector3(x,y,z),Vector3(x,y+h,z),r,col,segments,top,false)

func segment(angle:float,r:float,y:=0.):
	push(Vector3(-sin(angle)*r,y,-cos(angle)*r),angle)

func curved_deck(y:float,inner:float,outer:float,height:float,col:Color,sides:=64,arc:=TAU,offset:=0.):
	# An open annulus. Closing it with a disk would obstruct the lift.
	var a=Vector3(-sin(offset),0.,-cos(offset))
	var down=Vector3.DOWN*height
	var up=Vector3.UP*y
	for i in sides:
		var rot=offset+arc*(i+1)/sides
		var b=Vector3(-sin(rot),0.,-cos(rot))
		var p=frame*(a*inner+up)
		var q=frame*(b*inner+up)
		var h=frame*(b*outer+up)
		var g=frame*(a*outer+up)
		var outward=frame.basis*((a+b)*.5).normalized()
		quad(p,q,h,g,col,Vector3.UP)
		quad(p+down,g+down,h+down,q+down,col,Vector3.DOWN)
		quad(p,p+down,q+down,q,col,-outward)
		quad(g,h,h+down,g+down,col,outward)
		a=b

func ellipsoid(center:Vector3,rad:Vector3,col:Color,rings:=7,sides:=10):
	var last:PackedVector3Array=[]
	for j in rings+1:
		var phase=PI*(float(j)/rings-.5)
		var curr:PackedVector3Array=[]
		for i in sides:
			var a=i*TAU/sides
			var d=Vector3(cos(a)*cos(phase),sin(phase),sin(a)*cos(phase))
			curr.append(frame*(center+d*rad))
		if j>0:
			for i in sides:
				var k=(i+1)%sides
				var normal=(((curr[i]+curr[k]+last[i]+last[k])*.25-frame*center)/(rad*rad)).normalized()
				quad(last[k],last[i],curr[i],curr[k],col,normal)
		last=curr

func mechanic(foot:Vector3,direction:float,look_right:bool):
	# A maintenance crew beside the valves gives the shaft a human scale.
	# The nearest platform is over ten metres below the lens.
	push(foot,direction)
	var lean=1. if look_right else -1.
	var jacket=ENAMEL if look_right else BALTIC
	for s in [-1.,1.]:
		var knee=Vector3(.137*s,.483,.06+s*.04)
		var boot=Vector3(.155*s,.108,.042*s)
		tube(boot,knee,.082,INK,7,.091)
		tube(knee,Vector3(.104*s,.902,-.032),.091,CHAR,7,.116)
		ellipsoid(boot+Vector3(0.,-.032,.046),Vector3(.098,.076,.166),BLACK,4,6)
		tube(boot,boot+Vector3.UP*.146,.091,BLACK,6)
		var shoulder=Vector3(.198*s,1.392,.01)
		var elbow=Vector3(.262*s,1.119,.094)
		var wrist=Vector3(.18*s+.12*lean,1.055+.066*s*lean,.324)
		tube(shoulder,elbow,.098,jacket,8,.084)
		tube(elbow,wrist,.087,jacket,8,.068)
		ellipsoid(shoulder,Vector3.ONE*.102,jacket,5,7)
		ellipsoid(wrist,Vector3(.059,.07,.083),BLACK,4,6)
		tube(shoulder.lerp(elbow,.52),shoulder.lerp(elbow,.68),.1,WHITE,8)
	ellipsoid(Vector3(.0,1.162,.0),Vector3(.251,.381,.164),jacket)
	drum(.0,1.122,.0,.214,.052,LEMON,10)
	drum(.0,.975,.0,.212,.05,INK,10)
	drum(.0,1.483,.0,.139,.109,INK,9)
	ellipsoid(Vector3(lean*.022,1.607,.043),Vector3(.101,.136,.113),WOOD)
	drum(lean*.022,1.677,.064,.151,.026,LEMON,12)
	ellipsoid(Vector3(lean*.022,1.693,.038),Vector3(.124,.105,.136),LEMON)
	block(.023*lean,1.716,.17,.086,.069,.049,COLD_LIGHT)
	pop()
