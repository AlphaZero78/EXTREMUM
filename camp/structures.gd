extends "res://camp/models.gd"
## Salvaged wood siding, masonry pier footings, reclaimed flues and copper
## hookups are shared by the station and the new streets.
func flue(p:Vector3,h:float,rad:float):
	drum(p.x,p.y+h*.5,p.z,rad,h,CAST,13,rad*.862)
	for i in 4:drum(p.x,p.y+h*(i+.74)/4.,p.z,rad*1.06,.097,BRASS if i==3 else INK,12)
	drum(p.x,p.y+h+.052,p.z,rad*1.27,.127,INK,12)
	for i in 3:
		var p1=Vector3(rad*.8*cos(i*2.095),0,rad*.8*sin(i*2.095))
		beam(p+p1+Vector3.UP*h,p+p1+Vector3.UP*(h+.331),.035,IRON)
	drum(p.x,p.y+h+.414,p.z,rad*1.77,.205,RUST,12,rad*.58)

func pane(x:float,y:float,z:float,w:float,h:float,broken:=false):
	block(x,y,z,w+.133,h+.126,.082,INK)
	block(x,y,z+.054,w,h,.037,GLASS if broken else WINDOW)
	for i in 3:
		block(x+(i-1)*w*.48,y,z+.101,.045,h+.069,.07,OAK)
		block(x,y+(i-1)*h*.48,z+.103,w+.068,.045,.08,ASHWOOD)
	block(x,y-h*.5-.05,z+.12,w+.24,.1,.28,CREAM)
	if broken:
		for a in [-.27,.185]:
			block(x,y+a*h*.61,z+.17,w*1.06,.143,.056,tint(ASHWOOD),Vector3(.0,.0,a))
	else:
		for i in [-1,1]:
			block(x+i*w*.58,y,z+.03,.144,h+.23,.197,tint(ASHWOOD))

func siding(variant:int):
	var roof_color=[Color(.323,.35,.394,.4),Color(.566,.22,.127,.4),Color(.261,.351,.438,.4)][variant%3]
	var wood_color=[OAK,ASHWOOD,Color(.56,.415,.321,.77)][variant%3]
	for i in 4:
		for j in [-2.,0.,2.]:block(-3.69+i*2.46,.212,j,.526,.56,.459,tint(STONE))
	block(0,.39,0,8.34,.254,4.67,INK)
	block(0,1.84,0,8.07,2.82,4.51,WOOD)
	for i in range(14):
		var y=.512+i*.198
		for sign_x in [-1.,1.]:
			block(0,y,sign_x*2.26,8.11,.177,.087,tint(wood_color))
			block(sign_x*4.04,y,0,.081,.179,4.53,tint(wood_color))
	for direction in [0.,PI]:
		push(Vector3.ZERO,direction)
		for x in [-3.98,-.72,.72,3.98]:
			block(x,1.862,2.34,.15,2.94,.131,tint(INK))
			for y in [.545,1.7,3.12]:
				block(x,y,2.43,.076,.094,.039,STEEL)
		for x in [-2.41,2.41]:
			pane(x,2.056,2.36,1.39,1.17)
		pop()
	for side in [-1.,1.]:
		push(Vector3(side*4.05,0,0),side*PI/2.)
		for x in [-1.08,1.08]:pane(x,1.99,.019,1.01,1.04)
		for i in range(6):
			block(0,3.24+i*.193,0,4.31-i*.713,.225,.116,tint(ASHWOOD))
		pop()
		var slope=.416
		block(.0,3.744,side*1.38,8.966,.122,3.091,roof_color,Vector3(side*slope,0,0))
		for i in 21:
			var x=i*.437-4.377
			block(x,3.818,side*1.4,.052,.064,3.07,tint(roof_color),Vector3(side*slope,0,0))
		block(.0,3.121,side*2.78,9.016,.161,.131,ASHWOOD)
		block(.0,3.067,side*2.88,9.116,.101,.086,BRASS)
		for x in [-4.47,4.47]:
			beam(Vector3(x,3.14,side*2.81),Vector3(x,4.414,0),.149,OAK)
			beam(Vector3(x*.885,2.51,side*2.31),Vector3(x*.885,3.19,side*2.73),.112,WOOD)
	tube(Vector3(-4.54,4.39,0),Vector3(4.54,4.39,0),.134,INK,11)
	flue(Vector3(-3.23,3.168,-.61),2.33,.179)
	block(-3.23,4.039,-.606,.72,.211,.75,CAST,Vector3(-.47,0,0))
	for i in 7:block(-.53+i*.174,1.53,2.355,.159,2.19,.166,tint(BLUE))
	for y in [.79,2.26]:block(0,y,2.469,1.33,.131,.089,IRON)
	block(.407,1.448,2.518,.1,.278,.113,BRASS)
	block(0,2.834,2.679,1.899,.139,1.174,roof_color,Vector3(.2,0,0))
	block(-.09,2.54,2.609,.293,.164,.191,LAMP)
	for i in 3:block(0,.13+i*.104,3.126-i*.26,1.99,.19,.323,tint(ASHWOOD))
	for i in 7:
		for j in 3:
			block(1.62+i*.31,.19+j*.246,2.7,.269,.238,.62,tint(WOOD))
	yard_valve(1.09,2.52,.84)
	if variant%2:
		box_crate(Vector3(-3.66,.046,2.88),Vector3(.841,.703,.78))
	else:
		drum(-3.51,.487,2.73,.36,.94,BLUE,12)
		for y in [.23,.73]:ring(Vector3(-3.51,0,2.73),.384,y,.045,STEEL)

