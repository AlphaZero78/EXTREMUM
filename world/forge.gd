extends RefCounted
## The mill, houses, locomotives and steelwork are built in metres. A kit is one
## batched indexed mesh. Vertex alpha is the material channel in foundry.gdshader.

const INK = Color(0.125,0.157,0.174,0.90)
const IRON = Color(0.215,0.242,0.256,0.90)
const CAST = Color(0.304,0.325,0.321,0.90)
const STEEL = Color(0.48,0.50,0.485,0.90)
const BRASS = Color(0.64,0.453,0.225,0.90)
const RUST = Color(0.52,0.275,0.166,0.80)
const RED = Color(0.64,0.194,0.103,0.80)
const BLUE = Color(0.148,0.278,0.335,0.80)
const CREAM = Color(0.775,0.704,0.55,0.80)
const WOOD = Color(0.381,0.26,0.188,0.77)
const BRICK = Color(0.53,0.287,0.212,0.50)
const BRICK2 = Color(0.441,0.252,0.196,0.50)
const STONE = Color(0.425,0.434,0.417,1)
const PLASTER = Color(0.643,0.603,0.5,1)
const CONCRETE = Color(0.545,0.54,0.508,1)
const ROOF = Color(0.274,0.335,0.355,0.40)
const TEAL = Color(0.148,0.31,0.319,0.40)
const BLACK = Color(0.067,0.077,0.075,0.83)
const WINDOW = Color(1.0,0.662,0.289,0.70)
const LAMP = Color(1.0,0.71,0.372,0.60)
const FIRE = Color(1.0,0.365,0.092,0.20)
const GLASS = Color(0.175,0.25,0.295,0.30)
const COAL = Color(0.094,0.111,0.133,0.91)
const SNOW = Color(0.854,0.909,0.951,0.12)
const WHITE = Color(0.889,0.85,0.703,0.82)

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var idx := PackedInt32Array()
var rng := RandomNumberGenerator.new()
var frame := Transform3D.IDENTITY
var stack: Array[Transform3D] = []
var detail := 1
var revolving=[]

# Mark only the actual wheels and tread as rotating. The steel equaliser,
# bearings, handrails and brakes remain fixed to the bogie.
func axle(first:int,x:float,radius:float):
	if v.size()>first:revolving.append([first,v.size(),Vector2(x,radius)])

# UV2 also marks flexible civic fittings. Positive lengths above one metre
# are flags. A negative code below -1 marks the two pendulums in the belfry.
func moving_range(first:int,origin:float,code:float):
	if v.size()>first:revolving.append([first,v.size(),Vector2(origin,code)])

func _init(seed_value: int = 71):
	rng.seed = seed_value

func push(p: Vector3, rot := 0.0) -> void:
	stack.push_back(frame)
	frame = frame * Transform3D(Basis(Vector3.UP,rot),p)

func pop() -> void:
	frame = stack.pop_back()

func tint(col: Color, dark: float = 0.84, light: float = 1.09) -> Color:
	var s = rng.randf_range(dark,light)
	return Color(col.r*s,col.g*s,col.b*s,col.a)

# Explicit outward normals, regardless of winding order.
func quad(a: Vector3,b: Vector3,d: Vector3,e: Vector3,color: Color,normal: Vector3=Vector3.ZERO) -> void:
	if normal==Vector3.ZERO:
		normal=(b-a).cross(d-a).normalized()
	var j=v.size()
	v.append(a)
	v.append(b)
	v.append(d)
	v.append(e)
	for i in 4:
		n.append(normal)
		c.append(color)
	idx.append(j)
	idx.append(j+2)
	idx.append(j+1)
	idx.append(j)
	idx.append(j+3)
	idx.append(j+2)

func tri(a: Vector3,b: Vector3,d: Vector3,col: Color,norm:=Vector3.ZERO) -> void:
	if norm==Vector3.ZERO:
		norm=(b-a).cross(d-a).normalized()
	var j=v.size()
	v.append(a)
	v.append(b)
	v.append(d)
	for i in 3:
		n.append(norm)
		c.append(col)
	idx.append(j)
	idx.append(j+2)
	idx.append(j+1)

