import SwiftUI

/// Açılış: yapılandırmayı ve dünyaları yükler, dünya haritasını açar.
struct RootView: View {
    @State private var app: AppModel?
    @State private var loadFailed = false
    @State private var path: [String] = []
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if let app {
                NavigationStack(path: $path) {
                    WorldMapView(app: app, path: $path)
                        .navigationDestination(for: String.self) { id in
                            if let world = app.world(id: id) {
                                GameScreen(world: world, app: app)
                            }
                        }
                }
            } else if loadFailed {
                ContentUnavailableView("error.load", systemImage: "exclamationmark.triangle")
            } else {
                ProgressView()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background: app?.cloud.flush()
            case .active: Task { await app?.cloud.sync() }
            default: break
            }
        }
        .task {
            guard app == nil else { return }
            do {
                let config = try AppConfig.loadFromBundle()
                let worlds = try WorldLoader.loadAll()
                guard !worlds.isEmpty else {
                    loadFailed = true
                    return
                }
                let model = AppModel(config: config, worlds: worlds)
                app = model
                #if DEBUG
                if ScreenshotMode.scene == .game { path = [ScreenshotMode.world] }
                #endif
                await model.startMonetization()
            } catch {
                loadFailed = true
            }
        }
    }
}

#Preview {
    RootView()
}
