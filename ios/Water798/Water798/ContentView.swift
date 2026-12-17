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
        ZStack {
            pageBackground

            // The ScrollView occupies the full available window. Its content remains
            // inside the safe area, while the background extends behind the notch
            // and the Home Indicator on iPhone 13 and other iPhone sizes.
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    serverPanel
                    siriPanel
                    devicesPanel
                    statusPanel

                    Text("喝水 · 智能饮水控制")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.42))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 2)
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 28)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .preferredColorScheme(.dark)
        .task { loadSavedConfig() }
    }

    private var pageBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.025, green: 0.075, blue: 0.19),
                    Color(red: 0.025, green: 0.12, blue: 0.27),
                    Color(red: 0.015, green: 0.055, blue: 0.15)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.cyan.opacity(0.16))
                .frame(width: 260, height: 260)
                .blur(radius: 76)
                .offset(x: 160, y: -330)

            Circle()
                .fill(Color.blue.opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 90)
                .offset(x: -160, y: 300)
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack(spacing: 14) {
            Image(systemName: "drop.fill")
                .font(.system(size: 31, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(colors: [.white, .cyan], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 64, height: 64)
                .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 21, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 21, style: .continuous)
                        .stroke(.white.opacity(0.14), lineWidth: 1)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text("喝水")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("智能饮水设备控制")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.66))
            }

            Spacer(minLength: 8)

            Image(systemName: "wave.3.right")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(.cyan.opacity(0.9))
                .padding(11)
                .background(.white.opacity(0.08), in: Circle())
        }
        .padding(.top, 4)
        .padding(.bottom, 2)
    }

    private var serverPanel: some View {
        panel {
            VStack(alignment: .leading, spacing: 14) {
                panelHeading("服务器连接", subtitle: "配置公网服务，仅需设置一次。", symbol: "server.rack")

                VStack(alignment: .leading, spacing: 7) {
                    fieldLabel("服务器 HTTPS 地址")
                    TextField("https://example.com", text: $serverURL)
                        .textContentType(.URL)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .tint(.cyan)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 48)
                        .background(.white.opacity(0.075), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .stroke(.white.opacity(0.09), lineWidth: 1)
                        }
                }

                VStack(alignment: .leading, spacing: 7) {
                    fieldLabel("快捷指令 Token")
                    SecureField("SHORTCUT_API_TOKEN", text: $token)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .tint(.cyan)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 48)
                        .background(.white.opacity(0.075), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .stroke(.white.opacity(0.09), lineWidth: 1)
                        }
                }

                Button {
                    Task { await saveAndSync() }
                } label: {
                    HStack(spacing: 9) {
                        if isWorking {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: "arrow.triangle.2.circlepath")
                        }
                        Text(isWorking ? "正在连接…" : "保存配置并同步设备")
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
                    .background(
                        LinearGradient(colors: [Color(red: 0.0, green: 0.54, blue: 0.92), Color(red: 0.0, green: 0.72, blue: 0.88)], startPoint: .leading, endPoint: .trailing),
                        in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
                .disabled(isWorking || serverURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || token.isEmpty)
                .opacity(isWorking || serverURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || token.isEmpty ? 0.62 : 1)
            }
        }
    }

    private var siriPanel: some View {
        panel {
            VStack(alignment: .leading, spacing: 13) {
                panelHeading("Siri 语音控制", subtitle: "一条 App Intent 控制全部饮水设备。", symbol: "waveform")

                phraseRow("用喝水打开3楼冷水", symbol: "play.fill", tint: .cyan)
                phraseRow("用喝水停止3楼冷水", symbol: "stop.fill", tint: .orange)

                Text("“3楼冷水”会映射到服务器配置中的“教2-3温水”。语音指令通过公网服务执行，无需手机连接设备所在 Wi-Fi。")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.61))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var devicesPanel: some View {
        panel {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center) {
                    panelHeading("已同步设备", subtitle: devices.isEmpty ? "连接服务器后自动读取设备。" : "共同步 \(devices.count) 台设备。", symbol: "waterbottle")
                    Spacer(minLength: 4)
                    if !devices.isEmpty {
                        Text("\(devices.count) 台")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.cyan)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.cyan.opacity(0.12), in: Capsule())
                    }
                }

                if devices.isEmpty {
                    HStack(spacing: 10) {
                        Image(systemName: "tray")
                            .foregroundStyle(.white.opacity(0.45))
                        Text("暂未加载设备列表")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.55))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
                } else {
                    ForEach(devices) { device in
                        HStack(spacing: 11) {
                            Image(systemName: "drop.fill")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(.cyan)
                                .frame(width: 34, height: 34)
                                .background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 11, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(displayName(for: device))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                Text(device.name)
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.48))
                            }

                            Spacer(minLength: 4)
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 15))
                                .foregroundStyle(.green.opacity(0.9))
                        }
                        .padding(.vertical, 3)
                    }
                }
            }
        }
    }

    private var statusPanel: some View {
        panel {
            HStack(alignment: .top, spacing: 11) {
                Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(isError ? Color.orange : Color.green)
                    .padding(.top, 1)

                VStack(alignment: .leading, spacing: 4) {
                    Text(isError ? "连接提示" : "连接状态")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.65))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private func panel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(17)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Color(red: 0.035, green: 0.12, blue: 0.24).opacity(0.82),
                in: RoundedRectangle(cornerRadius: 22, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.10), lineWidth: 1)
            }
    }

    private func panelHeading(_ title: String, subtitle: String, symbol: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.cyan)
                .frame(width: 30, height: 30)
                .background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.53))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func fieldLabel(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.medium))
            .foregroundStyle(.white.opacity(0.72))
    }

    private func phraseRow(_ phrase: String, symbol: String, tint: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 27, height: 27)
                .background(tint.opacity(0.13), in: Circle())
            Text(phrase)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.9))
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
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
