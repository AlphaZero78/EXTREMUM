extends "res://world/industrial/structures.gd"
## Details shared by the outlying station and the new industrial lots.
## The municipal structures use an 11 x 9 m inner area. Steps, ladders
## and loading aprons fit inside the 12.4 x 10.5 m road reservation.
const TAR=Color(.205,.171,.128,.77)
const OAK=Color(.593,.391,.241,.77)
const PINE=Color(.789,.601,.368,.77)
const OLIVE=Color(.358,.419,.29,.35)
const WALNUT=Color(.295,.197,.142,.77)
const SAFFRON=Color(.946,.609,.161,.35)
const GRAIN=Color(.871,.684,.354,.77)
const BURLAP=Color(.763,.639,.479,.79)
const SILVER=Color(.683,.702,.691,.95)
const CLARET=Color(.539,.138,.086,.35)
const MIDNIGHT=Color(.131,.188,.259,.35)
const BLUE_GREY=Color(.349,.514,.58,.35)
const LAPIS=Color(.133,.321,.464,.35)
const COOL_GLASS=Color(.327,.557,.595,.26)
const SKY_GLASS=Color(.398,.635,.662,.30)
const IRON_GREY=Color(.25,.289,.318,.4)
const LIGHT_FIBRE=Color(.883,.824,.699,1.)
const CERAMIC=Color(.872,.861,.737,.35)
const ASH=Color(.393,.383,.358,.85)

func hardstand(fine:bool):
	if not fine:
		block(0,.09,0,12.41,.436,10.44,CONCRETE)
		block(0,.281,0,12.22,.086,10.28,ASH)
		for s in SIDES:
			block(0,.286,5.124*s,12.33,.123,.163,COPING)
			block(6.117*s,.287,0,.162,.126,10.109,COPING)
	else:
		for s in SIDES:
			for i in 10:
				block((i-4.5)*1.249,.291,5.211*s,.031,.118,.03,IRON)
				block(6.207*s,.293,(i-4.5)*1.062,.026,.118,.04,IRON)

func band_y(at:Vector3,r:float,h:float,paint:Color,n:=16):
	tube(at-Y*(h*.5),at+Y*(h*.5),r,paint,n,-1.,false)

func ring_guard(c:Vector3,r:float,level:float,colour:Color,count:=16,from:=.0,to:=TAU):
	for height in [level*.475,level]:
		arc(c+Y*height,X,Z,r,.055,colour,count,from,to)
	for j in (count if is_equal_approx(to-from,TAU) else count+1):
		var a=lerpf(from,to,float(j)/count)
		var p=c+(X*cos(a)+Z*sin(a))*r
		line(p,p+Y*level,.057,colour)

func belt_drive(c:Vector3,u:Vector3,v:Vector3,r:float,metal:Color,paint:Color,fine:bool,n:=9):
	var axis=u.cross(v)
	if not fine:
		var width=r*.121
		for t in SIDES:
			annulus(c+axis*(width*.5*t),u*t,v,r,r*.833,metal,24)
		tube(c-axis*width*.5,c+axis*width*.5,r,paint,24,-1.,false)
		tube(c-axis*width*.5,c+axis*width*.5,r*.833,metal,24,-1.,false)
		for i in n:
			var a=TAU*i/n
			var ray=u*cos(a)+v*sin(a)
			line(c+ray*r*.1,c+ray*r*.884,r*.082,paint)
		disc(c,axis,r*.216,width*1.66,metal,12)
		disc(c,axis,r*.123,width*2.21,paint,12)
	else:
		for s in SIDES:
			annulus(c+axis*s*r*.065,u*s,v,r*.92,r*.89,paint,24)
			bolts(c+axis*s*r*.107,u*s,v,r*.167,.026*r,BRASS,6)
			for j in n:
				var a=j*TAU/n
				var ray=u*cos(a)+v*sin(a)
				var p=c+ray*r*.754+axis*(r*.035*s)
				line(p,p+ray*r*.108,.118*r,metal,.037*r)

