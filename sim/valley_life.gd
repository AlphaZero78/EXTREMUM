extends "res://sim/civic.gd"
## The river clinic remains in play while the player is looking elsewhere.
## The stranded passengers are already counted in White River's population.
const WHITE_START=D.CEASE
const WHITE_NEEDED=96
func init_neighbor() -> void:
	if s.has("white"):return
	s.white={"at":0,"beds":32,"need":0,"wood":16,"parts":6,"coal":176,
		"arriving":-1,"pledge":"未答复","hospital":true,"warming":0,"homes":[],
		"shop":"白河水厂","letters":[],"moves":0,"late":0,"assisted":false,"bridge":false,"relay":0}
	if s.turn>WHITE_START:
		# Old versions did not keep this diary. Do not grant missed rewards.
		s.white.pledge="没有保留旧班报"
		s.white.at=3
		s.white.need=96
		s.white.beds=96
		s.white.shop="小河口宿舍"

func river_message(title:String,body:String,headline:=false) -> void:
	s.white.letters.append([s.turn,title,body])
	news("白河 · "+title+"　"+body,"gate",headline)

func river_actions(tag:String,choice:int) -> void:
	var r=s.white
	match tag:
		"river":
			if choice==0:
				r.pledge="援建渡口北楼"
				r.arriving=s.turn+10
				river_message("车次预留","五天后接收回风镇的梁材，学校照常上课。")
			elif choice==1:
				r.pledge="四户来镇过冬"
				r.arriving=s.turn+8
				river_message("转学申请","四户人的接收材料寄出，原籍和家人一起迁移。")
			else:
				r.pledge="自行抢修"
				river_message("值夜人签收","我们先拆停运的渡船。春季水路可能要延后。")
		"river_reply":
			if choice==0:
				r.bridge=true
				r.shop="白河联营诊所"
				river_message("换班","白河派出轮班医护。回风镇诊所多出 18 张床位。")
			else:
				r.shop="白河中转仓"
				river_message("改作中转仓","互通提货单，白河每趟货车再附 4 个备件。")
		"contracts":
			if choice==2:r.late=1;r.hospital=false;r.shop="接待站等待接管";river_message("接头未到","接待站的管路继续停用。来年请在区域图安排一次援助。",true)
			else:r.late=0;r.hospital=true;river_message("合同签收","接待站已恢复供暖，登记好的家庭可以迁入。")
		"aid":
			if choice!=2:
				r.late=0
				r.hospital=true
				r.coal+=210 if choice==0 else 42
				river_message("白河回信","急救站夜班重新开门。")
			elif r.late>0:r.shop="分散借住"

func river_tick() -> void:
	var t=s.turn
	if t<WHITE_START:return
	var r=s.white
	if t==WHITE_START:
		r.need=WHITE_NEEDED
		r.at=1
		river_message("退票名单","九十六名白河居民滞留候车室。医院只腾得出三十二张床。")
	if t==WHITE_START+2:issue("river")
	if t==r.arriving:
		r.arriving=-1
		r.assisted=true
		if r.pledge=="四户来镇过冬":
			for j in 4:
				var index=new_home(2,4,"local",t)
				s.added+=4
				r.moves+=4
				r.need-=4
				r.homes.append(index)
				record_certificate(index,"接收白河居民",0,"河滩街安置屋 "+str(j+1)+" 号")
				detail(index,"停收后改由回风镇接收，4 人一同抵达。")
			s.services.people_left.white=s.services.people_left.get("white",0)+16
			improve("white",12)
			river_message("回风北站回执","四户十六人搬进河滩街。证件已存入住户名册。",true)
			pulse("train","passenger")
		else:
			r.wood+=20
			r.parts+=4
			r.coal+=32
			improve("white",10)
			river_message("渡口卸货","二十份梁材、四份接头和三十二份煤已入库。",true)
			pulse("train","cargo")
	# Two days per construction shift. Sixteen beds need eight units and two parts.
	if r.at==1 and t>WHITE_START and (t-WHITE_START)%4==0:
		if r.beds<r.need:
			r.coal=maxi(0,r.coal-ceili((r.need-r.beds)/12.)*2)
			r.warming+=r.need-r.beds
			if r.wood>=8 and r.parts>=2:
				r.wood-=8
				r.parts-=2
				r.beds+=16
				river_message("北楼封顶 %d / %d"%( [mini(r.beds,r.need),r.need] ),"又一间教室能住人了。")
			elif t>=WHITE_START+16:
				r.wood+=8
				r.parts+=2
				r.relay+=1
				if r.relay==1:
					r.hospital=false
					r.shop="渡船拆料场"
					river_message("拆下第一块甲板","渡船暂停，诊所借出接头。送来物资可以提前恢复。",true)
		if r.beds>=r.need:
			r.at=2
			r.shop="渡口北楼"
			var dispatch="木工把北楼最后一间也收拾好了。%d 人都分到了床。"%r.need
			if r.moves>0:dispatch+="另有 %d 人被接去了回风镇。"%r.moves
			if r.relay>0:dispatch+="梁是从渡船上卸的，船暂时开不了。"
			annotate("river","白河渡口诊所",dispatch)
			river_message("最后一家搬走","候车室空了，站务员收起临时炉子。白河还有 %d 份煤。"%r.coal,true)
	if t==WHITE_START+92 and r.at==2:
		r.at=3
		if not r.hospital:
			r.hospital=true
			river_message("恢复接诊","船工从下游捡回零件，诊所重新接诊。")
		if r.assisted and "white" not in s.opponents and "white" not in s.territory:issue("river_reply")
		else:river_message("下水日期推迟","渡口北楼改作工班宿舍。下一批货还得靠铁路。")
	if s.deals.get("last_white",-1)==t and r.hospital and r.late==0 and r.shop=="接待站等待接管":
		r.shop="白河接待站"
		river_message("履约","更换的接头已经装上。原合同附有接收回执。")
