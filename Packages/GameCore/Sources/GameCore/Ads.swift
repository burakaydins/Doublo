import Foundation

// Reklam sıklığı (belge 8.1): geçiş reklamı sadece oyun bitince, ilk oyunlarda hiç,
// iki reklam arasında en az belirli bir süre. Zaman, uygulamanın verdiği saniye (Date.timeIntervalSince1970).

/// `GameConfig.json`'daki `ads` ayarları.
public struct AdRules: Sendable {
    public let interstitialMinInterval: Double
    public let interstitialFreeGames: Int
    public let attPromptAfterGames: Int

    public init(gameConfigJSON data: Data) throws {
        let ads = try JSONDecoder().decode(File.self, from: data).ads
        guard ads.interstitialMinIntervalSec >= 0, ads.interstitialFreeGamesAfterInstall >= 0, ads.attPromptAfterGames >= 0 else {
            throw RulesError.invalid("ads")
        }
        interstitialMinInterval = ads.interstitialMinIntervalSec
        interstitialFreeGames = ads.interstitialFreeGamesAfterInstall
        attPromptAfterGames = ads.attPromptAfterGames
    }

    private struct File: Decodable {
        struct Ads: Decodable {
            let interstitialMinIntervalSec: Double
            let interstitialFreeGamesAfterInstall: Int
            let attPromptAfterGames: Int
        }

        let ads: Ads
    }
}

/// Biten oyun sayısı ve son geçiş reklamının zamanı (kayda yazılır).
public struct AdPacing: Hashable, Codable, Sendable {
    public private(set) var gamesFinished = 0
    public private(set) var lastInterstitialAt: Double?
    public private(set) var trackingAsked = false

    public init() {}

    public mutating func recordGameFinished() { gamesFinished += 1 }

    public mutating func recordInterstitialShown(at now: Double) { lastInterstitialAt = now }

    public mutating func recordTrackingAsked() { trackingAsked = true }

    /// Oyun sonu ekranına geçerken geçiş reklamı gösterilebilir mi?
    public func canShowInterstitial(now: Double, adsRemoved: Bool, rules: AdRules) -> Bool {
        guard !adsRemoved, gamesFinished > rules.interstitialFreeGames else { return false }
        guard let last = lastInterstitialAt else { return true }
        let elapsed = now - last
        // Saat geri alındıysa (negatif süre) bekleme takılı kalmasın.
        return elapsed < 0 || elapsed >= rules.interstitialMinInterval
    }

    /// Apple izleme izni (ATT) penceresi şimdi sorulmalı mı? İlk açılışta değil, birkaç oyundan sonra.
    public func shouldAskTracking(rules: AdRules) -> Bool {
        !trackingAsked && gamesFinished >= rules.attPromptAfterGames
    }
}
