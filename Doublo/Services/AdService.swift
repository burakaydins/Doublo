import AppTrackingTransparency
import GoogleMobileAds
import UIKit
import UserMessagingPlatform

/// Ödüllü reklamın sonucu.
enum RewardedOutcome {
    case earned
    /// Reklam kapatıldı ama ödül hak edilmedi.
    case notEarned
    /// Gösterilecek reklam yok (internet yok, rıza yok, yüklenemedi).
    case unavailable
}

/// Reklam servisi (belge 8.3). Testte sahte bir sürümle değiştirilebilsin diye protokol arkasında.
@MainActor
protocol AdService: AnyObject {
    /// Rıza formunu (UMP) gerekiyorsa gösterir, SDK'yı başlatır, reklamları önceden yükler.
    func start() async
    func showRewarded() async -> RewardedOutcome
    /// Gösterildiyse `true` (kapatılınca döner).
    func showInterstitial() async -> Bool
    /// Oyuncunun yaş grubu (başlatmadan önce): çocuk/gençte reklamlar yaşa uygun, izleme izni sorulmaz.
    func apply(ageGroup: AgeGroup)
    /// Apple izleme izni (ATT) penceresi.
    func requestTracking() async
    /// AB/İngiltere'de ayarlarda "Gizlilik seçenekleri" düğmesi gerekli mi?
    var privacyOptionsRequired: Bool { get }
    func showPrivacyOptions() async
}

/// Reklam kapalı (önizleme ve testler için).
final class NoAdService: AdService {
    func start() async {}
    func showRewarded() async -> RewardedOutcome { .unavailable }
    func showInterstitial() async -> Bool { false }
    func apply(ageGroup: AgeGroup) {}
    func requestTracking() async {}
    var privacyOptionsRequired: Bool { false }
    func showPrivacyOptions() async {}
}

/// Google AdMob + UMP. İçerik derecesi "G", hassas kategoriler AdMob panelinden engellenir.
@MainActor
@Observable
final class GoogleAdService: NSObject, AdService {
    @ObservationIgnored private let units: AppConfig.AdUnits
    @ObservationIgnored private var rewarded: RewardedAd?
    @ObservationIgnored private var interstitial: InterstitialAd?
    @ObservationIgnored private var started = false
    @ObservationIgnored private var ageGroup: AgeGroup = .unknown
    @ObservationIgnored private var dismissal: CheckedContinuation<Void, Never>?
    private(set) var privacyOptionsRequired = false

    init(units: AppConfig.AdUnits) {
        self.units = units
    }

    func start() async {
        guard !started else { return }
        let consent = ConsentInformation.shared
        do {
            try await consent.requestConsentInfoUpdate(with: RequestParameters())
            try await ConsentForm.loadAndPresentIfRequired(from: Self.topViewController())
        } catch {
            // Rıza bilgisi alınamadı (ör. internet yok); daha önceki rıza geçerliyse reklam yine istenebilir.
        }
        privacyOptionsRequired = consent.privacyOptionsRequirementStatus == .required
        guard consent.canRequestAds else { return }
        started = true
        MobileAds.shared.requestConfiguration.maxAdContentRating = .general
        await MobileAds.shared.start()
        await loadRewarded()
        await loadInterstitial()
    }

    func showRewarded() async -> RewardedOutcome {
        if rewarded == nil { await start(); await loadRewarded() }
        guard let loaded = rewarded else { return .unavailable }
        rewarded = nil
        var earned = false
        await present { loaded.present(from: Self.topViewController()) { earned = true } }
        await loadRewarded()
        return earned ? .earned : .notEarned
    }

    func showInterstitial() async -> Bool {
        guard let loaded = interstitial else {
            await loadInterstitial()
            return false
        }
        interstitial = nil
        await present { loaded.present(from: Self.topViewController()) }
        await loadInterstitial()
        return true
    }

    func apply(ageGroup: AgeGroup) {
        self.ageGroup = ageGroup
        let configuration = MobileAds.shared.requestConfiguration
        switch ageGroup {
        case .child: configuration.ageRestrictedTreatment = .child
        case .teen: configuration.ageRestrictedTreatment = .teen
        case .adult, .unknown: configuration.ageRestrictedTreatment = .unspecified
        }
        // Reşit olmayanlara kişiselleştirilmiş reklam gösterilmez.
        configuration.publisherPrivacyPersonalizationState = ageGroup.isMinor ? .disabled : .default
    }

    func requestTracking() async {
        guard !ageGroup.isMinor, ATTrackingManager.trackingAuthorizationStatus == .notDetermined else { return }
        _ = await ATTrackingManager.requestTrackingAuthorization()
    }

    func showPrivacyOptions() async {
        try? await ConsentForm.presentPrivacyOptionsForm(from: Self.topViewController())
    }

    // MARK: - Yükleme

    private func loadRewarded() async {
        guard started, rewarded == nil else { return }
        let loaded = try? await RewardedAd.load(with: units.rewarded, request: Request())
        loaded?.fullScreenContentDelegate = self
        rewarded = loaded
    }

    private func loadInterstitial() async {
        guard started, interstitial == nil else { return }
        let loaded = try? await InterstitialAd.load(with: units.interstitial, request: Request())
        loaded?.fullScreenContentDelegate = self
        interstitial = loaded
    }

    /// Reklamı gösterir, kapatılana kadar bekler.
    private func present(_ show: () -> Void) async {
        await withCheckedContinuation { continuation in
            dismissal = continuation
            show()
        }
    }

    private func finishPresentation() {
        dismissal?.resume()
        dismissal = nil
    }

    private static func topViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive } ?? UIApplication.shared.connectedScenes.first as? UIWindowScene
        var top = scene?.keyWindow?.rootViewController
        while let presented = top?.presentedViewController { top = presented }
        return top
    }
}

extension GoogleAdService: FullScreenContentDelegate {
    nonisolated func adDidDismissFullScreenContent(_ presented: any FullScreenPresentingAd) {
        MainActor.assumeIsolated { finishPresentation() }
    }

    nonisolated func ad(_ presented: any FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: any Error) {
        MainActor.assumeIsolated { finishPresentation() }
    }
}
