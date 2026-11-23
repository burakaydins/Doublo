import Foundation
@testable import GameCore

/// Uygulamanın gerçek yapılandırma dosyası. Testler sabit sayı yerine bunu kullanır.
let configURL = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()      // GameCoreTests
    .deletingLastPathComponent()      // Tests
    .deletingLastPathComponent()      // GameCore
    .deletingLastPathComponent()      // Packages
    .deletingLastPathComponent()      // repo kökü
    .appendingPathComponent("Doublo/Resources/GameConfig.json")

let rules: Rules = {
    do { return try Rules(gameConfigJSON: Data(contentsOf: configURL)) } catch { fatalError("GameConfig.json okunamadı: \(error)") }
}()

extension Board {
    /// Seviyelerden tahta kurar. 0 = boş hücre. Kimlikler 1'den başlayarak sırayla verilir.
    static func make(_ rows: [[Int]]) -> Board {
        var board = Board(size: rows.count)
        var id = 1
        for (r, row) in rows.enumerated() {
            for (c, level) in row.enumerated() where level > 0 {
                board[Position(row: r, col: c)] = Tile(id: id, level: level)
                id += 1
            }
        }
        return board
    }

    /// Tahtanın seviye görünümü. 0 = boş.
    var levels: [[Int]] {
        (0..<size).map { r in (0..<size).map { c in self[Position(row: r, col: c)]?.level ?? 0 } }
    }
}

/// Tek satırı verilen yöne kaydırıp sonucu döndürür.
func slideRow(_ row: [Int], _ direction: Direction = .left) -> (levels: [Int], outcome: MoveOutcome?) {
    var rows = Array(repeating: Array(repeating: 0, count: row.count), count: row.count)
    rows[0] = row
    let board = Board.make(rows)
    var nextID = 1000
    let outcome = Mover.slide(board, direction, maxLevel: rules.maxLevel, nextTileID: &nextID)
    return ((outcome?.board ?? board).levels[0], outcome)
}
