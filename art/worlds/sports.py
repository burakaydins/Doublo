"""Dünya 13: Spor. 🏓 ⚾ 🎾 🏐 ⚽ 🏈 🏀 🥉 🥈 🥇 🏆

Madalyalarda numara kurdele düğümünde, yüz madalyanın kendisinde (ikisi karışmasın).
"""
import math

from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

GOLD = '#ffcf3f'


def ping_pong(expr):
    c = '#e53935'
    handle = shaded('hn', '<rect x="150" y="170" width="28" height="76" rx="12" transform="rotate(-35 164 208)"/>', '#a1704a')
    paddle = circ(110, 112, 78)
    ball = extra('light', 206, 60, shaded('bl', circ(206, 60, 18), '#fafafa'))
    return handle + shaded('bd', paddle, c) + ball + shine(76, 74, 13, 7) + face(110, 118, 2.0, expr)


def baseball(expr):
    c = '#f5f5f5'
    body = circ(128, 136, 90)
    seams = clipped('bd', line('M62 64 C 96 100, 96 172, 62 208', '#e53935', 4) + line('M194 64 C 160 100, 160 172, 194 208', '#e53935', 4)
                    + ''.join(line(f'M{x - 7} {y} l12 -6', '#e53935', 3) for x, y in [(78, 90), (88, 116), (92, 142), (88, 168), (78, 192)])
                    + ''.join(line(f'M{x - 5} {y} l12 6', '#e53935', 3) for x, y in [(178, 90), (168, 116), (164, 142), (168, 168), (178, 192)]))
    return shaded('bd', body, c) + seams + outline(body, c) + shine(92, 92, 14, 8) + face(128, 140, 2.1, expr)


def tennis(expr):
    c = '#d4e157'
    body = circ(128, 136, 88)
    curves = clipped('bd', line('M40 86 C 100 110, 100 162, 40 190', '#ffffff', 8) + line('M216 86 C 156 110, 156 162, 216 190', '#ffffff', 8))
    return shaded('bd', body, c) + curves + outline(body, c) + shine(92, 92, 14, 8) + face(128, 140, 2.1, expr)


def volleyball(expr):
    body = circ(128, 136, 88)
    panels = clipped('bd', flat(path('M128 136 C 128 90, 150 60, 190 56 L230 100 C 190 96, 160 110, 128 136Z'), '#ffd54f')
                     + flat(path('M128 136 C 90 160, 70 196, 80 232 L30 200 C 60 186, 90 166, 128 136Z'), '#42a5f5')
                     + line('M128 136 C 128 90, 150 60, 190 56', '#b0bec5', 3) + line('M128 136 C 90 160, 70 196, 80 232', '#b0bec5', 3)
                     + line('M128 136 C 170 150, 200 176, 214 214', '#b0bec5', 3))
    return shaded('bd', body, '#fafafa') + panels + outline(body, '#fafafa') + shine(92, 92, 14, 8) + face(128, 150, 2.0, expr)


def soccer(expr):
    body = circ(128, 136, 88)

    def pent(cx, cy, r, rot=-90):
        return path('M' + ' L'.join(f'{cx + r * math.cos(math.radians(rot + k * 72)):.1f} {cy + r * math.sin(math.radians(rot + k * 72)):.1f}' for k in range(5)) + 'Z')

    patches = clipped('bd', flat(pent(128, 88, 20) + pent(60, 132, 18, -54) + pent(196, 132, 18, -126) + pent(86, 206, 18, -18)
                                 + pent(170, 206, 18, -162), '#37474f'))
    return shaded('bd', body, '#fafafa') + patches + outline(body, '#fafafa') + shine(92, 92, 14, 8) + face(128, 146, 2.0, expr)


def football(expr):
    c = '#8d5524'
    body = path('M24 136 C 40 76, 216 76, 232 136 C 216 196, 40 196, 24 136Z')
    laces = line('M96 104 L160 104', '#fafafa', 5) + ''.join(line(f'M{x} 96 L{x} 112', '#fafafa', 4) for x in (104, 118, 132, 146))
    stripes = clipped('bd', line('M52 90 C 44 120, 44 152, 52 182', '#fafafa', 6) + line('M204 90 C 212 120, 212 152, 204 182', '#fafafa', 6))
    return shaded('bd', body, c) + stripes + laces + shine(70, 110, 12, 6) + face(128, 144, 2.0, expr)


