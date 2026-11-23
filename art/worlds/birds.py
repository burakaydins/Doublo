"""Dünya 11: Kuşlar. 🥚 🐣 🐤 🐥 🐦 🐧 🦜 🦆 🦢 🦩 🦅

Gaga gövdeye çizilir, ağız katmanı gaganın üstüne oturur: sevinçte gaga açılmış gibi görünür.
"""
from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

BEAK = '#ffb020'
CHICK = '#ffd54f'
CHICK_WING = '#ffc531'  # shade() sarıyı kırmızıya kaydırıyor; kanat için sabit koyu sarı


def beak(cx, cy, w=14, h=10):
    return shaded(f'bk{cx}', path(f'M{cx - w} {cy} Q{cx} {cy - h} {cx + w} {cy} Q{cx} {cy + h * 1.2} {cx - w} {cy}Z'), BEAK)


def feet(xs, y, col=BEAK):
    return ''.join(line(f'M{x} {y} l-8 12 M{x} {y} l0 14 M{x} {y} l8 12', col, 5) for x in xs)


def egg(expr):
    c = '#f5ebdd'
    body = path('M128 30 C 178 30, 208 110, 208 160 C 208 206, 172 236, 128 236 C 84 236, 48 206, 48 160 C 48 110, 78 30, 128 30Z')
    specks = clipped('bd', flat(''.join(circ(x, y, r) for x, y, r in [(92, 96, 6), (160, 86, 5), (178, 150, 7), (80, 180, 6), (150, 206, 5)]), '#d9c3a5'))
    return shaded('bd', body, c) + specks + outline(body, c) + shine(96, 82, 13, 8) + face(128, 150, 2.1, expr)


def hatching(expr):
    head = circ(128, 110, 60)
    shell = path('M44 150 L64 132 L84 152 L104 130 L128 152 L152 130 L172 152 L192 132 L212 150 C 212 206, 176 236, 128 236 C 80 236, 44 206, 44 150Z')
    cap = shaded('cp', path('M86 66 L100 46 L118 62 L138 40 L156 60 L170 50 C 160 30, 100 26, 86 66Z'), '#f5ebdd')
    return (shaded('hd', head, CHICK) + cap + beak(128, 124) + shaded('sh', shell, '#f5ebdd') + shine(98, 82, 11, 6)
            + face(128, 104, 1.8, expr, mouth_at=(128, 122)))


def chick_side(expr):
    body = ell(140, 160, 80, 66)
    head = circ(96, 104, 52)
    wing = extra('wing', 156, 140, shaded('wg', path('M150 138 C 190 130, 214 160, 196 190 C 176 186, 154 170, 150 138Z'), CHICK_WING))
    tail = flat(path('M212 150 L240 132 L232 160Z'), CHICK_WING)
    return (feet((120, 160), 220) + tail + shaded('bd', body, CHICK) + shaded('hd', head, CHICK) + wing
            + flat(path('M52 104 L30 112 L52 120Z'), BEAK) + shine(78, 76, 11, 6) + face(96, 98, 1.6, expr, mouth_at=(66, 116)))


def chick_front(expr):
    body = circ(128, 140, 84)
    wing = lambda x, d: extra('wing', x - d * 10, 130, shaded(f'w{d}', ell(x, 150, 22, 40, d * -25), CHICK_WING))  # noqa: E731
    tuft = flat(path('M118 58 Q122 36 132 52 Q140 34 142 58Z'), CHICK_WING)
    return (feet((104, 152), 218) + wing(46, -1) + wing(210, 1) + shaded('bd', body, CHICK) + tuft + beak(128, 146)
            + shine(92, 98, 14, 8) + face(128, 126, 2.0, expr, mouth_at=(128, 144)))


def bluebird(expr):
    c = '#64b5f6'
    tail = extra('tail', 196, 160, shaded('tl', path('M192 150 L244 136 L236 160 L246 178 L190 176Z'), shade(c, -.06)))
    body = path('M40 120 C 40 74, 80 54, 120 58 C 168 62, 204 110, 204 158 C 204 206, 164 228, 120 226 C 70 224, 40 180, 40 120Z')
    belly = clipped('bd', flat(ell(108, 186, 66, 46), '#fff3e0'))
    wing = extra('wing', 140, 130, shaded('wg', path('M120 130 C 160 112, 200 140, 190 184 C 160 182, 124 164, 120 130Z'), shade(c, -.08)))
    return (feet((100, 140), 224, '#8d6e63') + tail + shaded('bd', body, c) + belly + wing
            + flat(path('M42 120 L16 128 L42 138Z'), BEAK) + shine(76, 86, 12, 7) + face(84, 112, 1.7, expr, mouth_at=(48, 130)))


def penguin(expr):
    c = '#37474f'
    flipper = lambda x, d: extra('wing', x - d * 4, 120, shaded(f'f{d}', ell(x, 152, 16, 46, d * -20), c))  # noqa: E731
    body = path('M128 30 C 184 30, 206 90, 206 150 C 206 204, 172 234, 128 234 C 84 234, 50 204, 50 150 C 50 90, 72 30, 128 30Z')
    belly = clipped('bd', flat(path('M128 70 C 168 74, 184 120, 184 160 C 184 200, 158 226, 128 226 C 98 226, 72 200, 72 160 C 72 120, 88 74, 128 70Z'), '#fafafa'))
    return (feet((104, 152), 226, '#ff9800') + flipper(46, -1) + flipper(210, 1) + shaded('bd', body, c) + belly + beak(128, 118, 12, 8)
            + shine(92, 62, 11, 6) + face(128, 100, 1.9, expr, mouth_at=(128, 116)))


