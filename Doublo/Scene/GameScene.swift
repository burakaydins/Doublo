import SpriteKit

/// Oyun sahnesi. Tahta, karakterler ve efektler M2'de buraya gelecek.
final class GameScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 1.0, green: 0.97, blue: 0.91, alpha: 1)
        scaleMode = .aspectFit
    }
}
