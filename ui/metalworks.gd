extends "res://ui/skin.gd"
## Huifeng station equipment. The castings and rings are decorative. Every
## reading, hand, light and button is drawn separately from the active state.
const STORES=preload("res://assets/art/provisions.png")
const OFFICES=preload("res://assets/art/forecourt.png")
const GAUGE=preload("res://assets/art/frostwheel.png")
const CASING=preload("res://assets/art/switchboard.png")
const OILED=preload("res://assets/art/coalbench.png")
const VERMILION=Color("ec7537")
const BRIGHT=Color("ffb470")
const CHALK=Color("e9ebef")
const RAIL=Color("878893")
const SCALE_INK=Color("2a2626")
var furnace_face:GradientTexture2D
const STORE_MARKS={"coal":0,"power":1,"water":2,"food":3,"steel":4,"gear":5,"people":6,"heat":7,"rail":8}
const CIVIC_MARKS={"build":0,"work":0,"people":1,"crew":1,"science":2,"law":3,"world":4,"book":5,"register":5,"heat":6,"flag":7,"clock":8}
const PARCHMENT=Color("dfcfad")
const INK=Color("2b231c")
const NOTE_INK=Color("534334")
const OXIDE=Color("8e3928")
var iron_face:GradientTexture2D
var brass_face:GradientTexture2D
var silver_pipe:GradientTexture2D
var copper_pipe:GradientTexture2D
var velvet:GradientTexture2D
var parchment:GradientTexture2D
var ash_fade:GradientTexture2D
var soot_fade:GradientTexture2D
var glare:GradientTexture2D
var rolled:Texture2D
var linen:Texture2D
var stamps={}
var ornamental:Texture2D

func _ready():
	super._ready()
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	iron_face=gradient(Vector2(.0,.0),Vector2(.0,1.),[.0,.055,.11,.49,.95,1.],[Color("61626b"),Color("373941"),Color("2c2e35"),Color("22242b"),Color("17181c"),Color("0c0e11")])
	furnace_face=gradient(Vector2(.0,.0),Vector2(.0,1.),[.0,.066,.165,.75,.94,1.],[Color("ffeacc"),Color("e99659"),Color("fca761"),Color("e68140"),Color("d97634"),Color("864019")])
	brass_face=gradient(Vector2(.0,.0),Vector2(.0,1.),[0.,.068,.236,.64,.941,1.],[Color("fff8eb"),Color("d4c9b9"),Color("ebdecb"),Color("b9aa94"),Color("cab9a2"),Color("7c6f5f")])
	silver_pipe=gradient(Vector2(.0,.0),Vector2(.0,1.),[0.,.19,.37,.53,.73,1.],[Color("141619"),Color("464852"),Color("c4c9d1"),Color("747983"),Color("2b2c33"),Color("060709")])
	copper_pipe=gradient(Vector2(.0,.0),Vector2(.0,1.),[0.,.14,.32,.48,.79,1.],[Color("553e23"),Color("a8824e"),Color("e2cdb3"),Color("9b784e"),Color("54361f"),Color("090909")])
	velvet=gradient(Vector2(.5,.5),Vector2(1.,.5),[0.,.36,1.],[Color("181311e3"),Color("100f0fa1"),Color("0a0b0e00")])
	velvet.fill=GradientTexture2D.FILL_RADIAL
	glare=gradient(Vector2(.5,.5),Vector2(1.,.5),[0.,.22,.58,1.],[Color("fffffff3"),Color("ffffff90"),Color("ffffff28"),Color("ffffff00")])
	glare.fill=GradientTexture2D.FILL_RADIAL
	ash_fade=gradient(Vector2.ZERO,Vector2.RIGHT,[.0,.32,.66,.85,1.],[Color("0f101300"),Color("0f101323"),Color("0f1114bb"),Color("0d0f12f8"),Color("0d0f12")])
	soot_fade=gradient(Vector2.ZERO,Vector2.RIGHT,[.0,.31,.55,.8,1.],[Color("0d0f12"),Color("0d0e12fa"),Color("0d0e12ab"),Color("0d0f1233"),Color("0a0c0e00")])
	parchment=gradient(Vector2(0,.5),Vector2(1,.6),[0.,.016,.062,.46,.91,.982,1.],[Color("877456"),Color("b8a27f"),Color("dfccaa"),Color("ebdfc4"),Color("dbc8a6"),Color("bdab87"),Color("a19276")])
	rolled=_grain_sheet(false)
	linen=_grain_sheet(true)

