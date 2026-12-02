import Foundation

// Ek modlar (belge 9): güçlendirici envanteri, günlük görevler, günlük giriş hediyesi, koleksiyon.
// Günler, uygulamanın yerel saatle hesapladığı "gün numarası" (Int) olarak gelir; GameCore takvim bilmez.

/// Ödül: güçlendirici hakları (belge 3.5).
public struct Reward: Hashable, Codable, Sendable {
    public var undos: Int
    public var secondChances: Int

    public init(undos: Int = 0, secondChances: Int = 0) {
        self.undos = undos
        self.secondChances = secondChances
    }

    public static func + (lhs: Reward, rhs: Reward) -> Reward {
        Reward(undos: lhs.undos + rhs.undos, secondChances: lhs.secondChances + rhs.secondChances)
    }

    public static func += (lhs: inout Reward, rhs: Reward) { lhs = lhs + rhs }

    public var isEmpty: Bool { undos == 0 && secondChances == 0 }
}

/// `GameConfig.json`'daki ek mod ayarları.
public struct EngagementRules: Sendable {
    public let startUndos: Int
    public let startSecondChances: Int
    public let tasksPerDay: Int
    public let createCountRange: ClosedRange<Int>
    public let createLevelRange: ClosedRange<Int>
    /// Oluşturma görevinde her seviye artışında istenen sayı bu oranda azalır (yüksek seviye zor).
    public let createDifficulty: Double
    public let scoreTargets: [Int]
    public let reachLevelOptions: [Int]
    public let taskRewards: [Reward]
    public let bonusReward: Reward
    public let loginRewards: [Reward]

    public init(gameConfigJSON data: Data) throws {
        let file = try JSONDecoder().decode(File.self, from: data)
        guard file.daily.createCountRange.count == 2, file.daily.createLevelRange.count == 2,
              let countMin = file.daily.createCountRange.min(), let countMax = file.daily.createCountRange.max(),
              let levelMin = file.daily.createLevelRange.min(), let levelMax = file.daily.createLevelRange.max(),
              !file.daily.scoreTargets.isEmpty, !file.daily.reachLevelOptions.isEmpty,
              !file.daily.taskRewards.isEmpty, !file.loginGift.rewards.isEmpty, file.daily.tasksPerDay >= 1 else {
            throw RulesError.invalid("daily/loginGift")
        }
        startUndos = file.inventory.startUndos
        startSecondChances = file.inventory.startSecondChances
        tasksPerDay = file.daily.tasksPerDay
        createCountRange = countMin...countMax
        createLevelRange = levelMin...levelMax
        createDifficulty = max(file.daily.createDifficulty, 1)
        scoreTargets = file.daily.scoreTargets
        reachLevelOptions = file.daily.reachLevelOptions
        taskRewards = file.daily.taskRewards
        bonusReward = file.daily.bonusReward
        loginRewards = file.loginGift.rewards
    }

    private struct File: Decodable {
        let inventory: InventorySection
        let daily: DailySection
        let loginGift: LoginGiftSection
    }
}

private struct InventorySection: Decodable { let startUndos: Int; let startSecondChances: Int }
private struct DailySection: Decodable {
    let tasksPerDay: Int
    let createCountRange: [Int]
    let createLevelRange: [Int]
    let createDifficulty: Double
    let scoreTargets: [Int]
    let reachLevelOptions: [Int]
    let taskRewards: [Reward]
    let bonusReward: Reward
}
private struct LoginGiftSection: Decodable { let rewards: [Reward] }

// MARK: - Envanter

public struct Inventory: Hashable, Codable, Sendable {
    public private(set) var undos: Int
    public private(set) var secondChances: Int

    public init(undos: Int, secondChances: Int) {
        self.undos = undos
        self.secondChances = secondChances
    }

    /// Yeni oyuncu: yapılandırmadaki başlangıç hakları.
    public init(rules: EngagementRules) {
        self.init(undos: rules.startUndos, secondChances: rules.startSecondChances)
    }

    public mutating func add(_ reward: Reward) {
        undos += max(reward.undos, 0)
        secondChances += max(reward.secondChances, 0)
    }

    public mutating func spendUndo() -> Bool {
        guard undos > 0 else { return false }
        undos -= 1
        return true
    }

    public mutating func spendSecondChance() -> Bool {
        guard secondChances > 0 else { return false }
        secondChances -= 1
        return true
    }
}

// MARK: - Günlük görevler

public enum TaskGoal: Hashable, Codable, Sendable {
    /// Belirli bir dünyada belirli seviyedeki karakteri `count` kez oluştur.
    case create(world: String, level: Int, count: Int)
    /// Bir oyunda bu puana ulaş (herhangi bir dünyada; eşik görev günü aşılmalı).
    case score(points: Int)
    /// Herhangi bir dünyada birleştirerek bu seviyeye ulaş (tahtada önceden olan saymaz).
    case reachLevel(level: Int)

