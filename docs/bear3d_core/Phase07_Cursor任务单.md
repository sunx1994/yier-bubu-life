# 阶段 07 · 双熊通勤与原版室内接力

[规划](../../3D玩法规划与开发分工.md) · [试玩入口](../../bear3d_phase7.tscn) · [核心回放记录](../bear3d_lab/proof/phase7/core/validation.log) · [交付报告](../bear3d_lab/交付报告.md)

## 先跑一遍

打开根目录 bear3d_phase7.tscn 按 F6。原版 F5 和阶段 06 仍能单独运行。每次新开从起床开始，F3 才恢复融合档。

- 起床、洗漱、吃早餐。P 打开原版手机，3 进「双熊安排」，O 切到糖炒栗子，2 派布布接单，3 约好下班接人，P 关闭。5 号应用可分别换双熊日常装和背包。
- 出门后 1 自动前往公司。WASD 接管，鼠标拖动环绕，滚轮缩放。经过松果咖啡时按 E 可以进入原版咖啡店，离开后按 1 继续。公司门口 E 进大堂，再 E 乘电梯。用原版操作做完当天工作，老板给任务时选 1 或 2。办公室空闲时 Tab 控制街上的布布，再按返回一二。下班后 1 导航回家，E 进门，睡觉、开始新一天。
- 另一条路线在家门口保持同行，两人靠近电动车按 F 上车。W 前进，S 倒车，A / D 转弯，空格刹车，停稳后 F 下车。已分开且都空闲时，先 G 同行并等两人靠近。Tab 切乘客会刹停。骑车中收起手机要先松开油门再按。
- M 街区地图，Esc 街上暂停。动作结束、关闭面板、下车后 F2 手动保存，F3 读取。室内暂停菜单也可保存并退出。直接关窗不会自动覆盖手动档。测试时先指定临时 checkpoint.directory，见[脚本](../../tests/bear3d_phase7_check.gd)。

## 这轮交给 Cursor

1. **街区门口**。在 [doors.gd](../../scripts/bear3d_lab/hybrid/doors.gd) 按咖啡店样例补松果商场和至少一个原版商户。建议加服装店。用现有可达路边空位，距离足够分开，保留公司、回家、送单和上下车优先级。按 E 进入已有室内，到真实出口离开后回同一街区位置，停车点不变。给新地点加招牌、地图标记、近门提示和门外落点验证。不要替换原版地图，不要把 2D 像素当 3D 米数。
2. **手机和表现**。完善 hybrid/phone.gd 和 hybrid/hud.gd 的双熊行程、日历摘要、地图标记、日常装和情侣装预设。保留原版聊天、邀约、日历与未读标记。复用现有穿戴开关，避免重复购买、给原版凭空发商品，或卸掉另一只熊的背包。补充一二在室内时布布在哪里、两人分账、骑车中不能换装/存档的提示。逐项记录原版缺少布布、双人或服饰图层的动作和机位，先保留原版镜头。上一轮手动取餐后的提示也请改掉，phase6_hud.gd 里备餐、等候、坐班优先于手动 E 提示。当天已送达后避免显示仍可接单。
3. **回归和取证**。新增 tests/bear3d_phase7_wrap.gd，覆盖 1120×630、1280×720，键盘和真实点击测进出门、室内外切人、地图与手机拦截、接单与改预览、两套衣柜及跨天、原版同事同行和周五邀约、周末去商场、楼层和店内读档、离店后找车。至少实走一轮住宅 → 3D → 公司 → 原版工作 → 回家，另一轮双人骑车和购物。保留 06 的历史性能记录，首开细雨卡顿只在复现时另记。不要传送过关或放宽原断言。

## 接口与边界

- [phase7.gd](../../scripts/bear3d_lab/phase7.gd) 统一派发输入和进出门。Doors.nearby(day) 返回原版 shop_catalog.gd 的店铺 ID 或 mall。商户入口使用 store.depart，离开时 venue_changed 对齐视图。商场内 M 留给原版楼层导览。可为 07 加独立装饰子节点，仅展示，避免挡路。若遇到旧版同事邀约需新规则，保留复现交 Codex，不直接改原版。
- c.life 是原版日期、班次、室内工作和金币的唯一来源，c.district.day_state 管理两只熊的位置、送餐、接人和室外时钟。换人不会替代同事 flags.partner。恢复进度后重新取引用。读档区分正在送的 order_id 和待选 preview。室外到 23:59 仍能走路，睡觉后「新的一天」才换日。
- 可改 hybrid/doors.gd、hybrid/phone.gd、hybrid/hud.gd、phase6_hud.gd 的上述提示、07 装饰子节点、独立测试和报告。勿改原版、主入口、双熊模型、驾驶、导航、时钟、结算、存档、原测试、核心证据与基线。能力不足的接口请附复现，继续其他工作。不上阶段 08，不提交、不推送。

## 复测与交回

从工程根目录运行，GODOT 指向 Godot 4.8 可执行文件。图形用例要有窗口，结果写入独立位置。

~~~sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$(mktemp -d)"
"$GODOT" --headless --path . -s tests/bear3d_phase7_check.gd
"$GODOT" --path . --audio-driver Dummy --resolution 1280x720 -s tests/bear3d_phase7_check.gd -- "$OUT/core"
"$GODOT" --path . --audio-driver Dummy --resolution 1120x630 --fixed-fps 60 -s tests/bear3d_phase7_input.gd
"$GODOT" --headless --path . -s tests/bear3d_phase6_check.gd
"$GODOT" --headless --path . -s tests/bear3d_phase6_wrap.gd
"$GODOT" --headless --path . -s tests/run.gd
"$GODOT" --headless --path . -s tests/phone.gd
"$GODOT" --path . --audio-driver Dummy --resolution 1120x630 -s tests/hq_input.gd
shasum -a 256 -c docs/bear3d_core/baseline.sha256
~~~

把精选证据和日志放 docs/bear3d_lab/proof/phase7/wrap/。交付报告追加「阶段 07 Cursor 交付」，列文件、通过项、基线差异、未测项、复现与需 Codex 处理的核心问题。保留旧报告及 core/。不把运行提前退出、没有最终结果或伴有脚本错误的测试算作通过。
