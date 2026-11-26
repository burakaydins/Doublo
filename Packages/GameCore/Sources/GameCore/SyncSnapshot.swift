/// Cihazlar arasında eşitlenen kalıcı ilerleme (belge Bölüm 15, senkronizasyon kuralları).
/// Devam eden oyunlar, günlük görevler ve reklam sıklığı cihazda kalır; buraya girmez.
public struct SyncSnapshot: Hashable, Codable, Sendable {
    public var progress: PlayerProgress
    public var stats: PlayerStats
    public var collection: CharacterCollection
    public var loginStreak: LoginStreak
    public var inventory: Inventory
    /// Envanterin son değiştiği an (1970'ten saniye). Birleşmede son güncellenen envanter alınır.
    public var inventoryUpdatedAt: Double
    /// Takma ad ve avatar (M10); eski bulut kayıtlarında yok, boş profil sayılır.
    public var profile: PlayerProfile

    public init(progress: PlayerProgress, stats: PlayerStats, collection: CharacterCollection,
                loginStreak: LoginStreak, inventory: Inventory, inventoryUpdatedAt: Double,
                profile: PlayerProfile = PlayerProfile()) {
        self.progress = progress
        self.stats = stats
        self.collection = collection
        self.loginStreak = loginStreak
        self.inventory = inventory
        self.inventoryUpdatedAt = inventoryUpdatedAt
        self.profile = profile
    }

    private enum CodingKeys: String, CodingKey {
        case progress, stats, collection, loginStreak, inventory, inventoryUpdatedAt, profile
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        progress = try container.decode(PlayerProgress.self, forKey: .progress)
        stats = try container.decode(PlayerStats.self, forKey: .stats)
        collection = try container.decode(CharacterCollection.self, forKey: .collection)
        loginStreak = try container.decode(LoginStreak.self, forKey: .loginStreak)
        inventory = try container.decode(Inventory.self, forKey: .inventory)
        inventoryUpdatedAt = try container.decode(Double.self, forKey: .inventoryUpdatedAt)
        profile = try container.decodeIfPresent(PlayerProfile.self, forKey: .profile) ?? PlayerProfile()
    }

    /// İki kaydı birleştirir. Sıra fark etmez (eşit zamanlı envanterde büyük olan alınır).
    public func merged(with other: SyncSnapshot) -> SyncSnapshot {
        let inventory: Inventory
        let updatedAt: Double
        if inventoryUpdatedAt != other.inventoryUpdatedAt {
            let newer = inventoryUpdatedAt > other.inventoryUpdatedAt ? self : other
            inventory = newer.inventory
            updatedAt = newer.inventoryUpdatedAt
        } else {
            inventory = Inventory(undos: max(self.inventory.undos, other.inventory.undos),
                                  secondChances: max(self.inventory.secondChances, other.inventory.secondChances))
            updatedAt = inventoryUpdatedAt
        }
        return SyncSnapshot(
            progress: progress.merged(with: other.progress),
            stats: stats.merged(with: other.stats),
            collection: collection.merged(with: other.collection),
            loginStreak: loginStreak.merged(with: other.loginStreak),
            inventory: inventory,
            inventoryUpdatedAt: updatedAt,
            profile: profile.merged(with: other.profile)
        )
    }
}

extension PlayerProgress {
    /// Her dünyada yıldız ve en iyi skorun büyüğü; altın tahta birinde varsa kalır.
    public func merged(with other: PlayerProgress) -> PlayerProgress {
        var result = self
        for (id, theirs) in other.worlds {
            var entry = result.worlds[id] ?? WorldRecord()
            entry.stars = max(entry.stars, theirs.stars)
            entry.bestScore = max(entry.bestScore, theirs.bestScore)
            result.worlds[id] = entry
        }
        result.goldenBoardEarned = goldenBoardEarned || other.goldenBoardEarned
        return result
    }
}

extension PlayerStats {
    /// Sayaçlar hiç azalmaz: her birinin büyüğü.
    public func merged(with other: PlayerStats) -> PlayerStats {
        var result = self
        result.merges = max(merges, other.merges)
        result.crowns = max(crowns, other.crowns)
        result.dailyTasksCompleted = max(dailyTasksCompleted, other.dailyTasksCompleted)
        result.powerUpsUsed = max(powerUpsUsed, other.powerUpsUsed)
        result.longestLoginStreak = max(longestLoginStreak, other.longestLoginStreak)
        return result
    }
}

extension CharacterCollection {
    /// Albüm: iki cihazda görülenlerin hepsi.
    public func merged(with other: CharacterCollection) -> CharacterCollection {
        var result = self
        for (world, levels) in other.discovered {
            result.discovered[world, default: []].formUnion(levels)
        }
        return result
    }
}

extension LoginStreak {
    /// Giriş hediyesi: hediyesi en son alınan kayıt geçerli (aynı gün iki cihazda iki kez alınmasın).
    /// Aynı gün alındıysa seri, sıra ve ikiye katlama için büyük olan.
    public func merged(with other: LoginStreak) -> LoginStreak {
        let mine = lastClaimDay ?? Int.min
        let theirs = other.lastClaimDay ?? Int.min
        if mine != theirs { return mine > theirs ? self : other }
        var result = self
        result.streak = max(streak, other.streak)
        result.lastIndex = max(lastIndex, other.lastIndex)
        if let day = other.doubledDay { result.doubledDay = max(doubledDay ?? day, day) }
        return result
    }
}
