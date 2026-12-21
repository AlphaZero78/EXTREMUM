extends RefCounted
## Huifeng rolling stock and workshops. All dimensions in metres.
## Local x points forward along the rails, y is height, z is across the track.
## Each modelling pass appends to a single batched Forge mesh.
const F = preload("res://world/forge.gd")
const X = Vector3.RIGHT
const Y = Vector3.UP
const Z = Vector3.BACK
const SIDES = [-1.0, 1.0]
const BLACK = Color(.066,.077,.083,.85)
const RUBBER = Color(.104,.116,.117,.85)
const IRON = Color(.201,.235,.246,.90)
const BASALT = Color(.139,.177,.197,.90)
const STEEL = Color(.428,.461,.454,.90)
const BRIGHT = Color(.634,.668,.653,.95)
const NICKEL = Color(.816,.781,.673,.95)
const COPPER = Color(.721,.431,.217,.56)
const BRASS = Color(.81,.626,.351,.56)
const OCHRE = Color(.817,.514,.151,.35)
const RED = Color(.642,.188,.117,.35)
const SCARLET = Color(.776,.246,.127,.35)
const OXIDE = Color(.459,.161,.108,.35)
const ENAMEL = Color(.899,.792,.557,.35)
const LINEN = Color(.854,.788,.652,.35)
const CREAM = Color(.946,.878,.703,.35)
const RUST = Color(.502,.285,.188,.90)
const TIN = Color(.388,.412,.397,.95)
const TEAL = Color(.148,.343,.346,.35)
const PETROL = Color(.127,.251,.282,.35)
const MARINE = Color(.106,.196,.241,.35)
const GLASS = Color(.208,.347,.365,.26)
const WARM = Color(.851,.618,.368,.70)
const AMBER = Color(1.,.584,.167,.60)
const HEADLIGHT = Color(1.,.855,.551,.60)
const SOFT = Color(.921,.692,.336,.60)
const SIGNAL = Color(.817,.185,.078,.60)
const HEAT = Color(1.,.326,.062,.20)
const WOOD = Color(.511,.337,.218,.77)
const COAL = Color(.1,.116,.123,.90)
var k

func _init(builder):
	k=builder

func block(x:float,y:float,z:float,dx:float,dy:float,dz:float,color:Color,rot:=Vector3.ZERO):
	k.block(x,y,z,dx,dy,dz,color,rot)

func line(a:Vector3,b:Vector3,w:float,color:Color,depth:float=0.):
	k.beam(a,b,w,color,depth)

func tube(a:Vector3,b:Vector3,r:float,color:Color,segments:=10,top:float=-1.,caps:=true):
	k.tube(a,b,r,color,segments,top,caps)

func pipe(points:Array,r:float,color:Color,segments:=8):
	for i in range(1,points.size()):
		tube(points[i-1],points[i],r,color,segments,-1.,false)

func stroke(points:Array,r:float,color:Color):
	for i in range(1,points.size()):line(points[i-1],points[i],r,color)

func face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,paint:Color,normal:Vector3=Vector3.ZERO):
	var t:Transform3D=k.frame
	if normal!=Vector3.ZERO and (b-a).cross(c-a).dot(normal)<0.:
		k.quad(t*a,t*d,t*c,t*b,paint,t.basis*normal)
	else:k.quad(t*a,t*b,t*c,t*d,paint,t.basis*normal)

func triangle(a:Vector3,b:Vector3,c:Vector3,paint:Color,normal:Vector3=Vector3.ZERO):
	var t:Transform3D=k.frame
	if normal!=Vector3.ZERO and (b-a).cross(c-a).dot(normal)<0.:
		k.tri(t*a,t*c,t*b,paint,t.basis*normal)
	else:k.tri(t*a,t*b,t*c,paint,t.basis*normal)

func disc(c:Vector3,axis:Vector3,r:float,d:float,paint:Color,n:=12):
	tube(c-axis*d*.5,c+axis*d*.5,r,paint,n)

func annulus(pos:Vector3,u:Vector3,v:Vector3,r:float,inner:float,paint:Color,sides:=16):
	var a=u
	for j in range(1,sides+1):
		var rad=TAU*j/sides
		var b=u*cos(rad)+v*sin(rad)
		face(pos+a*inner,pos+a*r,pos+b*r,pos+b*inner,paint)
		a=b

