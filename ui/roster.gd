extends "res://ui/offices.gd"
var population=preload("res://ui/population.gd").new()

func visible_reason(i:int) -> String:
	var h=s.homes[i]
	if h.status=="train":return "去接收站等回执"
	if h.status=="resident":return "已落户 · "+h.at
	if game.family_count(i)==0:return "名册上没有成员"
	if not lesson:
		if i in s.docket.waiting:return "退票 · 等待新住处"
		if i in s.docket.priority_seats:return "工龄修正 · 优先递补"
		if i in s.services.declined:return "登记留镇"
		if i in s.services.priority:return "已申请"
		if i in s.at_school:return "住在临时校舍"
		if s.cold[h.zone]>0:return "屋里已经冷了 %d 小时"%(12*s.cold[h.zone])
		if s.thirst or s.hunger:return "公共供应不足"
	return h.cert if h.cert!="" else "普通登记"

func personal_record(b:Rect2,y:float):
	var x=b.position.x
	var ww=b.size.x
	var i=clampi(selected_house,0,s.homes.size()-1)
	var family=s.homes[i]
	var z=family.zone
	var content=s.casebook.get(str(i),[])
	var address=family.address if family.status=="local" else family.at
	var district=D.DISTRICT_NAMES[z]
	var width=ww-508
	var tx=x+486
	art(Rect2(x,y,456,204),"home" if i<2 else "under" if family.status=="resident" else "departure" if family.status=="train" else "field" if z==2 else "works",Color.WHITE,0.58)
	draw_texture_rect(bottom_shade,Rect2(x,y+82,456,122),false)
	text(x+19,y+151,"回风镇    /    "+district,16,GOLD)
	text(x+19,y+187,game.household(i),25,IVORY,-1,0,serif_bold)
	text(x+7,y+240,clip_str(address+"     ·     "+visible_reason(i),442,17),17,PAPER)
	var advice=""
	if family.status!="local":
		advice="已从本地班表撤下。抵达接待站后核验证件。" if family.status=="train" else "接收方已登记，这户不再消耗回风镇的物资。原住处保留在证件存根里。"
	elif game.family_count(i)<1:advice="名册内已没有可供养的成员，旧记录仍可查阅。"
	else:
		var hot=estimate.hot
		row(x+8,y+292,431,"这条街的暖气","%d / %d 份热"%[hot.received[z],hot.need[z]],DANGER if hot.short[z]>0 else FROST,17)
		row(x+8,y+329,431,"余温  /  连续失温","%d   /   %d 小时"%[s.warmth[z],s.cold[z]*12],PAPER,17)
		if hot.short[z]>0:
			if hot.need[z]+hot.loss[z]>hot.max[z]:advice="支管容量不足。供热管快到上限了，先检查分区和管路改造。"
			elif estimate.next.coal==0:advice="锅炉缺煤。看看煤场还有多少存煤，或者先压低非住宅的供热。"
			else:advice="热源出力不足。检查设备磨损、发电和余热，或者先给这条街送热。"
		elif estimate.water_gap>0:advice="全镇净水有缺口。检查净水泵是否送电，确认夜班有人值守。"
		elif estimate.food_gap>0:advice="全镇口粮不够了。看看应急转换、留种和区域合同。"
		else:advice="照现在的用量，这条街暂时不愁水、口粮和暖气。"
	prose(x+8,y+383,433,advice,17,ASH,28,3)
	button(x+3,y+480,214,42,"查看镇志","page:history",2,"people")
	var readonly=s.ended or not s.events.is_empty()
	button(x+234,y+480,215,42,"查看所在街区","inspect:"+D.ZONES[z],4,"mark","",readonly or family.status!="local",16)
	subtitle(tx,y+24,width,"家庭纪事","可查到的变更   %d 笔"%content.size())
	var start=pager(tx+120,y+513,width-240,content.size(),7)
	if content.is_empty():text(tx,y+86,"登记后还没有迁居、履约或家庭变动。",18,MUTE)
	for j in mini(7,content.size()-start):
		var note=content[-1-start-j]
		var yy=y+54+j*63
		fill(tx,yy,width,57,INSET)
		text(tx+14,yy+35,D.date(note[0]),15,GOLD)
		prose(tx+169,yy+23,width-184,note[1],16,PAPER,22,2)
