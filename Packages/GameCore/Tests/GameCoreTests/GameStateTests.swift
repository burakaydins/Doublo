import Foundation
import Testing
@testable import GameCore

@Suite("Oyun durumu")
struct GameStateTests {
    func tileCount(_ game: GameState) -> Int { game.board.tiles.count }

    @Test func yeniOyunIkiKarakterleBaslar() {
        let game = GameState.new(seed: 1, rules: rules)
        #expect(tileCount(game) == rules.startTiles)
        #expect(game.score == 0)
        #expect(!game.canUndo)
    }

    @Test func ayniTohumAyniOyun() {
        var first = GameState.new(seed: 99, rules: rules)
        var second = GameState.new(seed: 99, rules: rules)
        for direction in [Direction.left, .up, .right, .down, .left, .up, .left, .down] {
            _ = first.move(direction, rules: rules)
            _ = second.move(direction, rules: rules)
        }
        #expect(first == second)
    }

    @Test func hareketsizKaydirmadaKarakterGelmez() {
        var game = GameState(board: Board.make([
            [1, 2, 0, 0],
            [3, 4, 0, 0],
            [0, 0, 0, 0],
            [0, 0, 0, 0]
        ]), seed: 5)
        let before = game
        let left = game.move(.left, rules: rules)
        let up = game.move(.up, rules: rules)
        #expect(left == nil)
        #expect(up == nil)
        #expect(game == before)
    }

    @Test func gecerliHamledeTekKarakterGelir() throws {
        var game = GameState(board: Board.make([
            [1, 1, 0, 0],
            [0, 0, 0, 0],
            [0, 0, 0, 0],
            [0, 0, 0, 0]
        ]), seed: 5)
        let resultOpt = game.move(.left, rules: rules)
        let result = try #require(resultOpt)
        #expect(result.spawned != nil)
        #expect(tileCount(game) == 2)
        #expect(game.score == 4)
        #expect(game.moveCount == 1)
    }

    @Test func geriAlSonHamleyiGeriGetirir() {
        var game = GameState.new(seed: 3, rules: rules)
        var dirs: [Direction] = [.left, .right, .up, .down]
        var before = game
        while true {
            before = game
            if game.move(dirs.removeFirst(), rules: rules) != nil { break }
        }
        #expect(game.canUndo)
        let undone = game.undo()
        #expect(undone)
        #expect(game.board == before.board)
        #expect(game.score == before.score)
        #expect(game.rng == before.rng)
        // İkinci kez geri alınamaz
        #expect(!game.canUndo)
        let undoneAgain = game.undo()
        #expect(!undoneAgain)
    }

    @Test func geriAlinsaBileYildizKalir() throws {
        // İlk yıldız eşiğinin bir altındaki iki karakter birleşince eşik seviyesi oluşur.
        let first = rules.starThresholds[0]
        let below = first - 1
        var game = GameState(board: Board.make([
            [below, below, 0, 0],
            [0, 0, 0, 0],
            [0, 0, 0, 0],
            [0, 0, 0, 0]
        ]), seed: 11)
        let resultOpt = game.move(.left, rules: rules)
        let result = try #require(resultOpt)
        #expect(result.newStars == 1)
        #expect(game.maxLevelReached == first)
        let undone = game.undo()
        #expect(undone)
        #expect(game.board.maxLevel == below)
        #expect(game.maxLevelReached == first)
        #expect(game.stars(rules: rules) == 1)
    }

    @Test func sonSeviyeIlkKezOlusunca() throws {
        let top = rules.maxLevel
        var game = GameState(board: Board.make([
            [top - 1, top - 1, 0, 0],
            [0, 0, 0, 0],
            [0, 0, 0, 0],
            [0, 0, 0, 0]
        ]), seed: 11)
        let resultOpt = game.move(.left, rules: rules)
        let result = try #require(resultOpt)
        #expect(result.reachedMaxLevel)
        // Oyun devam edebilir
        #expect(!game.isOver(rules: rules))
    }

    @Test func oyunSonuKontrolu() {
        let full = GameState(board: Board.make([
            [1, 2, 1, 2],
            [2, 1, 2, 1],
            [1, 2, 1, 2],
            [2, 1, 2, 1]
        ]), seed: 1)
        #expect(full.isOver(rules: rules))

        let fullButMergeable = GameState(board: Board.make([
            [1, 2, 1, 2],
            [2, 1, 2, 1],
            [1, 2, 1, 2],
            [2, 1, 2, 2]
        ]), seed: 1)
        #expect(!fullButMergeable.isOver(rules: rules))

        let top = rules.maxLevel
        let fullWithMaxPair = GameState(board: Board.make([
            [top, top, 1, 2],
            [2, 1, 2, 1],
            [1, 2, 1, 2],
            [2, 1, 2, 1]
        ]), seed: 1)
        #expect(fullWithMaxPair.isOver(rules: rules))

        #expect(!GameState.new(seed: 1, rules: rules).isOver(rules: rules))
    }

