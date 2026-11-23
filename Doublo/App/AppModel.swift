import Foundation
import GameCore
import Observation

/// Uygulama genelinde paylaşılan servisler ve kutlama duyuruları.
@MainActor
@Observable
final class AppModel {
    /// Oyun sırasında gösterilen kısa duyuru (yeni dünya, altın tahta).
    enum Announcement: Equatable, Identifiable {
        case worldUnlocked(String)
        case goldenBoard

        var id: String {
            switch self {
            case .worldUnlocked(let worldID): "world.\(worldID)"
            case .goldenBoard: "golden"
            }
        }
    }

    let config: AppConfig
    let worlds: [WorldDefinition]
    let store: ProgressStore
    let settings: SettingsStore
    @ObservationIgnored let haptics: HapticsService
    @ObservationIgnored let audio: AudioService

    /// Sırayla gösterilecek duyurular.
    private(set) var announcements: [Announcement] = []
    /// Bu oturumda açılan, haritada "Yeni!" diye işaretlenen dünyalar (girilince kalkar).
    private(set) var newlyUnlocked: Set<String> = []

    init(config: AppConfig, worlds: [WorldDefinition]) {
        self.config = config
        self.worlds = worlds
        let settings = SettingsStore()
        self.settings = settings
        store = ProgressStore(persistence: FilePersistenceService(), worlds: worlds, rules: config.rules)
        haptics = CoreHapticsService(config: config.haptics, settings: settings)
        audio = SynthAudioService(config: config.audio, settings: settings)
    }

    func world(id: String) -> WorldDefinition? { worlds.first { $0.id == id } }

    func makeController(for world: WorldDefinition) -> GameController {
        newlyUnlocked.remove(world.id)
        return GameController(world: world, app: self)
    }

    func announce(_ update: ProgressUpdate) {
        for id in update.newlyUnlocked {
            newlyUnlocked.insert(id)
            announcements.append(.worldUnlocked(id))
        }
        if update.goldenBoardEarned { announcements.append(.goldenBoard) }
    }

    func dismissAnnouncement() {
        if !announcements.isEmpty { announcements.removeFirst() }
    }
}
