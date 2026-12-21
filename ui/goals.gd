extends "res://sim/goals.gd"
var expanded=-1
var folded=true
var mark=""
var marked_at=-1
var last_pin=""
var page_key=""
var home_key=""

func select_folder(id:int,requested:=""):
	section=clampi(id,0,4)
	if requested!="" and requested in lists[section]:subject=requested
	elif current in lists[section]:subject=current
	else:subject=next_group(section)
	expanded=groups[subject].next
	page_key=subject

func open(code:="",tab:=0):
	if tab>0:select_folder(tab,code)
	elif code in groups:select_folder(groups[code].folder,code)
	elif current in groups:select_folder(groups[current].folder,current)
	else:select_folder(0)

func display(v):
	if groups.is_empty():return
	if subject not in groups:open()
	var group=groups[subject]
	var b=v.folio("目标","回风镇    /    点开一项，查看进度和做法","flag",1334.,790.)
	var x=b.position.x
	var y=b.position.y
	var width=b.size.x
	var spacing=(width+6.)/5.
	for i in TABS.size():
		var caption=TABS[i]
		v.button(x+spacing*i,y,spacing-6.,44.,caption,"plan:tab:"+str(i),1 if section==i else 4,"","",false,17)
	y+=65.
	var sx=383.
	var tag=FOLDERS[section][2]
	var art_rect=Rect2(x,y,sx,137.)
	v.art(art_rect,tag,Color.WHITE,v.PLATE_FOCUS.get(tag,.5))
	v.draw_texture_rect(v.bottom_shade,art_rect,false)
	v.draw_texture_rect(v.bottom_shade,Rect2(x,y+50,sx,87),false)
	v.frame(x,y,sx,137.,v.BRASS)
	v.text(x+16.,y+105.,FOLDERS[section][1],23,v.IVORY,sx-23,0,v.serif_bold)
	var note=["按镇上的实际情况更新","让回风镇在地表过冬","和各镇一起争取住处","承担接管地区的供养","每一条路线都要做到"][section]
	v.text(x+17.,y+127.,note,15,v.GOLD,sx-23)
	var n=lists[section].size()
	var stride=minf(69.,(512.-153.)/maxi(1,n))
	var marked=s.services.get("pin","")
	for j in n:
		var key=lists[section][j]
		var topic=groups[key]
		var cmd="plan:choose:"+key
		var pos=y+151.+j*stride
		var r=Rect2(x,pos,sx,stride-5.)
		var hot=v.hover==cmd
		var lit=key==subject
		v.metal(r,Color("3b312a") if lit else (Color("24272b") if hot else v.INSET),v.GOLD if lit else v.EDGE if hot else v.SEAM,4.)
		if lit:v.fill(x+1.,r.position.y+6.,3.,r.size.y-12.,v.GOLD)
		var cy=r.get_center().y
		if topic.complete:v.icon("check",x+22,cy,17,v.FROST)
		elif key==marked or s.tracking+1==section and current==key and section>0:v.icon("flag",x+22,cy,17,v.GOLD)
		else:v.diamond(x+22,cy,4.0,v.GOLD if lit else v.MUTE)
		v.text(x+43.,cy+5.,topic.title,17,v.IVORY if lit else v.PAPER,sx-137.,0,v.serif_bold if lit else v.SANS)
		var done=str(topic.count)+" / "+str(topic.steps.size()-topic.missed)
		v.right(x+sx-12.,cy+6.,76.,done,16,v.FROST if topic.complete else v.GOLD if lit else v.ASH,v.sans_bold)
		v.hit(r,cmd,topic.summary)
	var steady=section in [1,2,3]
	var track=s.tracking==section-1 and steady and marked==""
	var act="track:"+str(section-1) if steady else "plan:pin:"+subject
	var staying=track or not steady and marked==subject
	var label="取消跟踪" if staying else ("跟踪这条路线" if steady else "把这组任务放在地图上")
	v.button(x,b.end.y-71.,sx,43.,label,act,2 if staying else 1,"flag","只改变地图上的提示。已经开工和签下的事情照常进行。",false,17)
	v.mid(x,b.end.y-5.,sx,"可以随时换目标。其它路线照常推进。",15,v.ASH)
	var px=x+sx+29.
	var span=width-sx-29.
	v.line(px-15.,y,px-15.,b.end.y,v.SEAM)
	v.text(px,y+29.,group.title,23,v.IVORY,span-317.,0,v.serif_bold)
	v.right(b.end.x,y+28.,340.,group.date,16,v.GOLD)
	v.prose(px+1.,y+65.,span-8.,group.summary,17,v.PAPER,24,2)
	var steps=group.steps
	var total=steps.size()-group.missed
	v.bar(px,y+106.,span,group.count/float(maxi(1,total)),v.FROST,5.,maxi(1,total))
	var yy=y+126.
	var room=b.end.y-yy
	var high=106.
	var gap=minf(68.,(room-high-14.)/float(steps.size()))
	if expanded>=steps.size():expanded=group.next
	for i in steps.size():
		var row=steps[i]
		var show=i==expanded
		var cmd="plan:expand:"+str(i)
		var hot=v.hover==cmd
		var height=gap-4.+(high if show else 0.)
		var r=Rect2(px,yy,span,height)
		v.metal(r,Color("282628") if show else (Color("282933") if hot else v.INSET),v.BRASS if show else v.EDGE if hot else v.SEAM,5.)
		var cy=yy+(gap-4.)*.5
		v.draw_circle(Vector2(px+27.,cy),12.,v.FROST if row.done else v.GOLD if show else v.EDGE,false,1.45,true)
		if row.done:v.icon("check",px+27.,cy,14.,v.FROST)
		else:v.mid(px+14.,cy+5.,26.,str(i+1),15,v.GOLD if show else v.ASH,v.numbers)
		v.text(px+54.,cy+6.,row.title,18,v.IVORY if show else v.ASH,span-354.,0,v.serif_bold if show else v.SANS)
		v.right(b.end.x-49.,cy+6.,282.,row.status,16,v.FROST if row.done else v.GOLD if not row.wait else v.MUTE,v.sans_bold)
		var dx=b.end.x-24.
		v.line(dx-6.,cy,dx+6.,cy,v.GOLD if show else v.ASH,1.7)
		if not show:v.line(dx,cy-6.,dx,cy+6.,v.ASH,1.7)
		v.hit(Rect2(px,yy,span,gap-4.),cmd,"收起这一步" if show else "查看具体操作和需要的条件")
		if show:
			v.line(px+17.,yy+gap-6.,b.end.x-17.,yy+gap-6.,v.SEAM)
			v.prose(px+23.,yy+gap+22.,span-254.,row.why,17,v.IVORY,24,4)
			v.button(b.end.x-209.,yy+gap+21.,190.,47.,row.label,"plan:go:"+str(i),2 if row.done else 1,"go","只打开相应页面，不会直接花掉物资。",false,16)
			if steady:v.button(b.end.x-208.,yy+gap+72.,188.,27.,"取消固定" if subject==marked else "把这组放在地图上","plan:pin:"+subject,4,"flag","",false,14)
			yy+=high
		yy+=gap
	if yy+32.<b.end.y:
		v.line(px,yy+12.,b.end.x,yy+12.,v.SEAM)
		var remark="地图会先提醒快要断水、断粮或失温的地方。" if not steady else "还要完成「过冬与交班」的共同条件。最后结局以春末的实际情况为准。"
		v.text(px+3.,yy+40.,remark,15,v.MUTE,span-6.)

