#if DEBUG
import GameCore
import SwiftUI

/// Yalnızca geliştirme sürümü: her tınıyı ve olay sesini telefonda dinlemek için (yayına girmez, metinler çevrilmez).
struct SoundPreviewView: View {
    let app: AppModel
    @State private var timbre: String

    init(app: AppModel) {
        self.app = app
        _timbre = State(initialValue: app.config.audio.defaultTimbre)
    }

    private var names: [String] { app.config.audio.timbres.keys.sorted() }

    private func worlds(for name: String) -> String {
        app.worlds.filter { (app.config.audio.worldTimbres[$0.sfxSet] ?? app.config.audio.defaultTimbre) == name }
            .map { String(localized: String.LocalizationValue($0.nameKey)) }
            .joined(separator: ", ")
    }

    var body: some View {
        Form {
            Section {
                Picker(selection: $timbre) {
                    ForEach(names, id: \.self) { Text(verbatim: $0).tag($0) }
                } label: {
                    Text(verbatim: "Tını")
                }
                Text(verbatim: worlds(for: timbre)).font(.footnote).foregroundStyle(.secondary)
            }
            Section {
                row("Birleşme gamı (2→11)") { scale() }
                row("Üç birleşme aynı anda") { app.audio.merges(levels: [3, 5, 7]) }
                row("Yıldız") { app.audio.starEarned() }
                row("Taç (son seviye)") { app.audio.fanfare() }
                row("Yeni dünya") { app.audio.worldUnlocked() }
                row("Oyun sonu") { app.audio.gameOver() }
                row("Geri al") { app.audio.undo() }
                row("Kaydırma") { app.audio.swipe() }
                row("Menü tıkı") { app.audio.tap() }
            }
        }
        .navigationTitle(Text(verbatim: "Ses denemesi"))
        .onChange(of: timbre, initial: true) { _, name in app.audio.setTimbre(named: name) }
    }

    private func row(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label { Text(verbatim: title) } icon: { Image(systemName: "play.circle.fill") }
        }
    }

    private func scale() {
        Task {
            for level in 2...app.config.rules.maxLevel {
                app.audio.merges(levels: [level])
                try? await Task.sleep(for: .milliseconds(260))
            }
        }
    }
}
#endif
