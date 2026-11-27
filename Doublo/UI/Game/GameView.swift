import SpriteKit
import SwiftUI

/// Haritadan açılan oyun ekranı: denetleyiciyi bir kez kurar.
struct GameScreen: View {
    let world: WorldDefinition
    let app: AppModel
    @State private var controller: GameController?

    var body: some View {
        ZStack {
            Color(hex: world.board.palette.bg).ignoresSafeArea()
            if let controller {
                GameView(controller: controller, app: app)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if controller == nil { controller = app.makeController(for: world) }
        }
    }
}

/// Oyun ekranı: üstte skor alanı, ortada SpriteKit tahtası, oyun sonu ve "Devam et" pencereleri.
struct GameView: View {
    let controller: GameController
    let app: AppModel
    /// Sahne bir kez kurulur (görünüm her yeniden çizildiğinde yeni sahne oluşmasın).
    @State private var scene: GameScene?
    @Environment(\.dismiss) private var dismiss
    @State private var isConfirmingNewGame = false
    @State private var isShowingSettings = false

    private static let maxBoardWidth: CGFloat = 560
    /// Üst bölümde hedef karakter kutusunun kenarı; sağdaki skor ve düğme sütunu da bu yükseklikte.
    private static let headerHeight: CGFloat = 112

    /// Geliştirme: `DOUBLO_SHOW_FPS=1` ortam değişkeniyle başlatılınca sahnede FPS ve düğüm sayısı görünür.
    private static var sceneDebugOptions: SpriteView.DebugOptions {
        #if DEBUG
        if ProcessInfo.processInfo.environment["DOUBLO_SHOW_FPS"] == "1" { return [.showsFPS, .showsNodeCount] }
        #endif
        return []
    }

    var body: some View {
        ZStack {
            // Ortam animasyonu tahtanın arkasında kalır (belge 6.1).
            AmbientBackground(world: controller.world, config: controller.config.ambient)

            VStack(spacing: 20) {
                header
                Group {
                    if let scene {
                        SpriteView(scene: scene, debugOptions: Self.sceneDebugOptions)
                    } else {
                        Color.clear
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: Self.maxBoardWidth)
                .accessibilityLabel(Text("game.board.a11y"))
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            if let announcement = app.announcements.first {
                AnnouncementBanner(announcement: announcement, app: app)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .id(announcement.id)
            }

            if controller.isGameOver {
                GameOverView(
                    score: controller.state.score,
                    best: controller.bestScore,
                    stars: controller.stars,
                    maxStars: controller.maxStars,
                    secondChances: controller.secondChancesLeft,
                    canUseSecondChance: controller.canUseSecondChance,
                    needsAd: controller.secondChancesLeft == 0,
                    onSecondChance: controller.secondChanceTapped,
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
        .environment(\.colorScheme, Color.isDark(hex: controller.world.board.palette.bg) ? .dark : .light)
        .onAppear {
            if scene == nil { scene = GameScene(controller: controller) }
            app.audio.playMusic(sfxSet: controller.world.sfxSet)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: app.announcements.first)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: controller.isGameOver)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: controller.isShowingWinPrompt)
        .confirmationDialog(Text("game.newGame.confirm"), isPresented: $isConfirmingNewGame, titleVisibility: .visible) {
            Button("game.newGame", role: .destructive, action: controller.newGame)
        }
        .sheet(isPresented: $isShowingSettings) {
            // Haritadaki Ayarlar ile aynı: tam ekran, oyuncunun en son açtığı dünyanın zemininde.
            SettingsView(app: app)
                .worldSheetStyle(app.worlds.last { app.store.isUnlocked($0.id) } ?? app.worlds.first)
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Text(LocalizedStringKey(controller.world.nameKey))
                .font(.system(.title, design: .rounded, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                // Uzun dünya adları (ör. "Edad de Piedra") geri ve ayar düğmelerinin altına girmesin.
                .padding(.horizontal, 48)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .leading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.backward")
                            .font(.title2.weight(.bold))
                            .frame(width: 44, height: 44)
                    }
                    .tint(Color(hex: controller.world.board.palette.accent))
                    .accessibilityLabel(Text("game.back.a11y"))
                }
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
                targetBox
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        ScoreBox(titleKey: "hud.score", value: controller.state.score)
                        ScoreBox(titleKey: "hud.best", value: controller.bestScore)
                    }
                    controls
                }
            }
            .frame(height: Self.headerHeight)
            .frame(maxWidth: Self.maxBoardWidth)
            StarsRow(earned: controller.stars, total: controller.maxStars)
        }
    }

    /// Sol üstte dünyanın hedef karakteri (son seviye), dünyanın ana renginde bir kutuda.
    private var targetBox: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color(hex: controller.world.board.palette.accent))
            .overlay {
                if let character = controller.world.characters.last {
                    CharacterPortrait(character: character, expression: .joy)
                        .padding(10)
                }
            }
            .frame(width: Self.headerHeight, height: Self.headerHeight)
            .accessibilityHidden(true)
    }

    private var controls: some View {
        HStack(spacing: 8) {
            Button {
                isConfirmingNewGame = true
            } label: {
                Label("game.newGame", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            Button {
                controller.undoTapped()
            } label: {
                if controller.undosLeft > 0 {
                    Label("game.undo \(controller.undosLeft)", systemImage: "arrow.uturn.backward")
                        .frame(maxWidth: .infinity)
                } else {
                    // Hak bitti: reklam izleyince +1 geri al.
                    Label("game.undo.ad", systemImage: "play.rectangle.fill")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.bordered)
            .disabled(!controller.canUndo)
            .accessibilityLabel(controller.undosLeft > 0 ? Text("game.undo.a11y \(controller.undosLeft)") : Text("game.undo.ad.a11y"))
        }
        .font(.system(.subheadline, design: .rounded, weight: .semibold))
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .controlSize(.regular)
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
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(.secondary)
            Text(value, format: .number)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(value)))
                .animation(.spring(response: 0.3), value: value)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
