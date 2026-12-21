extends RefCounted
## Build strokes from the project's OFL vector fonts. Variable Chinese fonts
## legitimately contain overlapping strokes. Horizontal strips with nonzero
## winding preserve those strokes as well as the open counters inside them.
const SANS=preload("res://assets/fonts/NotoSansSC-VF.ttf")
const BOOK=preload("res://assets/fonts/NotoSerifSC-VF.ttf")
const EM=96
var fonts={}
var shapes={}
var ts=TextServerManager.get_primary_interface()

func glyph(unicode:int,serif:bool)->Dictionary:
	if not fonts.has(serif):
		var face=FontVariation.new()
		face.base_font=BOOK if serif else SANS
		face.variation_opentype={ts.name_to_tag("weight"):710 if serif else 606}
		fonts[serif]=face
	var key=unicode+int(serif)*0x110000
	if shapes.has(key):return shapes[key]
	var rid=fonts[serif].get_rids()[0]
	var id=ts.font_get_glyph_index(rid,EM,unicode,0)
	var width=ts.font_get_glyph_advance(rid,EM,id).x
	var patch={"advance":width,"faces":[]}
	shapes[key]=patch
	if unicode in [32,12288]:return patch
	var contour=ts.font_get_glyph_contours(rid,EM,id)
	if contour.is_empty():return patch
	var first=0
	var edges=[]
	var layers={}
	for last in contour.contours:
		var row=flatten(contour.points,first,last)
		first=last+1
		for j in row.size():
			var a=row[j-1]
			var b=row[j]
			if is_equal_approx(a.y,b.y):continue
			var slope=(b.x-a.x)/(b.y-a.y)
			var edge=Vector4(minf(a.y,b.y),maxf(a.y,b.y),slope,a.x-a.y*slope)
			edges.append([edge,1 if b.y>a.y else -1])
			layers[a.y]=true
			layers[b.y]=true
	var heights=layers.keys()
	heights.sort()
	var spans={}
	var faces=[]
	for j in range(1,heights.size()):
		var lo=heights[j-1]
		var hi=heights[j]
		if hi-lo<.0001:continue
		var axis=(hi+lo)*.5
		var row=[]
		for i in edges.size():
			var e=edges[i][0]
			if e.x<=axis and axis<e.y:row.append(Vector2(e.z*axis+e.w,i))
		row.sort()
		var winding=0
		var start=-1
		var keep={}
		for active in row:
			var edge_id=int(active.y)
			if winding==0:start=edge_id
			winding+=edges[edge_id][1]
			if winding!=0:continue
			var group=Vector2i(start,edge_id)
			if spans.has(group):
				var idx=spans[group]
				faces[idx][3]=hi
				keep[group]=idx
			else:
				keep[group]=faces.size()
				faces.append([edges[start][0],edges[edge_id][0],lo,hi])
		spans=keep
	for face in faces:
		var a=face[0]
		var b=face[1]
		var lo=face[2]
		var hi=face[3]
		var x0=lo*a.z+a.w
		var x1=lo*b.z+b.w
		var x2=hi*b.z+b.w
		var x3=hi*a.z+a.w
		# Intersecting sides form a clipped tip, never a crossed quad.
		if x0>x1 or x3>x2:
			var center=clampf((a.w-b.w)/(b.z-a.z),lo,hi)
			if x0>x1:
				lo=center
				x0=lo*a.z+a.w
				x1=x0
			else:
				hi=center
				x2=hi*b.z+b.w
				x3=x2
		patch.faces.append([Vector2(x0,lo),Vector2(x1,lo),Vector2(x2,hi),Vector2(x3,hi)])
	return patch

func flatten(pts:PackedVector3Array,first:int,last:int)->PackedVector2Array:
	# The two local typefaces use quadratic TrueType outlines. Insert
	# implicit on-curve midpoints between adjacent off-curve controls.
	var out=PackedVector2Array()
	if first>last:return out
	var size=last-first+1
	var anchor=first
	while anchor<=last and roundi(pts[anchor].z)!=1:anchor+=1
	if anchor>last:anchor=first
	var a=Vector2(pts[anchor].x,pts[anchor].y)
	out.append(a)
	var j=1
	while j<=size:
		var v=pts[first+(anchor-first+j)%size]
		var b=Vector2(v.x,v.y)
		if roundi(v.z)==1:
			out.append(b)
			a=b
			j+=1
			continue
		var next=pts[first+(anchor-first+j+1)%size]
		var c=Vector2(next.x,next.y)
		if roundi(next.z)!=1:c=(b+c)*.5
		else:j+=1
		var curve=clampi(ceili(sqrt(b.distance_to((a+c)*.5)*1.29)),1,6)
		for n in curve:
			var t=float(n+1)/curve
			out.append(a.lerp(b,t).lerp(b.lerp(c,t),t))
		a=c
		j+=1
	return out

func write(k,s:String,x:float,y:float,z:float,size:float,col:Color,serif:bool,width:float):
	var flat=[]
	var pen=0.
	var box=Rect2()
	for index in s.length():
		var g=glyph(s.unicode_at(index),serif)
		for face in g.faces:
			for point in face:
				var p=point+Vector2(pen,0.)
				if flat.is_empty():box.position=p
				box=box.expand(p)
				flat.append(p)
		pen+=g.advance
	if flat.is_empty():return
	var mid=box.get_center()
	var sy=size/EM
	var sx=minf(sy,width/maxf(.00001,box.size.x)) if width>0 else sy
	# The font server delivers coordinates relative to the baseline.
	var flip=mid.y<0.
	if flip:sy*=-1.
	var start=k.v.size()
	for pt in flat:
		k.v.append(k.frame*Vector3(x+sx*(pt.x-mid.x),y+sy*(pt.y-mid.y),z))
		k.n.append(k.frame.basis.z)
		k.c.append(col)
	for index in range(0,flat.size(),4):
		var v=start+index
		if flat[index].distance_to(flat[index+1])>.00001:
			k.idx.append_array(PackedInt32Array([v,v+1,v+2] if flip else [v,v+2,v+1]))
		if flat[index+2].distance_to(flat[index+3])>.00001:
			k.idx.append_array(PackedInt32Array([v,v+2,v+3] if flip else [v,v+3,v+2]))
