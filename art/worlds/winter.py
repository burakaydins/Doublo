"""Dünya 18: Kış. ❄️ ⛄ ☃️ 🧤 🧣 🎿 ⛸️ 🛷 (karlı çam) 🎁 (kutup ayısı)

Belge 4 notu: 🎄 ve 🎅 kültürel olarak nötr bir kış teması içinde kalmalı. Öneri: 🎄 yerine süssüz karlı çam,
🎅 yerine taçlı kutup ayısı.
"""
import math

from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

SNOW = '#f4f8fc'


def snowflake(expr):
    arms = ''
    for k in range(6):
        a = math.radians(k * 60 - 90)
        x2, y2 = 128 + 104 * math.cos(a), 132 + 104 * math.sin(a)
        arms += line(f'M128 132 L{x2:.0f} {y2:.0f}', '#90caf9', 14)
        for d in (.55, .8):
            bx, by = 128 + 104 * d * math.cos(a), 132 + 104 * d * math.sin(a)
            for s in (-1, 1):
                arms += line(f'M{bx:.0f} {by:.0f} l{22 * math.cos(a + s * .8):.0f} {22 * math.sin(a + s * .8):.0f}', '#90caf9', 9)
    return extra('spin', 128, 132, arms) + shaded('bd', circ(128, 132, 46), '#b3e5fc') + shine(112, 116, 8, 5) + face(128, 136, 1.7, expr)


def small_snowman(expr):
    bottom = circ(128, 182, 60)
    head = circ(128, 92, 44)
    nose = flat(path('M128 102 L160 108 L128 112Z'), '#ff8a1a')
    buttons = flat(circ(128, 166, 5) + circ(128, 190, 5), '#455a64')
    return shaded('bt', bottom, SNOW) + shaded('hd', head, SNOW) + nose + buttons + shine(108, 70, 9, 5) + face(128, 90, 1.6, expr, mouth_at=(128, 120))


def snowman(expr):
    bottom = circ(128, 192, 50)
    middle = circ(128, 128, 40)
    head = circ(128, 74, 34)
    hat = shaded('ht', '<rect x="100" y="20" width="56" height="34" rx="6"/>', '#37474f') + flat('<rect x="88" y="50" width="80" height="8" rx="4"/>', '#37474f')
    scarf = extra('fin', 128, 104, flat('<rect x="92" y="98" width="72" height="14" rx="7"/>', '#e53935') + flat('<rect x="140" y="104" width="16" height="40" rx="6"/>', '#e53935'))
    arms = line('M90 128 L44 100', '#795548', 5) + line('M166 128 L212 100', '#795548', 5)
    nose = flat(path('M128 80 L152 86 L128 90Z'), '#ff8a1a')
    return (arms + shaded('bt', bottom, SNOW) + shaded('md', middle, SNOW) + shaded('hd', head, SNOW) + hat + scarf + nose
            + face(128, 72, 1.4, expr, mouth_at=(128, 92)))


def mitten(expr):
    c = '#ef5350'
    body = path('M70 220 L70 110 C 70 70, 100 50, 130 50 C 170 50, 190 80, 190 120 L190 220Z')
    thumb = shaded('th', ell(196, 130, 26, 36, 30), c)
    cuff = shaded('cf', '<rect x="60" y="196" width="140" height="42" rx="12"/>', '#fafafa')
    pattern = clipped('bd', flat(''.join(circ(x, 160, 6) for x in (96, 128, 160)), '#fafafa', .9))
    return thumb + shaded('bd', body, c) + pattern + cuff + shine(96, 80, 11, 6) + face(130, 118, 1.9, expr)


def scarf(expr):
    c = '#43a047'
    # Sarılı atkı: üstte kalın bant, önde düğüm (yüz burada), düğümden sarkan iki uç.
    band = '<rect x="30" y="70" width="196" height="64" rx="30"/>'
    stripes = clipped('bn', ''.join(line(f'M{x} 60 L{x} 140', '#fafafa', 7, .7) for x in (66, 100, 156, 190)))
    tails = extra('fin', 128, 130, shaded('t1', path('M104 120 L146 120 L132 228 L92 222Z'), c)
                  + shaded('t2', path('M128 124 L164 124 L178 226 L140 232Z'), shade(c, .03))
                  + flat(''.join(f'<rect x="{x}" y="226" width="6" height="14" rx="3"/>' for x in (96, 106, 116, 144, 154, 164)), c))
    knot = circ(128, 118, 40)
    return shaded('bn', band, c) + stripes + tails + shaded('kn', knot, shade(c, .04)) + shine(64, 84, 10, 5) + face(128, 120, 1.7, expr)


