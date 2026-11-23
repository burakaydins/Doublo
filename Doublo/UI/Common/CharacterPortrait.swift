import SwiftUI

/// Bir karakterin SwiftUI'da durağan görüntüsü (katmanlar üst üste). Çizimi yoksa emoji gösterilir.
struct CharacterPortrait: View {
    let character: WorldDefinition.Character
    var expression: Expression = .happy

    var body: some View {
        let library = CharacterArtLibrary.shared
        if library.hasArt(asset: character.asset), let anchors = library.anchors(asset: character.asset) {
            ZStack {
                ForEach(anchors.extras.filter(\.isBehindBody), id: \.name) { layer($0.name) }
                layer("body")
                // Öndeki parçalar gövdenin üstünde, yüzün altında (oyundaki sırayla aynı).
                ForEach(anchors.extras.filter { !$0.isBehindBody }, id: \.name) { layer($0.name) }
                layer(expression.eyesLayer)
                layer(expression.mouthLayer)
            }
            .aspectRatio(1, contentMode: .fit)
        } else {
            // Yer tutucu emoji, bulunduğu alana sığacak boyutta.
            GeometryReader { geometry in
                Text(character.placeholder)
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.8))
                    .frame(width: geometry.size.width, height: geometry.size.height)
            }
            .aspectRatio(1, contentMode: .fit)
        }
    }

    private func layer(_ name: String) -> some View {
        Image("\(character.asset)/\(name)")
            .resizable()
            .scaledToFit()
    }
}
