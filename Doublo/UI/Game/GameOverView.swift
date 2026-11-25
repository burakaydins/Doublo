import SwiftUI

/// "Tahta doldu!" ekranı (belge 3.4). "Kaybettin" yazmaz.
struct GameOverView: View {
    let score: Int
    let best: Int
    let stars: Int
    let maxStars: Int
    /// İkinci şans hakkı ve kullanılabilirliği (oyun başına bir kez).
    let secondChances: Int
    let canUseSecondChance: Bool
    /// Hak yok: düğme ödüllü reklamla çalışır.
    let needsAd: Bool
    let onSecondChance: () -> Void
    let onPlayAgain: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("gameOver.title")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                StarsRow(earned: stars, total: maxStars)
                VStack(spacing: 4) {
                    Text("gameOver.score \(score)")
                    Text("gameOver.best \(best)")
                        .foregroundStyle(.secondary)
                }
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .monospacedDigit()

                if canUseSecondChance {
                    Button(action: onSecondChance) {
                        Label {
                            if needsAd {
                                Text("gameOver.secondChance.ad")
                            } else {
                                Text("gameOver.secondChance \(secondChances)")
                            }
                        } icon: {
                            Image(systemName: needsAd ? "play.rectangle.fill" : "heart.fill")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                }

                Button(action: onPlayAgain) {
                    Text("gameOver.playAgain")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .font(.system(.title3, design: .rounded, weight: .bold))
            }
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.8)
            .padding(28)
            .frame(maxWidth: 340)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(24)
        }
    }
}
