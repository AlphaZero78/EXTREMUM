extends "res://world/architecture/kit.gd"
## Open facades. Each bay's outer skin stops at the jamb, then the reveal
## splay runs back into the wall to meet a separate sash or door leaf.
const DIM=Color(.574,.361,.194,.70)
const CURTAIN=Color(.622,.332,.178,.70)
const WICK=Color(.95,.607,.291,.7)

func wall_cell(x:float,y:float,w:float,h:float,cx:float,cy:float,open_w:float,open_h:float,wall:Color) -> void:
	var l=x-w*.5
	var r=x+w*.5
	var top=y+h*.5
	var bot=y-h*.5
	var d=cx-open_w*.5
	var e=cx+open_w*.5
	var high=cy+open_h*.5
	var low=cy-open_h*.5
	if d-l>.0001:panel((d+l)*.5,y,0,d-l,h,wall)
	if r-e>.0001:panel((e+r)*.5,y,0,r-e,h,wall)
	if top-high>.0001:panel(cx,(top+high)*.5,0,open_w,top-high,wall)
	if low-bot>.0001:panel(cx,(bot+low)*.5,0,open_w,low-bot,wall)

func arch_frame(px:float,y:float,w:float,rise:float,depth:float,col:Color,wall:Color,light:Color,seed_num:int) -> void:
	var radius=w*.5
	if not fine:
		var last=Vector3(px+radius,y,0.)
		var last_glass=Vector3(px+radius,y,-depth)
		var center=Vector3(px,y,-depth)
		for j in 10:
			var angle=PI*(j+1)/10.
			var pt=Vector3(px+radius*cos(angle),y+rise*sin(angle),0)
			var gl=Vector3(pt.x,pt.y,-depth)
			var back_left=Vector3(last.x,y+rise,0)
			var back_right=Vector3(pt.x,y+rise,0)
			if j==4:tri(last,back_left,pt,wall)
			elif j==5:tri(last,back_right,pt,wall)
			else:quad(last,back_left,back_right,pt,wall)
			tri(center,last_glass,gl,light)
			quad(pt,last,last_glass,gl,grain(wall,.55))
			last=pt
			last_glass=gl
		ring_z(px,y,-depth+.014,radius,rise,-depth+.014,radius-.058,rise-.057,F.IRON,10,0,PI)
		for i in range(1,4):
			var a=PI*i/4.
			k.beam(Vector3(px,y,-depth+.04),Vector3(px+radius*cos(a),y+rise*sin(a),-depth+.04),.038,F.CAST)
		ring_z(px,y,.021,radius+.105,rise+.13,.021,radius,rise,col,10,0,PI)
	else:
		for j in 9:
			var a=PI*j/9.+.011
			var b=PI*(j+1.)/9.-.011
			var lift=.067 if j!=4 else .116
			var t=.142 if j!=4 else .23
			var material=grain(col,.86+float((j*3+seed_num)%7)*.037)
			if j==4:material=grain(PALE,.89)
			ring_z(px,y,lift,radius+t,rise+t,lift,radius,rise,material,2,a,b)
			ring_z(px,y,.001,radius+t,rise+t,lift,radius+t,rise+t,material,2,a,b)
			ring_z(px,y,lift,radius,rise,.001,radius,rise,grain(material,.58),2,a,b)

func shutters(x:float,y:float,w:float,h:float,bw:float,col:Color,index:int)->void:
	var width=minf(w*.4,(bw-w)*.5-.147)
	if width<.19:return
	for sign in [-1.,1.]:
		var ax=x+sign*(w*.5+.124)
		k.push(Vector3(ax,y,.079),-sign*(.108+.064*(index%3)))
		var mx=width*.5*sign
		if not fine:
			k.block(mx,0,0,width,h+.084,.075,col)
		else:
			var n=ceili(h/.17)
			for j in n:
				k.block(mx,h*((j+.5)/n-.5),.041,width*.79,h/n*.89,.036,grain(col,.91+(j%3)*.07),Vector3(.28,0,0))
			box_rim(mx,0,.081,width,h+.043,.043,grain(col,1.27))
			for s in [-1,1]:
				panel(mx,h*.38*s,.089,width,.063,F.INK)
				bolts(mx-width*.28,h*.38*s,.094,width*.56,0,2,.021,BRONZE)
		k.pop()

