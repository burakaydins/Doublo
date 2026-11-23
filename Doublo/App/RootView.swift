import SwiftUI

/// Açılış: yapılandırmayı ve dünyaları yükler, ilk dünyanın oyununu açar.
/// Dünya haritası M4'te buraya gelecek.
struct RootView: View {
    @State private var controller: GameController?
    @State private var loadFailed = false

    var body: some View {
        Group {
            if let controller {
                GameView(controller: controller)
            } else if loadFailed {
                ContentUnavailableView("error.load", systemImage: "exclamationmark.triangle")
            } else {
                ProgressView()
            }
        }
        .task {
            guard controller == nil else { return }
            do {
                let config = try AppConfig.loadFromBundle()
                guard let world = try WorldLoader.loadAll().first else {
                    loadFailed = true
                    return
                }
                let settings = SettingsStore()
                controller = GameController(
                    world: world,
                    config: config,
                    persistence: FilePersistenceService(),
                    settings: settings,
                    haptics: CoreHapticsService(config: config.haptics, settings: settings),
                    audio: SynthAudioService(config: config.audio, settings: settings)
                )
            } catch {
                loadFailed = true
            }
        }
    }
}

#Preview {
    RootView()
}
