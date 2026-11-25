import Foundation
import Testing
@testable import GameCore

let engagement: EngagementRules = {
    do {
        return try EngagementRules(gameConfigJSON: Data(contentsOf: configURL))
    } catch {
        fatalError("GameConfig.json okunamadı: \(error)")
    }
}()

@Suite("Envanter")
struct InventoryTests {
    @Test func baslangicHaklariYapilandirmadanGelir() {
        let inventory = Inventory(rules: engagement)
        #expect(inventory.undos == engagement.startUndos)
        #expect(inventory.secondChances == engagement.startSecondChances)
    }

    @Test func odulEklenirHarcanir() {
        var inventory = Inventory(undos: 0, secondChances: 0)
        inventory.add(Reward(undos: 2, secondChances: 1))
        #expect(inventory.undos == 2 && inventory.secondChances == 1)
        let spent = inventory.spendUndo()
        #expect(spent)
        #expect(inventory.undos == 1)
    }

    @Test func hakYoksaHarcanmaz() {
        var inventory = Inventory(undos: 0, secondChances: 0)
        let undo = inventory.spendUndo()
        let chance = inventory.spendSecondChance()
        #expect(!undo && !chance)
        #expect(inventory.undos == 0 && inventory.secondChances == 0)
    }
}

@Suite("Günlük görevler")
struct DailyTaskTests {
    let worlds = ["fruit", "animal"]

    @Test func herGunAyniGorevlerGelir() {
        let first = DailyTaskBoard.generate(day: 20_000, unlockedWorlds: worlds, maxLevel: rules.maxLevel, rules: engagement)
        let second = DailyTaskBoard.generate(day: 20_000, unlockedWorlds: worlds, maxLevel: rules.maxLevel, rules: engagement)
        #expect(first == second)
        #expect(first.tasks.count == engagement.tasksPerDay)
    }

    @Test func gorevlerSadeceAcikDunyalardan() {
        for day in 20_000..<20_060 {
            let board = DailyTaskBoard.generate(day: day, unlockedWorlds: ["fruit"], maxLevel: rules.maxLevel, rules: engagement)
            for task in board.tasks {
                if case .create(let world, _, _) = task.goal { #expect(world == "fruit") }
            }
        }
    }

    @Test func gunlerArasindaGorevlerDegisir() {
        let days = (20_000..<20_010).map {
            DailyTaskBoard.generate(day: $0, unlockedWorlds: worlds, maxLevel: rules.maxLevel, rules: engagement).tasks.map(\.goal)
        }
        #expect(Set(days.map { "\($0)" }).count > 1)
    }

    @Test func olusturmaGoreviIlerlerVeOdulVerir() {
        // İkinci görev bitmez: bonus devreye girmesin, sadece görevin ödülü ölçülsün.
        var board = DailyTaskBoard(day: 1, tasks: [
            DailyTask(goal: .create(world: "fruit", level: 3, count: 2), reward: Reward(undos: 1, secondChances: 0)),
            DailyTask(goal: .score(points: 1_000_000), reward: Reward(undos: 5, secondChances: 0))
        ])
        var r = board.record(world: "fruit", createdLevels: [3], score: 10, scoreGained: 10, rules: engagement)
        #expect(r.completed.isEmpty)
        r = board.record(world: "animal", createdLevels: [3], score: 10, scoreGained: 10, rules: engagement)
        #expect(r.completed.isEmpty) // başka dünya sayılmaz
        r = board.record(world: "fruit", createdLevels: [3, 2], score: 20, scoreGained: 20, rules: engagement)
        #expect(r.completed.count == 1)
        #expect(r.reward == Reward(undos: 1, secondChances: 0))
        let again = board.record(world: "fruit", createdLevels: [3], score: 30, scoreGained: 30, rules: engagement)
        #expect(again.completed.isEmpty) // bitmiş görev ikinci kez ödül vermez
    }

    @Test func skorVeSeviyeGorevleri() {
        var board = DailyTaskBoard(day: 1, tasks: [
            DailyTask(goal: .score(points: 1000), reward: Reward(undos: 1, secondChances: 0)),
            DailyTask(goal: .reachLevel(level: 8), reward: Reward(undos: 0, secondChances: 1))
        ])
        let first = board.record(world: "sea", createdLevels: [], score: 999, scoreGained: 999, rules: engagement)
        #expect(first.completed.isEmpty)
        let second = board.record(world: "sea", createdLevels: [8], score: 1000, scoreGained: 1000, rules: engagement)
        #expect(second.completed.count == 2)
    }

    @Test func esikZatenAsilmisOyunSkorGoreviniBitirmez() {
        var board = DailyTaskBoard(day: 1, tasks: [
            DailyTask(goal: .score(points: 2000), reward: Reward(undos: 1)),
            DailyTask(goal: .score(points: 1_000_000), reward: Reward(undos: 1))
        ])
        let old = board.record(world: "fruit", createdLevels: [], score: 3000, scoreGained: 16, rules: engagement)
        #expect(old.completed.isEmpty)
        var fresh = DailyTaskBoard(day: 1, tasks: board.tasks)
        let crossed = fresh.record(world: "fruit", createdLevels: [], score: 2010, scoreGained: 32, rules: engagement)
        #expect(crossed.completed.count == 1)
    }

    @Test func tahtadaBuyukKarakterOlmasiSeviyeGoreviniBitirmez() {
        // Görev o gün bir birleştirmeyle o seviyeye ulaşınca biter; eski oyundan kalan büyük karakter saymaz.
        var board = DailyTaskBoard(day: 1, tasks: [
            DailyTask(goal: .reachLevel(level: 7), reward: Reward(undos: 1)),
            DailyTask(goal: .score(points: 1_000_000), reward: Reward(undos: 1))
        ])
        let small = board.record(world: "animal", createdLevels: [2], score: 600, scoreGained: 600, rules: engagement)
        #expect(small.completed.isEmpty)
        let big = board.record(world: "animal", createdLevels: [9], score: 900, scoreGained: 900, rules: engagement)
        #expect(big.completed.count == 1)
    }

    @Test func ucuBitinceBonus() {
        let task = DailyTask(goal: .score(points: 10), reward: Reward(undos: 1, secondChances: 0))
        var board = DailyTaskBoard(day: 1, tasks: Array(repeating: task, count: 3))
        let result = board.record(world: "fruit", createdLevels: [], score: 10, scoreGained: 10, rules: engagement)
        #expect(result.bonusEarned)
        #expect(result.reward == Reward(undos: 3, secondChances: 0) + engagement.bonusReward)
        let after = board.record(world: "fruit", createdLevels: [], score: 50, scoreGained: 50, rules: engagement)
        #expect(!after.bonusEarned)
    }

    @Test func yuksekSeviyeDahaAzKezIstenir() {
        var maxCountByLevel: [Int: Int] = [:]
        for day in 20_000..<20_400 {
            let board = DailyTaskBoard.generate(day: day, unlockedWorlds: worlds, maxLevel: rules.maxLevel, rules: engagement)
            for task in board.tasks {
                if case .create(_, let level, let count) = task.goal {
                    maxCountByLevel[level] = max(maxCountByLevel[level] ?? 0, count)
                }
            }
        }
        let levels = maxCountByLevel.keys.sorted()
        #expect(levels.count >= 2)
        for (lower, higher) in zip(levels, levels.dropFirst()) {
            #expect(maxCountByLevel[lower]! >= maxCountByLevel[higher]!)
        }
        #expect(maxCountByLevel[engagement.createLevelRange.upperBound] ?? 1 <= 2)
    }

    @Test func seviyeHedefiOyunSinirindaKalir() {
        for day in 20_000..<20_100 {
            let board = DailyTaskBoard.generate(day: day, unlockedWorlds: worlds, maxLevel: rules.maxLevel, rules: engagement)
            for task in board.tasks {
                switch task.goal {
                case .create(_, let level, _), .reachLevel(let level): #expect((2...rules.maxLevel).contains(level))
                case .score: break
                }
            }
        }
    }
}

@Suite("Günlük giriş hediyesi")
struct LoginGiftTests {
    @Test func ilkGunAlinir() {
        var streak = LoginStreak()
        #expect(streak.canClaim(today: 100))
        let reward = streak.claim(today: 100, rules: engagement)
        #expect(reward == engagement.loginRewards[0])
        #expect(!streak.canClaim(today: 100))
    }

