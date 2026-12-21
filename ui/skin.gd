extends Control
## Screen-space drafting tools. The game runs at a logical width of 1600.
const D=preload("res://data/catalog.gd")
const P=preload("res://data/places.gd")
const V=preload("res://world/valley.gd")
const SERIF_FILE=preload("res://assets/fonts/NotoSerifSC-VF.ttf")
const SANS_FILE=preload("res://assets/fonts/NotoSansSC-VF.ttf")
var SERIF=FontVariation.new()
var SANS=FontVariation.new()
const PAPER=Color("e2e4e7")
const IVORY=Color("fff9ed")
const BLACK=Color("090a0c")
const DARK=Color("15161a")
const PANEL=Color("202126")
const INSET=Color("111216")
const MUTE=Color("afb3be")
const ASH=Color("d0d3da")
const SEAM=Color("464952")
const EDGE=Color("747985")
const BRASS=Color("9c8874")
const GOLD=Color("f2c49a")
const SUN=Color("ffab60")
const DANGER=Color("ff885f")
const ICE=Color("b3d6ff")
const FROST=Color("a8c9f5")
const RUST=Color("ae482b")

var w=1600.
var h=900.
var W=1600.
var H=900.
var mouse=Vector2(-200,-200)
var hover=""
var brush=self
var kinetics=preload("res://ui/motion.gd").new()
var held="":
	set(value):
		if value!="" and value!=held:kinetics.down(value,time)
		held=value
var tips=""
var tooltip_pin=Vector2.ZERO
var blocked=false
var hit_boxes=[]
var borders=[]
var texture_cache={}
var grain:Texture2D
var micro:Texture2D
var shadow_l:GradientTexture2D
var shadow_r:GradientTexture2D
var vignet:GradientTexture2D
var top_shade:GradientTexture2D
var bottom_shade:GradientTexture2D
var numbers=SystemFont.new()
var condensed=SystemFont.new()
var serif_bold=FontVariation.new()
var sans_bold=FontVariation.new()
var time=0.0

func _exit_tree():
	kinetics.wipe()

func begin_ink(still:bool):
	brush=self
	kinetics.begin(self,time,still)

func leaf(slot:String,id:String,z:int,style:String,anchor:=Vector2.ZERO,reverse:=false):
	brush=kinetics.take(slot,id,z,style,anchor,reverse)

func end_ink():
	brush=self
	kinetics.end()

func screen_area(area:Rect2)->Rect2:
	if brush==self:return area
	return brush.xform*area

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	numbers.font_names=PackedStringArray(["Bahnschrift","DIN Alternate","Arial"])
	condensed.font_names=PackedStringArray(["Cascadia Mono","Consolas","Courier New"])
	var wt=TextServerManager.get_primary_interface().name_to_tag("weight")
	SERIF.base_font=SERIF_FILE
	SERIF.variation_opentype={wt:470}
	SANS.base_font=SANS_FILE
	SANS.variation_opentype={wt:430}
	serif_bold.base_font=SERIF_FILE
	serif_bold.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("weight"):670}
	sans_bold.base_font=SANS_FILE
	sans_bold.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("weight"):615}
	shadow_l=gradient(Vector2(0,0),Vector2(1,0),[0.,0.47,1.],[Color(0.018,0.019,0.024,1.0),Color(0.018,0.019,0.024,0.83),Color(0.01,0.011,0.017,0)])
	shadow_r=gradient(Vector2(1,0),Vector2(0,0),[0.,1.],[Color(0.012,0.013,0.019,0.94),Color(0.012,0.013,0.019,0)])
	top_shade=gradient(Vector2(0,0),Vector2(0,1),[0.,1.],[Color(0.012,0.013,0.016,0.94),Color(0.02,0.03,0.04,0)])
	bottom_shade=gradient(Vector2(0,1),Vector2(0,0),[0.,1.],[Color(0.011,0.012,0.016,0.97),Color(0.01,0.02,0.025,0)])
	vignet=gradient(Vector2(0.5,0.49),Vector2(1.0,1.0),[0.,0.48,0.8,1.0],[Color(0,0,0,0),Color(0,0,0,0),Color(0.01,0.02,0.04,0.16),Color(0.01,0.016,0.023,0.62)])
	vignet.fill=GradientTexture2D.FILL_RADIAL
	var img=Image.create(512,512,false,Image.FORMAT_L8)
	var rand=RandomNumberGenerator.new()
	rand.seed=43298
	for y in 512:
		var streak=rand.randf()*0.15
		for x in 512:
			img.set_pixel(x,y,Color(rand.randf()*0.8+streak,0,0))
	grain=ImageTexture.create_from_image(img)
	texture_repeat=CanvasItem.TEXTURE_REPEAT_DISABLED