func _grain_sheet(paper:bool) -> Texture2D:
	# Seeded fibres and scratches. Both textures tile in logical pixels.
	var px=Image.create(384,256,false,Image.FORMAT_L8)
	var rng=RandomNumberGenerator.new()
	rng.seed=8213 if paper else 4977
	var fibres=FastNoiseLite.new()
	fibres.seed=rng.seed
	fibres.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fibres.frequency=.028 if paper else .087
	fibres.fractal_octaves=4
	for y in px.get_height():
		var tint=rng.randf_range(-.055,.055)
		for x in px.get_width():
			var paint=.49+fibres.get_noise_2d(x,y if paper else y*5.1)*.342+rng.randf_range(-.24,.24)
			if paper:paint+=.042*(1. if (x+y)%2 else -1.)
			px.set_pixel(x,y,Color(clampf(paint+tint,0.,1.),0,0))
	for j in 148 if paper else 240:
		var start=Vector2i(rng.randi_range(0,320),rng.randi_range(6,249))
		var length=rng.randi_range(2,11 if paper else 43)
		var tilt=rng.randf_range(-.38,.38) if paper else rng.randf_range(-.08,.08)
		var value=rng.randf_range(.06,.87)
		for k in length:px.set_pixel(start.x+k,start.y+roundi(tilt*k),Color(value,0,0))
	px.generate_mipmaps()
	return ImageTexture.create_from_image(px)

func slab(r:Rect2,material:Texture2D,cut:=5.,tint:=Color.WHITE) -> void:
	if r.size.x<=0. or r.size.y<=0.:return
	var p=round_box(r,minf(cut,minf(r.size.y,r.size.x)*.45)).slice(0,-1)
	var q=PackedVector2Array()
	for v in p:q.append((v-r.position)/r.size)
	brush.draw_colored_polygon(p,tint,q,material)

# Scuffing is locked to the piece of metal. Only the texture window
# changes between keys. It never jitters on hover or UI invalidation.
func brushed(r:Rect2,opacity:=.32,silver:=true):
	var dim=OILED.get_size()
	var size=Vector2(minf(dim.x,r.size.x*1.42),minf(dim.y,r.size.y*1.42))
	var corner=Vector2(fposmod(r.position.x*1.67,dim.x-size.x+1.),fposmod(r.position.y*2.12,dim.y-size.y+1.))
	brush.draw_texture_rect_region(OILED,r,Rect2(corner,size),Color(.93,.97,1.07,opacity) if silver else Color(.93,.79,.66,opacity))

func casting_plate(r:Rect2,fx:=1.):
	# Fit the screws and rim at their own scale, independently of the
	# height and width of a department folio or right-hand side drawer.
	var outer=CASING.get_size()
	var dx=[r.position.x,r.position.x+52.,r.end.x-52.,r.end.x]
	var dy=[r.position.y,r.position.y+49.,r.end.y-49.,r.end.y]
	var sx=[0.,104.,outer.x-104.,outer.x]
	var sy=[0.,98.,outer.y-98.,outer.y]
	for iy in 3:
		for ix in 3:
			var box=Rect2(dx[ix],dy[iy],dx[ix+1]-dx[ix],dy[iy+1]-dy[iy])
			var source=Rect2(sx[ix],sy[iy],sx[ix+1]-sx[ix],sy[iy+1]-sy[iy])
			var tint=Color(1.,.955,1.015,.77*fx) if ix==1 and iy==1 else Color(1.,.98,1.01,fx)
			brush.draw_texture_rect_region(CASING,box,source,tint)