def skis(expr):
    skis_ = (line('M40 220 L200 40', '#1e88e5', 16) + line('M56 40 L216 220', '#e53935', 16)
             + line('M200 40 q12 -14 4 -24', '#1e88e5', 16) + line('M56 40 q-12 -14 -4 -24', '#e53935', 16))
    badge = circ(128, 130, 44)
    return skis_ + shaded('bd', badge, '#fafafa') + shine(112, 108, 8, 5) + face(128, 134, 1.7, expr)


def skate(expr):
    c = '#fafafa'
    boot = path('M70 60 L140 60 L146 140 C 196 144, 214 162, 214 182 L214 196 L64 196 Z')
    laces = clipped('bd', ''.join(line(f'M96 {y} L120 {y}', '#90a4ae', 3) for y in (80, 98, 116)))
    blade = flat('<rect x="56" y="210" width="168" height="10" rx="5"/>', '#b0bec5') + flat('<rect x="86" y="196" width="10" height="16"/><rect x="186" y="196" width="10" height="16"/>', '#90a4ae')
    return blade + shaded('bd', boot, c) + laces + outline(boot, c) + shine(84, 76, 9, 5) + face(166, 172, 1.4, expr)


def sled(expr):
    c = '#e53935'
    body = path('M24 120 L210 120 C 232 120, 240 140, 230 160 L40 160 C 30 160, 24 150, 24 140Z')
    runners = line('M30 196 L214 196 C 240 196, 244 168, 226 160', '#78909c', 8) + line('M70 160 L70 196 M180 160 L180 196', '#78909c', 6)
    slats = clipped('bd', ''.join(line(f'M{x} 120 L{x} 160', dark(c, .25), 3, .5) for x in range(60, 220, 30)))
    rope = extra('fin', 230, 140, line('M230 140 Q246 110 230 96', '#d7a26b', 4))
    return rope + runners + shaded('bd', body, c) + slats + shine(50, 128, 9, 4) + face(128, 140, 1.5, expr)


def snowy_pine(expr):
    c = '#2e7d32'
    trunk = flat('<rect x="114" y="200" width="28" height="40" rx="6"/>', '#795548')
    tiers = ''.join(shaded(f't{i}', path(f'M128 {y} L{128 + w} {y + h} Q128 {y + h + 14} {128 - w} {y + h}Z'), c)
                    for i, (y, w, h) in enumerate([(116, 96, 92), (68, 76, 78), (24, 54, 62)]))
    snow = flat(path('M40 206 Q84 196 128 210 Q172 196 216 206 L208 196 Q168 186 128 198 Q88 186 48 196Z')
                + path('M58 144 Q92 134 128 146 Q164 134 198 144 L190 134 Q160 126 128 136 Q96 126 66 134Z')
                + path('M78 84 Q104 76 128 86 Q152 76 178 84 L170 74 Q150 68 128 76 Q106 68 86 74Z')
                + path('M110 42 L128 22 L146 42 Q136 48 128 42 Q120 48 110 42Z'), SNOW)
    return trunk + tiers + snow + face(128, 168, 1.8, expr)


def gift(expr):
    c = '#ab47bc'
    box = '<rect x="40" y="104" width="176" height="128" rx="12"/>'
    lid = shaded('ld', '<rect x="30" y="80" width="196" height="36" rx="10"/>', shade(c, .03))
    ribbon = flat('<rect x="116" y="80" width="24" height="152"/>', '#ffd54f')
    bow = extra('fin', 128, 80, shaded('bw', ell(100, 66, 30, 18, -20) + ell(156, 66, 30, 18, 20), '#ffd54f') + flat(circ(128, 74, 10), '#ffca28'))
    return shaded('bx', box, c) + lid + ribbon + bow + shine(62, 92, 10, 5) + face(78, 172, 1.6, expr)


def polar_bear(expr):
    c = '#f5f7fa'
    ears = shaded('ea', circ(66, 78, 26) + circ(190, 78, 26), c) + flat(circ(66, 80, 13) + circ(190, 80, 13), '#d7dde5')
    head = ell(128, 144, 88, 80)
    muzzle = ell(128, 176, 40, 30)
    nose = flat(ell(128, 162, 12, 8), '#37474f')
    scarf = flat(path('M56 214 Q128 236 200 214 L200 236 Q128 252 56 236Z'), '#5aa0d8')
    return (ears + shaded('hd', head, c) + shaded('mz', muzzle, '#eef2f6') + nose + scarf + shine(88, 98, 14, 8)
            + face(128, 130, 2.0, expr, mouth_at=(128, 184)) + crown(128, 66, .8))


CHARS = [('Kar tanesi', snowflake), ('Küçük kardan adam', small_snowman), ('Kardan adam', snowman), ('Eldiven', mitten),
         ('Atkı', scarf), ('Kayak', skis), ('Paten', skate), ('Kızak', sled), ('Karlı çam', snowy_pine), ('Hediye', gift),
         ('Kutup ayısı', polar_bear)]
