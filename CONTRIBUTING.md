# 怎么参与

报问题、提想法请开 [Issue](https://github.com/sunx1994/yier-bubu-life/issues/new/choose)。改代码请 Fork 后向 `main` 提 Pull Request，不要直接推这个仓库。

## 提 Issue

- **Bug**：写清 Godot 版本、系统，以及怎么复现。
- **想法**：写想加什么、为什么。大改动先开 Issue 再写代码。

## 提 Pull Request

1. 从最新的 `main` 拉分支。
2. 只改这一件事。不要顺手重烘整批 `assets/`，除非这次就是改美术。
3. 在项目根目录跑 README「给后续开发者」里的测试。会改存档格式或交互时，至少跑对应的 `tests/*.gd`。
4. PR 说明用中文写清改了什么、怎么验。若修复某个 Issue，写上 `Fixes #编号`。

维护者会看 diff，没问题后 squash 合并。建模脚本会覆盖对应 `.blend` 和贴图，手改过的文件请先另存。
