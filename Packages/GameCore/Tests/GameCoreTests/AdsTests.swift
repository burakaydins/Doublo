import Foundation
import Testing
@testable import GameCore

let adRules: AdRules = {
    do { return try AdRules(gameConfigJSON: Data(contentsOf: configURL)) } catch { fatalError("GameConfig.json okunamadı: \(error)") }
}()

@Suite("Reklam sıklığı (belge 8.1)")
struct AdPacingTests {
    /// Ücretsiz oyunları bitirip gösterime hazır bir sayaç.
    private func pacedPastFreeGames() -> AdPacing {
        var pacing = AdPacing()
        for _ in 0..<adRules.interstitialFreeGames { pacing.recordGameFinished() }
        return pacing
    }

    @Test func ilkOyunlardaGecisReklamiYok() {
        var pacing = AdPacing()
        for _ in 0..<adRules.interstitialFreeGames {
            pacing.recordGameFinished()
            #expect(!pacing.canShowInterstitial(now: 0, adsRemoved: false, rules: adRules))
        }
        pacing.recordGameFinished()
        #expect(pacing.canShowInterstitial(now: 0, adsRemoved: false, rules: adRules))
    }

    @Test func ikiReklamArasindaEnAzSureVar() {
        var pacing = pacedPastFreeGames()
        pacing.recordGameFinished()
        pacing.recordInterstitialShown(at: 1000)
        pacing.recordGameFinished()
        let gap = adRules.interstitialMinInterval
        #expect(!pacing.canShowInterstitial(now: 1000 + gap - 1, adsRemoved: false, rules: adRules))
        #expect(pacing.canShowInterstitial(now: 1000 + gap, adsRemoved: false, rules: adRules))
    }

    @Test func saatGeriAlinirsaBeklemeTakilmaz() {
        var pacing = pacedPastFreeGames()
        pacing.recordGameFinished()
        pacing.recordInterstitialShown(at: 5000)
        #expect(pacing.canShowInterstitial(now: 10, adsRemoved: false, rules: adRules))
    }

    @Test func reklamsizPaketteGecisReklamiYok() {
        var pacing = pacedPastFreeGames()
        pacing.recordGameFinished()
        #expect(!pacing.canShowInterstitial(now: 0, adsRemoved: true, rules: adRules))
    }

    @Test func izlemeIzniBirkacOyundanSonraBirKezSorulur() {
        var pacing = AdPacing()
        for _ in 0..<adRules.attPromptAfterGames {
            #expect(!pacing.shouldAskTracking(rules: adRules))
            pacing.recordGameFinished()
        }
        #expect(pacing.shouldAskTracking(rules: adRules))
        pacing.recordTrackingAsked()
        #expect(!pacing.shouldAskTracking(rules: adRules))
    }

    @Test func kayittanGeriOkunur() throws {
        var pacing = pacedPastFreeGames()
        pacing.recordInterstitialShown(at: 42)
        let copy = try JSONDecoder().decode(AdPacing.self, from: JSONEncoder().encode(pacing))
        #expect(copy == pacing)
    }
}

@Suite("Giriş hediyesini ikiye katlama (belge 9.2)")
struct LoginGiftDoubleTests {
    @Test func almadanIkiyeKatlanmaz() {
        var streak = LoginStreak()
        #expect(streak.double(today: 10, rules: engagement) == nil)
    }

    @Test func bugununOdulunuBirKezVerir() {
        var streak = LoginStreak()
        let reward = streak.claim(today: 10, rules: engagement)
        #expect(streak.canDouble(today: 10))
        let extra = streak.double(today: 10, rules: engagement)
        #expect(extra == reward)
        #expect(!streak.canDouble(today: 10))
        let again = streak.double(today: 10, rules: engagement)
        #expect(again == nil)
    }

    @Test func dununOduluBugunKatlanmaz() {
        var streak = LoginStreak()
        _ = streak.claim(today: 10, rules: engagement)
        #expect(!streak.canDouble(today: 11))
    }
}
