"""Dünya 14: Hazine. (altın damarlı taş) 🪙 💵 💴 💰 💳 💎 💍 (inci kolye) 👑 🏰

Belge 4 notu: para ve kartlar gerçek para birimi ya da kart markası taklidi içermez (simge yerine yıldız).
🪨 Taş Devri'nde de var: burada altın damarlı cevher taşı. 📿 dini bir eşya: yerine inci kolye öneriliyor.
"""
import math

from kit import GOLD, circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine


def star_mark(cx, cy, r, col):
    pts = ' '.join(f'{cx + (r if k % 2 == 0 else r * .45) * math.cos(math.radians(-90 + k * 36)):.1f},'
                   f'{cy + (r if k % 2 == 0 else r * .45) * math.sin(math.radians(-90 + k * 36)):.1f}' for k in range(10))
    return f'<polygon points="{pts}" fill="{col}"/>'


def sparkle(x, y, s=1.0):
    return extra('light', x, y, flat(path(f'M{x} {y - 12 * s} L{x + 3 * s} {y - 3 * s} L{x + 12 * s} {y} L{x + 3 * s} {y + 3 * s} '
                                         f'L{x} {y + 12 * s} L{x - 3 * s} {y + 3 * s} L{x - 12 * s} {y} L{x - 3 * s} {y - 3 * s}Z'), '#ffffff', .95))


def ore(expr):
    c = '#9e9a9e'
    body = path('M44 176 C 36 124, 78 76, 132 76 C 186 76, 222 120, 214 172 C 208 212, 170 230, 126 230 C 80 230, 50 214, 44 176Z')
    # Altın topakları (zikzak çizgiler şimşeğe benziyordu).
    veins = clipped('bd', flat(path('M64 118 C 76 104, 100 110, 98 124 C 96 138, 74 140, 64 118Z')
                               + path('M160 92 C 176 84, 196 96, 188 110 C 180 122, 158 112, 160 92Z')
                               + path('M146 188 C 160 178, 178 188, 172 202 C 164 214, 140 204, 146 188Z')
                               + circ(80, 196, 7) + circ(196, 150, 6), GOLD)
                          + flat(circ(78, 118, 4) + circ(172, 100, 3.5), '#fff6c8', .9))
    return shaded('bd', body, c) + veins + outline(body, c) + shine(92, 104, 13, 7) + sparkle(190, 150, .8) + face(130, 160, 2.0, expr)


def coin(expr):
    body = circ(128, 136, 88)
    rim = f'<circle cx="128" cy="136" r="72" fill="none" stroke="{dark(GOLD, .25)}" stroke-width="5" opacity=".5"/>'
    mark = star_mark(128, 96, 18, light(GOLD, .3))
    return shaded('bd', body, GOLD) + rim + mark + shine(88, 92, 14, 8) + sparkle(196, 72) + face(128, 150, 2.0, expr)


def banknote(expr):
    c = '#81c784'
    body = '<rect x="20" y="66" width="216" height="128" rx="14" transform="rotate(-6 128 130)"/>'
    inner = f'<rect x="38" y="82" width="180" height="96" rx="8" fill="none" stroke="{dark(c, .25)}" stroke-width="4" opacity=".5" transform="rotate(-6 128 130)"/>'
    marks = star_mark(56, 104, 12, light(c, .45)) + star_mark(200, 156, 12, light(c, .45))
    return shaded('bd', body, c) + inner + marks + shine(60, 88, 10, 5) + face(128, 132, 2.0, expr)


def note_stack(expr):
    c = '#bcaaa4'
    sheets = ''.join(shaded(f's{i}', f'<rect x="{30 + i * 4}" y="{96 - i * 10}" width="196" height="110" rx="12"/>', shade(c, .03 * i)) for i in range(3))
    band = flat('<rect x="110" y="70" width="36" height="140" rx="4"/>', '#e57373')
    mark = star_mark(128, 140, 12, '#fff3e0')
    return sheets + band + mark + shine(60, 86, 10, 5) + face(80, 140, 1.7, expr)


def money_bag(expr):
    c = '#d4a017'
    body = path('M128 76 C 196 92, 222 150, 210 192 C 198 232, 58 232, 46 192 C 34 150, 60 92, 128 76Z')
    neck = shaded('nk', path('M96 52 L160 52 L144 82 L112 82Z'), shade(c, -.04))
    tie = flat('<rect x="104" y="74" width="48" height="12" rx="6"/>', '#8d5524')
    mark = star_mark(128, 196, 16, light(c, .4))
    return neck + shaded('bd', body, c) + tie + mark + shine(84, 124, 13, 7) + face(128, 152, 2.1, expr)


