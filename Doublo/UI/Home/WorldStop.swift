import SwiftUI

/// Haritadaki bir dünya durağı.
struct WorldStop: View {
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
