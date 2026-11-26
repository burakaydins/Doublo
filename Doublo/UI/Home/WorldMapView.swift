import SwiftUI

/// Ana ekran: dünyalar kıvrımlı bir yol üzerinde, aşağıdan yukarı sırayla.
/// Açık dünyaya dokununca oyun açılır; kilitliye dokununca nasıl açılacağı söylenir.
/// Arka plan: uygulama ikonunun gök mavisi, tek renk; üstünde haritanın kendi "ikiye katlanma" animasyonu
/// (`HomeAmbientView`), dünyaların ortamlarından ayrı. "Hareketi Azalt"ta sadece zemin kalır.
struct WorldMapView: View {
    let app: AppModel
    @Binding var path: [String]
    @State private var isShowingSettings = false
    @State private var sheet: Sheet?
    /// Hediye bu oturumda kendiliğinden bir kez gösterilir.
    @State private var giftOffered = false
    /// İlk açılışta tanıtım; bitince (hediye varsa) hediye sayfası açılır.
    @State private var isShowingOnboarding = false

    private enum Sheet: String, Identifiable {
        case tasks, gift, album, profile
        var id: String { rawValue }
    }
    @State private var lockedHint: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Durakların dikey aralığı ve yolun sağa sola salınımı (genişliğe oranla).
    private static let rowHeight: CGFloat = 168
    private static let swayRatio: CGFloat = 0.22
    private static let stopSize: CGFloat = 112
    /// Dairenin altındaki ad ve yıldızların yaklaşık yüksekliği.
    private static let labelHeight: CGFloat = 44

    private var store: ProgressStore { app.store }
    /// Haritanın kendi renkleri (uygulama ikonunun gök mavisi): dünyalardan bağımsız, tek zemin.
    private var homeBackground: Color { Color(hex: app.config.homeAmbient.background) }
    private var homeAccent: Color { Color(hex: app.config.homeAmbient.accent) }
    /// Koyu zeminli dünyalarda (Uzay, Cadılar) yazılar açık renge döner (belge M4 notu).
    private var scheme: ColorScheme { Color.isDark(hex: app.config.homeAmbient.background) ? .dark : .light }

