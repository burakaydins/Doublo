"""Dünya 17: Suratlar. 😐 🙂 😊 😃 😄 😁 😆 🤣 🥳 🤩 😎

Belge 4 notu: bu dünya zaten yüzlerden oluşuyor. Oyundaki yüz katmanı (dört ifade) herkeste aynı olduğu için
karakterler yüzle değil gövdedeki ayrıntılarla ayrışır: renk seviyeyle soluk sarıdan altına koyulaşır, sonra
yanak, kaş, çil, gözyaşı, parti şapkası, yıldızlar ve güneş gözlüğü gelir.
"""
from kit import GOLD, circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

TONES = ['#fff3b0', '#ffec8a', '#ffe36a', '#ffd84d', '#ffcd38', '#ffc22a', '#ffb81f', '#ffad18', '#ffa312', '#ff9a10', '#ffb300']


def base(i, expr, extras_back='', extras_front='', u=2.3, tilt=0):
    c = TONES[i]
    body = circ(128, 136, 92)
    rotate = f' transform="rotate({tilt} 128 136)"' if tilt else ''
    return (extras_back + f'<g{rotate}>' + shaded('bd', body, c) + shine(90, 92, 15, 9) + extras_front
            + face(128, 140, u, expr) + '</g>')


def cheeks(alpha=.55):
    return flat(ell(78, 164, 16, 9) + ell(178, 164, 16, 9), '#ff8aa0', alpha)


def brows():
    return line('M88 108 Q102 98 116 106', '#8d5a2b', 5) + line('M140 106 Q154 98 168 108', '#8d5a2b', 5)


def neutral(expr):
    return base(0, expr)


def slight(expr):
    # Başın üstünde kıvrık bir perçem (düz yüzden ve utangaçtan ayrışsın).
    curl = extra('leaf', 128, 48, line('M124 50 C 110 14, 156 0, 164 26 C 170 48, 140 52, 140 34', '#e0a82e', 10))
    return base(1, expr) + curl


def blush(expr):
    # Belirgin pembe yanaklar ve üstlerinde utangaçlık çizgileri.
    shy = ''.join(line(f'M{x} 154 l-6 14', '#e57390', 3, .8) for x in (72, 82, 92, 166, 176, 186))
    return base(2, expr, extras_front=cheeks(.8) + shy)


def grin(expr):
    return base(3, expr, extras_front=brows())


def beam(expr):
    return base(4, expr, extras_front=brows() + cheeks(.45))


def freckles(expr):
    dots = flat(''.join(circ(x, y, 3) for x, y in [(70, 158), (82, 168), (92, 156), (164, 156), (174, 168), (186, 158)]), '#c77d2a', .7)
    return base(5, expr, extras_front=dots + brows())


def laughing(expr):
    # Gözyaşları gözlerin dış köşesinde, önde (arkada kalınca görünmüyordu).
    tears = ''.join(extra('light', x, 146, flat(path(f'M{x} 142 q-8 13 0 20 q8 -7 0 -20Z'), '#7ad7ff')) for x in (78, 178))
    return base(6, expr, extras_front=cheeks(.5) + tears)


def rolling(expr):
    tears = ''.join(extra('light', x, y, flat(path(f'M{x} {y} q-10 15 0 24 q10 -9 0 -24Z'), '#7ad7ff')) for x, y in ((40, 96), (220, 170)))
    return base(7, expr, extras_back=tears, extras_front=cheeks(.55), tilt=-18)


def party(expr):
    hat = shaded('ht', path('M150 52 L196 -6 L208 76Z'), '#ab47bc') + flat(circ(196, -4, 10), '#ffe066')
    stripes = flat(path('M162 40 L190 28 L194 42 L170 52Z'), '#ffe066', .9)
    confetti = extra('light', 128, 128, ''.join(
        f'<rect x="{x}" y="{y}" width="10" height="5" rx="2" fill="{col}" transform="rotate({r} {x} {y})"/>'
        for x, y, r, col in [(30, 60, 20, '#ef5350'), (220, 110, -30, '#42a5f5'), (36, 200, 40, '#66bb6a'), (210, 210, -10, '#ab47bc')]))
    return base(8, expr, extras_back=confetti, extras_front=cheeks(.4)) + hat + stripes


def star_struck(expr):
    def star(x, y, r, i):
        import math
        pts = ' '.join(f'{x + (r if k % 2 == 0 else r * .42) * math.cos(math.radians(-90 + k * 36)):.1f},'
                       f'{y + (r if k % 2 == 0 else r * .42) * math.sin(math.radians(-90 + k * 36)):.1f}' for k in range(10))
        return extra('light', x, y, f'<polygon points="{pts}" fill="#fff59d" stroke="#f9a825" stroke-width="2"/>')
    stars = star(36, 70, 18, 0) + star(222, 84, 14, 1) + star(212, 214, 16, 2)
    return base(9, expr, extras_back=stars, extras_front=cheeks(.5) + brows())


def cool(expr):
    # Gözlük gövdenin üstünde, yüzün altında: koyu camda gözler görünmez, ağız görünür.
    glasses = extra('fin', 128, 128, flat(path('M58 116 L120 116 Q118 152 92 152 Q62 150 58 116Z')
                                         + path('M136 116 L198 116 Q194 150 164 152 Q138 152 136 116Z'), '#263238')
                    + line('M58 116 L198 116', '#263238', 7) + line('M70 124 L86 124', '#90a4ae', 4, .8) + line('M148 124 L164 124', '#90a4ae', 4, .8))
    return base(10, expr, extras_front=glasses) + crown(128, 50, .8)


CHARS = [('Düz', neutral), ('Gülümseyen', slight), ('Utangaç', blush), ('Neşeli', grin), ('Gülen', beam), ('Çilli', freckles),
         ('Kahkaha', laughing), ('Gülmekten yuvarlanan', rolling), ('Parti', party), ('Yıldız gözlü', star_struck), ('Havalı', cool)]
