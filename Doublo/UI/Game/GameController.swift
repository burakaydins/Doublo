import Foundation
import GameCore
import Observation

/// Sahneye giden olaylar.
enum BoardEvent {
    /// Animasyonlu hamle. Sahne bitince `GameController.animationFinished()` çağırır.
    case moved(MoveResult)
    /// Tahtayı animasyonsuz yeniden kur (yeni oyun, geri al, kayıttan açılış).
    case reset(Board)
}

/// GameCore ile ekran arasındaki köprü: hamleleri sıraya koyar, sonucu sahneye ve arayüze iletir, kaydeder.
@MainActor
@Observable
final class GameController {
    let world: WorldDefinition
    let config: AppConfig

    private(set) var state: GameState
    private(set) var bestScore: Int
    private(set) var isGameOver = false
    var isShowingWinPrompt = false

    /// Sahne kendini buraya bağlar.
    @ObservationIgnored var onEvent: ((BoardEvent) -> Void)?

    let settings: SettingsStore
    @ObservationIgnored private let app: AppModel
    @ObservationIgnored private let haptics: HapticsService
    @ObservationIgnored private let audio: AudioService
    /// Son seviyeye ulaşıldı; kutlama bitince "Taç takıldı" penceresi açılacak.
    @ObservationIgnored private var winPending = false
    /// Bu oyunun bitişi reklam sayacına işlendi mi (ikinci şanstan sonra tekrar bitince sayılmaz).
    @ObservationIgnored private var finishReported = false
    /// Ödüllü reklam gösterilirken düğmeler kilitli.
    private(set) var isWatchingAd = false

    @ObservationIgnored private var queue: MoveQueue
    @ObservationIgnored private let store: ProgressStore

    private var rules: Rules { config.rules }

    init(world: WorldDefinition, app: AppModel) {
        self.world = world
        self.app = app
        self.config = app.config
        self.store = app.store
        self.settings = app.settings
        self.haptics = app.haptics
        self.audio = app.audio
        self.queue = MoveQueue(capacity: config.input.queuedSwipesMax)
        self.state = app.store.game(for: world.id)
            ?? GameState.new(seed: .random(in: .min ... .max), rules: app.config.rules)
        self.bestScore = app.store.bestScore(in: world.id)
        self.isGameOver = state.isOver(rules: app.config.rules)
        self.finishReported = isGameOver
        audio.setWorld(sfxSet: world.sfxSet)
    }

    var stars: Int { state.stars(rules: rules) }
    var maxStars: Int { rules.starThresholds.count }

    /// Sahne ilk bağlandığında mevcut tahtayı çizmesi için.
    func attach(_ handler: @escaping (BoardEvent) -> Void) {
        onEvent = handler
        handler(.reset(state.board))
    }

    func swipe(_ direction: Direction) {
        guard !isGameOver, !isShowingWinPrompt, !winPending else { return }
        if let next = queue.submit(direction) { perform(next) }
    }

    func animationFinished() {
        if winPending {
            queue.reset()
            showWinPromptAfterCelebration()
            return
        }
        if let next = queue.finish() {
            perform(next)
        } else {
            let over = state.isOver(rules: rules)
            if over && !isGameOver {
                haptics.gameOver()
                audio.gameOver()
            }
            isGameOver = over
            if over { reportFinish() }
        }
    }

    /// Sahne birleşme anında çağırır: ses ve haptik görsel efektle aynı anda çalışır (belge 13.3).
    func mergeLanded(_ result: MoveResult) {
        let levels = result.outcome.merges.map(\.result.level)
        guard let highest = levels.max() else { return }
        audio.merges(levels: levels)
        if highest >= rules.maxLevel {
            audio.fanfare()
            haptics.maxLevelReached()
        } else if result.newStars > 0 {
            audio.starEarned()
            haptics.starEarned()
        } else {
            haptics.merge(level: highest)
        }
    }

