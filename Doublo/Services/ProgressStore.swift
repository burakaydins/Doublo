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
    @ObservationIgnored private let persistence: PersistenceService
    @ObservationIgnored private var games: [String: GameState]
    private(set) var progress: PlayerProgress

    init(persistence: PersistenceService, worlds: [WorldDefinition], rules: Rules) {
        self.persistence = persistence
        self.rules = rules
        self.worldOrder = worlds.map(\.id)
        let saved = persistence.load()
        games = saved.currentGames
        if let progress = saved.progress {
            self.progress = progress
        } else {
            // Eski kayıttan taşıma: yıldızlar devam eden oyunlardan, en iyi skorlar eski alandan.
            progress = PlayerProgress.migrated(
                bestScores: saved.legacyBestScores ?? [:], games: saved.currentGames, rules: rules
            )
            write()
        }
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
        progress.isUnlocked(worldID, worldOrder: worldOrder, rules: rules)
    }

    func stars(in worldID: String) -> Int { progress.stars(in: worldID) }
    func bestScore(in worldID: String) -> Int { progress.bestScore(in: worldID) }
    var totalStars: Int { progress.totalStars }
    var maxStars: Int { PlayerProgress.maxStars(worldCount: worldOrder.count, rules: rules) }
    var starsPerWorld: Int { rules.starThresholds.count }
    var goldenBoardEarned: Bool { progress.goldenBoardEarned }

    private func write() {
        persistence.save(SaveData(currentGames: games, progress: progress, legacyBestScores: nil))
    }
}
