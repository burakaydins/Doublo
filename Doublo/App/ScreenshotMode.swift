#if DEBUG
import Foundation
import GameCore

/// Mağaza ekran görüntüleri için örnek sahneler (sadece geliştirme sürümü, belge M9).
/// `-screenshot <sahne> [-screenshotWorld <dünya>]` başlatma argümanıyla açılır; kayıt diske yazılmaz.
/// Çeken betik: `scripts/screenshots.sh`.
@MainActor
enum ScreenshotMode {
    enum Scene: String {
        case game, map, album, tasks, gift
    }

    static var scene: Scene? {
        UserDefaults.standard.string(forKey: "screenshot").flatMap(Scene.init(rawValue:))
    }

    static var world: String {
        UserDefaults.standard.string(forKey: "screenshotWorld") ?? "fruit"
    }

    /// Ekran görüntüsü kipinde gerçek kayıt yerine bellekte duran örnek kayıt.
    static func persistence(worlds: [WorldDefinition], config: AppConfig) -> PersistenceService? {
        guard let scene else { return nil }
        return MemoryPersistenceService(data: sample(scene: scene, worlds: worlds, config: config))
    }

    private static func sample(scene: Scene, worlds: [WorldDefinition], config: AppConfig) -> SaveData {
        let rules = config.rules
        let order = worlds.map(\.id)
        let today = ProgressStore.dayNumber()
        var data = SaveData()

        // İlk sekiz dünyada yıldızlar: harita açık ve dolu görünsün.
        var progress = PlayerProgress()
        let stars = [3, 3, 3, 2, 3, 2, 1, 1]
        for (index, count) in stars.enumerated() where index < order.count {
            let score = rules.starThresholds[max(0, count - 1)]
            _ = progress.record(stars: count, score: score, in: order[index], worldOrder: order, rules: rules)
        }
        data.progress = progress

        // Koleksiyon: açık dünyalarda karakterlerin bir kısmı keşfedilmiş.
        var collection = CharacterCollection()
        for (index, id) in order.prefix(stars.count).enumerated() {
            _ = collection.discover(world: id, levels: Array(1...max(3, rules.maxLevel - index)))
        }
        data.collection = collection
        data.inventory = Inventory(undos: 3, secondChances: 1)

        // Hediye: haritada kendiliğinden açılmasın; hediye sahnesinde 4. gün beklesin.
        var streak = LoginStreak()
        let claimedDays = scene == .gift ? (1...3).map { today - 4 + $0 } : [today]
        for day in claimedDays { _ = streak.claim(today: day, rules: config.engagement) }
        data.loginStreak = streak

        // Görevler: biri bitmiş, biri yarıda.
        let unlocked = order.filter { progress.isUnlocked($0, worldOrder: order, rules: rules) }
        var board = DailyTaskBoard.generate(day: today, unlockedWorlds: unlocked, maxLevel: rules.maxLevel, rules: config.engagement)
        for task in board.tasks {
            switch task.goal {
            case .create(let world, let level, let count):
                _ = board.record(world: world, createdLevels: Array(repeating: level, count: max(1, count - 1)),
                                 score: 0, scoreGained: 0, rules: config.engagement)
            case .score(let points):
                _ = board.record(world: order[0], createdLevels: [], score: points, scoreGained: points, rules: config.engagement)
            case .reachLevel:
                break
            }
        }
        data.dailyTasks = board

        data.currentGames = [world: sampleGame()]
        return data
    }

    /// Oyun: renkli, ortasında bir oyun; çeşitli seviyeler yan yana.
    private static func sampleGame() -> GameState {
        let levels = [
            [1, 2, 3, 1],
            [2, 4, 5, 2],
            [0, 3, 7, 6],
            [0, 1, 2, 8]
        ]
        var grid = Board(size: levels.count)
        var nextID = 1
        for (row, line) in levels.enumerated() {
            for (col, level) in line.enumerated() where level > 0 {
                grid[Position(row: row, col: col)] = Tile(id: nextID, level: level)
                nextID += 1
            }
        }
        return GameState(board: grid, seed: 2_026, score: 4_816)
    }
}

/// Diske yazmayan kayıt (ekran görüntüsü kipi).
final class MemoryPersistenceService: PersistenceService, @unchecked Sendable {
    private let data: SaveData

    init(data: SaveData) {
        self.data = data
    }

    func load() -> SaveData { data }
    func save(_ data: SaveData) {}
}
#endif
