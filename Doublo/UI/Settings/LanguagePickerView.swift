import SwiftUI

/// Uygulama içi dil seçimi. Diller uygulamanın içindeki çevirilerden okunur (11 dil) ve kendi dillerinde yazılır.
/// iOS dili yalnızca açılışta yüklediği için seçilen dil uygulama yeniden açılınca görünür; seçimden sonra bu söylenir.
struct LanguagePickerView: View {
    @State private var selected: String? = LanguageOverride.current
    @State private var isShowingRestart = false

    /// Uygulamadaki çeviriler ("Base" hariç), kendi dillerindeki adlarına göre sıralı.
    private var languages: [(code: String, name: String)] {
        Bundle.main.localizations
            .filter { $0 != "Base" }
            .map { ($0, LanguageOverride.nativeName(of: $0)) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        List {
            row(code: nil, title: Text("settings.language.system"))
            ForEach(languages, id: \.code) { language in
                row(code: language.code, title: Text(verbatim: language.name))
            }
        }
        .navigationTitle(Text("settings.language"))
        .alert(Text("settings.language.restart.title"), isPresented: $isShowingRestart) {
            Button("common.close", role: .cancel) {}
        } message: {
            Text("settings.language.restart.message")
        }
    }

    private func row(code: String?, title: Text) -> some View {
        Button {
            guard code != selected else { return }
            selected = code
            LanguageOverride.set(code)
            isShowingRestart = true
        } label: {
            HStack {
                title.foregroundStyle(.primary)
                Spacer()
                if code == selected {
                    Image(systemName: "checkmark").fontWeight(.semibold)
                }
            }
        }
        .accessibilityAddTraits(code == selected ? .isSelected : [])
    }
}

/// Uygulamanın dilini telefonun dilinden ayırır: iOS'un `AppleLanguages` tercihi bu uygulamaya özel yazılır.
enum LanguageOverride {
    private static let key = "AppleLanguages"
    private static let chosenKey = "settings.languageOverride"

    /// Seçilmiş dil kodu; telefonun dili kullanılıyorsa `nil`.
    static var current: String? { UserDefaults.standard.string(forKey: chosenKey) }

    static func set(_ code: String?) {
        let defaults = UserDefaults.standard
        if let code {
            defaults.set([code], forKey: key)
            defaults.set(code, forKey: chosenKey)
        } else {
            defaults.removeObject(forKey: key)
            defaults.removeObject(forKey: chosenKey)
        }
    }

    /// Dilin kendi dilindeki adı ("Türkçe", "日本語"), baş harfi büyük.
    static func nativeName(of code: String) -> String {
        let locale = Locale(identifier: code)
        let name = locale.localizedString(forIdentifier: code) ?? code
        return name.prefix(1).uppercased(with: locale) + name.dropFirst()
    }
}
