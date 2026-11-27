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

/// Mağazadaki ürünler (belge 8.1). Hepsi tüketilmeyen (non-consumable), tek seferlik.
enum StoreProduct: String, CaseIterable, Sendable {
    /// Geçiş reklamlarını kaldırır.
    case removeAds
    /// Doublo Pro: reklamsız, her gün bonus güçlendirici, bütün kozmetik tahtalar, bütün dünyalar açık.
    case pro
    /// Kozmetik tahta paketi: bütün özel tahtalar.
    case boards
}

/// Satın alma servisi (belge 8.3). Testte sahte bir sürümle değiştirilebilsin diye protokol arkasında.
@MainActor
protocol PurchaseService: AnyObject {
    var owned: Set<StoreProduct> { get }
    func price(of product: StoreProduct) -> String?
    func start() async
    func buy(_ product: StoreProduct) async -> PurchaseOutcome
    /// "Satın alımları geri yükle" (Apple kuralı).
    func restore() async
}

extension PurchaseService {
    var isPro: Bool { owned.contains(.pro) }
    /// Geçiş reklamları kapalı mı (reklamsız paket ya da Pro). Ödüllü reklamlar isteğe bağlı kalır.
    var adsRemoved: Bool { owned.contains(.removeAds) || isPro }
    /// Kozmetik tahtalar açık mı (tahta paketi ya da Pro).
    var boardsUnlocked: Bool { owned.contains(.boards) || isPro }
}

/// StoreKit 2. Geliştirmede Xcode'un StoreKit yapılandırma dosyası (`Doublo.storekit`) kullanılır.
@MainActor
@Observable
final class StoreKitPurchaseService: PurchaseService {
    private static let cacheKey = "purchases.owned"
    private static let legacyCacheKey = "purchases.adsRemoved"

    @ObservationIgnored private let ids: [StoreProduct: String]
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var products: [StoreProduct: Product] = [:]
    @ObservationIgnored private var updates: Task<Void, Never>?

    private(set) var owned: Set<StoreProduct> {
        didSet { defaults.set(owned.map(\.rawValue), forKey: Self.cacheKey) }
    }
    private var prices: [StoreProduct: String] = [:]

    init(ids: [StoreProduct: String], defaults: UserDefaults = .standard) {
        self.ids = ids
        self.defaults = defaults
        // İnternetsiz açılışta da satın alınanlar geçerli kalsın diye son bilinen durum.
        var cached = Set((defaults.stringArray(forKey: Self.cacheKey) ?? []).compactMap(StoreProduct.init(rawValue:)))
        if defaults.bool(forKey: Self.legacyCacheKey) { cached.insert(.removeAds) }
        owned = cached
    }

    func price(of product: StoreProduct) -> String? { prices[product] }

    func start() async {
        if updates == nil {
            updates = Task { [weak self] in
                for await update in Transaction.updates {
                    await self?.handle(update)
                }
            }
        }
        await refreshEntitlements()
        let loaded = (try? await Product.products(for: Array(ids.values))) ?? []
        for product in loaded {
            guard let kind = kind(of: product.id) else { continue }
            products[kind] = product
            prices[kind] = product.displayPrice
        }
    }

    func buy(_ kind: StoreProduct) async -> PurchaseOutcome {
        if products[kind] == nil { await start() }
        guard let product = products[kind] else { return .failed }
        do {
            switch try await product.purchase() {
            case .success(let verification):
                await handle(verification)
                return owned.contains(kind) ? .purchased : .failed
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

    private func kind(of productID: String) -> StoreProduct? {
        ids.first { $0.value == productID }?.key
    }

    private func refreshEntitlements() async {
        var current: Set<StoreProduct> = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.revocationDate == nil, let kind = kind(of: transaction.productID) {
                current.insert(kind)
            }
        }
        owned = current
    }

    private func handle(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = result else { return }
        if let kind = kind(of: transaction.productID) {
            if transaction.revocationDate == nil { owned.insert(kind) } else { owned.remove(kind) }
        }
        await transaction.finish()
    }
}
