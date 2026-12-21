extends "res://world/forge.gd"
## Modular vernacular of Huifeng: brick bays, zinc roofs, soot-black steel.
## All facades face +Z. Roof, steel and glass age independently.

func window(x: float,y: float,z: float,w: float,h: float,light: bool,industrial:=false) -> void:
	block(x,y,z,w+0.18,h+0.16,0.105,INK)
	block(x,y,z+0.066,w,h,0.041,tint(WINDOW,0.75,1.0) if light else tint(GLASS))
	if detail>=1:
		block(x,y-h*0.5-0.093,z+0.049,w+0.35,0.11,0.25,CONCRETE if not industrial else CAST)
		block(x,y,z+0.10,0.068,h,0.073,IRON)
		block(x,y+h*0.135,z+0.10,w,0.064,0.073,IRON)
		if industrial:
			block(x,y-h*0.196,z+0.1,w,0.068,0.077,IRON)
			for s in [-1,1]:
				block(x+w*0.25*s,y,z+0.1,0.056,h,0.077,IRON)
	elif industrial:
		block(x,y,z+0.092,0.075,h,0.065,IRON)

func entrance(x: float,z: float,wide:=false) -> void:
	var w = 3.4 if wide else 1.42
	var h = 3.8 if wide else 2.29
	block(x,h*0.5,z,w+0.36,h+0.32,0.18,INK)
	block(x,h*0.5,z+0.103,w,h,0.09,BLUE if wide else WOOD)
	for j in (2 if wide else 1):
		var u=x+(j-0.5)*w/2.0 if wide else x
		block(u,h*0.65,z+0.155,w*0.36,0.51,0.045,WINDOW)
		if wide:
			beam(Vector3(u-w*0.21,0.2,z+0.2),Vector3(u+w*0.21,2.0,z+0.2),0.09,IRON)
	block(x,h+0.27,z+0.48,w+0.6,0.14,1.2,ROOF,Vector3(0.13,0,0))
	block(x,h+0.52,z+0.15,w+0.45,0.13,0.31,CAST)
	block(x,h+0.18,z+0.8,0.61,0.12,0.10,WINDOW)
	if wide: block(x,h*0.5,z+0.21,0.12,h,0.10,INK)

func roof(w: float,h: float,d: float,rise: float,surface: Color,wall: Color) -> void:
	var angle=atan2(rise,d*0.5)
	var len=sqrt(rise*rise+d*d*0.25)+0.73
	for s in [-1,1]:
		var x=w*0.5*s
		tri(frame*Vector3(x,h,-d/2),frame*Vector3(x,h+rise,0),frame*Vector3(x,h,d/2),wall,frame.basis.x*s)
		block(0,h+rise*0.5,0.25*d*s,w+0.9,0.236,len,surface,Vector3(angle*s,0,0))
		block(0,h-0.07,s*(d*0.5+0.27),w+0.94,0.235,0.21,INK)
		block(0,h-0.42,d*0.5*s,w+0.21,0.21,0.26,wall.lightened(0.14))
		if detail>0:
			for j in range(1,int(w)):
				block(j-w/2.0,h+rise*0.5+0.124,0.25*d*s,0.043,0.064,len,tint(CAST),Vector3(angle*s,0,0))
	block(0,h+rise+0.105,0,w+1.0,0.24,0.28,CAST)

func balcony(x: float,y: float,z: float,w: float) -> void:
	block(x,y,z+0.48,w,0.16,1.17,STONE)
	block(x,y+.556,z+1.02,w,.968,.1,BLUE)
	block(x,y+1.06,z+1.02,w+0.12,0.081,0.17,INK)
	for s in [-1,1]:
		block(x+s*w/2,y+.556,z+.54,.076,.968,1.05,CAST)
		beam(Vector3(x+s*w*.41,y-.516,z),Vector3(x+s*w*.41,y-.054,z+.855),.113,IRON)

