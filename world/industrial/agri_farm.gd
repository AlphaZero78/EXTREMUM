extends "res://world/industrial/plots_kit.gd"
## Xiangyang's field station occupies a long plot on the east bank.
## The lane gate is on the north side at (81,40). There is no glass here.
const ROTOR=Vector3(-11.74,7.35,.88)
const EARTH=Color(.379,.257,.171,.024)
const SOIL=Color(.252,.184,.139,.024)
const STRAW=Color(.892,.674,.31,.035)
const MOSS=Color(.459,.571,.228,.035)
const GRASS=Color(.636,.702,.319,.035)
const RUSSET=Color(.614,.162,.083,.35)
const ROUGE=Color(.592,.199,.139,.40)
const WHITEWOOD=Color(.918,.854,.688,.77)

func station(fine:bool):
	if not fine:
		block(0,.041,0,32.54,.31,10.3,SOIL)
		block(-7.143,.153,.0,18.224,.146,10.242,Color(.422,.351,.264,.02))
		block(-2.,.202,.0,3.269,.112,10.32,CONCRETE)
		for s in SIDES:
			block(-.26,.197,s*5.108,32.243,.122,.181,OAK)
			block(16.148*s,.207,.0,.19,.169,10.32,WALNUT)
	# Timber shed in the middle of the site, drying racks to the west.
	k.push(Vector3(-2.,.226,.0))
	barn(fine)
	k.pop()
	wind_pump(fine)
	drying_yard(fine)
	furrows(fine)

