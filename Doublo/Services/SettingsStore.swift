import Foundation
import Observation

/// Oyuncu tercihleri (ses, müzik, titreşim, ebeveyn kilidi, iCloud). `UserDefaults`'ta saklanır.
@MainActor
@Observable
final class SettingsStore {
    private enum Key {
        static let sound = "settings.soundEnabled"
        static let music = "settings.musicEnabled"
        static let haptics = "settings.hapticsEnabled"
        static let board = "settings.boardChoice"
        static let parentalGate = "settings.parentalGateEnabled"
        static let iCloudSync = "settings.iCloudSyncEnabled"
        static let restoreNoticeShown = "sync.restoreNoticeShown"
        static let onboardingSeen = "onboarding.seen"
    }

    @ObservationIgnored private let defaults: UserDefaults

    var soundEnabled: Bool { didSet { defaults.set(soundEnabled, forKey: Key.sound) } }
    /// Müzik kaynağı henüz seçilmedi (belge Bölüm 15); tercih şimdiden saklanır.
    var musicEnabled: Bool { didSet { defaults.set(musicEnabled, forKey: Key.music) } }
    var hapticsEnabled: Bool { didSet { defaults.set(hapticsEnabled, forKey: Key.haptics) } }

    /// Satın almadan önce ebeveyn kilidi sorusu (belge 8.3). Varsayılan açık.
    var parentalGateEnabled: Bool { didSet { defaults.set(parentalGateEnabled, forKey: Key.parentalGate) } }

    /// İlerleme iCloud ile eşitlensin mi (belge Bölüm 15). Varsayılan açık.
    var iCloudSyncEnabled: Bool { didSet { defaults.set(iCloudSyncEnabled, forKey: Key.iCloudSync) } }

    /// "iCloud'dan geri yüklendi" duyurusu bu cihazda bir kez gösterilir.
    var restoreNoticeShown: Bool {
        get { defaults.bool(forKey: Key.restoreNoticeShown) }
        set { defaults.set(newValue, forKey: Key.restoreNoticeShown) }
    }

    /// Açılış tanıtımı bu cihazda görüldü mü (ilk açılışta bir kez gösterilir).
    var onboardingSeen: Bool {
        get { defaults.bool(forKey: Key.onboardingSeen) }
        set { defaults.set(newValue, forKey: Key.onboardingSeen) }
    }

    /// Oyunda kullanılan tahta: `auto` (altın tahta kazanıldıysa o, yoksa dünyanın kendi tahtası), `world`, `golden`
    /// ya da bir kozmetik tahtanın adı.
    var boardChoice: String { didSet { defaults.set(boardChoice, forKey: Key.board) } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [Key.sound: true, Key.music: true, Key.haptics: true, Key.parentalGate: true,
                                     Key.iCloudSync: true])
        soundEnabled = defaults.bool(forKey: Key.sound)
        musicEnabled = defaults.bool(forKey: Key.music)
        hapticsEnabled = defaults.bool(forKey: Key.haptics)
        parentalGateEnabled = defaults.bool(forKey: Key.parentalGate)
        iCloudSyncEnabled = defaults.bool(forKey: Key.iCloudSync)
        boardChoice = defaults.string(forKey: Key.board) ?? "auto"
    }
}
