import SwiftUI

/// Ayarlar: ses efektleri ve titreşim. Müzik anahtarı müzik eklenince gelecek.
struct SettingsView: View {
    @Bindable var settings: SettingsStore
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