func yard_valve(x:float,z:float,scale1:float):
	push(Vector3(x,0,z))
	var prior=frame
	frame=frame.scaled_local(Vector3.ONE*scale1)
	yard_marker()
	frame=prior
	pop()

func wreck():
	block(0,.165,0,16.91,.596,11.72,CONCRETE)
	var pier=Color(.464,.255,.194,.50)
	for k in 7:
		var x=-8.04+k*2.68
		var height=7.9 if k in [0,4,5,6] else (4.44+.431*k)
		for side in [-1.,1.]:
			block(x,height*.5,5.33*side,.488,height,.61,tint(pier))
			block(x,height+.03,side*5.33,.62,.166,.69,STONE)
			if k<6:
				var solid=k not in [1,2] or side<0
				var h=3.22 if solid else 1.62
				block(x+1.34,h*.5,side*5.29,2.32,h,.31,tint(BRICK))
				if solid:
					push(Vector3(x+1.34,0,side*5.31),PI if side<0 else 0.)
					pane(0,4.61,.11,2.071,2.88,true)
					block(0,6.68,0,2.41,.987,.33,tint(BRICK2))
					pop()
			var ridge=Vector3(x,9.364 if k>2 else height+.464,.0)
			var edge=Vector3(x,height-.37,5.32*side)
			beam(edge,ridge,.19,IRON)
			beam(edge-Vector3.UP*.35,Vector3(x,height-.7,0),.15,RUST)
			for i in 4:
				var vtx=edge.lerp(ridge,(i+.31)/4.)
				beam(vtx,Vector3(x,height-.669,vtx.z-1.09*side),.088,CAST)
			if k>=4 or (k>=2 and side<0):
				for j in 6:
					var z=side*(.49+j*.944)
					var lo=height-.364
					var crown=ridge.y
					var y=lerpf(crown,lo,abs(z)/5.42)
					if ((k*7+j)%8)==0:continue
					block(x-1.33,y,z,2.766,.086,1.037,tint(ROOF),Vector3(side*.338,.03,0))
		if k<6:beam(Vector3(x,7.51,-5.3),Vector3(x+2.68,7.51,-5.3),.12,RUST)
	for side in [-1.,1.]:
		block(side*8.,2.12,.0,.27,4.36,10.88,tint(pier))
		for j in range(-3,4):
			block(side*8.,5.21,j*1.43,.32,3.14,.271,tint(IRON))
			if side>0 or j<0:block(side*8.,5.37,j*1.43-.616,.12,2.3,1.27,GLASS)
	for i in 45:
		var x=rng.randf_range(-6.71,-.87)
		var z=rng.randf_range(-3.6,5.37)
		box(Vector3(x,rng.randf_range(.25,.85),z),Vector3(rng.randf_range(.45,2.41),.29,.55),tint(BRICK2),Vector3(rng.randf_range(-.3,.3),rng.randf()*PI,.25))
	for c in [-1.,1.]:
		beam(Vector3(-6.4,6.3,-1.4*c),Vector3(-1.1,1.1,3.93*c),.19,CAST)
		beam(Vector3(-3.1,.59,1.4),Vector3(-6.2,5.03,5.1*c),.14,RUST)
	stack_pipe(-6.73,-3.84,11.,.74)
	# The machine bed is visible through the collapsed bay.
	block(1.312,.92,2.18,4.64,.79,1.1,BLUE)
	tube(Vector3(-1.26,1.64,2.17),Vector3(3.217,1.64,2.17),.285,STEEL)
	for x in [-.62,.91,3.19]:block(x,1.205,2.171,.699,1.798,1.016,CAST)
	for x in [-7.,6.1]:box_crate(Vector3(x,0,6.07),Vector3(1.28,.78,1.09))
	lantern_pole(Vector3(-1.4,.0,6.),4.)

