import GameCore
import SwiftUI

/// Bir günlük görevin okunur açıklaması (belge 9.1).
struct TaskText: View {
    let goal: TaskGoal
    let app: AppModel

    var body: some View {
        switch goal {
        case .create(let worldID, let level, let count):
            let world = app.world(id: worldID)
            let character = world?.character(forLevel: level)
            let characterName = Text(LocalizedStringKey(character?.nameKey ?? ""))
            let worldName = Text(LocalizedStringKey(world?.nameKey ?? ""))
            Text("task.create \(count) \(characterName) \(worldName)")
        case .score(let points):
            Text("task.score \(points)")
        case .reachLevel(let level):
            Text("task.reachLevel \(level)")
        }
    }
}

/// Ödül: geri al ve ikinci şans hakları, simgeleriyle ("↶ 2  ♥ 1"). `compact` dar hücrelerde alt alta dizer.
struct RewardLabel: View {
    let reward: Reward
    var compact = false

    var body: some View {
        let layout = compact ? AnyLayout(VStackLayout(spacing: 2)) : AnyLayout(HStackLayout(spacing: 10))
        layout {
            if reward.undos > 0 {
                item(Text(verbatim: "+\(reward.undos)"), Image(systemName: "arrow.uturn.backward"), tint: .primary)
            }
            if reward.secondChances > 0 {
                item(Text(verbatim: "+\(reward.secondChances)"), Image(systemName: "heart.fill"), tint: .pink)
            }
        }
        .font(.system(compact ? .caption : .subheadline, design: .rounded, weight: .bold))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("reward.a11y \(reward.undos) \(reward.secondChances)"))
    }

    private func item(_ text: Text, _ icon: Image, tint: Color) -> some View {
        HStack(spacing: 3) {
            icon.foregroundStyle(tint)
            text
        }
        .lineLimit(1)
        .fixedSize()
    }
}
