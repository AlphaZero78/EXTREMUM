extends RefCounted
## The same quantity means the same thing on a button, in a receipt and in a letter.
const NAMES={"coal":"煤","water":"净水","food":"口粮","steel":"建材","parts":"零件","heat":"蓄热","rail":"列车","trust":"公信力","standing":"地下声望","consent":"同意让出配额的居民","white":"白河的信任","north":"北山的信任","grey":"灰岭的信任","south":"南坡的信任","seventh":"第七城的信任","clinic":"病床","teams":"工人","strata_knowledge":"可开采的煤","lesson_slots":"课程名额","rail_base":"每季可调度的列车","store_heat":"蓄热容量","release_rate":"每半天可取出的热量","district_upkeep":"代管地区每季所需建材","reserve_boiler":"备用锅炉出力","winter_coal":"寒潮期间每半天的煤产量","heat_jacket":"管道保温","mine":"每半天的采煤量","factory":"工业母厂","citizen":"接管时得到供养的居民比例","pump":"净水产量","ration":"农站收成","beds":"安置床位","wall2":"河滩街护堤","security":"地区组织能力"}
const UNIT={"coal":"份","water":"份","food":"份","steel":"份","parts":"个","heat":"份","rail":"趟","trust":"点","standing":"点","consent":"人","white":"点","north":"点","grey":"点","south":"点","seventh":"点","clinic":"张","teams":"组","strata_knowledge":"份","lesson_slots":"个","rail_base":"趟","factory":"座","beds":"张","wall2":"道","security":"点","citizen":"个百分点"}
const PEOPLE=["trust","standing","grey","seventh","north","south","white"]
static func digits(i:int)->String:
	var v=str(absi(i))
	var x=v.length()-3
	while x>0:
		v=v.insert(x,",")
		x-=3
	return ("−" if i<0 else "")+v

static func amount(id:String,n:int,with_noun:=true)->String:
	var num=digits(absi(n))
	var unit=UNIT.get(id,"份")
	if not with_noun:return num+" "+unit
	if id in PEOPLE or id in ["consent","lesson_slots","mine","store_heat","release_rate","reserve_boiler","winter_coal","heat_jacket","citizen","pump","ration","district_upkeep"]:
		return NAMES[id]+" "+num+" "+unit
	return num+" "+unit+NAMES.get(id,id)

static func price(list:Dictionary)->String:
	var parts=[]
	for key in list:
		if list[key]!=0 and key!="rail":parts.append(amount(key,list[key]))
	if list.get("rail",0)!=0:parts.append(digits(absi(list.rail))+" 趟车")
	return "、".join(parts) if parts.size() else "无需物资"

static func spend_line(values:Dictionary)->String:
	var cost={}
	for k in values:
		if values[k]<0 and k in ["coal","water","food","parts","steel","heat"]:cost[k]=-values[k]
	var out="要用 "+price(cost) if not cost.is_empty() else ""
	if values.get("rail",0)<0:out+=("，" if out!="" else "")+"占用 "+digits(-values.rail)+" 趟车"
	return out

static func effect(list:Dictionary)->String:
	var gain=[]
	var other=[]
	var cost=spend_line(list)
	if cost!="":other.append(cost)
	for key in list:
		var n:int=int(list[key])
		if n==0:continue
		var value=amount(key,n,false)
		if key in PEOPLE:
			other.append(NAMES[key]+("上升 " if n>0 else "下降 ")+value)
		elif key in ["coal","water","food","parts","steel","heat"]:
			if n>0:gain.append(amount(key,n))
		elif key=="rail" and n>0:other.append("本季可以多开 "+value+"车")
		elif key=="rail_base":other.append("此后每季可以多开 "+value+"车")
		elif key=="teams":other.append("全镇能调派的工人"+("多了 " if n>0 else "少了 ")+digits(absi(n)*10)+" 人")
		elif key=="heat_jacket":other.append("每条街的热管每 12 小时少损失 "+value+"热")
		elif key=="wall2":other.append("河滩街添了一道护堤")
		elif key=="mine":other.append("有矿工值班时，每 12 小时能多采 "+value+"煤")
		elif key=="pump":other.append("泵房每 12 小时"+("多供 " if n>0 else "少供 ")+value+"水")
		elif key=="ration":other.append("农站开收后，每 12 小时能多收 "+value+"粮")
		elif key=="lesson_slots":other.append("学校能多开 "+value+"班")
		elif key=="security":other.append("地区组织能力"+("上升 " if n>0 else "下降 ")+value)
		elif key=="citizen":other.append("交接时能领到补给的人多 "+value)
		elif key in NAMES:other.append(NAMES[key]+("增加 " if n>0 else "减少 ")+value)
	if gain.size():other.insert(int(cost!=""),"能得到 "+"、".join(gain))
	return "。".join(other)+("。" if other.size() else "")

static func change(n:int,short:=false)->String:
	if n==0:return "持平" if short else "库存不变"
	return (("余 " if n>0 else "用 ") if short else ("净存入 " if n>0 else "净取出 "))+digits(absi(n))

static func flow(n:int)->String:
	if n==0:return "无收支"
	return ("收入 " if n>0 else "支出 ")+digits(absi(n))
