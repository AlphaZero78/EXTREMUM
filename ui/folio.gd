extends "res://ui/speech.gd"
const Songs=preload("res://data/songs.gd")
const SLOTS=preload("res://persistence/archive.gd")

const ROOM_PLATE={
	"council":"meeting","forum":"petitioners","tech":"works","school":"blackboard",
	"register":"home","history":"empty","document":"archive","control":"embers",
	"build":"works","works":"firstlight","handoff":"thaw","region":"field","white":"blackboard",
	"goals":"under","pool":"field","supply":"stoker","crew":"stoker","forecast":"storm",
	"save":"empty","load":"departure","pause":"home","settings":"firstlight","chapters":"departure",
	"credits":"thaw","guide":"handover","voices":"meeting"
}

func room_plate() ->String:
	if page=="summit":return ["water","meeting","tickets","departure","under"][clampi(tab,0,4)]
	if page=="register":return "petitioners" if tab==4 else "home"
	if page=="tech" and choice!="":return {"A":"firstlight","B":"works","C":"home","D":"harvest","E":"storm","F":"archive"}.get(choice.left(1),"works")
	if page=="region" and choice in D.FINDS:return D.FINDS[choice][3]
	if page=="forecast" and estimate.get("weather",{}).get("temp",0)>0:return "field"
	return ROOM_PLATE.get(page,"archive")

func folio(title:String,group:String,glyph:String,width:=1146.,height:=724.) -> Rect2:
	exclusive()
	var tag=room_plate()
	var r=Rect2(roundf((w-width)*.5),roundf((h-height)*.5),width,height)
	var x=r.position.x
	var y=r.position.y
	front_x=x
	front_y=y
	front_w=width
	front_h=height
	fill(0,0,w,h,Color("121419"))
	art(Rect2(.0,.0,w,h),tag,Color(.67,.72,.78,.90))
	fill(0,0,w,h,Color("05070965"))
	brush.draw_texture_rect(vignet,Rect2(0,0,w,h),false)
	brush.draw_texture_rect(bottom_shade,Rect2(0,h-303,w,303),false)
	if kinetics.live:leaf("folio",page,7,"menu",r.get_center())
	for k in [19.,13.,8.]:
		var q=r.grow(k)
		q.position.y+=5.
		brush.draw_colored_polygon(round_box(q,17.).slice(0,-1),Color("0204064e"))
	metal(r.grow(3.),Color("0e0f12"),Color("4c4e54"),7.)
	casting_plate(r.grow(2.))
	fill(x+12,y+85,width-24,height-99,Color("0c0c102b"))
	slab(Rect2(x+5,y+7,width-10,74),iron_face,3.)
	# A strip of the department's painting is visible right across the header.
	var banner=Rect2(x+9,y+6,width-18,72)
	art(banner,tag,Color(.88,.87,.95,.81),PLATE_FOCUS.get(tag,.5))
	var fade_w=clampf(width*.66,343.,width)
	brush.draw_texture_rect(soot_fade,Rect2(x+9,y+6,fade_w,72),false)
	brush.draw_texture_rect(ash_fade,Rect2(r.end.x-9-fade_w,y+6,fade_w,72),false)
	brush.draw_texture_rect(top_shade,banner,false,Color(1.,1.,1.,.56))
	pipe_bar(x+4,y+79,width-8,5.1,false)
	line(x+23,y+83.,x+width-23,y+83.,Color("060709"),1.9)
	line(x+39,y+82.,x+148.,y+82.,VERMILION,2.24)
	for s1 in [x+18.,r.end.x-21.]:
		fill(s1-3.,y+79,9,6,Color("523b2a"))
		washer(s1+1.,y+82,4.7)
	for edge in [x+13.,r.end.x-13.]:
		washer(edge,y+14.,4.36,false)
	var casting={"letter":"law","save":"book","pause":"clock","info":"book","globe":"world","shield":"flag","wind":"clock","power":"power","water":"water","gear":"gear","music":"clock","law":"law"}.get(glyph,glyph)
	etching(casting,Vector2(x+49.,y+42.),27.,true,true)
	text(x+96,y+55,title,30,Color("090b0d"),maxf(214,width-353),0,serif_bold)
	text(x+95,y+53,title,30,IVORY,maxf(214,width-353),0,serif_bold)
	var allowance=width-211.-serif_bold.get_string_size(title,-1,-1,30).x
	if page in ["build","works","mine"] and host.g and not s.ended:
		var pos=x+125.+serif_bold.get_string_size(title,-1,-1,30).x
		button(pos,y+22.,165.,40.,host.dial()+("    继续" if pause_state else "    暂停"),"toggle",4,"play" if pause_state else "pause",host.keyname("toggle"),false,16)
		allowance-=212.
		if page=="build" and host.tutor.active(host) and s.live.guide.at==10 and tab==0:group=""
	var note=clip_str(group,maxf(80.,allowance),16)
	var len=SANS.get_string_size(note,-1,-1,16).x
	if len>0.:
		fill(r.end.x-94-len,y+23,len+19,37,Color("0c0e1087"))
		right(r.end.x-84,y+47,len+3,note,16,Color("edd7b1"))
	button(r.end.x-63,y+22,38,39,"","back",4,"close","返回　Esc")
	if kinetics.live:leaf("inside",("settings" if page=="settings" else page+"/"+str(tab)+"/"+str(subindex)+"/"+str(index)),8,"page",r.get_center())
	return Rect2(x+28.,y+100.,width-56.,height-125.)

func drawer(title:String,group:String,mark:String,width:=435.,tall:=0.) -> Rect2:
	var top=93.
	var height=h-201. if tall==0. else tall
	var x=w-width-20
	var r=Rect2(x,top,width,height)
	side_rect=r
	occupy(Rect2(x-6,top-4,width+15,height+12))
	emboss(r.grow(4.),false,false,12.)
	metal(r,Color("131418fc"),Color("686972"),6.)
	casting_plate(r)
	var ribbon=Rect2(x+6,top+7,width-12,68)
	var tag=room_plate()
	if page=="inspect":
		tag={"north":"departure","boiler":"stoker","house":"home","school":"blackboard","lab":"archive","grid":"firstlight","pump":"water","mill":"works","hall":"meeting","farm":"harvest","clinic":"blackboard","coal":"field","signal":"decree"}.get(selected,"works")
	if page=="lesson":tag="handover"
	art(ribbon,tag,Color(.83,.85,.84,.64))
	brush.draw_texture_rect(soot_fade,ribbon,false)
	brush.draw_texture_rect(ash_fade,ribbon,false,Color(1.,1.,1.,.68))
	etching(mark,Vector2(x+40.,top+41.),23.,true)
	text(x+78,top+31,group,14,ASH,width-132)
	var available=width-145.
	text(x+78,top+61,title,23 if title.length()*23<available else 20,IVORY,available,0,serif_bold)
	button(r.end.x-58,top+22,37,36,"","back",4,"close","收起　Esc")
	pipe_bar(x+7,top+75,width-14,5.,false)
	line(x+14,top+78,x+86.,top+78.,VERMILION,2.)
	return Rect2(x+22,top+94,width-44,height-113)

func subtitle(x:float,y:float,width:float,label:String,detail:="",color:=GOLD) -> void:
	text(x,y,label,18,color,width,-0,sans_bold)
	if not detail.is_empty(): right(x+width,y,width*0.62,detail,15,ASH)
	line(x,y+12,x+width,y+12,SEAM)
	diamond(x+2,y+12,2.63,BRASS)

func row(x:float,y:float,width:float,label:String,value:String,col:=IVORY,pt:=18) -> void:
	text(x,y,label,pt,ASH)
	right(x+width,y,width*0.77,value,pt,col)
	line(x,y+10,x+width,y+10,fade(SEAM,0.54))

