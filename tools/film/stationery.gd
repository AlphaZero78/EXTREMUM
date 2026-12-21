extends Control
## Camera originals. The only ink in the scene is drawn here, on the paper
## surfaces themselves. Names are read from the opening registry.
const R=preload("res://sim/registry.gd")
const Town=preload("res://camp/rules.gd")
const SERIF=preload("res://assets/fonts/NotoSerifSC-VF.ttf")
const SANS=preload("res://assets/fonts/NotoSansSC-VF.ttf")
var form:=""
var ink=Color("252120")
var carbon=Color("4b4642")
var blue=Color("273843")
var vermilion=Color("923524")
var red=Color("783127")
var scratch=SystemFont.new()
var stamp=FontVariation.new()
var face=FontVariation.new()
var ink_r=RandomNumberGenerator.new()

func _ready():
	scratch.font_names=PackedStringArray(["STXingkai","华文行楷","KaiTi","Noto Serif SC"])
	scratch.fallbacks=[SERIF]
	stamp.base_font=SERIF
	face.base_font=SANS
	var weight=TextServerManager.get_primary_interface().name_to_tag("weight")
	stamp.variation_opentype={weight:822}
	face.variation_opentype={weight:650}
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func words(x,y,line,size_px,colour,font=SERIF,width=-1.,align=0):
	draw_string(font,Vector2(x,y),line,align,width,size_px,colour)
func centre(x,y,width,line,size_px,colour,font=SERIF):
	words(x,y,line,size_px,colour,font,width,1)
func wire(x,y,u,v,col,sz:=2.):
	draw_line(Vector2(x,y),Vector2(u,v),col,sz,true)
func rules(x,y,w,h,col,sz:=3.):
	draw_rect(Rect2(x,y,w,h),col,false,sz,true)

func brush(x,y,msg,sz,col):
	var at:=.0
	for glyph in msg:
		var scale=ink_r.randf_range(.926,1.05)
		var a=ink_r.randf_range(-.086,.078)
		var random=ink_r.randf_range(-.045,.036)*sz
		draw_set_transform(Vector2(x+at,y+random),a,Vector2(scale*.92,scale))
		words(-2.,.0,glyph,sz,col,scratch)
		draw_set_transform(Vector2.ZERO)
		at+=sz*ink_r.randf_range(.855,.933)

func medallion(c:Vector2,r:float,col:Color):
	draw_arc(c,r,.0,TAU,100,col,r*.067,true)
	draw_arc(c,r*.86,.0,TAU,100,col,r*.021,true)
	draw_arc(c,r*.31,PI,TAU,41,col,r*.082,true)
	for d in [-1.,1.]:
		draw_line(c+Vector2(0.,.0),c+Vector2(.44*d,.51)*r,col,.074*r,true)
		draw_line(c,c+Vector2(.66*d,.0)*r,col,.068*r,true)
	for i in range(2,5):
		var y=i*.1*r
		draw_line(c+Vector2(-y*.84,y),c+Vector2(y*.84,y),col,r*.039,true)

func coupon():
	draw_rect(Rect2(.0,.0,size.x,size.y),Color("eca"))
	draw_rect(Rect2(21,20,1758.,761.),Color("eddbb1"))
	for i in 287:
		var points:=PackedVector2Array()
		for j in 84:
			var u=j/83.
			points.append(Vector2(24+i*6.07+9.2*sin(37.61*u+.26*i)+3.19*sin(68.32*u),23.+u*755.))
		draw_polyline(points,Color(.52,.31,.16,.149),1.33,true)
	dotted(1455.,58.,1463.,749.,red,6.)
	rules(35,34,1730,732,red,6.)
	rules(55,54,1690,692,red,2.)
	draw_rect(Rect2(76,76,1359,111),red,true)
	centre(74,157,1340,"回 风 北 站     ·     迁 居 专 列",68,Color("f2e4bc"),stamp)
	words(112,266,"NO.  002716",48,blue,face)
	words(829,263,"联  合  政  府     运  输  署",46,blue,stamp)
	words(121,457,"回风镇",132,blue,stamp)
	wire(614,411,825,411,blue,6.)
	wire(766,377,826,411,blue,6.)
	wire(766,445,826,411,blue,6.)
	words(898,452,"第七城",133,blue,stamp)
	wire(87,538,1420,538,red,3.)
	words(112,626,"二 等 座",53,red,stamp)
	words(507,635,"03    车         26    号",66,ink,face)
	words(121,713,"本 票 限 本 人 使 用        凭 名 册 核 验 登 车",36,carbon,face)
	medallion(Vector2(1235.,635.),84.,vermilion)
	centre(1466.,172.,273.,"存 根",54,blue,stamp)
	draw_set_transform(Vector2(1636.,239.),PI*.5)
	words(0,0,"NO.  002716",58,red,face)
	draw_set_transform(Vector2.ZERO)
	medallion(Vector2(1608.,630.),68.,red)

func dotted(x,y,u,v,col,sz):
	draw_dashed_line(Vector2(x,y),Vector2(u,v),col,sz,13.5,true,true)

