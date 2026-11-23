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

    @ObservationIgnored private var queue: MoveQueue
    @ObservationIgnored private let persistence: PersistenceService
    @ObservationIgnored private var saveData: SaveData

    private var rules: Rules { config.rules }

    init(world: WorldDefinition, config: AppConfig, persistence: PersistenceService) {
        self.world = world
        self.config = config
        self.persistence = persistence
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
        guard !isGameOver, !isShowingWinPrompt else { return }
        if let next = queue.submit(direction) { perform(next) }
    }

    func animationFinished() {
        if let next = queue.finish() {
            perform(next)
        } else {
            isGameOver = state.isOver(rules: rules)
        }
    }

    func newGame() {
        queue.reset()
        state = GameState.new(seed: .random(in: .min ... .max), rules: rules)
        isGameOver = false
        isShowingWinPrompt = false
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
    }

    private func perform(_ direction: Direction) {
        guard let result = state.move(direction, rules: rules) else {
            // Hareket yok: hamle sayılmaz, sıradakine geç.
            animationFinished()
            return
        }
        if state.score > bestScore { bestScore = state.score }
        if result.reachedMaxLevel { isShowingWinPrompt = true }
        persist()
        onEvent?(.moved(result))
    }

    private func persist() {
        saveData.currentGames[world.id] = state
        saveData.bestScores[world.id] = bestScore
        persistence.save(saveData)
    }
}
