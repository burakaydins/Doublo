"""Onay için dünya önizleme sayfası (belge 5.4: çiz → yayınla → onayla → dışa aktar).

    python3 preview_worlds.py animal sea space     # out/preview_worlds.html
"""
import json
import os
import sys

os.environ.setdefault('STYLE', 'H')
os.environ.setdefault('OUT', '0')
import worlds  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
WORLD_FILES = os.path.join(HERE, '..', 'Doublo', 'Resources', 'Worlds')
NAMES_TR = {'animal': 'Hayvanlar', 'sea': 'Deniz', 'space': 'Uzay', 'evolution': 'Evrim', 'stoneage': 'Taş Devri',
            'transport': 'Ulaşım', 'sweets': 'Tatlılar', 'fastfood': 'Fast Food', 'plants': 'Bitkiler', 'birds': 'Kuşlar',
            'weather': 'Hava', 'sports': 'Spor', 'treasure': 'Hazine', 'buildings': 'Binalar', 'music': 'Müzik',
            'faces': 'Suratlar', 'winter': 'Kış', 'witches': 'Cadılar', 'tech': 'Teknoloji', 'fruit': 'Meyve'}


# Dünyaya özel, kullanıcıya sorulan notlar (önizlemede karakterlerin altında görünür).
NOTES = {
    'stoneage': 'Soru: Belge 🦖 (T-rex) için Evrim ile Taş Devri\'nde tekrar ettiğini söylüyor. Taş Devri\'nin 9. seviyesine '
                'onun yerine kılıç dişli kaplan çizdim. Uygun mu, yoksa T-rex mi kalsın?',
    'faces': 'Not: Oyundaki yüz katmanı (4 ifade) herkeste aynı. Bu yüzden karakterleri yüzle değil ayrıntılarla ayırdım: '
             'renk seviyeyle soluk sarıdan altına koyulaşıyor, sonra yanak, kaş, çil, gözyaşı, parti şapkası, yıldızlar, '
             'güneş gözlüğü geliyor. Havalı\'nın gözleri koyu camın arkasında kalıyor, ağzı görünüyor.',
    'winter': 'Soru: Belge 🎄 ve 🎅\'nin kültürel olarak nötr kalmasını istiyor. 🎄 yerine süssüz karlı çam, 🎅 yerine taçlı '
              'kutup ayısı çizdim; uygun mu?',
    'witches': 'Not: Kafatası ve zombi belgedeki gibi sevimli (pembe yanak, fiyonk, yara bandı), korkutucu değil. '
               '🍬 Tatlılar\'da da var; burada mısır şekeri.',
    'tech': 'Not: Telefon, saat ve bilgisayarlarda logo yok, hiçbir markaya benzemiyorlar.',
    'treasure': 'Soru: Belgede 9. seviye 📿 (tespih). Dini bir eşya olduğu için yerine inci kolye çizdim; uygun mu? '
                'Ayrıca 🪨 Taş Devri\'nde de var, burada altın damarlı cevher taşı oldu. Para ve kartlarda gerçek para birimi '
                'ya da marka yok, simge yerine yıldız var.',
    'buildings': 'Not: 🛖 Taş Devri\'nde, 🏰 Hazine\'de de var. Burada kulübe yerine kütük ev, şato yerine gri taş kale çizdim; '
                 'Hazine\'nin şatosu altın çatılı masal şatosu.',
    'weather': 'Not: ☀️ Uzay dünyasında da var. Buradaki güneşi aynısı olmasın diye yumuşak dalgalı ışınlı ve daha sıcak '
               'turuncu tonda çizdim; ışınlar yavaşça döner.',
    'birds': 'Not: Kuşlarda gaga ağzın yerini tutuyor; ağız gaganın üstüne oturduğu için sevinçte gaga açılmış gibi görünür.',
    'transport': 'Not: Lokomotifin yüzü önde değil kabin yanında; önü yüzlü lokomotif bilinen bir çizgi film karakterini andırır. '
                 'Tekerlekler oyunda yavaşça döner.',
}


def palette(world):
    for name in os.listdir(WORLD_FILES):
        if name.endswith(f'_{world}.json'):
            return json.load(open(os.path.join(WORLD_FILES, name)))['board']['palette']
    return {'bg': '#fff7ea', 'accent': '#c8915a'}


def is_dark(hex_color):
    r, g, b = (int(hex_color.lstrip('#')[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return .2126 * r + .7152 * g + .0722 * b < .5


def main(names):
    data = []
    for w in names:
        pal = palette(w)
        dark = is_dark(pal['bg'])
        chars = [{'name': n, **{e: worlds.svg(fn, e, f'_{w}{i}{e}') for e in ('happy', 'joy', 'wow', 'worried')}}
                 for i, (n, fn) in enumerate(worlds.load(w))]
        data.append({'id': w, 'name': NAMES_TR.get(w, w), 'bg': pal['bg'], 'accent': pal['accent'],
                     'cell': '#2b2450' if dark else '#fffdf8', 'dark': dark, 'chars': chars,
                     'note': NOTES.get(w)})
    tpl = open(os.path.join(HERE, 'preview_worlds_template.html'), encoding='utf-8').read()
    out = os.path.join(HERE, 'out', 'preview_worlds.html')
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, 'w', encoding='utf-8').write(tpl.replace('/*DATA*/', 'const DATA=' + json.dumps(data, ensure_ascii=False) + ';'))
    print(out, os.path.getsize(out) // 1024, 'KB')


if __name__ == '__main__':
    main(sys.argv[1:])
