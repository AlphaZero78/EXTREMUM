extends "res://world/architecture/roof.gd"
## The blocks are the same size at street level. Their construction differs
## according to who built them: the colliery, the old town or the boatyard.
const CINDER=Color(.47,.199,.117,.50)
const OXIDE=Color(.563,.238,.116,.40)
const STORMBLUE=Color(.14,.269,.372,.4)
const ENAMEL=Color(.193,.347,.452,.35)
const OYSTER=Color(.815,.782,.661,1.)
const ORANGE=Color(.838,.393,.114,.35)
const NAVY=Color(.127,.194,.261,.35)

# Extrude a pitched, broken or curved profile along the ridge. At each
# gable the masonry stops at the wall, leaving a shadow below the eaves.
func folded_roof(profile:Array,depth:float,y:float,cap:Color,masonry:Color,edge:Color,divisions:int,over:=.408)->void:
	var end=depth*.5+over
	var span=profile.back().x-profile.front().x
	if not fine:
		k.block(0,y-.19,0,span-over*2+.11,.214,depth+.156,grain(masonry,.61))
		for side in [-1.,1.]:
			k.block(0,y-.148,end*side,span+.05,.224,.201,edge)
			k.block(0,y-.258,(end-.038)*side,span+.103,.066,.123,F.IRON)
		for j in [0,profile.size()-1]:
			var p=profile[j]
			k.block(p.x,y+p.y-.103,0,.207,.231,end*2+.168,cap)
			k.block(p.x,y+p.y-.223,0,.214,.069,end*2+.215,F.IRON)
	for i in range(1,profile.size()):
		var a:Vector2=profile[i-1]
		var b:Vector2=profile[i]
		var between=b-a
		var at=a.lerp(b,.5)
		var rot=Vector3(.0,.0,between.angle())
		var A=Vector3(a.x,y+a.y,0.)
		var B=Vector3(b.x,y+b.y,0.)
		if not fine:
			k.block(at.x,y+at.y,0.,between.length()+.058,.154,end*2.,cap,rot)
			if i<profile.size()-1:k.block(b.x,y+b.y+.043,0.,.181,.166,end*2+.091,grain(cap,.72))
			for side in [-1.,1.]:
				var za=Vector3(.0,.0,side*(end+.021))
				k.beam(A+za,B+za,.186,edge)
				var wall=side*depth*.5
				var ax=clampf(a.x,profile.front().x+over,profile.back().x-over)
				var bx=clampf(b.x,profile.front().x+over,profile.back().x-over)
				var c=Vector3(ax,y-.156,wall)
				var d=Vector3(bx,y-.156,wall)
				var e=Vector3(bx,y+lerpf(a.y,b.y,(bx-a.x)/between.x),wall)
				var f=Vector3(ax,y+lerpf(a.y,b.y,(ax-a.x)/between.x),wall)
				if side>0:quad(c,d,e,f,masonry)
				else:quad(d,c,f,e,masonry)
			for j in range(1,divisions):
				var u=Vector3(0.,.091,end*(2.*j/float(divisions)-1.))
				k.beam(A+u,B+u,.064,grain(cap,.706))
		else:
			for side in [-1.,1.]:
				var z=Vector3(0.,-.021,side*(end+.128))
				k.beam(A+z,B+z,.052,BRONZE)
				# Outriggers terminate under the projecting rake.
				for j in maxi(1,ceili(between.length()/.754)):
					var t=(j+.5)/maxi(1,ceili(between.length()/.754))
					var anchor=A.lerp(B,t)
					k.block(anchor.x,anchor.y-.128,(end-.257)*side,.092,.138,.486,WALNUT,rot)
			for j in range(1,ceili(between.length()/.848)):
				var anchor=A.lerp(B,float(j)/ceili(between.length()/.848))
				k.block(anchor.x,anchor.y+.081,.0,.037,.031,end*2.,TIN,rot)

