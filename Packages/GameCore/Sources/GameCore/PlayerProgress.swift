/// Bir dünyadaki kalıcı kazanımlar.
public struct WorldRecord: Hashable, Codable, Sendable {
    public var stars: Int = 0
    public var bestScore: Int = 0
}

/// `PlayerProgress.record` sonucu: arayüzün kutlaması gerekenler.
public struct ProgressUpdate: Equatable, Sendable {
    /// Bu kayıtla dünyada yeni kazanılan yıldız sayısı (dünyanın önceki en iyisine göre).
    public let newStars: Int
    /// Bu kayıtla ilk kez açılan dünyalar.
    public let newlyUnlocked: [String]
    /// Bütün yıldızlar bu kayıtla tamamlandı (altın tahta).
    public let goldenBoardEarned: Bool
}

/// Oyuncunun bütün dünyalardaki ilerlemesi (belge 3.3).
/// - Yıldızlar kalıcıdır, hiç azalmaz.
/// - İlk dünya baştan açıktır; bir dünyada `unlockNextWorldAt` yıldız sıradakini açar.
/// - Toplam yıldız sabit değildir, mevcut dünya sayısından hesaplanır.
/// - Bütün yıldızları toplayan altın tahtayı kazanır; sonradan dünya eklense de ödül geri alınmaz.
public struct PlayerProgress: Hashable, Codable, Sendable {
    public internal(set) var worlds: [String: WorldRecord] = [:]
    public internal(set) var goldenBoardEarned = false

    public init() {}

    public func stars(in worldID: String) -> Int {
        worlds[worldID]?.stars ?? 0
    }

    public func bestScore(in worldID: String) -> Int {
        worlds[worldID]?.bestScore ?? 0
    }

    public var totalStars: Int {
        worlds.values.reduce(0) { $0 + $1.stars }
    }

    public static func maxStars(worldCount: Int, rules: Rules) -> Int {
        worldCount * rules.starThresholds.count
    }

    public func isUnlocked(_ worldID: String, worldOrder: [String], rules: Rules) -> Bool {
        guard let index = worldOrder.firstIndex(of: worldID) else { return false }
        if index == 0 { return true }
        return stars(in: worldOrder[index - 1]) >= rules.unlockNextWorldAt
    }

    /// Bir oyunun durumunu işler: yıldız ve en iyi skor sadece yükselir.
    public mutating func record(stars: Int, score: Int, in worldID: String, worldOrder: [String], rules: Rules) -> ProgressUpdate {
        let unlockedBefore = Set(worldOrder.filter { isUnlocked($0, worldOrder: worldOrder, rules: rules) })
        var entry = worlds[worldID] ?? WorldRecord()
        let capped = min(max(stars, 0), rules.starThresholds.count)
        let gained = max(capped - entry.stars, 0)
        entry.stars = max(entry.stars, capped)
        entry.bestScore = max(entry.bestScore, score)
        worlds[worldID] = entry

        let newlyUnlocked = worldOrder.filter {
            !unlockedBefore.contains($0) && isUnlocked($0, worldOrder: worldOrder, rules: rules)
        }
        var golden = false
        if !goldenBoardEarned, !worldOrder.isEmpty,
           worldOrder.allSatisfy({ self.stars(in: $0) >= rules.starThresholds.count }) {
            goldenBoardEarned = true
            golden = true
        }
        return ProgressUpdate(newStars: gained, newlyUnlocked: newlyUnlocked, goldenBoardEarned: golden)
    }

    /// Eski kayıt biçiminden (sadece devam eden oyunlar ve en iyi skorlar) ilerleme çıkarır.
    public static func migrated(bestScores: [String: Int], games: [String: GameState], rules: Rules) -> PlayerProgress {
        var progress = PlayerProgress()
        for id in Set(bestScores.keys).union(games.keys) {
            var entry = WorldRecord()
            entry.bestScore = bestScores[id] ?? 0
            if let game = games[id] {
                entry.stars = game.stars(rules: rules)
                entry.bestScore = max(entry.bestScore, game.score)
            }
            progress.worlds[id] = entry
        }
        return progress
    }
}
