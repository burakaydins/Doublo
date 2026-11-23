import GameCore
import SpriteKit
import UIKit

/// Oyun sahnesi: tahta, karakterler ve hamle animasyonları. Kurallar GameCore'da; sahne sadece gösterir.
@MainActor
final class GameScene: SKScene {
    private let controller: GameController
    private let boardNode = SKNode()
    /// Tahta zemini ve hücreler. Tek dokuya pişirilir: 17 ayrı şekil her karede ayrı çizilmesin.
    private var boardBackground: SKNode?
    private var tileNodes: [Int: TileNode] = [:]
    private var currentBoard: Board?
    private var touchStart: CGPoint?
    private var swipeConsumed = false
    private lazy var characterAnimation = CharacterAnimations.forWorld(controller.world.id)
    /// Efektler karakterlerin önünde, tahtayla birlikte sallanır.
    private let effectsLayer = SKNode()
    private lazy var mergeEffect = MergeEffects.make(id: controller.world.mergeEffect, config: controller.config.mergeEffect)
    private lazy var celebration = Celebration(
        config: controller.config.celebration,
        colors: controller.world.characters.map { UIColor(hex: $0.effectColor) }
    )

    private enum Depth {
        static let effects: CGFloat = 50
        static let confetti: CGFloat = 100
    }

    // Tahta yerleşimi (oranlar hücre boyutuna göre)
    private static let spacingRatio: CGFloat = 0.12
    private static let cornerRatio: CGFloat = 0.22
    /// Tahta görselinin hücrelerin arasından ve hafifçe içinden görünmesi için.
    private static let cellAlphaOnBoard: CGFloat = 0.93

    private var gridSize: Int { controller.config.rules.boardSize }
    private var animation: AppConfig.Animation { controller.config.animation }
    private var cellSize: CGFloat = 0
    private var spacing: CGFloat = 0

