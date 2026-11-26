import GameCore
import SwiftUI

/// Günlük giriş hediyesi (belge 9.2): 7 günlük seri, bugünün ödülü vurgulu, 7. gün büyük ödül.
/// Alınan ödül ödüllü reklamla bir kez ikiye katlanabilir.
struct LoginGiftView: View {
    let app: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var claimed: Reward?
    @State private var doubled = false
    @State private var isWatchingAd = false
    @State private var adUnavailable = false

    private var rewards: [Reward] { app.config.engagement.loginRewards }

    var body: some View {
        VStack(spacing: 18) {
            // Oyunun renkli adı (ana ekrandaki gibi): hediye sayfası oyunun kendi sayfası gibi açılır.
            Wordmark(text: String(localized: "app.title"), colors: app.config.homeAmbient.titleColors.map { Color(hex: $0) },
                     style: .largeTitle)
            Text("gift.title")
                .font(.system(.title, design: .rounded, weight: .bold))
            Text("gift.subtitle")
                .fixedSize(horizontal: false, vertical: true)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                ForEach(Array(rewards.enumerated()), id: \.offset) { index, reward in
                    dayCell(index: index, reward: reward)
                }
            }

            if let claimed {
                VStack(spacing: 6) {
                    RewardLabel(reward: doubled ? claimed + claimed : claimed).font(.title2)
                    Text(doubled ? "gift.doubled" : "gift.claimed").foregroundStyle(.secondary)
                }
                .transition(.scale.combined(with: .opacity))
                .id(doubled)
                if !doubled && app.store.canDoubleLoginGift {
                    Button {
                        Task { await watchAdToDouble() }
                    } label: {
                        Label("gift.double", systemImage: "play.rectangle.fill").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(isWatchingAd)
                    if adUnavailable {
                        Text("ad.unavailable.subtitle")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                Button("common.close") { dismiss() }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
            } else {
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        claimed = app.store.claimLoginGift()
                    }
                    app.reportAchievements()
                    app.haptics.starEarned()
                app.audio.starEarned()
                    app.audio.starEarned()
                } label: {
                    Text("gift.claim").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!app.store.canClaimLoginGift)
            }
        }
        .font(.system(.body, design: .rounded))
        .padding(24)
    }

    private func watchAdToDouble() async {
        isWatchingAd = true
        defer { isWatchingAd = false }
        switch await app.ads.showRewarded() {
        case .earned:
            if app.store.doubleLoginGift() != nil {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { doubled = true }
                app.haptics.starEarned()
            }
        case .unavailable: adUnavailable = true
        case .notEarned: break
        }
    }

    private func dayCell(index: Int, reward: Reward) -> some View {
        let today = claimed == nil ? app.store.loginDayIndex : app.store.loginStreak.lastIndex
        let isToday = index == today
        let isPast = index < today
        let isBig = index == rewards.count - 1
        return VStack(spacing: 6) {
            Text("gift.day \(index + 1)")
                .font(.system(.caption, design: .rounded, weight: .bold))
            Image(systemName: isPast || (isToday && claimed != nil) ? "checkmark.circle.fill" : (isBig ? "gift.fill" : "gift"))
                .font(isBig ? .title : .title3)
                .foregroundStyle(isToday ? .pink : .secondary)
            RewardLabel(reward: reward, compact: true)
        }
        .frame(maxWidth: .infinity, minHeight: 92)
        .background(isToday ? Color.pink.opacity(0.15) : Color.secondary.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(isToday ? Color.pink : .clear, lineWidth: 2))
        .accessibilityElement(children: .combine)
    }
}
