"""Dünya 2: Hayvanlar. 🐜 🐝 🐭 🐰 🐱 🐶 🐑 🐷 🐴 🐻 🐘"""
from kit import (INK, circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded,
                 shine)

PINK = '#ff9db4'


def ant(expr):
    c = '#c9563f'
    leg = dark(c, .35)
    legs = ''.join(line(d, leg, 7) for d in ('M150 196 L132 236', 'M176 204 L176 240', 'M204 198 L222 234', 'M96 176 L78 214'))
    abdomen = ell(184, 186, 52, 42, -10)
    head = circ(110, 136, 66)
    antennae = (line('M88 80 Q76 50 56 44', dark(c, .3), 6) + line('M132 76 Q146 46 168 40', dark(c, .3), 6)
                + flat(circ(56, 44, 9) + circ(168, 40, 9), c))
    return (legs + shaded('ab', abdomen, shade(c, -.06)) + antennae + shaded('hd', head, c)
            + shine(82, 102, 14, 8) + face(110, 140, 2.0, expr))


def bee(expr):
    c = '#ffcd2e'
    body = ell(132, 156, 92, 72)
    stripes = clipped('bd', ''.join(f'<rect x="{x}" y="70" width="22" height="180" rx="8" fill="#3b2a3f"/>' for x in (150, 196)))
    stinger = flat(path('M220 150 L246 160 L220 172Z'), '#3b2a3f')
    wing = lambda x, rot: extra('wing', x, 98, flat(ell(x, 62, 30, 44, rot), '#d8f1ff', .85)  # noqa: E731
                                + f'<g fill="none" stroke="#8cc6ea" stroke-width="2.5" opacity=".8">{ell(x, 62, 30, 44, rot)}</g>')
    antennae = line('M74 100 Q60 70 44 66', '#3b2a3f', 5) + line('M100 90 Q100 60 86 48', '#3b2a3f', 5)
    return (stinger + antennae + shaded('bd', body, c) + stripes + outline(body, c) + wing(140, -18) + wing(184, 14)
            + shine(78, 124, 15, 8) + face(98, 158, 2.0, expr))


def mouse(expr):
    c = '#b9b4c2'
    ear = lambda x, d: extra('ear', x - d * 18, 112, shaded(f'e{d}', circ(x, 82, 40), c)  # noqa: E731
                             + flat(circ(x, 84, 24), PINK, .9))
    head = ell(128, 156, 76, 70)
    whiskers = ''.join(line(f'M{128 + d * 34} {176 + k * 8} L{128 + d * 72} {170 + k * 14}', dark(c, .3), 2.5, .7)
                       for d in (-1, 1) for k in (0, 1))
    nose = flat(ell(128, 166, 9, 7), PINK)
    return (ear(64, -1) + ear(192, 1) + shaded('hd', head, c) + whiskers + nose + shine(86, 118, 14, 8)
            + face(128, 148, 2.1, expr, mouth_at=(128, 180)))


def rabbit(expr):
    c = '#f3eee8'
    ear = lambda x, rot, d: extra('ear', x, 120, shaded(f'e{d}', ell(x, 66, 22, 58, rot), c)  # noqa: E731
                                  + flat(ell(x, 70, 11, 42, rot), PINK, .85))
    head = ell(128, 166, 80, 68)
    nose = flat(path('M120 172 Q128 166 136 172 Q128 182 120 172Z'), '#ff7f9e')
    teeth = flat('<rect x="122" y="192" width="12" height="11" rx="3"/>', '#ffffff')
    return (ear(100, -10, 0) + ear(158, 10, 1) + shaded('hd', head, c) + nose + teeth + shine(86, 128, 14, 8)
            + face(128, 156, 2.0, expr, mouth_at=(128, 186)))


def cat(expr):
    c = '#f4b24e'
    ears = shaded('ea', path('M58 118 L60 46 L112 92Z') + path('M198 118 L196 46 L144 92Z'), c)
    inner = flat(path('M68 104 L70 64 L100 90Z') + path('M188 104 L186 64 L156 90Z'), PINK, .8)
    head = ell(128, 154, 88, 76)
    stripes = clipped('hd', line('M128 82 L128 104', dark(c, .2), 7) + line('M108 84 L112 102', dark(c, .2), 6)
                      + line('M148 84 L144 102', dark(c, .2), 6))
    whiskers = ''.join(line(f'M{128 + d * 40} {170 + k * 8} L{128 + d * 84} {162 + k * 16}', dark(c, .4), 2.5, .7)
                       for d in (-1, 1) for k in (0, 1))
    nose = flat(path('M121 160 L135 160 L128 168Z'), '#ff7f9e')
    return (ears + inner + shaded('hd', head, c) + stripes + whiskers + nose + shine(84, 116, 15, 8)
            + face(128, 144, 2.1, expr, mouth_at=(128, 176)))


def dog(expr):
    c = '#e0a96a'
    ear_col = '#9b6440'
    ear = lambda x, rot, d: extra('ear', x, 96, shaded(f'e{d}', ell(x, 140, 26, 54, rot), ear_col))  # noqa: E731
    head = ell(128, 148, 80, 76)
    muzzle = flat(ell(128, 180, 44, 32), light(c, .55))
    patch = clipped('hd', flat(ell(168, 118, 26, 22), dark(c, .12), .6))
    nose = flat(ell(128, 164, 12, 9), '#3b2a3f') + flat(ell(124, 161, 4, 2.5), '#ffffff', .6)
    return (shaded('hd', head, c) + patch + muzzle + ear(56, 18, 0) + ear(200, -18, 1) + nose
            + shine(90, 104, 14, 8) + face(128, 136, 2.1, expr, mouth_at=(128, 182)))


