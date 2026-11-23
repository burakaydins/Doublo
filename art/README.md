# Doublo görsel üretici

Final stil: **H** (yumuşak 3D, sade yüzlü).

```bash
cd art
python3 export.py            # katmanlar + PNG @2x/@3x + Xcode asset catalog + önizleme sayfası
python3 export.py --svg-only # sadece SVG katmanları ve önizleme (Chrome gerekmez)
STYLE=H OUT=0 python3 gen.py # eski stil testi sayfası (index.html)
```

- `gen.py`: karakterleri SVG olarak çizer. Stil kuralları fonksiyonlarda parametre olarak durur.
- `export.py`: her karakteri belge 5.3'teki katmanlara ayırır (gövde, gözler, 4 ağız, yaprak/taç),
  kurulu Google Chrome ile görünmez modda PNG'ye çevirir (@3x), `sips` ile @2x'e küçültür ve
  `Doublo/Resources/Art.xcassets/Characters/<karakter>/` altına yazar. Her karakterin pivot noktaları
  `anchors.dataset/anchors.json` içindedir.
- `preview_layers_template.html`: katman ve ifade önizleme sayfasının şablonu (çıktı: `out/preview_layers.html`).
- `template.html`: ilk stil testi sayfasının şablonu.
- `svg/`: onaylanan stil testindeki Meyve dünyası karakterleri (referans).

Çıktılar (`out/`) Git'e girmez; asset catalog'daki PNG'ler girer.