func round_attic(x:float,y:float,z:float,r:float,glass:Color,edge:Color)->void:
	if not fine:
		disc(x,y,z,r,glass,16)
		ring_z(x,y,z-.02,r*1.24,r*1.24,z+.128,r*1.24,r*1.24,edge,16)
		ring_z(x,y,z+.128,r*1.24,r*1.24,z+.129,r*.953,r*.953,edge,16)
		ring_z(x,y,z+.13,r*.953,r*.953,z,r*.953,r*.953,F.CAST,16)
		for a in [.0,PI/2.]:flash(x,y,z+.035,r*2.,.067,F.IRON,a)
	else:
		ring_z(x,y,z+.13,r*1.079,r*1.079,z+.148,r,r,BRONZE,22)
		for j in 8:
			var a=TAU*j/8.
			disc(x+cos(a)*r*1.154,y+sin(a)*r*1.154,z+.133,.025,grain(edge,.47),6)

func miners_roof(w:float,d:float,y:float)->void:
	# Paired gables sit either side of the original shared chimney.
	var half=w*.5+.408
	var peak=w*.25
	folded_roof([Vector2(-half,0),Vector2(-peak,2.72),Vector2(0,.31),Vector2(peak,2.72),Vector2(half,0)],d,y,PITCH,CINDER,OYSTER,9)
	for face in 2:
		k.push(Vector3.ZERO,PI*face)
		for side in [-1.,1.]:
			var x=side*peak
			round_attic(x,y+.929,d*.5+.038,.503,DIM if side>0 else WICK,PALE)
			if not fine:
				k.block(x,y+1.911,d*.5+.052,1.341,.207,.172,BASALT)
				k.block(x,y+2.218,d*.5+.044,.152,.836,.168,CEDAR)
				for sign_x in [-1.,1.]:
					k.beam(Vector3(x+sign_x*2.442,y+.15,d*.5+.081),Vector3(x+sign_x*.688,y+1.865,d*.5+.081),.179,WALNUT)
					k.block(x+sign_x*1.44,y+.33,d*.5+.109,.122,.84,.134,CEDAR)
			else:
				for j in 4:
					k.block(x,y+1.488+.072*j,d*.5+.053,.864-.057*j,.049,.101,F.INK)
		if not fine:
			k.block(.0,y-.03,d*.5+.274,.468,.67,.724,TIN)
			k.tube(Vector3(0,y-.24,d*.5+.48),Vector3(0,y-.483,d*.5+.413),.129,RIM,6)
		k.pop()
	for side in [-1.,1.]:
		flue(peak*side,-2.462,y+2.419,1.186,.171,F.IRON)

func service_roof(w:float,d:float,y:float,wall:Color)->void:
	# Concrete deck, coping and narrow access pavement.
	if not fine:
		k.block(0,y-.056,0,w+.47,.294,d+.468,F.CAST)
		for j in 4:
			var wide=w if j%2==0 else d
			var z=(d if j%2==0 else w)*.5
			k.push(Vector3.ZERO,PI*.5*j)
			k.block(0.,y+.302,z,wide+.252,.561,.239,wall)
			k.block(0.,y+.599,z,wide+.48,.151,.425,F.IRON)
			k.block(0.,y+.432,z+.113,wide+.263,.121,.069,COPPER)
			k.pop()
		for side in [-1.,1.]:
			k.block(0.,y+.11,side*(d*.5-.73),w-1.01,.069,.87,RIM)
	else:
		for i in range(-6,7):
			k.block(.799*i,y+.128,.0,.026,.043,d-.387,TIN)
			for s in [-1.,1.]:
				k.block(.799*i,y+.673,s*d*.5,.058,.044,.438,BRONZE)
				if i%4==0:
					k.block(.799*i,y+.319,s*(d*.5+.149),.204,.406,.086,IRON_RUST)

const IRON_RUST=Color(.416,.25,.19,.90)

