"""Dünya 4: Uzay. ✨ 🪨 ☄️ 🌑 🌘 🌕 🌍 🪐 ☀️ 🌠 🌌

Tahta koyu (gece mavisi); karakterler açık kenarlı ve parlak renkli olmalı ki zeminden ayrılsın.
"""
import math

from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine


def star_path(cx, cy, r_out, r_in, points=4, rot=-90, curve=True):
    """Kavisli kenarlı yıldız. `curve` kenarları içe büker (parıltı biçimi)."""
    pts = []
    for k in range(points * 2):
        a = math.radians(rot + k * 180 / points)
        r = r_out if k % 2 == 0 else r_in
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    if not curve:
        return 'M' + ' L'.join(f'{x:.1f} {y:.1f}' for x, y in pts) + 'Z'
    d = f'M{pts[0][0]:.1f} {pts[0][1]:.1f}'
    for k in range(1, len(pts) + 1, 2):
        ctrl = pts[k % len(pts)]
        end = pts[(k + 1) % len(pts)]
        d += f' Q{ctrl[0]:.1f} {ctrl[1]:.1f} {end[0]:.1f} {end[1]:.1f}'
    return d + 'Z'


def sparkle(expr):
    c = '#ffd84a'
    small = lambda x, y, r, i: extra('light', x, y, shaded(f's{i}', path(star_path(x, y, r, r * .22)), light(c, .2)))  # noqa: E731
    big = path(star_path(118, 146, 100, 26))
    return (small(206, 60, 34, 0) + small(212, 196, 24, 1) + shaded('bd', big, c) + shine(96, 116, 10, 6)
            + face(118, 146, 1.8, expr))


def rock(expr):
    c = '#a7a3b8'
    body = path('M54 132 C 50 92, 86 62, 128 64 C 170 60, 210 86, 214 128 C 222 168, 196 214, 140 218 C 94 222, 46 196, 54 132Z')
    craters = clipped('bd', flat(circ(176, 98, 12) + circ(196, 158, 9) + circ(80, 190, 10) + circ(150, 200, 7), dark(c, .2), .55)
                      + flat(circ(174, 96, 7) + circ(78, 188, 6), light(c, .3), .6))
    cracks = clipped('bd', line('M62 120 L84 132 L80 150', dark(c, .3), 3, .5) + line('M200 120 L184 132', dark(c, .3), 3, .5))
    return shaded('bd', body, c) + craters + cracks + outline(body, c) + shine(92, 96, 14, 8) + face(128, 146, 2.1, expr)


def comet(expr):
    c = '#ffb35c'
    # Kuyruk: başın arkasından sağ üste doğru incelen, ucu sönen üç ışık şeridi.
    grad = ('<linearGradient id="ct" x1="0" y1="1" x2="1" y2="0">'
            '<stop offset="0" stop-color="#fff3c4" stop-opacity=".95"/><stop offset=".45" stop-color="#ffb35c" stop-opacity=".75"/>'
            '<stop offset="1" stop-color="#ff6a3a" stop-opacity="0"/></linearGradient>')
    streaks = ''.join(f'<path d="M{96 + dx} {168 + dy} L{238 + dx * .3:.0f} {18 + dy * .3:.0f} L{246 + dx * .3:.0f} {32 + dy * .3:.0f}Z" '
                      f'fill="url(#ct)" stroke="url(#ct)" stroke-width="{w}" stroke-linejoin="round"/>'
                      for dx, dy, w in [(-30, -30, 30), (0, 0, 44), (30, 30, 30)])
    tail = extra('tail', 120, 140, grad + streaks)
    head = circ(96, 168, 62)
    return tail + shaded('hd', head, c) + shine(70, 140, 13, 7) + face(96, 170, 2.0, expr)


def new_moon(expr):
    c = '#7c80a8'
    body = circ(128, 140, 92)
    craters = clipped('bd', flat(circ(84, 92, 14) + circ(184, 110, 10) + circ(176, 196, 16) + circ(74, 186, 9), dark(c, .2), .55))
    rim = f'<circle cx="128" cy="140" r="92" fill="none" stroke="#d9dbff" stroke-width="3" opacity=".7"/>'
    return shaded('bd', body, c) + craters + rim + shine(84, 88, 15, 8) + face(128, 146, 2.3, expr)


def crescent_path(c1, r1, c2, r2):
    """Büyük daireden (c1, r1) küçük dairenin (c2, r2) kestiği kısım çıkarılmış hilal."""
    (x1, y1), (x2, y2) = c1, c2
    d = math.hypot(x2 - x1, y2 - y1)
    a = (r1 * r1 - r2 * r2 + d * d) / (2 * d)
    h = math.sqrt(r1 * r1 - a * a)
    mx, my = x1 + a * (x2 - x1) / d, y1 + a * (y2 - y1) / d
    p1 = (mx + h * (y2 - y1) / d, my - h * (x2 - x1) / d)
    p2 = (mx - h * (y2 - y1) / d, my + h * (x2 - x1) / d)
    return (f'M{p1[0]:.1f} {p1[1]:.1f} A{r1} {r1} 0 1 0 {p2[0]:.1f} {p2[1]:.1f} '
            f'A{r2} {r2} 0 0 1 {p1[0]:.1f} {p1[1]:.1f}Z')


def crescent(expr):
    c = '#ffe27a'
    body = path(crescent_path((120, 140), 100, (176, 120), 84))
    return shaded("bd", body, c) + shine(56, 112, 10, 6) + face(64, 156, 1.5, expr)


