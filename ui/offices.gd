extends "res://ui/operations.gd"
func research_screen() -> void:
	var b=folio("科研","工务试验所    /    选中技术，查看用处和所需材料","science",1440.,797.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	var current=choice if choice in D.TECH else (research.pending(game) if not s.study_auto.is_empty() else ("D2" if not game.tech("D2") else "A6"))
	if current not in D.TECH:current="A1"
	var rowdata=D.TECH[current]
	var dep=[]
	D.prerequisites(current,s.known,dep)
	var lineage=[]
	D.prerequisites(current,{},lineage)
	# Route the actual dependencies in the gutters between the plates.
	# Completed prerequisites remain visible, even after the next season.
	for id in lineage:
		var here=Vector2(x+61+(int(id[1])-1)*144.,y+48+"ABCDEF".find(id[0])*77.+34.)
		for previous in D.TECH[id][2]:
			var start=Vector2(x+61+(int(previous[1])-1)*144.+134.,y+48+"ABCDEF".find(previous[0])*77.+34.)
			var bend=here.x-5.
			var wire=[start,Vector2(bend,start.y),Vector2(bend,here.y),here]
			if here.y==start.y:wire=[start,here]
			line_path(wire,BLACK,6.7)
			line_path(wire,FROST if game.tech(previous) else GOLD,2.41)
	for k in 6:
		mid(x+61+k*144,y+25,140,D.AGES[k],17,GOLD,serif_bold)
	for i in 6:
		var yy=y+48+i*77.
		mid(x,yy+36,47,D.SCIENCE_TOPICS[i],17,ASH)
		for j in 6:
			var id="ABCDEF"[i]+str(j+1)
			var info=D.TECH[id]
			var xx=x+61+j*144
			var ready=game.tech(id)
			var work=id in s.studies
			var required=id in dep
			var lit=id==current
			var cmd="study:"+id
			var clickable=info[2].all(func(k):return game.tech(k))
			var r=Rect2(xx,yy,134,67)
			var on_wire=id in lineage
			var tint=Color(.83,.987,1.21) if ready else (Color(1.35,1.08,.78) if work or on_wire else Color.WHITE if clickable else Color(.68,.69,.74))
			slab(r,brass_face if lit else iron_face,5.,Color.WHITE if lit else tint)
			draw_polyline(round_box(r,5.),IVORY if lit or hover==cmd else (FROST if ready and on_wire else (BRASS if on_wire else SEAM)),1.35,true)
			var ink=INK if lit else (FROST if ready else (GOLD if work or on_wire else MUTE))
			text(xx+10,yy+21,id,15,ink,41,0,condensed)
			right(xx+124,yy+21,82,"已掌握" if ready else ("等试制" if game.study_complete(id) else game.study_label(id) if work or game.study_units(id)>0 else str(info[1])+" 季"),14,ink)
			line(xx+10,yy+28,xx+123,yy+28,Color("67452472") if lit else Color("181a1dcc"))
			mid(xx+3,yy+50,127,info[0],16 if info[0].length()<=7 else 14,INK if lit else IVORY if ready or on_wire or clickable else ASH,serif_bold if lit else SANS)
			if not ready and (work or game.study_units(id)>0):bar(xx+5,yy+59,124,game.study_percent(id),INK if lit else (ICE if work else GOLD),4.)
			hit(r,cmd,info[3]+("\n"+research.eta(game,id) if work else ""))
	research.inspector(self,b,current)
	research.strip(self,b)

func school_page() -> void:
	var b=folio("山谷学校","专业培养    /    跟班两季，合办或进修三季","book",1127.,769.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	subtitle(x,y+24,ww,"师徒与接班人","校舍暂住户尚未迁出" if s.school_use else "在校班级    %d    /    建成分院    %d"%[s.training.size(),game.built("lab")])
	var k=0
	for id in game.DUTY:
		var py=y+52+k*67
		var occupation=game.DUTY[id]
		var expert=id in D.FINDS
		var person="等待安排"
		var full=id in s.grads
		var cmd="do:train:"+id
		var note="由工班师傅带教"
		var label="跟班试岗"
		if expert:
			if game.available_tutor(id):
				note=s.mentors[id].get("method","本地聘任")+"  ·  导师到位"
			else:
				note="需考察"+D.FINDS[id][0]
				label="前往考察"
				cmd="visit:"+id
		if full: person="已能独立值班"; label="已完成"
		elif id in s.training: person="还要 %d 季"%s.training[id][0];label="带教中"
		elif id in s.handover and s.handover[id]: person="自动化值守";label="完成";full=true
		fill(x,py,ww,57,INSET)
		if expert and id in s.mentors:headshot(9+["college","springs","seeds"].find(id),Rect2(x+7,py+6,44,44))
		else:icon("science" if expert else "people",x+29,py+29,22,GOLD)
		text(x+55,py+36,occupation+("专业" if expert else "接班"),18,IVORY)
		text(x+237,py+36,note,17,ASH)
		text(x+509,py+36,person,17,FROST if full else ICE)
		var method=s.mentors.get(id,{}).get("method","本地聘任")
		var amount={"两地合办":"3 份建材、3 个零件","本地聘任":"5 份建材、3 个零件","异地进修":"5 份建材、3 个零件、2,400 份口粮和 1 个车次"}[method]
		if id in s.training and cmd.begins_with("visit:"):label="恢复带教"
		button(x+ww-213,py+7,201,43,label,cmd,2 if "visit:" in cmd else 1,"","培养成本  "+amount,full or (id in s.training and cmd.begins_with("do:")),17)
		k+=1
	prose(x,y+551,ww-312,"前四项是交接岗位，后三项是科技胜利所需的专业。可以聘请外来导师、与南坡合办，或派学员外出进修。鼠标停上去能看成本。",17,ASH,26,3)
	button(b.end.x-272,y+531,266,52,"查看校舍","inspect:school",4,"mark")

const Ballots=preload("res://data/ballots.gd")
const MINUTES_PER_PAGE=7
var minute_source=[]
var minute_pages=[]

func minutes_book()->Array:
	# The active campaign appends entries. A load or rewind swaps arrays.
	if not is_same(s.hearings,minute_source) or minute_pages.size()!=s.hearings.size():
		minute_source=s.hearings
		minute_pages=Ballots.book(s)
	return minute_pages

func council_record()->Dictionary:
	if page!="council" or tab not in [0,2] or s.hearings.is_empty():return {}
	if tab==2:
		var pos=s.hearings.size()-1-maxi(0,index)*MINUTES_PER_PAGE-clampi(subindex,0,MINUTES_PER_PAGE-1)
		return minutes_book()[maxi(0,pos)]
	if s.vote_season!=D.clock(s.turn).season:return {}
	var rec=minutes_book().back()
	if rec.topic!=choice or rec.leaf!=clampi(subindex,0,1):return {}
	return rec

func roll_header(ll:float,y:float,span:float,count:int,rec:Dictionary):
	var actual=not rec.is_empty()
	var title="废止表决" if actual and rec.side<0 else ("九席表决" if actual and not rec.assigned else "九席意见")
	text(ll,y+229.,title,20,IVORY,151.,0,serif_bold)
	text(ll+127.,y+228.,"点头像听代表发言" if not actual or Ballots.full_roll(rec) else "原件没有留下逐席记录",15,ASH)
	for j in 9:
		var marker=Vector2(ll+span-299.+j*15.4,y+221.)
		draw_circle(marker,4.5,FROST if j<count else Color("51545e"),true,-1.,true)
		if j==4:line(marker.x,y+210.,marker.x,y+213.5,BRIGHT,2.)
	right(ll+span-4.,y+229.,155.,("赞成" if actual else "预计")+"    %d / 9 席"%count,18,FROST if count>=5 else DANGER,sans_bold)
	line(ll,y+244,ll+span,y+244,RAIL)

func council_archive(b:Rect2,y:float):
	var x=b.position.x
	var ww=b.size.x
	if s.hearings.is_empty():
		etching("law",Vector2(x+ww*.5,y+195.),52.,true,true)
		mid(x,y+299.,ww,"还没有表决记录",25,IVORY,serif_bold)
		mid(x,y+341.,ww,"九席投过票后，书记员会在这里留一份原件。",18,ASH)
		button(x+ww*.5-119.,y+388.,238.,47.,"翻看常规议题","tab:0",4,"book")
		return
	var rows=minutes_book()
	var start=pager(x,y+514.,304.,rows.size(),MINUTES_PER_PAGE)
	var visible_rows=mini(MINUTES_PER_PAGE,rows.size()-start)
	subindex=clampi(subindex,0,visible_rows-1)
	var sheet=council_record()
	fill(x,y,304.,498.,Color("08090bc8"))
	brushed(Rect2(x+2.,y+2.,300.,494.),.225)
	for i in visible_rows:
		var row=rows[-(i+1+start)]
		var cmd="sub:"+str(i)
		var lit=i==subindex
		var py=y+i*71.
		var rect=Rect2(x,py,304.,70.)
		if lit:
			slab(rect.grow(-.9),iron_face,2.8,Color(1.43,1.405,1.36))
			fill(x+1.,py+1.,4.,68.,VERMILION)
			poly([Vector2(x+301.,py+27.),Vector2(x+308.,py+34.),Vector2(x+301.,py+41.)],BRIGHT)
		elif hover==cmd:fill(x+1.,py+1.,302.,68.,Color("393940cf"))
		text(x+16.,py+26.,D.date(row.turn),15,CHALK if lit else MUTE,184.)
		text(x+16.,py+55.,clip_str(row.name,210.,19,serif_bold),19,IVORY if lit else PAPER,213.,0,serif_bold)
		right(x+285.,py+26.,98.,"%d / 9"%row.yes,16,ASH,condensed)
		right(x+285.,py+55.,69.,row.label,16,FROST if row.passed else DANGER,sans_bold)
		line(x+10.,py+70.,x+295.,py+70.,Color("67697685"))
		hit(rect,cmd)
	var ll=x+332.
	var span=ww-332.
	text(ll,y+24.,"公议厅    /    "+D.LAWS[sheet.topic][0],20,CHALK,span-332.,0,serif_bold)
	right(ll+span-3.,y+23.,326.,"表决簿    第 %03d 号"%(sheet.pos+1),16,MUTE)
	var paper=Rect2(ll,y+43.,span,149.)
	slab(paper,parchment,3.2)
	draw_texture_rect(linen,paper.grow(-3.),true,Color(.61,.54,.44,.14))
	line(ll+10.,y+44.,ll+10.,y+190.,Color("99513795"))
	line(ll+13.,y+44.,ll+13.,y+190.,Color("99513763"))
	text(ll+30.,y+79.,sheet.name,24,INK,span-244.,0,serif_bold)
	right(ll+span-33.,y+78.,221.,D.date(sheet.turn),18,NOTE_INK,serif_bold)
	line(ll+28.,y+93.,ll+span-28.,y+93.,Color("5f4b395e"))
	var line1="这项提议未获五票，原有安排不变。"
	if sheet.assigned:line1="暖房告示已签发。九席的意见随告示存档。"
	elif sheet.side<0:
		if sheet.passed:line1="旧法今天废止。发出去的证件仍然有效，直到原定的日期。"
	elif sheet.passed:line1=game.VOTE.IMPACT[sheet.topic][sheet.side]
	prose(ll+30.,y+125.,span-197.,line1,17,INK,25,2)
	var kind="暖房告示" if sheet.assigned else sheet.kind
	text(ll+30.,y+177.,"%s    /    %d 票赞成"%[kind,sheet.yes],16,OXIDE,-1,0,sans_bold)
	draw_set_transform(Vector2(ll+span-83.,y+141.),-.103)
	var ink=Color("8b3524dd")
	frame(-49,-24,98,48,ink,2.2)
	frame(-45,-20,90,40,ink,1.25)
	mid(-45,8.,90,sheet.label,23,ink,serif_bold)
	draw_set_transform(Vector2.ZERO)
	roll_header(ll,y,span,sheet.yes,sheet)
	if Ballots.full_roll(sheet):roll_tiles(ll,y,span,sheet.seats,sheet.topic)
	else:mid(ll,y+352.,span,"这份旧档案只留下了总票数。",18,ASH)
	text(ll,y+478.,"这是当时的记录。重听发言不会改变这一票。",16,ASH)
	var vo=host.speech
	var hearing=vo.deck=="archive" and vo.entry in sheet.notice
	var replay="重听传令和回话" if sheet.notice.size()>1 else ("重听废止令" if sheet.passed else "重听书记员宣读结果")
	var available=not sheet.notice.is_empty() and sheet.notice.all(func(k):return k in vo.bank)
	button(ll,y+504.,span-331.,48.,("停止回放" if hearing else replay) if available else "没有留下录音","hear:minutes",1,"close" if hearing else "play","播放这一次表决的结果",not available)
	button(ll+span-317.,y+504.,317.,48.,"返回常规议题","tab:0",4,"back")

func roll_tiles(ll:float,y:float,span:float,voices:Array,topic:String):
	for j in 9:
		var person=voices[j]
		var bx=ll+j%3*span/3.
		var by=y+248.+int(j/3)*68.5
		var col=FROST if person[2] else DANGER
		var tile=Rect2(bx+1.,by,span/3.-5.,67.)
		var role_id="seat_"+topic.to_lower()+"_"+str(j)
		var signed=person[4]==game.VOTE.IDS[j]
		var can_hear=signed and role_id in host.speech.bank
		var cmd="hear:seat:"+str(j)
		var active=host.speech.entry==role_id
		var speak=can_hear and (cmd==hover or active)
		if speak:
			fill(bx+1.,by+2.,tile.size.x-3.,63.,Color("35353fc7"))
			fill(bx+1.,by+3.,2.1,61.,BRIGHT)
		line(bx+6.,by+67.,bx+tile.size.x-5.,by+67.,Color("8589945e"))
		var face=("representatives/" if j<6 else "specialists/")+str(j%6)
		if signed:
			voice_face(face,Vector2(bx+35.,by+33.),22.5,1.,host.speech.position/maxf(.001,host.speech.span) if active else -.1,col)
		else:
			etching("people",Vector2(bx+35.,by+33.),20.,true,false)
		var stance="空席" if person[4]<0 else "赞成" if person[2] else "保留"
		text(bx+72.,by+26.,clip_str(person[0],115.,17),17,IVORY,117.,0,serif_bold)
		right(tile.end.x-14.,by+26.,59.,stance,15,col,sans_bold)
		text(bx+72.,by+50.,clip_str(person[1],tile.size.x-124.,15),15,ASH,tile.size.x-107.)
		if active:sound_marks(tile.end.x-56.,by+44.,39.,1.,BRIGHT,11,6.6)
		elif can_hear:icon("play",tile.end.x-25.,by+44.,13,BRIGHT if speak else MUTE)
		hit(tile,cmd,("听"+person[0]+"说话\n" if can_hear else "")+person[5]+"\n"+stance+"  ·  "+person[3],not can_hear)

func council_page() -> void:
	var b=folio("回风镇公约","公议厅    /    九席中至少五票同意","law",1268.,786.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	tabs(x,y,ww,["常规议题","紧急令","表决记录"])
	y+=60
	if tab==1:
		text(x,y+31,"同一时期只执行一项紧急令。期限为 30 天，消耗 6 点公信。",18,PAPER)
		for i in 3:
			var title=["临时迁校","紧急检修","增派夜班"][i]
			var desc=["让西口街两排住户迁入学校，暂停正常授课。居民需另建宿舍才能复课。","调集工人清除结冰的进水栅，恢复机组压力。","增加两个临时工班，期满会重新核对常设班表。"][i]
			var yy=y+71+130*i
			metal(Rect2(x,yy,ww,112),INSET,SEAM)
			text(x+24,yy+41,title,21,GOLD,-1,0,serif_bold)
			text(x+24,yy+79,desc,17,ASH,ww-315)
			button(b.end.x-252,yy+36,227,48,"颁布","do:edict:"+["relief","repair","night"][i],2,"law")
		text(x,y+503,("目前有紧急令，至 "+D.date(s.decree_until)) if s.emergency!="" else "目前没有执行中的紧急令。",17,MUTE)
		return
	if tab==2:
		council_archive(b,y)
		return
	if choice not in D.LAWS:choice="L01"
	# The index is punched into the left-hand binding. A thin brass cursor
	# marks the leaf, the red tick records a law already in force.
	var rail_x=x+308.
	fill(x,y+1.,304.,560.,Color("08090bc8"))
	brushed(Rect2(x+2.,y+2.,300.,557.),.225)
	line(rail_x+7.,y+2.,rail_x+7.,y+557.,Color("07080a"),2.)
	line(rail_x+9.,y+2.,rail_x+9.,y+557.,Color("73747d8a"))
	for i in D.LAWS.size():
		var key=D.LAWS.keys()[i]
		var py=y+i*46.6
		var lit=choice==key
		var cmd="law:"+key
		var active=game.law(key)
		var ready=game.open_law(key)
		var rect=Rect2(x,py,304,46.)
		if lit:
			slab(rect.grow(-.9),iron_face,2.8,Color(1.43,1.405,1.36))
			fill(x+1.,py+1.,4.4,44.,VERMILION)
			line(x+5,py+1.,x+301.,py+1.,Color("999ba2"))
			poly([Vector2(x+301.,py+16.),Vector2(x+308.,py+23.),Vector2(x+301.,py+30.)],BRIGHT)
		elif hover==cmd:fill(x+1.,py+1.,302.,44.,Color("393940cf"))
		line(x+10.,py+46.,x+295.,py+46.,Color("67697685"))
		text(x+16.,py+29.,key.right(2),16,BRIGHT if lit else PAPER if ready else MUTE,43,0,condensed)
		text(x+59.,py+30.,D.LAWS[key][0],18,IVORY if lit else PAPER if ready else MUTE,157.,0,serif_bold if lit else SANS)
		var state_label=("待议" if active==-1 else ["甲案施行","乙案施行"][active]) if ready else "第 %d 年"%D.LAW_YEAR[i]
		right(x+286.,py+29.,91.,state_label,15,FROST if active>=0 else ASH if ready else MUTE)
		if active>=0:pilot_light(Vector2(x+211.,py+23.),2.83,BRIGHT)
		hit(rect,cmd)
	var rules=D.LAWS[choice]
	var allow=game.open_law(choice)
	var ll=x+332
	var span=ww-332
	var pressed=s.vote_season==D.clock(s.turn).season
	var i=clampi(subindex,0,1)
	var recorded=council_record()
	var voices=recorded.seats if Ballots.full_roll(recorded) else (game.vote_info(choice,i) if recorded.is_empty() else [])
	var count=recorded.yes if not recorded.is_empty() else voices.filter(func(a):return a[2]).size()
	text(ll,y+24.,"第 "+str(int(choice.right(2)))+" 卷    /    "+rules[0],20,CHALK,span-329.,0,serif_bold)
	right(ll+span-3.,y+23.,326.,"本季表决已结束" if pressed else "本季还可表决一次",16,MUTE)
	for side in 2:
		var bx=ll+side*(span/2+6)
		var by=y+43
		var width=span/2-7
		var rect=Rect2(bx,by,width,149.)
		var cmd="sub:"+str(side)
		var selected_side=side==i
		var force=game.law(choice)==side
		var tone=INK if selected_side else IVORY
		if selected_side:
			slab(rect,parchment,3.2)
			draw_texture_rect(linen,rect.grow(-3.),true,Color(.61,.54,.44,.14))
			line(bx+9.,by+2.,bx+9.,by+147.,Color("99513795"))
			line(bx+12.,by+2.,bx+12.,by+147.,Color("99513763"))
			line(bx+19.,by+49.,rect.end.x-18.,by+49.,Color("5f4b395e"))
			fill(bx+width-67.,by+1.,43.,4.,OXIDE)
		else:
			metal(rect,Color("23252c") if hover==cmd else INSET,CHALK if hover==cmd else SEAM,4.)
			brushed(rect.grow(-4.),.278)
			line(bx+19.,by+49.,rect.end.x-18.,by+49.,SEAM)
		var letter="甲" if side==0 else "乙"
		text(bx+24.,by+35.,letter,21,OXIDE if selected_side else BRIGHT,36.,0,serif_bold)
		line(bx+57.,by+16.,bx+57.,by+37.,NOTE_INK if selected_side else RAIL)
		text(bx+73.,by+35.,rules[1+side*2],21,tone,width-88.,0,serif_bold)
		prose(bx+24.,by+77.,width-45.,game.VOTE.IMPACT[choice][side],17,INK if selected_side else ASH,25,2)
		var tag="施行中" if force else ("当前提案" if selected_side else "查看此案的票向")
		if selected_side and not recorded.is_empty() and not force:
			tag="已废止" if recorded.side<0 and recorded.passed else "未通过"
		text(bx+24.,by+130.,tag,15,OXIDE if selected_side else (FROST if force else GOLD),-1,0,sans_bold)
		if selected_side:
			for k in 19:fill(rect.end.x-112.+k*4.82,by+121.,1. if k%3 else 2.3,10.,Color("6c533967"))
		else:icon("go",rect.end.x-25.,by+124.,16.,ASH)
		hit(rect,cmd)
	roll_header(ll,y,span,count,recorded)
	if not voices.is_empty():roll_tiles(ll,y,span,voices,choice)
	else:mid(ll,y+352.,span,"这份旧档案只留下了总票数。",18,ASH)
	var no_vote=pressed or not allow or i==game.law(choice)
	var note="每季只能表决一次。没通过，也要等到下季才能再提。"
	if not allow:note="第 %d 年起可以提交。现在可以先听听代表的意见。"%D.LAW_YEAR[int(choice.right(2))-1]
	elif not recorded.is_empty():
		note=D.date(recorded.turn)+"    "+recorded.name+"    ·    %d 票赞成，%s。"%[recorded.yes,recorded.label]
		if recorded.assigned:note="暖房告示已签发。九席的意见随告示存档。"
	elif pressed:note="本季已投过票。这里显示的是各席现在的意向。"
	elif i==game.law(choice):note="本案正在施行。要换另一案，可以提请修订，也可以另外表决废止。"
	elif count<5:note="还差 %d 票。召开听证，看看哪些条件能让代表改变主意。"%(5-count) if game.bonus("forum")==0 else "听证已经结束，眼下还差 %d 票。"%(5-count)
	text(ll,y+478,note,16,ASH,span)
	button(ll,y+504,229,48,"召开听证" if game.bonus("forum")==0 else "听证已完成","page:forum",4,"people","选出愿意兑现的承诺，争取相关代表支持",not allow or pressed or game.bonus("forum")>0)
	button(ll+242,y+504,224,48,"废除现行法","do:law:"+choice+":-1",4,"","交九席重新表决",game.law(choice)<0 or pressed)
	if not recorded.is_empty():
		button(ll+478,y+504,span-478,48,"翻看表决记录","minutes",2,"book","查看原件，重听这次表决的结果")
	else:
		var submit="提交"+("甲案" if i==0 else "乙案")+"   ·   预计 %d 票"%count
		if no_vote:submit="尚未开放" if not allow else ("施行中" if i==game.law(choice) else "下季可议")
		button(ll+478,y+504,span-478,48,submit,"do:law:"+choice+":"+str(i),1,"law","本季仅一次常规投票",no_vote)

const STOPS={
	"south":[0.50,0.86],"grey":[0.21,0.326],"white":[0.782,0.68],"north":[0.69,0.137],"seventh":[0.86,0.376],
	"college":[0.38,0.654],"siding":[0.151,0.53],"seeds":[0.258,0.833],"radio":[0.48,0.221],"springs":[0.12,0.139],"village":[0.65,0.448],"local":[0.45,0.45]
}
var map_chart:SubViewport
var chart_source=preload("res://ui/chart.gdshader")
func initialize_chart():
	map_chart=SubViewport.new()
	map_chart.size=Vector2i(1260,906)
	map_chart.render_target_update_mode=SubViewport.UPDATE_ONCE
	map_chart.disable_3d=true
	var chart=ColorRect.new()
	chart.size=Vector2(1260.,906.)
	chart.material=ShaderMaterial.new()
	chart.material.shader=chart_source
	map_chart.add_child(chart)
	add_child(map_chart)

func geo_panel(r:Rect2) -> void:
	if not map_chart: initialize_chart()
	draw_texture_rect(map_chart.get_texture(),r,false)
	frame(r.position.x,r.position.y,r.size.x,r.size.y,BRASS,1.33)
	var pt={}
	for id in STOPS:
		pt[id]=r.position+Vector2(STOPS[id][0]*r.size.x,STOPS[id][1]*r.size.y)
	for edge in [["local","siding"],["siding","grey"],["grey","springs"],["grey","radio"],["radio","north"],["local","south"],["local","college"],["south","seeds"],["local","village"],["village","seventh"],["seventh","north"],["seventh","white"],["south","white"],["grey","local"]]:
		var a=pt[edge[0]]
		var d=pt[edge[1]]
		var v=(d-a).normalized().orthogonal()
		draw_line(a,d,fade(BLACK,0.72),4,true)
		draw_line(a,d,fade(BRASS,0.73),1.4,true)
		for k in range(0,int(d.distance_to(a)),8):
			var near=a.move_toward(d,k)
			draw_line(near+v*2.4,near-v*2.4,BRASS,1.04,true)
	for op in s.voyages:
		var start=pt.local
		var end=pt[op.id]
		draw_dashed_line(start,end,FROST,1.61,8.)
		var point=start.lerp(end,clampf(float(s.turn-op.from)/maxi(1,op.at-op.from),0.,1.))
		diamond(point.x,point.y,6.63,FROST)
	for id in s.exploring:
		var r1=s.exploring[id]
		var outward=r1.phase=="scout"
		var p=pt.local.lerp(pt[id],clampf(float(s.turn-r1.depart)/maxi(1,r1.at-r1.depart),0.,1.)) if outward else pt[id].lerp(pt.local,clampf(float(s.turn-r1.at)/maxi(1,r1.back-r1.at),0.,1.))
		draw_dashed_line(pt.local,pt[id],SUN,2.0,9.)
		draw_circle(p,6.,IVORY)
	for key in pt:
		var pos=pt[key]
		var central=key=="local"
		var town=key in D.TOWNS
		var label="回风镇" if central else (D.TOWNS[key][0] if town else D.FINDS[key][0])
		var cmd="visit:"+key
		var marked=choice==key or hover==cmd
		var col=GOLD if central or marked else (DANGER if key in s.opponents else FROST if key in s.mandates or key in s.visited else (IVORY if town else ICE))
		var radius=21.0 if central else 16 if town else 12
		draw_circle(pos,radius+3,BLACK,true,-1.0,true)
		draw_circle(pos,radius,col,false,1.54,true)
		if central or town:
			icon("build" if central else ("shield" if key in s.territory else "flag"),pos.x,pos.y,radius*1.28,col)
		else:diamond(pos.x,pos.y,5.45,col)
		if marked: ring_arc(pos,radius+7.,0.,TAU,GOLD,1.91)
		var box=Rect2(pos.x-60,pos.y+radius+5,120.,28)
		fill(box.position.x,box.position.y,box.size.x,box.size.y,Color("101116de"))
		mid(box.position.x,box.position.y+19,box.size.x,label,16,col)
		hit(Rect2(pos.x-61,pos.y-radius-7,122,2*radius+42),"back" if central else cmd,label)
	var north=Vector2(r.end.x-46,r.position.y+49)
	ring_arc(north,21,0.,TAU,BRASS)
	diamond(north.x,north.y,12,GOLD)
	mid(north.x-19,north.y-26,38,"N",15,IVORY,numbers)
	text(r.position.x+16,r.end.y-15,"北纬 48°     铁路局联合测绘    ·    谷地联络图",13,ASH)

func region_page() -> void:
	var b=folio("山外地区","区域事务   /   当季可调车次 %d 个"%s.rail,"world",1374.,787.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	if choice not in STOPS: choice="south"
	if choice=="local": choice="south"
	geo_panel(Rect2(x,y,775,547))
	var xx=x+803
	var span=ww-803
	var id=choice
	var info=D.TOWNS.get(id,D.FINDS.get(id))
	var town=id in D.TOWNS
	art(Rect2(xx,y,span,142),info[7] if town else info[3])
	text(xx,y+184,info[0],25,IVORY,-1,0,serif_bold)
	right(b.end.x,y+183,250,("信任   %d / 100"%s.relations[id] if id!="seventh" else "地下声望  %d / 100"%s.standing) if town else ("已抵达" if id in s.visited else "等待考察"),17,GOLD)
	prose(xx,y+222,span,info[2] if town else info[1],17,ASH,24,2)
	if town:
		var trade=game.trade_cost(id,"trade")
		var aid=game.trade_cost(id,"aid")
		var outbound=game.exchange_issue(id,"trade")
		var not_aid=game.exchange_issue(id,"aid")
		var blocked=id in s.opponents
		var flow=game.room_warning(id,estimate) if not blocked else ""
		var fall="列车到站时，北站要亮灯，或有 20 名运输工接车。"
		var eta=game.display_moment(game.arrival_time(id)*720)
		var schedule="预计 "+eta+" 到站"
		var why=outbound
		var sent=false
		for job in s.voyages:
			if job.id!=id:continue
			sent=true
			schedule="在途，预计 "+game.display_moment(job.at*720)+" 到站"
			why=fall if "L" not in s.grid and game.at_work("rail")<2 else "上一车还没到。收货满 12 天后，可以再签约。"
		var benefit=game.Words.price(game.incoming(id))
		if blocked:
			text(xx,y+284.,"恢复通行要先停战。赔偿需要",17,GOLD)
			text(xx,y+312.,game.Words.price(game.trade_cost(id,"reparation")),16,PAPER)
			var issue=game.exchange_issue(id,"reparation")
			button(xx,y+375.,span,45.,"赔偿并恢复联络","do:reparation:"+id,1,"letter",issue,issue!="")
			why=issue
		else:
			text(xx,y+278.,"可换回 "+benefit,18,ICE,span)
			text(xx,y+305.,"发车要用 "+game.Words.price(trade),16,IVORY,span)
			text(xx,y+333.,schedule,16,GOLD,span)
			button(xx,y+376.,span*.5-5.,45.,"签贸易合同" if not sent else "等上一车到站","do:trade:"+id,1,"rail",outbound if outbound!="" else ("交货后，地下声望上升 5 点。" if id=="seventh" else "交货后，当地信任上升 5 点，地下声望上升 2 点。")+fall,outbound!="",17)
			button(xx+span*.5+5.,y+376.,span*.5-5.,45.,"送援助物资","do:aid:"+id,4,"health",not_aid if not_aid!="" else "送出 "+game.Words.price(aid)+("。对方收到后，地下声望上升 10 点。" if id=="seventh" else "。对方收到后，当地信任上升 10 点，地下声望上升 3 点。"),not_aid!="",17)
		var advice=flow if flow!="" and (why=="" or sent) else why if why!="" else fall
		if not blocked and hover=="do:aid:"+id:advice=not_aid if not_aid!="" else "送出 "+game.Words.price(aid)+"。"
		text(xx,y+361.,clip_str(advice,span,15),15,DANGER if why!="" or flow!="" else ASH,span)
		var enrolled=id in s.mandates
		var needs=not s.closure or s.relations[id]<60 or id in s.territory or blocked
		var request="联席会议" if id=="seventh" else ("已签委托" if enrolled else "争取地区委托")
		var condition="停收公告发布后，信任达到 60 的独立聚落才会签委托。" if not enrolled else "已承诺至少 80 席，信任降到 45 以下会中止委托。"
		if id=="seventh":condition="查看第七城水账、联席协议和安置回执。"
		button(xx,y+429.,span,40.,request,"page:summit" if id=="seventh" else "do:sponsor:"+id,2,"law",condition,id!="seventh" and (enrolled or needs),16)
		text(xx,y+490.,condition,15,ASH,span)
		extra_law_actions(xx,y+496,span)
	else:
		var plan=game.expedition_plan(id)
		text(xx,y+288,"可取得   "+info[5]+"    /    去程 %d 天"%plan.days,17,ICE)
		if id in s.exploring:
			var job=s.exploring[id]
			text(xx,y+330,("去程预计 "+D.date(job.at) if job.phase=="scout" else "返程预计 "+D.date(job.back))+" 到达",17,GOLD)
			button(xx,y+379,span,48,"召回考察队","do:recall:"+id,0,"back","等他们回到镇里，就可以重新派活。",job.phase!="scout")
		else:
			text(xx,y+330,"调拨    "+game.Words.price(plan.cost),17,PAPER)
			button(xx,y+365,span,49,"派出考察队","do:explore:"+id,1,"world",plan.why,plan.why!="")
			prose(xx,y+450,span,plan.why if plan.why!="" else "出发时占一组人。调查现场后，物资和人员要等返程才到镇。",17,DANGER if plan.why!="" else ASH,25,3)
	var actions=[["联席会议","page:summit","law"],["地区管辖","page:control","shield"],["运输日历","page:history:2","rail"],["学院带教","page:school","book"],["白河来信","page:white","letter"]]
	for j in actions.size():
		button(x+j*ww/5.,b.end.y-63,ww/5.-12,52,actions[j][0],actions[j][1],2,actions[j][2])
var seat_sheet={}
var seat_basis=""
var seat_size=10
var proposed_key=""
const SEAT_HUES=[Color("dfb373"),Color("a7c4e8"),Color("b792cf"),Color("afc5e6"),Color("e08969")]
const MOTIONS=["equal","work","floor","priority"]

func reset_seats() -> void:
	seat_basis=""
	seat_sheet={}
	proposed_key=""

func move_seats(town:String,direction:int) -> void:
	if game==null or page!="summit" or tab!=1 or town=="local" or town not in seat_sheet:return
	var step=seat_size if direction>0 else -seat_size
	if seat_sheet.local-step<0 or seat_sheet[town]+step<0:return
	if seat_sheet[town]+step>game.waiting_abroad(town) and step>0:return
	seat_sheet.local-=step
	seat_sheet[town]+=step
	host.sound.effect("tap")
	queue_redraw()

func entry_tickets(x:float,y:float,width:float,alloc:Dictionary):
	var p=width/40.
	var height=6.72
	var offset=0
	var tone=0
	fill(x-3,y-3,width+6,height*25.+6,Color("080a0c"))
	# One small square per bed, forty per row. Filled in strips so the
	# counter remains cheap to refresh while the allotment is being edited.
	for name in alloc:
		var remaining=alloc[name]
		while remaining>0:
			var row_num=int(offset/40.)
			var start=offset%40
			var size=mini(40-start,remaining)
			fill(x+start*p,y+row_num*height,p*size,height,SEAT_HUES[tone])
			offset+=size
			remaining-=size
		tone+=1
	for j in 41:fill(x+p*j-1.,y,2. if j%10 else 3.,height*25,Color("15171a"))
	for j in 26:fill(x,y+j*height-1.,width,2.2 if j%5 else 3.,Color("15171a"))

func seat_negotiation(b:Rect2,y:float) -> void:
	var x=b.position.x
	var ww=b.size.x
	var motion=MOTIONS[clampi(subindex,0,3)]
	var start=game.allocation(motion)
	var token=motion+"|"+game.seat_order(start)+"|"+str(s.turn)
	if seat_basis!=token:
		seat_basis=token
		seat_sheet=start.duplicate()
	var adjusted=seat_sheet!=start
	proposed_key=game.seat_order(seat_sheet) if adjusted else motion
	var why=game.meeting_failure()
	var cant=game.check_allocation(seat_sheet)
	if cant!="" and why=="":why=cant
	if adjusted and why=="" and seat_sheet.local>game.waiting_abroad("local"):why="本镇等车的人没有这么多。"
	var bound=game.flag("floor_guaranteed")
	var floor_text="已签保底协议，每个受托镇至少 80 席。" if bound else "每个受托镇希望分到 80 席。低于约定会失去信任。"
	subtitle(x,y+19,ww,"第 %d 批安置名单"%(s.rounds+1),floor_text)
	for j in 4:
		var label=["按人口","按贡献","照顾小镇","回风优先"][j]
		var is_base=j==subindex
		if is_base and adjusted:label+="　还原"
		button(x+j*(ww+7)/4.,y+45,(ww+7)/4.-7,42,label,"sub:"+str(j),1 if is_base else 4,"","载入分配方案，之后可逐镇调整",false,17)
	var image_w=375.
	var plate=Rect2(x,y+104.,image_w,137.)
	art(plate,"petitioners" if seat_sheet.local>600 else "meeting",Color.WHITE,.5)
	draw_texture_rect(bottom_shade,plate,false)
	text(x+16,y+218,"一千张车票",23,IVORY,-1,0,serif_bold)
	right(x+image_w-13,y+217,142,"每格一人",15,PAPER)
	frame(x,y+104,image_w,137,Color("8a714c"))
	entry_tickets(x+3,y+255,image_w-6.,seat_sheet)
	var left=x+image_w+27.
	var space=ww-image_w-27.
	text(left,y+127,"把名额在回风镇和邻镇之间调动",17,PAPER)
	for j in 3:
		var q=[1,10,50][j]
		button(b.end.x-238+j*80,y+99,74,35,str(q)+" 席","step_seat:"+str(q),1 if seat_size==q else 4,"","每按一次调动 "+str(q)+" 席",false,15)
	var row_id=0
	var unsatisfied=[]
	for place in seat_sheet:
		var label="回风镇" if place=="local" else D.TOWNS[place][0]
		var yy=y+145+row_id*48.
		var n=seat_sheet[place]
		var tint=SEAT_HUES[row_id]
		fill(left,yy,space,43,Color("101215") if row_id%2==0 else Color("1d1f23"))
		fill(left,yy,5,43,tint)
		text(left+20,yy+28,label,18,IVORY,142,0,serif_bold)
		if place!="local":
			var low=n<s.mandates[place].min
			if low:unsatisfied.append(label)
			var rest=game.waiting_abroad(place)
			var info="低于保底" if low and bound else "少于约定" if low else "达到约定"
			text(left+167,yy+27,info,16,DANGER if low else FROST)
			right(left+space-238,yy+27,152,"在等 %d 人"%rest,15,MUTE)
			button(left+space-199,yy+4,42,35,"−","seat:"+place+":down",4,"","拨回本镇 %d 席"%seat_size,n<seat_size,22)
			button(left+space-45,yy+4,42,35,"+","seat:"+place+":up",4,"","从本镇拨来 %d 席"%seat_size,seat_sheet.local<seat_size or rest-n<seat_size,21)
		else:
			text(left+167,yy+27,"签字后还要在北站安排上车",16,ASH)
		mid(left+space-157,yy+29,112,"%d 席"%n,19,tint,sans_bold)
		row_id+=1
	var summary="预计本镇会有 %d 户等着复核。"%game.expected_objections(seat_sheet.local)
	if not unsatisfied.is_empty():
		summary+="　"+"、".join(unsatisfied)+"分得太少。"
	elif seat_sheet.size()<3:summary="请再找愿意把名额托付给回风镇的代表。"
	else:summary+="　各镇都能拿到原先约定的份额。"
	text(left,y+412.,summary,16,ASH if unsatisfied.is_empty() else DANGER,space)
	var status="签字用 24 份建材、8 个零件和 1 趟列车。" if why=="" else why
	text(x+4,y+465,status,17,FROST if why=="" else DANGER,ww)
	button(x,y+487,375,51,"去各镇争取委托","page:region",0,"world")
	button(left,y+487,190,51,"重新分配","reset_seats",4,"cycle","恢复上方所选的方案",not adjusted,16)
	button(b.end.x-387,y+487,387,51,"签署这份名单" if adjusted else "签署本批协议","do:petition:"+proposed_key,1,"law",why,why!="")

func summit() -> void:
	var b=folio("联席会议","地下声望 %d 点     /     已受 %d 个聚落委托     /     本季还有 %d 趟车"%[s.standing,game.partners().size(),s.rail],"letter",1234,752)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	tabs(x,y,ww,["第七城水账","一千个名额","本镇安置","单城专列","外镇回执"])
	y+=62
	if tab==4:
		partner_record(b,y)
		return
	if tab==3:
		pilot_tab(b,y)
		return
	if tab==0:
		var info=game.quota_data()
		art(Rect2(x,y,461,354),"water",Color.WHITE,0.7)
		draw_texture_rect(bottom_shade,Rect2(x,y+200,461,154),false)
		if game.flag("account"):
			button(x+19,y+277,422,56,"进第七城接待厅，试算水票","street:seventh",1,"water","去收件窗口问话，或看水表。按 Esc 回到这本账。")
		else:text(x+19,y+322,"第七地壳城   /   配给标准复审",20,IVORY,-1,0,serif_bold)
		var xx=x+494
		var width=ww-494.
		if not game.flag("account"):
			text(xx,y+32,"尚未取得原始水账",23,GOLD,-1,0,serif_bold)
			prose(xx,y+88,width,"停收公告发布后，去找第七城水务代表。请住户复核配给单，分清实际容量、政府许可和到站回执。",18,PAPER)
		else:
			subtitle(xx,y+27,width,"当日供水","日用水 %d / %d 份"%[info.used,info.daily])
			var bounds=[["住处",600],["热量",650],["净水",info.water],["通风",620],["粮食",600]]
			for j in bounds.size():
				var val=bounds[j][1]
				var yy=y+77+j*46
				text(xx,yy,bounds[j][0],17,ASH)
				bar(xx+83,yy-12,width-231,float(info.now)/val,ICE if val>info.now else DANGER,10.,10)
				right(b.end.x,yy,128,"%d / %d"%[info.now,val],17,PAPER,numbers)
			row(xx,y+325,width,"新增空位  /  让渡居民","%d 席   /   %d 人"%[info.free,info.volunteers])
		prose(x,y+393,ww,game.seventh_note() if game.flag("account") else "联合政府按现行生活保障标准核定容量。可以通过居民听证和公共工程争取更多安置名额。",17,DANGER if info.gap>0 else ASH,25,3)
		for j in 3:
			var name_tag=["请求核账","征求让渡","扩建水厂"][j]
			var key=["inspect","share","expand"][j]
			var checked=[game.flag("account"),s.voluntary or s.seventh_built,s.seventh_built][j]
			if j==2 and game.flag("water_works"): name_tag="施工至 "+D.date(s.notes.works_due,true)
			var tip=["备好 4 份建材和 1,500 份口粮","地下声望达到 45 点，再交 4 个零件和 3,800 份粮","地下声望达到 50 点，再交 36 份建材、14 个零件，留 1 趟车"][j]
			if j==1 and game.filter_available():
				name_tag="启用备用净水机"
				key="filter"
				tip="12 份建材、4 个零件，每天增供十五份"
				checked=false
			elif j==1 and game.flag("filter_running") and not s.seventh_built:
				name_tag="启用备用机"
				tip="日供 2,615 份，水厂扩建后，备用机就会停机"
			var blocked="等停收公告发布后再来" if not s.closure else "请先请求核账" if j>0 and not game.flag("account") else "水厂已经开工" if j==2 and game.flag("water_works") else "地下声望还差 %d 点"%(45-s.standing) if key=="share" and s.standing<45 else "地下声望还差 %d 点"%(50-s.standing) if key=="expand" and s.standing<50 else ""
			if checked:blocked=""
			var note=tip if blocked=="" else blocked+"。"+tip
			button(x+ww/3*j,y+466,ww/3.-11,46,name_tag+("   已办" if checked else ""),"do:agenda:"+key,2 if j==0 else 1,"check" if checked else "",note,checked or blocked!="")
			prose(x+ww/3*j+9.,y+535,ww/3.-28,note,15,GOLD if blocked!="" else ASH,20,2)
	elif tab==1:
		seat_negotiation(b,y)
	else:
		subtitle(x,y+25,ww,"居民迁移","通行资格和实际落户要分开核对")
		var items=[["累计获批",s.offered," 席"],["尚未使用",s.right," 席"],["正在途中",s.in_transit," 人"],["按协议落户",s.award," 人"],["等待复核",s.objections," 户"]]
		for i in items.size():
			var px=x+i*ww/5.
			metal(Rect2(px,y+57,ww/5.-10,104),INSET,SEAM)
			mid(px,y+91,ww/5.-10,items[i][0],17,ASH)
			mid(px,y+137,ww/5.-10,game.Words.digits(items[i][1])+items[i][2],27,GOLD,sans_bold)
		text(x,y+211,"候选依据   "+("轮值优先法" if game.law("L10")==1 else "整户分配")+"   /   接通北站灯，每车最多安排 240 人，4 天后核对回执。",17,PAPER)
		button(x,y+242,309,49,"安排 80 席","do:board::80",2,"rail")
		button(x+323,y+242,325,49,"安排 240 席","do:board::240",1,"rail")
		button(b.end.x-435,y+242,427,49,"发放安置补偿","do:agenda:objection",0,"letter","6,500 份粮、11 份建材，按职工住房的数量发放")
		button(x,y+304,309,37,"预览下批乘客","board_list:treaty",2,"people","",false,16)
		button(x+323,y+304,325,37,"成批处理申诉","waiting:appeals",2,"book","",false,16)
		subtitle(x,y+375,ww,"最近回执","包含早期的零星入城家庭")
		if s.shipments.is_empty(): text(x,y+403,"还没有有效回执。",18,MUTE)
		for j in mini(4,s.shipments.size()):
			var item=s.shipments[-1-j]
			text(x,y+414+j*37,"%04d 号     "%item[0]+D.date(item[3])+" 登车     /     "+D.date(item[4])+" 送达     /     %d 人"%item[2],17,PAPER)

func control_page() -> void:
	var b=folio("地区管辖","已动员 %d 人     /     组织能力 %d 点     /     辖区居民 %s 人"%[s.callup*10,s.security,game.Words.digits(s.outlying)],"shield",1180.,748.)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	var id=choice if choice in D.TOWNS else "seventh"
	art(Rect2(x,y,402,236),"embers")
	var j=0
	for k in D.TOWNS:
		button(x,y+254+j*55,402,46,D.TOWNS[k][0]+("   已接管" if k in s.territory else "   冲突中" if k==s.conflict.get("id","") else ""),"theater:"+k,2 if k==id else 4,"flag")
		j+=1
	button(x,y+546,402,48,"回到区域图","page:region",0,"back")
	var xx=x+430
	var wide=ww-430.
	subtitle(xx,y+25,wide,"公厂与动员","军工厂已建成 %d 座，全镇最多能建 2 座"%game.built("foundry"))
	prose(xx,y+72,wide,"每次动员调走 10 人，需 80 份煤、19 份建材和 6 个零件。每季消耗民用物资，征调会拉低公信。冲突会引起伤亡、失联、迁徙和停运。",17,ASH,26,3)
	button(xx,y+153,wide/3-9,47,"组织动员","do:agenda:callup",0,"shield")
	button(xx+wide/3,y+153,wide/3-9,47,"复员","do:agenda:standdown",4,"people")
	button(xx+wide*2/3,y+153,wide/3-9,47,"改造公厂","building:foundry",4,"build")
	subtitle(xx,y+262,wide,D.TOWNS[id][0],"当地登记 %d 人"%D.TOWNS[id][3])
	if id in s.territory:
		var info=s.territory[id]
		row(xx,y+319,wide,"管辖状态","交接运转中" if info.active else "已失去控制")
		row(xx,y+365,wide,"获得供养的人口","%d / %d"%[info.served,info.total])
		row(xx,y+411,wide,"地方支持",str(info.legitimacy))
		button(xx,y+455,wide,54,"交付补给，恢复供养","do:relief:"+id,1,"health","120 份煤、8,400 份粮和 12 份建材")
	elif s.conflict.get("id","")==id:
		text(xx,y+333,"区域交接将在 "+D.date(s.conflict.due)+" 复审。",19,IVORY)
		button(xx,y+407,wide,52,"停战与善后","do:peace:"+id,1,"flag","4,000 份粮和 5 个零件")
	else:
		prose(xx,y+314,wide,"即使获得控制，仓库也只有当地实际的存量。接管后必须在春末持续供养当地原住民。掠夺不能代替接管。",17,ASH,27,3)
		button(xx,y+410,wide/2-8,54,"批准掠夺","conflict:requisition:"+id,3,"","45 份煤、10 份建材、1 个车次")
		button(xx+wide/2+8,y+410,wide/2-8,54,"宣战并争取管辖","conflict:control:"+id,3,"","176 份煤、31 份建材、10 个零件、2 个车次")
		prose(xx,y+512,wide,"若有冲突，议会中止同一对象的委托和贸易。可以谈判停战，再通过赔偿恢复关系。",16,MUTE,24,3)
func forum_page() -> void:
	var b=folio("会前听证","本轮只安排一项补偿","people",1000.,638.)
	var x=b.position.x
	var y=b.position.y
	for i in 3:
		var item=game.VOTE.TRADEOFFS[i]
		var yy=y+i*146.
		metal(Rect2(x,yy,b.size.x,133),INSET,SEAM,7.)
		text(x+19,yy+34,item[0],20,IVORY,-1,0,serif_bold)
		text(x+19,yy+73,item[1],17,ASH)
		text(x+19,yy+107,"拨付   "+game.Words.price(item[2]),16,GOLD)
		for j in 4:
			var px=x+397+j*79
			var k=item[3][j]
			headshot(k,Rect2(px,yy+21,63,63))
			mid(px-6,yy+107,75,game.VOTE.PROFILES[k][1],14,ASH)
		var lack=game.missing(item[2])
		button(b.end.x-185,yy+45,162,48,"同意补偿","do:talk::"+str(i),2,"law",lack,lack!="")
	prose(x+5,y+477,b.size.x-10,"补偿当场拨付。代表会重新评估提案，原先保留意见的代表也可能继续反对。",17,MUTE)
func pilot_tab(b:Rect2,y:float) -> void:
	var x=b.position.x
	var ww=b.size.x
	var stats=game.quota_data()
	var allowed=maxi(0,s.services.pilot_ready-s.services.pilot_used)
	subtitle(x,y+22,ww,"第七城  /  专项接收","这是单城试点，不抵扣联合协议的 20% 目标")
	allowed=mini(allowed,stats.free)
	var labels=[["还能供养",stats.free],["待批",s.services.pending],["已批未走",allowed],["已发车",s.seventh_moved]]
	if not game.flag("account"):
		prose(x,y+86,ww,"原始配额账尚未取得。请先从水务代表那里核清哪些项目还有余量。",19,PAPER)
		button(x,y+151,302,49,"核对水账","tab:0",1,"water")
		return
	for j in 4:
		var px=x+j*ww/4.
		metal(Rect2(px,y+51,ww/4.-11,102.),INSET,SEAM)
		mid(px,y+87,ww/4.-11,labels[j][0],18,ASH)
		mid(px,y+134,ww/4.-11,str(labels[j][1]),32,IVORY,numbers)
	var m="有了水和床位，还得先拿到批文。"
	if s.services.pending>0:m="复审日期  "+D.date(s.services.pilot_due)
	var withheld=maxi(0,s.services.pilot_ready-s.services.pilot_used-allowed)
	var explanation=m+" 须有 50 点地下声望。初次听证耗时 12 天，需要 8 份建材、4 个零件。"
	if withheld>0:explanation="已批 %d 席中，现可使用 %d 席。另 %d 席暂时缺水，批文保留，补足后再发车。"%[allowed+withheld,allowed,withheld]
	if stats.gap>0:explanation=game.seventh_note()
	prose(x,y+199,ww,explanation,18,DANGER if stats.gap>0 else ASH,27,2)
	var people=game.candidates(mini(allowed,24))
	var label="按当前规则，这趟可以接走 %d 户，共 %d 人。"%[people.size(),game.home_size(people)] if not people.is_empty() else "还没有适合这趟车的乘客。确认有空位，再核对批文和车次。"
	text(x,y+288,"可接收人数",19,GOLD)
	button(b.end.x-465,y+255,222,41,"去接待厅","street:seventh",2,"water","",false,16)
	button(b.end.x-228,y+255,222,41,"看本趟乘客人数","board_list:pilot",4,"register","",false,16)
	prose(x,y+321,ww,label,18,PAPER,27,2)
	if "seventh" in s.territory:
		text(x,y+399,"新公告    "+s.services.water_orders,17,GOLD)
		button(b.end.x-279,y+360,271,50,"按余量放行","do:reopen:open",2,"rail")
		button(b.end.x-572,y+360,272,50,"暂停新签发","do:reopen:stop",4,"letter")
	else:
		prose(x,y+390,ww,"愿意走的居民按现行规则一起上车。离镇当天就要补上空岗，4 天后再查落户回执。",17,ASH,26,2)
	button(x,y+468,ww/3.-12,52,"申请批复","do:permit",2,"letter","当地的准入决定由你签发。" if "seventh" in s.territory else "", "seventh" in s.territory)
	button(x+ww/3.,y+468,ww/3.-12,52,"安排至多 24 席","do:pilot::24",1,"rail","需有名额和站灯",allowed==0)
	button(x+ww*2/3.,y+468,ww/3.-12,52,"看北站安置","waiting",0,"people")

func extra_law_actions(x:float,y:float,ww:float) -> void:
	if game.law("L05")==1:
		button(x,y,214,42,"借调工班","do:guest",2,"people","3,100 份口粮、1 个车次，本季结束自动返程")
	if game.law("L08")==0:
		button(x+ww-286,y,282,42,"向当前盟镇求援","do:mutual:"+choice,0,"letter","每年一次，需有 60 点信任和 1 个车次")
func partner_record(b:Rect2,y:float) -> void:
	var x=b.position.x
	var ww=b.size.x
	subtitle(x,y+24,ww,"聚落交接名册","授权、签发、离镇和落户，一项项办")
	var labels=["签约地","授权","核定名额","已登车","有效回执","下一次交接"]
	for i in 6:text(x+15+i*181,y+75,labels[i],17,GOLD)
	for j in D.CONTACTS.size():
		var id=D.CONTACTS[j]
		var data=D.TOWNS[id]
		var tag="暂无在途"
		for order in s.services.partners_out:
			if order.from==id:
				tag="暂停" if order.waiting else D.date(order.at,true)
				break
		var values=[data[0],"有效" if id in game.partners() else "未授权",str(s.granted.get(id,0)),str(s.services.people_left.get(id,0)),str(s.delivered.get(id,0)),tag]
		var yy=y+98+j*66
		fill(x,yy,ww,57,INSET)
		for i in 6:
			text(x+15+i*181,yy+35,values[i],17,(FROST if values[2]==values[4] and values[4]!="0" else ASH) if i==4 else IVORY)
	text(x+10,y+406,"外镇按约定日期自行派车。停运会保留候补记录，实际接收后才计入外交成就。",18,ASH)
	button(x,y+462,ww*0.5-8,52,"查看各镇交接批次","page:history:2",2,"rail")
	button(x+ww*0.5+8,y+462,ww*0.5-8,52,"查看全镇人口","register",0,"people")