def parrot(expr):
    c = '#43a047'
    tail = extra('tail', 150, 200, flat(path('M140 196 L150 250 L166 196Z'), '#e53935') + flat(path('M160 194 L184 244 L188 190Z'), '#1e88e5'))
    body = path('M70 110 C 70 60, 110 40, 140 44 C 186 50, 206 100, 198 150 C 190 196, 160 210, 130 206 C 96 202, 70 170, 70 110Z')
    head_patch = clipped('bd', flat(circ(116, 84, 52), '#e53935'))
    wing = extra('wing', 150, 120, shaded('wg', path('M146 112 C 190 104, 204 150, 182 190 C 160 180, 146 156, 146 112Z'), '#1e88e5'))
    hooked = shaded('bk', path('M62 92 C 50 92, 40 104, 46 122 C 52 116, 60 114, 70 116Z'), '#fff3c4')
    return (tail + shaded('bd', body, c) + head_patch + wing + hooked + shine(100, 64, 11, 6)
            + face(108, 92, 1.7, expr, mouth_at=(60, 110)))


def duck(expr):
    body = ell(140, 172, 92, 56)
    head = circ(92, 98, 50)
    neck_ring = flat(path('M66 136 Q92 150 120 138 L120 146 Q92 158 66 144Z'), '#ffffff')
    wing = extra('wing', 156, 156, shaded('wg', path('M136 150 C 176 136, 220 150, 216 186 C 186 196, 150 186, 136 150Z'), '#8d6e63'))
    tail = flat(path('M224 158 L246 140 L238 172Z'), '#5d4037')
    bill = shaded('bl', path('M44 100 C 24 98, 18 116, 30 120 C 40 124, 52 118, 54 110Z'), '#ffc107')
    return (tail + shaded('bd', body, '#a1887f') + wing + shaded('hd', head, '#2e7d32') + neck_ring + bill
            + shine(74, 74, 11, 6) + face(96, 92, 1.6, expr, mouth_at=(36, 110)))


def swan(expr):
    c = '#fafafa'
    body = path('M60 186 C 60 150, 110 136, 160 144 C 206 150, 236 172, 232 200 C 226 226, 170 232, 120 228 C 80 226, 60 210, 60 186Z')
    neck = line('M88 176 C 60 140, 70 90, 104 72', shade(c, -.25, 0, 10), 32) + line('M88 176 C 60 140, 70 90, 104 72', c, 26)
    head = circ(112, 70, 30)
    wing = extra('wing', 150, 170, shaded('wg', path('M130 164 C 170 140, 222 160, 222 192 C 186 200, 150 196, 130 164Z'), shade(c, -.03)))
    bill = shaded('bl', path('M138 64 L168 74 L138 84Z'), '#ff7043')
    return (shaded('bd', body, c) + neck + wing + shaded('hd', head, c) + bill + shine(100, 56, 8, 5)
            + face(114, 66, 1.3, expr, mouth_at=(146, 74)))


def flamingo(expr):
    c = '#f48fb1'
    legs = line('M150 170 L150 246', '#e57399', 6) + line('M138 172 L130 206 L150 214', '#e57399', 6)
    body = ell(150, 154, 64, 40, -10)
    neck = line('M110 150 C 70 120, 60 70, 92 50 C 112 40, 126 56, 116 74', shade(c, -.15, 0, 10), 24) + line('M110 150 C 70 120, 60 70, 92 50 C 112 40, 126 56, 116 74', c, 18)
    head = circ(108, 70, 24)
    bill = flat(path('M120 70 Q140 72 138 96 Q128 86 118 80Z'), '#37474f')
    wing = extra('wing', 156, 146, shaded('wg', path('M140 140 C 176 128, 210 140, 208 166 C 180 176, 150 168, 140 140Z'), shade(c, -.05)))
    return (legs + shaded('bd', body, c) + wing + neck + shaded('hd', head, c) + bill + shine(98, 58, 7, 4)
            + face(104, 66, 1.1, expr, mouth_at=(126, 78)))


def eagle(expr):
    c = '#8d6e63'
    wing = lambda d: extra('wing', 128 + d * 40, 140, shaded(f'w{d}', path(  # noqa: E731
        f'M{128 + d * 40} 130 C {128 + d * 100} 100, {128 + d * 126} 120, {128 + d * 124} 170 C {128 + d * 100} 176, {128 + d * 70} 176, {128 + d * 40} 170Z'), shade(c, -.06)))
    body = ell(128, 170, 56, 64)
    head = circ(128, 100, 48)
    bill = shaded('bl', path('M118 112 L138 112 C 140 132, 132 142, 124 140 Z'), '#ffc107')
    return (feet((112, 144), 228, '#ffc107') + wing(-1) + wing(1) + shaded('bd', body, c) + shaded('hd', head, '#fafafa') + bill
            + shine(104, 74, 10, 6) + face(128, 96, 1.7, expr, mouth_at=(128, 120)) + crown(128, 58, .7))


CHARS = [('Yumurta', egg), ('Yumurtadan çıkan civciv', hatching), ('Civciv', chick_side), ('Önden civciv', chick_front),
         ('Mavi kuş', bluebird), ('Penguen', penguin), ('Papağan', parrot), ('Ördek', duck), ('Kuğu', swan),
         ('Flamingo', flamingo), ('Kartal', eagle)]