func barn(fine:bool):
	var ridge=7.147
	var corners=[Vector2(-3.997,3.52),Vector2(-2.707,6.312),Vector2(0,ridge),Vector2(2.707,6.312),Vector2(3.997,3.52)]
	if not fine:
		block(0,.274,0,7.689,.574,7.463,CONCRETE)
		block(0,2.047,0,7.416,3.162,7.246,WOOD)
		prism(Vector3.ZERO,X,Y,[[-3.694,3.558],[3.694,3.558],[2.588,6.207],[0.,6.981],[-2.588,6.207]],7.255,RUSSET)
		for s in SIDES:
			block(s*3.717,3.453,0,.153,.268,7.448,WHITEWOOD)
			block(0,3.613,s*3.647,7.692,.242,.178,WHITEWOOD)
			block(s*3.729,.621,0,.197,.162,7.369,WALNUT)
	for i in 4:
		var a:Vector2=corners[i]
		var b:Vector2=corners[i+1]
		var mid=a.lerp(b,.5)
		var angle=(b-a).angle()
		var length=a.distance_to(b)
		var tilt=Vector3(.0,.0,angle)
		if not fine:
			block(mid.x,mid.y,0,length+.157,.188,7.999,ROUGE,tilt)
			for d in SIDES:
				block(mid.x,mid.y-.058,d*3.989,length+.224,.248,.173,WHITEWOOD,tilt)
			block(a.x,a.y+.104,0,.113,.11,8.157,WALNUT)
		else:
			for j in range(1,15):
				block(mid.x-.116*sin(angle),mid.y+.116*cos(angle),(j-7.5)*.547,length,.044,.045,TRIM,tilt)
			for d in SIDES:
				block(mid.x,mid.y-.137,d*4.084,length+.093,.067,.034,COPING,tilt)
	if not fine:
		block(0,ridge+.069,0,.283,.149,8.281,TIN)
		for s in SIDES:
			block(3.966*s,3.527,0,.179,.288,8.139,RED)
		# Roof lantern with a ventilated belt and a little rain hood.
		block(.0,ridge+.392,0.,1.599,1.271,1.936,PINE)
		block(.0,ridge+.615,0.,1.613,.823,1.949,BASALT)
		for s in SIDES:
			for d in SIDES:block(.741*s,ridge+.636,.917*d,.171,1.032,.159,WHITEWOOD)
		k.push(Vector3.ZERO,PI*.25)
		tube(Y*(ridge+1.02),Y*(ridge+1.806),1.827,RUSSET,4,.212)
		k.pop()
		disc(Y*(ridge+1.829),Y,.189,.176,BRASS,8)
	else:
		for s in SIDES:
			for j in 4:
				var y=ridge+.334+j*.164
				block(0,y,.988*s,1.458,.091,.166,WHITEWOOD,Vector3(.292*s,0,0))
				block(.817*s,y,0,.143,.087,1.802,WHITEWOOD,Vector3(0,0,-.276*s))
	for side in SIDES:
		k.push(Vector3.ZERO,.0 if side>0 else PI)
		if not fine:
			# A floored hayloft and boarded split door at either end.
			block(0,1.826,3.665,3.773,3.497,.172,TAR)
			for s in SIDES:
				block(s*.839,1.72,3.77,1.621,3.223,.135,RUSSET)
				line(Vector3(s*1.557,3.196,3.867),Vector3(s*.091,.316,3.867),.161,WHITEWOOD)
				for dx in [.049,1.66]:block(s*dx,1.725,3.849,.123,3.335,.119,WHITEWOOD)
				for yy in [.199,3.274]:block(s*.849,yy,3.856,1.649,.145,.144,WHITEWOOD)
				block(s*3.62,1.999,3.66,.224,3.487,.217,WHITEWOOD)
				block(s*2.672,2.282,3.708,1.184,1.47,.153,WHITEWOOD)
				block(s*2.672,2.277,3.788,1.039,1.337,.052,WARM)
				block(s*2.672,2.277,3.837,.067,1.337,.062,IRON)
				block(s*2.672,2.277,3.838,1.059,.076,.068,IRON)
				line(Vector3(s*3.269,3.761,3.693),Vector3(s*2.363,5.947,3.693),.134,WHITEWOOD)
				line(Vector3(s*2.591,6.135,3.687),Vector3(.0,6.842,3.687),.176,WHITEWOOD)
				line(Vector3(s*2.99,3.756,3.687),Vector3(s*1.089,5.917,3.687),.119,PINE)
			block(.0,4.897,3.716,2.113,2.162,.157,WHITEWOOD)
			block(.0,4.877,3.822,1.921,1.983,.09,PETROL)
			sheaf(Vector3(.0,4.832,3.955),X,Y,1.627)
			block(.0,3.952,3.998,2.309,.166,.782,OAK)
			block(.0,6.247,4.181,.217,.293,1.799,WALNUT)
			disc(Vector3(.0,6.163,4.874),X,.213,.339,IRON)
			block(.0,3.505,3.991,.817,.131,.227,AMBER)
			block(.0,3.572,3.831,3.975,.107,.143,BASALT)
		else:
			for s in SIDES:
				for j in 8:
					block(s*(.147+j*.199),1.732,3.841,.021,3.054,.027,OXIDE)
				for n in 8:
					block(s*(1.91+n*.208),2.057,3.634,.03,2.925,.026,PINE)
				block(s*.123,1.341,3.943,.069,.423,.052,IRON)
				block(s*2.672,1.481,3.753,1.402,.096,.352,IRON)
				for j in 3:
					block(s*1.461,.499+j*1.174,3.947,.399,.104,.056,BASALT)
					for e in SIDES:
						disc(Vector3(s*1.46+.119*e,.499+j*1.174,3.984),Z,.031,.042,BRASS,6)
				line(Vector3(.0,5.737,3.757),Vector3(.0,6.143,4.558),.077,IRON)
			for d in SIDES:
				line(Vector3(.0,6.177,4.857+d*.173),Vector3(.0,4.975,4.882+d*.051),.029,TAR)
			arc(Vector3(.0,4.892,4.882),X,Y,.131,.039,RUST,9,PI*.5,1.89*PI)
		k.pop()
		k.push(Vector3.ZERO,PI*.5*side)
		for j in 4:
			var x=(j-1.5)*1.81
			if not fine:
				block(x,2.25,3.763,1.122,1.298,.156,WHITEWOOD)
				block(x,2.231,3.853,.966,1.142,.065,GLASS if j%2==1 else WARM)
				block(x,2.255,3.895,.075,1.161,.054,TAR)
				block(x,2.234,3.898,1.075,.073,.057,TAR)
			else:
				for ix in 6:block(x+(ix-2.5)*.289,1.96,3.722,.021,2.719,.038,WALNUT)
				block(x,1.561,3.767,1.28,.077,.351,WALNUT)
				# A small row of roof hatches along the hayloft.
				if j in [1,2]:
					block(x,4.957,3.451,1.46,1.009,.553,WHITEWOOD)
					block(x,4.957,3.747,1.354,.889,.081,BASALT)
					block(x,5.499,3.32,1.581,.166,1.061,ZINC)
					for t in 5:block(x,4.618+t*.166,3.831,1.334,.046,.075,STEEL)
		k.pop()

