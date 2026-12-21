# 回风镇的英语配音

[实机原声](../../evidence/回风镇-带薪学徒法.mp3) · [按人物和台词试听](../../evidence/听见回风镇.html#radio) · [录音目录，含剧透](../../evidence/验收/0.9/录音目录.csv) · [传令与核对回执的实机片段](../../evidence/EXTREMUM-听见回风镇.mp4)

0.9 随游戏带了 657 段双声道 Ogg Vorbis，采样率 24 kHz。时长合计 3,277.337 秒，含互斥分支、不同人物说同一句话的版本和结局，英语文案去重后为 637 条。录音使用了 44 种合成参考声线。名册中的称呼和岗位合计 151 种，多位次要人物会共用声音或头像。

## 带薪学徒法

| 游戏中的时机 | 说话人 | 录音与大意 |
|---|---|---|
| 公议厅第 4 卷，点学校代表 | 孟少琴 | [seat_l04_6](../../assets/dialogue/seat_l04_6.ogg)　教室里要是还铺着被褥，我把黑板挂哪儿？ |
| 甲案首次通过 | 报信人 | [law_l04_0](../../assets/dialogue/law_l04_0.ogg)　带薪学徒法通过，跟班学手艺的学徒可以领津贴了。 |
| 报信人走过去 | 机修学徒 | [response_l04_0](../../assets/dialogue/response_l04_0.ogg)　师傅，那把小扳手，下回我能自己买了。 |

[voice_cues.gd](../../world/voice_cues.gd)读取已发生的决定。法案命令执行成功也可能意味着投票没过，要看表决记录。[ballots.gd](../../data/ballots.gd)用当时的表决、此前施行的条款和第一张暖房告示区分通过、修订、废止、签发和否决。重听时读当时的记录，不重新投票。换任后，候补席位不会播放原代表的台词。原件里的原代表依旧可以听。

[spoken.gd](../../world/spoken.gd)控制播放、暂停、接话和低优先级呼声。[speech.gd](../../ui/speech.gd)从同一时间点取人名、头像、波形与字幕。正式战役的中文字幕可带本局户名和数字，英语按情境写成完整的短句。独立试听用 [catalogue.py](catalogue.py) 补齐离开现场会缺的上下文。修改动态句子时，要同时检查匹配片段和独立试听文本。

| 游戏里的录音架 | 段数 | 文案和处理入口 |
|---|---:|---|
| 法案传令 | 89 | [常规条文](write_laws.py)和[传令版本](proclamations.py) |
| 散会以后 | 24 | [法案下面的镇民回话](write_laws.py) |
| 九席意见 | 108 | [12 个议题 × 9 个原任席位](write_chamber.py) |
| 街景交谈 | 52 | [街坊与乘客](write_neighbours.py) |
| 接待大厅 | 24 | [第七城柜台](write_neighbours.py) |
| 战役来信 | 83 | [来信](write_letters.py)和[不同导师](session.py) |
| 决定回话 | 192 | [信后回话及外勤](write_replies.py) |
| 旁白广播 | 36 | [过场和广播](write_news.py) |
| 日常呼声 | 49 | [煤、水、列车、工班等](write_news.py) |

## 制作环境

只玩游戏或编译已有工程，直接使用 [speech.json](../../data/speech.json) 和 [assets/dialogue](../../assets/dialogue/) 即可。下列模型、缓存、配音程序和个人账户信息都不进便携包。所有人物对白均为合成表演。声音设计只使用本项目的文字设定、合成参考句和合成音色。未使用其他游戏的声音文件或真人录音来模仿某位演员。

制作机为 Windows x64，Python 3.12.13，CUDA 12.8 版 torch 和 torchaudio 2.9.1。以下是本次用到的主要包版本，完整环境在本机 .work/voice9/venv。新机器应先备好权重和发音字典，下面的脚本按本地路径读取。

~~~text
faster-qwen3-tts 0.3.0   qwen-tts 0.1.1       transformers 4.57.3   accelerate 1.12.0
kokoro-onnx 0.6.1       onnxruntime 1.32.0    soundfile 0.14.0       pyloudnorm 0.2.0
numpy 2.3.5             scipy 1.18.1          cmudict 1.1.3
faster-whisper 1.2.1    rapidfuzz 3.14.7      num2words 0.5.14
~~~

| 在 .work/voice9 下的位置 | 本轮使用的素材或工具 |
|---|---|
| VoiceDesign、Base | [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) 的 12Hz-1.7B [VoiceDesign](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign/tree/5ecdb67327fd37bb2e042aab12ff7391903235d3) 和 [Base](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-Base/tree/fd4b254389122332181a7c3db7f27e918eec64e3) 快照，由 [faster-qwen3-tts](https://github.com/andimarafioti/faster-qwen3-tts) 运行 |
| kokoro-v1.0.onnx、voices-v1.0.bin | [Kokoro-82M 合成声线](https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md)与 [ONNX 发行文件](https://github.com/thewh1teagle/kokoro-onnx/releases/tag/model-files-v1.0) |
| torch/hub/checkpoints | torchaudio 的 WAV2VEC2_ASR_BASE_960H 权重，文件名 wav2vec2_fairseq_base_ls960_asr_ls960.pth |
| asr | Whisper small.en 的 CTranslate2 版本，用于离线校听提示 |
| design、jobs、takes、print | 角色样音、批次清单、干声、混音和动作缓存 |

## 重做录音

以下为制作顺序，在工程根目录执行。通常只需更新受影响的批次。脚本根据台词、角色设定和种子跳过已有的匹配干声。若改了某个参考声线或模型权重，先把受影响的旧样音和干声移动到单独的备份目录，避免复用旧结果。不同显卡和数值库可能产生不同的停顿，最终以试听后选用的音频为准。

~~~powershell
$py = '.\.work\voice9\venv\Scripts\python.exe'
& $py -B -X utf8 tools\voice\perform.py crier
& $py -B -X utf8 tools\voice\perform.py casting
& $py -B -X utf8 tools\voice\ensemble.py
& $py -B -X utf8 tools\voice\proclamations.py
& $py -B -X utf8 tools\voice\session.py
& $py -B -X utf8 tools\voice\write_news.py
& $py -B -X utf8 tools\voice\write_chamber.py
foreach ($batch in 'decrees','neighbours','news','chamber') {
    & $py -B -X utf8 tools\voice\perform.py $batch
    if ($LASTEXITCODE -ne 0) { throw "Failed to render $batch" }
}
& $py -B -X utf8 tools\voice\proof.py takes
~~~

四批共 654 条。车厢告别、炉边热杯和缝纫工的窗帘直接使用 [auditions.py](auditions.py) 的三段合成表演。校听脚本把自动转写的疑点写入本地 proof.jsonl。转写会听错人名、吞字，也可能把尾音识别成额外的词，仍需听原音判断。审核过的重录可与同名 JSON 一起放入 approved 目录，发布时优先取用。

~~~powershell
& $py -B -X utf8 tools\voice\publish.py
& $py -B -X utf8 tools\voice\preview.py
~~~

[publish.py](publish.py)调用 [soundstage.py](soundstage.py) 做响度、空间和音色处理。[visemes.py](visemes.py) 从处理后的音频测量 24 Hz 波形。近景的 76 段另用英语词对齐和发音词典估算嘴形，每秒 40 个采样点，每点记录张口、圆唇和闭唇三个值。它们是近似动作，没有逐音素的真人捕捉。

[preview.py](preview.py) 只需标准 Python 和已生成的资源。它从 [页面模板](receiver.html) 写出本地试听页和录音目录。如果修改了语音文件，导出游戏前在 Godot 内更新导入。需要重录短片时，在没有本地 override.cfg 文件的情况下，从根目录运行 [record.ps1](record.ps1)。它在 .work 下保留独立的原始影片、成片和日志。完成后再把选定的成片放进 evidence 目录。
