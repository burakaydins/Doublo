import SpriteKit

/// Tahtadaki bir karakter. M2: emoji yer tutucu. M3'te katmanlı final çizimle değişecek.
@MainActor
final class TileNode: SKNode {
    let tileID: Int
    let level: Int
    private let label = SKLabelNode()

    /// Emojinin hücreye oranı.
    private static let glyphRatio: CGFloat = 0.68

    init(tileID: Int, level: Int, glyph: String, cellSize: CGFloat) {
        self.tileID = tileID
        self.level = level
        super.init()
        label.text = glyph
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        addChild(label)
        resize(cellSize: cellSize)
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) kullanılmıyor")
    }

    func resize(cellSize: CGFloat) {
        label.fontSize = cellSize * Self.glyphRatio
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