    @Test func artArdaGunlerdeOdulBuyur() {
        var streak = LoginStreak()
        var rewards: [Reward] = []
        for day in 100..<107 { rewards.append(streak.claim(today: day, rules: engagement)!) }
        #expect(rewards == engagement.loginRewards)
        // 8. gün döngü baştan başlar
        #expect(streak.claim(today: 107, rules: engagement) == engagement.loginRewards[0])
    }

    @Test func gunKacirilincaSeriBasaDoner() {
        var streak = LoginStreak()
        _ = streak.claim(today: 100, rules: engagement)
        _ = streak.claim(today: 101, rules: engagement)
        #expect(streak.nextDayIndex(today: 103) == 0)
        #expect(streak.claim(today: 103, rules: engagement) == engagement.loginRewards[0])
    }

    @Test func ayniGunIkinciKezAlinmaz() {
        var streak = LoginStreak()
        _ = streak.claim(today: 100, rules: engagement)
        #expect(streak.claim(today: 100, rules: engagement) == nil)
    }
}

@Suite("Koleksiyon")
struct CollectionTests {
    @Test func yeniKarakterBirKezBildirilir() {
        var collection = CharacterCollection()
        let first = collection.discover(world: "fruit", levels: [1, 2])
        #expect(first == [2, 1] || first == [1, 2])
        let again = collection.discover(world: "fruit", levels: [2, 3])
        #expect(again == [3])
        #expect(collection.count == 3)
        #expect(collection.isDiscovered(world: "fruit", level: 2))
        #expect(!collection.isDiscovered(world: "animal", level: 2))
    }

    @Test func eskiOyunlardanDoldurulur() {
        let game = GameState(board: .make([[1, 2, 0, 0], [7, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]), seed: 1)
        let collection = CharacterCollection.seeded(from: ["fruit": game])
        // En yüksek seviyeye kadar her seviye yol boyunca oluşmuş sayılır.
        #expect(collection.count == 7)
    }

    @Test func kaydedilipGeriOkunur() throws {
        var collection = CharacterCollection()
        _ = collection.discover(world: "sea", levels: [4])
        let data = try JSONEncoder().encode(collection)
        #expect(try JSONDecoder().decode(CharacterCollection.self, from: data) == collection)
    }
}
