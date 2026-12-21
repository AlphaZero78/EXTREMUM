extends "res://world/industrial/metalwork.gd"
## Architecture of the municipal works. The roof profile and spacing of
## masonry ribs remain legible from the city camera. Street fittings live on
## the shared short-range detail layer.
const ZINC=Color(.241,.301,.321,.40)
const PATINA=Color(.174,.312,.318,.40)
const COPING=Color(.653,.607,.51,1.)
const CONCRETE=Color(.452,.461,.427,1.)
const TRIM=Color(.574,.32,.227,.50)
const BURNT=Color(.374,.206,.173,.50)
const BRICK=Color(.505,.258,.185,.50)
const ORANGE=Color(.78,.322,.112,.35)
const MIST=Color(.522,.612,.606,.26)
const DUSK=Color(.246,.327,.372,.30)
const WIRE=Color(.163,.185,.18,.9)

func shed(w:float,d:float,h:float,bays:int,ends:int,stone:Color,roof_mat:Color,ridges:int,fine:bool,front:=-1):
	if not fine:
		block(0,.204,0,w+.41,.69,d+.39,CONCRETE)
		block(0,.689,0,w+.24,.409,d+.26,k.tint(COPING))
		block(0,h*.5,0,w,h,d,stone)
	for side in 4:
		k.push(Vector3.ZERO,PI*.5*side)
		var wide=w if side%2==0 else d
		var depth=d if side%2==0 else w
		var count=bays if side%2==0 else ends
		var z=depth*.5
		var span=wide/count
		if not fine:
			block(0,h-.22,z+.058,wide+.534,.331,.328,stone.darkened(.19))
			block(0,h-.026,z+.12,wide+.554,.141,.51,COPING)
			block(0,.807,z+.145,wide+.167,.136,.121,IRON)
			if front==-1 or side!=0:
				block(0,h-.584,z+.041,wide,.071,.134,COPING)
			for j in range(count+1):
				var x=j*span-wide*.5
				block(x,h*.49,z+.023,.383,h*.98,.362,k.tint(stone,.9,1.11))
				block(x,.895,z+.046,.619,1.572,.481,CONCRETE)
				block(x,1.728,z+.081,.54,.129,.402,COPING)
				block(x,h-.618,z+.07,.54,.615,.435,stone.darkened(.076))
				block(x,h-.996,z+.069,.651,.146,.529,COPING)
		else:
			for j in range(count+1):
				var x=j*span-wide*.5
				block(x,h*.541,z+.219,.154,h*.639,.045,k.tint(stone,.694,.81))
				block(x,h-.665,z+.27,.139,.224,.052,BASALT)
				for t in SIDES:block(x+t*.096,h-.665,z+.257,.044,.074,.093,BRASS)
			for i in SIDES:
				var x=i*(wide*.5-.299)
				vertical_drain(x,z+.32,h)
		for j in range(count):
			var x=(j+.5)*span-wide*.5
			var door=side==0 and front==j
			if door:
				loading_door(x,z,span*.84,minf(4.27,h*.691),fine)
				if h>7.7: factory_light(x,h-2.035,z,span*.639,1.534,true,fine)
			else:
				var ht=minf(h*.6,h-2.927)
				factory_light(x,h*.497,z,span*.731,ht,(j+side*13)%5 in [0,2],fine)
		k.pop()
	if ridges>1:sawtooth(w,d,h,ridges,stone,roof_mat,fine)
	else:lantern(w,d,h,stone,roof_mat,fine)