func wind_pump(fine:bool):
	# Separate ferrous windwheel spins about its actual shaft at ROTOR.
	var hub=ROTOR-Z*1.01
	var ground=Vector3(hub.x,.214,hub.z)
	if not fine:
		disc(ground+Y*.263,Y,1.99,.569,CONCRETE,16)
		disc(ground+Y*.633,Y,.344,.518,IRON)
		disc(ground+Y*3.012,Y,.132,5.221,LAPIS)
		disc(hub,Z,.307,2.468,IRON)
		block(hub.x,hub.y-.076,hub.z,.849,.625,1.158,RED)
		line(hub,hub+X*2.718-Z*2.211,.134,TIN)
		prism(hub+X*2.58-Z*2.036,X,Y,[[-.7,-.357],[1.29,-.782],[1.29,.782],[-.7,.28]],.098,OXIDE)
		block(hub.x+3.19,hub.y,hub.z-2.036,.184,1.33,.119,WHITEWOOD)
		for s in SIDES:
			for f in SIDES:
				var toe=ground+X*s*1.674+Z*f*1.623
				var top=hub-Y*.19+X*s*.268+Z*f*.263
				block(toe.x,.476,toe.z,.557,.62,.582,CONCRETE)
				line(toe,top,.161,PETROL)
				var b0=ground+X*s*1.674-Z*f*1.623
				var b1=hub-Y*.19+X*s*.268-Z*f*.263
				var c0=ground-X*s*1.674+Z*f*1.623
				var c1=hub-Y*.19-X*s*.268+Z*f*.263
				for j in 4:
					var low=toe.lerp(top,j*.25)
					var up=(j+1)*.25
					var high=toe.lerp(top,up)
					line(low,b0.lerp(b1,up),.078,RED)
					line(low,c0.lerp(c1,up),.071,STEEL)
					if s<0:line(high,c0.lerp(c1,up),.098,IRON)
					if f<0:line(high,b0.lerp(b1,up),.098,IRON)
		pipe([ground+Y*.963,Vector3(-9.022,1.177,-.131),Vector3(-9.022,2.536,-.131),Vector3(-8.9,2.854,.6),Vector3(-8.9,2.854,2.45)],.092,TIN)
	else:
		ladder(Vector3(-11.774,.36,-1.918),X,4.122,.518,STEEL)
		for sign_x in SIDES:
			for sign_z in SIDES:
				for level in range(1,4):
					var p=(ground+X*sign_x*1.674+Z*sign_z*1.623).lerp(hub-Y*.19+X*sign_x*.268+Z*sign_z*.263,level*.25)
					block(p.x,p.y,p.z,.251,.219,.239,IRON)
					disc(p,Z,.064,.299,BRASS,7)
		for j in 5:disc(ground+Y*(j*1.242+.851),Y,.174,.129,STEEL,10)
		for s in SIDES:
			line(ground+Z*.41+Y*.836+X*.51*s,hub+X*.268*s-Y*.293,.058,IRON)
		for t in 3:
			var height=.531+t*1.237
			block(-11.758,height,-1.931,3.114-height*.35,.098,.121,PETROL)
	# Round wooden water tub with hoop iron and a side discharge trough.
	k.push(Vector3(-8.542,.224,2.964))
	if not fine:
		tube(Y*.061,Y*1.961,1.297,OAK,22,1.433)
		for j in [.25,1.01,1.872]:
			band_y(Y*j,1.329+.071*j,.139,BASALT,22)
		disc(Y*1.969,Y,1.336,.025,COOL_GLASS,24)
		annulus(Y*2.,X,-Z,1.467,1.359,PINE,22)
		block(1.976,.431,-.223,1.758,.12,.559,WALNUT)
		for j in SIDES:block(1.967,.577,-.223+j*.269,1.768,.267,.072,WOOD)
	else:
		for j in 22:
			var n=(X*cos(TAU*j/22.)+Z*sin(TAU*j/22.))
			line(n*1.302+Y*.1,n*1.438+Y*1.961,.03,WALNUT)
		wheel(X*1.318+Y*.939,-Z,Y,.231,RED)
	k.pop()

