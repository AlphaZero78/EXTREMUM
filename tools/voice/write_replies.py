"""Spoken English for the replies actually filed in the Huifeng town record.

The Chinese lookup text is verbatim from data/replies.gd. Consult the reply
stored by sim/story.gd at the original decision, including the recorded speaker.
A letter from the next town shares the same answer as a letter from a relative.
Two subtitles contain {household}. Their audio deliberately speaks of the family
without inventing a name. The visible name still comes from the saved reply.
"""

# Performance age, not age at the start of the campaign. A replacement signs
# under the post's name. The same words work even after the first holder leaves.
CAST = {
    "钟远航": "M56",
    "杜平": "M40",
    "葛进": "M41",
    "北站检票员": "F36",
    "蒋芷": "F50",
    "公议厅记录员": "M32",
    "许秋": "F40",
    "泵房夜班": "M36",
    "渡口诊所": "F47",
    "白河站长": "M52",
    "值班话务员": "F34",
    "末班车司机": "M49",
    "站务室": "F42",
    "接待处播音员": "F43",
    "测绘员": "M33",
    "勘测队员": "F31",
    "储库值班员": "M51",
    "马卫东": "M38",
    "接待站收发员": "F29",
    "夜校教员": "F46",
    "北站复核员": "F36",
    "北山代表": "F46",
    "桥头老钳工": "M61",
    "试验井学徒": "F20",
    "北站装卸工": "M34",
    "费宁": "M52",
    "仓库保管员": "F45",
    "返乡登记员": "F34",
    "工务试验所总工": "M57",
    "西口煤场班长": "M49",
    "谷内列车车长": "F45",
    "接待站话务员": "F33",
    "郝青松": "M38",
    "孟少琴": "F55",
    "旧大学考察队": "M31",
    "灰岭站务员": "F33",
    "南坡农人": "F44",
    "田端": "F39",
    "泵房老师傅": "M64",
    "河滩泵房夜班": "M57",
    "第七城水务室": "F36",
    "白河诊所": "F47",
    "厂门口值班员": "M52",
    "迁居窗口": "F37",
    "北站登记员": "F31",
    "镇里会计": "M49",
    "北站播音员": "F42",
    "听证主持人": "M54",
    "粮仓保管员": "M55",
    "分院导师": "F39",
    "窗口前的住户": "F58",
    "联络站抄报员": "F32",
    "仓库值班员": "M44",
    "等回话的街坊": "F49",
    "交班室": "M42",
    "考察队报务员": "M31",
    "峡谷转播台": "F37",
    "北溪村医": "M54",
    "南坡值班员": "F41",
    "南坡教员": "F48",
    "林岚": "F9",
    "站务员": "M35",
    "北站值班员": "F37",
    "楚新林": "M40",
    "西口街代表": "F50",
    "老城街代表": "M40",
    "河滩街代表": "M38",
    "当班司炉工": "M41",
    "机修厂值班员": "F39",
    "北站站务长": "M56",
    "值班医生": "M52",
    "当班泵工": "M38",
    "邵璧": "F37",
    "江海川": "M44",
    "李珺": "F39",
    "方映雪": "F37",
    "徐行舟": "M44",
    "邹文嘉": "F39",
}

