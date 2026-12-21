extends "res://camp/frostwork.gd"
## Floating shelves are anchored at the natural shoreline, below all three
## decks. The settlement's two usable crossings remain clear at every zoom.
const WET=Color(.201,.238,.253,1.)
const FLOE=Color(.598,.717,.762,.12)
const HAZEL=Color(.381,.298,.214,.77)
const QUARTZ=Color(.43,.483,.497,.97)

func location(z:float,side:float,offset:float)->Vector3:
	var x=Valley.stream(z)+side*(Valley.width(z)+offset)
	return Vector3(x,Valley.surface(x,z),z)

func free_of_bridge(z:float,pad:=0.)->bool:
	return absf(z)>4.51+pad and absf(z-39.)>3.65+pad and absf(z+56.5)>5.251+pad

func schist(at:Vector3,radius:Vector3,heading:float,basalt:Color,crust:=true,segments:=7):
	push(at,heading)
	var lower=[]
	var upper=[]
	var crown=Vector3(radius.x*rng.randf_range(-.214,.343),radius.y,radius.z*rng.randf_range(-.364,.243))
	var tilt=rng.randf_range(-.371,.412)
	for j in segments:
		var a=TAU*(j+rng.randf_range(-.173,.179))/segments
		var pt=Vector3(radius.x*cos(a),.0,radius.z*sin(a))*rng.randf_range(.713,1.21)
		lower.append(frame*(pt-Vector3.UP*radius.y*.341))
		upper.append(frame*(pt*rng.randf_range(.576,.967)+Vector3.UP*radius.y*(rng.randf_range(.442,.79)+cos(a)*tilt*.32)))
	for j in segments:
		var k=(j+1)%segments
		var tone=tint(basalt,.788,1.183)
		quad(lower[j],upper[j],upper[k],lower[k],tone)
		tri(upper[k],frame*crown,upper[j],tone,((upper[j]-frame*crown).cross(upper[k]-frame*crown)).normalized()*-1.)
	if crust:drift(Vector3(crown.x*.54,crown.y*.772,crown.z*.72),radius.x*.829,radius.z*.793,radius.y*.343,.11,8,2)
	pop()

func broken_ice(at:Vector3,len1:float,wid:float,yaw:float,thick:float):
	push(at,yaw)
	var pieces=6+rng.randi_range(0,3)
	var left=[]
	var rise=rng.randf_range(-.16,.241)
	var turn=rng.randf_range(-.21,.18)
	for j in pieces:
		var h=(j+rng.randf_range(-.169,.186))*TAU/pieces
		var point=Vector3(len1*sin(h),.0,wid*cos(h))*rng.randf_range(.677,1.121)
		point.y=thick*(1.+rise*sin(h)+turn*cos(h))
		left.append(frame*point)
	var center=frame*Vector3(.0,thick*1.11,.0)
	var tone=tint(FLOE,.84,.974)
	for j in pieces:
		var p=left[j]
		var q=left[(j+1)%pieces]
		tri(p,q,center,tone)
		quad(q,p,p-Vector3.UP*(thick+.16),q-Vector3.UP*(thick+.16),ICE_EDGE)
	if len1>.521 and thick>.08:drift(Vector3(.0,thick*.827,.0),len1*.742,wid*.674,.092,.0,9,2)
	pop()

func reeds(pt:Vector3,count:int):
	for i in count:
		var root=pt+Vector3(rng.randfn(.0,.34),-.115,rng.randfn(.0,.561))
		var up=rng.randf_range(.296,1.367)
		var bent=Vector3(-rng.randf_range(.196,.602),up,rng.randf_range(-.213,.191))
		var tip=root+bent
		var width=Vector3(.024,.0,.011)
		tri(root-width,root+width,tip,tint(HAZEL))
		tri(root-Vector3(.0,.0,.019),root+Vector3(.0,.0,.019),tip,tint(ASHWOOD))
		if i%4==1:beam(root+bent*.731,tip,.039,WOOD)
		if i%3==1:tri(root+bent*.131,root+bent*.443,tip+Vector3(-.421,-.21,.221),ASHWOOD)

func floodwood(pt:Vector3,direction:float,span:float):
	push(pt,direction)
	tube(Vector3(-span,.0,.0),Vector3(span*.761,.491,.127),.196,HAZEL,8,.094)
	tube(Vector3(-span-.047,.0,.0),Vector3(-span+.009,.01,.0),.171,OAK,8)
	for j in range(6):
		var p=Vector3(.13*span*j,.297+.039*j,.071)
		var q=p+Vector3(rng.randf_range(.27,.83),rng.randf_range(.071,.791),rng.randf_range(-.661,.71))
		tube(p,q,.061,WOOD,5,.012,false)
		beam(p.lerp(q,.77),q+Vector3(.12,.06,.174),.021,WOOD)
	pop()

