# Water798：无 Mac 云端生成 SideStore IPA

不需要自己的 Mac。使用 GitHub Actions 的托管 macOS runner 在云端执行 Xcode 编译，然后下载未签名 IPA，再交给 iPhone 上的 SideStore 签名安装。

本包仅包含 iOS 客户端工程和云端构建工作流，不包含 water798 Python 后端、`config.json`、设备 DID 或服务器 Token。服务器地址和 Token 仍在 iPhone App 首次启动时填写。

## 一、把工程上传到 GitHub（Windows 浏览器即可）

1. 登录 https://github.com，创建一个新仓库，例如 `water798-ios-build`。
2. 建议此仓库设为 **Public**：GitHub 官方说明，公开仓库使用标准 GitHub-hosted runner 免费且不限量。这个构建包不含服务端配置、设备 DID 或 Token；不要把完整 water798 后端仓库公开。
3. 解压本包，在 Windows 文件资源管理器中打开解压后的 `water798-ios-cloud-build-kit` 文件夹。
4. 打开“查看 → 显示 → 隐藏的项目”，确认能看到 `.github` 文件夹。
5. 进入 GitHub 新仓库，选择 **Add file → Upload files**。
6. 将本包文件夹里的内容上传到仓库根目录：必须让 `.github` 和 `ios` 直接位于仓库根目录，不能多套一层 `water798-ios-cloud-build-kit/`。
7. 填写提交说明，例如 `Add Water798 iOS cloud build`，点击提交到默认分支（通常是 `main`）。

GitHub 网页支持拖放文件夹/文件上传；单次网页上传最多 100 个文件。本包文件数量低于此限制。

## 二、在 GitHub 云端构建

1. 打开仓库顶部的 **Actions**。
2. 左侧选择 **Build unsigned Water798 IPA**。
3. 点击 **Run workflow**，分支选择 `main`，再次点击 **Run workflow**。
4. 等待工作流结束。绿色勾表示构建步骤成功；失败时点开失败步骤查看日志。
5. 打开这次运行详情页，在页面底部 **Artifacts** 区域下载 `Water798-unsigned-ipa`。
6. 下载得到的 Artifact 是 ZIP，再解压，里面的 `Water798-unsigned.ipa` 才是要导入 SideStore 的 IPA。

工作流文件必须先提交到默认分支，GitHub 才会显示手动运行按钮。构建产物保留 14 天，请及时下载。

## 三、在 iPhone 上使用 SideStore

1. 将 `Water798-unsigned.ipa` 放入 iPhone“文件”App（可用 iCloud Drive 或浏览器下载）。
2. 在“文件”中点击分享，选择 SideStore 导入；也可在 SideStore 的安装/导入界面选择 IPA，具体入口以当前 SideStore 版本为准。
3. SideStore 使用你自己的 Apple Account 对 IPA 重新签名并安装。
4. 首次打开 Water798，输入现有公网 Water798 服务的 HTTPS 根地址和 `SHORTCUT_API_TOKEN`，保存并同步设备。
5. 检查 Siri App Shortcuts 是否出现；测试口令为“嘿 Siri，用 Water798 打开 3楼冷水”。

SideStore 官方 FAQ 说明，它使用个人开发证书对导入应用重新签名；免费 Apple Account 的应用签名周期通常为 7 天，并有同时安装应用数量限制。按 SideStore 的“7 DAYS”提示定期刷新。

## 四、费用与隐私

- GitHub 标准托管 macOS runner：公开仓库免费且不限量；私有仓库使用账户的月度 compute quota，超额可能收费。
- 本包没有服务器 Token。不要把 Token 写进 Swift 源码、GitHub 仓库或工作流文件。
- 如果不希望公开完整后端，务必只上传本包内容，不要上传原始 `water798-master` 完整项目。

## 五、技术说明与限制

- 工作流在 GitHub 托管的 macOS 15 虚拟机上运行 Xcode，用户自己的电脑可以是 Windows/Linux。
- 脚本通过 `CODE_SIGNING_ALLOWED=NO` 构建标准未签名 IPA；SideStore 在安装前完成个人账号签名。
- 本包无法在当前 Linux 环境中执行 Xcode 编译，因此尚未拿到云端构建日志，也未声称 IPA 已生成。需完成上述 GitHub Actions 步骤后才会产生实际 IPA。
- iOS App 的最低部署版本为 iOS 17.0。
- Apple App Shortcuts 短语包含应用名称，因此直接 Siri 短语为“用 Water798 打开 3楼冷水”，而不是完全省略应用名的“打开3楼冷水”。
