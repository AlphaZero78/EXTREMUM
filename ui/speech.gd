extends "res://ui/letters.gd"
## A telephone dial cut from the same blackened iron and brass as the
## pressure scales. Ink, dial and needle are canvas geometry. The dial
## samples the recorded performance, never a random waveform.
const GRIDS={"representatives":Vector2i(3,2),"specialists":Vector2i(3,2),
	"callers":Vector2i(4,4),"crafts":Vector2i(4,4),"railfolk":Vector2i(4,4),"witnesses":Vector2i(7,3)}
var art_voice={}
const CHANNEL={"square":"街头传令","wire":"无线电","public":"公议厅","letter":"来信","chronicle":"交班簿",
		"aside":"街上的声音","car":"二一六号车厢","close":"回风镇","counter":"接待大厅"}

func voice_art(addr:String):
	var atlas=addr.get_slice("/",0)
	if not art_voice.has(atlas):
		var path="res://assets/art/"+atlas+".png"
		if not ResourceLoader.exists(path):return null
		art_voice[atlas]=load(path)
	return art_voice[atlas]

func voice_face(addr:String,c:Vector2,r:float,alpha:=1.,marker:=-1.,tint:=GOLD):
	var tex=voice_art(addr)
	if not tex:return
	var atlas=addr.get_slice("/",0)
	var grid=GRIDS[atlas]
	var k=int(addr.get_slice("/",1))
	var tile=Vector2(1./grid.x,1./grid.y)
	var origin=tile*Vector2(k%grid.x+.5,floorf(float(k)/grid.x)+.5)
	var uv=PackedVector2Array()
	var p=PackedVector2Array()
	var lens=.457 if atlas=="witnesses" else .459
	for i in 64:
		var v=Vector2.from_angle(TAU*i/64.)
		uv.append(origin+v*lens*tile)
		p.append(c+v*r)
	brush.draw_circle(c+Vector2(0.,3.),r+9.,fade(Color("030507"),alpha*.75),true,-1.,true)
	brush.draw_circle(c,r+6.,fade(Color("191b1e"),alpha),true,-1.,true)
	brush.draw_arc(c,r+6.,.0,TAU,84,fade(Color("8f8e8a"),alpha*.84),1.26,true)
	brush.draw_arc(c,r+4.,.74*PI,1.86*PI,52,fade(tint,.68*alpha),1.45,true)
	brush.draw_polygon(p,PackedColorArray([Color(1.035,1.03,1.012,alpha)]),uv,tex)
	brush.draw_arc(c,r+.1,.0,TAU,84,fade(Color("0d0f12"),alpha),2.35,true)
	brush.draw_arc(c,r+1.45,.0,TAU,84,fade(Color("c1a16c"),alpha*.84),1.1,true)
	if marker>=.0:
		if r>38.:
			for i in 32:
				var dir=Vector2.from_angle(-PI*.5+TAU*i/32.)
				brush.draw_line(c+dir*(r+6.4),c+dir*(r+7.4+(1.65 if i%4==0 else .0)),fade(tint,.756*alpha if i%4==0 else alpha*.43),1.09,true)
		brush.draw_arc(c,r+4.,-PI*.5,-PI*.5+maxf(.001,marker)*TAU,92,fade(tint,alpha),2.16,true)
		var pin=c+Vector2.from_angle(-PI*.5+TAU*marker)*(r+4.)
		brush.draw_circle(pin,2.48,fade(IVORY,alpha),true,-1.,true)

func sound_marks(x:float,y:float,span:float,a:float,tone:Color,amount:=25,amp:=6.9):
	var player=host.speech
	var start=player.position
	var density=span/(amount-1)
	for j in amount:
		var phase=(float(j)/(amount-1)-.5)
		var f=player.envelope(start+phase*1.32) if not reduce else player.envelope(player.span*(phase+.5))
		var ht=1.+f*amp*(.81+.19*cos(phase*PI))
		var pos=x+j*density
		line(pos,y-ht,pos,y+ht,fade(tone,a*(.37+.58*f)),1.55)

