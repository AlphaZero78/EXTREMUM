extends "res://world/architecture/residential_roofs.gd"
## A whole apartment block is one mesh. The close pass is another single mesh,
## containing only shallow relief and street furniture, with the same origin.

## Block indices are in data/places.gd order. Keep the roof, smoke and
## icicles on the same dwelling when seen from either end of the street.
const STREETS={
	"west":[0,3,0,3,0,0,3,0],
	"old":[1,2,1,2,2,1,2,1],
	"east":[4,5,5,4,4,5,4,5]
}

static func residence_slot(district:String,index:int)->int:
	var row:Array=STREETS[district]
	return row[posmod(index,row.size())]

const HOUSES=[
	# Width, depth, floors, storey height, masonry, trim.
	[12.19,8.46,3,2.92,CINDER,SOOT],
	[12.68,9.26,3,2.91,SHELL,BLUEGRAY],
	[12.52,8.24,2,3.04,F.BRICK2,WALNUT],
	[12.48,9.35,4,2.86,SOOT,PALE],
	[12.67,8.61,3,2.94,BLUEGRAY,OYSTER],
	[12.54,9.23,4,2.86,F.PLASTER,NAVY],
	[11.37,8.51,4,2.86,CINDER,BLUEGRAY]
]

## Chimney dimensions are local to the eaves of each roof. The air vent
## origin is also used by the regular, non-baked particle simulation.
static func stack_spec(id:int)->Dictionary:
	var spec=HOUSES[id]
	var outlet=[
		[.0,.08,-.119,3.767],
		[.0,.07,2.611,1.492],
		[3.45,-.37,2.132,1.886],
		[.0,.07,.048,1.873],
		[3.482,-.37,1.318,1.756],
		[.0,.07,1.938,1.721],
		[3.114,-.046,.019,2.644]
	][id]
	var foot=.658+spec[2]*spec[3]+outlet[2]
	var height=outlet[3]
	return {"position":Vector3(outlet[0],foot+height+.428,outlet[1]),"foot":foot,"height":height}

func lamp_box(x:float,y:float,z:float,c:Color,scale:=1.)->void:
	var width=.244*scale
	if not fine:
		k.block(x,y,z,width,.39*scale,width,F.LAMP)
		k.block(x,y+.229*scale,z,width+.081,.068*scale,width+.081,c)
		k.block(x,y-.229*scale,z,width+.041,.065*scale,width+.041,c)
		k.drum(x,y+.294*scale,z,width*.675,.086*scale,c,4,width*.29)
	else:
		for ix in [-1.,1.]:
			for iz in [-1.,1.]:
				k.block(x+width*.5*ix,y,z+width*.5*iz,.023,.448*scale,.023,c)
		k.block(x,y,z,width+.032,.029,width+.032,BRONZE)