func handle(app,a:String,b:String,n:int,tail:String):
	var v=app.ui
	match a:
		"tab":select_folder(int(b),tail)
		"choose":select_folder(groups[b].folder,b)
		"expand":expanded=-1 if int(b)==expanded else int(b)
		"pin":
			var keep="" if s.services.get("pin","")==b else b
			app.do_it("tracking",keep,-1)
			app.clear_panels()
			app.ui.message("已恢复自动提示。" if keep=="" else "地图会提醒你跟进「"+groups[b].title+"」。")
		"open":
			app.open_page("goals",b)
			if tail!="":expanded=n
		"fold":folded=not folded
		"go":
			if subject in groups and int(b)>=0 and int(b)<groups[subject].steps.size():jump(app,groups[subject].steps[int(b)])
		"step":
			if current in groups and int(b)>=0 and int(b)<groups[current].steps.size():jump(app,groups[current].steps[int(b)])
		"primary":jump(app,focus_step)
	app.sound.effect("tap")
	v.queue_redraw()

func jump(app,row:Dictionary):
	if row.is_empty():return
	var v=app.ui
	v.layer=""
	app.lens.close()
	app.command(row.go)
	mark=row.mark
	marked_at=Time.get_ticks_msec()

func highlight(v):
	if mark=="" or marked_at<0:return
	if Time.get_ticks_msec()-marked_at>12000:
		mark=""
		return
	if v.page not in ["","goals","pause","guide","save","load","settings"] and v.confirm_text=="" and v.s.events.is_empty():v.host.tutor.outline(v,mark)

