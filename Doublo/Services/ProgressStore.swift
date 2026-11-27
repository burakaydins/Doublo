import Foundation
import GameCore
import Observation

/// Bütün dünyaların ortak kaydı: devam eden oyunlar ve ilerleme. Tek kaynak budur; oyun ekranları
/// ve harita buradan okur, buraya yazar (aynı dosyayı birden çok yerin ezmemesi için).
@MainActor
@Observable
final class ProgressStore {
    let worldOrder: [String]
    private let rules: Rules
    let engagement: EngagementRules
    @ObservationIgnored private let persistence: PersistenceService
    @ObservationIgnored private var games: [String: GameState]
    private(set) var progress: PlayerProgress
    private(set) var inventory: Inventory {
        didSet { if inventory != oldValue { inventoryUpdatedAt = Date().timeIntervalSince1970 } }
    }
    /// Envanterin son değiştiği an; iCloud birleşmesinde son güncellenen envanter alınır.
    @ObservationIgnored private var inventoryUpdatedAt: Double
    private(set) var dailyTasks: DailyTaskBoard
    private(set) var loginStreak: LoginStreak
    private(set) var collection: CharacterCollection
    private(set) var stats: PlayerStats
    private(set) var adPacing: AdPacing
    private(set) var profile: PlayerProfile
    /// Doublo Pro: bütün dünyalar açık (yıldızlar ve başarımlar yine gerçek ilerlemeyle sayılır).
    var allWorldsUnlocked = false
    @ObservationIgnored private var proBonusDay: Int?
    /// Her kayıttan sonra çağrılır (iCloud eşitlemesi buluta yazmayı planlar).
    @ObservationIgnored var onWrite: (() -> Void)?

    init(persistence: PersistenceService, worlds: [WorldDefinition], rules: Rules, engagement: EngagementRules) {
        self.persistence = persistence
        self.rules = rules
        self.engagement = engagement
        self.worldOrder = worlds.map(\.id)
        let saved = persistence.load()
        games = saved.currentGames
        inventory = saved.inventory ?? Inventory(rules: engagement)
        inventoryUpdatedAt = saved.inventoryUpdatedAt ?? 0
        loginStreak = saved.loginStreak ?? LoginStreak()
        collection = saved.collection ?? CharacterCollection.seeded(from: saved.currentGames)
        adPacing = saved.adPacing ?? AdPacing()
        stats = saved.stats ?? PlayerStats()
        profile = saved.profile ?? PlayerProfile()
        proBonusDay = saved.proBonusDay
        // Geçici değer; aşağıda ilerleme belli olunca bugünün görevleriyle değiştirilir.
        dailyTasks = saved.dailyTasks ?? DailyTaskBoard(day: -1, tasks: [])
        if let progress = saved.progress {
            self.progress = progress
        } else {
            // Eski kayıttan taşıma: yıldızlar devam eden oyunlardan, en iyi skorlar eski alandan.
            progress = PlayerProgress.migrated(
                bestScores: saved.legacyBestScores ?? [:], games: saved.currentGames, rules: rules
            )
        }
        refreshDay()
        write()
    }

    // MARK: - Gün

    /// Yerel takvime göre gün numarası (gece yarısı değişir).
    static func dayNumber(_ date: Date = Date(), calendar: Calendar = .current) -> Int {
        calendar.ordinality(of: .day, in: .era, for: date) ?? 0
    }

    /// Gün değiştiyse bugünün görevlerini kurar (uygulama öne gelince de çağrılır).
    func refreshDay() {
        let today = Self.dayNumber()
        guard dailyTasks.day != today else { return }
        let unlocked = worldOrder.filter { isUnlocked($0) }
        dailyTasks = DailyTaskBoard.generate(day: today, unlockedWorlds: unlocked, maxLevel: rules.maxLevel, rules: engagement)
        write()
    }

    // MARK: - Hamle kaydı (görevler, koleksiyon)

    struct MoveRecord {
        let completedTasks: [DailyTask]
        let bonusEarned: Bool
        let reward: Reward
        let newCharacters: [Int]
    }

