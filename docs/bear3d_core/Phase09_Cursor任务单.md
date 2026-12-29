# 阶段 09 · 双熊住宅收尾

[试玩场景](../../bear3d_phase9.tscn) · [按键回放](../../tests/bear3d_phase9_check.gd) · [全屋实机](../bear3d_lab/proof/phase9/core/home.png) · [验证记录](../bear3d_lab/proof/phase9/core/validation.log)

先核对工作区和 `shasum -a 256 -c docs/bear3d_core/baseline.sha256`。保留未提交文件。打开 bear3d_phase9.tscn 按 F6，E 起床进入卧室。WASD 走动，Shift 跑，V 循环跟随、近景、全屋，Tab 换熊，E 就近互动，G 递蛋，P 手机，空格暂停，K 切换原版住宅。F2 / F3 仅用 09 档。

## 本轮请完成

1. **细化住宅**　在 scripts/bear3d_lab/home/ 新增 decor.gd，由 layout.gd 挂载。卧室补床品、书桌和小摆件，客厅补沙发、电视柜、玄关电话和门牌，浴室补镜子、毛巾和洗漱物品。统一现有厨房配色，检查傍晚灯光和全屋切墙。优先贴墙或放在已有家具表面，不改变碰撞、家具位置和过道。保留家庭已购家具的原版效果，装饰不解锁能力。
2. **提示**　完善 home/bar.gd。明确当前熊、手中物品、活动可用条件、布布外出时 Tab 的去向、早间电话小事和夜间邀请。复查 1120×630、1280×720 三种镜头的提示遮挡。列出继承自厨房的过时提示，必要时仅在 09 显示层改写。不要在 UI 重算日程。
3. **回归**　新增 tests/bear3d_phase9_wrap.gd 和独立窗口输入测试。用按键走到目标，覆盖双向递蛋、隔墙拒递、椅边错身、转镜贴墙、暂停及按住方向切场景。验证 3D 做饭与 2D 用餐双向衔接、泡澡、电脑、看书翻完及取消、电话、周末出门、换日、布布派单与接人、独处及远端冷读档。检查一次性奖励与双熊落点。准备数据单列。补跑 08、07 和原版 run / phone / hq_input。只用临时档，保留已有断言。
4. **证据**　精选日夜全屋、各房间、远端切换和两种分辨率的截图及日志写入 docs/bear3d_lab/proof/phase9/wrap/。另测正常帧率，固定步长回放只用于逻辑验证。追加[交付报告](../bear3d_lab/交付报告.md)，列出文件差异、结果、未测项和核心问题最小复现。

只改上述布景、显示、新测试与交付资料。冻结 phase9.gd、home/room.gd、布局碰撞和交互点、既有测试、旧阶段、双熊模型、经济、日程、存档、原版入口、core 证据和基线。不要提交、推送或开启下一阶段。

## 复测核心

```sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$(mktemp -d)"
"$GODOT" --headless --path . --fixed-fps 60 --audio-driver Dummy -s tests/bear3d_phase9_check.gd
"$GODOT" --windowed --resolution 1280x720 --path . --fixed-fps 60 --audio-driver Dummy -s tests/bear3d_phase9_check.gd -- "$OUT/house"
```