func factory_light(x:float,y:float,z:float,w:float,h:float,warm:bool,fine:bool):
	var c=Vector3(x,y,z)
	var sill=y-h*.5
	var lintel=y+h*.5
	var nx=4 if w>2.06 else 3
	var ny=4 if h>3.6 else 3
	if not fine:
		# Four reveal planes create a real recess rather than a bright flat wall.
		block(x,y,z+.048,w+.142,h+.156,.104,IRON)
		block(x,y,z+.101,w,h,.038,WARM if warm else GLASS)
		block(x,y,z+.164,.087,h+.038,.122,BASALT)
		block(x,y+h*.118,z+.166,w+.083,.096,.134,BASALT)
		block(x,sill-.098,z+.119,w+.481,.147,.414,COPING)
		block(x,lintel+.161,z+.132,w+.394,.209,.332,k.tint(BURNT))
		var shape=[[-w*.5-.084,-.124],[w*.5+.084,-.124],[w*.5+.084,.017],[w*.24,.165],[-w*.24,.165],[-w*.5-.084,.017]]
		prism(Vector3(x,lintel+.267,z+.069),X,Y,shape,.229,TRIM)
	else:
		for i in range(1,nx):
			var xx=x-w*.5+i*w/nx
			if absf(xx-x)<.065:continue
			block(xx,y,z+.141,.036,h,.056,TIN)
		for j in range(1,ny):
			var yy=sill+h*j/float(ny)
			if absf(yy-y-h*.118)<.082:continue
			block(x,yy,z+.139,w,.043,.058,TIN)
		for s in SIDES:
			block(x+s*(w*.5+.089),y,z+.092,.066,h+.065,.136,STEEL)
			block(x+s*w*.317,sill-.218,z+.111,.23,.292,.257,CONCRETE)
		block(x,lintel+.269,z+.219,.26,.379,.153,COPING)
		for j in range(7):
			block(x+(j-3)*w*.139,lintel+.167,z+.278,.019,.154,.048,COPING,Vector3(0,0,-.084*(j-3)))
		for j in [-1.,1.]:
			var e=x+j*(w*.5+.143)
			block(e,y,z+.165,.081,.092,.066,COPPER)

func loading_door(x:float,z:float,w:float,h:float,fine:bool):
	if not fine:
		block(x,h*.5,z+.091,w+.3,h+.12,.235,BASALT)
		for side in SIDES:
			var px=x+side*w*.249
			block(px,h*.5,z+.212,w*.473,h-.154,.061,PETROL)
			block(px,h*.761,z+.262,w*.373,.679,.067,WARM)
			block(px,h*.761,z+.307,.047,.679,.068,IRON)
			block(px,h*.5,z+.276,w*.437,.082,.071,IRON)
			line(Vector3(x+side*w*.437,.198,z+.287),Vector3(x+side*w*.043,h*.473,z+.287),.085,TEAL)
		block(x,h+.249,z+.208,w+.448,.171,.34,COPING)
		block(x,h+.395,z+.671,w+.66,.134,1.549,ZINC,Vector3(.135,0,0))
		block(x,h+.297,z+1.408,w+.732,.176,.161,IRON)
		block(x,h+.142,z+1.29,.621,.137,.167,SOFT)
	else:
		for s in SIDES:
			var px=x+s*(w*.5+.142)
			line(Vector3(px,h-.921,z+.178),Vector3(px,h+.214,z+1.361),.077,IRON)
			block(x+s*.098,h*.338,z+.338,.055,.469,.07,NICKEL)
			for j in range(3):
				block(px-s*.227,.516+j*h*.352,z+.297,.364,.102,.065,IRON)
				block(px-s*.186,.511+j*h*.352,z+.34,.055,.055,.055,BRASS)
			for ix in range(4):
				block(x+s*(.112+ix*.092)*w,h*.389,z+.253,.023,h*.7,.019,IRON)
		for j in range(10):
			block(x+w*(j-4.5)*.097,h+.389,z+.668,.027,.201,1.546,TIN,Vector3(.135,0,0))

func vertical_drain(x:float,z:float,h:float):
	tube(Vector3(x,.843,z),Vector3(x,h-.381,z),.083,IRON,8)
	for y0 in range(1,ceili(h)-1,2):
		disc(Vector3(x,y0,z),Y,.112,.109,STEEL,8)
		block(x,y0,z-.119,.078,.094,.238,TIN)
	tube(Vector3(x,h-.42,z),Vector3(x,h-.08,z),.097,TIN,8,.197)
	tube(Vector3(x,.901,z),Vector3(x,.412,z+.29),.092,IRON,8)

