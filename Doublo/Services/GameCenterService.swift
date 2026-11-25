import Foundation
import GameKit

/// Game Center (belge 9.4): dünya skor tabloları, toplam yıldız tablosu, başarımlar. Giriş zorunlu değildir;
/// girilmezse ya da kapalıysa hiçbir şey yapmaz ve oyun normal çalışır.
@MainActor
protocol GameCenterService: AnyObject {
    func authenticate()
    func submit(score: Int, world: String)
    func submit(totalStars: Int)
    func report(achievementIDs: Set<String>)
}

/// Kapalıyken (ücretsiz geliştirici hesabı, ayar kapalı): hiçbir şey yapmaz.
@MainActor
final class DisabledGameCenterService: GameCenterService {
    func authenticate() {}
    func submit(score: Int, world: String) {}
    func submit(totalStars: Int) {}
    func report(achievementIDs: Set<String>) {}
}

/// GameKit uygulaması. Kimlikler App Store Connect'te tanımlı olmalı (yapılandırmadaki önek ve kimlikler).
@MainActor
final class GameKitService: GameCenterService {
    private let config: AppConfig.GameCenter
    private var reported: Set<String> = []

    init(config: AppConfig.GameCenter) {
        self.config = config
    }

    private var isReady: Bool { GKLocalPlayer.local.isAuthenticated }

    func authenticate() {
        GKLocalPlayer.local.authenticateHandler = { _, _ in
            // Giriş ekranı gerekiyorsa sistem gösterir; reddedilirse oyun Game Center'sız sürer.
        }
    }

    func submit(score: Int, world: String) {
        guard isReady else { return }
        GKLeaderboard.submitScore(score, context: 0, player: GKLocalPlayer.local,
                                  leaderboardIDs: [config.worldLeaderboardPrefix + world]) { _ in }
    }

    func submit(totalStars: Int) {
        guard isReady else { return }
        GKLeaderboard.submitScore(totalStars, context: 0, player: GKLocalPlayer.local,
                                  leaderboardIDs: [config.starsLeaderboard]) { _ in }
    }

    func report(achievementIDs: Set<String>) {
        let fresh = achievementIDs.subtracting(reported)
        guard isReady, !fresh.isEmpty else { return }
        reported.formUnion(fresh)
        let achievements = fresh.map { id -> GKAchievement in
            let achievement = GKAchievement(identifier: id)
            achievement.percentComplete = 100
            achievement.showsCompletionBanner = true
            return achievement
        }
        GKAchievement.report(achievements) { _ in }
    }
}
