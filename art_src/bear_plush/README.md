# 打工熊的一天 · 短绒小熊

游戏主工程为本仓库的 `project.godot`。本目录包含下列 Blender 4.5 工程和重渲脚本。

| 文件 | 用途 |
| --- | --- |
| [bear_plush_static.blend](bear_plush_static.blend) | 静态模型、短绒、材质和棚拍相机 |
| [motion_27/bear_plush_27.blend](motion_27/bear_plush_27.blend) | 27 个时间轴标记，320 × 320 透明角色图，脚底锚点为 (160, 300) |
| [plush_work.blend](plush_work.blend) | 24 帧办公室近景，12 fps，1088 × 612，保留眨眼和抬头核对 |
| [wash.blend](wash.blend) | 刷牙与擦脸，含浴室、牙刷、泡沫、手巾，20 帧，10 fps |
| [scooter_plush.blend](scooter_plush.blend) | 保留电动车原有车轮与脚踏位置，侧、背、正三向骑行和停车姿势 |

旧的 `art_src/bear.blend`、`work_shot.blend`、`office_motion.blend` 和 `food_motion.blend` 仍供原有烘焙流程使用。直接运行原建模脚本可能覆盖部分运行时资源。短绒版本重出图时使用下方对应的命令。

## 建模与动作制作

从当前仓库根目录运行脚本。所有制作输入都跟随仓库，换目录后无需再找另一个工程。游戏使用 `assets/` 中的成品图，`art_src/.gdignore` 让 Godot 跳过源文件。

- **改外形**。直接编辑 `bear_plush_static.blend`。想看短绒是怎么做的，可以按顺序打开 [work](work/) 里的 9 个阶段。对应的 [process](process/) 脚本依次为 `base.py`、`diagnose.py`、`shape.py`、`refine.py`、`face.py`、`fabric.py`、`groom.py`、`nap.py`、`finish.py`。第一步读取 `art_src/bear.blend`，后续步骤读取上一步的模型。第 01 步只出对照图，第 02 步保存白模。
- **改动作**。直接打开 `motion_27/bear_plush_27.blend`，按时间轴标记选择姿势。只重出图请用下方的 `render.py`。坐姿和打字的脚踝调整已包含在 `animate.py` 中。
- **改办公室动作**。当前工作特写使用 `plush_work.blend` 和 `close.py`。另保留 [按键动作](office_fix/tools/keystrokes.py) 和 [桌面餐具处理](office_fix/bowl/bowl.py) 的 Blender 制作脚本，供调整手爪、键盘和餐具时参考。

### 从第 09 阶段重建

以下命令会**覆盖静态模型和动作工程**。请在副本里运行，避免清掉手工修改。修改第 09 阶段造型时同步更新 `renders/09_detail_front.png` 和 `renders/09_detail_left45.png`，发布脚本会把两张预览封装进模型。

```bash
set -e
P=art_src/bear_plush
A="$P/motion_27"
"$BLENDER" -b "$P/work/09_detail.blend" --python-exit-code 1 -P "$P/process/publish.py" --
"$BLENDER" -b art_src/bear.blend --python-exit-code 1 -P "$A/tools/prepare.py" --
"$BLENDER" -b "$P/bear_plush_static.blend" --python-exit-code 1 -P "$A/tools/animate.py" --
"$BLENDER" -b "$A/bear_plush_27.blend" --python-exit-code 1 -P "$A/tools/check_export.py" --
```

`check_export.py` 检查 27 个姿势、相机、显隐和脚底位置，并写入 `work/verified.json`。它不会触发渲染。可选的出图验收使用装有 Pillow 和 NumPy 的 Python。将 27 张待验 PNG 放在 `motion_27/png/`，依次运行 `motion_27/tools/` 中的 `sheets.py`、`layout.py`、`acceptance.py`。最后一步会按 `motion_27/work/original.sha256` 检查本次合并时的模型和已安装资源。后续主动替换这些文件时，先确认变更再更新校验清单。

## 游戏内的分工

- `assets/bear` 根目录的 27 张 PNG 直接来自确认过的模型。室内横向移动使用 `assets/motion/stride` 的 8 帧无背包变体。街道和室内的原始大小、脚底定位与运动逻辑沿用本项目配置。
- `scripts/hq_view.gd` 在工作和补做任务中使用 `assets/hq/typing`。按键位置按 `hq.gd` 的地面投影和 `hq_desks.py` 的键帽坐标求解。游戏仍用三个部门各自的前景遮挡。
- 现有 `acting.gd` 按相同节拍装载 `assets/shots/work_0001.jpg` 到 `work_0024.jpg`。近景中的手爪按真实键面高度交替抬落。桌面道具在工作时保留。
- 单人和邀请同事吃午饭都走 `assets/hq/lunch`。茶水间圆桌本身只有杯子和绿植，面碗只在角色手中。该片段保留夹面、吸面和放下筷子。居家、商店的餐食动作独立播放。
- `scripts/plush_regions.gd` 提供这 107 个姿势的外套、围巾和帽子坐标，另有 `scripts/sequence_regions.gd` 为下表前两行的 295 个姿势提供对应图层。换装以姿势键优先，背对镜头且围巾被背包完全遮住的 5 个姿势使用空图层。

## 本地重出图

从游戏根目录运行。下例用 Bash，`BLENDER` 和 `GODOT` 分别指向本机可执行文件。只读检查会在 motion_27/work 中更新脚底测量。角色帧先写入本地临时目录，检查完成后再按需安装。

