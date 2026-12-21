extends RefCounted
## Real player-command checkpoints, each with an independent, writable
## campaign book. The original scene is shipped read-only with the game.
const Book=preload("res://camp/save.gd")
const R=preload("res://camp/rules.gd")
const ITEMS={
	"lamps":["东岸的灯","夏天的第二晚","老钟在桥对岸看见了一点灯光。北站的煤够不够撑到队员回来？","firstlight","lodge","trip"],
	"routes":["山外的路","第一年春天","考察队带回了二十处路标。看一眼西山的货线，沿旧铁路再接一段。","field","","supply"],
	"radio":["最后几张车票","第三年冬末","乘客已经打好行李。北站接下来收到的几封电报，会改变他们的去向。","tickets","",""],
	"council":["八十个名额","第三年春天","第七城扩完了水厂。南坡和灰岭签了委托，等你把分配表带到谈判桌上。","meeting","seventh","allocate"],
	"frontier":["山口的调令","第三年春天","八处据点都已取得联系。北站还剩三趟专列。发起进军，还是先向公所发电报？","under","","control"],
	"blizzard":["封山之前","第二十年秋末","暴风雪就要到了。看一遍送热的管线，再给泵站和温室留够值班的人。","storm","",""]
}
var chapter_files={}
var books={}
var working_dir=""
var core=Book.new()

func open_shelf(root:String):
	working_dir=root
	core.folder="res://assets/atlas/chapters/"
	books.clear()
	for name in ITEMS:
		if not name in chapter_files:
			var file=core.read_copy(name,0)
			if file.is_empty():continue
			file.erase("data")
			chapter_files[name]=file
		var copy=Book.new()
		copy.branch=name
		copy.branch_label=ITEMS[name][0]
		copy.folder=root+"episodes/"+name+"/"
		copy.scan()
		books[name]=copy

func start(app,name:String,kind:String,command:String,agreed:bool):
	if name not in ITEMS:return
	if name not in books or working_dir!=app.settlement_book.folder:open_shelf(app.settlement_book.folder)
	if name not in books:
		app.ui.message("没找到这一段的交班记录。",true)
		return
	var copy=books[name]
	if kind=="resume" and copy.recent!="":
		app.begin_settlement(copy.recent,copy)
		return
	if copy.recent!="" and not agreed:
		app.ask(command,"从「"+copy.branch_label+"」的起点重来？这段的自动存档会更新，手动存档和主战役都保留。")
		return
	var item=core.read_copy(name,0)
	if item.is_empty() or DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(copy.folder))!=OK:
		app.ui.message("没能打开这份记录。请检查游戏文件和存档目录。",true)
		return
	app.begin_settlement("episode",copy,item.data)
	var game=app.expedition
	if game==null:return
	var target=ITEMS[name][4]
	var page=ITEMS[name][5]
	game.s.coach=app.prefs.hints
	if page!="":
		game.open_region(target)
		if target!="":
			game.chart.legend="terrain"
			game.chart.page=page
		else:
			game.chart.legend=page
			game.chart.whole()
		game.toast_time=0.
	else:
		game.show_note("按 "+game.key("toggle")+" 继续，或按 "+game.key("page:goals")+" 核对目标。")
	game.save_progress("auto")

func paint(v):
	v.exclusive()
	v.fill(0.,0.,v.w,v.h,Color("090e16a8"))
	v.leaf("shelf","valley_episodes",7,"menu",v.size*.5)
	var r=Rect2((v.w-1310.)*.5,(v.h-768.)*.5,1310.,768.)
	v.metal(r,Color("141921fa"),v.BRASS,7.,true)
	v.brushed(r.grow(-3.),.137)
	v.pipe_bar(r.position.x+9.,r.position.y+3.,r.size.x-18.,5.)
	var x=r.position.x+40.
	var y=r.position.y+45.
	v.text(x,y,"回风镇    /    北站档案室",16,v.GOLD,523.)
	v.text(x-1.,y+46.,"战役选段",32,v.IVORY,505.,0,v.serif_bold)
	v.right(r.end.x-104.,y+41.,833.,"每段都能接着玩到春末，进度分开保存，不影响主战役。",17,v.ASH)
	v.button(r.end.x-77.,y+10.,41.,42.,"","back",4,"close","返回    Esc")
	for i in ITEMS.size():
		var key=ITEMS.keys()[i]
		var info=ITEMS[key]
		var ready=books.has(key)
		var recent=ready and not books[key].recent.is_empty()
		var prior=books[key].headers[books[key].recent] if recent else {}
		var left=x+i%3*416.
		var top=y+75.+int(i/3)*310.
		var rect=Rect2(left,top,398.,292.)
		var cmd="episode:"+key+":start"
		var resume="episode:"+key+":resume"
		var lit=maxf(v.kinetics.shine(cmd),v.kinetics.shine(resume))
		v.metal(rect,Color("191f29").lerp(Color("292a30"),lit),v.SEAM.lerp(v.GOLD,lit),4.)
		var photo=Rect2(left+6.,top+6.,386.,131.)
		v.art(photo,info[3])
		v.brush.draw_texture_rect(v.bottom_shade,photo,false)
		v.frame(photo.position.x,photo.position.y,photo.size.x,photo.size.y,v.BRASS)
		v.text(left+21.,top+87.,info[1],15,v.GOLD,306.,0,v.sans_bold)
		v.text(left+20.,top+120.,info[0],25,v.IVORY,360.,0,v.serif_bold)
		v.prose(left+18.,top+168.,362.,info[2],16,v.PAPER,23.,3)
		var tip="从"+R.date(chapter_files[key].time)+"接手，回风镇有 %d 人。"%chapter_files[key].population if ready else "未找到记录。"
		if recent:
			v.button(left+17.,top+231.,162.,43.,"从头接手",cmd,4,"",tip,false,16)
			v.button(left+188.,top+231.,193.,43.,"接着玩",resume,2,"go","继续 "+R.date(prior.time)+" 的进度。",false,16)
		else:
			v.button(left+17.,top+231.,364.,43.,"从这里接手" if ready else "记录缺失",cmd,2,"go",tip,not ready,16)