func home(width:=12.2,depth:=8.5,floors:=3,wall:=BRICK,style:=0) -> void:
	var h=0.79+floors*2.89
	block(0,0.03,0,width+0.48,1.45,depth+0.52,STONE)
	block(0,h*0.5+0.12,0,width,h-0.19,depth,wall)
	var bays=max(3,roundi(width/2.78))
	for s in [0,1]:
		push(Vector3.ZERO,s*PI)
		var z=depth*0.5
		for i in bays:
			var x=width*((i+0.5)/bays-0.5)
			for level in floors:
				var y=2.03+2.89*level
				if level==0 and i==int(bays*0.5) and s==0: entrance(x,z)
				else:
					window(x,y,z,1.24,1.57,rng.randf()>0.49)
					if i==1 and level>0 and style==2: balcony(x,y-1.04,z,2.76)
		for t in [-1.0,1.0]:
			block(t*(width*0.5-0.18),h*0.48,z+0.062,0.38,h*0.97,0.12,wall.darkened(0.21))
			if detail>0:
				drum(t*(width*0.5-0.66),h*0.49,z+0.16,0.083,h*0.974,CAST,6)
		if style==1 or floors>=4:
			block(0,h-2.75,z, width+0.18,0.16,0.19,CREAM)
		pop()
		push(Vector3.ZERO,PI*0.5+s*PI)
		for j in floors:
			for i in [-1,1]:
				window(i*depth*0.236,2.02+j*2.89,width/2,1.04,1.34,rng.randf()>0.74)
		pop()
	var rise=depth*(0.255 if floors<=3 else 0.16)
	roof(width,h,depth,rise,[ROOF,TEAL,CAST][style%3],wall)
	for i in range(1+int(width/11)):
		var x=(i*1.0-0.45)*width*0.52
		block(x,h+rise+0.22,-0.83,0.94,2.8,0.72,BRICK2)
		block(x,h+rise+1.59,-0.83,1.09,0.16,0.9,STONE)
		block(x,h+rise+1.7,-0.83,0.58,0.11,0.44,BLACK)
	if style==1:
		for j in [-1,1]:
			var px=width*0.25*j
			block(px,h+0.6,depth*0.235,2.22,1.48,1.55,wall)
			window(px,h+0.94,depth*0.235+0.781,1.21,0.7,rng.randf()>0.39)
			block(px,h+1.44,depth*0.235,2.59,0.12,1.81,IRON,Vector3(0.19,0,0))

func hall(w: float,d: float,h: float,wall:=BRICK,cap:=ROOF,saw:=false) -> void:
	block(0,0.0,0,w+0.44,1.44,d+0.49,CONCRETE)
	block(0,h*0.5,0,w,h,d,wall)
	for side in 4:
		push(Vector3.ZERO,side*PI*0.5)
		var width=w if side%2==0 else d
		var z=d*0.5 if side%2==0 else w*0.5
		var bays=max(3,roundi(width/3.25))
		var bw=width/bays
		var gate=int(bays/2)
		for j in range(bays+1):
			var x=bw*j-width*0.5
			block(x,h*0.5,z,0.38,h+0.26,0.39,wall.darkened(0.14))
			block(x,0.7,z,0.65,1.4,0.58,STONE)
			block(x,h-0.6,z,0.58,0.25,0.6,CONCRETE)
			if j==bays: continue
			if j==gate and (side==0 or side==2) and width>=9:
				entrance(x+bw/2,z,true)
				if h>=7.5: window(x+bw/2,h-1.8,z,bw-0.8,1.15,false)
			else:
				window(x+bw/2,h*0.512,z,bw*0.694,h*0.57,rng.randf()>0.48,true)
				block(x+bw*0.5,h*0.81,z,bw*0.83,0.18,0.31,IRON)
		block(0,h-0.32,z,width+0.32,0.19,0.28,CAST)
		pop()
	if saw:
		var count=max(2,roundi(d/4.65))
		var span=d/count
		for j in count:
			var z=d*0.5-j*span
			block(0,h+0.73,z-span*0.5,w+0.8,0.24,span+0.56,cap,Vector3(atan(1.58/span),0,0))
			block(0,h+0.66,z-span,w,1.69,0.2,GLASS)
			for s in [-1,1]:
				var x=w*0.5*s
				tri(frame*Vector3(x,h,z),frame*Vector3(x,h+1.55,z-span),frame*Vector3(x,h,z-span),wall,frame.basis.x*s)
			for k in range(0,int(w),2):
				block(k-w*0.5,h+0.66,z-span,0.087,1.52,0.31,IRON)
	else:
		roof(w,h,d,1.7,cap,wall)
		block(0,h+2.01,0,w*0.61,1.33,2.31,GLASS)
		block(0,h+2.7,0,w*0.645,0.16,2.78,cap)
		for j in range(int(w*0.3)):
			block(j*2-w*0.26,h+2.03,0,0.12,1.28,2.46,IRON)
