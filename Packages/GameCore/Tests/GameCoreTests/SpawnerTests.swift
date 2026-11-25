import Testing
@testable import GameCore

@Suite("Yeni karakter üretimi")
struct SpawnerTests {
    @Test func ayniTohumAyniSira() {
        var first = SeededRandom(seed: 42)
        var second = SeededRandom(seed: 42)
        let seqA = (0..<20).map { _ in first.next() }
        let seqB = (0..<20).map { _ in second.next() }
        #expect(seqA == seqB)
        var c = SeededRandom(seed: 43)
        #expect((0..<20).map { _ in c.next() } != seqA)
    }

    @Test func sadeceBosHucreyeKoyar() throws {
        let board = Board.make([
            [1, 1, 1, 1],
            [1, 1, 1, 1],
            [1, 1, 0, 1],
            [1, 1, 1, 1]
        ])
        var rng = SeededRandom(seed: 7)
        var id = 100
        let spawnOpt = Spawner.spawn(on: board, rules: rules, rng: &rng, nextTileID: &id)
        let spawn = try #require(spawnOpt)
        #expect(spawn.position == Position(row: 2, col: 2))
        #expect(spawn.tile.id == 100)
        #expect(id == 101)
    }

    @Test func doluTahtayaKoymaz() {
        let board = Board.make(Array(repeating: [1, 2, 1, 2], count: 4))
        var rng = SeededRandom(seed: 1)
        var id = 1
        let spawn = Spawner.spawn(on: board, rules: rules, rng: &rng, nextTileID: &id)
        #expect(spawn == nil)
    }

    @Test func seviyeOraniYapilandirmayaUyar() {
        var rng = SeededRandom(seed: 2026)
        var id = 1
        let empty = Board(size: rules.boardSize)
        let trials = 20_000
        var level2 = 0
        for _ in 0..<trials {
            let spawn = Spawner.spawn(on: empty, rules: rules, rng: &rng, nextTileID: &id)!
            #expect(spawn.tile.level == 1 || spawn.tile.level == 2)
            if spawn.tile.level == 2 { level2 += 1 }
        }
        let ratio = Double(level2) / Double(trials)
        #expect(abs(ratio - rules.level2SpawnChance) < 0.01)
    }

    @Test func hucreSecimiDengeli() {
        var rng = SeededRandom(seed: 9)
        var id = 1
        let empty = Board(size: rules.boardSize)
        var counts = [Position: Int]()
        let trials = 16_000
        for _ in 0..<trials {
            counts[Spawner.spawn(on: empty, rules: rules, rng: &rng, nextTileID: &id)!.position, default: 0] += 1
        }
        let cells = rules.boardSize * rules.boardSize
        #expect(counts.count == cells)
        let expected = Double(trials) / Double(cells)
        #expect(counts.values.allSatisfy { abs(Double($0) - expected) < expected * 0.15 })
    }
}
