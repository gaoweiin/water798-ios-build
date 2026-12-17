# App 显示名称修改：喝水

本次将 iOS App 的用户可见名称改为「喝水」。

修改内容：
- Xcode Debug / Release 的 `CFBundleDisplayName` 均设为「喝水」。
- XcodeGen 的 `INFOPLIST_KEY_CFBundleDisplayName` 同步设为「喝水」。
- App 内导航标题和 Siri 使用示例同步更新为「喝水」。
- App Shortcuts 使用 `\(.applicationName)` 动态应用名称占位符；安装此版本后，系统应以应用显示名称「喝水」展示/匹配应用名。

技术标识保持不变：
- Bundle Identifier：`com.water798.ios`
- Xcode Scheme / Target：`Water798`
- IPA Artifact 名称：`Water798-unsigned.ipa`

这些是构建与系统内部标识，不会改变 iPhone 主屏幕显示名称。要让名称更新生效，需要重新构建 IPA 并通过 SideStore 更新安装。