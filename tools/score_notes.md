# 《极点》原声配乐

## 试听和使用

[按剧情顺序试听 20 首配乐](score_playlist.m3u8)。播放列表以自身位置为起点查找 `../assets/music/`。完整时长 53 分 11 秒，合计 64,047,828 字节。每首采用 44.1 kHz 双声道 Ogg Vorbis。运行游戏时无需安装作曲工具或下载采样。

北站的四个音是 D、A、E、F。第一次，钢琴在空站里弹完这句话。到了极点降温时，圆号和小提琴在不同八度同时奏响。春天到来后，最后一个 F 升高半音。

| 序号 | 曲名 | 音频 | 分秒 | 综合响度（LUFS） | 场景和听点 |
|---|---|---|---|---:|---|
| 1 | 北站亮灯 | [station.ogg](../assets/music/station.ogg) | 3:23 | -18.4 | 序曲。钢琴奏出北站四音动机，随后由大提琴和圆号接过旋律 |
| 2 | 南坡有麦 | [valley.ogg](../assets/music/valley.ogg) | 2:52 | -20.2 | 日常经营。六拍子，竖琴和木管交替 |
| 3 | 灯火次第 | [light.ogg](../assets/music/light.ogg) | 0:16 | -19.1 | 北站首次送电。钟琴的第一击对准站灯 |
| 4 | 修表铺 | [valley2.ogg](../assets/music/valley2.ogg) | 2:53 | -20.7 | 日常经营。马林巴与拨弦模拟钟表的擒纵节奏 |
| 5 | 午夜换班 | [winter.ogg](../assets/music/winter.ogg) | 3:13 | -19.1 | 冬季夜班。五拍子，低弦和圆号交替 |
| 6 | 请勿倚门 | [farewell.ogg](../assets/music/farewell.ogg) | 0:39 | -19.6 | 家庭登车。旋律从大提琴转到小提琴独奏 |
| 7 | 退回的车票 | [edict.ogg](../assets/music/edict.ogg) | 3:17 | -19.6 | 停收公告。开头收窄配器，为播报保留空间 |
| 8 | 第五格水票 | [cup.ogg](../assets/music/cup.ogg) | 2:55 | -20.2 | 第七城接待厅。单簧管和大提琴隔着柜台应答，第五拍只留下隧道回声 |
| 9 | 第九张选票 | [council.ogg](../assets/music/council.ogg) | 2:53 | -20.0 | 地区会议。单簧管、低音管、小提琴和拨弦轮流加入 |
| 10 | 山口之外 | [explore.ogg](../assets/music/explore.ogg) | 3:42 | -19.4 | 考察。两组圆号从左右两侧应答 |
| 11 | 向阳坡以北 | [valley3.ogg](../assets/music/valley3.ogg) | 3:17 | -20.6 | 平静的春天。三拍子，长笛、圆号、管风琴与弦乐 |
| 12 | 谷底积寒 | [winter2.ogg](../assets/music/winter2.ogg) | 3:28 | -20.3 | 晴冷夜晚。中提琴开始主题，管风琴保留长音 |
| 13 | 换热站投产 | [forge.ogg](../assets/music/forge.ogg) | 3:02 | -19.0 | 工业扩建。制动鼓、木琴类打击乐与短弓弦乐分担节拍 |
| 14 | 共同签署 | [treaty.ogg](../assets/music/treaty.ogg) | 0:24 | -19.4 | 达成协议。议会主题在 D 大调结束 |
| 15 | 点名之后 | [march.ogg](../assets/music/march.ogg) | 3:25 | -18.5 | 冲突。军鼓中途停下，由独奏声部接替 |
| 16 | 风向变了 | [winter3.ogg](../assets/music/winter3.ogg) | 2:56 | -19.5 | 寒潮。低音管和弦乐按 2、2、3 分组 |
| 17 | 没有回信 | [lost.ogg](../assets/music/lost.ogg) | 1:10 | -19.9 | 未能通关。北站主题缺少最后一个音 |
| 18 | 极点 | [pole.ogg](../assets/music/pole.ogg) | 4:04 | -18.2 | 终冬。重现《退回的车票》和《北站亮灯》的旋律 |
| 19 | 那列车把夏天带回来 | [thaw.ogg](../assets/music/thaw.ogg) | 3:29 | -19.1 | 春季尾声。北站主题由小调转为大调，结尾重现首夏的竖琴 |
| 20 | 名册的最后一页 | [overture.ogg](../assets/prologue/overture.ogg) | 1:52 | -19.8 | 序章。在地热塔亮灯时奏出北站的四个音，电网熄灭后，等到交接时再奏一次。 |

各曲保留尾音，适合交叉淡化。常规长曲建议用 2 至 5 秒换曲。短过场 `light`、`farewell` 和 `treaty` 建议在 0.35 秒内淡入，结束后恢复先前的配乐位置。`lost` 和 `thaw` 供结局使用。实机触发、音量及播放顺序由游戏程序决定。

## 来源与制作

本项目的旋律、和声、配器、节奏和速度变化均为原创。演奏使用乐器录音采样。来源为 Sam Gossner 与 Versilian Studios 的 [VSCO 2 Community Edition](https://versilian-studios.com/vsco-community/)，[固定版本的源采样](https://github.com/sgossner/VSCO-2-CE/tree/440300901dfe9275fd84e0b7763af1f8443ae62e)按 [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) 发布。成曲未取用其他游戏的录音、旋律或音轨。

序章《名册的最后一页》按影片时间作曲，复现方法见[序章制作记录](film/README.md)。其余每首长曲对应 `tools/score_<曲目标识>.py`。四段短曲写在 `tools/score_events.py` 中。`score_parts.py` 负责声部衔接，`score_engine.py` 处理采样、混响、力度和母带。谱面在单曲内固定随机种子，以保留每次击弦的微小时间差。Vorbis 文件头可能随编码器变化。

## 重新生成与核验

项目内使用 Python 3.13、NumPy 2.5.5、SciPy 1.18.1、SoundFile 0.14.0 和 imageio-ffmpeg 0.8.2。在仓库根目录运行。前两项只用于首次准备采样，缓存已存在时可以跳过。重新生成会覆盖对应的本地配乐。

~~~powershell
$python = '.\.work\venv\Scripts\python.exe'
& $python -X utf8 tools\get_samples.py
& $python -X utf8 tools\score_samples.py
& $python -X utf8 tools\score.py --render station
~~~

若要重建全部曲目，可把 `--render station` 换成 `--render all`。运行 `--playlist` 可更新播放列表。运行 `--audit` 可核对全部曲目的解码、时长、格式、综合响度和真峰值。测量报告写在 `.work/score/audit.json`。首批 18 首与新增的[《第五格水票》](score_cup.md)分批核验，19 首均可完整解码，综合响度在 −20.7 至 −18.2 LUFS 之间，最高真峰值为 −2.9 dBTP。第 20 首《名册的最后一页》另按 112 秒的片长核对，综合响度为 −19.79 LUFS，真峰值为 −2.02 dBTP。以上数值均来自游戏混音前的音频文件。
