import SpriteKit
import UIKit

/// Tahtadaki bir karakter. Final çizimi olan karakterler katmanlarla (gövde, gözler, ağız, yaprak/taç),
/// olmayanlar emoji yer tutucuyla çizilir.
///
/// Düğüm ağacı: `TileNode` (konum, doğma pop'u) → `motion` (kayma/ezilme/zıplama/titreme) →
/// `breath` (nefes) → `content` (katmanlar). `motion` ve `breath` karakterin tabanında durur, böylece
/// ezilme ve nefes karakteri yerden "esnetir".
@MainActor
final class TileNode: SKNode {
    let tileID: Int
    let level: Int

    let motion = SKNode()
    let breath = SKNode()
    private let content = SKNode()

    private let asset: String
    private let anchors: CharacterAnchors?
    private let timing: AppConfig.Animation
    private var body: SKSpriteNode?
    private(set) var eyesSprite: SKSpriteNode?
    private var mouth: SKSpriteNode?
    private var extras: [(anchor: CharacterAnchors.Extra, sprite: SKSpriteNode)] = []
    private var label: SKLabelNode?
    private var side: CGFloat = 0

    /// Şu an gösterilen ifade ve geçici ifadeler (sevinç) bittiğinde dönülecek olan.
    private(set) var expression: Expression = .happy
    private var baseExpression: Expression = .happy

    /// Çizim tuvalinin hücreye oranı. Tuvalde gövde ~%70 yer kaplar (belge 5.1).
    private static let artRatio: CGFloat = 1.08
    /// Emojinin hücreye oranı (yer tutucu).
    private static let glyphRatio: CGFloat = 0.68
    /// Karakterin "ayak" noktası: merkezden aşağı, çizim boyunun oranı olarak.
    private static let footRatio: CGFloat = 0.42

    private enum Layer {
        static let back: CGFloat = -1
        static let body: CGFloat = 0
        static let face: CGFloat = 1
        /// Öndeki parçalar gövdenin üstünde ama yüzün altında (çizimlerde yüz her zaman en üsttedir; ateşin alevi yüzü örtmesin).
        static let front: CGFloat = 0.5
    }

    var extraSprites: [(kind: String, sprite: SKSpriteNode)] {
        extras.map { ($0.anchor.kind, $0.sprite) }
    }

    init(tileID: Int, level: Int, character: WorldDefinition.Character, cellSize: CGFloat, timing: AppConfig.Animation) {
        self.tileID = tileID
        self.level = level
        self.asset = character.asset
        self.timing = timing
        let library = CharacterArtLibrary.shared
        self.anchors = library.hasArt(asset: character.asset) ? library.anchors(asset: character.asset) : nil
        super.init()
        addChild(motion)
        motion.addChild(breath)
        breath.addChild(content)

        if let anchors {
            buildLayers(anchors: anchors, library: library)
        } else {
            let label = SKLabelNode(text: character.placeholder)
            label.verticalAlignmentMode = .center
            label.horizontalAlignmentMode = .center
            content.addChild(label)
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
            content.addChild(node)
            return node
        }
        body = sprite("body", z: Layer.body)
        eyesSprite = sprite(Expression.happy.eyesLayer, z: Layer.face)
        mouth = sprite(Expression.happy.mouthLayer, z: Layer.face)
        for extra in anchors.extras {
            if let node = sprite(extra.name, z: extra.isBehindBody ? Layer.back : Layer.front) {
                extras.append((extra, node))
            }
        }
    }

    func resize(cellSize: CGFloat) {
        side = cellSize * Self.artRatio
        let foot = side * Self.footRatio
        motion.position = CGPoint(x: 0, y: -foot)
        content.position = CGPoint(x: 0, y: foot)

        if let label {
            label.fontSize = cellSize * Self.glyphRatio
            return
        }
        guard let anchors else { return }
        let size = CGSize(width: side, height: side)
        body?.size = size
        mouth?.size = size
        if let eyesSprite {
            place(eyesSprite, pivot: anchors.eyes.pivot, canvas: anchors.canvas)
        }
        for (anchor, sprite) in extras {
            place(sprite, pivot: anchor.pivot, canvas: anchors.canvas)
        }
    }

    /// Katmanı tuval boyutunda tutar ama dönme/ölçek noktasını pivot'a taşır; görüntü yerinde kalır.
    private func place(_ sprite: SKSpriteNode, pivot: [Double], canvas: Double) {
        guard pivot.count == 2, canvas > 0 else { return }
        let u = CGFloat(pivot[0] / canvas)
        let v = CGFloat(pivot[1] / canvas)
        sprite.size = CGSize(width: side, height: side)
        sprite.anchorPoint = CGPoint(x: u, y: 1 - v)
        sprite.position = CGPoint(x: (u - 0.5) * side, y: (0.5 - v) * side)
    }

