"""Dünya 8: Tatlılar. 🍬 🍭 🍪 🍩 🧁 🍮 🍦 🍫 🥧 🍰 🎂"""
import math

from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

CREAM = '#fff6ea'


def candy(expr):
    c = '#ff6fa5'
    twist = lambda x, d: extra('fin', x - d * 50, 140, shaded(f't{d}', path(  # noqa: E731
        f'M{x - d * 50} 140 L{x + d * 6} 96 Q{x + d * 18} 140 {x + d * 6} 184Z'), shade(c, -.05)))
    body = ell(128, 140, 64, 52)
    stripes = clipped('bd', ''.join(f'<path d="M{x} 80 l30 120" stroke="#ffffff" stroke-width="12" opacity=".7"/>' for x in (66, 106, 146, 186)))
    return (twist(38, -1) + twist(218, 1) + shaded('bd', body, c) + stripes + outline(body, c)
            + shine(96, 112, 12, 7) + face(128, 144, 1.9, expr))


def lollipop(expr):
    c = '#ff4f9a'
    stick = flat('<rect x="120" y="150" width="16" height="96" rx="8"/>', '#fff6ea') + outline('<rect x="120" y="150" width="16" height="96" rx="8"/>', '#e6d6c4')
    disc = circ(128, 104, 82)
    pts = [(128 + 6 * t * math.cos(t), 104 + 6 * t * math.sin(t)) for t in [k * .25 for k in range(0, 54)]]
    swirl = extra('spin', 128, 104, f'<path d="M' + ' L'.join(f'{x:.1f} {y:.1f}' for x, y in pts) + '" stroke="#ffffff" stroke-width="14" fill="none" stroke-linecap="round" opacity=".8"/>')
    return stick + shaded('bd', disc, c) + swirl + shine(84, 64, 13, 7) + face(128, 110, 2.0, expr)


def cookie(expr):
    c = '#d9a066'
    body = path('M128 44 C 184 42, 222 86, 220 140 C 218 196, 176 232, 124 230 C 70 228, 34 190, 36 136 C 38 84, 76 46, 128 44Z')
    chips = clipped('bd', flat(''.join(circ(x, y, r) for x, y, r in [(80, 96, 10), (172, 92, 9), (196, 150, 8), (66, 162, 9),
                                                                   (104, 204, 8), (164, 196, 10), (132, 72, 7)]), '#6b4226'))
    crumbs = clipped('bd', flat(circ(150, 120, 3) + circ(96, 130, 3) + circ(180, 180, 3), dark(c, .2), .5))
    return shaded('bd', body, c) + chips + crumbs + outline(body, c) + shine(88, 84, 13, 7) + face(128, 146, 2.1, expr)


def donut(expr):
    c = '#f3c68b'
    dough = circ(128, 140, 92)
    icing = path('M128 58 C 176 56, 214 92, 212 134 C 214 150, 200 160, 196 176 C 190 192, 170 186, 160 200 C 148 212, 120 206, 104 200 '
                 'C 88 194, 74 196, 64 180 C 50 160, 42 150, 44 134 C 42 92, 80 60, 128 58Z')
    hole = flat(ell(128, 126, 22, 18), '#ffffff', .95) + outline(ell(128, 126, 22, 18), c)
    sprinkles = ''.join(f'<rect x="{x}" y="{y}" width="12" height="4" rx="2" fill="{col}" transform="rotate({r} {x + 6} {y + 2})"/>'
                        for x, y, r, col in [(80, 90, 30, '#ffe066'), (160, 86, -20, '#7ad7ff'), (186, 130, 60, '#ffffff'),
                                             (70, 140, -50, '#7ad7ff'), (150, 176, 20, '#ffe066'), (100, 176, -10, '#ffffff'), (126, 80, 80, '#9ae17b')])
    return (shaded('dg', dough, c) + shaded('ic', icing, '#f48fb1') + sprinkles + hole + shine(92, 82, 12, 7)
            + face(128, 166, 1.9, expr))


def cupcake(expr):
    wrap = '#ce93d8'
    cup = path('M60 150 L196 150 L178 236 L78 236Z')
    pleats = clipped('cp', ''.join(line(f'M{x} 150 L{x + (128 - x) * .14:.0f} 236', dark(wrap, .2), 4, .5) for x in range(66, 200, 16)))
    frosting = path('M48 156 C 36 126, 62 100, 86 106 C 84 74, 120 56, 140 74 C 160 56, 200 72, 190 104 C 216 104, 226 136, 208 156Z')
    cherry = extra('leaf', 140, 60, shaded('ch', circ(140, 52, 16), '#e53935') + line('M140 38 Q148 22 160 18', '#6b4226', 4))
    return (shaded('cp', cup, wrap) + pleats + shaded('fr', frosting, '#fff0f6') + cherry + shine(86, 120, 11, 6)
            + face(128, 186, 1.8, expr))


def pudding(expr):
    c = '#f7c35f'
    plate = shaded('pl', ell(128, 222, 104, 20), '#eef1f6')
    body = path('M70 214 L88 84 C 104 72, 152 72, 168 84 L186 214Z')
    caramel = clipped('bd', flat(path('M60 70 L196 70 L196 100 Q180 120 170 100 Q156 126 146 102 Q130 130 118 104 Q104 124 96 100 Q82 118 60 100Z'), '#b5651d'))
    return plate + shaded('bd', body, c) + caramel + outline(body, c) + shine(104, 120, 9, 6) + face(128, 166, 1.9, expr)


