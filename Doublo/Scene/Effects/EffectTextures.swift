import SpriteKit
import UIKit

/// Efektlerin beyaz dokuları. Renk `SKSpriteNode.color` ile verilir (`colorBlendFactor = 1`).
/// Bir kez çizilip önbellekte tutulur.
@MainActor
enum EffectTextures {
    private static let side: CGFloat = 48

    static let dot: SKTexture = draw { rect in
        UIBezierPath(ovalIn: rect.insetBy(dx: 2, dy: 2)).fill()
    }

    /// Damla: alt yarısı yuvarlak, üstü sivri.
    static let drop: SKTexture = draw { rect in
        let r = rect.insetBy(dx: 8, dy: 2)
        let path = UIBezierPath()
        let radius = r.width / 2
        let center = CGPoint(x: r.midX, y: r.maxY - radius)
        path.move(to: CGPoint(x: r.midX, y: r.minY))
        path.addQuadCurve(to: CGPoint(x: r.maxX, y: center.y), controlPoint: CGPoint(x: r.maxX, y: r.minY + r.height * 0.45))
        path.addArc(withCenter: center, radius: radius, startAngle: 0, endAngle: .pi, clockwise: true)
        path.addQuadCurve(to: CGPoint(x: r.midX, y: r.minY), controlPoint: CGPoint(x: r.minX, y: r.minY + r.height * 0.45))
        path.fill()
    }

    /// Yaprak: iki yay ve ortada açık renkli damar.
    static let leaf = SKTexture(image: leafImage)

    /// Ortam animasyonu (Core Animation) da aynı yaprağı kullanır.
    static let leafImage: UIImage = drawImage { rect in
        let r = rect.insetBy(dx: 6, dy: 3)
        let path = UIBezierPath()
        path.move(to: CGPoint(x: r.midX, y: r.minY))
        path.addQuadCurve(to: CGPoint(x: r.midX, y: r.maxY), controlPoint: CGPoint(x: r.maxX + r.width * 0.15, y: r.midY))
        path.addQuadCurve(to: CGPoint(x: r.midX, y: r.minY), controlPoint: CGPoint(x: r.minX - r.width * 0.15, y: r.midY))
        path.fill()
        let vein = UIBezierPath()
        vein.move(to: CGPoint(x: r.midX, y: r.minY + 6))
        vein.addLine(to: CGPoint(x: r.midX, y: r.maxY - 2))
        vein.lineWidth = 2
        // Damar: yaprağı ince bir çizgiyle kısmen saydamlaştırır, boyanınca daha açık görünür.
        UIGraphicsGetCurrentContext()?.setBlendMode(.destinationOut)
        UIColor(white: 1, alpha: 0.35).setStroke()
        vein.stroke()
    }

    static let confetti: SKTexture = draw { rect in
        UIBezierPath(roundedRect: rect.insetBy(dx: 10, dy: 16), cornerRadius: 3).fill()
    }

    /// Dört kollu parıltı.
    static let sparkle: SKTexture = draw { rect in
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let outer = rect.width / 2 - 1
        let inner = outer * 0.22
        let path = UIBezierPath()
        for index in 0..<8 {
            let angle = CGFloat(index) * .pi / 4 - .pi / 2
            let radius = index.isMultiple(of: 2) ? outer : inner
            let point = CGPoint(x: c.x + cos(angle) * radius, y: c.y + sin(angle) * radius)
            index == 0 ? path.move(to: point) : path.addLine(to: point)
        }
        path.close()
        path.fill()
    }

    private static func draw(_ shape: (CGRect) -> Void) -> SKTexture {
        SKTexture(image: drawImage(shape))
    }

    private static func drawImage(_ shape: (CGRect) -> Void) -> UIImage {
        let size = CGSize(width: side, height: side)
        return UIGraphicsImageRenderer(size: size).image { _ in
            UIColor.white.setFill()
            shape(CGRect(origin: .zero, size: size))
        }
    }
}

extension SKSpriteNode {
    /// Beyaz dokuyu verilen renge boyanmış olarak oluşturur.
    static func tinted(_ texture: SKTexture, color: UIColor, size: CGFloat) -> SKSpriteNode {
        let node = SKSpriteNode(texture: texture, size: CGSize(width: size, height: size))
        node.color = color
        node.colorBlendFactor = 1
        return node
    }
}