func sawtooth(w:float,d:float,h:float,count:int,wall:Color,mat:Color,fine:bool):
	var span=d/count
	var rise=minf(1.77,span*.419)
	var slope=atan2(rise,span)
	var pitch=sqrt(span*span+rise*rise)
	for i in count:
		var z=d*.5-i*span
		var cy=h+rise*.5+.142
		if not fine:
			block(0,cy,z-span*.5,w+.697,.184,pitch+.321,mat,Vector3(slope,0,0))
			block(0,h+rise*.5,z-span,w,rise+.183,.162,DUSK)
			block(0,h+rise+.269,z-span,w+.751,.189,.249,IRON)
			block(0,h+.1,z,w+.747,.219,.233,IRON)
			for sign_x in SIDES:
				var x=w*.5*sign_x
				triangle(Vector3(x,h,z),Vector3(x,h+rise+.181,z-span),Vector3(x,h,z-span),wall,X*sign_x)
				line(Vector3(x,h+.251,z-.142),Vector3(x,h+rise+.111,z-span),.154,STEEL)
			for j in range(ceili(w/1.704)):
				block(-w*.48+j*1.704,h+rise*.53,z-span,.126,rise+.16,.277,IRON)
		else:
			for j in range(1,ceili(w/.86)):
				block(-w*.5+j*.86,cy+.106,z-.5*span,.039,.053,pitch+.293,TIN,Vector3(slope,0,0))
			block(0,h+rise*.49,z-span-.098,w,.047,.041,IRON)
			for side in SIDES:
				line(Vector3(w*.5*side,h+.127,z-span+.093),Vector3(w*.5*side,h+rise*.724,z-span*.668),.076,TIN)

func lantern(w:float,d:float,h:float,wall:Color,mat:Color,fine:bool):
	var rise=minf(1.99,d*.192)
	var length=sqrt(d*d*.25+rise*rise)
	var angle=atan2(rise,d*.5)
	for s in SIDES:
		var z=d*.25*s
		if not fine:
			var x=w*.5*s
			triangle(Vector3(x,h,-d*.5),Vector3(x,h+rise,0),Vector3(x,h,d*.5),wall,X*s)
			block(0,h+rise*.5+.143,z,w+.744,.213,length+.648,mat,Vector3(angle*s,0,0))
			block(0,h+.056,(d*.5+.279)*s,w+.833,.163,.222,IRON)
			block(0,h+rise+.578,1.065*s,w*.653,1.383,.115,GLASS)
			block(0,h+rise+.658,1.066*s,w*.664,.071,.223,TIN)
			for j in range(10):
				block(w*.075*(j-4.5),h+rise+.658,1.066*s,.114,1.339,.217,IRON)
		else:
			for j in range(1,ceili(w/.893)):
				block(j*.893-w*.5,h+rise*.5+.254,z,.046,.06,length+.573,TIN,Vector3(angle*s,0,0))
			for t in SIDES:
				block(t*w*.327,h+rise+.718,s*.91,.089,1.409,.163,IRON)
	if not fine:
		block(0,h+rise+.76,0,w*.643,1.305,2.067,BASALT)
		block(0,h+rise+1.477,0,w*.711,.226,2.798,mat)
		block(0,h+rise+1.574,0,w*.699,.077,2.42,STEEL)

