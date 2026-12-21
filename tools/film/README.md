# 《极点》序章制作记录

[独立影片](https://github.com/AlphaZero78/EXTREMUM/releases/download/v0.17.0/EXTREMUM-Prologue.mp4)全长 112 秒。第 1 到第 3 年的具体入城家庭由玩家的战役决定，影片讲的是更早的十八年。镜头从农田移向正在变暗的太阳，跟着第一批居民下井，再回到替他们剪票的北站。交接页写着「回风镇，一百零八人」。年龄和身份取自游戏第一天的花名册，按 36 户排到第 108 号。末句由站长带路去东井。

## 镜头

| 时间 | 画面 | 场景源文件 |
|---|---|---|
| 0–9 秒 | 麦地、风、电塔、山谷上空的太阳 | [夏日](summer.gd)、[云层](overcast.gdshader)、[麦穗](ears.gdshader) |
| 9–24 秒 | 太阳暗斑、日珥、地球的昏线和城市灯光 | [天体](worlds.gd)、[轨道](orbit.gdshader) |
| 24–43.5 秒 | 地热竖井、检修场、地壳城市、大厅和高架车 | [地下城](../../world/depths/descent.gd) |
| 43.5–51 秒 | 北站迁居票，47 秒打孔，47.5 秒回弹 | [剪票机](desk.gd)、[印刷面](stationery.gd) |
| 51–76 秒 | 车窗、铁桥、运走的发电机、北站断电、留在站台的行李 | [铁路](rail.gd)、[行李牌](../../world/architecture/baggage.gd) |
| 76–98 秒 | 怀表、翻页、居民名册和留言 | [桌面](desk.gd)、[纸页弯曲](paper.gdshader) |
| 98–104 秒 | 手压泵、桶里的水、抬头的工人 | [泵房](rail.gd)、[水流](stream.gdshader) |
| 104–112 秒 | 《极点》片名 | [金属铸字](punches.py)、[片名镜头](title.gd) |

成片由 Godot 的离线帧序列输出。统一镜头时间、剪辑、明暗和底片颗粒见 [stage.gd](stage.gd) 和 [finish.gdshader](finish.gdshader)。太阳、气流、云层、星空和大气散射由程序计算。地球表面和夜间灯光纹理分别取自 NASA Earth Observatory 的 [Blue Marble Next Generation](https://science.nasa.gov/earth/earth-observatory/blue-marble-next-generation/base-map/) 和 [Black Marble 2016](https://science.nasa.gov/earth/earth-observatory/earth-at-night/maps/)。下载地址和原始文件摘要在 [atlas.ps1](atlas.ps1)。[素材清单](../../licenses/assets.txt)列出片中字体、乐器录音和其他署名。太阳异常和庇护所年代属于虚构设定。

## 英文旁白与配乐

站务长钟远航仍用游戏内的声线。13 段英语合成旁白，按停顿分作 [21 条双语字幕](../../assets/prologue/captions.json)。[人声定稿](../voice/prologue_mix.py)保留了最后一句到片名之间的停顿。配乐[《名册的最后一页》](../score_prologue.py)由 33 小节组成，32 秒地下住区亮起，65.5 秒北站断电，104 秒片名显现。[拟音](../score_prologue_sound.py)跟着剪票、翻纸和压泵动作走。

独立版 2560 × 1440、30 帧、H.264、48 kHz 双声道 AAC，中文字幕在画面下方。游戏版保留 1920 × 816 的有效画幅，左右比例一致，黑边随窗口调整。三条游戏音轨分别受人声、音乐和环境声控制。手动放映入口、暂停、字幕、跳过和首播后的交接见 [prologue.gd](../../ui/prologue.gd)。存读档不触发序章。

## 本机复现

更新开局时只重做了名册镜头和两句旁白。保留此前的镜头和原始录音。使用 `$env:EXTREMUM_FILM="17"` 可把新名册存入 `.work/pv17/camera/ledger`，从 `.work/pv11` 取其余七段，重新混音和压制到 `.work/pv17`。重录的两句使用 `tools/voice/prologue.py --take 2 town waiting`，之后运行 `tools/voice/prologue_mix.py` 重合旁白和字幕。

在工程根目录运行，前提是原始采样库、三维资产、字体、语音模型和 Python 环境已备齐。正式游戏只需要便携包。制作端的地球纹理放在本机忽略目录，只有重制轨道镜头才需要下载。STXingkai 用于名册胶片上的题字，游戏没有分发该字体文件。

~~~powershell
$python = '.\.work\venv\Scripts\python.exe'
$godot = '.\.work\engine\Godot_v4.6.3-stable_win64_console.exe'
& .\tools\film\atlas.ps1
& $python -B -X utf8 tools\film\punches.py
& $python -B -X utf8 tools\score_prologue.py
& $godot --headless --path . --import
foreach ($part in 'summer','orbit','depths','ticket','rail','ledger','pump','title') {
    & $godot --path . --position 5900,1900 --resolution 2560x1440 --audio-driver Dummy --disable-vsync --fixed-fps 30 --script res://tools/film/stage.gd -- $part film
    if ($LASTEXITCODE -ne 0) { throw "Render failed on $part" }
}
& $python -B -X utf8 tools\film\assemble.py
~~~

铸字使用 fontTools 和 Shapely 2.1。脚本可从 Python 当前环境或 `.work/pv11/vector` 加载它们。渲染底片写入 `.work/pv11/camera`，合成器在同一磁盘上创建指向原帧的硬链接。总计 3,360 帧，每帧 2560 × 1088。再次合成前需先另存同名成片，合成器默认拒绝覆盖。只要一张取景样片时，把最后的 `film` 换成对应镜头的全片时间，例如 `-- ledger 86.16 95.4`。

重做旁白时使用 `.work/voice9/venv/Scripts/python.exe` 依次运行 `tools/voice/prologue.py`、`tools/voice/prologue.py --take 2 sun shafts shelters tickets lists grid mayor water town waiting` 和 `tools/voice/prologue_mix.py`。播放器使用已定稿的文件，重新合成的语气和时长可能变化。

实机教学录像使用另一条录制流程。从项目根目录运行 `tools/city_film.ps1 -Weather`。录像只给游戏视口发指令，桌面鼠标保持可用。
