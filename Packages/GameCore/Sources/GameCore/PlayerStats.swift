/// Başarımlar için kalıcı sayaçlar (belge 9.4). Hiç azalmaz.
public struct PlayerStats: Hashable, Codable, Sendable {
    public internal(set) var merges = 0
    /// Oluşturulan taçlı (en yüksek seviye) karakter sayısı.
    public internal(set) var crowns = 0
    public internal(set) var dailyTasksCompleted = 0
    /// Kullanılan güçlendiriciler: geri al ve ikinci şans.
    public internal(set) var powerUpsUsed = 0
    /// Ulaşılan en uzun art arda giriş serisi (profil).
    public internal(set) var longestLoginStreak = 0

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case merges, crowns, dailyTasksCompleted, powerUpsUsed, longestLoginStreak
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        merges = try container.decodeIfPresent(Int.self, forKey: .merges) ?? 0
        crowns = try container.decodeIfPresent(Int.self, forKey: .crowns) ?? 0
        dailyTasksCompleted = try container.decodeIfPresent(Int.self, forKey: .dailyTasksCompleted) ?? 0
        powerUpsUsed = try container.decodeIfPresent(Int.self, forKey: .powerUpsUsed) ?? 0
        longestLoginStreak = try container.decodeIfPresent(Int.self, forKey: .longestLoginStreak) ?? 0
    }

    /// Bir hamlede oluşan karakterleri ve tamamlanan görevleri sayar.
    public mutating func record(createdLevels: [Int], maxLevel: Int, completedTasks: Int) {
        merges += createdLevels.count
        crowns += createdLevels.filter { $0 >= maxLevel }.count
        dailyTasksCompleted += max(completedTasks, 0)
    }

    public mutating func recordPowerUp() {
        powerUpsUsed += 1
    }

    /// Giriş hediyesi alınınca güncel seri; en uzunu saklanır.
    public mutating func recordLoginStreak(_ days: Int) {
        longestLoginStreak = max(longestLoginStreak, days)
    }
}
