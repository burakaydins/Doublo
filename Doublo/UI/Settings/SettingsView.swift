import SwiftUI

/// Ayarlar: ses efektleri ve titreşim. Müzik anahtarı müzik eklenince gelecek.
struct SettingsView: View {
    @Bindable var settings: SettingsStore
    /// Altın tahta kazanılmadıysa anahtarı gösterme.
    var goldenBoardAvailable = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Toggle(isOn: $settings.soundEnabled) {
                    Label("settings.sound", systemImage: "speaker.wave.2.fill")
                }
                Toggle(isOn: $settings.hapticsEnabled) {
                    Label("settings.haptics", systemImage: "iphone.radiowaves.left.and.right")
                }
                if goldenBoardAvailable {
                    Toggle(isOn: $settings.goldenBoardEnabled) {
                        Label("settings.goldenBoard", systemImage: "crown.fill")
                    }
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
        }
    }
}
