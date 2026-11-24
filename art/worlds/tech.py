"""Dünya 20: Teknoloji. 🔋 💡 📟 📞 📱 ⌚ 💻 🖥️ 📡 🛰️ 🤖

Cihazlar hiçbir markaya benzemez: logo yok, kendine özgü yuvarlak hatlar.
"""
from kit import GOLD, circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

SCREEN = '#c8f0dc'


def battery(expr):
    c = '#7cb342'
    cap = flat('<rect x="108" y="30" width="40" height="22" rx="6"/>', '#455a64')
    body = '<rect x="64" y="48" width="128" height="184" rx="22"/>'
    level = clipped('bd', flat('<rect x="64" y="140" width="128" height="100"/>', '#558b2f', .6))
    bolt = flat(path('M136 70 L112 112 L130 112 L118 146 L146 100 L128 100Z'), '#fff59d')
    return cap + shaded('bd', body, c) + level + bolt + shine(86, 74, 9, 5) + face(128, 180, 2.0, expr)


def bulb(expr):
    glass = path('M128 30 C 180 30, 206 70, 200 112 C 196 140, 172 154, 166 180 L90 180 C 84 154, 60 140, 56 112 C 50 70, 76 30, 128 30Z')
    base_ = flat(''.join(f'<rect x="92" y="{y}" width="72" height="14" rx="6"/>' for y in (182, 200, 218)), '#90a4ae')
    glow = extra('light', 128, 104, flat(circ(128, 104, 104), '#fff59d', .25))
    return glow + base_ + shaded('gl', glass, '#ffeb3b') + shine(94, 66, 13, 7) + face(128, 116, 2.0, expr)


def pager(expr):
    c = '#90a4ae'
    body = '<rect x="36" y="70" width="184" height="130" rx="22"/>'
    screen = flat('<rect x="56" y="88" width="144" height="54" rx="8"/>', SCREEN)
    buttons = flat(circ(90, 172, 10) + circ(128, 172, 10) + circ(166, 172, 10), '#607d8b')
    clip = flat('<rect x="100" y="56" width="56" height="18" rx="6"/>', '#607d8b')
    return clip + shaded('bd', body, c) + screen + buttons + shine(62, 80, 9, 5) + face(128, 114, 1.6, expr)


def phone(expr):
    c = '#e53935'
    body = path('M48 236 L60 140 C 64 112, 192 112, 196 140 L208 236Z')
    handset = shaded('hs', path('M30 112 C 30 70, 226 70, 226 112 L196 128 C 188 100, 68 100, 60 128Z'), shade(c, -.04))
    dial = flat(circ(128, 204, 26), '#fafafa') + flat(''.join(circ(128 + 17 * __import__('math').cos(a), 204 + 17 * __import__('math').sin(a), 3.5)
                                                             for a in [k * .63 for k in range(10)]), '#b0bec5')
    return handset + shaded('bd', body, c) + dial + shine(80, 140, 9, 5) + face(128, 148, 1.6, expr, mouth_at=(128, 164))


def smartphone(expr):
    body = '<rect x="68" y="24" width="120" height="216" rx="26"/>'
    screen = flat('<rect x="78" y="40" width="100" height="184" rx="18"/>', SCREEN)
    notch = flat('<rect x="112" y="46" width="32" height="8" rx="4"/>', '#37474f')
    return shaded('bd', body, '#42a5f5') + screen + notch + shine(92, 62, 8, 5) + face(128, 132, 2.0, expr)


def watch(expr):
    strap = flat('<rect x="96" y="10" width="64" height="236" rx="18"/>', '#455a64')
    case_ = '<rect x="58" y="62" width="140" height="132" rx="40"/>'
    screen = flat('<rect x="74" y="78" width="108" height="100" rx="30"/>', SCREEN)
    crown_btn = flat('<rect x="196" y="112" width="12" height="28" rx="5"/>', '#90a4ae')
    return strap + crown_btn + shaded('cs', case_, '#607d8b') + screen + shine(86, 82, 8, 5) + face(128, 128, 1.9, expr)


