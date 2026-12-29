# 阶段 02.b · Cursor 动作表现与验证任务单

## 交接背景

Codex 已完成阶段 02.b 的核心首例。独立入口是 `bear3d_phase2b.tscn`，包含阶段 02.a 的走动基础，以及 G 牵手、E 拥抱、Tab 切换主控和 R 重置。阶段 01 与 02.a 已通过，2D 主玩法仍保持独立。

先阅读：

- 根目录 `3D玩法规划与开发分工.md`
- `docs/bear3d_lab/交付报告.md`
- `docs/bear3d_lab/proof/phase2b/validation.log`
- `scripts/bear3d_lab/couple_controller.gd`
- `scripts/bear3d_lab/phase2b.gd`
- `scripts/bear3d_lab/actor.gd`
- `tests/bear3d_phase2b_check.gd`

## 本轮目标

快速验证牵手和拥抱的实机观感，修复常规动作表现和取景问题。保留 Codex 的状态、距离、切换主控和重置规则。

### 可以修改的范围

- `scripts/bear3d_lab/couple_controller.gd`
- `scripts/bear3d_lab/phase2b.gd`
- `scripts/bear3d_lab/phase2b_hud.gd`
- `scripts/bear3d_lab/actor.gd` 中的互动姿势参数
- 新增阶段 02.b 专用的截图或验证脚本
- `docs/bear3d_lab/proof/phase2b/`
- `docs/bear3d_lab/交付报告.md`

### 必须保持不变的范围

- 不修改 `main.tscn`、`project.godot`、原版 2D 玩法、手机、存档和默认启动方式
- 不进入电动车、汽车、城市、工作任务或 2D 接入
- 不删除或覆盖 `docs/bear3d_lab/proof/wrap/` 和 `docs/bear3d_lab/proof/phase2a/`
- 不提交或推送 Git

## 具体任务

1. 运行 `bear3d_phase2b.tscn`，检查 G 牵手、WASD 走动、转向、Shift 奔跑、Tab 切换主控和 G 结束互动。
2. 检查牵手时两只熊的手爪高度、身体间距、脚步同步、背包和衣服穿插。发现模型或遮挡问题时记录复现步骤，按小范围参数修复。
3. 检查 E 拥抱、再次按 E 结束、拥抱时镜头是否能同时看清两只熊的脸和手臂。不要用隐藏角色或瞬移掩盖遮挡。
4. 检查牵手状态下切换主控，再走过低墙、树块和花坛。确认另一只熊不会落后或跳位。
5. 补充至少四张 1280×720 截图，覆盖自由同行、牵手、牵手转弯或切换主控、拥抱。窗口支持时再补一张 1120×630。
6. 运行 `tests/bear3d_phase2b_check.gd`、`tests/bear3d_phase2_check.gd`、`tests/bear3d_core/check.gd` 和 `tests/bear3d_lab/check.gd`。如果新增检查，报告中写明实际总数。

## 交付内容

更新 `docs/bear3d_lab/交付报告.md`，增加阶段 02.b Cursor 小节，并在 `docs/bear3d_lab/proof/phase2b/` 保存截图和验证日志。报告写明实际修改文件、测试数字、证据路径和未解决问题。

完成后不要进入阶段 03，也不要接入 2D。把结果交回 Codex review。