func rooms(x:float,w:float,d:float,rows:int,level:float,rise:float,outer:Color,trim:Color,bays:int,kind:int,front:=true) ->void:
	var z=d*.5
	var total=level+rows*rise
	k.push(Vector3(x,0,0))
	if not fine:
		k.block(0,level*.5-.054,0,w+.264,level+.109,d+.284,BASALT)
		k.block(0,level-.039,0,w+.325,.139,d+.335,grain(F.CONCRETE,.94))
		k.block(0,total*.5,0,w-.49,total+.04,d-.49,grain(outer,.38))
	var tower=kind==13
	for face in 4:
		k.push(Vector3.ZERO,face*PI*.5)
		var facade=face%2==0
		var span=w if facade else d
		var wall=z if facade else w*.5
		var count=bays if facade else (1 if kind==10 else 3)
		if tower and not facade:count=2
		var bw=span/count
		k.push(Vector3(0,0,wall))
		for j in rows:
			var bottom=level+rise*j
			var y=bottom+rise*.5
			for i in count:
				var cx=span*((i+.5)/count-.5)
				var central=i==floori(count*.5)
				var number=(face*119+j*181+i*17+variant)
				var brick=grain(outer,.969+posmod(number,5)*.011)
				var light=[1,0,2,4,3,1,4,2,0,3,0][posmod(number*5+face*6,11)]
				if j==0 and face==0 and central and front:
					var door_w=1.284 if kind<10 or kind==10 else 1.91
					var height=2.375 if rise<3.34 else 2.678
					if not fine:wall_cell(cx,y,bw,rise,cx,bottom+height*.5,door_w,height,brick)
					wood_door(cx,bottom,door_w,height,WALNUT if kind==10 else (WINE if kind in [3,12] else LAPIS),door_w>1.5)
					continue
				if kind==1 and face==0 and i==0:
					if not fine:panel(cx,y,0,bw,rise,brick)
					continue
				# Leave the school name panel and assembly portico uninterrupted.
				if face==0 and ((kind==12 and ((j==2 and absf(cx)<3.45) or (central and j==1))) or (kind==11 and central and j==1) or (kind==13 and central and j==1)):
					if not fine:panel(cx,y,0,bw,rise,brick)
					continue
				var window_w=minf(1.356,bw*.545) if facade else minf(1.15,bw*.38)
				var window_h=rise*.515
				var arch=0.
				if kind in [1,2,5] and j==0:arch=.219
				if kind==4 and j==rows-1:arch=.291
				if kind==2 and j==1 and facade:window_w=1.427
				if kind==10:
					window_w=1.427 if facade else 1.64
					window_h=1.786
					if face==0:light=3 if i==2 else 2
					if face==3:light=3
				if kind in [11,12,13,14]:
					window_w=minf(bw*.679,2.05)
					window_h=rise*(.59 if kind!=13 else .525)
					if kind==11 and j==0:arch=.355
					if kind==12 and j==0:arch=.327
					if kind==14 and j==1:arch=.479
					if face==0 and kind==12 and j==1:light=3 if i%2==1 else 4
				if kind in [4,5] and facade:
					window_w=bw*.678
					window_h=rise*.553
					if kind==5 and j==rows-1:arch=.21
				if kind==3 and central and facade:
					window_h=rise*.765
					window_w=1.5
					light=2
				var wy=y+.017 if j>0 else y+.056
				if not fine:wall_cell(cx,y,bw,rise,cx,wy,window_w,window_h,brick)
				var shutters_open=kind in [1,2,10] and (facade or kind==10)
				var sash=WALNUT if kind in [0,1,2,4,10] else F.IRON
				windowed(cx,wy,window_w,window_h,bw,brick,number,sash,light,arch,shutters_open)
			if not fine and j>0:
				k.block(0.,bottom-.068,.025,span+.074,.13,.112,grain(trim,.89))
				if kind in [0,3,11,12,13,14] and j==1:k.block(0.,bottom+.043,.041,span+.121,.102,.158,SHELL)
			if fine and j>0 and kind in [0,3,4,10,11,12]:
				k.block(0.,bottom-.138,.063,span+.071,.029,.064,grain(trim,1.29))
		if not fine:
			k.block(0,total-.22,.051,span+.149,.198,.234,trim)
			k.block(0,total-.357,.021,span+.089,.077,.143,SHELL)
		if fine:
			for i in range(ceili(span*.61)):
				var cx=span*((i+.5)/ceili(span*.61)-.5)
				k.block(cx,level*.5-.021,.147,.026,level-.128,.027,F.INK)
		if facade and kind!=10:
			for s in [-1,1]:drain(s*(span*.5-.39),total+.145,0,.416)
		k.pop()
		k.pop()
	for ix in [-1,1]:
		for iz in [-1,1]:corner_bond(ix*(w*.5-.074),iz*(d*.5-.074),total,trim)
	k.pop()

func roof_window(px:float,y:float,z:float,w:float,h:float,mat:Color) ->void:
	if not fine:
		k.block(px,y,z,w,h,.134,F.IRON)
		k.block(px,y,z+.062,w-.135,h-.1,.062,GLAZE)
		k.block(px,y,z+.104,.067,h,.066,mat)
	else:
		k.block(px,y+.055,z+.132,w,.05,.046,mat)

func fire_escape(w:float,d:float,rows:int,h:float)->void:
	k.push(Vector3(0.,.516,-d*.5),PI)
	var x=2.135
	for j in range(rows-1):
		var y=j*h
		var a=Vector3(-x,y,.61)
		var b=Vector3(x,y+h,.61)
		if j%2:
			a.x=x
			b.x=-x
		for side in [-1.,1.]:
			var lateral=Vector3(0,0,.476*side)
			if not fine:k.beam(a+lateral,b+lateral,.14,F.IRON)
			railing(a+lateral,b+lateral,.819,.628,F.CAST)
		if not fine:
			for k0 in 16:
				var p=a.lerp(b,(k0+.5)/16.)
				k.block(p.x,p.y+.01,p.z,.308,.086,1.0,TIN)
		balcony(signf(b.x)*2.702,y+h,0.,1.157,1.087)
	k.pop()

