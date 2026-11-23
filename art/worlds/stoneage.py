"""Dünya 6: Taş Devri. 🪨 🦴 🔥 🍖 🪓 🛖 🦣 🦕 🦖 🌋 ☄️

🦖 Evrim dünyasında da var (belge 4 notu). Kullanıcı T-rex'te kaldı: aynı çizim, Taş Devri'ne uyan pas turuncusu.
Kılıç dişli kaplan çizimi ileride başka bir dünyada kullanılabilir diye dosyada duruyor.
"""
from worlds.evolution import trex
from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine


def stone(expr):
    c = '#a39a8c'
    body = path('M40 182 C 34 130, 78 92, 128 92 C 182 90, 224 128, 218 180 C 214 214, 176 226, 128 226 C 78 226, 44 216, 40 182Z')
    moss = clipped('bd', flat(path('M40 120 C 80 96, 120 118, 150 98 C 180 80, 210 104, 230 100 L230 60 L30 60Z'), '#7fb24a', .85))
    cracks = clipped('bd', line('M70 190 L94 176 L92 160', dark(c, .3), 3, .5) + line('M190 186 L172 198', dark(c, .3), 3, .5))
    return shaded('bd', body, c) + moss + cracks + outline(body, c) + shine(84, 132, 13, 7) + face(128, 168, 2.1, expr)


def bone(expr):
    c = '#f1ebdd'
    # Önce kalın gövde, sonra uçlardaki dört yumru (her biri kendi hacmiyle, iç içe kontur olmasın).
    shaft = '<rect x="38" y="104" width="180" height="52" rx="26" transform="rotate(38 128 130)"/>'
    knobs = ''.join(shaded(f'k{i}', circ(x, y, 26), c) for i, (x, y) in enumerate([(48, 82), (34, 114), (208, 146), (222, 178)]))
    return shaded('bd', shaft, c) + knobs + shine(96, 92, 10, 6) + face(128, 132, 1.7, expr)


def fire(expr):
    c = '#ff8a1a'
    outer = path('M128 28 C 150 70, 204 92, 204 160 C 204 206, 170 232, 128 232 C 86 232, 52 206, 52 160 C 52 120, 80 104, 90 76 C 100 100, 110 108, 118 104 C 112 80, 116 52, 128 28Z')
    inner = path('M128 112 C 140 136, 170 148, 170 186 C 170 212, 152 226, 128 226 C 104 226, 86 212, 86 186 C 86 160, 112 146, 128 112Z')
    flicker = extra('light', 128, 200, shaded('in', inner, '#ffd84a'))
    logs = flat('<rect x="58" y="224" width="140" height="16" rx="8" transform="rotate(-8 128 232)"/>', '#8d5a3b')
    return logs + shaded('bd', outer, c) + flicker + face(128, 180, 1.9, expr)


def meat(expr):
    c = '#c1553b'
    bone_ends = shaded('bn', circ(36, 196, 18) + circ(50, 220, 18) + path('M50 200 L96 168 L106 182 L60 214Z'), '#f1ebdd')
    body = path('M88 150 C 70 100, 112 56, 162 60 C 212 64, 236 110, 216 154 C 198 194, 144 204, 110 186 C 98 180, 92 166, 88 150Z')
    fat = clipped('bd', line('M100 120 C 130 96, 170 92, 200 110', '#f6c9a8', 8, .8))
    return bone_ends + shaded('bd', body, c) + fat + outline(body, c) + shine(130, 82, 13, 7) + face(160, 134, 2.0, expr)


def axe(expr):
    handle = line('M96 236 L168 58', '#8d5a3b', 18) + line('M96 236 L168 58', '#a77049', 12)
    c = '#9e9a94'
    head = path('M120 60 C 150 30, 214 36, 226 80 C 236 120, 196 150, 160 138 C 140 132, 124 112, 120 92 C 118 80, 116 70, 120 60Z')
    strap = line('M142 92 L180 110', '#c9a27a', 10) + line('M146 80 L178 120', '#c9a27a', 8)
    return handle + shaded('hd', head, c) + strap + shine(150, 56, 11, 6) + face(184, 92, 1.7, expr)


def hut(expr):
    wall = '#c9a27a'
    roof = '#a77a3c'
    base = path('M60 228 L60 140 L196 140 L196 228Z')
    door = flat(path('M108 228 L108 180 Q128 160 148 180 L148 228Z'), '#5b3a22')
    thatch = path('M128 34 L232 150 L24 150Z')
    straws = clipped('rf', ''.join(line(f'M{x} 150 L{128 + (x - 128) * .2:.0f} 40', dark(roof, .25), 3, .45) for x in range(30, 232, 18)))
    smoke = extra('light', 176, 60, flat(circ(178, 54, 10) + circ(188, 38, 8) + circ(196, 24, 6), '#d8d2ca', .8))
    return (smoke + shaded('wl', base, wall) + door + shaded('rf', thatch, roof) + straws
            + shine(98, 98, 10, 6) + face(128, 106, 1.8, expr))


