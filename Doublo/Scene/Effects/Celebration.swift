import SpriteKit
import UIKit

/// Son seviye kutlaması (belge 6.2): ekran hafifçe sallanır, konfeti yağar, taç parıldar.
/// "Hareketi azalt" açıksa sallanma olmaz.
@MainActor
struct Celebration {
    let config: AppConfig.Celebration
    /// Konfeti renkleri (dünyanın karakter renkleri).
    let colors: [UIColor]

    func shake(_ node: SKNode) {
        guard !UIAccessibility.isReduceMotionEnabled, config.shakeCount > 0 else { return }
        let origin = node.position
        var steps: [SKAction] = []
        for index in 0..<config.shakeCount {
            let falloff = 1 - CGFloat(index) / CGFloat(config.shakeCount)
            let amount = CGFloat(config.shakePt) * falloff
            let offset = CGPoint(x: .random(in: -amount...amount), y: .random(in: -amount...amount))
            let move = SKAction.move(to: CGPoint(x: origin.x + offset.x, y: origin.y + offset.y), duration: config.shakeStep)
            move.timingMode = .easeInEaseOut
            steps.append(move)
        }
        steps.append(.move(to: origin, duration: config.shakeStep))
        node.run(.sequence(steps), withKey: "shake")
    }

    /// `area`: sahnenin tamamı (layer koordinatında). Konfeti üstten başlayıp aşağı süzülür.
    func confetti(in layer: SKNode, area: CGRect, cellSize: CGFloat) {
        let durations = config.confettiDurationSec
        let low = durations.first ?? 1.6
        let high = max(durations.last ?? 2.6, low)
        for _ in 0..<config.confettiCount {
            let color = colors.randomElement() ?? .systemPink
            let piece = SKSpriteNode.tinted(EffectTextures.confetti, color: color, size: cellSize * .random(in: 0.18...0.28))
            piece.position = CGPoint(x: .random(in: area.minX...area.maxX), y: area.maxY + .random(in: 0...cellSize))
            piece.zRotation = .random(in: 0..<(2 * .pi))
            layer.addChild(piece)

            let duration = Double.random(in: low...high)
            let drift = CGFloat.random(in: -cellSize...cellSize)
            let fall = SKAction.moveBy(x: drift, y: -(area.height + cellSize * 2), duration: duration)
            fall.timingMode = .easeIn
            let spin = SKAction.rotate(byAngle: .random(in: -6...6), duration: duration)
            // Kâğıt gibi dönme: yatayda daralıp genişler.
            let flutter = SKAction.repeatForever(.sequence([
                .scaleX(to: 0.2, duration: 0.18), .scaleX(to: 1, duration: 0.18),
            ]))
            piece.run(flutter)
            piece.run(.sequence([.group([fall, spin]), .removeFromParent()]))
        }
    }

    /// Tacın çevresinde parlayıp sönen yıldızcıklar.
    func sparkle(in layer: SKNode, around point: CGPoint, cellSize: CGFloat) {
        let duration = config.sparkleDurationSec
        let gold = UIColor(red: 1, green: 0.84, blue: 0.3, alpha: 1)
        for index in 0..<config.sparkleCount {
            let star = SKSpriteNode.tinted(EffectTextures.sparkle, color: index.isMultiple(of: 3) ? .white : gold,
                                           size: cellSize * .random(in: 0.16...0.3))
            let angle = CGFloat.random(in: 0..<(2 * .pi))
            let radius = cellSize * .random(in: 0.25...0.6)
            star.position = CGPoint(x: point.x + cos(angle) * radius, y: point.y + sin(angle) * radius)
            star.setScale(0)
            layer.addChild(star)

            let delay = Double.random(in: 0...(duration * 0.5))
            let grow = SKAction.scale(to: 1, duration: duration * 0.2)
            grow.timingMode = .easeOut
            let shrink = SKAction.scale(to: 0, duration: duration * 0.3)
            shrink.timingMode = .easeIn
            star.run(.sequence([
                .wait(forDuration: delay),
                .group([.sequence([grow, .wait(forDuration: duration * 0.1), shrink]),
                        .rotate(byAngle: .pi / 2, duration: duration * 0.6)]),
                .removeFromParent(),
            ]))
        }
    }
}
