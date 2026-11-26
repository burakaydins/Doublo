# Doublo

iOS birleştirme bulmacası (2048 kuralları, sayı yerine karakter).

**Tek doğruluk kaynağı: [docs/DOUBLO.md](docs/DOUBLO.md).** Her görevden önce ilgili bölümü oku. Belgede olmayan bir karar gerekiyorsa uydurma: belgenin 15. bölümüne ekle ve kullanıcıya sor. Çalışma kuralları belgenin 17. bölümündedir.

## Çalışma şekli
- Aşama aşama ilerlenir (belge Bölüm 14). Her aşamaya başlamadan önce yapılacakları Türkçe ve sade bir dille listele, kullanıcının onayını al.
- Kullanıcıyla Türkçe konuş.

## Yapı
- `Doublo.xcodeproj`: uygulama hedefi. `Doublo/` klasörü Xcode'a otomatik bağlı (synchronized group). Yeni dosyayı klasöre koymak yeterli.
- `Packages/GameCore`: saf Swift oyun mantığı (yerel Swift paketi). UIKit/SpriteKit içe aktarılmaz.
- `Doublo/Resources/GameConfig.json`: eşikler, süreler, reklam aralıkları, ödüller. Kodda sihirli sayı yok.
- Kayıt: `Doublo/Services/ProgressStore.swift` bütün dünyaların tek kaydıdır (devam eden oyunlar + `PlayerProgress`). Oyun ekranları ve harita buradan okur/yazar.
- Ortam efektleri Core Animation ile yapılır; ikinci bir SpriteKit görünümü açılmaz (telefonda takılmaya yol açtı).
- `Doublo/Resources/Localizable.xcstrings`: ekrandaki her metin buradan gelir.
- Çizimler (`art/`): `kit.py` ortak stil yardımcıları, `worlds/<dünya>.py` her dünyanın 11 karakteri (meyveler `gen.py`'de), `boards.py` tahtalar.
  - Kontrol sayfası: `cd art && python3 sheet.py <dünya>` → `out/sheet_<dünya>.png`
  - Onay önizlemesi: `python3 preview_worlds.py <dünya> ...` → `out/preview_worlds.html` (artifact olarak yayınlanır)
  - Oyuna aktarma: `python3 export.py --world <dünya>` (bellek darsa `PARALLEL=1`), tahtalar: `python3 boards.py`
  - `shade()` sarı/turuncu tonları kırmızıya kaydırır: bu renklerde sabit koyu ton kullan.
- `docs/DOUBLO.md`: tasarım belgesi.

## Komutlar
- GameCore testleri: `cd Packages/GameCore && swift test`
- Uygulamayı derle: `xcodebuild -project Doublo.xcodeproj -scheme Doublo -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build`
- Lint: `swiftlint` (Homebrew ile kurulur)

## Test notları
- Testler sabit sayı yerine gerçek `GameConfig.json`'u okur (`TestSupport.swift`). Yapılandırma değişirse testler de onu kullanır.
- Swift Testing'de `#expect`/`#require` içine durumu değiştiren (mutating) çağrı yazılamaz. Önce bir değişkene ata, sonra kontrol et.

## Kimlikler
- Bundle ID: `com.burakaydin.doublo`
- App Store adı: "Double It: Doublo", alt başlık: "Merge Puzzle Worlds", ana ekran adı: "Doublo"

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
