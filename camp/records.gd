extends RefCounted
const R=preload("res://camp/rules.gd")

static func draw(v,book,front:=false):
	v.exclusive()
	v.fill(0.,0.,v.w,v.h,Color("090e16ab"))
	if not front:v.leaf("pause","files",33,"menu",v.size*.5)
	else:v.leaf("shelf","files",7,"menu",v.size*.5)
	var r=Rect2((v.w-1128.)*.5,(v.h-666.)*.5,1128.,666.)
	v.metal(r,Color("141921fa"),v.BRASS,7.,true)
	v.brushed(r.grow(-3.),.132)
	v.pipe_bar(r.position.x+9.,r.position.y+3.,r.size.x-18.,5.)
	var start=r.position.x+37.
	var y=r.position.y+32.
	var width=(r.size.x-96.)*.5
	v.text(start,y+14.,"战役选段    /    "+book.branch_label if book.branch!="" else "回风镇    /    北站",16,v.GOLD,width)
	v.text(start-1.,y+61.,"读取存档",30,v.IVORY,width,0,v.serif_bold)
	v.button(r.end.x-77.,y+7.,41.,42.,"","back" if front else "menu_back",4,"close","返回    Esc")
	var groups=[["manual","auto","evening","dawn","milestone","season"],["before","bulletin","last_train","winter","final"]]
	for i in 2:
		var x=start+i*(width+22.)
		var j=0
		for id in groups[i]:
			var cmd=("settle:" if front else "load:")+id
			var row=Rect2(x,y+88.+77.*j,width,67.)
			var lit=v.kinetics.shine(cmd)
			if not v.kinetics.reduced:row.position.x+=roundf(lit*3.4-1.45*v.kinetics.pressure(cmd))
			var available=id in book.headers
			var shade=v.IVORY if available else v.EDGE
			v.metal(row,v.INSET.lerp(Color("393134"),lit if available else .0),v.SEAM.lerp(v.GOLD,lit if available else .0),4.)
			var top=row.position.y
			v.icon("book" if id=="manual" else "clock",x+26.,top+33.,22.,v.GOLD if available else v.EDGE)
			v.text(x+54.,top+40.,book.SLOTS[id],18,shade,155.,0,v.serif_bold)
			if available:
				var data=book.headers[id]
				var label=R.date(data.time)+"    ·    %d 人"%data.population
				v.text(x+207.,top+29.,label,16,shade,width-250.)
				v.text(x+207.,top+51.,data.stage,14,v.ASH,width-250.)
				v.icon("go",row.end.x-22.,top+33.,18.,v.GOLD)
			else:v.text(x+211.,top+40.,"尚未记录",16,v.EDGE,width-250.)
			v.hit(row,cmd,"",not available)
			j+=1
	var hint=book.problem if book.problem else "每个时间点轮换保存两份。读档后时间暂停，按空格继续。春末交接可回看结局和账目。"
	if book.branch!="" and not book.problem:hint="这些进度只属于「"+book.branch_label+"」。回到主菜单后，从「战役选段」继续。"
	v.prose(start+2.,r.end.y-45.,r.size.x-76.,hint,16,v.DANGER if book.problem else v.ASH,21,2)
