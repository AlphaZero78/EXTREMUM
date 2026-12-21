extends RefCounted
## Close views of actual inhabitants already at work. No campaign data or
## seats are created by visiting. The second line belongs to the town
## after the admission freeze. More specific conditions take precedence.
const LINES={
	"north":[
		["检票员",.49,.28,"车来了再叫醒她吧。票放我这儿。我站夜班，跑不了。","我把退票的日子盖在背面。有人舍不得那几个字，想留着正面。"],
		["背包的旅客",-.43,.39,"背包里装了两床被子。人家说底下暖和，我妈不信。","今天不坐车。我来问问，寄往底下的包裹还收不收。"]
	],
	"house":[
		["住户",-.31,.38,"推门得使点劲。门槛高了两指，是老镇长教我们钉的，能少灌点风。","你听，楼上又在搬床了。昨天那家人以为今天就能走。"],
		["学徒",.51,.53,"水管贴这面墙走。我睡里头，听见结冰的响动就拿扳手敲两下。","我把工具箱从车站拎回来了。师傅给我在门边腾了个钩子。"]
	],
	"hall":[
		["登记员",-.43,.08,"有个老太太把姓写得特别大，说这样儿子从门口一眼就能找到她。","刚才有人来问，没举手算哪一票。我把他那一行又念了一遍。"],
		["随诊员",.42,.11,"我坐靠门的位子。要是有人晕过去，抬出去快些。","等结果的先回屋吧。外面冻成那样，站到散会非来我这儿不可。"]
	],
	"school":[
		["老师",-.24,.34,"粉笔只剩这么长。今天让他们轮流上来，画自己家门前那截热管。","最后一排那个孩子不问车什么时候来了。她想知道明年还有没有算术课。"],
		["跟班学生",-.58,.57,"刚才那道题我会。手套摘不下来，我拿牙咬了半天。","我给我爸画了张图，标着每个阀门。现在是他拿作业来给我看。"]
	],
	"boiler":[
		["司炉工",-.39,.02,"搪瓷缸搁那儿。先暖暖手，别叫水面那层冰划了嘴。","一开始都以为这炉子烧两年就够。上个月我把我徒弟也带来了。"],
		["巡线员",.36,.25,"我在每个弯头上系了条红布。雪大时，跟着布走能摸回家。","东坡那段我还得去一趟。风把我绑的记号扯没了。"]
	],
	"pump":[
		["医护员",.48,.32,"排在前头那个小伙子，帮整层楼挑水。让他多装两桶吧。","队尾那位大娘从前总说，等搬到底下就能洗个热水澡了。"],
		["泵房领班",-.48,.16,"有个孩子每天来数我压了几下。昨天数到三百，睡着了。","这本交班簿只印了两年的日子。我让印刷房再钉一沓空白页。"]
	],
	"mill":[
		["检修员",-.43,.39,"别把那只坏钟扔了。我缺个小弹簧，它肚子里兴许有。","女儿问我，咱们能不能自己造个太阳。我说先让爹把这盏灯修好。"],
		["车间师傅",.34,.33,"耳朵贴在墙上能听见隔壁点名。喊到我，替我应一声。","底下那间厂把我的工牌寄回来了。哎，照片上头发还黑着。"]
	],
	"saloon":[
		["窗边的旅客",.0,.84,"看见没？戴灰帽子那个是我弟。我跟他说别来了，他偏要来。","我弟让我到了就写信。纸都给我折好了，就差我落笔。"],
		["读信的人",.0,.59,"他在信上画了个炉子，怕我认不出，又在旁边写了个大大的「炉」字。","这封信倒比我先过了山口。邮戳上还印着上个月的日子。"],
		["捎信的人",.0,.22,"一共七封，左兜三封，右兜四封。你看我是不是又数错了？","还有一封只写了个乳名。我到那边挨家问问，兴许有人认得。"],
		["抱书的学生",.0,.52,"借书条在书里。老师说，等我回来再还也行。","书包太沉，我把那本词典拆成两半了。我跟同桌一人拿一半。"],
		["搬运工",.0,.08,"这玻璃一会儿就起雾。趁着还看得见，让我认认哪扇窗是我家。","坐个人都得挤一挤。这么点地方，居然让我空着双手坐下了。"],
		["换班的工人",.0,-.21,"到桥头叫我一声。我眯一会儿，昨晚没合眼。","我闭上眼还听见有人在点名。要是叫到我，劳你拍我一下。"]
	]
}
var site=""
var selected=-1
var speaker
var quote=""
var age=.0
# After the notice, people are answering a different question.
const AFTER_NOTICE={
	"north":[-.224,-.093],"house":[-.138,.091],"hall":[-.181,-.109],
	"school":[-.251,.272],"boiler":[-.127,.063],"pump":[-.122,-.216],
	"mill":[.027,-.249],"saloon":[.146,.03,-.056,.174,-.102,-.147]
}
var bounce:OmniLight3D
# Close, low-energy reflected light where the standing figures are
# silhouetted against windows. The boiler has a strong warm practical.
const FILL={"north":[.19,.14],"house":[.69,.47],"hall":[.81,.64],"school":[.83,.72],
	"boiler":[.791,.331],"pump":[.72,.36],"mill":[.767,.59]}

