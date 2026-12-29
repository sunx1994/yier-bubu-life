# 阶段 06 · 双熊工作日与共享时间

Codex 已交付可玩的独立样例，打开 [bear3d_phase6.tscn](../../bear3d_phase6.tscn) 按 F6。[开发规划](../../3D玩法规划与开发分工.md) · [实测日志](../bear3d_lab/proof/phase6/core/validation.log) · [送餐过桥](../bear3d_lab/proof/phase6/core/crossing.png) · [接下班](../bear3d_lab/proof/phase6/core/reunion.png)

## 先试玩一轮

- 按 1 派一二去公司，3 约布布接下班。到 09:00 后按 Tab 切到布布，2 接热拿铁订单。一二工作时布布能独立去松果咖啡取餐，等 4 分钟后过桥送到公司。按键 1 和 2 指向固定角色，和当前控制谁无关。
- 默认自动走。WASD 接管主控，Shift 跑步。到标记或门口按 E 确认，途中按 E 恢复自动。Tab 换人不跳时、不搬位置，交出控制权的熊会恢复自动行动。X 可撤销当前主控签到前的通勤或取餐前的订单。不能撤销已经取到的餐。G 在空闲时分开或同行。分开后，空闲伙伴会根据时段、精力、饱食和偏好选择活动。空闲时也可以在家或咖啡店按 E 休息或加餐。
- 空格暂停，J 快进 155 游戏分钟。主控手动接管后暂停了自动赶路，快进前按 E 恢复自动或切给另一只。F2 保存，F3 读取单独实验档。H 隐藏界面，Q 画质。正式入口与存档均独立。
- 首条工作样例 09:00 开工，16:00 前可派班，17:00 结算，满班 160 熊币，迟到按实际在岗时长折算。首单 18 熊币，每个接单日限一笔，跨午夜归接单日。个人收入分别累计。以上为样例数值。
- 3 再按取消接人。有约定时布布 16:30 出发，手上有单先送完再去，18:30 失约后释放等待。已到公司的一方会等另一方，到齐且下班后恢复同行。取消不能清空工作或订单。

## Cursor 的工作

1. **扩充内容**。在 [catalog.gd](../../scripts/bear3d_lab/life/catalog.gd) 的 ORDERS 末尾增补至少两条可选订单，使用不同商户、商品、配送目的地和文案。沿用 home / cafe / office / bridge 的可达标记，可做新摊位外观。保留原首单 pine_01 和字段类型，ID 永久唯一，正整数备餐时间与报酬。按 O 循环预览下一单，2 接当前选择。保持每天限一单，增加不同工作日的选单验证。通过同一 ID 读回在途商品，不能读成刚预览的另一单。
2. **生活感与提示**。补出发、备餐、送达、接人、失约和恢复自主活动的短对话，补两人不同的日程与偏好展示。可添加读状态的独立子节点、外卖袋、到店提示和公司门口工作道具，主控手动停走时提示 E。优先让玩家看懂谁在做什么、下一步去哪。处理 1120×630 和 1280×720 的长文本、重叠、H 隐藏与读档恢复。让挥手、加餐和工作姿态自然一些，优先复用现有动作。所有新附件可移除，无额外碰撞，不写角色坐标和骨骼绑定。
3. **测试和采集**。新增独立测试，覆盖两人分别主控、同路与分开、取消通勤与订单、迟到、遇约时仍有订单、取消接人、错过约定、途中读档、跨午夜、同一天重复结算、低精力与饥饿。用两种窗口大小留存白天取餐、过桥、工资与配送费、碰面、自由活动和恢复进度的图片。验证过程中不传送过关，不覆盖玩家实验档。另用真实时间记录快进耗时、帧耗时尖峰和短时帧率，不拿固定模拟步长推算性能。
4. **补正阶段 05 证据**。修 [bear3d_phase5_perf.gd](../../tests/bear3d_phase5_perf.gd) 第 35–79 行。之前只换相机，未行驶至桥上。最后两次测试仍为 1120×630，却标为 1280×720，行驶只在采样前给油。改为真实走完同一路线、确认过桥坐标、用实际图像尺寸标记、采样内持续控制并记录位移，避免重复驱动车辆。保留旧记录，另存更正结果。复核此前记录的 307.81 ms 峰值。可一并修正 05 拍照时 G 姿势提示不可见、切轻量后细雨提示仍显示开启、咖啡店招牌叠字及公司灯牌遮窗。提示不得印进照片。此前汽车偶发停车偏差若重现，保留焦点、输入、速度与坐标，交给 Codex，勿放宽断言。

## 接口与边界

- 只读 host.life，使用 lead()、partner()、destination(p)、time_text()、event、appointment、together 与当前活动。ticks 是全局绝对时间，一分钟 20 步。读档会替换整个 life，切勿长期缓存旧引用。不要在展示脚本再推进时间、发薪、接单或写档。
- 可改阶段 06 的场景子节点、phase6_hud.gd、life/catalog.gd，新增独立的 06 装饰、文案、回归和取证脚本。上述 05 例外限 perf 脚本与 phase5_dressing.gd 的提示和门面。装饰挂现有楼体下，避免遮挡剔除遗漏。保留 street_only 开关。
- 保护 phase6.gd、life/day.gd、life/person.gd、life/slot.gd、导航、车辆、核心模型、骨骼、着色器、原检查脚本和 core/ 证据。若扩展需要更改状态、结算、存档格式或日程优先级，请交给 Codex 并说明最小复现。不要另建第二套状态。
- 不动 main.tscn、project.godot、原版 2D、手机、正式存档及基线，不接入 07，不提交或推送 Git。

## 回归与交付

从项目根目录执行。核对命令退出码、PASS、ERROR 和警告。开始前核对基线，完工后逐项解释差异。不要重写基线。

```sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$PWD/docs/bear3d_lab/proof/phase6/wrap"
mkdir -p "$OUT"
shasum -a 256 -c docs/bear3d_core/baseline.sha256
"$GODOT" --path . --headless --script res://tests/bear3d_phase6_check.gd
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --script res://tests/bear3d_phase6_check.gd -- "$OUT/replay"
"$GODOT" --path . --resolution 1120x630 --audio-driver Dummy --fixed-fps 60 --script res://tests/bear3d_phase6_input.gd
"$GODOT" --path . --headless --script res://tests/bear3d_phase5_check.gd
"$GODOT" --path . --headless --script res://tests/bear3d_phase5_wrap.gd
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --script res://tests/bear3d_phase5_check.gd -- "$OUT/regress5"
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --script res://tests/bear3d_phase5_wrap.gd -- "$OUT/regress5_wrap"
"$GODOT" --path . --resolution 1120x630 --audio-driver Dummy --fixed-fps 60 --script res://tests/bear3d_phase5_input.gd -- "$OUT/regress5_album"
```

06 核心已测 75 项无窗口、111 项图形、10 项窗口按键。05 核心 83 / 157，扩展 34 / 68，按键 9 项零失败。UI 增减可能影响图形检查数，需交代差异。新增照片和日志放到 docs/bear3d_lab/proof/phase6/wrap/，在[交付报告](../bear3d_lab/交付报告.md)追加阶段 06 Cursor 交付。写清变更、复现、证据、失败、未测项与需要 Codex 处理的问题。完成后等复核。
