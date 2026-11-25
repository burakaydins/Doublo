import SwiftUI
import UIKit

// Ortam animasyonu sahneleri (belge 6.1): SkylineView, KeysView, SunRaysView, MoonBatView, CircuitView.
// Ortak yardımcılar (RandomTicker, imageLayer, run) AmbientBackground.swift'te.

/// Altta soluk bir şehir silueti; pencereler farklı zamanlarda yanıp söner.
final class SkylineView: UIView {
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
        let alpha = CGFloat(config.alpha.max() ?? 0.35)
        var x: CGFloat = 0
        while x < bounds.width {
            let width = CGFloat.random(in: 40...70)
            let height = CGFloat.random(in: 70...170)
            let building = CALayer()
            building.frame = CGRect(x: x, y: bounds.height - height, width: width - 4, height: height)
            building.backgroundColor = UIColor(hex: "#B5654A").withAlphaComponent(alpha * 0.7).cgColor
            building.cornerRadius = 4
            for row in stride(from: CGFloat(12), to: height - 14, by: 22) {
                for col in stride(from: CGFloat(8), to: width - 16, by: 16) {
                    let window = CALayer()
                    window.frame = CGRect(x: col, y: row, width: 8, height: 10)
                    window.backgroundColor = UIColor(hex: "#FFE082").cgColor
                    window.cornerRadius = 2
                    window.opacity = 0
                    let blink = CABasicAnimation(keyPath: "opacity")
                    blink.fromValue = 0
                    blink.toValue = 0.9
                    blink.duration = random(config.windowBlinkSec, fallback: 3)
                    blink.autoreverses = true
                    blink.repeatCount = .infinity
                    blink.timeOffset = Double.random(in: 0..<(blink.duration * 2))
                    window.add(blink, forKey: "blink")
                    building.addSublayer(window)
                }
            }
            layer.addSublayer(building)
            x += width
        }
    }
}

// MARK: - Müzik: ritimle nabız atan tuşlar

/// Altta soluk bir piyano tuşu şeridi; tuşlar ritimle sırayla hafifçe kararıp açılır.
final class KeysView: UIView {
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
        let keyWidth: CGFloat = 34
        let keyHeight: CGFloat = 110
        let count = Int(ceil(bounds.width / keyWidth))
        let beat = 60 / config.beatsPerMinute
        for index in 0..<count {
            let key = CALayer()
            key.frame = CGRect(x: CGFloat(index) * keyWidth, y: bounds.height - keyHeight, width: keyWidth - 3, height: keyHeight)
            key.backgroundColor = UIColor(hex: "#B39DDB").withAlphaComponent(CGFloat(config.alpha.min() ?? 0.2)).cgColor
            key.cornerRadius = 5
            // Sırayla yayılan nabız: her tuş bir vuruş sonra.
            let pulse = CAKeyframeAnimation(keyPath: "opacity")
            key.opacity = 0.45
            pulse.values = [0.45, 1, 0.45]
            pulse.keyTimes = [0, 0.08, 0.35]
            pulse.duration = beat * Double(count)
            pulse.beginTime = CACurrentMediaTime() + beat * Double(index)
            pulse.repeatCount = .infinity
            key.add(pulse, forKey: "pulse")
            layer.addSublayer(key)
            if index % 7 != 2, index % 7 != 6 {
                let black = CALayer()
                black.frame = CGRect(x: CGFloat(index + 1) * keyWidth - 10, y: bounds.height - keyHeight,
                                     width: 18, height: keyHeight * 0.6)
                black.backgroundColor = UIColor(hex: "#5E35B1").withAlphaComponent(CGFloat(config.alpha.min() ?? 0.2)).cgColor
                black.cornerRadius = 3
                layer.addSublayer(black)
            }
        }
    }
}

// MARK: - Suratlar: dönen güneş ışınları

