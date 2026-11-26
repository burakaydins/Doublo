import GameCore
import SwiftUI

/// Açılış tanıtımı (ilk açılışta bir kez; Ayarlar > Nasıl oynanır'dan tekrar). Ana ekranın zemini ve renkli
/// adıyla açılır, dört sayfada oyunu gerçek karakterlerle anlatır: birleştirme, yıldız ve taç, dünyalar, günlük işler.
/// Eşikler ve sayılar yapılandırmadan gelir; metinlerde sayı yazılmaz.
struct OnboardingView: View {
    let app: AppModel
    let onFinish: () -> Void
    @State private var page = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let pageCount = 4
    private static let illustrationHeight: CGFloat = 220
    private var accent: Color { Color(hex: app.config.homeAmbient.accent) }
    private var isLast: Bool { page == Self.pageCount - 1 }

    var body: some View {
        ZStack {
            Color(hex: app.config.homeAmbient.background).ignoresSafeArea()
            if !reduceMotion {
                HomeAmbientView(config: app.config.homeAmbient)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            VStack(spacing: 0) {
                HStack {
                    Wordmark(text: String(localized: "app.title"), colors: app.config.homeAmbient.titleColors.map { Color(hex: $0) })
                    Spacer()
                    if !isLast {
                        Button("onboarding.skip", action: onFinish)
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .frame(minWidth: 44, minHeight: 44)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                TabView(selection: $page) {
                    card(title: "onboarding.p1.title", body: "onboarding.p1.body") { MergeDemo(world: app.worlds.first) }.tag(0)
                    card(title: "onboarding.p2.title", body: "onboarding.p2.body") {
                        LevelLadder(world: app.worlds.first, rules: app.config.rules)
                    }.tag(1)
                    card(title: "onboarding.p3.title", body: "onboarding.p3.body") { WorldRow(worlds: Array(app.worlds.prefix(4))) }.tag(2)
                    card(title: "onboarding.p4.title", body: "onboarding.p4.body") {
                        DailyRow(colors: app.config.homeAmbient.titleColors)
                    }.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))

                Button {
                    if isLast { onFinish() } else { withAnimation { page += 1 } }
                } label: {
                    Text(isLast ? "onboarding.start" : "onboarding.next")
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
        }
        .tint(accent)
        .environment(\.colorScheme, .light)
    }

    /// Bir sayfa: üstte resim, altında başlık ve tek cümle; mavi zeminde okunsun diye beyaz kart üstünde.
    private func card(title: LocalizedStringKey, body: LocalizedStringKey, @ViewBuilder art: () -> some View) -> some View {
        VStack(spacing: 18) {
            art()
                .frame(height: Self.illustrationHeight)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            Text(title)
                .font(.system(.title2, design: .rounded, weight: .heavy))
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(body)
                .font(.system(.body, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding(.horizontal, 20)
        .padding(.bottom, 44)
    }
}

/// Karakter karosu: dünyanın zemin renginde yuvarlak köşeli kare (tahtadaki gibi).
private struct Tile: View {
    let character: WorldDefinition.Character?
    let background: String
    var size: CGFloat = 88
    var expression: Expression = .happy

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .fill(Color(hex: background))
            if let character {
                CharacterPortrait(character: character, expression: expression)
                    .padding(size * 0.1)
            }
        }
        .frame(width: size, height: size)
    }
}

/// Sayfa 1: iki aynı karakter birbirine kayar ve bir üst karaktere dönüşür (üç kez, sonra birleşik kalır).
/// "Hareketi Azalt"ta aynı şey sabit: karakter + karakter = üst karakter.
private struct MergeDemo: View {
    let world: WorldDefinition?
    @State private var together = false
    @State private var merged = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let gap: CGFloat = 64
    private static let repeats = 3

    var body: some View {
        let first = world?.character(forLevel: 1)
        let second = world?.character(forLevel: 2)
        let background = world?.board.palette.bg ?? "#FFFFFF"
        if reduceMotion {
            HStack(spacing: 10) {
                Tile(character: first, background: background, size: 72)
                Image(systemName: "plus").font(.title3.bold())
                Tile(character: first, background: background, size: 72)
                Image(systemName: "arrow.right").font(.title3.bold())
                Tile(character: second, background: background, size: 72, expression: .joy)
            }
        } else {
            ZStack {
                if merged {
                    Tile(character: second, background: background, size: 104, expression: .joy)
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                } else {
                    Tile(character: first, background: background).offset(x: together ? 0 : -Self.gap)
                    Tile(character: first, background: background).offset(x: together ? 0 : Self.gap)
                }
            }
            .task {
                for round in 0..<Self.repeats {
                    try? await Task.sleep(for: .seconds(0.8))
                    withAnimation(.easeIn(duration: 0.35)) { together = true }
                    try? await Task.sleep(for: .seconds(0.35))
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { merged = true }
                    guard round < Self.repeats - 1 else { return }
                    try? await Task.sleep(for: .seconds(1.4))
                    together = false
                    withAnimation(.easeOut(duration: 0.25)) { merged = false }
                }
            }
        }
    }
}

/// Sayfa 2: yıldız eşiklerindeki karakterler altlarında yıldızlarıyla, son karakter taçla.
private struct LevelLadder: View {
    let world: WorldDefinition?
    let rules: Rules

    var body: some View {
        let background = world?.board.palette.bg ?? "#FFFFFF"
        let steps = rules.starThresholds.enumerated().map { (level: $0.element, stars: $0.offset + 1) }
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(steps, id: \.level) { step in
                VStack(spacing: 6) {
                    Tile(character: world?.character(forLevel: step.level), background: background, size: 64)
                    HStack(spacing: 1) {
                        ForEach(0..<step.stars, id: \.self) { _ in Image(systemName: "star.fill") }
                    }
                    .font(.caption)
                    .foregroundStyle(.yellow)
                }
            }
            VStack(spacing: 6) {
                Tile(character: world?.character(forLevel: rules.maxLevel), background: background, size: 76, expression: .joy)
                Image(systemName: "crown.fill").font(.callout).foregroundStyle(.orange)
            }
        }
    }
}

/// Sayfa 3: ilk dünyaların taçlı karakterleri harita durakları gibi; sonuncusu kilitli.
private struct WorldRow: View {
    let worlds: [WorldDefinition]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(worlds.enumerated()), id: \.element.id) { index, world in
                let locked = index == worlds.count - 1
                ZStack {
                    Circle()
                        .fill(Color(hex: world.board.palette.bg))
                        .overlay(Circle().strokeBorder(Color(hex: world.board.palette.accent), lineWidth: 4))
                    if let crowned = world.characters.last {
                        CharacterPortrait(character: crowned)
                            .padding(10)
                            .grayscale(locked ? 1 : 0)
                            .opacity(locked ? 0.35 : 1)
                    }
                    if locked {
                        Image(systemName: "lock.fill").font(.title3.bold()).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 72, height: 72)
                .offset(y: index.isMultiple(of: 2) ? -14 : 14)
            }
        }
    }
}

/// Sayfa 4: haritanın alt menüsündeki işler (görev, hediye, albüm) ve iCloud, oyunun renkleriyle.
private struct DailyRow: View {
    let colors: [String]
    private static let icons = ["checklist", "gift.fill", "books.vertical.fill", "icloud.fill"]

    var body: some View {
        HStack(spacing: 14) {
            ForEach(Array(Self.icons.enumerated()), id: \.offset) { index, icon in
                Image(systemName: icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(Color(hex: colors.isEmpty ? "#1D5FC9" : colors[index % colors.count]), in: Circle())
                    .rotationEffect(.degrees(index.isMultiple(of: 2) ? -6 : 6))
            }
        }
    }
}
