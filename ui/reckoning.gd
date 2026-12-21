extends "res://ui/roster.gd"
## Every entry uses live data or the choice's original transcript.
func document_for(tag:String) -> String:
	for i in range(s.decisions.size()-1,-1,-1):
		var card=s.transcripts.get(str(i),{})
		if card.get("key","").get_slice(":",0)==tag:return "document:"+str(i)
	return ""

func handoff_screen() -> void:
	var b=folio("交班册","北站档案室   /   "+D.date(s.turn),"book",1330,774)
	var x=b.position.x
	var y=b.position.y
	var ww=b.size.x
	tabs(x,y,ww,["留下的名字","山外的回信","胜负核验"])
	y+=68
	var q=game.qualify()
	var plate="home"
	var title=""
	var note=""
	var rows=[]
	var early=s.turn<D.END
	if tab==0:
		title="一把钥匙"
		var house=s.homes[0]
		var key=game.household(s.certificates[0][1]) if not s.certificates.is_empty() else "无人"
		var address=house.address if house.status=="local" else house.at
		if s.certificates.is_empty():note="交班时，登记处没有找到第一张居住证。"
		else:note="第一张证件交到"+key+"手里。证件的背面还留着签发日期。"
		var gift="原记录仍保存在档案室。"
		if "home" in s.choices:
			gift="第一年的决定是"+["按岗位安排暖房。","让林梅母女住进旧屋。","先签发临时证。"][s.choices.home]
		rows.append(["老镇长的旧屋",gift,document_for("home")])
		var role=s.register[1][2]
		var life="林岚，%d 岁。家庭登记在%s，岗位是%s。"%[game.age(1),address,role]
		if house.status=="resident":life="一家人已经住进"+address+"。原来的车票仍留在北站。"
		if s.register[1][3]!="":life="最后一次记录在"+D.date(s.register[1][4])+"，登记为"+s.register[1][3]+"。"
		rows.append(["林梅与林岚",life,"home_file:0"])
		rows.append(["镇上的新面孔","出生 %d 人，接纳 %d 人。登记自然离世 %d 人。"%[s.births,s.added,s.natural],"page:register:2"])
		var unfilled=[]
		for job in s.handover:
			var done=(job=="water" and game.tech("C4")) or (job in s.grads and game.employed(s.grads[job]))
			if not done:unfilled.append(game.DUTY[job])
		var succession="司炉、泵站、农务和调度都找到了接班人。" if unfilled.is_empty() else "还需接替的岗位有"+"、".join(unfilled)+"。"
		rows.append(["交班的工牌",succession,document_for("retire")])
		var count=s.docket.alerts.size()
		rows.append(["断供记录","共 %d 段供给缺口。灾害与地区冲突造成 %d 人离世。"%[count,s.lost],"page:history:4"])
	elif tab==1:
		plate="departure" if s.conflict_lost==0 else "embers"
		title="退票以后"
		note="停收前已有 %d 人收到了地下城的回执。公告后，北站登记了 %d 户退票家庭。"%[s.services.first_known,s.docket.frozen.size()] if s.closure else "列车的时刻表上，还印着少数几个客运班次。"
		var water=game.quota_data()
		var ground="扩建后恢复标准" if s.seventh_built else ("自愿让渡" if s.voluntary else "原配额")
		rows.append(["第七城的水票","%s。按每日 %d 份净水核定，尚余 %d 个空位。"%[ground,water.daily,water.free],document_for("audit")])
		rows.append(["白河的渡口","%s，接收 %d 人。白河自己拆用了 %d 批船材。"%[s.white.pledge,s.white.moves,s.white.relay],"page:white"])
		rows.append(["谁最终下了火车","联合协议拿到 %d 席。已核实 %d 人落户，%d 户仍在申诉。"%[s.offered,s.award,s.objections],"waiting:appeals"])
		rows.append(["聚落的委托","%d 份授权中，%d 份已核对全部落户回执。"%[s.mandates.size(),q.signed],document_for("petition")])
		var cost="回风镇没有接管其他聚落。"
		if s.outlying>0:cost="接管地区的 %d 名原居民一同列入交接册。"%s.outlying
		rows.append(["地区冲突","回风镇有 %d 人在冲突中离世。"%s.conflict_lost+cost,document_for("rule")])
	else:
		plate="empty" if s.failed else "thaw"
		title="最后的交接"
		note="还未进入春末，三条路线均未到结算日。" if early else "本次达成了"+"、".join(s.wins)+"。" if s.wins.size()>0 else s.reason
		var ratio=ceili(q.u*0.75)
		rows.append(["共同条件   /   "+("达标" if q.common and not early else "未完成"),"保障 %d 人，需 %d 人。关键岗位 %d / 4。%s"%[q.g,ratio,q.spare,"交接时还有空岗。" if s.audit_break else ("有 %d 人没领齐补给。"%game.missed_count("review_misses",false) if game.missed_count("review_misses",false)>0 else "")],"page:history:4"])
		rows.append(["科技   /   "+("达标" if "科技胜利" in s.wins else "未完成"),"专业 %d / 3，关键工程供热 %d / 7 夜。地表保障 %d / %d 人。"%[q.mastery,s.services.victory.get("nights",0),q.surface,ceili(q.u/2.)],document_for("seven")])
		rows.append(["外交   /   "+("达标" if "外交胜利" in s.wins else "未完成"),"已完成委托 %d / 2，落户 %d / %d 人，未决申诉 %d 户。"%[q.signed,q.deep,ceili(q.u/5.),s.objections],document_for("petition")])
		rows.append(["征服   /   "+("达标" if "征服胜利" in s.wins else "未完成"),"满足管辖与持续供养的地下城 %d / 1，地表聚落 %d / 2。取其中一项。"%[q.activated,q.ground],document_for("signed")])
		rows.append(["查阅当年原件","在事件原件中回到决定发生之前，原进度另存。","page:history"])
	art(Rect2(x,y,413,561),plate,Color.WHITE,0.6)
	draw_texture_rect(bottom_shade,Rect2(x,y+190,413,370),false)
	text(x+22,y+420,title,27,IVORY,-1,0,serif_bold)
	prose(x+22,y+466,371,note,18,PAPER,26,3)
	var px=x+443
	var span=ww-443
	for i in rows.size():
		var info=rows[i]
		var yy=y+112*i
		var cmd=info[2]
		metal(Rect2(px,yy,span,103),INSET,SEAM,4)
		text(px+17,yy+34,info[0],20,GOLD,-1,0,sans_bold)
		prose(px+17,yy+67,span-42,info[1],17,PAPER,25,2)
		if cmd!="":
			button(px+span-155,yy+9,143,35,"查原件" if cmd.begins_with("document:") else "查看记录",cmd,2,"go","",false,15)