func wheel_mesh(fine:bool):
	if not fine:
		disc(Vector3.ZERO,Z,.396,.426,OXIDE,20)
		disc(Z*.21,Z,.291,.161,ENAMEL,16)
		disc(Z*.308,Z,.137,.109,BRASS,12)
		for size in [1.28,2.363]:arc(-Z*.066,X,Y,size,.059,TIN,36)
		for i in 18:
			var a=TAU*i/18.
			var axis=X*cos(a)+Y*sin(a)
			var across=Y*cos(a)-X*sin(a)
			line(-Z*.066+axis*.211,-Z*.066+axis*2.521,.063,IRON)
			var inner=axis*1.088
			var outer=axis*2.583
			var left=outer-across*.239-Z*.096
			var right=outer+across*.488+Z*.124
			var mat=CREAM if i%3 else RED
			face(inner-across*.108-Z*.082,left,right,inner+across*.183+Z*.093,mat)
			line(left,right,.044,STEEL)
			line(inner-across*.108-Z*.082,left,.057,TIN)
	else:
		annulus(Z*.306,X,Y,.232,.167,BASALT,24)
		bolts(Z*.314,X,Y,.221,.031,NICKEL,9)
		for i in 18:
			var a=TAU*i/18.
			var axis=X*cos(a)+Y*sin(a)
			var across=Y*cos(a)-X*sin(a)
			line(axis*1.901-across*.18-Z*.075,axis*1.908+across*.317+Z*.101,.034,BRASS)
			face(axis*2.296-across*.189-Z*.061,axis*2.404-across*.201-Z*.075,axis*2.397+across*.433+Z*.129,axis*2.282+across*.411+Z*.139,TIN)
func drying_yard(fine:bool):
	# Lockable seed cart, timber airing rack and canvas lean-to.
	k.push(Vector3(-7.535,.227,-.946),-.087)
	if not fine:
		disc(Y*.572,X,.082,1.987,IRON,8)
		block(.0,.651,0.,1.489,.136,2.376,OAK)
		for s in SIDES:
			block(.733*s,.944,0.,.101,.521,2.094,OAK)
			block(.0,.939,s*1.046,1.489,.517,.096,OAK)
			for z in [-.963,.963]:block(.769*s,.924,z,.091,.734,.112,WALNUT)
			line(Vector3(s*.534,.569,.671),Vector3(s*.327,.207,-2.438),.091,PINE)
			block(.0,.878,s*.631,.932,.337,.641,OLIVE)
			block(.0,1.107,s*.631,1.037,.149,.742,IRON)
	else:
		for i in 5:
			for s in SIDES:block(.79*s,.698+i*.116,.0,.023,.027,1.972,TAR)
		block(0,.23,-2.229,.818,.099,.129,BRASS)
	for s in SIDES:
		belt_drive(X*.877*s+Y*.574,-Z*s,Y,.559,TIN,PINE,fine,9)
	k.pop()
	for x in [-15.251,-12.964,-10.637,-8.36]:
		for s in SIDES:
			var p=Vector3(x,.227,-3.783+s*.639)
			var cap=Vector3(x,2.541,-3.783+s*.092)
			if not fine:
				line(p,cap,.113,WALNUT)
				block(x,.336,p.z,.251,.341,.261,CONCRETE)
			else:block(cap.x,cap.y,cap.z,.182,.252,.181,PINE)
	for s in SIDES:
		if not fine:
			for level in range(1,4):block(-11.809,.219+.632*level,-3.783+s*(.638-level*.149),7.617,.079,.071,OAK)
		else:
			for i in 13:
				var x=-15.242+i*.563
				line(Vector3(x,.747,-3.783+s*.472),Vector3(x,2.363,-3.783+s*.137),.024,IRON)
	if not fine:
		block(-11.809,2.433,-3.783,7.776,.169,.243,WOOD)
		for s in SIDES:block(-11.809,2.6,-3.783+.384*s,7.941,.096,.868,OLIVE,Vector3(.262*s,0.,0.))
		for n in range(3):
			var x=-15.101+n*.738
			var z=3.879-.103*n
			tube(Vector3(x,.222,z),Vector3(x,1.113,z),.327,WOOD,12,.312)
			for y in [.339,.975]:band_y(Vector3(x,y,z),.334,.071,TIN,12)
		for s in SIDES:
			block(-15.193+.692*s,.462,.54,.113,.626,2.741,WOOD)
		block(-15.194,.773,.54,1.483,.126,2.695,LAPIS,Vector3(0,0,-.083))
		for i in 3:block(-15.207,.935,-.295+i*.733,1.484,.081,.074,IRON,Vector3(0,0,-.083))
	if fine:
		for i in 6:
			var p=Vector3(-15.17+(i%3)*.354,.22,.34+int(i/3)*.732)
			line(p,p+Y*1.728+X*.286,.041,PINE)
			block(p.x+.281,1.91,p.z,.161,.246,.063,TIN)

