import GameCore
import SwiftUI

/// Günlük görevler (belge 9.1): üstte günün özeti ve yeni görevlere kalan süre, her görev kendi kartında
/// (resmi, ilerlemesi, ödülü, "Oyna" düğmesi), altta üçü birden bonusu ve eldeki haklar.
struct DailyTasksView: View {
    let app: AppModel
    /// "Oyna": sayfa kapanır, bu dünyanın oyunu açılır.
    let onPlay: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    private var board: DailyTaskBoard { app.store.dailyTasks }
    private var doneCount: Int { board.tasks.filter(\.isDone).count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summary
                    ForEach(Array(board.tasks.enumerated()), id: \.offset) { _, task in
                        TaskCard(task: task, app: app, onPlay: onPlay)
                    }
                    bonusCard
                    InventoryRow(inventory: app.store.inventory)
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .background(.background.opacity(0.8), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .accessibilityElement(children: .combine)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .font(.system(.body, design: .rounded))
            .navigationTitle(Text("daily.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("common.close") { dismiss() }
                }
            }
            .onAppear { app.store.refreshDay() }
        }
    }

    // MARK: - Özet

    /// Günün ilerleme halkası ve gece yarısına geri sayım (dakikada bir güncellenir).
    private var summary: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().stroke(.secondary.opacity(0.2), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: board.tasks.isEmpty ? 0 : Double(doneCount) / Double(board.tasks.count))
                    .stroke(.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(verbatim: "\(doneCount)/\(board.tasks.count)")
                    .font(.system(.headline, design: .rounded, weight: .heavy))
                    .monospacedDigit()
            }
            .frame(width: 64, height: 64)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text("daily.today \(doneCount) \(board.tasks.count)")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    let left = Self.secondsToMidnight(from: context.date)
                    Text("daily.resetsIn \(left / 3600) \((left % 3600) / 60)")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(.background.opacity(0.8), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private static func secondsToMidnight(from date: Date, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: date)
        guard let next = calendar.date(byAdding: .day, value: 1, to: start) else { return 0 }
        return max(Int(next.timeIntervalSince(date)), 0)
    }

    // MARK: - Bonus

    private var bonusCard: some View {
        let claimed = board.bonusClaimed
        return HStack(spacing: 14) {
            Image(systemName: claimed ? "gift.fill" : "gift")
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
                .foregroundStyle(.pink)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text("daily.bonus").font(.system(.headline, design: .rounded, weight: .bold))
                HStack(spacing: 6) {
                    ForEach(board.tasks.indices, id: \.self) { index in
                        Circle()
                            .fill(index < doneCount ? Color.green : Color.secondary.opacity(0.25))
                            .frame(width: 10, height: 10)
                    }
                }
                .accessibilityHidden(true)
            }
            Spacer(minLength: 8)
            if claimed {
                Label { Text("daily.done") } icon: { Image(systemName: "checkmark.circle.fill") }
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(.green)
            } else {
                RewardLabel(reward: app.config.engagement.bonusReward)
            }
        }
        .padding(16)
        .background(claimed ? Color.pink.opacity(0.15) : Color(.systemBackground).opacity(0.8),
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Bir görev kartı: solda görevin resmi, ortada metin ve ilerleme, sağda ödül; altta "Oyna".
private struct TaskCard: View {
    let task: DailyTask
    let app: AppModel
    let onPlay: (String) -> Void

    private static let artSize: CGFloat = 56

    /// "Oyna"nın açacağı dünya: oluşturma görevinde o dünya, diğerlerinde en son açılan dünya.
    private var playWorld: WorldDefinition? {
        if case .create(let worldID, _, _) = task.goal { return app.world(id: worldID) }
        return app.worlds.last { app.store.isUnlocked($0.id) } ?? app.worlds.first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 14) {
                art
                VStack(alignment: .leading, spacing: 8) {
                    TaskText(goal: task.goal, app: app)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .strikethrough(task.isDone)
                        .foregroundStyle(task.isDone ? .secondary : .primary)
                        .fixedSize(horizontal: false, vertical: true)
                    ProgressView(value: Double(min(task.progress, task.target)), total: Double(task.target))
                        .tint(.green)
                        .scaleEffect(x: 1, y: 1.6, anchor: .center)
                    Text(verbatim: "\(min(task.progress, task.target))/\(task.target)")
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 4)
                RewardLabel(reward: task.reward, compact: true)
                    .opacity(task.isDone ? 0.4 : 1)
            }
            playRow
        }
        .padding(16)
        .background(.background.opacity(0.85), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            if task.isDone {
                RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(.green, lineWidth: 2)
            }
        }
        .accessibilityElement(children: .contain)
    }

    /// Görevin resmi: oluşturulacak ya da ulaşılacak karakter kendi dünyasının renginde; puan görevinde yıldız.
    @ViewBuilder private var art: some View {
        switch task.goal {
        case .create(let worldID, let level, _):
            characterTile(world: app.world(id: worldID), level: level)
        case .reachLevel(let level):
            characterTile(world: app.worlds.first, level: level)
        case .score:
            Image(systemName: "star.fill")
                .resizable()
                .scaledToFit()
                .padding(12)
                .foregroundStyle(.yellow)
                .frame(width: Self.artSize, height: Self.artSize)
                .background(Color.yellow.opacity(0.15), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
        }
    }

    private func characterTile(world: WorldDefinition?, level: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(hex: world?.board.palette.bg ?? "#FFFFFF"))
            if let character = world?.character(forLevel: level) {
                CharacterPortrait(character: character).padding(6)
            }
        }
        .frame(width: Self.artSize, height: Self.artSize)
        .accessibilityHidden(true)
    }

    @ViewBuilder private var playRow: some View {
        if task.isDone {
            Label { Text("daily.done") } icon: { Image(systemName: "checkmark.circle.fill") }
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(.green)
        } else if let world = playWorld {
            if app.store.isUnlocked(world.id) {
                Button {
                    app.audio.tap()
                    onPlay(world.id)
                } label: {
                    Label { Text("daily.play") } icon: { Image(systemName: "play.fill") }
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(.borderedProminent)
            } else {
                Label { Text("daily.locked") } icon: { Image(systemName: "lock.fill") }
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

/// Elde olan güçlendiriciler.
struct InventoryRow: View {
    let inventory: Inventory

    var body: some View {
        HStack(spacing: 20) {
            Label { Text("inventory.undo \(inventory.undos)") } icon: { Image(systemName: "arrow.uturn.backward") }
            Label {
                Text("inventory.secondChance \(inventory.secondChances)")
            } icon: {
                Image(systemName: "heart.fill").foregroundStyle(.pink)
            }
        }
        .font(.system(.body, design: .rounded, weight: .semibold))
    }
}
