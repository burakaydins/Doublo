/// Geçerli bir hamlenin sonucu.
public struct MoveResult: Hashable, Sendable {
    public let outcome: MoveOutcome
    /// Hamleden sonra doğan karakter. Kaydırmadan sonra tahta hiç boş kalmıyorsa `nil` olabilir
    /// (kaydırma geçerliyse en az bir hücre boşalmıştır, pratikte hep doludur).
    public let spawned: Spawn?
    /// Bu hamleyle bu oyunda yeni kazanılan yıldız sayısı.
    public let newStars: Int
    /// Bu oyunda son seviyeye ilk kez ulaşıldı ("Devam et" sorusu için).
    public let reachedMaxLevel: Bool
}

/// Bir oyunun bütün durumu. Kaydedilebilir: uygulama kapanıp açılınca oyun ve rastgelelik kaldığı yerden sürer.
/// Kurallar durumla birlikte saklanmaz; yapılandırma değişirse yeni değerler devam eden oyuna da uygulanır.
public struct GameState: Hashable, Codable, Sendable {
    public private(set) var board: Board
    public private(set) var score: Int
    public private(set) var rng: SeededRandom
    public private(set) var moveCount: Int
    /// Bu oyunda ulaşılan en yüksek seviye. Geri alınca düşmez (kazanılan yıldız kalır).
    public private(set) var maxLevelReached: Int
    public private(set) var secondChanceUsed: Bool
    private var nextTileID: Int
    private var undoSnapshot: Snapshot?

    private struct Snapshot: Hashable, Codable, Sendable {
        let board: Board
        let score: Int
        let rng: SeededRandom
        let moveCount: Int
        let nextTileID: Int
    }

    /// Verilen tahtayla başlar. Testler ve ileride hazır başlangıçlı modlar için.
    public init(board: Board, seed: UInt64, score: Int = 0, secondChanceUsed: Bool = false) {
        self.board = board
        self.score = score
        self.rng = SeededRandom(seed: seed)
        self.moveCount = 0
        self.maxLevelReached = board.maxLevel
        self.secondChanceUsed = secondChanceUsed
        self.nextTileID = (board.tiles.map(\.id).max() ?? 0) + 1
        self.undoSnapshot = nil
    }

    /// Yeni oyun: boş tahtaya `startTiles` kadar karakter koyar.
    public static func new(seed: UInt64, rules: Rules) -> GameState {
        var game = GameState(board: Board(size: rules.boardSize), seed: seed)
        for _ in 0..<rules.startTiles {
            game.spawnTile(rules: rules)
        }
        game.maxLevelReached = game.board.maxLevel
        return game
    }

    public var canUndo: Bool {
        undoSnapshot != nil
    }

    public func stars(rules: Rules) -> Int {
        Stars.count(forMaxLevel: maxLevelReached, thresholds: rules.starThresholds)
    }

    /// Tahta dolu ve hiçbir birleşme mümkün değilse oyun biter.
    public func isOver(rules: Rules) -> Bool {
        board.isFull && !Mover.hasAdjacentMerge(board, maxLevel: rules.maxLevel)
    }

    /// Kaydırır. Hiçbir şey hareket etmezse hamle sayılmaz, durum değişmez ve `nil` döner.
    public mutating func move(_ direction: Direction, rules: Rules) -> MoveResult? {
        var ids = nextTileID
        guard let outcome = Mover.slide(board, direction, maxLevel: rules.maxLevel, nextTileID: &ids) else {
            return nil
        }

        undoSnapshot = Snapshot(board: board, score: score, rng: rng, moveCount: moveCount, nextTileID: nextTileID)
        let starsBefore = stars(rules: rules)
        let reachedBefore = maxLevelReached

        board = outcome.board
        nextTileID = ids
        score += outcome.scoreGained
        moveCount += 1
        maxLevelReached = max(maxLevelReached, outcome.highestCreatedLevel)
        let spawned = spawnTile(rules: rules)

        return MoveResult(
            outcome: outcome,
            spawned: spawned,
            newStars: stars(rules: rules) - starsBefore,
            reachedMaxLevel: reachedBefore < rules.maxLevel && maxLevelReached >= rules.maxLevel
        )
    }

    /// Son hamleyi geri alır. Arka arkaya iki kez geri alınamaz.
    @discardableResult
    public mutating func undo() -> Bool {
        guard let snapshot = undoSnapshot else { return false }
        board = snapshot.board
        score = snapshot.score
        rng = snapshot.rng
        moveCount = snapshot.moveCount
        nextTileID = snapshot.nextTileID
        undoSnapshot = nil
        return true
    }

    /// İkinci şans: oyun bitmişse ve bu oyunda kullanılmamışsa en düşük seviyeli karakterleri siler.
    /// Aynı seviyede fazla aday varsa tohumlu rastgelelikle seçilir. Silinen karakterleri döndürür.
    public mutating func useSecondChance(rules: Rules) -> [Tile]? {
        guard !secondChanceUsed, isOver(rules: rules) else { return nil }

        let candidates = board.positions.compactMap { position in
            board[position].map { (tile: $0, position: position, key: rng.next()) }
        }
        let chosen = candidates
            .sorted { ($0.tile.level, $0.key) < ($1.tile.level, $1.key) }
            .prefix(rules.secondChanceRemoveCount)

        for item in chosen {
            board[item.position] = nil
        }
        secondChanceUsed = true
        undoSnapshot = nil
        return chosen.map(\.tile)
    }

    @discardableResult
    private mutating func spawnTile(rules: Rules) -> Spawn? {
        guard let spawn = Spawner.spawn(on: board, rules: rules, rng: &rng, nextTileID: &nextTileID) else { return nil }
        board[spawn.position] = spawn.tile
        return spawn
    }
}
