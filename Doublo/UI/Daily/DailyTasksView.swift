import GameCore
import SwiftUI

/// Günlük görevler (belge 9.1): bugünün üç görevi, ilerlemesi, ödülleri ve üçü birden bonusu.
struct DailyTasksView: View {
    let app: AppModel
    @Environment(\.dismiss) private var dismiss

    private var board: DailyTaskBoard { app.store.dailyTasks }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(Array(board.tasks.enumerated()), id: \.offset) { _, task in
                        TaskRow(task: task, app: app)
                    }
                } footer: {
                    Text("daily.subtitle")
                }
                Section {
                    HStack {
                        Image(systemName: board.bonusClaimed ? "gift.fill" : "gift")
                            .foregroundStyle(.pink)
                        Text("daily.bonus")
                        Spacer()
                        RewardLabel(reward: app.config.engagement.bonusReward)
                            .opacity(board.bonusClaimed ? 0.4 : 1)
                    }
                }
                Section("inventory.title") {
                    InventoryRow(inventory: app.store.inventory)
                }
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
}

private struct TaskRow: View {
    let task: DailyTask
    let app: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isDone ? .green : .secondary)
                    .font(.title3)
                TaskText(goal: task.goal, app: app)
                    .strikethrough(task.isDone)
                    .foregroundStyle(task.isDone ? .secondary : .primary)
                Spacer(minLength: 8)
                RewardLabel(reward: task.reward)
            }
            if task.target > 1 && !task.isDone {
                ProgressView(value: Double(task.progress), total: Double(task.target)) {
                    EmptyView()
                } currentValueLabel: {
                    Text(verbatim: "\(task.progress)/\(task.target)")
                }
                .tint(.green)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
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
