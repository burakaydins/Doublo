import SwiftUI

/// Son seviyeye (taçlı karakter) ilk ulaşınca gösterilir. Oyuncu "Devam et" ile oynamayı sürdürür.
struct WinView: View {
    let character: WorldDefinition.Character?
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 16) {
                if let character {
                    CharacterPortrait(character: character, expression: .joy)
                        .frame(width: 150, height: 150)
                        .accessibilityHidden(true)
                }
                Text("win.title")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .multilineTextAlignment(.center)
                Button(action: onContinue) {
                    Text("win.continue")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .font(.system(.title3, design: .rounded, weight: .bold))
            }
            .padding(28)
            .frame(maxWidth: 340)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(24)
        }
    }
}
