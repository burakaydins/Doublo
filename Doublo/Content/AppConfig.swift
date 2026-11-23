import Foundation
import GameCore

/// `GameConfig.json`'ın uygulama tarafı: oyun kuralları (GameCore) ve ekran ayarları.
struct AppConfig: Sendable {
    struct Input: Decodable, Sendable {
        let swipeMinDistancePt: Double
        let queuedSwipesMax: Int
    }

    struct Animation: Decodable, Sendable {
        let slideMs: Double
        let popMs: Double
        let popFromScale: Double
        let popOvershootScale: Double

        var slideDuration: TimeInterval { slideMs / 1000 }
        var popDuration: TimeInterval { popMs / 1000 }
    }

    let rules: Rules
    let input: Input
    let animation: Animation

    private struct File: Decodable {
        let input: Input
        let animation: Animation
    }

    init(data: Data) throws {
        rules = try Rules(gameConfigJSON: data)
        let file = try JSONDecoder().decode(File.self, from: data)
        input = file.input
        animation = file.animation
    }

    static func loadFromBundle() throws -> AppConfig {
        guard let url = Bundle.main.url(forResource: "GameConfig", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try AppConfig(data: Data(contentsOf: url))
    }
}