func bay_stair(px:float,z:float,w:float,levels:int,dy:float,col:Color) ->void:
	# Three-sided landing projects from the brickwork into its own roof tray.
	k.push(Vector3(px,.52,z))
	if not fine:
		k.block(0,0,.34,w+.099,.676,.866,BASALT)
	for j in levels:
		var y=dy*(j+.5)
		if not fine:
			k.block(0,y+.015,.29,w,dy+.01,.673,col)
			k.block(0,y-dy*.5,.344,w+.166,.124,.825,F.IRON)
			k.block(0,y+dy*.5-.16,.328,w+.116,.081,.785,PALE)
			k.block(0,y+.048,.631,w*.815,dy*.662,.078,SHADE)
		glasspane(0,y+.048,.678,w*.779,dy*.631,variant+j,2 if j%2 else 1,F.IRON)
		if fine:
			for s in [-1.,1.]:
				k.block(s*(w*.5-.036),y,.352,.114,dy,.735,BRONZE)
				k.block(s*(w*.5-.036),y,.72,.041,dy,.032,COPPER)
	if not fine:
		k.block(0.,levels*dy+.06,.417,w+.428,.218,1.185,F.IRON,Vector3(.216,0,0))
		k.block(0.,levels*dy-.041,.986,w+.45,.166,.149,BRONZE)
	k.pop()

func _draped_rug(x:float,y:float,z:float,width:float,drop:float,id:int)->void:
	# One household is airing a woven blanket. The warp crosses the
	# rail and hangs down both sides, with a heavier hem on the outside.
	var dye=[WINE,BLUEGRAY,LAPIS,GREEN][id%4]
	var edge=grain(SHELL,.847)
	var strip=[[.0,.066],[.06,.075],[.21,.096],[.71,.14],[.78,.139],[.83,.135],[.9,.13],[.94,.127],[1.,.126]]
	var prior=[]
	for j in 19:
		var u=j/18.
		var px=x+(u-.5)*width
		var length=drop*(.972+.045*u+.026*sin(10.*u))
		var wave=sin(u*TAU*4.2+id*.81)*.028+.011*cos(19.*u)
		var line=[Vector3(px,y-.269,z-.117+wave*.46),Vector3(px,y-.01,z-.073),Vector3(px,y+.051,z-.033)]
		for row in strip:
			var q=float(row[0])
			line.append(Vector3(px+.009*q*sin(13.*u),y+.044-length*q,z+float(row[1])+wave*q))
		if j>0:
			for idx in range(1,line.size()):
				var band=idx in [7,9] or j in [2,17]
				var paint=grain(edge if band else dye,.948+.042*cos(13.*u)+.016*(idx%2))
				quad(prior[idx-1],prior[idx],line[idx],line[idx-1],paint)
		if j%2==1:
			var end=line[-1]
			k.tube(end,end+Vector3(.008,-.061+.013*sin(j),.011),.008,edge,4,.004,false)
		prior=line
	for side in [-1.,1.]:
		k.block(x+side*width*.385,y+.056,z+.017,.039,.071,.194,OAK,Vector3(.053,0,.08*side))

func _coal_box(x:float,z:float,w:float)->void:
	# Split kindling below the sill, dry enough to light the first stove.
	k.push(Vector3(x,0,z))
	for sign_x in [-1.,1.]:
		k.block(sign_x*w*.446,.054,.0,.081,.205,.624,WALNUT)
		k.block(sign_x*w*.49,.408,0.,.074,.562,.629,grain(OAK,.821))
		for s in [-1.,1.]:k.block(sign_x*w*.441,.405,s*.334,.089,.602,.071,BRONZE)
	k.block(.0,.137,0.,w,.079,.646,CEDAR)
	for j in 4:
		for side in [-1.,1.]:
			k.block(.0,.214+j*.13,.304*side,w,.117,.045,grain(CEDAR,.79+.101*(j%3)))
		for sign_x in [-1.,1.]:disc(sign_x*w*.441,.21+j*.13,.375,.017,TIN,6)
	for i in 9:
		var a=i*2.399
		k.block(sin(a)*w*.343,.613+.084*sin(i*1.4),.17*cos(a),.25,.168,.226,F.COAL,Vector3(a,.33,i*.74))
	k.block(-.045,.409,.335,.331,.121,.028,SHELL)
	panel(-.074,.421,.352,.183,.028,WINE)
	k.pop()

