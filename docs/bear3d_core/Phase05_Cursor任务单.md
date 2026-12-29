# 阶段 05 · 滨河灯光、合影和批量验证

打开 [bear3d_phase5.tscn](../../bear3d_phase5.tscn) 按 F6。Codex 已完成昼夜、分档、独立拍照镜头与照片保存。先看 [白天](../bear3d_lab/proof/phase5/core/day.png) · [黄昏](../bear3d_lab/proof/phase5/core/dusk.png) · [夜晚](../bear3d_lab/proof/phase5/core/night.png) · [步行合影](../bear3d_lab/proof/phase5/core/on_foot.png) · [测试日志](../bear3d_lab/proof/phase5/core/validation.log)。

## 试玩与接口

- 汽车和步行操作沿用 04.b。T 切换固定时段，Y 暂停或恢复自动流转，Q 在精细与轻量之间切换。默认精细，白天起步，约 15 秒至黄昏、30 秒至夜晚、60 秒一圈。仅用于视觉预览，暂不读写正式游戏时钟。
- P 进入或退出双人拍照，鼠标左键拖动环绕，滚轮缩放，V 切正面、斜侧、远景。H 隐藏提示，空格或 F8 保存无界面照片到 Godot 用户目录下的 river_photos。Esc 在拍照时只返回。出入拍照应原样保留人物、车辆、路线、镜头、界面和自动流转进度。
- 通过 bear3d_phase5.tscn 挂独立子节点，用 call_deferred 等父场景初始化完成。读取 host.city_time.lamp_amount（0 至 1）、dusk、night、detailed、elapsed 和 host.photographing。夜晚 dusk 也为 1，独立黄昏强度用 dusk * (1 - night)。装饰材质复制后再改，复用现有窗格和灯位。附件不要改变碰撞、取景时的世界状态或录入存档。

## Cursor 负责

1. **街景灯牌**。补家、松果咖啡、公司临街面的窗框、灯牌、橱窗和层次。沿用已有发光与灯光渐变，避免重复光源。轻量档保留可读性。不要用满屏泛光掩盖白熊绒毛。
2. **沿河合影**。选桥头、河岸两处步行可达点，增加克制的取景提示。做两种合影姿势，例如并肩挥手、相互转头。仅限停下步行后的拍照模式，驾驶中保持双手、座位与背包绑定。用独立脚本快照并恢复两只熊原始姿势，切镜、退出和重复进入不累积。不改主控或人物坐标。提示和引导不能进入照片。
3. **天气试验**。在单个河岸区域试做可关闭、默认关闭的轻雾或细雨，轻量档可略过。不要扩大到整座城市。若影响取景、时间暂停或性能，保持关闭并记录。
4. **批量验证**。同一路线从家经咖啡店和大桥至公司，汽车和步行各一轮。覆盖一二与布布驾驶、自动昼夜、手动时段、两档画质、三种机位、重复 P 进出、H、Esc、F8，以及 1120×630 和 1280×720。对比保存照片与隐藏界面画面，含行驶中拍照和下车步行。记录一二高光、布布暗部、路面与标志辨识度。按相同机位、分辨率和路线预热后实测帧率、帧耗时高峰、绘制调用，注明硬件、渲染器、垂直同步与样本时长。性能测试不用 --fixed-fps，低于 30 FPS 的场景单列。
5. **04.b 两项复核**。允许单独修 cherry_car.gd 的 _plate() 字符朝向。当前字符在车牌局部 +Z，车尾朝 −Z，需移到可见外表面且保持在车身边界内，附车尾近景。复跑原始 tests/bear3d_phase4b_input.gd 至少三次。Codex 首次图形回放公司停车偏离，关闭垂直同步另一次在咖啡店前提前停车。无窗口与原脚本图形重跑通过。用独立诊断记录窗口焦点、按键状态、速度和坐标，保留失败日志，勿放宽断言或直接传送。若稳定复现，交回 Codex 处理。

## 边界和交付

可新增阶段 05 专用装饰、天气、合影、独立 HUD、测试脚本和场景子节点。优先使用只读扩展，保留 phase5*.gd、核心着色器、现有测试及 core/ 证据。除上述车牌外，保护 01–04.b 的实现、车辆共用代码、骨骼和模型。F5、原版 2D、手机、存档、main.tscn 和 project.godot 保持原样。暂不进 06，不改基线，不提交或推送 Git。

从项目根目录执行，结果检查退出码、PASS 和引擎报错。后两条是自动按键验证。核心基准 83 项无窗口、157 项图形、INPUT5 failures=0。图形检查量随可见面板变化，差异要注明。

```sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$PWD/docs/bear3d_lab/proof/phase5/wrap"
mkdir -p "$OUT"
shasum -a 256 -c docs/bear3d_core/baseline.sha256
"$GODOT" --path . --headless --script res://tests/bear3d_phase5_check.gd
"$GODOT" --path . --resolution 1280x720 --audio-driver Dummy --script res://tests/bear3d_phase5_check.gd -- "$OUT/replay"
"$GODOT" --path . --resolution 1120x630 --fixed-fps 60 --audio-driver Dummy --script res://tests/bear3d_phase5_input.gd -- "$OUT/album"
"$GODOT" --path . --resolution 1280x720 --fixed-fps 60 --audio-driver Dummy --script res://tests/bear3d_phase4b_input.gd -- "$OUT/car"
```

回归 04.b 无窗口 248 项和 04.a 无窗口 219 项。在 [交付报告](../bear3d_lab/交付报告.md) 追加「阶段 05 Cursor 交付」，列出变更、证据路径、实测结果、未测项、性能差异和最短复现。证据写入 docs/bear3d_lab/proof/phase5/wrap/，完成后等 Codex 复核。
