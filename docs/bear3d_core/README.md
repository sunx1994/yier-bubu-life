# 双熊 3D 核心样例 · 01 交接说明

> **当前状态**　F5 打开[版本选择页](../../launcher.tscn)，两个存档分开。按 F4 切换版本，F1 返回选择页。打开[原版](../../main.tscn)或[双熊 3D](../../bear3d_phase11.tscn)按 F6 可单独运行。[实机记录](../bear3d_lab/proof/launcher/validation.log)

[回到项目规划](../../3D玩法规划与开发分工.md) · [整批任务单](Cursor.md) · [文件基线](baseline.sha256) · [测试记录](proof/validation.log)

在 `yier-bubu-life-3D` 分支的同一工作目录打开 [bear3d_core.tscn](../../bear3d_core.tscn)，Godot 按 F6 单独运行。F5 现在进入版本选择页。这个样例用固定棚拍机位检验角色外观。阶段 01 的观察室入口是 [bear3d_lab.tscn](../../bear3d_lab.tscn)，由 Cursor 扩展了固定机位、草地长椅、灯光、换装和截图工具。

## 阶段 01 Codex 复核结果

本轮保留短绒脸型和原服装轮廓，补齐了 15 根骨骼中的 `KneeL/KneeR`，让坐姿小腿和拖鞋跟随膝盖弯曲。耳朵外层、内耳、尾巴和爪垫使用独立的短绒区域贴图，布布继续保持约 3% 的体格差。站立默认间距为 2.32 m，避免两个大头在正面机位贴住。坐姿的长椅间距为 2.24 m，背包经过靠背净空检查。

- [最新双熊正面](proof/v2/pair_front_spaced.png) · [对望](proof/v2/pair_look.png) · [坐姿正面](proof/v2/sit_front.png) · [坐姿左前 45°](proof/v2/sit_left45.png)
- [耳朵短绒近景](proof/v2/ear_fur.png) · [尾巴和背面短绒](proof/v2/tail_fur.png) · [复核日志](proof/v2/validation.log)
- `BEAR_CORE PASS / 581 checks`，观察室 `BEAR_LAB PASS / 13292 checks`，安全导出和资源检查均通过。复核新增了真实蒙皮顶点的坐姿接触检查。

观察室仍是阶段 01 的独立实验入口，F5、原版场景和旧存档没有接入。阶段 01 人物优化已经正式收尾，阶段 02 还没有开始。

![Godot 实机，B 短绒，双熊同屏](proof/pair_b.png)

[同机位 A](proof/pair_a.png) · [基础玩偶](proof/base.png) · [混搭和共用姿势](proof/pose.png) · [背面](proof/back.png) · [双熊侧前方](proof/three_quarter.png) · [一二近景](proof/yier_face.png) · [布布近景](proof/bubu_face.png) · [一二左前 45°](proof/yier_45.png) · [原始 Blender 对照](../../art_src/bear_plush/renders/09_detail_left45.png)

| 键 | 样例行为 |
| --- | --- |
| 1、2 | 分别切换一二、布布的基础玩偶和整套睡衣 |
| B | 在 A 轻量对照和 B 实时短绒之间切换，默认 B |
| T | 同时应用或撤销抬手、歪头的静态姿势 |
| 空格 | 循环双熊微转、正面、45°、背面、侧面 |
| Esc | 退出这个独立样例 |

## 本机复现

在仓库根目录执行。当前工作区已导入，首次在其他目录打开或重新导出 GLB 后，先让 Godot 完成资源导入。引擎扫描项目可能补写旧脚本旁的 `.uid`，交付前单独核对。

```bash
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
"$GODOT" --path . --headless --import
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy res://bear3d_core.tscn
```

第一条测试检查骨骼、换装、独立材质与按键处理。第二条需要图形窗口，额外采集实机图与短时帧间隔。输出写入新临时目录，避免覆盖交接图。每次都要看退出码、日志中的错误和最后的 PASS 标记。

```bash
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$(mktemp -d)"
"$GODOT" --path . --headless --script res://tests/bear3d_core/check.gd
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --quit-after 400 --script res://tests/bear3d_core/check.gd -- "$OUT"
printf '%s\n' "$OUT"
```

### 原始核心交接时的验证记录（历史）

- Godot 4.8 stable，GL Compatibility，macOS，AMD Radeon Pro 5300M，1280 × 720，4× MSAA。直接运行独立场景正常退出，默认主场景、旧游戏脚本、原始美术和玩家档案未改。
- 这组数字记录核心首次交接时的 569 项无窗口断言和 589 项图形断言。当前复核数字见上方，已增加膝关节、区域短绒和观察室蒙皮接触检查。
- 双熊 B 档静态同屏，20 帧预热后记录 120 个帧间隔，工程上限 60 FPS，平均约 60 FPS，P95 为 17.55 ms，最高 18.60 ms。这是短时观察，没有测公园、城市、C 档、自由镜头或长时稳定性。
- 这组记录是固定机位的 A/B 原型。当前观察室已经有 C 档、星星图案、独立换装和静态坐姿，但连续步态仍留到阶段 02。

## 给开发者的接口