func arc(pos:Vector3,u:Vector3,v:Vector3,r:float,width:float,paint:Color,sides:=16,from:=0.,to:=TAU):
	var a=pos+(u*cos(from)+v*sin(from))*r
	for j in range(1,sides+1):
		var rad=lerpf(from,to,float(j)/sides)
		var b=pos+(u*cos(rad)+v*sin(rad))*r
		line(a,b,width,paint)
		a=b

func bolts(pos:Vector3,u:Vector3,v:Vector3,r:float,rad:float,paint:Color,count:=8):
	var axis=u.cross(v)
	for j in count:
		var a=TAU*(j+.5)/count
		var n=u*cos(a)+v*sin(a)
		# Single faces are used for bolt heads smaller than the panel bevel.
		var p=pos+n*r
		var q=u*rad
		var s=v*rad
		face(p-q-s,p+q-s,p+q+s,p-q+s,paint,axis)

func casing(y:float,rear:float,nose:float,w:float,rf:float,rb:float,n:int) -> Array:
	var points=[]
	for side in 4:
		var r=rf if side<2 else rb
		var x=nose-r if side<2 else rear+r
		var z=(w-r)*(1. if side==0 or side==3 else -1.)
		for j in range(n+1):
			var a=(1.-side-float(j)/n)*PI*.5
			points.append(Vector3(x+cos(a)*r,y,z+sin(a)*r))
	return points

func loft(bands:Array,n:=3,capped:=true):
	# A loft is a series of rounded horizontal sections. Each section defines
	# [height, rear, nose, half-width, nose radius, tail radius, paint above].
	var last=[]
	var old=[]
	for row in bands:
		var contour=casing(row[0],row[1],row[2],row[3],row[4],row[5],n)
		if not last.is_empty():
			for j in contour.size():
				var a=(j+1)%contour.size()
				face(last[j],last[a],contour[a],contour[j],old[6])
		elif capped:
			var base=Vector3((row[1]+row[2])*.5,row[0],0)
			for j in contour.size():triangle(base,contour[(j+1)%contour.size()],contour[j],row[6],-Y)
		last=contour
		old=row
	if capped:
		var lid=Vector3((old[1]+old[2])*.5,old[0],0)
		for j in last.size():triangle(lid,last[j],last[(j+1)%last.size()],old[6],Y)

func prism(c:Vector3,u:Vector3,v:Vector3,path:Array,thick:float,paint:Color):
	# Extrude a convex section, listed counterclockwise in its local u/v plane.
	var axis=u.cross(v).normalized()
	var reach=axis*thick*.5
	var points=[]
	var center=Vector3.ZERO
	for p in path:
		var point=c+u*p[0]+v*p[1]
		center+=point
		points.append(point)
	center/=points.size()
	for i in points.size():
		var a=points[i]
		var b=points[(i+1)%points.size()]
		face(a-reach,b-reach,b+reach,a+reach,paint)
		triangle(center+reach,a+reach,b+reach,paint,axis)
		triangle(center-reach,b-reach,a-reach,paint,-axis)

func corners(pos:Vector3,u:Vector3,v:Vector3,w:float,h:float,r:float,n:int) -> Array:
	var points=[]
	r=minf(r,minf(w,h)*.492)
	for side in 4:
		var a=PI*.5*side
		var x=(w*.5-r)*(1. if side==0 or side==3 else -1.)
		var y=(h*.5-r)*(1. if side<2 else -1.)
		for i in range(0,n+1):
			var b=a+PI*.5*i/n
			points.append(pos+u*(x+r*cos(b))+v*(y+r*sin(b)))
	return points

func panel(pos:Vector3,u:Vector3,v:Vector3,w:float,h:float,r:float,rim:float,reveal:float,bevel:Color,paint:Color,n:=2):
	# Punched inset with sloping reveal. The front normal points along u × v.
	var dir=u.cross(v).normalized()
	var outer=corners(pos,u,v,w,h,r,n)
	var inset=pos+dir*reveal
	var inner=corners(inset,u,v,w-rim*2.,h-rim*2.,maxf(.008,r-rim),n)
	for j in outer.size():
		var a=(j+1)%outer.size()
		face(outer[j],outer[a],inner[a],inner[j],bevel)
		triangle(inset,inner[j],inner[a],paint,dir)

func handrail(a:Vector3,b:Vector3,h:float,pitch:float,paint:Color,size:=.045):
	var n=maxi(1,ceili(a.distance_to(b)/pitch))
	for i in range(n+1):
		var post=a.lerp(b,float(i)/n)
		line(post,post+Y*h,size,paint)
	line(a+Y*h,b+Y*h,size,paint)
	line(a+Y*(h*.48),b+Y*(h*.48),size*.75,paint)

