# 工程与发行

推荐使用与发行版一致的 Godot 4.6.3。工程使用 GDScript、Forward+ 和嵌入式 Windows 数据包。运行时不需要 Python、模型权重、云端服务或开发者密钥。

## 从仓库到 Godot

先用 Git LFS 克隆，运行 `git lfs pull`。完整的 `assets/prologue/prologue.ogv` 为 267,137,532 字节，SHA-256 为 `e6337983da8aac0c5f6c8e6afc1630ac1c1f9eded0f9a4973b09dbb6af37d8c0`。没有取到影片时，先核对 LFS，再在引擎中导入。语音、配乐和环境声是独立音轨。

用于本地检查的 PowerShell 命令如下。若 Godot 的可执行文件名不同，将 `godot` 替换为实际路径。使用一个空的 Windows 用户目录可以让检查和日常进度分开。

```powershell
godot --headless --path . --import
godot --headless --path . --check-only --script res://main.gd
godot --editor --path .
```

## 代码入口

| 内容 | 位置 |
|---|---|
| 入口与场景 | [项目设置](../project.godot)、[主场景](../main.tscn)、[菜单与启动](../main.gd) |
| 城镇模拟 | [时钟与交班](../camp/timekeeper.gd)、[人员调度](../camp/crews.gd)、[供热与供电](../camp/utilities.gd)、[存档](../camp/save.gd) |
| 地区 | [考察和运输](../camp/overland.gd)、[准入与谈判](../camp/accord.gd)、[冲突与交接](../camp/territory.gd) |
| 战役 | [项目与科研](../camp/institute.gd)、[年度事件](../camp/chronicle.gd)、[目标](../camp/roadbook.gd)、[逐班核对与结局](../camp/last_winter.gd) |
| 画面 | [城镇场景](../camp/valley.gd)、[建筑](../camp/structures.gd)、[地区图](../camp/cartographer.gd)、[交接与回顾](../camp/office.gd) |
| 制作资料 | [人物](../tools/people/README.md)、[配乐](../tools/score_notes.md)、[英语配音](../tools/voice/README.md)、[序章](../tools/film/README.md) |

`assets/`、`world/` 保存游戏需要的成品素材，包含引擎的导入设置。Godot 首次运行会重建 `.godot/`。六个战役选段从 `assets/atlas/chapters/` 读取，和个人存档分开。以 `tools/` 下的脚本重制模型或影音时，需要按对应制作说明配置采样、模型和工具。部分制作脚本默认指向开发用的 `.work/`，这些外部工具和缓存不随仓库分发。

## 导出 Windows x64

在 Godot 中安装相同版本的标准导出模板。预设 `Windows Desktop` 使用标准模板，输出到 `build/EXTREMUM/`。在项目根目录运行以下命令，打包脚本使用 Python 3.11 或更新版本。

```powershell
New-Item -ItemType Directory -Force -Path build/EXTREMUM | Out-Null
godot --headless --path . --export-release "Windows Desktop" build/EXTREMUM/EXTREMUM.exe
python -X utf8 tools/release.py --game-only
```

发行版沿用 0.17 试玩目录，以免和旧版存档混写。直接运行源码默认使用 Godot 的 `EXTREMUM` 用户目录。打包时会把独立目录配置、游玩说明和完整许可一起收入 ZIP。原声带由 `tools/score_playlist.m3u8` 指定曲序。

## 验证边界

[实机记录](playtest.md)来自三场分别从新游戏开始的实玩。仓库中的 `tests/` 也保留了历史实验场景，部分旧脚本依赖当时的资源数值和拨款入口。调整机制后请先核对脚本的前提。