func header_tank(x:float,y:float,z:float)->void:
	# A timber cistern with tension hoops and a little stair-house.
	k.push(Vector3(x,y,z))
	if not fine:
		for side in [-1.,1.]:
			for j in [-1.,1.]:
				k.block(side*1.116,.583,j*1.116,.19,1.219,.19,F.CAST)
				k.beam(Vector3(side*1.116,.17,j*1.116),Vector3(-side*1.116,1.121,j*1.116),.117,BRONZE)
				k.beam(Vector3(side*1.116,.17,j*1.116),Vector3(side*1.116,1.121,-j*1.116),.116,BRONZE)
			k.block(0.,1.199,side*1.126,3.724,.229,.223,F.IRON)
		k.block(.0,1.274,.0,3.738,.211,3.736,WALNUT)
		k.drum(0.,2.401,0.,1.593,2.175,CEDAR,14,1.537)
		for j in 4:k.drum(0.,1.517+j*.594,0.,1.624-j*.014,.142,F.INK,14)
		k.drum(.0,3.511,.0,1.773,.211,PITCH,14,1.896)
		k.drum(.0,4.011,.0,1.906,.86,OXIDE,14,.331)
		k.drum(.0,4.496,.0,.326,.17,BRONZE,14,.27)
		k.drum(1.802,1.36,.0,.145,2.669,IRON_RUST,8)
		k.tube(Vector3(1.802,2.646,0),Vector3(1.489,2.646,0),.144,IRON_RUST,8)
	else:
		for j in 28:
			var angle=TAU*j/28.
			var outward=Vector3(cos(angle),.0,sin(angle))
			k.beam(outward*1.604+Vector3.UP*1.47,outward*1.549+Vector3.UP*3.432,.043,grain(WALNUT,.93))
			if j%2==0:k.beam(outward*1.899+Vector3.UP*3.615,outward*.321+Vector3.UP*4.472,.048,grain(BRONZE,1.18))
		for side in [-1.,1.]:k.block(.29*side,1.941,1.798,.063,3.781,.062,F.CAST)
		for j in 12:k.block(.0,.226+j*.294,1.784,.574,.047,.061,TIN)
		for j in 4:
			k.drum(1.802,.364+j*.606,.0,.176,.057,RIM,8)
			k.block(.382,1.52+j*.593,1.541,.289,.183,.127,RIM)
	k.pop()

func shaft_terrace(w:float,d:float,y:float)->void:
	service_roof(w,d,y,CINDER)
	header_tank(-3.158,y,.382)
	k.push(Vector3(2.928,y,-.818))
	if not fine:
		k.block(0,.871,0.,3.139,1.651,4.19,CINDER)
		k.block(0,1.753,0.,3.625,.215,4.603,PITCH,Vector3(.102,0.,0.))
		k.block(0,1.546,2.272,3.666,.143,.177,OYSTER)
		k.block(-.493,.861,2.111,1.013,1.577,.117,F.IRON)
		k.block(-.493,1.188,2.187,.781,.468,.069,WICK)
		for i in [-1.,1.]:
			k.block(1.574*i,.993,.0,.143,.791,3.622,DIM)
			for j in [-1.,0.,1.]:k.block(i*1.634,.981,j*.927,.124,1.016,.126,F.CAST)
	else:
		for j in 6:k.block(.647,.616+.124*j,2.129,.635,.077,.139,TIN,Vector3(.33,.0,.0))
		for i in [-1.,1.]:
			k.block(1.701*i,.981,.0,.03,.053,3.564,F.CAST)
			k.block(1.726*i,1.823,.0,.047,.101,4.61,BRONZE,Vector3(.102,.0,.0))
	k.pop()

