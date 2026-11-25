import SwiftUI
import UIKit

// Ortam animasyonu sahneleri (belge 6.1): FireGlowView, LanesView, PinwheelView, FrondsView,
// DriftingCloudsView, ShiftingSkyView, SpotlightView.
// Ortak yardımcılar (RandomTicker, imageLayer, run) AmbientBackground.swift'te.

final class FireGlowView: UIView {
    private let config: AppConfig.Ambient
    private var laidOut: CGSize = .zero
    private let glow = CAGradientLayer()
    private let embers: DriftingView

    init(config: AppConfig.Ambient) {
        self.config = config
        let ember = [UIColor(hex: "#FF8A1A"), UIColor(hex: "#FFC93C")].map { (EffectTextures.dotImage, Optional($0)) }
        embers = DriftingView(config: config, sprites: ember, direction: .up, spins: false, sizeScale: 0.4)
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
        glow.type = .radial
        glow.colors = [UIColor(hex: "#FF9A3C").withAlphaComponent(0.45).cgColor, UIColor(hex: "#FF9A3C").withAlphaComponent(0).cgColor]
        glow.startPoint = CGPoint(x: 0.5, y: 1)
        glow.endPoint = CGPoint(x: 1.1, y: 0)
        layer.addSublayer(glow)
        addSubview(embers)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func layoutSubviews() {
        super.layoutSubviews()
        embers.frame = bounds
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        glow.frame = CGRect(x: 0, y: bounds.height * 0.55, width: bounds.width, height: bounds.height * 0.45)
        // Ateş ışığı düzensiz titrer: farklı sürelerde iki opaklık dalgası üst üste.
        let flicker = CAKeyframeAnimation(keyPath: "opacity")
        flicker.values = [1, 0.7, 0.95, 0.6, 1, 0.8, 1]
        flicker.duration = random(config.glowFlickerSec, fallback: 1.2) * 3
        flicker.repeatCount = .infinity
        glow.add(flicker, forKey: "flicker")
    }
}

// MARK: - Ulaşım: akan şerit çizgileri

final class LanesView: UIView {
    private let config: AppConfig.Ambient
    private var laidOut: CGSize = .zero

    init(config: AppConfig.Ambient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        let dash = CGFloat(config.laneDashPt)
        for ratio in [0.06, 0.94] {
            let lane = CAShapeLayer()
            let x = bounds.width * ratio
            let path = UIBezierPath()
            path.move(to: CGPoint(x: x, y: -dash * 2))
            path.addLine(to: CGPoint(x: x, y: bounds.height + dash * 2))
            lane.path = path.cgPath
            // Dikkat dağıtmasın (belge 6.1): ortam opaklığının alt sınırı, ince çizgi.
            lane.strokeColor = UIColor(hex: "#5D6B7A").withAlphaComponent(CGFloat(config.alpha.min() ?? 0.2)).cgColor
            lane.lineWidth = 4
            lane.lineCap = .round
            lane.lineDashPattern = [NSNumber(value: Double(dash)), NSNumber(value: Double(dash))]
            // Çizgiler aşağı akar: kesik deseninin başlangıcı kaydırılır.
            let flow = CABasicAnimation(keyPath: "lineDashPhase")
            flow.fromValue = 0
            flow.toValue = -dash * 2
            flow.duration = config.laneFlowSec
            flow.repeatCount = .infinity
            lane.add(flow, forKey: "flow")
            layer.addSublayer(lane)
        }
    }
}

// MARK: - Tatlılar: dönen şeker çizgileri

/// Ekranın iki köşesinde, yarısı dışarıda kalan pastel dilimli diskler; çok yavaş döner.
final class PinwheelView: UIView {
    private let config: AppConfig.Ambient
    private var laidOut: CGSize = .zero