    var target: Int {
        switch self {
        case .create(_, _, let count): count
        case .score, .reachLevel: 1
        }
    }
}

public struct DailyTask: Hashable, Codable, Sendable {
    public let goal: TaskGoal
    public let reward: Reward
    public private(set) var progress: Int = 0

    public init(goal: TaskGoal, reward: Reward) {
        self.goal = goal
        self.reward = reward
    }

    public var isDone: Bool { progress >= goal.target }
    public var target: Int { goal.target }

    /// Hamle bilgisini işler; görev bu hamleyle bittiyse `true`.
    mutating func record(world: String, createdLevels: [Int], score: Int, scoreGained: Int) -> Bool {
        guard !isDone else { return false }
        switch goal {
        case .create(let targetWorld, let level, _):
            guard world == targetWorld else { return false }
            progress = min(progress + createdLevels.filter { $0 == level }.count, target)
        case .score(let points):
            // Eşik bu hamleyle aşıldıysa: eşiğin zaten üstünde olan eski oyun saymaz.
            if score >= points && score - scoreGained < points { progress = target }
        case .reachLevel(let level):
            // Bu hamlede o seviyede ya da üstünde bir karakter oluşturulduysa.
            if createdLevels.contains(where: { $0 >= level }) { progress = target }
        }
        return isDone
    }
}

public struct DailyTaskBoard: Hashable, Codable, Sendable {
    public let day: Int
    public private(set) var tasks: [DailyTask]
    public private(set) var bonusClaimed = false

    public init(day: Int, tasks: [DailyTask]) {
        self.day = day
        self.tasks = tasks
    }

    public var allDone: Bool { !tasks.isEmpty && tasks.allSatisfy(\.isDone) }

    public struct RecordResult: Equatable, Sendable {
        public let completed: [DailyTask]
        public let bonusEarned: Bool
        /// Bu hamleyle kazanılan toplam ödül (biten görevler + bonus).
        public let reward: Reward
    }

    /// Günün görevleri: gün numarasından tohumlanır (aynı gün hep aynı görevler), sadece açık dünyalardan seçilir.
    public static func generate(day: Int, unlockedWorlds: [String], maxLevel: Int, rules: EngagementRules) -> DailyTaskBoard {
        var rng = SeededRandom(seed: UInt64(bitPattern: Int64(day)) &* 0x9E37_79B9_7F4A_7C15 &+ 0x5EED)
        let worlds = unlockedWorlds.isEmpty ? ["fruit"] : unlockedWorlds
        let levelRange = max(rules.createLevelRange.lowerBound, 2)...min(rules.createLevelRange.upperBound, maxLevel)
        var tasks: [DailyTask] = []
        // Her gün farklı türlerden görev: oluştur, skor, seviye sırayla dönerek.
        var kinds = [0, 1, 2]
        for i in stride(from: kinds.count - 1, to: 0, by: -1) {
            kinds.swapAt(i, rng.nextInt(upperBound: i + 1))
        }
        for index in 0..<rules.tasksPerDay {
            let goal: TaskGoal
            switch kinds[index % kinds.count] {
            case 0:
                let level = levelRange.lowerBound + rng.nextInt(upperBound: levelRange.count)
                let base = rules.createCountRange.lowerBound + rng.nextInt(upperBound: rules.createCountRange.count)
                // Yüksek seviyeli karakter daha az kez istenir: her seviye için sayı `createDifficulty` kadar bölünür.
                let scaled = Double(base) / pow(rules.createDifficulty, Double(level - levelRange.lowerBound))
                goal = .create(world: worlds[rng.nextInt(upperBound: worlds.count)], level: level, count: max(1, Int(scaled.rounded())))
            case 1:
                goal = .score(points: rules.scoreTargets[rng.nextInt(upperBound: rules.scoreTargets.count)])
            default:
                let options = rules.reachLevelOptions.filter { $0 <= maxLevel }
                goal = .reachLevel(level: options.isEmpty ? maxLevel : options[rng.nextInt(upperBound: options.count)])
            }
            tasks.append(DailyTask(goal: goal, reward: rules.taskRewards[index % rules.taskRewards.count]))
        }
        return DailyTaskBoard(day: day, tasks: tasks)
    }

