import GameCore
import SwiftUI

/// Günlük giriş hediyesi (belge 9.2): üstte uygulamanın ikonu ve renkli adı, art arda giriş serisi, 7 günlük ödüller
/// (bugünkü vurgulu, 7. gün tam genişlikte büyük hediye).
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
        ScrollView {
            VStack(spacing: 18) {
                header
                if app.store.loginStreakDays > 0 {
                    Label { Text("gift.streak \(app.store.loginStreakDays)") } icon: {
                        Image(systemName: "flame.fill").foregroundStyle(.orange)
                    }
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(.background.opacity(0.8), in: Capsule())
                }

                // Altı gün üçerli iki sırada, 7. gün tam genişlikte büyük hediye.
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                    ForEach(Array(rewards.dropLast().enumerated()), id: \.offset) { index, reward in
                        dayCell(index: index, reward: reward)
                    }
                }
                if let last = rewards.last {
                    bigDayCell(index: rewards.count - 1, reward: last)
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
    }

    /// Üstte uygulamanın ikonu ve renkli adı, altında sayfanın başlığı ve tek cümle açıklaması.
    private var header: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                Image("AppLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
                    .accessibilityHidden(true)
                Wordmark(text: String(localized: "app.title"), colors: app.config.homeAmbient.titleColors.map { Color(hex: $0) },
                         style: .largeTitle)
            }
            Text("gift.title")
                .font(.system(.title, design: .rounded, weight: .bold))
            Text("gift.subtitle")
                .fixedSize(horizontal: false, vertical: true)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    /// 7. gün: tam genişlikte, büyük hediye simgesi ve ödülüyle.
    private func bigDayCell(index: Int, reward: Reward) -> some View {
        let today = claimed == nil ? app.store.loginDayIndex : app.store.loginStreak.lastIndex
        let isToday = index == today
        let isPast = index < today || (isToday && claimed != nil)
        return HStack(spacing: 14) {
            Image(systemName: isPast ? "checkmark.circle.fill" : "gift.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 44, height: 44)
                .foregroundStyle(isPast ? .green : .pink)
            VStack(alignment: .leading, spacing: 2) {
                Text("gift.day \(index + 1)")
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundStyle(.secondary)
                Text("gift.bigDay")
                    .font(.system(.headline, design: .rounded, weight: .heavy))
            }
            Spacer(minLength: 8)
            RewardLabel(reward: reward)
        }
        .padding(16)
        .background(Color.pink.opacity(isToday ? 0.2 : 0.1), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(isToday ? Color.pink : .clear, lineWidth: 2))
        .accessibilityElement(children: .combine)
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