func ladder(p:Vector3,u:Vector3,h:float,w:float,paint:Color,step:=.34):
	var normal=u.cross(Y)
	for side in SIDES:
		var rail=p+u*(side*w*.5)
		line(rail,rail+Y*h,.069,paint)
		var n=ceili(h*0.56)
		for j in n:
			var start=rail+Y*(h*(.5+j)/n)
			line(start,start-normal*.29,.064,IRON)
	for j in range(ceili(h/step)):
		var m=p+Y*(.16+j*step)
		line(m-u*w*.5,m+u*w*.5,.055,STEEL)

func wheel(pos:Vector3,u:Vector3,v:Vector3,r:float,paint:Color):
	arc(pos,u,v,r,.079*r,paint,16)
	disc(pos,u.cross(v),r*.183,r*.31,paint,8)
	for j in 4:
		var a=j*PI*.25+PI*.125
		var arm=(u*cos(a)+v*sin(a))*r
		line(pos, pos+arm,.076*r,paint)
		line(pos, pos-arm,.076*r,paint)
	disc(pos+u.cross(v)*r*.18,u.cross(v),r*.11,r*.13,BRASS,7)

func fan(pos:Vector3,u:Vector3,v:Vector3,r:float,detail:bool):
	var axis=u.cross(v)
	if not detail:
		disc(pos,axis,r,r*.12,IRON,20)
		disc(pos+axis*(r*.071),axis,r*.925,r*.03,BLACK,20)
		disc(pos+axis*(r*.123),axis,.23*r,.13*r,STEEL,12)
		annulus(pos+axis*r*.099,u,v,.961*r,.894*r,BRIGHT,20)
		for i in 10:
			var a=i*TAU/10
			var t=u*cos(a)+v*sin(a)
			var q=v*cos(a)-u*sin(a)
			var center=pos+axis*r*.098
			face(center+t*r*.16,center+(t*.85-q*.19)*r,center+(t*.845+q*.09)*r+axis*r*.008,center+(t*.16+q*.08)*r,STEEL)
	else:
		for j in range(-5,6):
			var t=r*j/6.
			var ext=sqrt(r*r-t*t)*.92
			var p=pos+v*t+axis*r*.145
			line(p-u*ext,p+u*ext,.028*r,TIN)
		for j in [-1,1]:
			var p=pos+u*r*j*.426+axis*r*.162
			line(p-v*r*.861,p+v*r*.861,.042*r,IRON)
		arc(pos+axis*r*.144,u,v,r*.942,.045*r,TIN)
		bolts(pos+axis*r*.177,u,v,.946*r,.023*r,NICKEL,8)

const DIGITS=[0b1111110,0b0110000,0b1101101,0b1111001,0b0110011,0b1011011,0b1011111,0b1110000,0b1111111,0b1111011]
const SEGMENTS=[
	[-.238,.5,.238,.5],[.28,.455,.28,.046],[.28,-.046,.28,-.455],
	[.238,-.5,-.238,-.5],[-.28,-.455,-.28,-.046],[-.28,.046,-.28,.455],[-.238,0,.238,0]
]
func numbers(pos:Vector3,u:Vector3,v:Vector3,code:String,h:float,paint:Color):
	for j in code.length():
		var bits=DIGITS[int(code[j])]
		var center=pos+u*(j-(code.length()-1)*.5)*h*.82
		if code[j]=="1":center-=u*h*.251
		for t in 7:
			if bits & (1<<(6-t)):
				var p=SEGMENTS[t]
				var a=center+(u*p[0]+v*p[1])*h
				var b=center+(u*p[2]+v*p[3])*h
				var normal=u.cross(v)
				var tangent=normal.cross((b-a).normalized())*h*.055
				face(a-tangent,b-tangent,b+tangent,a+tangent,paint,normal)

func crest(p:Vector3,u:Vector3,v:Vector3,r:float):
	var d=u.cross(v)
	disc(p,d,r,.037,BRASS,20)
	disc(p+d*.024,d,r*.85,.018,PETROL,20)
	var c=p+d*.037
	annulus(c,u,v,r*.73,r*.68,ENAMEL,20)
	for side in SIDES:
		var shift=u*(.246*side)
		var peak=c+(shift+v*.316)*r
		var left=c+(shift-u*.37-v*.27)*r
		var right=c+(shift+u*.37-v*.27)*r
		line(left,peak,r*.118,CREAM)
		line(peak,right,r*.118,CREAM)
