import SpriteKit
import UIKit

/// Efektlerin beyaz dokuları. Renk `SKSpriteNode.color` ile verilir (`colorBlendFactor = 1`).
/// Bir kez çizilip önbellekte tutulur.
@MainActor
enum EffectTextures {
    private static let side: CGFloat = 48

    static let dot = SKTexture(image: dotImage)

    /// Yuvarlak parçacık. Ortam animasyonu (Core Animation) da kullanır.
    static let dotImage: UIImage = drawImage { rect in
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

    static let sparkle = SKTexture(image: sparkleImage)

    /// Dört kollu parıltı. Ortam animasyonu (Core Animation) da kullanır.
    static let sparkleImage: UIImage = drawImage { rect in
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let outer = rect.width / 2 - 1
        let inner = outer * 0.22
        let path = UIBezierPath()
        for index in 0..<8 {
            let angle = CGFloat(index) * .pi / 4 - .pi / 2
            let radius = index.isMultiple(of: 2) ? outer : inner
            let point = CGPoint(x: c.x + cos(angle) * radius, y: c.y + sin(angle) * radius)
            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.close()
        path.fill()
    }

    static let heart: SKTexture = draw { rect in
        let r = rect.insetBy(dx: 4, dy: 6)
        let path = UIBezierPath()
        path.move(to: CGPoint(x: r.midX, y: r.maxY))
        path.addCurve(to: CGPoint(x: r.minX, y: r.minY + r.height * 0.3),
                      controlPoint1: CGPoint(x: r.midX - r.width * 0.1, y: r.maxY - r.height * 0.2),
                      controlPoint2: CGPoint(x: r.minX, y: r.midY + r.height * 0.1))
        path.addArc(withCenter: CGPoint(x: r.minX + r.width * 0.25, y: r.minY + r.height * 0.3),
                    radius: r.width * 0.25, startAngle: .pi, endAngle: 0, clockwise: true)
        path.addArc(withCenter: CGPoint(x: r.minX + r.width * 0.75, y: r.minY + r.height * 0.3),
                    radius: r.width * 0.25, startAngle: .pi, endAngle: 0, clockwise: true)
        path.addCurve(to: CGPoint(x: r.midX, y: r.maxY),
                      controlPoint1: CGPoint(x: r.maxX, y: r.midY + r.height * 0.1),
                      controlPoint2: CGPoint(x: r.midX + r.width * 0.1, y: r.maxY - r.height * 0.2))
        path.fill()
    }

    /// Tüy: ince uzun yaprak biçimi ve ortada açık bir sap.
    static let feather: SKTexture = draw { rect in
        let r = rect.insetBy(dx: 16, dy: 2)
        UIBezierPath(ovalIn: r).fill()
        UIGraphicsGetCurrentContext()?.setBlendMode(.destinationOut)
        let quill = UIBezierPath()
        quill.move(to: CGPoint(x: r.midX, y: r.minY + 4))
        quill.addLine(to: CGPoint(x: r.midX, y: r.maxY))
        quill.lineWidth = 2
        UIColor(white: 1, alpha: 0.5).setStroke()
        quill.stroke()
    }

    static let bubble = SKTexture(image: bubbleImage)

    /// Kabarcık: ince halka ve sol üstte parlama. Ortam animasyonu (Core Animation) da kullanır.
    static let bubbleImage: UIImage = drawImage { rect in
        let r = rect.insetBy(dx: 4, dy: 4)
        UIColor(white: 1, alpha: 0.25).setFill()
        UIBezierPath(ovalIn: r).fill()
        let ring = UIBezierPath(ovalIn: r.insetBy(dx: 1.5, dy: 1.5))
        ring.lineWidth = 3
        UIColor.white.setStroke()
        ring.stroke()
        UIColor.white.setFill()
        UIBezierPath(ovalIn: CGRect(x: r.minX + r.width * 0.22, y: r.minY + r.height * 0.2,
                                    width: r.width * 0.22, height: r.height * 0.16)).fill()
    }

    /// Hız çizgisi: ince uzun, uçları yuvarlak (dikey; `pointsOutward` ile geldiği yöne döner).
    static let streak: SKTexture = draw { rect in
        UIBezierPath(roundedRect: CGRect(x: rect.midX - 3, y: rect.minY + 2, width: 6, height: rect.height - 4), cornerRadius: 3).fill()
    }

    /// Sekizlik nota: yuvarlak baş, sap ve bayrak (Müzik dünyası).
    static let musicNote: SKTexture = draw { rect in
        let w = rect.width
        UIBezierPath(ovalIn: CGRect(x: w * 0.12, y: w * 0.6, width: w * 0.42, height: w * 0.32)).fill()
        UIBezierPath(rect: CGRect(x: w * 0.46, y: w * 0.12, width: w * 0.08, height: w * 0.62)).fill()
        let flag = UIBezierPath()
        flag.move(to: CGPoint(x: w * 0.54, y: w * 0.12))
        flag.addQuadCurve(to: CGPoint(x: w * 0.86, y: w * 0.46), controlPoint: CGPoint(x: w * 0.9, y: w * 0.2))
        flag.addQuadCurve(to: CGPoint(x: w * 0.54, y: w * 0.3), controlPoint: CGPoint(x: w * 0.76, y: w * 0.3))
        flag.close()
        flag.fill()
    }

    /// Kar tanesi: altı kollu, uçlarda küçük dallar. Ortam animasyonu (yağan kar) da kullanır.
    static let snowflake = SKTexture(image: snowflakeImage)

    static let snowflakeImage: UIImage = drawImage { rect in
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = rect.width / 2 - 3
        let path = UIBezierPath()
        for k in 0..<6 {
            let angle = CGFloat(k) * .pi / 3
            let tip = CGPoint(x: c.x + r * cos(angle), y: c.y + r * sin(angle))
            path.move(to: c)
            path.addLine(to: tip)
            let mid = CGPoint(x: c.x + r * 0.6 * cos(angle), y: c.y + r * 0.6 * sin(angle))
            for side in [CGFloat(-1), 1] {
                path.move(to: mid)
                path.addLine(to: CGPoint(x: mid.x + r * 0.3 * cos(angle + side * 0.8), y: mid.y + r * 0.3 * sin(angle + side * 0.8)))
            }
        }
        path.lineWidth = 4
        path.lineCapStyle = .round
        UIColor.white.setStroke()
        path.stroke()
    }

    /// Piksel: küçük kare (Teknoloji).
    static let pixel: SKTexture = draw { rect in
        UIBezierPath(rect: rect.insetBy(dx: 12, dy: 12)).fill()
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