func old_wharf(z:float,side:float):
	var p=location(z,side,1.97)
	p.y=-.419
	push(p,0. if side>0. else PI)
	for i in 5:
		var x=-i*1.463
		for s in [-1.,1.]:
			var top=rng.randf_range(-.21,.723)
			drum(x,(top-2.64)*.5,1.371*s,.177,top+2.64,WOOD,8,.139)
			drum(x,top-.074,1.371*s,.163,.101,CAST,8)
			drift(Vector3(x,top+.002,1.371*s),.193,.193,.083,.0,6,2)
			if i<4:beam(Vector3(x,-.211,s*1.27),Vector3(x-1.49,-.237-i*.061,s*1.27),.227,HAZEL)
		if i==4:continue
		for j in range(5):
			if (i==2 and j==3) or (i==3 and j<2):continue
			var y=-.063*i
			block(x-.292*j,y,.0,.272,.142,2.571,tint(ASHWOOD),Vector3(.031*sin(i+j),.011,.027))
	wire(Vector3(-1.491,.127,1.371),Vector3(-2.92,-.19,1.369),.321,.048,INK)
	for j in range(4):ring(Vector3(-1.242,.0,.86),.337+j*.029,.139+.027*j,.041,WOOD,11)
	drift(Vector3(-1.393,-.058,-.79),1.19,.502,.259,.087)
	# The boat grounded on the cracked ice below the loading steps.
	push(Vector3(-3.012,-.642,-2.681),.131)
	frame.basis*=Basis(Vector3.RIGHT,-.194)
	for i in range(11):
		var x=-2.44+.466*i
		var w=.781-.084*x*x
		for s in [-1.,1.]:
			block(x,.372,w*s,.482,.738,.077,tint(BLUE),Vector3(-s*.236,-s*x*.164,.0))
			block(x,.742,(w+.093)*s,.481,.099,.119,tint(OAK),Vector3(.0,-x*.16*s,.0))
		block(x,.163,.0,.48,.11,w*1.97,tint(ASHWOOD))
		if i in [2,5,8]:block(x,.631,.0,.248,.101,w*1.991,WOOD)
	drift(Vector3(-.742,.279,.0),1.363,.761,.44,.0)
	pop()
	pop()

func embankment(side:float,z0:float,z1:float):
	var z=z0
	while z<z1:
		var open=free_of_bridge(z,1.491)
		var lobes=.5+.5*sin(z*.281+side*1.42)
		var measure=location(z,side,rng.randf_range(.67,2.041))
		measure.y=-1.09
		var thickness=rng.randf_range(.122,.231)
		broken_ice(measure,.63+lobes*1.41,rng.randf_range(1.114,2.763),rng.randf_range(-.191,.207),thickness)
		if rng.randf()<.73:
			var p=location(z,side,rng.randf_range(-.438,1.217))
			p.y=-1.078
			broken_ice(p,rng.randf_range(.23,1.324),rng.randf_range(.579,1.639),rng.randf_range(-.871,.761),rng.randf_range(.046,.21))
		if open:
			for i in rng.randi_range(1,4):
				var p=location(z+.872*i,side,rng.randf_range(.069,2.55))
				p.y=maxf(-1.218,p.y-.327)
				var size=rng.randf_range(.379,1.147)
				schist(p,Vector3(size*.819,.45+size*.73,size*1.14),rng.randf()*3.,WET if i%3 else QUARTZ,i%3!=0)
			if rng.randf()<.68:
				var q=location(z,side,2.586)
				drift(q-Vector3.UP*.13,.827,rng.randf_range(1.32,3.24),rng.randf_range(.439,.887),side*.264)
			if rng.randf()<.64:
				var a=location(z,side,2.26)
				reeds(a,14)
			if rng.randf()<.147:
				var b=location(z,side,1.758)
				b.y=-.984
				floodwood(b,rng.randf_range(-.519,.813),rng.randf_range(1.,2.27))
		z+=rng.randf_range(1.597,3.126)
	for j in range(26):
		var item=location(rng.randf_range(z0,z1),side,rng.randf_range(-3.14,.931))
		item.y=-1.074
		broken_ice(item,rng.randf_range(.122,.481),rng.randf_range(.122,.779),rng.randf()*PI,rng.randf_range(.056,.138))
