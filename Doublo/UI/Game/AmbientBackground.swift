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
final class RandomTicker {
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

func random(_ range: [Double], fallback: Double) -> Double {
    let low = range.min() ?? fallback
    let high = range.max() ?? fallback
    return Double.random(in: low...high)
}

/// Beyaz görüntüyü maske olarak kullanıp renkle boyanmış katman (renk `nil` ise olduğu gibi).
func imageLayer(_ image: UIImage, side: CGFloat, tint: UIColor?) -> CALayer {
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
func run(_ animation: CAAnimation, on layer: CALayer) {
    CATransaction.begin()
    CATransaction.setCompletionBlock { layer.removeFromSuperlayer() }
    layer.add(animation, forKey: "move")
    CATransaction.commit()
}

// MARK: - Süzülen parçalar (meyve yaprakları, deniz kabarcıkları)

@MainActor
enum LeafSprites {
    static let all: [(UIImage, UIColor?)] = ["#6DBE45", "#45B04B", "#9ACD32", "#E8A23A"].map {
        (EffectTextures.leafImage, UIColor(hex: $0))
    }
}