# The fabric is recessed behind every glazing bar. Its hem is longer
# on the slack side, while the cord draws the middle back to the jamb.
func gathered_curtain(x:float,y:float,z:float,w:float,h:float,seed:int)->void:
	var hi=y+h*.5-.069
	var lo=y-h*.5+.067
	var dye=[CURTAIN,Color(.586,.411,.287,.7),Color(.42,.327,.281,.7)][seed%3]
	for s in [-1.,1.]:
		var edge=x+s*(w*.5-.061)
		var slack=.21+.049*sin(.751*seed+1.17*s)
		var color=grain(dye,.71+.09*s)
		var last=[]
		var pleats=8 if tag=="house" else 5
		for j in pleats+1:
			var t=float(j)/pleats
			var fold_z=z+.007+.006*float(j%2)
			var high=Vector3(edge-s*w*slack*t,hi,fold_z)
			var knot=Vector3(edge-s*w*(.073+.019*s)*t,lo+h*(.269+.037*s),z+.01+.002*(j%2))
			var hem=Vector3(edge-s*w*(slack-.057)*t,lo+.013*sin(5.*t+s),fold_z)
			if j>0:
				var cloth=grain(color,1.116 if j%2 else .895)
				quad(last[0],high,knot,last[1],cloth)
				quad(last[1],knot,hem,last[2],grain(cloth,.91))
			last=[high,knot,hem]
		panel(edge-s*w*.044,lo+h*(.269+.037*s),z+.016,w*.095,.022,grain(COPPER,.74))

func sash_rail(x:float,y:float,z:float,w:float,h:float,depth:float,face:Color)->void:
	# The back is flush with the pane and both ends seat in the perimeter
	# frame. Only the face and the two exposed cheeks need triangles.
	var front=z+depth
	var l=x-w*.5
	var r=x+w*.5
	var top=y+h*.5
	var low=y-h*.5
	var edge=grain(face,.804)
	panel(x,y,front,w,h,face)
	if h>w:
		quad(Vector3(l,low,z),Vector3(l,low,front),Vector3(l,top,front),Vector3(l,top,z),edge)
		quad(Vector3(r,low,z),Vector3(r,top,z),Vector3(r,top,front),Vector3(r,low,front),edge)
	else:
		quad(Vector3(l,top,front),Vector3(r,top,front),Vector3(r,top,z),Vector3(l,top,z),face)
		quad(Vector3(l,low,z),Vector3(r,low,z),Vector3(r,low,front),Vector3(l,low,front),edge)

func glasspane(x:float,y:float,z:float,w:float,h:float,palette:int,light:int,bar:Color) -> void:
	var tint=[F.GLASS,GLAZE,DIM,WICK,F.WINDOW][light]
	var blades=2 if w<1.62 else (3 if w<2.78 else 4)
	if not fine:
		panel(x,y,z,w,h,tint)
		box_rim(x,y,z+.008,w,h,.058,bar)
		for i in range(1,blades):
			var sx=x+w*(float(i)/blades-.5)
			sash_rail(sx,y,z,.049,h,.0605,bar)
		var hy=y+h*(.125 if h>1 else .011)
		sash_rail(x,hy,z,w,.048,.065,bar)
	else:
		var edge=grain(bar,1.58)
		var span=h*(.125 if h>1 else .011)
		bevel(x,y,z+.012,w,h,z+.064,w-.064,h-.064,bar)
		box_rim(x,y,z+.065,w-.064,h-.064,.017,edge)
		for j in range(1,blades):
			panel(x+w*(float(j)/blades-.5),y,z+.065,.018,h-.09,edge)
		panel(x,y+span+.011,z+.067,w-.09,.017,edge)
		if h>1.21:
			panel(x,y-.19*h,z+.027,w-.06,.031,bar)
		if palette%3==1 and w>1.13:
			for j in range(blades):
				panel(x+w*((j+.5)/blades-.5),y,z+.027,.025,h-.09,bar)
		# Curtains lie on the inner side of muntins, never on the wall.
		if light>1 and palette%4 in [0,2]:
			gathered_curtain(x,y,z,w,h,palette)
		elif light>1 and palette%9==3:
			# A roller blind left part way down over a night worker's bunk.
			var amount=.193+.121*float(palette%3)
			panel(x,y+h*(.5-.5*amount)-.048,z+.008,w-.119,h*amount,grain(CURTAIN,.69))
			panel(x,y+h*(.5-amount)-.048,z+.014,w-.105,.034,WALNUT)
			panel(x+w*.27,y+h*(.42-amount),z+.014,.009,.152*h,SHELL)
		if light>=2 and palette%5==1:
			var px=x-w*.19
			var by=y-.5*h+.066
			if tag=="house":
				var pz=z+.122
				lathe(px,by-.058,pz,[[0.,.07],[.027,.068],[.153,.097],[.158,.107],[.185,.107],[.193,.104],[.195,.085]],CLAY,18)
				k.drum(px,by+.133,pz,.087,.01,WALNUT,18)
				k.drum(px,by+.072,pz,.095,.014,PALE,18)
				for j in range(9):
					var a=j*2.399
					var start=Vector3(px,by+.13,pz)
					var lateral=Vector3(.041*cos(a),.0,.029*sin(a))
					var top=start+Vector3(.154*sin(a),.218-.011*j,-.075*cos(a))
					var spine=start.lerp(top,.61)+Vector3.UP*.067
					var mid=start.lerp(top,.59)+Vector3.UP*.046
					var tint_leaf=grain(GREEN,.61+.48*absf(sin(a)))
					quad(start,mid+lateral,top,spine,tint_leaf)
					quad(start,spine,top,mid-lateral,grain(tint_leaf,.72))
			else:
				plaque(px,by+.075,z+.014,.19,.17,.022,WALNUT,.015)
				for j in 3:
					var q=.9*(j-1)
					flash(px+sin(q)*.056,by+.19+.061*cos(q),z+.024,.064,.181,GREEN,-q)
		if light<2 and palette%7==2:
			for j in 3:
				panel(x,y-h*.43+.068*j,z+.017,w-.1,.048,TIN)

