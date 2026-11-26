import SwiftUI

/// Oyunun adı, harf harf renkli: her harf tahtadaki ayrı bir karakter gibi kendi renginde ve hafif eğik durur
/// (ikonun köşelerindeki renkli karakterlerle aynı fikir). Altındaki beyaz gölge harflere çıkartma kalınlığı verir.
struct Wordmark: View {
    let text: String
    let colors: [Color]
    /// Yazı boyutu: üst çubukta `.title`, hediye sayfasında daha büyük.
    var style: Font.TextStyle = .title

    private static let tiltDegrees = 4.0
    private static let bob: CGFloat = 1.5

    var body: some View {
        let letters = Array(text)
        HStack(spacing: 0) {
            ForEach(Array(letters.enumerated()), id: \.offset) { index, letter in
                let even = index.isMultiple(of: 2)
                Text(String(letter))
                    .foregroundStyle(colors.isEmpty ? Color.primary : colors[index % colors.count])
                    .rotationEffect(.degrees(even ? -Self.tiltDegrees : Self.tiltDegrees))
                    .offset(y: even ? -Self.bob : Self.bob)
            }
        }
        .font(.system(style, design: .rounded, weight: .black))
        .shadow(color: .white.opacity(0.9), radius: 0, x: 0, y: 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: text))
        .accessibilityAddTraits(.isHeader)
    }
}