func stack_pipe(x: float,z: float,h: float,r: float,painted:=false) -> void:
	drum(x,1.16,z,r*1.28,2.32,STONE,12)
	drum(x,h/2.0,z,r,h,IRON if painted else BRICK2,16,r*0.56)
	for k in 9:
		var t=k/9.0
		drum(x,h*t,z,r*(1.06-0.44*t),0.2,CAST,16)
	for k in 2:
		var t=0.79+k*0.135
		drum(x,h*t,z,r*(1.02-0.44*t),h*0.067,RED if painted else CREAM,16,r*(0.997-0.44*t))
	drum(x,h-0.25,z,r*0.69,0.61,INK,16)
	drum(x,h+0.067,z,r*0.55,0.05,BLACK,16)
	var level=0.74*h
	drum(x,level,z,r*1.17,0.21,CAST,16)
	for y in [0.55,1.11]:
		ring(Vector3(x,level,z),r*1.14,y,0.068,INK)
	for k in 12:
		var a=k*TAU/12.0
		block(x+r*1.14*cos(a),level+0.6,z+r*1.14*sin(a),0.059,1.19,0.059,INK)
	var low=z+r*1.03
	var high=z+r*0.63
	for s in [-1,1]:
		beam(Vector3(x+0.28*s,1.2,low),Vector3(x+0.28*s,h-0.3,high),0.067,IRON)
	for k in range(3,int(h*2)):
		block(x,k*0.5,lerpf(low,high,k*0.5/h),0.65,0.045,0.08,STEEL)
	drum(x,h+0.22,z+r*0.43,0.11,0.35,FIRE,6)

func tank(p: Vector3,r: float,h: float,paint: Color) -> void:
	push(p)
	drum(0,0.26,0,r*1.11,0.56,STONE,12)
	drum(0,h*0.5,0,r,h,paint,16)
	drum(0,h+0.33,0,r*1.012,0.67,CAST,16,0.18*r)
	for j in [0.19,0.6,0.9]:
		drum(0,j*h,0,r*1.029,0.132,IRON,16)
	drum(0,h+0.79,0,r*0.19,0.37,INK)
	drum(0,h*0.5,r*1.1,r*0.055,h+0.17,STEEL,6)
	tube(Vector3(0,h,r*1.11),Vector3(0,h,0),r*0.056,CAST,6)
	pop()

func boiler() -> void:
	hall(17,12,9.4,BRICK,ROOF)
	for i in [-1,1]:
		stack_pipe(i*4.3,-8.8,29+i*1.5,1.93,i>0)
		tube(Vector3(i*4.3,5.3,-8.8),Vector3(i*4.3,4.77,-3.8),1.08,IRON,10)
		for j in 2:
			var x=8.9*i
			var z=0.3+3.1*j
			drum(x,3.24,z,0.42,6.48,CAST,8)
			tube(Vector3(x,6.48,z),Vector3(6*i,6.48,z),0.406,CAST)
			for y in [1.0,3.1,5.8]: drum(x,y,z,0.49,0.16,BRASS,8)
	push(Vector3(-3.5,0,7.1))
	block(0,1.65,0,7.7,3.3,3.14,BRICK2)
	block(0,3.48,0,8.16,0.34,3.6,ROOF,Vector3(0.092,0,0))
	for i in 3:
		block((i-1)*2.39,1.47,1.6,2.16,2.56,0.16,IRON)
		block((i-1)*2.39,1.48,1.702,1.64,1.79,0.092,FIRE)
		for k in [-1,0,1]:
			block((i-1)*2.39+k*0.51,1.48,1.777,0.08,1.9,0.065,INK)
	pop()
	tank(Vector3(11.42,0,-4.2),2.41,6.7,BLUE)
	tank(Vector3(11.71,0,1.3),2.17,5.6,CAST)

func pump() -> void:
	hall(11.2,12.5,6.1,BRICK2,TEAL,true)
	tank(Vector3(-3.6,0,-8),2.3,10,TEAL)
	for i in 3:
		var z=-4+i*3.47
		block(8,0.29,z,5.7,0.77,2.74,STONE)
		tube(Vector3(3.99,2.65,z),Vector3(10.54,2.65,z),0.64,CAST,12)
		tube(Vector3(10.28,2.65,z),Vector3(12.1,-0.79,z),0.69,IRON,12)
		for x in [6.51,8.08,9.82]:
			tube(Vector3(x,2.65,z),Vector3(x+0.18,2.65,z),0.788,BRASS if i==1 else IRON,12)
		drum(8,3.39,z,0.25,1.59,CAST,10)
		ring(Vector3(8,4.2,z),0.61,0,0.089,RED)
		block(8,4.2,z,1.24,0.059,0.065,RED)
	block(11.92,-0.82,0,1.45,0.65,12.29,CAST)
	for j in 20: block(12.64,-0.44,(j-10)*0.58,0.12,1.0,0.17,INK)
	for i in range(6):
		block(-11+i*1.02,0.65,-1.3,0.72,1.3,3.71,tint(CAST))