def mammoth(expr):
    c = '#8b5e3c'
    ears = extra('ear', 70, 120, shaded('ea', ell(52, 136, 34, 48, 10), shade(c, -.06)))
    body = ell(140, 180, 90, 52)
    legs = shaded('lg', ''.join(f'<rect x="{x}" y="196" width="28" height="40" rx="12"/>' for x in (82, 124, 176)), shade(c, -.08))
    head = circ(108, 120, 66)
    trunk = path('M82 150 C 70 196, 78 230, 106 232 C 122 232, 126 218, 114 214 C 104 222, 96 206, 102 176 L 104 150Z')
    tusks = flat(path('M80 158 C 52 186, 60 222, 98 220 C 72 210, 70 186, 92 166Z') + path('M132 160 C 150 194, 136 224, 108 226 C 130 210, 132 190, 120 168Z'), '#fff6e4')
    hair = clipped('hd', ''.join(line(f'M{x} 60 q-4 14 2 26', dark(c, .25), 4, .5) for x in range(70, 150, 12)))
    return (legs + shaded('bd', body, c) + ears + shaded('hd', head + trunk, c) + hair + tusks
            + shine(84, 86, 13, 7) + face(108, 118, 2.0, expr, mouth_at=(108, 146)))


def brontosaurus(expr):
    c = '#6daf6b'
    tail = extra('tail', 196, 196, shaded('tl', path('M190 180 C 226 186, 246 212, 250 236 C 224 222, 204 216, 186 214Z'), c))
    legs = shaded('lg', ''.join(f'<rect x="{x}" y="200" width="26" height="36" rx="11"/>' for x in (98, 172)), shade(c, -.08))
    body = ell(150, 190, 66, 40)
    neck = path('M108 182 C 84 140, 72 104, 80 72 L 112 72 C 110 108, 122 140, 140 170Z')
    head = ell(92, 64, 40, 30)
    spots = clipped('bd', flat(circ(150, 174, 7) + circ(172, 188, 6) + circ(130, 196, 5), dark(c, .18), .5))
    return (tail + legs + shaded('bd', body + neck, c) + spots + shaded('hd', head, c) + shine(76, 48, 10, 6)
            + face(92, 66, 1.6, expr))


def sabertooth(expr):
    c = '#e0a14e'
    ears = shaded('ea', path('M58 92 L66 46 L104 80Z') + path('M198 92 L190 46 L152 80Z'), c)
    head = ell(128, 140, 88, 78)
    stripes = clipped('hd', ''.join(line(d, '#6b3f1a', 7, .7) for d in ('M128 64 L128 92', 'M100 70 L108 94', 'M156 70 L148 94',
                                                                         'M44 130 L70 136', 'M212 130 L186 136', 'M48 160 L72 160', 'M208 160 L184 160')))
    muzzle = flat(ell(112, 172, 26, 20) + ell(144, 172, 26, 20), '#fbe5c4')
    nose = flat(path('M120 154 L136 154 L128 164Z'), '#c0605a')
    fangs = flat(path('M108 182 L114 222 L122 184Z') + path('M148 182 L142 222 L134 184Z'), '#fffaf0')
    return (ears + shaded('hd', head, c) + stripes + muzzle + fangs + nose + shine(84, 102, 14, 8)
            + face(128, 132, 2.0, expr, mouth_at=(128, 186)))


def volcano(expr):
    c = '#8d6e63'
    body = path('M18 232 L92 86 Q128 74 164 86 L238 232Z')
    lava = clipped('bd', flat(path('M92 86 Q128 74 164 86 L150 120 Q140 104 132 130 Q124 104 112 126 Q104 106 100 116Z'), '#ff6a2a'))
    smoke = flat(circ(116, 50, 20) + circ(140, 40, 24) + circ(160, 56, 16) + circ(100, 30, 12), '#cfc6bf', .9)
    drops = flat(circ(92, 64, 7) + circ(170, 70, 6) + circ(130, 70, 5), '#ff7a2a')
    eruption = extra('light', 128, 80, smoke + drops)
    return eruption + shaded('bd', body, c) + lava + outline(body, c) + shine(96, 124, 11, 6) + face(128, 176, 2.1, expr)


def meteor(expr):
    c = '#e2582b'
    flames = extra('tail', 150, 110, flat(path('M150 110 C 176 62, 220 42, 250 10 C 236 60, 214 88, 186 132Z'), '#ffb347', .85)
                   + flat(path('M140 100 C 170 70, 200 58, 236 40 C 214 84, 196 104, 168 124Z'), '#ffe066', .85))
    body = circ(106, 160, 72)
    craters = clipped('bd', flat(circ(80, 132, 10) + circ(136, 196, 12) + circ(70, 192, 7), dark(c, .25), .6))
    return (flames + shaded('bd', body, c) + craters + outline(body, c) + shine(76, 128, 13, 7)
            + face(106, 166, 2.0, expr) + crown(106, 92, .75))


CHARS = [('Taş', stone), ('Kemik', bone), ('Ateş', fire), ('Et', meat), ('Taş balta', axe), ('Kulübe', hut),
         ('Mamut', mammoth), ('Brontozor', brontosaurus), ('T-rex', lambda expr: trex(expr, '#c9703f')), ('Yanardağ', volcano),
         ('Göktaşı', meteor)]
