extends "res://world/architecture/admission_parts.gd"
## The artificial well at the far end was a fan vent. Radiating bronze
## muntins still follow the fan geometry, now filled in with opal glass.

func room():
	k.push(Vector3(.0,.0,-END))
	central_bay()
	fanlight()
	station_name()
	k.pop()
	k.push(Vector3(.0,.0,FRONT),PI)
	entrance()
	k.pop()
	for s in [-1.,1.]:
		k.push(Vector3(s*3.553,3.549,-3.852))
		k.tube(Vector3(0.,.23,-.617),Vector3(0.,.23,-.211),.027,BRONZE,10)
		pipe_z(.0,.23,-.635,-.544,.107,MAINS)
		wall_light(.0,.0,.0)
		k.pop()

func central_bay():
	k.block(.0,1.548,.078,4.133,3.103,.146,grain(ASHLAR,.891))
	for side in [-1.,1.]:
		var x=side*1.856
		k.block(x,1.48,.238,.392,2.962,.425,grain(ALABASTER,.843))
		k.block(x,.24,.307,.479,.478,.511,FIR)
		k.block(x,.493,.313,.511,.079,.514,BRONZE)
		k.block(x,.549,.286,.478,.065,.488,BONE_TILE)
		for j in range(-1,2):
			k.block(x+j*.094,1.471,.461,.051,1.747,.061,ALABASTER)
		k.block(x,2.41,.292,.418,.074,.428,BRONZE)
		k.block(x,2.483,.334,.49,.081,.519,grain(ASHLAR,.98))
		k.block(x,2.645,.364,.512,.266,.533,grain(JADE,.911))
		k.block(.0+side*1.363,1.281,.211,.545,2.557,.137,BLACKWOOD)
		for j in 3:
			var pane_y=1.351+(j-1)*.568
			k.block(side*1.356,pane_y,.288,.461,.546,.039,grain(GLAZE,1.18+.057*j))
			outline(side*1.356,pane_y,.308,.479,.561,.016,.018,grain(BRONZE,.724))
			panel(side*1.356,pane_y+.254,.328,.423,.006,grain(RIM,.737))
			for n in range(-1,2):
				k.block(side*1.354+.112*n,pane_y,.321,.017,.563,.033,BRONZE)
		for j in 4:
			k.block(side*1.355,.496+j*.568,.314,.503,.027,.047,grain(WALNUT,1.19))
		k.block(side*1.36,.384,.284,.457,.476,.042,JADE_BLACK)
		outline(side*1.36,.386,.307,.384,.38,.021,.019,BRONZE)
		oval(x,2.188,.489,.149,.144,.053,BRONZE,12,7)
		rosette(Vector3(x,2.186,.52),.044,.061,OPAL)
	dual_door(2.171,2.518,.173,FIR)
	k.block(.0,.038,.308,2.231,.071,.347,grain(BRASS,.74))
	k.block(.0,.016,.515,2.182,.032,.111,GREENSTONE)
	for j in range(6):k.block(.0,.074,.292+j*.032,2.151,.003,.009,grain(MAINS,1.24))
	for side in [-1.,1.]:
		for x in [1.853,1.932]:
			k.block(x*side,1.479,.491,.012,1.715,.009,grain(BONE_TILE,.914))
		for y in [.084,.415,2.634]:
			for dx in [-.143,.143]:screw(side*1.856+dx,y,.563 if y<1. else .632,.012,BRONZE)