func zinc_mansard(w:float,d:float,y:float)->void:
	# A steep lower tier encloses the inhabited attic. The shallow top
	# carries the stove stack, and the broad eaves shelter the oriel.
	var l=w*.5+.408
	var t=d*.5+.408
	var r=l-1.14
	var z=t-1.107
	var waist=y+1.926
	for j in 4:
		k.push(Vector3.ZERO,j*PI*.5)
		var outer=l if j%2==0 else t
		var upper=r if j%2==0 else z
		var begin=t if j%2==0 else l
		var end=z if j%2==0 else r
		pitch_sector(Vector3(-outer,y,begin),Vector3(outer,y,begin),Vector3(-upper,waist,end),Vector3(upper,waist,end),OXIDE,.708)
		if not fine:
			k.block(.0,y-.17,begin-.067,outer*2,.147,.216,SOOT)
			k.block(.0,waist,end,upper*2+.168,.144,.213,COPPER)
		k.pop()
	roof(r*2.,z*2.,waist+.171,1.063,2.423,OXIDE,CINDER,.186,.781)
	for j in [-1.,0.,1.]:
		dormer(2.492*j,y+.09,t-.138,1.951,1.552,1.862,PITCH,PALE,2,3 if j==0. else 1)
	k.push(Vector3.ZERO,PI)
	for j in [-1.,1.]:dormer(2.684*j,y+.074,t-.138,2.169,1.33,1.72,PITCH,F.BRICK2,1,2)
	k.pop()
	flue(-3.1,-1.63,y+2.148,1.77,.186,F.CAST)

func oriel(x:float,z:float,bottom:float,floors:int,rise:float)->void:
	k.push(Vector3(x,bottom,z))
	var top=floors*rise
	if not fine:
		k.drum(.0,.014,.0,1.043,.844,BASALT,8,.995)
		k.drum(.0,top*.5,.0,.981,top,WALNUT,8)
		k.drum(.0,top+.233,.0,1.186,.213,SOOT,8)
		k.drum(.0,top+1.472,.0,1.246,2.426,VERDIGRIS,8,.271)
		k.drum(.0,top+2.682,.0,.392,.218,COPPER,8,.167)
		k.drum(.0,top+2.959,.0,.061,.578,BRONZE,8)
		for j in floors+1:k.drum(.0,j*rise+.134,.0,1.079,.263,OYSTER,8)
	for j in 4:
		var a=PI*(j-1.5)/4.
		k.push(Vector3.ZERO,a)
		for h in floors:
			var cy=(h+.5)*rise
			if not fine:
				k.block(0.,cy,.932,.695,1.75,.083,WICK if (h+j)%3==1 else GLAZE)
				k.block(-.384,cy,.949,.131,rise,.143,SHELL)
				k.block(.0,cy+.469,.998,.723,.071,.057,F.IRON)
			else:
				k.block(.0,cy,.996,.034,1.75,.062,GREEN)
				for offset in [-.954,.962]:
					k.block(0.,cy+offset,1.035,.723,.085,.138,grain(PALE,.951))
				k.block(.0,cy-1.146,.941,.61,.173,.117,CEDAR)
				k.block(-.382,cy,1.022,.04,rise,.071,BRONZE)
		if fine:k.beam(Vector3(0.,top+.329,1.173),Vector3(.0,top+2.673,.244),.054,BRONZE)
		k.pop()
	k.pop()

