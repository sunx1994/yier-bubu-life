# U · 认识我们身边的街坊

[连续实机](neighbors.mp4) · [合影原图](photo.png) · [验证记录](validation.log) · [Cursor 独立补测](Cursor收尾.md)

F5 进入「早安，布布」，选周六约会，洗漱后一起出门。在人行道停下点「拜访街坊」或按 U。平日一二单独步行也可以来。骑车、过街、自动赶路、接单途中以及手机和暂停界面不开放。家里的 U 仍用于布置。

| 街坊 | 聊什么 | 下次见面 |
| --- | --- | --- |
| 1 · 花店的棉棉 | 窗台想种什么花 | 向日葵或粉雏菊 |
| 2 · 送信的阿橘 | 旅行时怎么报平安 | 湖景明信片或带香味的信纸 |
| 3 · 烤面包的麦吉 | 下一炉烤什么 | 蜂蜜卷或盐面包 |

- 点人名或按数字走近，E 聊一聊，E 或 F 选回答。J 打开手账，可从里面找人。同一天只记一次见面，换一天回来，按 E 收下对方记得的小心意。礼物在现场展示，不占背包或改变收支。
- 走近棉棉按 H 答应找铃铛。依次找阿橘、棉棉、麦吉，每次按 H 交接。收到邀请后按 4 集合，拖动换角度，C 拍照。K 原位回街，打开手机双熊相册可收藏、装框。
- 时段取自进场时的城市时间，11 点前、午间、14 点后、16 点半后分别有不同的活动。集市内沿用公园暂停城市的规则。退出后原路线、时间与双钱包不变。居民在集市内活动。
- 见面日期、天数、偏好和铃铛进度写入双熊档 `souvenirs.neighbors`。离场后在原本允许存档的地点按 F2 保存，F3 读回。照片另存于原相册，文件名前缀为 `neighbors-`。

## 实机与验证

[00:08 选粉雏菊，01:59 收到花](neighbors.mp4)。这一段从周六双熊上街连续录到周日回访。中间保留去商场、回家和次日起床的原路线。回放走了周六快捷入口，没有修改角色的游戏时间。想直接找镜头可看[剪辑时间点](../实机录像索引.md)。

17 组无窗口检查通过，其中街坊专项 63 项，含六种偏好回礼、周六回家存读档后过夜再见面。1120 × 630 检查了首日找铃铛、合影装框和继续逛商场。1280 × 720 的连续回放覆盖跨日送花。独立补测范围见 [Cursor 任务](Cursor收尾.md)。

## 开发与复录

[居民模型与动作](../../../scripts/morning/neighbors/resident.gd)和[集市](../../../scripts/morning/neighbors/market.gd)使用 Godot 实时建模，复用小熊绒面材质及湖岸天气。[互动](../../../scripts/morning/neighbors/visit.gd) · [手账](../../../scripts/morning/neighbors/book.gd) · [专项](../../../tests/morning_neighbors.gd) · [连续回放](../../../tests/morning_neighbors_play.gd)

以 Godot 4.8 运行，录像用固定步进和真实界面输入。选一个空的临时输出目录，不使用玩家相册和存档。帧数用于剪辑，不能当作实时性能数据。

```sh
out=$(mktemp -d)
godot --headless --path . -s res://tests/morning_neighbors.gd
godot --path . --disable-render-loop --windowed --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 -s res://tests/morning_neighbors_play.gd -- "$out" movie force
ffmpeg -framerate 24 -i "$out/clip/frames/%03d.jpg" -an -c:v libx264 -pix_fmt yuv420p -crf 16 -preset veryfast -movflags +faststart "$out/neighbors.mp4"
```
