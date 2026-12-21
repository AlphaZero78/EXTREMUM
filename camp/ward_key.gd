extends MeshInstance3D
## In the same millimetre frame as the clip on the station book. The paper
## is skinned to the glove. Attach the split ring to that bone too, then
## allow only the pendant to rock about the pin.
const F=preload("res://world/forge.gd")
const METAL=Color(.914,.684,.371,.56)
const WORN=Color(.742,.445,.197,.90)
const RIBBON=Color(.528,.124,.073,.8)
const GROOVE=Color(.221,.143,.097,.90)
var clip=Transform3D.IDENTITY
var pin=Vector3(-.006,.113,-.019)

func install(ink:ShaderMaterial):
	var st=sin(.42)
	var ct=cos(.42)
	var sp=sin(.19)
	var cp=cos(.19)
	# tools/people/provisions.py dispatch_page, expressed in column vectors.
	var grip=Basis(Vector3(st,-ct*cp,ct*sp),Vector3(0.,-sp,-cp),Vector3(ct,st*cp,-st*sp))
	var roll=Basis(Vector3.BACK,.616)
	var offset=Vector3(.081,.053,-.042)+roll*Vector3(.097,-.133,.0)
	clip=Transform3D(grip*roll,grip*offset)
	var key=F.new(713)
	for j in 24:
		var angle=TAU*j/24.
		var after=TAU*(j+1)/24.
		key.tube(Vector3(.011*cos(angle),.011*sin(angle)-.007,.0),Vector3(.011*cos(after),.011*sin(after)-.007,.0),.0022,F.STEEL,5,-1.,false)
	key.tube(Vector3(0.,-.005,.008),Vector3(0.,.0,-.002),.00217,F.STEEL,6)
	# The frayed cloth tag sits behind the heavy bow.
	key.block(-.012,-.052,.004,.026,.071,.002,RIBBON,Vector3(.0,.0,-.237))
	key.block(-.021,-.084,.004,.027,.009,.003,F.CREAM,Vector3(.0,.0,-.237))
	key.block(-.016,-.09,.004,.012,.008,.002,RIBBON,Vector3(.0,.0,-.237))
	key.block(-.027,-.093,.004,.011,.012,.002,RIBBON,Vector3(.0,.0,-.273))
	for j in 32:
		var angle=TAU*j/32.
		var after=TAU*(j+1)/32.
		var here=Vector3(.021*cos(angle),.019*sin(angle)-.036,-.003)
		var there=Vector3(.021*cos(after),.019*sin(after)-.036,-.003)
		key.tube(here,there,.00472,WORN if j%5==2 else METAL,8,-1.,false)
	for s in [-1.,1.]:
		key.tube(Vector3(.016*s,-.047,-.002),Vector3(.004*s,-.064,-.002),.00326,WORN,6)
	key.tube(Vector3(.0,-.052,-.002),Vector3(.0,-.146,-.002),.00596,METAL,12)
	for y in [-.057,-.064,-.101,-.11,-.14]:
		key.drum(.0,y,-.002,.0088,.0045,METAL,10)
	for y in [-.061,-.095,-.135]:key.drum(.0,y,-.002,.00646,.0026,GROOVE,10)
	key.block(.012,-.127,-.002,.019,.025,.007,F.BRASS)
	for j in 3:key.block(.021,-.116-.011*j,-.002,.012 if j!=1 else .006,.006,.008,METAL)
	mesh=key.finish()
	material_override=ink.duplicate()
	material_override.set_shader_parameter("snow",.0)
	material_override.set_shader_parameter("patina",.48)
	material_override.set_shader_parameter("old_town",true)
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func follow(body:Skeleton3D,seconds:float,gesture:float):
	var wrist=body.get_bone_global_pose(12)
	var mount=wrist*clip
	var angle=-.223+.131*gesture+.049*sin(seconds*4.41)+.069*gesture*sin(seconds*8.16)
	var hinge=Basis(Vector3.BACK,angle)
	transform=mount*Transform3D(hinge,pin)
