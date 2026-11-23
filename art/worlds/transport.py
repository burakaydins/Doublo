"""Dünya 7: Ulaşım. 🛴 🚲 🛵 🏍️ 🚗 🚙 🚌 🚚 🚂 ✈️ 🚀

Araçlar sola bakar. Tekerlekler ayrı parçadır (yavaşça döner). Lokomotifin yüzü bilinen bir çizgi film
karakterini andırmasın diye önde değil, kabin yanındadır.
"""
import math

from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

TIRE = '#3b3a46'


def wheel(cx, cy, r, i, hub='#d9dde4', spokes=False):
    inner = flat(circ(cx, cy, r), TIRE) + flat(circ(cx, cy, r * .55), hub) + flat(circ(cx, cy, r * .18), dark(hub, .3))
    if spokes:
        inner = flat(circ(cx, cy, r), TIRE) + flat(circ(cx, cy, r * .86), '#f4f6f9') + ''.join(
            line(f'M{cx} {cy} l{r * .86 * math.cos(a):.1f} {r * .86 * math.sin(a):.1f}', '#9aa5b1', 2.5) for a in [k * math.pi / 4 for k in range(8)]
        ) + flat(circ(cx, cy, r * .14), '#9aa5b1')
    else:
        inner += ''.join(flat(circ(cx + r * .36 * math.cos(a), cy + r * .36 * math.sin(a), r * .07), dark(hub, .3)) for a in [k * math.pi * 2 / 5 for k in range(5)])
    return extra('spin', cx, cy, inner)


def scooter(expr):
    c = '#3fa7d6'
    deck = '<rect x="70" y="186" width="140" height="22" rx="11"/>'
    stem = line('M84 192 L104 64', shade(c, -.1), 14) + line('M84 64 L128 64', '#3b3a46', 12)
    shield = ell(98, 132, 36, 48, 10)
    return (stem + shaded('dk', deck, c) + wheel(82, 214, 24, 0) + wheel(196, 214, 24, 1)
            + shaded('bd', shield, c) + shine(84, 104, 9, 5) + face(98, 134, 1.5, expr))


def bicycle(expr):
    c = '#e5533d'
    frame = (line('M72 186 L120 120 L178 120 L186 186 Z', c, 10) + line('M120 120 L104 92', c, 10)
             + line('M178 120 L172 92', c, 9) + line('M156 92 L188 92', '#3b3a46', 10))
    seat = flat(ell(100, 88, 20, 8), '#3b3a46')
    basket = path('M150 92 L210 92 L202 140 L158 140Z')
    weave = clipped('bk', ''.join(line(f'M{x} 90 L{x - 6} 142', dark('#d9a066', .25), 3, .5) for x in range(158, 212, 12)))
    return (wheel(72, 186, 46, 0, spokes=True) + wheel(186, 186, 46, 1, spokes=True) + frame + seat
            + shaded('bk', basket, '#d9a066') + weave + shine(160, 100, 8, 4) + face(180, 114, 1.5, expr))


def moped(expr):
    c = '#7bc67e'
    body = path('M60 180 C 52 140, 70 108, 104 104 L 122 104 C 116 140, 140 160, 196 156 C 224 154, 232 170, 230 186 L 60 186Z')
    shield = path('M60 186 C 40 150, 52 92, 84 70 L 100 74 C 82 104, 84 150, 104 186Z')
    seat = flat(path('M140 144 C 150 132, 206 130, 214 144Z'), '#6b4226')
    handle = line('M86 72 L70 50', '#3b3a46', 8) + flat(circ(64, 48, 8), '#3b3a46')
    light_ = extra('light', 52, 112, flat(ell(52, 112, 10, 14), '#fff3b0'))
    return (handle + wheel(76, 198, 30, 0) + wheel(198, 198, 30, 1) + shaded('bd', body, c) + seat
            + shaded('sh', shield, c) + light_ + shine(150, 164, 10, 5) + face(76, 138, 1.3, expr))


def motorcycle(expr):
    c = '#e53935'
    body = path('M62 160 C 70 126, 100 112, 140 114 C 176 116, 204 132, 210 160 Z')
    tank = path('M92 130 C 104 98, 168 98, 176 130 C 160 146, 110 146, 92 130Z')
    seat = flat(path('M150 112 C 170 102, 214 106, 222 124 L 168 124Z'), '#3b3a46')
    fork = line('M70 196 L90 108', '#9aa5b1', 8) + line('M90 108 L74 82', '#3b3a46', 8)
    pipe = line('M170 176 L232 176', '#c0c6cf', 10)
    return (pipe + fork + wheel(66, 196, 40, 0) + wheel(196, 196, 40, 1) + shaded('bd', body, shade(c, -.06))
            + seat + shaded('tk', tank, c) + shine(112, 112, 10, 5) + face(134, 126, 1.5, expr))


def car(expr):
    c = '#e53935'
    body = path('M24 184 C 24 156, 40 146, 66 142 L 96 104 C 104 94, 112 90, 128 90 L 172 90 C 188 90, 198 98, 206 110 L 224 142 C 236 146, 240 160, 240 184 Z')
    windows = flat(path('M104 108 L 126 102 L 126 138 L 84 138Z') + path('M140 102 L 168 102 C 180 102, 186 108, 192 118 L 204 138 L 140 138Z'), '#bfe3f7')
    return (shaded('bd', body, c) + windows + wheel(70, 190, 28, 0) + wheel(194, 190, 28, 1)
            + shine(60, 154, 12, 6) + face(150, 162, 1.6, expr))