func turbine() -> void:
	hall(11.8,9.2,7.1,PLASTER,TEAL,true)
	for i in [-1,1]:
		var x=7.4*i
		block(x,1.71,0,2.61,3.44,4.91,CAST)
		for k in range(10): block(x,1.88,(k-4.5)*0.45,3.0,2.73,0.13,BLUE)
		for z in [-1.8,0,1.8]:
			drum(x,4.19,z,0.2,1.57,INK,7)
			for k in 4: drum(x,3.71+k*0.32,z,0.39,0.13,CREAM,8)
			wire(Vector3(x,4.9,z),Vector3(3*i,9.35,0),0.82,0.069,INK)
		block(3*i,9.11,0,0.52,3.2,0.51,CAST)
	block(0,6.79,4.72,6.4,0.45,0.16,RED)
	for i in range(10):
		block(-2.7+0.6*i,6.81,4.86,0.37,0.24,0.08,LAMP)

func gantry(x: float,y: float,z: float,span: float,h: float,paint: Color) -> void:
	for s in [-1,1]:
		var px=x+s*span/2
		block(px,0.54+y,z,1.5,1.1,1.65,STONE)
		for m in [-1,1]:
			beam(Vector3(px,y,z+m*1.84),Vector3(px,y+h,z+m*0.23),0.34,paint)
		block(px,y+h*0.45,z,0.3,0.26,2.7,paint)
	block(x,y+h,z,span+2.5,0.68,1.21,paint)
	block(x,y+h+1.37,z,span+2.5,0.21,0.43,paint)
	var count=ceili(span/1.5)
	for i in count:
		beam(Vector3(x-span*0.5+span*i/count,h+y+0.2+(i%2)*1.1,z),Vector3(x-span*0.5+span*(i+1)/count,h+y+1.3-(i%2)*1.1,z),0.16,paint)
	block(x+span*0.31,y+h-1.03,z,2.67,1.63,2.31,paint)
	block(x+span*0.31,y+h-0.88,z,2.77,0.92,2.36,GLASS)
	for i in [-1,1]: block(x+i*0.5,y+h-2.0,z,0.055,4.1,0.055,INK)
	block(x,y+h-4.07,z,1.37,0.51,0.63,CAST)
func station() -> void:
	# Local rail centre lies at Z = -6. Front entrance is to the south.
	block(0,0.45,0.9,57,0.91,9.51,STONE)
	block(0,0.9,0.9,57.15,0.21,9.73,CONCRETE)
	for i in range(51):
		block(i*1.1-27.5,1.016,-3.49,0.96,0.027,0.21,CREAM)
		if i%4==0:
			block(i*1.1-27.5,0.48,-3.96,0.46,0.67,0.23,IRON)
	for x in [-20.0,0.0,20.0]:
		for i in 4:
			block(x,0.81-i*0.22,5.92+i*0.46,4.4,0.36,0.51,STONE)
	# Alternating trussed sawtooth bays with a slender central lantern.
	for s in [-1,1]:
		block(0,6.77,0.52+2.86*s,47.53,0.26,6.18,ROOF,Vector3(s*0.303,0,0))
		block(0,5.92,0.52+5.77*s,47.79,0.33,0.33,IRON)
		block(0,5.60,0.52+5.8*s,47.68,0.065,0.15,BRASS)
		for i in range(41):
			block(i*1.16-23.2,6.95,0.52+2.86*s,0.078,0.102,6.18,CAST,Vector3(s*0.303,0,0))
		for j in range(10):
			var x=(j-4.5)*4.87
			var f=0.52+2.86*s
			block(x,3.47,f,0.24,5.32,0.28,IRON)
			block(x,1.48,f,0.47,0.9,0.5,CAST)
			block(x,5.14,f,0.4,0.29,0.51,BRASS)
			for k in [-1,1]:
				beam(Vector3(x,4.33,f),Vector3(x+1.34*k,5.85,f),0.119,CAST)
				beam(Vector3(x,4.63,f),Vector3(x,5.87,f+1.9*k),0.174,IRON)
			block(x,5.98,f,0.21,0.29,5.91,INK)
			if j%2==0:
				block(x+1.75,5.15,f,0.112,1.91,0.112,INK)
				drum(x+1.75,4.4,f,0.38,0.22,IRON,8,0.17)
				drum(x+1.75,4.22,f,0.223,0.22,LAMP,8)
		for j in range(2):
			var x=s*13.4
			block(x,1.6,j*3.71-1,4.87,0.12,0.68,WOOD)
			for k in [-1,1]: block(x+2*k,1.29,j*3.71-1,0.14,0.6,0.34,IRON)
	block(0,7.71,0.52,46.91,0.97,1.658,GLASS)
	block(0,8.29,0.52,47.19,0.19,2.21,CAST)
	for j in range(29): block(j*1.58-22,7.7,0.52,0.1,1.01,1.75,IRON)
	block(0,6.45,6.48,11.82,2.08,0.29,BLUE)
	for y in [5.56,7.34]: block(0,y,6.65,11.75,0.067,0.04,CREAM)
	for i in range(11):
		var x=rng.randf_range(-23,23)
		var z=rng.randf_range(-1.8,2.3)
		var scale=rng.randf_range(0.41,0.94)
		block(x,1.06+scale*0.5,z,scale*1.28,scale,scale*0.83,tint(WOOD))
		block(x,1.18+scale*0.5,z,scale*1.31,0.074,scale*0.86,INK)