    /// Bir hamlenin sonucunu görevlere işler. Biten görevlerin ve (ilk kez) bonusun ödülünü döndürür.
    public mutating func record(world: String, createdLevels: [Int], score: Int, scoreGained: Int, rules: EngagementRules) -> RecordResult {
        var completed: [DailyTask] = []
        for index in tasks.indices
        where tasks[index].record(world: world, createdLevels: createdLevels, score: score, scoreGained: scoreGained) {
            completed.append(tasks[index])
        }
        var reward = completed.reduce(Reward()) { $0 + $1.reward }
        var bonus = false
        if allDone && !bonusClaimed {
            bonusClaimed = true
            bonus = true
            reward += rules.bonusReward
        }
        return RecordResult(completed: completed, bonusEarned: bonus, reward: reward)
    }
}

// MARK: - Günlük giriş hediyesi

/// 7 günlük seri (belge 9.2): art arda gelince ödül büyür, bir gün kaçarsa seri başa döner.
public struct LoginStreak: Hashable, Codable, Sendable {
    public internal(set) var lastClaimDay: Int?
    /// Son alınan ödülün sırası (0'dan başlar).
    public internal(set) var lastIndex: Int = -1
    /// Ödülün reklamla ikiye katlandığı gün (günde bir kez).
    public internal(set) var doubledDay: Int?
    /// Art arda giriş günü sayısı; ödül döngüsü gibi başa dönmez (başarım, belge 9.4).
    public internal(set) var streak: Int = 0

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case lastClaimDay, lastIndex, doubledDay, streak
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        lastClaimDay = try container.decodeIfPresent(Int.self, forKey: .lastClaimDay)
        lastIndex = try container.decodeIfPresent(Int.self, forKey: .lastIndex) ?? -1
        doubledDay = try container.decodeIfPresent(Int.self, forKey: .doubledDay)
        // Eski kayıtta seri yok: döngüdeki sıradan tahmin edilir.
        streak = try container.decodeIfPresent(Int.self, forKey: .streak) ?? max(lastIndex + 1, 0)
    }

    /// Bugün giriş yapılırsa (ya da yapıldıysa) seri kaç gün olur. Bir gün atlanınca seri biter.
    public func currentStreak(today: Int) -> Int {
        guard let last = lastClaimDay, today <= last + 1 else { return 0 }
        return streak
    }

    public func canClaim(today: Int) -> Bool {
        lastClaimDay.map { today > $0 } ?? true
    }

    /// Bugün alınacak ödülün sırası.
    public func nextDayIndex(today: Int, cycle: Int = 7) -> Int {
        guard let last = lastClaimDay, today == last + 1 else { return 0 }
        return (lastIndex + 1) % max(cycle, 1)
    }

    public mutating func claim(today: Int, rules: EngagementRules) -> Reward? {
        guard canClaim(today: today) else { return nil }
        let index = nextDayIndex(today: today, cycle: rules.loginRewards.count)
        streak = lastClaimDay.map { today == $0 + 1 } == true ? streak + 1 : 1
        lastClaimDay = today
        lastIndex = index
        return rules.loginRewards[index]
    }

    /// Bugün alınan ödül henüz ikiye katlanmadı mı?
    public func canDouble(today: Int) -> Bool {
        lastClaimDay == today && doubledDay != today && lastIndex >= 0
    }

    /// Ödüllü reklamdan sonra: bugünün ödülünü bir kez daha verir.
    public mutating func double(today: Int, rules: EngagementRules) -> Reward? {
        guard canDouble(today: today), rules.loginRewards.indices.contains(lastIndex) else { return nil }
        doubledDay = today
        return rules.loginRewards[lastIndex]
    }
}

// MARK: - Koleksiyon

/// Keşfedilen karakterler (belge 9.3): dünya → oluşturulmuş seviyeler.
public struct CharacterCollection: Hashable, Codable, Sendable {
    public internal(set) var discovered: [String: Set<Int>] = [:]

    public init() {}

    public var count: Int { discovered.values.reduce(0) { $0 + $1.count } }

    public func isDiscovered(world: String, level: Int) -> Bool {
        discovered[world]?.contains(level) ?? false
    }

    /// Seviyeleri ekler; ilk kez görülenleri (küçükten büyüğe) döndürür.
    public mutating func discover(world: String, levels: [Int]) -> [Int] {
        var known = discovered[world] ?? []
        let fresh = Set(levels).subtracting(known).sorted()
        known.formUnion(fresh)
        discovered[world] = known
        return fresh
    }

    /// Koleksiyon gelmeden önceki kayıtlar: her dünyada ulaşılan en yüksek seviyeye kadar hepsi görülmüş sayılır.
    public static func seeded(from games: [String: GameState]) -> CharacterCollection {
        var collection = CharacterCollection()
        for (world, game) in games where game.maxLevelReached >= 1 {
            _ = collection.discover(world: world, levels: Array(1...game.maxLevelReached))
        }
        return collection
    }
}
