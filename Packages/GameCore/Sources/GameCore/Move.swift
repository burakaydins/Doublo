/// Bir karakterin hamledeki yolculuğu. Yerinde kalan karakterlerde `from == to`.
public struct TileMove: Hashable, Codable, Sendable {
    public let tileID: Int
    public let from: Position
    public let to: Position

    public init(tileID: Int, from: Position, to: Position) {
        self.tileID = tileID
        self.from = from
        self.to = to
    }
}

/// İki karakterin birleşip yeni karakter oluşturması.
public struct Merge: Hashable, Codable, Sendable {
    /// Birleşen iki karakterin kimlikleri (önce kenara yakın olan).
    public let sourceIDs: [Int]
    public let result: Tile
    public let position: Position
}

/// Bir kaydırmanın sonucu: yeni tahta ve sahnenin animasyon için ihtiyaç duyduğu bilgiler.
public struct MoveOutcome: Hashable, Sendable {
    public let board: Board
    public let moves: [TileMove]
    public let merges: [Merge]
    public let scoreGained: Int

    /// Bu hamlede oluşan en yüksek seviye. Birleşme yoksa 0.
    public var highestCreatedLevel: Int {
        merges.map(\.result.level).max() ?? 0
    }
}

public enum Mover {
    /// Tahtayı verilen yöne kaydırır. Hiçbir şey hareket etmezse `nil` döner.
    /// Bir karakter bir hamlede en fazla bir kez birleşir; `maxLevel` seviyesindeki karakterler birleşmez.
    /// Yeni oluşan karakterlere `nextTileID`'den başlayarak kimlik verilir.
    public static func slide(_ board: Board, _ direction: Direction, maxLevel: Int, nextTileID: inout Int) -> MoveOutcome? {
        var result = Board(size: board.size)
        var moves: [TileMove] = []
        var merges: [Merge] = []
        var score = 0
        var idCounter = nextTileID

        for line in board.lines(for: direction) {
            var nextSlot = 0
            // Bu satırda en son yerleşen karakter, yeri ve bu hamlede birleşmiş olup olmadığı.
            var last: Placed?

            for from in line {
                guard let tile = board[from] else { continue }

                if let previous = last, !previous.merged,
                   previous.tile.level == tile.level, tile.level < maxLevel {
                    let target = line[previous.slot]
                    let newTile = Tile(id: idCounter, level: tile.level + 1)
                    idCounter += 1
                    result[target] = newTile
                    moves.append(TileMove(tileID: tile.id, from: from, to: target))
                    merges.append(Merge(sourceIDs: [previous.tile.id, tile.id], result: newTile, position: target))
                    score += Scoring.points(forCreatedLevel: newTile.level)
                    last = Placed(tile: newTile, slot: previous.slot, merged: true)
                } else {
                    let target = line[nextSlot]
                    result[target] = tile
                    moves.append(TileMove(tileID: tile.id, from: from, to: target))
                    last = Placed(tile: tile, slot: nextSlot, merged: false)
                    nextSlot += 1
                }
            }
        }

        guard result != board else { return nil }
        nextTileID = idCounter
        return MoveOutcome(board: result, moves: moves, merges: merges, scoreGained: score)
    }

    /// Tahtada herhangi bir yönde birleşme yapılabilir mi?
    static func hasAdjacentMerge(_ board: Board, maxLevel: Int) -> Bool {
        for position in board.positions {
            guard let tile = board[position], tile.level < maxLevel else { continue }
            let neighbours = [Position(row: position.row, col: position.col + 1), Position(row: position.row + 1, col: position.col)]
            for n in neighbours where n.row < board.size && n.col < board.size {
                if board[n]?.level == tile.level { return true }
            }
        }
        return false
    }
}

/// Satırda en son yerleşen karakter, yeri ve bu hamlede birleşmiş olup olmadığı.
private struct Placed {
    let tile: Tile
    let slot: Int
    let merged: Bool
}