func actor(world,id:String,k:int):
	if k<0 or k>=LINES.get(id,[]).size():return null
	if id=="saloon":
		var cabin=world.rooms.cast
		if not cabin or not world.rooms.passenger_present(world) or cabin.cast.size()<=k:return null
		return cabin.cast[k].body
	var roster=world.people
	if k>=roster.ward.get(id,[]).size():return null
	var resident=roster.units[roster.ward[id][k]]
	if not roster._can_show(resident):return null
	return resident.body

func caption(host,id:String,k:int)->String:
	var card=LINES[id][k]
	if host.ui.state=="title" or host.g==null or host.ui.lesson:return card[3]
	var s=host.g.s
	var estimate=host.ui.estimate
	match id:
		"north":
			if k==0 and host.g.sealed():return "我把检票夹收起来了。等开春那天，头一张票还用它剪。"
			if k==1 and s.closure and s.waitlist>0:return "我每礼拜都来瞧一回。名单上还排着 %d 户，你让我怎么跟家里说？"%s.waitlist
			if not s.closure and "L" not in s.grid and k==0:return "信号灯没亮，我不敢放车进来。你替我问问，电什么时候能送到？"
		"school":
			if s.school_use:
				return "今晚还得把课桌拼起来。靠炉子那排，给带小孩的人家留着。" if k==0 else "白天我在这张桌子上写字，夜里我弟在这张桌子上睡。"
			if k==0 and s.trained>0:return "从这儿出去的学生已经有 %d 个了。昨天有个穿工装的冲我敬礼，我差点没认出来。"%s.trained
		"hall":
			if k==0 and s.objections>0:return "手边这 %d 份申诉还没看完。最后一张是我邻居的字，我一眼就认出来了。"%s.objections
		"pump":
			if k==1 and estimate.pump:return "听听，隔着两道门都能听见水响。今天这班总算能歇歇胳膊了。"
			if k==0 and not estimate.pump:return "人力压水的时候，十几下就得换只手。下个班，手上得多缠层布。"
		"boiler":
			if k==0 and estimate.hot.gap>0:return "出水明明是热的，街尾那家摸上去还是凉的。你能把那段支管找出来吗？"
		"mill":
			if s.jobs.shop==0 and k==0:return "这班没人开工。我把工具点过了，等有人来接。"
			if k==1 and s.stock.parts==0:return "最后一件备件也领走了。下一个来要的，我拿什么给他？"
	return card[4 if s.closure else 3]

func leave():
	if is_instance_valid(bounce):bounce.hide()
	if is_instance_valid(speaker):speaker.end_line()
	speaker=null
	quote=""
	site=""
	selected=-1
	age=0.

func start(host,id:String,k:int):
	var body=actor(host.town,id,k)
	if not body:return false
	leave()
	speaker=body
	site=id
	selected=k
	quote=caption(host,id,k)
	var mood=LINES[id][k][2]
	if host.g and host.ui.state!="title" and not host.ui.lesson:
		var state=host.g.s
		if state.closure:mood=AFTER_NOTICE[id][k]
		if id=="north" and k==0 and not "L" in state.grid:mood=-.157
		if id=="pump" and k==1 and host.ui.estimate.pump:mood=.31
		if id=="school" and k==0 and state.trained>0 and not state.school_use:mood=.448
		if id=="boiler" and k==0 and host.ui.estimate.hot.gap>0:mood=-.202
	body.begin_line(quote,mood)
	return true

func lens(world)->Array:
	if not is_instance_valid(speaker):return []
	var body=speaker
	var yaw=LINES[site][selected][1]
	if site=="saloon":
		var face=-signf(body.global_basis.z.x)
		var person=world.rooms.cast.to_local(body.global_position)
		var left=signf(person.z)
		var y=person.y+1.536*body.height
		var eye=Vector3(person.x+face*.587,y+.064,left*.152)
		var aim=Vector3(person.x+face*.103,y-.026,left*.937)
		# All views track the car, including the lead coach pulling out.
		return [world.rooms.cast.to_global(eye),world.rooms.cast.to_global(aim),36.5]
	var frame=body.global_basis.orthonormalized()
	var center=body.global_position+Vector3.UP*(1.509*body.height)
	var toward=(-frame.z).rotated(Vector3.UP,-yaw)
	var eye=center+toward*1.264+Vector3.UP*.106
	var side=toward.cross(Vector3.UP).normalized()
	var aim=center-frame.z*.079
	if not is_instance_valid(bounce):
		bounce=OmniLight3D.new()
		bounce.name="SnowBounce"
		bounce.omni_range=2.11
		bounce.omni_attenuation=1.16
		bounce.light_specular=.152
		bounce.light_size=.384
		bounce.shadow_enabled=false
		world.add_child(bounce)
	bounce.show()
	var across=.54 if selected==0 else -.54
	bounce.global_position=aim+toward*.79+side*across+Vector3.UP*.368
	bounce.light_color=Color("d9e9fc") if site in ["north","boiler","pump","house"] else Color("f6e4d5")
	bounce.light_energy=FILL[site][selected]*lerpf(.351,1.025,world.dusk)
	return [eye,aim+side*(.086 if selected==0 else -.086),34.1]

func direct(camera:Vector3,dt:float):
	if is_instance_valid(speaker):
		age+=dt
		speaker.line_time=age
		speaker.listener=camera
