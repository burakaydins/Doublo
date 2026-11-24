"""Dünya 16: Müzik. 🎵 🎶 🥁 🎷 🎺 🎸 🎻 🎹 🪗 🎤 🎼"""
from kit import GOLD, circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

INK_NOTE = '#5e35b1'


def note(expr):
    c = '#7e57c2'
    stem_ = flat('<rect x="160" y="40" width="16" height="140" rx="6"/>', c)
    flag = extra('fin', 176, 44, flat(path('M168 40 C 210 52, 222 86, 204 118 C 206 92, 194 76, 172 70Z'), c))
    head = ell(126, 184, 62, 46, -18)
    return stem_ + flag + shaded('hd', head, c) + shine(98, 164, 11, 6) + face(124, 186, 1.9, expr)


def notes(expr):
    c = '#9575cd'
    stems = flat('<rect x="92" y="60" width="14" height="120" rx="5"/><rect x="196" y="40" width="14" height="120" rx="5"/>', c)
    beam = flat(path('M92 60 L210 40 L210 66 L92 86Z'), c)
    small = shaded('sm', ell(176, 162, 36, 28, -18), c)
    head = ell(70, 186, 56, 42, -18)
    return stems + beam + small + shaded('hd', head, c) + shine(46, 168, 10, 6) + face(68, 188, 1.6, expr)


def drum(expr):
    shell = path('M38 110 L218 110 L218 196 C 218 222, 38 222, 38 196Z')
    top = ell(128, 110, 90, 30)
    zig = clipped('sh', line('M38 130 L70 196 L102 130 L134 196 L166 130 L198 196 L230 130', '#ffd54f', 5, .9))
    sticks = extra('fin', 150, 90, line('M150 90 L214 26', '#d7a26b', 9) + line('M106 90 L42 26', '#d7a26b', 9)
                   + flat(circ(214, 26, 8) + circ(42, 26, 8), '#f1d1a8'))
    return (sticks + shaded('sh', shell, '#e53935') + zig + shaded('tp', top, '#f5f0ea') + shine(64, 104, 10, 5)
            + face(128, 166, 1.9, expr))


def saxophone(expr):
    c = GOLD
    # Kalın gövde (ince boru yüzü taşıyamıyordu); yüz U kıvrımının altında.
    tube = 'M150 30 L150 140 C 150 200, 120 224, 96 222 C 70 220, 56 200, 60 176'
    body = line(tube, dark(c, .3), 52) + line(tube, c, 44) + line('M140 40 L140 130', '#fff6c8', 6, .6)
    bell = shaded('bl', ell(62, 172, 34, 16, -10), shade(c, -.02))
    keys = flat(''.join(circ(158, y, 6) for y in (56, 80, 104, 128)), '#fff3c4')
    mouth = flat('<rect x="136" y="8" width="28" height="26" rx="6"/>', '#37474f')
    return mouth + body + bell + keys + face(108, 200, 1.6, expr)


def trumpet(expr):
    c = '#ffb300'
    tube = flat('<rect x="20" y="114" width="150" height="20" rx="10"/><rect x="60" y="140" width="100" height="18" rx="9"/>', c)
    valves = flat(''.join(f'<rect x="{x}" y="82" width="16" height="40" rx="5"/>' for x in (84, 108, 132)), shade(c, -.04))
    caps = flat(''.join(circ(x + 8, 80, 10) for x in (84, 108, 132)), '#fff3c4')
    bell = path('M160 104 C 190 104, 206 78, 236 70 L236 182 C 206 174, 190 148, 160 148Z')
    return tube + valves + caps + shaded('bl', bell, c) + shine(200, 92, 8, 4) + face(206, 128, 1.5, expr)


def guitar(expr):
    c = '#d84315'
    neck = flat('<rect x="118" y="14" width="22" height="120" rx="6"/>', '#6d4c41') + flat('<rect x="112" y="6" width="34" height="26" rx="8"/>', '#4e342e')
    body = path('M128 96 C 168 96, 178 124, 166 146 C 202 156, 214 188, 200 214 C 186 240, 70 240, 56 214 C 42 188, 54 156, 90 146 C 78 124, 88 96, 128 96Z')
    hole = flat(circ(128, 160, 18), '#3e2723')
    strings = line('M124 20 L124 214', '#fff3e0', 1.5, .8) + line('M132 20 L132 214', '#fff3e0', 1.5, .8)
    bridge = flat('<rect x="104" y="196" width="48" height="10" rx="4"/>', '#3e2723')
    return neck + shaded('bd', body, c) + hole + strings + bridge + shine(84, 172, 10, 5) + face(128, 124, 1.5, expr)


