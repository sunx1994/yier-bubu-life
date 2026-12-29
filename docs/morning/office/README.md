# 云上薄荷事务所

[45.58 秒实机配乐预览](office-music.mp4) · [无声版](office.mp4) · [2D 工作层](office.png) · [3D 全景](tower.png) · [输入记录](inputs.log) · [验证](validation.log)

## 进去看看

F5 → 1「早安，布布」→ 工作日一起出门 → 进公司 → 电梯。操作一二且空闲时点右上角「云上全景」或按 **V**。拖动旋转，滚轮或加减按钮缩放，数字 **0 / 1 / 2 / 3** 分别看全景、[松果咖啡](cafe.png)、[薄荷事务所](studio.png)、[紫藤花园](garden.png)。选一层后，点地板左右两侧让一二沿通道走动。点「重置」回到该层初始镜头，**V / Esc** 回原位。

参观时冻结原工作日，保留 S3 确认的穿搭。各层是可转动的模型，楼梯和秋千是布景。切层不计时间和消费，回 2D 继续工作、找同事、约午饭或切布布。经典 2D 仍用旧场景。雨天和傍晚沿用当天的天气、时钟。

## 剪辑

00:00 电梯口 → 00:02 楼体 → 00:06 工位 → 00:11 咖啡厅 → 00:17 花园 → 00:23 一二近景 → 00:26 全景回 2D → 00:28 工作 → 00:33 开会 → 00:37 午餐 → 00:43 喝咖啡。两版使用同一段 Godot 原生视口画面，1280 × 720，固定 24 帧，每帧实际渲染。录制从进办公室开始，之前通过选择页、衣柜、上街和电梯，未注入游戏进度。

[原片音轨](原片音轨.m4a) 取自玩家提供的「下载 (2).mp4」。完整音轨为 46.74 秒，含人声与提示音。配乐版按实机长度截取，片尾淡出。音轨和两版录像只存在文档目录，未添加到游戏或修改声音开关。

## 模型与复录

- [分层可编辑楼体](../../../art_src/cloud_tower.blend) 与 [2D 烘焙场景](../../../art_src/cloud_office.blend) 使用同一套工作层。修改几何优先改 [工作层](../../../art_src/cloud_office.py) 和 [咖啡厅、屋顶](../../../art_src/cloud_levels.py) 的源文件。运行生成器会重建对应的模型文件。
- 2D 继续使用 [原楼层坐标](../../../scripts/hq.gd) 和 10 组前景遮挡。3D 参观才加载 [独立视口](../../../scripts/morning/office/tour.gd)，按层合批。六名同事和老板来自原来的 [人物模型](../../../art_src/hq_people.py)。一二使用原有骨骼与服装，参观位置不写入存档。
- [入口](../../../scripts/morning/office/home.gd) · [专项测试](../../../tests/morning_office.gd) · [真实输入](../../../tests/morning_office_play.gd)。普通游玩只需 F5。需要重新建模或复录时可在项目根目录执行下列对应命令。

```sh
blender -b -t 7 --python-exit-code 1 -P art_src/cloud_office.py -- office mask tour source
blender -b --python-exit-code 1 -P art_src/cloud_export.py
godot --headless -s res://tests/bake_hq.gd -- cloud
godot --headless --import
godot --headless -s res://tests/morning_office.gd
godot --disable-render-loop --windowed --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 -s res://tests/morning_office_play.gd -- "$(mktemp -d)" movie force
```
