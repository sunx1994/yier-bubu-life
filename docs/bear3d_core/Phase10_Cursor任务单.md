# 阶段 10 · 办公室 3D 收尾

[场景](../../bear3d_phase10.tscn) · [核心回放](../../tests/bear3d_phase10_check.gd) · [全景](../bear3d_lab/proof/phase10/core/office.png) · [工位](../bear3d_lab/proof/phase10/core/desk.png)

先运行 `shasum -a 256 -c docs/bear3d_core/baseline.sha256`，保留现有工作区。F6 启动 10，E 起床，在家洗漱、玄关出门，街上按 1 去公司，E 进楼再 E 上楼。V 全景，右键拖动环绕，滚轮缩放，WASD 走路，左键点地面或任务，E 执行建议行动，C 同事，P 手机，Tab 看布布，K 同位置切换原版办公室。原版大厅、电梯、任务及社交面板继续使用。独立档为 bear_office_3d_v1.bin。

## 本轮完成

1. 在 scripts/bear3d_lab/office/ 下新增 decor.gd，从 floor.gd 的 furnish 末尾挂载。丰富电梯、会议室、老板办公室、茶水间与三部门工位，增加区域标识和桌面小物件。低墙与切墙保持一致，物品留在已有占地内。可细化同事外观和桌面摆件，保留七人的编号、位置、路径和原版出勤规则。
2. 优化 office/bar.gd 的任务标签、当前工位、操作提示和选中反馈。检查 1120×630 与 1280×720、跟随与全景，避免标签叠住角色和原版面板。保留按钮的原始动作 ID。镜头遮挡和桌椅接触有明显问题再记录。
3. 新增 tests/bear3d_phase10_wrap.gd 及独立窗口输入用例。覆盖三岗位、迟到、午餐邀请、聊天、帮忙、咖啡、老板两种选择、加薪、工作中连续输入、手机与暂停、旋转后点地和移动、K 双向切换、Tab 远端及冷读档、下班碰面、跨天。核对时间、薪资、布布订单和奖励次数。真实按键和鼠标为主，准备数据单列，不传送通关。
4. 用临时档复测 10、09、原版 hq / hq_input 与涉及的旧流程。正常帧率另测，固定步长只验逻辑。精选图、日志写 docs/bear3d_lab/proof/phase10/wrap/，在交付报告末尾追加修改文件、基线差异、通过项、未测项和核心问题最小复现。

限布景、提示、新测试与交付资料。冻结 phase10.gd、office/room.gd、checkpoint、HQ 导航与原版业务、旧场景、核心测试和证据。不改基线、不提交推送、不进入下一阶段。

## 核心回放

```sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$(mktemp -d)"
"$GODOT" --headless --path . --fixed-fps 60 --audio-driver Dummy -s tests/bear3d_phase10_check.gd
"$GODOT" --windowed --resolution 1280x720 --path . --fixed-fps 60 --audio-driver Dummy -s tests/bear3d_phase10_check.gd -- "$OUT/office"
```