# Each choice in ANSWERS has a subtitle, spoken line and acting beat.
_ANSWERS = (
    ("arrival", "钟远航", (
        (
            "那我去跟司机说，第三天夜里，一过桥就找咱们的灯。",
            "I'll tell the driver. Third night, clear the bridge, look for our light.",
            "Give a colleague the message to pass on, counting the beats with quiet hope.",
        ),
        (
            "成。让他们过站别停车。站里还有点旧零件，我叫人给你送来。",
            "Right. I'll tell them to run straight through. We've a few old spares here. I'll send them round.",
            "Swallow the disappointment, then quietly offer what you can spare.",
        ),
    )),
    ("home", "杜平", (
        (
            "葛进，今晚尽管睡。谁换班也用不着给人腾床了。",
            "Ge Jin, sleep as long as you like tonight. Nobody needs your bed at shift change.",
            "Reassure an exhausted man, a small smile around the word sleep.",
        ),
        (
            "林梅，签在这儿。小岚也要签？那叔叔给你另起一行。",
            "Sign here, Lin Mei. You too, Lan? Well, let's give you a line of your own.",
            "Begin as a careful clerk, then bend down and let the child in on the ceremony.",
        ),
        (
            "这张证先管一季。等春天再来，拿着这张纸就认得。",
            "One season for now. Come spring, bring this slip along. We'll know it's you.",
            "Offer modest reassurance, stressing that the paper matters.",
        ),
    )),
    ("autumn", "葛进", (
        (
            "料到了就叫我。铺管得另派一班人，别忘了。",
            "Give me a shout when the stuff arrives. Mind, you'll need another gang to lay the pipe.",
            "Call back over your shoulder, brisk and helpful.",
        ),
        (
            "我去把靠窗那排桌子挪开，省得娃娃们睡在风口。",
            "I'll shift those desks away from the windows. Can't have the little ones sleeping in a draught.",
            "Sound gruff but tender, softening as you think of the children.",
        ),
    )),
    ("closure", "北站检票员", (
        (
            "我念慢一点。听见自己名字的，先别走，三天后在这里见。",
            "I'll read slowly. If you hear your name, stay a moment. Meet me here in three days.",
            "Project to a hushed waiting room, giving each instruction space.",
        ),
        (
            "有床了？那我先把抱孩子的几家叫进来。",
            "We've got beds? Right, I'll bring in the ones with babes in arms first.",
            "A startled lift of relief, then quick practical kindness.",
        ),
        (
            "那这块牌子我先摘下来。有人再问，咱们最迟三十天给信。",
            "I'll take the board down. If anyone asks, we'll have word within thirty days.",
            "Steady your voice, conscious that others can hear the deadline.",
        ),
    )),
    ("witness", "蒋芷", (
        (
            "我去领钥匙。先把课本都收好，开学还要用。",
            "I'll fetch the key. Put the schoolbooks somewhere safe. They'll need them when term starts.",
            "Organise a busy room firmly, with affection for the children.",
        ),
        (
            "好，我挨户去敲门。西口街这边我先带头。",
            "Right, I'll go door to door. I'll take West Street myself.",
            "Volunteer at once, a strong neighbourly voice at conversation level.",
        ),
        (
            "三十天。我把日子写在寄存票背面，劳驾您也记着。",
            "Thirty days. I'm writing it on the back of my luggage ticket. Mind you remember too.",
            "Stay scrupulously polite, but make the final reminder pointed.",
        ),
    )),
    ("assembly", "公议厅记录员", (
        (
            "学校那边先谈。谁有大学的旧地图？拿一张来摊开。",
            "The school first, then. Anyone got an old plan of the university? Spread it out here.",
            "Direct a crowded table with a quick, clear voice.",
        ),
        (
            "给山外几位添椅子。第七城的电话也接到这里来。",
            "More chairs for our guests from over the pass. Put City Seven through to this room.",
            "Call across the chamber with brisk, welcoming authority.",
        ),
        (
            "听见了，留一份给守山口的人。别的两封我也给您收好。",
            "Right. One copy for the people at the pass. I'll keep the other two letters safe.",
            "Speak confidentially, with care over the two letters.",
        ),
    )),
    ("audit", "许秋", (
        (
            "我从自己这栋楼问起。谁愿意给，给多久，一户一户地记。",
            "I'll start in my own block. Door by door, I'll ask who's willing to give up water, and for how long.",
            "Make a quiet personal commitment, taking time over consent.",
        ),
        (
            "把工程师的名字捎给我。我去门口接，图纸可以带进来。",
            "Send me the engineer's name. I'll meet them at the gate. They can bring the plans in.",
            "Lower your voice as you offer the practical way through.",
        ),
    )),
    ("pumps", "泵房夜班", (
        (
            "头一班谁愿意去？给我留个学机修的位置。",
            "Who's going in the first lot? Put me down to learn repairs.",
            "Ask your mates, then surprise yourself by volunteering.",
        ),
        (
            "我排夜班吧。我家小的爱哭，正好让他妈白天补个觉。",
            "I'll take nights. Our little one cries a fair bit. His mum could catch up on sleep in the day.",
            "Offer gently, with the tired half-laugh of a new father.",
        ),
        (
            "那我把家里的旧证也拿来。我们在这条街住了快十年。",
            "I'll bring our old permit, then. We've been on this street nearly ten years.",
            "Sound weary and quietly proud of how long you have lived here.",
        ),
    )),
    ("water_turn", "许秋", (
        (
            "两年后，这张票我会带来。到时候咱们还坐这张桌子。",
            "Two years from now, I'll bring this ticket back. Let's sit at this very table.",
            "Be deliberate and personal, with soft emphasis on this very table.",
        ),
        (
            "我去叫人刻个章，就刻‘随时可退’。",
            "I'll have a stamp made. Just three words. Withdraw any time.",
            "Sound decisive, pausing very briefly before the promise.",
        ),
    )),
    ("river", "渡口诊所", (
        (
            "五天？好，我把木工叫回来等车。那四张床总算能空出来了。",
            "Five days? Right. I'll get the carpenters back for the train. We can finally free those four beds.",
            "Repeat the date down a poor line, then let relief catch up with you.",
        ),
        (
            "十六人。我亲自送到站，孩子们的包我来提。",
            "Sixteen of them. I'll see them to the station myself. I can carry the children's bags.",
            "Count carefully, then turn the offer of help tender.",
        ),
        (
            "知道了。我们去码头看看，那里还有两条旧船。",
            "I see. We'll try the landing stage. There are still two old boats down there.",
            "Take a moment to absorb the refusal, then search for an alternative.",
        ),
    )),
    ("river_reply", "白河站长", (
        (
            "我把这间屋的钥匙寄一把给你。谁先到班，谁开门。",
            "I'll send you a key to the room. Whoever's on first can open up.",
            "Offer a key with easy trust, as though to a longstanding colleague.",
        ),
        (
            "货单得多抄一份。你们的车下回不用在外头等了。",
            "One extra copy of the manifest, then. Your next train can come straight in.",
            "Sound pleasantly matter-of-fact about ending the wait.",
        ),
    )),
    ("review", "许秋", (
        (
            "四十七天。这一回我会把日期写到水票正面。",
            "Forty-seven days. This time the date goes on the front of the water ticket.",
            "State the exact wait with a trace of reproach.",
        ),
        (
            "我来解释，您把补偿一户一户写清楚。",
            "I'll explain it to them. You put down what each household gets in compensation.",
            "Calm but insistent, holding a colleague to a difficult promise.",
        ),
        (
            "好。下回开会，把刚才那位母亲的椅子给我留下。",
            "All right. Next meeting, save me the chair that mother was sitting in.",
            "Let a remembered face slow the last few words.",
        ),
    )),
    ("seven", "值班话务员", (
        (
            "我把电话搬到床边了。每到夜班，先接您这儿。",
            "I've moved the phone beside my bed. On nights, your call goes through first.",
            "Speak close to the receiver, tired but utterly dependable.",
        ),
        (
            "您睡一会儿。哪条街有事，我就接进来。",
            "Try to get some sleep. If any street needs you, I'll put them through.",
            "Gently coax a worried colleague to rest.",
        ),
    )),
    ("last", "末班车司机", (
        (
            "把罐子接稳。听到第二声汽笛，站台上就别再留人了。",
            "Make those tanks fast. Second whistle, I want that platform clear.",
            "Call down the length of a platform with hard, clean consonants.",
        ),
        (
            "回来的车装粮和煤。替我留一碗热汤，别放葱。",
            "Grain and coal on the way back. Save me a bowl of hot soup, would you? No onions.",
            "Rattle off the load, then slip in a familiar, dry request.",
        ),
        (
            "有座的都坐稳了。车过了桥，站台就看不见了。",
            "Everyone with a seat, settle in. Once we're over the bridge, you won't see the platform again.",
            "Carry above a carriage murmur, softening as you give them time to look back.",
        ),
        (
            "好。我还以为今年又得在车上吃这顿饭呢。",
            "Good. Thought I'd be eating this meal on the train again this year.",
            "An unguarded exhale, then a private little smile.",
        ),
    )),
    ("spring", "站务室", (
        (
            "我从山外带回了回信。来，咱们照着旧名册，一家一家地找。",
            "I've brought replies from over the pass. Come on, let's find them in the old register, family by family.",
            "Sound glad to be home and patient enough to find every family.",
        ),
    )),
    ("withdraw", "许秋", (
        (
            "我去库房拿钥匙。那台老机器上回开，还是接头一批人的时候。",
            "I'll fetch the keys from stores. Last time we ran that old thing was when the first families arrived.",
            "Speak with practical urgency, then fall briefly into a memory.",
        ),
        (
            "这次我把两张单子分开贴。领回原来那份的人，不欠后来签字的人什么。",
            "Two separate lists this time. Anyone taking their share back owes the new volunteers nothing.",
            "Make the distinction calmly, stressing that nobody owes a debt.",
        ),
        (
            "我把姓名和原来的号都留着。等再有水了，就从这行接着念。",
            "I'll keep every name and number. When there's water again, we'll pick up right here.",
            "A careful, quiet pledge to people who have waited a long time.",
        ),
    )),
    ("gate_notice", "接待处播音员", (
        (
            "给我两分钟。话筒外头站的头一家，我认得。让我先过去跟他们说。",
            "Give me two minutes. I know the first family out there. Let me tell them face to face.",
            "Step away from the microphone and ask in a low, vulnerable voice.",
        ),
        (
            "那我把录音带退出来。今天这段，请签过字的街坊自己念吧。",
            "I'll take the tape out. Let's have the neighbours who signed read it themselves today.",
            "Give up the microphone willingly, with a small lift of warmth.",
        ),
        (
            "三十天。那张告示留个空，好让水厂的人填上通水的日子。",
            "Thirty days. Leave a space on the notice for the waterworks to put in the date the taps come on.",
            "Make the deadline distinct, then speak like a colleague at the desk.",
        ),
    )),
    ("seam", "测绘员", (
        (
            "我得跟灰岭那两位说一声，来时把他们那本旧图也带着。接缝就在这儿。",
            "I'll tell those two at Grey Ridge to bring their old maps. Here's where the sheets join.",
            "Think aloud, then point to a discovery with quick excitement.",
        ),
        (
            "好。先把纸上这截擦干净。等工单来了，量出多少画多少。",
            "Right, rub this bit out. Once we've got the work order, we'll draw just what we've measured.",
            "Insist quietly on getting the survey right.",
        ),
    )),
    ("undercity", "勘测队员", (
        (
            "水厂的人说，他们能认出当年铺管子的笔迹。原图我裹两层再送。",
            "The waterworks know the pipe fitters' handwriting. I'll wrap the original twice before I send it.",
            "Share a surprising detail, then reassure the keeper of the original.",
        ),
        (
            "那我在描图纸上给水厂抄一份。您帮我把灯扶稳些。",
            "I'll trace a copy for the waterworks. Hold that lamp steady for me, would you?",
            "Speak softly without looking up from fine work.",
        ),
    )),
    ("autumn_depot", "储库值班员", (
        (
            "那我把开罐的钥匙交给封山那天值班的人。瞧，今天的日期我也写下了。",
            "Whoever's on when the pass closes gets the key to the tanks. Look, I've put today's date down too.",
            "Show a colleague the dated entry, measured and exact.",
        ),
        (
            "这七道红圈留着。万一先出了岔子，哪天动的罐子我也记在旁边。",
            "Leave those seven red circles. If anything goes wrong sooner, I'll mark when we opened the tanks beside them.",
            "Patiently explain the margin of a shift log, with apprehension underneath.",
        ),
        (
            "零下七度。那我今晚得把第二床被子搬到值班室。",
            "Seven below. I'd best take a second blanket to the duty room tonight, then.",
            "Let the temperature sink in, then make a dry joke at your own expense.",
        ),
    )),
    ("basin", "马卫东", (
        (
            "厂里那口旧炉子吃烟。我先过去把烟囱通一通，孩子等会儿再来。",
            "That old stove at the works smokes. Let me clear the chimney before the children come in.",
            "Keep the children back with a clear, protective voice.",
        ),
        (
            "我带几个人去搬桌子。黑板上还留着题，谁也别擦。",
            "I'll get a few lads to shift the desks. Leave those sums on the board, mind.",
            "Call to nearby helpers, gently protective of the interrupted lesson.",
        ),
        (
            "到白河借几间屋就好。等墙上这条印子干了，我们就回来。",
            "A few rooms at White River will do. We'll be back as soon as that mark on the wall dries.",
            "Speak evenly, trying to believe the move will be brief.",
        ),
    )),
    ("relay", "接待站收发员", (
        (
            "我把两把椅子都搬到窗前。那两位要是碰上，准有说不完的话。",
            "I'll put both chairs by the window. If those two ever meet, they'll be talking for hours.",
            "Share a soft, affectionate smile with a colleague.",
        ),
        (
            "请您在回信里写清楚，要查自家的水票，得本人来。我怕他们白跑。",
            "Please say in your letter they must check their own water tickets in person. I'd hate them to waste a journey.",
            "Sound anxious to spare someone a long trip, quiet and courteous.",
        ),
    )),
    ("teacher_travel", "夜校教员", (
        (
            "我把批过的作业留两本。遇见看不明白的地方，先翻翻我的红笔。",
            "I'll leave two marked exercise books. If you get stuck, look for my red ink.",
            "Offer a pupil one last gentle piece of advice.",
        ),
        (
            "讲义一共七册。让灰岭从第三册教起，前头两本他们早就会了。",
            "Seven volumes. Tell Grey Ridge to start at the third. They know the first two backwards.",
            "Sound proud of the pupils, a smile on the last phrase.",
        ),
    )),
    ("queue", "北站复核员", (
        (
            "我去找那两户人家。还得去见刚领到票的那几位。这一趟谁也替不了我。",
            "I'll find those two families. Then the ones who've just got their tickets. I have to do this myself.",
            "Brace yourself for two very different conversations, dropping to a murmur at the end.",
        ),
        (
            "那我把旧考勤簿摊在窗口。这回谁来问，都能亲眼看见那两行。",
            "I'll leave the old time book open at the window. Anyone who asks can see those two entries for themselves.",
            "Confidently offer proof, emphasising the two overlooked entries.",
        ),
    )),
    ("summit_debt", "北山代表", (
        (
            "八十。麻烦在这张纸上也写一次，我带回去贴在站口。",
            "Eighty. Would you write it here as well? I'll put it up at the station back home.",
            "Try the number out loud, insist on written proof without raising your voice.",
        ),
        (
            "那今天的印泥就先收了。下次来之前，我得再挨家问一遍。",
            "Put the ink pad away, then. I'll have to knock on every door again before I come back.",
            "Hold back annoyance, letting out a tired breath at the scale of the task.",
        ),
    )),
    ("bridge", "桥头老钳工", (
        (
            "我去把第一块板铺上。叫我儿子来，他还没在桥底下看过火车。",
            "I'll lay the first plank. Fetch my boy. He's never seen a train from underneath the bridge.",
            "Call out with a father's sudden, boyish excitement.",
        ),
        (
            "那我帮他们把梁捆牢。趁水还没上来，咱们先把桥墩再摸一遍。",
            "I'll help lash those beams down. Let's check the piers once more before the water rises.",
            "Sound practical but reluctant to leave the bridge.",
        ),
    )),
    ("geotrial", "试验井学徒", (
        (
            "两块表都要抄，是吧？旧炉房的本子我去拿。",
            "Both gauges, yes? I'll fetch the old boiler house log.",
            "Check with your teacher, quick with first-day nerves.",
        ),
        (
            "我能跟着去一趟西口街吗？想摸摸最远那家的管子。",
            "Could I come along to West Street? I want to feel the pipe in the very last house.",
            "Ask shyly, letting genuine curiosity win out.",
        ),
        (
            "我把头一页重抄吧。我的手一直抖，有三个数快认不出来了。",
            "Let me copy that page again. My hand was shaking so much I can barely read three of the figures.",
            "Admit the mistake softly, trying to steady yourself.",
        ),
    )),
    ("storage", "北站装卸工", (
        (
            "行，添一台。两头接管的活儿我都干过，哪边缺人叫我。",
            "Another one, right. I've done the pipework at both ends. Give me a shout wherever you're short.",
            "Volunteer in a strong, easy voice over a loading bay.",
        ),
        (
            "这只先留下。腾地方的时候，别把那半个太阳蹭掉了。",
            "Keep this one here. Mind you don't rub that half a sun off when you move it.",
            "Give a quick instruction, then show unexpected fondness for the painted mark.",
        ),
        (
            "给白河和南坡捎句话。要是罐子到了还热，劳烦拍个电报回来。",
            "Tell White River and South Slope, if the tanks are still hot on arrival, please wire us.",
            "Relay a request with excitement just under the surface.",
        ),
    )),
    ("clinic", "费宁", (
        (
            "她还不知道呢。等她下班来，我把当年那张脚印也找给她瞧瞧。",
            "She doesn't know yet. When she comes off shift, I'll show her that tiny footprint I took.",
            "Let an old doctor smile at a memory, almost whispering the last words.",
        ),
        (
            "行，那我先替她留件白褂。什么时候排上照护班，来诊所找我。",
            "I'll keep a white coat for her. Tell her to come and see me when she's on the nursing rota.",
            "Keep a young woman's hopes alive, softly but firmly.",
        ),
    )),
    ("ink", "仓库保管员", (
        (
            "给他们留支笔吧。认得街坊的人签了字，我发起粮来心里也有底。",
            "Leave them a pen. I'd feel easier handing out grain with a signature from someone who knows the neighbours.",
            "Ask calmly for something small that carries real weight.",
        ),
        (
            "我把单子按季装订。谁来领补偿，都能翻到当初那一页。",
            "I'll bind the slips by season. Anyone claiming compensation can turn straight to the original.",
            "Offer a practical safeguard, speaking slowly and clearly.",
        ),
    )),
    ("returners", "返乡登记员", (
        (
            "榆树巷六号，我记下了。新住处另写一栏，老门牌给他们留着。",
            "Six Elm Lane. Got it. I'll give the new address its own column. They can keep the old number.",
            "Repeat the address carefully, understanding what it means to its owner.",
        ),
        (
            "我去把各地的保管员叫来。哪一家先拿到被褥，就在名字旁边打个钩。",
            "I'll fetch the storekeepers. As each family gets its bedding, tick the name off.",
            "Organise a busy counter without losing patience.",
        ),
    )),
    ("remains", "工务试验所总工", (
        (
            "钥匙放在这里。夜里走得最晚的那个，记得替我关窗。",
            "Here's the key. Last one out tonight, shut the window for me, will you?",
            "Make an ordinary request as if reluctant to say goodbye.",
        ),
        (
            "山外的同行来时，叫他们在图纸下面也签个名。将来查得着。",
            "When the engineers from over the pass come, have them sign the drawings too. For the record.",
            "Insist with quiet respect that visiting colleagues get their due.",
        ),
    )),
    ("whiteout", "西口煤场班长", (
        (
            "收到。等风小一点，我叫人把路牌再往上接一截。",
            "Understood. Soon as the wind drops, I'll have them raise the sign another foot.",
            "Speak firmly into a poor line, winded from the cold.",
        ),
        (
            "我去摇铃。两班合在一起，今晚值班室的长凳子倒是够用了。",
            "I'll ring the bell. Both shifts together, and enough bench space for once.",
            "Use a thin, wry smile to cover your unease.",
        ),
    )),
    ("nighttrain", "谷内列车车长", (
        (
            "行，车先停在这里。道岔一通，我再拉一声汽笛。",
            "We'll hold here, then. Once the points are clear, I'll sound the whistle again.",
            "Call down the platform with measured authority.",
        ),
        (
            "侧线能卸。我把门开在背风那面，大伙儿少吃两口雪。",
            "We can unload in the siding. I'll open up on the sheltered side. Less snow for us to swallow.",
            "Give a confident instruction, ending with a dry railway joke.",
        ),
    )),
    ("shelter_appeal", "接待站话务员", (
        (
            "您念吧。慢一点，碰到两个一样的号，我就敲两下话筒。",
            "Read them slowly, please. If a number comes up twice, I'll tap the microphone twice.",
            "Speak close to a receiver, exact and patient despite the queue.",
        ),
        (
            "我把电话拉到窗口去。那家人一直在门口等，他们自己来问。",
            "I'll take the phone over to the window. That family's been waiting outside. Let them ask you themselves.",
            "Show quiet determination to let a family be heard.",
        ),
    )),
    ("freeze", "郝青松", (
        (
            "好，我去领栅条。让老余把那把锤子给我，今天他先烤烤袖子。",
            "Right, I'll fetch the bars. Tell old Yu to pass me his hammer. Let him dry his sleeves by the stove.",
            "Call to your workmates, brisk at first, with gruff care for a friend.",
        ),
        (
            "知道了。叫人往背风坡去，那边的雪干净些。",
            "Understood. Send them to the sheltered slope. The snow's cleaner there.",
            "Pass on a practical instruction in a calm, carrying voice.",
        ),
    )),
    ("teacher", "孟少琴", (
        (
            "那我去写信。很久没在请老师来的信里写过，孩子也一起带来吧。",
            "I'll write. It's been years since I could tell a teacher, bring the children too.",
            "Hold a small pause before the invitation, almost overcome with relief.",
        ),
        (
            "这三双鞋就随讲义一起捎过去吧。孩子长得快，明年准穿不上了。",
            "Send these three pairs of shoes with the lesson notes. Children grow so fast. They'll be too small next year.",
            "Speak fondly and plainly, setting out shoes as you count them.",
        ),
        (
            "我明白。病人的床先安顿好。孩子们的事，我再找几位家长商量。",
            "I understand. Find beds for the patients first. I'll speak to some of the parents about the children.",
            "Accept a painful decision quietly, then gather yourself to help.",
        ),
    )),
    ("academy", "旧大学考察队", (
        (
            "我去跟车长说。仪器占一头，老师坐另一头。实验记录就让他自己抱着吧。",
            "I'll tell the guard. Equipment at one end, teachers at the other. Let the professor keep those notebooks on his lap.",
            "Sketch out the arrangements quickly, amused by the professor's devotion.",
        ),
        (
            "北山那间教室有黑板。我先把课表抄一份，连夜送过去。",
            "There's a blackboard at North Hill. I'll copy the timetable and get it there tonight.",
            "A quick, eager offer over a field telephone.",
        ),
        (
            "那我给每只箱子写上号码。下回再来，别让咱们认不出来。",
            "I'll number every crate, then. I'd like to know what's ours when we come back.",
            "Sound practical, with a touch of anxiety about returning.",
        ),
    )),
    ("cargo", "灰岭站务员", (
        (
            "我去拨道岔。孩子们还得在这儿等一阵，电话先留给他们。",
            "I'll change the points. The children have a while to wait. Let them have the phone.",
            "Project a quick order, then soften for the children.",
        ),
        (
            "请食堂的师傅在卸货口接一下。车停得短，麻袋直接往下递。",
            "Get the cook to meet us at the goods platform. It's a short stop. Pass the sacks straight down.",
            "Call out a brisk plan for a very short stop.",
        ),
        (
            "第十二个也上去了。刚才打电话那个，一步就跨了两个台阶。",
            "That's all twelve aboard. The one who was on the phone took the steps two at a time.",
            "Count the last one on, ending with a relieved, affectionate smile.",
        ),
    )),
    ("harvest", "南坡农人", (
        (
            "我去报信。地刚化冻，锄头一下去，翻起来的土还有热气。",
            "I'll tell the others. The ground's only just thawed. Turn it with a hoe and it steams.",
            "Share the wonder of warm earth in a quiet, slightly breathless voice.",
        ),
        (
            "侧线要从麦地头上过。那一小块我先空着，让测量的人来。",
            "The siding crosses the end of the wheat field. I'll leave that bit clear for the surveyors.",
            "Work through the route aloud with the certainty of someone who knows every inch.",
        ),
        (
            "屋顶补好了就有地方放种子。那些袋子在家里堆得快碰着灯了。",
            "Once the roof's mended, we'll have somewhere for the seed. At home the sacks nearly touch the lamp.",
            "Sound relieved, with a little laugh at how high the sacks have piled.",
        ),
    )),
    ("table", "北山代表", (
        (
            "那这张小凳我就放这儿了。下趟来，年轻人也能找着北山的座儿。",
            "I'll leave this little stool here. Next time, even the young ones will know where North Hill sits.",
            "Settle into the room with understated pride.",
        ),
        (
            "出力也算，是吧？那我把今年帮大伙儿修桥的工班簿带来。",
            "Work counts too, does it? I'll bring the time book from the bridge repairs this year.",
            "Check the rule with a sharp lift, then make your case.",
        ),
        (
            "给我点工夫。乡亲们按了手印的那张，还压在箱底。",
            "Give me a moment. The one with everyone's thumbprints is right at the bottom of my case.",
            "Speak with effort as you search for an important document.",
        ),
    )),
    ("contracts", "田端", (
        (
            "把夜里食堂的钥匙给我。让小伙子们吃点热的再开机。",
            "Give me the canteen key for tonight. Let the lads get something hot inside them before we start up.",
            "A firm request from a forewoman who looks after her crew.",
        ),
        (
            "我给白河装车。河滩街那边我自己去说，厂子就在他们家门口。",
            "I'll load up for White River. I'll tell Riverside myself. The factory's on their doorstep.",
            "Accept a difficult conversation with level, restrained resolve.",
        ),
        (
            "那就先抬到河滩街。白河这张提货单别撕，我还欠他们一批。",
            "Riverside first, then. Keep White River's collection note. I still owe them a batch.",
            "Give a quick instruction, then slow down on the debt.",
        ),
    )),
    ("retire", "泵房老师傅", (
        (
            "我去问那孩子愿不愿意接。津贴您跟他谈，我教他听水泵的动静。",
            "I'll ask the lad if he'll take over. You talk money. I'll teach him what to listen for in a pump.",
            "Speak fondly about passing on a lifetime's skill, with a dry aside about pay.",
        ),
        (
            "两个冬天。您先替我量量这袖子，我给闺女回封信。",
            "Two winters. Take my sleeve measurement, would you? I've a letter to write to my daughter.",
            "Weigh the time carefully, then ask quietly for a small favour.",
        ),
        (
            "行，四个岗位都写上。总有人比我先找到接班的。",
            "Right. Put all four jobs down. Someone's bound to find a replacement before I do.",
            "Let an old hand laugh gently at his own predicament.",
        ),
    )),
    ("aging", "河滩泵房夜班", (
        (
            "新衬套我拿着呢。换上以后，您再来听一遍。",
            "Got the new bush here. Come and listen again once it's in.",
            "Speak proudly and quietly, already imagining the repaired sound.",
        ),
        (
            "徒弟，凑近点。听着。换好以后，这声儿就没了。",
            "Come closer, lad. Listen. Once we've changed it, you won't hear that noise again.",
            "Lower your voice to invite the apprentice to listen, leaving a beat after listen.",
        ),
    )),
    ("no_transfer", "许秋", (
        (
            "把图纸带过来吧。我去借大一点的屋子，这一回让大家都坐得下。",
            "Bring the plans over. I'll borrow a bigger room. Everyone gets a seat this time.",
            "Make the invitation warmly, with a rueful memory of the last meeting.",
        ),
        (
            "那床褥子我先收起来。明年开春，还在老地方找我。",
            "I'll put the bedding away. Come and find me in spring. Same place as always.",
            "Hold back your disappointment and end on a small assurance.",
        ),
    )),
    ("steady", "第七城水务室", (
        (
            "我把老水票留在簿子里。过几年，有人问起那一格是怎么来的，好给他看。",
            "I'll keep the old water ticket in the ledger. Years from now, someone will ask how we got that extra square.",
            "Handle a treasured scrap of paper with quiet pride.",
        ),
        (
            "先去看最早住进来的那排房吧。门槛都磨平了。",
            "Let's visit the first row of houses they moved into. The doorsteps are worn quite flat.",
            "Speak softly, picturing the years of footsteps.",
        ),
    )),
    ("aid", "白河诊所", (
        (
            "好。我叫他们把炉灰清了。等车一到，先给靠窗那几张床烧暖。",
            "I'll have the ashes cleared. When the train comes, we'll warm the beds by the window first.",
            "Give a brisk reply, relieved for your patients.",
        ),
        (
            "我去站台接人。旧接头还留着，拿在手里一比就知道。",
            "I'll meet them on the platform. I've kept the old coupling. One look side by side and we'll know.",
            "Sound eager to get a stalled repair moving.",
        ),
        (
            "知道了。您也保重。电话先借我一会儿，我再问问别的镇。",
            "I see. Look after yourselves too. Let me keep the phone a minute. I'll try the other towns.",
            "Acknowledge a refusal graciously, then gather the strength for another call.",
        ),
    )),
    ("armistice", "厂门口值班员", (
        (
            "我认公议厅的章。另一张先收到门房，别让人白跑第二趟。",
            "I know the council seal. Leave the other list at the gatehouse. Save them a second trip.",
            "Make the decision quietly, easing a tense queue.",
        ),
        (
            "那就按临时单子发。开门以前，劳驾再把今天的日子写上。",
            "We'll issue supplies against the temporary list. Put today's date on it before I open up, please.",
            "Speak with a doorkeeper's polite, immovable authority.",
        ),
        (
            "我去多搬几把椅子。清单铺在桌上，一张一张核。",
            "I'll fetch some more chairs. Lay the lists out on the table. We'll check them one at a time.",
            "Slow the room down, gently and deliberately.",
        ),
    )),
    ("timetable", "钟远航", (
        (
            "那我把设备的尺寸记在末页。装车那天，别让人临时再拆一回门。",
            "I'll put the measurements on the last page. Let's not take another door off its hinges on loading day.",
            "A seasoned stationmaster recalling a previous mishap with a dry chuckle.",
        ),
        (
            "座椅还在库房，我去数。谁家的孩子小，给他们留靠里的一排。",
            "I'll count the seats in stores. Keep an inside row for families with little ones.",
            "Sound practical, with a soft spot for the smallest passengers.",
        ),
        (
            "好。空车厢也编个号。夜里有事，抬担架的人一眼就能认出来。",
            "Number the empty carriage too. At night the stretcher bearers need to spot it straight away.",
            "Speak clearly, with the firm care of an old railway hand.",
        ),
    )),
    ("drawing", "迁居窗口", (
        (
            "交班的人把泵房的钥匙送回来了。您听，这趟车开了。",
            "The pump house keys are back. Listen. There goes the train.",
            "Quietly mark a departure, pausing to listen before the last phrase.",
        ),
        (
            "我去泵房门口等。愿意留下的自己来说，别叫班长替他们开口。",
            "I'll wait outside the pump house. Anyone who wants to stay can tell me themselves. No foreman speaking for them.",
            "Protect the workers' choice with a steady, direct voice.",
        ),
        (
            "那我把名单夹在抽屉里。这趟先不发车。",
            "I'll put the list in my drawer. This train's staying put for now.",
            "Accept the delay in a low, resigned voice.",
        ),
    )),
    ("stay", "北站登记员", (
        (
            "徐……后头还空两格。等他把老伴接来，名字请她自己写。",
            "Xu... Two spaces left. When he brings his wife, let her write her own name.",
            "Sound out a name while writing, then speak tenderly of an elderly couple.",
        ),
        (
            "那我多抄一份。往北山和白河各寄一封，看看哪边先有回信。",
            "I'll make another copy. One to North Hill, one to White River. Let's see who writes back first.",
            "Talk through the addresses, allowing a little hope at the end.",
        ),
    )),
    ("prepare", "镇里会计", (
        (
            "等等，车次牌还没取完。我这就把采购员叫回来。",
            "Hang on, there are still train markers on the board. I'll get the buyer back here.",
            "Interrupt sharply as you spot an unfinished account.",
        ),
        (
            "孟老师要的那盒粉笔，也替她写在这一笔里吧。",
            "Put that box of chalk for the teacher on this entry too, would you?",
            "Slip in a small personal favour as the accounts are closing.",
        ),
        (
            "好，那账本我就不合上了。您想好了再来。",
            "Right, I'll leave the ledger open. Come back when you've made up your mind.",
            "Give the listener time to decide, patient and unhurried.",
        ),
    )),
    ("pole", "北站播音员", (
        (
            "我把各街领用的次序再念一遍。窗外风大，怕有人没听清。",
            "I'll read out the collection order by street again. With that wind, some people may have missed it.",
            "A clear radio voice, slightly raised against the gale, worried about distant listeners.",
        ),
        (
            "我先念诊所的位置。夜班结束，给我也排个照护班吧。",
            "I'll give the clinic address first. When I finish nights, put me on the care rota too.",
            "Begin in a trained broadcast voice, then make a personal offer softly.",
        ),
    )),
    ("hearing", "听证主持人", (
        (
            "我在仓门口等您。领到东西的人会来，没领到的，我也请他们来。",
            "I'll meet you outside the stores. Those who got supplies will be there. I've invited those who went without, too.",
            "Be courteous but hold firm, stressing the people left out.",
        ),
        (
            "哪间屋子先修，写在这儿。到听证那天，我们一户一户去看。",
            "Write down which house you'll mend first. On the day of the hearing, we'll visit every one.",
            "Give a measured instruction, making the promise of scrutiny clear.",
        ),
        (
            "十四天。到时候这扇门还开着，您得回来见见签字的人。",
            "Fourteen days. This door will be open. Come back and face the people who signed.",
            "Address the mayor directly, calm and unflinching.",
        ),
    )),
    ("million", "粮仓保管员", (
        (
            "行。给我把剪子吧。这道封条是秋天我亲手贴上的。",
            "Right. Pass me the scissors. I put that seal on myself last autumn.",
            "Reach a painful decision, going quiet on the memory of sealing the grain.",
        ),
        (
            "那我去告诉磨坊今晚先别开机。钥匙我还放在老地方。",
            "I'll tell the mill to hold off tonight. The key stays in the usual place.",
            "Sound subdued, conscious that hungry people are waiting.",
        ),
    )),
    ("mentor", "分院导师", (
        (
            "劳驾把这页也带给接班的人。我最常写错的那个符号，已经圈好了。",
            "Give this page to whoever takes over, please. I've circled the symbol I keep getting wrong.",
            "Make a modest joke to soften the pain of leaving your students.",
        ),
        (
            "那我先把这个学期教完。接站那天，课往后挪半个钟头行吗？",
            "I'll finish the term, then. Could we start half an hour later the day I meet the train?",
            "Ask a small personal favour with shy, barely contained excitement.",
        ),
        (
            "最后这一栏，就让头一个接手的人签吧。我在下面写个见证。",
            "Let the first person to take over sign that last box. I'll sign underneath as witness.",
            "Give the new teacher the honour quietly and with pride.",
        ),
    )),
    ("joint", "许秋", (
        (
            "我去跟食堂说，多备几双筷子。哪一镇先到，哪一镇先吃。",
            "I'll tell the canteen to lay out extra chopsticks. First town through the door gets fed first.",
            "Break the formality with the warmth of a host.",
        ),
        (
            "行，我沿着老水管走一趟，从最远那家问起。",
            "Right. I'll follow the old water main and start with the house furthest out.",
            "Give a personal assurance in a low, dependable voice.",
        ),
    )),
    ("trainn", "迁居窗口", (
        (
            "票上的号码别揉花了。咱们照着原来的日子，一家一家对。",
            "Mind you don't rub the number off your ticket. We'll check the original dates, one family at a time.",
            "Gently stop a nervous passenger from damaging a precious ticket.",
        ),
        (
            "请先别走。要重新排，也得让后头的人知道，你们那晚就来了。",
            "Please stay. Even if the order changes, those behind you ought to know you were here that night.",
            "Speak up for a family at risk of losing its place.",
        ),
    )),
    ("petition", "窗口前的住户", (
        (
            "我把眼镜擦一擦。这回改好的那两行，让我自己看。",
            "Just let me clean my glasses. I want to see those two corrected lines for myself.",
            "Ask with restrained emotion, taking time to see the long-awaited proof.",
        ),
        (
            "三十天是吧？我在票背面记一下。到时候我还在这个窗口等您。",
            "Thirty days, is it? I'll put that on the back of my ticket. I'll be here, at this very window.",
            "Stay polite, but let the listener feel the weight of the promise.",
        ),
        (
            "那我把旧工牌收好了。下回再来，总得有个凭证。",
            "I'll hang on to my old work pass. I'll need something to show you next time.",
            "Quiet and bruised, finding one small thing you can still do.",
        ),
    )),
    ("appeal", "北站复核员", (
        (
            "告诉门口那几位，今天能办。别叫他们再排到明天了。",
            "Tell the ones at the door we can see them today. Don't make them queue another night.",
            "Call out firmly to a colleague, with feeling for the people outside.",
        ),
        (
            "我把昨天起就在等的那几家写在最上面。您下次先看他们。",
            "Families who've been here since yesterday go at the top. See them first next time, please.",
            "Speak plainly, leaning on first without shouting.",
        ),
    )),
    ("rule", "联络站抄报员", (
        (
            "那我接着抄。空着的那几行，等下回有人回来再补上。",
            "I'll keep copying. Leave those lines blank until the next lot come home.",
            "Sound weary, letting the blank lines speak for the missing people.",
        ),
        (
            "我先给对面去电。趁线路还通，两头都有人在找家人。",
            "I'll wire the other side while the line's still open. People at both ends are looking for their families.",
            "A quick, controlled appeal made on behalf of separated families.",
        ),
    )),
    ("signed", "仓库值班员", (
        (
            "我先把门开了。劳您留下来，跟我一道把头一班的粮发完。",
            "I'll unlock the doors. Stay and help me give out the first shift's grain, would you?",
            "Invite someone to share a hard job, direct but civil.",
        ),
        (
            "我去请街坊来。先把新旧两份名册，放在同一张桌子上。",
            "I'll fetch the neighbours. Put both registers on the same table, the old one and the new.",
            "Slow a tense situation down with a practical request.",
        ),
        (
            "那我把您今天的话照实贴出来。等在门外的人还没吃饭。",
            "I'll post exactly what you said today. The people at that door still haven't eaten.",
            "Keep anger tightly controlled, the last sentence low and pointed.",
        ),
    )),
    ("obligation", "等回话的街坊", (
        (
            "我替他们把这张单子带回去。劳驾写上，领东西去哪个门。",
            "I'll take the slip back to them. Write down which door they should collect from, please.",
            "Ask gently, making sure no one is sent to the wrong door.",
        ),
        (
            "这张字据我还得带走。下次来，您认得上面的字就行。",
            "I'm keeping this note. Next time I come, I hope you'll recognise the handwriting.",
            "Be very polite, almost under your breath, with a sting in the last words.",
        ),
    )),
    ("last_bell", "交班室", (
        (
            "灯给你留着。我们去把下一班的人叫来。",
            "We'll leave the light on for you. We'll go and fetch the next shift.",
            "A familiar voice at the end of a long watch, warm, understated and close.",
        ),
    )),
)

