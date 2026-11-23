import SpriteKit
import SwiftUI

/// Oyun ekranı: üstte skor alanı, ortada SpriteKit tahtası, oyun sonu ve "Devam et" pencereleri.
struct GameView: View {
    @State private var controller: GameController
    @State private var scene: GameScene
    @State private var ambientScene: AmbientScene
    @State private var isConfirmingNewGame = false
    @State private var isShowingSettings = false

    private static let maxBoardWidth: CGFloat = 560

    /// Geliştirme: `DOUBLO_SHOW_FPS=1` ortam değişkeniyle başlatılınca sahnede FPS ve düğüm sayısı görünür.
    private static var sceneDebugOptions: SpriteView.DebugOptions {
        #if DEBUG
        if ProcessInfo.processInfo.environment["DOUBLO_SHOW_FPS"] == "1" { return [.showsFPS, .showsNodeCount] }
        #endif
        return []
    }

    init(controller: GameController) {
        _controller = State(initialValue: controller)
        _scene = State(initialValue: GameScene(controller: controller))
        _ambientScene = State(initialValue: AmbientScene(world: controller.world, config: controller.config.ambient))
    }

    var body: some View {
        ZStack {
            // Ortam animasyonu tahtanın arkasında kalır (belge 6.1).
            SpriteView(scene: ambientScene, preferredFramesPerSecond: controller.config.ambient.framesPerSecond)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            VStack(spacing: 20) {
                header
                SpriteView(scene: scene, debugOptions: Self.sceneDebugOptions)
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: Self.maxBoardWidth)
                    .accessibilityLabel(Text("game.board.a11y"))
                controls
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            if controller.isGameOver {
                GameOverView(
                    score: controller.state.score,
                    best: controller.bestScore,
                    stars: controller.stars,
                    maxStars: controller.maxStars,
                    onPlayAgain: controller.newGame
                )
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
            } else if controller.isShowingWinPrompt {
                WinView(
                    character: controller.world.characters.last,
                    onContinue: controller.continueAfterWin
                )
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: controller.isGameOver)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: controller.isShowingWinPrompt)
        .confirmationDialog(Text("game.newGame.confirm"), isPresented: $isConfirmingNewGame, titleVisibility: .visible) {
            Button("game.newGame", role: .destructive, action: controller.newGame)
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(settings: controller.settings)
                .presentationDetents([.medium])
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Text(LocalizedStringKey(controller.world.nameKey))
                .font(.system(.title, design: .rounded, weight: .bold))
                .frame(maxWidth: .infinity)
                .overlay(alignment: .trailing) {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .frame(width: 44, height: 44)
                    }
                    .tint(Color(hex: controller.world.board.palette.accent))
                    .accessibilityLabel(Text("settings.title"))
                }
            HStack(spacing: 12) {
                ScoreBox(titleKey: "hud.score", value: controller.state.score)
                ScoreBox(titleKey: "hud.best", value: controller.bestScore)
            }
            StarsRow(earned: controller.stars, total: controller.maxStars)
        }
    }

    private var controls: some View {
        HStack(spacing: 12) {
            Button {
                isConfirmingNewGame = true
            } label: {
                Label("game.newGame", systemImage: "arrow.counterclockwise")
            }
            .buttonStyle(.borderedProminent)

            #if DEBUG
            Button {
                controller.debugUndo()
            } label: {
                Label("debug.undo", systemImage: "arrow.uturn.backward")
            }
            .buttonStyle(.bordered)
            .disabled(!controller.canUndo)
            #endif
        }
        .font(.system(.body, design: .rounded, weight: .semibold))
        .controlSize(.large)
        .tint(Color(hex: controller.world.board.palette.accent))
    }
}

private struct ScoreBox: View {
    let titleKey: LocalizedStringKey
    let value: Int

    var body: some View {
        VStack(spacing: 2) {
            Text(titleKey)
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(value, format: .number)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(value)))
                .animation(.spring(response: 0.3), value: value)
        }
        .frame(minWidth: 110)
        .padding(.vertical, 8)
        .background(.background.opacity(0.7), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct StarsRow: View {
    let earned: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { index in
                Image(systemName: index < earned ? "star.fill" : "star")
                    .foregroundStyle(index < earned ? Color.yellow : Color.secondary.opacity(0.5))
                    .symbolEffect(.bounce, value: index < earned)
            }
        }
        .font(.title3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("hud.stars.a11y \(earned) \(total)"))
    }
}
