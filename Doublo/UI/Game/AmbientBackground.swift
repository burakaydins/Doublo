import SwiftUI
import UIKit

/// Ortam animasyonu (belge 6.1): oyun ekranının arka planı, tahtanın ARKASINDA.
/// Core Animation ile çizilir; sistemin çizim sürecinde çalıştığı için oyunun ana iş parçacığına yük bindirmez
/// (ikinci bir SpriteKit görünümü telefonda takılmaya yol açmıştı). "Hareketi azalt" açıksa sadece düz zemin kalır.
struct AmbientBackground: View {
    let world: WorldDefinition
    let config: AppConfig.Ambient
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color(hex: world.board.palette.bg)
            if !reduceMotion {
                AmbientLayerView(kind: world.ambient, config: config)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct AmbientLayerView: UIViewRepresentable {
    let kind: String
    let config: AppConfig.Ambient

    func makeUIView(context: Context) -> UIView {
        switch kind {
        case "ambient_fruit":
            DriftingView(config: config, sprites: LeafSprites.all, direction: .down)
        case "ambient_animal":
            MeadowView(config: config)
        case "ambient_sea":
            BandsView(config: config, colors: ["#3E9CC4", "#7CC3E0"], crestScale: 1, cycleScale: 1, bubbles: true)
        case "ambient_evolution":
            // Yavaşça kayan toprak katmanları: dalgadan daha basık ve daha yavaş.
            BandsView(config: config, colors: ["#8B6B45", "#A8865A", "#C9A97A"], crestScale: 0.45, cycleScale: 2.5, bubbles: false)
        case "ambient_stoneage":
            FireGlowView(config: config)
        case "ambient_transport":
            LanesView(config: config)
        case "ambient_sweets":
            PinwheelView(config: config)
        case "ambient_fastfood":
            // Buhar tütmesi: aşağıdan yavaşça yükselen soluk buğu.
            DriftingView(config: config, sprites: [(EffectTextures.dotImage, UIColor(hex: "#D9CFC2"))], direction: .up,
                         spins: false, sizeScale: 1.8)
        case "ambient_plants":
            FrondsView(config: config)
        case "ambient_birds":
            DriftingCloudsView(config: config)
        case "ambient_weather":
            ShiftingSkyView(config: config)
        case "ambient_sports":
            SpotlightView(config: config)
        case "ambient_treasure":
            // Altın parıltısı: Uzay'ın yanıp sönen yıldızları, altın renginde ve kayan yıldız olmadan.
            NightSkyView(config: config, tint: UIColor(hex: "#E0A800"), comets: false)
        case "ambient_buildings":
            SkylineView(config: config)
        case "ambient_music":
            KeysView(config: config)
        case "ambient_faces":
            SunRaysView(config: config)
        case "ambient_winter":
            // Yağan kar: yapraklardan daha sık ve daha çok tane.
            DriftingView(config: config, sprites: [(EffectTextures.snowflakeImage, UIColor(hex: "#9CC3E4"))], direction: .down,
                         spins: true, sizeScale: 0.8, rate: config.snowRate)
        case "ambient_witches":
            MoonBatView(config: config)
        case "ambient_tech":
            CircuitView(config: config)
        case "ambient_space":
            NightSkyView(config: config, tint: .white, comets: true)
        default:
            UIView() // Bu dünyanın ortam animasyonu henüz yok.
        }
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

// MARK: - Ortak

/// Görünüm ekrandayken çalışan, rastgele aralıklarla tetiklenen zamanlayıcı.
@MainActor
private final class RandomTicker {
    private var timer: Timer?
    private let interval: [Double]
    private let action: () -> Void

    init(interval: [Double], action: @escaping () -> Void) {
        self.interval = interval
        self.action = action
    }

    func start(after delay: TimeInterval) {
        guard timer == nil else { return }
        schedule(after: delay)
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func schedule(after delay: TimeInterval) {
        timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.action()
                self.schedule(after: random(self.interval, fallback: 4))
            }
        }
    }
}

private func random(_ range: [Double], fallback: Double) -> Double {
    let low = range.min() ?? fallback
    let high = range.max() ?? fallback
    return Double.random(in: low...high)
}

/// Beyaz görüntüyü maske olarak kullanıp renkle boyanmış katman (renk `nil` ise olduğu gibi).
private func imageLayer(_ image: UIImage, side: CGFloat, tint: UIColor?) -> CALayer {
    let layer = CALayer()
    layer.bounds = CGRect(x: 0, y: 0, width: side, height: side)
    if let tint {
        let mask = CALayer()
        mask.frame = layer.bounds
        mask.contents = image.cgImage
        layer.backgroundColor = tint.cgColor
        layer.mask = mask
    } else {
        layer.contents = image.cgImage
        layer.contentsGravity = .resizeAspect
    }
    return layer
}

/// Animasyon bitince katmanı kaldırır.
private func run(_ animation: CAAnimation, on layer: CALayer) {
    CATransaction.begin()
    CATransaction.setCompletionBlock { layer.removeFromSuperlayer() }
    layer.add(animation, forKey: "move")
    CATransaction.commit()
}

// MARK: - Süzülen parçalar (meyve yaprakları, deniz kabarcıkları)

@MainActor
private enum LeafSprites {
    static let all: [(UIImage, UIColor?)] = ["#6DBE45", "#45B04B", "#9ACD32", "#E8A23A"].map {
        (EffectTextures.leafImage, UIColor(hex: $0))
    }
}

/// Ekranın bir ucundan diğerine sağa sola salınarak süzülen parçalar.
private final class DriftingView: UIView {
    enum Direction { case down, up }

    private let config: AppConfig.Ambient
    private let sprites: [(UIImage, UIColor?)]
    private let direction: Direction
    private let spins: Bool
    private let sizeScale: CGFloat
    /// Sıklık çarpanı: aralık kısalır, aynı anda daha çok parça olabilir (yağan kar).
    private let rate: Double
    private lazy var ticker = RandomTicker(interval: config.spawnIntervalSec.map { $0 / rate }) { [weak self] in self?.spawn() }

    init(config: AppConfig.Ambient, sprites: [(UIImage, UIColor?)], direction: Direction, spins: Bool = true, sizeScale: CGFloat = 1,
         rate: Double = 1) {
        self.config = config
        self.rate = max(rate, 0.1)
        self.sprites = sprites
        self.direction = direction
        self.spins = spins
        self.sizeScale = sizeScale
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        window == nil ? ticker.stop() : ticker.start(after: 0.5)
    }

    private func spawn() {
        guard bounds.height > 0, Double(layer.sublayers?.count ?? 0) < Double(config.maxCount) * rate,
              let (image, tint) = sprites.randomElement() else { return }
        let side = CGFloat(random(config.sizePt, fallback: 18)) * sizeScale
        let duration = random(config.fallDurationSec, fallback: 11)
        let item = imageLayer(image, side: side, tint: tint)
        item.opacity = Float(random(config.alpha, fallback: 0.3))

        let startX = CGFloat.random(in: 0...bounds.width)
        let (startY, endY) = direction == .down ? (-side, bounds.height + side) : (bounds.height + side, -side)
        item.position = CGPoint(x: startX, y: endY)
        layer.addSublayer(item)

        // Sağa sola salınım: noktalar arasında yumuşak eğri.
        let sway = CGFloat(config.swayPt) * (Bool.random() ? 1 : -1)
        let steps = max(Int(duration / config.swayCycleSec * 2), 1)
        let stepY = (endY - startY) / CGFloat(steps)
        let move = CAKeyframeAnimation(keyPath: "position")
        move.values = (0...steps).map {
            NSValue(cgPoint: CGPoint(x: startX + ($0.isMultiple(of: 2) ? 0 : sway), y: startY + stepY * CGFloat($0)))
        }
        move.calculationMode = .cubicPaced

        var animations: [CAAnimation] = [move]
        if spins {
            let spin = CABasicAnimation(keyPath: "transform.rotation.z")
            let start = Double.random(in: 0..<(2 * .pi))
            spin.fromValue = start
            spin.toValue = start + random(config.spinRadPerSec, fallback: 0.6) * duration * (Bool.random() ? 1 : -1)
            animations.append(spin)
        }
        let group = CAAnimationGroup()
        group.animations = animations
        group.duration = duration
        run(group, on: item)
    }
}

// MARK: - Hayvanlar: çimen ve kelebek

private final class MeadowView: UIView {
    private let config: AppConfig.Ambient
    private var laidOut: CGSize = .zero
    private let grass = CALayer()
    private lazy var ticker = RandomTicker(interval: config.butterflyIntervalSec) { [weak self] in self?.flyButterfly() }

    init(config: AppConfig.Ambient) {
        self.config = config
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
        layer.addSublayer(grass)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        window == nil ? ticker.stop() : ticker.start(after: 2)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        grass.sublayers?.forEach { $0.removeFromSuperlayer() }
        grass.frame = bounds
        let count = max(config.grassTufts, 1)
        for index in 0..<count {
            let x = bounds.width * (CGFloat(index) + 0.5) / CGFloat(count) + .random(in: -14...14)
            grass.addSublayer(tuft(at: CGPoint(x: x, y: bounds.height)))
        }
    }

    /// Alttan çıkan bir çimen öbeği; tabanından hafifçe sallanır.
    private func tuft(at base: CGPoint) -> CALayer {
        let height = CGFloat.random(in: 38...64)
        let shape = CAShapeLayer()
        shape.bounds = CGRect(x: 0, y: 0, width: 50, height: height)
        shape.anchorPoint = CGPoint(x: 0.5, y: 1)
        shape.position = base
        let path = UIBezierPath()
        for (dx, lean) in [(-14.0, -10.0), (0, 4), (14, 12)] {
            let foot = CGPoint(x: 25 + dx, y: height)
            path.move(to: CGPoint(x: foot.x - 5, y: height))
            path.addQuadCurve(to: CGPoint(x: foot.x + lean, y: CGFloat.random(in: 0...12)),
                              controlPoint: CGPoint(x: foot.x - 2, y: height * 0.45))
            path.addQuadCurve(to: CGPoint(x: foot.x + 5, y: height), controlPoint: CGPoint(x: foot.x + 4, y: height * 0.5))
            path.close()
        }
        shape.path = path.cgPath
        shape.fillColor = UIColor(hex: "#7FB24A").withAlphaComponent(CGFloat(random(config.alpha, fallback: 0.3))).cgColor
        let sway = CABasicAnimation(keyPath: "transform.rotation.z")
        sway.fromValue = -0.06
        sway.toValue = 0.06
        sway.duration = config.swayCycleSec * Double.random(in: 0.8...1.2)
        sway.autoreverses = true
        sway.repeatCount = .infinity
        sway.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        sway.timeOffset = Double.random(in: 0..<sway.duration)
        shape.add(sway, forKey: "sway")
        return shape
    }

    /// Ekranın bir yanından öbürüne dalgalanarak uçan kelebek; kanatları çırpar.
    private func flyButterfly() {
        guard bounds.width > 0 else { return }
        let size: CGFloat = 30
        let butterfly = CALayer()
        butterfly.bounds = CGRect(x: 0, y: 0, width: size, height: size)
        butterfly.opacity = Float(min((config.alpha.max() ?? 0.35) + 0.25, 0.7))
        let color = [UIColor(hex: "#F48FB1"), UIColor(hex: "#FFB74D"), UIColor(hex: "#9575CD")].randomElement() ?? .systemPink
        for side in [-1.0, 1.0] {
            let wing = CAShapeLayer()
            wing.frame = butterfly.bounds
            let path = UIBezierPath(ovalIn: CGRect(x: size / 2 + (side < 0 ? -13 : 1), y: 4, width: 12, height: 14))
            path.append(UIBezierPath(ovalIn: CGRect(x: size / 2 + (side < 0 ? -10 : 1), y: 15, width: 9, height: 10)))
            wing.path = path.cgPath
            wing.fillColor = color.cgColor
            butterfly.addSublayer(wing)
        }
        let flap = CABasicAnimation(keyPath: "transform.scale.x")
        flap.fromValue = 1
        flap.toValue = 0.25
        flap.duration = 0.16
        flap.autoreverses = true
        flap.repeatCount = .infinity
        butterfly.add(flap, forKey: "flap")

        let leftToRight = Bool.random()
        let startX = leftToRight ? -size : bounds.width + size
        let endX = leftToRight ? bounds.width + size : -size
        let baseY = CGFloat.random(in: bounds.height * 0.15...bounds.height * 0.85)
        butterfly.position = CGPoint(x: endX, y: baseY)
        layer.addSublayer(butterfly)

        let steps = 8
        let move = CAKeyframeAnimation(keyPath: "position")
        move.values = (0...steps).map { step in
            let t = CGFloat(step) / CGFloat(steps)
            return NSValue(cgPoint: CGPoint(x: startX + (endX - startX) * t, y: baseY + (step.isMultiple(of: 2) ? -24 : 24)))
        }
        move.calculationMode = .cubicPaced
        move.duration = config.butterflySec
        run(move, on: butterfly)
    }
}

// MARK: - Deniz (dalgalar, kabarcıklar) ve Evrim (kayan toprak katmanları)

/// Altta üst üste kayan dalgalı şeritler; istenirse aşağıdan kabarcık yükselir.
private final class BandsView: UIView {
    private let config: AppConfig.Ambient
    private let colors: [String]
    private let crestScale: CGFloat
    private let cycleScale: Double
    private var laidOut: CGSize = .zero
    private let waves = CALayer()
    private let bubbles: DriftingView?

    init(config: AppConfig.Ambient, colors: [String], crestScale: CGFloat, cycleScale: Double, bubbles: Bool) {
        self.config = config
        self.colors = colors
        self.crestScale = crestScale
        self.cycleScale = cycleScale
        self.bubbles = bubbles
            ? DriftingView(config: config, sprites: [(EffectTextures.bubbleImage, nil)], direction: .up, spins: false)
            : nil
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
        if let bubbles = self.bubbles { addSubview(bubbles) }
        layer.insertSublayer(waves, at: 0)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func layoutSubviews() {
        super.layoutSubviews()
        bubbles?.frame = bounds
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        waves.sublayers?.forEach { $0.removeFromSuperlayer() }
        waves.frame = bounds
        for (index, color) in colors.enumerated() {
            waves.addSublayer(wave(color: UIColor(hex: color), lift: CGFloat(index) * 18, reversed: !index.isMultiple(of: 2)))
        }
    }

    /// Ekranın iki katı genişlikte dalgalı bir şerit; sola kayarak döngü yapar.
    private func wave(color: UIColor, lift: CGFloat, reversed: Bool) -> CALayer {
        let width = bounds.width
        let height = CGFloat(config.waveHeightPt) * crestScale
        let band: CGFloat = 70
        let shape = CAShapeLayer()
        shape.frame = CGRect(x: 0, y: bounds.height - band - lift, width: width * 2, height: band + lift)
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: height))
        let crest = width / 2
        for index in 0..<4 {
            let x0 = CGFloat(index) * crest
            path.addQuadCurve(to: CGPoint(x: x0 + crest, y: height), controlPoint: CGPoint(x: x0 + crest / 2, y: index.isMultiple(of: 2) ? 0 : height * 2))
        }
        path.addLine(to: CGPoint(x: width * 2, y: band + lift))
        path.addLine(to: CGPoint(x: 0, y: band + lift))
        path.close()
        shape.path = path.cgPath
        shape.fillColor = color.withAlphaComponent(CGFloat(random(config.alpha, fallback: 0.3)) * 0.8).cgColor

        let slide = CABasicAnimation(keyPath: "position.x")
        let center = shape.position.x
        slide.fromValue = reversed ? center - width : center
        slide.toValue = reversed ? center : center - width
        slide.duration = random(config.waveCycleSec, fallback: 9) * cycleScale
        slide.repeatCount = .infinity
        shape.add(slide, forKey: "slide")
        return shape
    }
}

// MARK: - Uzay: yanıp sönen yıldızlar ve kuyruklu yıldız

private final class NightSkyView: UIView {
    private let config: AppConfig.Ambient
    private let tint: UIColor
    private let comets: Bool
    private var laidOut: CGSize = .zero
    private let stars = CALayer()
    private lazy var ticker = RandomTicker(interval: config.cometIntervalSec) { [weak self] in self?.shootComet() }

    init(config: AppConfig.Ambient, tint: UIColor, comets: Bool) {
        self.config = config
        self.tint = tint
        self.comets = comets
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true
        layer.addSublayer(stars)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard comets else { return }
        window == nil ? ticker.stop() : ticker.start(after: 3)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        stars.sublayers?.forEach { $0.removeFromSuperlayer() }
        stars.frame = bounds
        for _ in 0..<config.starCount {
            let side = CGFloat.random(in: 6...14)
            let star = imageLayer(EffectTextures.sparkleImage, side: side, tint: tint)
            star.position = CGPoint(x: .random(in: 0...bounds.width), y: .random(in: 0...bounds.height))
            let twinkle = CABasicAnimation(keyPath: "opacity")
            twinkle.fromValue = 0.1
            twinkle.toValue = (config.alpha.max() ?? 0.35) + 0.3
            twinkle.duration = random(config.twinkleSec, fallback: 2)
            twinkle.autoreverses = true
            twinkle.repeatCount = .infinity
            twinkle.timeOffset = Double.random(in: 0..<twinkle.duration)
            star.add(twinkle, forKey: "twinkle")
            stars.addSublayer(star)
        }
    }

    /// Üstten çaprazlama hızla geçen, kuyruğu sönen bir ışık çizgisi.
    private func shootComet() {
        guard bounds.width > 0 else { return }
        let length: CGFloat = 90
        let comet = CAGradientLayer()
        comet.bounds = CGRect(x: 0, y: 0, width: length, height: 3)
        comet.colors = [UIColor.white.withAlphaComponent(0).cgColor, UIColor.white.withAlphaComponent(0.8).cgColor]
        comet.startPoint = CGPoint(x: 0, y: 0.5)
        comet.endPoint = CGPoint(x: 1, y: 0.5)
        comet.cornerRadius = 1.5
        let start = CGPoint(x: .random(in: 0...bounds.width * 0.6), y: .random(in: 0...bounds.height * 0.3))
        let end = CGPoint(x: start.x + bounds.width * 0.6, y: start.y + bounds.height * 0.25)
        comet.transform = CATransform3DMakeRotation(atan2(end.y - start.y, end.x - start.x), 0, 0, 1)
        comet.position = end
        comet.opacity = 0
        layer.addSublayer(comet)

        let move = CABasicAnimation(keyPath: "position")
        move.fromValue = NSValue(cgPoint: start)
        move.toValue = NSValue(cgPoint: end)
        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [0, 0.9, 0]
        fade.keyTimes = [0, 0.3, 1]
        let group = CAAnimationGroup()
        group.animations = [move, fade]
        group.duration = config.cometSec
        group.timingFunction = CAMediaTimingFunction(name: .easeIn)
        run(group, on: comet)
    }
}

// MARK: - Taş Devri: titreyen ateş ışığı ve közler

private final class FireGlowView: UIView {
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

private final class LanesView: UIView {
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
private final class PinwheelView: UIView {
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
        for (center, clockwise) in [(CGPoint(x: 0, y: bounds.height * 0.08), true), (CGPoint(x: bounds.width, y: bounds.height * 0.95), false)] {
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
private final class FrondsView: UIView {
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
            (CGPoint(x: bounds.width, y: bounds.height), [-2.0, -2.4, -2.8]),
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
private final class DriftingCloudsView: UIView {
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
private final class ShiftingSkyView: UIView {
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
private final class SpotlightView: UIView {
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
        tour.values = [CGPoint(x: 0.2, y: 0.15), CGPoint(x: 0.85, y: 0.3), CGPoint(x: 0.7, y: 0.85), CGPoint(x: 0.15, y: 0.7), CGPoint(x: 0.2, y: 0.15)]
            .map { NSValue(cgPoint: CGPoint(x: bounds.width * $0.x, y: bounds.height * $0.y)) }
        tour.calculationMode = .cubic
        tour.duration = config.spotlightTourSec
        tour.repeatCount = .infinity
        light.add(tour, forKey: "tour")
    }
}

// MARK: - Binalar: yanıp sönen pencere ışıkları

/// Altta soluk bir şehir silueti; pencereler farklı zamanlarda yanıp söner.
private final class SkylineView: UIView {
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
private final class KeysView: UIView {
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
                black.frame = CGRect(x: CGFloat(index + 1) * keyWidth - 10, y: bounds.height - keyHeight, width: 18, height: keyHeight * 0.6)
                black.backgroundColor = UIColor(hex: "#5E35B1").withAlphaComponent(CGFloat(config.alpha.min() ?? 0.2)).cgColor
                black.cornerRadius = 3
                layer.addSublayer(black)
            }
        }
    }
}

// MARK: - Suratlar: dönen güneş ışınları

/// Ekranın üst ortasından yayılan, çok yavaş dönen soluk güneş ışınları.
private final class SunRaysView: UIView {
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

private final class MoonBatView: UIView {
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
        window == nil ? ticker.stop() : ticker.start(after: 3)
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
            path.addQuadCurve(to: CGPoint(x: size / 2 + side * 20, y: size / 2 - 6), controlPoint: CGPoint(x: size / 2 + side * 10, y: size / 2 - 14))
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
private final class CircuitView: UIView {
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
            [CGPoint(x: w * 0.04, y: h), CGPoint(x: w * 0.04, y: h * 0.72), CGPoint(x: w * 0.2, y: h * 0.72), CGPoint(x: w * 0.2, y: h * 0.6)],
            [CGPoint(x: w * 0.96, y: h * 0.62), CGPoint(x: w * 0.96, y: h * 0.86), CGPoint(x: w * 0.7, y: h * 0.86), CGPoint(x: w * 0.7, y: h)],
            [CGPoint(x: 0, y: h * 0.92), CGPoint(x: w * 0.45, y: h * 0.92), CGPoint(x: w * 0.45, y: h * 0.84), CGPoint(x: w * 0.6, y: h * 0.84)],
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

