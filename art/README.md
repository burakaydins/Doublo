# Doublo görsel üretici

Final stil: **H** (yumuşak 3D, sade yüzlü).

```bash
cd art
STYLE=H OUT=0 python3 gen.py   # svg/ klasörüne ve index.html önizlemesine yazar
```

- `gen.py`: Karakterleri SVG olarak çizer. Stil kuralları fonksiyonlarda parametre olarak durur.
- `template.html`: Önizleme sayfası şablonu (karakterler, birleşme denemesi, ifadeler).
- `svg/`: Meyve dünyasının 11 karakteri (01 kiraz → 11 taçlı karpuz).

Not: Script `out/` klasörüne yazar. Bu pakette çıktılar `svg/` klasörüne kopyalandı.