func dual_door(w:float,h:float,z:float,paint:Color):
	k.block(.0,h*.5,z,w,h,.138,DARK)
	outline(.0,h*.5,z+.067,w+.098,h+.127,.078,.088,BLACKWOOD)
	for s in [-1.,1.]:
		var x=w*.25*s
		var leaf=w*.5-.031
		var tone=grain(paint,1.18+.051*s)
		k.block(x,h*.5,z+.096,leaf,h-.007,.061,tone)
		outline(x,h*.5,z+.126,leaf-.057,h-.085,.016,.009,grain(tone,1.198))
		soft(x,.221,z+.134,leaf-.102,.298,.024,.026,grain(BRASS,.721),3)
		for dx in [-.394,-.208,.0,.208,.394]:
			for y in [.109,.331]:screw(x+dx,y,z+.146,.0069,grain(BRONZE,.765))
		for i in 12:
			var dx=.361*sin(i*41.92+1.032*s)
			var y=.174+.041*cos(i*6.73)
			flash(x+dx,y,z+.14657,.063+.019*sin(i*1.175),.0014,grain(BRASS,.873),.19*sin(i*1.22))
		soft(x,.658,z+.136,leaf*.793,.389,.026,.037,grain(JADE_BLACK,.762))
		outline(x,.66,z+.148,leaf*.767,.363,.013,.009,grain(ANTIQUE,1.17))
		for j in range(7):
			k.block(x,.517+.047*j,z+.159,leaf*.706,.017,.04,grain(tone,.94+.038*(j%3)),Vector3(.43,.0,.0))
		var wy=h*.639
		var wh=h*.513
		soft(x,wy,z+.136,leaf*.784,wh,.047,.083,grain(BRONZE,.762),6)
		soft(x,wy,z+.158,leaf*.747,wh-.038,.026,.076,grain(FIR,.773),6)
		soft(x,wy,z+.172,leaf*.713,wh-.071,.012,.071,grain(GLAZE,1.364),6)
		# Ribbed translucent panels in a double rebate, irregular edge
		# reflections and ceramic spacers between the two transoms.
		for j in 21:
			var xx=x+(j-10)*.032
			var edge=absf(j-10.)
			var len=wh-.082-.074*smoothstep(8.,11.,edge)
			panel(xx,wy,z+.1789,.011,len,grain(GLAZE,1.241+.226*sin(4.796*j)))
			panel(xx+.004,wy,z+.1798,.0026,len,grain(GLAZE,1.74+.123*sin(j*1.79)))
		for y in [-.154,.154]:
			k.block(x,wy+wh*y,z+.188,leaf*.739,.022,.034,grain(ANTIQUE,.996))
			k.block(x,wy+wh*y+.008,z+.206,leaf*.725,.005,.006,grain(BRONZE,1.082))
			for t in [-1.,1.]:screw(x+leaf*.327*t,wy+wh*y,z+.207,.006,BRASS)
		for t in [-1.,1.]:
			var cx=x+leaf*.366*t
			k.block(cx,wy,z+.179,.012,wh-.177,.021,BLACKWOOD)
			k.block(cx+.006*t,wy,z+.19,.004,wh-.187,.01,grain(BRASS,.70))
		k.block(x,wy-wh*.5+.014,z+.191,leaf*.739,.029,.068,grain(WALNUT,1.263))
		k.block(x,wy-wh*.5+.01,z+.226,leaf*.72,.009,.008,grain(BRONZE,1.093))
		var handle_x=.109*s
		soft(handle_x,1.158,z+.183,.071,.526,.037,.031,BRONZE,3)
		for ht in [.932,1.381]:screw(handle_x,ht,z+.202,.0066,ANTIQUE)
		for ht in [.998,1.319]:pipe_z(handle_x,ht,z+.197,z+.223,.027,BRASS,12)
		tubing([Vector3(handle_x,.991,z+.161),Vector3(handle_x,.991,z+.22),Vector3(handle_x,1.014,z+.242),Vector3(handle_x,1.306,z+.242),Vector3(handle_x,1.331,z+.206),Vector3(handle_x,1.331,z+.173)],.016,COPPER_EDGE,9)
		for y in [.252,1.264,2.165]:
			k.block(s*(.5*w-.038),y,z+.156,.104,.103,.049,MAINS)
			k.drum(s*(.5*w-.028),y,z+.19,.024,.167,BRONZE,12)
			for d in [-.045,.045]:
				k.drum(s*(.5*w-.028),y+d,z+.19,.026,.013,grain(BRASS,.823),11)
				screw(s*(.5*w-.062),y+d*.61,z+.182,.005,BRASS)
		# Overhead hydraulic closer, both pin joints and the link.
		soft(x+.167*s,h-.137,z+.224,.264,.091,.086,.015,MAINS,3)
		var pivot=Vector3(x+.235*s,h-.072,z+.233)
		var end=Vector3(x-.057*s,h-.064,z+.303)
		k.drum(pivot.x,pivot.y,pivot.z,.025,.077,BRONZE,11)
		k.drum(end.x,end.y,end.z,.021,.043,BRONZE,9)
		k.beam(pivot,end,.019,RIM)
		k.beam(end,Vector3(x-.187*s,h-.008,z+.133),.017,TIN)
	k.block(.0,h*.5,z+.154,.019,h-.022,.009,grain(MAINS,.763))
	k.block(0.,h-.122,z+.199,w-.124,.04,.061,BRASS)

