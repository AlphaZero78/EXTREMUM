"""Council conversations for the original delegates, in data/voices.gd seat order.

Both alternatives and a repeal hearing use the same question or concern.
The live vote, any current grievance, and a substitute's identity belong to
the simulation. Only play these takes when the original delegate is present.
"""

_SEATS = (
    ("蒋芷", "F50", "Grounded, neighbourly, prepared to press a point."),
    ("楚新林", "M40", "Thoughtful, precise, speaking from family experience."),
    ("马卫东", "M38", "Direct, earthy, used to talking over river noise."),
    ("葛进", "M41", "Rough-edged, dry, a stoker speaking to workmates."),
    ("田端", "F39", "Brisk workshop forewoman, concrete and unsentimental."),
    ("钟远航", "M56", "Measured railway voice, worn and quietly authoritative."),
    ("孟少琴", "F55", "A teacher's patient clarity, gentle but persistent."),
    ("费宁", "M52", "Soft, attentive doctor with a low steady voice."),
    ("郝青松", "M38", "Plain-spoken pump attendant, alert to practical details."),
)

CAST = {name: voice for name, voice, _ in _SEATS}

# Chinese subtitle, English spoken line, acting beat.
_CONCERNS = {
    "l01": (  # 暖房分配
        (
            "我们巷里那几家，花了三个冬天才把屋里的漏风处堵严。",
            "It took my neighbours three winters to get the draughts out of those rooms.",
            "Remember the work that went into making a home.",
        ),
        (
            "我爹那张房证只写了哪天搬进来。哪天才算住稳了？",
            "Dad's permit says when he moved in. When can he stop packing?",
            "Quiet hurt under a carefully civil question.",
        ),
        (
            "桥上一结冰，从河滩街赶早班可得早起一个钟头。",
            "When the bridge freezes, it's an hour earlier out of bed for Riverside.",
            "A weary reminder from a man who walks that route.",
        ),
        (
            "早上六点，接班的人就要用你那张床。您睡得踏实吗？",
            "Ever slept in a bed the next shift needs at six?",
            "A dry question from someone who has tried it.",
        ),
        (
            "半夜车床坏了，我得上哪条街去敲钳工的门？",
            "If a lathe breaks down at midnight, how far must the fitter walk?",
            "Work through the journey with brisk concern.",
        ),
        (
            "我接过凌晨三点的车。那时候回家，全凭两条腿。",
            "I've met trains at three in the morning. It's a long walk home.",
            "A veteran's wry aside, spoken across the table.",
        ),
        (
            "孩子老问我，下学期，回家的路还一样吗？",
            "Children ask me if they'll walk the same way home next term.",
            "Let a child's small worry stand on its own.",
        ),
        (
            "有些病人的床都得拆开，才搬得出那扇门。",
            "Some patients' beds have to come apart just to get through the door.",
            "Quietly stress the physical difficulty of a move.",
        ),
        (
            "分泵房宿舍的时候，可别把替夜班的那个人漏了。",
            "When you count beds at the pump house, remember the night relief.",
            "A friendly warning about an easily forgotten colleague.",
        ),
    ),
    "l02": (  # 公共供热
        (
            "西口街老管子尽头那一百八十户，您摸过他们的暖气片吗？",
            "Ever felt the radiators in those hundred and eighty homes at the far end?",
            "Offer a pointed invitation without raising your voice.",
        ),
        (
            "我家楼上楼下用一根管子。楼上结霜，楼下还得开窗。",
            "Same pipe in our block. Frost upstairs, windows wide open downstairs.",
            "Let the absurdity of unequal heating come through.",
        ),
        (
            "河边的风从地板缝里钻进来。那点热，留不住啊。",
            "By the river, wind comes up through the boards. Hard to keep warm.",
            "A matter-of-fact memory of cold feet.",
        ),
        (
            "您说要多送点热，先听听那台老炉子喘得多响。",
            "Before you ask for more heat, come and hear that old boiler wheeze.",
            "Sound protective of an overworked machine.",
        ),
        (
            "厂里冷得摘不下手套。您戴着手套捏过这么小的螺帽吗？",
            "Try picking up a nut this small with your gloves on in a cold workshop.",
            "Show the tiny size between finger and thumb.",
        ),
        (
            "候车室里过夜的人，算在哪条街的供热账上？",
            "Which street's heating allowance covers the people sleeping in my waiting room?",
            "An honest enquiry about overlooked passengers.",
        ),
        (
            "冬天我总把课桌往里挪，靠窗那排孩子握不住笔。",
            "In winter I move the desks in. Little fingers go numb by the windows.",
            "Speak tenderly about a familiar classroom ritual.",
        ),
        (
            "病房里最怕后半夜凉下来。那会儿病人都睡熟了。",
            "It's the chill before dawn that worries me. The patients are fast asleep.",
            "A doctor's low bedside voice with concern beneath it.",
        ),
        (
            "泵房里倒是暖和。外头那根进水管要是冻了呢？",
            "What good's a warm pump house if the inlet freezes outside?",
            "A careful technical distinction offered in plain language.",
        ),
    ),
    "l03": (  # 粮食储备
        (
            "我家楼下的老太太总把最大的麦粒挑出来，留到来年。",
            "The woman downstairs always picked the plumpest grains to sow next year.",
            "Remember her hands sorting grain, quietly affectionate.",
        ),
        (
            "家里只剩一捧麦子，孩子问能不能吃，您怎么答？",
            "One handful of wheat left. What do you tell a hungry child?",
            "Ask softly, allowing the listener time to answer.",
        ),
        (
            "河水要是再淹一回地，咱们拿什么补种？",
            "If the river takes the crop again, what do we sow the second time?",
            "Let a farmer's practical fear interrupt the discussion.",
        ),
        (
            "往炉子里添煤得有力气。一碗清汤，顶得到交班吗？",
            "Shovelling coal takes strength. Will thin soup see us through a shift?",
            "A hungry worker weighing up a long night.",
        ),
        (
            "磨坊要是今晚开工，得有人留着修那根老皮带。",
            "If the mill runs tonight, I'll need someone handy with that old belt.",
            "Mentally run through the repair rota.",
        ),
        (
            "开春再去借种子，装种子那趟车，得从哪儿腾？",
            "If we borrow seed in spring, where do I find the spare train?",
            "A stationmaster counting scarce journeys, slightly rueful.",
        ),
        (
            "孩子们拿湿布捂过麦种。有一把，一粒都没发芽。",
            "The children tried sprouting wheat on damp cloth. One whole handful never came up.",
            "Sound quietly troubled by the result of a class experiment.",
        ),
        (
            "汤里多一勺麦子，有时候病人才肯张嘴。",
            "Sometimes an extra spoonful of grain gets a patient to eat.",
            "An intimate observation from a hospital meal round.",
        ),
        (
            "种子要是受了潮，算进库里的那些，还剩多少能种？",
            "If the seed gets damp, how much of that stock will actually grow?",
            "A practical question coloured by experience with leaks.",
        ),
    ),
    "l04": (  # 人才培养
        (
            "西口街有个姑娘，白天得挣钱。她总问哪儿能学手艺。",
            "There's a girl on West Street who needs wages while she learns.",
            "Speak up for a particular young neighbour.",
        ),
        (
            "老城这帮孩子挤在一张图纸前，后排的看得清吗？",
            "A dozen youngsters round one drawing. What can the ones at the back see?",
            "A parent looking critically at crowded lessons.",
        ),
        (
            "河滩街的孩子过桥上课，赶上结冰那天，有人领着走吗？",
            "Who walks the Riverside pupils across the bridge when there's ice on it?",
            "Keep the concern practical and protective.",
        ),
        (
            "徒弟头一回跟班，能不能让人替我添会儿煤？",
            "Could someone feed the furnace while I show a new hand round?",
            "Ask for time to teach safely, with gruff patience.",
        ),
        (
            "教徒弟得让他自己试。试坏一块料，算谁的？",
            "An apprentice needs a go. Whose account takes the spoiled metal?",
            "A forewoman's dry question about the cost of learning.",
        ),
        (
            "教孩子们看时刻表，能带他们去北站看一回交班吗？",
            "When they learn timetables, could the pupils watch a shift change at the station?",
            "Invite colleagues to share the pleasure of teaching.",
        ),
        (
            "教室里要是还铺着被褥，我把黑板挂哪儿？",
            "If there are beds in the classroom, where do I hang my blackboard?",
            "A touch of exasperation, tempered by sympathy for the families.",
        ),
        (
            "诊所夜班的学徒，白天上课前，总得找个时候睡觉吧。",
            "When does a night nursing apprentice sleep if lessons start in the morning?",
            "Ask on behalf of an exhausted trainee.",
        ),
        (
            "光看图，谁听得出泵里进了气？得来听一回。",
            "Can a drawing tell you what air in a pump sounds like? Come and listen.",
            "A pump hand inviting a novice closer with enthusiasm.",
        ),
    ),
    "l05": (  # 成员资格
        (
            "巷里新来的那家替我们铲了一冬天雪。哪天能算街坊？",
            "That new family cleared our lane all winter. When do they count as neighbours?",
            "Put a warm personal memory behind a pointed question.",
        ),
        (
            "老城的住址写上去容易。哪天起算住满一年？",
            "An address is easy enough. Which day starts the year's residence?",
            "A clerk's instinct for dates, without sounding fussy.",
        ),
        (
            "修桥的人两头跑。住在河那头的日子，算不算？",
            "Bridge crews sleep on both banks. Do the nights across the river count?",
            "Speak for people whose work keeps them moving.",
        ),
        (
            "新来的人背熟了炉子的脾气，差不多也该问回程了。",
            "By the time a newcomer knows my boiler, they're asking about the train home.",
            "A rueful smile at the time it takes to know a furnace.",
        ),
        (
            "借来的工班里，有人肯多留一季，手续找谁办？",
            "If a visiting crew wants another season, who sorts out the papers?",
            "A forewoman planning ahead for people worth keeping.",
        ),
        (
            "外镇工班来之前，我得先知道哪天送他们回去。",
            "Before a visiting crew comes, I need a date for their return train.",
            "State a timetable constraint with quiet insistence.",
        ),
        (
            "爹妈的工证要是期中到期，孩子能把这学期念完吗？",
            "If the parents' work permits expire, can the children finish the term?",
            "A small pause before asking about the children.",
        ),
        (
            "给外镇来的病人写病历，复诊那栏该填哪儿？",
            "Where do I send a visiting worker for their follow-up appointment?",
            "A clinician looking past the first visit.",
        ),
        (
            "我缺的是能独立值夜班的泵工。能先问问来人干过没有？",
            "Could we ask whether the visiting pump hands have ever worked nights alone?",
            "Sound genuinely curious about the experience being offered.",
        ),
    ),
    "l06": (  # 知识归属
        (
            "巷口那只暖气阀，灰岭也在修。他们手里有咱们的图吗？",
            "Grey Ridge uses our sort of heating valve. Have they got the drawing?",
            "Recall a possible source of help with mild excitement.",
        ),
        (
            "图纸能换来窗框用的料吗？老城的窗子过冬都得补。",
            "Could those drawings pay for window frames? Old Town needs them every winter.",
            "Count the useful things a drawing might buy.",
        ),
        (
            "河对岸要是也能配这个接头，咱们还得等几趟车？",
            "How much sooner could we get that fitting if they made it across the river?",
            "An impatient but hopeful enquiry about delivery times.",
        ),
        (
            "炉门换过三回。图上画的还是头一扇，谁给改改？",
            "We've changed that furnace door three times. Who'll bring the drawing up to date?",
            "A veteran correcting an obsolete detail with a tired chuckle.",
        ),
        (
            "我手底下的人熬了四个夜班才画完。工时这笔账怎么算？",
            "Four night shifts went into that drawing. How do we reckon the labour?",
            "Protect your draughtspeople's time with a quiet edge.",
        ),
        (
            "一箱零件占多少地方，我知道。寄张图就省事多了。",
            "I know the space a crate of parts takes. A drawing fits an envelope.",
            "Make a railwayman's small joke about freight.",
        ),
        (
            "要是图纸得凭证领，学徒临摹那份，能带回家吗？",
            "If drawings need a licence, can an apprentice take a practice copy home?",
            "Ask a very specific question on behalf of a pupil.",
        ),
        (
            "诊所的病床缺个轮子。邻镇照图做，能不能装得上？",
            "Would a wheel made from our drawings in another town fit my hospital beds?",
            "A doctor pushing for a practical answer on fit.",
        ),
        (
            "去年两张图都写着新泵，接头却差了半寸。",
            "Last year both drawings said new pump. The fittings differed by half an inch.",
            "An exact recollection with emphasis on the small difference.",
        ),
    ),
    "l07": (  # 用电顺序
        (
            "西口街那段楼梯没窗。停电时，老人怎么摸下楼？",
            "Our stairwell has no windows. How do the old folk get downstairs in a blackout?",
            "A neighbour picturing a difficult climb in darkness.",
        ),
        (
            "老城的鞋匠就靠一盏灯做活。您说他算住户还是算厂？",
            "Our cobbler works by one lamp. Is that household light or power for industry?",
            "Make an awkward distinction sound gently absurd.",
        ),
        (
            "水泵停一夜，您知道我们得从桥下提多少桶水吗？",
            "One night without the pumps. Any idea how many buckets that means under the bridge?",
            "A weary challenge from someone who has carried the buckets.",
        ),
        (
            "给锅炉房留盏灯吧。煤灰一蒙，表上的字就难认了。",
            "Spare a lamp for the boiler house. Soot makes those gauges hard to read.",
            "A plain request, slightly embarrassed by how small it sounds.",
        ),
        (
            "一根轴磨到一半，哪怕停一小会儿，我都得重新量。",
            "Even a brief power cut means measuring that half-finished shaft all over again.",
            "Stress the lost precision, keeping frustration under control.",
        ),
        (
            "从山口望下来，司机先看见的是灯。站房还远着呢。",
            "Coming down from the pass, drivers see the lamp long before they see the station.",
            "Describe a familiar approach at night, quietly persuasive.",
        ),
        (
            "夜校借一盏灯，能借到最后一个孩子交卷吗？",
            "Could night school keep one light on until the last pupil hands in their paper?",
            "Ask as if waiting beside the slowest pupil.",
        ),
        (
            "孩子半夜来敲门，我可得看清药瓶上那行小字。",
            "When a child comes in at midnight, I need light to read those tiny labels.",
            "A doctor remembering an urgent call with precise calm.",
        ),
        (
            "泵站来电了，最远那只水龙头还得等多久才出水？",
            "Once power's back, how long till the water reaches the last tap?",
            "Bring attention to the wait after a pump restarts.",
        ),
    ),
    "l08": (  # 区域责任
        (
            "往外送粮以前，能不能先问问巷尾那几家还剩几顿？",
            "Before that grain goes out, shall we ask what the far end has left?",
            "A quiet request to look in on neighbours first.",
        ),
        (
            "三天的口粮，我会算。雪把山口堵几天，谁算得准？",
            "I can count three days' rations. Who knows how long the pass will stay shut?",
            "Dry arithmetic gives way to a genuine fear.",
        ),
        (
            "白河的人替咱们抬过床。要是他们来借粮，我怎么回话？",
            "White River helped carry our beds. What do I say if they ask for grain?",
            "Remember a debt of kindness after a flood.",
        ),
        (
            "隔壁镇也烧煤。寒潮一起，谁家还匀得出几筐？",
            "They burn coal next door too. Who's got any spare in a cold snap?",
            "A stoker's sober view of a shared shortage.",
        ),
        (
            "邻镇来求援，要是光差一个接头，我这儿能不能先做？",
            "If it's one fitting a neighbour needs, can my workshop put it ahead of repairs?",
            "Look for a small way to help without hiding the cost.",
        ),
        (
            "往外送一车，回来那趟能不能顺道捎点儿咱们缺的？",
            "When we send a relief train, could it bring back something we're short of?",
            "Suggest a return load with a quick spark of interest.",
        ),
        (
            "我们学校也收过外镇寄来的麦子。孩子们还记得麻袋上的字。",
            "The children still remember the writing on those grain sacks the other town sent.",
            "Recall an old kindness through a child's eyes.",
        ),
        (
            "粮车晚一天，还能匀一匀。有些病人等药，可等不了。",
            "We can stretch the grain another day. Some patients can't wait that long for medicine.",
            "A physician speaking softly, with urgency under the last words.",
        ),
        (
            "一年就能求援一回。泵坏到哪一步，才该发那封电报？",
            "One appeal a year. How bad must a pump get before we send that wire?",
            "Ask with misgivings about using up the only call for help.",
        ),
    ),
    "l09": (  # 自动化安置
        (
            "学新手艺那几个月，街坊来问房租，我该跟他们怎么算？",
            "What do I tell neighbours about rent while they're learning another trade?",
            "A neighbour worrying about bills during retraining.",
        ),
        (
            "我爹的房证上也写着工种。工种没了，证还算数吗？",
            "Dad's permit lists his trade. Does it still count if the job disappears?",
            "Touch on a family worry without turning it into a plea.",
        ),
        (
            "河滩街有两口子都在泵房。分工时，能替他们把班错开吗？",
            "We've a couple at the pumps. Could they work different hours for the children?",
            "A practical suggestion for parents on the same crew.",
        ),
        (
            "轮着干行不行，得先看交班那会儿还有几个熟手。",
            "Before we split the hours, count the old hands left at each changeover.",
            "A shift worker thinking about the hardest part of the day.",
        ),
        (
            "送人来厂里学手艺，得有人放下手头的活儿来教。",
            "If they learn at my workshop, someone's got to put their tools down to teach.",
            "A firm reminder that teaching takes working time.",
        ),
        (
            "要借泵房的人来卸车，得先让我看看他们的新班表。",
            "Before I borrow pump hands to unload a train, I need their new rota.",
            "A stationmaster looking for a gap in a shared timetable.",
        ),
        (
            "四十多岁再捡起课本，能让我给他们另开个班吗？",
            "Some will be in their forties. Could I give them a class of their own?",
            "A teacher protecting the dignity of older beginners.",
        ),
        (
            "来诊所学护理的，能跟着同一个师傅上几回班？",
            "How many shifts could a trainee spend with the same nurse?",
            "A doctor stressing continuity in a new trade.",
        ),
        (
            "我们教会了机器自己开泵。往后这帮人，谁来教他们？",
            "We taught the pumps to start themselves. Who teaches my crew what comes next?",
            "Keep pride and worry in the same quiet breath.",
        ),
    ),
    "l10": (  # 居留分配
        (
            "西口那孩子是外婆带大的，户口却分在两本上。",
            "Her gran raised her on West Street. Their names are in separate registers.",
            "A neighbour explaining an awkward family record with tenderness.",
        ),
        (
            "一家一签。那要是儿子另立了户，老父亲跟谁走？",
            "One draw per household. If the son's registered separately, who takes his father?",
            "Slow slightly as the question becomes personal.",
        ),
        (
            "河滩街有人替病号值了一冬天班。那几笔写在谁名下？",
            "A neighbour covered for a sick man all winter. Who gets those shifts?",
            "Ask for fairness to both men, keeping your voice even.",
        ),
        (
            "我记得炉边谁替过谁。那年点名的本子可没记全。",
            "I remember who covered the furnace shifts. That year's book missed a few.",
            "A workmate cautiously admitting gaps in the records.",
        ),
        (
            "领过工钱的夜班好查。义务修车那几宿，有人记过吗？",
            "Paid shifts are easy to find. Did anyone log the nights we volunteered?",
            "A forewoman wanting unpaid work remembered.",
        ),
        (
            "车上要是只剩两个座，排头那家有三口，叫我怎么念？",
            "Two seats left, family of three next. Whose name do I call?",
            "A stationmaster picturing the moment everyone looks up.",
        ),
        (
            "寄宿的孩子，算在学校，还是跟着家里抽签？",
            "When places are drawn, do boarders go with their families or the school?",
            "A teacher asking on behalf of children away from home.",
        ),
        (
            "有个病人说话，只有他妹妹听得懂。他俩怎么排？",
            "Only his sister understands my patient's speech. Where do those two stand?",
            "A doctor offering a compelling case for keeping carers close.",
        ),
        (
            "泵房的夜班簿受过潮。工龄要核，趁字还看得见。",
            "The pump house log got damp. Check it while the ink's still legible.",
            "Give a quiet warning about fading evidence.",
        ),
    ),
    "l11": (  # 调度权限
        (
            "要是又轮到西口街停热，我得知道上一回停的是哪儿。",
            "If West Street loses heat again, I want to know who went cold last time.",
            "A neighbourhood representative tracing a pattern, calm and persistent.",
        ),
        (
            "老城有些屋子，表上还有热，屋里早就凉了。谁去看？",
            "Some old houses read warm on the dial and feel freezing. Who checks indoors?",
            "Question a reading with the confidence of lived experience.",
        ),
        (
            "河滩街报水急，要等谁点头？他夜里接电话吗？",
            "When Riverside runs short of water, who answers the phone after midnight?",
            "Ask for a real person to be reachable at night.",
        ),
        (
            "调度室看得见表针，听得见炉子里那声怪响吗？",
            "They see the gauges in dispatch. Can they hear that rattle in the boiler?",
            "A stoker doubtful that the distant desk has the whole picture.",
        ),
        (
            "泵站要是临时接走一路电，能提前给车间响个铃吗？",
            "Could we get a warning bell before the pumps take power from my workshop?",
            "A brisk request for a little warning before an interruption.",
        ),
        (
            "调度这行我干了半辈子。换了班，也得查得到谁下的令。",
            "Half my life's been in dispatch. I still need to know who gave each order.",
            "Let years of experience lend quiet authority.",
        ),
        (
            "教室借给人过夜的时候，调度室还当那儿是空的吗？",
            "If families sleep in the school, does the system still mark it empty overnight?",
            "A teacher worrying about an unrecorded change of use.",
        ),
        (
            "夜里忽然送来病人，用热的数就变了。谁能赶紧改？",
            "An overnight admission changes our heating needs. Who can update them quickly?",
            "A doctor quietly pressing for a quick response.",
        ),
        (
            "泵房要是空着，自动送上电，谁去看水上没上来？",
            "If power comes back automatically, who checks the water's actually flowing?",
            "A pump attendant distinguishing a switch from a result.",
        ),
    ),
    "l12": (  # 共同体边界
        (
            "来西口街照顾病人的亲戚，夜里睡在哪儿，也得问清。",
            "If relatives come to care for our sick, where will they sleep?",
            "Make space for an often overlooked carer in the discussion.",
        ),
        (
            "老城一间屋能住几口，隔壁邻居比外镇的登记员清楚。",
            "Our neighbours know those old rooms better than a clerk in another town.",
            "A resident proud of local knowledge, with gentle insistence.",
        ),
        (
            "我邻居天天过河照顾她娘。河两边都有名册，她填哪本？",
            "My neighbour crosses the river to care for her mother. Which town registers her?",
            "Trace a familiar daily journey with a light, questioning lilt.",
        ),
        (
            "外镇的工友来换班，带家属住进宿舍，得找谁商量？",
            "When visiting stokers bring family into the dormitory, who gets a say?",
            "Raise a delicate question about shared quarters.",
        ),
        (
            "师傅在这头修机器，家里人在那头。办个团聚得跑几趟？",
            "My fitter works here. His family lives over there. How many trips for the paperwork?",
            "A forewoman counting the journeys with impatience.",
        ),
        (
            "两边窗口要是认的证不一样，人就卡在我站台上了。",
            "What happens on my platform if the two towns accept different papers?",
            "A stationmaster picturing families stranded between two offices.",
        ),
        (
            "孩子跟着姑姑搬来，原来学校那张证明，咱们认不认？",
            "A pupil comes with her aunt. Will we accept the old school's letter?",
            "Ask gently, as though a new pupil were waiting outside.",
        ),
        (
            "外镇来的病人，谁平常替他喂饭，能写进咱们的病历吗？",
            "Can I record who usually feeds a patient coming from another town?",
            "A doctor's understated concern for everyday care.",
        ),
        (
            "哪条街添了住户，劳驾告诉泵房一声。得算上他们喝的水。",
            "When a street takes in families, tell the pump house. We'll need to count them.",
            "A direct reminder about serving every new household.",
        ),
    ),
}


def rows() -> list[dict]:
    lines = []
    for law, concerns in _CONCERNS.items():
        for index, (text, en, beat) in enumerate(concerns):
            role, voice, character = _SEATS[index]
            speaker = "woman" if voice[0] == "F" else "man"
            lines.append({
                "id": f"seat_{law}_{index}",
                "role": role,
                "text": text,
                "en": en,
                "direction": f"British {speaker}, age {voice[1:]}, in quiet conversation. {character} {beat}",
            })
    return lines


if __name__ == "__main__":
    from session import process, queue
    queue([row["take"] for row in process(rows())], "chamber")
