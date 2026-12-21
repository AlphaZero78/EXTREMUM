extends "res://world/architecture/admission_parts.gd"
## A redundant rail bore now forms the reception chamber. The inner ribs
## and services follow the same ellipse all the way down the hall.

func room():
	terrazzo()
	for j in 4:
		var origin=Vector3(.0,.0,-END if j==0 else -FRONT) if j%2==0 else Vector3(.0,.0,-EAST)
		origin=origin.rotated(Vector3.UP,PI*.5*j)
		if j%2:origin.z=.5
		k.push(origin,PI*.5*j)
		wall(10.004 if j%2 else 12.412,j)
		k.pop()
	barrel()
	for z in VAULT_RIBS:rib(z)
	glazed_roof()
	maintenance()
	for s in [-1.,1.]:
		spine(s)
		hanging_light(s)

func terrazzo():
	# Coloured chips are baked into the matrix of the terrazzo. Only the
	# brass lines and the tile joints have a relief of less than a millimetre.
	k.block(.0,-.091,.5,12.42,.167,10.028,grain(GROUT,.676))
	for j in range(24):
		for i in range(30):
			var dx=12.4/30.
			var dz=10./24.
			var x=dx*(i-14.5)
			var z=dz*(j-11.5)+.5
			var a=mini(29-i,i)
			var b=mini(23-j,j)
			var mat=TERRAZZO
			if mini(a,b)<2:mat=MOSS
			elif a==2 or b==2:mat=ASH
			elif a==3 or b==3:mat=GREENSTONE
			elif b==4 or a==4:mat=grain(TERRAZZO,.88)
			elif a==9 and j>13:mat=MOSS
			elif (i+j)%2==0:mat=grain(TERRAZZO,.957)
			var worn=exp(-pow(x*.517,2.))*exp(-pow((z-2.21)*.486,2.))
			var edge=1.-smoothstep(.0,3.,float(mini(a,b)))
			mat=grain(mat,k.rng.randf_range(.929,1.048)+.067*worn-.125*edge)
			paving(x,0.,z,dx-.009,dz-.009,mat)
			# Bevels run down into a continuous bed of grey mortar.
			top(Vector3(x,.0,z))
			bevel(.0,.0,-.0051,dx-.0028,dz-.0028,.0,dx-.009,dz-.009,grain(mat,.816))
			var seed0=i*43+j*719
			for n in range(4 if mini(a,b)>2 else 2):
				var f=seed0*5.93+n*1.75239
				var sx=.182*sin(f*3.136)
				var sz=.188*cos(f*1.821)
				var span=.0039+.00337*(1.+cos(f*2.09))
				var sample=grain(mat,.68+.31*(1.+sin(f*.194)))
				tri(Vector3(sx-span,sz,.00018),Vector3(sx+span,sz-.0033,.00018),Vector3(sx+span*.52,sz+span*.72,.00018),sample)
			if posmod(seed0,29)==0:
				var sign0=-1. if seed0%2 else 1.
				var limit=Vector2(sign0*.194,.201)
				var corner=limit+Vector2(-sign0*.071,-.126)
				var end=corner+Vector2(-sign0*.129,-.017)
				line2(limit,corner,.000234,.00171,grain(mat,.62))
				line2(corner,end,.000234,.00143,grain(mat,.658))
				line2(corner,corner+Vector2(.015,-.027),.000234,.00094,grain(mat,.62))
			k.pop()
			if a==3 or b==3:
				top(Vector3(x,.0006,z))
				flash(.0,.0,.0,.189,.189,OXIDE,PI*.25)
				flash(.0,.0,.00029,.127,.127,HEMP,PI*.25)
				flash(.0,.0,.00043,.067,.067,GREENSTONE,PI*.25)
				k.pop()
			elif (a>=5 and b>=5 and (i+2*j)%3==0) or b<2:
				for n in 3:
					var sx=x+k.rng.randf_range(-.174,.174)
					var sz=z+k.rng.randf_range(-.174,.174)
					paving(sx,.0003,sz,k.rng.randf_range(.003,.021),.004,grain(mat,.658+n*.294))
	top(Vector3(.0,.00076,.5))
	for edge in [3.,4.]:
		box_rim(0.,0.,.0,12.4*(1.-2.*edge/30.)+.019,10.*(1.-2.*edge/24.)+.019,.02,BRASS)
	for s in [-1.,1.]:
		for x in [2.067,2.477]:panel(x*s,-1.255,.0002,.013,2.488,ANTIQUE)
		for j in 5:
			var x=2.274*s
			var y=-.721-.353*j
			flash(x,y,.00023,.129,.129,HEMP,PI*.25)
			flash(x,y,.0004,.077,.077,OXIDE,PI*.25)
	k.pop()

