# 给朋友打包《熊熊的模拟人生》

在 Mac 上保存好游戏改动，在项目根目录执行 `./pack`。等终端出现两行“已生成”，在 `dist` 中取走对应平台的 EXE 或 DMG。只发安装文件，保留隐藏工具目录供下次复用。根目录的 `打工熊的一天.app` 是开发启动器，不能单独发送。

- 使用当前磁盘上的文件，包括未提交的修改。两端共享同一份快照。打包开始后保存的修改请下次再打。
- 版本读取自 project.godot 中的 config/version，格式为三段数字。两个安装包都通过检查后，`dist` 只保留这一版的 EXE 和 DMG。
- 安装前先退出正在运行的游戏。Windows x64 版按当前用户安装，创建桌面及开始菜单快捷方式。Mac 用户打开 DMG，把游戏拖入 Applications。两者都不需要 Godot。
- 安装版进度和照片在 Windows 的 `%APPDATA%\BearDay` 或 Mac 的 `~/Library/Application Support/BearDay`。更新安装包不会改这个目录，所以进度和照片会保留。更新前仍可备份整个目录。卸载程序不删除存档。与开发版存档隔离，旧开发进度不会自动迁移。
- 安装包内的 Licenses.txt 会写入代码 MIT 协议、角色原作者说明和 Godot 引擎许可。
- 桌面图标使用 `assets/icon.svg`。
- Windows 未使用发布证书签名，Mac 使用本机临时签名，未经 Apple 公证。网友下载后系统可能提示或拦截。
- 失败时查看终端和 `dist/.logs`。Windows.txt 和 macOS.txt 是游戏包文件清单。自动检查覆盖解包、资源加载和 Mac 无窗口启动。发布前仍建议在对应系统试装，检查显示、操作、存读档及 3D 场景。

## 构建环境

使用 Mac 自带命令行开发工具的 Python 3、codesign、lipo 和 Godot 4.8 stable。默认从应用程序目录或本机原有下载位置寻找 Godot，也可以设置 GODOT 为可执行文件路径。首次缺少工具时会在 dist/.tools 下载校验官方模板、NSIS 和 7-Zip，以后复用。重建缓存需要联网，建议保留 5 GB 空间。

构建仅复制根目录场景、project.godot、scripts 和 assets，遵守子目录的 .gdignore。docs、art_src、tests、开发版存档和演示截图不在输入范围内。assets/shots 和 assets/clips 是实际游玩需要的动画帧。以后演示文件继续放在 docs 中。若增加新的运行资源根目录、自动加载插件、非资源数据文件或升级引擎，请同步更新构建和验证规则。