func apartment(id:int)->void:
	var spec=HOUSES[id]
	var w=float(spec[0])
	var d=float(spec[1])
	var floors=int(spec[2])
	var floor_h=float(spec[3])
	var y=.52+floors*floor_h
	var z=d*.5
	var col=spec[4]
	var trim=spec[5]
	rooms(0,w,d,floors,.52,floor_h,col,trim,5,id)
	var eave=y+.138
	match id:
		0:miners_roof(w,d,eave)
		1:
			zinc_mansard(w,d,eave)
			oriel(-w*.4,z,.52,floors,floor_h)
		2:boarding_house(w,d,eave)
		3:shaft_terrace(w,d,eave)
		4:river_gallery(w,d,eave)
		5:barrel_loft(w,d,eave)
		6:bunkhouse(w,d,eave)
	stoop(0,z,.52,2.07,3.152,1.223,LAPIS if id%2 else PITCH)
	if not fine:
		k.block(-.851,2.151,z+.178,.171,.284,.169,F.LAMP)
		k.block(.985,1.8,z+.066,.453,.246,.084,LAPIS)
	else:
		for i in 3:panel(.879+i*.091,1.8,z+.113,.032,.143,SHELL)
		if id%2==0:postbox(-1.286,1.53,z+.04,WINE)
		else:postbox(-1.286,1.53,z+.04,LAPIS)
		for s in [-1,1]:
			k.block(s*.869,1.757,z+.991,.094,2.89,.092,F.CAST)
			k.block(s*.869,.758,z+.991,.174,.888,.166,BASALT)
			k.block(s*.869,2.773,z+.991,.144,.096,.168,BRONZE)
	if id in [0,4,6]:
		for j in range(1,floors):
			var x=w/5.*(1 if id==6 else -1.)
			balcony(x,.631+j*floor_h,z,2.28,.924,j%2==1)
			if id==6:balcony(-x,.631+j*floor_h,z,2.28,.924,j%2==1)
		if id==4:
			bay_stair(w*.2,z,w*.169,floors,floor_h,GREEN)
	if id in [1,2,5]:
		for j in range(1,floors):
			if id in [2,5]:
				balcony(0,.613+j*floor_h,z,w-.81,.951,id==5 and j%2)
			else:
				balcony(0,.591+j*floor_h,z,w*.231,1.034)
	if id==3:
		for x in [-1.,1.]:bay_stair(w*.213*x,z,2.067,floors,floor_h,F.BRICK2)
	if id in [0,3,4,5]:
		# Large stepped piers and coloured fascia remain visible on snowy
		# days, when eave colour alone cannot identify a housing block.
		for face in 2:
			k.push(Vector3.ZERO,face*PI)
			if not fine:
				var color=SOOT if id in [0,3] else NAVY
				for side in [-1.,1.]:
					var x=side*w*.298
					k.block(x,.5*y,z+.052,.211,y,.183,color)
					k.block(x,.652,z+.086,.35,1.333,.249,BASALT)
					for j in range(1,floors+1):
						k.block(x,.331+floor_h*j,z+.134,.325,.228,.211,ORANGE if id in [0,3] else PALE)
				if id in [4,5]:
					k.block(.0,y-.122,z+.22,w+.316,.34,.296,NAVY)
					k.block(.0,y-.312,z+.247,w+.27,.072,.25,PALE)
			k.pop()
	if fine:
		if id in [0,6]:_draped_rug(w*.2*(1 if id==6 else -1),.631+floor_h+1.016,z+.924,.834,.787,id)
		if id==1:_draped_rug(-.326,.591+floor_h+1.016,z+1.034,1.127,.791,1)
		if id in [2,5]:
			_draped_rug(-w*.251,.613+floor_h+1.016,z+.951,1.287,.699,id)
			_draped_rug(w*.143,.613+floor_h+1.016,z+.951,.76,.606,id+1)
		if id in [1,3,6]:_coal_box(2.37,z+.543,1.186)
		else:
			var x=2.163 if id%2 else -2.568
			coal_scuttle(x,z+.607)
			k.block(x,.041,z+.607,.628,.158,.605,F.STONE)
	var stack=stack_spec(id)
	chimney(stack.position.x,stack.position.z,stack.foot,stack.height,false,2)
	if id in [3,5]:
		fire_escape(w,d,floors,floor_h)
	if id%2==0:
		k.push(Vector3(0,0,-z),PI)
		if not fine:
			k.block(0.,.733,.341,2.3,1.49,.892,TIN)
			k.block(0.,1.517,.341,2.419,.081,.938,F.IRON)
		else:
			for j in 6:panel(0.,.857+j*.093,.793,1.96,.056,F.INK)
		k.pop()

