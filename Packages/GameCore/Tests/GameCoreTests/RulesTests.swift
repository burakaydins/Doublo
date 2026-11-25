import Foundation
import Testing
@testable import GameCore

@Suite("Yapılandırma")
struct RulesTests {
    @Test func gercekDosyaOkunur() {
        #expect(rules.boardSize == 4)
        #expect(rules.startTiles == 2)
        #expect(rules.maxLevel == 11)
        #expect(rules.level2SpawnChance == 0.1)
        #expect(rules.secondChanceRemoveCount == 3)
    }

    @Test func gecersizYapilandirmaReddedilir() {
        let bad = #"{"board":{"size":4,"startTiles":2},"spawn":{"level2Chance":0.1},"levels":{"max":11},"#
            + #""stars":{"thresholds":[9,7,11],"unlockNextWorldAt":1},"rewards":{"secondChanceRemovesSmallest":3}}"#
        #expect(throws: RulesError.self) { try Rules(gameConfigJSON: Data(bad.utf8)) }
    }

    @Test func gecersizKilitEsigiReddedilir() {
        let bad = #"{"board":{"size":4,"startTiles":2},"spawn":{"level2Chance":0.1},"levels":{"max":11},"#
            + #""stars":{"thresholds":[7,9,11],"unlockNextWorldAt":0},"rewards":{"secondChanceRemovesSmallest":3}}"#
        #expect(throws: RulesError.invalid("stars.unlockNextWorldAt")) { try Rules(gameConfigJSON: Data(bad.utf8)) }
    }
}