/// Ekranın üst ortasından yayılan, çok yavaş dönen soluk güneş ışınları.
final class SunRaysView: UIView {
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
        let radius = bounds.height * 1.1
        let rays = CAShapeLayer()
        rays.bounds = CGRect(x: 0, y: 0, width: radius * 2, height: radius * 2)
        rays.position = CGPoint(x: bounds.midX, y: 0)
        let path = UIBezierPath()
        let count = 16
        for index in 0..<count {
            let start = CGFloat(index) * 2 * .pi / CGFloat(count)
            path.move(to: CGPoint(x: radius, y: radius))
            path.addArc(withCenter: CGPoint(x: radius, y: radius), radius: radius, startAngle: start,
                        endAngle: start + .pi / CGFloat(count), clockwise: true)
            path.close()
        }
        rays.path = path.cgPath
        rays.fillColor = UIColor(hex: "#FFE082").withAlphaComponent(CGFloat(config.alpha.min() ?? 0.2)).cgColor
        let spin = CABasicAnimation(keyPath: "transform.rotation.z")
        spin.fromValue = 0
        spin.toValue = 2 * Double.pi
        spin.duration = config.pinwheelPeriodSec * 1.5
        spin.repeatCount = .infinity
        rays.add(spin, forKey: "spin")
        layer.addSublayer(rays)
    }
}

// MARK: - Cadılar: parlayan ay ve uçan yarasa

final class MoonBatView: UIView {
    private let config: AppConfig.Ambient
    private var laidOut: CGSize = .zero
    private lazy var ticker = RandomTicker(interval: config.butterflyIntervalSec) { [weak self] in self?.flyBat() }

    init(config: AppConfig.Ambient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { ticker.stop() } else { ticker.start(after: 3) }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        layer.sublayers?.filter { $0.name == "moon" }.forEach { $0.removeFromSuperlayer() }
        let glow = CAGradientLayer()
        glow.name = "moon"
        glow.type = .radial
        glow.colors = [UIColor(hex: "#FFF3C4").withAlphaComponent(0.55).cgColor, UIColor(hex: "#FFF3C4").withAlphaComponent(0).cgColor]
        glow.startPoint = CGPoint(x: 0.5, y: 0.5)
        glow.endPoint = CGPoint(x: 1, y: 1)
        glow.frame = CGRect(x: bounds.width - 190, y: -40, width: 220, height: 220)
        let moon = CAShapeLayer()
        moon.path = UIBezierPath(ovalIn: CGRect(x: 70, y: 70, width: 80, height: 80)).cgPath
        moon.fillColor = UIColor(hex: "#FFF3C4").withAlphaComponent(0.8).cgColor
        glow.addSublayer(moon)
        let pulse = CABasicAnimation(keyPath: "opacity")
        pulse.fromValue = 0.7
        pulse.toValue = 1
        pulse.duration = 3
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        glow.add(pulse, forKey: "pulse")
        layer.insertSublayer(glow, at: 0)
    }

    /// Ekranı dalgalanarak geçen küçük mor yarasa; kanat çırpar.
    private func flyBat() {
        guard bounds.width > 0 else { return }
        let size: CGFloat = 40
        let bat = CALayer()
        bat.bounds = CGRect(x: 0, y: 0, width: size, height: size)
        bat.opacity = Float(min((config.alpha.max() ?? 0.35) + 0.3, 0.7))
        let color = UIColor(hex: "#9B6BD6")
        for side in [-1.0, 1.0] {
            let wing = CAShapeLayer()
            wing.frame = bat.bounds
            let path = UIBezierPath()
            path.move(to: CGPoint(x: size / 2, y: size / 2))
            path.addQuadCurve(to: CGPoint(x: size / 2 + side * 20, y: size / 2 - 6),
                              controlPoint: CGPoint(x: size / 2 + side * 10, y: size / 2 - 14))
            path.addQuadCurve(to: CGPoint(x: size / 2, y: size / 2 + 4), controlPoint: CGPoint(x: size / 2 + side * 12, y: size / 2 + 6))
            wing.path = path.cgPath
            wing.fillColor = color.cgColor
            bat.addSublayer(wing)
        }
        let body = CAShapeLayer()
        body.path = UIBezierPath(ovalIn: CGRect(x: size / 2 - 5, y: size / 2 - 6, width: 10, height: 12)).cgPath
        body.fillColor = color.cgColor
        bat.addSublayer(body)
        let flap = CABasicAnimation(keyPath: "transform.scale.y")
        flap.fromValue = 1
        flap.toValue = 0.3
        flap.duration = 0.14
        flap.autoreverses = true
        flap.repeatCount = .infinity
        bat.add(flap, forKey: "flap")

        let leftToRight = Bool.random()
        let startX = leftToRight ? -size : bounds.width + size
        let endX = leftToRight ? bounds.width + size : -size
        let baseY = CGFloat.random(in: bounds.height * 0.1...bounds.height * 0.5)
        bat.position = CGPoint(x: endX, y: baseY)
        layer.addSublayer(bat)
        let move = CAKeyframeAnimation(keyPath: "position")
        move.values = (0...8).map { step in
            let t = CGFloat(step) / 8
            return NSValue(cgPoint: CGPoint(x: startX + (endX - startX) * t, y: baseY + (step.isMultiple(of: 2) ? -18 : 18)))
        }
        move.calculationMode = .cubicPaced
        move.duration = config.butterflySec * 0.8
        run(move, on: bat)
    }
}