func site_frame(dim:Vector2i,fraction:int):
	var x=dim.x-.48
	var z=dim.y-.48
	for i in range(-dim.x+1,dim.x):
		block(i,.161,0,.765,.238,z*2.,tint(ASHWOOD))
	var y=1.27+fraction*.81
	for side in [-1.,1.]:
		for j in range(5):
			var px=-x+j*.5*x
			block(px,y*.5,side*z,.125,y,.143,tint(IRON))
			if j>0:
				beam(Vector3(px-x*.5,.2,side*z),Vector3(px,y-.08,side*z),.087,OAK)
				beam(Vector3(px-x*.5,y,side*z),Vector3(px,y,side*z),.091,IRON)
			if fraction>=2:beam(Vector3(px,y,side*z),Vector3(px,y+1.,0),.135,OAK)
		for x2 in [-x,x]:
			beam(Vector3(x2,.2,z*side),Vector3(x2,y,0),.104,OAK)
			beam(Vector3(x2,y,z*side),Vector3(x2,y,0),.133,IRON)
		for i in range(fraction+1):
			if fraction>1:block(0,.566+i*.51,z*side,x*1.97,.422,.118,WOOD)
		for i in range(7):block(side*(x-.99),.39+i*.092,z-.69,1.6,.08,.46,tint(ASHWOOD))
	lantern_pole(Vector3(-x+.32,.0,z+.24),2.9)

func doorstep():
	yard_marker()
	lantern_pole(Vector3(-.96,0,-.25),3.)

