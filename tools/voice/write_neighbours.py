"""Playable conversations. The full variable data stays in the Chinese caption.
An English line never guesses a head count, a date or a name in a running save."""
from pathlib import Path
import ast,re
ROOT=Path(__file__).resolve().parents[2]
# Post, character, voice, before the notice, after the notice. Match the
# speaker and exact saved words in world/encounters.gd. Each part is acted.
NEIGHBOURS={
    'north':[
        ('station',"Let her sleep till the train pulls in. I'll mind the ticket. I'm here all night.",
                   "I stamp the refund date on the back now. Some people want to keep the front."),
        ('post',"Two quilts in here. They say it's warm down there. Mum doesn't believe them.",
                "I'm not travelling. I just wanted to ask... do you still take parcels down?")],
    'house':[
        ('mother',"Give it a good shove. The old mayor showed us how to raise the sill. Keeps the draught out.",
                  "Hear that? They're moving the beds upstairs again. They thought they'd be leaving today."),
        ('student',"The pipe runs along here, by my bed. If I hear it freezing, I tap it with my spanner.",
                   "Brought my tools back from the station. My foreman's cleared a hook for me by the door.")],
    'hall':[
        ('registrar',"This old lady wrote her name in enormous letters. So her son could spot it from the door.",
                     "Someone asked how I'd counted his vote. He never put his hand up. I read his entry back to him."),
        ('miller',"I sit by the door. It's easier to get people out if they faint.",
                  "Go indoors while you wait. Stay out there much longer and you'll all be coming to see me.")],
    'school':[
        ('teacher',"This much chalk left. I had them take turns drawing the stretch of pipe outside their own front door.",
                   "The girl at the back's stopped asking about the train. She wants to know if we'll have maths next year."),
        ('book',"I knew the answer! Couldn't get my glove off. I was pulling at it with my teeth!",
                "I drew Dad a map of all the valves. Now he brings his homework to me!")],
    'boiler':[
        ('boiler',"Here. Warm your hands on the mug first. Mind that ice on the top.",
                  "We all thought we'd only need this furnace for two years. Last month I brought my apprentice in."),
        ('line',"I tie red rags to the bends in the pipe. In a whiteout, you can follow them home.",
                "Back up the east slope for me, then. The wind's torn all my markers off.")],
    'pump':[
        ('medic',"That lad at the front's carrying water for his whole floor. Let him have another couple of buckets.",
                 "That lady at the back used to say, once she got down there, she'd finally have a hot bath."),
        ('storage',"Little lad comes and counts the strokes every day. Yesterday, he got to three hundred and fell asleep.",
                   "Only two years of dates in this log. I've asked the printer to bind in some blank pages.")],
    'mill':[
        ('engineer',"Hang on to that broken clock. Might just have the little spring I'm after.",
                    "My girl asked if we could make our own sun. I said, let Dad fix this lamp first."),
        ('driver',"Put your ear to the wall. They're calling the roll next door. Answer for me, will you?",
                  "The works down below sent my pass back. Look at that. My hair was still black.")],
    'saloon':[
        ('carriage',"See him? The one in the grey cap. That's my brother. I told him not to come.",
                    "My brother made me promise to write. Even folded the paper for me. All I have to do is start."),
        ('senior',"He drew a little stove in the letter. Then, just in case, he wrote STOVE next to it. In great big letters!",
                  "This letter beat me over the pass. Look at the postmark. Last month."),
        ('foundry',"Seven letters. Three in this pocket, four in the other. Have I counted them wrong again?",
                   "One's just got a pet name on it. I'll ask round when we get there. Someone might know."),
        ('book',"My borrowing slip's inside. Miss said I could keep the book till I get back.",
                "My bag was too heavy, so I split the dictionary in two. The girl next to me's got the other half."),
        ('porter',"The glass steams up so quickly. Let me find my window before it goes.",
                  "They've barely got room for us to sit, and here I am. Both hands empty, for once."),
        ('steel',"Wake me at the bridge, will you? Just a minute. Didn't sleep a wink last night.",
                 "I close my eyes and I can still hear the roll call. Give me a nudge if they say my name.")],
}
CONDITIONS=[
    ('north',0,'pass','我把检票夹',"I've put my punch away. First ticket in the spring, I'll clip it with this one."),
    ('north',1,'queue','我每礼拜',"I come here every week. With that many families still on the list, what do I tell mine?"),
    ('north',0,'dark','信号灯没亮',"I can't let them in with the signal dark. Could you find out when we'll have power?"),
    ('school',0,'beds','今晚还得',"We'll push the desks together again tonight. Save the row by the stove for families with little ones."),
    ('school',1,'beds','白天我在',"I do my sums on this desk by day. My little brother sleeps on it at night."),
    ('school',0,'alumni','从这儿出去',"So many have left this school. One saluted me in his work clothes yesterday. I hardly knew him."),
    ('hall',0,'appeals','手边这',"All these appeals still to read. The last one's my neighbour's. I knew the handwriting straight away."),
    ('pump',1,'live','听听，',"Listen! You can hear the water through two doors. Give our arms a rest this shift, at last!"),
    ('pump',0,'manual','人力压水',"Change hands every dozen strokes or so. Wrap another layer of cloth round them for the next shift."),
    ('boiler',0,'gap','出水明明',"It's hot when it leaves here. It's cold at the last house. Could you trace the branch for me?"),
    ('mill',0,'empty','这班没人',"Nobody on this shift. I've counted the tools. Just waiting for someone to take over."),
    ('mill',1,'last','最后一件备件',"That's the last spare gone. What do I give the next one who asks?"),
]
# Use fragments for the desk since some answers start with a household or
# service identifier. The in-game speaker is the clerk throughout.
WATER=[
    ('gap','把名字划掉',"We've counted everyone who came. Crossing names out won't give us any more water. We're still short."),
    ('full','最后一张床',"Even the last bed's taken. Running the pumps longer won't turn those stretchers into beds."),
    ('made','那几床被子',"There's room now. Some permits have already come through. The quilts are washed and waiting for them."),
    ('five','通水那天',"The guard checked his ticket twice when the water came on. Five shares again. And we have room to spare."),
    ('filter','水厂把备用机',"A hundred and five people still give up a share. They fixed the spare pump. That covers the other fifteen."),
    ('twenty','只剩一百零五人',"A hundred and five still give up a share. That's room for twenty-one. I'm keeping the unused permits."),
    ('share','原来有八十',"We had eighty empty beds. Sharing water made room for twenty-four more people. What happens after that?"),
    ('beds','我天天领人',"We make up the beds. Then we lock the door. Five shares each for five hundred and twenty people. What's left?"),
    ('tap','新水厂通了',"I saw a man scratch a mark under the tap. Just far enough for one cup. He needn't do that now."),
    ('old','以前只拿',"Those families get their fifth share back today. One old man tore it off and handed it back. Thought I'd miscounted."),
    ('mother','这张票是今天',"The woman who took this back said her mother's home. More sheets to wash. Look, the stamp's smudged already."),
    ('swapped','今天退了',"Fifteen came off the list. Fifteen more signed up by tea time. I keep the lists separate. Nobody owes anybody."),
    ('refund','背面盖的是',"Someone asked if he could take his share back the day his mother fell ill. I showed him the stamp. Any time."),
    ('blank','这一百二十',"All a hundred and twenty agreed before we clipped that last square. I've left a space for the date they get it back."),
    ('vote','一家人拿',"The names go on the back. You have to give up your own share. I had a man try to sign for his neighbour."),
    ('stamp','你把收据',"Look here. Departures on the left, arrivals on the right. Four days between the stamps, sometimes."),
    ('transit','这趟车还在路上',"They're still on the way. I've counted out the tickets, but I need their signatures before I send the receipt."),
    ('arrived','号回执，我亲手',"They made it. I stamped the receipt myself. Every last one of them came through."),
    ('mei','林梅一家',"Lin Mei and her family are here. Lan drew a chalk arrow so her mum could find the basin at night."),
    ('jin','葛进一家',"Ge Jin's family made it. The pipes rattled and he went straight for his spanner. They all laughed."),
    ('filed','办好了。有人问',"They're settled. Someone asked if I needed their old door number. I said, keep it. You'll want it for letters."),
    ('pending','人的申请，还没批',"We've got the applications. No decision yet. Come back on the review date. I'll leave a note for the next shift."),
    ('valid','批文到了',"The permits have come through. North Station still has to put them aboard. I can't stamp both sides at once."),
    ('none','还没有回风镇',"No arrival slips from your town yet. If anyone asks, don't say they're here. I have to see them first."),
]

