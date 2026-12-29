# 阶段 03 · Cursor 收尾任务单

本轮只做独立场景 `bear3d_phase3.tscn` 的视觉、按键与回归。先读[本次检查记录](../bear3d_lab/proof/phase3/core_fix/validation.log)和[交付报告](../bear3d_lab/交付报告.md)。上一轮建筑和道路占位已完成，沿用现有资产。无需重建模型。

## 需要完成的四项

1. **白天保留短绒。** 在 `scripts/bear3d_lab/phase3.gd` 中，双熊换装和星星设置完成后，复用 `lab.gd` 的日间参数，两只熊都调用 `apply_light_response(0.0, 0.0, 0.74, 0.82)`。使用相同的重置机位对比 [start_day.png](../bear3d_lab/proof/phase3/core_fix/start_day.png)。1280×720 时，一二额头 x=487..603、y=210..277（含端点）有 7666/7956 像素的 RGB 三通道均 ≥254。用 `art_src/bear3d_lab/count_white.py` 的 `count_white(path, rect)` 传入此区域，目标接近 0，记录前后数字并目检额头、脸颊和布布的暖棕色。不要改全局灯光、角色材质或机位来通过检查。
2. **分开后退和截图。** 仅移除阶段 03 的 `KEY_S` 截图分支。S 正常后退，F8 单击保存一张，长按不重复。确认 H、R、Tab、E 和右下角或底部提示仍与操作一致。验证时比较截图目录前后差异，保留用户已有截图。
3. **对齐桥面、栏杆和道路。** 在 `city_world.gd` 仅调整外观。按 `RIVER_Z`、`RIVER_WIDTH` 等常量将桥面、两侧护栏和立柱延伸至两岸，覆盖 z=-6.1 至 -0.7。消除公司侧与 `MainRoadS` 之间约 0.70 米的草缝，检查两端人行道、标线和水面，避免重叠闪烁和沿河假通路。保留现有通行宽度和河岸阻挡。
4. **显示地点和入口。** 四个 `ArrivalRing` 顶面目前只有 0.025 米，低于路面、斑马线或桥面。让提示贴合各处最高路面且不闪烁，避免整块色片盖住道路。保留路中央标记和真实门前两种到达方式。酌情移动挡脸的路牌、绿植，调高或缩短咖啡店雨篷，参考 [wall_camera.png](../bear3d_lab/proof/phase3/core_fix/wall_camera.png)。不做精细建模和全地图遮挡重做。

## 验证与交回

- 保留现有断言，可在 `tests/bear3d_phase3_check.gd` 追加检查或新建阶段 03 专用测试。覆盖桥面接缝、四个提示高度、日间短绒、S 和 F8。原有定点图可保留，另用连续移动验证，禁止把角色直接放到目标点代替通关。
- 从住宅出发，Shift + W 跑到咖啡店，按 E、Tab，布布继续过桥到公司，各按 E。终点重复 E 保持完成，S 回家，R 重置。再测一次两侧桥栏、贴墙转向、咖啡店和公司门前 E。可用 Godot 输入事件回放。两种窗口检查 HUD 和 H 隐藏效果。
- 结果全部写入新目录 `docs/bear3d_lab/proof/phase3/wrap/`，图形脚本用 `--` 后的绝对目录传入输出路径。交付日间同机位、两个分辨率的界面、连续移动到咖啡店、过桥、终点、桥面两端与贴墙画面，附验证日志。保留旧图和 `core_fix/`。
- 复跑 `tests/bear3d_phase3_check.gd`（当前无窗口 130，图形 142），并回归 `tests/bear3d_phase2b_check.gd`（35）、`tests/bear3d_phase2_check.gd`（34）、`tests/bear3d_core/check.gd`（581）、`tests/bear3d_lab/check.gd`（13296）。检查进程退出、PASS 和错误日志，按实际新增断言记录数字。若工具会刷新资源清单时间戳，请在临时副本中运行。
- 在 `docs/bear3d_lab/交付报告.md` 追加「阶段 03 Cursor 收尾」，写明改动、测试、截图、前后数字、遗留与最短复现。用 `docs/bear3d_core/baseline.sha256` 核对交接前后差异，列出新增文件，不重写基线。

## 保持不变

仅改阶段 03 的场景外观、HUD、日间响应、截图快捷键、对应测试与交付材料。保护 `city_navigation.gd`、`walk_controller.gd`、`walk_camera.gd`、`couple_controller.gd`，保留 `city_world.gd` 的碰撞与门前判定和 `phase3.gd` 的路线状态。出现核心问题时，留下复现交 Codex 处理。不要改原版、F5、存档、手机、项目设置、GLB 或旧阶段证据。不要提交或推送 Git，不启动阶段 04。交回后由 Codex 快速复核。