```bash
set -e
P=art_src/bear_plush
M="$P/motion_27/bear_plush_27.blend"
mkdir -p "$P/local/shots" "$P/local/base" "$P/local/after" "$P/local/checks"
"$BLENDER" -b "$M" --python-exit-code 1 -P "$P/motion_27/tools/check_export.py" --
"$BLENDER" -b "$M" --python-exit-code 1 -P "$P/motion_27/tools/render.py" -- ../local/base 48
for clip in typing lunch stride; do
    "$BLENDER" -b "$M" --python-exit-code 1 -P "$P/sprites.py" -- "$clip"
done
"$BLENDER" -b "$P/plush_work.blend" --python-exit-code 1 -P "$P/close.py" -- render {0..23}
```

直接编辑 `plush_work.blend` 后用上面的 render 命令即可。要从原工作特写重新搭建场景，使用 `workstation.py -- save` 读取 `art_src/work_shot.blend`，再对生成的 `plush_work.blend` 执行 `close.py -- adjust`。这两步会覆盖当前工作特写源文件。夹面动作的 `meal.json` 由 `meal_keys.py` 读取 `art_src/food_motion.blend` 导出。

换装烘焙会跳过已有缓存。模型变更后将 local/garments 中对应片段的旧缓存移到备份目录。下方 cp 和 install.py 将替换对应运行时贴图，pack.gd 更新短绒服饰图集。

```bash
"$BLENDER" -b "$P/plush_work.blend" --python-exit-code 1 -P "$P/wear.py" -- close {0..23}
for clip in typing lunch; do
    "$BLENDER" -b "$M" --python-exit-code 1 -P "$P/wear.py" -- "$clip" {0..23}
done
"$BLENDER" -b "$M" --python-exit-code 1 -P "$P/wear.py" -- stride {0..7}
"$BLENDER" -b "$M" --python-exit-code 1 -P "$P/wear.py" -- still {0..26}
cp "$P/local/base/"*.png assets/bear/
python3 "$P/install.py"
"$GODOT" --path . --headless --script "$P/pack.gd"
"$GODOT" --path . --headless --import
```

## 实机验证

以下命令加载主场景前设置 `game.testing=true`，隔离个人存档。第一条记录 24 fps 的游戏窗口内容。第二条核对三个工位、服饰和同事共餐。选用空输出目录可避免覆盖上一轮采集。

```bash
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 --disable-vsync --script "$P/capture.gd" -- "$PWD/$P/local/after" full
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --script "$P/check_hq.gd" -- "$PWD/$P/local/checks"
```

本机迁移前的压缩包和大部分录像中间帧已移至[项目外备份](../../docs/项目归档.md)。`local/` 保留录像、源工程、烘焙缓存和对比脚本需要的抽样帧。重新剪辑整套旧帧或统计原帧数时，先从备份取回完整序列到独立目录。迁移前仓库基线为 `2507eac`。

## 其余短绒动作与剧情镜头

| 资源 | 数量 | 使用场景 |
| --- | ---: | --- |
| `assets/motion` 除 stride 外 | 230 | 11 组 rise、stretch、flop、type、rest、chat、sitdown、eat、coffee、bread、play。按原始 4 份动作工程的控制帧和可见性重定向，扑床顶点的耳尖留出安全空间。工位走独立的 hq 序列。 |
| `assets/staff/hold_*`、`staff/sip_*`、`diner/bite_*` | 25 + 20 + 20 | 伸手接物、端杯行走、拿铁和用勺。按短绒脸型调整手爪、杯沿与勺尖，桌面餐盘与店员道具仍由游戏绘制。 |
| `assets/city/scooter_*` | 14 | 三向、两个眨眼和九张换装层。空车停车图无需更新。 |
| `assets/clips/wash*.jpg` | 20 | 重新制作的 808 × 352 浴室镜头。HUD 沿用 02–19 的取帧范围，保留 1.9 秒和原进度条。 |

从项目根目录在 Bash 中运行。沿用上文的 BLENDER、GODOT 与 P 变量。先备份再安装。重渲前将旧的 `local/full/frames` 和 `local/full/garments` 移到独立备份目录，脚本会跳过已有缓存。安装脚本使用 Python 3 和 Pillow。

```bash
S="$P/sequences"
clips=(rise stretch flop type rest chat sitdown eat coffee bread play hold sip bite)
blender_opts=(-b --factory-startup --disable-autoexec --python-exit-code 1)
"$BLENDER" "${blender_opts[@]}" -P "$S/extract.py"
"$BLENDER" "${blender_opts[@]}" -P "$S/motion.py" -- "${clips[@]}"
"$BLENDER" "${blender_opts[@]}" -P "$S/layers.py" -- "${clips[@]}"
"$BLENDER" "${blender_opts[@]}" -P art_src/scooter.py -- --plush
"$BLENDER" "${blender_opts[@]}" -P "$S/wash.py" -- save {0..19}
python3 "$S/install.py"
"$GODOT" --path . --headless --script "$S/pack.gd"
"$GODOT" --path . --headless --import
"$GODOT" --path . --headless --script "$S/check.gd"
```

上述骑车、洗漱命令会从脚本重新构建对应的两个短绒工程。手工修改过工程时先另存。换装图集使用 `assets/wear/seq_*`，原图集仍保留给旧工具。仅替换列出的角色图，不更改存档、交互条件、店铺结算和路由。可用 `tests/flat.gd`、`cafe.gd`、`stores.gd`、`diner.gd`、`mall.gd` 和 `city.gd` 进行游戏回归。
