"""Original English voices for the valley. No names or audio from performers."""
# The first call has to reach the end of the street. The second is for
# the people only now getting to their windows. Silence is mixed later.
CRIER = (
    "A forty-five-year-old British male town crier, speaking English with a strong northern "
    "English accent. A big, lived-in, gravelly baritone. He bellows the news with all his lungs "
    "to a crowd across a windswept railway square, each phrase a loud, pitched and urgent SHOUT. "
    "He takes a quick real breath between calls. A grounded dramatic performance. Clear solo voice, dry sound."
)
CLERK = (
    "A woman in her early thirties speaking natural British English, a warm clear lower middle register. "
    "She has spent a long shift at a ticket counter. She leans in to show a worried visitor something, "
    "quietly, matter of fact, with real kindness. Intimate, unforced, dry studio voice."
)
def group(name):
    if name=="crier":
        yield ("yard", "New law! New law! Hear it now, from the north gate to the mills!",CRIER,409)
        yield ("bell","New law! New law! The council's passed it! Listen in!",
               "Middle-aged male, English with a rough working-class London accent. Loud, urgent, raw, "
               "raspy chest voice. He is shouting at the top of his lungs, cupping his hands and calling "
               "over a crowd hundreds of feet away. Short explosive cries, with a breathless pause between them. "
               "It is bitterly cold. Dramatic, commanding, live human energy. No background sound.",1603)
        yield ("hill","New law! New law! The council's spoken! Have a listen!",
               "Older working-class British man, Northern England, weathered and hoarse, low ringing resonance. "
               "A public proclamation shouted full voice in the open air. Two loud high cries of NEW LAW, then "
               "a lower barked command. Forceful, desperate to be heard, a little out of breath, no music.",814)
        yield ("ring","New law! New law! Three years under one roof, and you can claim a permanent home!",
               "The powerful, full-throated shout of an English town crier in his forties. Natural strong British accent, "
               "rough-edged booming voice with a hoarse catch at the top. Two urgent, drawn-out, far-carrying calls, "
               "then he drops in pitch and bellows the decree. Angry energy, no cheering. Dry solo sound.",258)
        yield ("call","New law! New law! From this day on, apprentices get paid!",
               "A man aged forty with a strong English Midlands accent, earthy, very resonant and slightly ragged. "
               "He SHOUTS out the words of a new law to workers over the roar of a factory floor. A hard attack, "
               "two forceful shouts, a short breath, then he keeps projecting the news. Intelligible. Realistic acting.",8204)
        yield ("clock","Hold the train! Hold the train! There's a family still on the bridge!",
               "English man, early fifties with a rough Yorkshire accent, a resonant powerful low register that "
               "cracks at the top. A very loud desperate shout for help to reach someone a hundred yards away. "
               "He yells at the top of his voice, catches his breath and bellows again. Solo dramatic performance.",692)
        yield ("desk","Look here. Departures on the left, arrivals on the right. Four days between the stamps, sometimes.",CLERK,3119)
        yield ("carriage","See him? The one in the grey cap. That's my brother. I told him not to come.",
               "Young British woman, twenty-six, speaking native English, warm husky speaking voice, a hint of "
               "Manchester. She tries to sound cheerful at first, a smile breaks and she almost cries as she "
               "recognises her brother at the train window. Understated, very close, spontaneous and real.",3183)
        yield ("boiler","Here. Warm your hands on the mug first. Mind that ice on the top.",
               "An English stoker of fifty-five, broad northern English accent, deep, grainy smoker's voice, quiet "
               "and kind despite a hard night's work. An affectionate warning to a younger workmate. Dry voice.",2346)
        yield ("loom","I might measure up that window, then. Make a decent pair of curtains.",
               "Native British woman of thirty from northern England, working class, softly spoken. Like "
               "suddenly having a home after years of moving. She breathes out in relief and dares to smile. "
               "Conversational, genuine, subdued. Clean detailed dry recording.",3284)
    if name=="custom":
        for i,s in enumerate(('Ryan','Aiden')):
            yield ("north_"+s, "New law! New law! One household, one draw! Families travel together!",CRIER,543+i,s)
        yield ("ticket","Look closely. That's the departure stamp on the left. On the right... that's when they arrive.",CLERK,793,'Serena')
