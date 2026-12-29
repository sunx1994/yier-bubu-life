# 阶段 03 · Cursor 城市路线视觉与验证任务单

## 交接背景

Codex 已完成阶段 03 的城市路线核心骨架。独立入口是 `bear3d_phase3.tscn`，包含住宅、松果咖啡、滨河大桥和公司入口四个地点节点，以及道路、路缘、建筑占位、路线目标和到达判定。

先阅读：

- 根目录 `3D玩法规划与开发分工.md`
- `docs/bear3d_lab/交付报告.md`
- `docs/bear3d_lab/proof/phase3/validation.log`
- `scripts/bear3d_lab/city_world.gd`
- `scripts/bear3d_lab/phase3.gd`
- `tests/bear3d_phase3_check.gd`

## 本轮目标

把城市路线骨架变成可辨认的小镇到公司路线样例。重点是视觉、地标、入口和批量检查，保留路线状态和碰撞接口。

### 可以修改的范围

- `scripts/bear3d_lab/city_world.gd`
- `scripts/bear3d_lab/phase3.gd`
- `scripts/bear3d_lab/phase3_hud.gd`
- 新增阶段 03 专用城市装饰脚本和验证脚本
- `docs/bear3d_lab/proof/phase3/`
- `docs/bear3d_lab/交付报告.md`

### 必须保持不变的范围

- 不修改 `main.tscn`、`project.godot`、原版 2D 玩法、手机、存档和默认启动方式
- 不进入电动车、汽车、工作任务或 2D 接入
- 不覆盖阶段 01、02.a、02.b 的证据目录
- 不提交或推送 Git

## 具体任务

1. 运行 `bear3d_phase3.tscn`，确认路线顺序是住宅、松果咖啡、滨河大桥、公司入口。
2. 把三个建筑占位改成简洁可辨认的外观，补充店牌、公司入口、桥边护栏、绿植、路灯和少量路面标线。
3. 检查双熊从家走到咖啡店、过桥、到公司入口的路线。确认地点标记不挡角色，镜头转动后地标仍能辨认。
4. 检查建筑和桥边碰撞，不要让路线被装饰物封死，也不要用关闭碰撞来掩盖穿墙。
5. 补充至少四张 1280×720 截图，覆盖住宅、咖啡店、桥、公司入口。窗口支持时再补一张 1120×630。
6. 运行 `tests/bear3d_phase3_check.gd`、`tests/bear3d_phase2b_check.gd`、`tests/bear3d_phase2_check.gd`、`tests/bear3d_core/check.gd` 和 `tests/bear3d_lab/check.gd`。

## 交付内容

更新 `docs/bear3d_lab/交付报告.md`，增加阶段 03 Cursor 小节，并在 `docs/bear3d_lab/proof/phase3/` 保存截图和验证日志。报告写明实际修改文件、测试数字、证据路径和遗留问题。

完成后不要进入车辆、工作任务或 2D 接入。把结果交回 Codex review。