func furrows(fine:bool):
	# The walkable headland runs transversely between two banks of raised beds.
	for sx in SIDES:
		var pos=Vector3(9.355,.23,2.529*sx)
		if not fine:
			block(pos.x,pos.y,pos.z,13.311,.153,4.314,EARTH)
			for t in SIDES:
				block(pos.x,pos.y+.129,pos.z+t*2.091,13.478,.231,.115,WOOD)
				block(pos.x+t*6.672,pos.y+.129,pos.z,.123,.225,4.228,WOOD)
			for i in 12:
				var x=3.321+i*1.09
				var tone=k.tint(EARTH,.799,1.139)
				var a=Vector3(x-.498,.285,pos.z-2.032)
				var c=Vector3(x-.281,.481,pos.z-2.032)
				var d=Vector3(x+.281,.488,pos.z-2.032)
				var e=Vector3(x+.498,.285,pos.z-2.032)
				var run=Z*4.061
				face(a,a+run,c+run,c,SOIL)
				face(c,c+run,d+run,d,tone)
				face(d,d+run,e+run,e,SOIL)
				face(a,c,d,e,tone,-Z)
				face(a+run,c+run,d+run,e+run,tone,Z)
		else:
			for i in 9:
				var x=2.772+i*1.658
				for s in SIDES:block(x,.398,pos.z+2.105*s,.117,.453,.116,TAR)
			for i in 12:
				var x=3.326+i*1.09
				for j in 7:
					var z=pos.z-1.845+j*.578
					var a=Vector3(x+k.rng.randf_range(-.31,.33),.471,z)
					var n=k.rng.randf_range(.053,.164)
					block(a.x,a.y,a.z,n,n*.512,n*.871,k.tint(EARTH),Vector3(.231*j,i*.14,.146*i))
	if not fine:
		for z in [-4.727,-.247,.247,4.727]:
			tube(Vector3(2.381,.438,z),Vector3(16.218,.438,z),.056,PETROL,8)
		tube(Vector3(2.388,.439,-4.727),Vector3(2.388,.439,4.727),.079,PETROL,9)
		disc(Vector3(2.379,.686,1.181),Y,.096,.688,STEEL)
		wheel(Vector3(2.379,1.017,1.181),X,-Z,.22,OXIDE)
	else:
		for z in [-4.665,4.665]:
			for x in [3.354,6.611,9.89,13.164]:
				block(x,.686,z,.043,.763,.051,OAK)
				block(x,.981,z,.408,.21,.053,LIGHT_FIBRE)
				var label=1+roundi((x-3.35)/3.26)+(4 if z>0 else 0)
				numbers(Vector3(x,.981,z+.032*signf(z)),X*signf(z),Y,"0"+str(label),.135,BASALT)

func grain_blade(p:Vector3,dir:Vector3,side:Vector3,height:float,bend:float,width:float,tone:Color):
	var a=p+dir*bend*.39+Y*height*.7
	var top=p+dir*bend+Y*height*.61
	var facing=(Y*.867-dir*.417).normalized()
	triangle(p,a-side*width,a+side*width,tone,facing)
	triangle(a-side*width,a+side*width,top,tone.lightened(.056),facing)