func tabs(x:float,y:float,width:float,labels:Array) -> void:
	var span=width/float(labels.size())
	fill(x,y,width,44,Color("0b0d0f"))
	for i in labels.size():
		var cmd="tab:"+str(i)
		var px=x+i*span
		var current=i==tab
		var r=Rect2(px+2.,y+1.,span-4.,40.)
		if current:
			slab(r,brass_face,2.)
			brushed(r.grow(-2.),.077,false)
			if page!="settings" or not kinetics.live:line(px+4.,y+41,px+span-3,y+41,VERMILION,2.85)
		else:
			fill(px+1,y+2.,span-2.,40.,Color("393a42") if hover==cmd else Color("111216"))
			brushed(r.grow(-2.),.25)
			line(px+span-1,y+5,px+span-1,y+38,SEAM)
			if hover==cmd:line(px+6.,y+41.,px+span-5.,y+41.,BRIGHT,1.94)
		if span>134.:pilot_light(Vector2(px+15.,y+21.),3.15,Color("ff833b") if current else GOLD,current or hover==cmd)
		var pt=17 if span<173 else 18
		mid(px+4,y+27,span-8,labels[i],pt,INK if current else IVORY if hover==cmd else ASH,serif_bold if current else SANS)
		hit(Rect2(px,y,span-2,43),cmd)
func pager(x:float,y:float,width:float,items:int,per_page:int) -> int:
	var total=maxi(1,ceili(float(items)/per_page))
	index=clampi(index,0,total-1)
	button(x,y,46,34,"","prev",4,"back","上一页",index==0)
	button(x+width-46,y,46,34,"","more",4,"go","下一页",index==total-1)
	mid(x+48,y+23,width-96,"%d   /   %d"%[index+1,total],17,MUTE,numbers)
	return index*per_page

const WHITE_COLOR=Color.WHITE
func pause_screen() -> void:
	var actions=[["继续","back","play"],["保存进度","page:save","save"],["读取存档","page:load","book"],["镇志","page:history","clock"],["新手手册","page:guide","info"],["设置","page:settings","gear"],["重新开始","restart","cycle"],["返回标题","title","back"],["退出游戏","quit","close"]]
	if host.practice and not s.live.guide.is_empty() and not s.live.guide.finished:
		actions.insert(1,["继续新手教学","teach:resume_guide","book"] if s.live.guide.hidden else ["收起教学提示","teach:mute_guide","close"])
	var b=folio("暂停","回风镇    "+host.dial(),"pause",549.,722. if actions.size()>9 else 676.)
	var step=(b.size.y-5.)/actions.size()
	for i in actions.size():
		button(b.position.x+16,b.position.y+2+step*i,b.size.x-32,step-10.,actions[i][0],actions[i][1],1 if i==0 else 0,actions[i][2])

func file_screen(saving:bool) -> void:
	var b=folio("保存进度" if saving else "读取存档","旅程记录   /   本机离线存档","save",972,749)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	for i in SLOTS.SLOTS.size():
		var key=SLOTS.SLOTS[i]
		var data=host.saved.get(key,{})
		var dim=not data.is_empty()
		var auto=i>=4 and key!="lesson"
		var on=(not saving and dim) or (saving and not auto and ((lesson and key=="lesson") or (not lesson and i<4)))
		var cmd=("save:" if saving else "load:")+key
		var rowr=Rect2(x,y,ww,44)
		var hot=hover==cmd and on
		metal(rowr,Color("343843") if hot else INSET,GOLD if hot else SEAM,4.)
		text(x+19,y+33,SLOTS.NAMES[i],18,GOLD if on else ASH)
		if dim:
			var tm=posmod(data.turn*720+int(data.get("minute",0))+360,1440)
			var date=(D.date(mini(D.END-1,data.turn+int(data.turn%2==1 and data.get("minute",0)>=360)),true) if data.mode=="campaign" else "冬季演练")+" %02d:%02d"%[int(tm/60),tm%60]
			text(x+249,y+32,date,17,PAPER)
			text(x+438,y+32,"镇内 %d 人"%data.town,17,ASH)
			var unix=int(data.stamp)+Time.get_time_zone_from_system().bias*60
			text(x+579,y+32,Time.get_datetime_string_from_unix_time(unix,true).left(16),16,ASH)
		else: text(x+249,y+33,"尚无记录",17,SEAM)
		right(x+ww-18,y+33,110,("写入" if saving else "读取") if on else ("自动" if auto else ""),16,IVORY if on else MUTE)
		hit(rowr,cmd,data.get("headline",""),not on)
		y+=48
	var demo=host.show_preset_saves or host.excerpt!=""
	text(x,y+23,("新手教学存档" if host.practice else "战役选段存档" if demo else "战役存档")+"",16,MUTE)
	if state=="title": button(b.end.x-240,y-1,233,36,"切回正式战役" if demo else "读取选段进度","load_excerpts",2,"cycle","",false,16)

func question() -> void:
	exclusive()
	fill(0,0,w,h,Color("06080ad4"))
	if kinetics.live:leaf("confirmation",confirm_action,13,"prompt",size*.5)
	var x=w/2.-277
	var y=h/2.-124
	metal(Rect2(x,y,554,248),DARK,BRASS,10.,true)
	icon("alert",x+54,y+49,28,GOLD)
	if confirm_action=="keep_display":
		var time_left=host.display.seconds_left()
		text(x+86,y+59,confirm_text,24,IVORY,-1,0,serif_bold)
		text(x+36,y+107,"如果看不清画面，请等 %d 秒，会自动恢复。"%time_left,18,PAPER)
		bar(x+36,y+137,482,float(time_left)/host.display.SECONDS,GOLD,6.,15)
		button(x+34,y+178,229,47,"恢复    Esc","unconfirm",0)
		button(x+281,y+178,237,47,"保留    Enter","confirm",1)
		return
	text(x+86,y+59,"请确认",24,IVORY,-1,0,serif_bold)
	prose(x+36,y+103,485,confirm_text,18,PAPER,28,3)
	button(x+34,y+178,229,47,"取消","unconfirm",0)
	button(x+281,y+178,237,47,"确认","confirm",1)

func option_strip(x:float,y:float,ww:float,label:String,key:String,choices:Array,selected:int,values:=[]):
	var gap=7.
	var span=(ww-183.+gap)/choices.size()
	text(x+8,y+27,label,18,PAPER,169)
	for i in choices.size():
		var n=i if values.is_empty() else values[i]
		button(x+183.+span*i,y,span-gap,41.,choices[i],"screen:"+key+":"+str(n),1 if n==selected else 4,"","",false,17)

func resolution_list():
	var d=host.display
	exclusive()
	if kinetics.live:leaf("sizes_dim","dimmer",10,"veil",size*.5)
	fill(0,0,w,h,Color("06080acc"))
	hit(Rect2(0,0,w,h),"screen:picker")
	if kinetics.live:leaf("sizes","picker",11,"prompt",size*.5)
	var cols=4 if d.sizes.size()>18 else 3
	var rows=ceili(float(d.sizes.size())/cols)
	var ww=cols*225.+62.
	var hh=rows*53.+155.
	var x=roundf((w-ww)*.5)
	var y=roundf((h-hh)*.5)
	metal(Rect2(x,y,ww,hh),DARK,BRASS,10.,true)
	text(x+36,y+48,"三维分辨率上限" if d.draft.full else "窗口分辨率",25,IVORY,-1,0,serif_bold)
	button(x+ww-71,y+19,38,39,"","screen:picker",4,"close","返回    Esc")
	line(x+35,y+68,x+ww-35,y+68,SEAM)
	for i in d.sizes.size():
		var s=d.sizes[i]
		var note="   原生" if s==d.monitor else ""
		if not d.draft.full and s==d.room(d.draft.borderless):note="   最大"
		button(x+35+(i%cols)*225.,y+85+floori(i/float(cols))*53.,217.,44.,d.pretty(s)+note,"screen:size:"+str(i),1 if s==d.resolution() else 4,"","",false,18)
	text(x+36,y+hh-28,"全屏时，菜单和字幕始终按屏幕原生分辨率显示。" if d.draft.full else "这里只列出当前桌面能完整显示的窗口。也可以直接拖动窗口边缘。",16,ASH)