func flight(start:Vector3,to:Vector3,wide:float,fine:bool):
	var rise=to.y-start.y
	var horizontal=Vector3(to.x-start.x,0,to.z-start.z)
	var run=horizontal.length()
	var along=horizontal.normalized()
	var across=along.cross(Y).normalized()
	var n=ceili(rise/.243)
	if not fine:
		for i in n:
			var spot=start.lerp(to,(i+.5)/n)
			var a=spot-across*(wide*.5)
			var b=spot+across*(wide*.5)
			line(a,b,.084,STEEL,run/n+.072)
		for s in SIDES:
			var side=across*(wide*.5*s)
			line(start+side-Y*.154,to+side-Y*.154,.125,IRON)
			handrail(start+side,to+side,.973,1.328,OCHRE,.054)
	else:
		for i in range(0,n,2):
			var middle=start.lerp(to,(i+.5)/n)-along*(run/n*.5)+Y*.068
			line(middle-across*(wide*.5),middle+across*(wide*.5),.043,ENAMEL)
		for s in SIDES:
			var offset=across*(wide*.5*s)
			line(start+offset-Y*.071,to+offset-Y*.071,.055,TIN)

func deck(center:Vector3,w:float,d:float,rails:Array,fine:bool):
	for side in SIDES:
		var x=center.x+w*.5*side
		var z=center.z+d*.5*side
		if not fine:
			block(center.x,center.y-.123,z,w+.169,.246,.144,IRON)
			block(x,center.y-.123,center.z,.136,.246,d,TIN)
			if ("front" if side>0 else "back") in rails:
				handrail(Vector3(center.x-w*.5,center.y,z),Vector3(center.x+w*.5,center.y,z),1.038,1.802,OCHRE,.065)
			if ("right" if side>0 else "left") in rails:
				handrail(Vector3(x,center.y,center.z-d*.5),Vector3(x,center.y,center.z+d*.5),1.034,1.735,OCHRE,.065)
		else:
			block(center.x,center.y+.029,z,w,.113,.041,OXIDE)
			block(x,center.y+.033,center.z,.043,.115,d,OXIDE)
	if not fine:
		block(center.x,center.y-.087,center.z,w,.162,d,CAST_DULL)
	else:
		var narrow=minf(w,d)
		var long_edge=maxf(w,d)
		for j in ceili(long_edge/.394):
			var shift=-long_edge*.5+(j+.5)*.394
			if w>d:block(center.x+shift,center.y+.018,center.z,.038,.041,narrow,TIN)
			else:block(center.x,center.y+.018,center.z+shift,narrow,.043,.04,TIN)

const CAST_DULL=Color(.295,.315,.301,.90)

func chimney(x:float,z:float,h:float,r:float,mat:Color,fine:bool):
	var p=Vector3(x,0,z)
	var ring_level=h*.72
	if not fine:
		disc(p+Y*1.258,Y,1.218*r,2.537,CONCRETE,16)
		tube(p+Y*2.31,p+Y*(h-.572),r,mat,20,r*.568)
		for i in range(1,10):
			var t=float(i)/10.
			disc(p+Y*h*t,Y,r*(1.092-.46*t),.154,IRON,20)
		for j in [0,1]:
			var t=.781+j*.115
			tube(p+Y*h*t,p+Y*h*(t+.062),r*(1.071-.453*t),LINEN if j==0 else RED,20,r*(1.042-.453*t))
		disc(p+Y*(h-.572),Y,.74*r,.331,IRON,20)
		disc(p+Y*(h-.277),Y,.668*r,.398,TIN,20)
		disc(p+Y*(h-.07),Y,.574*r,.085,BLACK,20)
		disc(p+Y*(h-.024),Y,.548*r,.029,BLACK,20)
		disc(p+Y*ring_level,Y,1.236*r,.21,IRON,20)
		for level in [.569,1.097]:arc(p+Y*(ring_level+level),X,-Z,r*1.169,.082,OCHRE,20)
		for i in range(10):
			var axis=X*cos(i*TAU/10)+Z*sin(i*TAU/10)
			line(p+axis*r*1.169+Y*ring_level,p+axis*r*1.169+Y*(ring_level+1.111),.074,IRON)
			line(p+axis*r*.752+Y*(ring_level-1.099),p+axis*r*1.178+Y*(ring_level-.123),.112,TIN)
		for side in SIDES:
			var a=p+Y*1.51+X*side*.334+Z*(r*1.084+.174)
			var b=p+Y*(h-.199)+X*side*.334+Z*(r*.69+.151)
			line(a,b,.091,TIN)
		disc(p+Y*(h+.061)+Z*r*.519,Y,.115,.23,SIGNAL,8)
	else:
		var y0=1.846
		var rise=h-2.123
		for i in int(rise/.436):
			var t=i*.436/rise
			var m=p+Y*(y0+rise*t)+Z*lerpf(r*1.084+.174,r*.69+.151,t)
			line(m-X*.334,m+X*.334,.053,STEEL)
		for i in 8:
			var t=(i+.23)*.124
			var at=p+Y*(y0+rise*t)+Z*(lerpf(r*1.084+.174,r*.69+.151,t)-.015)
			arc(at,X,Z,.44,.039,BRASS,7,0.,PI)
			for j in SIDES:
				line(at+X*.435*j,at+X*.435*j-Z*.491,.049,IRON)
		for j in [-.291,0.,.291]:
			var offset=X*j+Z*sqrt(.44*.44-j*j)
			line(p+Y*2.28+Z*(r*1.084+.164)+offset,p+Y*(h-2.06)+Z*(r*.69+.173)+offset,.032,TIN)
		for a in range(10):
			var side=X*cos(a*PI*.2)+Z*sin(a*PI*.2)
			line(p+side*(r*.641)+Y*(h-.611),p+side*(r*.626)+Y*(h-.021),.107,IRON)