def ice_cream(expr):
    cone = path('M92 150 L164 150 L128 244Z')
    waffle = clipped('cn', line('M96 160 L150 214', '#b5793c', 3, .6) + line('M120 152 L160 192', '#b5793c', 3, .6)
                     + line('M160 160 L106 214', '#b5793c', 3, .6) + line('M136 152 L96 192', '#b5793c', 3, .6))
    swirl = path('M70 156 C 56 130, 80 112, 96 116 C 84 92, 110 74, 128 84 C 132 56, 168 54, 166 82 C 190 86, 196 112, 180 120 '
                 'C 200 130, 196 156, 180 160Z')
    tip = extra('leaf', 140, 70, shaded('tp', path('M128 84 C 126 60, 148 44, 156 30 C 166 56, 160 74, 148 84Z'), CREAM))
    return (shaded('cn', cone, '#e0a95e') + waffle + tip + shaded('sw', swirl, CREAM) + shine(96, 104, 11, 6)
            + face(128, 136, 1.9, expr))


def chocolate(expr):
    c = '#7b4a2e'
    wrapper = shaded('wr', path('M40 150 L216 150 L216 236 L40 236Z'), '#e53935') + flat('<rect x="40" y="176" width="176" height="12"/>', '#ffd54f', .8)
    bar = '<rect x="48" y="40" width="160" height="150" rx="14"/>'
    grid = clipped('bd', ''.join(line(f'M{x} 40 L{x} 190', dark(c, .3), 4, .6) for x in (101, 154))
                   + ''.join(line(f'M48 {y} L208 {y}', dark(c, .3), 4, .6) for x in [0] for y in (90, 140)))
    bite = flat(circ(204, 46, 18) + circ(186, 36, 14), '#fff0f5')
    return shaded('bd', bar, c) + grid + bite + wrapper + shine(76, 62, 10, 5) + face(128, 112, 2.0, expr)


def pie(expr):
    c = '#e0a24e'
    pan = path('M30 150 L226 150 L206 214 C 180 232, 76 232, 50 214Z')
    top = ell(128, 148, 100, 46)
    lattice = clipped('tp', ''.join(line(f'M{x} 96 L{x + 40} 200', '#f6d08a', 10, .95) for x in range(40, 230, 34))
                      + ''.join(line(f'M{x} 96 L{x - 40} 200', '#f6d08a', 10, .95) for x in range(60, 260, 34)))
    filling = shaded('tp', top, '#c0392b')
    rim = f'<ellipse cx="128" cy="148" rx="100" ry="46" fill="none" stroke="{c}" stroke-width="12"/>'
    return shaded('pn', pan, '#b0bec5') + filling + lattice + rim + shine(70, 140, 10, 5) + face(128, 196, 1.9, expr)


def cake_slice(expr):
    sponge = '#f8e1b4'
    body = path('M36 210 L36 130 L220 96 L220 176Z')
    layers = clipped('bd', flat(path('M30 164 L230 130 L230 142 L30 176Z'), '#f48fb1') + flat(path('M30 196 L230 162 L230 170 L30 204Z'), '#f48fb1'))
    top = shaded('tp', path('M36 130 L220 96 L210 82 L60 108Z') + path('M36 130 C 34 114, 46 108, 60 108Z'), '#fff6f9')
    berry = extra('leaf', 150, 84, shaded('br', path('M150 92 C 130 80, 132 54, 150 52 C 168 54, 170 80, 150 92Z'), '#e53935')
                  + flat(path('M140 56 L150 46 L160 56Z'), '#5cc95a'))
    return shaded('bd', body, sponge) + layers + top + berry + shine(70, 140, 9, 5) + face(110, 160, 1.8, expr)


def birthday_cake(expr):
    base = path('M30 236 L30 168 C 30 156, 40 150, 52 150 L204 150 C 216 150, 226 156, 226 168 L226 236Z')
    tier = path('M62 156 L62 108 C 62 98, 70 92, 80 92 L176 92 C 186 92, 194 98, 194 108 L194 156Z')
    drips = flat(path('M30 168 Q46 186 56 168 Q72 192 86 168 Q104 188 118 168 Q136 192 150 168 Q168 188 182 168 Q198 190 212 168 L226 168 L226 156 L30 156Z'), '#f48fb1')
    # Mumlar iki yanda, taç ortada (taç alevleri örtmesin).
    candles = ''.join(flat(f'<rect x="{x - 5}" y="56" width="10" height="36" rx="4"/>', col) for x, col in ((82, '#7ad7ff'), (174, '#9ae17b')))
    flames = extra('light', 128, 50, flat(''.join(path(f'M{x} 34 Q{x + 9} 47 {x} 56 Q{x - 9} 47 {x} 34Z') for x in (82, 174)), '#ff9a1f')
                   + flat(''.join(circ(x, 49, 3.5) for x in (82, 174)), '#ffe066'))
    return (candles + flames + shaded('bs', base, '#fff6f9') + drips + shaded('tr', tier, '#fde3ec')
            + shine(84, 108, 10, 5) + face(128, 196, 2.0, expr) + crown(128, 94, .55))


CHARS = [('Şeker', candy), ('Lolipop', lollipop), ('Kurabiye', cookie), ('Donut', donut), ('Kek', cupcake),
         ('Puding', pudding), ('Dondurma', ice_cream), ('Çikolata', chocolate), ('Turta', pie), ('Pasta dilimi', cake_slice),
         ('Doğum günü pastası', birthday_cake)]
