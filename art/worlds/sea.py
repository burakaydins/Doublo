"""Dünya 3: Deniz. 🦐 🦀 🐚 🐠 🐟 🐡 🐙 🦭 🦈 🐬 🐋

Balıklar sola bakar; yüz (iki göz) gövdenin ön yarısındadır. Kuyruk ve yüzgeçler ayrı parçadır.
"""
from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine


def shrimp(expr):
    c = '#ff9a6b'
    tail = extra('tail', 120, 212, shaded('tl', path('M120 212 L74 190 Q66 212 74 234 Z'), shade(c, -.04)))
    segs = [(128, 214, 24), (160, 200, 28), (172, 166, 32), (156, 130, 36)]
    body = ''.join(shaded(f's{i}', circ(x, y, r), c) for i, (x, y, r) in enumerate(segs))
    legs = ''.join(line(f'M{x} {y} l-10 16', dark(c, .25), 4) for x, y in ((150, 222), (176, 210), (192, 182)))
    head = circ(104, 112, 50)
    antennae = line('M84 70 Q70 30 36 22', dark(c, .3), 4) + line('M100 64 Q100 26 72 12', dark(c, .3), 4)
    return (antennae + tail + legs + body + shaded('hd', head, c) + shine(80, 88, 12, 7)
            + face(104, 116, 1.7, expr))


def crab(expr):
    c = '#ef5b45'
    claw = lambda x, d: extra('claw', x - d * 22, 124, shaded(f'c{d}', circ(x, 86, 30), c)  # noqa: E731
                              + flat(path(f'M{x} 86 L{x + d * 26} 70 L{x + d * 30} 92Z'), '#fff7ea'))
    arms = line('M86 132 L60 102', c, 14) + line('M170 132 L196 102', c, 14)
    legs = ''.join(line(f'M{128 + d * 60} {176 + k * 14} l{d * 34} {14 + k * 4}', dark(c, .15), 9)
                   for d in (-1, 1) for k in (0, 1, 2))
    body = ell(128, 162, 88, 58)
    return (legs + arms + claw(54, -1) + claw(202, 1) + shaded('bd', body, c) + shine(80, 136, 15, 8)
            + face(128, 162, 2.1, expr))


def shell(expr):
    """🐚 yerine daha kolay tanınan tarak kabuğu (yelpaze)."""
    c = '#f7b59a'
    top = ' '.join(f'Q{128 + 104 * __import__("math").cos(a1):.1f} {176 - 112 * __import__("math").sin(a1):.1f} '
                   f'{128 + 96 * __import__("math").cos(a2):.1f} {176 - 104 * __import__("math").sin(a2):.1f}'
                   for a1, a2 in [(3.0 - k * .3 + .15, 3.0 - (k + 1) * .3) for k in range(9)])
    import math
    start = (128 + 96 * math.cos(3.0), 176 - 104 * math.sin(3.0))
    body = path(f'M128 222 L{start[0]:.1f} {start[1]:.1f} {top} Z')
    ribs = clipped('bd', ''.join(line(f'M128 222 L{128 + 110 * math.cos(a):.1f} {176 - 118 * math.sin(a):.1f}', dark(c, .25), 4, .45)
                                 for a in [3.0 - k * .3 for k in range(1, 9)]))
    base = shaded('bs', path('M100 214 L156 214 L166 236 L90 236Z'), shade(c, -.04))
    return (base + shaded('bd', body, c) + ribs + outline(body, c) + shine(84, 112, 14, 8)
            + face(128, 158, 2.0, expr))


def tropical(expr):
    c = '#ffb627'
    tail = extra('tail', 196, 140, shaded('tl', path('M190 140 L240 98 Q228 140 240 182Z'), '#3f7fd9'))
    top_fin = extra('fin', 140, 92, shaded('df', path('M96 96 Q132 40 186 88Z'), '#3f7fd9'))
    body = ell(122, 142, 84, 60)
    stripes = clipped('bd', flat('<rect x="128" y="70" width="20" height="150" rx="8"/><rect x="170" y="70" width="16" height="150" rx="7"/>', '#3f7fd9'))
    fin = extra('fin', 132, 168, shaded('pf', path('M132 166 Q148 196 118 200Z'), '#3f7fd9'))
    return (tail + top_fin + shaded('bd', body, c) + stripes + outline(body, c) + fin + shine(70, 112, 13, 7)
            + face(92, 140, 1.9, expr))