func fanlight():
	var y=3.394
	strap(.0,y,.032,2.873,2.453,.281,.183,ARCH,54)
	strap(.0,y,.154,2.669,2.304,.082,.119,grain(ALABASTER,1.078),54)
	strap(.0,y,.248,2.576,2.192,.112,.118,MAINS,54)
	strap(.0,y,.344,2.517,2.133,.037,.058,BRASS,54)
	# Solid light well closes the shaft. Pane colours change slightly over
	# its height to suggest condensation along the old leaded perimeter.
	var levels=[.08,.332,.594,.872,1.]
	for j in range(4):
		for i in range(16):
			var a=PI*i/16.
			var b=PI*(i+1)/16.
			var c=grain(LIGHT_BLUE,1.-.098*j+.039*(int(i+j)%3))
			ring_z(.0,y,.109,2.501*levels[j+1],2.116*levels[j+1],.109,2.501*levels[j],2.116*levels[j],c,4,a,b)
		strap(.0,y,.14,2.509*levels[j+1],2.117*levels[j+1],.051 if j%2 else .032,.077,MAINS,48)
	for i in range(17):
		var a=PI*i/16.
		var ray=Vector3(2.499*cos(a),2.109*sin(a),.0)
		var start=Vector3(.0,y,.217)
		var width=.039 if i%2 else .084
		var mat=MAINS if i%2 else BRONZE
		k.beam(start+.095*ray,start+ray,width,mat,.056)
		if i%2==0:
			k.beam(start+.281*ray+Vector3.BACK*.038,start+.977*ray+Vector3.BACK*.038,.014,BRASS,.027)
		for t in [.341,.592,.865]:
			var node=start+t*ray
			pipe_z(node.x,node.y,.217,.27,.039 if i%2 else .059,BRONZE,9)
	# Stepped six-piece crown and angled keystones over the sign.
	for j in range(-2,3):
		var h=.603-absf(j)*.096
		k.block(.182*j,5.526+.059*h,.267,.179,h,.215,grain(ASHLAR,1.13-.083*absf(j)))
		k.block(.182*j,5.519+.059*h,.381,.046,h-.102,.037,BRONZE)
	for s in [-1.,1.]:
		for j in range(3):
			var x=s*(2.137+.193*j)
			k.block(x,3.576,.221,.183,.303+.093*j,.245,grain(ASHLAR,.965))
			k.block(x,3.584,.357,.067,.129+.071*j,.057,ANTIQUE)
	pipe_z(.0,y,.259,.479,.481,MAINS,44)
	strap(.0,y,.473,.474,.474,.031,.031,BRASS,48,.0,TAU)
	lining_badge(.0,y,.508,.399,JADE_BLACK,OPAL)
	for s in [-1.,1.]:
		k.block(1.362*s,3.364,.323,1.907,.052,.102,BRONZE)

func station_name():
	# Raised enamelling sits in front of the clockwork glass, well above
	# both actors' sightlines. The two inscription groups remain independent.
	k.push(Vector3(0.,2.861,.585))
	soft(0.,0.,0.,4.239,.727,.176,.094,ANTIQUE)
	soft(0.,0.,.089,4.142,.644,.087,.072,JADE_BLACK)
	box_rim(0.,0.,.135,4.012,.539,.016,BRASS)
	box_rim(0.,0.,.136,3.956,.49,.005,TYPE)
	for s in [-1.,1.]:
		var caption="第 七 城" if s<0 else "接 待 处"
		lettering(caption,.948*s-.008,-.017,.138,.394,BLACKWOOD,true,1.493)
		lettering(caption,.948*s,.0,.14,.394,OPAL,true,1.493)
		for y in [-.174,.174]:screw(1.89*s,y,.14,.018,BRASS)
		rosette(Vector3(1.865*s,0.,.14),.03,.051,BRASS)
	line2(Vector2(-.081,-.174),Vector2(.081,.174),.14,.019,TYPE)
	k.pop()

func entrance():
	dual_door(2.21,2.618,.062,JADE)
	strap(.0,2.631,.029,1.384,1.154,.19,.162,ASHLAR,28)
	strap(.0,2.631,.172,1.259,1.043,.077,.081,BRONZE,28)
	for i in 20:
		var a=PI*i/20.
		var b=PI*(i+1)/20.
		var p=Vector3(1.243*cos(a),2.631+sin(a),.063)
		var q=Vector3(1.243*cos(b),2.631+sin(b),.063)
		tri(Vector3(.0,2.631,.063),p,q,grain(GLAZE,1.238))
		if i%2==0:k.beam(Vector3(0.,2.631,.096),p+Vector3.BACK*.034,.027,ANTIQUE)
	for s in [-1.,1.]:
		k.block(1.265*s,1.325,.151,.259,2.658,.302,ASHLAR)
		k.block(1.269*s,1.347,.311,.057,2.375,.047,BRONZE)
		wall_light(1.735*s,2.347,.324)
	enamel_board(Vector3(.0,2.757,.276),1.529,.364,"月 台 方 向",.151)
