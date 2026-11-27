import SwiftUI

/// Tahta seçimi: dünyanın kendi tahtası, kazanıldıysa altın tahta ve kozmetik tahtalar (tahta paketi ya da Doublo Pro
/// ile açılır; açık değilse kilitli görünür). Seçilen tahta bütün dünyalarda kullanılır.
struct BoardPickerView: View {
    let app: AppModel

    private struct Option: Identifiable {
        let id: String
        let image: String
        let title: LocalizedStringKey
        let locked: Bool
    }

    private var options: [Option] {
        let worldBoard = app.worlds.first?.board.background ?? ""
        var list = [Option(id: "world", image: worldBoard, title: "board.world", locked: false)]
        if app.store.goldenBoardEarned {
            list.append(Option(id: "golden", image: "board_golden", title: "board.golden", locked: false))
        }
        for name in app.config.store.cosmeticBoards {
            list.append(Option(id: name, image: "board_\(name)", title: LocalizedStringKey("board.\(name)"),
                               locked: !app.purchases.boardsUnlocked))
        }
        return list
    }

    /// `auto` seçimi ekranda altın (kazanıldıysa) ya da dünyanın tahtası olarak işaretlenir.
    private var selectedID: String {
        let choice = app.settings.boardChoice
        guard choice == "auto" else { return choice }
        return app.store.goldenBoardEarned ? "golden" : "world"
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 18) {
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
        let selected = option.id == selectedID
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
                                .shadow(radius: 3)
                        }
                    }
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(selected ? Color.accentColor : .clear, lineWidth: 3))
                HStack(spacing: 4) {
                    if selected { Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.accentColor) }
                    Text(option.title).font(.system(.subheadline, design: .rounded, weight: .semibold))
                }
                .foregroundStyle(option.locked ? .secondary : .primary)
            }
        }
        .buttonStyle(.plain)
        .disabled(option.locked)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityValue(option.locked ? Text("daily.locked") : Text(verbatim: ""))
    }
}
