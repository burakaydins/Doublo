import Foundation
import GameCore

/// Kalıcı oyuncu verisi. M2: devam eden oyunlar ve en iyi skorlar. Yıldızlar ve dünya ilerlemesi M4'te eklenecek.
struct SaveData: Codable, Sendable {
    var currentGames: [String: GameState] = [:]
    var bestScores: [String: Int] = [:]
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
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(SaveData.self, from: data) else {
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
