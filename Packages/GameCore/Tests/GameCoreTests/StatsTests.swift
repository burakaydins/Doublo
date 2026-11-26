import Foundation
import Testing
@testable import GameCore

struct PlayerStatsTests {
    @Test func birlesmeTacVeGorevSayilir() {
        var stats = PlayerStats()
        stats.record(createdLevels: [2, 3], maxLevel: rules.maxLevel, completedTasks: 0)
        stats.record(createdLevels: [rules.maxLevel], maxLevel: rules.maxLevel, completedTasks: 2)
        #expect(stats.merges == 3)
        #expect(stats.crowns == 1)
        #expect(stats.dailyTasksCompleted == 2)
    }

    @Test func tacsizHamleTacSaymaz() {
        var stats = PlayerStats()
        stats.record(createdLevels: [rules.maxLevel - 1], maxLevel: rules.maxLevel, completedTasks: 0)
        #expect(stats.crowns == 0)
    }

    @Test func guclendiriciSayilir() {
        var stats = PlayerStats()
        stats.recordPowerUp()
        stats.recordPowerUp()
        #expect(stats.powerUpsUsed == 2)
    }

    @Test func eksikAlanlarSifirOkunur() throws {
        let stats = try JSONDecoder().decode(PlayerStats.self, from: Data(#"{"merges":5}"#.utf8))
        #expect(stats.merges == 5)
        #expect(stats.crowns == 0)
        #expect(stats.powerUpsUsed == 0)
    }
}

struct LoginStreakCountTests {
    @Test func seriDongudenBagimsizBuyur() throws {
        var streak = LoginStreak()
        for day in 100..<130 { _ = streak.claim(today: day, rules: engagement) }
        #expect(streak.streak == 30)
        #expect(streak.currentStreak(today: 129) == 30)
        #expect(streak.currentStreak(today: 130) == 30)
    }

    @Test func gunAtlanincaSeriBiter() {
        var streak = LoginStreak()
        _ = streak.claim(today: 100, rules: engagement)
        _ = streak.claim(today: 101, rules: engagement)
        #expect(streak.currentStreak(today: 103) == 0)
        _ = streak.claim(today: 103, rules: engagement)
        #expect(streak.streak == 1)
    }

    @Test func eskiKayittanSeriTahminEdilir() throws {
        let json = #"{"lastClaimDay":100,"lastIndex":3}"#
        let streak = try JSONDecoder().decode(LoginStreak.self, from: Data(json.utf8))
        #expect(streak.streak == 4)
        #expect(streak.lastIndex == 3)
    }

    @Test func kayitGidipGelir() throws {
        var streak = LoginStreak()
        _ = streak.claim(today: 100, rules: engagement)
        _ = streak.claim(today: 101, rules: engagement)
        let copy = try JSONDecoder().decode(LoginStreak.self, from: JSONEncoder().encode(streak))
        #expect(copy == streak)
    }
}
