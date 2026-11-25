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
    private typealias Particle = BurstEffect.Particle

    private static let pink = UIColor(red: 1, green: 0.42, blue: 0.6, alpha: 1)
    private static let gold = UIColor(red: 1, green: 0.85, blue: 0.35, alpha: 1)
    private static let foam = UIColor(red: 0.75, green: 0.92, blue: 1, alpha: 1)
    private static let ember = UIColor(red: 1, green: 0.48, blue: 0.16, alpha: 1)
    private static let dust = UIColor(red: 0.72, green: 0.66, blue: 0.6, alpha: 1)
    private static let smoke = UIColor(red: 0.84, green: 0.86, blue: 0.9, alpha: 1)
    private static let sesame = UIColor(red: 1, green: 0.96, blue: 0.85, alpha: 1)
    private static let sauce = UIColor(red: 0.85, green: 0.2, blue: 0.16, alpha: 1)
    private static let leafGreen = UIColor(red: 0.36, green: 0.72, blue: 0.3, alpha: 1)
    private static let violet = UIColor(red: 0.55, green: 0.36, blue: 0.85, alpha: 1)
    private static let lilac = UIColor(red: 0.8, green: 0.68, blue: 0.95, alpha: 1)
    private static let neon = UIColor(red: 0.3, green: 0.95, blue: 0.6, alpha: 1)

    /// Her dünyanın efektindeki parçacık türleri (dünya dosyasındaki `mergeEffect` kimliğiyle).
    private static let recipes: [String: [Particle]] = [
        // Meyve: meyve suyu damlaları
        "juice": [
            Particle(texture: EffectTextures.dot, tint: .fixed(.white), size: 0.7),
            Particle(texture: EffectTextures.drop, tint: .character, pointsOutward: true),
            Particle(texture: EffectTextures.drop, tint: .character, pointsOutward: true),
            Particle(texture: EffectTextures.drop, tint: .character, pointsOutward: true)
        ],
        // Hayvanlar: tüy ve kalpler
        "feathers_hearts": [
            Particle(texture: EffectTextures.heart, tint: .fixed(pink), size: 1.2, motion: .rise),
            Particle(texture: EffectTextures.feather, tint: .character, size: 1.4, motion: .drift, spins: true),
            Particle(texture: EffectTextures.feather, tint: .character, size: 1.4, motion: .drift, spins: true)
        ],
        // Deniz: su sıçraması, kabarcık
        "splash_bubbles": [
            Particle(texture: EffectTextures.bubble, tint: .fixed(.white), size: 1.3, motion: .rise),
            Particle(texture: EffectTextures.drop, tint: .fixed(foam), pointsOutward: true),
            Particle(texture: EffectTextures.drop, tint: .character, pointsOutward: true)
        ],
        // Uzay: yıldız tozu
        "stardust": [
            Particle(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 1.5, spins: true),
            Particle(texture: EffectTextures.sparkle, tint: .fixed(.white), size: 1.1, spins: true),
            Particle(texture: EffectTextures.dot, tint: .character, size: 0.6)
        ],
        // Evrim: dönüşüm parıltısı
        "transform_sparkle": [
            Particle(texture: EffectTextures.sparkle, tint: .fixed(.white), size: 1.4, motion: .rise, spins: true),
            Particle(texture: EffectTextures.sparkle, tint: .character, size: 1.2, motion: .rise, spins: true),
            Particle(texture: EffectTextures.dot, tint: .fixed(gold), size: 0.6)
        ],
        // Taş Devri: kıvılcım ve toz
        "spark_dust": [
            Particle(texture: EffectTextures.dot, tint: .fixed(ember), size: 0.7, motion: .rise),
            Particle(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 1.0, motion: .rise, spins: true),
            Particle(texture: EffectTextures.dot, tint: .fixed(dust), size: 1.4)
        ],
        // Ulaşım: egzoz dumanı, hız çizgileri
        "exhaust_speed": [
            Particle(texture: EffectTextures.dot, tint: .fixed(smoke), size: 1.8, motion: .rise),
            Particle(texture: EffectTextures.streak, tint: .fixed(.white), size: 1.6, pointsOutward: true),
            Particle(texture: EffectTextures.streak, tint: .character, size: 1.6, pointsOutward: true)
        ],
        // Tatlılar: şeker serpintisi (kısa renkli çubuklar)
        "sprinkles": [
            Particle(texture: EffectTextures.streak, tint: .fixed(pink), size: 0.9, spins: true),
            Particle(texture: EffectTextures.streak, tint: .fixed(gold), size: 0.9, spins: true),
            Particle(texture: EffectTextures.streak, tint: .fixed(foam), size: 0.9, spins: true),
            Particle(texture: EffectTextures.streak, tint: .character, size: 0.9, spins: true)
        ],
        // Fast Food: susam ve sos damlası
        "sesame_sauce": [
            Particle(texture: EffectTextures.feather, tint: .fixed(sesame), size: 0.6, spins: true),
            Particle(texture: EffectTextures.drop, tint: .fixed(sauce), pointsOutward: true),
            Particle(texture: EffectTextures.drop, tint: .character, pointsOutward: true)
        ],
        // Bitkiler: yaprak ve polen
        "leaf_pollen": [
            Particle(texture: EffectTextures.leaf, tint: .fixed(leafGreen), size: 1.5, motion: .drift, spins: true),
            Particle(texture: EffectTextures.leaf, tint: .character, size: 1.3, motion: .drift, spins: true),
            Particle(texture: EffectTextures.dot, tint: .fixed(gold), size: 0.5, motion: .rise)
        ],
        // Kuşlar: tüyler
        "feathers": [
            Particle(texture: EffectTextures.feather, tint: .character, size: 1.5, motion: .drift, spins: true),
            Particle(texture: EffectTextures.feather, tint: .fixed(.white), size: 1.3, motion: .drift, spins: true)
        ],
        // Hava: yağmur damlası, şimşek
        "rain_lightning": [
            Particle(texture: EffectTextures.drop, tint: .fixed(foam), pointsOutward: true),
            Particle(texture: EffectTextures.drop, tint: .character, pointsOutward: true),
            Particle(texture: EffectTextures.streak, tint: .fixed(gold), size: 1.4, pointsOutward: true)
        ],
        // Spor: konfeti
        "confetti": [
            Particle(texture: EffectTextures.confetti, tint: .fixed(pink), size: 1.2, motion: .drift, spins: true),
            Particle(texture: EffectTextures.confetti, tint: .fixed(gold), size: 1.2, motion: .drift, spins: true),
            Particle(texture: EffectTextures.confetti, tint: .fixed(foam), size: 1.2, motion: .drift, spins: true),
            Particle(texture: EffectTextures.confetti, tint: .character, size: 1.2, motion: .drift, spins: true)
        ],
        // Hazine: altın parıltısı
        "gold_glitter": [
            Particle(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 1.5, spins: true),
            Particle(texture: EffectTextures.sparkle, tint: .fixed(.white), size: 1.1, spins: true),
            Particle(texture: EffectTextures.dot, tint: .fixed(gold), size: 0.6, motion: .rise)
        ],
        // Binalar: tuğla tozu
        "brick_dust": [
            Particle(texture: EffectTextures.confetti, tint: .character, size: 0.8, spins: true),
            Particle(texture: EffectTextures.dot, tint: .fixed(dust), size: 1.6, motion: .rise),
            Particle(texture: EffectTextures.dot, tint: .fixed(dust), size: 1.0)
        ],
        // Müzik: notalar
        "notes": [
            Particle(texture: EffectTextures.musicNote, tint: .character, size: 1.8, motion: .rise),
            Particle(texture: EffectTextures.musicNote, tint: .fixed(pink), size: 1.5, motion: .rise),
            Particle(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 0.9, spins: true)
        ],
        // Suratlar: kalpler
        "emoji_hearts": [
            Particle(texture: EffectTextures.heart, tint: .fixed(pink), size: 1.4, motion: .rise),
            Particle(texture: EffectTextures.heart, tint: .fixed(.red), size: 1.1, motion: .rise),
            Particle(texture: EffectTextures.sparkle, tint: .fixed(gold), size: 0.9, spins: true)
        ],
        // Kış: kar taneleri
        "snowflakes": [
            Particle(texture: EffectTextures.snowflake, tint: .fixed(.white), size: 1.6, motion: .drift, spins: true),
            Particle(texture: EffectTextures.snowflake, tint: .fixed(foam), size: 1.3, motion: .drift, spins: true),
            Particle(texture: EffectTextures.dot, tint: .fixed(.white), size: 0.6)
        ],
        // Cadılar: mor duman
        "purple_smoke": [
            Particle(texture: EffectTextures.dot, tint: .fixed(violet), size: 2.0, motion: .rise),
            Particle(texture: EffectTextures.dot, tint: .fixed(lilac), size: 1.6, motion: .rise),
            Particle(texture: EffectTextures.sparkle, tint: .fixed(.white), size: 0.8, spins: true)
        ],
        // Teknoloji: elektrik kıvılcımı, piksel
        "electric_pixels": [
            Particle(texture: EffectTextures.pixel, tint: .fixed(neon), size: 0.9),
            Particle(texture: EffectTextures.pixel, tint: .character, size: 0.9),
            Particle(texture: EffectTextures.streak, tint: .fixed(gold), size: 1.3, pointsOutward: true)
        ]
    ]

    /// Kendi efekti henüz çizilmemiş dünyalar: karakter renginde yuvarlak parçacıklar.
    private static let fallback: [Particle] = [
        Particle(texture: EffectTextures.dot, tint: .fixed(.white), size: 0.7),
        Particle(texture: EffectTextures.dot, tint: .character)
    ]

    static func make(id: String, config: AppConfig.MergeEffect) -> MergeEffect {
        BurstEffect(config: config, particles: recipes[id] ?? fallback)
    }
}

/// Birleşme noktasından dışa sıçrayan parçacıklar. Dünyalar sadece parçacık türlerini seçer;
/// sayı, yayılma ve süre bütün dünyalarda aynı kurallarla seviyeyle büyür (yapılandırmadan).
struct BurstEffect: MergeEffect {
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

    struct Particle {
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
                               .moveBy(x: -cellSize * 0.06, y: 0, duration: duration * 0.23)])
                ])
            }
            var motions: [SKAction] = [.sequence([burst, after])]
            if kind.spins { motions.append(.rotate(byAngle: .random(in: -2...2), duration: duration)) }
            motions.append(.sequence([
                .wait(forDuration: duration * 0.4),
                .group([.fadeOut(withDuration: duration * 0.6), .scale(to: 0.4, duration: duration * 0.6)])
            ]))
            node.run(.sequence([.group(motions), .removeFromParent()]))
        }
    }
}
