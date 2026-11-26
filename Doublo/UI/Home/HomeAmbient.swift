import SwiftUI
import UIKit

/// Ana ekranın kendi ortam animasyonu: oyunun adını taşıyan "ikiye katlanma". İki yumuşak daire birbirine
/// süzülür, birleşir ve alanı iki katı olan tek bir daireye dönüşür (yarıçap √2 kat); yeni daire hafifçe yükselip
/// kaybolur. Dünyaların ortamlarından (yaprak, kabarcık, yıldız...) ayrıdır; harita hiçbir dünyaya ait değil.
/// Core Animation ile çizilir; "Hareketi Azalt" açıkken hiç eklenmez (sadece zemin rengi kalır).
struct HomeAmbientView: UIViewRepresentable {
    let config: AppConfig.HomeAmbient

    func makeUIView(context: Context) -> UIView { DoublingView(config: config) }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

private final class DoublingView: UIView {
    private let config: AppConfig.HomeAmbient
    private lazy var ticker = RandomTicker(interval: config.spawnIntervalSec) { [weak self] in self?.spawn() }
    /// Ekranda süren birleşme sayısı (aynı anda en çok `maxGroups`).
    private var active = 0

    init(config: AppConfig.HomeAmbient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { ticker.stop() } else { ticker.start(after: 0.3) }
    }

    private func spawn() {
        guard bounds.width > 0, bounds.height > 0, active < config.maxGroups else { return }
        active += 1
        let radius = CGFloat(random(config.sizePt, fallback: 30)) / 2
        let meet = CGPoint(x: .random(in: bounds.width * 0.12...bounds.width * 0.88),
                           y: .random(in: bounds.height * 0.2...bounds.height * 0.9))
        let angle = CGFloat.random(in: 0..<CGFloat.pi)
        let offset = CGPoint(x: cos(angle) * CGFloat(config.startGapPt), y: sin(angle) * CGFloat(config.startGapPt))
        let pair = [CGPoint(x: meet.x - offset.x, y: meet.y - offset.y), CGPoint(x: meet.x + offset.x, y: meet.y + offset.y)]
            .map { dot(radius: radius, at: $0) }

        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self] in
            pair.forEach { $0.removeFromSuperlayer() }
            self?.merged(radius: radius * CGFloat(2.0.squareRoot()), at: meet)
        }
        for item in pair {
            fade(item, to: Float(config.alpha), duration: config.mergeSec * 0.3)
            move(item, to: meet, duration: config.mergeSec)
        }
        CATransaction.commit()
    }

    /// Birleşmeden doğan daire: küçük bir "pıt" ile büyür, sonra yükselip kaybolur.
    private func merged(radius: CGFloat, at point: CGPoint) {
        let item = dot(radius: radius, at: point)
        item.opacity = Float(config.alpha)
        let pop = CASpringAnimation(keyPath: "transform.scale")
        pop.fromValue = 0.7
        pop.toValue = 1
        pop.damping = 8
        pop.duration = pop.settlingDuration
        item.add(pop, forKey: "pop")

        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self] in
            item.removeFromSuperlayer()
            self?.active -= 1
        }
        move(item, to: CGPoint(x: point.x, y: point.y - CGFloat(config.risePt)), duration: config.riseSec)
        fade(item, to: 0, duration: config.riseSec)
        CATransaction.commit()
    }

    private func dot(radius: CGFloat, at point: CGPoint) -> CALayer {
        let item = CALayer()
        item.bounds = CGRect(x: 0, y: 0, width: radius * 2, height: radius * 2)
        item.cornerRadius = radius
        item.backgroundColor = UIColor.white.cgColor
        item.position = point
        item.opacity = 0
        layer.addSublayer(item)
        return item
    }

    private func move(_ item: CALayer, to target: CGPoint, duration: Double) {
        let animation = CABasicAnimation(keyPath: "position")
        animation.fromValue = NSValue(cgPoint: item.position)
        animation.toValue = NSValue(cgPoint: target)
        animation.duration = duration
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        item.position = target
        item.add(animation, forKey: "move")
    }

    private func fade(_ item: CALayer, to opacity: Float, duration: Double) {
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = item.opacity
        animation.toValue = opacity
        animation.duration = duration
        item.opacity = opacity
        item.add(animation, forKey: "fade")
    }
}