    var body: some View {
        ZStack(alignment: .top) {
            homeBackground
                .ignoresSafeArea()
            if !reduceMotion {
                HomeAmbientView(config: app.config.homeAmbient)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }

            // Başlık sabit üstte, menü çubuğu sabit altta; dünyalar aşağıdan yukarı dizilir (ilk dünya en altta).
            VStack(spacing: 0) {
                header
                ScrollViewReader { proxy in
                    ScrollView {
                        stops
                            .padding(.top, 20)
                            .padding(.bottom, 24)
                    }
                    .defaultScrollAnchor(.bottom)
                    .onAppear {
                        if let current = lastUnlockedID { proxy.scrollTo(current, anchor: .center) }
                    }
                }
                menuBar
            }
            .environment(\.colorScheme, scheme)

            if let lockedHint {
                Text(LocalizedStringKey(lockedHint))
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(.regularMaterial, in: Capsule())
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .task(id: lockedHint) {
                        try? await Task.sleep(for: .seconds(app.config.celebration.announcementSec))
                        self.lockedHint = nil
                    }
            }

            // Haritada sadece iCloud geri yükleme duyurusu; oyun duyuruları oyun ekranında.
            if let announcement = app.announcements.first, announcement == .cloudRestored {
                AnnouncementBanner(announcement: announcement, app: app)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .id(announcement.id)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: lockedHint)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: app.announcements.first)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $sheet) { which in
            switch which {
            case .tasks: DailyTasksView(app: app).worldSheetStyle(currentWorld)
            case .gift: LoginGiftView(app: app).presentationDetents([.large]).worldSheetStyle(currentWorld)
            case .album: AlbumView(app: app).worldSheetStyle(currentWorld)
            case .profile: ProfileView(app: app).worldSheetStyle(currentWorld)
            }
        }
        .onAppear {
            app.store.refreshDay()
            #if DEBUG
            if let scene = ScreenshotMode.scene {
                giftOffered = true
                switch scene {
                case .album: sheet = .album
                case .tasks: sheet = .tasks
                case .gift: sheet = .gift
                case .game, .map: break
                }
                return
            }
            #endif
            if !app.settings.onboardingSeen {
                isShowingOnboarding = true
                return
            }
            offerGift()
        }
        .fullScreenCover(isPresented: $isShowingOnboarding, onDismiss: offerGift) {
            OnboardingView(app: app) {
                app.settings.onboardingSeen = true
                isShowingOnboarding = false
            }
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(app: app)
                .worldSheetStyle(currentWorld)
        }
    }

    /// Giriş hediyesi bu oturumda kendiliğinden bir kez açılır.
    private func offerGift() {
        guard !giftOffered, store.canClaimLoginGift else { return }
        giftOffered = true
        sheet = .gift
    }

    /// Oyuncunun geldiği dünya (en son açılan): sayfaların zemini buna göre, kaydırmayla değişmez.
    private var currentWorld: WorldDefinition? { lastUnlockedID.flatMap(app.world(id:)) ?? app.worlds.first }

    private var lastUnlockedID: String? {
        app.worlds.last { store.isUnlocked($0.id) }?.id
    }

    /// Üstteki sabit çubuk: solda oyunun adı, sağda toplam yıldız. Alttaki menü çubuğuyla aynı yüzey;
    /// harita ikisinin arasından kayar.
    private var header: some View {
        HStack {
            Wordmark(text: String(localized: "app.title"), colors: app.config.homeAmbient.titleColors.map { Color(hex: $0) })
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: store.goldenBoardEarned ? "crown.fill" : "star.fill")
                    .foregroundStyle(.yellow)
                Text(verbatim: "\(store.totalStars)/\(store.maxStars)")
                    .monospacedDigit()
            }
            .font(.system(.title3, design: .rounded, weight: .bold))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("map.stars.a11y \(store.totalStars) \(store.maxStars)"))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar, ignoresSafeAreaEdges: .top)
    }

    /// Alttaki sabit menü: başparmağın eriştiği yerde, haritanın neresinde olunursa olunsun görünür.
    /// Üst çubukla birlikte buzlu cam yüzey yalnızca bu ikisidir (harita kayarken altlarından geçer).
    private var menuBar: some View {
        HStack(spacing: 4) {
            menuButton("map.tasks", icon: "checklist", badge: store.dailyTasks.tasks.filter { !$0.isDone }.count) { sheet = .tasks }
            menuButton("map.gift", icon: "gift.fill", badge: store.canClaimLoginGift ? 1 : 0) { sheet = .gift }
            menuButton("map.album", icon: "books.vertical.fill", badge: 0) { sheet = .album }
            profileButton
            menuButton("settings.title", icon: "gearshape.fill", badge: 0) { isShowingSettings = true }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .background(.bar, ignoresSafeAreaEdges: .bottom)
    }

    /// Profil düğmesi: simge yerine oyuncunun avatarı.
    private var profileButton: some View {
        Button {
            app.audio.tap()
            sheet = .profile
        } label: {
            VStack(spacing: 4) {
                AvatarBadge(app: app, size: 26)
                Text("profile.title").font(.system(.caption, design: .rounded, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
        }
        .tint(homeAccent)
    }

    /// Menü çubuğundaki düğme: simge ve ad; sayı rozeti yalnızca bekleyen iş varken (görev, hediye).
    private func menuButton(_ title: LocalizedStringKey, icon: String, badge: Int, action: @escaping () -> Void) -> some View {
        Button {
            app.audio.tap()
            action()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.title3)
                Text(title).font(.system(.caption, design: .rounded, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
            .overlay(alignment: .topTrailing) {
                if badge > 0 {
                    Text(verbatim: "\(badge)")
                        .font(.system(.caption2, design: .rounded, weight: .heavy))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.pink, in: Capsule())
                        .offset(x: -6, y: 4)
                }
            }
        }
        .tint(homeAccent)
    }

    /// Her durak kendi satırında (kaydırma hedefi olabilsin diye), yatayda yol boyunca kaydırılır.
    private var stops: some View {
        VStack(spacing: 0) {
            ForEach(Array(app.worlds.enumerated()).reversed(), id: \.element.id) { index, world in
                WorldStop(
                    world: world,
                    stars: store.stars(in: world.id),
                    maxStars: store.starsPerWorld,
                    isUnlocked: store.isUnlocked(world.id),
                    isCrowned: store.isCrowned(world.id),
                    isNew: app.newlyUnlocked.contains(world.id),
                    size: Self.stopSize
                ) {
                    if store.isUnlocked(world.id) {
                        path.append(world.id)
                    } else {
                        lockedHint = "map.locked.hint"
                    }
                }
                .frame(maxWidth: .infinity, minHeight: Self.rowHeight, maxHeight: Self.rowHeight)
                .visualEffect { content, proxy in
                    content.offset(x: Self.sway(index: index, width: proxy.size.width))
                }
                .id(world.id)
            }
        }
        .background {
            GeometryReader { geometry in
                trail(width: geometry.size.width)
            }
        }
    }

    private static func sway(index: Int, width: CGFloat) -> CGFloat {
        sin(CGFloat(index) * 1.15) * width * swayRatio
    }

    /// Durağın dairesinin merkezi (yol çizimi için). Daire satırın üst kısmında durur.
    /// Dünyalar aşağıdan yukarı dizildiği için `index` numaralı dünya alttan `index`. satırdadır.
    private func center(of index: Int, width: CGFloat) -> CGPoint {
        let row = app.worlds.count - 1 - index
        return CGPoint(
            x: width / 2 + Self.sway(index: index, width: width),
            y: Self.rowHeight * CGFloat(row) + (Self.rowHeight - Self.labelHeight) / 2
        )
    }

    /// Durakları birleştiren kesik çizgili yol.
    private func trail(width: CGFloat) -> some View {
        Path { path in
            guard !app.worlds.isEmpty else { return }
            path.move(to: center(of: 0, width: width))
            for index in 1..<app.worlds.count {
                let from = center(of: index - 1, width: width)
                let to = center(of: index, width: width)
                let midY = (from.y + to.y) / 2
                path.addCurve(to: to, control1: CGPoint(x: from.x, y: midY), control2: CGPoint(x: to.x, y: midY))
            }
        }
        .stroke(
            Color.white.opacity(0.7),
            style: StrokeStyle(lineWidth: 8, lineCap: .round, dash: [2, 16])
        )
        .accessibilityHidden(true)
    }
}

/// Haritadaki bir dünya durağı.
private struct WorldStop: View {
    let world: WorldDefinition
    let stars: Int
    let maxStars: Int
    let isUnlocked: Bool
    /// Son seviye karakter oluşturuldu: durağın sol üstünde taç (yıldızlardan ayrı hedef).
    let isCrowned: Bool
    let isNew: Bool
    let size: CGFloat
    let action: () -> Void
    @State private var bounce = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color(hex: world.board.palette.bg))
                        .overlay(Circle().strokeBorder(Color(hex: world.board.palette.accent), lineWidth: 5))
                        .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
                    if let crowned = world.characters.last {
                        CharacterPortrait(character: crowned)
                            .padding(size * 0.14)
                            .grayscale(isUnlocked ? 0 : 1)
                            .opacity(isUnlocked ? 1 : 0.35)
                    }
                    if !isUnlocked {
                        Image(systemName: "lock.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size * 0.26, height: size * 0.26)
                            .fontWeight(.bold)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: size, height: size)
                .overlay(alignment: .topLeading) {
                    if isCrowned {
                        Image(systemName: "crown.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size * 0.22, height: size * 0.22)
                            .fontWeight(.bold)
                            .foregroundStyle(.yellow)
                            .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                            .offset(x: -4, y: -6)
                            .accessibilityHidden(true)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if isNew {
                        Text("map.new")
                            .font(.system(.caption, design: .rounded, weight: .heavy))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.pink, in: Capsule())
                            .offset(x: 6, y: -4)
                    }
                }
                .scaleEffect(bounce ? 1.08 : 1)

                // Ad ve yıldızlar yolun üstünde okunaklı kalsın diye zeminli.
                VStack(spacing: 2) {
                    Text(LocalizedStringKey(world.nameKey))
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(isUnlocked ? .primary : .secondary)
                    HStack(spacing: 2) {
                        ForEach(0..<maxStars, id: \.self) { index in
                            Image(systemName: index < stars ? "star.fill" : "star")
                                .foregroundStyle(index < stars ? Color.yellow : Color.secondary.opacity(0.4))
                        }
                    }
                    .font(.caption)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(.background.opacity(0.85), in: Capsule())
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityValue(isCrowned ? Text("map.crowned.a11y") : Text(verbatim: ""))
        .accessibilityAddTraits(.isButton)
        .onAppear {
            // Hareketi Azalt açıkken rozet sabit durur (sürekli zıplama yok).
            guard isNew, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) { bounce = true }
        }
    }

    private var accessibilityText: Text {
        let name = Text(LocalizedStringKey(world.nameKey))
        return isUnlocked
            ? Text("map.world.a11y \(name) \(stars) \(maxStars)")
            : Text("map.locked.a11y \(name)")
    }
}