func postbox(x:float,y:float,z:float,col:Color)->void:
	k.block(x,y,z+.084,.384,.475,.195,col)
	k.block(x,y+.246,z+.094,.447,.061,.269,PITCH,Vector3(.197,0,0))
	k.block(x,y+.107,z+.189,.302,.041,.021,SHADE)
	k.block(x,y+.136,z+.216,.32,.032,.109,RIM,Vector3(.26,0,0))
	panel(x,y-.052,z+.185,.185,.087,SHELL)
	panel(x,y-.052,z+.188,.146,.017,grain(WALNUT,1.22))
	outline(x,y-.08,z+.186,.339,.251,.017,.02,grain(col,1.2))
	disc(x+.119,y-.067,z+.194,.027,COPPER,7)
func split_logs(x:float,y:float,z:float,count:int)->void:
	# Log lengths and angular cross-sections differ. Two straps hold the pile.
	for row in 4:
		var n=count-(row%2)
		for j in n:
			var a=x+(j-(n-1)*.5)*.238
			var b=y+(.115+row*.215)
			var key=posmod(j+row*5,11)
			var edge=z+.014*key
			var color=grain(OAK,.88+key*.028)
			k.tube(Vector3(a,b,z-.51),Vector3(a,b,edge),.117,grain(WALNUT,.9+key*.051),7,.112,false)
			disc(a,b,edge+.001,.112,color,7)
			disc(a,b,edge+.004,.05,grain(color,.83),7)
			flash(a,b,edge+.006,.011,.136,grain(CEDAR,.72),key*.47)
	for s in [-1.,1.]:
		k.block(x+s*count*.122,y+.433,z-.193,.083,.863,.089,WALNUT)
		k.block(x+s*count*.122,y+.763,z-.193,.102,.091,.113,TIN)
	k.block(x,y+.929,z-.207,count*.246+.248,.083,.786,grain(F.ROOF,.78),Vector3(.1,0,0))
	k.block(x,y-.04,z-.193,count*.246+.176,.081,.694,CEDAR)
	for s in [-1.,1.]:
		k.block(x+s*count*.083,y-.139,z-.193,.152,.198,.682,WALNUT)
		k.beam(Vector3(x+s*count*.122,y+.583,z-.193),Vector3(x+s*count*.091,y+.894,z-.183),.074,CEDAR)

func coal_scuttle(x:float,z:float)->void:
	lathe(x,0,z,[[.021,.214],[.104,.221],[.111,.205],[.451,.274],[.465,.286],[.5,.285],[.5,.264],[.389,.221],[.389,0]],F.CAST,10)
	strap(x,.448,z-.087,.27,.37,.033,.039,BRONZE,8)
	for j in 5:
		var a=j*TAU/5.
		k.block(x+.142*cos(a),.437,z+.144*sin(a),.146,.139,.15,F.COAL,Vector3(a*.41,a,.221))
	k.block(x,.463,z,.173,.164,.178,F.COAL,Vector3(.14,.339,-.212))

func stool(x:float,z:float)->void:
	k.block(x,.51,z,1.169,.11,.466,grain(OAK,.88))
	for s in [-1,1]:
		k.block(x,.48,z+s*.233,1.21,.067,.036,WALNUT)
		for j in [-1,1]:
			k.block(x+s*.44,.252,z+j*.167,.081,.52,.09,WALNUT,Vector3(.168*j,0,-s*.154))
	k.block(x,.184,z,1.028,.082,.073,CEDAR)
	for s in [-1.,1.]:k.block(x+s*.452,.184,z,.076,.081,.421,WALNUT)
	k.block(x-.217,.678,z,.262,.258,.257,RIM)
	k.drum(x-.217,.83,z,.137,.056,BRONZE,8,.077)
	k.drum(x-.217,.907,z,.064,.131,TIN,8)
	k.drum(x-.217,.995,z,.073,.054,BRONZE,8)
	k.tube(Vector3(x-.101,.739,z),Vector3(x+.012,.786,z),.035,F.IRON,6)
	k.tube(Vector3(x+.012,.786,z),Vector3(x+.012,.632,z),.034,F.IRON,6)
	k.drum(x+.183,.637,z,.069,.145,PALE,10)
	k.drum(x+.183,.706,z,.079,.034,LAPIS,10)
	k.drum(x+.183,.725,z,.065,.011,WALNUT,10)