def sheep(expr):
    wool = '#f8f5ef'
    # Yün: arkadan öne sıralanmış ayrı yumaklar (her biri kendi hacmiyle), ortada büyük gövde.
    back = [(100, 76, 36), (142, 68, 38), (180, 86, 36), (66, 108, 34), (200, 124, 32)]
    front = [(60, 146, 32), (198, 166, 34), (72, 182, 34), (168, 204, 36), (114, 208, 36)]
    puff = lambda tag, pts: ''.join(shaded(f'{tag}{i}', circ(x, y, r), wool) for i, (x, y, r) in enumerate(pts))  # noqa: E731
    fc = '#e9dccd'
    ears = shaded('ea', ell(70, 132, 26, 12, -20) + ell(186, 132, 26, 12, 20), '#d8c6b4')
    head = ell(128, 150, 48, 56)
    tuft = puff('t', [(112, 98, 16), (148, 98, 15), (130, 90, 18)])
    return (puff('b', back) + shaded('wl', circ(128, 144, 76), wool) + puff('f', front) + ears
            + shaded('hd', head, fc) + tuft + shine(98, 118, 10, 6) + face(128, 150, 1.8, expr))


def pig(expr):
    c = '#ffa9be'
    ears = shaded('ea', path('M62 104 Q58 56 104 76Z') + path('M194 104 Q198 56 152 76Z'), shade(c, -.05))
    head = ell(128, 152, 88, 78)
    snout = ell(128, 168, 32, 22)
    nostrils = flat(ell(118, 168, 5, 8) + ell(138, 168, 5, 8), dark(c, .45))
    return (ears + shaded('hd', head, c) + shaded('sn', snout, shade(c, .04)) + nostrils + shine(82, 112, 15, 8)
            + face(128, 134, 2.0, expr, mouth_at=(128, 198)))


def horse(expr):
    c = '#a86b45'
    ears = shaded('ea', path('M84 76 L78 26 L112 56Z') + path('M172 76 L178 26 L144 56Z'), c)
    head = path('M128 44 C 182 44, 196 96, 190 140 C 186 176, 176 200, 128 204 C 80 200, 70 176, 66 140 C 60 96, 74 44, 128 44Z')
    muzzle = ell(128, 196, 54, 40)
    nostrils = flat(ell(110, 200, 6, 8) + ell(146, 200, 6, 8), dark(c, .5))
    mane = extra('tail', 128, 60, flat(path('M100 56 Q112 18 150 34 Q140 46 156 62 Q132 58 128 82 Q116 62 100 56Z'), '#5b3423'))
    blaze = flat(path('M120 70 Q128 64 136 70 L132 150 Q128 156 124 150Z'), '#f4e6d4', .9)
    return (ears + shaded('hd', head, c) + blaze + shaded('mz', muzzle, '#e5c9ad') + nostrils + mane
            + shine(92, 92, 13, 7) + face(128, 124, 2.0, expr, mouth_at=(128, 220)))


def bear(expr):
    c = '#a8724a'
    ears = shaded('ea', circ(62, 82, 34) + circ(194, 82, 34), c) + flat(circ(64, 84, 18) + circ(192, 84, 18), '#e4c39b')
    head = ell(128, 154, 92, 82)
    muzzle = ell(128, 184, 42, 32)
    nose = flat(ell(128, 170, 13, 9), '#3b2a3f') + flat(ell(124, 167, 4, 2.5), '#ffffff', .6)
    return (ears + shaded('hd', head, c) + shaded('mz', muzzle, '#e9cfa8') + nose + shine(86, 112, 16, 9)
            + face(128, 140, 2.1, expr, mouth_at=(128, 186)))


def elephant(expr):
    c = '#a3b1c4'
    ear = lambda x, d: extra('ear', x + d * 34, 130, shaded(f'e{d}', ell(x, 150, 50, 62, d * -12), c)  # noqa: E731
                             + flat(ell(x + d * 4, 152, 30, 42, d * -12), '#f6c9d4', .35))
    head = ell(128, 140, 72, 70)
    trunk = path('M106 170 C 104 204, 110 234, 140 238 C 160 240, 168 226, 160 218 C 150 226, 136 222, 136 204 L 140 170Z')
    tusks = flat(path('M98 178 Q86 196 96 206 Q100 190 108 182Z') + path('M150 178 Q162 196 152 206 Q148 190 140 182Z'), '#fffaf0')
    return (ear(54, -1) + ear(202, 1) + tusks + shaded('hd', head + trunk, c) + shine(92, 104, 15, 8)
            + face(128, 136, 2.1, expr, mouth_at=(128, 160)) + crown(128, 80, .95))


CHARS = [('Karınca', ant), ('Arı', bee), ('Fare', mouse), ('Tavşan', rabbit), ('Kedi', cat), ('Köpek', dog),
         ('Koyun', sheep), ('Domuz', pig), ('At', horse), ('Ayı', bear), ('Fil', elephant)]
