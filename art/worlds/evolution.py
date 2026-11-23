"""Dünya 5: Evrim. 🦠 🪱 🐟 🐸 🦎 🦖 🐀 🐒 🦍 🧍 🧑‍🚀

Tek hücreliden astronota: her seviye bir öncekinden "gelişmiş" görünür.
"""
import math

from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

SKIN = '#f2c7a0'


def microbe(expr):
    c = '#7bc67e'
    bumps = ''.join(circ(128 + 84 * math.cos(a), 140 + 78 * math.sin(a), 16) for a in [k * math.pi / 5 for k in range(10)])
    cilia = ''.join(line(f'M{128 + 96 * math.cos(a):.1f} {140 + 90 * math.sin(a):.1f} l{14 * math.cos(a + .4):.1f} {14 * math.sin(a + .4):.1f}',
                         dark(c, .2), 4, .7) for a in [k * math.pi / 5 + .3 for k in range(10)])
    body = ell(128, 140, 86, 80) + bumps
    dots = clipped('bd', flat(circ(168, 104, 12) + circ(92, 186, 9) + circ(176, 182, 7), light(c, .45), .8))
    return cilia + shaded('bd', body, c) + dots + shine(88, 98, 14, 8) + face(124, 146, 2.1, expr)


def worm(expr):
    c = '#f29bab'
    d = 'M40 200 C 60 150, 110 220, 140 178 C 164 146, 196 170, 204 138'
    body = line(d, shade(c, -.2, .05, 10), 50) + line(d, c, 44) + line(d, light(c, .4), 10, .5)
    rings = ''.join(line(f'M{x} {y - 18} l4 36', dark(c, .2), 3, .5) for x, y in ((74, 190), (102, 196), (128, 188)))
    head = circ(196, 128, 40)
    return body + rings + shaded('hd', head, c) + shine(180, 106, 10, 6) + face(196, 132, 1.6, expr)


def early_fish(expr):
    c = '#6fae9a'
    tail = extra('tail', 196, 142, shaded('tl', path('M192 142 Q236 102 240 116 Q226 142 240 168 Q236 182 192 142Z'), shade(c, -.05)))
    body = path('M28 142 C 40 96, 118 86, 166 110 C 184 120, 200 132, 200 142 C 200 152, 184 164, 166 174 C 118 198, 40 188, 28 142Z')
    scales = clipped('bd', ''.join(f'<path d="M{x} {y} q8 8 0 16" stroke="{dark(c, .2)}" stroke-width="2.5" fill="none" opacity=".45"/>'
                                   for x in range(104, 180, 18) for y in (118, 140, 162)))
    # Kas yapılı "yürüyen" yüzgeçler: suya veda eden ilk balık.
    lobe = lambda x, d: extra('fin', x, 172, shaded(f'f{d}', ell(x + d * 4, 190, 12, 22, d * 20), shade(c, -.06)))  # noqa: E731
    return (tail + lobe(96, -1) + lobe(140, 1) + shaded('bd', body, c) + scales + outline(body, c)
            + shine(70, 116, 12, 7) + face(82, 138, 1.9, expr))


def frog(expr):
    c = '#5cb85c'
    bumps = circ(100, 92, 32) + circ(156, 92, 32)
    head = ell(128, 154, 96, 72)
    belly = clipped('bd', flat(ell(128, 214, 74, 40), light(c, .55), .85))
    legs = shaded('lg', ell(52, 206, 30, 18, -20) + ell(204, 206, 30, 18, 20), shade(c, -.05))
    return (legs + shaded('bd', head + bumps, c) + belly + shine(84, 78, 10, 6)
            + face(128, 94, 2.5, expr, mouth_at=(128, 168)))


def lizard(expr):
    c = '#8bc34a'
    tail = extra('tail', 176, 186, line('M176 186 C 220 196, 236 160, 214 146 C 200 138, 192 154, 204 160', shade(c, -.2, .05, 10), 26)
                 + line('M176 186 C 220 196, 236 160, 214 146 C 200 138, 192 154, 204 160', c, 20))
    legs = ''.join(line(f'M{x} {y} l{dx} 22', shade(c, -.1), 14) for x, y, dx in ((84, 196, -12), (156, 200, 10)))
    body = ell(132, 176, 64, 38)
    head = ell(92, 120, 58, 48, -10)
    spots = clipped('bd', flat(circ(130, 160, 7) + circ(156, 176, 6) + circ(110, 186, 5), dark(c, .2), .5))
    return (tail + legs + shaded('bd', body, c) + spots + shaded('hd', head, c) + shine(70, 94, 12, 7)
            + face(92, 122, 1.9, expr))


def trex(expr, c='#4c9a5a'):
    """Taş Devri dünyası da aynı çizimi kendi renginde kullanır."""
    tail = extra('tail', 168, 190, shaded('tl', path('M160 176 C 204 172, 236 196, 248 224 C 214 214, 186 214, 156 212Z'), c))
    legs = shaded('lg', ell(112, 222, 20, 18) + ell(160, 222, 20, 18), shade(c, -.05))
    body = ell(136, 176, 62, 52)
    belly = clipped('bd', flat(ell(120, 204, 36, 28), light(c, .45)))
    head = path('M44 112 C 40 70, 80 46, 124 52 C 168 58, 184 88, 176 118 C 168 146, 120 150, 84 146 C 60 144, 46 132, 44 112Z')
    arms = line('M104 172 l-16 8', shade(c, -.08), 10) + line('M118 180 l-14 10', shade(c, -.08), 10)
    teeth = flat(''.join(f'<path d="M{x} 138 l4 8 l4 -8Z"/>' for x in (72, 88, 104, 120)), '#fffaf0')
    spikes = flat(path('M150 66 l12 -12 l4 16Z') + path('M170 82 l14 -8 l0 16Z'), shade(c, -.15))
    return (tail + legs + shaded('bd', body, c) + belly + spikes + shaded('hd', head, c) + teeth + arms
            + shine(78, 74, 13, 7) + face(112, 98, 2.0, expr, mouth_at=(112, 124)))