func key_ring(x:float,y:float,z:float)->void:
	# The brass door key recurs on the handover page at the end of the run.
	k.push(Vector3(x,y,z))
	plaque(0,0,0,.153,.243,.055,WALNUT,.009)
	box_rim(0,0,.056,.136,.223,.006,BRONZE)
	plaque(0,.036,.057,.083,.119,.018,BRONZE,.008)
	for side in [-1.,1.]:
		for h in [-.091,.093]:
			var s=Vector3(side*.051,h,.057)
			k.tube(s,s+Vector3.BACK*.006,.009,GOLD,12,.007)
			flash(s.x,h,.0633,.002,.011,WALNUT,.31+side*h*5.)
	# Hook meets the inner edge of the bow. A beveled oval, pierced bow,
	# turned shaft and notched wards cast separate highlights as the eye moves.
	var hinge=Vector3(0.,.038,.067)
	var prev=hinge
	for j in 9:
		var a=j*PI/16.
		var next=Vector3(0.,.038+.047*(1.-cos(a)),.136+.045*sin(a))
		k.tube(prev,next,.0106,BRONZE,12,-1.,false)
		prev=next
	k.drum(0,.088,.181,.013,.013,GOLD,14,.009)
	var z0=.144
	var cy=-.016
	strap(0,cy,z0-.009,.069,.076,.013,.016,BRONZE,42,0,TAU)
	ring_z(0,cy,z0+.007,.069,.076,z0+.01,.066,.073,GOLD,42)
	ring_z(0,cy,z0+.007,.056,.063,z0+.01,.059,.066,GOLD,42)
	ring_z(0,cy,z0+.01,.066,.073,z0+.01,.059,.066,COPPER,42)
	for side in [-1.,1.]:
		var px=side*.021
		strap(px,-.050,z0-.005,.018,.019,.005,.011,GOLD,20,0,TAU)
		k.beam(Vector3(px,-.066,z0),Vector3(0.,-.085,z0),.008,COPPER)
	k.drum(0.,-.188,z0,.012,.222,BRONZE,24)
	k.drum(0.,-.19,z0,.0124,.143,GOLD,24)
	for band in [[-.092,.022,.03],[-.112,.018,.005],[-.121,.016,.005],[-.226,.016,.006],[-.236,.019,.007],[-.297,.014,.011]]:
		k.drum(0.,band[0],z0,band[1],band[2],GOLD,24,band[1]*.88)
	k.block(-.024,-.266,z0,.035,.045,.014,BRONZE)
	for tooth in [[-.248,.030,.009],[-.261,.021,.008],[-.277,.03,.006],[-.285,.015,.008]]:
		k.block(-.041-tooth[1]*.5,tooth[0],z0,tooth[1],tooth[2],.014,GOLD)
	# The faded enamel tag repeats the three strokes on the door number.
	k.wire(Vector3(.042,-.062,.143),Vector3(.068,-.121,.147),.006,.003,WINE,6)
	strap(.067,-.129,.144,.009,.011,.003,.006,BRONZE,14,0,TAU)
	plaque(.067,-.168,.135,.055,.067,.014,BRONZE,.004)
	panel(.067,-.168,.150,.044,.056,LAPIS)
	for j in range(-1,2):panel(.067+j*.01,-.167,.151,.003,.022,PALE)
	k.pop()

func _boot_mat(w:float,h:float,z:float)->void:
	k.block(.0,h+.016,z,w,.041,.377,SHADE)
	for i in 9:
		k.block(w*(i*.103-.412),h+.047,z,w*.084,.027,.345,grain(ASH,.665+.058*(i%3)))
	for s in [-1.,1.]:k.block(.0,h+.048,z+.164*s,w*.994,.029,.026,BRONZE)

func _wool_mitts(x:float,y:float,z:float)->void:
	# Two different mittens are strung over the same brass wall hook.
	k.block(x,y,z,.228,.113,.101,CEDAR)
	for s in [-1.,1.]:
		var a=x+s*.068
		var lower=y-.156+.044*s
		var clr=WINE if s>0. else GREEN
		k.tube(Vector3(a,y,z+.015),Vector3(a,y+.023,z+.108),.017,BRONZE,7)
		k.wire(Vector3(a,y+.023,z+.108),Vector3(a,lower,z+.128),.016,.011,ASH,4)
		k.drum(a,lower-.041,z+.128,.055,.095,clr,8,.057)
		k.drum(a,lower-.036,z+.128,.057,.019,SHELL,8)
		k.tube(Vector3(a,lower-.082,z+.123),Vector3(a+.027*s,lower-.204,z+.12),.065,clr,9,.048)
		k.tube(Vector3(a+.027*s,lower-.194,z+.12),Vector3(a+.028*s,lower-.227,z+.12),.051,clr,9,.021)
		k.tube(Vector3(a,lower-.096,z+.119),Vector3(a+s*.082,lower-.153,z+.16),.03,clr,7,.02)

