/// Tahtadaki bir hücrenin konumu.
public struct Position: Hashable, Codable, Sendable, CustomStringConvertible {
    public let row: Int
    public let col: Int

    public init(row: Int, col: Int) {
        self.row = row
        self.col = col
    }

    public var description: String { "(\(row),\(col))" }
}

/// Tahtadaki bir karakter. `id`, karakter tahtada kaldığı sürece aynı kalır (animasyon takibi için).
/// Birleşmede iki karakter yok olur, yeni kimlikli bir karakter doğar.
public struct Tile: Hashable, Codable, Sendable {
    public let id: Int
    public let level: Int

    public init(id: Int, level: Int) {
        self.id = id
        self.level = level
    }
}

public enum Direction: String, CaseIterable, Codable, Sendable {
    case up, down, left, right
}

/// Kare oyun tahtası. Hücreler satır satır saklanır.
public struct Board: Hashable, Codable, Sendable {
    public let size: Int
    private var cells: [Tile?]

    public init(size: Int) {
        self.size = size
        self.cells = Array(repeating: nil, count: size * size)
    }

    public subscript(position: Position) -> Tile? {
        get { cells[index(of: position)] }
        set { cells[index(of: position)] = newValue }
    }

    public var positions: [Position] {
        (0..<size).flatMap { r in (0..<size).map { c in Position(row: r, col: c) } }
    }

    public var emptyPositions: [Position] {
        positions.filter { self[$0] == nil }
    }

    public var tiles: [Tile] {
        cells.compactMap { $0 }
    }

    public var isFull: Bool {
        !cells.contains { $0 == nil }
    }

    /// Tahtadaki en yüksek seviye. Boş tahtada 0.
    public var maxLevel: Int {
        tiles.map(\.level).max() ?? 0
    }

    public func position(ofTileID id: Int) -> Position? {
        positions.first { self[$0]?.id == id }
    }

    /// Verilen yöne kaydırmada hücrelerin işlenme sırası: her dizi bir satır ya da sütundur
    /// ve karakterlerin yığılacağı kenardan başlar.
    func lines(for direction: Direction) -> [[Position]] {
        let forward = Array(0..<size)
        let backward = Array(forward.reversed())
        switch direction {
        case .left: return forward.map { r in forward.map { Position(row: r, col: $0) } }
        case .right: return forward.map { r in backward.map { Position(row: r, col: $0) } }
        case .up: return forward.map { c in forward.map { Position(row: $0, col: c) } }
        case .down: return forward.map { c in backward.map { Position(row: $0, col: c) } }
        }
    }

    private func index(of position: Position) -> Int {
        precondition((0..<size).contains(position.row) && (0..<size).contains(position.col), "Tahta dışı konum: \(position)")
        return position.row * size + position.col
    }
}