// MARK: - Teknoloji: devre hatlarında akan ışık

/// Soluk, dik açılı devre hatları; her hattın üzerinde kısa bir ışık parçası akar.
final class CircuitView: UIView {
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
        let w = bounds.width, h = bounds.height
        let routes: [[CGPoint]] = [
            [CGPoint(x: 0, y: h * 0.12), CGPoint(x: w * 0.3, y: h * 0.12), CGPoint(x: w * 0.3, y: h * 0.04), CGPoint(x: w, y: h * 0.04)],
            [CGPoint(x: w * 0.04, y: h), CGPoint(x: w * 0.04, y: h * 0.72),
             CGPoint(x: w * 0.2, y: h * 0.72), CGPoint(x: w * 0.2, y: h * 0.6)],
            [CGPoint(x: w * 0.96, y: h * 0.62), CGPoint(x: w * 0.96, y: h * 0.86),
             CGPoint(x: w * 0.7, y: h * 0.86), CGPoint(x: w * 0.7, y: h)],
            [CGPoint(x: 0, y: h * 0.92), CGPoint(x: w * 0.45, y: h * 0.92),
             CGPoint(x: w * 0.45, y: h * 0.84), CGPoint(x: w * 0.6, y: h * 0.84)]
        ]
        let green = UIColor(hex: "#2E9E6B")
        for route in routes {
            let path = UIBezierPath()
            path.move(to: route[0])
            route.dropFirst().forEach { path.addLine(to: $0) }
            let track = CAShapeLayer()
            track.path = path.cgPath
            track.strokeColor = green.withAlphaComponent(CGFloat(config.alpha.min() ?? 0.2)).cgColor
            track.fillColor = nil
            track.lineWidth = 4
            track.lineJoin = .round
            layer.addSublayer(track)
            for point in [route.first, route.last].compactMap({ $0 }) {
                let pad = CAShapeLayer()
                pad.path = UIBezierPath(ovalIn: CGRect(x: point.x - 6, y: point.y - 6, width: 12, height: 12)).cgPath
                pad.fillColor = green.withAlphaComponent(CGFloat(config.alpha.max() ?? 0.35)).cgColor
                layer.addSublayer(pad)
            }
            // Akan ışık: kısa parlak kesik, desen kaydırılarak hat boyunca ilerler.
            let spark = CAShapeLayer()
            spark.path = path.cgPath
            spark.strokeColor = UIColor(hex: "#7CF0B4").withAlphaComponent(0.8).cgColor
            spark.fillColor = nil
            spark.lineWidth = 4
            spark.lineCap = .round
            spark.lineDashPattern = [24, 600]
            let flow = CABasicAnimation(keyPath: "lineDashPhase")
            flow.fromValue = 624
            flow.toValue = 0
            flow.duration = config.circuitFlowSec * Double.random(in: 0.8...1.3)
            flow.repeatCount = .infinity
            flow.timeOffset = Double.random(in: 0..<flow.duration)
            spark.add(flow, forKey: "flow")
            layer.addSublayer(spark)
        }
    }
}