func glazed_porch()->void:
	# The cottage's timber lean-to shelters the split logs and the bench.
	for s in [-1.,1.]:
		var x=2.63*s
		var rot=Vector3(.257,.0,.0)
		if not fine:
			k.block(x,3.213,.673,2.494,.118,1.531,GLAZE,rot)
			k.block(x,3.017,1.414,2.636,.153,.169,CEDAR)
			k.block(x,3.401,.018,2.635,.177,.212,WALNUT)
			k.block(3.727*s,1.563,1.379,.147,2.976,.148,CEDAR)
			k.block(3.727*s,.282,1.379,.236,.549,.244,F.STONE)
			k.beam(Vector3(3.727*s,2.304,1.369),Vector3(3.131*s,2.969,1.369),.116,WALNUT)
			for j in range(-2,3):k.block(x+j*.627,3.258,.691,.073,.138,1.587,BRONZE,rot)
			for i in range(-3,4):
				k.block(x+i*.344,2.881,1.421,.198,.272-.041*(i%2),.108,grain(OAK,.92))
		else:
			k.block(x,3.118,1.448,2.648,.058,.151,TIN)
			k.block(x,3.289,.71,2.464,.051,.071,BRONZE,rot)
			for j in range(-3,4):disc(x+j*.344,2.878,1.48,.038,COPPER,8)
			for j in [1.36,3.72]:
				k.beam(Vector3(j*s,2.717,.079),Vector3(j*s,3.042,1.069),.071,COPPER)
			for j in [.612,2.497]:
				k.block(3.727*s,j,1.38,.174,.143,.182,BRONZE)

func warm_frame()->void:
	# Two banks of raised windows flank the stove on the rear roof.
	for s in [-1.,1.]:
		k.push(Vector3(1.947*s,4.198,-2.481),PI)
		if not fine:
			k.block(.0,.096,.0,2.468,.664,1.132,WALNUT)
			k.block(.0,.41,.594,2.349,.704,.071,DIM)
			k.block(.0,.103,.649,2.628,.161,.173,TIN)
			for i in range(4):
				var a=i*PI/8.
				var b=(i+1)*PI/8.
				var p=Vector3(.0,.706+.647*sin(a),-.491+1.171*cos(a))
				var q=Vector3(.0,.706+.647*sin(b),-.491+1.171*cos(b))
				var cross=Vector3.RIGHT*1.248
				quad(p-cross,p+cross,q+cross,q-cross,WICK if i==2 else GLAZE)
				k.beam(p-cross,p+cross,.077,GREEN)
				for j in range(-2,3):
					var off=cross*j*.5
					k.beam(p+off,q+off,.089 if j%2==0 else .054,WALNUT)
				for j in [-1.,1.]:
					var a0=p+cross*j
					var a1=q+cross*j
					quad(a0,a1,Vector3(a1.x,-.042,a1.z),Vector3(a0.x,-.042,a0.z),CEDAR)
			k.block(.0,.802,-.511,2.49,1.111,.146,SOOT)
			k.block(.0,1.358,-.509,2.657,.086,.194,BRONZE)
		else:
			for i in range(-2,3):k.block(i*.614,.621,.659,.05,.766,.051,BRONZE)
			for i in range(3):
				k.block((i-1)*.764,.091,.745,.122,.056,.116,COPPER)
		k.pop()

