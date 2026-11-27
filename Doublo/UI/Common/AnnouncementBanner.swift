import SwiftUI

/// Üstten kayan kısa duyuru: yeni dünya, altın tahta, görev, yeni karakter ya da "reklam yok". Birkaç saniye sonra kendiliğinden kalkar.
struct AnnouncementBanner: View {
    let announcement: AppModel.Announcement
    let app: AppModel

    var body: some View {
        HStack(spacing: 12) {
            icon
                .frame(width: 52, height: 52)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                title
                    .font(.system(.headline, design: .rounded, weight: .bold))
                subtitle
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
        .padding(.horizontal, 20)
        .accessibilityElement(children: .combine)
        .onTapGesture { app.dismissAnnouncement() }
        .task(id: announcement.id) {
            try? await Task.sleep(for: .seconds(app.config.celebration.announcementSec))
            app.dismissAnnouncement()
        }
    }

    @ViewBuilder private var icon: some View {
        switch announcement {
        case .worldUnlocked(let id):
            if let character = app.world(id: id)?.characters.last {
                CharacterPortrait(character: character, expression: .joy)
            }
        case .goldenBoard:
            Image(systemName: "crown.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 34, height: 34)
                .foregroundStyle(.yellow)
        case .taskCompleted:
            Image(systemName: "checkmark.seal.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 34, height: 34)
                .foregroundStyle(.green)
        case .dailyBonus:
            Image(systemName: "gift.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 34, height: 34)
                .foregroundStyle(.pink)
        case .newCharacter(let worldID, let level):
            if let character = app.world(id: worldID)?.character(forLevel: level) {
                CharacterPortrait(character: character, expression: .wow)
            }
        case .adUnavailable:
            Image(systemName: "wifi.exclamationmark")
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
                .foregroundStyle(.secondary)
        case .proBonus:
            Image(systemName: "gift.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .foregroundStyle(.orange)
        case .cloudRestored:
            Image(systemName: "icloud.and.arrow.down.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
                .foregroundStyle(.blue)
        }
    }

    @ViewBuilder private var title: some View {
        switch announcement {
        case .worldUnlocked: Text("unlock.title")
        case .goldenBoard: Text("golden.title")
        case .taskCompleted: Text("task.completed.title")
        case .dailyBonus: Text("task.bonus.title")
        case .newCharacter: Text("album.new.title")
        case .adUnavailable: Text("ad.unavailable.title")
        case .cloudRestored: Text("cloud.restored.title")
        case .proBonus: Text("pro.bonus.title")
        }
    }

    @ViewBuilder private var subtitle: some View {
        switch announcement {
        case .worldUnlocked(let id):
            Text(LocalizedStringKey(app.world(id: id)?.nameKey ?? ""))
        case .goldenBoard:
            Text("golden.subtitle")
        case .taskCompleted(let goal, let reward):
            VStack(alignment: .leading, spacing: 2) {
                TaskText(goal: goal, app: app)
                RewardLabel(reward: reward).foregroundStyle(.primary)
            }
        case .dailyBonus(let reward):
            RewardLabel(reward: reward).foregroundStyle(.primary)
        case .newCharacter(let worldID, let level):
            Text(LocalizedStringKey(app.world(id: worldID)?.character(forLevel: level)?.nameKey ?? ""))
        case .adUnavailable:
            Text("ad.unavailable.subtitle")
        case .cloudRestored:
            Text("cloud.restored.subtitle")
        case .proBonus(let reward):
            RewardLabel(reward: reward)
        }
    }
}
