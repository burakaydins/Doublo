import SpriteKit

/// Tahtadaki bir karakter. Final çizimi olan karakterler katmanlarla (gövde, gözler, ağız, yaprak/taç),
/// olmayanlar emoji yer tutucuyla çizilir.
@MainActor
final class TileNode: SKNode {
    let tileID: Int
    let level: Int

    /// Nefes, ezilme gibi bütün karakteri etkileyen animasyonlar bu düğüme uygulanır (M3b).
    let figure = SKNode()

    private let asset: String
    private let anchors: CharacterAnchors?
    private var body: SKSpriteNode?
    private var eyes: SKSpriteNode?
    private var mouth: SKSpriteNode?
    private var extras: [(anchor: CharacterAnchors.Extra, sprite: SKSpriteNode)] = []
    private var label: SKLabelNode?
    private(set) var expression: Expression = .happy

    /// Çizim tuvalinin hücreye oranı. Tuvalde gövde ~%70 yer kaplar (belge 5.1).
    private static let artRatio: CGFloat = 1.08
    /// Emojinin hücreye oranı (yer tutucu).
    private static let glyphRatio: CGFloat = 0.68

    private enum Layer {
        static let back: CGFloat = -1
        static let body: CGFloat = 0
        static let face: CGFloat = 1
        static let front: CGFloat = 2
    }

    init(tileID: Int, level: Int, character: WorldDefinition.Character, cellSize: CGFloat) {
        self.tileID = tileID
        self.level = level
        self.asset = character.asset
        let library = CharacterArtLibrary.shared
        self.anchors = library.hasArt(asset: character.asset) ? library.anchors(asset: character.asset) : nil
        super.init()
        addChild(figure)

        if let anchors {
            buildLayers(anchors: anchors, library: library)
        } else {
            let label = SKLabelNode(text: character.placeholder)
            label.verticalAlignmentMode = .center
            label.horizontalAlignmentMode = .center
            figure.addChild(label)
            self.label = label
        }
        resize(cellSize: cellSize)
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) kullanılmıyor")
    }

    private func buildLayers(anchors: CharacterAnchors, library: CharacterArtLibrary) {
        func sprite(_ layer: String, z: CGFloat) -> SKSpriteNode? {
            guard let texture = library.texture(asset: asset, layer: layer) else { return nil }
            let node = SKSpriteNode(texture: texture)
            node.zPosition = z
            figure.addChild(node)
            return node
        }
        body = sprite("body", z: Layer.body)
        eyes = sprite(Expression.happy.eyesLayer, z: Layer.face)
        mouth = sprite(Expression.happy.mouthLayer, z: Layer.face)
        for extra in anchors.extras {
            if let node = sprite(extra.name, z: extra.isBehindBody ? Layer.back : Layer.front) {
                extras.append((extra, node))
            }
        }
    }

    func resize(cellSize: CGFloat) {
        if let label {
            label.fontSize = cellSize * Self.glyphRatio
            return
        }
        guard let anchors else { return }
        let side = cellSize * Self.artRatio
        let size = CGSize(width: side, height: side)
        body?.size = size
        mouth?.size = size
        if let eyes {
            place(eyes, pivot: anchors.eyes.pivot, canvas: anchors.canvas, side: side)
        }
        for (anchor, sprite) in extras {
            place(sprite, pivot: anchor.pivot, canvas: anchors.canvas, side: side)
        }
    }

    /// Katmanı tuval boyutunda tutar ama dönme/ölçek noktasını pivot'a taşır; görüntü yerinde kalır.
    private func place(_ sprite: SKSpriteNode, pivot: [Double], canvas: Double, side: CGFloat) {
        guard pivot.count == 2, canvas > 0 else { return }
        let u = CGFloat(pivot[0] / canvas)
        let v = CGFloat(pivot[1] / canvas)
        sprite.size = CGSize(width: side, height: side)
        sprite.anchorPoint = CGPoint(x: u, y: 1 - v)
        sprite.position = CGPoint(x: (u - 0.5) * side, y: (0.5 - v) * side)
    }

    func setExpression(_ newValue: Expression) {
        guard newValue != expression, anchors != nil else { return }
        expression = newValue
        let library = CharacterArtLibrary.shared
        if let texture = library.texture(asset: asset, layer: newValue.eyesLayer) { eyes?.texture = texture }
        if let texture = library.texture(asset: asset, layer: newValue.mouthLayer) { mouth?.texture = texture }
    }

    /// Doğma / birleşme "pop": küçükten başlar, biraz taşar, yerine oturur (yaylı his).
    func pop(from start: CGFloat, overshoot: CGFloat, duration: TimeInterval) {
        setScale(start)
        let grow = SKAction.scale(to: overshoot, duration: duration * 0.55)
        grow.timingMode = .easeOut
        let settle = SKAction.scale(to: 1, duration: duration * 0.45)
        settle.timingMode = .easeInEaseOut
        run(.sequence([grow, settle]), withKey: "pop")
    }
}