func gradient(start:Vector2,finish:Vector2,points:Array,colors:Array) -> GradientTexture2D:
	var t=GradientTexture2D.new()
	t.width=256
	t.height=256
	t.gradient=Gradient.new()
	t.gradient.offsets=PackedFloat32Array(points)
	t.gradient.colors=PackedColorArray(colors)
	t.fill_from=start
	t.fill_to=finish
	return t

func fade(col:Color,a:float) -> Color:
	return Color(col.r,col.g,col.b,a)

func text(x:float,y:float,content:String,pt:int,col:=PAPER,maxw:float=-1.,align:=0,font:Font=null) -> void:
	var face=font if font else SANS
	if maxw>0 and has_meta("measure_typesetting"):
		var used=face.get_string_size(content,-1,-1,pt).x
		if used>maxw+1.0:get_meta("measure_typesetting")[content]=[roundi(used-maxw),int(maxw),pt,roundi(x),roundi(y)]
	brush.draw_string(face,Vector2(roundf(x),roundf(y)),content,align,maxw,pt,col)

func mid(x:float,y:float,width:float,content:String,pt:int,col:=PAPER,font:Font=null) -> void:
	text(x,y,content,pt,col,width,HORIZONTAL_ALIGNMENT_CENTER,font)

func right(r:float,y:float,width:float,content:String,pt:int,col:=PAPER,font:Font=null) -> void:
	text(r-width,y,content,pt,col,width,HORIZONTAL_ALIGNMENT_RIGHT,font)

func line(x:float,y:float,x2:float,y2:float,c:Color=SEAM,thickness:=1.) -> void:
	brush.draw_line(Vector2(x,y),Vector2(x2,y2),c,thickness,true)

func fill(x:float,y:float,width:float,height:float,c:Color) -> void:
	if width>0 and height>0: brush.draw_rect(Rect2(x,y,width,height),c)

func frame(x:float,y:float,width:float,height:float,c:Color,thickness:=1.0) -> void:
	brush.draw_rect(Rect2(x,y,width,height),c,false,thickness)

func poly(points:Array,col:Color) -> void:
	brush.draw_colored_polygon(PackedVector2Array(points),col)

func line_path(points:Array,col:Color,thick:=1.5) -> void:
	brush.draw_polyline(PackedVector2Array(points),col,thick,true)

func round_box(r:Rect2,cut:float) -> PackedVector2Array:
	var x=r.position.x
	var y=r.position.y
	var xx=r.end.x
	var yy=r.end.y
	return PackedVector2Array([Vector2(x+cut,y),Vector2(xx-cut,y),Vector2(xx,y+cut),Vector2(xx,yy-cut),Vector2(xx-cut,yy),Vector2(x+cut,yy),Vector2(x,yy-cut),Vector2(x,y+cut),Vector2(x+cut,y)])

