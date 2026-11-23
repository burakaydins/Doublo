import Foundation
import SpriteKit

extension SKAction {
    /// Yaylı (spring) zamanlama: hedefi biraz geçer, sönümlenerek yerine oturur (belge 13.2: doğrusal animasyon yok).
    /// `damping` büyüdükçe salınım azalır; `frequency` salınım hızıdır. Sonuç t = 1'de tam hedefe varır.
    func springTimed(damping: Double = 6, frequency: Double = 12) -> SKAction {
        let end = 1 - exp(-damping) * cos(frequency)
        timingFunction = { t in
            let time = Double(t)
            return Float((1 - exp(-damping * time) * cos(frequency * time)) / end)
        }
        return self
    }

    /// Yumuşak ileri-geri salınım: `angle` derece sağa, sonra sola, `cycle` saniyede bir tur.
    static func sway(angleDegrees angle: Double, cycle: TimeInterval) -> SKAction {
        let radians = CGFloat(angle * .pi / 180)
        let half = cycle / 2
        let right = SKAction.rotate(toAngle: radians, duration: half)
        right.timingMode = .easeInEaseOut
        let left = SKAction.rotate(toAngle: -radians, duration: half)
        left.timingMode = .easeInEaseOut
        return .repeatForever(.sequence([right, left]))
    }

    /// Arada bir kısa kıpırdama (kulak oynatma, kıskaç açma): rastgele bekler, hızla döner, yaylı geri gelir.
    static func twitch(angleDegrees angle: Double, every interval: [Double], duration: TimeInterval) -> SKAction {
        let low = interval.min() ?? 3
        let high = interval.max() ?? 6
        let radians = CGFloat(angle * .pi / 180)
        let out = SKAction.rotate(toAngle: radians, duration: duration * 0.3)
        out.timingMode = .easeOut
        let back = SKAction.rotate(toAngle: 0, duration: duration * 0.7).springTimed()
        return .repeatForever(.sequence([.wait(forDuration: (low + high) / 2, withRange: high - low), out, back]))
    }

    /// Yanıp sönme: saydamlık ve boyut birlikte küçülüp büyür.
    static func twinkle(minAlpha: Double, cycle: TimeInterval) -> SKAction {
        let half = cycle / 2
        let dim = SKAction.group([.fadeAlpha(to: CGFloat(minAlpha), duration: half), .scale(to: 0.85, duration: half)])
        dim.timingMode = .easeInEaseOut
        let bright = SKAction.group([.fadeAlpha(to: 1, duration: half), .scale(to: 1, duration: half)])
        bright.timingMode = .easeInEaseOut
        return .repeatForever(.sequence([dim, bright]))
    }
}