def violin(expr):
    c = '#8d5524'
    scroll = flat(circ(196, 28, 12), '#4e342e') + flat('<rect x="160" y="30" width="16" height="70" rx="5" transform="rotate(35 168 65)"/>', '#3e2723')
    body = path('M120 70 C 160 66, 176 92, 164 116 C 192 128, 196 168, 176 196 C 154 226, 92 236, 66 208 C 40 180, 52 140, 78 126 C 64 104, 82 72, 120 70Z')
    f_holes = line('M100 140 q-8 16 0 30', '#3e2723', 3) + line('M144 132 q8 16 0 30', '#3e2723', 3)
    bow = extra('fin', 40, 236, line('M24 244 L214 170', '#d7a26b', 5) + line('M30 250 L220 176', '#fff3e0', 2, .8))  # yay yüzün altından geçer
    return scroll + shaded('bd', body, c) + f_holes + bow + shine(92, 92, 10, 5) + face(122, 112, 1.6, expr)


def piano(expr):
    c = '#8d6e63'  # koyu kasada gözler seçilmiyordu: ahşap ton
    case_ = '<rect x="24" y="48" width="208" height="150" rx="16"/>'
    keys = flat('<rect x="36" y="150" width="184" height="44" rx="4"/>', '#fafafa')
    gaps = ''.join(line(f'M{x} 150 L{x} 194', '#bdbdbd', 2) for x in range(59, 220, 23))
    blacks = flat(''.join(f'<rect x="{x}" y="150" width="12" height="26" rx="2"/>' for x in (53, 76, 122, 145, 168)), '#212121')
    legs = flat('<rect x="40" y="196" width="14" height="40" rx="4"/><rect x="202" y="196" width="14" height="40" rx="4"/>', '#212121')
    return legs + shaded('bd', case_, c) + keys + gaps + blacks + shine(54, 62, 10, 5) + face(128, 102, 2.0, expr)


def accordion(expr):
    c = '#e57373'
    sides = shaded('sl', '<rect x="16" y="64" width="52" height="148" rx="10"/>', '#455a64') + shaded('sr', '<rect x="188" y="64" width="52" height="148" rx="10"/>', '#455a64')
    bellows = '<rect x="62" y="74" width="132" height="128" rx="6"/>'
    folds = clipped('bw', ''.join(line(f'M{x} 74 L{x} 202', dark(c, .3), 4, .55) for x in range(78, 194, 16)))
    keys = flat(''.join(circ(42, y, 6) for y in range(86, 200, 20)) + ''.join(circ(214, y, 6) for y in range(86, 200, 20)), '#fafafa')
    straps = extra('fin', 128, 74, line('M40 64 Q128 30 216 64', '#8d6e63', 6))
    return straps + sides + keys + shaded('bw', bellows, c) + folds + shine(84, 92, 9, 5) + face(128, 140, 1.9, expr)


def microphone(expr):
    handle = shaded('hn', path('M110 150 L146 150 L136 238 L120 238Z'), '#424242')
    ring = flat('<rect x="98" y="142" width="60" height="16" rx="6"/>', '#90a4ae')
    head = circ(128, 92, 64)
    mesh = clipped('hd', ''.join(line(f'M{x} 20 L{x} 170', '#78909c', 2, .45) for x in range(68, 190, 12))
                   + ''.join(line(f'M60 {y} L200 {y}', '#78909c', 2, .45) for y in range(30, 160, 12)))
    return handle + shaded('hd', head, '#cfd8dc') + mesh + ring + shine(98, 64, 12, 7) + face(128, 98, 2.0, expr)


def score(expr):
    page = '<rect x="36" y="40" width="184" height="196" rx="12"/>'
    staff = ''.join(line(f'M52 {y} L204 {y}', '#7e57c2', 3, .7) for y in range(150, 206, 12))
    clef = flat(path('M80 214 C 60 214, 58 184, 82 182 C 104 180, 104 210, 84 212 C 70 214, 72 160, 94 140 C 110 126, 96 104, 86 120 C 78 134, 92 196, 88 230'), 'none')
    clef_line = line('M84 228 C 92 196, 78 134, 86 120 C 96 104, 110 126, 94 140 C 72 160, 70 214, 84 212 C 104 210, 104 180, 82 182', INK_NOTE, 6)
    notes_ = flat(ell(140, 186, 10, 8, -20) + ell(176, 168, 10, 8, -20), INK_NOTE) + flat('<rect x="147" y="146" width="4" height="40"/><rect x="183" y="128" width="4" height="40"/>', INK_NOTE)
    return (shaded('pg', page, '#fffdf7') + staff + clef + clef_line + notes_ + shine(62, 60, 9, 5)
            + face(128, 96, 2.0, expr) + crown(128, 40, .65))


CHARS = [('Nota', note), ('Notalar', notes), ('Davul', drum), ('Saksafon', saxophone), ('Trompet', trumpet), ('Gitar', guitar),
         ('Keman', violin), ('Piyano', piano), ('Akordeon', accordion), ('Mikrofon', microphone), ('Nota kâğıdı', score)]