func field_paths(net:Dictionary,pipe:bool,roads:Dictionary,schedule:Dictionary={},live:Dictionary={})->void:
	for raw in net:
		var start=v.size()
		var c:Vector2i=raw
		var p=R.point(c)
		var horizontal=c+Vector2i.RIGHT in net or c+Vector2i.LEFT in net
		var cross_x=1 if horizontal else 0
		if pipe:
			var h=.382 if not roads.has(c) else .079
			for d in [Vector2i.RIGHT,Vector2i.DOWN]:
				if not net.has(c+d) or (c in live and c+d in live):continue
				var p1=R.point(c+d)
				var hh=.382 if not roads.has(c+d) else .079
				var offset=Vector3(d.y*.152,0,d.x*.152)
				for side in [-1.,1.]:
					var a=p+Vector3.UP*h+offset*side
					var b=p1+Vector3.UP*hh+offset*side
					tube(a,b,.121,RUST if side>0 else BLUE,9)
					tube(a.lerp(b,.47),a.lerp(b,.53),.153,BRASS,9)
			if c in live:
				if not schedule.is_empty():moving_range(start,schedule[c],-2000.)
				continue
			if h>.1:
				var marker=Vector3(.68,.092,.24) if not horizontal else Vector3(.24,.092,.68)
				box(p+Vector3.UP*.16,marker,CAST)
				drum(p.x,h,p.z,.246,.226,BRASS,10)
			else:box(p+Vector3.UP*.14,Vector3(.71,.083,.7),INK)
		else:
			if c in live:continue
			push(p,0 if cross_x==0 else PI*.5)
			for side in [-1,1]:
				block(side*.76,.04,0,.139,.182,2.01,INK)
			for i in 6:
				var zz=i/3.-.83
				block(.0,.149,zz,1.99,.118,.312,tint(ASHWOOD,.77,1.32))
				if i%2:
					for side in [-1.,1.]:drum(.727*side,.208,zz,.027,.01,CAST,6)
			pop()
		if not schedule.is_empty():moving_range(start,schedule[c],-2000.)

func cargo(type:String):
	if type=="water":
		drum(0,.261,0,.194,.513,BLUE,10)
		for h in [.047,.432]:ring(Vector3.ZERO,.207,h,.024,STEEL)
		drum(.0,.544,0,.118,.137,CAST)
	elif type=="coal":
		block(0,.188,0,.441,.375,.279,ASHWOOD)
		for i in 13:
			block(rng.randf_range(-.177,.177),.399,rng.randf_range(-.11,.11),.114,.127,.095,tint(COAL),Vector3(.36,-.29,.375))
	elif type=="timber":
		for i in 3:block(i*.14-.14,.39,0,.125,.79,.127,tint(OAK))
		for h in [.14,.55]:block(0,h,0,.449,.04,.145,INK)
	elif type=="iron":
		for i in 3:block(i*.115-.11,.317,0,.076,.633,.14,tint(STEEL))
		for h in [.12,.5]:block(0,h,0,.372,.076,.19,WOOD)
	else:box_crate(Vector3.ZERO,Vector3(.41,.46,.28),type=="food")