func display_options(x:float,y:float,ww:float):
	var d=host.display
	var draft=d.draft
	var changes=d.changed(host.prefs)
	option_strip(x,y,ww,"显示模式","mode",d.MODES,d.mode())
	y+=52
	text(x+8,y+27,"三维分辨率上限" if draft.full else "窗口分辨率",18,PAPER)
	button(x+183,y,47,41,"","screen:step:-1",4,"minus")
	var label=d.pretty(d.resolution())+("    原生" if draft.full and draft.full_height==0 else "")
	button(x+236,y,294,41,label,"screen:picker",2,"","查看所有可用分辨率")
	var chevron=Vector2(x+505,y+20)
	var turn=1.-2.*kinetics.approach("picker",1. if d.picker else .0,19.) if kinetics.live else 1.
	brush.draw_polyline(PackedVector2Array([chevron+Vector2(-6.,-2.*turn),chevron+Vector2(0.,4.*turn),chevron+Vector2(6.,-2.*turn)]),GOLD,1.7,true)
	button(x+536,y,47,41,"","screen:step:1",4,"plus")
	right(x+ww-7,y+27,ww-600,"屏幕    "+d.pretty(d.monitor),16,ASH)
	y+=52
	option_strip(x,y,ww,"帧率上限","framerate",["30","60","90","120","144","165","240","不限"],draft.framerate,d.FPS)
	y+=61
	line(x+6,y-7,x+ww-2,y-7,SEAM)
	y+=6
	option_strip(x,y,ww,"画面质量","quality",["节能","标准","精细"],draft.quality)
	y+=52
	option_strip(x,y,ww,"抗锯齿","antialias",["自动","关闭","FXAA","MSAA 2×","MSAA 4×"],draft.antialias)
	y+=52
	option_strip(x,y,ww,"界面大小","font",["小","标准","大"],draft.font)
	y+=54
	for i in 2:
		var key=["sync","adaptive"][i]
		var on=draft[key]
		var sw=ww*.5
		var title=["垂直同步","自适应画质"][i]
		button(x+i*sw+3.,y,sw-6.,43,title+("      开" if on else "      关"),"screen:"+key,2 if on else 4,"check" if on else "")
	y+=82
	var note="全屏下只调整三维场景，菜单和字幕保持原生清晰度。" if draft.full else "窗口尺寸以游戏画面为准，不含标题栏。按 %s 可切换全屏。"%OS.get_keycode_string(host.shortcuts["flip:full"])
	text(x+8,y,note,16,ASH)
	text(x+8,y+26,"卡顿时会暂时降低三维分辨率、远景阴影和飘雪密度。" if draft.adaptive else "已关闭自适应。三维场景会按所选分辨率固定渲染。",16,ASH)
	var output=host.get_window().size
	var effective=Vector2i((Vector2(output)*host.get_viewport().scaling_3d_scale).round())
	text(x+8,y+55,"当前输出   "+d.pretty(output)+"      /      三维画面   "+d.pretty(effective),16,MUTE)
	right(x+ww-4,y+55,299,"方向键选择     Enter 确定",16,MUTE)
	line(x+6,y+72,x+ww-3,y+72,SEAM)
	var bottom=y+88
	pilot_light(Vector2(x+14,bottom+23),4.,GOLD,changes)
	text(x+32,bottom+29,"有改动尚未应用" if changes else "当前设置已生效",17,GOLD if changes else ASH)
	button(x+ww-511,bottom,153,46,"恢复默认","screen:defaults",4)
	button(x+ww-348,bottom,139,46,"撤销改动","screen:reset",4,"","",not changes)
	button(x+ww-199,bottom,199,46,"应用设置","screen:apply",1,"check","",not changes)
	if d.picker:resolution_list()