func station_house() -> void:
	home(23,8.8,2,BRICK,1)
	block(0,5.74,3.66,5.55,11.61,4.89,BRICK2)
	block(0,11.65,3.66,6.3,0.33,5.43,CONCRETE)
	block(0,12.69,3.66,5.61,1.91,4.83,BLUE)
	block(0,13.79,3.66,6.32,0.36,5.53,CAST)
	for j in range(3):
		window(j*1.37-1.37,12.67,6.11,0.92,1.17,true)
	tube(Vector3(0,9.22,6.06),Vector3(0,9.22,6.24),1.89,INK,24)
	tube(Vector3(0,9.22,6.22),Vector3(0,9.22,6.28),1.61,CREAM,24)
	for j in 12:
		var r=j*PI/6
		block(1.3*sin(r),9.22+1.3*cos(r),6.31,0.123,0.29,0.054,IRON,Vector3(0,0,-r))
	tube(Vector3(0,9.22,6.3),Vector3(0,9.22,6.49),0.155,BRASS,8)
	block(0,16.6,3.66,0.12,5.7,0.12,INK)
	for y in [14.6,15.31,16.8]:
		block(0,y,3.66,3.91,0.085,0.085,INK)
	entrance(0,6.13,true)
	for i in [-1,1]:
		push(Vector3(i*16.8,0,0))
		hall(9.65,7.1,5.4,BRICK,TEAL)
		pop()

func bogies(w: float) -> void:
	block(0,1.23,0,w,0.42,3.04,INK)
	block(0,1.47,0,w+0.3,0.11,3.21,STEEL)
	for s in [-1,1]:
		block(s*(w*0.5+0.08),1.1,0,0.48,0.32,0.47,IRON)
		var x=s*(w*0.5-2.29)
		block(x,0.9,0,4,0.36,2.48,CAST)
		for j in [-1,0,1]:
			var p=x+j*1.28
			tube(Vector3(p,0.57,-1.2),Vector3(p,0.57,1.2),0.51,BLACK,10)
			for t in [-1,1]:
				tube(Vector3(p,0.57,t*1.22),Vector3(p,0.57,t*1.38),0.29,CAST,8)
				block(p,0.65,t*1.4,0.31,0.4,0.074,INK)
		for j in [-1,1]:
			block(x,0.89,j*1.35,3.62,0.103,0.12,STEEL)
			block(x,0.62,j*1.36,3.47,0.072,0.089,CAST)