    private func showWinPromptAfterCelebration() {
        let delay = config.celebration.promptDelaySec
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard let self, self.winPending else { return }
            self.winPending = false
            self.isShowingWinPrompt = true
        }
    }

    func newGame() {
        queue.reset()
        state = GameState.new(seed: .random(in: .min ... .max), rules: rules)
        _ = store.discover(state.board, world: world.id)
        isGameOver = false
        isShowingWinPrompt = false
        winPending = false
        finishReported = false
        persist()
        onEvent?(.reset(state.board))
    }

    /// Geri al (belge 3.5): son hamleyi iptal eder, envanterden bir hak harcar.
    func undo() {
        guard state.canUndo, !isShowingWinPrompt, store.inventory.undos > 0 else { return }
        queue.reset()
        guard store.spendUndo(), state.undo() else { return }
        app.reportAchievements()
        audio.undo()
        isGameOver = false
        persist()
        onEvent?(.reset(state.board))
    }

    /// Geri alınacak hamle var mı (hak yoksa düğme reklamla çalışır).
    var canUndo: Bool { state.canUndo && !isShowingWinPrompt && !isWatchingAd }
    var undosLeft: Int { store.inventory.undos }
    var secondChancesLeft: Int { store.inventory.secondChances }
    /// Bu oyunda ikinci şans kullanılabilir mi (hak yoksa düğme reklamla çalışır).
    var canUseSecondChance: Bool { isGameOver && !state.secondChanceUsed && !isWatchingAd }

    /// Geri al düğmesi: hak varsa harcar, yoksa ödüllü reklamdan sonra +1 hak ekleyip hemen kullanır (belge 3.5, 8.1).
    func undoTapped() {
        guard canUndo else { return }
        if undosLeft > 0 { undo(); return }
        watchAd(Reward(undos: config.rewards.undoPerRewardedAd)) { $0.undo() }
    }

    /// İkinci şans düğmesi: hak varsa harcar, yoksa ödüllü reklamdan sonra +1 hak ekleyip hemen kullanır.
    func secondChanceTapped() {
        guard canUseSecondChance else { return }
        if secondChancesLeft > 0 { useSecondChance(); return }
        watchAd(Reward(secondChances: config.rewards.secondChancePerRewardedAd)) { $0.useSecondChance() }
    }

    private func watchAd(_ reward: Reward, then use: @escaping (GameController) -> Void) {
        queue.reset()
        isWatchingAd = true
        Task {
            let earned = await app.watchRewardedAdInGame()
            isWatchingAd = false
            guard earned else { return }
            store.add(reward)
            use(self)
        }
    }

    /// Oyun bitti: geçiş reklamı ve izleme izni kararı (oyun başına bir kez).
    private func reportFinish() {
        guard !finishReported else { return }
        finishReported = true
        app.gameDidFinish()
    }

    /// İkinci şans (belge 3.5): oyun bitince en düşük seviyeli karakterleri siler, oyun sürer. Oyun başına bir kez.
    func useSecondChance() {
        guard canUseSecondChance, store.spendSecondChance(), state.useSecondChance(rules: rules) != nil else { return }
        app.reportAchievements()
        isGameOver = false
        persist()
        onEvent?(.reset(state.board))
    }

    /// Tahta görseli: altın tahta kazanılıp açıksa o, değilse dünyanın kendi tahtası.
    var boardImageName: String {
        Self.boardImage(choice: settings.boardChoice, world: world, goldenEarned: store.goldenBoardEarned,
                        cosmeticUnlocked: app.purchases.boardsUnlocked, cosmetics: config.store.cosmeticBoards)
    }

    /// Seçime göre tahta görseli; kullanılamayan seçimde (altın kazanılmadı, paket alınmadı) dünyanın kendi tahtası.
    static func boardImage(choice: String, world: WorldDefinition, goldenEarned: Bool, cosmeticUnlocked: Bool,
                           cosmetics: [String]) -> String {
        switch choice {
        case "world": return world.board.background
        case "golden", "auto": return goldenEarned ? "board_golden" : world.board.background
        default: return cosmeticUnlocked && cosmetics.contains(choice) ? "board_\(choice)" : world.board.background
        }
    }

    func continueAfterWin() {
        isShowingWinPrompt = false
        // Son birleşme tahtayı doldurduysa oyun burada biter.
        if state.isOver(rules: rules) {
            haptics.gameOver()
            audio.gameOver()
            isGameOver = true
            reportFinish()
        }
    }

    private func perform(_ direction: Direction) {
        guard let result = state.move(direction, rules: rules) else {
            // Hareket yok: hamle sayılmaz, sıradakine geç.
            animationFinished()
            return
        }
        if state.score > bestScore { bestScore = state.score }
        if result.reachedMaxLevel { winPending = true }
        app.announce(store.record(result, state: state, world: world.id), world: world.id)
        app.reportProgress(world: world.id, score: state.score)
        haptics.swipe()
        audio.swipe()
        persist()
        onEvent?(.moved(result))
    }

    private func persist() {
        let update = store.save(state, for: world.id)
        app.announce(update)
    }
}
