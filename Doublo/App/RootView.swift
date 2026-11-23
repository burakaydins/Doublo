import SwiftUI
import SpriteKit
import GameCore

/// M0 yer tutucu ekranı: SwiftUI içine gömülü boş SpriteKit sahnesi.
struct RootView: View {
    @State private var scene = GameScene(size: CGSize(width: 390, height: 390))

    var body: some View {
        VStack(spacing: 24) {
            Text("app.title")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
            SpriteView(scene: scene, options: [.allowsTransparency])
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal, 24)
        }
    }
}

#Preview {
    RootView()
}
