import SpriteKit
import UIKit

/// Karakterin sürekli (boştayken) animasyonları (belge 6.3). Varsayılan uygulama bütün karakterlerin ortak
/// hareketlerini yapar: nefes, göz kırpma, yaprak sallanması, taç sallanması. Bir dünyanın karakterleri
/// kendine özel hareket isterse bu protokolü uygulayan yeni bir tür yazılır ve `CharacterAnimations`'a eklenir.
@MainActor
protocol CharacterAnimation {
    func startIdle(on tile: TileNode, timing: AppConfig.Animation)
}

extension CharacterAnimation {
    /// "Hareketi Azalt" açıkken sadece kısa göz kırpma kalır; nefes ve sürekli sallanan/dönen parçalar durur.
    func startIdle(on tile: TileNode, timing: AppConfig.Animation) {
        startBlinking(on: tile, timing: timing)
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        startBreathing(on: tile, timing: timing)
        startExtras(on: tile, timing: timing)
    }

    /// Hafif esneme. Her karakter farklı fazda başlar, tahtadakiler aynı anda "nefes" almaz.
    func startBreathing(on tile: TileNode, timing: AppConfig.Animation) {
        guard timing.breathScale.count == 2 else { return }
        let half = timing.breathCycleSec / 2
        let inhale = SKAction.group([
            .scaleX(to: CGFloat(timing.breathScale[0]), duration: half),
            .scaleY(to: CGFloat(timing.breathScale[1]), duration: half)
        ])
        inhale.timingMode = .easeInEaseOut
        let exhale = SKAction.scale(to: 1, duration: half)
        exhale.timingMode = .easeInEaseOut
        let phase = Double.random(in: 0..<timing.breathCycleSec)
        tile.breath.run(.sequence([.wait(forDuration: phase), .repeatForever(.sequence([inhale, exhale]))]), withKey: "breath")
    }

    /// Rastgele aralıklarla göz kırpma: göz katmanı kısa süre dikeyde neredeyse kapanır.
    func startBlinking(on tile: TileNode, timing: AppConfig.Animation) {
        guard let eyes = tile.eyesSprite, timing.blinkIntervalSec.count == 2 else { return }
        let low = timing.blinkIntervalSec[0]
        let high = timing.blinkIntervalSec[1]
        let close = SKAction.scaleY(to: CGFloat(timing.blinkScaleY), duration: timing.blinkDuration / 2)
        close.timingMode = .easeIn
        let open = SKAction.scaleY(to: 1, duration: timing.blinkDuration / 2)
        open.timingMode = .easeOut
        let blink = SKAction.run { [weak tile, weak eyes] in
            // Sevinçli gözler (^‿^) zaten kapalı görünür; kırpılmaz.
            guard let tile, let eyes, tile.expression != .joy else { return }
            eyes.run(.sequence([close, open]), withKey: "blink")
        }
        let wait = SKAction.wait(forDuration: (low + high) / 2, withRange: high - low)
        tile.run(.repeatForever(.sequence([wait, blink])), withKey: "blinkLoop")
    }

    /// Ayrı katmanlı parçalar (belge 6.3), türüne göre: yaprak sallanır, taç yalpalar, kulak arada bir oynar,
    /// kuyruk sallanır, kanat çırpar, yüzgeç salınır, kıskaç açılıp kapanır, ışık yanıp söner, ışınlar döner.
    /// Her parça farklı fazda başlar, tahtadakiler aynı anda kıpırdamaz.
    func startExtras(on tile: TileNode, timing: AppConfig.Animation) {
        for (kind, sprite) in tile.extraSprites {
            let action: SKAction
            switch kind {
            case "crown":
                action = .sway(angleDegrees: timing.crownWobbleDeg, cycle: varied(timing.leafSwayCycleSec))
            case "ear":
                action = .twitch(angleDegrees: timing.earTwitchDeg, every: timing.earTwitchIntervalSec, duration: 0.36)
            case "tail":
                action = .sway(angleDegrees: timing.tailWagDeg, cycle: varied(timing.tailWagCycleSec))
            case "wing":
                action = .sway(angleDegrees: timing.wingFlapDeg, cycle: varied(timing.wingFlapCycleSec))
            case "fin":
                action = .sway(angleDegrees: timing.finSwayDeg, cycle: varied(timing.finSwayCycleSec))
            case "claw":
                action = .twitch(angleDegrees: timing.clawSnapDeg, every: timing.clawIntervalSec, duration: 0.3)
            case "light":
                action = .twinkle(minAlpha: timing.lightMinAlpha, cycle: varied(timing.lightCycleSec))
            case "spin":
                action = .repeatForever(.rotate(byAngle: -2 * .pi, duration: timing.spinPeriodSec))
            default: // leaf ve bilinmeyenler
                action = .sway(angleDegrees: timing.leafSwayDeg, cycle: varied(timing.leafSwayCycleSec))
            }
            let phase = Double.random(in: 0..<1.5)
            sprite.run(.sequence([.wait(forDuration: phase), action]), withKey: "sway")
        }
    }

    private func varied(_ cycle: Double) -> Double {
        cycle * Double.random(in: 0.85...1.15)
    }
}

/// Bütün karakterler için ortak animasyonlar.
struct StandardCharacterAnimation: CharacterAnimation {}

enum CharacterAnimations {
    /// Dünyaya göre animasyon seti. Şimdilik hepsi ortak set; karaktere özel olanlar dünya dünya eklenecek.
    @MainActor
    static func forWorld(_ worldID: String) -> CharacterAnimation {
        StandardCharacterAnimation()
    }
}