func engine() -> void:
	bogies(15.0)
	block(0,2.14,0,14.88,1.32,3.09,RED)
	block(-0.8,3.48,0,10.49,1.8,2.57,BLUE)
	block(-1.37,4.53,0,9.3,0.32,2.68,INK)
	block(4.5,3.8,0,3.3,2.6,3.08,RED)
	block(4.5,4.28,0,3.38,1.01,3.18,GLASS)
	for s in [-1,1]:
		block(6.238,4.33,s*0.89,0.048,0.68,1.17,GLASS)
		block(5.15,4.45,1.604*s,0.54,0.32,0.064,WINDOW)
		block(6.231,4.38,s*1.36,0.052,0.97,0.11,RED)
	block(4.5,5.08,0,3.91,0.29,3.47,IRON)
	block(6.76,2.86,0,1.68,1.39,2.97,RED)
	block(6.74,3.58,0,1.84,0.16,3.01,CAST)
	block(-6.52,3.19,0,1.75,1.12,2.87,RED)
	for x in [-3.7,-1.1]:
		drum(x,4.92,0,0.49,0.59,INK)
		drum(x,5.2,0,0.57,0.16,CAST)
	for s in [-1,1]:
		block(0,2.33,1.56*s,14.87,0.23,0.041,CREAM)
		for i in range(5):
			var x=-5.06+i*1.7
			block(x,3.61,1.32*s,1.44,1.06,0.15,INK)
			for j in range(4):
				block(x,3.21+j*0.27,1.42*s,1.34,0.066,0.059,CAST)
		for j in [3.02,4.1,5.98]:
			block(j,4.12,s*1.61,0.142,1.64,0.085,RED)
		block(-1.57,2.23,s*1.83,12.73,0.079,0.077,CREAM)
		for i in range(7):
			block(-7.4+i*1.95,1.85,s*1.83,0.069,0.88,0.069,IRON)
		tube(Vector3(7.5,2.61,s*0.99),Vector3(7.77,2.61,s*0.99),0.27,CREAM,10)
		tube(Vector3(7.76,2.61,s*0.99),Vector3(7.79,2.61,s*0.99),0.19,LAMP)
		block(6.26,4.37,s*0.66,0.16,0.88,0.09,CAST)
	block(7.57,1.12,0,0.52,0.75,3.38,RED)
	block(7.77,0.62,0,0.47,0.54,3.52,INK,Vector3(0,0,0.34))
	tube(Vector3(6,4.88,0),Vector3(6.45,4.88,0),0.33,INK,12)
	tube(Vector3(6.42,4.88,0),Vector3(6.48,4.88,0),0.245,LAMP,12)

func carriage(kind: String) -> void:
	bogies(12.5)
	if kind=="passenger":
		block(0,2.86,0,12.34,2.72,3.04,TEAL)
		for j in 5:
			block(0,4.24+j*0.105,0,12.49,0.17,3.21-0.281*j,CAST)
		for s in [-1,1]:
			block(0,2.41,s*1.53,12.39,0.11,0.11,CREAM)
			for i in 8: block(-4.53+i*1.29,3.18,s*1.545,0.94,0.9,0.12,WINDOW if rng.randf()>0.26 else GLASS)
			for x in [-5.59,5.59]:
				block(x,2.75,s*1.55,0.84,2.5,0.089,IRON)
				block(x,3.17,s*1.61,0.61,0.72,0.083,WINDOW)
	elif kind=="heat":
		for i in 3:
			var x=-4.11+i*4.11
			tube(Vector3(x-1.86,2.97,0),Vector3(x+1.86,2.97,0),1.38,CREAM,12)
			for s in [-1,1]:
				tube(Vector3(x+1.68*s,2.97,0),Vector3(x+1.92*s,2.97,0),1.45,RED,12)
				block(x,2.48,1.44*s,4.01,0.35,0.19,FIRE)
				block(x,1.64,1.18*s,3.65,0.41,0.49,INK)
	else:
		var paint=tint([IRON,BLUE,RUST][rng.randi_range(0,2)])
		for s in [-1,1]:
			block(0,2.53,1.45*s,12.29,2.34,0.21,paint)
			block(6.05*s,2.53,0,0.12,2.34,3.11,paint)
			block(0,3.67,1.47*s,12.42,0.16,0.23,IRON)
			for i in range(9): block(i*1.47-5.88,2.53,1.58*s,0.142,2.25,0.11,CAST)
		block(0,3.01,0,12.09,0.54,2.77,COAL)
		for i in range(25):
			block(rng.randf_range(-5.26,5.26),3.37,rng.randf_range(-0.67,0.67),1.33,0.74,1.23,tint(COAL),Vector3(rng.randf(),rng.randf(),rng.randf()))
func lamp(x: float,z: float,h:=5.0,dir:=1) -> void:
	drum(x,h/2,z,0.116,h,CAST,6,0.076)
	drum(x,0.38,z,0.22,0.76,INK,8)
	beam(Vector3(x,h-0.89,z),Vector3(x+1.39*dir,h,z),0.088,CAST)
	block(x+dir*0.74,h,z,1.56,0.091,0.09,IRON)
	drum(x+dir*1.39,h-0.12,z,0.42,0.33,INK,8,0.13)
	drum(x+dir*1.39,h-0.36,z,0.25,0.19,LAMP,8)

