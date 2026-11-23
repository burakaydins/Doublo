import Testing
@testable import GameCore

@Suite("Yıldızlar")
struct StarsTests {
    @Test func esiklereGoreYildiz() {
        let t = rules.starThresholds
        #expect(t == [7, 9, 11])
        #expect(Stars.count(forMaxLevel: 1, thresholds: t) == 0)
        #expect(Stars.count(forMaxLevel: 6, thresholds: t) == 0)
        #expect(Stars.count(forMaxLevel: 7, thresholds: t) == 1)
        #expect(Stars.count(forMaxLevel: 8, thresholds: t) == 1)
        #expect(Stars.count(forMaxLevel: 9, thresholds: t) == 2)
        #expect(Stars.count(forMaxLevel: 11, thresholds: t) == 3)
    }

    @Test func esiklerDegistirilebilir() {
        #expect(Stars.count(forMaxLevel: 6, thresholds: [5, 6, 8]) == 2)
    }
}