func emboss(r:Rect2,bright:=false,lit:=false,cut:=6.,surface:=Color.WHITE) -> void:
	var p=round_box(r,cut)
	brush.draw_colored_polygon(round_box(Rect2(r.position+Vector2(0,3),r.size),cut).slice(0,-1),Color("06080ae8"))
	slab(r,brass_face if bright else iron_face,cut,surface.lightened(.16) if lit else surface)
	brush.draw_polyline(p,Color("563c26") if bright else Color("0a0c0e"),2.,true)
	brush.draw_polyline(round_box(r.grow(-1.5),maxf(1.,cut-1.)),IVORY if bright and lit else Color("dfbe86") if bright or lit else Color("585d67"),1.,true)
	line(r.position.x+cut,r.position.y+3,r.end.x-cut,r.position.y+3,fade(IVORY,.57 if bright else .19))
	line(r.position.x+cut,r.end.y-3,r.end.x-cut,r.end.y-3,Color("05060670"))
	if r.size.y>16. and r.size.x>16.:
		brushed(r.grow(-3.2),.064 if bright else .273,not bright)
	if lit and not bright:
		line(r.position.x+cut,r.end.y-2.,r.end.x-cut,r.end.y-2.,BRIGHT,1.7)

func pipe_bar(x:float,y:float,span:float,deep:float,warm:=true) -> void:
	brush.draw_texture_rect(copper_pipe if warm else silver_pipe,Rect2(x,y,span,deep),false)
	fill(x,y+deep,span,1.7,Color("020406ca"))

func washer(cx:float,cy:float,radius:=5.,warm:=true) -> void:
	var c=Vector2(cx,cy)
	brush.draw_circle(c+Vector2(0.,radius*.21),radius*1.21,Color("050709c7"),true,-1.,true)
	brush.draw_circle(c,radius,warm_hex(warm),true,-1.,true)
	brush.draw_circle(c+Vector2(.0,.69),radius*.8,Color("3b3830") if warm else Color("2f3137"),true,-1.,true)
	brush.draw_arc(c,radius*.65,PI+.29,TAU+.25,14,Color("d5bd95") if warm else Color("bec3cc"),.83,true)
	line(cx-radius*.57,cy+radius*.22,cx+radius*.57,cy-radius*.22,Color("0a0c0e"),1.21)
func warm_hex(warm:bool)->Color:return Color("a98458") if warm else Color("797b85")

func etching(kind:String,center:Vector2,radius:float,department:=false,lit:=false,tint:=Color.WHITE) -> void:
	var civic=department and CIVIC_MARKS.has(kind)
	var index=CIVIC_MARKS.get(kind,-1) if civic else STORE_MARKS.get(kind,-1)
	if index<0:
		icon(kind,center.x,center.y,radius*1.44,GOLD if lit else PAPER)
		return
	var key=kind+str(civic)
	if not stamps.has(key):
		# The painted centres of the two sheets are not quite identical.
		var xs=[.164,.498,.831] if civic else [.168,.496,.825]
		var ys=[.167,.498,.835] if civic else [.166,.49,.82]
		var uv=Vector2(xs[index%3],ys[index/3])
		var ring=PackedVector2Array()
		var texture_uvs=PackedVector2Array()
		for i in 44:
			var u=Vector2.from_angle(float(i)*TAU/44.)
			ring.append(u)
			texture_uvs.append(uv+u*(.156 if civic else .154))
		stamps[key]=[ring,texture_uvs]
	if lit:brush.draw_texture_rect(glare,Rect2(center-Vector2.ONE*radius*1.61,Vector2.ONE*radius*3.22),false,Color(1.,.56,.14,.64))
	brush.draw_circle(center+Vector2(.0,1.4),radius+2.7,Color("050709"),true,-1.,true)
	brush.draw_circle(center,radius+1.34,GOLD if lit else Color("74757c"),false,1.1,true)
	brush.draw_set_transform(center,.0,Vector2.ONE*radius)
	var shade=Color(1.14,1.10,1.02) if lit else tint*Color(.903,.958,1.102)
	brush.draw_colored_polygon(stamps[key][0],shade,stamps[key][1],OFFICES if civic else STORES)
	brush.draw_set_transform(Vector2.ZERO)