def card(expr):
    c = '#64b5f6'
    body = '<rect x="18" y="64" width="220" height="140" rx="18"/>'
    stripe = clipped('bd', flat('<rect x="0" y="88" width="256" height="22"/>', '#1e5f9e', .8))
    chip = shaded('ch', '<rect x="38" y="122" width="40" height="30" rx="6"/>', GOLD)
    dots = flat(''.join(circ(x, 180, 4) for x in range(150, 222, 12)), '#ffffff', .8)
    return shaded('bd', body, c) + stripe + chip + dots + shine(50, 76, 10, 5) + face(150, 140, 1.9, expr)


def gem(expr):
    c = '#4fc3f7'
    body = path('M60 96 L96 52 L160 52 L196 96 L128 224Z')
    facets = (flat(path('M60 96 L196 96 L160 52 L96 52Z'), light(c, .35), .6)
              + line('M96 52 L112 96 L128 224 L144 96 L160 52', '#ffffff', 3, .6) + line('M60 96 L196 96', '#ffffff', 3, .6))
    return shaded('bd', body, c) + facets + sparkle(176, 70) + face(128, 130, 1.9, expr)


def ring(expr):
    band = (f'<circle cx="128" cy="160" r="64" fill="none" stroke="{dark(GOLD, .3)}" stroke-width="30"/>'
            f'<circle cx="128" cy="160" r="64" fill="none" stroke="{GOLD}" stroke-width="24"/>'
            f'<path d="M80 128 A64 64 0 0 1 112 100" stroke="#fff6c8" stroke-width="6" fill="none" stroke-linecap="round" opacity=".7"/>')
    setting = shaded('st', path('M106 96 L150 96 L140 110 L116 110Z'), GOLD)
    stone = shaded('gm', path('M98 70 L114 50 L142 50 L158 70 L128 102Z'), '#e1f5fe')
    plate = shaded('pl', '<rect x="92" y="198" width="72" height="34" rx="16"/>', GOLD)
    return band + setting + stone + sparkle(160, 50, .8) + plate + face(128, 212, 1.4, expr)


def pearl_necklace(expr):
    pearls = ''.join(shaded(f'p{i}', circ(128 + 92 * math.cos(a), 104 + 80 * math.sin(a), 14), '#f5f0ea')
                     for i, a in enumerate([math.pi * (k / 14) for k in range(15)]))
    pendant = shaded('pd', path('M128 176 C 160 176, 176 200, 166 222 C 156 240, 100 240, 90 222 C 80 200, 96 176, 128 176Z'), '#f8bbd0')
    return pearls + pendant + sparkle(158, 190, .7) + face(128, 210, 1.5, expr)


def royal_crown(expr):
    body = path('M36 196 L28 92 L82 136 L128 60 L174 136 L228 92 L220 196Z')
    band = shaded('bn', '<rect x="32" y="180" width="192" height="40" rx="10"/>', '#f2b92a')  # shade() turuncuya kaydırıyor
    gems = flat(circ(128, 118, 12), '#e53935') + flat(circ(80, 158, 8) + circ(176, 158, 8), '#4fc3f7') + flat(circ(28, 92, 9) + circ(128, 60, 10) + circ(228, 92, 9), '#ffffff')
    return shaded('bd', body, GOLD) + gems + band + sparkle(200, 120, .8) + face(128, 196, 1.6, expr)


def golden_castle(expr):
    wall = '#f3e5c0'
    roof = GOLD
    towers = ''.join(shaded(f't{i}', f'<rect x="{x}" y="{y}" width="40" height="{240 - y}" rx="6"/>', wall) for i, (x, y) in enumerate([(26, 110), (190, 110)]))
    roofs = ''.join(shaded(f'r{i}', path(f'M{x - 6} {y} L{x + 20} {y - 46} L{x + 46} {y}Z'), roof) for i, (x, y) in enumerate([(26, 112), (190, 112)]))
    keep = '<rect x="70" y="120" width="116" height="120" rx="8"/>'
    keep_roof = shaded('kr', path('M62 122 L128 56 L194 122Z'), roof)
    door = flat(path('M108 240 L108 196 Q128 176 148 196 L148 240Z'), '#8d6e63')
    flags = extra('fin', 46, 60, line('M46 66 L46 40', '#8d6e63', 3) + flat(path('M46 40 L66 46 L46 52Z'), '#e53935'))
    return (flags + towers + roofs + shaded('kp', keep, wall) + keep_roof + door + shine(86, 140, 9, 5)
            + face(128, 160, 1.8, expr) + crown(128, 58, .6))


CHARS = [('Cevher taşı', ore), ('Altın para', coin), ('Banknot', banknote), ('Para destesi', note_stack), ('Para kesesi', money_bag),
         ('Kart', card), ('Elmas', gem), ('Yüzük', ring), ('İnci kolye', pearl_necklace), ('Taç', royal_crown), ('Altın şato', golden_castle)]
