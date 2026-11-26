#if DEBUG
import GameCore
import SwiftUI

/// Yalnızca geliştirme sürümü: oyundaki bütün sesleri telefonda dinlemek için. Yayına girmez; metinler bu yüzden
/// çevrilmez. Üstte tını seçilir (her dünya bir tınıyla çalar), altta her ses ne zaman çaldığıyla birlikte listelenir.
struct SoundPreviewView: View {
    let app: AppModel
    @State private var timbre: String

    init(app: AppModel) {
        self.app = app
        _timbre = State(initialValue: app.config.audio.defaultTimbre)
    }

    /// Tını adları ve kısa tarifleri (ad `GameConfig.json` → `audio.timbres` anahtarı).
    private static let timbreInfo: [String: (title: String, detail: String)] = [
        "kalimba": ("Kalimba", "Tatlı, yuvarlak, parmakla çalınan tel sesi."),
        "marimba": ("Marimba", "Sıcak, tahta tuşlu vurmalı ses."),
        "bell": ("Çan", "Parıltılı, uzun çınlayan; hafif koro."),
        "drop": ("Damla", "Perdesi yukarı kayan su damlası."),
        "hollow": ("Oyuk", "Bir oktav pes, yumuşak atak, hafif gizemli."),
        "chip": ("Çip", "Sevimli, eski oyun konsolu bip'i."),
        "wood": ("Tahta", "Kısa, kalın tahta vuruşu.")
    ]

    /// Bir ses: ad, ne zaman çaldığı, çalma işi.
    private struct Sound {
        let title: String
        let detail: String
        let play: () -> Void
    }

    private var sounds: [Sound] {
        let audio = app.audio
        return [
            Sound(title: "Birleşme gamı",
                  detail: "Seviye 2'den 11'e her birleşmenin notası sırayla. Karakter büyüdükçe nota tizleşir.",
                  play: { scale() }),
            Sound(title: "Aynı anda üç birleşme",
                  detail: "Tek kaydırmada birden çok birleşme olunca notalar küçük bir akor gibi art arda çalar.",
                  play: { audio.merges(levels: [3, 5, 7]) }),
            Sound(title: "Yıldız", detail: "Dünyada yeni yıldız kazanılınca: yükselen üç nota.", play: { audio.starEarned() }),
            Sound(title: "Taç", detail: "Son seviye (taçlı karakter) oluşunca: arpej ve akorla biten kutlama.", play: { audio.fanfare() }),
            Sound(title: "Yeni dünya",
                  detail: "Yeni dünya açılınca ya da altın tahta kazanılınca: hızlı, parlak arpej.",
                  play: { audio.worldUnlocked() }),
            Sound(title: "Oyun sonu",
                  detail: "Tahta dolup hamle kalmayınca: yumuşak, alçalan, üzmeyen üç nota.",
                  play: { audio.gameOver() }),
            Sound(title: "Geri al", detail: "Geri al kullanılınca: inen iki kısa nota.", play: { audio.undo() }),
            Sound(title: "Kaydırma",
                  detail: "Her kaydırmada: çok hafif bir \"fıs\". Perdesi yok, her dünyada aynı.",
                  play: { audio.swipe() }),
            Sound(title: "Menü tıkı", detail: "Alt menü düğmelerinde: kısa, yumuşak tık. Her dünyada aynı.", play: { audio.tap() })
        ]
    }

    private var names: [String] { app.config.audio.timbres.keys.sorted() }

    private func worlds(for name: String) -> String {
        let list = app.worlds.filter { (app.config.audio.worldTimbres[$0.sfxSet] ?? app.config.audio.defaultTimbre) == name }
            .map { String(localized: String.LocalizationValue($0.nameKey)) }
        return list.isEmpty ? "Hiçbir dünyada kullanılmıyor (harita ve menüler)." : list.joined(separator: ", ")
    }

    var body: some View {
        Form {
            Section {
                Text(verbatim: "Sesler kodla üretilir; ses dosyası yok. Her dünya bir tınıyla çalar. "
                     + "Bir tını seç, aşağıdaki seslere dokunup dinle. "
                     + "iPhone sessizdeyse ya da Ayarlar'da \"Ses efektleri\" kapalıysa ses çıkmaz.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section {
                Picker(selection: $timbre) {
                    ForEach(names, id: \.self) { name in
                        Text(verbatim: Self.timbreInfo[name]?.title ?? name).tag(name)
                    }
                } label: {
                    Text(verbatim: "Tını")
                }
                .pickerStyle(.navigationLink)
                VStack(alignment: .leading, spacing: 4) {
                    Text(verbatim: Self.timbreInfo[timbre]?.detail ?? "")
                    Text(verbatim: "Dünyalar: " + worlds(for: timbre))
                        .foregroundStyle(.secondary)
                }
                .font(.footnote)
            } header: {
                Text(verbatim: "1. Tınıyı seç")
            }

            Section {
                ForEach(sounds.indices, id: \.self) { index in
                    let sound = sounds[index]
                    Button(action: sound.play) {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "play.circle.fill")
                                .font(.title2)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: sound.title).font(.headline)
                                Text(verbatim: sound.detail)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
            } header: {
                Text(verbatim: "2. Dinle")
            } footer: {
                Text(verbatim: "Ayarlar GameConfig.json → audio: tınılar (timbres), dünya eşlemesi (worldTimbres), "
                     + "olay sesleri (events), ses yüksekliği (volume) ve yankı (reverbWetDry).")
            }
        }
        .navigationTitle(Text(verbatim: "Ses denemesi"))
        .onChange(of: timbre, initial: true) { _, name in app.audio.setTimbre(named: name) }
    }

    private func scale() {
        Task {
            for level in 2...app.config.rules.maxLevel {
                app.audio.merges(levels: [level])
                try? await Task.sleep(for: .milliseconds(260))
            }
        }
    }
}
#endif
