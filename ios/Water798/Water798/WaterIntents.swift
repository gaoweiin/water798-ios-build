import AppIntents

struct StartWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "打开饮水机"
    static var description = IntentDescription("通过 Water798 公网服务启动指定饮水机接水。")

    @Parameter(title: "饮水设备")
    var device: WaterDeviceEntity

    static var parameterSummary: some ParameterSummary {
        Summary("打开 \(\.$device)")
    }

    func perform() async throws -> some ProvidesDialog {
        let message = try await WaterAPI.control(did: device.id, start: true)
        return .result(dialog: "已向\(device.voiceName)发送开始接水指令。\(message)")
    }
}

struct StopWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "停止饮水机"
    static var description = IntentDescription("通过 Water798 公网服务停止指定饮水机接水。")

    @Parameter(title: "饮水设备")
    var device: WaterDeviceEntity

    static var parameterSummary: some ParameterSummary {
        Summary("停止 \(\.$device)")
    }

    func perform() async throws -> some ProvidesDialog {
        let message = try await WaterAPI.control(did: device.id, start: false)
        return .result(dialog: "已向\(device.voiceName)发送停止接水指令。\(message)")
    }
}

struct Water798Shortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        [
            AppShortcut(
                intent: StartWaterIntent(),
                phrases: [
                    "用\(.applicationName)打开\(\.$device)",
                    "在\(.applicationName)中打开\(\.$device)",
                    "使用\(.applicationName)开始\(\.$device)接水"
                ],
                shortTitle: "打开饮水机",
                systemImageName: "drop.fill"
            ),
            AppShortcut(
                intent: StopWaterIntent(),
                phrases: [
                    "用\(.applicationName)停止\(\.$device)",
                    "在\(.applicationName)中停止\(\.$device)",
                    "使用\(.applicationName)关闭\(\.$device)"
                ],
                shortTitle: "停止饮水机",
                systemImageName: "stop.circle.fill"
            )
        ]
    }
}
