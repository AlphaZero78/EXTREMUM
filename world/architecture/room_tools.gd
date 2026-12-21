extends "res://world/architecture/kit.gd"
## Tools for hand-scale props. The dimensions below are metres. The same
## material channels are used here and on the outer shell of the cottage.
const LINEN=Color(.77,.699,.55,.85)
const BONE=Color(.803,.726,.564,.35)
const WOOL=Color(.238,.326,.319,.85)
const NAVY=Color(.14,.197,.24,.85)
const GARNET=Color(.424,.148,.102,.85)
const HEMP=Color(.541,.413,.269,.85)
const FLAX=Color(.625,.578,.446,.85)
const LETTER=Color(.105,.108,.096,.85)
const RULE=Color(.376,.335,.234,.85)
const STRAW=Color(.739,.603,.373,.77)
const ROSEWOOD=Color(.343,.207,.137,.77)
const CHERRY=Color(.478,.253,.138,.77)
const TILE=Color(.218,.334,.356,.35)
const TEA=Color(.221,.093,.031,.35)
const INK_RED=Color(.695,.211,.112,.85)
const PAPER=Color(.938,.858,.651,.85)
const LAMP_GLASS=Color(.88,.559,.267,.6)
const HOT=Color(1.,.439,.104,.2)
const PITCH_BLACK=Color(.069,.066,.059,.83)
const CARBON=Color(.11,.137,.137,.95)
const IVORY=Color(.91,.803,.615,.85)
const FLOOR=.462
const DESK_Y=1.267
const FAMILY_DESK=Vector3(-1.29,DESK_Y,-.85)
const STOVE=Vector3(.65,FLOOR,-1.75)
const GLOBE=Vector3(.02,2.80,.24)
const READING=Vector3(-2.005,1.758,-.746)
const WARM=Vector3(.65,1.01,-1.143)
const COOL=Vector3(-2.79,2.10,-2.62)
const Ink=preload("res://world/architecture/ink.gd")
var print_shop=Ink.new()

func turn(axis:Vector3,rad:float):
	k.frame=k.frame*Transform3D(Basis(axis,rad),Vector3.ZERO)

func top(at:Vector3,angle:=0.):
	k.push(at,angle)
	turn(Vector3.RIGHT,-PI*.5)

func line2(a:Vector2,b:Vector2,z:float,w:float,c:Color):
	var mid=(a+b)*.5
	flash(mid.x,mid.y,z,a.distance_to(b),w,c,(b-a).angle())

# The glyph outlines are shapes provided by the project's local OFL fonts.
# Outline triangles are merged into the prop to avoid per-letter draw calls.
func lettering(s:String,x:float,y:float,z:float,size:float,paint:Color=LETTER,serif:=false,width:=0.)->void:
	print_shop.write(k,s,x,y,z,size,paint,serif,width)

func corner_path(w:float,h:float,r:float,segments:int)->Array:
	var ring=[]
	var a0=[Vector2(1,1),Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1)]
	r=clampf(r,.0004,minf(w,h)*.49)
	for j in 4:
		var center=a0[j]*Vector2(.5*w-r,.5*h-r)
		for i in segments+1:
			var angle=PI*.5*(j+float(i)/segments)
			ring.append(center+Vector2(cos(angle),sin(angle))*r)
	return ring

func soft(x:float,y:float,z:float,w:float,h:float,d:float,r:float,col:Color,segments:=3)->void:
	# Rounded corners and a narrow bevel on both faces.
	var rim=minf(minf(w,h)*.109,minf(r*.42,d*.286))
	var a=corner_path(w,h,r,segments)
	var b=corner_path(w-rim*2,h-rim*2,maxf(.0005,r-rim),segments)
	var c=Vector3(x,y,z)
	var tall=Vector3.BACK*d*.5
	var inset=Vector3.BACK*(d*.5-rim)
	for i in a.size():
		var j=(i+1)%a.size()
		var p=c+Vector3(a[i].x,a[i].y,0.)
		var q=c+Vector3(a[j].x,a[j].y,0.)
		var s=c+Vector3(b[i].x,b[i].y,0.)
		var t=c+Vector3(b[j].x,b[j].y,0.)
		quad(p-inset,q-inset,q+inset,p+inset,col)
		quad(p+inset,q+inset,t+tall,s+tall,grain(col,1.06))
		quad(q-inset,p-inset,s-tall,t-tall,col)
		tri(c+tall,s+tall,t+tall,col)
		tri(c-tall,t-tall,s-tall,col)

