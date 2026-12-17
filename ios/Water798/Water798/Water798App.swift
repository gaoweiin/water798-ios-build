import SwiftUI
import AppIntents

@main
struct Water798App: App {
    init() {
        // App Shortcut 中包含动态设备参数；首次启动时通知系统重新读取设备实体。
        Water798Shortcuts.updateAppShortcutParameters()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
