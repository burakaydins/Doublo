import GameCore
import SwiftUI

/// Profil: avatar (albümden bir karakter), takma ad, istatistikler, dünyaların en iyi skorları ve başarımlar.
/// Bilgiler gerçek kayıttan gelir; takma ad ve avatar yalnızca cihazda ve oyuncunun iCloud kaydında durur.
struct ProfileView: View {
    let app: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var nickname = ""
    @State private var isPickingAvatar = false
    @FocusState private var nicknameFocused: Bool

    private static let avatarSize: CGFloat = 116
    private var store: ProgressStore { app.store }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header
                    section("profile.section.stats") { statsGrid }
                    section("profile.section.best") { bestScores }
                    section(achievementsTitle) { achievementsGrid }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .font(.system(.body, design: .rounded))
            .navigationTitle(Text("profile.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("settings.done") { dismiss() }
                        .font(.system(.body, design: .rounded, weight: .semibold))
                }
            }
            .sheet(isPresented: $isPickingAvatar) {
                AvatarPicker(app: app) { isPickingAvatar = false }
            }
        }
        .onAppear { nickname = store.profile.nickname }
        .onDisappear(perform: saveNickname)
    }

    // MARK: - Başlık

    private var header: some View {
        VStack(spacing: 12) {
            Button {
                isPickingAvatar = true
            } label: {
                AvatarBadge(app: app, size: Self.avatarSize)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "pencil.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 32, height: 32)
                            .symbolRenderingMode(.multicolor)
                            .background(Circle().fill(.background))
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("profile.avatar.choose"))

            TextField(String(localized: "profile.nickname.placeholder"), text: $nickname)
                .font(.system(.title2, design: .rounded, weight: .heavy))
                .multilineTextAlignment(.center)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($nicknameFocused)
                .onSubmit(saveNickname)
                .onChange(of: nickname) { _, value in
                    let limit = app.config.profile.nicknameMaxLength
                    if value.count > limit { nickname = String(value.prefix(limit)) }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(.background.opacity(0.8), in: Capsule())
                .accessibilityLabel(Text("profile.nickname.placeholder"))
        }
        .frame(maxWidth: .infinity)
    }

    private func saveNickname() {
        store.setNickname(nickname, maxLength: app.config.profile.nicknameMaxLength)
        nickname = store.profile.nickname
    }

    // MARK: - İstatistikler

    private var statsGrid: some View {
        let totalCharacters = app.worlds.reduce(0) { $0 + $1.characters.count }
        let tiles: [StatTile] = [
            StatTile(icon: "star.fill", color: .yellow, value: "\(store.totalStars)/\(store.maxStars)", label: "settings.summary.stars"),
            StatTile(icon: "crown.fill", color: .orange,
                     value: "\(store.crownedWorldCount)/\(app.worlds.count)", label: "settings.summary.crowns"),
            StatTile(icon: "books.vertical.fill", color: .blue, value: "\(store.collection.count)/\(totalCharacters)", label: "map.album"),
            StatTile(icon: "arrow.triangle.merge", color: .pink, value: "\(store.stats.merges)", label: "profile.stat.merges"),
            StatTile(icon: "sparkles", color: .purple, value: "\(store.stats.crowns)", label: "profile.stat.crowns"),
            StatTile(icon: "flame.fill", color: .red, value: "\(store.stats.longestLoginStreak)", label: "profile.stat.streak"),
            StatTile(icon: "checklist", color: .green, value: "\(store.stats.dailyTasksCompleted)", label: "profile.stat.tasks"),
            StatTile(icon: "arrow.uturn.backward", color: .teal, value: "\(store.stats.powerUpsUsed)", label: "profile.stat.powerUps"),
            StatTile(icon: "map.fill", color: .indigo,
                     value: "\(app.worlds.filter { store.isUnlocked($0.id) }.count)/\(app.worlds.count)", label: "profile.stat.worlds")
        ]
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
            ForEach(tiles.indices, id: \.self) { index in
                let tile = tiles[index]
                VStack(spacing: 6) {
                    Image(systemName: tile.icon)
                        .font(.title3)
                        .foregroundStyle(tile.color)
                    Text(verbatim: tile.value)
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(tile.label)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, minHeight: 92)
                .padding(.horizontal, 4)
                .background(.background.opacity(0.8), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(tile.label))
                .accessibilityValue(Text(verbatim: tile.value))
            }
        }
    }

    // MARK: - En iyi skorlar

    private var bestScores: some View {
        let open = app.worlds.filter { store.isUnlocked($0.id) }
        return VStack(spacing: 0) {
            ForEach(open) { world in
                HStack(spacing: 12) {
                    if let crowned = world.characters.last {
                        CharacterPortrait(character: crowned)
                            .frame(width: 36, height: 36)
                            .accessibilityHidden(true)
                    }
                    Text(LocalizedStringKey(world.nameKey))
                    Spacer()
                    HStack(spacing: 1) {
                        ForEach(0..<store.starsPerWorld, id: \.self) { index in
                            Image(systemName: index < store.stars(in: world.id) ? "star.fill" : "star")
                                .font(.caption2)
                                .foregroundStyle(index < store.stars(in: world.id) ? Color.yellow : Color.secondary.opacity(0.4))
                        }
                    }
                    .accessibilityHidden(true)
                    Text(verbatim: "\(store.bestScore(in: world.id))")
                        .font(.system(.body, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .frame(minWidth: 64, alignment: .trailing)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                if world.id != open.last?.id { Divider().padding(.leading, 60) }
            }
        }
        .background(.background.opacity(0.8), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Başarımlar

    private var achievements: [GameCenterAchievement] { app.config.gameCenter.achievements }

    private var earnedIDs: Set<String> {
        let values = app.achievementValues()
        return Set(achievements.filter { (values[$0.kind] ?? 0) >= $0.threshold }.map(\.id))
    }

    private var achievementsTitle: LocalizedStringKey {
        "profile.section.achievements \(earnedIDs.count) \(achievements.count)"
    }

    private var achievementsGrid: some View {
        let earned = earnedIDs
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 14) {
            ForEach(achievements, id: \.id) { achievement in
                let isEarned = earned.contains(achievement.id)
                VStack(spacing: 6) {
                    Image(Self.imageName(for: achievement))
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .grayscale(isEarned ? 0 : 1)
                        .opacity(isEarned ? 1 : 0.4)
                        .overlay {
                            if !isEarned {
                                Image(systemName: "lock.fill")
                                    .font(.title3.bold())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    Text(Self.caption(for: achievement))
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(isEarned ? .primary : .secondary)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(Self.caption(for: achievement)))
                .accessibilityValue(Text(isEarned ? "profile.ach.earned.a11y" : "profile.ach.locked.a11y"))
            }
        }
    }

    /// `com.burakaydin.doublo.ach.firstMerge` → `ach_firstMerge` (görseller `store/game-center/achievements`'tan küçültüldü).
    static func imageName(for achievement: GameCenterAchievement) -> String {
        "ach_" + (achievement.id.split(separator: ".").last.map(String.init) ?? achievement.id)
    }

    /// Başarımın eşiği, türüne göre kısa metin ("100 birleşme").
    static func caption(for achievement: GameCenterAchievement) -> LocalizedStringKey {
        let value = achievement.threshold
        switch achievement.kind {
        case .merges: return "profile.ach.merges \(value)"
        case .stars: return "profile.ach.stars \(value)"
        case .worldsUnlocked: return "profile.ach.worlds \(value)"
        case .crowns: return "profile.ach.crowns \(value)"
        case .collection: return "profile.ach.collection \(value)"
        case .loginStreak: return "profile.ach.streak \(value)"
        case .dailyTasks: return "profile.ach.tasks \(value)"
        case .powerUps: return "profile.ach.powerUps \(value)"
        case .crownedWorlds: return "profile.ach.crownedWorlds \(value)"
        }
    }

    private func section(_ title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(.headline, design: .rounded, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }
}

/// İstatistik kutusu: simge, değer, ad.
private struct StatTile {
    let icon: String
    let color: Color
    let value: String
    let label: LocalizedStringKey
}

/// Oyuncunun avatarı: seçili karakter kendi dünyasının renginde yuvarlak içinde. Seçim yoksa ilk dünyanın ilk karakteri.
struct AvatarBadge: View {
    let app: AppModel
    let size: CGFloat

    var body: some View {
        let profile = app.store.profile
        let world = profile.avatarWorld.flatMap(app.world(id:)) ?? app.worlds.first
        let character = world?.character(forLevel: profile.avatarLevel ?? 1)
        ZStack {
            Circle().fill(Color(hex: world?.board.palette.bg ?? "#FFFFFF"))
            Circle().strokeBorder(Color(hex: world?.board.palette.accent ?? "#888888"), lineWidth: max(size * 0.04, 1.5))
            if let character {
                CharacterPortrait(character: character, expression: .joy)
                    .padding(size * 0.12)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Avatar seçici: yalnızca albümde açılmış karakterler, dünya dünya.
private struct AvatarPicker: View {
    let app: AppModel
    let onDone: () -> Void

    var body: some View {
        let store = app.store
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(app.worlds) { world in
                        let found = world.characters.indices.map { $0 + 1 }
                            .filter { store.collection.isDiscovered(world: world.id, level: $0) }
                        if !found.isEmpty {
                            Text(LocalizedStringKey(world.nameKey))
                                .font(.system(.headline, design: .rounded, weight: .bold))
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
                                ForEach(found, id: \.self) { level in
                                    if let character = world.character(forLevel: level) {
                                        let selected = store.profile.avatarWorld == world.id && store.profile.avatarLevel == level
                                        Button {
                                            store.setAvatar(world: world.id, level: level)
                                            onDone()
                                        } label: {
                                            CharacterPortrait(character: character)
                                                .padding(6)
                                                .background(Color(hex: world.board.palette.bg), in: Circle())
                                                .overlay(Circle().strokeBorder(selected ? Color.accentColor : .clear, lineWidth: 3))
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel(Text(LocalizedStringKey(character.nameKey)))
                                        .accessibilityAddTraits(selected ? .isSelected : [])
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle(Text("profile.avatar.choose"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.close", action: onDone)
                }
            }
        }
    }
}
