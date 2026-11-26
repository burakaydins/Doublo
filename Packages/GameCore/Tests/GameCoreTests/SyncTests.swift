import Foundation
import Testing
@testable import GameCore

struct SyncSnapshotTests {
    private let order = ["a", "b", "c"]

    private func snapshot(
        progress: PlayerProgress = PlayerProgress(), stats: PlayerStats = PlayerStats(),
        collection: CharacterCollection = CharacterCollection(), streak: LoginStreak = LoginStreak(),
        inventory: Inventory = Inventory(undos: 0, secondChances: 0), at time: Double = 0
    ) -> SyncSnapshot {
        SyncSnapshot(progress: progress, stats: stats, collection: collection, loginStreak: streak,
                     inventory: inventory, inventoryUpdatedAt: time)
    }

    @Test func yildizVeSkorBuyukOlanAlinir() {
        var mine = PlayerProgress()
        _ = mine.record(stars: 2, score: 500, in: "a", worldOrder: order, rules: rules)
        var theirs = PlayerProgress()
        _ = theirs.record(stars: 1, score: 900, in: "a", worldOrder: order, rules: rules)
        _ = theirs.record(stars: 1, score: 100, in: "b", worldOrder: order, rules: rules)
        let merged = mine.merged(with: theirs)
        #expect(merged.stars(in: "a") == 2)
        #expect(merged.bestScore(in: "a") == 900)
        #expect(merged.stars(in: "b") == 1)
        #expect(merged == theirs.merged(with: mine))
    }

    @Test func altinTahtaKaybolmaz() throws {
        var full = PlayerProgress()
        for id in order {
            _ = full.record(stars: rules.starThresholds.count, score: 1, in: id, worldOrder: order, rules: rules)
        }
        #expect(full.goldenBoardEarned)
        #expect(PlayerProgress().merged(with: full).goldenBoardEarned)
        #expect(full.merged(with: PlayerProgress()).goldenBoardEarned)
    }

    @Test func sayaclarBuyukOlanAlinir() {
        var mine = PlayerStats()
        mine.record(createdLevels: [2, 3, 4], maxLevel: rules.maxLevel, completedTasks: 0)
        var theirs = PlayerStats()
        theirs.record(createdLevels: [rules.maxLevel], maxLevel: rules.maxLevel, completedTasks: 2)
        theirs.recordPowerUp()
        let merged = mine.merged(with: theirs)
        #expect(merged.merges == 3)
        #expect(merged.crowns == 1)
        #expect(merged.dailyTasksCompleted == 2)
        #expect(merged.powerUpsUsed == 1)
    }

    @Test func albumBirlesir() {
        var mine = CharacterCollection()
        _ = mine.discover(world: "a", levels: [1, 2])
        var theirs = CharacterCollection()
        _ = theirs.discover(world: "a", levels: [3])
        _ = theirs.discover(world: "b", levels: [1])
        let merged = mine.merged(with: theirs)
        #expect(merged.count == 4)
        #expect(merged.isDiscovered(world: "a", level: 3))
        #expect(merged.isDiscovered(world: "b", level: 1))
    }

    @Test func envanterdeSonGuncellenenAlinir() {
        let old = snapshot(inventory: Inventory(undos: 9, secondChances: 9), at: 100)
        let new = snapshot(inventory: Inventory(undos: 1, secondChances: 0), at: 200)
        #expect(old.merged(with: new).inventory == Inventory(undos: 1, secondChances: 0))
        #expect(new.merged(with: old).inventory == Inventory(undos: 1, secondChances: 0))
        #expect(old.merged(with: new).inventoryUpdatedAt == 200)
    }

    @Test func girisHediyesiSonAlinanGecerli() {
        var early = LoginStreak()
        _ = early.claim(today: 10, rules: engagement)
        var late = LoginStreak()
        _ = late.claim(today: 12, rules: engagement)
        #expect(early.merged(with: late) == late)
        #expect(late.merged(with: early) == late)
        #expect(!early.merged(with: late).canClaim(today: 12))
    }

    @Test func kayitJsonGidipGelir() throws {
        var progress = PlayerProgress()
        _ = progress.record(stars: 1, score: 50, in: "a", worldOrder: order, rules: rules)
        let original = snapshot(progress: progress, inventory: Inventory(undos: 2, secondChances: 1), at: 5)
        let data = try JSONEncoder().encode(original)
        #expect(try JSONDecoder().decode(SyncSnapshot.self, from: data) == original)
    }
}

struct PlayerProfileTests {
    @Test func takmaAdKirpilirVeSinirlanir() {
        var profile = PlayerProfile()
        profile.setNickname("  Uzun Bir Oyuncu Adı Burada  ", maxLength: 16, at: 5)
        #expect(profile.nickname == "Uzun Bir Oyuncu")
        #expect(profile.updatedAt == 5)
    }

    @Test func sonDegisenProfilGecerli() {
        var old = PlayerProfile()
        old.setNickname("Ali", maxLength: 16, at: 10)
        var new = PlayerProfile()
        new.setAvatar(world: "sea", level: 4, at: 20)
        #expect(old.merged(with: new) == new)
        #expect(new.merged(with: old) == new)
    }

    @Test func eskiBulutKaydiProfilsizOkunur() throws {
        let stats = PlayerStats()
        let snapshot = SyncSnapshot(progress: PlayerProgress(), stats: stats, collection: CharacterCollection(),
                                    loginStreak: LoginStreak(), inventory: Inventory(undos: 1, secondChances: 0),
                                    inventoryUpdatedAt: 3)
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(snapshot)) as? [String: Any] ?? [:]
        json["profile"] = nil
        let data = try JSONSerialization.data(withJSONObject: json)
        let decoded = try JSONDecoder().decode(SyncSnapshot.self, from: data)
        #expect(decoded.profile == PlayerProfile())
    }

    @Test func enUzunSeriBuyukOlanKalir() {
        var stats = PlayerStats()
        stats.recordLoginStreak(5)
        stats.recordLoginStreak(2)
        #expect(stats.longestLoginStreak == 5)
        var other = PlayerStats()
        other.recordLoginStreak(9)
        #expect(stats.merged(with: other).longestLoginStreak == 9)
    }
}
