# X · 第一次和布布坐飞机

[连续实机](flight.mp4) · [验证记录](validation.log) · [独立补测任务](Cursor收尾.md)

周末从「早安，布布」和布布一起上街，按 **X** 选公交或地铁，按 **Z** 选第 1 站西花巷。到站后再按 **Z** 去松果国际机场。第 6 站的 **Y** 仍然去[松果火车站](../rail/README.md)。

| 两张登机牌 | 一前一后上舷梯 |
| :---: | :---: |
| ![松果国际机场的值机柜台](hall.png) | ![穿着周末新衣登上客机](boarding.png) |

- **15:30 及以前**到达大厅。按 **E** 看票，**1 / 2** 选一二或布布坐 08A，另一只熊坐 08B。双人当天往返共 **30 币**，由一二付款，公交地铁另计。付款后还能换座，**E** 值机。
- 拿到登机牌，再按 **E** 过安检。行李走传送带，双熊依次过安检门。A3 登机口可以按 **C** 合影，按 **E** 开始登机。在此之前 **K** 可以取消，已买的票全额退回。
- 坐好后 **H** 牵手，**F** 依偎，**E** 系安全带。滑跑、抬头、爬升、收轮后回到座舱。巡航时 **V** 看机翼，**D** 跟着布布找爱心岛，**C** 拍下风景，**V** 再看双熊。**E** 准备降落。
- 双熊走下舷梯后，到云朵岛观景台按 **H** 挥手、**C** 合影。**E** 重新登机，或 **K** 快速返程。两种返程都已包含在票价里，往返各 90 分钟。回到 2D 西花巷后可以继续约会或按 **X** 换乘。

| 飞离跑道 | 借个肩膀 | 海上的心 |
| :---: | :---: | :---: |
| ![松果航空起飞](climb.png) | ![布布靠在一二身边](lean.png) | ![从舷窗找到小岛和灯塔](heart.png) |

**照片与进度**　机场、机舱、窗景和观景台的照片直接保存在双熊相册。回到街上按 **P** 查看、收藏或放进家里的相框。机票仅限本次当日行程，途中不新增存档点。要保存进度，请按原周末玩法回家，等动作结束按 **F2**。抵达观景台还可以按 **B** [去云朵岛逛栈道、坐玻璃船、看烟花](../islet/README.md)。

## 验证与录制

在项目根目录用 Godot 4.8 运行。使用独立临时存档与相册，回放从选择页实点，录像从周末街道开始。去掉 `movie` 可只验证流程，临时帧留在项目外。

```sh
godot --headless --path . -s res://tests/morning_flight.gd
out=$(mktemp -d)
godot --path . --disable-render-loop --windowed --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 -s res://tests/morning_flight_play.gd -- "$out" movie force
```

[行程与结算](../../../scripts/morning/flight/route.gd) · [航站楼](../../../scripts/morning/flight/terminal.gd) · [机体](../../../scripts/morning/flight/aircraft.gd) · [客舱](../../../scripts/morning/flight/cabin.gd) · [动作与镜头](../../../scripts/morning/flight/visit.gd) · [专项](../../../tests/morning_flight.gd) · [回放](../../../tests/morning_flight_play.gd)
