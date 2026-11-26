import Testing
@testable import GameCore

@Suite("Yıldızlar")
struct StarsTests {
    @Test func esiklereGoreYildiz() {
        let t = rules.starThresholds
        // Eşikler yapılandırmadan gelir (artan sırada, son eşik en fazla son seviye).
        #expect(t.count == 3 && t == t.sorted() && t.last! <= rules.maxLevel)
        #expect(Stars.count(forMaxLevel: 1, thresholds: t) == 0)
        #expect(Stars.count(forMaxLevel: t[0] - 1, thresholds: t) == 0)
        #expect(Stars.count(forMaxLevel: t[0], thresholds: t) == 1)
        #expect(Stars.count(forMaxLevel: t[1] - 1, thresholds: t) == 1)
        #expect(Stars.count(forMaxLevel: t[1], thresholds: t) == 2)
        #expect(Stars.count(forMaxLevel: t[2], thresholds: t) == 3)
        #expect(Stars.count(forMaxLevel: rules.maxLevel, thresholds: t) == 3)
    }

    @Test func esiklerDegistirilebilir() {
        #expect(Stars.count(forMaxLevel: 6, thresholds: [5, 6, 8]) == 2)
    }
}
