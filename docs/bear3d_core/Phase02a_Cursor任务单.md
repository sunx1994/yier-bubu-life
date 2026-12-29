# 阶段 02.a · Cursor 常规打磨与验证任务单

## 交接背景

Codex 已完成阶段 02.a 的核心走动原型。当前入口是 `bear3d_phase2.tscn`，它是独立的 3D 测试场景。阶段 01 的人物、短绒材质、换装和观察室已经收尾。当前仍然没有接入 `main.tscn`、原版 2D 玩法、手机、存档或正式城市。

先阅读：

- 根目录 `3D玩法规划与开发分工.md`
- `docs/bear3d_lab/交付报告.md`
- `docs/bear3d_lab/proof/phase2a/validation.log`
- `scripts/bear3d_lab/phase2.gd`
- `scripts/bear3d_lab/walk_world.gd`
- `scripts/bear3d_lab/walk_camera.gd`
- `scripts/bear3d_lab/walk_controller.gd`
- `tests/bear3d_phase2_check.gd`

## 本轮目标

把现有走动核心打磨成可观察、可复测的 02.a 小样。重点是场景表现、镜头取景、界面和批量验证，不改变已经通过的移动规则。

### 可以修改的范围

- `scripts/bear3d_lab/phase2.gd`
- `scripts/bear3d_lab/phase2_hud.gd`
- `scripts/bear3d_lab/walk_world.gd`
- `scripts/bear3d_lab/walk_camera.gd`
- 新增阶段 02.a 专用的公园装饰脚本、材质或测试脚本
- `docs/bear3d_lab/proof/phase2a/`
- 阶段 02.a 的验证报告

### 必须保持不变的范围

- 不修改 `main.tscn`、`project.godot`、`scripts/game.gd`、`scripts/life.gd`、原版 2D UI、手机、存档和原版输入
- 不修改阶段 01 已收尾的核心人物接口，除非先记录最小复现并在报告中说明
- 不把 `bear3d_phase2.tscn` 设为默认启动场景
- 不进入牵手、拥抱、骑车、开车、正式城市、任务或 2D 接入
- 不提交或推送 Git

## 具体任务

1. **场景表现**
   - 保留当前草地、路径和碰撞障碍的功能。
   - 将低墙、树块、花坛补成简洁的公园视觉，添加少量树、长椅、路牌或路灯即可。
   - 装饰不能挡住熊的脸、脚和同伴跟随路线，也不能把可走区域做成视觉死角。
   - 优先复用阶段 01 的材质和低成本几何，避免引入大型外部模型。

2. **镜头与移动体验**
   - 检查初始镜头是否能同时看清两只熊。
   - 检查 W/A/S/D、Shift、鼠标环绕、滚轮缩放和 Tab 切换后，人物不应突然跳位或被障碍物遮死。
   - 如果发现镜头距离、俯仰或障碍物取景问题，做小幅参数修正并补充复现步骤。
   - 保留 `walk_controller.gd` 的相对镜头移动、同伴跟随和碰撞规则。不要用瞬移或关闭碰撞来掩盖问题。

3. **界面细节**
   - 保留当前操作提示和主控状态。
   - 可补充当前速度、步行/奔跑、障碍物测试区或重置提示，但不要做正式手机界面。
   - 窗口缩放到 1120×630 和 1280×720 时都要可读。

4. **自动验证与实机证据**
   - 运行 `tests/bear3d_phase2_check.gd`，保持 `BEAR_PHASE2 PASS / 18 checks` 或在新增检查后写明新总数。
   - 回归运行 `tests/bear3d_core/check.gd` 和 `tests/bear3d_lab/check.gd`。
   - 做至少三张 1280×720 截图，覆盖初始双熊、移动/障碍物、Tab 切换主控。
   - 如果本机支持，补一段短的操作记录或逐帧截图。没有 ffmpeg 时保留 PNG 序列即可。
   - 检查阶段 01 的 `docs/bear3d_lab/proof/wrap/` 没有被覆盖。

## 交付内容

请更新或新增：

- `docs/bear3d_lab/交付报告.md`，增加“阶段 02.a Cursor 打磨”小节
- `docs/bear3d_lab/proof/phase2a/` 下的截图和验证日志
- 如需说明未解决问题，在报告中列出文件位置、复现步骤和是否阻塞

报告必须明确写出：

- 仍是独立 3D 测试场景
- `main.tscn`、2D 玩法、手机和存档没有接入
- 已运行的测试命令和实际 PASS 数字
- 当前还没有牵手、拥抱、骑车、开车、城市和任务系统

完成后不要进入阶段 02.b。只把修改范围、测试结果、证据路径和遗留问题交回，等待 Codex review。