func mast(h: float,radio:=false) -> void:
	var base=0.083*h
	for s in [-1,1]:
		for m in [-1,1]:
			beam(Vector3(s*base,0,m*base),Vector3(0.231*s,h,m*0.231),0.174,IRON)
		for j in range(6):
			var a=j*h/6
			var b=(j+1)*h/6
			var x1=lerpf(base,0.231,j/6.0)
			var x2=lerpf(base,0.231,(j+1)/6.0)
			beam(Vector3(-x1,a,s*x1),Vector3(x2,b,s*x2),0.092,CAST)
			beam(Vector3(x1,a,s*x1),Vector3(-x2,b,s*x2),0.092,CAST)
			beam(Vector3(s*x1,a,-x1),Vector3(s*x2,b,x2),0.093,CAST)
			beam(Vector3(s*x1,a,x1),Vector3(s*x2,b,-x2),0.093,CAST)
	for i in [h-0.23,h-2.22]:
		block(0,i,0,6.1,0.21,0.35,CAST)
		for s in [-1,1]:
			drum(2.76*s,i+0.24,0,0.14,0.5,CREAM)
	# The four legs converge on a head plate, not an unsupported antenna.
	block(0,h-.036,0,.738,.172,.738,CAST)
	drum(0,h+.075,0,.181,.147,BRASS,8)
	drum(0,h+1.19,0,0.091,2.41,INK)
	drum(0,h+2.51,0,0.13,0.32,FIRE)
	if radio:
		for j in range(4):
			push(Vector3(0,h*0.74,0),PI*0.5*j)
			tube(Vector3(0,0,0.28),Vector3(0,-0.271,1.9),0.152,STEEL,10,0.71)
			tube(Vector3(0,-0.28,1.88),Vector3(0,-0.29,1.932),0.694,BLACK,10)
			pop()