def suv(expr):
    c = '#1e88e5'
    body = path('M20 194 L 20 132 C 20 116, 30 108, 46 106 L 66 70 C 72 60, 80 56, 92 56 L 214 56 C 228 56, 236 64, 236 80 L 236 194Z')
    windows = flat(path('M74 76 L 96 70 L 120 70 L 120 112 L 56 112Z') + '<rect x="134" y="70" width="40" height="42" rx="6"/>'
                   + '<rect x="186" y="70" width="38" height="42" rx="6"/>', '#bfe3f7')
    rack = flat('<rect x="90" y="44" width="120" height="8" rx="4"/>', '#3b3a46')
    return (rack + shaded('bd', body, c) + windows + wheel(70, 200, 30, 0) + wheel(190, 200, 30, 1)
            + shine(48, 130, 12, 6) + face(72, 150, 1.7, expr))


def bus(expr):
    c = '#fbc02d'
    body = '<rect x="12" y="62" width="234" height="140" rx="26"/>'
    windows = flat(''.join(f'<rect x="{x}" y="80" width="34" height="40" rx="7"/>' for x in (70, 114, 158, 202)), '#bfe3f7')
    front = flat('<rect x="22" y="80" width="38" height="56" rx="8"/>', '#bfe3f7')
    stripe = clipped('bd', flat('<rect x="0" y="146" width="260" height="10"/>', '#e65100', .8))
    return (shaded('bd', body, c) + windows + front + stripe + wheel(64, 204, 26, 0) + wheel(196, 204, 26, 1)
            + shine(40, 76, 12, 6) + face(110, 170, 1.7, expr))


def truck(expr):
    c = '#fb8c00'
    box = '<rect x="96" y="58" width="152" height="140" rx="14"/>'
    cab = path('M14 198 L 14 136 C 14 118, 24 104, 40 100 L 58 84 C 64 78, 70 76, 80 76 L 100 76 L 100 198Z')
    window = flat(path('M44 104 L 62 92 L 90 92 L 90 126 L 36 126Z'), '#bfe3f7')
    return (shaded('bx', box, '#eceff1') + outline(box, '#eceff1') + shaded('cb', cab, c) + window
            + wheel(56, 204, 26, 0) + wheel(150, 204, 26, 1) + wheel(214, 204, 26, 2)
            + shine(26, 132, 9, 5) + face(170, 128, 1.9, expr))


def train(expr):
    c = '#6d4c41'
    smoke = extra('light', 76, 40, flat(circ(70, 36, 14) + circ(90, 22, 11) + circ(108, 14, 8), '#e0dcd8', .85))
    chimney = flat('<rect x="58" y="52" width="26" height="40" rx="5"/>', '#3b3a46')
    boiler = '<rect x="20" y="88" width="140" height="80" rx="38"/>'
    cab = '<rect x="140" y="56" width="104" height="128" rx="16"/>'
    window = flat('<rect x="160" y="74" width="64" height="44" rx="10"/>', '#bfe3f7')
    trim = flat('<rect x="20" y="164" width="226" height="14" rx="7"/>', '#e5533d')
    return (smoke + chimney + shaded('bl', boiler, c) + shaded('bd', cab, shade(c, .04)) + window + trim
            + wheel(52, 196, 22, 0) + wheel(110, 196, 22, 1) + wheel(194, 196, 26, 2)
            + shine(48, 104, 12, 6) + face(192, 146, 1.7, expr))


def airplane(expr):
    c = '#cfd8dc'
    tail = shaded('tl', path('M196 120 L224 56 L246 56 L236 126Z'), '#e53935')
    body = path('M16 140 C 16 116, 46 104, 80 104 L 220 112 C 240 114, 248 126, 248 140 C 248 154, 240 164, 220 166 L 80 174 C 46 174, 16 164, 16 140Z')
    wing = extra('fin', 130, 150, shaded('wg', path('M104 150 L 176 150 L 132 222 L 108 222Z'), shade(c, -.06)))
    windows = flat(''.join(circ(x, 130, 6) for x in range(100, 210, 22)), '#64b5f6')
    stripe = clipped('bd', flat('<rect x="0" y="146" width="260" height="8"/>', '#1e88e5', .8))
    return (tail + shaded('bd', body, c) + stripe + windows + wing + shine(40, 122, 11, 5)
            + face(52, 138, 1.6, expr))


def rocket(expr):
    c = '#eceff1'
    flame = extra('light', 128, 214, flat(path('M104 206 Q128 262 152 206Z'), '#ff8a1a') + flat(path('M114 206 Q128 240 142 206Z'), '#ffe066'))
    fins = shaded('fn', path('M84 150 L 54 214 L 92 196Z') + path('M172 150 L 202 214 L 164 196Z'), '#e53935')
    body = path('M128 30 C 170 62, 182 120, 176 166 C 174 186, 166 200, 156 208 L 100 208 C 90 200, 82 186, 80 166 C 74 120, 86 62, 128 30Z')
    nose = clipped('bd', flat(path('M80 30 L176 30 L176 84 C 150 70, 106 70, 80 84Z'), '#e53935'))
    porthole = flat(circ(128, 116, 22), '#64b5f6') + f'<circle cx="128" cy="116" r="22" fill="none" stroke="#9aa5b1" stroke-width="5"/>'
    return (flame + fins + shaded('bd', body, c) + nose + outline(body, c) + porthole + shine(108, 96, 7, 4)
            + face(128, 162, 1.8, expr) + crown(128, 44, .7))


CHARS = [('Scooter', scooter), ('Bisiklet', bicycle), ('Motosiklet (vespa)', moped), ('Motor', motorcycle), ('Araba', car),
         ('Cip', suv), ('Otobüs', bus), ('Kamyon', truck), ('Tren', train), ('Uçak', airplane), ('Roket', rocket)]
