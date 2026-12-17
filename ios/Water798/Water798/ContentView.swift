import SwiftUI
import AppIntents

@MainActor
struct ContentView: View {
    @State private var serverURL = ""
    @State private var token = ""
    @State private var devices: [WaterDeviceDTO] = []
    @State private var statusMessage = "请填写公网 HTTPS 地址和快捷指令 Token。"
    @State private var isWorking = false
    @State private var isError = false

    var body: some View {
        NavigationStack {
            Form {
                Section("服务器连接") {
                    TextField("https://example.com", text: $serverURL)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                    SecureField("SHORTCUT_API_TOKEN", text: $token)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button {
                        Task { await saveAndSync() }
                    } label: {
                        HStack {
                            if isWorking { ProgressView() }
                            Text("保存配置并同步设备")
                        }
                    }
                    .disabled(isWorking || serverURL.isEmpty || token.isEmpty)
                }

                Section("Siri 设备入口") {
                    if devices.isEmpty {
                        Text("保存配置并同步后，服务器登记的设备会自动成为 Siri 可选参数。")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(devices) { device in
                            VStack(alignment: .leading, spacing: 3) {
                                Text(displayName(for: device))
                                    .font(.body.weight(.medium))
                                Text(device.name)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                Section("使用方式") {
                    Label("用 Water798 打开 3楼冷水", systemImage: "mic.fill")
                    Label("用 Water798 停止 3楼冷水", systemImage: "stop.circle")
                    Text("“3楼冷水”会映射到服务器配置中的“教2-3温水”。所有设备通过同一套 App Intent 和服务器 API 控制。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("连接状态") {
                    Text(statusMessage)
                        .foregroundStyle(isError ? .red : .secondary)
                        .font(.footnote)
                }
            }
            .navigationTitle("Water798")
            .task { loadSavedConfig() }
        }
    }

    private func loadSavedConfig() {
        do {
            if let config = try ConfigVault.load() {
                serverURL = config.serverURL
                token = config.token
                Task { await refreshDevices() }
            }
        } catch {
            statusMessage = error.localizedDescription
            isError = true
        }
    }

    @MainActor
    private func saveAndSync() async {
        isWorking = true
        defer { isWorking = false }
        do {
            let normalizedURL = serverURL.trimmingCharacters(in: .whitespacesAndNewlines)
                .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            guard normalizedURL.hasPrefix("https://") else {
                throw WaterAPIError.invalidServerURL
            }
            try ConfigVault.save(Water798Config(serverURL: normalizedURL, token: token))
            try await syncDevices()
        } catch {
            statusMessage = error.localizedDescription
            isError = true
        }
    }

    @MainActor
    private func refreshDevices() async {
        isWorking = true
        defer { isWorking = false }
        do {
            try await syncDevices()
        } catch {
            statusMessage = error.localizedDescription
            isError = true
        }
    }

    @MainActor
    private func syncDevices() async throws {
        devices = try await WaterAPI.fetchDevices()
        Water798Shortcuts.updateAppShortcutParameters()
        statusMessage = "已同步 \(devices.count) 台设备。Siri 的设备参数已更新。"
        isError = false
    }

    private func displayName(for device: WaterDeviceDTO) -> String {
        if device.aliases.contains(where: { WaterDeviceEntity.normalize($0) == "3楼冷水" }) {
            return "3楼冷水"
        }
        if let alias = device.aliases.first(where: { $0.contains("楼热水") }) { return alias }
        if let alias = device.aliases.first(where: { $0.contains("楼温水") }) { return alias }
        return device.name
    }
}
