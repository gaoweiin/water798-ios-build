import AppIntents
import Foundation

struct WaterDeviceEntity: AppEntity, Hashable, Sendable {
    let id: String
    let name: String
    let aliases: [String]

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "饮水设备")
    static var defaultQuery = WaterDeviceQuery()

    var voiceName: String {
        // 对用户明确指定的别名优先使用“3楼冷水”，其实际 DID 仍是教2-3温水。
        if aliases.contains(where: { Self.normalize($0) == Self.normalize("3楼冷水") }) {
            return "3楼冷水"
        }
        if let preferred = aliases.first(where: { $0.contains("楼热水") }) {
            return preferred
        }
        if let preferred = aliases.first(where: { $0.contains("楼温水") }) {
            return preferred
        }
        return name
    }

    var displayRepresentation: DisplayRepresentation {
        let synonyms = aliases
            .filter { Self.normalize($0) != Self.normalize(voiceName) }
            .map { LocalizedStringResource(stringLiteral: $0) }
        return DisplayRepresentation(
            title: "\(voiceName)",
            subtitle: "\(name)",
            synonyms: synonyms
        )
    }

    init(id: String, name: String, aliases: [String]) {
        self.id = id
        self.name = name
        self.aliases = aliases
    }

    init(dto: WaterDeviceDTO) {
        self.init(id: dto.did, name: dto.name, aliases: dto.aliases)
    }

    static func normalize(_ value: String) -> String {
        value
            .lowercased()
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "三楼", with: "3楼")
            .replacingOccurrences(of: "二楼", with: "2楼")
            .replacingOccurrences(of: "四楼", with: "4楼")
            .replacingOccurrences(of: "五楼", with: "5楼")
            .replacingOccurrences(of: "一楼", with: "1楼")
    }
}

struct WaterDeviceQuery: EntityStringQuery {
    func entities(for identifiers: [String]) async throws -> [WaterDeviceEntity] {
        let wanted = Set(identifiers)
        return try await WaterAPI.fetchDevices()
            .map(WaterDeviceEntity.init(dto:))
            .filter { wanted.contains($0.id) }
    }

    func suggestedEntities() async throws -> [WaterDeviceEntity] {
        try await WaterAPI.fetchDevices().map(WaterDeviceEntity.init(dto:))
    }

    func entities(matching string: String) async throws -> [WaterDeviceEntity] {
        let target = WaterDeviceEntity.normalize(string)
        return try await WaterAPI.fetchDevices()
            .map(WaterDeviceEntity.init(dto:))
            .filter { device in
                let searchable = [device.name, device.voiceName] + device.aliases
                return searchable.contains {
                    WaterDeviceEntity.normalize($0).contains(target)
                        || target.contains(WaterDeviceEntity.normalize($0))
                }
            }
    }
}
