"""English supporting cast. Each is a *new*, mixed synthetic voice, speaking
a one-off, in-world sample. Nothing is recorded from an actor or another game."""
import json
from perform import CACHE
# UK vowel palette. Never a single voice vector, always blended before synthesis.
STYLES={
'dean':('bm_george:44 bm_daniel:36 bm_lewis:20',.925,"There's still a place at the school for your daughter. Come round at half past four, and bring the letter."),
'governor':('bm_daniel:56 bm_fable:15 bm_george:29',.88,"All trains for the south have been cancelled. Passengers are asked to stay clear of the lines."),
'registrar':('bm_fable:50 bm_daniel:25 bm_lewis:25',1.02,"If that's the address you gave us in March, there's a letter waiting for you. Here, on the left."),
'guard':('bm_lewis:52 bm_george:38 am_michael:10',.967,"There you are! We were beginning to think you'd gone without us. You'll have to carry your own bag, mind."),
'driver':('bm_george:52 bm_lewis:19 am_adam:29',.942,"It's a long way from the yard to the workshop. If you start now, you might catch him before dark."),
'speaker':('bm_fable:25 bm_daniel:50 bm_george:25',.977,"A show of hands, please. And those against? Thank you. I'll have the clerk bring you the result."),
'engineer':('bm_lewis:42 bm_fable:33 am_eric:25',1.037,"All right! On the count of three, we lift it together. Has anyone seen where the lads have got to?"),
'doctor':('bm_george:40 bm_fable:33 bm_lewis:27',.93,"You haven't slept, have you? Come on. I'll cover the ward for an hour, you go and find a bed."),
'junior':('bm_fable:34 bm_lewis:44 bf_lily:22',1.048,"I can drive it, honest! All right, I've only done it twice, but I know where to start."),
'matron':('bf_emma:54 bf_alice:27 bf_lily:19',.946,"Take your coat off and come and sit by the fire. I don't know how you can stand it out there."),
'teacher':('bf_emma:33 bf_isabella:42 bf_alice:25',.922,"Take it home with you. There's no need to give it back. We'll have plenty more when the summer comes."),
'accounts':('bf_alice:46 bf_emma:19 bf_lily:35',.991,"They've already put your family down. Your mother's been here twice today. She was here before I opened."),
'seventh':('bf_isabella:35 bf_emma:41 bf_lily:24',.953,"Come a bit closer. See where the ink's gone through? This is where the ticket was stamped at the station."),
'wire':('bf_lily:51 bf_alice:23 bf_emma:26',1.017,"North Station calling. Can you hear me? I said the train has arrived! You can tell their families."),
'foundry':('bf_alice:31 bf_emma:29 bf_isabella:23 af_heart:17',1.005,"It's an awful racket, isn't it? My father and I used to sit here and watch them bring the coal in."),
'hub':('bf_emma:42 bf_lily:18 bf_alice:40',.889,"By order of the council, all outstanding applications will remain on file. Do not travel to the station."),
'student':('bf_lily:48 bf_isabella:23 af_heart:29',1.04,"There's a seat by the window. Shall I save it for you? I can put my bag there until you come back."),
}
def create():
    import onnxruntime
    import numpy as np
    import soundfile as sf
    import kokoro_onnx
    options=onnxruntime.SessionOptions()
    options.intra_op_num_threads=4
    options.inter_op_num_threads=1
    session=onnxruntime.InferenceSession(str(CACHE/'kokoro-v1.0.onnx'),options,providers=['CPUExecutionProvider'])
    model=kokoro_onnx.Kokoro.from_session(session,str(CACHE/'voices-v1.0.bin'))
    folder=CACHE/'design'
    folder.mkdir(exist_ok=True)
    for key,(styles,speed,en) in STYLES.items():
        if (folder/(key+'.json')).exists():continue
        mix=sum(model.get_voice_style(voice)*(.01*float(r)) for voice,r in [a.split(':') for a in styles.split()])
        samples,hz=model.create(en,voice=mix.astype(np.float32),speed=speed,lang='en-gb')
        assert hz==24000
        sf.write(str(folder/(key+'.wav')),samples,hz,subtype='FLOAT')
        (folder/(key+'.json')).write_text(json.dumps(dict(id=key,en=en,mix=styles),indent=2),encoding='utf8')
        print(key,round(len(samples)/hz,2),flush=True)
if __name__=='__main__':create()