def fish(expr):
    c = '#4fa3e0'
    tail = extra('tail', 200, 142, shaded('tl', path('M196 142 L244 104 Q232 130 236 142 Q232 154 244 180Z'), shade(c, -.04)))
    body = path('M28 142 C 40 92, 120 82, 168 108 C 186 118, 204 132, 206 142 C 204 152, 186 166, 168 176 C 120 202, 40 192, 28 142Z')
    belly = clipped('bd', flat(ell(108, 196, 90, 40), light(c, .55), .8))
    top_fin = extra('fin', 140, 104, shaded('df', path('M104 104 Q138 62 176 112Z'), shade(c, -.04)))
    side_fin = extra('fin', 130, 150, shaded('pf', path('M130 148 Q160 160 150 184 Q132 170 130 148Z'), light(c, .2)))
    return (tail + top_fin + shaded('bd', body, c) + belly + outline(body, c) + side_fin + shine(72, 116, 13, 7)
            + face(84, 138, 1.9, expr))


def blowfish(expr):
    c = '#f2c14e'
    spikes = flat(''.join(f'<path d="M{128 + 92 * x:.1f} {146 + 84 * y:.1f} L{128 + 72 * (x + y * .18):.1f} {146 + 66 * (y - x * .18):.1f} '
                          f'L{128 + 72 * (x - y * .18):.1f} {146 + 66 * (y + x * .18):.1f}Z"/>'
                          for x, y in [(1, 0), (.7, .7), (0, 1), (-.7, .7), (-1, 0), (-.7, -.7), (0, -1), (.7, -.7)]), dark(c, .25))
    tail = extra('tail', 206, 146, shaded('tl', path('M200 146 L240 120 Q232 146 240 172Z'), shade(c, -.05)))
    body = circ(128, 146, 80)
    belly = clipped('bd', flat(ell(128, 206, 76, 40), light(c, .6), .8))
    spots = clipped('bd', flat(''.join(circ(x, y, 5) for x, y in [(160, 96), (186, 130), (96, 92), (176, 176)]), dark(c, .2), .5))
    fin = extra('fin', 70, 160, shaded('pf', path('M70 160 Q44 170 50 192 Q66 180 70 160Z'), shade(c, -.04)))
    return (spikes + tail + shaded('bd', body, c) + belly + spots + outline(body, c) + fin + shine(90, 104, 15, 8)
            + face(120, 146, 2.1, expr))


def octopus(expr):
    c = '#ef7fb3'
    # Her kol: koyu kenar + gövde rengi + açık parlama çizgisi; ucu içe kıvrılır.
    arms = [('M64 150 Q36 190 44 218 Q50 236 64 226', -1), ('M96 168 Q82 206 92 228 Q100 240 110 228', -1),
            ('M128 172 Q128 212 128 232', 0), ('M160 168 Q174 206 164 228 Q156 240 146 228', 1),
            ('M192 150 Q220 190 212 218 Q206 236 192 226', 1)]
    legs = ''.join(line(d, shade(c, -.2, .05, 10), 30) + line(d, c, 24) for d, _ in arms)
    gloss = ''.join(line(d, light(c, .45), 6, .45) for d, _ in arms)
    tentacles = extra('fin', 128, 160, legs + gloss)
    head = ell(128, 112, 80, 76)
    return (tentacles + shaded('hd', head, c) + shine(88, 70, 15, 8) + face(128, 128, 2.1, expr))


def seal(expr):
    c = '#9aa3ad'
    flipper = lambda x, rot, d: extra('fin', x, 196, shaded(f'f{d}', ell(x + d * 24, 208, 32, 14, rot), shade(c, -.05)))  # noqa: E731
    body = ell(128, 200, 86, 46)
    head = circ(128, 122, 66)
    spots = clipped('bd', flat(circ(84, 196, 6) + circ(176, 210, 7) + circ(196, 186, 5), dark(c, .15), .55))
    muzzle = flat(ell(116, 146, 16, 12) + ell(140, 146, 16, 12), light(c, .45))
    nose = flat(ell(128, 136, 10, 7), '#3b2a3f')
    whiskers = ''.join(line(f'M{128 + d * 26} {148 + k * 6} l{d * 30} {k * 6 - 4}', dark(c, .4), 2, .7) for d in (-1, 1) for k in (0, 1))
    return (shaded('bd', body, c) + spots + flipper(60, 20, -1) + flipper(196, -20, 1) + shaded('hd', head, c)
            + muzzle + whiskers + nose + shine(98, 88, 13, 7) + face(128, 114, 2.0, expr, mouth_at=(128, 160)))


