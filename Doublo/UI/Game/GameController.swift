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
    @ObservationIgnored private let haptics: HapticsService
    @ObservationIgnored private let audio: AudioService
    /// Son seviyeye ulaşıldı; kutlama bitince "Taç takıldı" penceresi açılacak.
    @ObservationIgnored private var winPending = false

    @ObservationIgnored private var queue: MoveQueue
    @ObservationIgnored private let persistence: PersistenceService
    @ObservationIgnored private var saveData: SaveData

    private var rules: Rules { config.rules }

    init(
        world: WorldDefinition,
        config: AppConfig,
        persistence: PersistenceService,
        settings: SettingsStore,
        haptics: HapticsService,
        audio: AudioService
    ) {
        self.world = world
        self.config = config
        self.persistence = persistence
        self.settings = settings
        self.haptics = haptics
        self.audio = audio
        self.queue = MoveQueue(capacity: config.input.queuedSwipesMax)
        let saved = persistence.load()
        self.saveData = saved
        self.state = saved.currentGames[world.id] ?? GameState.new(seed: .random(in: .min ... .max), rules: config.rules)
        self.bestScore = saved.bestScores[world.id] ?? 0
        self.isGameOver = state.isOver(rules: config.rules)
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
            if over && !isGameOver { haptics.gameOver() }
            isGameOver = over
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
        isGameOver = false
        isShowingWinPrompt = false
        winPending = false
        persist()
        onEvent?(.reset(state.board))
    }

    #if DEBUG
    /// Sadece geliştirme sürümü: sınırsız geri al (test için).
    func debugUndo() {
        queue.reset()
        guard state.undo() else { return }
        isGameOver = false
        persist()
        onEvent?(.reset(state.board))
    }
    #endif

    var canUndo: Bool { state.canUndo }

    func continueAfterWin() {
        isShowingWinPrompt = false
        // Son birleşme tahtayı doldurduysa oyun burada biter.
        if state.isOver(rules: rules) {
            haptics.gameOver()
            isGameOver = true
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
        haptics.swipe()
        persist()
        onEvent?(.moved(result))
    }

    private func persist() {
        saveData.currentGames[world.id] = state
        saveData.bestScores[world.id] = bestScore
        persistence.save(saveData)
    }
}
