extends "res://world/industrial/plots_heat.gd"
## The mining headframe, machine annex and regional works occupy one
## standard plot each. Their frames, service paths and rooflines differ.
func coal_pit(fine:bool):
	hardstand(fine)
	# Timber twin-sheave winding headframe. The uphill leg rests on the
	# foundation of the engine room. Leave the centre clear for a lift.
	var center=Vector3(-1.824,.0,-.958)
	for d in SIDES:
		var foot=center+Z*d*2.471+Y*.326
		var upper=center+Z*d*1.036+Y*12.868
		var heel=foot-X*2.064
		var stay=foot+X*6.47
		if not fine:
			line(heel,upper-X*.975,.451,WALNUT)
			line(foot+X*.856,upper+X*.575,.453,OAK)
			line(stay,upper+X*.834,.418,OXIDE)
			line(foot+X*1.342+Y*3.984,stay+Y*.058,.236,OAK)
			for base in [heel,foot+X*.856,stay]:block(base.x,.719,base.z,1.056,.831,.981,CONCRETE)
			for i in range(5):
				var t=i*.184+.051
				var after=t+.183
				var p=heel.lerp(upper-X*.975,t)
				var q=(foot+X*.856).lerp(upper+X*.575,t)
				var next_p=heel.lerp(upper-X*.975,after)
				var next_q=(foot+X*.856).lerp(upper+X*.575,after)
				line(p,q,.199,OAK)
				line(p,next_q,.146,GREEN_GREY)
				line(q,next_p,.144,PINE)
				if i in [1,3]:line(q,stay.lerp(upper+X*.834,t),.221,IRON)
			line(upper-X*1.894,upper+X*1.994,.357,WALNUT)
			line(upper-X*.193+Y*.123,upper-X*1.447+Y*1.876,.241,IRON)
			line(upper+X*.34+Y*.103,upper+X*1.299+Y*1.894,.241,IRON)
			line(upper-X*1.451+Y*1.899,upper+X*1.304+Y*1.899,.264,STEEL)
			block(upper.x,upper.y+1.953,upper.z,1.307,.691,.567,OXIDE)
			var wheel_center=center+Y*14.844
			line(wheel_center-X*1.869+Z*.697*d,center-X*1.896+Y*.342+Z*.697*d,.076,BLACK)
			line(wheel_center+X*1.787+Z*.675*d+Y*.695,center+X*6.232+Y*3.419+Z*.68*d,.074,BLACK)
			# The service deck has a real opening for the ropes.
			block(center.x,12.69,center.z+1.497*d,4.618,.226,.833,BASALT)
			handrail(center+X*2.301+Y*12.79+Z*1.849*d,center-X*2.301+Y*12.79+Z*1.849*d,1.062,1.223,OCHRE)
			line(heel+Y*.417,center-X*2.064+Z*(-2.471*d)+Y*.733,.242,WALNUT)
		else:
			for i in range(6):
				var p=heel.lerp(upper-X*.975,.05+.172*i)
				block(p.x,p.y,p.z,.563,.258,.53,TIN)
				disc(p+Z*(.239*d),Z,.117,.128,BRASS,7)
			for i in 6:
				var p=stay.lerp(upper+X*.834,.058+.166*i)
				block(p.x,p.y,p.z,.551,.139,.586,BASALT)
				disc(p+Z*.284*d,Z,.094,.076,TIN,8)
				line(p-Z*.464,p+Z*.445,.064,IRON)
			if d>0:
				for side in SIDES:
					line(heel+X*(.402*side)+Z*.336,upper+X*(-.98+.402*side)+Z*.339,.068,IRON)
				for i in 35:
					var u=heel.lerp(upper-X*.983,(i+.373)/35.)
					line(u-X*.396+Z*.329,u+X*.391+Z*.329,.052,STEEL)
		belt_drive(center+Y*14.841+Z*1.641*d,X*d,Y,1.926,OCHRE,OXIDE,fine,12)
	if not fine:
		block(center.x,.391,center.z,4.339,.162,3.08,BLACK)
		block(center.x,.71,center.z-1.139,3.851,.624,.292,TIN)
		disc(center+Y*14.841,Z,.289,4.412,STEEL,14)
		for y in [3.811,7.94,12.347]:
			var t=y/12.84
			var d=lerpf(2.461,1.037,t)
			for x in [-2.064+1.097*t,.856-.284*t]:
				var p=center+Y*y+X*x
				line(p-Z*d,p+Z*d,.249,WALNUT)
		block(4.27,1.244,-1.328,2.688,1.839,5.371,BRICK)
		block(4.133,2.224,-1.268,3.294,.297,5.716,IRON)
		for s in SIDES:
			block(4.327,1.426,-1.328+2.664*s,1.718,.829,.148,WARM)
			disc(Vector3(4.423,3.281,-1.224+s*1.527),Z,1.006,.41,OXIDE,16)
			disc(Vector3(4.423,3.281,-1.224+s*1.803),Z,.638,.13,IRON,14)
		disc(Vector3(4.423,3.281,-1.224),Z,.796,2.861,BASALT,16)
		for x in [-5.321,5.306]:block(x,.602,3.481,.193,.762,2.471,OCHRE)
		for z in [2.948,4.164]:block(.0,.446,z,11.998,.106,.098,STEEL)
		for i in 13:block((i-6)*.948,.36,3.48,.181,.086,2.388,TAR)
	else:
		for j in range(14):
			band_drum(Vector3(4.423,3.281,-2.48+j*.193),.818,.057)
	for i in 3:
		k.push(Vector3((i-1.023)*3.333,.466,3.539))
		if not fine:
			block(0.,.491,0.,2.79,.154,1.689,IRON)
			prism(Vector3.ZERO,X,Y,[[-1.079,.532],[1.079,.532],[1.477,1.829],[-1.477,1.829]],1.679,OXIDE)
			block(.0,1.838,.0,3.036,.125,1.773,BASALT)
			for s in SIDES:
				block(.0,1.183,.863*s,2.604,.123,.117,TIN)
				for x in [-.86,.86]:
					disc(Vector3(x,.241,.61*s),Z,.234,.216,IRON,9)
					disc(Vector3(x,.241,.769*s),Z,.126,.124,STEEL,7)
			for ix in 7:
				for iz in 4:
					var top=2.001+k.rng.randf_range(-.097,.116)-absf(ix-3)*.044
					block((ix-3)*.347,top,(iz-1.5)*.316,.496,.354,.393,k.tint(COAL,.708,1.415),Vector3(k.rng.randf_range(-.42,.42),.16*ix,k.rng.randf_range(-.51,.51)))
		else:
			for dir in SIDES:
				for dx in [-.835,.835]:
					block(dx,1.192,.881*dir,.144,1.27,.081,TIN)
					disc(Vector3(dx,.739,.941*dir),Z,.048,.061,BRASS,7)
				numbers(Vector3(.0,1.507,dir*.883),dir*X,Y,str(27+i),.311,LIGHT_FIBRE)
		k.pop()

