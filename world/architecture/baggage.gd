extends RefCounted
const F=preload("res://world/forge.gd")
const LEATHER=Color(.224,.125,.077,.77)
const WELT=Color(.306,.218,.145,.9)
const PLATE=Color(.782,.635,.432,.90)
const RIVET=Color(.641,.564,.428,.91)
const THREAD=Color(.668,.553,.406,.35)
const TICKET=Color(.896,.814,.656,.35)
const PINE=Color(.196,.261,.247,.35)
var k=F.new(831)

func install(town):
	var root=MeshInstance3D.new()
	town.buildings.north.add_child(root)
	root.name="StorageCounter"
	root.visibility_range_end=40.
	root.visibility_range_end_margin=5.
	root.material_override=town.mat.north
	root.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	attach(root,Vector3(9.584,1.005,3.164),.295,.949,.621,.442,"林梅    林岚","西口街     001",true)
	attach(root,Vector3(9.584,1.005,3.164)+Basis(Vector3.UP,.295)*Vector3(.207,.632,.0),.295,.581,.349,.312,"林岚","西口街     001",false)
	attach(root,Vector3(10.38,1.005,2.85),-.18,.36,.695,.631,"罗明青","泵站宿舍",false)
	root.mesh=k.finish()
	return root

func attach(root,p:Vector3,yaw:float,w:float,h:float,d:float,who:String,address:String,lower:bool):
	k.push(p,yaw)
	var edge=d*.5
	for side in [-1.,1.]:
		var x=side*.337*w
		for outside in [-1.,1.]:
			var st=x+.016*outside
			k.beam(Vector3(x+.022*outside,.016,edge+.024),Vector3(x+.022*outside,h+.011,edge+.024),.0032,WELT)
			for i in 31:
				var y=(i+.5)*h/31.
				k.beam(Vector3(st,y,edge+.0241),Vector3(st,y+.0062,edge+.0241),.00183,THREAD)
		for level in [h*.081,h*.915]:
			k.block(side*(w*.5-.048),level,edge+.025,.089,.038,.016,WELT)
			for col in [-1.,1.]:
				var at=Vector3(side*(w*.5-.05)+col*.032,level,edge+.034)
				k.tube(at,at+Vector3(0,.0,.003),.0049,RIVET,9)
		k.block(x,h*.83,edge+.048,.071,.074,.012,PLATE)
		k.block(x,h*.829,edge+.055,.048,.044,.006,F.INK)
		k.block(x,h*.82,edge+.061,.016,.057,.009,PLATE)
		k.block(x,h*.77,edge+.042,.031,.03,.012,LEATHER)
		for dx in [-.025,.025]:
			var head=Vector3(x+dx,h*.855,edge+.054)
			k.tube(head,head+Vector3(.0,.0,.004),.004,RIVET,9)
		for i in 3:
			var y=h*.55+.032*i
			k.tube(Vector3(x,y,edge+.024),Vector3(x,y,edge+.027),.004,F.INK,8)
	for y in [.029,h*.79,h*.975]:
		var origin=Vector3(-w*.5,y,edge+.014)
		k.beam(origin,origin+Vector3(w,.0,.0),.007,WELT)
	var label_w=minf(w*.55,.272) if lower else maxf(.141,w*.341)
	var center=Vector3(.052*w,h*.536,edge+.049)
	k.beam(Vector3(0.,h*.818,edge+.036),center+Vector3(-.08*label_w,.16*label_w,.0),.0039,THREAD)
	k.push(center)
	k.frame.basis=k.frame.basis*Basis(Vector3.BACK,-.124)
	k.block(.0,.0,.0,label_w,.49*label_w,.003,TICKET)
	for side in [-1.,1.]:
		k.block(.0,side*label_w*.194,.0017,label_w*.921,.002,.0009,LEATHER)
	k.pop()
	var plate=Label3D.new()
	plate.font=root.get_parent().get_parent().sign_font
	plate.text=who+"\n"+address
	plate.font_size=47
	plate.line_spacing=1.
	plate.pixel_size=label_w*.00249
	plate.modulate=Color("4b3026")
	plate.position=p+Basis(Vector3.UP,yaw)*(center+Vector3(.0,.0,.0028))
	plate.basis=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,-.124)
	plate.shaded=true
	plate.outline_size=0
	plate.double_sided=false
	plate.visibility_range_end=12.
	plate.visibility_range_end_margin=2.
	plate.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(plate)
	k.pop()