# Twin rail-side hangars. Arched ribs and raised loading aprons make the
# store recognisable from the overhead city camera even before it is lit.
func freight_shed():
	var navy=Color(.192,.258,.349,.41)
	var enamel=Color(.723,.275,.133,.42)
	var lime=Color(.835,.733,.524,.81)
	block(0.,.295,-.16,12.92,.59,8.72,tint(STONE))
	for i in range(-6,7):
		block(i,.5,4.08,.91,.23,.24,tint(WOOD))
		block(i,.624,3.26,.974,.066,1.74,tint(ASHWOOD))
	for x in [-3.05,3.05]:
		block(x,2.02,-.87,5.99,3.19,6.68,tint(BRICK2))
		# Each corrugation follows a common centre line. The end caps have
		# transoms, a narrow iron walkway and pulley rails over each door.
		for i in 16:
			var a=i*PI/16.
			var b=(i+1.)*PI/16.
			var p=Vector3(x+3.03*cos(a),3.48+2.21*sin(a),-.86)
			var q=Vector3(x+3.03*cos(b),3.48+2.21*sin(b),-.86)
			var t=(p+q)*.5
			var tilt=atan2(q.y-p.y,q.x-p.x)
			block(t.x,t.y,t.z,p.distance_to(q)+.046,.157,7.28,tint(navy),Vector3(.0,.0,tilt))
			if i>=4 and i<13:
				block(t.x,t.y+.107,t.z+.22*cos(a*4.),p.distance_to(q)+.035,.109,6.48+.4*sin(i*2.8),tint(SNOW,.874,1.),Vector3(.0,.0,tilt))
			for z in [-4.25,2.5]:
				block(t.x,(t.y+3.48)*.5,z,absf(p.x-q.x)+.077,t.y-3.41,.118,tint(BRICK))
			for j in 6:
				var offset=Vector3(0,.137,-3.59+j*1.425)
				beam(p+offset,q+offset,.103,enamel if j in [0,5] else CAST,.11)
		for side in [-1.,1.]:
			var post=x+side*2.87
			block(post,2.1,2.59,.267,3.38,.227,INK)
			for h in [1.,3.26]:block(post,h,2.72,.37,.13,.12,BRASS)
			for j in 5:
				block(post,1.32+.3*j,2.725,.241,.159,.074,lime if j%2==0 else RUST)
			block(x+side*2.28,1.95,2.54,.205,2.77,.295,tint(STONE))
			block(x+side*.97,1.98,2.545,1.92,2.61,.167,tint(enamel))
			for i in 12:
				block(x+side*.97,.784+.218*i,2.655,1.82,.044,.076,tint(RUST))
			block(x+side*.078,1.937,2.707,.09,2.521,.08,IRON)
			block(x+side*.247,1.861,2.777,.074,.28,.061,BRASS)
			block(x+side*1.58,2.995,2.71,.51,.26,.043,lime)
			for n in 3:block(x+side*1.58+.135*(n-1),2.996,2.748,.069,.165,.035,INK)
		block(x,3.488,2.69,5.55,.259,.334,STEEL)
		block(x,3.447,2.91,5.66,.087,.181,BLACK)
		pane(x,4.58,2.547,2.575,.65)
		for j in [-2.,2.]:
			block(x+j,3.967,2.66,.273,.26,.24,LAMP)
			block(x+j,4.168,2.659,.451,.147,.453,INK)
			beam(Vector3(x+j,2.717,2.89),Vector3(x+j,3.299,4.33),.087,IRON)
		block(x,3.455,3.685,5.32,.122,1.79,navy,Vector3(.137,0.,0.))
		block(x,3.54,3.695,5.2,.075,1.68,SNOW,Vector3(.137,0.,0.))
		block(x,3.322,4.551,5.489,.131,.142,BRASS)
		for j in range(3):
			pane(x+(j-1)*1.72,2.14,-4.397,1.19,1.22)
		for z in [-3.83,-1.63,.27,2.07]:
			var side=signf(x)*6.124
			block(side,2.03,z,.185,3.14,.147,INK)
			block(side,3.31,z,.291,.29,.287,RUST)
		for r in 10:
			block(signf(x)*6.088,.775+r*.244,-.844,.118,.068,6.61,tint(BRICK2))
		var vent=x+signf(x)*.64
		for z in [-2.78,-1.]:
			drum(vent,5.674,z,.39,.646,IRON,12)
			drum(vent,6.071,z,.559,.23,enamel,12,.205)
			drum(vent,6.213,z,.337,.094,SNOW,12,.144)
	for x in [-5.39,-4.49,-3.59,3.07,4.05,5.03]:
		for k in (2 if abs(x)>4.2 else 1):
			box_crate(Vector3(x,.66+k*.77,3.448),Vector3(.821,.737,.75))
	for n in 4:
		box_crate(Vector3(1.581+n*.336,.656,3.694),Vector3(.362,.67,.37),true)
	for j in 4:
		block(.0,.157+j*.128,4.991-j*.268,2.19,.205,.41,CAST)
		for side in [-1.,1.]:block(side*.977,.266+j*.128,4.998-j*.268,.061,.042,.385,BRASS)
	block(.0,3.892,2.822,2.573,.625,.254,INK)
	block(.0,3.879,2.967,2.468,.51,.022,BRICK2)
	for x in [-6.23,6.23]:
		block(x,1.242,3.913,.2,1.271,.2,IRON)
		for n in 4:block(x,.852+n*.271,3.913,.232,.133,.231,BRASS)
