extends "res://world/architecture/facade.gd"
## Pitched zinc roofs. The four slopes of a hip roof meet along real ridges.
## Vents, dormers and standing seams are physical geometry at street distance.

func pitch_sector(a:Vector3,b:Vector3,p:Vector3,q:Vector3,col:Color,seam:float) ->void:
	var low_width=a.distance_to(b)
	var high_width=p.distance_to(q)
	if not fine:
		if high_width<.003:
			tri(a,b,p,col)
			tri(a-Vector3.UP*.12,p-Vector3.UP*.12,b-Vector3.UP*.12,F.IRON)
		else:
			quad(a,b,q,p,col)
			quad(a-Vector3.UP*.12,p-Vector3.UP*.12,q-Vector3.UP*.12,b-Vector3.UP*.12,F.IRON)
		k.beam(a-Vector3.UP*.096,b-Vector3.UP*.096,.213,grain(col,.71))
		k.beam(a,b,.084,grain(RIM,.91))
		var pitch=ceili(low_width/seam)
		var edge=(b-a).normalized()
		var off=maxf(0.,(low_width-high_width)*.5)
		for i in range(1,pitch):
			var s=low_width*i/pitch
			var start=a+edge*s
			var end=p+edge*(s-off)
			if off>.001:
				if s<off:end=a.lerp(p,s/off)
				elif s>low_width-off:end=b.lerp(q,(low_width-s)/off)
			if start.distance_to(end)<.13:continue
			k.beam(start+Vector3.UP*.011,end+Vector3.UP*.011,.041,grain(col,.77))
		k.beam(a+Vector3.UP*.054,p+Vector3.UP*.054,.133,grain(col,.67))
	else:
		var slope=ceili((a.lerp(b,.5)).distance_to(p.lerp(q,.5))/.94)
		for j in range(1,slope):
			var t=float(j)/slope
			var pt=a.lerp(p,t)
			var qt=b.lerp(q,t)
			if pt.distance_to(qt)<.09:continue
			k.beam(pt+Vector3.UP*.01,qt+Vector3.UP*.01,.022,grain(col,.74))
		k.beam(a-Vector3.UP*.122,b-Vector3.UP*.122,.094,grain(col,1.33),.237)

func roof(width:float,depth:float,y:float,rise:float,cut:float,col:Color,wall:Color,over:=.4,seam:=.725) ->void:
	var w=width*.5+over
	var d=depth*.5+over
	var a=Vector3(-w,y,d)
	var b=Vector3(w,y,d)
	var c=Vector3(w,y,-d)
	var e=Vector3(-w,y,-d)
	var p=Vector3(-w+cut,y+rise,0.)
	var q=Vector3(w-cut,y+rise,0.)
	pitch_sector(a,b,p,q,col,seam)
	pitch_sector(c,e,q,p,col,seam)
	if cut>.01:
		pitch_sector(b,c,q,q,col,seam)
		pitch_sector(e,a,p,p,col,seam)
	else:
		if not fine:
			k.beam(b+Vector3.UP*.051,q+Vector3.UP*.051,.148,grain(col,.72))
			k.beam(e+Vector3.UP*.051,p+Vector3.UP*.051,.148,grain(col,.72))
		for j in 2:
			k.push(Vector3(0,0,0),PI*(.5+j))
			var ax=width*.5
			var z=depth*.5
			var lift=rise*over/d
			if not fine:
				tri(Vector3(-z,y-.158,ax),Vector3(z,y-.158,ax),Vector3(0,y+rise-.065,ax),wall)
				k.block(0,y-.044,ax-.071,depth,.214,.144,wall)
				for s in [-1.,1.]:
					k.beam(Vector3(z*s,y+.04,ax+.04),Vector3(0,y+rise-.11,ax+.04),.149,F.IRON)
					k.beam(Vector3(z*s,y+lift-.085,ax),Vector3(0,y+rise-.091,ax),.125,wall,.142)
			else:
				for s in [-1,1]:
					k.beam(Vector3(d*s,y-.103,w+.005),Vector3(0,y+rise-.118,w+.005),.174,grain(col,.57),.125)
					k.beam(Vector3(d*s,y-.184,w+.016),Vector3(0,y+rise-.201,w+.016),.056,grain(SHELL,.8),.142)
			k.pop()
	if not fine:
		k.block(0,y+rise+.028,0,maxf(.175,(w-cut)*2+.123),.156,.22,grain(col,.72))
		k.block(0,y-.197,0,width+.17,.16,depth+.17,grain(wall,.77))
	elif w-cut>.26:
		k.beam(p+Vector3.UP*.111,q+Vector3.UP*.111,.039,RIM)
		var ties=ceili((w-cut)*2/1.34)
		for i in range(ties):k.block(lerpf(p.x,q.x,(i+.5)/ties),y+rise+.067,0,.084,.136,.246,TIN)
	# Galvanized gutter and an exposed timber soffit.
	for j in 2:
		k.push(Vector3.ZERO,PI*j)
		if not fine:
			k.block(0,y-.262,d-.025,width+over*2,.101,.148,F.IRON)
			k.block(0,y-.198,d+.046,width+over*2,.132,.053,TIN)
		else:
			var n=ceili(width/.646)
			for i in n:
				var px=width*((i+.5)/n-.5)
				k.block(px,y-.261,d-over*.64,.104,.164,over+.124,WALNUT)
				if i%3==0:
					k.block(px,y-.251,d-.006,.055,.209,.18,RIM)
					if over>.245:
						k.beam(Vector3(px,y-.472,d-over-.012),Vector3(px,y-.27,d-.043),.047,TIN)
						k.block(px,y-.439,d-over+.017,.091,.156,.067,RIM)
			if width>4.:
				# Short folded ends close the zinc channel from either side.
				for side in [-1.,1.]:
					k.block(side*(w-.052),y-.208,d-.032,.086,.179,.195,RIM)
				for idx in range(1,ceili(width/3.12)):
					var px=-width*.5+idx*3.12
					if px<w-.19:k.block(px,y-.231,d+.014,.102,.176,.166,grain(TIN,1.133))
		k.pop()

