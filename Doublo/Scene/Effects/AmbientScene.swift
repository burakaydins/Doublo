import SpriteKit
import UIKit

/// Ortam animasyonu (belge 6.1). Oyun ekranının arka planında, tahtanın ARKASINDA çalışan ayrı bir sahne:
/// tahtanın önüne asla geçmez, opaklığı düşüktür. "Hareketi azalt" açıksa durur.
@MainActor
protocol AmbientEffect {
    func start(in scene: SKScene)
}

@MainActor
enum AmbientEffects {
    static func make(id: String, config: AppConfig.Ambient) -> AmbientEffect {
        switch id {
        default: FallingLeavesAmbient(config: config)
        }
    }
}

@MainActor
final class AmbientScene: SKScene {
    private let effect: AmbientEffect
    private var started = false

    init(world: WorldDefinition, config: AppConfig.Ambient) {
        effect = AmbientEffects.make(id: world.ambient, config: config)
        super.init(size: CGSize(width: 300, height: 600))
        scaleMode = .resizeFill
        backgroundColor = UIColor(hex: world.board.palette.bg)
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) kullanılmıyor")
    }

    override func didMove(to view: SKView) {
        guard !started, !UIAccessibility.isReduceMotionEnabled else { return }
        started = true
        effect.start(in: self)
    }
}

/// Meyve dünyası: ara sıra süzülerek düşen yapraklar.
struct FallingLeavesAmbient: AmbientEffect {
    let config: AppConfig.Ambient

    /// Yaprak tonları (yeşiller ve bir sonbahar turuncusu).
    private static let colors: [UIColor] = [
        UIColor(hex: "#6DBE45"), UIColor(hex: "#45B04B"), UIColor(hex: "#9ACD32"), UIColor(hex: "#E8A23A"),
    ]

    func start(in scene: SKScene) {
        let interval = config.spawnIntervalSec
        let low = interval.first ?? 3
        let high = max(interval.last ?? 5, low)
        let spawn = SKAction.run { [weak scene] in
            guard let scene else { return }
            let alive = scene.children.count
            guard alive < config.maxCount else { return }
            dropLeaf(in: scene)
        }
        // İlk yaprak hemen gelsin, sonra rastgele aralıklarla.
        scene.run(.repeatForever(.sequence([spawn, .wait(forDuration: (low + high) / 2, withRange: high - low)])),
                  withKey: "ambient")
    }

    private func dropLeaf(in scene: SKScene) {
        let size = scene.size
        let sizes = config.sizePt
        let side = CGFloat.random(in: CGFloat(sizes.first ?? 14)...CGFloat(max(sizes.last ?? 24, sizes.first ?? 14)))
        let alphas = config.alpha
        let leaf = SKSpriteNode.tinted(EffectTextures.leaf, color: Self.colors.randomElement() ?? .green, size: side)
        leaf.alpha = CGFloat.random(in: CGFloat(alphas.first ?? 0.2)...CGFloat(max(alphas.last ?? 0.35, alphas.first ?? 0.2)))
        leaf.position = CGPoint(x: .random(in: 0...size.width), y: size.height + side)
        leaf.zRotation = .random(in: 0..<(2 * .pi))
        scene.addChild(leaf)

        let durations = config.fallDurationSec
        let duration = Double.random(in: (durations.first ?? 9)...max(durations.last ?? 13, durations.first ?? 9))
        let fall = SKAction.moveBy(x: 0, y: -(size.height + side * 2), duration: duration)

        // Sağa sola salınım ve hafif dönme.
        let sway = CGFloat(config.swayPt)
        let half = config.swayCycleSec / 2
        let left = SKAction.moveBy(x: -sway, y: 0, duration: half)
        left.timingMode = .easeInEaseOut
        let right = SKAction.moveBy(x: sway, y: 0, duration: half)
        right.timingMode = .easeInEaseOut
        let rockLeft = SKAction.rotate(byAngle: 0.5, duration: half)
        rockLeft.timingMode = .easeInEaseOut
        let rockRight = SKAction.rotate(byAngle: -0.5, duration: half)
        rockRight.timingMode = .easeInEaseOut
        leaf.run(.repeatForever(.group([.sequence([right, left]), .sequence([rockLeft, rockRight])])))
        leaf.run(.sequence([fall, .removeFromParent()]))
    }
}
