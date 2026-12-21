extends "res://world/industrial/structures.gd"
## Building-specific pieces for the six municipal works. Directional axes
## follow the existing industrial kit. Dimensions are in metres.
const CLAY=Color(.626,.276,.16,.50)
const OXBLOOD=Color(.526,.124,.084,.35)
const MARIGOLD=Color(.931,.583,.152,.35)
const WASH=Color(.779,.736,.585,1.)
const AZURE=Color(.152,.429,.573,.35)
const COBALT=Color(.086,.204,.354,.35)
const PEACOCK=Color(.072,.324,.452,.35)
const COLD_GLASS=Color(.289,.481,.63,.26)
const LIMESTONE=Color(.753,.74,.653,1.)
const VITREOUS=Color(.78,.846,.846,.35)
const BRONZE=Color(.59,.324,.142,.56)
const BEDROCK=Color(.187,.184,.176,.90)

func roof_clear(start:int) -> void:
	# Warm pipes, vents and the inside of the observatory slot are not
	# collection surfaces for snow. Leave the rest of the roof exposed.
	k.moving_range(start,216.,0.)

func collar(center:Vector3,u:Vector3,v:Vector3,r:float,inside:float,depth:float,paint:Color,count:=16) -> void:
	# Annular casting with both lips and a genuine hollow bore.
	var offset=u.cross(v)*depth*.5
	var before=u
	for j in range(1,count+1):
		var angle=TAU*j/count
		var after=u*cos(angle)+v*sin(angle)
		var od0=center+before*r
		var od1=center+after*r
		var id0=center+before*inside
		var id1=center+after*inside
		face(od0-offset,od1-offset,od1+offset,od0+offset,paint)
		face(id0+offset,id1+offset,id1-offset,id0-offset,paint)
		face(id0+offset,od0+offset,od1+offset,id1+offset,paint)
		face(id1-offset,od1-offset,od0-offset,id0-offset,paint)
		before=after

func warehouse_arc(at:Vector3,wide:float,height:float,crown:float,fine:bool,lit:bool) -> void:
	# Masonry head with an inset semicircular iron sash. The pale cut
	# stones and the spindle of the fanlight survive the city LOD.
	var outer=wide*.5
	var brick=.221
	var r=outer-brick
	var r2=crown-brick
	var c=at+Y*height
	var light=WARM if lit else GLASS
	if not fine:
		k.box(at+Y*(height*.5)+Z*.076,Vector3(wide,height,.152),BASALT)
		k.box(at+Y*(height*.506)+Z*.163,Vector3(r*2.,height,.06),light)
		k.box(at+Z*.146,Vector3(wide+.292,.175,.422),WASH)
		k.box(c+Z*.201,Vector3(wide-.094,.147,.168),IRON)
		k.box(at+Y*(height*.5)+Z*.208,Vector3(.071,height,.122),IRON)
		if height>1.32:k.box(at+Y*(height*.55)+Z*.207,Vector3(2.*r,.084,.124),IRON)
		for side in SIDES:
			k.box(at+X*side*(outer-.11)+Y*(height*.5)+Z*.122,Vector3(.237,height,.237),TRIM)
			k.box(c+X*side*(outer-.11)+Z*.157,Vector3(.32,.194,.346),COPING)
		for j in 10:
			var a=PI*j/10.
			var b=PI*(j+1)/10.
			var pa=X*cos(a)
			var qa=Y*sin(a)
			var pb=X*cos(b)
			var qb=Y*sin(b)
			var i0=c+pa*r+qa*r2
			var i1=c+pb*r+qb*r2
			var o0=c+pa*outer+qa*crown
			var o1=c+pb*outer+qb*crown
			triangle(c+Z*.185,i0+Z*.185,i1+Z*.185,light,Z)
			face(i0+Z*.254,o0+Z*.254,o1+Z*.254,i1+Z*.254,CLAY if j%2==0 else TRIM,Z)
			face(o0,o0+Z*.254,o1+Z*.254,o1,TRIM,(pa+qa).normalized())
			face(i0,i1,i1+Z*.254,i0+Z*.254,BASALT,-(pa+qa).normalized())
		k.box(c+Y*(crown-.101)+Z*.182,Vector3(.244,.356,.294),COPING)
	else:
		for side in SIDES:
			var x=side*r*.5
			k.box(at+X*x+Y*height*.5+Z*.204,Vector3(.037,height,.074),TIN)
			k.box(at+X*side*(outer-.1)+Z*.267+Y*.172,Vector3(.23,.31,.166),COPING)
		for row in int(height/.94):
			k.box(at+Y*(row+1)*.849+Z*.211,Vector3(r*2.,.039,.075),IRON)
		for j in range(1,6):
			var ray=X*cos(PI*j/6.)*r+Y*sin(PI*j/6.)*r2
			line(c+Z*.216,c+ray+Z*.216,.049,BASALT)
		for j in range(1,10):
			var a=PI*j/10.
			line(c+X*cos(a)*r+Y*sin(a)*r2+Z*.267,c+X*cos(a)*outer+Y*sin(a)*crown+Z*.267,.024,COPING)