var sheet_turn=-1
func show_balance_book(b:Rect2,y:float):
	var x=b.position.x
	var ww=b.size.x
	if sheet_turn<0 or sheet_turn>=s.turn:sheet_turn=s.turn-1
	if sheet_turn<0:
		text(x+5,y+41,"每天早晚六点，仓库都会把收支和三条街的供热记录送过来。",18,ASH)
		return
	var values=game.balance_at(sheet_turn)
	var nav=[["上一年","year-"],["上季","season-"],["往前","-"],["往后","+"],["下季","season+"],["下一年","year+"],["最近一次","last"]]
	var interval=(ww-316)/7.
	for i in nav.size():
		var px=x+i*interval+(316 if i>=3 else 0)
		button(px,y,interval-5.,39,nav[i][0],"sheet:"+nav[i][1],4,"","",false,16)
	mid(x+interval*3,y+27,316,D.date(sheet_turn,true)+("   18:00 至次日 06:00" if sheet_turn%2 else "   06:00 至 18:00"),18,GOLD,serif_bold)
	if values.size()!=game.STRIDE:
		text(x+5,y+120,"这一天的明细没留下。可以翻翻当季的记录。",18,ASH)
		return
	var heads=["物资","交班时有","本班生产","本班领用","没能储存","调入与调出","最后剩下"]
	for j in heads.size():text(x+16+j*ww/7.,y+80,heads[j],16,ASH)
	for i in 6:
		var key=game.ACCOUNTS[i]
		var yy=y+95+i*42.
		fill(x,yy,ww,37,INSET)
		text(x+16,yy+25,D.GOODS[key]+"（"+game.Words.UNIT[key]+"）",17,GOLD)
		for j in 6:
			var n=values[i*6+j]
			text(x+16+(j+1)*ww/7.,yy+25,gain(n) if j==4 else game.Words.digits(n),17,IVORY if j==5 else (FROST if j==4 and n>0 else (DANGER if n<0 or (j==3 and n>0) else PAPER)))
		if s.has("live") and sheet_turn>=game.first_receipt():
			hit(Rect2(x,yy,ww,37.),"old_receipt:"+key+":"+str(sheet_turn),"打开当天的收支明细")
	var missing=values[38]+values[39]+values[40]
	text(x+7,y+379,"%+d °C    /    发电 %d 份煤    融雪 %d 份煤    锅炉 %d 份煤    地热 %d 份热"%[values[36],values[43],values[44],values[45],values[42]],17,PAPER)
	right(b.end.x-12,y+379,423,"缺水 %d 份    缺粮 %d 份    缺热 %d 份"%[values[38],values[39],values[40]],17,FROST if missing==0 else DANGER)
	var data=[]
	for z in 3:
		var owed=values[46+z*2]
		var supplied=values[47+z*2]
		data.append(D.DISTRICT_NAMES[z]+"   %d / %d"%( [supplied,owed] ))
	text(x+7,y+420,"供热实收 / 所需（份）     "+"         ".join(data),17,ICE)
	text(x+7,y+462,"调入和调出包括货运、施工、试制和援助。点上面任意一种物资，看这一班的来源和去向。" if sheet_turn>=game.first_receipt() else "调入和调出合计包括货运、施工、试制和援助。这一班只保留了汇总。",16,MUTE)
	var warning_count=s.docket.alerts.size()
	text(x+7,y+528,"从接任到现在，共有 %d 段时间没能供足水、粮或暖气。"%warning_count,17,GOLD)
	button(b.end.x-489,y+491,231,51,"前一处短缺","sheet:alert-",2,"back","查看从哪天开始短缺",warning_count==0)
	button(b.end.x-245,y+491,235,51,"后一处短缺","sheet:alert+",2,"go","查看从哪天开始短缺",warning_count==0)
func white_river():
	var r=s.white
	var b=folio("渡口北楼","白河聚落   /   常住 %d 人   ·   信任 %d"%[D.TOWNS.white[3]-s.services.people_left.get("white",0),s.relations.white],"world",1240.,760.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	var tx=x+500
	art(Rect2(x,y,471,269),"meeting" if r.at>=2 else "home",Color.WHITE,0.75)
	draw_texture_rect(bottom_shade,Rect2(x,y+111,471,159),false)
	text(x+17,y+206,"白河   /   渡口设施",17,ASH)
	text(x+17,y+248,r.shop,26,IVORY,-1,0,serif_bold)
	row(x,y+306,471,"安置床位","%d / %d"%( [r.beds,r.need] ) if r.at>0 else "等待名单",PAPER,18)
	bar(x,y+328,471,float(r.beds)/maxi(r.need,1),FROST if r.beds>=r.need else GOLD,10)
	row(x,y+376,471,"余料   /   接头   /   应急煤","%d    /    %d    /    %d"%[r.wood,r.parts,r.coal],PAPER,17)
	row(x,y+421,471,"诊所","照常接诊" if r.hospital else "接待站停用",FROST if r.hospital else DANGER,17)
	row(x,y+466,471,"回风镇的答复",r.pledge,GOLD,17)
	prose(x+2,y+511,467,"每两天调拨 8 份建材、2 个零件，能添 16 张床位。物资用完后，白河会拆船，临时停用诊所的供水设备。",16,ASH,26,3)
	button(x,y+575,225,43,"联系白河","visit:white",2,"world")
	button(x+242,y+575,229,43,"核对人数","river_families",4,"people","查看白河迁入人数和镇内人口变化",r.homes.is_empty())
	subtitle(tx,y+26,ww-500,"收到的白河电报","按当地发出时间排列")
	if r.letters.is_empty():prose(tx,y+110,ww-510,"白河仍在用医院做临时接待站。新电报会保留在这里。",18,MUTE)
	var start=pager(tx+76,y+579,ww-662,r.letters.size(),6)
	for j in mini(6,r.letters.size()-start):
		var line0=r.letters[-1-j-start]
		var yy=y+52+86*j
		fill(tx,yy,ww-500,80,INSET)
		text(tx+16,yy+30,D.date(line0[0]),16,GOLD)
		text(tx+184,yy+30,line0[1],19,IVORY)
		text(tx+16,yy+63,clip_str(line0[2],ww-550,16),16,ASH)