    /// Hamleyi görevlere ve koleksiyona işler; kazanılan ödülü envantere ekler. (Kayıt `save` ile yazılır.)
    func record(_ result: MoveResult, state: GameState, world: String) -> MoveRecord {
        refreshDay()
        let created = result.outcome.merges.map(\.result.level)
        let task = dailyTasks.record(world: world, createdLevels: created, score: state.score,
                                     scoreGained: result.outcome.scoreGained, rules: engagement)
        inventory.add(task.reward)
        stats.record(createdLevels: created, maxLevel: rules.maxLevel, completedTasks: task.completed.count)
        var seen = created
        if let spawn = result.spawned { seen.append(spawn.tile.level) }
        let fresh = collection.discover(world: world, levels: seen)
        return MoveRecord(completedTasks: task.completed, bonusEarned: task.bonusEarned, reward: task.reward, newCharacters: fresh)
    }

    /// Oyunun başındaki karakterler de koleksiyona girer.
    func discover(_ board: Board, world: String) -> [Int] {
        let fresh = collection.discover(world: world, levels: board.tiles.map(\.level))
        if !fresh.isEmpty { write() }
        return fresh
    }

    // MARK: - Envanter

    func spendUndo() -> Bool {
        let spent = inventory.spendUndo()
        if spent { stats.recordPowerUp(); write() }
        return spent
    }

    func spendSecondChance() -> Bool {
        let spent = inventory.spendSecondChance()
        if spent { stats.recordPowerUp(); write() }
        return spent
    }

    /// Ödüllü reklamdan gelen haklar.
    func add(_ reward: Reward) {
        inventory.add(reward)
        write()
    }

    // MARK: - Reklam sıklığı (belge 8.1)

    func recordGameFinished() {
        adPacing.recordGameFinished()
        write()
    }

    func recordInterstitialShown(at now: Date = Date()) {
        adPacing.recordInterstitialShown(at: now.timeIntervalSince1970)
        write()
    }

    func recordTrackingAsked() {
        adPacing.recordTrackingAsked()
        write()
    }

    // MARK: - Günlük giriş hediyesi

    /// Art arda giriş günü (başarım); bir gün atlandıysa 0.
    var loginStreakDays: Int { loginStreak.currentStreak(today: Self.dayNumber()) }
    var canClaimLoginGift: Bool { loginStreak.canClaim(today: Self.dayNumber()) }
    var loginDayIndex: Int { loginStreak.nextDayIndex(today: Self.dayNumber(), cycle: engagement.loginRewards.count) }

    func claimLoginGift() -> Reward? {
        guard let reward = loginStreak.claim(today: Self.dayNumber(), rules: engagement) else { return nil }
        inventory.add(reward)
        stats.recordLoginStreak(loginStreak.streak)
        write()
        return reward
    }

    var canDoubleLoginGift: Bool { loginStreak.canDouble(today: Self.dayNumber()) }

    /// Ödüllü reklamdan sonra bugünün hediyesini bir kez daha verir.
    func doubleLoginGift() -> Reward? {
        guard let reward = loginStreak.double(today: Self.dayNumber(), rules: engagement) else { return nil }
        inventory.add(reward)
        write()
        return reward
    }

    func game(for worldID: String) -> GameState? { games[worldID] }

    /// Oyunu kaydeder ve ilerlemeyi günceller. Dönen değer kutlanması gerekenleri söyler.
    @discardableResult
    func save(_ state: GameState, for worldID: String) -> ProgressUpdate {
        games[worldID] = state
        let update = progress.record(
            stars: state.stars(rules: rules), score: state.score, in: worldID, worldOrder: worldOrder, rules: rules
        )
        write()
        return update
    }

    func isUnlocked(_ worldID: String) -> Bool {
        allWorldsUnlocked || isUnlockedByStars(worldID)
    }

    /// Yıldızla açılmış mı (Pro'dan bağımsız): başarımlar ve günlük görevler bunu kullanır.
    func isUnlockedByStars(_ worldID: String) -> Bool {
        progress.isUnlocked(worldID, worldOrder: worldOrder, rules: rules)
    }