    // MARK: - İfadeler

    private func show(_ newValue: Expression) {
        guard newValue != expression, anchors != nil else { return }
        expression = newValue
        let library = CharacterArtLibrary.shared
        if let texture = library.texture(asset: asset, layer: newValue.eyesLayer) { eyesSprite?.texture = texture }
        if let texture = library.texture(asset: asset, layer: newValue.mouthLayer) { mouth?.texture = texture }
    }

    /// Kalıcı ruh hali: mutlu ya da endişeli (tahta dolarken). Endişede hafif titreme de başlar.
    func setMood(_ mood: Expression, trembles: Bool) {
        baseExpression = mood
        if action(forKey: "joy") == nil { show(mood) }

        if mood == .worried && trembles {
            guard content.action(forKey: "tremble") == nil else { return }
            let angle = CGFloat(timing.worryTrembleDeg * .pi / 180)
            let step = timing.worryTrembleDuration
            let jitter = SKAction.sequence([
                .rotate(toAngle: angle, duration: step),
                .rotate(toAngle: -angle, duration: step),
            ])
            content.run(.repeatForever(jitter), withKey: "tremble")
        } else {
            content.removeAction(forKey: "tremble")
            content.zRotation = 0
        }
    }

    /// Geçici sevinç (birleşmede doğunca, dokununca), sonra kalıcı ruh haline döner.
    func celebrate() {
        show(.joy)
        removeAction(forKey: "joy")
        run(.sequence([
            .wait(forDuration: timing.joyDurationSec),
            .run { [weak self] in
                guard let self else { return }
                self.show(self.baseExpression)
            },
        ]), withKey: "joy")
    }

    // MARK: - Hareket

    /// Kayarken hareket yönünde uzar, durunca ezilip yerine oturur. Duvara çarptıysa hafifçe geri seker.
    /// `dx`, `dy`: ekran yönünde birim hareket (sağ +x, yukarı +y).
    func playSlide(dx: CGFloat, dy: CGFloat, duration: TimeInterval, hitsWall: Bool) {
        let horizontal = abs(dx) > abs(dy)
        let stretch = CGFloat(timing.slideStretch)
        let squash = CGFloat(timing.landingSquash)

        let stretchAction = scaleTo(horizontal ? (1 + stretch, 1 - stretch / 2) : (1 - stretch / 2, 1 + stretch),
                                    duration: duration * 0.5)
        stretchAction.timingMode = .easeOut
        let land = scaleTo(horizontal ? (1 - squash, 1 + squash / 2) : (1 + squash / 2, 1 - squash),
                           duration: duration * 0.5)
        land.timingMode = .easeIn
        let settle = SKAction.scale(to: 1, duration: timing.settleDuration).springTimed()

        var arrive: [SKAction] = [stretchAction, land, settle]
        if hitsWall {
            let recoil = side * CGFloat(timing.wallRecoilRatio)
            let back = SKAction.moveBy(x: -dx * recoil, y: -dy * recoil, duration: timing.settleDuration * 0.35)
            back.timingMode = .easeOut
            let home = SKAction.moveBy(x: dx * recoil, y: dy * recoil, duration: timing.settleDuration * 0.65).springTimed()
            arrive = [stretchAction, land, .group([settle, .sequence([back, home])])]
        }
        resetMotion()
        motion.run(.sequence(arrive), withKey: "slide")
    }

    /// Dokununca: küçük bir zıplama ve sevinç.
    func hop() {
        celebrate()
        let height = side * CGFloat(timing.tapHopRatio)
        let total = timing.tapHopDuration
        let squash = CGFloat(timing.landingSquash)
        let crouch = scaleTo((1 + squash, 1 - squash), duration: total * 0.15)
        let up = SKAction.group([
            .moveBy(x: 0, y: height, duration: total * 0.35),
            scaleTo((1 - squash / 2, 1 + squash), duration: total * 0.35),
        ])
        up.timingMode = .easeOut
        let down = SKAction.moveBy(x: 0, y: -height, duration: total * 0.25)
        down.timingMode = .easeIn
        let land = SKAction.scale(to: 1, duration: total * 0.25).springTimed()
        resetMotion()
        motion.run(.sequence([crouch, up, down, land]), withKey: "slide")
    }

    /// Yarıda kesilen bir hareket karakteri kaymış ya da ezik bırakmasın.
    private func resetMotion() {
        motion.removeAction(forKey: "slide")
        motion.position = CGPoint(x: 0, y: -side * Self.footRatio)
        motion.setScale(1)
    }

    private func scaleTo(_ scale: (x: CGFloat, y: CGFloat), duration: TimeInterval) -> SKAction {
        .group([.scaleX(to: scale.x, duration: duration), .scaleY(to: scale.y, duration: duration)])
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
