import SwiftUI
import UIKit

/// Ortam animasyonu (belge 6.1): oyun ekranının arka planı, tahtanın ARKASINDA.
/// Core Animation ile çizilir; sistemin çizim sürecinde çalıştığı için oyunun ana
/// iş parçacığına yük bindirmez. "Hareketi azalt" açıksa sadece düz arka plan kalır.
struct AmbientBackground: View {
    let world: WorldDefinition
    let config: AppConfig.Ambient
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color(hex: world.board.palette.bg)
            if !reduceMotion {
                switch world.ambient {
                case "ambient_fruit": FallingLeavesView(config: config)
                // Diğer dünyaların ortam animasyonları M5'te gelecek.
                default: EmptyView()
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Meyve dünyası: ara sıra süzülerek düşen yapraklar.
private struct FallingLeavesView: UIViewRepresentable {
    let config: AppConfig.Ambient

    func makeUIView(context: Context) -> LeavesView {
        LeavesView(config: config)
    }

    func updateUIView(_ uiView: LeavesView, context: Context) {}
}

/// Her yaprak ayrı bir katman; düşüşü Core Animation (sistemin çizim süreci) yürütür, ana iş parçacığı
/// sadece birkaç saniyede bir yeni yaprak ekler.
final class LeavesView: UIView {
    private let config: AppConfig.Ambient
    private var timer: Timer?

    /// Yaprak tonları (yeşiller ve bir sonbahar turuncusu).
    private static let colors = ["#6DBE45", "#45B04B", "#9ACD32", "#E8A23A"].map { UIColor(hex: $0) }

    init(config: AppConfig.Ambient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) kullanılmıyor")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            timer?.invalidate()
            timer = nil
        } else if timer == nil {
            scheduleNext(after: 0.5)
        }
    }

    private func scheduleNext(after delay: TimeInterval) {
        timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.dropLeaf()
                self.scheduleNext(after: Self.random(self.config.spawnIntervalSec, fallback: 4))
            }
        }
    }

    private static func random(_ range: [Double], fallback: Double) -> Double {
        let low = range.min() ?? fallback
        let high = range.max() ?? fallback
        return Double.random(in: low...high)
    }

    private func dropLeaf() {
        guard bounds.height > 0, (layer.sublayers?.count ?? 0) < config.maxCount,
              let image = EffectTextures.leafImage.cgImage else { return }
        let side = CGFloat(Self.random(config.sizePt, fallback: 18))
        let duration = Self.random(config.fallDurationSec, fallback: 11)

        let leaf = CALayer()
        leaf.bounds = CGRect(x: 0, y: 0, width: side, height: side)
        leaf.opacity = Float(Self.random(config.alpha, fallback: 0.3))
        // Beyaz yaprak, maske olarak kullanılıp renkle boyanır.
        let mask = CALayer()
        mask.frame = leaf.bounds
        mask.contents = image
        leaf.backgroundColor = (Self.colors.randomElement() ?? .systemGreen).cgColor
        leaf.mask = mask

        let startX = CGFloat.random(in: 0...bounds.width)
        let startY = -side
        let endY = bounds.height + side
        // Animasyon bitince yerinde (ekranın altında) kalır, sonra kaldırılır.
        leaf.position = CGPoint(x: startX, y: endY)
        layer.addSublayer(leaf)

        // Düşerken sağa sola salınım: noktalar arasında yumuşak eğri (cubicPaced).
        let sway = CGFloat(config.swayPt) * (Bool.random() ? 1 : -1)
        let steps = max(Int(duration / config.swayCycleSec * 2), 1)
        let stepY = (endY - startY) / CGFloat(steps)
        let points = (0...steps).map { index in
            CGPoint(x: startX + (index.isMultiple(of: 2) ? 0 : sway), y: startY + stepY * CGFloat(index))
        }
        let fall = CAKeyframeAnimation(keyPath: "position")
        fall.values = points.map { NSValue(cgPoint: $0) }
        fall.calculationMode = .cubicPaced

        let spin = CABasicAnimation(keyPath: "transform.rotation.z")
        let turns = Self.random(config.spinRadPerSec, fallback: 0.6) * duration * (Bool.random() ? 1 : -1)
        let startAngle = Double.random(in: 0..<(2 * .pi))
        spin.fromValue = startAngle
        spin.toValue = startAngle + turns

        let group = CAAnimationGroup()
        group.animations = [fall, spin]
        group.duration = duration
        CATransaction.begin()
        CATransaction.setCompletionBlock { leaf.removeFromSuperlayer() }
        leaf.add(group, forKey: "fall")
        CATransaction.commit()
    }
}
