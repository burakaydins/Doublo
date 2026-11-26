import Foundation

/// Oyuncunun profili: takma ad ve avatar (albümde açtığı bir karakter). Yalnızca cihazda ve oyuncunun kendi
/// iCloud kaydında durur; kimseyle paylaşılmaz. Eşitlemede en son değiştirilen profil geçerlidir.
public struct PlayerProfile: Hashable, Codable, Sendable {
    public internal(set) var nickname: String = ""
    public internal(set) var avatarWorld: String?
    public internal(set) var avatarLevel: Int?
    /// Son değişiklik anı (1970'ten saniye).
    public internal(set) var updatedAt: Double = 0

    public init() {}

    /// Takma ad: baştaki/sondaki boşluklar atılır, en çok `maxLength` karakter.
    public mutating func setNickname(_ name: String, maxLength: Int, at time: Double) {
        let trimmed = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxLength))
            .trimmingCharacters(in: .whitespaces)
        guard trimmed != nickname else { return }
        nickname = trimmed
        updatedAt = time
    }

    public mutating func setAvatar(world: String, level: Int, at time: Double) {
        guard world != avatarWorld || level != avatarLevel else { return }
        avatarWorld = world
        avatarLevel = level
        updatedAt = time
    }

    public func merged(with other: PlayerProfile) -> PlayerProfile {
        other.updatedAt > updatedAt ? other : self
    }
}
