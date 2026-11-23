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
        switch id {
        case "juice": JuiceDropsEffect(config: config, dropShaped: true)
        // Diğer dünyaların kendi efektleri M5'te gelecek; o zamana kadar karakter renginde yuvarlak parçacıklar.
        default: JuiceDropsEffect(config: config, dropShaped: false)
        }
    }
}

/// Meyve dünyası: meyve suyu damlaları dışa sıçrar, hafifçe düşer ve kaybolur.
struct JuiceDropsEffect: MergeEffect {
    let config: AppConfig.MergeEffect
    /// Damla biçimi (meyve suyu) ya da yuvarlak parçacık.
    let dropShaped: Bool

    func play(in layer: SKNode, at point: CGPoint, level: Int, color: UIColor, cellSize: CGFloat) {
        let step = max(level - 2, 0)
        let count = config.baseDrops + config.dropsPerLevel * step
        let spread = cellSize * CGFloat(config.spreadCellRatio + config.spreadPerLevel * Double(step))
        let sizes = config.dropSizeCellRatio
        let minSize = cellSize * CGFloat(sizes.first ?? 0.06)
        let maxSize = cellSize * CGFloat(sizes.last ?? 0.12)
        let duration = config.duration

        for index in 0..<count {
            let isHighlight = config.highlightEvery > 0 && index % config.highlightEvery == 0
            let size = CGFloat.random(in: minSize...max(minSize, maxSize))
            let drop = SKSpriteNode.tinted(
                isHighlight || !dropShaped ? EffectTextures.dot : EffectTextures.drop,
                color: isHighlight ? .white : color,
                size: isHighlight ? size * 0.7 : size
            )
            let angle = CGFloat.random(in: 0..<(2 * .pi))
            let distance = spread * CGFloat.random(in: 0.55...1)
            // Damlanın sivri ucu geldiği yöne baksın.
            drop.zRotation = angle - .pi / 2
            drop.position = point
            layer.addChild(drop)

            let burst = SKAction.moveBy(x: cos(angle) * distance, y: sin(angle) * distance, duration: duration * 0.55)
            burst.timingMode = .easeOut
            let fall = SKAction.moveBy(x: 0, y: -cellSize * 0.18, duration: duration * 0.45)
            fall.timingMode = .easeIn
            let fade = SKAction.sequence([
                .wait(forDuration: duration * 0.4),
                .group([.fadeOut(withDuration: duration * 0.6), .scale(to: 0.4, duration: duration * 0.6)]),
            ])
            drop.run(.sequence([.group([.sequence([burst, fall]), fade]), .removeFromParent()]))
        }
    }
}
