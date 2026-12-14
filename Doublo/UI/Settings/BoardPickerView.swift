import SwiftUI

/// Tahta seçimi: dünyanın kendi tahtası, altın tahta (bütün yıldızlarla ya da Doublo Pro ile) ve kozmetik tahtalar
/// (tahta paketi ya da Doublo Pro ile). Açık olmayan her tahta kilitli görünür, gizlenmez. Seçilen tahta bütün
/// dünyalarda kullanılır.
struct BoardPickerView: View {
    let app: AppModel

    private struct Option: Identifiable {
        let id: String
        let image: String
        let title: LocalizedStringKey
        let locked: Bool
        /// Kilitliyken adın altında yazan açılma koşulu.
        var requirement: LocalizedStringKey?
    }

    private var options: [Option] {
        let worldBoard = app.worlds.first?.board.background ?? ""
        var list = [
            Option(id: "world", image: worldBoard, title: "board.world", locked: false),
            Option(id: "golden", image: "board_golden", title: "board.golden", locked: !app.goldenBoardAvailable,
                   requirement: "board.golden.requirement \(app.store.maxStars)")
        ]
        for name in app.config.store.cosmeticBoards {
            // Anahtar önce düz metin olmalı: doğrudan yazılırsa SwiftUI "board.%@" arar ve adı bulamaz.
            let titleKey: String = "board.\(name)"
            list.append(Option(id: name, image: "board_\(name)", title: LocalizedStringKey(titleKey),
                               locked: !app.purchases.boardsUnlocked))
        }
        return list
    }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14, alignment: .top), count: 2)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(options) { option in
                    cell(option)
                }
            }
            .padding(20)
            if !app.purchases.boardsUnlocked {
                Text("board.locked.footer")
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
        }
        .navigationTitle(Text("settings.board"))
    }

    private func cell(_ option: Option) -> some View {
        let selected = option.id == app.selectedBoardID
        return Button {
            guard !option.locked else { return }
            app.settings.boardChoice = option.id
            app.audio.tap()
        } label: {
            VStack(spacing: 8) {
                Image(option.image)
                    .resizable()
                    .scaledToFit()
                    .grayscale(option.locked ? 0.6 : 0)
                    .opacity(option.locked ? 0.6 : 1)
                    .overlay {
                        if option.locked {
                            Image(systemName: "lock.fill")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                                .padding(14)
                                .background(.black.opacity(0.45), in: Circle())
                        }
                    }
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(selected ? Color.accentColor : .clear, lineWidth: 3))
                HStack(spacing: 4) {
                    if selected { Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.accentColor) }
                    Text(option.title).font(.system(.subheadline, design: .rounded, weight: .semibold))
                }
                .foregroundStyle(option.locked ? .secondary : .primary)
                if option.locked, let requirement = option.requirement {
                    Text(requirement)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .buttonStyle(.plain)
        // `disabled` yazıyı da soldururdu; kilitli tahtanın adı ve koşulu okunaklı kalsın.
        .allowsHitTesting(!option.locked)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityValue(option.locked ? Text("daily.locked") : Text(verbatim: ""))
    }
}
