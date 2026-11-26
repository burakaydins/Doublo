import DeclaredAgeRange
import Foundation
import UIKit

/// Oyuncunun yaş grubu: reklam ve izleme izni buna göre davranır (Kaliforniya AB 1043, COPPA).
enum AgeGroup: String {
    /// Sinyal yok (iOS 26 öncesi, paylaşılmadı ya da alınamadı): önceki davranış sürer.
    case unknown
    case child
    case teen
    case adult

    /// Çocuk ve gençlere izleme izni sorulmaz, reklamlar kişiselleştirilmez.
    var isMinor: Bool { self == .child || self == .teen }
}

/// Apple'ın yaş aralığı sinyali (Declared Age Range, iOS 26+). Sistem penceresi oyuncuya (ya da ailesine) bir kez
/// sorulur; cevap cihazda saklanır, sonraki açılışlarda tekrar sorulmaz. Eşikler `GameConfig.json` → `ads.ageGates`.
@MainActor
final class AgeSignalService {
    private enum Key {
        static let group = "age.group"
    }

    private let gates: AppConfig.AgeGates
    private let defaults: UserDefaults

    init(gates: AppConfig.AgeGates, defaults: UserDefaults = .standard) {
        self.gates = gates
        self.defaults = defaults
    }

    /// Daha önce belirlendiyse saklananı, yoksa sistemden isteyip döndürür.
    func resolve() async -> AgeGroup {
        if let saved = defaults.string(forKey: Key.group).flatMap(AgeGroup.init(rawValue:)) { return saved }
        guard #available(iOS 26.0, *), let presenter = Self.topViewController() else { return .unknown }
        do {
            let response = try await AgeRangeService.shared.requestAgeRange(ageGates: gates.child, gates.adult, in: presenter)
            let group: AgeGroup
            switch response {
            case .declinedSharing:
                group = .unknown
            case .sharing(let range):
                group = Self.group(lower: range.lowerBound, upper: range.upperBound, gates: gates)
            @unknown default:
                group = .unknown
            }
            // Paylaşılmasa da cevap verildi: her açılışta tekrar sorulmaz.
            defaults.set(group.rawValue, forKey: Key.group)
            return group
        } catch {
            // Sinyal şu an alınamıyor (desteklenmiyor ya da hata): bir sonraki açılışta yeniden denenir.
            return .unknown
        }
    }

    /// Aralık sınırlarından grup: üst sınır çocuk eşiğinin altındaysa çocuk, alt sınır yetişkin eşiğindeyse yetişkin.
    static func group(lower: Int?, upper: Int?, gates: AppConfig.AgeGates) -> AgeGroup {
        if let upper, upper < gates.child { return .child }
        if let lower, lower >= gates.adult { return .adult }
        if lower != nil || upper != nil { return .teen }
        return .unknown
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