func pipe_flange(pos:Vector3,axis:Vector3,r:float,paint:Color,fine:bool):
	var u=Y.cross(axis).normalized() if absf(axis.y)<.97 else X
	var v=axis.cross(u)
	if not fine:
		disc(pos,axis,r*1.279,.172,paint,12)
		disc(pos+axis*.113,axis,r*1.221,.057,BASALT,12)
	else:
		for s in SIDES:bolts(pos+axis*(.147*s),u*s,v,r*1.103,.037,NICKEL,10)

func reservoir(at:Vector3,r:float,h:float,paint:Color,fine:bool,climb:=true):
	k.push(at)
	if not fine:
		disc(Y*.332,Y,r*1.119,.692,CONCRETE,16)
		disc(Y*(h*.5+.281),Y,r,h-.494,paint,20)
		for t in [.131,.381,.691,.928]:
			disc(Y*(t*h),Y,r*1.023,.134,IRON,20)
		tube(Y*h,Y*(h+r*.421),r*1.049,TIN,20,r*.239)
		disc(Y*(h+.472*r),Y,r*.214,r*.139,BASALT,14)
		disc(Y*(h+.562*r),Y,r*.251,r*.079,BRASS,14)
		disc(Y*h,Y,r*1.068,.142,BRIGHT,20)
		var p=Vector3(-r*.711,0,r*.818)
		pipe([p+Y*.311,p+Y*(h-.39),p+Y*(h+.13)-Z*.121,p*.227+Y*(h+r*.433)],r*.056,TIN)
		for j in range(1,5):
			disc(p+Y*h*(j*.215),Y,r*.078,.187,IRON,8)
	else:
		for i in 10:
			var n=X*cos(i*TAU/10)+Z*sin(i*TAU/10)
			for t in [.381,.691,.928]:
				var p=n*r*1.014+Y*h*t
				line(p-Y*.142,p+Y*.142,.061,STEEL)
				disc(p,n,.05,.109,BRASS,6)
		for t in [.24,.538,.82]:
			arc(Y*(t*h),X,-Z,r*1.006,.038,STEEL,20)
		if climb:
			# Share the full climb between the rails. A fixed pitch can
			# otherwise place the last rung above the two stiles.
			var rise=h+.401
			ladder(Vector3(0,.369,r+.151),X,rise,.606,IRON,rise/ceili(rise/.371))
		var t1=Vector3(r*.52,0,r*.937)
		line(t1+Y*.768,t1+Y*(h-.651),.149,TEAL)
		for p in [.093,.332,.589,.815]:disc(t1+Y*maxf(1.134,p*h),Y,.123,.201,COPPER,8)
		var n=Vector3(.521,0,.855)
		var g=n*(r+.031)+Y*h*.537
		disc(g,n,r*.162,r*.09,IRON,12)
		disc(g+n*(r*.067),n,r*.114,.061,LINEN,12)
	k.pop()