func settings_page() -> void:
	var b=folio("设置","控制室   /   仅保存在这台电脑","gear",988.,761.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	tabs(x,y,ww,["显示与画质","声音与游戏","操作与快捷键"])
	if kinetics.live:
		var active=kinetics.flip("settings",tab*10+subindex)
		var high_x=x+kinetics.approach("settings-tab",float(tab),17.8)*ww/3.
		line(high_x+4.,y+41.,high_x+ww/3.-3.,y+41.,VERMILION,2.85)
		leaf("settings_tab",str(tab)+"/"+str(subindex),9,"page",b.get_center(),active.value<active.old)
	y+=65.
	if tab==0:
		if host.display.draft.is_empty():host.display.begin(get_window(),host.prefs)
		display_options(x,y,ww)
		return
	if tab==2:
		for j in 2:
			button(x+j*(ww+12.)*.5,y,(ww-12.)*.5,38.,["城镇与菜单","镜头与时间"][j],"sub:"+str(j),1 if subindex==j else 4,"","",false,17)
		y+=57.
		var ids=host.DEFAULT_KEYS.keys()
		var entries=ids.slice(0,16) if subindex==0 else ids.slice(16)
		for i in entries.size():
			var id=entries[i]
			var cell=x+i%2*(ww/2.+12.)
			var top=y+floori(i/2.)*51.
			var armed=keypad==id
			line(cell+6.,top+46.,cell+ww*.5-21.,top+46.,SEAM)
			text(cell+8,top+27,host.key_titles[id],18,GOLD if armed else PAPER,179.)
			if armed:
				var pulse=.5 if reduce else .5+.46*sin(time*4.042)
				brush.draw_circle(Vector2(cell+186.,top+19.5),3.8,fade(GOLD,.31+.68*pulse),true,-1.,true)
			button(cell+200,top,ww*.5-225.,39,"等待按键…" if armed else host.keyname(id),"bind:"+id,1 if armed else 4,"","点击后按新键",false,18)
		if subindex==1:
			prose(x+8.,y+381.,ww-20.,"按住鼠标左键或中键拖动地图。按住右键转动视角，滚轮拉近或拉远。",17,ASH,27,2)
		var hint="选中要改的操作，再按新键。遇到重复按键时可交换。"
		if keypad in host.key_titles:hint="正在修改「"+host.key_titles[keypad]+"」。按 Esc 取消。"
		text(x+6.,y+452.,hint,17,BRIGHT if keypad!="" else ASH,ww-203.)
		button(x+ww-180,y+423.,175.,43,"恢复默认","keys_default",2)
		return
	var prefs=host.prefs
	subtitle(x+4,y+20,ww-8,"声音","调节音量后立即生效")
	y+=54
	for id in ["volume","voice","music","ambience","effects"]:
		var value=prefs[id]
		text(x+12,y+27,{"volume":"总音量","voice":"英语人声","music":"管弦配乐","ambience":"环境声","effects":"操作与事件音"}[id],19,PAPER)
		button(x+218,y,42,37,"","vol:"+id+":-5",4,"minus")
		var cursor=kinetics.approach("volume:"+id,value/100.,18.) if kinetics.live else value/100.
		bar(x+284,y+15,399,cursor,GOLD,10.,20)
		diamond(x+284.+399.*cursor,y+20.,6.7,IVORY)
		hit(Rect2(x+281,y,403,38),"volume:"+id,"点击音量条调节")
		button(x+706,y,42,37,"","vol:"+id+":5",4,"plus")
		ticking("volume:"+id,x+ww-132.,y+28,"%d %%"%value,19,IVORY,116.,2,numbers)
		y+=46.
	y+=5.
	text(x+12,y+28,"人声字幕",19,PAPER)
	for i in 3:button(x+218+i*113,y,107.,39.,["关闭","中文","English"][i],"pref:captions:"+str(i),1 if prefs.captions==i else 4,"","来信和过场中的原始文字始终保留",false,16)
	button(x+560.,y,175.,39.,"日常呼声   "+("开" if prefs.calls else "关"),"flip:calls",2 if prefs.calls else 4,"","开关工地和天气等日常提醒。剧情中的声音会保留。",false,16)
	if not host.classic:
		y+=83.
		subtitle(x+4.,y,ww-8.,"回风镇","地图与引导")
		y+=39.
		for i in 2:
			var id=["still","hints"][i]
			var label=["减少运镜","新手提醒"][i]
			button(x+i*ww/2.+3,y,ww/2.-6,46,label+("    开" if prefs[id] else "    关"),"flip:"+id,2 if prefs[id] else 4,"check" if prefs[id] else "")
		prose(x+12,y+92,ww-24,"打开「减少运镜」，镜头不再跟着场景移动，面板只会轻轻淡入。开着「新手提醒」，地图上会提示你下一步做什么。",17,ASH,25,3)
		return
	button(x+748.,y,ww-749.,39.,"人声试听","page:voices",2,"play","听听新法案和镇上的回应",false,16)
	y+=81.
	subtitle(x+4,y,ww-8,"战役","难度只对新开的战役生效")
	y+=44
	text(x+12,y+28,"新战役难度",19,PAPER)
	for i in 3:
		button(x+218+i*235,y,225,43,["宽松","标准","严冬"][i],"pref:difficulty:"+str(i),1 if prefs.difficulty==i else 4)
	y+=58.
	for i in 2:
		var id=["still","hints"][i]
		var label=["减少运镜","新手提醒"][i]
		button(x+i*ww/2.+3,y,ww/2.-6,46,label+("    开" if prefs[id] else "    关"),"flip:"+id,2 if prefs[id] else 4,"check" if prefs[id] else "")
	text(x+12,y+79,"开启「减少运镜」会跳过自动过场。随时可从标题页重看剧情序章。",16,ASH)

func guide_page() -> void:
	var b=folio("新手手册","回风镇","book",1112.,733.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	tabs(x,y,ww,["从哪儿开始","劳动力和路","供给与救济","出山与过冬","冬季演练","常用操作","看图查暖气","口粮与配水","科研与目标"])
	var movement="".join([host.keyname("move_w"),host.keyname("move_a"),host.keyname("move_s"),host.keyname("move_d")])
	var speeds="、".join([host.keyname("speed:1"),host.keyname("speed:4"),host.keyname("speed:8"),host.keyname("speed:16"),host.keyname("speed:48")])
	var topics=[
		[["先看净水","每 12 小时全镇喝 2,400 份水，泵房只能打 1,800 份。点河东泵房，选「从煤场调 10 人」。等这 10 人到岗，水就够喝了。"],["修发电机","点旧变电房，再点「检修发电机」。工人到场后要干一天。修好以后，先给水泵和机床通电。"],["留一路给站灯","如果答应了司机，第三夜要让站灯亮着。点变电房，先断开旧机床，再接通北站灯。天亮时去北站看煤车。"],["准备入冬","南坡的粮车在夏 6 日和 13 日早上到站。先建种粮筒仓。再研究余热温室，入冬前把西口街的支管接宽。"]],
		[["怎么调人","点工厂或泵房，按加号派去 10 人，按减号让他们待命。没人待命时点「从别处调人」，选哪一处少留一组。"],["人在路上","调令一下，原岗位就少了人。等他们走到新地方才会开工。点建筑里的「跟随」看路上还要多久，点「回到全景」结束跟随。"],["怎么修路","点右下角「修建道路」。依次点两座建筑或地上的两个路口，看看能省多少时间，合适再开工。空闲工程队负责铺路。"],["新建筑","点「建设」选设施，再在地图上点空地确认。工程队到场才开工。完工后先派待命工人，再看同工种能否调出一组。点「劳动力」里的「逐栋派人」核对。"]],
		[["物资还够多久","点顶栏的物资，能看到未来 12 小时谁送来、谁领走。换到「本班至今」查刚花过的材料。要翻旧账，点「查看历年账本」。"],["家里不暖和","点供热图，先看哪条街不够暖。锅炉没人或煤烧完了，得先恢复热源。旧管到了上限，就算多烧煤也不够。"],["救急","点泵房可以烧煤融雪。到仓库用煤换口粮。锅炉房可以拿旧建材换煤。救急之后仍要安排长期供给。"],["什么时候会撤离","超过半数居民连续 4 天缺水、10 天缺粮，或在严寒中连续 5 天只能分到一半或更少的暖气，镇子会停摆。恢复供给可以阻止撤离。"]],
		[["出山找人","先研究雪道与修车棚。到区域地图选旧大学、热泉井场或山地种质库，派出考察队。接回老师后，建技术分院，再到学校安排学徒跟班。"],["怎么入城","头几年偶尔会收到邀请。停收以后，要跟外镇谈委托，或向第七城申请试点名额。拿到票只是第一步，等接收回执到了，才算安顿好。"],["三条路","可以让地表城市抵御风雪，与各镇谈联合安置，也可以接管别处并负责供养。人手和列车有限，三条路可以同时尝试。"],["春天的交接","最后一年会封山 90 天。趁列车还能通行，存够粮、热和备件。等雪停了，还要把工作教给接班的人。"]],
		[["三天的任务","这是一次独立练习。只管西口街 720 人。发电机只能带两路。确保最后一天的水、热和电都够用。"],["第一夜","白天让工程队修发电机。傍晚接通机床和站灯。天亮能收 4 份煤和 1 个零件。"],["第二天","早晨关站灯，改接水泵。留下机床再做一个零件。傍晚寒潮来时，用两个零件铺旁路，或者把住户迁到学校。"],["最后一天","留意水池和煤仓。电路会继续工作，不用重复打开。水已经够用时，关掉用不着的设备能省煤。"]],
		[["移动地图","左键或中键按住地面拖动。也可以按 "+movement+" 平移，用 "+host.keyname("move_q")+" 和 "+host.keyname("move_e")+" 旋转。右键转视角，滚轮缩放。"],["时间","按 "+host.keyname("toggle")+" 暂停或继续。按 "+host.keyname("speed:0")+" 降到慢速。"+speeds+" 分别对应 1、4、8、16、48 倍速。重要来信和供给告急时会暂停。"],["常用操作",host.keyname("page:build")+" 建设，"+host.keyname("roads")+" 修路，"+host.keyname("page:crew")+" 调人，"+host.keyname("page:tech")+" 科研，"+host.keyname("page:council")+" 公议厅，"+host.keyname("page:region")+" 出山，"+host.keyname("register")+" 人口，"+host.keyname("heat")+" 供热图，"+host.keyname("page:history")+" 镇志。Esc 返回。"],["走到街上","按 "+host.keyname("street")+" 走进街景，点人物听他们说话。按 "+host.keyname("focus")+" 换个角度，C 看细节。"+host.keyname("hud")+" 收起界面，"+host.keyname("photo")+" 拍照。"]],
		[["风往哪里吹","点「风场」。箭头指向风吹去的方向。房子能挡风，楼间的窄道里风会加急。移到屋后和河面，比一比每秒吹过几米。"],["室外有多冷","点「气温」，移到地面读数。点「看傍晚」或「看清晨」，在下方对比不同日子。按 Esc 回到现在。"],["屋里够不够暖","点「热网」，街名旁是每半天能送到的热量和需要的热量。点上方温度计，选一天看供暖预报。"],["沿着暖管往回查","支管上限减去散热，就是它最多能送到的热量。旧管太窄就铺旁路。锅炉供不上时，先看炉边有没有人，煤仓还有没有煤。"]],
		[["农站哪天收粮","头两周忙着播种。第一年夏季第 15 天，早上 6 点开始收粮。只要有人，粮就陆续入仓。冬天改收地窖里的蘑菇，产量会少很多。"],["看清每批粮的去处","点顶栏「口粮」。如果收到的粮和库存对不上，先看三条街领走多少，再看有没有因为仓满而退回的。建筒仓可以多存 18 万份。"],["温室为什么减产","每座温室都得派人。水和暖气不够，收成会减少。点「供给」里的「四季收成」查看原因，再到「分配净水」查灌溉有没有领够。"],["给锅炉留煤","在「生产调节」选择什么时候允许融雪，再设定不能动用的煤量。融雪会停在这条线上，发电和烧锅炉仍能用余下的煤。"]],
		[["从想造的东西找起","在建设页选温室，点右边的研究按钮。到了科研页，点「排入研究计划」，试验所会先做温室依赖的课题。最多可以安排三个目标。"],["为什么进度不动","先看钟是不是停了，再看试验所的工人到没到。下方是整条计划的进度。点开一门课题，可以看到这一项还要多久。"],["试制需要什么","课题研究完，还要留一支空闲工程队和材料。右下角选「等我确认」，仓库会等你点试制才发料。缺导师时，去区域地图派人考察。"],["找下一步","按 "+host.keyname("page:goals")+" 打开目标，选一组任务，再点开一行。右侧按钮会带你去对应的地方。跟踪路线只换提示，不会取消别的安排。"]]
	]
	y+=91
	for i in 4:
		var topic=topics[tab][i]
		var xx=x+i%2*(ww/2+10)
		var yy=y+int(i/2)*238
		var width=ww/2-14
		metal(Rect2(xx,yy,width,212),INSET,SEAM,7.)
		text(xx+23,yy+45,"0"+str(i+1),21,BRASS,-1,0,numbers)
		text(xx+68,yy+46,topic[0],23,IVORY,-1,0,serif_bold)
		prose(xx+23,yy+88,width-49,topic[1],18,ASH,31,4)

func credit_page() -> void:
	var b=folio("原声与故事","极点","sun",1216,762)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	var deck=host.sound
	var album=deck.ALBUM
	var track=album[deck.album_index]
	var covers=["handover","harvest","firstlight","home","stoker","tickets","decree","water","meeting","archive","field","blackboard","works","under","embers","storm","empty","vigil","thaw","handover"]
	if kinetics.live:leaf("album_cover",track,9,"flat",b.get_center())
	art(Rect2(x,y,429.,425),covers[deck.album_index],Color.WHITE,PLATE_FOCUS.get(covers[deck.album_index],.5))
	brush.draw_texture_rect(bottom_shade,Rect2(x,y+191,429,234),false)
	text(x+20,y+362,"%02d    /    %02d        ·        回风镇原声带"%[deck.album_index+1,album.size()],16,GOLD)
	text(x+19,y+405,deck.NAMES[track],26,IVORY,-1,0,serif_bold)
	if kinetics.live:brush=kinetics.on["inside"]
	var timing=deck.play_position()
	album_bar=Rect2(x+3,y+436,423,29)
	var progress=clampf(timing.x/maxf(0.01,timing.y),0.,1.)
	if kinetics.live:progress=kinetics.approach("needle:"+track,progress,18.)
	bar(x+3,y+449,423,progress,GOLD,6,0)
	diamond(x+3+423*progress,y+452,6.25,IVORY)
	hit(album_bar,"album:seek","点击跳转到曲中位置")
	text(x+3,y+487,deck.time_label(timing.x),16,ASH,-1,0,numbers)
	mid(x+88,y+487,253,"已暂停" if deck.paused_by_game else "顺序播放",16,GOLD)
	right(x+426,y+487,100,deck.time_label(timing.y),16,ASH,numbers)
	button(x,y+507,112,44,"上一首","album:prev",2,"","← 上一首")
	button(x+122,y+507,185,44,"继续" if deck.paused_by_game else "暂停","album:pause",1,"play" if deck.paused_by_game else "pause","空格暂停或继续")
	button(x+317,y+507,112,44,"下一首","album:next",2,"","→ 下一首")
	var right_x=x+461.
	var available=ww-461.
	subtitle(right_x,y+23,available,"回风镇原声带")
	button(right_x+available-206.,y-3.,201.,39.,"镇上的声音","page:voices",2,"play","听报信人、站务员和街坊说话",false,16)
	for i in album.size():
		var tag=album[i]
		var pos_x=right_x+i%2*(available/2.0+4)
		var pos_y=y+50+int(i/2)*40
		var name_id=deck.NAMES[tag]
		button(pos_x,pos_y,available/2.0-9,35,"%02d   %s"%[i+1,name_id],"listen:"+tag,2 if tag==track else 4,"play","试听《"+name_id+"》",false,16)
	var note=Songs.STORIES[track]
	if kinetics.live:leaf("album_text",track,9,"caption")
	line(right_x+1.,y+457.,b.end.x-8.,y+457.,SEAM)
	fill(right_x+1.,y+477.,3.,24.,VERMILION)
	text(right_x+17.,y+497.,note[0],20,GOLD,available-24.,0,serif_bold)
	prose(right_x+6.,y+535.,available-13.,note[1],18,IVORY,28.,4)

func ending_page() -> void:
	var safe=game.flag("survived")
	var b=folio("冬季演练" if lesson else "春季交班" if safe or not s.failed else "回风镇的最后一页","", "flag",1248.,762.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	var visual="empty" if s.failed and not safe else ("firstlight" if lesson else "thaw")
	art(Rect2(x,y,467,529),visual,Color.WHITE,0.65)
	brush.draw_texture_rect(bottom_shade,Rect2(x,y+266,467,263),false)
	text(x+22,y+441,"本次记录",17,ASH)
	text(x+22,y+485,"第 %d 天"%mini(3,ceili(s.turn/2.)) if lesson else D.date(s.turn),30,IVORY,-1,0,serif_bold)
	if not lesson:
		button(x+15,y+16,179,44,"回看城镇","review",0,"mark")
		button(x+212,y+16,189,44,"重看尾声","epilogue",0,"play")
		if s.notes.has("collapse"):button(x+16,y+355,258,47,"最后一份领用簿","shortages:all",1,"book")
		else:button(x+16,y+355,258,47,"查看交班记录","page:handoff",1,"book")
	var ix=x+501
	var d=ww-501
	var name_id="演练结束" if lesson else ("回风镇熬过了严冬" if safe else ("、".join(s.wins) if not s.failed else "全镇撤离" if s.notes.has("collapse") else "未能守住回风镇"))
	text(ix,y+36,name_id,29,IVORY,d,0,serif_bold)
	prose(ix,y+83,d,s.reason,20,ASH,31,3)
	if lesson:
		subtitle(ix,y+173,d,"三天的收支","时间   /   电路   /   水、煤、零件   /   收到的热")
		var pen=y+215
		for l in s.history:
			var label="%d 日%s    %s"%[ceili(l[0]/2.),"白天" if l[0]%2 else "夜里",game.ORDERS[l[1]]]
			var value="水 %d 份   煤 %d 份   零件 %d 个     热 %d 份"%[l[3].water,l[3].coal,l[3].parts,l[4]]
			if l[5]>0: value+="   缺 "+str(l[5])
			if l[6]>0: value+="   缺水 "+str(l[6])
			row(ix,pen,d,label,value,DANGER if l[5]+l[6]>0 else FROST,17)
			pen+=44
		text(ix,y+511,"校舍"+("安置了 45 户居民，复课延期。" if s.school_use else "仍然空闲。"),18,GOLD)
	elif s.notes.has("collapse") and s.get("live",{}).has("disaster"):
		var dossier=s.live.disaster
		var days=dossier.trend
		var cause=s.notes.collapse
		var led=game.ESSENTIAL[cause][0]
		subtitle(ix,y+180.,d,"从第一次预警到最后一次点名",D.date(dossier.at,true))
		prose(ix,y+221.,d,dossier.cause,17,PAPER,27.,2)
		row(ix,y+291.,d,"病人最多时    /    撤离前的病床","%d 人    /    %d 张"%[dossier.peak,s.clinic])
		row(ix,y+331.,d,"预警以来死于疾病、灾害和冲突的人数",str(s.lost-dossier.lost)+" 人")
		row(ix,y+371.,d,"最后一次清点时仍在镇里",str(s.resident_total)+" 人")
		text(ix,y+418.,led+"短缺期间受影响的人数",16,ASH)
		var width=(d-15.)/maxi(1,days.size())
		var max_count=maxi(1,s.resident_total+s.lost-dossier.lost)
		for j in days.size():
			var high=clampf(float(days[j][2])/max_count,.0,1.)*62.
			fill(ix+width*j,y+519.-high,width-4.,high,DANGER)
			if days.size()<=9:mid(ix+width*j,y+509.-high,width-4.,str(days[j][2]),14,IVORY,numbers)
		line(ix,y+520.,ix+d-17.,y+520.,SEAM)
	else:
		var q=game.qualify()
		row(ix,y+175,d,"保障人口","%d / %d    %.1f%%"%[q.g,q.u,100*q.rate])
		row(ix,y+218,d,"接班岗位","%d / 4"%q.spare)
		row(ix,y+261,d,"地下安置","%d 人"%s.underground)
		row(ix,y+304,d,"出生    /    自然离世    /    灾害与冲突","%d   /   %d   /   %d"%[s.births,s.natural,s.lost])
		var info=s.homes[0]
		subtitle(ix,y+356,d,"暖房证的去向","林梅一家")
		var result="目前登记在"+(info.address if info.status=="local" else info.at)+"。林岚的岗位记录为"+s.register[1][2]+"。"
		if s.register[1][3]!="":result="林岚的最后一条记录在"+D.date(s.register[1][4])+"，登记为"+s.register[1][3]+"。"
		elif info.status=="resident":result="一家人已在"+info.at+"落户。北站保留着他们的登车凭证。"
		prose(ix,y+396,d,result,18,ASH)
		if not s.winter.is_empty():
			text(ix,y+466,"整个冬天最低保障率",16,GOLD)
			for j in s.winter.size():
				var val=s.winter[j]/100.0
				fill(ix+j*30.0,y+529-45*val,22,45*val,FROST if val>=0.75 else DANGER)
	button(x,y+564,236,54,"返回标题","title",4,"back")
	button(x+255,y+564,233,54,"重新开始","restart",4,"cycle")
	button(x+504,y+564,223,54,"选择存档","page:load",0,"save")
	if not lesson and s.notes.has("collapse") and host.saved.get("emergency",{}).get("warning_key",-2)==s.live.get("disaster",{}).get("key",-1):
		button(x+743,y+564,ww-743,54,"回到首次撤离预警","load:emergency",1,"go")
		return
	button(x+743,y+564,ww-743,54,"回到寒潮前" if lesson and host.saved.get("third",{})!={} else ("开始正式战役" if lesson else "翻看镇志"),"load:third" if lesson and host.saved.get("third",{})!={} else ("new" if lesson else "page:history"),1,"go")
const CHAPTERS={
	"closure":["停收那一天","decree","广播念完了，窗口前的队伍没有散。有人昨天已经把房子交了。","安顿退票的家庭，主持听证，决定先见哪一批请愿人。"],
	"pumps":["四个岗位","firstlight","新泵开动的时候，十八个人都在鼓掌。现在，夜班只用留四个。","核对工龄和暖房证，给其他十四户找一条出路。"],
	"summit":["一千个名额","meeting","北山代表把凳子搬到桌边。她想知道，回去该告诉乡亲们能有几张票。","替几座镇子分配一千个名额。签下名单，再去见没有入选的人。"],
	"signed":["轮到你签字","under","门里的水和床一件也没多。桌上摆着当初那份停收公告。","你刚刚接管地下城。决定原有居民和新来的人以后怎么生活。"],
	"last":["最后一列车","storm","司机说，他还能跑一趟。是卸热罐、换粮煤，还是把座椅装回去？","地热井已经开了。核对热网和接班名单，留意山口关闭的时间。"],
	"seven":["末七夜","vigil","报完气温，播音员忘了关话筒。有人听见她在喊爸爸。","运夏线仍在通车。亲自守过最冷的七个夜班。"],
	"invitation":["四张进城票","tickets","林岚问，咱们要是走了，钥匙给谁？","先翻开两户人家的档案。四张车票可以送谁上车？"],
	"astride":["旧大学的窗灯","archive","山路上有位老人走得很慢。他的棉袄里塞了十六本实验记录。","大学里还有人。可以把老师请回来，也可以把学徒送出去。"],
	"river":["窗下的四张病床","blackboard","“木工我们有。你们能匀点材料吗？”","白河有九十六人滞留。送去一车木料，接四户回家，或留下物资自用。"],
	"aqueduct":["最后一只瓷杯","water","“少领一份就能多住一个人吗？”许秋摇摇头。","进接待厅，看看水表。谁愿意少领一份水，什么时候能还给他们？"],
	"drawing":["中签的人","departure","掌声停了。泵房里有人忽然问，那今晚谁来值班？","六户拿到了车票。核对当班的泵工，商量要不要换人。"],
	"trinity":["最后一个铃声","thaw","一把铜钥匙搁在窗台上。翻到第一页，纸缝里还夹着当年的煤灰。","三条路都走到了最后。检查还欠谁一封回信，谁在等下一班人来。"]
}

var chapter_focus=["closure","invitation"]
func chapters_page() -> void:
	exclusive()
	var pg=clampi(tab,0,1)
	var slice=CHAPTERS.keys().slice(pg*6,pg*6+6)
	if hover.begins_with("excerpt:") and hover.get_slice(":",1) in slice:chapter_focus[pg]=hover.get_slice(":",1)
	if host.replay_target in slice:chapter_focus[pg]=host.replay_target
	var key=chapter_focus[pg]
	var scene=CHAPTERS[key]
	var width=clampf(w*.49,768.,896.)
	var x=w-width-52.
	var y=(h-803.)*.5
	var r=Rect2(x,y,width,803.)
	front_x=x
	front_y=y
	front_w=width
	front_h=r.size.y
	event_atmosphere(key,scene[1],x,time,false)
	var stage=host.chapters.get(key,{})
	var place=D.clock(int(stage.get("at",0)))
	var left=67.
	var span=x-129.
	var order=CHAPTERS.keys().find(key)
	text(left,86,"回风北站     /     战役选段",19,IVORY,-1,0,serif_bold)
	var mark="第 %d 年　%s季 %d 日"%( [place.year,D.SEASONS[place.q],place.day] )
	line(left,h-282,left+46,h-282,GOLD,2.)
	text(left+61,h-276,mark,19,IVORY,-1,0,sans_bold)
	text(left+2,h-184,scene[0],58,BLACK,span,0,serif_bold)
	text(left,h-186,scene[0],58,IVORY,span,0,serif_bold)
	prose(left+2,h-123,span,scene[2],23,PAPER,36,2,SERIF)
	emboss(r,false,false,14.)
	metal(r.grow(-7.),Color("101215ed"),Color("8d8071"),9.)
	brush.draw_texture_rect(rolled,r.grow(-11.),true,Color(1.,1.,1.,.044))
	pipe_bar(x+12,y+87,width-24,5.8)
	etching("clock",Vector2(x+54,y+47),25,true)
	text(x+97,y+58,"战役选段",30,IVORY,-1,0,serif_bold)
	right(r.end.x-92,y+55,326,"第 %02d 段　/　共十二段"%(order+1),17,GOLD)
	button(r.end.x-67,y+24,40,41,"","back",4,"close","返回标题")
	for j in 2:
		button(x+28+j*(width-47.)*.5,y+112,(width-65.)*.5,47,["关键转折","山谷来信"][j],"tab:"+str(j),1 if j==pg else 2,"clock" if j==0 else "letter")
	for i in 6:
		var tag=slice[i]
		var episode=CHAPTERS[tag]
		var cmd="excerpt:"+tag
		var evidence=host.chapters.get(tag,{})
		var disabled=evidence.is_empty() or host.replay_target!=""
		var px=x+29.
		var py=y+180.+i*85.
		var box=Rect2(px,py,width-58.,79.)
		var lit=tag==key
		var c=GOLD if lit else ASH
		if lit:
			slab(box,iron_face,6.,Color(1.39,1.2,.97))
			fill(px+6,py+6,3.7,67,GOLD)
			brush.draw_polyline(round_box(box,6.),BRASS,1.1,true)
		else:
			line(px,py+80,box.end.x,py+80,fade(EDGE,.43))
		text(px+21,py+36,"%02d"%(i+1+6*pg),22,c,-1,0,numbers)
		text(px+74,py+33,episode[0],21,IVORY if lit else PAPER,-1,0,serif_bold)
		var info=D.clock(int(evidence.get("at",0)))
		right(box.end.x-53,py+31,197,"第 %d 年　%s季 %d 日"%[info.year,D.SEASONS[info.q],info.day],16,c)
		text(px+74,py+61,clip_str(episode[3],box.size.x-129.,16),16,ASH)
		icon("go",box.end.x-24.,py+39,21,c)
		hit(box,cmd,"从这里接班，之后可以一直玩到春末。",disabled)
	if host.replay_target!="":
		bar(x+37,y+713,width-74,host.replay_ratio,GOLD,9.,42)
		text(x+37,y+757,"正把日历翻到"+mark+"　　Esc 取消",17,IVORY)
	else:
		mid(x+24,y+729,width-48,"选一段往事，从那一天开始接管回风镇。",19,GOLD,serif_bold)
		mid(x+24,y+762,width-48,"每段都能继续玩到结局。进度另存，主战役不受影响。",16,ASH)
	for end in [x+13.,r.end.x-13.]:
		washer(end,y+13.,4.4)
		washer(end,r.end.y-13.,4.4)

func film_frame() -> void:
	exclusive()
	var film=host.film
	var piece=film.reel[film.index]
	var t=film.at
	var remaining=piece[4]-t
	var a=clampf(minf(t*2.35,remaining*2.65),0.,1.)
	fill(0,0,w,h,fade(BLACK,(1.-a)*0.9))
	brush.draw_texture_rect(top_shade,Rect2(0,0,w,163),false)
	brush.draw_texture_rect(bottom_shade,Rect2(0,h-310,w,310),false)
	fill(0,0,w,55,BLACK)
	fill(0,h-60,w,60,BLACK)
	line(55,54,w-55,54,BRASS)
	line(55,h-60,w-55,h-60,BRASS)
	text(57,35,"回 风 镇     /     EXTREMUM",17,ASH)
	right(w-64,35,260,"%02d   /   %02d"%[film.index+1,film.reel.size()],18,GOLD,condensed)
	var color=fade(IVORY,a)
	mid(w*0.15,h-166,w*0.7,piece[0],21,fade(GOLD,a),serif_bold)
	var spoken=host.speech
	if spoken.deck=="shot" and host.prefs.captions!=0:
		var phrase=piece[1] if host.prefs.captions!=2 else spoken.bank[spoken.entry].en
		var face=spoken.active.face
		var width=clampf(SERIF.get_string_size(phrase,-1,-1,25).x+132.,575.,w-158.)
		var left=(w-width)*.5
		voice_face(face,Vector2(left+43.,h-121.),38.,a,spoken.position/maxf(.01,spoken.span))
		var pt=25 if host.prefs.captions!=2 else 22
		var font=serif_bold if host.prefs.captions!=2 else SANS
		var rows=voice_wrap(phrase,width-107.,pt,font)
		for j in rows.size():
			mid(left+101.,h-103.-14.*(rows.size()-1)+j*29.,width-105.,rows[j],pt,color,font)
	else:mid(75,h-103,w-150,piece[1],26,color,serif_bold)
	if not host.get_meta("footage",false):
		text(59,h-25,"空格   下一镜    /    Esc   跳过",15,MUTE)
		button(w-234,h-50,171,40,"跳过演出","skipfilm",4,"next","直接进入当前事件",false,16)

func frozen_review() -> void:
	var r=Rect2(24,35,436,102)
	metal(r,Color("101215ee"),BRASS,8.,true)
	text(48,73,"交接后   /   回风镇",21,IVORY,-1,0,serif_bold)
	text(48,110,"仅查看地图和记录。镜头操作仍可使用。",16,ASH)
	occupy(r)
	button(w-242,33,219,53,"回到交班记录","end_again",2,"back")
	button(w-242,98,219,48,"重看尾声","epilogue",0,"play")
	var row_data=[["重看北站","north"],["回到旧屋","house"],["查看泵站","pump"],["一号锅炉","boiler"]]
	for j in 4:
		button(w*0.5-399+201*j,h-78,188,48,row_data[j][0],"revisit:"+row_data[j][1],4,"mark")
func read_mail(notes:Array,xx:float,yy:float,span:float) -> void:
	for i in mini(notes.size(),3):
		var item=notes[i]
		var py=yy+135.*i
		var paper=Rect2(xx,py,span,125)
		var shade=Color("e6d8bb") if i%2==0 else Color("d6cfaf")
		metal(paper,shade,Color("86765f"),3.)
		brush.draw_texture_rect(grain,paper.grow(-1.),true,Color(.33,.29,.20,.105))
		var ink=Color("39332e")
		var seal=Color("823e2a")
		for edge in [xx,xx+span]:
			for notch in 8:brush.draw_circle(Vector2(edge,py+10+notch*15.),2.7,Color("15171a"),true,-1,true)
		line(xx+29,py+38,xx+span-22,py+38,Color("a99173"))
		icon("letter",xx+31,py+22,19,seal)
		text(xx+51,py+29,clip_str(item[1],span-276.,17),17,seal,-1,0,sans_bold)
		right(xx+span-24,py+28,198,D.date(item[0],true),16,ink,SERIF)
		prose(xx+26,py+64,span-55,item[2],18,ink,25,3,SERIF)
	if notes.size()<3:
		var started=yy+135.*notes.size()+18.
		text(xx+8,started+6.,"原件与回信装订在一起。回溯后，尚未寄出的信会随你的决定改变。",16,ASH,span-5.)

func posted_decision() -> void:
	var pos=clampi(int(choice),0,s.decisions.size()-1)
	var record=s.decisions[pos]
	var card=s.get("transcripts",{}).get(str(pos),{})
	var notes=card.get("post",[])
	var back_page=subindex==1 and not notes.is_empty()
	var b=folio("后来的事" if back_page else "事件原件",D.date(record[0])+"    /    回风镇志  %04d"%(pos+1),"book",1192,737)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	art(Rect2(x,y,429.,b.size.y),record[3],Color.WHITE,PLATE_FOCUS.get(record[3],.5))
	brush.draw_texture_rect(bottom_shade,Rect2(x,b.end.y-290,429.,290),false)
	if card.has("reply"):
		var ans=card.reply
		brush.draw_texture_rect(bottom_shade,Rect2(x,b.end.y-277,429.,202),false)
		text(x+23,b.end.y-201,ans[1],17,GOLD,-1,0,sans_bold)
		if host.speech.match_speech(ans[2])!="":button(x+284,b.end.y-229.,126.,37.,"听回话","hear:reply:"+str(pos),4,"play","只播放这次决定的原话",false,16)
		prose(x+23,b.end.y-169,379,"“"+ans[2]+"”",18,IVORY,26,3,SERIF)
	var can_rewind=s.get("replayable",false) and card.get("at_input",-1)>=0
	if can_rewind:
		button(x+21,b.end.y-83,387,54,"回到这封信送达时","rewind:"+str(pos),1,"cycle","回到你答复之前。当前进度另存到「回溯前的战役」。")
	else:text(x+23,b.end.y-31,"已归档    /    仅供查阅",16,PAPER)
	var xx=x+463
	var span=ww-463.
	text(xx,y+41,record[1],27,IVORY,span-173 if not notes.is_empty() else span,0,serif_bold)
	if not notes.is_empty():
		button(xx+span-166,y+7,166,45,"翻回原件" if back_page else "后来的事  "+str(notes.size()),("document:" if back_page else "post:")+str(pos),2,"book" if back_page else "letter","",false,16)
	text(xx,y+87,card.get("speaker","市政厅 · 交接记录"),16,GOLD)
	linework(xx,y+108,span)
	if back_page:
		read_mail(notes,xx,y+125,span)
	else:
		prose(xx,y+141,span,card.get("story",record[2]),18,PAPER,26,7,SERIF)
		metal(Rect2(xx,y+318,span,132),INSET,BRASS)
		text(xx+16,y+350,"当时的选择",16,GOLD)
		prose(xx+16,y+383,span-39,record[2],18,IVORY,27,3)
		if not card.is_empty():
			var values=game.delta_text(card.result)
			text(xx,y+493, "当时的变化    "+(clip_str(values,span-107,16) if values!="" else "等当事人回信"),16,ASH)
	button(xx,y+545,189,47,"前一页","document:"+str(pos-1),0,"back","",pos==0)
	button(xx+200,y+545,194,47,"后一页","document:"+str(pos+1),0,"go","",pos>=s.decisions.size()-1)
	button(xx+405,y+545,span-405,47,"返回镇志","back",2,"book")
	if host.replay_target=="rewind":
		exclusive()
		fill(0,0,w,h,Color("06080add"))
		var cx=(w-658.)/2.
		var cy=(h-228.)/2.
		metal(Rect2(cx,cy,658,228),PANEL,GOLD,7,true)
		text(cx+42,cy+58,"还原当时的回风镇",27,IVORY,-1,0,serif_bold)
		bar(cx+43,cy+98,573,host.replay_ratio,GOLD,9,25)
		text(cx+45,cy+163, "正在翻到那一天    "+str(roundi(host.replay_ratio*100))+"%",17,ASH)
		button(cx+434,cy+135,181,46,"取消回溯","back",4,"back")
# The left-hand dial is a live monitor. The right-hand list never resolves
# a simulation choice. History entries refer to lines from this session.
func voice_room():
	var audio=host.speech
	var b=folio("镇上的声音","回风北站   /   收音室","clock",1224.,758.)
	var x=b.position.x
	var y=b.position.y
	var width=b.size.x
	var listening=not audio.active.is_empty() and audio.deck in ["sample","archive"]
	var focus=audio.active if listening else {}
	var recent=audio.transcript
	var entries=audio.EXAMPLES
	var item=audio.bank.get(entries[audio.example],{})
	if not listening and tab==2:
		var shelf=audio.shelves[audio.shelf]
		if not shelf.is_empty():
			if not audio.selected_id in shelf:audio.selected_id=shelf[0]
			item=audio.bank[audio.selected_id]
	elif not listening and tab==1 and not recent.is_empty():
		focus=recent[0]
		item=audio.bank[focus.id]
	elif listening:item=audio.bank[focus.id]
	var left=Rect2(x,y,485.,567.)
	art(left,"meeting" if not listening or not audio.entry.begins_with("water_") else "water",Color(.38,.45,.51))
	fill(x,y,485,567,Color("0d0f128e"))
	brush.draw_texture_rect(bottom_shade,left,false)
	brush.draw_polyline(round_box(left,7),BRASS,1.16,true)
	var c=Vector2(x+242.5,y+196)
	if not item.is_empty():
		var progress=clampf(audio.position/maxf(.1,audio.span),.0,1.) if listening else .0
		var tint=ICE if item.kind=="wire" else GOLD
		brush.draw_circle(c,151.,Color("0b0d0fc0"),true,-1.,true)
		for i in 96:
			var a=TAU*i/96.-PI*.5
			notch(c,137.,a,10. if i%8==0 else (6. if i%4==0 else 3.),tint if progress>float(i)/96. else EDGE,1.6 if i%4==0 else 1.1)
		for side in [-1,1]:
			line(c.x+154.*side,c.y,c.x+218.*side,c.y,BRASS)
			diamond(c.x+207.*side,c.y,3.5,tint)
		var face=focus.get("face",item.face)
		voice_face(face,c,122.,1.,progress,tint)
		mid(x+7.,y+390,471.,focus.get("role",item.role),24,IVORY,serif_bold)
		if listening:sound_marks(x+68,y+421,348.,1.,tint,77,11.)
		else:
			line(x+71,y+420,x+416,y+420,BRASS)
			diamond(c.x,y+420,4.,tint)
		var line1=focus.get("text",item.text)
		if host.prefs.captions==2:line1=item.en
		var face_font=SERIF if host.prefs.captions!=2 else SANS
		var pts=19
		var rows=voice_wrap(line1,424.,pts,face_font)
		while rows.size()>4 and pts>14:
			pts-=1
			rows=voice_wrap(line1,424.,pts,face_font)
		var yy=y+504.-(rows.size()-1)*13.2
		for j in rows.size():mid(x+28,yy+j*26.,429,rows[j],pts,PAPER,face_font)
	var rx=x+513.
	var rw=width-513.
	tabs(rx,y,rw,["声音选段","刚刚听过","全部录音 · 含剧透"])
	if tab==0:
		for i in entries.size():
			var k=entries[i]
			var p=audio.bank.get(k,{})
			if p.is_empty():continue
			var row_y=y+56.+i*61.
			var active=listening and audio.deck=="sample" and i==audio.example
			var cmd="hear:preview:"+str(i)
			voice_row(Rect2(rx,row_y,rw,56.),cmd,p.face,audio.EXAMPLE_NAMES[i],p.role+"    /    "+("法案与回应" if k.begins_with("law_") else CHANNEL.get(p.kind,"镇上")),active)
		line(rx+3.,y+563.,rx+rw-3.,y+563.,SEAM)
	elif tab==1:
		var begin=pager(rx+154,y+527,rw-308,recent.size(),7)
		for i in mini(7,recent.size()-begin):
			var r=recent[begin+i]
			var cmd="hear:archive:"+str(begin+i)
			var note=clip_str(r.text,rw-289,16,SERIF)
			voice_row(Rect2(rx,y+58.+i*65.,rw,59.),cmd,r.face,r.role,note,listening and audio.deck=="archive" and audio.entry==r.id)
		if recent.is_empty():
			prose(rx+19,y+109,rw-51,"在镇上听见的声音会留在这里。每次开始战役或载入进度后，保留最近的四十段。",18,ASH,31,3)
	else:
		var row_width=(rw+5.)/3.
		for k in audio.SHELVES.size():
			var filled=audio.shelves[k].size()
			var label=audio.SHELVES[k]+"    "+str(filled)
			button(rx+k%3*row_width,y+58.+floori(k/3.)*38.,row_width-5.,34.,label,"hear:group:"+str(k),1 if audio.shelf==k else 4,"","听这个分类里的录音",false,16)
		var shelf=audio.shelves[audio.shelf]
		var begin=pager(rx+141.,y+526.,rw-282.,shelf.size(),6)
		for i in mini(6,shelf.size()-begin):
			var id=shelf[begin+i]
			var data=audio.bank[id]
			var note=data.text
			if id.begins_with("seat_"):note=D.LAWS[id.get_slice("_",1).to_upper()][0]+"    ·    "+note
			var phrase=clip_str(note,rw-310.,16.)
			voice_row(Rect2(rx,y+180.+i*56.,rw,52.),"hear:library:"+id,data.face,data.role,phrase,listening and audio.entry==id)
	line(x+1,y+577,b.end.x-1,y+577,SEAM)
	text(x+3,y+610,Songs.VOICES[audio.shelf] if tab==2 else ("公议厅里的一句话，传到街上就有了回音。" if tab==0 else "要重听谁的话？"),16,ASH,width-340.)
	button(b.end.x-326,y+589,149,37,"停止播放","hear:stop",4,"pause","",not listening,16)
	button(b.end.x-166,y+589,163,37,"返回","back",2,"back","Esc",false,16)

func voice_row(area:Rect2,cmd:String,face:String,title:String,sub:String,is_on:bool):
	var x=area.position.x
	var y=area.position.y
	var r=area.end.x
	var cy=area.get_center().y
	var focused=cmd==hover or is_on
	var bg=Color("373940") if focused else INSET
	metal(area,bg,GOLD if is_on else EDGE if focused else SEAM,5.)
	voice_face(face,Vector2(x+37.,cy),19.,1.)
	text(x+79.,cy+7.,title,18,GOLD if is_on else IVORY,161.,0,serif_bold)
	text(x+248.,cy+6.,sub,16,PAPER if focused else ASH,r-x-294.)
	if is_on:sound_marks(r-42.,cy,27.,1.,GOLD,9,7.)
	else:icon("play",r-25,cy,17,GOLD if focused else ASH)
	hit(area,cmd,"从头播放")