func new_plant(id: String,progress:=1.0) -> void:
	# Each foundation gets a real stage of scaffolding instead of a scale tween.
	block(0,.108,0,12.44,.486,10.5,STONE)
	if progress < 1:
		for x in [-5.6,-1.9,1.9,5.6]:
			for z in [-4.6,4.6]:
				block(x,3.0,z,0.33,6,0.33,STEEL)
			block(x,5.91,0,0.25,0.3,9.67,RUST)
		for z in [-4.6,4.6]:
			block(0,4.1,z,11.29,0.34,0.33,RUST)
			block(0,5.91,z,11.64,0.39,0.42,IRON)
			beam(Vector3(-5.6,0.1,z),Vector3(-1.9,4.1,z),0.22,STEEL)
		# Construction keeps a clear entrance and a load-bearing perimeter.
		var advanced=progress>.4
		if advanced:
			block(0,1.72,-4.241,10.93,2.89,.409,BRICK)
			for side in [-1.,1.]:
				block(side*5.269,1.72,.0,.391,2.89,8.549,BRICK)
				block(side*3.331,1.72,4.231,4.23,2.89,.428,BRICK)
			block(0,2.977,4.231,2.539,.364,.475,STEEL)
		for j in 4:
			var px=-4.668+j*3.162
			block(px,1.77,4.964,.091,3.488,.093,CAST)
			block(px,3.183,4.443,.098,.132,1.329,IRON)
			beam(Vector3(px,2.367,4.951),Vector3(px,3.172,3.946),.072,IRON)
		for j in 4:block(.061,3.298,4.022+.284*j,10.217,.116,.259,tint(WOOD))
		for sign_x in [-1.,1.]:
			beam(Vector3(sign_x*.254,.321,3.14),Vector3(sign_x*.254,3.769,4.538),.071,WOOD)
		for step in 9:
			var u=(step+1)*.1
			block(.0,.321+3.448*u,3.14+1.398*u,.569,.056,.078,WOOD)
		for i in 5:
			for j in 5:block(1.79,.416+.132*i,1.039+.278*j,5.23,.132,.263,tint(WOOD))
		return
	match id:
		"farm","glass":
			# Two independent pitches meet above a real valley gutter.
			# The paired leaves stay inside the 5.88 m span even at the sill.
			for x in [-2.94,2.94]:
				push(Vector3(x,0,0),PI*.5)
				block(0,.693,0,9.802,.732,5.407,BRICK2)
				block(0,1.078,0,9.868,.097,5.419,STONE)
				block(0,2.271,0,9.789,2.417,5.314,GLASS)
				for end in [-1.,1.]:
					var p=Vector3(end*4.899,3.473,0.)
					tri(frame*(p+Vector3.FORWARD*2.722),frame*(p+Vector3.UP*2.045),
						frame*(p+Vector3.BACK*2.722),GLASS,frame.basis.x*end)
				var angle=atan2(2.052,2.861)
				var length=Vector2(2.861,2.052).length()
				for side in [-1.,1.]:
					block(0,4.495,side*1.43,10.014,.13,length+.026,GLASS,Vector3(angle*side,0,0))
					block(0,3.419,side*2.75,10.027,.18,.293,TEAL)
					block(0,1.692,side*2.662,9.794,.093,.087,CAST)
					for j in 7:
						var u=j*1.622-4.866
						block(u,2.27,2.682*side,.094,2.483,.141,CREAM)
						block(u,4.57,1.466*side,.087,.101,length+.077,STEEL,Vector3(angle*side,0,0))
				block(0,5.543,.0,10.062,.179,.192,CAST)
				pop()
		"water":
			for x in [-3,3]: tank(Vector3(x,0,-1),2.63,8.7,TEAL)
			tube(Vector3(-3,3,2),Vector3(3,3,2),0.45,CAST)
			for x in [-3,3]: tube(Vector3(x,3,0),Vector3(x,3,4.5),0.46,BLUE)
		"pit","mill","foundry":
			hall(10,9,6,BRICK if id!="foundry" else IRON,CAST,true)
			stack_pipe(-4,3.9,14,1.01,true)
			if id=="pit": gantry(0,0,3.75,10,9.5,RUST)
		"lab","school":
			home(11,7.8,3,PLASTER,2)
			push(Vector3(3,8.6,-1.8))
			mast(11,true)
			pop()
			block(0,2.43,4.1,3.7,1.27,0.2,BLUE)
		"dorm","shelter":
			home(11.36,8.59,4,BRICK2,2)
		"clinic":
			home(11.1,8.63,2,CREAM,0)
			block(0,6.2,4.46,1.5,0.54,0.18,RED)
			block(0,6.2,4.48,0.54,1.5,0.19,RED)
		"grain":
			for x in [-3.51,0,3.51]:
				for z in [-2,2]:
					tank(Vector3(x,0,z),1.55,9.2,CREAM)
			block(0,10.12,0,9.9,1.39,1.71,RED)
		"exchanger","depot":
			for u in 3:
				for t in 2:
					var px=(u-1)*3.61
					tube(Vector3(px,2.0+t*3.29,-4.5),Vector3(px,2.0+t*3.29,4.5),1.61,CREAM,12)
					for z in [-3,0,3]: tube(Vector3(px,2.0+t*3.29,z),Vector3(px,2.0+t*3.29,z+0.23),1.75,RED,12)
			gantry(0,0,0,12,10,BRASS)
		"geo":
			for x in [-3.3,3.3]:
				push(Vector3(x,0,-1.47))
				mast(23)
				for j in range(6): drum(0,0.62+j,0,2.4-j*0.14,0.82,BLUE if j%2 else CAST,10)
				pop()
			tube(Vector3(-3,3,1.8),Vector3(3,3,1.8),0.74,CREAM)
			block(0,0.8,4,9.7,1.6,1.32,INK)
		"plant":
			hall(9.3,7.7,6.53,BRICK2,CAST)
			stack_pipe(-4.6,-4.45,20.4,1.18,true)
			tank(Vector3(5.05,-0.19,0.64),1.34,7.72,RUST)
		"embassy":
			home(11.8,8.4,2,STONE,1)
			for x in [-4,4]:
				drum(x,6,4.7,0.092,12,INK)
				block(x+0.72,10.82,4.72,1.5,1.45,0.051,RED if x>0 else TEAL)
		"yard":
			gantry(0,0,-2,11,10,RUST)
			for z in [-2.6,1.3,3.91]:
				for x in [-3.73,0,3.73]:
					block(x,1.32,z,3.36,1.91,2.04,tint(RUST if z>0 else BLUE))
		_:
			hall(11.5,8.3,6.66,PLASTER,ROOF)

func road_truck(with_cargo:=true) -> void:
	block(0,0.81,0,5.33,0.47,2.09,IRON)
	for x in [-1.63,-0.29,1.83]:
		tube(Vector3(x,0.48,-1.14),Vector3(x,0.48,1.14),0.487,BLACK,9)
		for s in [-1,1]: tube(Vector3(x,0.48,1.14*s),Vector3(x,0.48,1.17*s),0.288,STEEL,8)
	block(1.69,1.47,0,1.73,1.46,2.21,RED)
	block(1.6,1.95,0,1.47,0.63,2.25,GLASS)
	block(1.73,2.34,0,1.76,0.16,2.35,RUST)
	block(2.48,1.92,0,0.23,0.69,2.11,GLASS,Vector3(0,0,0.19))
	for z in [-0.79,0.79]: block(2.59,1.32,z,0.14,0.27,0.29,WINDOW)
	if with_cargo:
		block(-0.96,1.53,0,3.12,1.03,2.28,WOOD)
		block(-0.96,2.09,0,2.76,0.22,1.91,COAL)
		for s in [-1,1]:
			for j in 5:
				block(j*0.75-2.45,1.56,s*1.148,0.083,1.08,0.1,IRON)
