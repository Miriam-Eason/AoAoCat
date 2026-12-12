# AoAo

一只住在 Mac 桌面上的小猫。奥奥会跟着你的鼠标散步、洗脸、抱着太阳玩偶打盹。三段叫声都来自现实中的奥奥。

![奥奥的步态与睡姿](docs/AoAo-motion.gif)

## 下载安装

**[获取最新版本](https://github.com/Miriam-Eason/AoAoCat/releases/latest)** · 在附件中选择以 `.dmg` 结尾的文件。

[下载 AoAo 0.0.2 通用版 DMG](https://github.com/Miriam-Eason/AoAoCat/releases/download/v0.0.2/AoAo-0.0.2-macOS-universal.dmg) · [SHA-256 校验文件](https://github.com/Miriam-Eason/AoAoCat/releases/download/v0.0.2/AoAo-0.0.2-macOS-universal.dmg.sha256)

[备用下载 ZIP](https://github.com/Miriam-Eason/AoAoCat/releases/download/v0.0.2/AoAo-0.0.2-macOS-universal.zip) · [SHA-256 校验文件](https://github.com/Miriam-Eason/AoAoCat/releases/download/v0.0.2/AoAo-0.0.2-macOS-universal.zip.sha256)

需要 macOS 14 或更新版本。安装包包含 Apple Silicon 和 Intel 两种架构，在 Apple Silicon 上实测。无需安装 Xcode、联网或注册。

1. 双击 DMG，把左边的 AoAo 拖到右边的 Applications（应用程序）文件夹。复制完成后推出磁盘映像，从「应用程序」启动 AoAo。升级前请先从菜单栏退出旧版。
2. 在桌面上找奥奥，或点菜单栏里的猫头。应用不显示 Dock 图标。
3. 右键奥奥就能选择动作、切换陪伴模式、关闭音效或退出。

**首次启动**　本版使用本地签名，未经 Apple 公证。若 macOS 提示无法验证开发者，请先确认下载来源及校验值。仅在信任此版本时，按 [Apple 官方说明](https://support.apple.com/zh-cn/102445) 在「系统设置 → 隐私与安全性」中选择「仍要打开」。若提示文件损坏或有恶意软件，请停止安装。

可选校验方式为将 DMG 和同名 .sha256 文件放在同一目录，在该目录运行以下命令。

```sh
shasum -a 256 -c AoAo-0.0.2-macOS-universal.dmg.sha256
```

## 体验
- 点击或轻抚头顶，奥奥会眯眼、抬头撒娇。睡着时点击会唤醒她。
- 拖猫咪可单独移动她。拖猫窝边缘时，在窝里的奥奥会一起移动，离窝时只移动窝。松手即保存。奥奥会在同一屏幕上走回窝里。
- 右键奥奥、猫窝或点击菜单栏头像，打开「动作」试试散步、洗脸、睡觉、伸懒腰、撒娇、侧卧回头、抱太阳、枕爪睡和翻肚皮睡。可单独隐藏猫窝，取消勾选「音效」静音。
- 自然模式会根据时间随机休息、洗脸和散步。安静模式减少移动，黏人模式更常向停留的指针靠近，专注模式以睡觉为主。跟随限制在同屏的水平方向。专注计时计划在下一阶段加入。
- 退出在菜单栏或右键菜单中，Dock 不显示应用图标。

## 构建
需要 macOS 14 及以上及支持 Swift 6 的 Xcode。打开 AoAo.xcodeproj 或在项目根目录执行以下命令。

```sh
./scripts/build.sh
open build/Build/Products/Release/AoAo.app
```

本地签名，在 Apple Silicon、macOS 26.4、Xcode 26.6 上构建。无网络或账号依赖。更新时先退出旧版本。
## 验证
在图形会话运行 `./scripts/test.sh` 检查透明命中、拖放、抚摸、洗脸、行走、入睡、唤醒和中断。手动检查边缘、步态、猫窝层级、声音与退出重启。参见 [动画制作规范](docs/动画制作规范.md)、[路线图](docs/开发路线图.md)。

## 打包与发布
在 macOS 上运行 `./scripts/release.sh`，生成通用版 DMG、备用 ZIP 和各自的 SHA-256 校验文件。输出目录为 `build/distribution/`。首次打包需要 Python 3 和网络来安装隔离的打包依赖。应用本身无需 Python 或网络。

维护者发布新版本时，先更新工程的版本号和构建号，提交并推送到 main。准备更新说明后执行 `./scripts/publish.sh build/notes.md`，脚本将测试、打包并通过 GitHub CLI 发布新标签与四个附件。已有版本不会被替换。
