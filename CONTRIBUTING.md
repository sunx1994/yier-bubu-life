# 怎么参与

这是 Godot 4 的 2.5D 游戏「熊熊的模拟人生」。日常开发在 `main` 上进行。外人请 **Fork 后提 Pull Request**，不要申请直接推这个仓库。代码按 MIT 修改即可；角色「一二」「布布」的原作者是抖音 @pandayier（黄小B），二次修改请保留 [NOTICE](NOTICE) 里的署名。

报问题、提想法请开 [Issue](https://github.com/sunx1994/yier-bubu-life/issues/new/choose)，选 **Bug** 或 **想法**。不要开空白 Issue。

## 提 Bug

模板会问这些，请尽量填全：

- 实际结果和期望结果分开写
- 从打开游戏到出错的步骤
- 出现在家里、街道、地铁、公司还是店铺
- 用 `.app`、Godot 编辑器还是测试脚本运行
- 新存档还是旧存档
- 游戏版本 / commit、Godot 版本、系统
- 截图或录像；有的话附上控制台输出

不能稳定复现也请写「偶尔」，并补充当天是否同行、是否骑车或坐地铁。

## 提想法

先说现在哪里不顺，再说想加什么。会改存档、跨多个场景，或要重烘一批贴图的，请等 Issue 里说可以再写大 PR。

## 提 Pull Request

1. 从最新的 `main` 拉分支，一件事一个 PR。
2. 说明用中文。若对应某个 Issue，写 `Fixes #编号`，合并后会自动关掉它。
3. 不要顺手重烘整批 `assets/`，除非这次就是改美术。`art_src/` 里的建模脚本会覆盖对应 `.blend` 和贴图，手改过的文件请先另存。
4. 改交互或数值时，至少跑相关测试；改办公室到岗、店铺结账、存档字段时，把 README「给后续开发者」里对应的命令跑一遍。
5. 维护者看 diff 和说明。没问题会 **squash 合并** 成一条中文提交。

本地 Godot 可执行文件请设到环境变量 `GODOT`，默认按 `/Applications/Godot.app/Contents/MacOS/Godot`。更完整的烘焙和测试命令在 [README.md](README.md) 的「给后续开发者」。