[角色脚本](../../scripts/bear3d_core/bear.gd)与[棚拍样例](../../scripts/bear3d_core/studio.gd)分离。推荐新建自己的 Node3D 场景，只实例化角色，独立管理摄像机、灯和地面。样例地面的接触阴影为两个固定站位设计。

```gdscript
const Bear = preload("res://scripts/bear3d_core/bear.gd")
func _ready() -> void:
    var actor := Bear.new("bubu")  # 或 "yier"
    add_child(actor)
    actor.set_outfit(true)
    actor.set_slot("Pack", false)
    actor.set_slot("Top", false)
    actor.set_detail(true)
    actor.set_hello(true)
```

- Godot 中 +Y 向上，造型正面朝 +Z，脚底约为 Y=0。两只熊在相同缩放下头顶高度比约 1.03。每只熊使用独立 Skeleton3D 和材质覆盖，网格资源可以共享。扩展时不要直接改共享 Mesh。
- `actor.rig` 含 15 个同名骨骼及挂点，新增 `KneeL/KneeR` 用于坐姿折叠。Root、Spine、Head、Tail、ArmL/R、LegL/R、KneeL/R 控制身体，GripL/R、Seat、HatAnchor、PackAnchor 用于对齐。`anchor(name)` 返回世界变换，`rotate_joint(name, degrees)` 以静置姿势为基准设置骨骼局部欧拉角。骨架由 Blender 导入，局部轴与世界轴不同。右臂抬起示范见 `set_hello`。当前为分件刚性权重，连续步态与牵手约束在阶段 02 处理。
- `actor.parts` 按 MeshInstance3D 名称访问。统一调用 `set_slot(slot, enabled)`，槽位为 Top、Pants、Shoes、Pack。Top 包括原版袖口露出的爪子，BareTop 对应整只手臂。BarePants、BareShoes 填补裤腿和鞋内的身体。脱掉上衣时在 Belly 与 Tucked 两种腹部之间按裤装自动切换。Body 保留头、五官、耳、尾。单独隐藏 Top 会绕过这些规则。
- `actor.materials` 以 Cheeks、Plush、Cotton、Leather、Beads、Stitch 区分表面。[着色器](../../scripts/bear3d_core/velour.gdshader)读取线性顶点色，包含染色和局部接触阴影。A 为简化对照，B 开启纹理、毛流法线偏转和绒光。头部 B 另有一个偏移 0.005 的薄轮廓层。C 档可以在自己的角色实例中扩展 Cheeks 的 next_pass 或另设局部网格。返回 B 时恢复原材质及薄层，回到 A 时移除附加层。
- [nap.png](../../assets/bear3d_core/nap.png) 是 2048 × 1024 的线性数据，来自一二脸部 261,000 条原始毛发。R 是以 0.5 为中心的纹理明暗，GB 经乘二减一得到梳毛方向，导入后 V 反向，A 表示毛长，眼口处降低。禁止颜色转换和透明预乘，保留 mipmaps。脸部用实际投影，其他部位暂以重复采样模拟，分部位烘焙留给下一轮。
- 入口调用 `frame_pair(0..4)` 和 `frame_at(target, height)`。对照图用正交相机，双熊 X 为 ±1.265，目标高度 1.425，正交尺寸 3.72，镜头偏移 (0, 1.405, 10)。C 档和新机位可以在新场景里独立实现。

## Blender 源件与导出

现有 GLB 和贴图已可直接使用。原件为 [bear_plush_static.blend](../../art_src/bear_plush/bear_plush_static.blend)，与制作时临时副本的 SHA-256 均为 `b500b39e728b5d64946d996041556660c954a3c602e16521dbb2cee875781b12`。[提取脚本](../../art_src/bear3d_core/bake_pile.py)按脸部局部坐标提取毛流。[导出脚本](../../art_src/bear3d_core/export_pair.py)简化网格、补齐身体、变形布布、烘焙顶点接触阴影并输出骨架和分件。

以下命令在临时目录重建用于对照。复制脚本保留脚本相对目录，避免默认输出覆盖工程的核心资产。可选地在导出命令最后追加 `-- --rigs "$TEMP_ROOT/rigs"`，获得可编辑的简化骨架副本。该副本只用于查看几何和绑定，绒面最终效果以 Godot 的着色器为准。

```bash
BLENDER="/Applications/Blender.app/Contents/MacOS/Blender"
TEMP_ROOT="$(mktemp -d)"
mkdir -p "$TEMP_ROOT/art_src/bear3d_core"
cp art_src/bear_plush/bear_plush_static.blend "$TEMP_ROOT/source.blend"
cp art_src/bear3d_core/*.py "$TEMP_ROOT/art_src/bear3d_core/"
"$BLENDER" -b --factory-startup --disable-autoexec "$TEMP_ROOT/source.blend" --python-exit-code 1 -P "$TEMP_ROOT/art_src/bear3d_core/bake_pile.py"
"$BLENDER" -b -t 4 --factory-startup --disable-autoexec "$TEMP_ROOT/source.blend" --python-exit-code 1 -P "$TEMP_ROOT/art_src/bear3d_core/export_pair.py"
ls -lh "$TEMP_ROOT/assets/bear3d_core"
```