def laptop(expr):
    lid = '<rect x="44" y="40" width="168" height="124" rx="14"/>'
    screen = flat('<rect x="56" y="52" width="144" height="100" rx="8"/>', SCREEN)
    base_ = shaded('bs', path('M20 172 L236 172 L222 204 L34 204Z'), '#b0bec5') + flat('<rect x="100" y="176" width="56" height="8" rx="4"/>', '#90a4ae')
    return shaded('ld', lid, '#78909c') + screen + base_ + shine(66, 58, 8, 4) + face(128, 102, 1.9, expr)


def monitor(expr):
    frame_ = '<rect x="26" y="32" width="204" height="146" rx="16"/>'
    screen = flat('<rect x="40" y="46" width="176" height="118" rx="10"/>', SCREEN)
    stand = flat('<rect x="116" y="178" width="24" height="34" rx="4"/>', '#78909c') + shaded('ft', ell(128, 218, 56, 12), '#90a4ae')
    return stand + shaded('fr', frame_, '#455a64') + screen + shine(56, 54, 9, 5) + face(128, 106, 2.0, expr)


def dish(expr):
    c = '#eceff1'
    mount = flat('<rect x="118" y="160" width="20" height="60" rx="5"/>', '#78909c') + shaded('ft', ell(128, 222, 52, 12), '#90a4ae')
    bowl = path('M40 70 C 40 160, 216 160, 216 70 C 180 104, 76 104, 40 70Z')
    rim = ell(128, 70, 88, 26)
    arm = line('M128 120 L128 30', '#78909c', 5) + flat(circ(128, 28, 8), '#ff5252')
    waves = extra('light', 128, 20, line('M110 14 Q128 0 146 14', '#4fc3f7', 4) + line('M100 2 Q128 -18 156 2', '#4fc3f7', 4, .6))
    # Kol çanağın arkasında: yüzün ortasından geçmesin, sadece üstte görünsün.
    return mount + arm + shaded('bw', bowl + rim, c) + waves + face(128, 116, 1.6, expr)


def satellite(expr):
    panel = lambda d: extra('fin', 128 + d * 42, 128, shaded(f'p{d}', f'<rect x="{128 + d * 42 - (70 if d < 0 else 0)}" y="104" width="70" height="48" rx="6"/>', '#3f51b5')  # noqa: E731
                            + clipped(f'p{d}', ''.join(line(f'M{128 + d * 42 + k * d * 17} 100 L{128 + d * 42 + k * d * 17} 160', '#9fa8da', 2, .7) for k in (1, 2, 3))))
    arms = line('M58 128 L198 128', '#90a4ae', 6)
    body = '<rect x="86" y="84" width="84" height="88" rx="18"/>'
    antenna = line('M128 84 L128 52', '#90a4ae', 4) + flat(circ(128, 48, 7), GOLD)
    return arms + panel(-1) + panel(1) + antenna + shaded('bd', body, '#ffcf3f') + shine(104, 100, 8, 5) + face(128, 130, 1.8, expr)


def robot(expr):
    c = '#b0bec5'
    antenna = extra('light', 128, 40, line('M128 64 L128 40', '#78909c', 5) + flat(circ(128, 36, 10), '#ff5252'))
    ears = flat('<rect x="34" y="104" width="22" height="52" rx="8"/><rect x="200" y="104" width="22" height="52" rx="8"/>', '#78909c')
    head = '<rect x="52" y="64" width="152" height="130" rx="34"/>'
    visor = flat('<rect x="74" y="96" width="108" height="56" rx="24"/>', SCREEN)
    body = shaded('bd', '<rect x="80" y="196" width="96" height="48" rx="16"/>', shade(c, -.04)) + flat(circ(128, 220, 8), '#4fc3f7')
    return (body + antenna + ears + shaded('hd', head, c) + visor + shine(76, 82, 11, 6) + face(128, 122, 1.9, expr, mouth_at=(128, 170))
            + crown(128, 64, .7))


CHARS = [('Pil', battery), ('Ampul', bulb), ('Çağrı cihazı', pager), ('Telefon', phone), ('Akıllı telefon', smartphone),
         ('Akıllı saat', watch), ('Dizüstü', laptop), ('Bilgisayar', monitor), ('Çanak anten', dish), ('Uydu', satellite), ('Robot', robot)]