def full_moon(expr):
    c = '#f7ecc4'
    body = circ(128, 140, 94)
    craters = clipped('bd', flat(circ(88, 96, 16) + circ(182, 120, 12) + circ(168, 196, 18) + circ(84, 190, 10) + circ(130, 70, 8),
                                 '#d9cfae', .7))
    return shaded('bd', body, c) + craters + outline(body, c) + shine(84, 92, 16, 9) + face(128, 146, 2.3, expr)


def earth(expr):
    c = '#3fa7d6'
    body = circ(128, 140, 94)
    land = clipped('bd', flat(path('M60 96 C 80 70, 120 74, 122 96 C 124 118, 96 124, 100 146 C 104 166, 80 180, 62 160 C 46 140, 44 114, 60 96Z')
                              + path('M150 120 C 170 100, 214 112, 220 140 C 226 170, 200 210, 170 214 C 150 216, 160 186, 148 170 C 136 156, 136 132, 150 120Z')
                              + path('M108 214 C 120 204, 140 210, 136 226 C 130 240, 104 236, 108 214Z'), '#5cc95a'))
    clouds = clipped('bd', flat(ell(150, 76, 34, 8, -10) + ell(80, 206, 30, 7, 8), '#ffffff', .75))
    return shaded('bd', body, c) + land + clouds + outline(body, c) + shine(84, 92, 16, 9) + face(128, 148, 2.3, expr)


def saturn(expr):
    c = '#e8b96a'
    ring = '#c9a7f0'
    back_ring = f'<path d="M20 150 C 20 120, 236 120, 236 150" stroke="{dark(ring, .2)}" stroke-width="16" fill="none" stroke-linecap="round"/>'
    body = circ(128, 140, 74)
    bands = clipped('bd', flat(ell(128, 112, 90, 8) + ell(128, 168, 90, 7), dark(c, .15), .5))
    front_ring = (f'<path d="M20 150 C 20 186, 236 186, 236 150" stroke="{ring}" stroke-width="16" fill="none" stroke-linecap="round"/>'
                  f'<path d="M30 158 C 50 176, 206 176, 226 158" stroke="#efe4ff" stroke-width="4" fill="none" stroke-linecap="round" opacity=".7"/>')
    return back_ring + shaded('bd', body, c) + bands + front_ring + shine(92, 96, 14, 8) + face(128, 136, 2.1, expr)


def sun(expr):
    c = '#ffc93c'
    rays = extra('spin', 128, 128, flat(''.join(
        f'<path d="M{128 + 86 * math.cos(a):.1f} {128 + 86 * math.sin(a):.1f} L{128 + 122 * math.cos(a + .1):.1f} {128 + 122 * math.sin(a + .1):.1f} '
        f'L{128 + 122 * math.cos(a - .1):.1f} {128 + 122 * math.sin(a - .1):.1f}Z"/>' for a in [k * math.pi / 6 for k in range(12)]), '#ffaa1f'))
    body = circ(128, 128, 82)
    return rays + shaded('bd', body, c) + shine(92, 92, 15, 8) + face(128, 134, 2.3, expr)


def shooting_star(expr):
    c = '#ffe066'
    trail = extra('tail', 120, 150, ''.join(line(f'M{110 - k * 10} {150 + k * 22} L{16 - k * 6} {236 - k * 4}', col, w, op)
                                           for k, col, w, op in [(0, '#ff9ad0', 14, .7), (1, '#9ad7ff', 12, .7), (-1, '#fff3b0', 12, .8)]))
    body = path(star_path(150, 108, 92, 44, points=5, curve=False))
    return trail + shaded('bd', body, c) + shine(130, 84, 12, 7) + face(150, 116, 1.9, expr)


def galaxy(expr):
    c = '#7b5cf0'

    def spiral(a0, col, width):
        pts = [(128 + (60 + 58 * t) * math.cos(a0 + 3.2 * t), 148 + (60 + 58 * t) * .78 * math.sin(a0 + 3.2 * t))
               for t in [k / 14 for k in range(15)]]
        d = 'M' + ' L'.join(f'{x:.1f} {y:.1f}' for x, y in pts)
        return (f'<path d="{d}" stroke="{col}" stroke-width="{width}" fill="none" stroke-linecap="round" stroke-linejoin="round" opacity=".9"/>'
                f'<path d="{d}" stroke="#ffffff" stroke-width="{width * .25:.1f}" fill="none" stroke-linecap="round" opacity=".55"/>')

    arms = extra('spin', 128, 148, spiral(0, '#b9a2ff', 22) + spiral(math.pi, '#ff9ad0', 22))
    stars = flat(''.join(circ(x, y, r) for x, y, r in [(30, 70, 3), (228, 228, 4), (222, 64, 3), (40, 230, 3), (128, 30, 2.5)]), '#ffffff', .9)
    body = circ(128, 148, 70)
    core = clipped('bd', flat(circ(128, 148, 40), '#ffd6f5', .35))
    return (stars + arms + shaded('bd', body, c) + core + shine(98, 116, 13, 7) + face(128, 152, 2.1, expr)
            + crown(128, 88, .85))


CHARS = [('Parıltı', sparkle), ('Göktaşı', rock), ('Kuyruklu yıldız', comet), ('Yeni ay', new_moon), ('Hilal', crescent),
         ('Dolunay', full_moon), ('Dünya', earth), ('Satürn', saturn), ('Güneş', sun), ('Kayan yıldız', shooting_star),
         ('Galaksi', galaxy)]