func drain(px:float,y:float,z:float,projection:float) ->void:
	if not fine:
		k.tube(Vector3(px,.256,z+.132),Vector3(px,y-.61,z+.132),.088,TIN,7)
		k.tube(Vector3(px,y-.612,z+.132),Vector3(px,y-.24,z+projection),.086,TIN,7)
		k.tube(Vector3(px,.32,z+.124),Vector3(px,.19,z+.48),.096,F.IRON,7)
		k.block(px,.037,z+.525,.323,.191,.384,BASALT,Vector3(.047,0.,.0))
	else:
		k.tube(Vector3(px,.217,z+.41),Vector3(px,.194,z+.478),.108,RIM,9)
		k.tube(Vector3(px,.194,z+.478),Vector3(px,.192,z+.483),.082,SHADE,9)
		for j in range(ceili((y-.61)/1.82)):
			var h=.52+j*1.82
			k.drum(px,h,z+.132,.104,.102,COPPER,7)
			k.block(px,h,z+.053,.23,.075,.132,F.CAST)

func chimney(x:float,z:float,base:float,h:float,stone:=false,stacks:=2) ->void:
	var col=BASALT if stone else SOOT
	var width=.31+stacks*.337
	var top=base+h
	if not fine:
		k.block(x,base+h*.48,z,width,h,.64,col)
		k.block(x,top-.361,z,width+.096,.137,.74,grain(col,1.28))
		k.block(x,top-.134,z,width+.15,.166,.759,BASALT)
		k.block(x,top-.02,z,width+.22,.098,.84,F.CONCRETE)
		k.block(x,base+.107,z,width+.21,.318,.91,TIN)
		for i in stacks:
			var px=x+.337*(i-.5*(stacks-1))
			k.drum(px,top+.184,z,.149,.367,CLAY,8,.131)
			k.drum(px,top+.352,z,.165,.132,grain(CLAY,.8),8)
			k.drum(px,top+.42,z,.118,.017,SHADE,8)
	else:
		for s in [-1,1]:
			k.block(x+width*.5*s,top-.22,z,.073,.112,.648,OAK)
			k.block(x,base+.306,z+s*.302,width+.118,.058,.095,COPPER)
		for i in range(1,int(h/.204)-1):
			var hy=base+.206*i
			if hy>top-.43:continue
			for s in [-1,1]:
				k.block(x,hy,z+s*.321,width+.006,.027,.015,grain(col,1.29))
				k.block(x+s*width*.5,hy,z,.014,.027,.69,grain(col,1.23))

