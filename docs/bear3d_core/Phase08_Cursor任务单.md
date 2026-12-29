# 阶段 08 · 双熊小厨房扩展

[规划](../../3D玩法规划与开发分工.md) · [试玩场景](../../bear3d_phase8.tscn) · [核心测试](../../tests/bear3d_phase8_check.gd) · [实机记录](../bear3d_lab/proof/phase8/core/validation.log)

## 接手范围

07 已复核，08 核心可玩。先看工作区和 [交付报告](../bear3d_lab/交付报告.md) 末尾。保留现有未提交文件。用 shasum -a 256 -c docs/bear3d_core/baseline.sha256 核对交接起点，完成后列明差异。保留基线和 core/ 截图。不要提交或推送 Git。

打开 bear3d_phase8.tscn 按 F6。E 起床，等动作结束，K 进厨房。WASD 移动，Shift 跑，靠近双门冰箱按 E 开门，动画结束后再按 E 取蛋，F 关门。拿蛋走到另一只熊身旁，G 递蛋，Tab 换人。靠近砧板、灶台、餐桌依次按 E。V 切全景、跟随和俯视，鼠标拖动、滚轮缩放。空格暂停，P 手机，K 回原版住宅。F2 / F3 用阶段 08 独立档。可在 3D 备菜、2D 吃饭，也可反过来。

## 本轮请一次做完

1. **布置和厨房小互动**。在 scripts/bear3d_lab/kitchen/ 下用独立脚本补水槽、餐具和双人座椅，做两个可反复操作的小动作，例如水龙头开关、杯子收放。以现有牛奶、番茄为基础增加可辨认的食材和厨具细节。与鸡蛋主线分开，临时演出可在离开时复位，不新增奖励、配方、计时器或存档字段。新增占地物用 interior.block 登记，留出冰箱门和从厨房前往餐桌的通道。保留原桌左侧就餐站位。
2. **提示和可读性**。调整 kitchen/bar.gd 的操作提示、手持标识和目标标记，兼顾 1280×720 和 1120×630。尤其检查取蛋、递蛋、放上砧板、端面、背视角和俯视。不要遮住脸、手和食材。外出安排需在客厅操作，给出清楚提示。回到客厅时保留原版操作。
3. **实机和回归**。新增 tests/bear3d_phase8_wrap.gd、必要的独立输入用例。两只熊分别主控，测试反向递蛋、冰箱取放、砧板取回、换装、门前错身、贴边跑、餐桌绕行、切镜和窗口缩放。覆盖空格、手机、按住方向键切场景、退出再进、冷读档、晚餐在 3D 吃、换日、布布接单不被召回。用第二套测试布局验证椅子、过道和门口，不改默认出生点来绕过障碍。新增测试尽量用真实输入，不传送通关。补 07 地图点按进咖啡店、单独进店、周末邀请与取消。周五邀约若使用直接设值，只记作准备数据，不计入完整工作周通关。
4. **交付**。精选截图、按键记录、分辨率和验证日志写 docs/bear3d_lab/proof/phase8/wrap/。交付报告末尾追加「阶段 08 Cursor 交付」，列修改文件、基线差异、通过项、未测项和可复现问题。给出下一间最值得迁移的房间及理由，先不动其他房间。

可以改 kitchen/interior.gd、kitchen/bar.gd，新增局部脚本及测试。小互动只在空闲时处理，必要时在 phase8.gd 增加单独按键分发和提示。保留 room.gd 的移动、道具归属、镜头和角色切换，保留所有 checkpoint、07 门店、时钟、订单、发薪、原版代码、GLB、骨骼、main.tscn、project.godot 和现有测试。遇到需要改核心的问题，记录最小复现和截图交回 Codex。不要启动新的开发阶段。

## 复测命令

在工程根目录运行。图形采集使用真实窗口，输出传绝对路径。全部使用临时档，不读取或覆写个人档。

```sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$(mktemp -d)"
for t in 8_check 8_wrap 7_fix 7_check 7_wrap 6_check 6_wrap; do
  "$GODOT" --headless --path . --audio-driver Dummy --fixed-fps 60 -s "tests/bear3d_phase$t.gd"
done
"$GODOT" --path . --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 -s tests/bear3d_phase8_check.gd -- "$OUT/core"
"$GODOT" --path . --audio-driver Dummy --resolution 1120x630 --fixed-fps 60 -s tests/bear3d_phase7_input.gd
"$GODOT" --headless --path . -s tests/run.gd
"$GODOT" --headless --path . -s tests/phone.gd
"$GODOT" --path . --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 -s tests/hq_input.gd
```

另跑新增窗口用例并核对画面。固定帧回放只检验行为。按正常帧率记录首次开厨房、双熊同框及切镜开销。缺最终 PASS、脚本报错或提前中止，分别注明原因。
