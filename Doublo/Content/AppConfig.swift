import Foundation
import GameCore

/// `GameConfig.json`'ın uygulama tarafı: oyun kuralları (GameCore) ve ekran ayarları.
struct AppConfig: Sendable {
    struct Input: Decodable, Sendable {
        let swipeMinDistancePt: Double
        let queuedSwipesMax: Int
    }

    /// Animasyon değerleri (belge 3.6 ve 6.3). Süreler ms ya da sn olarak adlarında belirtilir.
    struct Animation: Decodable, Sendable {
        let slideMs: Double
        let popMs: Double
        let popFromScale: Double
        let popOvershootScale: Double
        let joyDurationSec: Double
        let breathCycleSec: Double
        /// Nefeste ulaşılan [yatay, dikey] ölçek.
        let breathScale: [Double]
        /// Göz kırpma aralığı [en az, en çok] saniye.
        let blinkIntervalSec: [Double]
        let blinkScaleY: Double
        let blinkMs: Double
        let slideStretch: Double
        let landingSquash: Double
        let settleMs: Double
        let wallRecoilRatio: Double
        let tapHopRatio: Double
        let tapHopMs: Double
        let worryTrembleDeg: Double
        let worryTrembleMs: Double
        let leafSwayDeg: Double
        let leafSwayCycleSec: Double
        let crownWobbleDeg: Double

        var slideDuration: TimeInterval { slideMs / 1000 }
        var popDuration: TimeInterval { popMs / 1000 }
        var blinkDuration: TimeInterval { blinkMs / 1000 }
        var settleDuration: TimeInterval { settleMs / 1000 }
        var tapHopDuration: TimeInterval { tapHopMs / 1000 }
        var worryTrembleDuration: TimeInterval { worryTrembleMs / 1000 }
    }

    struct Worried: Decodable, Sendable {
        /// Boş hücre sayısı bu değere ya da altına inince karakterler endişelenir.
        let emptyCellsAtMost: Int
    }

    let rules: Rules
    let input: Input
    let animation: Animation
    let worried: Worried

    private struct File: Decodable {
        let input: Input
        let animation: Animation
        let worried: Worried
    }

    init(data: Data) throws {
        rules = try Rules(gameConfigJSON: data)
        let file = try JSONDecoder().decode(File.self, from: data)
        input = file.input
        animation = file.animation
        worried = file.worried
    }

    static func loadFromBundle() throws -> AppConfig {
        guard let url = Bundle.main.url(forResource: "GameConfig", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try AppConfig(data: Data(contentsOf: url))
    }
}