func maintenance():
	# Slotted spill drain and a removable stone access cover. Both sit under
	# the sole clearance, immediately in front of the public water machine.
	top(Vector3(3.513,.00095,-2.626))
	disc(.0,.0,.0,.179,grain(TIN,.643),40)
	ring_z(.0,.0,.0,.176,.176,.0016,.151,.151,grain(BRONZE,.81),42)
	disc(.0,.0,.0016,.15,grain(MAINS,1.09),40)
	for j in range(-7,8):
		var x=j*.019
		panel(x,.0,.00219,.0094,2.*sqrt(.15*.15-x*x),grain(RIM,.704+.018*sin(j)))
	for a in range(4):
		var dir=Vector2.from_angle(PI*(.25+.5*a))
		disc(dir.x*.162,dir.y*.162,.00182,.006,ANTIQUE,8)
	for i in 17:
		var r=.238+.064*cos(i*11.24)
		var u=TAU*i/17.
		flash(r*sin(u),r*cos(u),.00012,.039,.012,grain(TERRAZZO,.68+.073*sin(i*1.51)),u)
	k.pop()
	# Service plates are recessed and screwed down. Scale remains identical
	# when the foyer is viewed from above or along the ticket counter.
	top(Vector3(-3.723,.001,-.964))
	panel(.0,.0,.0,.807,.381,grain(TERRAZZO,.899))
	box_rim(.0,.0,.00041,.812,.389,.012,grain(BRONZE,.773))
	box_rim(.0,.0,.00052,.776,.351,.005,grain(GROUT,.817))
	for s in [-1.,1.]:
		for t in [-1.,1.]:screw(s*.36,t*.148,.00074,.0081,TIN)
		panel(s*.207,.0,.00051,.099,.026,grain(BASALT,.818))
		panel(s*.207,.0,.00082,.062,.011,grain(BRONZE,.83))
	k.pop()
	for s in [-1.,1.]:
		for j in 3:
			var position=Vector3(s*(1.719+.173*j),.00071,1.02+.224*j)
			top(position,-.12*s)
			for n in 4:
				flash(.011*n,.009*n,.0,.086+.018*sin(n*2.81),.0027,grain(TERRAZZO,.726+.041*n),.209*n)
			k.pop()
	# Brass crest where the queue turns. It lies flush with the public floor.
	top(Vector3(0.,.0012,2.71))
	for ring in [[.696,.013],[.638,.034],[.563,.009]]:
		ring_z(.0,.0,.0,ring[0],ring[0],.0,ring[0]-ring[1],ring[0]-ring[1],ANTIQUE,52)
	for j in 16:
		var a=TAU*j/16.
		flash(.504*sin(a),.504*cos(a),0.,.024,.061,OXIDE,-a)
	ring_z(0.,-.056,.0,.381,.381,.0,.341,.341,GREENSTONE,23,.0,PI)
	ring_z(0.,-.056,.0,.302,.302,.0,.265,.265,OXIDE,23,.0,PI)
	for s in [-1.,1.]:
		line2(Vector2(.057*s,-.017),Vector2(.237*s,-.283),0.,.046,GREENSTONE)
	panel(0.,-.096,.00031,.381,.019,GREENSTONE)
	panel(0.,-.183,.00031,.498,.023,GREENSTONE)
	k.pop()

