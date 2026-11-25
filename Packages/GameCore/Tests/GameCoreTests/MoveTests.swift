import Testing
@testable import GameCore

@Suite("Kaydırma ve birleşme")
struct MoveTests {
    // Belge 12.3'teki zorunlu durumlar
    @Test func dortAyniSolaIkiCiftOlur() {
        #expect(slideRow([1, 1, 1, 1]).levels == [2, 2, 0, 0])
    }

    @Test func birleşenKarakterAyniHamledeTekrarBirlesmez() {
        #expect(slideRow([2, 1, 1, 0]).levels == [2, 2, 0, 0])
        #expect(slideRow([1, 1, 2, 0]).levels == [2, 2, 0, 0])
    }

    @Test func sonSeviyeBirlesmez() {
        let max = rules.maxLevel
        let result = slideRow([max, max, 0, 0])
        #expect(result.levels == [max, max, 0, 0])
        #expect(result.outcome == nil)
    }

    @Test func hareketYoksaSonucYok() {
        #expect(slideRow([1, 2, 3, 4]).outcome == nil)
        #expect(slideRow([0, 0, 0, 0]).outcome == nil)
    }

    // Diğer durumlar
    @Test func boslukAtlanarakBirlesir() {
        #expect(slideRow([1, 0, 0, 1]).levels == [2, 0, 0, 0])
        #expect(slideRow([0, 3, 0, 3]).levels == [4, 0, 0, 0])
    }

    @Test func ucAyniOndekiIkiBirlesir() {
        #expect(slideRow([1, 1, 1, 0]).levels == [2, 1, 0, 0])
        #expect(slideRow([1, 1, 1, 0], .right).levels == [0, 0, 1, 2])
    }

    @Test func sagaKaydirma() {
        #expect(slideRow([1, 1, 1, 1], .right).levels == [0, 0, 2, 2])
        #expect(slideRow([2, 1, 1, 0], .right).levels == [0, 0, 2, 2])
    }

    @Test func yukariVeAsagiSutunlarlaCalisir() {
        let board = Board.make([
            [1, 0, 0, 2],
            [1, 0, 0, 0],
            [0, 0, 3, 2],
            [1, 0, 3, 0]
        ])
        var id = 100
        let up = Mover.slide(board, .up, maxLevel: rules.maxLevel, nextTileID: &id)
        #expect(up?.board.levels == [
            [2, 0, 4, 3],
            [1, 0, 0, 0],
            [0, 0, 0, 0],
            [0, 0, 0, 0]
        ])
        let down = Mover.slide(board, .down, maxLevel: rules.maxLevel, nextTileID: &id)
        #expect(down?.board.levels == [
            [0, 0, 0, 0],
            [0, 0, 0, 0],
            [1, 0, 0, 0],
            [2, 0, 4, 3]
        ])
    }

    @Test func puanOlusanSeviyeninKarsiligi() {
        // 1+1 → 2 (4 puan), 3+3 → 4 (16 puan)
        #expect(slideRow([1, 1, 0, 0]).outcome?.scoreGained == 4)
        #expect(slideRow([3, 3, 1, 1]).outcome?.scoreGained == 16 + 4)
        #expect(Scoring.points(forCreatedLevel: 11) == 2048)
    }

    @Test func birlesmeKayitlariAnimasyonIcinDogru() throws {
        let (_, outcome) = slideRow([1, 1, 0, 2])
        let moved = try #require(outcome)
        #expect(moved.merges.count == 1)
        let merge = moved.merges[0]
        #expect(merge.sourceIDs == [1, 2])
        #expect(merge.result.level == 2)
        #expect(merge.result.id == 1000)
        #expect(merge.position == Position(row: 0, col: 0))
        // Seviye 2 karakteri (id 3) 3. sütundan 2. sütuna kaydı
        #expect(moved.moves.contains(TileMove(tileID: 3, from: Position(row: 0, col: 3), to: Position(row: 0, col: 1))))
        #expect(moved.highestCreatedLevel == 2)
    }
}
