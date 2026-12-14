import Foundation
import GameCore
import Observation

/// Uygulama genelinde paylaşılan servisler ve kutlama duyuruları.
@MainActor
@Observable
final class AppModel {
    /// Oyun sırasında gösterilen kısa duyuru (yeni dünya, altın tahta, görev, yeni karakter).
    enum Announcement: Equatable, Identifiable {
        case worldUnlocked(String)
        case goldenBoard
        case taskCompleted(TaskGoal, Reward)
        case dailyBonus(Reward)
        case newCharacter(world: String, level: Int)
        /// Ödüllü reklam şu an yok.
        case adUnavailable
        /// Bu cihazda ilk kez iCloud'dan önceki ilerleme geldi.
        case cloudRestored
        /// Doublo Pro günlük bonus güçlendiricisi verildi.
        case proBonus(Reward)

        var id: String {
            switch self {
            case .worldUnlocked(let worldID): "world.\(worldID)"
            case .goldenBoard: "golden"
            case .taskCompleted(let goal, _): "task.\(goal)"
            case .dailyBonus: "bonus"
            case .newCharacter(let world, let level): "char.\(world).\(level)"
            case .adUnavailable: "ad.unavailable"
            case .cloudRestored: "cloud.restored"
            case .proBonus: "pro.bonus"
            }
        }
    }

    let config: AppConfig
    let worlds: [WorldDefinition]
    let store: ProgressStore
    let settings: SettingsStore
    @ObservationIgnored let haptics: HapticsService
    @ObservationIgnored let audio: AudioService
    @ObservationIgnored let gameCenter: GameCenterService
    /// Reklam ve satın alma (belge 8). Ekranlar bunları gözlemler (fiyat, reklamsız durum).
    let ads: AdService
    let purchases: PurchaseService
    @ObservationIgnored let ageSignal: AgeSignalService
    /// iCloud ile cihazlar arası ilerleme (belge Bölüm 15).
    let cloud: CloudSyncService
    /// Bu oturumda en az bir birleşme yapıldı mı (ilk birleşme başarımı için).

    /// Sırayla gösterilecek duyurular.
    private(set) var announcements: [Announcement] = []
    /// Bu oturumda açılan, haritada "Yeni!" diye işaretlenen dünyalar (girilince kalkar).
    private(set) var newlyUnlocked: Set<String> = []

    init(config: AppConfig, worlds: [WorldDefinition]) {
        self.config = config
        self.worlds = worlds
        let settings = SettingsStore()
        self.settings = settings
        var persistence: PersistenceService = FilePersistenceService()
        #if DEBUG
        if let sample = ScreenshotMode.persistence(worlds: worlds, config: config) { persistence = sample }
        #endif
        store = ProgressStore(persistence: persistence, worlds: worlds, rules: config.rules, engagement: config.engagement)
        cloud = CloudSyncService(config: config.cloudSync, store: store, settings: settings)
        haptics = CoreHapticsService(config: config.haptics, settings: settings)
        audio = SynthAudioService(config: config.audio, settings: settings)
        gameCenter = config.gameCenter.enabled ? GameKitService(config: config.gameCenter) : DisabledGameCenterService()
        gameCenter.authenticate()
        ads = GoogleAdService(units: config.ads.units)
        purchases = StoreKitPurchaseService(ids: [
            .removeAds: config.store.removeAdsProductID, .pro: config.store.proProductID, .boards: config.store.boardsProductID
        ])
        ageSignal = AgeSignalService(gates: config.ads.ageGates)
        cloud.onRestore = { [weak self] in
            self?.announcements.append(.cloudRestored)
            self?.reportAchievements()
        }
        #if DEBUG
        // Ekran görüntüsü kipindeki örnek kayıt buluta gitmesin.
        if ScreenshotMode.scene != nil { return }
        #endif
        cloud.start()
    }

    /// Açılışta: satın alımlar, rıza formu (UMP) ve reklam SDK'sı.
    func startMonetization() async {
        #if DEBUG
        // Ekran görüntüsü kipinde rıza formu ve izin penceresi sahnenin önüne çıkmasın.
        if ScreenshotMode.scene != nil { return }
        #endif
        await purchases.start()
        applyPurchases()
        // Yaş sinyali reklam SDK'sı başlamadan önce: ilk reklam isteği de yaşa uygun gider.
        ads.apply(ageGroup: await ageSignal.resolve())
        await ads.start()
    }