    @Test func ikinciSansEnKucukleriSiler() throws {
        let board = Board.make([
            [1, 2, 1, 2],
            [2, 1, 2, 1],
            [3, 4, 3, 4],
            [4, 3, 4, 3]
        ])
        var game = GameState(board: board, seed: 21)
        #expect(game.isOver(rules: rules))
        let removedOpt = game.useSecondChance(rules: rules)
        let removed = try #require(removedOpt)
        #expect(removed.count == rules.secondChanceRemoveCount)
        #expect(removed.allSatisfy { $0.level == 1 })
        #expect(game.board.tiles.count == 16 - rules.secondChanceRemoveCount)
        #expect(!game.isOver(rules: rules))
        #expect(game.secondChanceUsed)
        #expect(!game.canUndo)

        // Aynı tohum aynı karakterleri siler
        var again = GameState(board: board, seed: 21)
        let removedAgain = again.useSecondChance(rules: rules)
        #expect(removedAgain?.map(\.id) == removed.map(\.id))
    }

    @Test func ikinciSansSeviyeSirasiyla() throws {
        // Sadece bir tane seviye 1 var: o ve iki tane seviye 2 silinir
        var game = GameState(board: Board.make([
            [1, 2, 3, 4],
            [3, 4, 2, 3],
            [4, 3, 4, 5],
            [5, 4, 5, 4]
        ]), seed: 4)
        let removedOpt = game.useSecondChance(rules: rules)
        let removed = try #require(removedOpt)
        #expect(removed.map(\.level).sorted() == [1, 2, 2])
    }

    @Test func ikinciSansSadeceOyunSonundaVeBirKez() {
        var playing = GameState.new(seed: 1, rules: rules)
        let early = playing.useSecondChance(rules: rules)
        #expect(early == nil)

        var game = GameState(board: Board.make([
            [1, 2, 1, 2],
            [2, 1, 2, 1],
            [1, 2, 1, 2],
            [2, 1, 2, 1]
        ]), seed: 1)
        let first = game.useSecondChance(rules: rules)
        #expect(first != nil)
        game = GameState(board: Board.make([
            [1, 2, 1, 2],
            [2, 1, 2, 1],
            [1, 2, 1, 2],
            [2, 1, 2, 1]
        ]), seed: 1, secondChanceUsed: true)
        let second = game.useSecondChance(rules: rules)
        #expect(second == nil)
    }

    @Test func kaydedipGeriYukleyinceAyniDevamEder() throws {
        var game = GameState.new(seed: 77, rules: rules)
        for direction in [Direction.left, .up, .right, .down, .left] { _ = game.move(direction, rules: rules) }

        let data = try JSONEncoder().encode(game)
        var restored = try JSONDecoder().decode(GameState.self, from: data)
        #expect(restored == game)

        for direction in [Direction.up, .left, .down, .right, .up, .left] {
            _ = game.move(direction, rules: rules)
            _ = restored.move(direction, rules: rules)
        }
        #expect(restored == game)
    }

    @Test func uzunRastgeleOyunKurallariBozmaz() {
        // Rastgele bir oyunu sonuna kadar oynar, her adımda değişmezleri kontrol eder.
        var game = GameState.new(seed: 2048, rules: rules)
        var picker = SeededRandom(seed: 1)
        let dirs: [Direction] = [.left, .right, .up, .down]
        var steps = 0
        while !game.isOver(rules: rules) && steps < 5_000 {
            let scoreBefore = game.score
            let countBefore = game.board.tiles.count
            if let r = game.move(dirs[picker.nextInt(upperBound: 4)], rules: rules) {
                #expect(game.score == scoreBefore + r.outcome.scoreGained)
                #expect(game.board.tiles.count == countBefore - r.outcome.merges.count + 1)
                #expect(game.board.tiles.allSatisfy { (1...rules.maxLevel).contains($0.level) })
                #expect(Set(game.board.tiles.map(\.id)).count == game.board.tiles.count)
            }
            steps += 1
        }
        #expect(game.isOver(rules: rules))
    }
}
