# W2 · 布布，我们去海边吧

[连续实机](beach.mp4) · [怎么坐海风号](../rail/README.md) · [验证记录](validation.log) · [Cursor 补测单](Cursor收尾.md)

周末在「早安，布布」和布布一起出门。**X** 选公交或地铁 → **6 松果广场** → 下车 **Y** 进松果站 → 乘海风号到晴海市 → 在栈桥按 **B**。不用重新买票。

点地面或用方向键、WASD 带两只熊走动。按数字键或点顶栏可以直接带路，站定后按 **E**。想先野餐也可以。

| 沿着潮线拾贝 | 给沙堡插上旗子 |
| :---: | :---: |
| ![布布捧起粉扇贝](shell.png) | ![完成小熊堡](castle.png) |
| **1** 找最近的一枚。小海星、粉扇贝和蓝海螺都会出现在野餐垫上。 | **2** 去小桶边。按三次 **E**，和布布轮流装沙、拍出塔楼和插旗。 |
| ![双熊踩浪](splash.png) | ![两块西瓜](picnic.png) |
| **3** 去浅滩。白点滑到金色区时起跳，落地溅起更大的水花。 | **4** 在格子垫上坐下。两只熊一人一块西瓜，碰一碰再吃。 |

- **H** 牵手或松手，**V** 切换远近景，**C** 拍照。照片沿用衣柜搭配，原图不带按钮，文件名以 `beach-` 开头。返程后按 **P → 双熊相册** 就能收藏、装框。
- **K / Esc** 回栈桥，再按一次返程。同趟旅行下沙滩多少次都可以。原有双人票共 20 币，火车往返各 60 游戏分钟，沙滩不另计费或推进时钟。回松果广场后继续原约会。
- 沙堡、野餐垫上的小物和踩浪次数在返程或[住店过夜](../hotel/README.md)后重置。照片会留下，首次拾贝日期也会记入[晴海收藏盒](../gifts/README.md)。

## 回放

在项目根目录运行，使用新的临时目录。回放从启动器开始点击，抵达晴海站后开始录制。去掉 `movie` 可以只跑操作检查。

```sh
godot --headless --path . -s res://tests/morning_beach.gd
out=$(mktemp -d)
godot --path . --disable-render-loop --windowed --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 -s res://tests/morning_beach_play.gd -- "$out" movie force
```

[沙滩与动作](../../../scripts/morning/beach/day.gd) · [道具](../../../scripts/morning/beach/props.gd) · [潮水](../../../scripts/morning/beach/tide.gdshader) · [专项](../../../tests/morning_beach.gd) · [回放](../../../tests/morning_beach_play.gd)