func slab(x:float,y:float,z:float,w:float,h:float,d:float,r:float,col:Color,segments:=3):
	top(Vector3(x,y,z))
	soft(0,0,0,w,d,h,r,col,segments)
	k.pop()

# Joined tubular path with radial smoothing. Each path point is on the
# centreline so rings meet cleanly at bent lamp stems and chair stiles.
func tubing(path:Array,r:float,col:Color,sides:=9)->void:
	if path.size()<2:return
	var start=k.v.size()
	var tangent=(path[1]-path[0]).normalized()
	var u=tangent.cross(Vector3.UP if absf(tangent.y)<.86 else Vector3.BACK).normalized()
	for i in path.size():
		var before=path[maxi(0,i-1)]
		var after=path[mini(path.size()-1,i+1)]
		var axis=(after-before).normalized()
		u=(u-axis*axis.dot(u)).normalized()
		if u.length_squared()<.5:u=axis.cross(Vector3.RIGHT if absf(axis.x)<.8 else Vector3.UP).normalized()
		var v=axis.cross(u).normalized()
		for j in sides:
			var a=TAU*j/float(sides)
			var normal=u*cos(a)+v*sin(a)
			k.v.append(k.frame*(path[i]+normal*r))
			k.n.append(k.frame.basis*normal)
			k.c.append(col)
			if i==0:continue
			var v0=start+(i-1)*sides+j
			var v1=start+(i-1)*sides+(j+1)%sides
			k.idx.append_array(PackedInt32Array([v0,v1+sides,v1,v0,v0+sides,v1+sides]))

func oval(x:float,y:float,z:float,w:float,h:float,d:float,col:Color,segments:=12,steps:=8,exponent:=1.) ->void:
	var start=k.v.size()
	for i in steps+1:
		var latitude=lerpf(-PI*.5,PI*.5,float(i)/steps)
		var sy=sin(latitude)
		var cr=0. if i==0 or i==steps else cos(latitude)
		for j in segments:
			var t=TAU*j/segments
			var p=Vector3(cos(t)*cr,sy,-sin(t)*cr)
			var e=Vector3(signf(p.x)*pow(absf(p.x),exponent),signf(p.y)*pow(absf(p.y),exponent),signf(p.z)*pow(absf(p.z),exponent))
			var un=Vector3(signf(p.x)*pow(absf(p.x),2.-exponent)/w,signf(p.y)*pow(absf(p.y),2.-exponent)/h,signf(p.z)*pow(absf(p.z),2.-exponent)/d)
			k.v.append(k.frame*(Vector3(x,y,z)+e*Vector3(w,h,d)*.5))
			k.n.append(k.frame.basis*un.normalized())
			k.c.append(col)
			if i==0:continue
			var a=start+(i-1)*segments+j
			var b=start+(i-1)*segments+(j+1)%segments
			if i>1:k.idx.append_array(PackedInt32Array([a,b+segments,b]))
			if i<steps:k.idx.append_array(PackedInt32Array([a,a+segments,b+segments]))

func screw(x:float,y:float,z:float,r:=.007,mat:=BRONZE)->void:
	k.tube(Vector3(x,y,z),Vector3(x,y,z+.0028),r,mat,8,r*.87)
	flash(x,y,z+.0031,r*.253,r*1.262,LETTER,sin(x+y)*2.73)

func knob(x:float,y:float,z:float,r:=.026)->void:
	k.tube(Vector3(x,y,z),Vector3(x,y,z+.016),r*.83,BRONZE,12,r*.408)
	k.tube(Vector3(x,y,z+.014),Vector3(x,y,z+.032),r*.34,COPPER,10,r*.386)
	oval(x,y,z+.035,r*1.49,r*1.49,r*1.185,GOLD,10,6)

func horizontal_pipe(a:Vector3,b:Vector3,r:float,mat:Color,join:=true)->void:
	var u=(b-a).normalized()
	k.tube(a,b,r,mat,14)
	if join:
		for p in [a,b]:
			k.tube(p-u*.026,p+u*.026,r*1.247,grain(BRONZE,.897),14)

func thin_book(at:Vector3,w:float,h:float,d:float,ink:Color)->void:
	k.push(at)
	k.block(0.,h*.5,0.,w-.009,h-.011,d-.007,grain(FLAX,1.144))
	for s in [-1.,1.]:
		k.block(0.,h*.5+s*(h-.006)*.5,0.,w,.006,d,ink)
	k.block(-.5*w,h*.5,0.,.013,h,d,ink)
	for n in range(3):panel(0.,h*.5+.004*(n-1),d*.5-.0029,w-.016,.00079,HEMP)
	k.pop()