func mounted_dial(c:Vector2,r:float) -> void:
	brush.draw_circle(c+Vector2(0,4),r+4,Color("030507e1"),true,-1.,true)
	var pts=PackedVector2Array()
	var uv=PackedVector2Array()
	for i in range(112):
		var u=Vector2.from_angle(i*TAU/112.)
		pts.append(c+r*u)
		uv.append(Vector2(.494,.502)+vec2_for_dial(u))
	brush.draw_colored_polygon(pts,Color.WHITE,uv,GAUGE)
	brush.draw_arc(c,r*.692,0.,TAU,112,Color("393537"),1.65,true)
	brush.draw_arc(c,r*.673,0.,TAU,112,Color("746c62"),.93,true)

func vec2_for_dial(v:Vector2)->Vector2:
	return v*Vector2(.481,.487)

func ignition(r:Rect2,glow_edge:bool):
	brush.draw_colored_polygon(round_box(r.grow(2.),5.).slice(0,-1),Color("080809"))
	slab(r,furnace_face,4.,Color(1.14,1.11,1.02) if glow_edge else Color.WHITE)
	brushed(r.grow(-2.5),.092,false)
	brush.draw_polyline(round_box(r,4.),Color("e89960"),1.06,true)
	line(r.position.x+4.,r.position.y+1.,r.end.x-4.,r.position.y+1.,Color("ffe0bd"),1.5)
	line(r.position.x+4.,r.end.y-2.,r.end.x-4.,r.end.y-2.,Color("99471f"),1.45)

func button(x:float,y:float,width:float,height:float,label:String,cmd:String,style:=0,glyph:="",hint:="",disabled:=false,pt:=18) -> void:
	var option=kinetics.live and (cmd.begins_with("screen:") or cmd.begins_with("sub:") or cmd.begins_with("pref:") or cmd.begins_with("flip:") or cmd.begins_with("bind:") or cmd.begins_with("listen:"))
	if disabled or option or (style!=1 and (height<41. or width<96. or style==3)):
		super.button(x,y,width,height,label,cmd,style,glyph,hint,disabled,pt)
		return
	var lit=hover==cmd and not disabled
	if kinetics.live and not kinetics.reduced:y+=roundf(2.42*kinetics.pressure(cmd)-.92*kinetics.shine(cmd))
	var box=Rect2(x,y,width,height)
	var tone=INK if style==1 else IVORY if lit else GOLD if style==2 else PAPER
	var tint=Color(.69,.696,.75) if style==4 else Color.WHITE
	if style==1 and (cmd.begins_with("do:") or cmd in ["screen:apply","keep_display","confirm","step","next","toggle"]):
		ignition(box,lit)
	else:emboss(box,style==1,lit and held!=cmd,4.,tint)
	var edge=24 if glyph!="" and label!="" else 0
	if glyph!="":
		icon(glyph,x+(23. if edge else width*.5),y+height*.5,minf(23.,height*.56),tone,1.95)
	if label!="":
		var font=serif_bold if style==1 else sans_bold if lit else SANS
		var span=width-edge-10.
		while pt>14 and font.get_string_size(label,-1,-1,pt).x>span:pt-=1
		mid(x+edge+3,y+height*.5+pt*.36,width-edge-6,label,pt,tone,font)
	hit(box,cmd,hint,false)

func pilot_light(c:Vector2,r:float,col:Color,active:=true) -> void:
	brush.draw_circle(c,r+2.2,Color("06080a"),true,-1.,true)
	brush.draw_circle(c,r+1.3,Color("907955"),false,1.,true)
	if active:brush.draw_texture_rect(glare,Rect2(c-Vector2.ONE*r*3.4,Vector2.ONE*r*6.8),false,fade(col,.59))
	brush.draw_circle(c,r,col if active else col.darkened(.69),true,-1.,true)
	brush.draw_circle(c-Vector2(r*.22,r*.31),r*.33,fade(IVORY,.75 if active else .19),true,-1.,true)

func star_plate(r:Rect2,letter:String,dim:bool) -> void:
	slab(r,brass_face if not dim else iron_face,4.)
	brush.draw_polyline(round_box(r,4.),Color("836b47"),1.2,true)
	mid(r.position.x,r.get_center().y+6.1,r.size.x,letter,19,INK if not dim else ASH,condensed)
