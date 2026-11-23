import Foundation

public enum RulesError: Error, Equatable {
    case invalid(String)
}

/// Oyun kuralı ayarları. Değerler uygulamanın `GameConfig.json` dosyasından gelir; kodda sabit yazılmaz.
public struct Rules: Equatable, Sendable {
    public let boardSize: Int
    public let startTiles: Int
    public let level2SpawnChance: Double
    public let maxLevel: Int
    public let starThresholds: [Int]
    /// Bir dünyada bu kadar yıldız kazanılınca sıradaki dünya açılır.
    public let unlockNextWorldAt: Int
    public let secondChanceRemoveCount: Int

    public init(
        boardSize: Int,
        startTiles: Int,
        level2SpawnChance: Double,
        maxLevel: Int,
        starThresholds: [Int],
        unlockNextWorldAt: Int,
        secondChanceRemoveCount: Int
    ) throws {
        guard boardSize >= 2 else { throw RulesError.invalid("board.size") }
        guard (1...boardSize * boardSize).contains(startTiles) else { throw RulesError.invalid("board.startTiles") }
        guard (0...1).contains(level2SpawnChance) else { throw RulesError.invalid("spawn.level2Chance") }
        guard maxLevel >= 2 else { throw RulesError.invalid("levels.max") }
        guard starThresholds == starThresholds.sorted(),
              starThresholds.allSatisfy({ (1...maxLevel).contains($0) }) else {
            throw RulesError.invalid("stars.thresholds")
        }
        guard (1...max(starThresholds.count, 1)).contains(unlockNextWorldAt) else {
            throw RulesError.invalid("stars.unlockNextWorldAt")
        }
        guard secondChanceRemoveCount >= 1 else { throw RulesError.invalid("rewards.secondChanceRemovesSmallest") }
        self.boardSize = boardSize
        self.startTiles = startTiles
        self.level2SpawnChance = level2SpawnChance
        self.maxLevel = maxLevel
        self.starThresholds = starThresholds
        self.unlockNextWorldAt = unlockNextWorldAt
        self.secondChanceRemoveCount = secondChanceRemoveCount
    }

    /// `GameConfig.json` içeriğinden kuralları okur. Dosyadaki diğer bölümler (reklam, animasyon) yok sayılır.
    public init(gameConfigJSON data: Data) throws {
        let file = try JSONDecoder().decode(ConfigFile.self, from: data)
        try self.init(
            boardSize: file.board.size,
            startTiles: file.board.startTiles,
            level2SpawnChance: file.spawn.level2Chance,
            maxLevel: file.levels.max,
            starThresholds: file.stars.thresholds,
            unlockNextWorldAt: file.stars.unlockNextWorldAt,
            secondChanceRemoveCount: file.rewards.secondChanceRemovesSmallest
        )
    }
}

private struct ConfigFile: Decodable {
    struct BoardSection: Decodable { let size: Int; let startTiles: Int }
    struct SpawnSection: Decodable { let level2Chance: Double }
    struct LevelsSection: Decodable { let max: Int }
    struct StarsSection: Decodable { let thresholds: [Int]; let unlockNextWorldAt: Int }
    struct RewardsSection: Decodable { let secondChanceRemovesSmallest: Int }

    let board: BoardSection
    let spawn: SpawnSection
    let levels: LevelsSection
    let stars: StarsSection
    let rewards: RewardsSection
}