func caption_words(entry:Dictionary)->String:
	if host.prefs.captions==2:return host.speech.bank[entry.id].en
	return entry.text

func voice_wrap(content:String,width:float,pt:int,font:Font)->Array:
	if host.prefs.captions!=2:return lines_for(content,width,pt,font)
	var lines=[]
	var row=""
	for word in content.split(" ",false):
		var candidate=(row+" "+word).strip_edges()
		if row!="" and font.get_string_size(candidate,-1,-1,pt).x>width:
			lines.append(row)
			row=word
		else:row=candidate
	if row!="":lines.append(row)
	return lines

func voice_caption(entry:Dictionary,x:float,y:float,width:float,height:float,compact:=false,controls:=true,inside:=false):
	var player=host.speech
	var data=player.bank[entry.id]
	var at=player.position
	var accent=GOLD
	if data.kind=="wire":accent=ICE
	if entry.id in ["vote_lost","amend_lost","repeal_lost","recall_passed","edict_denied"]:accent=Color("f19871")
	if entry.deck=="reaction":accent=Color("bdd5f7")
	var progress=clampf(at/maxf(.01,player.span),0.,1.)
	var a=1.
	if not reduce and not inside:
		a=minf(smoothstep(-.027,.193,at),1.-smoothstep(player.span+player.tail-.196,player.span+player.tail,at))
		y+=(1.-a)*10.
	var radius=32. if compact else (41. if inside else 48.)
	var cy=y+height*.5
	var cx=x+radius+11.
	var start=cx+radius+22.
	var end=x+width
	var space=end-start-(54 if controls else 24)
	var tag=entry.role
	if host.prefs.captions==0 and not inside:return
	var sy=cy-(15. if compact else 24.)
	var px=22 if compact else 25
	var content=caption_words(entry)
	var english=host.prefs.captions==2
	var font=SERIF if not english else SANS
	var pt=18 if compact else 21
	var rows=voice_wrap(content,space-8.,pt,font)
	while rows.size()>2 and pt>14:
		pt-=1
		rows=voice_wrap(content,space-8.,pt,font)
	if rows.size()==1:sy+=6.
	if compact and rows.size()>1:sy-=5.
	if not inside:
		# A single tapered iron strip leaves the portrait free of square
		# corners. Three warm highlights keep it legible on snow or fire.
		var left=cx-7.
		var edge=end-1.
		var inset=6. if compact else 10.
		var area=Rect2(left,y+2.,edge-left,height-4.)
		brush.draw_colored_polygon(round_box(area.grow(3.),10.).slice(0,-1),fade(Color("050709"),.607*a))
		brush.draw_colored_polygon(round_box(area,9.).slice(0,-1),fade(Color("111216"),.949*a))
		brushed(area.grow(-4.),.328*a)
		line(cx+29.,y+3.,cx+93.,y+3.,fade(VERMILION,.83*a),1.67)
		brush.draw_polyline(round_box(area,9.),fade(Color("85817e"),a*.9),1.22,true)
		line(cx,y+5.,edge-11.,y+5.,fade(Color("a8bac2"),a*.193))
		line(cx,y+height-5,edge-11.,y+height-5,fade(Color("090b0d"),a*.811),2.)
		line(start,y+height-inset,end-18.,y+height-inset,fade(Color("6e7079"),a*.25),1.)
		if not reduce:
			line(start,y+height-inset,start+(end-18.-start)*progress,y+height-inset,fade(accent,.77*a),1.4)
		for py in [y+11.,y+height-11.]:
			brush.draw_circle(Vector2(edge-10,py),2.77,fade(Color("07090b"),a))
			brush.draw_circle(Vector2(edge-10,py-.5),1.93,fade(Color("9e8864"),a*.78))
	voice_face(entry.face,Vector2(cx,cy),radius,a,progress if not reduce else -.1,accent)
	var name_pt=17 if compact else 18
	var hn=serif_bold.get_string_size(tag,-1,-1,name_pt).x
	var label=CHANNEL.get(data.kind,"回风镇")
	if entry.deck=="reaction":label="散会以后"
	elif entry.deck=="answer":label="回话"
	elif entry.deck=="seat":label="议事发言"
	elif entry.deck=="card":label="来信" if data.kind!="wire" else "收报"
	elif entry.deck=="sample":label="试听"
	elif entry.deck=="archive":label="表决回放" if page=="council" else "回放"
	elif entry.id.begins_with("news_") and data.kind=="square":label="街头"
	if rows.size()>1 and compact:sy-=2.
	text(start,sy,tag,name_pt,fade(accent,a),space*.65,0,serif_bold)
	var lx=start+hn+16.
	if space>hn+195.:
		line(lx,sy-12.,lx,sy+1.,fade(BRASS,.668*a))
		text(lx+12.,sy,label,14,fade(ASH,.86*a))
		sound_marks(lx+103.,sy-5.,minf(91.,space-hn-150.),a,accent,23,6.)
	var baseline=sy+(22. if compact else 30.)
	for i in mini(rows.size(),3):
		text(start,baseline+i*(pt+(3 if compact else 6)),rows[i],pt,fade(IVORY,a),space+4,0,font)
	if controls:
		var rect=Rect2(end-51.,cy-20.,39.,39.)
		var cmd="hear:stop"
		icon("close",rect.get_center().x,cy,16,fade(IVORY if hover==cmd else MUTE,a))
		hit(rect,cmd,"收起这段话")

