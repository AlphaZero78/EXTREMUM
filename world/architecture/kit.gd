extends RefCounted
## Meter-scale joinery for the buildings of Huifeng. All geometry is emitted
## in the same local frame as the building and batched into its ArrayMesh.
const F=preload("res://world/forge.gd")
const CEDAR=Color(0.48,0.29,0.166,0.77)
const WALNUT=Color(0.279,0.177,0.128,0.77)
const OAK=Color(0.614,0.427,0.25,0.77)
const ASH=Color(0.482,0.455,0.372,0.77)
const COPPER=Color(0.762,0.456,0.224,0.56)
const BRONZE=Color(0.549,0.342,0.173,0.56)
const GOLD=Color(0.896,0.659,0.344,0.56)
const RIM=Color(0.471,0.496,0.504,0.95)
const TIN=Color(0.358,0.388,0.399,0.95)
const GLAZE=Color(0.205,0.331,0.392,0.26)
const LAPIS=Color(0.151,0.247,0.288,0.35)
const GREEN=Color(0.166,0.328,0.288,0.35)
const WINE=Color(0.427,0.18,0.12,0.35)
const AMBER=Color(0.87,0.52,0.196,0.35)
const PALE=Color(0.724,0.694,0.56,1.0)
const SHELL=Color(0.705,0.62,0.478,1.0)
const BLUEGRAY=Color(0.348,0.38,0.37,1.0)
const BASALT=Color(0.267,0.275,0.261,1.0)
const SHADE=Color(0.066,0.076,0.077,0.81)
const VERDIGRIS=Color(0.175,0.344,0.331,0.40)
const PITCH=Color(0.156,0.207,0.23,0.40)
const LEAD=Color(0.313,0.356,0.355,0.40)
const CLAY=Color(0.496,0.207,0.122,0.50)
const SOOT=Color(0.345,0.195,0.144,0.50)

var k
var fine=false
var tag=""
var variant=0

func bind(writer,key:String,detail:bool) -> void:
	k=writer
	tag=key
	fine=detail
	variant=absi(key.hash())%949

func grain(c:Color,delta:float)->Color:
	return Color(clampf(c.r*delta,0.,1.),clampf(c.g*delta,0.,1.),clampf(c.b*delta,0.,1.),c.a)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color)->void:
	k.quad(k.frame*a,k.frame*b,k.frame*c,k.frame*d,col)

func tri(a:Vector3,b:Vector3,c:Vector3,col:Color)->void:
	k.tri(k.frame*a,k.frame*b,k.frame*c,col)

func panel(x:float,y:float,z:float,w:float,h:float,c:Color)->void:
	var ax=x-w*.5
	var bx=x+w*.5
	var ay=y-h*.5
	var by=y+h*.5
	quad(Vector3(ax,ay,z),Vector3(bx,ay,z),Vector3(bx,by,z),Vector3(ax,by,z),c)

func paving(x:float,y:float,z:float,w:float,d:float,col:Color)->void:
	var a=Vector3(x-w*.5,y,z+d*.5)
	var b=Vector3(x+w*.5,y,z+d*.5)
	quad(a,b,b-Vector3.BACK*d,a-Vector3.BACK*d,col)

func flash(x:float,y:float,z:float,w:float,h:float,c:Color,angle:float)->void:
	var v=Vector3(cos(angle),sin(angle),0)*w*.5
	var t=Vector3(-sin(angle),cos(angle),0)*h*.5
	var mid=Vector3(x,y,z)
	quad(mid-v-t,mid+v-t,mid+v+t,mid-v+t,c)

# Tapered window returns leave an actual recessed opening. All four faces
# share corners, including the splayed cut around the lintel.
func bevel(x:float,y:float,z:float,w:float,h:float,z2:float,w2:float,h2:float,c:Color)->void:
	var l=x-w*.5
	var r=x+w*.5
	var t=y+h*.5
	var b=y-h*.5
	var ll=x-w2*.5
	var rr=x+w2*.5
	var tt=y+h2*.5
	var bb=y-h2*.5
	if absf(w-w2)+absf(h-h2)+absf(z-z2)<.00001:return
	if absf(h-h2)+absf(z-z2)>.00001:
		quad(Vector3(l,b,z),Vector3(r,b,z),Vector3(rr,bb,z2),Vector3(ll,bb,z2),c)
		quad(Vector3(r,t,z),Vector3(l,t,z),Vector3(ll,tt,z2),Vector3(rr,tt,z2),grain(c,.94))
	if absf(w-w2)+absf(z-z2)>.00001:
		quad(Vector3(r,b,z),Vector3(r,t,z),Vector3(rr,tt,z2),Vector3(rr,bb,z2),c)
		quad(Vector3(l,t,z),Vector3(l,b,z),Vector3(ll,bb,z2),Vector3(ll,tt,z2),c)

func plaque(x:float,y:float,z:float,w:float,h:float,d:float,c:Color,r:=.034)->void:
	r=minf(r,minf(w,h)*.35)
	bevel(x,y,z,w,h,z+d,w-r*2.,h-r*2.,grain(c,1.06))
	panel(x,y,z+d,w-r*2.,h-r*2.,c)

func box_rim(x:float,y:float,z:float,w:float,h:float,t:float,col:Color)->void:
	bevel(x,y,z,w,h,z,w-2.*t,h-2.*t,col)

