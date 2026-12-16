# 打工熊的一天 · 0.1

在第一个工作日的早上七点半叫醒小熊，带它洗漱、出门、交周报，晚上回家。可以连着玩多天。

![街道实机画面](docs/street.png)

## 在这台 Mac 上玩

- 双击 [打工熊的一天.app](打工熊的一天.app/)。这是本机启动器，需要和 [project.godot](project.godot) 放在同一目录。它会调用已安装的 Godot 4。若 Godot 还在下载目录，macOS 可能询问是否允许启动器访问“下载”。
- 也能从 Godot 项目管理器点「导入」，选 [project.godot](project.godot)，打开后点右上角运行项目的三角按钮，或按 F5。编辑器里看到的是卧室布局，运行才会显示交互。
- 画面是 1280 × 720 的 2.5D 固定视角。Blender 用来制作素材，玩游戏时不用开。

## 第一天

先点床头闹钟，或者按 **E** 起床。点蓝色水滴去洗漱，吃早餐可以回饱腹。九点前打卡，不然少拿 10 枚金币。时间由行动和走路推进，站着看画面不扣精力。

| 想做的事 | 操作 |
| --- | --- |
| 进行右下角的动作 | E、空格、回车或直接点击 |
| 选其他动作 | 点击场景里的气泡 |
| 逛街 | WASD 或方向键，按住 Shift 跑步，也能点地面 |
| 去店里、公司或回家 | 点对应入口，按方向键可以随时改道 |
| 咖啡店和老板选项 | 点击，或按数字 1 / 2 选第一项或第二项 |
| 暂停、看说明、重新开始 | 右上角暂停或 Esc。咖啡店里按 Esc 可离开 |
| 静音 | 点右上角的喇叭 |

公司在街道左边，家在右边。工作分整理邮件、写周报、交周报三步。精力低于 25 或饱腹低于 15 时，先吃午饭或休息。帮老板补图可以自己做拿奖金，也可以找同事帮忙。晚上吃饭、玩游戏、睡觉，结算后选「新的一天」。

游戏会在行动结束和停止走路时自动保存。下次打开自动继续。存档在 `~/Library/Application Support/Godot/app_userdata/打工熊的一天/bear_day_v1.cfg`。重新开始需二次确认，会覆盖当前进度。

## 美术与开发

- [网页生图指南](docs/网页生图指南.md) 提供参考帧和可直接复制的提示词。网页生图是可选的。新图先放 [待选素材](docs/待选素材/)。
- Blender 4.5 工程包含 [小熊动作库](art_src/bear.blend)、[城市街道](art_src/street.blend)、[卧室](art_src/bedroom.blend) 和 [办公室](art_src/office.blend)。小熊时间轴上有 27 个标记，可选对应帧预览。建模脚本重新运行会覆盖对应文件，手改前请另存。
- Godot 使用 [assets](assets/) 的透明动作帧、背景和遮挡层。办公桌、房间与角色是预渲染素材。洗漱与老板对话的过场使用了提供的视频帧，准备公开发布时可优先替换这两组素材。视频无需留在下载目录。
- [main.tscn](main.tscn) 提供卧室预览和交互定位点。[game.gd](scripts/game.gd) 管理操作和动作，[life.gd](scripts/life.gd) 管理时间、属性和存档，[world.gd](scripts/world.gd) 绘制场景，[hud.gd](scripts/hud.gd) 绘制界面。
- [运行截图](docs/) 包含 [卧室](docs/morning.png)、[办公室](docs/office.png)、[回家](docs/night.png) 等实机画面。

在项目根目录用终端复测，不会覆盖游玩进度。第二条会打开短暂的游戏窗口，另存一份测试存档并在测试结束时清理。

```sh
GODOT="$HOME/Downloads/google download/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path . --script tests/run.gd
"$GODOT" --path . --resolution 1280x720 --no-focus --audio-driver Dummy --script tests/play.gd -- --bench
```
