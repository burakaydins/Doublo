import SwiftUI

/// Haritadan açılan sayfaların (Görevler, Hediye, Albüm, Ayarlar) zemini: oyuncunun geldiği (en son açılan) dünyanın
/// kendi zemin rengi, üstte o dünyanın vurgu renginden hafif bir ton (başlık bölgesini içerikten ayırır) ve köşede
/// dünyanın taçlı karakterinin soluk silueti. Sayfa, oyuncunun bulunduğu dünyanın parçası gibi durur.
/// Hareket yok: sayfa okunacak bir yer, animasyon haritada kalır.
struct SheetBackground: View {
    let world: WorldDefinition?

    private static let washOpacity = 0.22
    private static let motifSize: CGFloat = 240
    private static let motifOpacity = 0.12
    private static let motifAngle = -12.0

    var body: some View {
        let palette = world?.board.palette
        ZStack(alignment: .bottomTrailing) {
            Color(hex: palette?.bg ?? "#FFFFFF")
            LinearGradient(
                colors: [Color(hex: palette?.accent ?? "#888888").opacity(Self.washOpacity), .clear],
                startPoint: .top, endPoint: .center
            )
            if let crowned = world?.characters.last {
                CharacterPortrait(character: crowned)
                    .frame(width: Self.motifSize, height: Self.motifSize)
                    .rotationEffect(.degrees(Self.motifAngle))
                    .opacity(Self.motifOpacity)
                    .offset(x: Self.motifSize * 0.2, y: Self.motifSize * 0.12)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Sayfaya dünya zeminini verir. Liste ve form satırları sistemin kart rengiyle kalır (okunurluk);
/// düğme ve anahtarlar dünyanın vurgu rengini alır (tek vurgu); koyu zeminli dünyalarda yazılar açık renge döner.
struct WorldSheetStyle: ViewModifier {
    let world: WorldDefinition?

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .tint(Color(hex: world?.board.palette.accent ?? "#888888"))
            .presentationBackground { SheetBackground(world: world) }
            .environment(\.colorScheme, Color.isDark(hex: world?.board.palette.bg ?? "#FFFFFF") ? .dark : .light)
    }
}

extension View {
    func worldSheetStyle(_ world: WorldDefinition?) -> some View {
        modifier(WorldSheetStyle(world: world))
    }
}
