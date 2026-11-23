"""Dünya 10: Bitkiler. 🌰 🌱 🌿 🍀 🌷 🌹 🌻 🌾 🌲 🌳 🏞️"""
import math

from kit import circ, clipped, crown, dark, ell, extra, face, flat, leaf, light, line, outline, path, shade, shaded, shine

SOIL = '#8d5a3b'
GREEN = '#5cc95a'


def chestnut(expr):
    c = '#8d5a3b'
    body = path('M128 52 C 176 52, 214 96, 212 150 C 210 200, 172 232, 128 232 C 84 232, 46 200, 44 150 C 42 96, 80 52, 128 52Z')
    cap = clipped('bd', flat(path('M30 176 C 80 160, 176 160, 230 176 L230 240 L30 240Z'), '#d9b48a'))
    tip = flat(path('M120 54 L128 34 L136 54Z'), dark(c, .2))
    return tip + shaded('bd', body, c) + cap + outline(body, c) + shine(90, 92, 14, 8) + face(128, 136, 2.1, expr)


def seedling(expr):
    mound = path('M40 228 C 44 168, 90 150, 128 150 C 166 150, 212 168, 216 228Z')
    stem_ = line('M128 154 L128 92', '#5aa64a', 8)
    leaves = leaf(128, 96, -150, 1.1, GREEN) + leaf(128, 96, -30, 1.1, GREEN)
    return stem_ + leaves + shaded('md', mound, SOIL) + shine(84, 180, 11, 6) + face(128, 192, 2.0, expr)


def herb(expr):
    pot = path('M64 150 L192 150 L178 232 L78 232Z')
    rim = '<rect x="56" y="140" width="144" height="20" rx="8"/>'
    sprigs = ''.join(line(d, '#4a8f3c', 5) for d in ('M128 146 Q120 90 96 60', 'M128 146 Q136 84 164 50', 'M128 146 L128 70'))
    leaves = (leaf(108, 90, -150, .7, '#66bb6a') + leaf(116, 114, -170, .65, '#66bb6a') + leaf(150, 78, -20, .7, '#66bb6a')
              + leaf(140, 108, -10, .65, '#66bb6a') + leaf(128, 74, -95, .6, '#66bb6a'))
    return sprigs + leaves + shaded('pt', pot, '#d4794a') + shaded('rm', rim, '#e08a5a') + shine(86, 170, 9, 5) + face(128, 186, 1.9, expr)


def clover(expr):
    c = '#43a047'

    def heart(a):
        return path(f'M128 140 C {128 + 70 * math.cos(a - .5):.1f} {140 + 70 * math.sin(a - .5):.1f}, '
                    f'{128 + 100 * math.cos(a):.1f} {140 + 100 * math.sin(a):.1f}, {128 + 60 * math.cos(a + .08):.1f} {140 + 60 * math.sin(a + .08):.1f} '
                    f'C {128 + 100 * math.cos(a + .2):.1f} {140 + 100 * math.sin(a + .2):.1f}, '
                    f'{128 + 70 * math.cos(a + .6):.1f} {140 + 70 * math.sin(a + .6):.1f}, 128 140Z')

    # Her yaprak kendi hacmiyle (birleşik şekilde iç çizgiler görünüyordu).
    leaves = ''.join(shaded(f'l{k}', heart(k * math.pi / 2 - math.pi / 4 - .1), c) for k in range(4))
    stem_ = line('M128 160 Q140 210 166 236', '#2e7d32', 8)
    return stem_ + leaves + shaded('bd', circ(128, 140, 30), shade(c, .03)) + shine(92, 98, 11, 6) + face(128, 144, 1.7, expr)


def tulip(expr):
    c = '#f06292'
    stem_ = line('M128 236 L128 150', '#4a8f3c', 9)
    leaves = extra('leaf', 128, 220, shaded('lf', path('M126 236 C 90 220, 72 180, 80 150 C 100 176, 118 200, 126 236Z')
                                            + path('M130 236 C 166 220, 184 180, 176 150 C 156 176, 138 200, 130 236Z'), '#66bb6a'))
    bloom = path('M66 70 L92 96 L128 50 L164 96 L190 70 C 196 130, 176 166, 128 168 C 80 166, 60 130, 66 70Z')
    return stem_ + leaves + shaded('bd', bloom, c) + shine(92, 98, 11, 6) + face(128, 128, 2.0, expr)


def rose(expr):
    c = '#e53935'
    stem_ = line('M128 236 L128 160', '#2e7d32', 9)
    leaves = extra('leaf', 128, 210, leaf(128, 210, -160, .9, '#43a047') + leaf(128, 196, -20, .9, '#43a047'))
    # Dış taç yapraklar arkada, iç gonca önde: top gibi değil çiçek gibi görünsün.
    outer = ''.join(shaded(f'o{k}', circ(128 + 58 * math.cos(a), 112 + 54 * math.sin(a), 36), shade(c, -.06))
                    for k, a in enumerate([k * 2 * math.pi / 5 - math.pi / 2 for k in range(5)]))
    bloom = circ(128, 116, 60)
    petals = clipped('bd', ''.join(line(d, dark(c, .25), 5, .6) for d in (
        'M88 104 C 98 80, 140 72, 158 92', 'M170 112 C 170 142, 140 160, 112 152', 'M100 132 C 92 114, 106 96, 126 96 C 144 96, 152 110, 148 124')))
    return stem_ + leaves + outer + shaded('bd', bloom, c) + petals + shine(96, 86, 11, 6) + face(128, 126, 1.9, expr)