func band_drum(p:Vector3,r:float,w:float):
	tube(p-Z*w*.5,p+Z*w*.5,r,STEEL,16,-1.,false)

func repair_annex(fine:bool):
	hardstand(fine)
	# A tram-workshop barrel vault, cast flywheel and belt bay over the
	# door. The service flue connects to the actual powered smoke outlet.
	var c=Vector3(1.033,4.921,-.638)
	chimney(-4.,3.901,14.0,.793,BURNT,fine)
	if not fine:
		block(c.x,2.553,c.z,8.971,4.74,7.81,TRIM)
		block(c.x,.691,c.z,9.312,.774,7.996,CONCRETE)
		for side in SIDES:
			block(c.x+4.521*side,4.833,c.z,.361,.395,8.184,GREEN_GREY)
			block(c.x,.976,c.z+3.94*side,9.03,.196,.192,IRON)
			block(c.x,4.788,c.z+3.948*side,9.045,.347,.191,ZINC)
			for j in range(4):
				var z=c.z+(j-1.5)*1.859
				block(c.x+4.534*side,2.716,z,.161,2.507,1.383,IRON)
				block(c.x+4.621*side,2.742,z,.078,2.362,1.306,WARM if j!=0 else GLASS)
				block(c.x+4.677*side,2.749,z,.13,2.406,.075,TIN)
				for n in 3:block(c.x+4.678*side,2.166+n*.66,z,.116,.075,1.374,TIN)
		for i in range(5):
			var px=c.x+(i-2)*1.923
			block(px,1.126,-4.557,.223,1.97,.277,IRON)
			block(px,2.947,-4.562,1.432,1.94,.132,DUSK)
			for t in SIDES:block(px+.547*t,2.995,-4.669,.137,2.119,.221,IRON)
		for side in SIDES:
			disc(Vector3(-4.613,2.234,-1.173+1.571*side),Y,1.014,3.776,AZURE,16)
			for top in [1.144,3.476,4.163]:disc(Vector3(-4.613,top,-1.173+1.571*side),Y,1.118,.207,IRON,14)
		pipe([Vector3(-4.612,3.256,.278),Vector3(-4.612,3.256,3.323),Vector3(-3.96,3.256,3.873)],.283,TIN,10)
	# Curved roofing is interrupted by a continuous glazed ridge.
	for i in 16:
		var a=i*PI/16.
		var b=(i+1)*PI/16.
		var edge=c+X*cos(a)*4.622+Y*sin(a)*3.163
		var other=c+X*cos(b)*4.622+Y*sin(b)*3.163
		var mat=SKY_GLASS if i in [6,7,8,9] else Color(.128,.307,.353,.40)
		if not fine:
			face(edge-Z*4.086,other-Z*4.086,other+Z*4.086,edge+Z*4.086,mat)
			for dir in SIDES:
				var offset=Z*dir*3.901
				triangle(c+offset,edge+offset,other+offset,WARM if i in [2,3,10,11,12,13] else DUSK,Z*dir)
				line(edge+offset,other+offset,.153,IRON)
				line(c+offset,other+offset,.078,BASALT)
			for arch in range(6):
				var d=Z*(arch-2.5)*1.598
				line(edge+d,other+d,.127,SILVER if i%8 else OCHRE)
		else:
			var mid=edge.lerp(other,.5)
			var raise=(mid-c).normalized()*.011
			line(mid-Z*4.079+raise,mid+Z*4.093+raise,.042,STEEL)
			for side in SIDES:
				var p=c+Z*side*3.998
				line(p+(edge-c)*.718,p+(other-c)*.718,.077,TIN)
	if not fine:
		# Base for the motor and guarded belt face.
		block(2.377,1.014,3.779,5.047,1.436,1.713,CONCRETE)
		block(2.377,3.499,3.878,4.677,4.286,.366,BASALT)
		for s in SIDES:
			block(2.377+s*1.892,1.839,4.182,.379,2.843,.696,LAPIS)
			line(Vector3(2.377+s*1.981,.985,4.163),Vector3(2.377,3.117,4.139),.317,GREEN_GREY)
		disc(Vector3(2.377,3.418,4.129),Z,.589,1.038,IRON,14)
		disc(Vector3(2.377,3.418,4.546),Z,.423,.816,SCARLET,12)
		block(2.377,5.956,4.304,5.137,.176,1.763,ZINC,Vector3(.184,0.,0.))
		for i in 5:
			block(.154+i*1.05,5.784,5.099,.546,.191,.187,SAFFRON)
		pipe([Vector3(-4.,7.923,3.961),Vector3(-4.,7.923,1.872),Vector3(-2.117,6.899,1.794)],.258,IRON,10)
	else:
		for i in 12:
			var a=i*TAU/12.
			var n=X*cos(a)+Y*sin(a)
			line(Vector3(2.377,3.418,4.695)+n*2.077,Vector3(2.377,3.418,4.698)+n*2.312,.134,TIN)
		for s in SIDES:
			ladder(Vector3(-4.612,.433,-.061+1.571*s),X,3.955,.462,OCHRE)
		dial(Vector3(.076,1.466,4.652),X,.265,.488)
		dial(Vector3(4.498,1.466,4.652),X,.265,-.496)
	belt_drive(Vector3(2.377,3.418,4.607),X,Y,2.151,OXIDE,OCHRE,fine,10)
	roll_shutter(-1.735,.321,3.318,2.548,3.448,MIDNIGHT,fine)

