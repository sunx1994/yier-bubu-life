# V · 一起坐公交和地铁

[看 65.63 秒实机](transit.mp4) · [地铁车厢合影原图](together.png) · [验证记录](validation.log) · [Cursor 补测单](Cursor收尾.md)

![一二和布布在松果里等车](bus_enter.png)

## 复现录像里的周六

选择页按 **1** 进入「早安，布布」。第一天点「直达周六约会」，可以先换衣服。洗漱后一起出门，等两只熊在人行道站稳。工作日一起出门上班或下班会合后也可乘车。

1. 按 **X** 选「一起乘车」。**B** 选松果巴士 02 路，按 **4** 选滨河公园，再按 **E** 走到最近的站。双熊在 2D 街道步行，到站后进入 3D 等车。
2. 车停稳后按 **E** 上车。**H** 牵手或松手，**V** 切远近景，**C** 把车窗前的合影存到本地。途中 **E** 可快进，到站再按 **E** 一起下车。
3. 回到公园站口，按 **X → M → 6 → E** 换乘地铁 1 号线到松果广场。出了站，用 **P → 双熊相册** 把合影装框，或点「一起逛商场」继续约会。

| 靠窗坐 | 换乘地铁 |
| :---: | :---: |
| ![两只熊在公交车里牵手](bus_hand.png) | ![滨河公园站](rail_stop.png) |

## 路线和车费

两条线路共用原街区的六个站口。**1 西花巷 ⇄ 2 办公园区 ⇄ 3 松果里 ⇄ 4 滨河公园 ⇄ 5 北街口 ⇄ 6 松果广场**。途中显示下一站，按选定的终点下车。沿途经过的站点不停车。

| 两熊一趟 | 一二支付 | 游戏内用时 |
| --- | ---: | --- |
| 松果巴士 02 路 | 2 币 | 4 分钟 + 每段 6 分钟 |
| 地铁 1 号线 | 3 币 | 4 分钟 + 每段 4 分钟 |

选线或候车时按 **K / Esc** 可以取消，已经走过的路照常计时。上车后按 **K / Esc** 则直接到站并下车。两只熊都下车才结算一次，布布的钱包不变。原街道的「乘地铁」、地图和经典 2D 入口继续保留。

## 开发和复测

[入口](../../../scripts/morning/transit/home.gd)复用街区步行和[原站点](../../../scripts/transit.gd)。[行程](../../../scripts/morning/transit/ticket.gd)管理路线、车内时钟与结算。[镜头和动作](../../../scripts/morning/transit/journey.gd)使用双熊原有骨架与已确认的穿搭。Godot 实时生成[车体和车门](../../../scripts/morning/transit/vehicle.gd)、[站台](../../../scripts/morning/transit/city.gd)和[车厢](../../../scripts/morning/transit/cabin.gd)。合影以 `bus-` 和 `metro-` 开头，照片时间取按快门时车上的时钟。

从项目根目录用 Godot 4.8 运行。每次回放换一个临时目录，存档、相册和输出帧都与玩家目录分开。

```sh
godot --headless --path . -s res://tests/morning_transit.gd
out=$(mktemp -d)
godot --path . --disable-render-loop --windowed --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 -s res://tests/morning_transit_play.gd -- "$out" movie force
```

[回放脚本](../../../tests/morning_transit_play.gd)从选择页模拟点按，录像从出门后的街道开始。固定 24 帧/秒、无声，不能用来衡量实时帧率。只检查小窗口时将分辨率改为 `1120x630`，去掉 `movie`。
