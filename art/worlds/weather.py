"""Dünya 12: Hava. 💧 🌧️ ☁️ ⛅ 🌤️ ☀️ 🌈 🌩️ ⛈️ 🌪️ 🌀

☀️ Uzay dünyasında da var; buradaki güneş yumuşak dalgalı ışınlı, daha sıcak tonda (ayırt edilsin diye).
"""
import math

from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

CLOUD = '#f4f7fb'


def cloud_shape(cx, cy, s=1.0):
    pts = [(-52, 10, 34), (-20, -18, 42), (24, -12, 38), (54, 12, 30), (0, 18, 44)]
    return ''.join(circ(cx + dx * s, cy + dy * s, r * s) for dx, dy, r in pts)


def cloud_body(uid, cx, cy, s, color):
    """Bulut: yumakları tek tek gölgelendirilmiş (iç çizgiler görünmesin), en önde orta yumak."""
    pts = [(-52, 10, 34), (54, 12, 30), (-20, -18, 42), (24, -12, 38), (0, 18, 44)]
    return ''.join(shaded(f'{uid}{i}', circ(cx + dx * s, cy + dy * s, r * s), color) for i, (dx, dy, r) in enumerate(pts))


def droplet(expr):
    c = '#4fc3f7'
    body = path('M128 30 C 150 80, 200 120, 200 168 C 200 210, 168 236, 128 236 C 88 236, 56 210, 56 168 C 56 120, 106 80, 128 30Z')
    return shaded('bd', body, c) + shine(98, 128, 12, 7) + face(128, 172, 2.1, expr)


def rain_cloud(expr):
    c = '#90a4ae'
    drops = extra('light', 128, 200, flat(''.join(path(f'M{x} {y} q-6 10 0 16 q6 -6 0 -16Z') for x, y in [(78, 188), (110, 204), (146, 192), (178, 208)]), '#4fc3f7'))
    return drops + cloud_body('c', 128, 120, 1.25, c) + shine(84, 86, 12, 7) + face(128, 132, 2.0, expr)


def cloud(expr):
    return cloud_body('c', 128, 134, 1.4, CLOUD) + shine(80, 94, 14, 8) + face(128, 146, 2.1, expr)


def sun_cloud(expr):
    sun = shaded('sn', circ(92, 92, 56), '#ffc107')
    return sun + cloud_body('c', 144, 156, 1.15, CLOUD) + shine(70, 66, 11, 6) + face(144, 166, 1.9, expr)


def sun_small_cloud(expr):
    rays = ''.join(line(f'M{108 + 70 * math.cos(a):.0f} {112 + 70 * math.sin(a):.0f} L{108 + 92 * math.cos(a):.0f} {112 + 92 * math.sin(a):.0f}', '#ffb300', 8)
                   for a in [k * math.pi / 4 for k in range(8)])
    sun = shaded('sn', circ(108, 112, 60), '#ffd54f')
    return rays + sun + cloud_body('c', 180, 186, .7, CLOUD) + shine(84, 86, 12, 7) + face(108, 116, 2.0, expr)


def warm_sun(expr):
    c = '#ffb74d'
    wave = ''.join(f'{128 + (102 if k % 2 else 86) * math.cos(k * math.pi / 12):.1f} {128 + (102 if k % 2 else 86) * math.sin(k * math.pi / 12):.1f} '
                   for k in range(24))
    glow = extra('spin', 128, 128, shaded('gl', path('M' + wave.replace(' ', ' ', 1).strip().replace('  ', ' ') + 'Z'), '#ffcc80'))
    body = circ(128, 128, 74)
    return glow + shaded('bd', body, c) + shine(96, 94, 14, 8) + face(128, 134, 2.2, expr)


def rainbow(expr):
    bands = ['#ef5350', '#ffa726', '#ffee58', '#66bb6a', '#42a5f5', '#ab47bc']
    arcs = ''.join(f'<path d="M{40 + i * 12} 196 A{88 - i * 12} {88 - i * 12} 0 0 1 {216 - i * 12} 196" stroke="{col}" stroke-width="13" fill="none"/>'
                   for i, col in enumerate(bands))
    return (arcs + cloud_body('l', 52, 200, .55, CLOUD) + cloud_body('r', 204, 200, .55, CLOUD)
            + face(128, 172, 1.8, expr))


def lightning_cloud(expr):
    c = '#78909c'
    bolt = extra('light', 128, 200, shaded('bt', path('M130 160 L104 210 L126 210 L112 248 L156 194 L134 194 L150 160Z'), '#ffeb3b'))
    return bolt + cloud_body('c', 128, 116, 1.25, c) + shine(84, 82, 12, 7) + face(128, 126, 2.0, expr)


def thunderstorm(expr):
    c = '#5c6b8a'
    rain = flat(''.join(path(f'M{x} {y} q-6 10 0 16 q6 -6 0 -16Z') for x, y in [(70, 196), (98, 214), (176, 206), (196, 190)]), '#4fc3f7')
    bolt = extra('light', 140, 200, shaded('bt', path('M144 160 L118 210 L140 210 L126 248 L170 194 L148 194 L164 160Z'), '#ffeb3b'))
    return rain + bolt + cloud_body('c', 128, 112, 1.4, c) + shine(80, 76, 12, 7) + face(128, 124, 2.0, expr)


def tornado(expr):
    c = '#9e9e9e'
    layers = [(128, 64, 92, 22), (128, 100, 76, 20), (124, 134, 60, 18), (120, 166, 44, 16), (122, 196, 30, 14), (128, 222, 18, 12)]
    swirl = extra('fin', 128, 64, ''.join(shaded(f't{i}', ell(x, y, rx, ry), shade(c, .02 * i)) for i, (x, y, rx, ry) in enumerate(layers)))
    debris = flat(circ(60, 150, 6) + circ(196, 120, 5) + circ(70, 210, 4), '#8d6e63')
    return debris + swirl + face(126, 102, 1.8, expr)


def cyclone(expr):
    c = '#4fa3e0'
    disc = circ(128, 136, 92)
    pts = [(128 + 5.6 * t * math.cos(t), 136 + 5.6 * t * math.sin(t)) for t in [k * .25 for k in range(0, 60)]]
    swirl = extra('spin', 128, 136, '<path d="M' + ' L'.join(f'{x:.1f} {y:.1f}' for x, y in pts)
                  + '" stroke="#e3f2fd" stroke-width="12" fill="none" stroke-linecap="round" opacity=".75"/>')
    return shaded('bd', disc, c) + swirl + shine(88, 92, 14, 8) + face(128, 142, 2.0, expr) + crown(128, 50, .75)


CHARS = [('Damla', droplet), ('Yağmur bulutu', rain_cloud), ('Bulut', cloud), ('Parçalı bulutlu', sun_cloud),
         ('Az bulutlu', sun_small_cloud), ('Güneş', warm_sun), ('Gökkuşağı', rainbow), ('Şimşek', lightning_cloud),
         ('Fırtına', thunderstorm), ('Hortum', tornado), ('Kasırga', cyclone)]