def basketball(expr):
    c = '#fb8c00'
    body = circ(128, 136, 90)
    # Çizgiler yüzün üstünden geçmesin: yatay çizgi yukarıda, dikey çizgi yok, yan kavisler kenarda.
    lines_ = clipped('bd', line('M38 104 C 90 92, 166 92, 218 104', '#4e342e', 4)
                     + line('M70 56 C 100 100, 96 176, 58 214', '#4e342e', 4) + line('M186 56 C 156 100, 160 176, 198 214', '#4e342e', 4))
    return shaded('bd', body, c) + lines_ + outline(body, c) + shine(92, 76, 13, 7) + face(128, 158, 2.0, expr)


def medal(expr, color, number):
    ribbon = shaded('rb', path('M88 20 L120 20 L136 100 L104 100Z'), '#e53935') + shaded('rb2', path('M168 20 L136 20 L120 100 L152 100Z'), '#1e88e5')
    knot = shaded('kn', circ(128, 100, 20), shade(color, -.05))
    num = f'<text x="128" y="108" font-family="Arial Rounded MT Bold, Arial, sans-serif" font-size="22" font-weight="bold" text-anchor="middle" fill="{dark(color, .55)}">{number}</text>'
    disc = circ(128, 166, 66)
    rim = f'<circle cx="128" cy="166" r="54" fill="none" stroke="{light(color, .35)}" stroke-width="4" opacity=".7"/>'
    glint = extra('light', 170, 130, flat(path('M170 116 L174 128 L186 132 L174 136 L170 148 L166 136 L154 132 L166 128Z'), '#ffffff', .9))
    return ribbon + shaded('bd', disc, color) + rim + knot + num + glint + shine(96, 136, 12, 7) + face(128, 170, 2.0, expr)


def bronze(expr):
    return medal(expr, '#cd7f32', 3)


def silver(expr):
    return medal(expr, '#c0c4cc', 2)


def gold(expr):
    return medal(expr, GOLD, 1)


def trophy(expr):
    c = GOLD
    handles = (f'<path d="M64 76 C 20 76, 22 150, 74 150" stroke="{dark(c, .3)}" stroke-width="16" fill="none" stroke-linecap="round"/>'
               f'<path d="M64 76 C 20 76, 22 150, 74 150" stroke="{c}" stroke-width="10" fill="none" stroke-linecap="round"/>'
               f'<path d="M192 76 C 236 76, 234 150, 182 150" stroke="{dark(c, .3)}" stroke-width="16" fill="none" stroke-linecap="round"/>'
               f'<path d="M192 76 C 236 76, 234 150, 182 150" stroke="{c}" stroke-width="10" fill="none" stroke-linecap="round"/>')
    cup = path('M56 62 L200 62 C 200 140, 170 176, 128 178 C 86 176, 56 140, 56 62Z')
    stem_ = shaded('st', path('M112 176 L144 176 L150 206 L106 206Z'), shade(c, -.05))
    base = shaded('bs', '<rect x="70" y="204" width="116" height="34" rx="8"/>', '#8d6e63')
    plate = flat('<rect x="98" y="214" width="60" height="14" rx="3"/>', '#ffe082')
    return (handles + stem_ + base + plate + shaded('cp', cup, c) + shine(86, 86, 12, 7) + face(128, 118, 2.0, expr)
            + crown(128, 62, .7))


CHARS = [('Masa tenisi', ping_pong), ('Beyzbol', baseball), ('Tenis topu', tennis), ('Voleybol', volleyball), ('Futbol', soccer),
         ('Amerikan futbolu', football), ('Basketbol', basketball), ('Bronz madalya', bronze), ('Gümüş madalya', silver),
         ('Altın madalya', gold), ('Kupa', trophy)]