func words_on_air():
	var actor=host.speech
	if actor.active.is_empty() or host.prefs.captions==0 or actor.paused() or host.street.active or host.film.playing():return
	var card=actor.active
	if blocked and host.tutor.active(host) and s.live.guide.at>=17:return
	if page in ["voices","settings","credits","pause","load","save","guide","chapters","shortages"]:return
	if page=="" and game and not s.events.is_empty():
		var end=w-clampf(w*.441,709.,815.)-clampf(w*.041,56.,110.)
		voice_caption(card,53.,h-451.,minf(720.,end-108.),115.)
	elif host.lens.enabled(host):
		var place=survey.broadcast_bounds(self)
		voice_caption(card,place.position.x,place.position.y,place.size.x,place.size.y-10.,true)
	elif page=="forecast":
		var span=minf(816.,front_w-74.)
		voice_caption(card,(w-span)*.5,front_y-109.,span,84.,true)
	elif place_kind!="" or layer=="tags":
		# Keep the southern strip of plots and the school label accessible.
		var width=clampf(w*.31,467.,590.)
		voice_caption(card,w-width-23.,93.,width,94.,true)
	elif host.routes.active:
		var span=clampf(w*.445,681.,796.)
		var bottom=h-(268. if status_left>0. else 213. if place_kind!="" else 177.)
		voice_caption(card,(w-span)*.5,bottom-84.,span,84.,true)
	elif page in ["lesson","inspect","plot","lot","crew","crew_names","relief","transfer"] and side_rect.has_area():
		var span=clampf(side_rect.position.x-158.,530.,798.)
		voice_caption(card,(side_rect.position.x-span)*.5,h-(306. if status_left>0. else 280.),span,115.)
	elif page in ["build","works","mine"]:
		if status_error and status_left>.0:return
		var span=minf(front_w-114.,751.)
		voice_caption(card,(w-span)*.5,h-96.,span,80.,true)
	elif page!="" or (game and s.ended):
		# It is safe to cover the decorative title image, never the voting
		# controls, the selectors below it or the window close handle.
		var span=minf(831.,front_w-362.)
		if span>=573.:
			voice_caption(card,front_x+front_w-81.-span,front_y+1.,span,80.,true)
		else:
			voice_caption(card,31.,103.,minf(623.,w*.46),110.)
	elif hud_visible:
		var span=clampf(w*.463,721.,869.)
		var y=h-(311. if status_left>.0 else 263.)
		if narrator>.0:y-=94.
		voice_caption(card,(w-span)*.5,y,span,115.)

func close_words()->bool:
	var player=host.speech
	if player.active.is_empty() or player.deck!="close" or host.prefs.captions==0:return false
	var span=clampf(w-552.,799.,1224.)
	var x=367.
	voice_caption(player.active,x,h-212.,span,109.,false,false)
	return true
