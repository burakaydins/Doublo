"""Dünya 15: Binalar. 🧱 (kütük ev) ⛺ 🏠 🏡 🏘️ 🏢 🏬 🏯 🏰 🏙️

🛖 Taş Devri'nde de var: burada kütük ev. 🏰 Hazine'de altın şato: burada gri taş kale.
"""
from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

WINDOW = '#bfe3f7'


def windows(xs, ys, w=22, h=22, col=WINDOW):
    return flat(''.join(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="4"/>' for x in xs for y in ys), col)


def brick(expr):
    c = '#c0603f'
    body = '<rect x="24" y="72" width="208" height="120" rx="16"/>'
    mortar = clipped('bd', ''.join(line(f'M20 {y} L236 {y}', '#e8c2a8', 5, .8) for y in (112, 152))
                     + ''.join(line(f'M{x} {y0} L{x} {y0 + 40}', '#e8c2a8', 5, .8) for x, y0 in [(92, 72), (164, 72), (56, 112), (128, 112), (200, 112), (92, 152), (164, 152)]))
    return shaded('bd', body, c) + mortar + outline(body, c) + shine(54, 88, 10, 5) + face(128, 132, 2.0, expr)


def log_cabin(expr):
    wood = '#a1704a'
    body = '<rect x="40" y="112" width="176" height="120" rx="8"/>'
    logs = clipped('bd', ''.join(line(f'M36 {y} L220 {y}', dark(wood, .25), 4, .6) for y in range(132, 232, 20)))
    roof = shaded('rf', path('M24 120 L128 44 L232 120Z'), '#6d4c41')
    door = flat('<rect x="146" y="172" width="40" height="60" rx="6"/>', '#5d4037')
    chimney = flat('<rect x="168" y="56" width="22" height="40" rx="3"/>', '#8d6e63')
    smoke = extra('light', 180, 40, flat(circ(182, 40, 9) + circ(192, 24, 7), '#e0dcd8', .85))
    return smoke + chimney + roof + shaded('bd', body, wood) + logs + door + shine(60, 128, 8, 4) + face(92, 168, 1.8, expr)


def tent(expr):
    c = '#ff8a65'
    body = path('M128 40 L232 220 L24 220Z')
    flap = flat(path('M128 138 L158 220 L98 220Z'), '#5d4037', .85)  # kapı kısa: yüz üstünde görünsün
    stripe = clipped('bd', line('M128 40 L84 220', '#ffffff', 8, .5) + line('M128 40 L172 220', '#ffffff', 8, .5))
    flag = extra('fin', 128, 40, line('M128 40 L128 16', '#8d6e63', 3) + flat(path('M128 16 L148 22 L128 28Z'), '#ffd54f'))
    return flag + shaded('bd', body, c) + stripe + flap + shine(104, 92, 8, 4) + face(128, 106, 1.6, expr)


def house(expr):
    c = '#ef5350'
    wall = '<rect x="48" y="112" width="160" height="120" rx="8"/>'
    roof = shaded('rf', path('M28 124 L128 40 L228 124Z'), c)
    door = flat('<rect x="140" y="168" width="40" height="64" rx="6"/>', '#8d6e63')
    win = windows((72,), (140,), 40, 36)
    return roof + shaded('wl', wall, '#fff3e0') + door + win + shine(84, 92, 10, 5) + face(128, 136, 1.8, expr, mouth_at=(128, 156))


def garden_house(expr):
    tree = shaded('tr', circ(206, 140, 36), '#66bb6a') + flat('<rect x="200" y="170" width="12" height="56" rx="3"/>', '#795548')
    fence = flat(''.join(f'<rect x="{x}" y="200" width="10" height="34" rx="3"/>' for x in range(20, 240, 18)), '#ffffff')
    wall = '<rect x="36" y="120" width="140" height="110" rx="8"/>'
    roof = shaded('rf', path('M20 130 L106 56 L192 130Z'), '#43a047')
    door = flat('<rect x="118" y="168" width="36" height="62" rx="6"/>', '#8d6e63')
    return tree + roof + shaded('wl', wall, '#fff8e1') + door + fence + shine(70, 104, 9, 5) + face(82, 160, 1.7, expr)


def houses(expr):
    back = shaded('bw', '<rect x="128" y="90" width="100" height="120" rx="6"/>', '#ffe0b2') + shaded('br', path('M118 98 L178 46 L238 98Z'), '#8d6e63')
    back += windows((150,), (120,), 26, 24)
    wall = '<rect x="28" y="120" width="124" height="110" rx="8"/>'
    roof = shaded('rf', path('M16 130 L90 66 L164 130Z'), '#ffb74d')
    door = flat('<rect x="98" y="176" width="32" height="54" rx="6"/>', '#8d6e63')
    return back + roof + shaded('wl', wall, '#fff3e0') + door + shine(56, 108, 8, 4) + face(68, 164, 1.6, expr)


def office(expr):
    c = '#78909c'
    body = '<rect x="58" y="24" width="140" height="216" rx="10"/>'
    win = windows((76, 116, 156), (44, 74, 104, 194), 24, 18)
    return shaded('bd', body, c) + win + shine(80, 40, 9, 5) + face(128, 150, 2.0, expr)


def store(expr):
    c = '#90caf9'
    body = '<rect x="18" y="80" width="220" height="152" rx="10"/>'
    awning = flat(''.join(f'<path d="M{x} 120 L{x + 22} 120 L{x + 22} 136 Q{x + 11} 146 {x} 136Z" fill="{col}"/>'
                          for x, col in zip(range(18, 238, 22), ['#e53935', '#ffffff'] * 6)), '#e53935')
    sign = shaded('sg', '<rect x="78" y="88" width="100" height="26" rx="8"/>', '#ffd54f')
    glass = windows((34, 180), (156,), 42, 52)
    door = flat('<rect x="104" y="170" width="48" height="62" rx="6"/>', '#5c6bc0')
    return shaded('bd', body, c) + sign + awning + glass + door + shine(40, 96, 9, 5) + face(128, 100, 1.2, expr)


def pagoda(expr):
    c = '#d84315'
    tiers = ''.join(shaded(f'w{i}', f'<rect x="{128 - w}" y="{y}" width="{w * 2}" height="34" rx="4"/>', '#fff3e0')
                    for i, (w, y) in enumerate([(70, 196), (56, 140), (42, 86)]))
    roofs = ''.join(shaded(f'r{i}', path(f'M{128 - w} {y} Q128 {y - 30} {128 + w} {y} L{128 + w - 10} {y + 12} L{128 - w + 10} {y + 12}Z'), c)
                    for i, (w, y) in enumerate([(98, 192), (82, 136), (66, 82)]))
    spire = flat('<rect x="124" y="30" width="8" height="36" rx="3"/>', GOLD := '#ffcf3f')
    return spire + tiers + roofs + shine(90, 120, 7, 4) + face(128, 210, 1.5, expr)


def stone_castle(expr):
    c = '#b0bec5'
    towers = ''.join(shaded(f't{i}', f'<rect x="{x}" y="70" width="48" height="166" rx="4"/>', c) for i, x in enumerate((20, 188)))
    merlons = flat(''.join(f'<rect x="{x}" y="56" width="12" height="18" rx="2"/>' for x in (20, 38, 56, 188, 206, 224)), c)
    wall = '<rect x="64" y="110" width="128" height="126" rx="4"/>'
    wall_merlons = flat(''.join(f'<rect x="{x}" y="96" width="14" height="18" rx="2"/>' for x in range(68, 190, 26)), c)
    gate = flat(path('M104 236 L104 186 Q128 162 152 186 L152 236Z'), '#5d4037')
    stones = clipped('wl', ''.join(line(f'M64 {y} L192 {y}', dark(c, .2), 2, .4) for y in (140, 166)))
    flags = extra('fin', 44, 40, line('M44 56 L44 30', '#8d6e63', 3) + flat(path('M44 30 L64 36 L44 42Z'), '#5c6bc0'))
    return (flags + merlons + towers + wall_merlons + shaded('wl', wall, c) + stones + gate + shine(84, 124, 9, 5)
            + face(128, 150, 1.9, expr))


def city(expr):
    towers = [(20, 120, 44, '#90a4ae'), (196, 100, 44, '#7986cb'), (58, 70, 46, '#5c6bc0'), (152, 60, 48, '#78909c')]
    back = ''.join(shaded(f'b{i}', f'<rect x="{x}" y="{y}" width="{w}" height="{240 - y}" rx="5"/>', col) for i, (x, y, w, col) in enumerate(towers))
    back += windows((28, 66, 160, 204), (140, 170, 200), 12, 12, '#fff59d')
    main = '<rect x="96" y="70" width="64" height="170" rx="6"/>'
    antenna = extra('light', 128, 40, line('M128 70 L128 44', '#9aa5b1', 4) + flat(circ(128, 40, 6), '#ff5252'))
    return (back + antenna + shaded('bd', main, '#5c6bc0') + windows((106, 136), (150, 180, 210), 14, 14, '#fff59d')
            + shine(108, 86, 7, 4) + face(128, 114, 1.6, expr) + crown(128, 70, .55))


CHARS = [('Tuğla', brick), ('Kütük ev', log_cabin), ('Çadır', tent), ('Ev', house), ('Bahçeli ev', garden_house), ('Evler', houses),
         ('Ofis binası', office), ('Mağaza', store), ('Pagoda', pagoda), ('Taş kale', stone_castle), ('Şehir', city)]
