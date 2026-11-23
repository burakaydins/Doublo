import SwiftUI

/// Açılış: yapılandırmayı ve dünyaları yükler, dünya haritasını açar.
struct RootView: View {
    @State private var app: AppModel?
    @State private var loadFailed = false
    @State private var path: [String] = []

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
        .task {
            guard app == nil else { return }
            do {
                let config = try AppConfig.loadFromBundle()
                let worlds = try WorldLoader.loadAll()
                guard !worlds.isEmpty else {
                    loadFailed = true
                    return
                }
                app = AppModel(config: config, worlds: worlds)
            } catch {
                loadFailed = true
            }
        }
    }
}

#Preview {
    RootView()
}