    /// Doublo Pro günlük bonusu: bugün verilmediyse verir ve ödülü döndürür.
    func claimProBonus(_ reward: Reward) -> Reward? {
        let today = Self.dayNumber()
        guard proBonusDay != today else { return nil }
        proBonusDay = today
        inventory.add(reward)
        write()
        return reward
    }

    func stars(in worldID: String) -> Int { progress.stars(in: worldID) }
    func bestScore(in worldID: String) -> Int { progress.bestScore(in: worldID) }
    var totalStars: Int { progress.totalStars }
    var maxStars: Int { PlayerProgress.maxStars(worldCount: worldOrder.count, rules: rules) }
    var starsPerWorld: Int { rules.starThresholds.count }
    var goldenBoardEarned: Bool { progress.goldenBoardEarned }

    /// Dünyanın taçlı (son seviye) karakteri oluşturuldu mu. Albümden okunur: son seviye ancak birleşmeyle oluşur.
    func isCrowned(_ worldID: String) -> Bool { collection.isDiscovered(world: worldID, level: rules.maxLevel) }
    var crownedWorldCount: Int { worldOrder.filter(isCrowned).count }

    // MARK: - Profil

    /// Takma ad (en çok `maxLength` karakter); yalnızca cihazda ve oyuncunun iCloud kaydında.
    func setNickname(_ name: String, maxLength: Int) {
        profile.setNickname(name, maxLength: maxLength, at: Date().timeIntervalSince1970)
        write()
    }

    /// Avatar: yalnızca albümde açılmış bir karakter seçilebilir.
    func setAvatar(world: String, level: Int) {
        guard collection.isDiscovered(world: world, level: level) else { return }
        profile.setAvatar(world: world, level: level, at: Date().timeIntervalSince1970)
        write()
    }

    // MARK: - Sıfırlama

    /// Bütün ilerlemeyi siler (Ayarlar > İlerlemeyi sıfırla, ebeveyn kilidi ve onayla). Reklam sıklığı kalır:
    /// sıfırlamak ilk oyunların reklamsız hakkını yeniden vermez.
    func resetAll() {
        games = [:]
        progress = PlayerProgress()
        inventory = Inventory(rules: engagement)
        loginStreak = LoginStreak()
        collection = CharacterCollection()
        stats = PlayerStats()
        profile = PlayerProfile()
        dailyTasks = DailyTaskBoard(day: -1, tasks: [])
        refreshDay()
        write()
    }

    // MARK: - iCloud eşitlemesi

    /// Cihazlar arasında eşitlenen kalıcı ilerleme (devam eden oyunlar, görevler, reklam sıklığı hariç).
    var syncSnapshot: SyncSnapshot {
        SyncSnapshot(progress: progress, stats: stats, collection: collection, loginStreak: loginStreak,
                     inventory: inventory, inventoryUpdatedAt: inventoryUpdatedAt, profile: profile)
    }

    /// Birleştirilmiş kaydı uygular. Yıldız ya da albüm büyüdüyse `true` (geri yükleme duyurusu için).
    @discardableResult
    func apply(_ snapshot: SyncSnapshot) -> Bool {
        let grew = snapshot.progress.totalStars > progress.totalStars || snapshot.collection.count > collection.count
        progress = snapshot.progress
        stats = snapshot.stats
        collection = snapshot.collection
        loginStreak = snapshot.loginStreak
        inventory = snapshot.inventory
        inventoryUpdatedAt = snapshot.inventoryUpdatedAt
        profile = snapshot.profile
        write()
        return grew
    }

    private func write() {
        persistence.save(SaveData(currentGames: games, progress: progress, legacyBestScores: nil, inventory: inventory,
                                  dailyTasks: dailyTasks, loginStreak: loginStreak, collection: collection,
                                  adPacing: adPacing, stats: stats, inventoryUpdatedAt: inventoryUpdatedAt, profile: profile,
                                  proBonusDay: proBonusDay))
        onWrite?()
    }
}
