# 阶段 04.b · 双人汽车外观、停车引导与回归

Codex 已复核电动车，汽车驾驶核心已通过首轮验证。打开 [bear3d_phase4b.tscn](../../bear3d_phase4b.tscn) 按 F6。先看[双熊过桥](../bear3d_lab/proof/phase4b/core/input_bridge.png)、[到公司下车](../bear3d_lab/proof/phase4b/core/input_office.png)和[验证日志](../bear3d_lab/proof/phase4b/core/validation.log)。汽车和电动车当前各有独立入口。

## 操作与验收

- 布布左座开车，一二坐副驾。W 前进，S 减速后倒车，A/D 转向，空格刹车。V 循环跟车、侧面、前侧，拖动环绕、滚轮缩放。H 隐藏，F8 截图，R 重置。按 E 依次确认松果咖啡、滨河大桥和公司。
- 行驶时按 Tab 切到副驾会自动刹车，不能换座或遥控驾驶。停稳 F 一起下车，Tab 切主控，靠近车 F 再上车即可换驾驶员。下车后恢复两只熊各自的背包状态，车留在原处。两处落点都安全才允许下车。

## 本轮请完成

1. **汽车细节**。保留樱桃红敞篷、奶油色饰条、双熊原尺寸和短绒。完善轮眉、灯罩、后车牌与座舱细节，检查方向盘、前挡风玻璃和手爪的相对位置。可加与前轮同向的转向灯，确保刹车灯和倒车灯清晰。装饰不能超出车身碰撞范围或遮挡脸部。重点看行驶视角，别为局部穿模重做骨骼。
2. **停车和提示**。仅在汽车场景加入家、咖啡店、公司三处停车引导，避开车道、过桥路径和人物落点，不自动吸附。优化 1120×630 和 1280×720 下的驾驶员、副驾、主控、倒车、停稳下车和靠近上车提示。两只熊未到齐时避免误报可上车。优先用汽车专属附加节点和只读界面。需要扩展 HUD 时可新建继承 phase4_hud.gd 的汽车 HUD，仅在 phase4b.gd 增加 _create_hud() 返回它。
3. **复测**。分别由布布、一二从家开到公司，途中换驾驶员，再尝试返程。用真实按键或连续控制器输入，路线证据不得用传送代替。覆盖急停、倒车、桥两侧碰栏和倒出、贴墙停车、桥面下车、离车后步行绕车、远程上车被拒、副驾按住油门、反复 Tab、至少 10 轮上下车、R 重置，确认车和人物不复制、路线正确、背包恢复。检查三档镜头、环绕缩放、H/F8 和两种分辨率。记录明显遮挡和视角跳变，不在本轮改核心。

## 修改约定

允许改 cherry_car.gd 的纯外观、bear3d_phase4b.tscn 的附加节点、新增汽车专用装饰、HUD 和测试。保留 DriverSeat、PassengerSeat、SteeringWheel、GripL/R、车轮及转轴的名称、层级、尺寸和变换。车体前向 +Z，驾驶员在 +X，碰撞半宽 1.93 m、半长 2.66 m。不要把装饰脚本写成第二套车控。

保护 car_drive.gd、car_seats.gd、vehicle_*.gd、ride_sight.gd、共享 HUD、已有测试、双熊模型及 01–04.a 的功能和证据。保持原版 2D、main.tscn、project.godot、手机、存档和 F5 不变。暂不做坡道物理、城市扩建、双车同场、阶段 05 或 2D 接入。不要提交、推送、重写基线或覆盖 core/。

## 复跑与交付

在项目根目录核对 shasum 清单。运行时核对退出码、PASS 和引擎报错，不能只看退出码。图形采集需要传输出目录。

```sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$PWD/docs/bear3d_lab/proof/phase4b/wrap"
mkdir -p "$OUT"
shasum -a 256 -c docs/bear3d_core/baseline.sha256
"$GODOT" --path . --headless --script res://tests/bear3d_phase4b_check.gd
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --script res://tests/bear3d_phase4b_check.gd -- "$OUT/replay"
"$GODOT" --path . --fixed-fps 60 --resolution 1280x720 --audio-driver Dummy --script res://tests/bear3d_phase4b_input.gd -- "$OUT/input"
"$GODOT" --path . --headless --script res://tests/bear3d_phase4_check.gd
```

参考值为汽车无窗口 199、1280 图形 219、按键 INPUT4B failures=0，电动车无窗口 219。图形检查项数会随可见面板变化，差异要解释。新增证据统一放在 docs/bear3d_lab/proof/phase4b/wrap/，保留两种驾驶组合、过桥、停车、倒车、两种分辨率及日志。在 [交付报告](../bear3d_lab/交付报告.md) 末尾追加「阶段 04.b Cursor 交付」，列出改动、实测结果、未测项、截图和遗留问题。如发现驾驶、碰撞或座位错误，保留失败样例和最短复现交给 Codex。完成后停在 04.b 等待复核。