func metal(r:Rect2,body:Color,edge:Color=SEAM,cut:=6.,strong:=false) -> void:
	var points=round_box(r,cut)
	var area=points.slice(0,-1)
	brush.draw_colored_polygon(area,body)
	brush.draw_polyline(points,edge,1.29,true)
	if strong and r.size.x>100:
		var x=r.position.x
		var y=r.position.y
		var span=r.size.x
		var height=r.size.y
		for n in 7:
			var a=(7.-n)/7.
			line(x+3.,y+cut+n,x+3.,y+height-cut-n,fade(PAPER,0.029*a))
			line(x+cut,y+1.7+n,x+span-cut,y+1.7+n,fade(PAPER,0.064*a))
			line(x+cut,y+height-2.0-n,x+span-cut,y+height-2.0-n,fade(BLACK,0.092*a))
		for side in [-1,1]:
			var px=x+span if side==1 else x
			line(px-side*19,y+5,px-side*48,y+5,fade(BRASS,0.66))
			line(px-side*19,y+height-5,px-side*48,y+height-5,fade(BRASS,0.66))
	
	line(r.position.x+cut,r.position.y+1.24,r.end.x-cut,r.position.y+1.24,fade(PAPER,0.13))
	line(r.position.x+cut,r.end.y-1.4,r.end.x-cut,r.end.y-1.4,fade(BLACK,0.78))
	if strong:
		var tex=r.grow(-cut*0.55)
		brush.draw_texture_rect(grain,tex,true,Color(1.,1.,1.,0.041))
		for x in [r.position.x+11,r.end.x-11]:
			for y in [r.position.y+11,r.end.y-11]: rivet(x,y)

func rivet(x:float,y:float,s:=1.0) -> void:
	var p=Vector2(x,y)
	brush.draw_circle(p+Vector2(0,1.15),3.15*s,fade(BLACK,0.92),true,-1.0,true)
	brush.draw_circle(p,2.59*s,Color("797a70"),true,-1.0,true)
	brush.draw_circle(p,1.89*s,Color("4d4f56"),true,-1.0,true)
	line(x-s*1.8,y+s*0.7,x+s*1.8,y-s*0.7,BLACK,1.0)

func linework(x:float,y:float,wide:float,col:=BRASS) -> void:
	line(x,y,x+wide,y,col)
	diamond(x,y,3.,col)
	diamond(x+wide,y,3.,col)

func diamond(x:float,y:float,r:float,c:Color) -> void:
	poly([Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r),Vector2(x-r,y)],c)

func bar(x:float,y:float,width:float,ratio:float,color:=GOLD,height:=6.,ticks:=0) -> void:
	fill(x,y,width,height,INSET)
	fill(x,y,width*clampf(ratio,0.,1.),height,color)
	line(x,y+height,x+width,y+height,fade(EDGE,0.48))
	if ticks>1:
		for j in range(1,ticks): fill(x+width*j/ticks,y,1.52,height,fade(BLACK,0.81))

func hit(r:Rect2,cmd:String,hint:="",disabled:=false) -> void:
	var visible_area=screen_area(r)
	if not disabled and kinetics.live and r.size.x>=29 and r.size.y>=25 and cmd!="" and not cmd.begins_with("select:"):
		var warm=kinetics.shine(cmd)
		var pressure=kinetics.pressure(cmd)
		if warm>.03 or pressure>.01:
			var width=(r.size.x-12.)*clampf(.18+.82*warm,.0,1.)
			var start=r.get_center().x-width*.5
			var y=r.end.y-2.15
			if pressure>0.:brush.draw_rect(r.grow(-3.),fade(IVORY,clampf(.095*pressure,.0,.12)))
			brush.draw_line(Vector2(start,y),Vector2(start+width,y),fade(GOLD,.72*warm),1.47,true)
	hit_boxes.append([visible_area,cmd,hint,disabled])
	if visible_area.has_point(mouse):
		tips=hint
		tooltip_pin=visible_area.position

func hit_at(p:Vector2) -> Array:
	for i in range(hit_boxes.size()-1,-1,-1):
		if hit_boxes[i][0].has_point(p): return hit_boxes[i]
	return []

func finish_press(point:Vector2,origin:Vector2,cmd:String)->Array:
	var current=hit_at(point)
	if cmd=="" or point.distance_squared_to(origin)>36.:return current
	if not current.is_empty() and current[1]==cmd:return current
	# A sliding drawer can travel under a stationary cursor between press
	# and release. Respect the captured command only if it is still live.
	if kinetics.live:
		for row in hit_boxes:
			if row[1]==cmd and not row[3] and row[0].grow(74.).has_point(point):return row
	return current

func in_panel(p:Vector2) -> bool:
	if blocked: return true
	for r in borders:
		if r.has_point(p): return true
	return not hit_at(p).is_empty()