func sidebar(v,x:float,y:float,width:float)->float:
	if current=="" or current not in groups:return y
	var group=groups[current]
	if home_key!=current:
		folded=true
		home_key=current
	if urgent!="":folded=true
	var n=group.steps.size()
	var extra=0 if folded else 34*n+8
	var r=Rect2(x,y,width,191+extra)
	v.metal(r,Color("0e1014ef"),v.BRASS if urgent=="" else v.DANGER,5.)
	v.brushed(r.grow(-4.),.185)
	v.fill(x+1.,y+8.,3.5,34.,v.VERMILION)
	var c=v.DANGER if urgent!="" else v.GOLD
	v.icon("flag",x+22.,y+23.,18.,c)
	v.text(x+41.,y+30.,v.clip_str(lead,width-138.,18,v.serif_bold),18,v.IVORY,width-137.,0,v.serif_bold)
	if urgent=="":
		v.button(x+width-86.,y+8.,77.,31.,("%d/%d  "%[group.count,n-group.missed])+("+" if folded else "−"),"plan:fold",4,"","展开小任务" if folded else "收起小任务",false,15)
	else:v.right(x+width-13.,y+29.,84.,"先救急",15,c)
	v.hit(Rect2(x+2.,y,width-93.,43.),"plan:open:"+current,"打开目标，查看具体做法")
	v.line(x+13.,y+46.,r.end.x-13.,y+46.,v.SEAM)
	if not folded:
		var yy=y+51.
		for i in n:
			var row=group.steps[i]
			if i==group.next:v.fill(x+10.,yy,width-20.,33.,Color("413833"))
			if row.done:v.icon("check",x+25.,yy+17.,15.,v.FROST)
			else:v.diamond(x+25.,yy+17.,3.,c if i==group.next else v.MUTE)
			var text=v.clip_str(row.title,width-130.,15,v.SANS)
			v.text(x+41.,yy+22.,text,15,v.IVORY if i==group.next else v.ASH,width-121.)
			v.right(r.end.x-16.,yy+22.,82.,"已办" if row.done else "查看" if i!=group.next else "当前",14,v.FROST if row.done else v.GOLD)
			v.hit(Rect2(x+8.,yy,width-16.,33.),"plan:open:"+current+":"+str(i),row.why)
			yy+=34.
		v.line(x+13.,y+46.+extra,r.end.x-13.,y+46.+extra,v.SEAM)
	var yy=y+extra
	var lines=v.lines_for(hint,width-38.,16)
	var paragraph=[]
	for j in mini(3,lines.size()):
		var strline=lines[j]
		if j==2 and lines.size()>3:strline=v.clip_str(strline+"…",width-33.,16,v.SANS)
		paragraph.append(strline)
	v.prose(x+16.,yy+72.,width-32.,"\n".join(paragraph),16,v.PAPER,23,3)
	v.button(x+12.,yy+139.,width-116.,40.,focus_step.label,"objective",2,"go",hint,false,16)
	v.button(x+width-95.,yy+139.,82.,40.,"详情","plan:open:"+current,4,"","查看全部步骤",false,16)
	v.occupy(r)
	return r.end.y+10.