def rows():
    original=(ROOT/'world/encounters.gd').read_text(encoding='utf8')
    entries=ast.literal_eval(original.split('const LINES=',1)[1].split('\nvar site',1)[0])
    data=[]
    def actor(post,i,variant,en,match):
        a=entries[post][i]
        role=a[0]
        k=f'near_{post}_{i}_{variant}'
        mood="Quiet, natural, a small confidence shared." if variant=='a' else "Wary, a little worn, confiding in a visitor."
        data.append(dict(id=k,ref=NEIGHBOURS[post][i][0],role=role,text=match,en=en,direction=mood,
                         kind='car' if post=='saloon' else 'close',priority=100))
    for post,group in NEIGHBOURS.items():
        assert len(group)==len(entries[post])
        for idx,(_,first,second) in enumerate(group):
            actor(post,idx,'a',first,entries[post][idx][3])
            actor(post,idx,'b',second,entries[post][idx][4])
    for post,i,v,match,en in CONDITIONS:
        assert match in original
        actor(post,i,v,en,match)
    window=(ROOT/'world/water_visit.gd').read_text(encoding='utf8')
    for key,fragment,en in WATER:
        assert fragment in window
        data.append(dict(id="water_"+key,ref="seventh",role="第七城值班员",text=fragment,en=en,
                         direction="Kind, clear, softly spoken at a busy counter.",kind="counter",priority=100))
    return data