def sunflower(expr):
    petals = extra('spin', 128, 112, ''.join(shaded(f'p{i}', ell(128 + 70 * math.cos(a), 112 + 70 * math.sin(a), 26, 14, math.degrees(a)), '#fbc02d')
                                             for i, a in enumerate([k * math.pi / 7 for k in range(14)])))
    stem_ = line('M128 236 L128 170', '#4a8f3c', 9) + leaf(128, 214, -160, .9, '#66bb6a')
    center = circ(128, 112, 52)
    seeds = clipped('cn', flat(''.join(circ(128 + r * math.cos(a), 112 + r * math.sin(a), 2.6) for r in (16, 30, 42) for a in [k * .5 for k in range(13)]), '#3b2a1f', .5))
    return stem_ + petals + shaded('cn', center, '#8d5a3b') + seeds + shine(108, 90, 10, 6) + face(128, 116, 1.9, expr)


def wheat(expr):
    c = '#e0b85a'
    xs = (90, 110, 128, 146, 166)
    # Bağın üstünde başaklar, altında dışa açılan saplar: bir demet.
    stalks = ''.join(line(f'M128 160 L{x} 90', '#c9a24a', 6) + line(f'M128 170 L{128 + (x - 128) * 1.1:.0f} 236', '#c9a24a', 6) for x in xs)
    heads = ''.join(shaded(f'h{i}', ell(x, 70, 14, 34, (x - 128) / 3), c) for i, x in enumerate(xs))
    grains = ''.join(line(f'M{x - 8} {y} l-8 -6 M{x + 8} {y} l8 -6', dark(c, .25), 3, .7) for x in xs for y in (60, 78))
    band = '<rect x="92" y="138" width="72" height="40" rx="14"/>'
    return stalks + heads + grains + shaded('bd', band, '#c0392b') + shine(104, 148, 7, 4) + face(128, 158, 1.5, expr)


def pine(expr):
    c = '#2e7d32'
    trunk = flat('<rect x="114" y="200" width="28" height="40" rx="6"/>', '#795548')
    tiers = ''.join(shaded(f't{i}', path(f'M128 {y} L{128 + w} {y + h} Q128 {y + h + 14} {128 - w} {y + h}Z'), shade(c, .03 * i))
                    for i, (y, w, h) in enumerate([(116, 96, 92), (68, 76, 78), (24, 54, 62)]))
    snow = flat(path('M108 46 L128 24 L148 46 Q138 54 128 46 Q118 56 108 46Z'), '#ffffff', .9)
    return trunk + tiers + snow + shine(104, 140, 10, 5) + face(128, 168, 1.9, expr)


def tree(expr):
    c = '#558b2f'
    trunk = flat(path('M112 240 L118 160 L138 160 L144 240Z'), '#795548')
    # Tepe: arkadaki yumaklar önce, öndeki büyük yumak en son (iç çizgiler görünmesin).
    puffs = [(84, 116, 48, -.03), (172, 116, 48, -.03), (128, 80, 56, 0)]
    canopy = ''.join(shaded(f'c{i}', circ(x, y, r), shade(c, d)) for i, (x, y, r, d) in enumerate(puffs))
    apples = flat(circ(84, 96, 7) + circ(178, 100, 7) + circ(150, 58, 6), '#e53935')
    return trunk + canopy + apples + shaded('bd', circ(128, 140, 58), c) + shine(100, 112, 12, 6) + face(128, 144, 2.0, expr)


def landscape(expr):
    sky = circ(128, 138, 96)
    mountain = clipped('sk', flat(path('M20 200 L96 92 L132 140 L168 100 L240 200Z'), '#7e8fa8')
                       + flat(path('M80 116 L96 92 L112 116 Q104 110 96 118 Q88 110 80 116Z') + path('M156 118 L168 100 L182 120 Q174 114 168 122 Q162 114 156 118Z'), '#ffffff')
                       + flat(path('M20 186 C 80 166, 170 170, 240 186 L240 240 L20 240Z'), '#7cb342')
                       + flat(path('M110 240 C 120 214, 150 202, 172 186 L184 190 C 162 206, 136 222, 132 240Z'), '#4fc3f7'))
    sun = extra('light', 198, 76, flat(circ(198, 76, 14), '#ffe066'))
    return shaded('sk', sky, '#a9dcff') + mountain + sun + shine(80, 84, 12, 6) + face(110, 170, 1.9, expr) + crown(128, 50, .75)


CHARS = [('Kestane', chestnut), ('Filiz', seedling), ('Ot', herb), ('Yonca', clover), ('Lale', tulip), ('Gül', rose),
         ('Ayçiçeği', sunflower), ('Buğday', wheat), ('Çam', pine), ('Ağaç', tree), ('Doğa manzarası', landscape)]