func wall(w:float,side:int):
	k.block(0.,SPRING*.5-.012,-.081,w,SPRING+.047,.162,MORTAR)
	# A broken-bond pattern. Tiles are individual bevelled faces, retaining
	# real grout lines and the glancing reflection at their upper edges.
	var count=roundi(w/.337)
	var pitch=w/count
	for j in range(15):
		var y=.231+(j+.5)*.166
		var odd=j%2
		for i in range(count+odd):
			var start=maxf(.0,(i-.5*odd)*pitch)
			var end=minf(w,(i+1.-.5*odd)*pitch)
			var x=-w*.5+(end+start)*.5
			var tw=end-start-.005
			if side==0 and absf(x)<2. and y<2.56:continue
			if side==2 and absf(x)<1.01:continue
			var body=JADE if j<7 else BONE_TILE
			if j==7:body=FIR
			var mat=grain(body,k.rng.randf_range(.957,1.051)-.062*exp(-.454*j))
			var d=k.rng.randf_range(.008,.013)
			panel(x,y,d,tw-.009,.15,mat)
			bevel(x,y,.001,tw,.16,d,tw-.009,.15,grain(mat,1.19))
			var index=posmod(i*61+j*127+side*19,71)
			if index<4:
				var chip=Vector3(x+tw*.5-.006,y-.074,d+.00027)
				var lip=chip+Vector3(-.016-.007*index,.002,.0)
				tri(lip,chip,chip+Vector3(.0,.017+.004*index,.0),grain(MORTAR,1.127))
				if index<2:
					var root=Vector2(lip.x,lip.y)
					var knot=root+Vector2(-.082,.083+.014*index)
					line2(root,knot,d+.00038,.00147,grain(mat,.56))
					line2(knot,knot+Vector2(-.041,.021),d+.00038,.00087,grain(mat,.77))
	k.block(.0,.113,.025,w,.229,.048,grain(FIR,.77))
	cornice(.243,.015,w,.049,GREENSTONE,.064)
	cornice(1.565,.017,w,.048,BRASS,.045)
	cornice(1.619,.019,w,.049,FIR,.046)
	cornice(2.788,.007,w,.154,grain(ALABASTER,.846),.081)
	if side%2==0:
		k.block(.0,SPRING+.036,-.073,w,.139,.139,ARCH)
		for i in 64:
			var a=PI*i/64.
			var b=PI*(i+1)/64.
			var p=Vector3((EAST+.048)*cos(a),SPRING+(RISE+.053)*sin(a),-.009)
			var q=Vector3((EAST+.048)*cos(b),SPRING+(RISE+.053)*sin(b),-.009)
			tri(Vector3(.0,SPRING-.015,-.009),p,q,grain(ASHLAR,.885+.008*float((i/4)%3)))
		strap(.0,SPRING,-.014,6.23,3.61,.287,.112,ARCH,56)
		strap(.0,SPRING,.098,5.96,3.345,.058,.037,ALABASTER,56)
		strap(.0,SPRING,.135,5.932,3.309,.028,.021,BRASS,56)
	else:
		for j in range(26):
			var x=(j-12.5)*.381
			rosette(Vector3(x,1.466,.014),.054,.052,grain(BONE_TILE,.838))
			rosette(Vector3(x,1.466,.0145),.027,.025,grain(FIR,1.145))
		# Brass and stone cable conduit with real saddle clips. The boxes
		# run above the seats and route maps, close to the ceiling line.
		for h in [2.687,2.621]:
			k.tube(Vector3(-4.958,h,.068),Vector3(4.958,h,.068),.014,grain(BRONZE,.785),9)
			for i in 11:
				var x=(i-5)*.926
				k.block(x,h,.036,.029,.065,.058,grain(MAINS,1.28))
				k.tube(Vector3(x-.016,h,.068),Vector3(x+.016,h,.068),.019,TIN,8)
		for x in [-3.521,3.433]:
			soft(x,2.65,.064,.154,.203,.099,.019,grain(FIR,1.17))
			outline(x,2.65,.113,.124,.168,.005,.003,BRONZE)
			for sign_y in [-1.,1.]:screw(x,2.65+.066*sign_y,.117,.007,TIN)

func barrel():
	var count=54
	for i in count:
		var a=PI*i/count
		var b=PI*(i+1)/count
		var p=Vector3(EAST*cos(a),SPRING+RISE*sin(a),FRONT+.022)
		var q=Vector3(EAST*cos(b),SPRING+RISE*sin(b),FRONT+.022)
		var offset=Vector3.FORWARD*10.045
		quad(p,q,q+offset,p+offset,grain(ARCH,.814+.018*float((i*17)%7)))
		if i%3==1 and absf(p.x)>1.25:
			k.tube(p,p+offset,.014,grain(GROUT,.746),6)
	for s in [-1.,1.]:
		pipe_z(s*6.106,SPRING-.07,-END,FRONT,.047,ANTIQUE,9)