func sash(at:Vector3,wide:float,height:float,panes:int,fine:bool,paint:Color,light:Color) -> void:
	if not fine:
		k.box(at+Z*.049,Vector3(wide+.128,height+.155,.119),BASALT)
		k.box(at+Z*.118,Vector3(wide,height,.042),light)
		for side in SIDES:
			k.box(at+Y*(side*height*.497)+Z*.158,Vector3(wide+.185,.094,.232),paint)
			k.box(at+X*(side*wide*.497)+Z*.152,Vector3(.083,height,.142),paint)
		for j in range(1,panes):
			k.box(at+X*(wide*(float(j)/panes-.5))+Z*.155,Vector3(.073,height,.092),paint)
	else:
		var runs=ceili(height/.76)
		for j in range(1,runs):
			k.box(at+Y*(height*(float(j)/runs-.5))+Z*.168,Vector3(wide,.041,.067),TIN)
		for j in panes:
			k.box(at+X*(wide*((j+.5)/panes-.5))+Z*.155,Vector3(.032,height,.039),STEEL)
		for side in SIDES:
			var end=at+X*side*(wide*.5-.14)+Z*.283
			for s in SIDES:disc(end+Y*s*height*.495,Z,.032,.043,NICKEL,6)

func drum_glazing(center:Vector3,r:float,h:float,count:int,fine:bool) -> void:
	for j in count:
		var a=TAU*j/count
		var b=TAU*(j+1)/count
		var ray=X*cos(a)+Z*sin(a)
		var near=center+ray*r
		var far=center+(X*cos(b)+Z*sin(b))*r
		var down=Y*h*.5
		if not fine:
			face(near-down,near+down,far+down,far-down,WARM if j%4 in [0,1] else COLD_GLASS)
			line(near-down,near+down,.117,IRON)
		else:
			line(near+ray*.027,far+ray*.027,.044,BRIGHT)
			var mid=near.lerp(far,.5)
			line(mid-down,mid+down,.052,STEEL)

func rim_with_spokes(c:Vector3,r:float,depth:float,count:int,mat:Color,fine:bool) -> void:
	# Wheel in the XY plane. Both sides are visible in an orbit view.
	if not fine:
		collar(c,X,Y,r,.784*r,depth,mat,24)
		disc(c,Z,.238*r,1.47*depth,IRON,14)
		for j in range(count):
			var ray=X*cos(j*TAU/count)+Y*sin(j*TAU/count)
			line(c+ray*r*.19,c+ray*r*.832,.091*r,mat,depth*.66)
		for side in SIDES:
			disc(c+Z*(side*depth*.71),Z,r*.158,.15,STEEL,12)
	else:
		for side in SIDES:
			var face_c=c+Z*side*(depth*.5+.023)
			annulus(face_c,X*side,Y,r*.973,r*.924,BRIGHT,24)
			bolts(face_c,X*side,Y,r*.853,.023*r,NICKEL,count*2)
			var hub=c+Z*side*(depth*.74+.085)
			disc(hub,Z,.101*r,.059,BRASS,10)
			bolts(hub+Z*.034*side,X*side,Y,.123*r,.013*r,BRIGHT,count)
func return_elbow(o:Vector3,radius:float,begin:Vector3,end:Vector3,wall:float,paint:Color) -> void:
	# Sweep a quarter turn in a single plane. Rectangular pipe ends would
	# otherwise leave open seams where the returns meet the vault.
	var last=begin
	var axis=begin.cross(end)
	for j in range(1,5):
		var theta=PI*j/8.
		var next=begin*cos(theta)+end*sin(theta)
		var p=o+last*radius
		var q=o+next*radius
		var u=last
		var v=next
		for i in range(1,11):
			var a=TAU*i/10.
			var ux=last*cos(a)+axis*sin(a)
			var vx=next*cos(a)+axis*sin(a)
			var normal=(u+ux+v+vx).normalized()
			face(p+u*wall,p+ux*wall,q+vx*wall,q+v*wall,paint,normal)
			u=ux
			v=vx
		last=next

func utility_beacon(pos:Vector3,paint:Color,fine:bool) -> void:
	# Caged glass warning lamp with a cast foot and cap.
	if not fine:
		disc(pos+Y*.034,Y,.236,.158,BASALT,10)
		disc(pos+Y*.211,Y,.161,.267,paint,10)
		disc(pos+Y*.382,Y,.181,.085,IRON,10)
	else:
		for j in 4:
			var p=pos+X*.166*cos(j*PI*.5)+Z*.166*sin(j*PI*.5)
			line(p+Y*.086,p+Y*.36,.021,STEEL)
