/// Tohumlu rastgele sayı üreteci (SplitMix64). Aynı tohum her platformda ve her Swift sürümünde
/// aynı sırayı verir; testler, kayıt/geri yükleme ve ileride "günün tahtası" buna dayanır.
public struct SeededRandom: RandomNumberGenerator, Hashable, Codable, Sendable {
    public private(set) var state: UInt64

    public init(seed: UInt64) {
        state = seed
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// 0..<upperBound aralığında tam sayı (sapmasız, reddetme yöntemiyle).
    public mutating func nextInt(upperBound: Int) -> Int {
        precondition(upperBound > 0)
        let bound = UInt64(upperBound)
        let limit = UInt64.max - UInt64.max % bound
        while true {
            let value = next()
            if value < limit { return Int(value % bound) }
        }
    }

    /// [0, 1) aralığında ondalık sayı.
    public mutating func nextUnitDouble() -> Double {
        Double(next() >> 11) * 0x1.0p-53
    }
}

public struct Spawn: Hashable, Codable, Sendable {
    public let tile: Tile
    public let position: Position
}

public enum Spawner {
    /// Rastgele boş bir hücreye seviye 1 (ya da `level2SpawnChance` ihtimalle seviye 2) karakter koyar.
    /// Boş hücre yoksa `nil`.
    public static func spawn(on board: Board, rules: Rules, rng: inout SeededRandom, nextTileID: inout Int) -> Spawn? {
        let empty = board.emptyPositions
        guard !empty.isEmpty else { return nil }
        let position = empty[rng.nextInt(upperBound: empty.count)]
        let level = rng.nextUnitDouble() < rules.level2SpawnChance ? 2 : 1
        let tile = Tile(id: nextTileID, level: level)
        nextTileID += 1
        return Spawn(tile: tile, position: position)
    }
}