func boarding_house(w:float,d:float,y:float)->void:
	# The two-storey house has a broad timber front, deep overhang and
	# a hood above the gallery carried all the way to the ridge.
	roof(w,d,y,2.711,0.,OXIDE,CINDER,.408,.713)
	var f=d*.5
	dormer(.0,y+.17,f+.117,4.881,1.417,d*.502,PITCH,CEDAR,2,3)
	if not fine:
		for s in [-1.,1.]:
			k.beam(Vector3(2.169*s,y+1.638,f+.216),Vector3(0,y+2.95,f+.216),.117,PALE)
			k.beam(Vector3(2.21*s,y+1.633,f+.189),Vector3(0,y+1.633,f+.189),.142,PALE)
			k.block(s*1.779,y+1.387,f+.271,.181,.664,.143,WALNUT)
			k.beam(Vector3(1.054*s,y+1.681,f+.215),Vector3(.009*s,y+2.425,f+.215),.092,WALNUT)
		k.block(0.,y+2.193,f+.213,.144,1.126,.147,WALNUT)
		k.block(0.,y-.027,f+.697,w-.51,.147,.817,PITCH,Vector3(.296,0.,0.))
		k.block(0.,y-.176,f+1.091,w-.449,.166,.15,CEDAR)
	else:
		for j in range(-2,3):
			var x=j*1.095
			if j==0:continue
			k.block(x,y+.18,f+.221,.16,.274,.232,WALNUT)
	for j in 6:
		var x=(j-2.5)*(w-.91)/5.
		if not fine:
			k.block(x,y*.493,f+.928,.112,y-.137,.143,WALNUT)
			k.block(x,.376,f+.928,.262,.779,.262,F.STONE)
			for s in [-1.,1.]:
				if j==0 and s<0 or j==5 and s>0:continue
				k.beam(Vector3(x,y-.916,f+.928),Vector3(x+s*.739,y-.173,f+.928),.118,grain(OAK,.739))
		else:
			for h in [.796,3.621,y-.362]:k.block(x,h,f+.928,.172,.095,.197,BRONZE)
	k.push(Vector3.ZERO,PI)
	dormer(-1.887,y+.312,d*.429,2.513,1.54,2.31,LEAD,WALNUT,1,2)
	k.pop()
	chimney(-w*.318,-1.526,y+1.152,1.96,true,2)

func river_gallery(w:float,d:float,y:float)->void:
	# The upward projecting sides of the old sailmaker's hall gather
	# melt water into a recessed channel across the middle.
	var half=w*.5+.408
	var profile=[Vector2(-half,2.047),Vector2(-.948,.107),Vector2(-.327,.107),Vector2(half,2.895)]
	folded_roof(profile,d,y,STORMBLUE,ENAMEL,PALE,9)
	for face in 2:
		k.push(Vector3.ZERO,PI*face)
		var glass_x=3.473 if face==0 else -3.473
		var verts=Vector3(.0,.0,d*.5+.039)
		if not fine:
			var a=verts+Vector3(1.158, y+.179,.0)
			var b=verts+Vector3(w*.5-.248,y+.179,0.)
			var c=verts+Vector3(w*.5-.248,y+2.183,.0)
			if face==1:
				a.x=-a.x
				b.x=-b.x
				c.x=-c.x
				tri(b,a,c,DIM)
			else:tri(a,b,c,WICK)
			k.beam(a,b,.142,NAVY)
			k.beam(a,c,.145,NAVY)
			for j in range(1,7):
				var p=a.lerp(b,j/6.)
				k.beam(p,a.lerp(c,j/6.),.116,NAVY)
			var x=glass_x-.528*signf(glass_x)
			k.block(x,y+.023,d*.5+.137,5.481,.204,.243,ENAMEL)
			k.block(-.64*(1. if face==0 else -1.),y+.015,d*.5+.163,.775,.354,.476,TIN)
		else:
			for j in [1.,-1.]:bolts(glass_x+j*1.751,y+.049,d*.5+.266,.22,0,2,.033,COPPER)
		round_attic(-4.589 if face==0 else 4.589,y+.635,d*.5+.02,.426,GLAZE,OYSTER)
		k.pop()
	if not fine:
		for vertex in [profile.front(),profile.back()]:
			var x=signf(vertex.x)*w*.5
			var strip=vertex.y-.451
			k.block(x-signf(x)*.073,y-.162,0,.143,.266,d+.413,OYSTER)
			k.block(x-signf(x)*.076,y+strip*.5,.0,.128,strip+.273,d,NAVY)
			for j in range(-2,3):
				k.block(x,y+strip*.5,j*1.59,.107,strip-.12,1.419,GLAZE if j%2 else DIM)
				k.block(x+signf(x)*.037,y+strip*.5,j*1.59,.17,.134,1.46,NAVY)
				k.block(x,y+strip*.5,j*1.59,.166,strip,.114,NAVY)
		k.block(-.64,y+.18,0,.466,.162,d+.923,TIN)
		for offset in [-1.,1.]:
			k.block(-.64+.254*offset,y+.271,0,.055,.17,d+.972,BRONZE)

