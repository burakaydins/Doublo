import StoreKit
import SwiftUI

/// Ayarlar: en üstte uygulamanın ikonu, renkli adı ve sürümü; sonra ses ve titreşim, dil, iCloud eşitlemesi,
/// reklamsız paket ve geri yükleme, ebeveyn kilidi, gizlilik seçenekleri ve ilerlemeyi sıfırlama; en altta
/// nasıl oynanır, puanla, paylaş, destek ve gizlilik politikası. Her satırın simgesi kendi renginde (iOS Ayarlar gibi):
/// satırlar göz ucuyla ayrılır.
struct SettingsView: View {
    let app: AppModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview
    @State private var isShowingGate = false
    /// Kilit geçilince yapılacak iş: satın alma, kilidi kapatma ya da ilerlemeyi sıfırlama.
    @State private var afterGate: GateAction?
    @State private var isBusy = false
    @State private var message: LocalizedStringKey?
    @State private var isShowingTutorial = false
    @State private var isConfirmingReset = false

    private enum GateAction { case buy(StoreProduct), disableGate, reset }

    /// "1.0 (1)" biçiminde sürüm ve derleme numarası.
    private static var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }

    /// App Store sayfası: uygulama kimliği yapılandırmada boşsa (uygulama henüz yayında değil) "Arkadaşına öner" görünmez.
    /// Yayından önce sayfa yoktur (404); inceleyen bozuk bağlantıya gitmesin.
    private var storeURL: URL? {
        let id = app.config.store.appStoreID
        return id.isEmpty ? nil : URL(string: "https://apps.apple.com/app/id\(id)")
    }

    var body: some View {
        @Bindable var settings = app.settings
        NavigationStack {
            Form {
                Section { header }

                Section {
                    Toggle(isOn: $settings.soundEnabled) { SettingsLabel("settings.sound", icon: "speaker.wave.2.fill", color: .orange) }
                    Toggle(isOn: Binding(get: { settings.musicEnabled }, set: {
                        settings.musicEnabled = $0
                        app.audio.refreshMusic()
                    })) {
                        SettingsLabel("settings.music", icon: "music.note", color: .purple)
                    }
                    Toggle(isOn: $settings.hapticsEnabled) {
                        SettingsLabel("settings.haptics", icon: "iphone.radiowaves.left.and.right", color: .pink)
                    }
                    NavigationLink {
                        BoardPickerView(app: app)
                    } label: {
                        SettingsLabel("settings.board", icon: "square.grid.2x2.fill", color: .yellow)
                    }
                    NavigationLink {
                        LanguagePickerView()
                    } label: {
                        HStack {
                            SettingsLabel("settings.language", icon: "globe", color: .blue)
                            Spacer()
                            Group {
                                if let code = LanguageOverride.current {
                                    Text(verbatim: LanguageOverride.nativeName(of: code))
                                } else {
                                    Text("settings.language.system")
                                }
                            }
                            .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("settings.section.sound")
                }

                Section {
                    Toggle(isOn: Binding(get: { settings.iCloudSyncEnabled }, set: { app.cloud.setEnabled($0) })) {
                        SettingsLabel("settings.cloud.toggle", icon: "icloud.fill", color: .cyan)
                    }
                    Label(
                        app.cloud.status == .active ? "settings.cloud.status.on" : "settings.cloud.status.off",
                        systemImage: app.cloud.status == .active ? "checkmark.circle.fill" : "iphone"
                    )
                    .foregroundStyle(app.cloud.status == .active ? .green : .secondary)
                } header: {
                    Text("settings.cloud.header")
                } footer: {
                    // Yalnızca yapılacak bir şey varsa açıklama: iCloud kapalıysa nasıl açılacağı.
                    if app.cloud.status == .noAccount { Text("settings.cloud.footer.noAccount") }
                }

                Section {
                    productRow(ProductInfo(product: .pro, title: "store.pro", detail: "store.pro.detail", icon: "star.circle.fill",
                                           color: .orange, ownedTitle: "store.pro.owned"), owned: app.purchases.isPro)
                    productRow(ProductInfo(product: .boards, title: "store.boards", detail: "store.boards.detail",
                                           icon: "square.grid.2x2.fill", color: .pink, ownedTitle: "store.boards.owned"),
                               owned: app.purchases.boardsUnlocked)
                    if !app.purchases.isPro {
                        productRow(ProductInfo(product: .removeAds, title: "store.removeAds", detail: nil, icon: "nosign",
                                               color: .green, ownedTitle: "store.removeAds.owned"), owned: app.purchases.adsRemoved)
                    }
                    Button {
                        Task { await restore() }
                    } label: {
                        SettingsLabel("store.restore", icon: "arrow.clockwise", color: .teal)
                    }
                    .disabled(isBusy)
                } header: {
                    Text("settings.section.purchase")
                }

                Section {
                    Toggle(isOn: Binding(
                        get: { settings.parentalGateEnabled },
                        set: { isOn in
                            // Kapatmak da kilitli: çocuk kendi kendine kapatamasın.
                            if isOn { settings.parentalGateEnabled = true } else { guardThen(.disableGate) }
                        }
                    )) {
                        SettingsLabel("settings.parentalGate", icon: "lock.fill", color: .purple)
                    }
                    if app.ads.privacyOptionsRequired {
                        Button {
                            Task { await app.ads.showPrivacyOptions() }
                        } label: {
                            SettingsLabel("settings.privacyOptions", icon: "hand.raised.fill", color: .indigo)
                        }
                    }
                    Button(role: .destructive) {
                        guardThen(.reset)
                    } label: {
                        SettingsLabel("settings.reset", icon: "arrow.counterclockwise", color: .red, destructive: true)
                    }
                    .disabled(isBusy)
                } header: {
                    Text("settings.section.family")
                }

                Section {
                    Button {
                        isShowingTutorial = true
                    } label: {
                        SettingsLabel("settings.howToPlay", icon: "play.fill", color: .orange)
                    }
                    // Apple'ın kendi puanlama penceresi: sayfa adresine gerek yok, yayından önce de bozuk bağlantı olmaz.
                    Button {
                        requestReview()
                    } label: {
                        SettingsLabel("settings.rate", icon: "star.fill", color: .yellow)
                    }
                    if let storeURL {
                        ShareLink(item: storeURL, message: Text("settings.share.message")) {
                            SettingsLabel("settings.share", icon: "square.and.arrow.up", color: .green)
                        }
                    }
                    #if DEBUG
                    NavigationLink {
                        SoundPreviewView(app: app)
                    } label: {
                        Label { Text(verbatim: "Ses denemesi") } icon: { SettingsIcon(name: "speaker.wave.3.fill", color: .gray) }
                    }
                    #endif
                    Link(destination: app.config.store.supportURL) {
                        SettingsLabel("settings.support", icon: "questionmark", color: .blue, chevron: true)
                    }
                    Link(destination: app.config.store.privacyURL) {
                        SettingsLabel("settings.privacyPolicy", icon: "doc.text.fill", color: .gray, chevron: true)
                    }
                } header: {
                    Text("settings.section.about")
                }
            }
            .font(.system(.body, design: .rounded))
            .navigationTitle(Text("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("settings.done") { dismiss() }
                        .font(.system(.body, design: .rounded, weight: .semibold))
                }
            }
            .sheet(isPresented: $isShowingGate) {
                ParentalGateView(config: app.config.parentalGate) { runAfterGate() }
                    .presentationDetents([.medium])
            }
            .fullScreenCover(isPresented: $isShowingTutorial) {
                OnboardingView(app: app) { isShowingTutorial = false }
            }
            .confirmationDialog(Text("settings.reset.confirm.title"), isPresented: $isConfirmingReset, titleVisibility: .visible) {
                Button("settings.reset.confirm.button", role: .destructive) { Task { await reset() } }
            } message: {
                Text("settings.reset.confirm.message")
            }
            .alert(Text(message ?? ""), isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("common.close", role: .cancel) {}
            }
        }
    }

    private func guardThen(_ action: GateAction) {
        afterGate = action
        if app.settings.parentalGateEnabled {
            isShowingGate = true
        } else {
            runAfterGate()
        }
    }

    private func runAfterGate() {
        guard let action = afterGate else { return }
        afterGate = nil
        switch action {
        case .disableGate: app.settings.parentalGateEnabled = false
        case .buy(let product): Task { await buy(product) }
        case .reset: isConfirmingReset = true
        }
    }

    private func buy(_ product: StoreProduct) async {
        isBusy = true
        defer { isBusy = false }
        let outcome = await app.purchases.buy(product)
        app.applyPurchases()
        switch outcome {
        case .purchased: message = "store.purchased"
        case .pending: message = "store.pending"
        case .failed: message = "store.failed"
        case .cancelled: break
        }
    }

    private func restore() async {
        isBusy = true
        defer { isBusy = false }
        await app.purchases.restore()
        app.applyPurchases()
        message = app.purchases.owned.isEmpty ? "store.nothingToRestore" : "store.restored"
    }

    private func reset() async {
        isBusy = true
        defer { isBusy = false }
        await app.resetProgress()
        message = "settings.reset.done"
    }
}

// Ayarlar'ın parçaları: mağaza satırı ve üst başlık.
extension SettingsView {
    /// Mağaza ürününün satırda gösterilen bilgileri.
    struct ProductInfo {
        let product: StoreProduct
        let title: LocalizedStringKey
        let detail: LocalizedStringKey?
        let icon: String
        let color: Color
        let ownedTitle: LocalizedStringKey
    }

    /// Mağaza ürünü satırı: alındıysa yeşil onay, alınmadıysa açıklama ve fiyatla satın alma (ebeveyn kilidinden sonra).
    @ViewBuilder
    private func productRow(_ info: ProductInfo, owned: Bool) -> some View {
        if owned {
            SettingsLabel(info.ownedTitle, icon: "checkmark.seal.fill", color: .green)
        } else {
            Button {
                guardThen(.buy(info.product))
            } label: {
                HStack(spacing: 12) {
                    SettingsIcon(name: info.icon, color: info.color)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(info.title).foregroundStyle(.primary)
                        if let detail = info.detail {
                            Text(detail)
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 8)
                    if let price = app.purchases.price(of: info.product) {
                        Text(verbatim: price)
                            .font(.system(.subheadline, design: .rounded, weight: .bold))
                            .foregroundStyle(Color.accentColor)
                    }
                }
            }
            .disabled(isBusy)
        }
    }

    /// Üstte uygulamanın ikonu, renkli adı ve sürümü.
    private var header: some View {
        HStack(spacing: 14) {
            Image("AppLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Wordmark(text: String(localized: "app.title"), colors: app.config.homeAmbient.titleColors.map { Color(hex: $0) })
                Text("settings.version.value \(Self.versionText)")
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

/// Ayar satırının simgesi: kendi renginde yuvarlak köşeli kare, beyaz simge.
struct SettingsIcon: View {
    let name: String
    let color: Color

    var body: some View {
        Image(systemName: name)
            .resizable()
            .scaledToFit()
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .padding(6)
            .frame(width: 29, height: 29)
            .background(color, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Renkli simgeli ayar satırı; dışarı açılan satırlarda sağda küçük ok.
private struct SettingsLabel: View {
    let title: LocalizedStringKey
    let icon: String
    let color: Color
    var chevron = false
    var destructive = false

    init(_ title: LocalizedStringKey, icon: String, color: Color, chevron: Bool = false, destructive: Bool = false) {
        self.title = title
        self.icon = icon
        self.color = color
        self.chevron = chevron
        self.destructive = destructive
    }

    var body: some View {
        HStack(spacing: 12) {
            SettingsIcon(name: icon, color: color)
            Text(title).foregroundStyle(destructive ? Color.red : Color.primary)
            if chevron {
                Spacer(minLength: 8)
                Image(systemName: "arrow.up.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
    }
}