func dial(center:Vector3,across:Vector3,r:float,reading:float,live:=false):
	var axis=across.cross(Y).normalized()
	if live:
		# Porcelain scale, machined bezel, gasket, graduation ticks and an
		# independent needle. Only the three riverside gauges use these parts.
		disc(center,axis,r,.143,BASALT,36)
		disc(center+axis*.087,axis,r*.955,.062,BRASS,36)
		disc(center+axis*.121,axis,r*.89,.019,TIN,36)
		disc(center+axis*.133,axis,r*.828,.014,ENAMEL,36)
		var face_at=center+axis*.142
		annulus(face_at,across,Y,r*.835,r*.787,IRON,36)
		annulus(face_at,across,Y,r*.757,r*.742,BASALT,36)
		annulus(face_at,across,Y,r*.329,r*.315,RUST,28)
		bolts(center+axis*.12,across,Y,r*.916,r*.015,TIN,6)
		for step in 41:
			var theta=-2.179+step*.10895
			var dir=Y*cos(theta)+across*sin(theta)
			var tone=RED if step>=34 else BASALT
			var main=step%5==0
			line(face_at+dir*r*(.592 if main else .682),face_at+dir*r*.745,r*(.025 if main else .011),tone)
			if main:numbers(face_at+dir*r*.472+axis*.002,across,Y,str(step/5),.118*r,tone)
		var pointer=k.v.size()
		var needle=Y*cos(reading)+across*sin(reading)
		var cross_arm=across*cos(reading)-Y*sin(reading)
		prism(face_at+axis*.014,cross_arm,needle,[[-r*.043,-r*.18],[r*.043,-r*.18],[r*.008,r*.687],[-r*.008,r*.687]],.011,SCARLET)
		disc(face_at+axis*.013-needle*(r*.187),axis,r*.058,.013,IRON,10)
		k.moving_range(pointer,center.x,-10.-center.y)
		disc(face_at+axis*.021,axis,r*.1,.033,IRON,16)
		disc(face_at+axis*.038,axis,r*.059,.014,BRASS,12)
		return
	disc(center,axis,r,.143,BASALT,16)
	disc(center+axis*.087,axis,r*.92,.061,BRASS,16)
	disc(center+axis*.127,axis,r*.818,.043,LINEN,16)
	var c=center+axis*.16
	for j in range(10):
		var t=PI*(.18+j*.178)
		var u=Y*-cos(t)+across*sin(t)
		line(c+u*r*.59,c+u*r*.77,r*.048,IRON if j<8 else RED)
	line(c,c+(Y*cos(reading)+across*sin(reading))*r*.692,r*.079,OXIDE)
	disc(c,axis,.132*r,.061,BLACK,8)