func barley(p:Vector3,tangent:Vector3,up:Vector3,leaf:Color,seed:Color,fine:bool,whiskers:bool):
	# The root is physically attached to a raised furrow. Bowed leaves
	# and tapered ears break the horizontal repetition of a crop row.
	var sideways=Vector3(-tangent.z,0.,tangent.x)
	var normal=(sideways*.762+Y*.642).normalized()
	var stem=.008 if fine else .014
	var neck=p+up
	var spine=(Y*.949+X*.24+tangent*.248).normalized()
	var tip=neck+spine*(.147+.027*tangent.x)
	var grain_size=.0145 if fine else .0236
	face(p-tangent*stem,p+tangent*stem,neck+tangent*stem*.628,neck-tangent*stem*.628,leaf,normal)
	var mid=neck+spine*.069
	triangle(neck,mid+tangent*grain_size,mid-tangent*grain_size,leaf.lerp(seed,.711),normal)
	triangle(mid+tangent*grain_size,mid-tangent*grain_size,tip,seed,normal)
	if fine:
		grain_blade(p+up*.36,sideways,tangent,.42,.169,.028,leaf)
		grain_blade(p+up*.614,-sideways,tangent,.286,.146,.021,leaf.lightened(.071))
		if whiskers:
			for sign_x in SIDES:
				for j in 3:
					var root=neck+spine*(.024+j*.029)
					var side=sideways*sign_x
					var grain=root+side*.016+Y*.012
					triangle(root,grain,root+spine*.043,seed,normal)
					triangle(grain,root+spine*.036,grain+Y*.093+side*.013,seed.lightened(.063),normal)
			triangle(tip-tangent*.009,tip+tangent*.008,tip+spine*.071,seed,normal)
	else:
		grain_blade(p+up*.382,sideways,tangent,.373,.204,.022,leaf)
		triangle(neck-sideways*.0128,neck+sideways*.0128,tip+spine*.039,seed,normal)

func seasonal_crop(key:String,fine:bool):
	var seedling=key=="farm_sprout"
	var cut=key=="farm_stubble"
	var base=.126 if cut else .353 if seedling else .843
	var leaf=Color(.547,.442,.278,.035) if cut else MOSS if seedling else Color(.606,.456,.203,.035)
	var tip=Color(.754,.603,.331,.035) if cut else GRASS if seedling else Color(.917,.748,.376,.035)
	var rng=RandomNumberGenerator.new()
	rng.seed=563084 if fine else 563064
	var start=k.v.size()
	for sz in SIDES:
		for row in 12:
			var x=3.32+row*1.09
			var a=Vector3(x,.431,2.527*sz-1.991)
			var count=(51 if fine else 29) if cut else (104 if fine else 70)
			for j in count:
				var t=(j+.376+rng.randf_range(-.329,.351))/count
				var root=a+Z*(3.972*t)+X*rng.randf_range(-.257,.259)
				var high=base*rng.randf_range(.774,1.17)
				var arc_len=.062*sin(t*13.153+row*3.971)
				var slope=Vector3(rng.randf_range(-.111,.226)+arc_len,.996,rng.randf_range(-.164,.15))*high
				var tangent=X*cos(j*2.37)+Z*sin(j*2.37)
				var sideways=Vector3(-tangent.z,0.,tangent.x)
				var stem_paint=k.tint(leaf)
				var glint=k.tint(tip,.869,1.097)
				if cut:
					face(root-tangent*.018,root+tangent*.024,root+slope+tangent*.016,root+slope-tangent*.016,stem_paint)
					triangle(root+slope-tangent*.018,root+slope+tangent*.018,root+slope+Y*.046,glint)
				elif seedling:
					for s in SIDES:
						grain_blade(root,tangent*s,sideways,high,.177+rng.randf_range(.0,.092),.033 if fine else .062,stem_paint if s<0 else glint)
					triangle(root-tangent*.026,root+tangent*.032,root+slope,glint,(Y*.516+tangent).normalized())
				else:
					barley(root,tangent,slope,stem_paint,glint,fine,j%4==0)
	if not cut:k.moving_range(start,.431,-500.)
	if not cut and not seedling:
		for i in 11:
			var x=-15.13+i*.622
			for s in SIDES:
				var p=Vector3(x,.548,-3.783+s*.641)
				var q=Vector3(x+.072,1.817,-3.783+s*.278)
				if not fine:
					tube(p,q,.286,STRAW,7,.097)
					tube(q,q+Y*.412,.087,GRAIN,7,.182)
					disc(q-Y*.069,Y,.141,.072,CLARET,8)
				else:
					for j in 5:
						var dx=(j-2)*.062
						line(p+X*dx+Z*.184*s,q+X*.035+Z*.094*s,.039,PINE)
						line(q+X*dx*.402+Z*.087*s,q+X*dx+Y*.518+Z*.089*s,.021,GRAIN)