func box(p: Vector3,dim: Vector3,col: Color, rot:=Vector3.ZERO) -> void:
	var origin=frame*p
	var b=frame.basis if rot==Vector3.ZERO else frame.basis*Basis.from_euler(rot)
	var x=b.x*dim.x*0.5
	var y=b.y*dim.y*0.5
	var z=b.z*dim.z*0.5
	var a=origin-x-y-z
	var d=origin+x-y-z
	var e=origin+x+y-z
	var f=origin-x+y-z
	var g=origin-x-y+z
	var h=origin+x-y+z
	var i=origin+x+y+z
	var k=origin-x+y+z
	quad(a,f,e,d,col,-b.z)
	quad(g,h,i,k,col,b.z)
	quad(a,g,k,f,col,-b.x)
	quad(h,d,e,i,col,b.x)
	quad(f,k,i,e,col,b.y)
	quad(a,d,h,g,col,-b.y)

func block(x: float,y: float,z: float,w: float,h: float,d: float,col: Color,rot:=Vector3.ZERO) -> void:
	box(Vector3(x,y,z),Vector3(w,h,d),col,rot)

func beam(a: Vector3,b: Vector3,w: float,col: Color,d: float=0.0) -> void:
	var line=b-a
	if line.length_squared()<0.000001: return
	var y=line.normalized()
	var x=(Vector3.BACK if abs(y.z)<0.98 else Vector3.RIGHT).cross(y).normalized()
	var old=frame
	frame=old*Transform3D(Basis(x,y,x.cross(y)),(a+b)*0.5)
	box(Vector3.ZERO,Vector3(w,line.length(),d if d>0 else w),col)
	frame=old

func tube(a: Vector3,b: Vector3,r: float,col: Color,sides: int=8,top: float=-1.0, cap:=true) -> void:
	a=frame*a
	b=frame*b
	if top<0: top=r
	var u=(b-a).normalized()
	if u==Vector3.ZERO: return
	var x=(Vector3.FORWARD if abs(u.z)<0.98 else Vector3.UP).cross(u).normalized()
	var z=x.cross(u)
	var p=x
	for i in sides:
		var angle=TAU*(i+1)/sides
		var q=x*cos(angle)+z*sin(angle)
		var norm=((p+q)*0.5+u*((r-top)/a.distance_to(b))).normalized()
		var ar=a+p*r
		var br=b+p*top
		var ar2=a+q*r
		var br2=b+q*top
		if top>0.001:
			quad(ar,br,br2,ar2,col,norm)
			if sides>=10 and r>0.045:
				var slope=u*((r-top)/a.distance_to(b))
				var at=n.size()-4
				n[at]=(p+slope).normalized()
				n[at+1]=n[at]
				n[at+2]=(q+slope).normalized()
				n[at+3]=n[at+2]
		else:
			tri(ar,b,ar2,col,norm)
		if cap:
			if top>0.001: tri(b,br2,br,col,u)
			tri(a,ar,ar2,col,-u)
		p=q

func drum(x: float,y: float,z: float,r: float,h: float,col: Color,sides: int=10,top: float=-1.0) -> void:
	tube(Vector3(x,y-h*0.5,z),Vector3(x,y+h*0.5,z),r,col,sides,top)

func wire(a: Vector3,b: Vector3,drop: float,thickness: float,col: Color,segments:=7) -> void:
	var last=a
	for i in range(1,segments+1):
		var f=float(i)/segments
		var p=a.lerp(b,f)-Vector3.UP*(4*f*(1.0-f)*drop)
		beam(last,p,thickness,col)
		last=p

func ring(pos: Vector3,rad: float,y: float,t: float,col: Color,sides:=12) -> void:
	for i in sides:
		var a=TAU*i/sides
		var b=TAU*(i+1)/sides
		beam(pos+Vector3(rad*cos(a),y,rad*sin(a)),pos+Vector3(rad*cos(b),y,rad*sin(b)),t,col)

func finish() -> ArrayMesh:
	var mesh=ArrayMesh.new()
	if v.is_empty(): return mesh
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=v
	arrays[Mesh.ARRAY_NORMAL]=n
	arrays[Mesh.ARRAY_COLOR]=c
	arrays[Mesh.ARRAY_INDEX]=idx
	if not revolving.is_empty():
		var centres=PackedVector2Array()
		centres.resize(v.size())
		for group in revolving:
			for j in range(group[0],group[1]):centres[j]=group[2]
		arrays[Mesh.ARRAY_TEX_UV2]=centres
		revolving.clear()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	v=PackedVector3Array()
	n=PackedVector3Array()
	c=PackedColorArray()
	idx=PackedInt32Array()
	return mesh
