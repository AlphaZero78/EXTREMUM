# 极点 · EXTREMUM

**3D 实时城市经营**　|　Windows x64　|　简体中文 · 英语配音　|　Godot 4.6.3

[下载 Windows 版](https://github.com/AlphaZero78/EXTREMUM/releases/download/v0.17.0/EXTREMUM-v0.17.0-Windows-x64.zip)　　[游玩指南](docs/guide.md)　　[三条路线的实机记录](docs/playtest.md)　　[剧情序章](https://github.com/AlphaZero78/EXTREMUM/releases/download/v0.17.0/EXTREMUM-Prologue.mp4)　　[原声带](https://github.com/AlphaZero78/EXTREMUM/releases/download/v0.17.0/EXTREMUM-Soundtrack.zip)

> “末班车开走以后，我拿着花名册又点了一遍。连你我算上，镇上还剩一百零八个人。”

![雪后的回风镇，机修厂和住宅沿着北站展开](docs/images/town.png)

太阳逐年暗下去。铁路把大多数人送进了地下城，回风镇只剩一座还能供暖的北站。候车室里有 36 张床。入夜之前，你得替另外 72 个人找到住处。

## 从第一趟雪橇开始

老站长带你去东井打水、到红棚车找粮。划好工作区，居民会自己接班，拉着雪橇把物资送回北站。修复机修厂后，镇上的日子可以按天流逝。遇到来电、寒潮和交班，你随时可以停表，查一座温室为什么停产，或给锅炉房多留一名工人。

| 回风镇 | 山谷之外 |
|---|---|
| ![春四日凌晨，自动水泵和温室仍在运行](docs/images/pump.png) | ![从铁路沿线到第七地壳城的考察路线](docs/images/seventh.png) |
| 选址、修路、铺管。按煤层品位选井场，按街区分暖券。每笔物资都能从仓库查到来处和用途。 | 沿三条初始线索探明 20 处地点。派人考察，修好货线，寻找老师和设备，和四座地下城谈判。 |

## 当地下城宣布满员

头几年，确实有人拿到车票，在地下安了家。第三年春天，联合政府停止接收新居民。地下城按现行配额已住满。如果要再腾出位置，谁愿意每天少领一桶水？

- **科技**　找回三个专业的老师和资料，培养本地接班人。用热岩井群或运夏线给城市供热，在极寒中守住最后七夜。
- **外交**　争取盟镇委托，和地下城商量配额与扩建。名单签字以后，还要安排发车、等落户回执，安顿没能上车的人。
- **征服**　向九席议会争取动员经费，调配工厂和列车。接管当地公所后，原有居民的口粮、暖气和检修也由你负责。

三条路可以同时推进，共用人手、物资和车次。主战役有 20 个游戏年，共 7,300 天。最后 30 天逐班核对居民保障与接班情况。

## 游玩

1. 从 [Releases](https://github.com/AlphaZero78/EXTREMUM/releases/latest) 下载文件名含 **Windows-x64** 的 ZIP。完整解压，双击 `EXTREMUM.exe`，保留同目录的 `override.cfg` 和 `licenses`。
2. 第一次来可以先看「剧情序章」。想直接试试谈判、进军或封山准备，可以打开「战役选段」。六个选段和主战役分别存档。
3. 左键拖动或用 WASD 移动地图，滚轮缩放，空格暂停或继续，M 切换地区图。键位和分辨率可以在设置中调整。

游戏可离线运行。配乐和序章已包含在 Windows 包里，存档位置见[游玩说明](PLAYING.txt)。

## 从源码运行

准备 Godot **4.6.3**、Git 和 Git LFS。仓库中的序章影片由 Git LFS 保存。使用网页上的源码压缩包时，请确认拿到的是完整影片。推荐直接克隆。

```sh
git lfs install
git clone https://github.com/AlphaZero78/EXTREMUM.git
cd EXTREMUM
git lfs pull
godot --editor --path .
```

也可在 Godot 项目管理器中导入根目录的 `project.godot`，等待资源导入后按 F5。导出 Windows 包需要安装相同版本的导出模板。项目使用 Forward+ 渲染。开发入口、打包和素材制作分别见[工程说明](docs/development.md)。

## 制作与授权

这是一个借助 AI 工具开发的个人游戏项目。城镇和居民由 Godot 实时绘制。插画、英语合成配音、配乐采样和序章地球纹理的来源见[制作说明](licenses/assets.txt)。[引擎和字体许可](licenses/)随发行包附带。第三方资源沿用各自的许可。