func outline(x:float,y:float,z:float,w:float,h:float,t:float,d:float,col:Color)->void:
	bevel(x,y,z,w,h,z+d,w,h,grain(col,.78))
	bevel(x,y,z+d,w,h,z+d,w-2*t,h-2*t,col)
	bevel(x,y,z+d,w-2*t,h-2*t,z,w-2*t,h-2*t,grain(col,.58))

func disc(x:float,y:float,z:float,r:float,c:Color,n:=12)->void:
	var p=Vector3(x,y,z)
	var a=Vector3.RIGHT*r
	for j in n:
		var u=(j+1)*TAU/n
		var b=Vector3(cos(u),sin(u),0)*r
		tri(p,p+a,p+b,c)
		a=b

func bolts(x:float,y:float,z:float,delta_x:float,delta_y:float,count:int,r:=.029,c:=RIM)->void:
	for i in count:
		var px=x+i*delta_x
		var py=y+i*delta_y
		flash(px,py,z,2*r,2*r,c,.7854)

func ring_z(x:float,y:float,z:float,rx:float,ry:float,z2:float,rx2:float,ry2:float,c:Color,n:=24,start:=0.,end:=TAU)->void:
	var a=Vector3(x+rx*cos(start),y+ry*sin(start),z)
	var b=Vector3(x+rx2*cos(start),y+ry2*sin(start),z2)
	for i in n:
		var u=lerpf(start,end,float(i+1)/n)
		var p=Vector3(x+rx*cos(u),y+ry*sin(u),z)
		var q=Vector3(x+rx2*cos(u),y+ry2*sin(u),z2)
		quad(a,p,q,b,c)
		a=p
		b=q

# A real bent iron strap with front and back edges. This is used both
# vertically for arches and on the faces of the clocks.
func strap(x:float,y:float,z:float,rx:float,ry:float,t:float,d:float,c:Color,n:=16,a:=0.,b:=PI)->void:
	ring_z(x,y,z,rx,ry,z+d,rx,ry,c,n,a,b)
	ring_z(x,y,z+d,rx,ry,z+d,rx-t,ry-t,c,n,a,b)
	ring_z(x,y,z+d,rx-t,ry-t,z,rx-t,ry-t,grain(c,.75),n,a,b)
	ring_z(x,y,z,rx-t,ry-t,z,rx,ry,c,n,a,b)

func lathe(x:float,y:float,z:float,section:Array,finish:Color,n:=10)->void:
	for t in range(section.size()-1):
		var lo=section[t]
		var hi=section[t+1]
		var mat=lo[2] if lo.size()>2 else finish
		if hi[0]>lo[0]+.0001:
			k.tube(Vector3(x,y+lo[0],z),Vector3(x,y+hi[0],z),lo[1],mat,n,hi[1],false)
		else:
			var pa=Vector3(x+lo[1],y+lo[0],z)
			var pb=Vector3(x+hi[1],y+hi[0],z)
			for i in n:
				var angle=TAU*(i+1)/n
				var a=Vector3(x+cos(angle)*lo[1],y+lo[0],z-sin(angle)*lo[1])
				var b=Vector3(x+cos(angle)*hi[1],y+hi[0],z-sin(angle)*hi[1])
				if hi[1]>.0002:quad(pa,a,b,pb,mat)
				else:tri(pa,a,pb,mat)
				pa=a
				pb=b

func railing(a:Vector3,b:Vector3,height:float,pitch:=.26,col:=F.IRON)->void:
	var length=a.distance_to(b)
	if length<.08:return
	var up=Vector3.UP*height
	var posts=maxi(1,ceili(length/1.73))
	if not fine:
		k.beam(a+up,b+up,.079,col)
		k.beam(a+up*.23,b+up*.23,.047,col)
		for i in posts+1:
			var p=a.lerp(b,float(i)/posts)
			k.beam(p,p+up,.075,col)
	else:
		var count=maxi(1,ceili(length/pitch))
		for j in range(1,count):
			var p=a.lerp(b,float(j)/count)
			k.beam(p+up*.22,p+up,.029,col)
		k.beam(a+up*.76,b+up*.76,.026,col)
		k.beam(a+up+Vector3.UP*.05,b+up+Vector3.UP*.05,.036,COPPER)
		for i in posts+1:
			var p=a.lerp(b,float(i)/posts)
			k.drum(p.x,p.y+height+.08,p.z,.069,.095,BRONZE,6,.04)

func sconce(x:float,y:float,z:float,w:=.17)->void:
	if not fine:
		k.drum(x,y,z,w,.395,F.LAMP,8,w*.84)
		k.drum(x,y+.256,z,w*1.43,.142,PITCH,8,w*.53)
		k.drum(x,y-.241,z,w*.57,.103,BRONZE,8,w*1.21)
	else:
		for j in 4:
			var t=j*TAU/4.+.785398
			k.beam(Vector3(x+w*cos(t),y-.21,z+w*sin(t)),Vector3(x+w*.86*cos(t),y+.21,z+w*.86*sin(t)),.026,F.INK)
		k.drum(x,y+.338,z,w*.45,.078,BRONZE,6,.036)
		k.drum(x,y-.32,z,.033,.095,BRONZE,6,.057)