def rat(expr):
    c = '#9e8e80'
    tail = extra('tail', 186, 200, line('M186 200 C 230 206, 244 176, 222 160', '#e8a8b3', 8))
    ears = ''.join(shaded(f'e{i}', circ(x, 92, 30), c) + flat(circ(x, 94, 18), '#f4b3c2', .85) for i, x in enumerate((72, 184)))
    body = ell(140, 190, 66, 46)
    head = ell(128, 136, 70, 62)
    nose = flat(ell(128, 150, 9, 7), '#f08aa0')
    whiskers = ''.join(line(f'M{128 + d * 30} {158 + k * 7} l{d * 36} {k * 8 - 4}', dark(c, .3), 2.5, .7) for d in (-1, 1) for k in (0, 1))
    return (tail + shaded('bd', body, shade(c, -.04)) + ears + shaded('hd', head, c) + whiskers + nose
            + shine(90, 104, 13, 7) + face(128, 128, 2.0, expr, mouth_at=(128, 166)))


def monkey(expr):
    c = '#a0714f'
    mask = '#f2d3b1'
    ears = shaded('ea', circ(46, 142, 30) + circ(210, 142, 30), c) + flat(circ(48, 142, 17) + circ(208, 142, 17), mask)
    head = circ(128, 140, 86)
    face_plate = path('M128 98 C 96 70, 52 96, 62 136 C 70 170, 96 204, 128 204 C 160 204, 186 170, 194 136 C 204 96, 160 70, 128 98Z')
    tuft = flat(path('M112 56 Q120 34 132 50 Q140 30 150 54Z'), shade(c, -.1))
    return (ears + shaded('hd', head, c) + tuft + shaded('fp', face_plate, mask) + flat(ell(118, 160, 3, 4) + ell(138, 160, 3, 4), dark(mask, .5))
            + shine(80, 92, 13, 7) + face(128, 136, 2.1, expr, mouth_at=(128, 180)))


def gorilla(expr):
    c = '#4f4e5a'
    plate = '#b5afc0'
    shoulders = shaded('sh', ell(128, 222, 112, 40), shade(c, -.04))
    ears = shaded('ea', circ(46, 138, 20) + circ(210, 138, 20), c)
    head = path('M128 54 C 186 50, 214 96, 212 136 C 210 186, 172 210, 128 210 C 84 210, 46 186, 44 136 C 42 96, 70 50, 128 54Z')
    face_plate = path('M128 106 C 96 96, 64 110, 66 146 C 68 180, 98 200, 128 200 C 158 200, 188 180, 190 146 C 192 110, 160 96, 128 106Z')
    brow = flat(path('M62 120 C 80 96, 176 96, 194 120 C 170 110, 86 110, 62 120Z'), dark(c, .25))
    muzzle = clipped('fp', flat(ell(128, 178, 40, 26), light(plate, .25), .9))
    nostrils = flat(ell(118, 166, 6, 4) + ell(138, 166, 6, 4), dark(plate, .55))
    return (shoulders + ears + shaded('hd', head, c) + shaded('fp', face_plate, plate) + muzzle + brow + nostrils
            + shine(84, 82, 13, 7) + face(128, 138, 2.0, expr, mouth_at=(128, 184)))


def human(expr):
    shirt = '#4f86d6'
    body = shaded('bd', path('M64 248 C 60 196, 88 172, 128 172 C 168 172, 196 196, 192 248Z'), shirt)
    arms = extra('ear', 128, 190, line('M78 214 l-24 -34', shade(shirt, -.05), 22) + line('M178 214 l24 -34', shade(shirt, -.05), 22)
                 + flat(circ(52, 176, 13) + circ(204, 176, 13), SKIN))
    head = circ(128, 110, 64)
    hair = clipped('hd', flat(path('M50 104 C 56 40, 200 40, 206 104 C 180 76, 140 70, 100 82 C 84 86, 66 94, 50 104Z'), '#6b4226'))
    return (body + arms + shaded('hd', head, SKIN) + hair + shine(92, 88, 11, 6)
            + face(128, 118, 2.0, expr))


def astronaut(expr):
    suit = '#eef1f6'
    body = shaded('bd', path('M60 250 C 56 200, 86 176, 128 176 C 170 176, 200 200, 196 250Z'), suit)
    patch = flat('<rect x="150" y="204" width="24" height="16" rx="3"/>', '#e53935') + flat('<rect x="86" y="200" width="18" height="18" rx="4"/>', '#3fa7d6')
    helmet = circ(128, 116, 76)
    visor = circ(128, 120, 54)
    glass = flat(path('M92 98 Q104 78 126 74'), 'none') + line('M90 100 Q100 80 124 74', '#ffffff', 6, .7)
    antenna = extra('light', 182, 60, line('M174 62 L188 40', '#9aa5b1', 4) + flat(circ(190, 36, 7), '#ff5252'))
    return (body + patch + antenna + shaded('hm', helmet, suit) + shaded('vs', visor, SKIN) + glass
            + face(128, 120, 1.9, expr) + crown(128, 50, .8))


CHARS = [('Mikrop', microbe), ('Solucan', worm), ('İlk balık', early_fish), ('Kurbağa', frog), ('Kertenkele', lizard),
         ('T-rex', trex), ('Sıçan', rat), ('Maymun', monkey), ('Goril', gorilla), ('İnsan', human), ('Astronot', astronaut)]