    init(config: AppConfig.Ambient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        let radius = bounds.width * 0.55
        let corners = [(CGPoint(x: 0, y: bounds.height * 0.08), true), (CGPoint(x: bounds.width, y: bounds.height * 0.95), false)]
        for (center, clockwise) in corners {
            let disc = CALayer()
            disc.bounds = CGRect(x: 0, y: 0, width: radius * 2, height: radius * 2)
            disc.position = center
            disc.opacity = Float(config.alpha.min() ?? 0.2)
            let colors = ["#F8BBD0", "#FFFFFF", "#FFE0B2", "#FFFFFF", "#E1BEE7", "#FFFFFF"]
            let slices = 12
            for index in 0..<slices {
                let wedge = CAShapeLayer()
                let path = UIBezierPath()
                let start = CGFloat(index) * 2 * .pi / CGFloat(slices)
                path.move(to: CGPoint(x: radius, y: radius))
                path.addArc(withCenter: CGPoint(x: radius, y: radius), radius: radius, startAngle: start,
                            endAngle: start + 2 * .pi / CGFloat(slices), clockwise: true)
                path.close()
                wedge.path = path.cgPath
                wedge.fillColor = UIColor(hex: colors[index % colors.count]).cgColor
                disc.addSublayer(wedge)
            }
            let spin = CABasicAnimation(keyPath: "transform.rotation.z")
            spin.fromValue = 0
            spin.toValue = clockwise ? 2 * Double.pi : -2 * Double.pi
            spin.duration = config.pinwheelPeriodSec
            spin.repeatCount = .infinity
            disc.add(spin, forKey: "spin")
            layer.addSublayer(disc)
        }
    }
}

// MARK: - Bitkiler: sallanan büyük yapraklar

/// Alt köşelerden ekrana uzanan yaprak demetleri; tabanlarından yavaşça sallanır.
final class FrondsView: UIView {
    private let config: AppConfig.Ambient
    private var laidOut: CGSize = .zero

    init(config: AppConfig.Ambient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        let alpha = CGFloat(random(config.alpha, fallback: 0.3))
        let corners: [(CGPoint, [CGFloat])] = [
            (CGPoint(x: 0, y: bounds.height), [-0.35, -0.75, -1.15]),
            (CGPoint(x: bounds.width, y: bounds.height), [-2.0, -2.4, -2.8])
        ]
        for (base, angles) in corners {
            for (index, angle) in angles.enumerated() {
                let length = CGFloat.random(in: 120...170)
                let leafLayer = CAShapeLayer()
                leafLayer.bounds = CGRect(x: 0, y: 0, width: length, height: length * 0.36)
                leafLayer.anchorPoint = CGPoint(x: 0, y: 0.5)
                leafLayer.position = base
                let w = length, h = length * 0.36
                let path = UIBezierPath()
                path.move(to: CGPoint(x: 0, y: h / 2))
                path.addQuadCurve(to: CGPoint(x: w, y: h / 2), controlPoint: CGPoint(x: w * 0.5, y: -h * 0.3))
                path.addQuadCurve(to: CGPoint(x: 0, y: h / 2), controlPoint: CGPoint(x: w * 0.5, y: h * 1.3))
                leafLayer.path = path.cgPath
                leafLayer.fillColor = UIColor(hex: index.isMultiple(of: 2) ? "#66BB6A" : "#8BC34A").withAlphaComponent(alpha).cgColor
                leafLayer.transform = CATransform3DMakeRotation(angle, 0, 0, 1)
                let sway = CABasicAnimation(keyPath: "transform.rotation.z")
                sway.fromValue = angle - 0.06
                sway.toValue = angle + 0.06
                sway.duration = config.swayCycleSec * Double.random(in: 0.9...1.3)
                sway.autoreverses = true
                sway.repeatCount = .infinity
                sway.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                sway.timeOffset = Double.random(in: 0..<sway.duration)
                leafLayer.add(sway, forKey: "sway")
                layer.addSublayer(leafLayer)
            }
        }
    }
}

// MARK: - Kuşlar: kayan bulutlar

/// Birkaç beyaz bulut ekranı soldan sağa çok yavaş geçer, sonra baştan başlar.
final class DriftingCloudsView: UIView {
    private let config: AppConfig.Ambient
    private var laidOut: CGSize = .zero

