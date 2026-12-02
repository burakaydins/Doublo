import Foundation
import GameCore

/// Kalıcı oyuncu verisi: devam eden oyunlar ve ilerleme (yıldızlar, en iyi skorlar, altın tahta).
struct SaveData: Codable, Sendable {
    var currentGames: [String: GameState] = [:]
    /// M4'ten önce `nil`: açılışta `legacyBestScores` ve oyunlardan çıkarılır.
    var progress: PlayerProgress?
    /// M2/M3 kayıtlarındaki en iyi skorlar. Sadece eski kayıtları okumak için; yeni kayıtta yazılmaz.
    var legacyBestScores: [String: Int]?
    /// M6 ek modları; eski kayıtlarda yok (`nil`), açılışta varsayılanla doldurulur.
    var inventory: Inventory?
    var dailyTasks: DailyTaskBoard?
    var loginStreak: LoginStreak?
    var collection: CharacterCollection?
    /// M7: biten oyun sayısı ve son geçiş reklamı; eski kayıtlarda yok.
    var adPacing: AdPacing?
    /// M10: başarım sayaçları; eski kayıtlarda yok, sıfırdan başlar.
    var stats: PlayerStats?
    /// M10: envanterin son değiştiği an (iCloud birleşmesi); eski kayıtlarda yok.
    var inventoryUpdatedAt: Double?
    /// M10: takma ad ve avatar; eski kayıtlarda yok.
    var profile: PlayerProfile?
    /// M10: Doublo Pro günlük bonusunun en son verildiği gün (cihazda kalır).
    var proBonusDay: Int?

    private enum CodingKeys: String, CodingKey {
        case currentGames
        case progress
        case legacyBestScores = "bestScores"
        case inventory
        case dailyTasks
        case loginStreak
        case collection
        case adPacing
        case stats
        case inventoryUpdatedAt
        case profile
        case proBonusDay
    }
}

protocol PersistenceService: Sendable {
    func load() -> SaveData
    func save(_ data: SaveData)
}

/// Application Support klasöründe tek bir JSON dosyasına yazar.
struct FilePersistenceService: PersistenceService {
    private let url: URL

    init(fileName: String = "save.json") {
        let folder = (try? FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        )) ?? FileManager.default.temporaryDirectory
        url = folder.appendingPathComponent(fileName)
    }

    func load() -> SaveData {
        guard let data = try? Data(contentsOf: url) else { return SaveData() }
        guard let decoded = try? JSONDecoder().decode(SaveData.self, from: data) else {
            // Okunamayan kayıt yeni boş kaydın altında kaybolmasın: yanına yedeklenir (save.json.bak).
            let backup = url.appendingPathExtension("bak")
            try? FileManager.default.removeItem(at: backup)
            try? FileManager.default.copyItem(at: url, to: backup)
            return SaveData()
        }
        return decoded
    }

    func save(_ data: SaveData) {
        guard let encoded = try? JSONEncoder().encode(data) else { return }
        // Diske yazma arka planda, sırayla: hamle animasyonu beklemez.
        let url = url
        Self.queue.async { try? encoded.write(to: url, options: .atomic) }
    }

    private static let queue = DispatchQueue(label: "com.burakaydin.doublo.persistence", qos: .utility)
}
