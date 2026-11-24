"""Dünya 19: Cadılar. (mısır şekeri) 🕯️ 🦇 🕷️ 🕸️ 🎃 👻 💀 🧙 🧛 🧟

Belge 4 notu: 💀 ve 🧟 4+ yaş için sevimli, korkutucu değil. Tahta koyu: karakterler açık renkli ve kenarlı.
🍬 Tatlılar'da da var: burada mısır şekeri (cadılar bayramı şekeri).
"""
import math

from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

SKIN = '#f2c7a0'


def candy_corn(expr):
    body = path('M128 30 C 150 30, 214 160, 212 196 C 210 226, 46 226, 44 196 C 42 160, 106 30, 128 30Z')
    bands = clipped('bd', flat('<rect x="0" y="0" width="256" height="96"/>', '#fff8e1') + flat('<rect x="0" y="96" width="256" height="70"/>', '#ffa726'))
    return shaded('bd', body, '#ffd54f') + bands + outline(body, '#ffd54f') + shine(110, 70, 8, 5) + face(128, 178, 2.0, expr)


def candle(expr):
    c = '#ffe0b2'
    body = '<rect x="82" y="96" width="92" height="132" rx="20"/>'
    drip = flat(path('M82 116 C 82 96, 174 96, 174 116 Q160 130 150 116 Q140 140 128 118 Q114 136 104 116 Q92 130 82 116Z'), '#fff3e0')
    holder = shaded('hl', ell(128, 228, 72, 16), '#b0bec5')
    flame = extra('light', 128, 90, flat(path('M128 34 Q152 66 128 92 Q104 66 128 34Z'), '#ffb74d') + flat(path('M128 56 Q140 72 128 88 Q116 72 128 56Z'), '#fff59d'))
    return flame + holder + shaded('bd', body, c) + drip + shine(100, 132, 8, 5) + face(128, 160, 1.9, expr)


def bat(expr):
    c = '#7e57c2'
    wing = lambda d: extra('wing', 128 + d * 40, 124, shaded(f'w{d}', path(  # noqa: E731
        f'M{128 + d * 40} 104 C {128 + d * 90} 70, {128 + d * 124} 96, {128 + d * 122} 140 C {128 + d * 106} 130, {128 + d * 96} 150, {128 + d * 84} 140 '
        f'C {128 + d * 74} 156, {128 + d * 56} 150, {128 + d * 40} 150Z'), shade(c, -.06)))
    ears = shaded('ea', path('M92 84 L96 40 L118 74Z') + path('M164 84 L160 40 L138 74Z'), c)
    body = circ(128, 128, 54)
    return wing(-1) + wing(1) + ears + shaded('bd', body, c) + shine(108, 102, 9, 5) + face(128, 132, 1.9, expr)


def spider(expr):
    c = '#5c6bc0'
    legs = ''.join(line(f'M{128 + d * 40} {y} Q{128 + d * 90} {y - 30} {128 + d * 110} {y + 20}', '#9fa8da', 8)  # koyu zeminde görünsün
                   for d in (-1, 1) for y in (110, 130, 150, 170))
    thread = line('M128 0 L128 70', '#cfd8dc', 3, .8)
    body = circ(128, 140, 60)
    return thread + legs + shaded('bd', body, c) + shine(106, 112, 10, 6) + face(128, 146, 2.0, expr)


def web(expr):
    rings = ''.join(f'<circle cx="128" cy="128" r="{r}" fill="none" stroke="#e1e6ef" stroke-width="4" opacity=".85"/>' for r in (40, 70, 100))
    spokes = ''.join(line(f'M128 128 L{128 + 110 * math.cos(a):.0f} {128 + 110 * math.sin(a):.0f}', '#e1e6ef', 4, .85) for a in [k * math.pi / 4 for k in range(8)])
    center = circ(128, 128, 36)
    return spokes + rings + shaded('bd', center, '#b39ddb') + shine(114, 112, 7, 4) + face(128, 132, 1.5, expr)


def pumpkin(expr):
    c = '#fb8c00'
    # Sabit turuncular: shade() tonu kırmızıya kaydırıyordu.
    lobes = ''.join(shaded(f'l{i}', ell(x, 150, rx, 74), col) for i, (x, rx, col) in enumerate([(72, 52, '#f57c00'), (184, 52, '#f57c00'), (128, 64, c)]))
    stem = flat(path('M118 76 Q116 50 132 40 L140 46 Q128 56 134 78Z'), '#6d4c41')
    leaf_ = extra('leaf', 140, 56, flat(path('M140 56 Q170 36 186 56 Q164 70 140 56Z'), '#66bb6a'))
    return stem + leaf_ + lobes + shine(106, 112, 11, 6) + face(128, 156, 2.0, expr)


