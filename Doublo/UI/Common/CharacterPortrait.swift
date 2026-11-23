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
                layer(expression.eyesLayer)
                layer(expression.mouthLayer)
                ForEach(anchors.extras.filter { !$0.isBehindBody }, id: \.name) { layer($0.name) }
            }
            .aspectRatio(1, contentMode: .fit)
        } else {
            Text(character.placeholder)
                .font(.system(size: 96))
        }
    }

    private func layer(_ name: String) -> some View {
        Image("\(character.asset)/\(name)")
            .resizable()
            .scaledToFit()
    }
}
