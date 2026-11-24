import SpriteKit
import UIKit

/// Birleşme efekti (belge 6.2). Her dünyanın kendi efekti olur; seviye arttıkça efekt büyür.
@MainActor
protocol MergeEffect {
    /// `point`: `layer` içindeki birleşme noktası. `level`: doğan karakterin seviyesi.
    func play(in layer: SKNode, at point: CGPoint, level: Int, color: UIColor, cellSize: CGFloat)
}

@MainActor
enum MergeEffects {
    static func make(id: String, config: AppConfig.MergeEffect) -> MergeEffect {
        let pink = UIColor(red: 1, green: 0.42, blue: 0.6, alpha: 1)
        let gold = UIColor(red: 1, green: 0.85, blue: 0.35, alpha: 1)
        let foam = UIColor(red: 0.75, green: 0.92, blue: 1, alpha: 1)
        let ember = UIColor(red: 1, green: 0.48, blue: 0.16, alpha: 1)
        let dust = UIColor(red: 0.72, green: 0.66, blue: 0.6, alpha: 1)
        let smoke = UIColor(red: 0.84, green: 0.86, blue: 0.9, alpha: 1)
        let sesame = UIColor(red: 1, green: 0.96, blue: 0.85, alpha: 1)
        let sauce = UIColor(red: 0.85, green: 0.2, blue: 0.16, alpha: 1)
        let leafGreen = UIColor(red: 0.36, green: 0.72, blue: 0.3, alpha: 1)
        let violet = UIColor(red: 0.55, green: 0.36, blue: 0.85, alpha: 1)
        let lilac = UIColor(red: 0.8, green: 0.68, blue: 0.95, alpha: 1)
        let neon = UIColor(red: 0.3, green: 0.95, blue: 0.6, alpha: 1)
        switch id {
        case "juice": // Meyve: meyve suyu damlaları
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.dot, tint: .fixed(.white), size: 0.7),
                .init(texture: EffectTextures.drop, tint: .character, pointsOutward: true),
                .init(texture: EffectTextures.drop, tint: .character, pointsOutward: true),
                .init(texture: EffectTextures.drop, tint: .character, pointsOutward: true),
            ])
        case "feathers_hearts": // Hayvanlar: tüy ve kalpler
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.heart, tint: .fixed(pink), size: 1.2, motion: .rise),
                .init(texture: EffectTextures.feather, tint: .character, size: 1.4, motion: .drift, spins: true),
                .init(texture: EffectTextures.feather, tint: .character, size: 1.4, motion: .drift, spins: true),
            ])
        case "splash_bubbles": // Deniz: su sıçraması, kabarcık
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.bubble, tint: .fixed(.white), size: 1.3, motion: .rise),
                .init(texture: EffectTextures.drop, tint: .fixed(foam), pointsOutward: true),
                .init(texture: EffectTextures.drop, tint: .character, pointsOutward: true),
            ])
        case "stardust": // Uzay: yıldız tozu
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 1.5, spins: true),
                .init(texture: EffectTextures.sparkle, tint: .fixed(.white), size: 1.1, spins: true),
                .init(texture: EffectTextures.dot, tint: .character, size: 0.6),
            ])
        case "transform_sparkle": // Evrim: dönüşüm parıltısı
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.sparkle, tint: .fixed(.white), size: 1.4, motion: .rise, spins: true),
                .init(texture: EffectTextures.sparkle, tint: .character, size: 1.2, motion: .rise, spins: true),
                .init(texture: EffectTextures.dot, tint: .fixed(gold), size: 0.6),
            ])
        case "spark_dust": // Taş Devri: kıvılcım ve toz
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.dot, tint: .fixed(ember), size: 0.7, motion: .rise),
                .init(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 1.0, motion: .rise, spins: true),
                .init(texture: EffectTextures.dot, tint: .fixed(dust), size: 1.4),
            ])
        case "exhaust_speed": // Ulaşım: egzoz dumanı, hız çizgileri
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.dot, tint: .fixed(smoke), size: 1.8, motion: .rise),
                .init(texture: EffectTextures.streak, tint: .fixed(.white), size: 1.6, pointsOutward: true),
                .init(texture: EffectTextures.streak, tint: .character, size: 1.6, pointsOutward: true),
            ])
        case "sprinkles": // Tatlılar: şeker serpintisi (kısa renkli çubuklar)
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.streak, tint: .fixed(pink), size: 0.9, spins: true),
                .init(texture: EffectTextures.streak, tint: .fixed(gold), size: 0.9, spins: true),
                .init(texture: EffectTextures.streak, tint: .fixed(foam), size: 0.9, spins: true),
                .init(texture: EffectTextures.streak, tint: .character, size: 0.9, spins: true),
            ])
        case "sesame_sauce": // Fast Food: susam ve sos damlası
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.feather, tint: .fixed(sesame), size: 0.6, spins: true),
                .init(texture: EffectTextures.drop, tint: .fixed(sauce), pointsOutward: true),
                .init(texture: EffectTextures.drop, tint: .character, pointsOutward: true),
            ])
        case "leaf_pollen": // Bitkiler: yaprak ve polen
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.leaf, tint: .fixed(leafGreen), size: 1.5, motion: .drift, spins: true),
                .init(texture: EffectTextures.leaf, tint: .character, size: 1.3, motion: .drift, spins: true),
                .init(texture: EffectTextures.dot, tint: .fixed(gold), size: 0.5, motion: .rise),
            ])
        case "feathers": // Kuşlar: tüyler
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.feather, tint: .character, size: 1.5, motion: .drift, spins: true),
                .init(texture: EffectTextures.feather, tint: .fixed(.white), size: 1.3, motion: .drift, spins: true),
            ])
        case "rain_lightning": // Hava: yağmur damlası, şimşek
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.drop, tint: .fixed(foam), pointsOutward: true),
                .init(texture: EffectTextures.drop, tint: .character, pointsOutward: true),
                .init(texture: EffectTextures.streak, tint: .fixed(gold), size: 1.4, pointsOutward: true),
            ])
        case "confetti": // Spor: konfeti
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.confetti, tint: .fixed(pink), size: 1.2, motion: .drift, spins: true),
                .init(texture: EffectTextures.confetti, tint: .fixed(gold), size: 1.2, motion: .drift, spins: true),
                .init(texture: EffectTextures.confetti, tint: .fixed(foam), size: 1.2, motion: .drift, spins: true),
                .init(texture: EffectTextures.confetti, tint: .character, size: 1.2, motion: .drift, spins: true),
            ])
        case "gold_glitter": // Hazine: altın parıltısı
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 1.5, spins: true),
                .init(texture: EffectTextures.sparkle, tint: .fixed(.white), size: 1.1, spins: true),
                .init(texture: EffectTextures.dot, tint: .fixed(gold), size: 0.6, motion: .rise),
            ])
        case "brick_dust": // Binalar: tuğla tozu
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.confetti, tint: .character, size: 0.8, spins: true),
                .init(texture: EffectTextures.dot, tint: .fixed(dust), size: 1.6, motion: .rise),
                .init(texture: EffectTextures.dot, tint: .fixed(dust), size: 1.0),
            ])
        case "notes": // Müzik: notalar
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.musicNote, tint: .character, size: 1.8, motion: .rise),
                .init(texture: EffectTextures.musicNote, tint: .fixed(pink), size: 1.5, motion: .rise),
                .init(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 0.9, spins: true),
            ])
        case "emoji_hearts": // Suratlar: kalpler
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.heart, tint: .fixed(pink), size: 1.4, motion: .rise),
                .init(texture: EffectTextures.heart, tint: .fixed(.red), size: 1.1, motion: .rise),
                .init(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 0.9, spins: true),
            ])
        case "snowflakes": // Kış: kar taneleri
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.snowflake, tint: .fixed(.white), size: 1.6, motion: .drift, spins: true),
                .init(texture: EffectTextures.snowflake, tint: .fixed(foam), size: 1.3, motion: .drift, spins: true),
                .init(texture: EffectTextures.dot, tint: .fixed(.white), size: 0.6),
            ])
        case "purple_smoke": // Cadılar: mor duman
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.dot, tint: .fixed(violet), size: 2.0, motion: .rise),
                .init(texture: EffectTextures.dot, tint: .fixed(lilac), size: 1.6, motion: .rise),
                .init(texture: EffectTextures.sparkle, tint: .fixed(.white), size: 0.8, spins: true),
            ])
        case "electric_pixels": // Teknoloji: elektrik kıvılcımı, piksel
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.pixel, tint: .fixed(neon), size: 0.9),
                .init(texture: EffectTextures.pixel, tint: .character, size: 0.9),
                .init(texture: EffectTextures.streak, tint: .fixed(gold), size: 1.3, pointsOutward: true),
            ])
        default: // Kendi efekti henüz çizilmemiş dünyalar: karakter renginde yuvarlak parçacıklar.
            return BurstEffect(config: config, particles: [
                .init(texture: EffectTextures.dot, tint: .fixed(.white), size: 0.7),
                .init(texture: EffectTextures.dot, tint: .character),
            ])
        }
    }
}

