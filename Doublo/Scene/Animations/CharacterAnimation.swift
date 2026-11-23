import SpriteKit

/// Karakterin sürekli (boştayken) animasyonları (belge 6.3). Varsayılan uygulama bütün karakterlerin ortak
/// hareketlerini yapar: nefes, göz kırpma, yaprak sallanması, taç sallanması. Bir dünyanın karakterleri
/// kendine özel hareket isterse bu protokolü uygulayan yeni bir tür yazılır ve `CharacterAnimations`'a eklenir.
@MainActor
protocol CharacterAnimation {
    func startIdle(on tile: TileNode, timing: AppConfig.Animation)
}

extension CharacterAnimation {
    func startIdle(on tile: TileNode, timing: AppConfig.Animation) {
        startBreathing(on: tile, timing: timing)
        startBlinking(on: tile, timing: timing)
        startExtras(on: tile, timing: timing)
    }

    /// Hafif esneme. Her karakter farklı fazda başlar, tahtadakiler aynı anda "nefes" almaz.
    func startBreathing(on tile: TileNode, timing: AppConfig.Animation) {
        guard timing.breathScale.count == 2 else { return }
        let half = timing.breathCycleSec / 2
        let inhale = SKAction.group([
            .scaleX(to: CGFloat(timing.breathScale[0]), duration: half),
            .scaleY(to: CGFloat(timing.breathScale[1]), duration: half),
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

    /// Ayrı katmanlı parçalar: yapraklar sallanır, taç hafifçe yalpalar. Her biri farklı fazda.
    func startExtras(on tile: TileNode, timing: AppConfig.Animation) {
        for (kind, sprite) in tile.extraSprites {
            let angle = kind == "crown" ? timing.crownWobbleDeg : timing.leafSwayDeg
            let cycle = timing.leafSwayCycleSec * Double.random(in: 0.85...1.15)
            let phase = Double.random(in: 0..<cycle)
            sprite.run(.sequence([.wait(forDuration: phase), .sway(angleDegrees: angle, cycle: cycle)]), withKey: "sway")
        }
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
