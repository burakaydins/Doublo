import Foundation

/// Bir dünyanın verisi (belge 4.1). `Resources/Worlds/world_*.json` dosyalarından okunur.
struct WorldDefinition: Decodable, Identifiable, Sendable {
    struct Character: Decodable, Identifiable, Sendable {
        let id: String
        let nameKey: String
        let asset: String
        /// Geçici: final çizim gelene kadar gösterilen emoji.
        let placeholder: String
        /// Birleşme efektinin rengi (meyve dünyasında meyve suyu rengi).
        let effectColor: String
    }

    struct Palette: Decodable, Sendable {
        let bg: String
        let accent: String
    }

    struct BoardStyle: Decodable, Sendable {
        let background: String
        let cellStyle: String
        let palette: Palette
    }

    let id: String
    let order: Int
    let nameKey: String
    let characters: [Character]
    let board: BoardStyle
    let ambient: String
    let mergeEffect: String
    let music: String
    let sfxSet: String

    /// Seviye 1'den başlayan karakter.
    func character(forLevel level: Int) -> Character? {
        characters.indices.contains(level - 1) ? characters[level - 1] : nil
    }
}

enum WorldLoader {
    /// Paketteki bütün dünya dosyalarını sırasına göre yükler.
    static func loadAll(bundle: Bundle = .main) throws -> [WorldDefinition] {
        let urls = (bundle.urls(forResourcesWithExtension: "json", subdirectory: nil) ?? [])
            .filter { $0.lastPathComponent.hasPrefix("world_") }
        let decoder = JSONDecoder()
        return try urls
            .map { try decoder.decode(WorldDefinition.self, from: Data(contentsOf: $0)) }
            .sorted { $0.order < $1.order }
    }
}