func barrel_loft(w:float,d:float,y:float)->void:
	var profile=[]
	var half=d*.5+.408
	for j in 11:
		var t=j/5.-1.
		profile.append(Vector2(t*half,2.281*(1.-t*t)))
	k.push(Vector3.ZERO,PI*.5)
	folded_roof(profile,w,y,STORMBLUE,NAVY,OYSTER,6)
	for j in 2:
		k.push(Vector3.ZERO,PI*j)
		if not fine:
			var z=w*.5+.038
			k.block(0.,y+.189,z,7.348,.141,.185,PALE)
			for i in range(16):
				var a=i*PI/16.
				var b=(i+1)*PI/16.
				tri(Vector3(0,y+.19,z),Vector3(2.901*cos(a),y+.19+1.541*sin(a),z),Vector3(2.901*cos(b),y+.19+1.541*sin(b),z),DIM)
			for i in range(1,8):
				var a=i*PI/8.
				k.beam(Vector3(0,y+.195,z+.041),Vector3(2.91*cos(a),y+.195+1.547*sin(a),z+.041),.094,ENAMEL)
			strap(.0,y+.196,z,3.044,1.644,.141,.135,PALE,14)
		else:
			for n in range(13):
				var angle=(n+.5)*PI/13.
				disc(2.973*cos(angle),y+.193+1.591*sin(angle),w*.5+.177,.039,COPPER,7)
		k.pop()
	k.pop()
	if not fine:
		# The roof's transverse hoops are marked by alternating iron and
		# white bands. They follow the same curve as the folded panels.
		for dx in [-2.,2.]:
			var x=dx*(w+.816)/6.
			for i in range(1,profile.size()):
				var a=profile[i-1]
				var b=profile[i]
				k.beam(Vector3(x,y+a.y+.111,a.x),Vector3(x,y+b.y+.111,b.x),.153,PALE,.177)
		for s in [-1.,1.]:
			k.block(0.,y-.198,(d*.5+.374)*s,w+.85,.333,.32,NAVY)
			k.block(0.,y-.156,(d*.5+.569)*s,w+.87,.138,.096,PALE)
	else:
		for s in [-1.,1.]:
			for j in range(-6,7):
				k.block(j*.948,y-.198,(d*.5+.578)*s,.068,.323,.101,COPPER)

func bunkhouse(w:float,d:float,y:float)->void:
	service_roof(w,d,y,BLUEGRAY)
	# Two ventilated ridge monitors over a shared, stepped bunk room.
	for j in 2:
		var level=y+.136+j*.618
		var z=1.421-j*2.829
		if not fine:
			k.block(0,y+.416+j*.308,z,w-2.347,.827+j*.637,2.26,CINDER)
			k.block(0,level+.728,z,w-2.126,.652,2.207,F.IRON)
			k.block(0,level+1.219,z,w-1.778,.181,2.476,PITCH,Vector3(.163,0.,0.))
			k.block(.0,level+1.017,z+1.242,w-1.783,.185,.129,ORANGE)
			for ix in range(-3,4):
				k.block(ix*1.233,level+.742,z+1.113,1.159,.482,.091,DIM if ix%2 else WICK)
		else:
			for ix in range(-3,4):k.block(1.238*ix,level+.749,z+1.182,.059,.498,.043,RIM)
	for face in 2:
		k.push(Vector3.ZERO,PI*face)
		if not fine:
			k.block(0.,y-.322,d*.5+.095,w-.33,.282,.289,ORANGE)
		for dx in [-1.,1.]:
			k.block(dx*(w*.5-.527),y*.5,d*.5+.097,.214 if not fine else .123,y,.251 if not fine else .316,ORANGE if not fine else RIM)
		k.pop()
