# 阶段 11 · 松果商场、服装店和咖啡店收尾

[主规划](../../3D玩法规划与开发分工.md) · [试玩场景](../../bear3d_phase11.tscn) · [核心测试](../../tests/bear3d_phase11_check.gd) · [全景](../bear3d_lab/proof/phase11/core/mall.png) · [跟随](../bear3d_lab/proof/phase11/core/follow.png) · [服装店](../bear3d_lab/proof/phase11/core/cloth.png) · [咖啡店](../bear3d_lab/proof/phase11/core/cafe.png)

先在项目根目录核对 `shasum -a 256 -c docs/bear3d_core/baseline.sha256`。保留未提交的工作区。F6 运行 11，E 起床，洗漱、出门，街上 M 后按 3 去商场、2 去服装店、1 去咖啡店。到门口按 E。商场内按 M 看导览。WASD 或点击地面移动，点标签或 E 互动，V 切镜头，跟随时右键环绕、滚轮缩放，K 原地切换 2D 与 3D，P 手机。F2 / F3 用 11 独立档。测试一律用临时目录。

## Cursor 负责

1. 只在 scripts/bear3d_lab/retail/ 新增 decor.gd，从 floor.gd 的 build_venue 末尾挂载。细化三层中庭、楼层色与店招、服务台、抓娃娃机、纪念照台，丰富服装店衣架与试衣镜、咖啡店甜品与桌椅。参考原版暖色微缩模型，摆件限于已有阻挡区域，避开队列和进出路径。不得改坐标、碰撞、导航、商品索引或交易逻辑。
2. 优化 retail/bar.gd 的提示、排队反馈、价格与退出标签。检查全景与跟随、1120×630 与 1280×720。避免挡住头脸、商品、原版 HUD 和面板，保持原按钮 ID、点击位置与视觉一致。人物外观或跟随问题单列复现。
3. 新增 tests/bear3d_phase11_wrap.gd 与 tests/bear3d_phase11_input.gd。测试三层九个门口往返、电梯与扶梯、周末邀请与取消、集章、夹娃娃、拍照、影院购票观影返回。覆盖服装三件、重复购买、余额不足、排队中离队、未付款取消、三种餐饮、取餐后冷读档与重复入座。核对金币、时间和奖励次数。实测旋转后点地、标签点击、K 往返、Tab 切人、手机与暂停拦截。走真实入口，预置数据标 FIXTURE，不传送代替通关。
4. 复跑 11 核心、10、原版 shop_routes、mall_life 和受影响的用例。正常帧率另测。精选图与日志放 docs/bear3d_lab/proof/phase11/wrap/，追加交付报告，列明改动、基线差异、实测结果、未测项及阻塞问题最小复现。

冻结 phase11.gd、retail/room.gd、retail/checkpoint.gd、核心测试与证据。保留旧 3D、原版场景、脚本、模型贴图、主入口、项目配置及玩家存档。不要重写基线、提交或推送，不进入下一阶段。

## 核心回放

```sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$(mktemp -d)"
"$GODOT" --headless --path . --fixed-fps 60 --audio-driver Dummy -s tests/bear3d_phase11_check.gd
"$GODOT" --windowed --resolution 1280x720 --path . --fixed-fps 60 --audio-driver Dummy -s tests/bear3d_phase11_check.gd -- "$OUT/shops"
```
