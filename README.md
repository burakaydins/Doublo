# Doublo

**Double It: Doublo** — sayılar yerine sevimli karakterlerle oynanan iOS birleştirme bulmacası. 2048 kurallarıyla oynanır: tahtayı kaydır, iki aynı karakteri buluştur, bir üst karaktere dönüşsünler. Her dünyanın 11 karakteri var; zirvede taçlı şampiyon bekliyor.

- 20 dünya, 220 karakter, her dünyaya özel tahta, efekt ve canlı arka plan
- Yıldızlarla açılan dünya haritası, koleksiyon albümü, günlük görevler ve günlük hediye
- Game Center: 21 sıralama, 23 başarım
- iCloud (CloudKit) ile cihazlar arası eşitleme, hesap ya da giriş yok
- Kodla üretilen ses efektleri ve dünyaya göre değişen arka plan müziği
- 11 dil: İngilizce, Türkçe, Almanca, İspanyolca, Fransızca, İtalyanca, Portekizce (Brezilya), Japonca, Korece, Çince (Basitleştirilmiş ve Geleneksel)
- Tek seferlik satın almalar (Doublo Pro, Tahta Paketi, Reklamsız) ve AdMob reklamları

## Gereksinimler

- Xcode 26 ve iOS 17 ya da üstü (yalnızca iPhone)
- Çizimler için Python 3 ve Pillow

## Proje yapısı

| Yol | İçerik |
|---|---|
| `Doublo/` | Uygulama: SwiftUI arayüz, SpriteKit oyun sahnesi, servisler (kayıt, iCloud, satın alma, reklam, ses, Game Center) |
| `Packages/GameCore/` | Saf Swift oyun mantığı (yerel Swift paketi, arayüzden bağımsız) |
| `Doublo/Resources/GameConfig.json` | Eşikler, süreler, ödüller, reklam aralıkları; kodda sabit sayı yok |
| `Doublo/Resources/Localizable.xcstrings` | Ekrandaki bütün metinler (11 dil) |
| `art/` | Karakter ve tahta çizimlerini üreten Python betikleri |
| `store/` | App Store metinleri, ekran görüntüsü betikleri, gizlilik ve destek sayfalarının kaynağı |
| `scripts/` | Metin denetimi, ekran görüntüsü çekimi, Game Center başarımlarını yükleme |
| `docs/DOUBLO.md` | Tasarım belgesi: kurallar, dünyalar, ekonomi, yayın planı |

## Komutlar

```bash
# Oyun mantığı testleri
cd Packages/GameCore && swift test

# Uygulamayı simülatör için derle
xcodebuild -project Doublo.xcodeproj -scheme Doublo -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build

# Bir dünyanın karakter kontrol sayfası
cd art && python3 sheet.py <dünya>

# Çizimleri oyuna aktar
cd art && python3 export.py --world <dünya>

# Mağaza ekran görüntüleri (11 dil)
scripts/screenshots.sh

# Mağaza metinlerini üret
python3 store/metadata_source.py
```

## Bağlantılar

- Destek: https://burakaydins.github.io/doublo-site/support.html
- Gizlilik politikası: https://burakaydins.github.io/doublo-site/privacy.html
