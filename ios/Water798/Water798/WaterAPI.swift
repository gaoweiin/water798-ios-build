import Foundation

struct WaterDeviceDTO: Decodable, Identifiable, Sendable {
    let did: String
    let name: String
    let aliases: [String]
    let active: Bool?
    let state: String?

    var id: String { did }
}

private struct DeviceListResponse: Decodable {
    let ok: Bool
    let msg: String?
    let devices: [WaterDeviceDTO]?
}

private struct ActionResponse: Decodable {
    let ok: Bool
    let msg: String?
}

private struct DeviceBody: Encodable {
    let did: String
}

enum WaterAPIError: LocalizedError {
    case missingConfiguration
    case invalidServerURL
    case serverRejected(String)
    case httpStatus(Int)
    case emptyDeviceList

    var errorDescription: String? {
        switch self {
        case .missingConfiguration:
            return "尚未配置服务器地址和快捷指令 Token，请先打开 Water798 应用完成设置。"
        case .invalidServerURL:
            return "服务器地址无效。请填写以 https:// 开头的公网地址。"
        case .serverRejected(let message):
            return message
        case .httpStatus(let code):
            return "服务器返回 HTTP \(code)。请检查公网服务是否正常。"
        case .emptyDeviceList:
            return "服务器没有返回可控制的饮水机，请检查 config.json。"
        }
    }
}

enum WaterAPI {
    static func fetchDevices() async throws -> [WaterDeviceDTO] {
        let response: DeviceListResponse = try await send(
            path: "/api/shortcut/devices",
            method: "GET",
            body: Optional<Data>.none
        )
        guard response.ok else {
            throw WaterAPIError.serverRejected(response.msg ?? "读取设备列表失败")
        }
        let devices = response.devices ?? []
        guard !devices.isEmpty else { throw WaterAPIError.emptyDeviceList }
        return devices
    }

    static func control(did: String, start: Bool) async throws -> String {
        let payload = try JSONEncoder().encode(DeviceBody(did: did))
        let path = start ? "/api/shortcut/drink/start" : "/api/shortcut/drink/end"
        let response: ActionResponse = try await send(path: path, method: "POST", body: payload)
        guard response.ok else {
            throw WaterAPIError.serverRejected(response.msg ?? "饮水机控制失败")
        }
        return response.msg ?? (start ? "已发送开始接水指令" : "已发送停止接水指令")
    }

    private static func send<T: Decodable>(
        path: String,
        method: String,
        body: Data?
    ) async throws -> T {
        guard let config = try ConfigVault.load(),
              !config.serverURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !config.token.isEmpty else {
            throw WaterAPIError.missingConfiguration
        }

        let trimmedURL = config.serverURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard var components = URLComponents(string: trimmedURL),
              components.scheme?.lowercased() == "https",
              components.host != nil else {
            throw WaterAPIError.invalidServerURL
        }
        let existingPath = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let endpointPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        components.path = "/" + [existingPath, endpointPath].filter { !$0.isEmpty }.joined(separator: "/")
        components.query = nil
        components.fragment = nil
        guard let url = components.url else { throw WaterAPIError.invalidServerURL }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 20
        request.setValue("Bearer \(config.token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw WaterAPIError.serverRejected("服务器没有返回有效的 HTTP 响应")
        }
        guard (200..<300).contains(http.statusCode) else {
            if let decoded = try? JSONDecoder().decode(ActionResponse.self, from: data),
               let message = decoded.msg {
                throw WaterAPIError.serverRejected(message)
            }
            throw WaterAPIError.httpStatus(http.statusCode)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