    init(config: AppConfig.Ambient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        let count = 4
        for index in 0..<count {
            let scale = CGFloat.random(in: 0.7...1.2)
            let cloud = CAShapeLayer()
            let path = UIBezierPath()
            for (dx, dy, r) in [(-40.0, 6.0, 26.0), (-14, -14, 32), (20, -8, 28), (44, 8, 22), (0, 12, 32)] {
                path.append(UIBezierPath(arcCenter: CGPoint(x: 70 + dx * scale, y: 40 + dy * scale), radius: r * scale,
                                         startAngle: 0, endAngle: 2 * .pi, clockwise: true))
            }
            cloud.bounds = CGRect(x: 0, y: 0, width: 140, height: 80)
            cloud.path = path.cgPath
            cloud.fillColor = UIColor.white.withAlphaComponent(min(CGFloat(config.alpha.max() ?? 0.35) + 0.35, 0.8)).cgColor
            let y = bounds.height * (CGFloat(index) + 0.5) / CGFloat(count) + .random(in: -30...30)
            cloud.position = CGPoint(x: -80, y: y)
            let move = CABasicAnimation(keyPath: "position.x")
            move.fromValue = -80
            move.toValue = bounds.width + 80
            move.duration = config.cloudCrossSec * Double.random(in: 0.8...1.3)
            move.repeatCount = .infinity
            move.timeOffset = Double.random(in: 0..<move.duration)
            cloud.add(move, forKey: "move")
            layer.addSublayer(cloud)
        }
    }
}

// MARK: - Hava: renk değiştiren gökyüzü

/// Zeminin üstünde, şafak → gün → gün batımı tonları arasında çok yavaş geçen yarı saydam bir geçiş.
final class ShiftingSkyView: UIView {
    private let config: AppConfig.Ambient
    private let sky = CAGradientLayer()

    init(config: AppConfig.Ambient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        layer.addSublayer(sky)
        sky.opacity = Float(config.alpha.max() ?? 0.35)
        let palettes: [[String]] = [["#FFD1DC", "#FFF0E0"], ["#BDE3FF", "#FFF6E0"], ["#FFC48C", "#E8B4F0"], ["#FFD1DC", "#FFF0E0"]]
        let values = palettes.map { $0.map { UIColor(hex: $0).cgColor } }
        sky.colors = values.first
        let shift = CAKeyframeAnimation(keyPath: "colors")
        shift.values = values
        shift.duration = config.skyCycleSec
        shift.repeatCount = .infinity
        shift.calculationMode = .linear
        sky.add(shift, forKey: "shift")
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func layoutSubviews() {
        super.layoutSubviews()
        sky.frame = bounds
    }
}

// MARK: - Spor: sahada dolaşan ışık

/// Stadyum ışığı gibi yumuşak, büyük bir ışık lekesi ekranda yavaşça dolaşır.
final class SpotlightView: UIView {
    private let config: AppConfig.Ambient
    private var laidOut: CGSize = .zero
    private let light = CAGradientLayer()

    init(config: AppConfig.Ambient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
        light.type = .radial
        light.colors = [UIColor.white.withAlphaComponent(0.55).cgColor, UIColor.white.withAlphaComponent(0).cgColor]
        light.startPoint = CGPoint(x: 0.5, y: 0.5)
        light.endPoint = CGPoint(x: 1, y: 1)
        layer.addSublayer(light)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        let side = bounds.width * 1.1
        light.bounds = CGRect(x: 0, y: 0, width: side, height: side)
        light.position = CGPoint(x: bounds.midX, y: bounds.midY)
        let tour = CAKeyframeAnimation(keyPath: "position")
        tour.values = [CGPoint(x: 0.2, y: 0.15), CGPoint(x: 0.85, y: 0.3), CGPoint(x: 0.7, y: 0.85),
                       CGPoint(x: 0.15, y: 0.7), CGPoint(x: 0.2, y: 0.15)]
            .map { NSValue(cgPoint: CGPoint(x: bounds.width * $0.x, y: bounds.height * $0.y)) }
        tour.calculationMode = .cubic
        tour.duration = config.spotlightTourSec
        tour.repeatCount = .infinity
        light.add(tour, forKey: "tour")
    }
}

// MARK: - Binalar: yanıp sönen pencere ışıkları