def ghost(expr):
    c = '#fafafa'
    body = path('M60 128 C 60 70, 92 40, 128 40 C 164 40, 196 70, 196 128 L196 220 Q180 206 166 222 Q150 206 136 222 Q120 206 104 222 Q90 206 74 222 Q66 210 60 220Z')
    arms = extra('wing', 128, 140, shaded('a1', ell(54, 150, 18, 12, -30), c) + shaded('a2', ell(202, 150, 18, 12, 30), c))
    return arms + shaded('bd', body, c) + outline(body, c, 3, .5) + flat(ell(96, 156, 12, 7) + ell(160, 156, 12, 7), '#f8bbd0', .6) + shine(98, 74, 12, 7) + face(128, 130, 2.1, expr)


def skull(expr):
    """Sevimli kafatası (belge: korkutucu değil): yuvarlak hatlı, pembe yanaklı, küçük burun."""
    c = '#f5f2ea'
    head = path('M128 40 C 184 40, 214 82, 210 128 C 208 158, 192 172, 176 178 L176 206 C 176 218, 80 218, 80 206 L80 178 C 64 172, 48 158, 46 128 C 42 82, 72 40, 128 40Z')
    nose = flat(path('M128 150 L120 162 L136 162Z'), '#9e8f8a')
    cheeks = flat(ell(84, 150, 14, 8) + ell(172, 150, 14, 8), '#f8bbd0', .7)
    teeth = ''.join(line(f'M{x} 188 L{x} 210', '#d7cfc4', 3) for x in (106, 128, 150))
    bow = extra('fin', 164, 54, flat(path('M164 54 L190 40 L190 68Z') + path('M164 54 L138 40 L138 68Z'), '#ab47bc') + flat(circ(164, 54, 7), '#ce93d8'))
    return shaded('bd', head, c) + nose + cheeks + teeth + bow + shine(96, 74, 12, 7) + face(128, 124, 2.0, expr, mouth_at=(128, 176))


def wizard(expr):
    robe = shaded('rb', path('M60 240 C 60 196, 90 172, 128 172 C 166 172, 196 196, 196 240Z'), '#5e35b1')
    head = circ(128, 128, 54)
    hat = shaded('ht', path('M64 104 L128 6 L192 104Z'), '#7e57c2') + flat('<rect x="48" y="94" width="160" height="20" rx="10"/>', '#5e35b1')
    stars = extra('light', 110, 60, flat(circ(110, 60, 6) + circ(148, 40, 5), '#ffe066'))
    hair = flat(path('M74 112 Q70 160 88 176 L96 120Z') + path('M182 112 Q186 160 168 176 L160 120Z'), '#8d6e63')
    return robe + hair + shaded('hd', head, SKIN) + hat + stars + shine(108, 126, 9, 5) + face(128, 138, 1.8, expr)


def vampire(expr):
    cape = shaded('cp', path('M30 240 L60 150 L128 180 L196 150 L226 240Z'), '#c62828') + flat(path('M60 150 L40 108 L100 160Z') + path('M196 150 L216 108 L156 160Z'), '#b71c1c')
    head = circ(128, 126, 58)
    hair = clipped('hd', flat(path('M60 110 C 70 60, 186 60, 196 110 L128 92Z'), '#37474f'))
    fangs = flat(path('M116 168 L120 180 L124 168Z') + path('M132 168 L136 180 L140 168Z'), '#fafafa')
    return cape + shaded('hd', head, '#f6e3d6') + hair + fangs + shine(102, 104, 9, 5) + face(128, 136, 1.9, expr, mouth_at=(128, 160))


def zombie(expr):
    """Sevimli zombi (belge: korkutucu değil): yeşilimsi ten, yara bandı, dağınık saç."""
    c = '#a5d6a7'
    shirt = shaded('sh', path('M54 240 C 54 198, 88 176, 128 176 C 168 176, 202 198, 202 240Z'), '#7986cb')
    arms = extra('wing', 128, 196, line('M70 206 L30 186', '#a5d6a7', 22) + line('M186 206 L226 186', '#a5d6a7', 22))
    head = circ(128, 120, 64)
    hair = flat(path('M70 92 Q80 52 104 66 Q114 44 132 62 Q150 42 162 66 Q184 56 186 92 Q160 76 128 84 Q96 76 70 92Z'), '#5d4037')
    bandage = flat('<rect x="150" y="96" width="34" height="14" rx="4" transform="rotate(-25 167 103)"/>', '#fff3e0') + line('M160 98 L164 108 M170 94 L174 104', '#d7ccc8', 2)
    return (arms + shirt + shaded('hd', head, c) + hair + bandage + shine(98, 98, 10, 6) + face(122, 128, 1.9, expr)
            + crown(128, 58, .8))


CHARS = [('Mısır şekeri', candy_corn), ('Mum', candle), ('Yarasa', bat), ('Örümcek', spider), ('Örümcek ağı', web),
         ('Bal kabağı', pumpkin), ('Hayalet', ghost), ('Kafatası', skull), ('Büyücü', wizard), ('Vampir', vampire), ('Zombi', zombie)]
