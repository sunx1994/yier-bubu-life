# T1 · 双人公园秋千

[23 秒连续实机](park.mp4) · [街道入口](street.png) · [远景](grove.png) · [牵手](close.png) · [游戏内合影](photo.png) · [装框](framed.png) · [实机记录](inputs.log) · [验证](validation.log)

F5 → 1「早安，布布」→ 床边「直达周六约会」→ 洗漱 → 一起出门。在街道人行道停下，点「公园秋千」或按 G。也可以在周日双熊一起出门后进入。单人出行、过马路和自动赶路时不显示入口。

- 两只熊会穿着衣柜确认的搭配坐在一起。按 E 一起蹬腿，反复按会荡得更高。按 H 牵手或松手，按 S 放慢，也可以什么都不按，等秋千自己停。
- 按 V 切远近景，左右拖动换角度。按 C 把当前画面保存成没有按钮的合影。按 K 或 Esc 回到原来的街道，打开手机 → 双熊相册 → 放进相框。
- 和办公室全景一样，公园内不扣钱、不走游戏时间，保留当前约会。返回后可继续逛街或去咖啡店。经典版和原街心公园的伸懒腰功能不变。

录像从街道开始，00:03 起荡，00:05 牵手，00:07 切近景，00:12 合影，00:16 回街上，00:18 打开相册，00:20 装框。使用独立临时存档和相册，从选择页实际操作。录完后继续验证进入商场。固定 24 帧，1280 × 720，无音轨。

[入口](../../../scripts/morning/park/home.gd) · [公园与天气](../../../scripts/morning/park/grove.gd) · [秋千与动作](../../../scripts/morning/park/swing.gd) · [专项](../../../tests/morning_park.gd) · [实机脚本](../../../tests/morning_park_play.gd)

```sh
godot --headless -s res://tests/morning_park.gd
godot --disable-render-loop --windowed --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 -s res://tests/morning_park_play.gd -- "$(mktemp -d)" movie force
```