func truss(x:float,y:float,z:float,w:float,h:float,d:float,mat:Color,fine:bool):
	var span=w*.5
	var c=Vector3(x,y+h,z)
	var n=ceili(w/1.9)
	for side in SIDES:
		var foot=Vector3(x+span*side,y,z)
		var inner=foot+Y*h
		if not fine:
			for f in SIDES:
				var lo=foot+Z*(d*.88*f)
				var hi=inner+Z*(d*.41*f)
				block(lo.x,lo.y+.469,lo.z,1.31,.937,1.115,CONCRETE)
				line(lo,hi,.324,mat)
				line(lo+X*.156,hi+X*.156,.074,TIN)
				line(lo-X*.156,hi-X*.156,.074,TIN)
				line(inner-X*(side*2.98),inner-Y*2.87+Z*(d*.59*f),.166,mat)
			for i in range(0,4):
				var a=foot.lerp(inner,i*.25)
				var b=foot.lerp(inner,(i+1)*.25)
				var r0=lerpf(.88,.41,i*.25)*d
				var r1=lerpf(.88,.41,(i+1)*.25)*d
				line(a-Z*r0,a+Z*r0,.147,IRON)
				line(a-Z*r0,b+Z*r1,.111,mat)
				line(a+Z*r0,b-Z*r1,.111,mat)
			var rail=c+Z*(side*d*.42)
			line(rail-X*(span+.656),rail+X*(span+.656),.266,mat)
			line(rail-X*(span+.617)+Y*1.47,rail+X*(span+.617)+Y*1.47,.222,mat)
			for j in range(n):
				var t0=rail+X*(-span+w*j/n)
				var t1=rail+X*(-span+w*(j+1)/n)
				line(t0+Y*(1.47*(j%2)),t1+Y*(1.47*(1-j%2)),.15,mat)
				line(t0,t0+Y*1.48,.093,mat)
				line(t0+Y*1.47,t0+Y*1.47-Z*(side*d*.421),.132,IRON)
		else:
			for level in range(1,4):
				var dx=inner+Y*(level*.247-1.365)
				block(dx.x,dx.y,dx.z,.487,.122,d*1.037,TIN)
			var top=c+Z*(side*d*.42)
			for j in range(n):
				var node=top+X*(-span+w*j/n)
				block(node.x,node.y+1.423,node.z+side*.116,.313,.322,.063,STEEL)
				block(node.x,node.y+1.41,node.z+side*.153,.093,.085,.033,NICKEL)
			line(top-X*(span+.63)+Y*1.599,top+X*(span+.63)+Y*1.599,.072,BRASS)
	if not fine:
		block(x,y+h-.081,z,w+1.14,.271,d+.331,IRON)
		block(x,y+h+.077,z,w+1.08,.086,d+.267,STEEL)
		block(x,y+h+1.513,z,w+.878,.117,d*.718,IRON)
		# Driver's glazed booth hangs from one end of the crane.
		var px=x+w*.316
		block(px,y+h-1.196,z,2.257,1.863,2.081,mat)
		block(px,y+h-.932,z,2.307,.957,2.132,GLASS)
		for s in SIDES:
			for f in SIDES:
				block(px+s*1.085,y+h-1.013,z+f*1.013,.118,1.161,.111,IRON)
			block(px,y+h-1.001,z+s*1.069,.09,1.149,.087,TIN)
		block(px,y+h-2.098,z,2.413,.215,2.318,IRON)
	else:
		var px=x+w*.316
		for s in SIDES:
			block(px,y+h-1.512,z+1.093*s,2.342,.073,.072,OCHRE)
			block(px-.591,y+h-1.45,z+s*1.084,.086,1.62,.071,IRON)
			for j in 3:block(px+.376+j*.211,y+h-1.791,z+1.071*s,.14,.089,.045,AMBER if j<2 else SIGNAL)
		handrail(c-X*(span+.413)+Z*(d*.53),c+X*(span+.413)+Z*(d*.53),.943,1.42,OCHRE,.043)

func gantry_hook(at:Vector3,drop:float,fine:bool):
	k.push(at)
	if not fine:
		block(0,-.358,0,1.362,.467,1.191,IRON)
		block(0,-drop,0,1.218,.364,.524,RED)
		for x in [-.419,.419]:
			line(Vector3(x,-.339,0),Vector3(x,-drop,0),.068,BLACK)
		arc(Vector3(0,-drop-.364,0),X,Y,.291,.114,OCHRE,10,.5*PI,1.995*PI)
	else:
		for s in SIDES:
			disc(Vector3(.394*s,-.398,0),Z,.33,1.346,CAST_DULL)
			disc(Vector3(.394*s,-drop,0),Z,.212,.714,IRON)
			disc(Vector3(.394*s,-drop,0),Z,.113,.784,BRASS)
	k.pop()
