import Foundation
import Observation

/// Oyuncu tercihleri (ses, müzik, titreşim). `UserDefaults`'ta saklanır.
@MainActor
@Observable
final class SettingsStore {
    private enum Key {
        static let sound = "settings.soundEnabled"
        static let music = "settings.musicEnabled"
        static let haptics = "settings.hapticsEnabled"
        static let goldenBoard = "settings.goldenBoardEnabled"
    }

    @ObservationIgnored private let defaults: UserDefaults

    var soundEnabled: Bool { didSet { defaults.set(soundEnabled, forKey: Key.sound) } }
    /// Müzik kaynağı henüz seçilmedi (belge Bölüm 15); tercih şimdiden saklanır.
    var musicEnabled: Bool { didSet { defaults.set(musicEnabled, forKey: Key.music) } }
    var hapticsEnabled: Bool { didSet { defaults.set(hapticsEnabled, forKey: Key.haptics) } }
    /// Altın tahta kazanıldıysa bütün dünyalarda kullanılsın mı (belge 3.3).
    var goldenBoardEnabled: Bool { didSet { defaults.set(goldenBoardEnabled, forKey: Key.goldenBoard) } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [Key.sound: true, Key.music: true, Key.haptics: true, Key.goldenBoard: true])
        soundEnabled = defaults.bool(forKey: Key.sound)
        musicEnabled = defaults.bool(forKey: Key.music)
        hapticsEnabled = defaults.bool(forKey: Key.haptics)
        goldenBoardEnabled = defaults.bool(forKey: Key.goldenBoard)
    }
}
