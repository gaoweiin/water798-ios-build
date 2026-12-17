# Water798 iOS App Intents

这是 Water798 项目的原生 iOS 客户端源码。它使用 App Intents + App Shortcuts 将服务器设备列表暴露给 Siri；每个动作只有一个设备参数，设备列表从 `GET /api/shortcut/devices` 动态读取，控制使用现有的 `POST /api/shortcut/drink/start` 与 `/end`。

## 关键行为

- `StartWaterIntent`：开始指定设备接水。
- `StopWaterIntent`：停止指定设备接水。
- `WaterDeviceEntity`：服务器设备对应的动态 App Entity。
- `WaterDeviceQuery`：通过服务器设备清单提供 Siri/Shortcuts 参数候选值。
- `Water798Shortcuts`：注册两组参数化 App Shortcuts（开始、停止各一组），设备参数由服务端动态提供；不需要逐台创建快捷指令。
- 3楼冷水别名来自后端 `config.json`，映射为 `教2-3温水` 的 DID `869810053145738`。
- Token 通过 iOS Keychain 保存，App Intent 在后台运行时也能读取。

## 重要：Siri 触发短语的系统约束

Apple 当前 App Shortcuts 要求每条 phrase 包含 `\(.applicationName)` 占位符，并且一条 phrase 最多包含一个 Intent 参数。因此，本项目注册的口令是：

- `用 Water798 打开 3楼冷水`
- `用 Water798 停止 3楼冷水`

Siri 会直接执行 Intent，不需要先打开 Water798，也不需要二次听写；但无法把完全不带应用名称的“打开3楼冷水”注册成原生 App Shortcut 的独立触发短语。这是 Apple App Shortcuts 的规则，不是后端限制。

## 服务器前置条件

公网 Water798 Python 服务需部署此前项目中的批量快捷指令 API，并在 `.env` 设置：

```dotenv
SHORTCUT_API_TOKEN=至少32位随机字符串
SHORTCUT_MAX_DRINK_SECONDS=60
```

`config.json` 中应保留三楼冷水别名：

```json
{
  "did": "869810053145738",
  "name": "教2-3温水",
  "ptype": 91,
  "voice_aliases": ["3楼冷水", "三楼冷水"]
}
```

## 使用 Xcode 打开

项目已包含 `Water798.xcodeproj`，在 macOS 上直接双击打开即可。`project.yml` 也保留用于需要时通过 XcodeGen 重新生成工程。项目部署目标为 iOS 17.0。

## iPhone 配置

1. 在 Xcode 的 Signing & Capabilities 中选择自己的 Apple 开发团队；如 Bundle Identifier 冲突，修改为自己的唯一标识，然后把 App 安装到 iPhone。
2. 首次打开 Water798，填写现有公网服务器的 HTTPS 根地址（例如 `https://example.com`）和 `SHORTCUT_API_TOKEN`。
3. 点击“保存配置并同步设备”。App 会验证 API、读取设备清单，并调用 `updateAppShortcutParameters()` 更新 Siri 的动态设备参数。
4. 等待系统完成快捷指令索引；随后可以直接对 Siri 说：`嘿 Siri，用 Water798 打开 3楼冷水`。
5. 停止时说：`嘿 Siri，用 Water798 停止 3楼冷水`。
6. 其他楼层的设备会从服务器列表自动同步，不需要在 iPhone 上逐台添加快捷指令。

## 安全注意

- 只接受 HTTPS URL，避免 Token 以明文传输。
- Token 存在 Keychain，不写入源码或 UserDefaults。
- API 只控制服务器 `config.json` 登记的 DID。
- 启动后的自动停止由服务器 `SHORTCUT_MAX_DRINK_SECONDS` 控制；默认 60 秒。它仍依赖公网服务器、网络及上游接口正常，首次测试应在设备旁观察。
- 不要把 Token 提交到 Git 或公开分享。

## 编译说明

本交付环境是 Linux，不能运行 Xcode、iOS Simulator 或 Apple 签名流程。因此已生成 Swift/Xcode 工程源码，但尚不能在此环境完成 iOS 编译、签名或真机 Siri 识别验收。需要在 macOS 的 Xcode 中选择开发团队后构建安装。

## SideStore 未签名 IPA

- macOS + Xcode 一键构建：`./ios/Water798/build-unsigned-ipa.sh`
- 输出：`dist/Water798-unsigned.ipa`
- 也可将项目推送到 GitHub，在 Actions 中运行 `Build unsigned Water798 IPA`，下载 `Water798-unsigned-ipa` artifact。
- 具体步骤见本目录的 `SIDESTORE_BUILD.md`。