func windowed(x:float,y:float,w:float,h:float,bw:float,wall:Color,style:int,sash:Color,light:int,arch:=0.,shutter:=false) -> void:
	var depth=.166 if w<1.5 else .207
	var th=h-arch
	var yy=y-arch*.5
	var top=y+h*.5
	var bot=y-h*.5
	var trim=grain(PALE,.82) if style%3!=0 else grain(SHELL,.84)
	if not fine:
		if arch<=.001:
			bevel(x,y,0.,w,h,-depth,w-.058,h-.057,grain(wall,.55))
			k.block(x,top+.077,.019,w+.32,.15,.178,trim)
		else:
			for side in [-1,1]:
				var xx=x+side*w*.5
				quad(Vector3(xx,bot,0),Vector3(xx,bot+th,0),Vector3(xx,bot+th,-depth),Vector3(xx,bot,-depth),grain(wall,.71))
			paving(x,bot,-depth*.5,w,depth,F.STONE)
		k.block(x,bot-.056,.007,w+.334,.113,.296,F.CONCRETE)
		if style%4==0:
			for s in [-1,1]:panel(x+s*(w*.5+.037),yy,.014,.074,th,trim)
	else:
		if arch<=.001:
			k.block(x,top+.155,.066,w+.391,.041,.157,PALE)
			panel(x,top+.013,.115,w+.19,.03,BASALT)
			if style%3!=0:
				for i in 5:panel(x+(i-2)*w*.187,top+.079,.113,.024,.126,BLUEGRAY)
		for s in [-1,1]:
			k.block(x+s*(w*.5+.035),yy,.034,.072,th,.081,grain(trim,.91))
			if style%3==0:
				k.block(x+s*w*.39,bot-.18,.029,.115,.17,.165,trim)
		k.block(x,bot-.012,.153,w+.38,.032,.052,RIM)
	if arch>.001:arch_frame(x,top-arch,w,arch,depth,trim,wall,F.WINDOW if light>2 else GLAZE,style)
	glasspane(x,yy,-depth,w-.027,th-.02,style,light,sash)
	if shutter:shutters(x,yy,w,th,bw,GREEN if style%2==0 else WINE,style)

