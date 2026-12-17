# iPhone 13 全屏布局修复

本次修复针对 iPhone 13（逻辑分辨率 390 × 844 pt）及其他 iPhone 尺寸：

- 移除原先的 `Form` 默认分组表单布局，改为自适应 `ScrollView` 页面。
- 背景延伸到状态栏刘海区域和底部 Home Indicator 区域。
- 页面内容遵守 iOS Safe Area，不会被刘海、状态栏或底部手势条遮挡。
- 所有输入框、面板与设备列表使用自适应宽度，不使用固定屏幕宽高。
- 页面内容超出屏幕时可纵向滚动，键盘弹出时支持交互式收起。
- 保持 iPhone-only：`TARGETED_DEVICE_FAMILY = 1`。
- 显式设置 `UIRequiresFullScreen = YES`；iPhone 本身不支持 iPad 式分屏窗口，该设置主要避免未来 iPad 目标误以窗口模式呈现。
- 不修改 Bundle Identifier、服务器 API、Token 存储、App Intents 或饮水机映射。

## 重新构建

将本包的完整工程更新到 GitHub 仓库，运行 Actions 的 `Build unsigned Water798 IPA`，然后通过 SideStore 安装新 IPA。

本环境没有 Xcode/iOS SDK，尚未执行 iPhone 13 真机编译与截图验证。此修改不代表已经生成新 IPA。
