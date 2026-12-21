extends "res://ui/water_window.gd"
## Minimal controls in the same language as the town instruments.
const SHORT_NAMES=["站台","列车","车厢","钟楼","旧屋","屋内","公议厅","学校","锅炉房","泵房","机修厂","铁桥","全景","第七城"]
func street_overlay() -> void:
	var r=host.street
	exclusive()
	if r.mask>0.:fill(0,0,w,h,fade(BLACK,r.mask))
	if r.clean:return
	draw_texture_rect(top_shade,Rect2(0.,0.,w,151.),false)
	draw_texture_rect(bottom_shade,Rect2(0.,h-323.,w,323.),false)
	draw_texture_rect(bottom_shade,Rect2(0.,h-240.,w,226.),false)
	line(42,h-96,w-46,h-96,fade(BRASS,.58))
	var place=r.IDS[r.index]
	var when="回 风 镇    /    街景浏览" if r.preview else ("回 风 镇    /    "+("冬季演练" if lesson else D.date(s.turn)))
	if r.underground():when="第 七 城    /    "+("接待大厅" if r.preview else D.date(s.turn))
	text(46,51,when,18,PAPER)
	line(48,71,315,71,fade(GOLD,0.74))
	diamond(49,71,3.5,GOLD)
	if r.underground():water_nav(r)
	else:street_buttons(r,place)
	street_bar(r,place)

func street_buttons(r,place:String) -> void:
	if not r.auto and place in r.nearby.LINES:
		var sx=47.
		var sy=h-269.
		var list=r.nearby.LINES[place]
		for k in list.size():
			if not r.nearby.actor(world,place,k):continue
			var active=r.nearby.selected==k
			var label=list[k][0]
			var width=maxf(117.,label.length()*17.+57.)
			var cmd="streetcam:near_"+str(k)
			button(sx,sy,width,42.,label,cmd,1 if active else 4,"eye" if active else "","回到原来的位置" if active else "走近，听听"+label+"说什么",false,17)
			sx+=width+7.
		if r.nearby.selected>=0:
			button(sx+5,sy,157.,42.,"退后    Esc","streetcam:near_-1",2,"back","回到原来的位置",false,16)
	button(w-185,25,150,43,"返回标题" if r.preview else ("回到会议" if r.visit.source_tab>=0 else "回到城镇"),"streetcam:exit",0,"back","Esc 返回",false,17)
	button(w-344,25,148,43,"停止巡游" if r.auto else "自动巡游","streetcam:auto",2,"pause" if r.auto else "play","空格切换巡游",false,17)
	button(w-491,25,136,43,"隐藏界面","streetcam:blank",4,"eye","Tab 再次显示",false,16)
	var lens_x=w-(998 if r.preview and place in ["train","north","signal","river"] else (814 if r.preview else 655))
	button(lens_x,25,151,43,"切换近景" if r.architecture and not r.detail else ("看全景" if place in ["saloon","interior","train","river","valley"] else "看建筑"), "streetcam:alternative",4,"mark","F 切换到另一个视角",false,16)
	button(lens_x-143,25,134,43,"退出特写" if r.detail else "特写  C","streetcam:detail",2 if r.detail else 4,"eye","C 查看身边的细节，再按一次返回",false,16)
	if r.preview:
		button(w-649,25,147,43,"天气 · "+r.SKY[r.weather_id],"streetcam:refresh",4,"wind","只在标题浏览模式可用，可切换时刻和天气",false,16)
		if place in ["train","north","signal","river"]:
			button(w-826,25,166,43,"下一列进站","streetcam:dispatch",2,"rail","客车、运煤和蓄热列车轮流进站",false,16)
func street_bar(r,place:String) -> void:
	var x=43.
	var y=h-134.
	diamond(x+5,y-43,4.1,GOLD)
	line(x+12,y-43,x+48,y-43,BRASS)
	text(x+59,y-37,"%02d  /  %02d      %s"%[r.index+1,r.IDS.size(),r.plate(world)],16,GOLD,-1,0,sans_bold)
	text(x,y+11,r.NAMES[r.index],34,IVORY,-1,0,serif_bold)
	var tx=x+332
	line(tx-28,y-35,tx-28,y+12,BRASS,1.6)
	if not close_words():
		var information=r.line_for(host)
		if r.nearby.selected>=0:
			if host.prefs.captions==0:information=""
			elif host.prefs.captions==2:
				var id=host.speech.match_speech(r.nearby.quote)
				if id in host.speech.bank:information=host.speech.bank[id].en
		if r.nearby.selected>=0:
			button(w-206,y-52,156,47,"再听一遍","hear:repeat",2,"play","重听当前对白",false,16)
			var words=voice_wrap(information,w-611.,18,SERIF)
			for i in words.size():text(tx,y-27+i*25,words[i],18,IVORY,w-604.,0,SERIF)
		else:
			prose(tx+1,y-16,w-926,information,18,BLACK,28,2,SERIF)
			prose(tx,y-17,w-926,information,18,IVORY,28,2,SERIF)
			right(w-46,y-18,406,"右键转动   ·   滚轮变焦   ·   Home 复位",16,PAPER)
			right(w-46,y+10,461,"←  →  切换地点      Tab 界面      F12 拍照",16,ASH)
	else:
		var again=Rect2(w-184.,y-60.,140.,46.)
		button(again.position.x,again.position.y,again.size.x,again.size.y,"重听","hear:repeat",4,"cycle","从头听",false,16)
	var span=(w-88.)/r.IDS.size()
	for j in r.IDS.size():
		var track=r.IDS[j]
		var cmd="streetcam:"+track
		var rect=Rect2(x+j*span,h-87,span-6,50)
		var locked=track=="seventh" and not r.can_visit(host)
		var hot=(hover==cmd or track==place) and not locked
		fill(rect.position.x,rect.position.y,rect.size.x,rect.size.y,Color("313127ee") if hot else Color("101116e8"))
		line(rect.position.x,rect.position.y,rect.end.x,rect.position.y,GOLD if hot else fade(SEAM,0.95),2. if hot else 1.)
		if track==place:diamond(rect.get_center().x,rect.position.y,4.,GOLD)
		mid(rect.position.x,h-54,rect.size.x,SHORT_NAMES[j],17,fade(MUTE,.62) if locked else GOLD if hot else ASH,sans_bold if hot else SANS)
		hit(rect,cmd,("教学结束后可在标题页参观。" if lesson else "先到联席会议，向第七城请求核账。") if locked else r.NAMES[j],locked)
	if status_left>0:toast()