def shark(expr):
    c = '#7f9bb0'
    tail = extra('tail', 200, 136, shaded('tl', path('M196 136 L244 84 Q236 120 240 136 Q236 150 238 178Z'), c))
    top_fin = shaded('df', path('M112 92 Q140 30 176 104Z'), c)
    body = path('M16 150 C 28 104, 110 86, 170 110 C 190 118, 204 128, 206 138 C 204 150, 190 164, 170 172 C 110 198, 30 192, 16 150Z')
    belly = clipped('bd', flat(path('M10 156 C 60 150, 140 160, 210 146 L210 220 L10 220Z'), '#f4f7fa'))
    gills = ''.join(line(f'M{x} 128 q-6 16 0 30', dark(c, .2), 3, .6) for x in (110, 122, 134))
    fin = extra('fin', 120, 166, shaded('pf', path('M118 164 Q140 200 104 206 Q112 186 118 164Z'), c))
    teeth = ''
    return (tail + top_fin + shaded('bd', body, c) + belly + gills + outline(body, c) + fin + teeth
            + shine(64, 120, 13, 7) + face(70, 138, 1.9, expr))


def dolphin(expr):
    c = '#5db7e8'
    tail = extra('tail', 202, 112, shaded('tl', path('M198 112 L238 70 Q228 104 246 122Z'), shade(c, -.05)))
    top_fin = shaded('df', path('M130 96 Q150 52 176 102Z'), shade(c, -.05))
    body = path('M20 172 C 18 160, 30 152, 46 150 C 70 112, 140 92, 190 108 C 206 112, 210 118, 204 126 C 186 162, 120 196, 66 188 C 50 186, 40 180, 20 172Z')
    belly = clipped('bd', flat(path('M20 172 C 70 176, 140 168, 210 130 L210 230 L10 230Z'), light(c, .6), .9))
    fin = extra('fin', 120, 170, shaded('pf', path('M118 168 Q136 200 104 204 Q112 186 118 168Z'), shade(c, -.05)))
    return (tail + top_fin + shaded('bd', body, c) + belly + outline(body, c) + fin + shine(84, 132, 13, 7)
            + face(86, 152, 1.8, expr))


def whale(expr):
    c = '#3c6fb6'
    tail = extra('tail', 206, 150, shaded('tl', path('M200 150 C 214 120, 220 92, 214 74 Q240 82 248 66 Q246 96 222 104 C 222 124, 216 140, 206 156Z'), c))
    body = path('M20 168 C 18 110, 80 82, 140 86 C 196 90, 222 130, 214 168 C 206 206, 150 222, 96 218 C 50 214, 22 200, 20 168Z')
    belly = clipped('bd', flat(path('M16 172 C 60 184, 160 190, 220 166 L220 240 L16 240Z'), '#cfe4f6')
                    + ''.join(line(f'M{x} 186 L{x + 4} 214', '#9fc0e0', 3, .7) for x in range(52, 190, 16)))
    spout = flat(path('M96 70 Q88 50 76 46 Q90 44 98 60 Q104 40 118 40 Q104 50 102 70Z'), '#a9dcff', .9)
    fin = extra('fin', 110, 186, shaded('pf', path('M108 184 Q124 212 92 218 Q100 200 108 184Z'), c))
    return (tail + spout + shaded('bd', body, c) + belly + outline(body, c) + fin + shine(62, 118, 15, 8)
            + face(92, 146, 2.1, expr) + crown(128, 92, .85))


CHARS = [('Karides', shrimp), ('Yengeç', crab), ('Deniz kabuğu', shell), ('Tropik balık', tropical), ('Balık', fish),
         ('Balon balığı', blowfish), ('Ahtapot', octopus), ('Fok', seal), ('Köpek balığı', shark), ('Yunus', dolphin),
         ('Balina', whale)]