    /// Oyun bitti (oyun başına bir kez): oyun sonu ekranına geçerken geçiş reklamı, sonra gerekirse izleme izni.
    func gameDidFinish() {
        store.recordGameFinished()
        Task {
            let pacing = store.adPacing
            let now = Date().timeIntervalSince1970
            if pacing.canShowInterstitial(now: now, adsRemoved: purchases.adsRemoved, rules: config.adRules),
               await ads.showInterstitial() {
                store.recordInterstitialShown()
            } else if pacing.shouldAskTracking(rules: config.adRules) {
                store.recordTrackingAsked()
                await ads.requestTracking()
            }
        }
    }

    /// Oyun içinde ödüllü reklam: ödül hak edildiyse `true`; reklam yoksa üstten duyuru gösterir.
    func watchRewardedAdInGame() async -> Bool {
        let outcome = await ads.showRewarded()
        if outcome == .unavailable { announcements.append(.adUnavailable) }
        return outcome == .earned
    }

    /// Hamleden sonra: skor tablosu ve başarımlar (belge 9.4). Eşikler yapılandırmada.
    func reportProgress(world: String, score: Int) {
        gameCenter.submit(score: score, world: world)
        gameCenter.submit(totalStars: store.totalStars)
        reportAchievements()
    }

    /// Bütün sayaçları eşiklerle karşılaştırır; hamle dışında da (giriş ödülü, güçlendirici) çağrılır.
    func reportAchievements() {
        let values = achievementValues()
        let earned = config.gameCenter.achievements.filter { (values[$0.kind] ?? 0) >= $0.threshold }.map(\.id)
        gameCenter.report(achievementIDs: Set(earned))
    }

    /// Başarım sayaçlarının güncel değerleri (Game Center ve Profil aynı değerleri kullanır).
    func achievementValues() -> [GameCenterAchievement.Kind: Int] {
        let unlocked = worlds.filter { store.isUnlockedByStars($0.id) }.count
        return [
            .merges: store.stats.merges, .stars: store.totalStars, .worldsUnlocked: unlocked, .crowns: store.stats.crowns,
            .collection: store.collection.count, .loginStreak: store.loginStreakDays,
            .dailyTasks: store.stats.dailyTasksCompleted, .powerUps: store.stats.powerUpsUsed,
            .crownedWorlds: store.crownedWorldCount
        ]
    }

    /// Satın alımların oyundaki etkileri: Pro'da bütün dünyalar açık ve günde bir bonus güçlendirici.
    /// Açılışta, uygulama öne gelince ve satın alma/geri yüklemeden sonra çağrılır.
    func applyPurchases() {
        store.allWorldsUnlocked = purchases.isPro
        if purchases.isPro, let reward = store.claimProBonus(config.pro.dailyReward) {
            announcements.append(.proBonus(reward))
        }
    }

    /// Bütün ilerlemeyi bu cihazdan ve iCloud'dan siler. Satın alımlar ve Game Center başarımları etkilenmez.
    func resetProgress() async {
        await cloud.deleteCloudProgress()
        store.resetAll()
        newlyUnlocked.removeAll()
        announcements.removeAll()
    }

    /// Altın tahta kullanılabilir mi: bütün yıldızlarla kazanılır, Doublo Pro da açar.
    var goldenBoardAvailable: Bool { store.goldenBoardEarned || purchases.isPro }

    /// Kullanılan tahta: oyuncunun seçimi; seçmediyse (`auto`) kazanılan altın tahta, yoksa dünyanın kendi tahtası.
    var selectedBoardID: String {
        guard settings.boardChoice == "auto" else { return settings.boardChoice }
        return store.goldenBoardEarned ? "golden" : "world"
    }

    func world(id: String) -> WorldDefinition? { worlds.first { $0.id == id } }

    func makeController(for world: WorldDefinition) -> GameController {
        newlyUnlocked.remove(world.id)
        return GameController(world: world, app: self)
    }

    func announce(_ update: ProgressUpdate) {
        if !update.newlyUnlocked.isEmpty || update.goldenBoardEarned { audio.worldUnlocked() }
        for id in update.newlyUnlocked {
            newlyUnlocked.insert(id)
            announcements.append(.worldUnlocked(id))
        }
        if update.goldenBoardEarned { announcements.append(.goldenBoard) }
    }

    /// Hamlenin görev ve koleksiyon sonuçlarını duyurur.
    func announce(_ record: ProgressStore.MoveRecord, world: String) {
        for level in record.newCharacters where level > 1 {
            announcements.append(.newCharacter(world: world, level: level))
        }
        for task in record.completedTasks {
            announcements.append(.taskCompleted(task.goal, task.reward))
        }
        if record.bonusEarned { announcements.append(.dailyBonus(config.engagement.bonusReward)) }
    }

    func dismissAnnouncement() {
        if !announcements.isEmpty { announcements.removeFirst() }
    }
}