    init(controller: GameController) {
        self.controller = controller
        super.init(size: CGSize(width: 300, height: 300))
        scaleMode = .resizeFill
        backgroundColor = UIColor(hex: controller.world.board.palette.bg)
        addChild(boardNode)
        effectsLayer.zPosition = Depth.effects
        boardNode.addChild(effectsLayer)
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) kullanılmıyor")
    }

    override func didMove(to view: SKView) {
        layoutBoard()
        controller.attach { [weak self] event in self?.handle(event) }
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        layoutBoard()
    }

    // MARK: - Olaylar

    private func handle(_ event: BoardEvent) {
        switch event {
        case .reset(let board):
            rebuild(board)
        case .moved(let result):
            animate(result)
        }
    }

    private func rebuild(_ board: Board) {
        removeAction(forKey: "moveCompletion")
        tileNodes.values.forEach { $0.removeFromParent() }
        tileNodes.removeAll()
        currentBoard = board
        for position in board.positions {
            if let tile = board[position] { addTile(tile, at: position) }
        }
        updateMood(board)
    }

    /// Tahta dolmak üzereyken karakterler endişelenir (belge 5.2), yer açılınca rahatlar.
    private func updateMood(_ board: Board) {
        let worried = board.emptyPositions.count <= controller.config.worried.emptyCellsAtMost
        let trembles = worried && !UIAccessibility.isReduceMotionEnabled
        for node in tileNodes.values {
            node.setMood(worried ? .worried : .happy, trembles: trembles)
        }
    }

    private func animate(_ result: MoveResult) {
        currentBoard = result.outcome.board
        let slide = animation.slideDuration

        let last = gridSize - 1
        for move in result.outcome.moves where move.from != move.to {
            guard let node = tileNodes[move.tileID] else { continue }
            let action = SKAction.move(to: point(for: move.to), duration: slide)
            action.timingMode = .easeOut
            node.run(action, withKey: "slide")

            // Ekran yönü: sütun artınca sağa (+x), satır artınca aşağı (-y).
            let dx = CGFloat((move.to.col - move.from.col).signum())
            let dy = CGFloat(-(move.to.row - move.from.row).signum())
            let hitsWall = (dx > 0 && move.to.col == last) || (dx < 0 && move.to.col == 0)
                || (dy > 0 && move.to.row == 0) || (dy < 0 && move.to.row == last)
            node.playSlide(dx: dx, dy: dy, duration: slide, hitsWall: hitsWall)
        }

        let completion = SKAction.run { [weak self] in
            guard let self else { return }
            for merge in result.outcome.merges {
                merge.sourceIDs.forEach { self.tileNodes.removeValue(forKey: $0)?.removeFromParent() }
                let born = self.addTile(merge.result, at: merge.position)
                born.pop(
                    from: self.animation.popFromScale,
                    overshoot: self.animation.popOvershootScale,
                    duration: self.animation.popDuration
                )
                born.celebrate()
                self.playMergeEffect(level: merge.result.level, at: merge.position)
            }
            if !result.outcome.merges.isEmpty { self.controller.mergeLanded(result) }
            if let spawn = result.spawned {
                self.addTile(spawn.tile, at: spawn.position).pop(
                    from: self.animation.popFromScale,
                    overshoot: 1,
                    duration: self.animation.popDuration
                )
            }
            self.updateMood(result.outcome.board.withSpawn(result.spawned))
            self.controller.animationFinished()
        }
        run(.sequence([.wait(forDuration: slide), completion]), withKey: "moveCompletion")
    }

    private func playMergeEffect(level: Int, at position: Position) {
        let center = point(for: position)
        let color = UIColor(hex: controller.world.character(forLevel: level)?.effectColor ?? "#FFFFFF")
        mergeEffect.play(in: effectsLayer, at: center, level: level, color: color, cellSize: cellSize)

        guard level >= controller.config.rules.maxLevel else { return }
        // Son seviye: büyük kutlama.
        celebration.shake(boardNode)
        let crown = CGPoint(x: center.x, y: center.y + cellSize * 0.4)
        celebration.sparkle(in: effectsLayer, around: crown, cellSize: cellSize)
        let area = CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height)
        let confettiLayer = SKNode()
        confettiLayer.zPosition = Depth.confetti
        boardNode.addChild(confettiLayer)
        celebration.confetti(in: confettiLayer, area: area, cellSize: cellSize)
        let longest = controller.config.celebration.confettiDurationSec.max() ?? 3
        confettiLayer.run(.sequence([.wait(forDuration: longest + 1), .removeFromParent()]))
    }

    @discardableResult
    private func addTile(_ tile: Tile, at position: Position) -> TileNode {
        guard let character = controller.world.character(forLevel: tile.level) else {
            preconditionFailure("Dünyada seviye \(tile.level) karakteri yok")
        }
        let node = TileNode(tileID: tile.id, level: tile.level, character: character, cellSize: cellSize, timing: animation)
        node.position = point(for: position)
        node.zPosition = CGFloat(tile.level)
        boardNode.addChild(node)
        tileNodes[tile.id] = node
        characterAnimation.startIdle(on: node, timing: animation)
        return node
    }

    // MARK: - Yerleşim

    private func layoutBoard() {
        let side = min(size.width, size.height)
        guard side > 0 else { return }
        // side = n * cell + (n + 1) * spacing
        let n = CGFloat(gridSize)
        cellSize = side / (n + (n + 1) * Self.spacingRatio)
        spacing = cellSize * Self.spacingRatio
        boardNode.position = CGPoint(x: size.width / 2, y: size.height / 2)

        boardBackground?.removeFromParent()
        let palette = controller.world.board.palette
        let shapes = SKNode()
        // Tahta görseli varsa (belge 4: tahta teması) zemin odur, hücreler üstünde yarı saydam yuva olur.
        let boardImage = UIImage(named: controller.boardImageName)
        if let boardImage {
            shapes.addChild(SKSpriteNode(texture: SKTexture(image: boardImage), size: CGSize(width: side, height: side)))
        } else {
            let background = SKShapeNode(
                rect: CGRect(x: -side / 2, y: -side / 2, width: side, height: side),
                cornerRadius: cellSize * Self.cornerRatio
            )
            background.fillColor = UIColor(hex: palette.accent).withAlphaComponent(0.45)
            background.strokeColor = .clear
            shapes.addChild(background)
        }

        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let cell = SKShapeNode(
                    rectOf: CGSize(width: cellSize, height: cellSize),
                    cornerRadius: cellSize * Self.cornerRatio
                )
                cell.fillColor = UIColor(hex: palette.bg).withAlphaComponent(boardImage == nil ? 1 : Self.cellAlphaOnBoard)
                cell.strokeColor = .clear
                cell.position = point(for: Position(row: row, col: col))
                shapes.addChild(cell)
            }
        }
        // Görünüm hazırsa şekiller tek bir dokuya çevrilir (zemin simetrik, merkezi tahtanın merkezi).
        let baked: SKNode
        if let view, let texture = view.texture(from: shapes) {
            baked = SKSpriteNode(texture: texture, size: CGSize(width: side, height: side))
        } else {
            baked = shapes
        }
        baked.zPosition = -2
        boardNode.addChild(baked)
        boardBackground = baked

        for (id, node) in tileNodes {
            node.resize(cellSize: cellSize)
            if let position = currentBoard?.position(ofTileID: id) { node.position = point(for: position) }
        }
    }

    /// Hücre merkezinin tahta düğümüne göre konumu. 0. satır en üstte (SpriteKit'te y yukarı doğru artar).
    private func point(for position: Position) -> CGPoint {
        let step = cellSize + spacing
        let origin = -CGFloat(gridSize - 1) * step / 2
        return CGPoint(
            x: origin + CGFloat(position.col) * step,
            y: -(origin + CGFloat(position.row) * step)
        )
    }

    // MARK: - Kaydırma

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchStart = touches.first?.location(in: self)
        swipeConsumed = false
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !swipeConsumed, let start = touchStart, let current = touches.first?.location(in: self) else { return }
        let dx = current.x - start.x
        let dy = current.y - start.y
        guard max(abs(dx), abs(dy)) >= controller.config.input.swipeMinDistancePt else { return }
        swipeConsumed = true
        if abs(dx) > abs(dy) {
            controller.swipe(dx > 0 ? .right : .left)
        } else {
            controller.swipe(dy > 0 ? .up : .down)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        defer { touchStart = nil }
        // Kaydırma olmadıysa dokunma: karakter zıplar ve sevinir.
        guard !swipeConsumed, let location = touches.first?.location(in: self) else { return }
        let touched = nodes(at: location).lazy.compactMap { node -> TileNode? in
            var current: SKNode? = node
            while let candidate = current {
                if let tile = candidate as? TileNode { return tile }
                current = candidate.parent
            }
            return nil
        }.first
        touched?.hop()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchStart = nil
    }
}

private extension Board {
    /// Hamle sonucuna doğan karakteri ekler (ruh hali hesabı için son tahta).
    func withSpawn(_ spawn: Spawn?) -> Board {
        guard let spawn else { return self }
        var board = self
        board[spawn.position] = spawn.tile
        return board
    }
}