# In expedition(), only the first answer depends on the exact destination.
# For choice two, tutor sites (college, springs, seeds) give the school answer.
# Other destinations give the shared-custody answer. The last one is a fallback.
# The non-expedition IDs below refer to actual outcomes, not the menu position.
_SPECIAL = (
    (
        "field_college_0", "考察队报务员",
        "楼上那人敲的原来是上课铃的调子。带上名册，我们一起走。",
        "That tapping upstairs was the rhythm of the school bell. Bring the register. We're all going together.",
        "Amazed at recognising a familiar sound, then suddenly warm and decisive.",
    ),
    (
        "field_springs_0", "考察队报务员",
        "我把每本记录都装进了铁箱。哪一口井先冒热气，回去慢慢讲。",
        "Every logbook's in the metal chest. I'll tell you which well steamed first when we get home.",
        "Reassure a distant listener, holding back a good story for the journey home.",
    ),
    (
        "field_seeds_0", "考察队报务员",
        "种子我装好了。学生们还带了两盆冒芽的，路上得轮流抱着。",
        "Seeds packed. The students have brought two pots of seedlings too. We'll take turns holding them.",
        "Make a brisk report, then smile at the awkwardness of carrying live plants.",
    ),
    (
        "field_siding_0", "考察队报务员",
        "先试着挂一节。听见挂钩咔哒一声，老站长才把帽子戴正了。",
        "We tried coupling one wagon. The minute it clicked, the old stationmaster straightened his cap.",
        "Tell a tiny story with quiet affection, pausing just before the click.",
    ),
    (
        "field_radio_0", "峡谷转播台",
        "喂，回风？先别挂。我从春天就开始叫这个号了。",
        "Hello? Huifeng? Don't hang up. I've been trying this number since spring.",
        "Start in disbelief, catch your breath, then plead quietly for the line to stay open.",
    ),
    (
        "field_village_0", "北溪村医",
        "诊箱里都是瓶子，您帮我抱稳。我去喊家里人。",
        "Steady with that case, please. It's full of bottles. I'll go and fetch my family.",
        "Hand over something precious, a tremor of relief beneath a doctor's calm.",
    ),
    (
        "field_supply_1", "考察队报务员",
        "这回只装得下物资。回来的路上，我会在岔口留个记号。",
        "Only room for supplies this time. I'll mark the fork in the road on our way back.",
        "Keep the disappointment low, leaving room for a second visit.",
    ),
    (
        "field_guard_2", "南坡值班员",
        "我留个人在这儿看着。粮食让你们的车顺道带回去。",
        "I'll leave someone here to mind the place. Your lot can take the grain on the way back.",
        "Settle a shared job in a direct, friendly voice.",
    ),
    (
        "field_school_2", "南坡教员",
        "两地的学生都来？那我把隔壁那间屋也打扫出来。",
        "Pupils from both towns? I'll clear out the room next door as well, then.",
        "Surprise turns into bright, practical enthusiasm.",
    ),
    (
        "field_study_3", "考察队报务员",
        "让学生们带两本厚笔记。这里的老师说，往后要画的图多着呢。",
        "Tell the students to bring two thick notebooks each. The teachers say there's plenty of drawing ahead.",
        "Pass on the teachers' warning with a light grin.",
    ),
    (
        "field_return_0", "考察队报务员",
        "那就这么办。我们把回去的路再走一遍。",
        "Right, that's settled. We'll walk the route home once more.",
        "Confirm the plan in a steady voice, conscious of a long walk ahead.",
    ),
    (
        "reply_steady_seam_0", "许秋",
        "那我把夜班的人也叫回来签个名。最后一道接缝，是他们守到清早的。",
        "I'll call the night shift back to sign too. They watched that last joint till dawn.",
        "Speak warmly about people who might otherwise have been forgotten.",
    ),
    (
        "reply_invite_0", "林岚",
        "妈妈叫我再看一眼。我知道的，这是回风镇，回来就认得。",
        "Mum said to have one more look. I know. It's Huifeng. I'll know it when I come back.",
        "Sound quietly certain, the way a child reassures her mother as the train leaves.",
    ),
    (
        "reply_invite_1", "葛进",
        "跟夜班说一声，炉边那件棉袄留下了。谁冷谁穿。",
        "Tell the night shift I've left my padded coat by the furnace. Whoever's cold can have it.",
        "Keep the farewell gruff and practical, with a slight catch at the end.",
    ),
    (
        "reply_invite_2", "站务员",
        "{household}上了车。等对面报到站，我再来告诉您。",
        "The family's aboard. I'll let you know as soon as the other end confirms they've arrived.",
        "Reassure someone on the platform with quiet, exact words.",
    ),
    (
        "reply_invite_3", "北站值班员",
        "我这就给下一站回电。他们那儿也有人在等。",
        "I'll wire the next station straight away. They've got people waiting too.",
        "Brisk at first, then gentle about the passengers waiting elsewhere.",
    ),
    (
        "reply_letter_0", "杜平",
        "我去借几颗图钉。信纸薄，咱们把四个角都钉上。",
        "I'll borrow some drawing pins. Thin paper, this. We'd best pin all four corners.",
        "Handle a fragile letter delicately, thinking aloud.",
    ),
    (
        "reply_letter_1", "杜平",
        "那我这就写回信。给他们捎个平安，顺便问问水票。",
        "I'll write back now. Tell them we're all right and ask about those water tickets.",
        "Speak with quiet affection, making the request sound casual.",
    ),
    (
        "reply_original_0", "杜平",
        "改过的地方我另起一页。最早这张写着{household}，照旧收好。",
        "I'll put the changes on a fresh page. The family's name stays on the original. I'll keep it safe.",
        "Reassure an old acquaintance, slowing down over the family record.",
    ),
    (
        "reply_original_1", "杜平",
        "这页还空着。先夹根线在这里，往后也好找。",
        "Still blank. I'll slip a thread in here so we can find the page again.",
        "Speak softly, matter-of-fact about keeping a place open.",
    ),
)


def _line(key: str, role: str, text: str, en: str, beat: str) -> dict:
    cast = CAST[role]
    speaker = "woman" if cast[0] == "F" else "man"
    if role == "林岚":
        speaker = "girl"
    direction = f"British {speaker}, age {cast[1:]}, natural spoken English. {beat}"
    return {"id": key, "role": role, "text": text, "en": en, "direction": direction}


def rows() -> list[dict]:
    lines = [
        _line(f"reply_{tag}_{index}", role, *answer)
        for tag, role, answers in _ANSWERS
        for index, answer in enumerate(answers)
    ]
    lines.extend(_line(*entry) for entry in _SPECIAL)
    return lines