func rib(z:float):
	strap(0.,SPRING,z-.094,6.214,3.612,.238,.188,grain(ASHLAR,.894),42)
	strap(0.,SPRING,z-.119,6.009,3.412,.079,.238,ALABASTER,42)
	strap(0.,SPRING,z-.088,5.939,3.341,.028,.176,BRONZE,42)
	for j in range(1,21):
		var a=PI*j/21.
		var b=a+.0036
		ring_z(0.,SPRING,z+.095,6.2,3.594,z+.095,6.012,3.415,MORTAR,1,a,b)
		ring_z(0.,SPRING,z-.095,6.2,3.594,z-.095,6.012,3.415,MORTAR,1,a,b)
	for s in [-1.,1.]:
		k.push(Vector3(EAST*s,0.,z),-s*PI*.5)
		k.block(.0,1.47,.151,.293,2.94,.22,ASHLAR)
		k.block(.0,1.47,.271,.225,2.941,.051,grain(BONE_TILE,.74))
		for y in [.148,.299,2.719,2.894]:
			k.block(.0,y,.203,.391,.097,.377,ARCH if y>.4 else MOSS)
			k.block(.0,y+.067,.197,.418,.044,.39,grain(ASHLAR,.91))
		k.block(.0,1.474,.309,.122,2.171,.041,MOSS)
		k.block(.0,1.461,.333,.031,1.968,.016,BRONZE)
		k.pop()

func glazed_roof():
	# Recessed artificial daylight well; staggered blue panes are visible
	# through the steel transoms and the ribs from below.
	var y=6.109
	for s in [-1.,1.]:
		k.block(s*1.13,y,.5,.168,.203,9.839,MAINS)
		k.block(s*1.131,y-.108,.5,.219,.038,9.891,BRONZE)
		k.block(s*.351,y+.048,.5,.054,.146,9.887,MAINS)
		k.block(s*.352,y-.029,.5,.079,.032,9.887,RIM)
	for j in range(1,VAULT_RIBS.size()):
		var a=VAULT_RIBS[j-1]
		var b=VAULT_RIBS[j]
		for n in 3:
			var pos=lerpf(a,b,(n+.5)/3.)
			var d=(b-a)/3.
			for i in range(-1,2):
				k.block(i*.702,y+.12,pos,.699,.036,d,grain(LIGHT_BLUE,.609+.054*((n+j+i)%4)))
			k.block(0.,y+.062,pos+d*.5,2.18,.12,.039,MAINS)

func spine(s:float):
	# Supply and return have different bores, clamps and collar frequencies.
	for n in 3:
		var a=.897+.107*n
		var x=s*5.665*cos(a)
		var y=SPRING+3.022*sin(a)
		var r=[.134,.063,.094][n]
		var mat=[COPPER,RIM,grain(BRONZE,.901)][n]
		pipe_z(x,y,-END,FRONT,r,mat,18)
		for z in VAULT_RIBS:
			pipe_z(x,y,z-.092,z+.092,r*1.28,F.IRON)
			pipe_z(x,y,z-.032,z+.032,r*1.34,COPPER_EDGE)
			k.tube(Vector3(x,y+.086,z),Vector3(s*6.012*cos(a),SPRING+3.402*sin(a),z),.029,F.CAST,8)
		for z in [-3.084,-.83,1.463,4.024]:
			pipe_z(x,y,z-.047,z+.047,r*1.204,BRASS)
			pipe_z(x,y,z-.014,z+.014,r*1.253,ANTIQUE)
	# The tall riser disappears past the wall at the feet of the rib.
	var x=s*5.563
	for j in range(2):
		var z=-4.176+j*.284
		var end=Vector3(s*5.665*cos(.897+j*.107),SPRING+3.022*sin(.897+j*.107),z)
		var path=[Vector3(x,.025,z),Vector3(x,2.901,z)]
		for i in range(1,12):
			var a=(.897+j*.107)*i/12.
			path.append(Vector3(s*5.563*cos(a),SPRING+2.941*sin(a),z))
		path.append(end)
		tubing(path,.074 if j else .101,BRONZE if j else COPPER,13)
		for h in [.231,.826,2.347,2.932]:
			k.drum(x,h,z,.142 if not j else .11,.102,MAINS,13)
			k.drum(x,h,z,.147 if not j else .113,.023,BRASS,13)

func hanging_light(s:float):
	var x=s*2.58
	var z=.198
	var p=Vector3(x,3.588,z)
	k.drum(x,4.79,z,.018,1.852,MAINS,10)
	k.drum(x,5.821,z,.082,.267,MAINS,12)
	k.drum(x,5.704,z,.105,.027,BRASS,13)
	k.drum(x,4.012,z,.041,.149,BRASS,12)
	for j in 2:
		var end=Vector3(x+s*(.972+j*.436),5.191-j*.151,z)
		var anchor=Vector3(end.x,SPRING+3.302*sqrt(1.-pow(end.x/5.911,2.))+.045,z)
		k.wire(Vector3(x,4.046,z),end,.193,.009,BLACKWOOD,7)
		k.tube(end,anchor,.014,ANTIQUE,8)
		k.drum(end.x,end.y,end.z,.026,.051,MAINS,8)
	hood_lamp(p,.397,JADE)