func casting_hall(fine:bool):
	hardstand(fine)
	# A fictional industrial foundry. A broad brick cupola, side exhaust,
	# charging gallery and amber floor slots identify hot metal work.
	chimney(-4.,3.9,14.,.782,CLARET,fine)
	k.push(Vector3(-2.459,.0,-1.593))
	var shaft=[[.43,2.73],[1.802,2.686],[2.157,2.41],[4.591,2.428],[5.792,2.727],[7.487,2.353],[8.914,1.67],[10.802,1.282],[11.333,1.278]]
	if not fine:
		disc(Y*.668,Y,2.863,.801,CONCRETE,20)
		for i in range(shaft.size()-1):
			var band=shaft[i]
			var after=shaft[i+1]
			tube(Y*band[0],Y*after[0],band[1],BASALT if i in [1,4,7] else BURNT,20,after[1],false)
			band_y(Y*(band[0]+.038),band[1]+.054,.136,STEEL,20)
		disc(Y*11.379,Y,1.291,.294,IRON,18)
		disc(Y*11.567,Y,.948,.153,BLACK,16)
		for i in 12:
			k.push(Vector3.ZERO,i*TAU/12.)
			block(.0,3.369,2.397,.724,2.409,.22,BASALT)
			block(.0,3.413,2.54,.537,1.943,.118,HEAT)
			for h in [2.861,3.388,3.927]:block(.0,h,2.634,.619,.134,.083,TIN)
			line(Vector3(.604,4.211,2.403),Vector3(.746,5.799,2.773),.105,IRON)
			line(Vector3(.746,5.799,2.773),Vector3(.438,8.931,1.719),.093,IRON)
			k.pop()
		tube(Y*5.264,Y*5.439,3.085,IRON,24)
		ring_guard(Y*5.468,2.974,.816,OCHRE,24)
		pipe([Y*8.81,Y*8.81+Z*2.669,Y*9.743+Z*3.721,Y*9.743+Z*5.47-X*1.558],.468,COPPER,12)
	else:
		annulus(Y*11.65,X,-Z,1.203,.949,BRASS,20)
		ladder(Vector3(-2.884,.427,0.),Z,5.237,.544,TIN)
		for j in range(32):
			var p=X*cos(j*TAU/32.)+Z*sin(j*TAU/32.)
			disc(p*2.747+Y*5.866,p,.071,.149,BRASS,8)
		for n in [1.849,2.452]:pipe_flange(Y*8.81+Z*n,Z,.468,STEEL,true)
	k.pop()
	# Separate open-bay roof. The first bay is left clear for the cart lane.
	if not fine:
		for x in [.824,5.482]:
			for z in [-4.421,-.371,4.113]:
				block(x,3.73,z,.309,7.082,.351,IRON)
				block(x,.92,z,.793,1.224,.738,CONCRETE)
				block(x,6.578,z,.512,.278,.446,SAFFRON)
			block(x,7.036,-.14,.349,.411,9.394,CLARET)
		for z in [-4.421,-.371,4.113]:
			for s in SIDES:
				line(Vector3(3.139+2.259*s,5.521,z),Vector3(3.139+1.047*s,7.241,z),.173,IRON)
				line(Vector3(3.139+2.483*s,7.247,z),Vector3(3.139,8.289,z),.211,OXIDE)
			line(Vector3(.839,7.138,z),Vector3(5.482,7.138,z),.234,STEEL)
		for s in SIDES:
			block(3.151+s*1.368,7.877,-.127,3.167,.167,9.807,IRON_GREY,Vector3(.0,.0,-.384*s))
		block(3.151,8.553,-.127,.522,.217,9.804,OXIDE)
		for i in 6:
			block(5.636,2.204,(i-2.5)*1.467,.172,3.697,1.399,CAST_DULL)
			block(5.773,3.241,(i-2.5)*1.467,.098,.862,1.202,WARM)
		block(3.061,1.011,-4.427,4.723,1.349,.193,BURNT)
		block(3.061,3.546,-4.427,4.711,3.622,.192,DUSK)
		for s in SIDES:
			disc(Vector3(3.141,6.321,s*4.438),Z,.778,.48,IRON,14)
			block(3.141,6.961,s*4.337,1.026,.514,.421,STEEL)
		block(3.158,1.026,1.741,3.713,1.404,3.694,BASALT)
		for j in 3:
			var x=2.081+j*.987
			block(x,1.794,1.723,.728,.194,3.812,IRON)
			block(x,1.883,1.857,.441,.114,3.552,HEAT)
			block(x,1.24,3.663,.411,1.31,.15,HEAT)
			block(x,1.099,3.81,.538,.118,.286,TIN)
		handrail(Vector3(1.218,.398,4.486),Vector3(5.098,.398,4.486),1.179,1.359,OCHRE,.079)
	else:
		for d in range(13):
			var z=-4.634+d*.751
			for s in SIDES:line(Vector3(3.155,8.484,z),Vector3(3.16+2.827*s,7.365,z),.063,TIN)
		for z in [-4.433,-.355,4.103]:
			for x in [.839,5.457]:
				block(x,3.714,z,.489,7.064,.081,STEEL)
		for i in 8:
			block(1.318+i*.521,4.99,-4.558,.062,.091,.036,BRASS)
			block(1.318+i*.521,4.13,-4.533,.051,1.77,.069,TIN)
		for i in 7:block(3.257,1.498,i*.478,.657,.097,.183,COPPER)
	for s in SIDES:fan(Vector3(3.141,6.3,4.713*s),X*s,Y,.758,fine)
