# Water798：生成 SideStore 可导入的未签名 IPA

## 重要说明

`.ipa` 必须包含真正编译出来的 iOS `.app`。本仓库交付的是 Xcode 工程源码；IPA 需要在 macOS + 完整 Xcode（包含 iOS SDK）环境中构建。不能在 Linux/Windows 上仅靠压缩源码生成可安装 IPA。

## 方法 A：Mac 一键构建

1. 安装并首次启动 Xcode，完成许可协议和 iOS 平台组件安装。
2. 解压项目，在终端进入项目目录。
3. 执行：

   ```bash
   cd water798-master
   chmod +x ios/Water798/build-unsigned-ipa.sh
   ./ios/Water798/build-unsigned-ipa.sh
   ```

4. 成功后会生成：

   ```text
   dist/Water798-unsigned.ipa
   ```

脚本使用 `CODE_SIGNING_ALLOWED=NO` 和 `CODE_SIGNING_REQUIRED=NO` 构建，不需要配置 Apple Developer Team 或 provisioning profile。脚本会检查 IPA ZIP 格式和 `Payload/Water798.app/Info.plist` 是否存在。

## 方法 B：GitHub Actions 云端构建

1. 将整个项目提交到自己的 GitHub 仓库。
2. 打开仓库的 **Actions** 页面。
3. 选择 **Build unsigned Water798 IPA**，点击 **Run workflow**。
4. 工作流完成后，在本次运行页面下载 `Water798-unsigned-ipa` artifact，解压得到 `Water798-unsigned.ipa`。

工作流同样不需要 Apple 证书或开发者团队，因为它只生成未签名 IPA；最终签名由 SideStore 在设备安装流程中完成。

## 导入 SideStore

1. 把 `Water798-unsigned.ipa` 传到 iPhone（例如 AirDrop、iCloud Drive 或文件共享）。
2. 在 iPhone「文件」中找到 IPA，使用分享菜单选择 SideStore；也可以在 SideStore 的 Sources/导入界面选择本地 IPA（具体入口以安装的 SideStore 版本为准）。
3. 等待 SideStore 使用你的 Apple Account 签名并安装。
4. 首次打开 Water798，输入公网 HTTPS 服务地址和后端 `SHORTCUT_API_TOKEN`，然后同步设备。
5. 测试 Siri 短语：`嘿 Siri，用 Water798 打开 3楼冷水`。

## 限制和故障排查

- 项目最低部署版本为 iOS 17.0，请确认 iPhone 的系统版本不低于此版本。
- 免费 Apple Account 有应用数量和签名有效期限制。请以 SideStore 当前 FAQ 为准；其文档说明免费账户通常需要在 7 天期限内刷新应用，并存在同时安装应用数限制。
- IPA 不包含你的服务器 Token。请在 iPhone App 内填写，不要把 Token 写进源码或公开仓库。
- 本脚本生成的是未签名 IPA，不代表已完成 SideStore 安装或真机 Siri 验收。
