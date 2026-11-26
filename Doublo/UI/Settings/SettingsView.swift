import SwiftUI

/// Ayarlar: ses, titreşim, altın tahta, iCloud eşitlemesi, reklamsız paket, geri yükleme, ebeveyn kilidi, gizlilik seçenekleri.
struct SettingsView: View {
    let app: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var isShowingGate = false
    /// Kilit geçilince yapılacak iş: satın alma ya da kilidi kapatma.
    @State private var afterGate: GateAction?
    @State private var isBusy = false
    @State private var message: LocalizedStringKey?

    private enum GateAction { case buy, disableGate }

    var body: some View {
        @Bindable var settings = app.settings
        NavigationStack {
            Form {
                Section {
                    Toggle(isOn: $settings.soundEnabled) {
                        Label("settings.sound", systemImage: "speaker.wave.2.fill")
                    }
                    Toggle(isOn: $settings.hapticsEnabled) {
                        Label("settings.haptics", systemImage: "iphone.radiowaves.left.and.right")
                    }
                    if app.store.goldenBoardEarned {
                        Toggle(isOn: $settings.goldenBoardEnabled) {
                            Label("settings.goldenBoard", systemImage: "crown.fill")
                        }
                    }
                }

                Section {
                    Toggle(isOn: Binding(get: { settings.iCloudSyncEnabled }, set: { app.cloud.setEnabled($0) })) {
                        Label("settings.cloud.toggle", systemImage: "icloud.fill")
                    }
                    Label(
                        app.cloud.status == .active ? "settings.cloud.status.on" : "settings.cloud.status.off",
                        systemImage: app.cloud.status == .active ? "checkmark.circle.fill" : "iphone"
                    )
                    .foregroundStyle(app.cloud.status == .active ? .green : .secondary)
                } header: {
                    Text("settings.cloud.header")
                } footer: {
                    Text(app.cloud.status == .noAccount ? "settings.cloud.footer.noAccount" : "settings.cloud.footer")
                }

                Section {
                    if app.purchases.adsRemoved {
                        Label("store.removeAds.owned", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    } else {
                        Button {
                            guardThen(.buy)
                        } label: {
                            HStack {
                                Label("store.removeAds", systemImage: "nosign")
                                Spacer()
                                if let price = app.purchases.removeAdsPrice {
                                    Text(verbatim: price).foregroundStyle(.secondary)
                                }
                            }
                        }
                        .disabled(isBusy)
                    }
                    Button {
                        Task { await restore() }
                    } label: {
                        Label("store.restore", systemImage: "arrow.clockwise")
                    }
                    .disabled(isBusy)
                } footer: {
                    Text("store.removeAds.footer")
                }

                Section {
                    Toggle(isOn: Binding(
                        get: { settings.parentalGateEnabled },
                        set: { isOn in
                            // Kapatmak da kilitli: çocuk kendi kendine kapatamasın.
                            if isOn { settings.parentalGateEnabled = true } else { guardThen(.disableGate) }
                        }
                    )) {
                        Label("settings.parentalGate", systemImage: "lock.fill")
                    }
                    if app.ads.privacyOptionsRequired {
                        Button {
                            Task { await app.ads.showPrivacyOptions() }
                        } label: {
                            Label("settings.privacyOptions", systemImage: "hand.raised.fill")
                        }
                    }
                } footer: {
                    Text("settings.parentalGate.footer")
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
        case .buy: Task { await buy() }
        }
    }

    private func buy() async {
        isBusy = true
        defer { isBusy = false }
        switch await app.purchases.buyRemoveAds() {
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
        message = app.purchases.adsRemoved ? "store.restored" : "store.nothingToRestore"
    }
}
