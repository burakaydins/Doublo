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
- `Doublo/Resources/Localizable.xcstrings`: ekrandaki her metin buradan gelir.
- `art/gen.py`: karakter üretici (SVG). Çalıştırma: `cd art && STYLE=H OUT=0 python3 gen.py`
- `docs/DOUBLO.md`: tasarım belgesi.

## Komutlar
- GameCore testleri: `cd Packages/GameCore && swift test`
- Uygulamayı derle: `xcodebuild -project Doublo.xcodeproj -scheme Doublo -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build`
- Lint: `swiftlint` (Homebrew ile kurulur)

## Kimlikler
- Bundle ID: `com.burakaydin.doublo`
- App Store adı: "Double It: Doublo", alt başlık: "Merge Puzzle Worlds", ana ekran adı: "Doublo"