func occupy(r:Rect2) -> void: borders.append(screen_area(r))
func exclusive() -> void:
	blocked=true
	hit_boxes.clear()
	borders.clear()
	tips=""

func clip_str(item:String,width:float,pt:int,face:Font=null) -> String:
	if face==null: face=SANS
	if face.get_string_size(item,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x<=width: return item
	var out=""
	var budget=width-pt
	for character in item:
		budget-=face.get_char_size(character.unicode_at(0),pt).x
		if budget<0.:break
		out+=character
	return out+"…"

const FOLLOWING="，。！？、：；）”’％》」』】…,.!?%)]"
const PRECEDING="（“‘《「『【(["
var wraps={}
func lines_for(item:String,width:float,pt:int,face:Font=null) -> Array:
	if face==null:face=SANS
	var key=[item,roundi(width*4),pt,face.get_instance_id()]
	if wraps.has(key):return wraps[key]
	var out=[]
	for para in item.split("\n"):
		if para.is_empty():
			out.append("")
			continue
		var from=0
		while from<para.length():
			var used=.0
			var end=from
			while end<para.length():
				var cost=face.get_char_size(para.unicode_at(end),pt).x
				if end>from and used+cost>width:break
				used+=cost
				end+=1
			var last=end
			# Leave the last ideograph with its trailing comma/stop/quote.
			# A punctuation pair such as 。” should never hang past the paper.
			while end>from+1 and end<para.length() and (para[end] in FOLLOWING or para[end-1] in PRECEDING):
				end-=1
			if end<para.length() and para[end] in "0123456789" and end>from+1:
				var split=end
				while split>from and para[split-1] in "0123456789,.":split-=1
				if split>from and end-split<9:end=split
			if end<=from:end=last
			var piece=para.substr(from,end-from)
			out.append(piece)
			from=end
			while from<para.length() and para[from]==" ":from+=1
	if wraps.size()>184:wraps.erase(wraps.keys()[0])
	wraps[key]=out
	return out

func prose(x:float,y:float,maxw:float,content:String,pt:=18,color:=PAPER,spacing:=29,limit:=10,font:Font=null) -> float:
	var lines=lines_for(content,maxw-pt*0.32,pt,font)
	for i in mini(lines.size(),limit):
		var l=lines[i]
		if i==limit-1 and lines.size()>limit:
			if has_meta("measure_typesetting"):get_meta("measure_typesetting")[content]=["wrapped",limit,lines.size(),roundi(x),roundi(y)]
			l=clip_str(l+"……",maxw,pt,font)
		text(x,y,l,pt,color,maxw+pt,0,font)
		y+=spacing
	return y
const MARKS={
	"sound":[[3,8,7,8,12,3,12,21,7,16,3,16,3,8],[15,8,17,10,17,14,15,16],[18,4,21,8,22,12,21,16,18,20]],
	"coal":[[2,15,5,7,13,3,20,8,22,17,17,21,6,21,2,15],[5,7,12,10,19,7],[12,10,15,16,22,17],[15,16,8,20,7,13,12,10],[13,3,12,10]],
	"water":[[12,2,5,12,5,17,8,21,12,22,16,21,19,17,19,12,12,2],[8,14,9,17,12,18]],
	"food":[[6,22,17,3],[16,6,20,2,20,6,15,10,13,10],[14,11,13,4,10,7,11,13],[14,12,21,10,19,14,10,16],[9,16,9,10,5,7,5,13,9,17],[9,18,16,17,14,20,7,21]],
	"steel":[[2,8,22,8,22,4,2,4,2,8],[2,20,22,20,22,16,2,16,2,20],[7,8,7,16],[17,8,17,16],[12,8,12,16]],
	"power":[[13,1,4,14,11,14,10,23,20,9,13,9,14,1]],
	"heat":[[11,2,12,8,6,12,4,17,8,22,16,22,20,17,19,10,16,12,17,7,11,2],[12,13,9,18,12,22,15,19,12,13]],
	"work":[[5,3,11,3,15,7,11,11,7,7,2,10,3,6,5,3],[10,10,19,21,22,18,13,8],[4,21,2,19,7,13],[14,5,20,2,22,4,17,10]],
	"build":[[2,19,22,19,22,22,2,22,2,19],[5,19,5,9,11,13,11,8,17,12,18,3,21,3,21,18],[8,15,8,17],[13,15,13,17],[17,15,17,17]],
	"gear":[[9,3,10,1,14,1,15,4,19,3,22,7,20,10,23,11,23,14,20,15,21,19,18,21,15,20,14,23,10,23,9,20,5,21,3,18,4,15,1,14,1,10,4,9,3,6,6,3,9,4,9,3]],
	"science":[[8,2,16,2],[10,2,10,10,3,20,4,22,20,22,21,20,14,10,14,2],[7,15,16,15],[11,18,12,18],[15,12,14,12]],
	"register":[[11,6,8,3,2,3,2,19,8,19,12,21,16,19,22,19,22,3,16,3,12,6,12,21],[6,8,8,8],[6,11,8,11],[16,8,18,8],[16,11,18,11]],
	"law":[[12,2,12,21],[6,21,18,21],[3,7,12,5,21,7],[5,7,1,15,9,15,5,7],[19,7,15,15,23,15,19,7],[1,15,5,17,9,15],[15,15,19,17,23,15]],
	"world":[[2,5,8,2,16,5,22,2,22,19,16,22,8,19,2,22,2,5],[8,2,8,19],[16,5,16,22],[3,15,7,12,11,14,20,8]],
	"people":[[5,20,6,15,10,12,14,12,18,15,19,20,5,20],[2,18,2,13,6,10],[22,18,22,13,18,10]],
	"route":[[6,21,6,4,17,4,23,9,17,14,6,14],[2,21,10,21],[10,9,17,9]],
	"letter":[[2,5,22,5,22,19,2,19,2,5,12,13,22,5],[3,18,9,11],[15,11,21,18]],
	"shield":[[12,2,21,6,20,15,16,20,12,22,8,20,4,15,3,6,12,2],[12,6,12,18],[8,9,16,9]],
	"health":[[9,3,15,3,15,9,21,9,21,15,15,15,15,21,9,21,9,15,3,15,3,9,9,9,9,3]],
	"rail":[[5,3,19,3,20,16,4,16,5,3],[5,9,19,9],[8,16,3,22],[16,16,21,22],[6,20,18,20],[8,12,8,13],[16,12,16,13]],
	"flag":[[5,22,5,3,18,3,16,8,20,13,6,13]],
	"save":[[3,3,17,3,21,7,21,21,3,21,3,3],[7,3,7,10,16,10,16,3],[7,20,7,14,17,14,17,20]],
	"book":[[5,2,20,2,20,22,5,22,5,2],[9,2,9,22],[3,6,6,6],[3,11,6,11],[3,16,6,16],[12,8,17,8]],
	"menu":[[3,5,21,5],[3,12,21,12],[3,19,21,19]],
	"next":[[4,4,16,12,4,20,4,4],[20,4,20,20]],
	"play":[[5,3,20,12,5,21,5,3]],
	"pause":[[6,3,6,21],[17,3,17,21]],
	"close":[[5,5,19,19],[19,5,5,19]],
	"plus":[[4,12,20,12],[12,4,12,20]],
	"minus":[[4,12,20,12]],
	"back":[[12,5,4,12,12,19],[4,12,21,12]],
	"go":[[12,5,20,12,12,19],[3,12,20,12]],
	"check":[[3,12,9,18,21,5]],
	"ice":[[12,2,12,22],[3,7,21,17],[3,17,21,7],[9,4,12,7,15,4],[4,11,7,9,7,5],[9,20,12,17,15,20],[20,11,17,9,17,5],[7,19,7,15,4,14],[17,19,17,15,20,14]],
	"mark":[[12,1,12,7],[12,17,12,23],[1,12,7,12],[17,12,23,12]],
	"wind":[[1,8,16,8,19,5,17,3,12,4],[2,12,22,12],[3,16,14,16,17,19,14,22,12,20]],
	"night":[[13,3,7,4,3,10,4,16,8,20,14,21,19,18,21,14,16,15,10,10,11,6,13,3]],
	"cycle":[[4,10,6,5,12,3,18,5,21,10],[21,5,21,10,16,10],[3,14,7,20,12,21,18,19,20,14],[3,19,3,14,8,14]],
	"lock":[[5,10,19,10,19,21,5,21,5,10],[8,10,8,6,10,3,14,3,16,6,16,10],[12,14,12,17]],
	"alert":[[12,2,23,21,1,21,12,2],[12,9,12,14],[12,17,12,18]],
	"clock":[[12,5,12,12,17,15]],
	"mail":[[3,7,20,7,22,12,22,19,1,19,1,12,3,7],[1,13,9,13,10,16,14,16,15,13,22,13],[12,10,12,2],[8,6,12,10,16,6]]
}
func icon(kind:String,x:float,y:float,extent:float=24.,col:Color=PAPER,line_width:=1.65) -> void:
	var c=Vector2(x,y)
	var sc=extent/24.
	var top=c-Vector2.ONE*extent*0.5
	if kind in MARKS:
		for path in MARKS[kind]:
			var pts=PackedVector2Array()
			for i in range(0,path.size(),2): pts.append(top+Vector2(path[i],path[i+1])*sc)
			brush.draw_polyline(pts,col,line_width,true)
	if kind=="eye":
		var rim=PackedVector2Array()
		for i in range(29):
			var a=TAU*i/28.
			rim.append(c+Vector2(10.8*cos(a),6.91*sin(a)*absf(sin(a)))*sc)
		brush.draw_polyline(rim,col,line_width,true)
		brush.draw_circle(c,2.74*sc,col,false,line_width,true)
	if kind=="people":
		brush.draw_circle(c+Vector2(0,-5)*sc,3.71*sc,col,false,line_width,true)
		for s in [-1,1]: brush.draw_circle(c+Vector2(7*s,-5)*sc,2.17*sc,col,false,line_width,true)
	if kind=="gear": brush.draw_circle(c,4.23*sc,col,false,line_width,true)
	if kind in ["mark","clock","info"]: brush.draw_circle(c,(8.4 if kind=="mark" else 10.3)*sc,col,false,line_width,true)
	if kind=="info":
		line(x,y-1.4*sc,x,y+5*sc,col,line_width+0.2)
		brush.draw_circle(Vector2(x,y-5.25*sc),1.21*sc,col,true)
	if kind=="sun":
		brush.draw_circle(c,5.2*sc,col,false,line_width,true)
		for i in 8:
			var v=Vector2.from_angle(i*PI/4.)
			brush.draw_line(c+v*7.9*sc,c+v*11.6*sc,col,line_width,true)

func ticking(key:String,x:float,y:float,reading:String,pt:int,color:Color,width:float,align:int=0,font:Font=null,direction:=1.,stroke:=GOLD):
	# Show the new number from the first frame. Do not count through a
	# fictitious stock balance, especially while an accelerated clock runs.
	if not kinetics.live:
		text(x,y,reading,pt,color,width,align,font)
		return
	var track=kinetics.flip("reading/"+key,reading,.268)
	var u=track.t
	var rise=1.-smoothstep(.0,.79,u)
	var kick=0. if kinetics.reduced else roundf(direction*rise*(minf(6.,pt*.241)-u*12.))
	var tint=color.lerp(stroke,rise*.681)
	text(x,y+kick,reading,pt,tint,width,align,font)

func button(x:float,y:float,width:float,height:float,label:String,cmd:String,style:=0,glyph:="",hint:="",disabled:=false,pt:=18) -> void:
	var r=Rect2(x,y,width,height)
	var lit=hover==cmd and not disabled
	if kinetics.live and not disabled and not kinetics.reduced:
		y+=roundf(2.24*kinetics.pressure(cmd)-.85*kinetics.shine(cmd))
		r.position.y=y
	var base=[PANEL,Color("d1c4ae"),Color("2d2f35"),Color("562f29"),INSET][style]
	var tag=[BRASS,Color("f7dfbb"),EDGE,DANGER,SEAM][style]
	var color=BLACK if style==1 else (GOLD if style==2 else DANGER if style==3 else PAPER)
	if disabled:
		base=Color("18191c")
		tag=SEAM
		color=Color("a4a9b3")
	if kinetics.live and not disabled and (cmd.begins_with("screen:") or cmd.begins_with("sub:") or cmd.begins_with("flip:") or cmd.begins_with("pref:") or cmd.begins_with("bind:") or cmd.begins_with("listen:")):
		var bright=kinetics.approach("switch:"+cmd,1. if style in [1,2] else .0,23.)
		var copper=kinetics.approach("copper:"+cmd,1. if style==1 else .0,23.)
		base=INSET.lerp(Color("2d2f35"),bright).lerp(Color("d1c4ae"),copper)
		tag=SEAM.lerp(EDGE,bright).lerp(Color("f7dfbb"),copper)
		color=PAPER.lerp(GOLD,bright).lerp(BLACK,copper)
	var heat=kinetics.shine(cmd) if kinetics.live and not disabled else (1. if lit else 0.)
	if heat>.0:
		base=base.lightened((.13 if held!=cmd else .065)*heat)
		tag=tag.lerp(IVORY,heat)
		if style!=1:color=color.lerp(IVORY,heat)
	metal(r,base,tag,4.0)
	if style==1 and not disabled:
		line(x+7,y+3,x+width-7,y+3,fade(IVORY,0.58))
		line(x+7,y+height-3,x+width-7,y+height-3,fade(BLACK,0.34))
	if glyph!="":
		icon(glyph,x+(width/2 if label=="" else 22.),y+height/2.0,minf(23.,height*0.55),color,1.86)
	if label!="":
		var off=22 if glyph!="" else 0
		mid(x+off,y+height*0.5+pt*0.36,width-off,label,pt,color,sans_bold if style==1 else SANS)
	hit(r,cmd,hint,disabled)

func art(r:Rect2,tag:String,modulate:=Color.WHITE,focus:=0.5) -> void:
	if not texture_cache.has(tag):
		var path="res://assets/art/"+tag+".png"
		if not ResourceLoader.exists(path): return
		if texture_cache.size()>=16: texture_cache.erase(texture_cache.keys()[0])
		texture_cache[tag]=load(path)
	var tex=texture_cache[tag]
	var dim=tex.get_size()
	var scale_v=maxf(r.size.x/dim.x,r.size.y/dim.y)
	var src=r.size/scale_v
	# The portrait on the ticket painting is at the upper left. Keep the
	# eyes in frame when the register uses a wide strip of the painting.
	var focus_y=.09 if tag=="tickets" and r.size.x>2.25*r.size.y else .5
	brush.draw_texture_rect_region(tex,r,Rect2((dim-src)*Vector2(focus,focus_y),src),modulate)

func footer_tip() -> void:
	if tips.is_empty() or mouse.y<0: return
	var tipw=clampf(SANS.get_string_size(tips,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+34,122.,437.)
	var lines=lines_for(tips,tipw-24,16)
	var th=lines.size()*24+19
	var x=clampf(mouse.x+17,8,w-tipw-12)
	var y=mouse.y+34
	if th+y>h-8: y=mouse.y-14-th
	if mouse.x>w-455. and w>1060.:
		x=maxf(8.,w-470.-tipw)
		y=clampf(mouse.y-th*.5,75.,h-th-12.)
	metal(Rect2(x,y,tipw,th),Color("15161bf9"),BRASS,4.)
	for i in lines.size(): text(x+13,y+25+i*24,lines[i],16,PAPER)
func headshot(id:int,rect:Rect2,rim:=BRASS) -> void:
	var name_id="representatives" if id<6 else "specialists"
	if not texture_cache.has(name_id):
		var path="res://assets/art/"+name_id+".png"
		if not ResourceLoader.exists(path):return
		texture_cache[name_id]=load(path)
	var tex=texture_cache[name_id]
	var unit=tex.get_size()/Vector2(3.,2.)
	var item=id%6
	var sub=Rect2(Vector2(item%3,int(item/3))*unit,unit)
	brush.draw_texture_rect_region(tex,rect,sub.grow(-8.))
	frame(rect.position.x,rect.position.y,rect.size.x,rect.size.y,rim,1.27)
