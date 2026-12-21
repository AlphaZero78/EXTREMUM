# 回风镇居民模型

游戏直接读取 [world/people](../../world/people/) 里的角色网格与共享骨架。街上有十套造型，客车里另有六套坐姿造型。每套各有三档细节，共 48 份网格。第七城另有值班员、领票人和孩子三名演员，三档共九份人物网格，票据与桌面另有两份。运行游戏无需安装 Python。

不同岗位可穿同一件制服。全镇共 26 张脸，近景和中景各一套，每套包含皮肤和头发两个表面。远处使用缝在服装网格里的头部轮廓。26 张脸共用 6 张面部色素纹理，各人有独立的脸型、唇线、眉弓、胡须和眼神参数。头部基础拓扑、形状目标和色素数据来自 MakeHuman 的 CC0 开放资源，见[许可及版本](../../licenses/assets.txt)。

## 0.9 的比例和动作

[同机位对照](../../evidence/听见回风镇.html#change)里可以拖动分隔线，检查冬装里的上身、坐下后的膝盖和举杯孩子的手。[实测记录](../../evidence/验收/0.9/README.md)保留了参照来源、尺寸和手臂采样结果。

- [figure.gd](../../world/people/figure.gd) 的 CRANIUM 给 26 张脸分别指定头宽、高度和进深。身体和头部共用头骨关节，头发、帽子和下颌随关节移动。用 [measure_cast.py](measure_cast.py) 重算中性头身比前，需要本机已准备好的角色基础网格。旧冬装对照表还需要当时保留的两个版本的测量缓存。
- [winter_fit.py](winter_fit.py) 参与生成 10 套街头和 6 套车厢服装。衣袖宽度、胸廓和腰身分别处理。修改共用参数后应重建两组服装。接待厅三人的独立版型见 [admit_cloth.py](admit_cloth.py)。
- [proportions.gd](../../tests/proportions.gd) 用相同相机和标尺取景。与旧图比较时先看两脚和座位接触位置，再看外套、围巾、行李和手腕。衣物最宽处包含袖笼、衬里和姿势造成的空隙，不能当作骨性肩宽。

## 重建脸部

本机已有 `.work/heads7/` 的数据缓存。头部网格及动作权重由 [head_sculpt.py](head_sculpt.py) 生成，头发和面部毛发由 [groom.py](groom.py) 生成。下面的两条命令不联网。头部使用独立的 HFD3 格式，读取者是 [head_bake.gd](head_bake.gd)。

~~~powershell
& .\.work\venv\Scripts\python.exe -B -X utf8 tools\people\head_sculpt.py
& .\.work\engine\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/people/head_bake.gd
~~~

新工作目录还需要 [head_sources.py](head_sources.py) 所列版本的头部源数据、[head_basis.py](head_basis.py) 导出的基础模型，以及 [skin_tiles.gd](skin_tiles.gd) 列出的六张 CC0 贴图。构建器把头部单独切出并生成颜色采样，完整的源贴图不会进游戏包。只打开工程或运行桌面包无需重建源数据。

[features.gd](../../world/people/features.gd) 依据场景时钟计算视线、两侧眼睑、眉间收紧、嘴角左右差异、面颊抬升和抿嘴。眼睑和睫毛共用闭合轨迹。上下唇按模型连通关系分开计算，下颌不会带着上唇往下拖，面部胡须继承邻近皮肤的权重。有近景配音时，[spoken.gd](../../world/spoken.gd)把录音进度送到角色骨架。嘴形取自[录音分析](../voice/visemes.py)的 40 Hz 张口、圆唇、闭唇数据。离线制作时用英语词的时间位置和发音词典做近似，未采集真人面部。缺少录音轨道时仍能按文字和标点演出。

## 重建衣服与手部

从工程根目录执行以下两步。第一步使用 Python 3、NumPy 和 SciPy，生成本地中间文件。第二步通过 Godot 4.6.3 将其转换为可直接加载的资源。

~~~powershell
& .\.work\venv\Scripts\python.exe -B -X utf8 tools\people\tailor.py
& .\.work\engine\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/people/bake.gd
~~~

需要单独修改一个角色时，可在第一条命令后面加角色标识。可用标识列在 [tailor.py](tailor.py) 中，如 keeper、medic、technician、traveller。转换时只替换本次生成的资源。中间文件 cast.hfm 可由脚本重新生成。

首节客车的乘客单独生成。修改 [portraits.py](portraits.py) 或 [gloves.py](gloves.py) 后，街上和车里的角色都要重新生成一次。下列命令只写入名称以 coach_ 开头的网格，并检查关节是否与现有骨架一致。

~~~powershell
& .\.work\venv\Scripts\python.exe -B -X utf8 tools\people\coach.py
& .\.work\engine\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/people/bake.gd -- --coach
~~~

接待厅的三名演员、可移动水票及账册有独立入口。使用与街景相同的工具环境，依次运行下列命令。无需为接待厅再次生成其余角色。

~~~powershell
& .\.work\venv\Scripts\python.exe -B -X utf8 tools\people\admit_stage.py
& .\.work\engine\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/people/admit_bake.gd
~~~

[接待处动作](../../world/people/admission_cast.gd) 由 14 秒的核账、递票、看票和收包动作组成。手与票角通过局部空间坐标对齐，笔尖受桌面高度约束。站在柜台前的是本地居民，玩家查询的乘车人另从战役家庭记录中查得。验证脚本见 [admit_people.gd](../../tests/admit_people.gd)。

## 尺寸与接入

- 单位是米，原点位于双脚之间的地面，向上为正 Y，正面朝负 Z。全员使用 16 个控制关节。运行时 [armature.gd](../../world/people/armature.gd) 再为左右臂各添 11 个辅助关节。绑定转换见 [arm_weights.gd](arm_weights.gd)。骨骼绑定数据来自 [shape.py](shape.py) 的 BONES 表。
- 每个角色有近、中、远三档。近景保留面部褶皱、手套、服装包边、纽扣和行李。中远景逐步去掉细部，保留头肩轮廓、背包与服装主色。同一角色切换细节时沿用原来的骨架姿势。
- 着色器从顶点颜色读取染色与材质编号，使用局部布纹坐标。积雪和冷雾按当前天气更新。票夹、工具箱和卷铺盖均是立体网格。
- [life.gd](../../world/life.gd) 负责调度。常驻人员代表各岗位，另有通勤、施工、候车和临时安置人员。画面人数随人口、画质与事件变化。人物网格不与名册中的所有居民逐人绑定。
- [street.gd](../../world/people/street.gd) 定义七处街景镜头，以米为单位给出相机位置、注视点和垂直视野。道路使用建筑与设施的简化占地规划，人物与动态车辆不参与刚体物理。
- [carriage_cast.gd](../../world/people/carriage_cast.gd) 作为首节客车的子节点使用。调用 `prepare(city_people, camera)` 配置乘客，再调用 `advance(dt, quality, inspect)`。座椅和鞋底分别对齐客车局部高度 2.277 米和 1.817 米。人物的髋、膝、脚踝和手腕都按座椅和随身物件的位置求解。九个座位是场景抽样，不对应本次登车名册的实际人数。

## 画面复核

[face_performance.gd](../../tests/face_performance.gd) 在 20 处街景对话和第七城柜台核对视线、抬头、眨眼与收口。[arm_limits.gd](../../tests/arm_limits.gd) 检查骨长、腕部扭转、肘部弯曲及相邻帧变化。用 [arm_views.gd](../../tests/arm_views.gd) 看手臂多角度，[cast_study.gd](../../tests/cast_study.gd) 检查 26 张脸的正面、侧面、说话和闭眼。单独检查室内递票时，[admit_people.gd](../../tests/admit_people.gd) 可测笔尖和票角与实物的距离。

~~~powershell
$godot = '.\.work\engine\Godot_v4.6.3-stable_win64_console.exe'
& $godot --headless --path . --script res://tests/face_performance.gd
& $godot --headless --path . --script res://tests/arm_limits.gd -- body9 --desk --strict
& $godot --path . --audio-driver Dummy --script res://tests/cast_study.gd -- 0 1 2 3 4 5 6 7 8
& $godot --path . --audio-driver Dummy --script res://tests/arm_views.gd
& $godot --path . --audio-driver Dummy --script res://tests/admit_people.gd -- verify
~~~

在工程根目录运行上面的检查，原始日志放在 `.work/logs`。动作检查使用隔离人物，光照与正常场景有差异。玩家看到的镜头以[配音短片](../../evidence/EXTREMUM-听见回风镇.mp4)和[新版对照页](../../evidence/听见回风镇.html)为准。

[people_lens.gd](../../tests/people_lens.gd) 从当值人员附近取景，记录每处鞋底参考点与地面的距离，另给出北站近景和全镇视角的帧时。测试画面保存为 evidence/people_*.png，不读取玩家进度。

~~~powershell
& .\.work\engine\Godot_v4.6.3-stable_win64_console.exe --path . --audio-driver Dummy --disable-vsync --resolution 1920x1080 --position 2800,200 --script res://tests/people_lens.gd --quit-after 745
~~~

[coach_people.gd](../../tests/coach_people.gd) 单独加载首节客车，沿窗边和过道取景，并检查鞋底与车厢地板的距离。角色近照使用独立灯光。追加 `-- --hands` 可以只核对挥手动作。

~~~powershell
& .\.work\engine\Godot_v4.6.3-stable_win64_console.exe --path . --audio-driver Dummy --disable-vsync --resolution 1920x1080 --position 2800,200 --script res://tests/coach_people.gd --quit-after 250
~~~