func wood_door(x:float,floor_y:float,w:float,h:float,col:Color,pair:=false) -> void:
	var z=-.156
	var y=floor_y+h*.5
	var leaves=2 if pair else 1
	if not fine:
		bevel(x,y,0,w,h,z,w-.137,h-.052,BASALT)
		k.block(x,floor_y-.068,.092,w+.38,.138,.58,F.STONE)
		outline(x,y,.005,w+.271,h+.258,.126,.114,col)
		panel(x,y,z,w-.08,h-.045,SHADE)
		k.block(x,floor_y+h+.19,.077,w+.47,.121,.248,SHELL)
	else:
		box_rim(x,y,.121,w+.25,h+.234,.021,BRONZE)
		box_rim(x,y,.124,w+.116,h+.122,.021,grain(col,1.61))
		for s in [-1,1]:
			plaque(x+s*(w*.5+.25),floor_y+.96,.001,.144,.115,.061,BRONZE)
			disc(x+s*(w*.5+.25),floor_y+.96,.063,.033,F.INK,8)
	for j in leaves:
		var width=(w-.146)/leaves
		var cx=x+width*(j-.5*(leaves-1))
		var inside=cx+width*.295*(1-2*j)
		if not fine:
			plaque(cx,y,z+.024,width-.019,h-.09,.037,col,.025)
			panel(cx,floor_y+h*.672,z+.067,width*.679,h*.41,DIM if pair else WICK)
			box_rim(cx,floor_y+h*.672,z+.071,width*.712,h*.436,.059,WALNUT)
			k.block(cx,floor_y+h*.674,z+.089,.049,h*.366,.058,WALNUT)
			k.block(cx,floor_y+h*.712,z+.089,width*.66,.043,.058,WALNUT)
		else:
			outline(cx,floor_y+h*.226,z+.07,width*.701,h*.327,.039,.033,grain(col,1.39))
			plaque(cx,floor_y+h*.226,z+.071,width*.51,h*.25,.024,grain(col,.85))
			panel(inside,floor_y+h*.435,z+.092,.106,.268,BRONZE)
			k.tube(Vector3(inside,floor_y+h*.435,z+.097),Vector3(inside,floor_y+h*.435,z+.172),.027,GOLD,8)
			k.block(inside-.059*(1-2*j),floor_y+h*.435,z+.171,.157,.042,.036,GOLD)
			k.block(cx,floor_y+.184,z+.115,width*.81,.117,.039,BRONZE)
			# Recessed letter plate and a thumb latch. Small hardware is
			# fitted to the moving leaf rather than hung off the reveal.
			if j==0:
				var post_y=floor_y+h*.36
				k.block(cx,post_y,z+.115,.303,.097,.029,BRONZE)
				panel(cx,post_y,z+.131,.254,.031,SHADE)
				k.block(cx,post_y+.031,z+.144,.27,.036,.052,COPPER,Vector3(.147,0,0))
				for dx in [-.134,.134]:disc(cx+dx,post_y,z+.136,.0083,GOLD,6)
			for sign in [-1,1]:
				plaque(cx-width*.4*(1-2*j),floor_y+h*(.5+.38*sign),z+.067,width*.18,.061,.031,F.INK,.01)
			bolts(cx-width*.309,floor_y+.188,z+.139,width*.207,0.,4,.016,GOLD)

func steps(width:float,z:float,level:float,run:float,number:int,basic:=false) -> void:
	var span=run/number
	for j in number:
		var y=level*(1.-float(j)/number)
		var end=z+span*(j+1)
		if not fine:
			k.block(0.,y*.5-.015,end-span*.5,width,y+.03,span+.007,grain(BLUEGRAY,1.+.056*(j%2)))
			k.block(0.,y-.013,end-span*.5+.014,width+.055,.05,span+.049,F.CONCRETE)
		else:
			paving(0,y+.016,end-.052,width-.046,.058,BRONZE if not basic else TIN)
			var slabs=maxi(2,roundi(width/1.41))
			for i in range(1,slabs):
				paving(width*(float(i)/slabs-.5),y+.015,end-span*.5,.023,span,BASALT)
	if basic:return
	for side in [-1.,1.]:
		var x=side*(width*.5-.16)
		railing(Vector3(x,level,z+.08),Vector3(x,level/number,z+run-.08),.816,.32)

func corner_bond(x:float,z:float,height:float,col:Color) ->void:
	if not fine:
		k.block(x,height*.5,z,.385,height,.362,grain(col,.82))
		k.block(x,.41,z,.5,.82,.447,grain(BASALT,1.19))
		k.block(x,height-.246,z,.441,.34,.432,col)
	else:
		var n=ceili((height-.82)/.42)
		for i in n:
			var t=(height-.82)/n
			var y=.82+(i+.5)*t
			k.block(x,y,z,.493 if i%2==0 else .4,t-.026,.44 if i%2==1 else .404,grain(col,.928+.042*(i%3)))