func cottage()->void:
	var w=8.45
	var d=6.52
	var z=d*.5
	var y=3.697
	rooms(0,w,d,1,.462,3.117,SOOT,SHELL,3,10)
	roof(w,d,y,1.688,0.,OXIDE,SOOT,.429,.471)
	warm_frame()
	for s in [-1,1]:
		dormer(s*2.267,4.053,2.339,1.752,1.31,2.122,VERDIGRIS,WALNUT,2,1 if s==-1 else 3)
	chimney(0,-1.,4.319,.886,false,1)
	flue(2.82,-1.631,4.432,1.063,.123,PITCH)
	# The wood entry porch has a low gable with an exposed truss.
	k.push(Vector3(0,0,z))
	steps(2.267,0.,.462,1.6,3,true)
	glazed_porch()
	for s in [-1.,1.]:
		var x=1.048*s
		if not fine:
			k.block(x,1.66,1.067,.142,2.852,.166,grain(CEDAR,.766))
			k.block(x,.541,1.067,.223,.688,.23,BASALT)
			k.block(x,.899,1.067,.251,.093,.27,SHELL)
			k.block(x,2.836,1.067,.239,.117,.235,WALNUT)
			k.beam(Vector3(x,2.183,1.078),Vector3(x*.43,2.819,1.078),.124,CEDAR)
			k.beam(Vector3(x,2.204,1.078),Vector3(x,2.86,.382),.104,CEDAR)
			k.block(x,2.905,.684,.16,.164,1.437,CEDAR)
		else:
			for h in [.972,1.904,2.68]:
				k.block(x,h,1.067,.163,.083,.18,BRONZE)
				bolts(x-.037,h,1.162,.075,0,2,.017,GOLD)
			k.block(x,1.81,1.153,.077,1.606,.03,grain(OAK,.728))
		drain(s*3.892,y,.041,.401)
	k.push(Vector3(0,0,.673),PI*.5)
	roof(1.35,2.458,3.044,.605,0.,PITCH,WALNUT,.179,.468)
	k.pop()
	if not fine:
		k.block(0.,2.919,1.099,2.54,.166,.189,CEDAR)
		k.block(0.,2.893,1.231,.567,.29,.113,LAPIS)
		k.block(.894,2.306,1.198,.399,.052,.057,F.IRON)
		k.block(.811,2.223,1.278,.049,.186,.052,F.IRON)
	else:
		# Small enamel number plate with the old key still on its hook.
		box_rim(0,2.892,1.291,.538,.259,.02,PALE)
		for dx in [-.124,.0,.124]:
			panel(dx,2.898,1.297,.029,.138,PALE)
			flash(dx-.024,2.948,1.298,.021,.079,PALE,-.782)
			panel(dx,2.822,1.298,.084,.019,PALE)
		key_ring(-1.041,1.611,1.159)
		postbox(-1.269,1.23,.051,GREEN)
		plaque(-1.432,1.669,.132,.37,.271,.028,SHELL,.013)
		k.block(-1.432,1.742,.167,.295,.049,.026,BRONZE)
		for j in 3:panel(-1.443,1.675-.043*j,.162,.232-.022*j,.01,F.INK)
		for j in range(8):
			var cx=(j-3.5)*.243
			k.block(cx,3.049+.122*(1.-absf(cx)),1.366,.026,.298*(1.-absf(cx)*.818),.032,grain(OAK,.873))
		k.block(0.,2.981,1.363,2.224,.06,.041,grain(OAK,.843))
		k.block(0.,3.272,1.368,.063,.511,.053,grain(OAK,.881))
		for s in [-1.,1.]:
			k.beam(Vector3(0.,3.431,1.384),Vector3(.913*s,2.972,1.384),.068,grain(OAK,.88))
		# Clockwise drain run and the hand-turned log ends under the window.
		split_logs(-2.717,.116,.793,6)
		_boot_mat(1.094,.462,.286)
		_wool_mitts(1.345,1.715,.118)
		coal_scuttle(-1.638,1.206)
		stool(2.683,.556)
		k.block(3.832,.993,.455,.061,1.86,.056,CEDAR,Vector3(-.226,0,.161))
		k.block(3.962,.258,.633,.301,.353,.05,RIM,Vector3(-.226,0,.161))
		k.block(3.68,1.91,.246,.277,.057,.067,OAK)
	lamp_box(.811,1.962,1.282,F.INK,.79)
	k.pop()
	for s in [-1,1]:
		# Timber gables and round attic vents on both sides of the cottage.
		k.push(Vector3(s*w*.5,0,0),s*PI*.5)
		if not fine:
			k.block(0,3.519,.147,6.72,.187,.274,WALNUT)
			k.block(0,4.346,.112,.14,1.764,.199,CEDAR)
			for n in [-1.,1.]:
				k.beam(Vector3(n*2.19,3.59,.118),Vector3(0.,5.026,.118),.13,CEDAR)
		else:
			for j in range(-8,9):
				var x=j*.362
				var size=maxf(.016,1.419-absf(x)*.449)
				k.block(x,3.613+size*.5,.042,.033,size,.065,WALNUT)
			disc(0.,4.366,.228,.419,SHADE,16)
			strap(0.,4.366,.204,.435,.435,.074,.102,BRONZE,16,0,TAU)
			for j in range(-2,3):panel(0,4.366+j*.119,.274,.718-.065*absf(j),.047,grain(OAK,.7))
		k.pop()
