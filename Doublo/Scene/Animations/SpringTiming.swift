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
}