func roll_shutter(x:float,y:float,z:float,w:float,h:float,paint:Color,fine:bool):
	if not fine:
		block(x,y+h*.5,z+.04,w+.239,h+.19,.117,BASALT)
		block(x,y+h*.478,z+.113,w,h*.96,.065,paint)
		block(x,y+h+.093,z+.224,w+.308,.298,.469,STEEL)
		block(x,y+.116,z+.149,w,.155,.095,TIN)
		for s in SIDES:block(x+(w*.5+.043)*s,y+h*.491,z+.189,.146,h,.136,IRON)
	else:
		var count=ceili(h/.178)
		for i in range(1,count):
			var cy=y+h*.938*i/count
			block(x,cy,z+.147,w,.027,.034,paint.darkened(.39))
		block(x,y+.545,z+.191,.419,.051,.122,NICKEL)
		for s in SIDES:
			block(x+s*.194,y+.487,z+.196,.038,.139,.107,STEEL)
			for j in 5:block(x+s*.5*w,y+.241+j*h*.204,z+.264,.084,.064,.029,BRASS)

func stair(at:Vector3,height:float,width:float,travel:float,colour:Color,fine:bool):
	var count=ceili(height/.19)
	for j in count:
		var span=travel/count
		var z=at.z+(count-j-.5)*span
		var rise=height*(j+1)/count
		if not fine:block(at.x,at.y+rise*.5,z,width,rise,span+.002,colour)
		else:block(at.x,at.y+rise+.012,z+span*.5-.041,width+.012,.031,.091,STEEL)

func flue(x:float,y:float,z:float,r:float,colour:Color,fine:bool):
	var p=Vector3(x,y,z)
	if not fine:
		disc(p+Y*(r*.29),Y,1.18*r,.622*r,IRON)
		disc(p+Y*(r*1.32),Y,.886*r,1.93*r,colour)
		disc(p+Y*(r*1.87),Y,1.113*r,.161*r,TIN)
		tube(p+Y*(r*2.48),p+Y*(r*3.56),1.341*r,colour,12,.38*r)
	else:
		for i in 4:
			var a=i*TAU/4.
			var q=p+(X*cos(a)+Z*sin(a))*.886*r
			line(q+Y*(r*1.786),q+Y*(r*2.747),.081*r,STEEL)

func sack(at:Vector3,tint:Color,fine:bool):
	# A filled 1.01 x .56 m bag flattens under the next layer on its pallet.
	if not fine:
		k.push(at)
		loft([[.013,-.458,.457,.238,.14,.14,tint.darkened(.09)],
			[.137,-.494,.503,.283,.155,.147,tint],
			[.298,-.452,.436,.241,.142,.139,tint]],1)
		k.pop()
	else:
		for dx in [-.269,.238]:
			line(at+Vector3(dx,.304,-.231),at+Vector3(dx,.304,.231),.035,OXIDE)
			for s in SIDES:line(at+Vector3(dx,.302,.244*s),at+Vector3(dx,.13,.289*s),.035,OXIDE)
		block(at.x+.464,at.y+.17,at.z,.123,.082,.407,PINE,Vector3(0.,0.,-.162))

func pallet(c:Vector3,w:float,d:float,fine:bool):
	if not fine:
		block(c.x,c.y+.157,c.z,w,.071,d,OAK)
		for dx in [-.428,.0,.428]:
			block(c.x+w*dx,c.y+.062,c.z,.113,.124,d-.066,WALNUT)
	else:
		var n=ceili(d/.211)
		for i in n:
			block(c.x,c.y+.206,c.z+((i+.5)/n-.5)*d,w,.035,d/n*.898,k.tint(PINE,.72,.93))

func sheaf(at:Vector3,u:Vector3,v:Vector3,length:float):
	# Raised cereal ear on the agricultural buildings.
	var face_normal=u.cross(v)
	var start=at-v*length*.47
	line(start,start+v*length*.801,.037*length,GRAIN)
	for i in 4:
		for s in SIDES:
			var foot=start+v*(length*(.19+i*.161))
			var cap=foot+(u*(.131*s)+v*.134)*length
			line(foot,cap,.068*length,CREAM)
			face(foot,foot+v*length*.084,cap,cap-v*length*.081,GRAIN,face_normal)
	line(at+v*length*.266,at+v*length*.498,.052*length,CREAM)