func flue(x:float,z:float,base:float,h:float,r:float,col:Color) ->void:
	if not fine:
		k.drum(x,base+h*.5,z,r,h,col,9)
		k.drum(x,base+.049,z,r*1.41,.24,TIN,9,r*1.23)
		k.drum(x,base+h-.057,z,r*1.214,.144,F.INK,10)
		k.drum(x,base+h+.183,z,r*1.98,.142,col,10,r*.7)
	else:
		for i in range(3):
			var v=TAU*i/3
			k.block(x+cos(v)*r,base+h+.064,z+sin(v)*r,.056,.23,.052,TIN)
		for y in [base+.22,base+h-.229]:
			k.drum(x,y,z,r*1.17,.07,BRONZE,10)

func dormer(x:float,y:float,z:float,w:float,h:float,d:float,roof_col:Color,wall:Color,kind:int,lit:int) ->void:
	k.push(Vector3(x,y,z))
	if not fine:
		k.block(0,h*.498,-d*.5-.142,w,h+.03,d-.29,grain(wall,.81))
		for s in [-1,1]:
			k.block(s*(w*.5-.013),h*.5,-d*.5,.095,h,d,wall)
		wall_cell(0,h*.5,w,h,0,h*.53,w*.713,h*.67,wall)
		k.block(0,.061,.046,w+.157,.137,.154,F.CAST)
	windowed(0,h*.53,w*.713,h*.67,w,wall,kind,F.IRON,lit)
	if kind%2==0:
		k.push(Vector3(0,0,-d*.5),PI*.5)
		roof(d,w,h+.066,w*.31,0,roof_col,wall,.147,.441)
		k.pop()
	else:
		if not fine:
			k.block(0,h+.117,-d*.5,w+.25,.117,d+.417,roof_col,Vector3(.14,0,0))
			k.block(0,h+.014,.188,w+.286,.102,.106,F.INK)
		else:
			for j in [-1,0,1]:k.block(j*w*.43,h+.178,-d*.5,.046,.055,d+.44,TIN,Vector3(.14,0,0))
	k.pop()

func balcony(x:float,y:float,z:float,w:float,d:float,slatted:=false) ->void:
	k.push(Vector3(x,y,z))
	if not fine:
		k.block(0,0,d*.456,w,.126,d*1.091,grain(F.STONE,.86))
		k.block(0,-.078,d,w+.077,.151,.134,BASALT)
		for s in [-1.,1.]:
			k.beam(Vector3(s*w*.415,-.64,.037),Vector3(s*w*.415,-.107,d*.813),.117,F.IRON)
	else:
		k.block(0,.028,d+.032,w+.118,.053,.122,RIM)
	if slatted and not fine:
		k.block(0,.477,d-.093,w-.102,.782,.078,LAPIS)
	elif slatted:
		var n=ceili(w/.21)
		for j in n:k.block(w*((j+.5)/n-.5),.487,d-.051,.044,.657,.041,grain(LAPIS,1.36))
	railing(Vector3(-w*.49,0,d),Vector3(w*.49,0,d),.97)
	for s in [-1,1]:
		railing(Vector3(s*w*.49,0,.101),Vector3(s*w*.49,0,d),.97)
	k.pop()

func brace(x:float,y:float,z:float,depth:float,paint:Color,offset:=.86) ->void:
	if not fine:
		k.block(x,y-.12,z+depth*.5,.095,.126,depth,paint)
		k.block(x,y-offset*.5,z+.051,.112,offset,.124,paint)
		k.beam(Vector3(x,y-offset+.05,z+.074),Vector3(x,y-.11,z+depth*.884),.082,paint)
	else:
		k.block(x,y-.2,z+depth*.875,.133,.063,.189,BRONZE)
		k.block(x,y-offset*.78,z+.094,.148,.205,.066,BRONZE)
		bolts(x,y-offset*.73,z+.129,0,-.067,2,.022,GOLD)

func stoop(x:float,z:float,level:float,w:float,h:float,depth:float,col:Color,step_count:=3) ->void:
	k.push(Vector3(x,0,z))
	steps(w,0.,level,depth,step_count,true)
	for s in [-1,1]:brace(s*(w*.5-.18),h,0,depth,grain(col,.76),.944)
	var rise=depth*.23
	if not fine:
		k.block(0,h+rise*.5,depth*.5,w+.24,.135,depth+.23,col,Vector3(.226,0,0))
		k.block(0,h-.014,depth+.118,w+.293,.14,.114,F.IRON)
		k.block(0,h+rise+.074,.083,w+.391,.147,.211,F.IRON)
	else:
		for i in 5:k.block((i-2)*(w+.18)*.235,h+rise*.5+.079,depth*.5,.035,.053,depth+.23,TIN,Vector3(.226,0,0))
		k.block(0,h-.085,depth+.136,w+.292,.042,.102,COPPER)
	k.pop()
