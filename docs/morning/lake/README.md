# T3 · 湖面上的两只小熊

[41 秒连续实机](lake.mp4) · [湖上合影原图](photo.png) · [双人划船](rowing.png) · [钓鱼](fish.png) · [喂小鸭](ducks.png) · [装框](framed.png) · [实测](validation.log)

**入口**　F5 → 1「早安，布布」→ 周六约会 → 洗漱 → 一起出门。双熊周末同行，停在人行道上，点「湖上划船」或按 **L**。从秋千、草地也能直接切换。

| 活动 | 操作 |
| --- | --- |
| 1 双人划船 | E 同步划一桨，等收桨后再划。A / D 调方向，H 往返，S 停船。到浮标会自动换向。 |
| 2 钓鱼 | E 抛竿，等鱼漂下沉、圆点进入绿格，再按 E 提竿。早了或晚了都可重试。钓到就放生，换另一只熊。 |
| 3 喂小鸭 | E 撒豌豆，等小鸭游来吃完，两只熊轮流喂。钓鱼与喂鸭都可以在空闲时按 H 换人。 |
| 4 湖上合影 | H 切换牵手、招手和对望，拖动取景，V 切换远近，E 拍下。所有活动都能按 C 随手拍。 |

G 去秋千，T 去草地，K / Esc 原位回街。游湖免费，暂停城市时钟，保留已确认的穿搭和约会路线。上船期间的次数只记到离开湖面。合影存入原有双熊相册，文件名以 `lake-` 开头，手机里能收藏、换相框。放进住宅相框后，晚饭、沙发和晚安会聊起划船。

## 录像和复测

录前从选择页进入并穿好衣服。00:01 上船，00:03 划桨，00:10 抛竿，00:13 提竿放生，00:18 布布撒豌豆，00:22 一二接着喂，00:26 摆姿势，00:32 拍照，00:35 回街，00:38 装框。录完继续进商场。引擎按真实按键与点击路径运行，原生 1280×720，固定 24 帧步进，无声，未剪辑。固定步进不代表设备实时帧率。

```sh
G="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
OUT="$(mktemp -d)"
"$G" --headless --path . -s res://tests/morning_lake.gd
"$G" --path . --disable-render-loop --windowed --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 -s res://tests/morning_lake_play.gd -- "$OUT" movie force
```

[核心逻辑](../../../scripts/morning/lake/outing.gd) · [船和道具](../../../scripts/morning/lake/gear.gd) · [实机脚本](../../../tests/morning_lake_play.gd) · [输入记录](inputs.log) · [Cursor 补测](Cursor收尾.md)
