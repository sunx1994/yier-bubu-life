# 阶段 04.a · 双人电动车打磨与批量验证

当前阶段 03 已通过。Codex 已在 [bear3d_phase4.tscn](../../bear3d_phase4.tscn) 做完第一辆薄荷绿电动车的驾驶、转向、刹车、双人坐姿、切换主控、镜头与安全上下车。基准见[核心验证](../bear3d_lab/proof/phase4a/core/validation.log)和[交付报告](../bear3d_lab/交付报告.md)。从项目根目录按 F6 单独运行这个场景。

## 试玩与接口

开场布布驾驶、一二后座。W 前进，S 减速再倒车，A/D 转向，空格刹车。V 循环跟车、侧面和前侧视角，拖动环绕、滚轮缩放。E 按顺序确认咖啡店、大桥和公司。H 隐藏，F8 截图，R 重置。

骑行时 Tab 只切主控，切到后座自动刹停。要换驾驶员，停稳按 F 一起下车，Tab 选另一只熊，靠近原车按 F 一起上车。车留在停车位置。两个落点都安全才允许下车。

## 本轮完成

1. **外观与停车提示**。沿用薄荷绿色和短绒造型，优化车灯、车轮、脚踏、座垫、转向提示。为家、咖啡店、公司入口各做一处简洁的停车引导，避开桥面和路口通道。保持任意安全位置可停车，不吸附车辆，不改变路线判定。注意角色遮住仪表、车把穿手和鞋子悬空问题，涉及骨骼的只记录。
2. **双人头盔**。用单独的装饰脚本做一组可开关的小熊头盔。沿用 `HatAnchor`，留出耳朵、额头和眼睛，检查正反两种驾驶组合、转向、上下车、重置。附件随骑行状态显示，重复操作不叠加。遮脸或碰头解决不了就默认关闭，附最小复现。
3. **界面与截图**。在 `phase4_hud.gd` 优化驾驶员和后座身份、速度、自动停车、靠近上车、目的地提示。检查两种分辨率、三档镜头、环绕、缩放、H、F8。记录前景树木、灯柱、招牌临时遮挡及切镜跳变，不改共享镜头。保留正常骑行和停车时的 HUD 证据。
4. **批量测试**。用两种驾驶组合从家连续骑到公司并尝试返程。覆盖空格急停、倒车、桥两侧碰栏、贴墙停车、连续 Tab、移动中 F、停稳 F→Tab→F、离车后远程上车被拒、恢复走动、重置及至少 10 次上下车。确认全程只有一辆车，驾驶员与乘客不互换或复制，背包和原有衣服正确恢复。检查桥面高差，真坡道留到后续。通过正常输入或控制器连续移动采集，禁止传送冒充全程通关。

## 修改范围

- 允许修改 `scripts/bear3d_lab/mint_scooter.gd` 的纯外观、`phase4_hud.gd`、新增 04.a 专用装饰和测试。优先通过 `bear3d_phase4.tscn` 的附加节点挂接外观。保留 `Chassis`、`Steering`、车轮、前后座、握把的层级、名称、尺寸基准及变换。HUD 不写入驾驶状态。
- 保护 `scooter_drive.gd`、`scooter_riders.gd`、`ride_sight.gd`、`phase4.gd`、已有核心测试和 01 至 03 的场景、脚本、证据、GLB、骨骼及材质。发现核心问题时写清按键顺序、主控、座位、速度、地点和复现画面交给 Codex，保留失败用例。
- 保持原版 F5、2D、手机、存档和项目设置不变。本轮不做汽车、城市扩建或 2D 接入。不要提交、推送或重写 `docs/bear3d_core/baseline.sha256`。

## 交付

新增证据统一写入 `docs/bear3d_lab/proof/phase4a/wrap/`。保留 `core/`。在 `docs/bear3d_lab/交付报告.md` 追加「阶段 04.a Cursor 交付」，列出与交接基线的差异、新增文件、实测通过和失败项、截图、遗留与最短复现。完成即交回 Codex。

复跑核心测试时将输出目录改为新目录。无窗口与图形基准分别为 201 和 224，检查退出码、PASS 和错误日志。图形检查要传输出目录才会采集。

```sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
"$GODOT" --path . --headless --script res://tests/bear3d_phase4_check.gd
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --script res://tests/bear3d_phase4_check.gd -- "$PWD/docs/bear3d_lab/proof/phase4a/wrap/replay"
```

无窗口回归 `tests/bear3d_phase3_check.gd`、`tests/bear3d_phase2b_check.gd`、`tests/bear3d_phase2_check.gd`、`tests/bear3d_core/check.gd` 和 `tests/bear3d_lab/check.gd`，当前分别为 156、35、34、581、13296。会写回旧证据或清单的测试放入临时副本运行。
