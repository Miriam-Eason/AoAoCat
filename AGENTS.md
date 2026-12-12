# AoAo
- 开发范围与已确认决定见 docs。先验证当前阶段，再扩展下一阶段。
- 使用 Swift 6、AppKit、SpriteKit。角色资源和行为逻辑分离，保持本地离线、低耗电。
- 桌面只呈现奥奥，控件遵循 macOS 习惯，避免多余文案。
- 保留 concepts/B2.png。运行 scripts/build.sh 后检查签名、资源及交互。
- macOS 发版默认提供可拖放安装的通用 DMG、备用 ZIP 和两份 SHA-256。使用 scripts/release.sh 打包，scripts/publish.sh 发布。保留当前版本历史，发布后从公开链接下载核对。