func dial():
	draw_rect(Rect2(0,0,size.x,size.y),Color("e5d6af"))
	var c=size*.5
	var r=size.x*.5
	for i in 300:
		var f=TAU*i/300.
		var dir=Vector2(sin(f),-cos(f))
		var marker=.89 if i%5==0 else .928
		if i%25==0:marker=.827
		draw_line(c+dir*marker*r,c+dir*.966*r,ink,9.8 if i%25==0 else 4.8 if i%5==0 else 2.7,true)
		if i%25==0:
			var j=i/25
			var at=c+dir*.702*r
			centre(at.x-168.,at.y+61,336,str(12 if j==0 else j),168,ink,stamp)
	for ratio in [.881,.974,.597]:draw_arc(c,r*ratio,.0,TAU,200,carbon,2.,true)
	medallion(c+Vector2(0,-212.),85.,carbon)
	centre(0,849,size.x,"回 风 铁 路",49,ink,stamp)
	centre(0,1141,size.x,"北  站",39,red,stamp)
	c+=Vector2(0,371.)
	draw_arc(c,175.,.0,TAU,120,ink,4.,true)
	for i in 60:
		var q=Vector2.from_angle(i*TAU/60.)
		draw_line(c+q*171.,c+q*(138. if i%5==0 else 155.),ink,4. if i%5==0 else 2.,true)
	for i in 4:
		var p=c+Vector2.from_angle(i*PI*.5-PI*.5)*107.
		centre(p.x-51,p.y+18.,102.,str(i*15 if i>0 else 60),37,ink,face)
	draw_line(c+Vector2(-39.,18.),c+Vector2(127.,-58.),red,6.5,true)
	draw_circle(c,12.,red)

func page():
	var dark=Color("4a4543")
	var grid=Color("8b7250")
	var w=size.x
	var h=size.y
	draw_rect(Rect2(Vector2.ZERO,size),Color("e6d8b6"))
	for i in 67:
		var position0:=Vector2(ink_r.randf_range(0,w),ink_r.randf_range(0,h))
		draw_circle(position0,ink_r.randf_range(2.,26.),Color(.52,.27,.086,ink_r.randf_range(.012,.097)))
	words(106,124,"回 风 镇    民 政 处",40,red,stamp)
	words(w-457,124,"住   户   存   根",37,red,stamp)
	wire(102,161,w-102,161,red,5.)
	wire(102,172,w-102,172,red,1.65)
	if form=="note":
		centre(0,365,w,"交   接   记   事",93,ink,stamp)
		for i in 10:wire(134,535+i*171,w-125,535+i*171,Color("978c74"),2.1)
		brush(148,688,"回风镇，一百零八人。",100,blue)
		brush(148,1018,"别等下一班车。",167,ink)
		brush(193,1362,"先给大伙儿打水。",163,ink)
		words(151,2041,"经  手  人",46,carbon,stamp)
		wire(406,2056,913,2056,grid,3.)
		mark_seal(Vector2(1211,1831),213.)
	else:
		# Three residents per household. Sorting by family keeps the last
		# page in the film in step with the actual roster at the station.
		var start=72 if form=="residents" else 90 if form=="last" else 54
		centre(0,335,w,"回  风  镇  居  民  名  册",86,ink,stamp)
		words(112,429,"回 风 北 站",48,carbon,stamp)
		words(w-503,425,"页  次    %04d"%(int(start/18)+1),43,red,face)
		var edges=[118.,342.,675.,871.,1198.,w-108.]
		for x in edges:wire(x,470,x,2134,grid,3.)
		for i in 20:
			var y=470.+i*87.58
			wire(118,y,w-108,y,grid,4. if i in [0,1,19] else 2.)
		for i in 5:centre(edges[i],530,edges[i+1]-edges[i],["编  号","姓   名","年 龄","身  份","安  置  处"][i],42,carbon,stamp)
		for i in 18:
			var idx=start+i
			var family=int(idx/3)
			var pid=family+idx%3*36
			var slot=Town.opening_resident(pid)
			var address="候车室" if pid<18 or (pid>=66 and pid<84) else "站台"
			var name=R.SURNAMES[family]+R.GIVEN[(pid*7+3)%R.GIVEN.length()]+R.GIVEN[(pid*13+22)%R.GIVEN.length()]
			var y=618.+i*87.58
			centre(edges[0],y,224,"%04d"%(idx+1),46,ink,face)
			brush(edges[1]+64,y,name,61,blue)
			centre(edges[2],y,196,str(slot[0])+" 岁" if slot[0]>0 else "未满周岁",46,ink)
			centre(edges[3],y,327,Town.ROLES[slot[1]],48,ink)
			centre(edges[4],y,edges[5]-edges[4],address,41 if address.length()<7 else 34,blue)
		if form=="last":
			brush(781,2226,"在镇一百零八人",72,ink)
			mark_seal(Vector2(1291.,614.),162.)
	for side in [112.,w-113.]:
		wire(side,2243,side+12.,2243,red,4.)

func mark_seal(at:Vector2,r:float):
	var col=Color(.6,.1,.047,.75)
	draw_set_transform(at,-.13,Vector2(r/202.,r/202.))
	for j in [185.,199.]:draw_arc(Vector2.ZERO,j,.0,TAU,111,col,4. if j<190. else 9.,true)
	medallion(Vector2(0.,-82.),64.,col)
	centre(-220,45,440,"回 风 镇",73,col,stamp)
	centre(-220,119,440,"民 政 处",49,col,stamp)
	draw_set_transform(Vector2.ZERO)

func _draw():
	ink_r.seed=1882
	match form:
		"ticket":coupon()
		"dial":dial()
		_:page()