/// Birleşme noktasından dışa sıçrayan parçacıklar. Dünyalar sadece parçacık türlerini seçer;
/// sayı, yayılma ve süre bütün dünyalarda aynı kurallarla seviyeyle büyür (yapılandırmadan).
struct BurstEffect: MergeEffect {
    struct Particle {
        enum Tint {
            /// Karakterin efekt rengi (dünya dosyasındaki `effectColor`).
            case character
            case fixed(UIColor)
        }

        enum Motion {
            /// Sıçrar, hafifçe düşer (damla, toz).
            case fall
            /// Sıçrar, yukarı süzülür (kalp, kabarcık).
            case rise
            /// Sıçrar, sallanarak yavaşça iner (tüy).
            case drift
        }

        let texture: SKTexture
        let tint: Tint
        var size: CGFloat = 1
        var motion: Motion = .fall
        var spins = false
        /// Damla gibi sivri uçlu dokular geldiği yöne baksın.
        var pointsOutward = false
    }

    let config: AppConfig.MergeEffect
    let particles: [Particle]

    func play(in layer: SKNode, at point: CGPoint, level: Int, color: UIColor, cellSize: CGFloat) {
        guard !particles.isEmpty else { return }
        let step = max(level - 2, 0)
        let count = config.baseDrops + config.dropsPerLevel * step
        let spread = cellSize * CGFloat(config.spreadCellRatio + config.spreadPerLevel * Double(step))
        let sizes = config.dropSizeCellRatio
        let minSize = cellSize * CGFloat(sizes.first ?? 0.06)
        let maxSize = cellSize * CGFloat(sizes.last ?? 0.12)
        let duration = config.duration

        for index in 0..<count {
            let kind = particles[index % particles.count]
            let tint: UIColor
            switch kind.tint {
            case .character: tint = color
            case .fixed(let fixed): tint = fixed
            }
            let size = CGFloat.random(in: minSize...max(minSize, maxSize)) * kind.size
            let node = SKSpriteNode.tinted(kind.texture, color: tint, size: size)
            let angle = CGFloat.random(in: 0..<(2 * .pi))
            let distance = spread * CGFloat.random(in: 0.55...1)
            node.zRotation = kind.pointsOutward ? angle - .pi / 2 : .random(in: -0.4...0.4)
            node.position = point
            layer.addChild(node)

            let burst = SKAction.moveBy(x: cos(angle) * distance, y: sin(angle) * distance, duration: duration * 0.55)
            burst.timingMode = .easeOut
            let after: SKAction
            switch kind.motion {
            case .fall:
                after = .moveBy(x: 0, y: -cellSize * 0.18, duration: duration * 0.45)
                after.timingMode = .easeIn
            case .rise:
                after = .moveBy(x: 0, y: cellSize * 0.3, duration: duration * 0.45)
                after.timingMode = .easeOut
            case .drift:
                after = .group([
                    .moveBy(x: 0, y: -cellSize * 0.12, duration: duration * 0.45),
                    .sequence([.moveBy(x: cellSize * 0.06, y: 0, duration: duration * 0.22),
                               .moveBy(x: -cellSize * 0.06, y: 0, duration: duration * 0.23)]),
                ])
            }
            var motions: [SKAction] = [.sequence([burst, after])]
            if kind.spins { motions.append(.rotate(byAngle: .random(in: -2...2), duration: duration)) }
            motions.append(.sequence([
                .wait(forDuration: duration * 0.4),
                .group([.fadeOut(withDuration: duration * 0.6), .scale(to: 0.4, duration: duration * 0.6)]),
            ]))
            node.run(.sequence([.group(motions), .removeFromParent()]))
        }
    }
}
