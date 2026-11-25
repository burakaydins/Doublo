import Foundation
import Observation
import StoreKit

/// Satın alma sonucu.
enum PurchaseOutcome {
    case purchased
    case cancelled
    /// Ebeveyn onayı bekleniyor (Aile Paylaşımı "Satın Almadan Önce Sor").
    case pending
    case failed
}

/// Satın alma servisi (belge 8.3). Testte sahte bir sürümle değiştirilebilsin diye protokol arkasında.
@MainActor
protocol PurchaseService: AnyObject {
    /// Reklamsız paket alındı mı (geçiş reklamları kapanır, ödüllü reklamlar isteğe bağlı kalır).
    var adsRemoved: Bool { get }
    /// Mağazanın yerel para birimiyle fiyatı; ürün yüklenmediyse `nil`.
    var removeAdsPrice: String? { get }
    func start() async
    func buyRemoveAds() async -> PurchaseOutcome
    /// "Satın alımları geri yükle" (Apple kuralı).
    func restore() async
}

/// StoreKit 2. Geliştirmede Xcode'un StoreKit yapılandırma dosyası (`Doublo.storekit`) kullanılır.
@MainActor
@Observable
final class StoreKitPurchaseService: PurchaseService {
    private static let cacheKey = "purchases.adsRemoved"

    @ObservationIgnored private let productID: String
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var product: Product?
    @ObservationIgnored private var updates: Task<Void, Never>?

    private(set) var adsRemoved: Bool {
        didSet { defaults.set(adsRemoved, forKey: Self.cacheKey) }
    }
    private(set) var removeAdsPrice: String?

    init(productID: String, defaults: UserDefaults = .standard) {
        self.productID = productID
        self.defaults = defaults
        // İnternetsiz açılışta da reklamsız kalsın diye son bilinen durum.
        adsRemoved = defaults.bool(forKey: Self.cacheKey)
    }

    func start() async {
        if updates == nil {
            updates = Task { [weak self] in
                for await update in Transaction.updates {
                    await self?.handle(update)
                }
            }
        }
        await refreshEntitlements()
        product = try? await Product.products(for: [productID]).first
        removeAdsPrice = product?.displayPrice
    }

    func buyRemoveAds() async -> PurchaseOutcome {
        if product == nil { await start() }
        guard let product else { return .failed }
        do {
            switch try await product.purchase() {
            case .success(let verification):
                await handle(verification)
                return adsRemoved ? .purchased : .failed
            case .pending: return .pending
            case .userCancelled: return .cancelled
            @unknown default: return .failed
            }
        } catch {
            return .failed
        }
    }

    func restore() async {
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    private func refreshEntitlements() async {
        var owned = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.productID == productID, transaction.revocationDate == nil {
                owned = true
            }
        }
        adsRemoved = owned
    }

    private func handle(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = result else { return }
        if transaction.productID == productID {
            adsRemoved = transaction.revocationDate == nil
        }
        await transaction.finish()
    }
}
