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
                LoadingView()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background: app?.cloud.flush()
            case .active:
                app?.applyPurchases()
                app?.audio.refreshMusic()
                Task { await app?.cloud.sync() }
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

/// Yükleme ekranı: açılış ekranıyla (LaunchLogo, gök mavisi) aynı; arkasından renkli ad ve küçük bir gösterge.
private struct LoadingView: View {
    var body: some View {
        ZStack {
            Color("LaunchBackground").ignoresSafeArea()
            // Logo açılış ekranındakiyle aynı yerde (ortada) kalır; gösterge altta, geçişte zıplama olmaz.
            Image("LaunchLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 220)
                .accessibilityLabel(Text("app.title"))
            ProgressView()
                .tint(.white)
                .controlSize(.large)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 80)
        }
    }
}

#Preview {
    RootView()
}
